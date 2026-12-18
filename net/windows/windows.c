/* Windows HTTP/HTTPS backend: WinHTTP (winhttp.dll: Schannel TLS, the system
 * trust store and the system/WPAD proxy configuration; no OpenSSL).
 *
 * Exports the luna_net_windows_* shim ABI described by `Shim` in net/native.
 * Each request runs synchronously on its own worker thread with a private
 * WinHTTP session, one hop only: automatic redirects, cookies and
 * authentication are disabled, so the portable redirect policy in MoonBit sees
 * every 3xx and no state is shared between requests. Completion is one byte
 * written to an anonymous pipe the MoonBit side waits on through core/async.
 * cancel() closes the in-flight WinHTTP handles (which aborts the blocked
 * call) and signals the pipe at once; every handle is closed exactly once
 * through close_handles(), on the success, error and cancel paths alike.
 *
 * Streaming mode (start(..., stream=1)): the worker pushes the response head
 * and every WinHttpReadData chunk into a bounded queue as it arrives (it
 * waits on a condition variable while the queue is full: backpressure) and
 * wakes the pipe once per burst; the awaiting task drains it with
 * luna_net_windows_stream_next. In this mode timeout_ms is WinHTTP's
 * per-operation (idle) timeout only; there is no total-time limit. */
#include <stdint.h>
#include <stdlib.h>
#include <string.h>

#ifdef _WIN32
#include <windows.h>
#include <winhttp.h>
#include <process.h>
#include <stdio.h>
#pragma comment(lib, "winhttp.lib")

#ifndef WINHTTP_ACCESS_TYPE_AUTOMATIC_PROXY
#define WINHTTP_ACCESS_TYPE_AUTOMATIC_PROXY 4
#endif
#ifndef WINHTTP_OPTION_DECOMPRESSION
#define WINHTTP_OPTION_DECOMPRESSION 118
#endif
#ifndef WINHTTP_DECOMPRESSION_FLAG_ALL
#define WINHTTP_DECOMPRESSION_FLAG_ALL 0x00000003
#endif

enum { ST_OK = 0, ST_NETWORK = 1, ST_TLS = 2, ST_TIMEOUT = 3, ST_CANCELLED = 4, ST_TOO_LARGE = 5, ST_URL = 6, ST_SCHEME = 7 };

static volatile LONG live_reqs;    /* requests started and not yet fully released */
static volatile LONG live_handles; /* HINTERNET handles opened and not yet closed */
static SRWLOCK registry_lock = SRWLOCK_INIT;
static struct Req *registry[64]; /* test hook: live requests, to describe a stuck one */
static volatile LONG stage_counts[16]; /* test hook: workers currently in each stage of perform() */

#define STREAM_QUEUE_HIGH ((size_t)256 * 1024) /* backpressure: the worker waits above this */

typedef struct Chunk { struct Chunk *next; size_t len; uint8_t data[1]; } Chunk;

typedef struct Req {
  volatile LONG refs;
  volatile LONG cancel_flag;
  CRITICAL_SECTION lock; /* guards signaled, gate_closed, wfd writes and the three handles */
  int signaled, gate_closed;
  HANDLE rfd, wfd;
  HINTERNET session, connect, request;
  char *method, *url, *header_blob;
  uint8_t *req_body;
  size_t req_body_len;
  int has_body;
  int timeout_ms;
  int64_t max_bytes; /* < 0: unlimited (streaming only) */
  /* streaming state, all guarded by `lock` */
  int stream, head_ready, head_taken, done, notified;
  int stage; /* where the worker is (stage_counts), for diagnosing a stuck request */
  Chunk *q_head, *q_tail, *cur; /* `cur` is the chunk handed to the awaiting task */
  size_t q_bytes;
  CONDITION_VARIABLE space;
  int64_t total; /* worker thread only */
  int status, http_status;
  char err[256];
  uint8_t *body; size_t body_len, body_cap;
  uint8_t *hdrs; size_t hdrs_len, hdrs_cap;
} Req;

static void req_unref(Req *r) {
  if (InterlockedDecrement(&r->refs) != 0) return;
  AcquireSRWLockExclusive(&registry_lock);
  for (int i = 0; i < 64; i++) if (registry[i] == r) registry[i] = NULL;
  ReleaseSRWLockExclusive(&registry_lock);
  if (r->wfd) CloseHandle(r->wfd);
  DeleteCriticalSection(&r->lock);
  while (r->q_head) { Chunk *c = r->q_head; r->q_head = c->next; free(c); }
  free(r->cur);
  free(r->method); free(r->url); free(r->header_blob); free(r->req_body);
  free(r->body); free(r->hdrs);
  free(r);
  InterlockedDecrement(&live_reqs);
}

static void signal_done(Req *r) {
  EnterCriticalSection(&r->lock);
  if (!r->signaled && !r->gate_closed) {
    DWORD n = 0;
    r->signaled = 1;
    WriteFile(r->wfd, "x", 1, &n, NULL);
  }
  LeaveCriticalSection(&r->lock);
}

/* Streaming: write one wake-up byte unless one is already pending. The
 * awaiting task clears `notified` (in stream_next) only after draining. */
static void notify_event(Req *r) {
  EnterCriticalSection(&r->lock);
  if (!r->gate_closed && !r->notified) {
    DWORD n = 0;
    r->notified = 1;
    WriteFile(r->wfd, "x", 1, &n, NULL);
  }
  LeaveCriticalSection(&r->lock);
}

/* The transfer is over (status/err are set): wake the awaiting task. */
static void complete(Req *r) {
  if (r->stream) {
    EnterCriticalSection(&r->lock);
    r->done = 1;
    LeaveCriticalSection(&r->lock);
    notify_event(r);
  } else {
    signal_done(r);
  }
}

/* Close every open handle exactly once (the swap under the lock makes this
 * safe to call from the worker and from cancel concurrently). */
static void close_handles(Req *r) {
  HINTERNET h[3];
  EnterCriticalSection(&r->lock);
  h[0] = r->request; h[1] = r->connect; h[2] = r->session;
  r->request = r->connect = r->session = NULL;
  LeaveCriticalSection(&r->lock);
  for (int i = 0; i < 3; i++)
    if (h[i]) { WinHttpCloseHandle(h[i]); InterlockedDecrement(&live_handles); }
}

static int buf_append(uint8_t **buf, size_t *len, size_t *cap, const void *data, size_t n) {
  if (*len + n > *cap) {
    size_t ncap = *cap ? *cap : 4096;
    while (ncap < *len + n) ncap *= 2;
    uint8_t *nb = realloc(*buf, ncap);
    if (!nb) return 0;
    *buf = nb; *cap = ncap;
  }
  if (n) memcpy(*buf + *len, data, n);
  *len += n;
  return 1;
}

static void fail(Req *r, int status, const char *msg) {
  r->status = status;
  snprintf(r->err, sizeof r->err, "%s", msg);
}

static wchar_t *to_wide(const char *s, int len) {
  int n = MultiByteToWideChar(CP_UTF8, 0, s, len, NULL, 0);
  wchar_t *w = (wchar_t *)malloc(((size_t)n + 1) * sizeof(wchar_t));
  if (!w) return NULL;
  if (n > 0) MultiByteToWideChar(CP_UTF8, 0, s, len, w, n);
  w[n] = 0;
  return w;
}

static int is_tls_error(DWORD e) {
  switch (e) {
  case ERROR_WINHTTP_SECURE_FAILURE: case ERROR_WINHTTP_SECURE_CERT_DATE_INVALID:
  case ERROR_WINHTTP_SECURE_CERT_CN_INVALID: case ERROR_WINHTTP_SECURE_INVALID_CA:
  case ERROR_WINHTTP_SECURE_CERT_REV_FAILED: case ERROR_WINHTTP_SECURE_CHANNEL_ERROR:
  case ERROR_WINHTTP_SECURE_INVALID_CERT: case ERROR_WINHTTP_SECURE_CERT_REVOKED:
  case ERROR_WINHTTP_SECURE_CERT_WRONG_USAGE: case ERROR_WINHTTP_CLIENT_AUTH_CERT_NEEDED:
    return 1;
  default: return 0;
  }
}

/* Classify the last WinHTTP failure. `what` names the failing call. */
static void fail_from_error(Req *r, const char *what) {
  DWORD e = GetLastError();
  char text[200] = "";
  FormatMessageA(FORMAT_MESSAGE_FROM_HMODULE | FORMAT_MESSAGE_IGNORE_INSERTS, GetModuleHandleA("winhttp.dll"), e, 0, text, sizeof text, NULL);
  for (size_t i = strlen(text); i > 0 && (text[i - 1] == '\r' || text[i - 1] == '\n' || text[i - 1] == ' '); i--) text[i - 1] = 0;
  char msg[256];
  snprintf(msg, sizeof msg, "%s failed: %s (WinHTTP error %lu)", what, text[0] ? text : "unknown", (unsigned long)e);
  if (InterlockedCompareExchange(&r->cancel_flag, 0, 0) || e == ERROR_WINHTTP_OPERATION_CANCELLED) fail(r, ST_CANCELLED, "cancelled");
  else if (e == ERROR_WINHTTP_TIMEOUT) fail(r, ST_TIMEOUT, msg);
  else if (is_tls_error(e)) fail(r, ST_TLS, msg);
  else if (e == ERROR_WINHTTP_INVALID_URL) fail(r, ST_URL, msg);
  else if (e == ERROR_WINHTTP_UNRECOGNIZED_SCHEME) fail(r, ST_SCHEME, msg);
  else fail(r, ST_NETWORK, msg);
}

static void set_stage(Req *r, int n) {
  if (r->stage) InterlockedDecrement(&stage_counts[r->stage]);
  r->stage = n;
  if (n) InterlockedIncrement(&stage_counts[n]);
}

static int cancelled(Req *r) { return InterlockedCompareExchange(&r->cancel_flag, 0, 0) != 0; }

/* Convert the raw header block ("HTTP/1.1 200 OK\r\nName: value\r\n...") into
 * "Name\nValue\n" pairs (UTF-8), skipping the status line. */
static void store_headers(Req *r, const wchar_t *raw) {
  r->hdrs_len = 0;
  const wchar_t *p = raw;
  int first = 1;
  while (*p) {
    const wchar_t *eol = wcsstr(p, L"\r\n");
    size_t len = eol ? (size_t)(eol - p) : wcslen(p);
    if (len == 0) break;
    if (!first) {
      const wchar_t *colon = NULL;
      for (size_t i = 0; i < len; i++) if (p[i] == L':') { colon = p + i; break; }
      if (colon) {
        const wchar_t *v = colon + 1, *ve = p + len;
        while (v < ve && (*v == L' ' || *v == L'\t')) v++;
        char tmp[8192];
        int n = WideCharToMultiByte(CP_UTF8, 0, p, (int)(colon - p), tmp, sizeof tmp, NULL, NULL);
        if (n > 0) { buf_append(&r->hdrs, &r->hdrs_len, &r->hdrs_cap, tmp, (size_t)n); buf_append(&r->hdrs, &r->hdrs_len, &r->hdrs_cap, "\n", 1); }
        n = WideCharToMultiByte(CP_UTF8, 0, v, (int)(ve - v), tmp, sizeof tmp, NULL, NULL);
        if (n >= 0) { buf_append(&r->hdrs, &r->hdrs_len, &r->hdrs_cap, tmp, (size_t)n); buf_append(&r->hdrs, &r->hdrs_len, &r->hdrs_cap, "\n", 1); }
      }
    }
    first = 0;
    if (!eol) break;
    p = eol + 2;
  }
}

static void perform(Req *r) {
  wchar_t *wurl = NULL, *wmethod = NULL, *host = NULL, *wagent = NULL, *wheaders = NULL;
  if (cancelled(r)) { fail(r, ST_CANCELLED, "cancelled"); return; }
  wurl = to_wide(r->url, (int)strlen(r->url));
  wmethod = to_wide(r->method, (int)strlen(r->method));
  if (!wurl || !wmethod) { fail(r, ST_NETWORK, "out of memory"); goto done; }

  URL_COMPONENTS uc;
  memset(&uc, 0, sizeof uc);
  uc.dwStructSize = sizeof uc;
  uc.dwSchemeLength = (DWORD)-1; uc.dwHostNameLength = (DWORD)-1;
  uc.dwUrlPathLength = (DWORD)-1; uc.dwExtraInfoLength = (DWORD)-1;
  if (!WinHttpCrackUrl(wurl, 0, 0, &uc)) { fail_from_error(r, "WinHttpCrackUrl"); if (r->status == ST_NETWORK) fail(r, ST_URL, "invalid URL"); goto done; }
  if (uc.nScheme != INTERNET_SCHEME_HTTP && uc.nScheme != INTERNET_SCHEME_HTTPS) { fail(r, ST_SCHEME, "unsupported scheme"); goto done; }
  host = (wchar_t *)malloc(((size_t)uc.dwHostNameLength + 1) * sizeof(wchar_t));
  if (!host) { fail(r, ST_NETWORK, "out of memory"); goto done; }
  memcpy(host, uc.lpszHostName, (size_t)uc.dwHostNameLength * sizeof(wchar_t));
  host[uc.dwHostNameLength] = 0;
  const wchar_t *path = uc.dwUrlPathLength ? uc.lpszUrlPath : L"/"; /* runs through the query: nothing follows it */

  /* Headers: User-Agent becomes the session agent, the rest are added verbatim. */
  size_t hcap = strlen(r->header_blob) * 2 + 16, hlen = 0;
  char *hbuf = (char *)malloc(hcap);
  const char *agent = "luna-native-net/0.4";
  char *agent_copy = NULL;
  if (!hbuf) { fail(r, ST_NETWORK, "out of memory"); goto done; }
  for (char *p = r->header_blob; p && *p;) {
    char *nl = strchr(p, '\n');
    if (!nl) break;
    char *vend = strchr(nl + 1, '\n');
    if (!vend) break;
    size_t nlen = (size_t)(nl - p), vlen = (size_t)(vend - nl - 1);
    if (nlen == 10 && _strnicmp(p, "user-agent", 10) == 0) {
      free(agent_copy);
      agent_copy = (char *)malloc(vlen + 1);
      if (agent_copy) { memcpy(agent_copy, nl + 1, vlen); agent_copy[vlen] = 0; agent = agent_copy; }
    } else {
      memcpy(hbuf + hlen, p, nlen); hlen += nlen;
      hbuf[hlen++] = ':'; hbuf[hlen++] = ' ';
      memcpy(hbuf + hlen, nl + 1, vlen); hlen += vlen;
      hbuf[hlen++] = '\r'; hbuf[hlen++] = '\n';
    }
    p = vend + 1;
  }
  wagent = to_wide(agent, (int)strlen(agent));
  wheaders = to_wide(hbuf, (int)hlen);
  free(hbuf); free(agent_copy);
  if (!wagent || !wheaders) { fail(r, ST_NETWORK, "out of memory"); goto done; }

  HINTERNET s = WinHttpOpen(wagent, WINHTTP_ACCESS_TYPE_AUTOMATIC_PROXY, WINHTTP_NO_PROXY_NAME, WINHTTP_NO_PROXY_BYPASS, 0);
  if (!s) s = WinHttpOpen(wagent, WINHTTP_ACCESS_TYPE_DEFAULT_PROXY, WINHTTP_NO_PROXY_NAME, WINHTTP_NO_PROXY_BYPASS, 0);
  if (!s) { fail_from_error(r, "WinHttpOpen"); goto done; }
  set_stage(r, 1);
  InterlockedIncrement(&live_handles);
  EnterCriticalSection(&r->lock);
  r->session = s;
  LeaveCriticalSection(&r->lock);
  if (cancelled(r)) { fail(r, ST_CANCELLED, "cancelled"); goto done; }

  int t = r->timeout_ms > 0 ? r->timeout_ms : 0; /* 0 = no timeout */
  WinHttpSetTimeouts(s, t, t, t, t);

  set_stage(r, 2);
  HINTERNET c = WinHttpConnect(s, host, uc.nPort, 0);
  if (!c) { fail_from_error(r, "WinHttpConnect"); goto done; }
  InterlockedIncrement(&live_handles);
  EnterCriticalSection(&r->lock);
  r->connect = c;
  LeaveCriticalSection(&r->lock);

  HINTERNET q = WinHttpOpenRequest(c, wmethod, path, NULL, WINHTTP_NO_REFERER, WINHTTP_DEFAULT_ACCEPT_TYPES,
                                   uc.nScheme == INTERNET_SCHEME_HTTPS ? WINHTTP_FLAG_SECURE : 0);
  if (!q) { fail_from_error(r, "WinHttpOpenRequest"); goto done; }
  InterlockedIncrement(&live_handles);
  EnterCriticalSection(&r->lock);
  r->request = q;
  LeaveCriticalSection(&r->lock);
  if (cancelled(r)) { fail(r, ST_CANCELLED, "cancelled"); goto done; }

  DWORD disable = WINHTTP_DISABLE_REDIRECTS | WINHTTP_DISABLE_COOKIES | WINHTTP_DISABLE_AUTHENTICATION;
  WinHttpSetOption(q, WINHTTP_OPTION_DISABLE_FEATURE, &disable, sizeof disable);
  DWORD decomp = WINHTTP_DECOMPRESSION_FLAG_ALL;
  WinHttpSetOption(q, WINHTTP_OPTION_DECOMPRESSION, &decomp, sizeof decomp); /* Windows 8.1+; ignored if absent */
  if (wheaders[0] && !WinHttpAddRequestHeaders(q, wheaders, (DWORD)-1, WINHTTP_ADDREQ_FLAG_ADD)) { fail_from_error(r, "WinHttpAddRequestHeaders"); goto done; }

  DWORD blen = (DWORD)r->req_body_len;
  set_stage(r, 4);
  if (!WinHttpSendRequest(q, WINHTTP_NO_ADDITIONAL_HEADERS, 0, blen ? r->req_body : WINHTTP_NO_REQUEST_DATA, blen, blen, 0)) { fail_from_error(r, "WinHttpSendRequest"); goto done; }
  set_stage(r, 5);
  if (!WinHttpReceiveResponse(q, NULL)) { fail_from_error(r, "WinHttpReceiveResponse"); goto done; }

  DWORD code = 0, sz = sizeof code;
  if (!WinHttpQueryHeaders(q, WINHTTP_QUERY_STATUS_CODE | WINHTTP_QUERY_FLAG_NUMBER, WINHTTP_HEADER_NAME_BY_INDEX, &code, &sz, WINHTTP_NO_HEADER_INDEX)) { fail_from_error(r, "WinHttpQueryHeaders"); goto done; }
  r->http_status = (int)code;
  DWORD rawlen = 0;
  WinHttpQueryHeaders(q, WINHTTP_QUERY_RAW_HEADERS_CRLF, WINHTTP_HEADER_NAME_BY_INDEX, WINHTTP_NO_OUTPUT_BUFFER, &rawlen, WINHTTP_NO_HEADER_INDEX);
  if (rawlen > 0) {
    wchar_t *raw = (wchar_t *)malloc(rawlen + sizeof(wchar_t));
    if (raw && WinHttpQueryHeaders(q, WINHTTP_QUERY_RAW_HEADERS_CRLF, WINHTTP_HEADER_NAME_BY_INDEX, raw, &rawlen, WINHTTP_NO_HEADER_INDEX)) {
      raw[rawlen / sizeof(wchar_t)] = 0;
      store_headers(r, raw);
    }
    free(raw);
  }
  /* A stream cannot tell a short body from a clean end by itself (WinHTTP
   * reports 0 bytes available in both cases), so remember the declared length
   * of an un-encoded, non-HEAD response and check it at the end. */
  int64_t expected = -1;
  if (r->stream && strcmp(r->method, "HEAD") != 0 && code != 204 && code != 304) {
    DWORD clen = 0, csz = sizeof clen, enc_len = 0;
    WinHttpQueryHeaders(q, WINHTTP_QUERY_CONTENT_ENCODING, WINHTTP_HEADER_NAME_BY_INDEX, WINHTTP_NO_OUTPUT_BUFFER, &enc_len, WINHTTP_NO_HEADER_INDEX);
    int encoded = enc_len > 0; /* the call fails with INSUFFICIENT_BUFFER (len > 0) when the header exists */
    if (!encoded && WinHttpQueryHeaders(q, WINHTTP_QUERY_CONTENT_LENGTH | WINHTTP_QUERY_FLAG_NUMBER, WINHTTP_HEADER_NAME_BY_INDEX, &clen, &csz, WINHTTP_NO_HEADER_INDEX))
      expected = (int64_t)clen;
  }
  if (r->stream) {
    EnterCriticalSection(&r->lock);
    r->head_ready = 1;
    LeaveCriticalSection(&r->lock);
    notify_event(r);
  }

  uint8_t chunk[16384];
  ULONGLONG deadline = (r->timeout_ms > 0 && !r->stream) ? GetTickCount64() + (ULONGLONG)r->timeout_ms : 0;
  for (;;) {
    DWORD got = 0, want = sizeof chunk;
    if (cancelled(r)) { fail(r, ST_CANCELLED, "cancelled"); goto done; }
    if (r->stream) {
      /* Wait until some data is there instead of letting a synchronous
       * WinHttpReadData try to fill the whole buffer: a streamed piece must
       * reach the caller as soon as it arrives. 0 available = end of body. */
      DWORD avail = 0;
      set_stage(r, 6);
      if (!WinHttpQueryDataAvailable(q, &avail)) { fail_from_error(r, "WinHttpQueryDataAvailable"); goto done; }
      if (avail == 0) {
        if (expected >= 0 && r->total < expected) { fail(r, ST_NETWORK, "connection closed before the full response body arrived"); goto done; }
        break;
      }
      if (avail < want) want = avail;
    }
    set_stage(r, 7);
    if (!WinHttpReadData(q, chunk, want, &got)) { fail_from_error(r, "WinHttpReadData"); goto done; }
    if (got == 0) break;
    if (r->stream) {
      if (r->max_bytes >= 0 && r->total + (int64_t)got > r->max_bytes) { fail(r, ST_TOO_LARGE, "response too large"); goto done; }
      Chunk *c = (Chunk *)malloc(sizeof(Chunk) + got);
      if (!c) { fail(r, ST_NETWORK, "out of memory"); goto done; }
      c->next = NULL; c->len = got;
      memcpy(c->data, chunk, got);
      set_stage(r, 8);
      EnterCriticalSection(&r->lock);
      while (r->q_bytes >= STREAM_QUEUE_HIGH && !cancelled(r))
        SleepConditionVariableCS(&r->space, &r->lock, INFINITE); /* backpressure: the consumer is behind */
      if (cancelled(r)) { LeaveCriticalSection(&r->lock); free(c); fail(r, ST_CANCELLED, "cancelled"); goto done; }
      if (r->q_tail) r->q_tail->next = c; else r->q_head = c;
      r->q_tail = c;
      r->q_bytes += got;
      LeaveCriticalSection(&r->lock);
      r->total += (int64_t)got;
      notify_event(r);
      continue;
    }
    if ((int64_t)(r->body_len + got) > r->max_bytes) { fail(r, ST_TOO_LARGE, "response too large"); goto done; }
    if (!buf_append(&r->body, &r->body_len, &r->body_cap, chunk, got)) { fail(r, ST_NETWORK, "out of memory"); goto done; }
    if (deadline && GetTickCount64() > deadline) { fail(r, ST_TIMEOUT, "request timed out"); goto done; }
  }
  r->status = ST_OK;

done:
  set_stage(r, 9);
  close_handles(r);
  free(wurl); free(wmethod); free(host); free(wagent); free(wheaders);
}

static unsigned __stdcall worker(void *arg) {
  Req *r = (Req *)arg;
  perform(r);
  set_stage(r, 10);
  complete(r);
  set_stage(r, 0);
  req_unref(r);
  return 0;
}

/* ---- the shim ABI ---- */
static char *dup_n(const uint8_t *p, int n) {
  char *s = (char *)malloc((size_t)n + 1);
  if (!s) return NULL;
  if (n > 0) memcpy(s, p, (size_t)n);
  s[n] = 0;
  return s;
}

void *luna_net_windows_start(const uint8_t *method, int mlen, const uint8_t *url, int ulen,
                             const uint8_t *headers, int hlen, const uint8_t *body, int blen,
                             int has_body, int timeout_ms, int64_t max_bytes, int stream) {
  Req *r = (Req *)calloc(1, sizeof *r);
  if (!r) return NULL;
  InterlockedIncrement(&live_reqs);
  HANDLE rd = NULL, wr = NULL;
  AcquireSRWLockExclusive(&registry_lock);
  for (int i = 0; i < 64; i++) if (!registry[i]) { registry[i] = r; break; }
  ReleaseSRWLockExclusive(&registry_lock);
  if (!CreatePipe(&rd, &wr, NULL, 0)) { free(r); InterlockedDecrement(&live_reqs); return NULL; }
  r->rfd = rd; r->wfd = wr;
  r->refs = 2; /* the caller's and the worker's */
  InitializeCriticalSection(&r->lock);
  InitializeConditionVariable(&r->space);
  r->stream = stream != 0;
  r->method = dup_n(method, mlen); r->url = dup_n(url, ulen); r->header_blob = dup_n(headers, hlen);
  r->has_body = has_body;
  if (has_body && blen > 0) {
    r->req_body = (uint8_t *)malloc((size_t)blen);
    if (r->req_body) { memcpy(r->req_body, body, (size_t)blen); r->req_body_len = (size_t)blen; }
  }
  r->timeout_ms = timeout_ms;
  r->max_bytes = (max_bytes < 0 && !r->stream) ? 0 : max_bytes;
  if (!r->method || !r->url || !r->header_blob || (has_body && blen > 0 && !r->req_body)) {
    CloseHandle(r->rfd); r->rfd = NULL;
    r->refs = 1;
    req_unref(r);
    return NULL;
  }
  uintptr_t th = _beginthreadex(NULL, 0, worker, r, 0, NULL);
  if (!th) {
    fail(r, ST_NETWORK, "cannot start request thread");
    InterlockedDecrement(&r->refs); /* the worker's reference */
    complete(r);
    return r;
  }
  CloseHandle((HANDLE)th);
  return r;
}

int luna_net_windows_valid(void *h) { return h != NULL; }
void *luna_net_windows_fd(void *h) { HANDLE fd = ((Req *)h)->rfd; ((Req *)h)->rfd = NULL; return fd; }

void luna_net_windows_cancel(void *h) {
  Req *r = (Req *)h;
  InterlockedExchange(&r->cancel_flag, 1);
  EnterCriticalSection(&r->lock);
  WakeAllConditionVariable(&r->space); /* a worker parked on backpressure (under the lock: no missed wake-up) */
  LeaveCriticalSection(&r->lock);
  close_handles(r); /* aborts the call the worker is blocked in */
  /* wake the waiter now; the worker winds down on its own */
  if (r->stream) notify_event(r); else signal_done(r);
}

/* Streaming: the next event for the awaiting task. 0 nothing yet (the wake-up
 * flag is re-armed: wait on the pipe), 1 head ready (http_status and part 1
 * are valid), 2 a body chunk (part 3), 3 finished (status() is valid), 4
 * cancelled. Chunks queued before the end are delivered before 3. */
int luna_net_windows_stream_next(void *h) {
  Req *r = (Req *)h;
  int k;
  EnterCriticalSection(&r->lock);
  free(r->cur); r->cur = NULL;
  if (cancelled(r)) k = 4;
  else if (r->head_ready && !r->head_taken) { r->head_taken = 1; k = 1; }
  else if (r->q_head) {
    Chunk *c = r->q_head;
    r->q_head = c->next;
    if (!r->q_head) r->q_tail = NULL;
    r->q_bytes -= c->len;
    r->cur = c;
    WakeAllConditionVariable(&r->space);
    k = 2;
  } else if (r->done) k = 3;
  else { r->notified = 0; k = 0; }
  LeaveCriticalSection(&r->lock);
  return k;
}

void luna_net_windows_close_gate(void *h) {
  Req *r = (Req *)h;
  EnterCriticalSection(&r->lock);
  r->gate_closed = 1;
  LeaveCriticalSection(&r->lock);
}

int luna_net_windows_status(void *h) { return ((Req *)h)->status; }
int luna_net_windows_http_status(void *h) { return ((Req *)h)->http_status; }

int luna_net_windows_part_len(void *h, int part) {
  Req *r = (Req *)h;
  switch (part) {
  case 0: return (int)strlen(r->err);
  case 1: return (int)r->hdrs_len;
  case 2: return (int)r->body_len;
  case 3: return r->cur ? (int)r->cur->len : 0;
  default: return 0;
  }
}

int luna_net_windows_part_copy(void *h, int part, uint8_t *dst, int cap) {
  Req *r = (Req *)h;
  const void *src = NULL;
  int n = luna_net_windows_part_len(h, part);
  if (part == 0) src = r->err; else if (part == 1) src = r->hdrs; else if (part == 2) src = r->body; else if (part == 3 && r->cur) src = r->cur->data;
  if (n > cap) n = cap;
  if (n > 0 && src) memcpy(dst, src, (size_t)n); else n = 0;
  return n;
}

void luna_net_windows_release(void *h) { req_unref((Req *)h); }

/* Test hooks: requests not fully released, and WinHTTP handles still open. */
int luna_net_windows_live(void) { return (int)live_reqs; }
int luna_net_windows_live_handles(void) { return (int)live_handles; }
/* Test hook: describe the i-th live request ("" if none) into buf. */
int luna_net_windows_describe(int i, uint8_t *buf, int cap) {
  int n = 0;
  AcquireSRWLockShared(&registry_lock);
  Req *r = (i >= 0 && i < 64) ? registry[i] : NULL;
  if (r && cap > 0) {
    char tmp[600];
    n = snprintf(tmp, sizeof tmp, "[%s %s stage=%d refs=%ld cancel=%ld stream=%d done=%d status=%d err=%s]",
                 r->method ? r->method : "?", r->url ? r->url : "?", r->stage, (long)r->refs,
                 (long)r->cancel_flag, r->stream, r->done, r->status, r->err);
    if (n < 0) n = 0;
    if (n > cap) n = cap;
    memcpy(buf, tmp, (size_t)n);
  }
  ReleaseSRWLockShared(&registry_lock);
  return n;
}
int luna_net_windows_stage_count(int stage) { return (stage >= 0 && stage < 16) ? (int)stage_counts[stage] : 0; }
int luna_net_windows_supported(void) { return 1; }

#else /* !_WIN32: the symbols exist so every platform links; they never run */
void *luna_net_windows_start(const uint8_t *method, int mlen, const uint8_t *url, int ulen,
                             const uint8_t *headers, int hlen, const uint8_t *body, int blen,
                             int has_body, int timeout_ms, int64_t max_bytes, int stream) {
  (void)stream; (void)method; (void)mlen; (void)url; (void)ulen; (void)headers; (void)hlen; (void)body; (void)blen;
  (void)has_body; (void)timeout_ms; (void)max_bytes;
  return 0;
}
int luna_net_windows_valid(void *h) { (void)h; return 0; }
int luna_net_windows_stream_next(void *h) { (void)h; return 3; }
void *luna_net_windows_fd(void *h) { (void)h; return 0; }
void luna_net_windows_cancel(void *h) { (void)h; }
void luna_net_windows_close_gate(void *h) { (void)h; }
int luna_net_windows_status(void *h) { (void)h; return 1; }
int luna_net_windows_http_status(void *h) { (void)h; return 0; }
int luna_net_windows_part_len(void *h, int part) { (void)h; (void)part; return 0; }
int luna_net_windows_part_copy(void *h, int part, uint8_t *dst, int cap) { (void)h; (void)part; (void)dst; (void)cap; return 0; }
void luna_net_windows_release(void *h) { (void)h; }
int luna_net_windows_live(void) { return 0; }
int luna_net_windows_live_handles(void) { return 0; }
int luna_net_windows_stage_count(int stage) { (void)stage; return 0; }
int luna_net_windows_describe(int i, uint8_t *buf, int cap) { (void)i; (void)buf; (void)cap; return 0; }
int luna_net_windows_supported(void) { return 0; }
#endif
