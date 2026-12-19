/* Windows WebSocket backend: WinHTTP's synchronous WebSocket API
 * (WinHttpWebSocketCompleteUpgrade / Send / Receive / Shutdown / Close).
 *
 * Schannel TLS, the system trust store and the system proxy configuration come
 * from WinHTTP, like the HTTP backend in windows.c; no OpenSSL.
 *
 * Exports the luna_net_windows_ws_* ABI described by `WsShim` in net/native.
 * Each connection has two worker threads: the reader connects (HTTP upgrade
 * with WINHTTP_OPTION_UPGRADE_TO_WEB_SOCKET, 101 expected), then loops on
 * WinHttpWebSocketReceive; the writer drains the bounded outgoing queue with
 * WinHttpWebSocketSend (and starts the close handshake). Events reach MoonBit
 * through a bounded queue and one coalesced byte on an anonymous pipe that
 * core/async waits on, as for streaming HTTP. cancel() closes the WinHTTP
 * handles, which aborts the blocked call on either thread.
 *
 * What WinHTTP cannot do (documented in docs/networking.md):
 *  - there is no API to send a ping, so send_ping reports Unsupported;
 *  - pongs are consumed internally and never surfaced, so no Pong events;
 *  - the heartbeat is WinHTTP's own keep-alive (WINHTTP_OPTION_WEB_SOCKET_
 *    KEEPALIVE_INTERVAL, which has a floor of its own); a dead peer is not
 *    reported by it quickly. */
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
#ifndef WINHTTP_OPTION_UPGRADE_TO_WEB_SOCKET
#define WINHTTP_OPTION_UPGRADE_TO_WEB_SOCKET 114
#endif
#ifndef WINHTTP_OPTION_WEB_SOCKET_KEEPALIVE_INTERVAL
#define WINHTTP_OPTION_WEB_SOCKET_KEEPALIVE_INTERVAL 116
#endif

/* constants shared with net/native/ws.mbt */
enum { EV_OPEN = 1, EV_TEXT = 2, EV_BINARY = 3, EV_PONG = 4, EV_ERROR = 5, EV_CLOSED = 6 };
enum { ER_NETWORK = 1, ER_TLS = 2, ER_TIMEOUT = 3, ER_CANCELLED = 4, ER_HANDSHAKE = 5, ER_PROTOCOL = 6, ER_TOO_LARGE = 7, ER_UNSUPPORTED = 8, ER_URL = 9, ER_SCHEME = 10 };
enum { S_CONNECTING = 0, S_OPEN = 1, S_CLOSING = 2, S_CLOSED = 3 };

#define OUT_LIMIT ((size_t)8 * 1024 * 1024) /* queued outgoing bytes */
#define IN_HIGH ((size_t)2 * 1024 * 1024)   /* stop reading above this many unconsumed bytes */
#define IN_LOW ((size_t)512 * 1024)         /* ... and resume below this */
#define FRAME_CHUNK ((DWORD)64 * 1024)      /* outgoing messages are sent in fragments of this size */
#define RECV_CHUNK 65536
#define CLOSE_TIMEOUT_MS 5000

static volatile LONG live_ws; /* connections not yet fully released */
#define TRACE(...) do { fprintf(stderr, "[ws-trace %lu] ", (unsigned long)GetTickCount()); fprintf(stderr, __VA_ARGS__); fprintf(stderr, "\n"); fflush(stderr); } while (0) /* TEMP */

typedef struct Ev { struct Ev *next; int kind, code, flag; size_t len; uint8_t *data; } Ev;
typedef struct Out { struct Out *next; int kind; size_t len; uint8_t *data; } Out;

typedef struct Ws {
  volatile LONG refs, cancel_flag;
  CRITICAL_SECTION lock; /* guards everything below except thread-private fields */
  CONDITION_VARIABLE wcv; /* wakes the writer (send, close, cancel, terminal) */
  CONDITION_VARIABLE rcv; /* wakes the reader (the consumer drained the queue) */
  int gate_closed, notified, terminal;
  HANDLE rfd, wfd; /* event pipe: MoonBit waits on rfd */
  int state;
  Ev *ev_head, *ev_tail, *cur;
  size_t in_bytes;
  Out *out_head, *out_tail;
  size_t out_bytes;
  int close_requested, close_code, close_sent;
  uint8_t close_reason[128];
  size_t close_reason_len;
  HINTERNET session, connect, request, ws; /* closed together, once */
  /* configuration (read-only after open) */
  char *url, *headers, *protocols;
  int connect_timeout_ms, heartbeat_ms;
  int64_t max_msg;
} Ws;

static void ws_unref(Ws *w) {
  if (InterlockedDecrement(&w->refs) != 0) return;
  TRACE("free %p", (void *)w);
  if (w->wfd) CloseHandle(w->wfd);
  if (w->rfd) CloseHandle(w->rfd);
  DeleteCriticalSection(&w->lock);
  while (w->ev_head) { Ev *e = w->ev_head; w->ev_head = e->next; free(e->data); free(e); }
  if (w->cur) { free(w->cur->data); free(w->cur); }
  while (w->out_head) { Out *o = w->out_head; w->out_head = o->next; free(o->data); free(o); }
  free(w->url); free(w->headers); free(w->protocols);
  free(w);
  InterlockedDecrement(&live_ws);
}

/* Close every WinHTTP handle exactly once; safe from any thread (the swap is
 * under the lock). Aborts a call blocked on any of them. */
static void close_handles(Ws *w) {
  HINTERNET h[4];
  EnterCriticalSection(&w->lock);
  h[0] = w->ws; h[1] = w->request; h[2] = w->connect; h[3] = w->session;
  w->ws = w->request = w->connect = w->session = NULL;
  LeaveCriticalSection(&w->lock);
  for (int i = 0; i < 4; i++) if (h[i]) WinHttpCloseHandle(h[i]);
}

/* One coalesced wake-up byte for the awaiting task (call with `lock` held). */
static void notify_locked(Ws *w) {
  if (!w->gate_closed && !w->notified) {
    DWORD n = 0;
    w->notified = 1;
    WriteFile(w->wfd, "x", 1, &n, NULL);
  }
}

static void wake_all(Ws *w) {
  WakeAllConditionVariable(&w->wcv);
  WakeAllConditionVariable(&w->rcv);
}

static void push_locked(Ws *w, int kind, int code, int flag, const void *data, size_t len) {
  Ev *e = (Ev *)calloc(1, sizeof *e);
  if (!e) return;
  if (len) {
    e->data = (uint8_t *)malloc(len);
    if (!e->data) { free(e); return; }
    memcpy(e->data, data, len);
  }
  e->kind = kind; e->code = code; e->flag = flag; e->len = len;
  if (w->ev_tail) w->ev_tail->next = e; else w->ev_head = e;
  w->ev_tail = e;
  w->in_bytes += len;
  notify_locked(w);
}

static void push_event(Ws *w, int kind, const void *data, size_t len) {
  EnterCriticalSection(&w->lock);
  if (!w->terminal) push_locked(w, kind, 0, 0, data, len);
  LeaveCriticalSection(&w->lock);
}

/* The connection is over: queue `Error` (when err != 0) and `Closed` exactly once. */
static void finish(Ws *w, int err, int err_flag, const char *err_msg, int code, const char *reason, size_t rlen, int clean) {
  TRACE("finish err=%d code=%d clean=%d msg=%s", err, code, clean, err_msg ? err_msg : "");
  EnterCriticalSection(&w->lock);
  if (!w->terminal) {
    w->terminal = 1;
    w->state = S_CLOSED;
    if (err) push_locked(w, EV_ERROR, err, err_flag, err_msg, strlen(err_msg));
    push_locked(w, EV_CLOSED, code, clean, reason, rlen);
  }
  LeaveCriticalSection(&w->lock);
  wake_all(w);
}

static void finish_error(Ws *w, int err, int err_flag, const char *msg) {
  finish(w, err, err_flag, msg, 1006, "", 0, 0);
}

static int cancelled(Ws *w) { return InterlockedCompareExchange(&w->cancel_flag, 0, 0) != 0; }

static int is_terminal(Ws *w) {
  EnterCriticalSection(&w->lock);
  int t = w->terminal;
  LeaveCriticalSection(&w->lock);
  return t;
}

static wchar_t *to_wide(const char *s, int len) {
  int n = len > 0 ? MultiByteToWideChar(CP_UTF8, 0, s, len, NULL, 0) : 0;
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

/* Classify the last WinHTTP failure and finish the connection with it. */
static void fail_from_error(Ws *w, const char *what) {
  DWORD e = GetLastError();
  char text[200] = "";
  FormatMessageA(FORMAT_MESSAGE_FROM_HMODULE | FORMAT_MESSAGE_IGNORE_INSERTS, GetModuleHandleA("winhttp.dll"), e, 0, text, sizeof text, NULL);
  for (size_t i = strlen(text); i > 0 && (text[i - 1] == '\r' || text[i - 1] == '\n' || text[i - 1] == ' '); i--) text[i - 1] = 0;
  char msg[256];
  snprintf(msg, sizeof msg, "%s failed: %s (WinHTTP error %lu)", what, text[0] ? text : "unknown", (unsigned long)e);
  if (cancelled(w) || e == ERROR_WINHTTP_OPERATION_CANCELLED) finish(w, ER_CANCELLED, 0, "cancelled", 1006, "", 0, 0);
  else if (e == ERROR_WINHTTP_TIMEOUT) finish_error(w, ER_TIMEOUT, 0, msg);
  else if (is_tls_error(e)) finish_error(w, ER_TLS, 0, msg);
  else if (e == ERROR_WINHTTP_INVALID_URL) finish_error(w, ER_URL, 0, msg);
  else if (e == ERROR_WINHTTP_UNRECOGNIZED_SCHEME) finish_error(w, ER_SCHEME, 0, msg);
  else finish_error(w, ER_NETWORK, 0, msg);
}

/* Fail with a WinHTTP *return code* (the WebSocket calls return the error
 * instead of setting the last error). */
static void fail_from_code(Ws *w, const char *what, DWORD e) {
  SetLastError(e);
  fail_from_error(w, what);
}

static int utf8_valid(const uint8_t *p, size_t n) {
  if (n == 0) return 1;
  if (n > 0x7fffffff) return 0;
  return MultiByteToWideChar(CP_UTF8, MB_ERR_INVALID_CHARS, (const char *)p, (int)n, NULL, 0) > 0;
}

/* ---- the connection thread (also the reader) ---- */

static int token_in_list(const char *list, const char *tok) {
  size_t tl = strlen(tok);
  for (const char *p = list; *p;) {
    while (*p == ',' || *p == ' ') p++;
    const char *e = p;
    while (*e && *e != ',') e++;
    const char *te = e;
    while (te > p && te[-1] == ' ') te--;
    if ((size_t)(te - p) == tl && memcmp(p, tok, tl) == 0) return 1;
    p = e;
  }
  return 0;
}

/* Reader state for a message under assembly. */
typedef struct { uint8_t *p; size_t len, cap; } Buf;
static int buf_add(Buf *b, const void *d, size_t n) {
  if (b->len + n > b->cap) {
    size_t nc = b->cap ? b->cap : 4096;
    while (nc < b->len + n) nc *= 2;
    uint8_t *np = (uint8_t *)realloc(b->p, nc);
    if (!np) return 0;
    b->p = np; b->cap = nc;
  }
  if (n) memcpy(b->p + b->len, d, n);
  b->len += n;
  return 1;
}

static unsigned __stdcall writer_thread(void *arg);

/* Connect: returns 0 when the upgrade succeeded (w->ws is set, protocol filled). */
static int do_connect(Ws *w, char *protocol, size_t pcap) {
  int rc = -1;
  TRACE("connect %s", w->url);
  wchar_t *wurl = NULL, *host = NULL, *wheaders = NULL, *wagent = NULL;
  const char *agent = "luna-native-net/0.6";
  char *agent_copy = NULL, *hbuf = NULL;
  if (cancelled(w)) { finish(w, ER_CANCELLED, 0, "cancelled", 1006, "", 0, 0); return -1; }
  URL_COMPONENTS uc;
  memset(&uc, 0, sizeof uc);
  uc.dwStructSize = sizeof uc;
  uc.dwSchemeLength = (DWORD)-1; uc.dwHostNameLength = (DWORD)-1;
  uc.dwUrlPathLength = (DWORD)-1; uc.dwExtraInfoLength = (DWORD)-1;
  /* WinHTTP cracks http/https, not ws/wss: map the scheme (ws -> http, wss -> https). */
  {
    const char *u = w->url;
    char *mapped = NULL;
    if (strncmp(u, "ws://", 5) == 0) { mapped = (char *)malloc(strlen(u) + 3); if (mapped) { strcpy(mapped, "http://"); strcat(mapped, u + 5); } }
    else if (strncmp(u, "wss://", 6) == 0) { mapped = (char *)malloc(strlen(u) + 3); if (mapped) { strcpy(mapped, "https://"); strcat(mapped, u + 6); } }
    else { finish_error(w, ER_SCHEME, 0, "unsupported scheme"); goto out; }
    if (!mapped) { finish_error(w, ER_NETWORK, 0, "out of memory"); goto out; }
    wurl = to_wide(mapped, (int)strlen(mapped));
    free(mapped);
    if (!wurl) { finish_error(w, ER_NETWORK, 0, "out of memory"); goto out; }
  }
  if (!WinHttpCrackUrl(wurl, 0, 0, &uc)) { finish_error(w, ER_URL, 0, "invalid URL"); goto out; }
  host = (wchar_t *)malloc(((size_t)uc.dwHostNameLength + 1) * sizeof(wchar_t));
  if (!host) { finish_error(w, ER_NETWORK, 0, "out of memory"); goto out; }
  memcpy(host, uc.lpszHostName, (size_t)uc.dwHostNameLength * sizeof(wchar_t));
  host[uc.dwHostNameLength] = 0;
  const wchar_t *path = uc.dwUrlPathLength ? uc.lpszUrlPath : L"/"; /* includes the query */

  /* Headers: User-Agent becomes the session agent, the rest go verbatim. */
  size_t hcap = strlen(w->headers) * 2 + 16, hlen = 0;
  hbuf = (char *)malloc(hcap);
  if (!hbuf) { finish_error(w, ER_NETWORK, 0, "out of memory"); goto out; }
  for (char *p = w->headers; p && *p;) {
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
  if (w->protocols && w->protocols[0]) {
    /* grow for "Sec-WebSocket-Protocol: <list>\r\n" */
    size_t need = hlen + strlen(w->protocols) + 40;
    char *nb = (char *)realloc(hbuf, need);
    if (!nb) { finish_error(w, ER_NETWORK, 0, "out of memory"); goto out; }
    hbuf = nb;
    hlen += (size_t)sprintf(hbuf + hlen, "Sec-WebSocket-Protocol: %s\r\n", w->protocols);
  }
  wagent = to_wide(agent, (int)strlen(agent));
  wheaders = to_wide(hbuf, (int)hlen);
  if (!wagent || !wheaders) { finish_error(w, ER_NETWORK, 0, "out of memory"); goto out; }

  /* A loopback target never goes through a proxy: skip the system/WPAD lookup. */
  int loopback = _wcsicmp(host, L"localhost") == 0 || wcscmp(host, L"127.0.0.1") == 0 || wcscmp(host, L"[::1]") == 0 || wcscmp(host, L"::1") == 0;
  HINTERNET s = loopback ? WinHttpOpen(wagent, WINHTTP_ACCESS_TYPE_NO_PROXY, WINHTTP_NO_PROXY_NAME, WINHTTP_NO_PROXY_BYPASS, 0) : NULL;
  if (!s) s = WinHttpOpen(wagent, WINHTTP_ACCESS_TYPE_AUTOMATIC_PROXY, WINHTTP_NO_PROXY_NAME, WINHTTP_NO_PROXY_BYPASS, 0);
  if (!s) s = WinHttpOpen(wagent, WINHTTP_ACCESS_TYPE_DEFAULT_PROXY, WINHTTP_NO_PROXY_NAME, WINHTTP_NO_PROXY_BYPASS, 0);
  if (!s) { fail_from_error(w, "WinHttpOpen"); goto out; }
  EnterCriticalSection(&w->lock); w->session = s; LeaveCriticalSection(&w->lock);
  if (cancelled(w)) { finish(w, ER_CANCELLED, 0, "cancelled", 1006, "", 0, 0); goto out; }
  int t = w->connect_timeout_ms > 0 ? w->connect_timeout_ms : 0;
  WinHttpSetTimeouts(s, t, t, t, t);

  HINTERNET c = WinHttpConnect(s, host, uc.nPort, 0);
  if (!c) { fail_from_error(w, "WinHttpConnect"); goto out; }
  EnterCriticalSection(&w->lock); w->connect = c; LeaveCriticalSection(&w->lock);

  HINTERNET q = WinHttpOpenRequest(c, L"GET", path, NULL, WINHTTP_NO_REFERER, WINHTTP_DEFAULT_ACCEPT_TYPES,
                                   uc.nScheme == INTERNET_SCHEME_HTTPS ? WINHTTP_FLAG_SECURE : 0);
  if (!q) { fail_from_error(w, "WinHttpOpenRequest"); goto out; }
  EnterCriticalSection(&w->lock); w->request = q; LeaveCriticalSection(&w->lock);
  if (cancelled(w)) { finish(w, ER_CANCELLED, 0, "cancelled", 1006, "", 0, 0); goto out; }

  DWORD disable = WINHTTP_DISABLE_REDIRECTS | WINHTTP_DISABLE_COOKIES | WINHTTP_DISABLE_AUTHENTICATION;
  WinHttpSetOption(q, WINHTTP_OPTION_DISABLE_FEATURE, &disable, sizeof disable);
  if (!WinHttpSetOption(q, WINHTTP_OPTION_UPGRADE_TO_WEB_SOCKET, NULL, 0)) { fail_from_error(w, "WinHttpSetOption(UPGRADE_TO_WEB_SOCKET)"); goto out; }
  if (w->heartbeat_ms > 0) {
    DWORD ka = (DWORD)w->heartbeat_ms;
    WinHttpSetOption(q, WINHTTP_OPTION_WEB_SOCKET_KEEPALIVE_INTERVAL, &ka, sizeof ka); /* best effort: has a floor, Windows 8+ */
  }
  if (wheaders[0] && !WinHttpAddRequestHeaders(q, wheaders, (DWORD)-1, WINHTTP_ADDREQ_FLAG_ADD | WINHTTP_ADDREQ_FLAG_REPLACE)) { fail_from_error(w, "WinHttpAddRequestHeaders"); goto out; }

  TRACE("send request");
  if (!WinHttpSendRequest(q, WINHTTP_NO_ADDITIONAL_HEADERS, 0, WINHTTP_NO_REQUEST_DATA, 0, 0, 0)) { fail_from_error(w, "WinHttpSendRequest"); goto out; }
  TRACE("receive response");
  if (!WinHttpReceiveResponse(q, NULL)) { fail_from_error(w, "WinHttpReceiveResponse"); goto out; }

  DWORD code = 0, sz = sizeof code;
  if (!WinHttpQueryHeaders(q, WINHTTP_QUERY_STATUS_CODE | WINHTTP_QUERY_FLAG_NUMBER, WINHTTP_HEADER_NAME_BY_INDEX, &code, &sz, WINHTTP_NO_HEADER_INDEX)) { fail_from_error(w, "WinHttpQueryHeaders"); goto out; }
  if (code != 101) {
    char msg[96];
    snprintf(msg, sizeof msg, "server answered HTTP %lu instead of upgrading to WebSocket", (unsigned long)code);
    finish(w, ER_HANDSHAKE, (int)code, msg, 1006, "", 0, 0);
    goto out;
  }
  protocol[0] = 0;
  {
    wchar_t wp[256];
    DWORD wl = sizeof wp;
    if (WinHttpQueryHeaders(q, WINHTTP_QUERY_CUSTOM, L"Sec-WebSocket-Protocol", wp, &wl, WINHTTP_NO_HEADER_INDEX)) {
      int n = WideCharToMultiByte(CP_UTF8, 0, wp, -1, protocol, (int)pcap, NULL, NULL);
      if (n <= 0) protocol[0] = 0;
      if (protocol[0] && (!w->protocols || !token_in_list(w->protocols, protocol))) {
        finish_error(w, ER_PROTOCOL, 0, "server selected a subprotocol that was not offered");
        goto out;
      }
    }
  }
  TRACE("status %lu, complete upgrade", (unsigned long)code);
  HINTERNET wsh = WinHttpWebSocketCompleteUpgrade(q, 0);
  if (!wsh) { fail_from_error(w, "WinHttpWebSocketCompleteUpgrade"); goto out; }
  /* the request handle was consumed by the upgrade as far as we are concerned: close it */
  EnterCriticalSection(&w->lock);
  HINTERNET rq = w->request;
  w->request = NULL;
  w->ws = wsh;
  LeaveCriticalSection(&w->lock);
  if (rq) WinHttpCloseHandle(rq);
  { /* an open WebSocket is quiet by design: no receive/send timeout */
    DWORD zero = 0;
    WinHttpSetOption(wsh, WINHTTP_OPTION_RECEIVE_TIMEOUT, &zero, sizeof zero);
    WinHttpSetOption(wsh, WINHTTP_OPTION_SEND_TIMEOUT, &zero, sizeof zero);
  }
  rc = 0;
out:
  free(wurl); free(host); free(wheaders); free(wagent); free(hbuf); free(agent_copy);
  return rc;
}

static void reader_main(Ws *w) {
  char protocol[128];
  if (do_connect(w, protocol, sizeof protocol) != 0) return;
  HINTERNET wsh;
  EnterCriticalSection(&w->lock);
  wsh = w->ws;
  if (!w->terminal && !cancelled(w)) {
    w->state = S_OPEN;
    push_locked(w, EV_OPEN, 0, 0, protocol, strlen(protocol));
  }
  LeaveCriticalSection(&w->lock);
  if (is_terminal(w)) return;

  /* start the writer; it holds its own reference */
  InterlockedIncrement(&w->refs);
  uintptr_t th = _beginthreadex(NULL, 0, writer_thread, w, 0, NULL);
  if (!th) {
    InterlockedDecrement(&w->refs);
    finish_error(w, ER_NETWORK, 0, "cannot start WebSocket writer thread");
    return;
  }
  CloseHandle((HANDLE)th);

  Buf msg = {0};
  int msg_kind = 0; /* 0 none, EV_TEXT, EV_BINARY */
  uint8_t *chunk = (uint8_t *)malloc(RECV_CHUNK);
  if (!chunk) { finish_error(w, ER_NETWORK, 0, "out of memory"); return; }
  for (;;) {
    /* backpressure: do not read while the consumer is far behind */
    EnterCriticalSection(&w->lock);
    while (w->in_bytes >= IN_HIGH && !w->terminal && !cancelled(w))
      SleepConditionVariableCS(&w->rcv, &w->lock, INFINITE);
    int stop = w->terminal || cancelled(w);
    LeaveCriticalSection(&w->lock);
    if (stop) break;

    DWORD got = 0;
    WINHTTP_WEB_SOCKET_BUFFER_TYPE type;
    TRACE("receive");
    DWORD err = WinHttpWebSocketReceive(wsh, chunk, RECV_CHUNK, &got, &type);
    TRACE("received err=%lu type=%d got=%lu", (unsigned long)err, (int)type, (unsigned long)got);
    if (err != ERROR_SUCCESS) {
      if (is_terminal(w) || cancelled(w)) break;
      if (err == ERROR_WINHTTP_TIMEOUT) continue;
      /* the peer vanished without a close handshake */
      if (err == ERROR_WINHTTP_CONNECTION_ERROR || err == ERROR_WINHTTP_OPERATION_CANCELLED || err == ERROR_WINHTTP_INVALID_SERVER_RESPONSE)
        finish_error(w, ER_NETWORK, 0, "connection closed without a close handshake");
      else fail_from_code(w, "WinHttpWebSocketReceive", err);
      break;
    }
    if (type == WINHTTP_WEB_SOCKET_CLOSE_BUFFER_TYPE) {
      USHORT status = 0;
      DWORD rlen = 0;
      char reason[128];
      memset(reason, 0, sizeof reason);
      if (WinHttpWebSocketQueryCloseStatus(wsh, &status, reason, 123, &rlen) != ERROR_SUCCESS) { status = 1005; rlen = 0; }
      if (rlen > 123) rlen = 123;
      int already = 0;
      EnterCriticalSection(&w->lock);
      already = w->close_sent;
      w->state = S_CLOSING;
      LeaveCriticalSection(&w->lock);
      if (!already) {
        /* the server started the handshake: answer it (blocks only for the send) */
        USHORT reply = (status == 0 || status == 1005 || status == 1006) ? 1000 : status;
        WinHttpWebSocketClose(wsh, reply, NULL, 0);
      }
      finish(w, 0, 0, "", status ? status : 1005, reason, rlen, 1);
      break;
    }
    /* data */
    int kind = (type == WINHTTP_WEB_SOCKET_UTF8_MESSAGE_BUFFER_TYPE || type == WINHTTP_WEB_SOCKET_UTF8_FRAGMENT_BUFFER_TYPE) ? EV_TEXT : EV_BINARY;
    int final_frag = (type == WINHTTP_WEB_SOCKET_UTF8_MESSAGE_BUFFER_TYPE || type == WINHTTP_WEB_SOCKET_BINARY_MESSAGE_BUFFER_TYPE);
    if (msg_kind == 0) msg_kind = kind;
    if (msg.len + got > (size_t)w->max_msg) {
      /* too large: tell the peer (1009), do not wait for its answer */
      WinHttpWebSocketShutdown(wsh, 1009, (void *)"message too large", 17);
      finish_error(w, ER_TOO_LARGE, 0, "message too large");
      break;
    }
    if (!buf_add(&msg, chunk, got)) { finish_error(w, ER_NETWORK, 0, "out of memory"); break; }
    if (!final_frag) continue;
    if (msg_kind == EV_TEXT && !utf8_valid(msg.p, msg.len)) {
      WinHttpWebSocketShutdown(wsh, 1007, (void *)"invalid UTF-8", 13);
      finish_error(w, ER_PROTOCOL, 0, "text message is not valid UTF-8");
      break;
    }
    push_event(w, msg_kind, msg.p, msg.len);
    msg.len = 0;
    msg_kind = 0;
    if (msg.cap > 1024 * 1024) { free(msg.p); msg.p = NULL; msg.cap = 0; }
  }
  free(chunk);
  free(msg.p);
  TRACE("reader loop over");
}

static unsigned __stdcall reader_thread(void *arg) {
  Ws *w = (Ws *)arg;
  reader_main(w);
  TRACE("reader %p leaving", arg);
  /* whatever ended the loop, the connection is over now */
  if (!is_terminal(w)) finish_error(w, ER_NETWORK, 0, "connection closed");
  wake_all(w);
  close_handles(w);
  ws_unref(w);
  return 0;
}

/* ---- the writer ---- */
static unsigned __stdcall writer_thread(void *arg) {
  Ws *w = (Ws *)arg;
  for (;;) {
    Out *o = NULL;
    int want_close = 0, close_code = 0;
    uint8_t reason[128];
    size_t rlen = 0;
    HINTERNET wsh;
    EnterCriticalSection(&w->lock);
    while (!w->out_head && !w->close_requested && !w->terminal && !cancelled(w))
      SleepConditionVariableCS(&w->wcv, &w->lock, INFINITE);
    if (w->terminal || cancelled(w)) { LeaveCriticalSection(&w->lock); break; }
    wsh = w->ws;
    if (w->out_head) {
      o = w->out_head;
      w->out_head = o->next;
      if (!w->out_head) w->out_tail = NULL;
      w->out_bytes -= o->len;
    } else if (w->close_requested && !w->close_sent) {
      want_close = 1; close_code = w->close_code; rlen = w->close_reason_len;
      memcpy(reason, w->close_reason, rlen);
      w->close_sent = 1;
    }
    LeaveCriticalSection(&w->lock);
    if (!wsh) break;
    if (o) {
      size_t off = 0;
      DWORD err = ERROR_SUCCESS;
      do {
        size_t n = o->len - off;
        if (n > FRAME_CHUNK) n = FRAME_CHUNK;
        int last = off + n >= o->len;
        WINHTTP_WEB_SOCKET_BUFFER_TYPE t = o->kind == 1
          ? (last ? WINHTTP_WEB_SOCKET_UTF8_MESSAGE_BUFFER_TYPE : WINHTTP_WEB_SOCKET_UTF8_FRAGMENT_BUFFER_TYPE)
          : (last ? WINHTTP_WEB_SOCKET_BINARY_MESSAGE_BUFFER_TYPE : WINHTTP_WEB_SOCKET_BINARY_FRAGMENT_BUFFER_TYPE);
        err = WinHttpWebSocketSend(wsh, t, (o->data && n) ? o->data + off : NULL, (DWORD)n);
        if (err != ERROR_SUCCESS) TRACE("send kind=%d type=%d off=%zu n=%zu total=%zu err=%lu", o->kind, (int)t, off, n, o->len, (unsigned long)err);
        off += n;
      } while (err == ERROR_SUCCESS && off < o->len);
      free(o->data); free(o);
      if (err != ERROR_SUCCESS) {
        if (!is_terminal(w) && !cancelled(w)) fail_from_code(w, "WinHttpWebSocketSend", err);
        break;
      }
      continue;
    }
    if (want_close) {
      /* send our close frame without waiting; the reader sees the peer's answer */
      DWORD err = WinHttpWebSocketShutdown(wsh, (USHORT)close_code, rlen ? (void *)reason : NULL, (DWORD)rlen);
      if (err != ERROR_SUCCESS) {
        if (!is_terminal(w) && !cancelled(w)) finish(w, ER_NETWORK, 0, "could not send the close frame", 1006, "", 0, 0);
        break;
      }
      /* a peer that never answers must not hold the connection forever */
      ULONGLONG deadline = GetTickCount64() + CLOSE_TIMEOUT_MS;
      EnterCriticalSection(&w->lock);
      while (!w->terminal && !cancelled(w)) {
        ULONGLONG now = GetTickCount64();
        if (now >= deadline) break;
        SleepConditionVariableCS(&w->wcv, &w->lock, (DWORD)(deadline - now));
      }
      int done = w->terminal || cancelled(w);
      LeaveCriticalSection(&w->lock);
      if (!done) {
        finish(w, 0, 0, "", 1006, "", 0, 0); /* close timed out: not clean */
        close_handles(w);                    /* unblocks the reader */
      }
      break;
    }
  }
  ws_unref(w);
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

void *luna_net_windows_ws_open(const uint8_t *url, int ulen, const uint8_t *headers, int hlen,
                               const uint8_t *protocols, int plen, int connect_timeout_ms,
                               int64_t max_message, int heartbeat_ms) {
  TRACE("API open");
  Ws *w = (Ws *)calloc(1, sizeof *w);
  if (!w) return NULL;
  InterlockedIncrement(&live_ws);
  HANDLE rd = NULL, wr = NULL;
  if (!CreatePipe(&rd, &wr, NULL, 0)) { free(w); InterlockedDecrement(&live_ws); return NULL; }
  w->rfd = rd; w->wfd = wr;
  w->refs = 2; /* the caller's and the reader thread's */
  InitializeCriticalSection(&w->lock);
  InitializeConditionVariable(&w->wcv);
  InitializeConditionVariable(&w->rcv);
  w->url = dup_n(url, ulen); w->headers = dup_n(headers, hlen); w->protocols = dup_n(protocols, plen);
  w->connect_timeout_ms = connect_timeout_ms;
  w->heartbeat_ms = heartbeat_ms;
  w->max_msg = max_message > 0 ? max_message : (int64_t)16 * 1024 * 1024;
  w->state = S_CONNECTING;
  if (!w->url || !w->headers || !w->protocols) {
    w->refs = 1;
    ws_unref(w);
    return NULL;
  }
  uintptr_t th = _beginthreadex(NULL, 0, reader_thread, w, 0, NULL);
  if (!th) {
    finish_error(w, ER_NETWORK, 0, "cannot start WebSocket thread");
    InterlockedDecrement(&w->refs); /* the reader's reference */
    return w;
  }
  CloseHandle((HANDLE)th);
  return w;
}

void luna_net_windows_ws_trace(const uint8_t *msg, int len) { TRACE("TEST %.*s", len, (const char *)msg); }
int luna_net_windows_ws_valid(void *h) { return h != NULL; }
void *luna_net_windows_ws_fd(void *h) { HANDLE fd = ((Ws *)h)->rfd; ((Ws *)h)->rfd = NULL; return fd; }

/* WinHttpCloseHandle may wait for the call that is blocked on the handle to
 * unwind, so it never runs on the caller's thread (the UI / async loop): a
 * short-lived thread, holding its own reference, closes the handles. */
static unsigned __stdcall closer_thread(void *arg) {
  Ws *w = (Ws *)arg;
  TRACE("closer %p start", arg);
  close_handles(w);
  TRACE("closer %p done", arg);
  ws_unref(w);
  return 0;
}

void luna_net_windows_ws_cancel(void *h) {
  Ws *w = (Ws *)h;
  TRACE("API cancel %p", h);
  InterlockedExchange(&w->cancel_flag, 1);
  finish(w, ER_CANCELLED, 0, "cancelled", 1006, "", 0, 0);
  wake_all(w);
  InterlockedIncrement(&w->refs);
  uintptr_t th = _beginthreadex(NULL, 0, closer_thread, w, 0, NULL);
  if (th) CloseHandle((HANDLE)th);
  else { InterlockedDecrement(&w->refs); close_handles(w); }
}

void luna_net_windows_ws_close_gate(void *h) {
  Ws *w = (Ws *)h;
  TRACE("API close_gate %p", h);
  EnterCriticalSection(&w->lock);
  w->gate_closed = 1;
  LeaveCriticalSection(&w->lock);
}

int luna_net_windows_ws_next(void *h) {
  Ws *w = (Ws *)h;
  int k = 0;
  EnterCriticalSection(&w->lock);
  if (w->cur) { free(w->cur->data); free(w->cur); w->cur = NULL; }
  if (w->ev_head) {
    Ev *e = w->ev_head;
    w->ev_head = e->next;
    if (!w->ev_head) w->ev_tail = NULL;
    w->in_bytes -= e->len;
    w->cur = e;
    k = e->kind;
    if (w->in_bytes < IN_LOW) WakeAllConditionVariable(&w->rcv);
  } else {
    w->notified = 0;
  }
  LeaveCriticalSection(&w->lock);
  return k;
}

int luna_net_windows_ws_event_code(void *h) { Ws *w = (Ws *)h; return w->cur ? w->cur->code : 0; }
int luna_net_windows_ws_event_flag(void *h) { Ws *w = (Ws *)h; return w->cur ? w->cur->flag : 0; }
int luna_net_windows_ws_part_len(void *h) { Ws *w = (Ws *)h; return w->cur ? (int)w->cur->len : 0; }
int luna_net_windows_ws_part_copy(void *h, uint8_t *dst, int cap) {
  Ws *w = (Ws *)h;
  if (!w->cur || !w->cur->data) return 0;
  int n = (int)w->cur->len;
  if (n > cap) n = cap;
  memcpy(dst, w->cur->data, (size_t)n);
  return n;
}

int luna_net_windows_ws_send(void *h, int kind, const uint8_t *data, int len) {
  Ws *w = (Ws *)h;
  if (kind == 3) return 3; /* WinHTTP has no way to send a ping */
  Out *o = (Out *)calloc(1, sizeof *o);
  if (!o) return 1;
  if (len > 0) { o->data = (uint8_t *)malloc((size_t)len); if (!o->data) { free(o); return 1; } memcpy(o->data, data, (size_t)len); }
  o->kind = kind; o->len = (size_t)(len > 0 ? len : 0);
  EnterCriticalSection(&w->lock);
  if (w->state != S_OPEN || w->close_requested || w->terminal) { LeaveCriticalSection(&w->lock); free(o->data); free(o); return 2; }
  if (w->out_bytes > 0 && w->out_bytes + o->len > OUT_LIMIT) { LeaveCriticalSection(&w->lock); free(o->data); free(o); return 1; }
  if (w->out_tail) w->out_tail->next = o; else w->out_head = o;
  w->out_tail = o;
  w->out_bytes += o->len;
  LeaveCriticalSection(&w->lock);
  WakeAllConditionVariable(&w->wcv);
  return 0;
}

int luna_net_windows_ws_close(void *h, int code, const uint8_t *reason, int rlen) {
  Ws *w = (Ws *)h;
  EnterCriticalSection(&w->lock);
  if (w->state != S_OPEN || w->close_requested || w->terminal) { LeaveCriticalSection(&w->lock); return 2; }
  w->close_requested = 1;
  w->close_code = code;
  w->close_reason_len = rlen > 123 ? 123 : (size_t)(rlen < 0 ? 0 : rlen);
  if (w->close_reason_len) memcpy(w->close_reason, reason, w->close_reason_len);
  w->state = S_CLOSING;
  LeaveCriticalSection(&w->lock);
  WakeAllConditionVariable(&w->wcv);
  return 0;
}

int luna_net_windows_ws_state(void *h) {
  Ws *w = (Ws *)h;
  EnterCriticalSection(&w->lock);
  int s = w->state;
  LeaveCriticalSection(&w->lock);
  return s;
}

void luna_net_windows_ws_release(void *h) { TRACE("API release %p", h); ws_unref((Ws *)h); }
int luna_net_windows_ws_live(void) { return (int)live_ws; }
int luna_net_windows_ws_supported(void) { return 1; }

#else /* !_WIN32: the symbols exist so every platform links; they never run */
void *luna_net_windows_ws_open(const uint8_t *url, int ulen, const uint8_t *headers, int hlen,
                               const uint8_t *protocols, int plen, int connect_timeout_ms,
                               int64_t max_message, int heartbeat_ms) {
  (void)url; (void)ulen; (void)headers; (void)hlen; (void)protocols; (void)plen;
  (void)connect_timeout_ms; (void)max_message; (void)heartbeat_ms;
  return 0;
}
void luna_net_windows_ws_trace(const uint8_t *msg, int len) { (void)msg; (void)len; }
int luna_net_windows_ws_valid(void *h) { (void)h; return 0; }
void *luna_net_windows_ws_fd(void *h) { (void)h; return 0; }
void luna_net_windows_ws_cancel(void *h) { (void)h; }
void luna_net_windows_ws_close_gate(void *h) { (void)h; }
int luna_net_windows_ws_next(void *h) { (void)h; return 0; }
int luna_net_windows_ws_event_code(void *h) { (void)h; return 0; }
int luna_net_windows_ws_event_flag(void *h) { (void)h; return 0; }
int luna_net_windows_ws_part_len(void *h) { (void)h; return 0; }
int luna_net_windows_ws_part_copy(void *h, uint8_t *dst, int cap) { (void)h; (void)dst; (void)cap; return 0; }
int luna_net_windows_ws_send(void *h, int kind, const uint8_t *data, int len) { (void)h; (void)kind; (void)data; (void)len; return 2; }
int luna_net_windows_ws_close(void *h, int code, const uint8_t *reason, int rlen) { (void)h; (void)code; (void)reason; (void)rlen; return 2; }
int luna_net_windows_ws_state(void *h) { (void)h; return 3; }
void luna_net_windows_ws_release(void *h) { (void)h; }
int luna_net_windows_ws_live(void) { return 0; }
int luna_net_windows_ws_supported(void) { return 0; }
#endif
