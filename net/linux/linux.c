/* Linux HTTP/HTTPS backend: libcurl, loaded at run time.
 *
 * Exports the luna_net_linux_* shim ABI described by `Shim` in net/native.
 * libcurl is opened with dlopen("libcurl.so.4") (runtime package `libcurl4`,
 * which every desktop Ubuntu/Debian/Fedora has), so building needs no curl
 * development files and an app without libcurl only fails when it makes a
 * request. TLS and proxy settings come from libcurl's system configuration
 * (the distribution CA bundle, http_proxy/https_proxy/no_proxy).
 *
 * Every request runs on its own detached pthread with a private curl_multi
 * handle, one hop only: CURLOPT_FOLLOWLOCATION is off, so the portable
 * redirect policy in MoonBit sees every 3xx. Completion is one byte written
 * to a pipe the MoonBit side waits on through core/async; cancel aborts the
 * transfer through curl_multi_wakeup and signals the same pipe immediately.
 *
 * Streaming mode (start(..., stream=1)): the worker pushes the response head
 * and each body chunk into a bounded queue as libcurl delivers them (the
 * write callback blocks while the queue is full: backpressure) and wakes the
 * pipe once per burst (`notified` coalesces wake-ups); the awaiting task
 * drains it with luna_net_linux_stream_next. In this mode timeout_ms is an
 * idle timeout, not a whole-transfer limit. */
#define _GNU_SOURCE
#include <stdint.h>

#ifdef __linux__
#include <dlfcn.h>
#include <errno.h>
#include <fcntl.h>
#include <pthread.h>
#include <stdatomic.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <unistd.h>

/* ---- the slice of the libcurl ABI we use (stable since 7.x) ---- */
typedef void CURL;
typedef void CURLM;
struct curl_slist;
typedef struct { int fd; short events; short revents; } curl_waitfd;
typedef struct { int msg; CURL *easy; union { void *whatever; int result; } data; } CURLMsg;
enum {
  K_CURLE_OK = 0, K_CURLE_UNSUPPORTED_PROTOCOL = 1, K_CURLE_URL_MALFORMAT = 3,
  K_CURLE_WRITE_ERROR = 23, K_CURLE_OPERATION_TIMEDOUT = 28,
  K_CURLE_SSL_CONNECT_ERROR = 35, K_CURLE_PEER_FAILED_VERIFICATION = 51,
  K_CURLE_SSL_ENGINE_NOTFOUND = 53, K_CURLE_SSL_ENGINE_SETFAILED = 54,
  K_CURLE_ABORTED_BY_CALLBACK = 42, K_CURLE_SSL_CERTPROBLEM = 58,
  K_CURLE_SSL_CIPHER = 59, K_CURLE_SSL_PEER_CERTIFICATE = 60,
  K_CURLE_USE_SSL_FAILED = 64, K_CURLE_SSL_CACERT_BADFILE = 77,
  K_CURLE_SSL_CRL_BADFILE = 82, K_CURLE_SSL_ISSUER_ERROR = 83,
  K_CURLE_SSL_PINNEDPUBKEYNOTMATCH = 90, K_CURLE_SSL_INVALIDCERTSTATUS = 91,
  K_CURLMSG_DONE = 1, K_CURL_WAIT_POLLIN = 1
};
enum {
  K_OPT_WRITEDATA = 10001, K_OPT_URL = 10002, K_OPT_POSTFIELDS = 10015,
  K_OPT_HTTPHEADER = 10023, K_OPT_CUSTOMREQUEST = 10036,
  K_OPT_HEADERDATA = 10029, K_OPT_ERRORBUFFER = 10010,
  K_OPT_ACCEPT_ENCODING = 10102, K_OPT_WRITEFUNCTION = 20011,
  K_OPT_HEADERFUNCTION = 20079, K_OPT_NOBODY = 44, K_OPT_POST = 47,
  K_OPT_FOLLOWLOCATION = 52, K_OPT_NOSIGNAL = 99, K_OPT_HTTPGET = 80,
  K_OPT_SSL_VERIFYPEER = 64, K_OPT_SSL_VERIFYHOST = 81,
  K_OPT_TIMEOUT_MS = 155, K_OPT_CONNECTTIMEOUT_MS = 156,
  K_OPT_PROTOCOLS = 181, K_OPT_SUPPRESS_CONNECT_HEADERS = 265, K_OPT_POSTFIELDSIZE_LARGE = 30120,
  K_INFO_RESPONSE_CODE = 0x200002
};

typedef struct {
  void *lib;
  int (*global_init)(long);
  CURL *(*easy_init)(void);
  int (*easy_setopt)(CURL *, int, ...);
  int (*easy_getinfo)(CURL *, int, ...);
  void (*easy_cleanup)(CURL *);
  const char *(*easy_strerror)(int);
  struct curl_slist *(*slist_append)(struct curl_slist *, const char *);
  void (*slist_free_all)(struct curl_slist *);
  CURLM *(*multi_init)(void);
  int (*multi_add_handle)(CURLM *, CURL *);
  int (*multi_remove_handle)(CURLM *, CURL *);
  int (*multi_perform)(CURLM *, int *);
  int (*multi_poll)(CURLM *, curl_waitfd *, unsigned, int, int *);
  int (*multi_wakeup)(CURLM *); /* optional (curl >= 7.68) */
  CURLMsg *(*multi_info_read)(CURLM *, int *);
  int (*multi_cleanup)(CURLM *);
} Curl;

static Curl curl;
static pthread_once_t curl_once = PTHREAD_ONCE_INIT;
static int curl_ok;

static void load_curl(void) {
  static const char *names[] = {"libcurl.so.4", "libcurl-gnutls.so.4", "libcurl.so", NULL};
  void *h = NULL;
  for (int i = 0; names[i] && !h; i++) h = dlopen(names[i], RTLD_NOW | RTLD_LOCAL);
  if (!h) return;
#define SYM(field, name) if (!(*(void **)&curl.field = dlsym(h, name))) return
  SYM(global_init, "curl_global_init"); SYM(easy_init, "curl_easy_init");
  SYM(easy_setopt, "curl_easy_setopt"); SYM(easy_getinfo, "curl_easy_getinfo");
  SYM(easy_cleanup, "curl_easy_cleanup"); SYM(easy_strerror, "curl_easy_strerror");
  SYM(slist_append, "curl_slist_append"); SYM(slist_free_all, "curl_slist_free_all");
  SYM(multi_init, "curl_multi_init"); SYM(multi_add_handle, "curl_multi_add_handle");
  SYM(multi_remove_handle, "curl_multi_remove_handle"); SYM(multi_perform, "curl_multi_perform");
  SYM(multi_poll, "curl_multi_poll"); SYM(multi_info_read, "curl_multi_info_read");
  SYM(multi_cleanup, "curl_multi_cleanup");
#undef SYM
  *(void **)&curl.multi_wakeup = dlsym(h, "curl_multi_wakeup");
  curl.lib = h;
  if (curl.global_init(3L) != 0) return;
  curl_ok = 1;
}

/* ---- request state ---- */
enum { ST_OK = 0, ST_NETWORK = 1, ST_TLS = 2, ST_TIMEOUT = 3, ST_CANCELLED = 4, ST_TOO_LARGE = 5, ST_URL = 6, ST_SCHEME = 7 };

static atomic_int live_reqs; /* requests started and not yet fully released */

#define STREAM_QUEUE_HIGH ((size_t)256 * 1024) /* backpressure: the worker waits above this */

typedef struct Chunk { struct Chunk *next; size_t len; uint8_t data[]; } Chunk;

typedef struct Req {
  atomic_int refs;
  atomic_int cancel_flag;
  pthread_mutex_t lock; /* guards signaled, gate_closed, wfd writes and multi */
  int signaled, gate_closed;
  int rfd, wfd;
  CURLM *multi;
  char *method, *url, *header_blob;
  uint8_t *req_body;
  size_t req_body_len;
  int has_body;
  int timeout_ms;
  int64_t max_bytes; /* < 0: unlimited (streaming only) */
  /* streaming state, all guarded by `lock` */
  int stream, head_ready, head_taken, done, notified;
  Chunk *q_head, *q_tail, *cur; /* `cur` is the chunk handed to the awaiting task */
  size_t q_bytes;
  pthread_cond_t space;
  int64_t total, last_activity_ms; /* worker thread only */
  /* results (valid once signaled by the worker) */
  int status, http_status, too_large;
  char err[256];
  uint8_t *body; size_t body_len, body_cap;
  uint8_t *hdrs; size_t hdrs_len, hdrs_cap;
} Req;

static void req_unref(Req *r) {
  if (atomic_fetch_sub(&r->refs, 1) != 1) return;
  if (r->wfd >= 0) close(r->wfd);
  pthread_mutex_destroy(&r->lock);
  pthread_cond_destroy(&r->space);
  while (r->q_head) { Chunk *c = r->q_head; r->q_head = c->next; free(c); }
  free(r->cur);
  free(r->method); free(r->url); free(r->header_blob); free(r->req_body);
  free(r->body); free(r->hdrs);
  free(r);
  atomic_fetch_sub(&live_reqs, 1);
}

/* Write the completion byte once, unless the gate is closed. */
static void signal_done(Req *r) {
  pthread_mutex_lock(&r->lock);
  if (!r->signaled && !r->gate_closed) {
    r->signaled = 1;
    char c = 'x';
    ssize_t n;
    do { n = write(r->wfd, &c, 1); } while (n < 0 && errno == EINTR);
  }
  pthread_mutex_unlock(&r->lock);
}

/* Streaming: write one wake-up byte unless one is already pending. The
 * awaiting task clears `notified` (in stream_next) only after draining. */
static void notify_event(Req *r) {
  pthread_mutex_lock(&r->lock);
  if (!r->gate_closed && !r->notified) {
    r->notified = 1;
    char c = 'x';
    ssize_t n;
    do { n = write(r->wfd, &c, 1); } while (n < 0 && errno == EINTR);
  }
  pthread_mutex_unlock(&r->lock);
}

/* The transfer is over (status/err are set): wake the awaiting task. */
static void complete(Req *r) {
  if (r->stream) {
    pthread_mutex_lock(&r->lock);
    r->done = 1;
    pthread_mutex_unlock(&r->lock);
    notify_event(r);
  } else {
    signal_done(r);
  }
}

static int64_t now_ms(void) {
  struct timespec ts;
  clock_gettime(CLOCK_MONOTONIC, &ts);
  return (int64_t)ts.tv_sec * 1000 + ts.tv_nsec / 1000000;
}

static int buf_append(uint8_t **buf, size_t *len, size_t *cap, const void *data, size_t n) {
  if (*len + n > *cap) {
    size_t ncap = *cap ? *cap : 4096;
    while (ncap < *len + n) ncap *= 2;
    uint8_t *nb = realloc(*buf, ncap);
    if (!nb) return 0;
    *buf = nb; *cap = ncap;
  }
  memcpy(*buf + *len, data, n);
  *len += n;
  return 1;
}

static size_t on_body(char *p, size_t size, size_t nmemb, void *ud) {
  Req *r = ud;
  size_t n = size * nmemb;
  if (atomic_load(&r->cancel_flag)) return 0;
  if (r->stream) {
    if (r->max_bytes >= 0 && r->total + (int64_t)n > r->max_bytes) { r->too_large = 1; return 0; }
    Chunk *c = malloc(sizeof *c + n);
    if (!c) return 0;
    c->next = NULL; c->len = n;
    memcpy(c->data, p, n);
    pthread_mutex_lock(&r->lock);
    while (r->q_bytes >= STREAM_QUEUE_HIGH && !atomic_load(&r->cancel_flag))
      pthread_cond_wait(&r->space, &r->lock); /* backpressure: the consumer is behind */
    if (atomic_load(&r->cancel_flag)) { pthread_mutex_unlock(&r->lock); free(c); return 0; }
    if (r->q_tail) r->q_tail->next = c; else r->q_head = c;
    r->q_tail = c;
    r->q_bytes += n;
    pthread_mutex_unlock(&r->lock);
    r->total += (int64_t)n;
    r->last_activity_ms = now_ms();
    notify_event(r);
    return n;
  }
  if ((int64_t)(r->body_len + n) > r->max_bytes) { r->too_large = 1; return 0; }
  return buf_append(&r->body, &r->body_len, &r->body_cap, p, n) ? n : 0;
}

/* One call per header line, including the status line of every 1xx and of the
 * final response: a new "HTTP/" line restarts the header list. */
static size_t on_header(char *p, size_t size, size_t nmemb, void *ud) {
  Req *r = ud;
  size_t n = size * nmemb, end = n;
  while (end > 0 && (p[end - 1] == '\r' || p[end - 1] == '\n')) end--;
  if (r->stream) {
    r->last_activity_ms = now_ms();
    if (r->head_ready) return n; /* trailers: the head was already handed over */
    if (end == 0) { /* blank line: the head of a final (non-1xx) response is complete */
      if (r->http_status >= 200) {
        pthread_mutex_lock(&r->lock);
        r->head_ready = 1;
        pthread_mutex_unlock(&r->lock);
        notify_event(r);
      }
      return n;
    }
  }
  if (end >= 5 && memcmp(p, "HTTP/", 5) == 0) {
    r->hdrs_len = 0;
    if (r->stream) { /* "HTTP/1.1 200 OK" */
      char *sp = memchr(p, ' ', end);
      r->http_status = sp ? atoi(sp + 1) : 0;
    }
    return n;
  }
  char *colon = memchr(p, ':', end);
  if (!colon) return n; /* blank line or malformed */
  size_t nlen = (size_t)(colon - p);
  char *v = colon + 1, *ve = p + end;
  while (v < ve && (*v == ' ' || *v == '\t')) v++;
  if (!buf_append(&r->hdrs, &r->hdrs_len, &r->hdrs_cap, p, nlen) ||
      !buf_append(&r->hdrs, &r->hdrs_len, &r->hdrs_cap, "\n", 1) ||
      !buf_append(&r->hdrs, &r->hdrs_len, &r->hdrs_cap, v, (size_t)(ve - v)) ||
      !buf_append(&r->hdrs, &r->hdrs_len, &r->hdrs_cap, "\n", 1)) return 0;
  return n;
}

static int is_tls_error(int code) {
  switch (code) {
  case K_CURLE_SSL_CONNECT_ERROR: case K_CURLE_PEER_FAILED_VERIFICATION:
  case K_CURLE_SSL_ENGINE_NOTFOUND: case K_CURLE_SSL_ENGINE_SETFAILED:
  case K_CURLE_SSL_CERTPROBLEM: case K_CURLE_SSL_CIPHER: case K_CURLE_SSL_PEER_CERTIFICATE:
  case K_CURLE_USE_SSL_FAILED: case K_CURLE_SSL_CACERT_BADFILE: case K_CURLE_SSL_CRL_BADFILE:
  case K_CURLE_SSL_ISSUER_ERROR: case K_CURLE_SSL_PINNEDPUBKEYNOTMATCH:
  case K_CURLE_SSL_INVALIDCERTSTATUS: return 1;
  default: return 0;
  }
}

static void fail(Req *r, int status, const char *msg) {
  r->status = status;
  snprintf(r->err, sizeof r->err, "%s", msg);
}

static void perform(Req *r) {
  if (!curl_ok) { fail(r, ST_NETWORK, "libcurl.so.4 is not available (install the libcurl4 package)"); return; }
  if (atomic_load(&r->cancel_flag)) { fail(r, ST_CANCELLED, "cancelled"); return; }
  CURL *e = curl.easy_init();
  CURLM *m = curl.multi_init();
  struct curl_slist *hl = NULL;
  char errbuf[256] = "";
  if (!e || !m) { fail(r, ST_NETWORK, "cannot create curl handle"); goto done; }
  int is_head = strcmp(r->method, "HEAD") == 0, is_get = strcmp(r->method, "GET") == 0;
  int is_post = strcmp(r->method, "POST") == 0;
  curl.easy_setopt(e, K_OPT_URL, r->url);
  curl.easy_setopt(e, K_OPT_PROTOCOLS, 3L); /* http | https */
  curl.easy_setopt(e, K_OPT_FOLLOWLOCATION, 0L);
  curl.easy_setopt(e, K_OPT_NOSIGNAL, 1L);
  curl.easy_setopt(e, K_OPT_SSL_VERIFYPEER, 1L);
  curl.easy_setopt(e, K_OPT_SSL_VERIFYHOST, 2L);
  curl.easy_setopt(e, K_OPT_ACCEPT_ENCODING, "");
  curl.easy_setopt(e, K_OPT_ERRORBUFFER, errbuf);
  curl.easy_setopt(e, K_OPT_WRITEFUNCTION, (void *)on_body);
  curl.easy_setopt(e, K_OPT_WRITEDATA, r);
  curl.easy_setopt(e, K_OPT_HEADERFUNCTION, (void *)on_header);
  curl.easy_setopt(e, K_OPT_HEADERDATA, r);
  if (r->timeout_ms > 0) {
    /* a stream is bounded by silence (checked below), not by total time */
    if (!r->stream) curl.easy_setopt(e, K_OPT_TIMEOUT_MS, (long)r->timeout_ms);
    curl.easy_setopt(e, K_OPT_CONNECTTIMEOUT_MS, (long)r->timeout_ms);
  }
  if (r->stream) curl.easy_setopt(e, K_OPT_SUPPRESS_CONNECT_HEADERS, 1L);
  if (is_head) {
    curl.easy_setopt(e, K_OPT_NOBODY, 1L);
  } else if (r->has_body || is_post) {
    curl.easy_setopt(e, K_OPT_POST, 1L);
    curl.easy_setopt(e, K_OPT_POSTFIELDS, r->req_body ? (void *)r->req_body : (void *)"");
    curl.easy_setopt(e, K_OPT_POSTFIELDSIZE_LARGE, (int64_t)r->req_body_len);
    if (!is_post) curl.easy_setopt(e, K_OPT_CUSTOMREQUEST, r->method);
  } else if (is_get) {
    curl.easy_setopt(e, K_OPT_HTTPGET, 1L);
  } else {
    curl.easy_setopt(e, K_OPT_CUSTOMREQUEST, r->method);
  }
  int has_ct = 0;
  for (char *p = r->header_blob; p && *p;) {
    char *nl = strchr(p, '\n');
    if (!nl) break;
    char *vend = strchr(nl + 1, '\n');
    if (!vend) break;
    size_t nlen = (size_t)(nl - p), vlen = (size_t)(vend - nl - 1);
    char *line = malloc(nlen + vlen + 3);
    if (!line) { fail(r, ST_NETWORK, "out of memory"); goto done; }
    memcpy(line, p, nlen); line[nlen] = ':'; line[nlen + 1] = ' ';
    memcpy(line + nlen + 2, nl + 1, vlen); line[nlen + 2 + vlen] = 0;
    if (nlen == 12 && strncasecmp(p, "content-type", 12) == 0) has_ct = 1;
    struct curl_slist *nh = curl.slist_append(hl, line);
    free(line);
    if (!nh) { fail(r, ST_NETWORK, "out of memory"); goto done; }
    hl = nh;
    p = vend + 1;
  }
  /* No implicit Expect: 100-continue (a hop waits for the final answer) and no
   * implicit form-urlencoded Content-Type: a request carries what it names. */
  hl = curl.slist_append(hl, "Expect:");
  if (!has_ct && (r->has_body || is_post)) hl = curl.slist_append(hl, "Content-Type:");
  if (hl) curl.easy_setopt(e, K_OPT_HTTPHEADER, hl);

  pthread_mutex_lock(&r->lock);
  r->multi = m;
  pthread_mutex_unlock(&r->lock);
  curl.multi_add_handle(m, e);
  int running = 1, aborted = 0, timed_out = 0, result = K_CURLE_OK;
  r->last_activity_ms = now_ms();
  while (running) {
    curl.multi_perform(m, &running);
    if (!running) break;
    if (atomic_load(&r->cancel_flag)) { aborted = 1; break; }
    if (r->stream && r->timeout_ms > 0 && now_ms() - r->last_activity_ms > r->timeout_ms) { timed_out = 1; break; }
    curl.multi_poll(m, NULL, 0, 100, NULL); /* 100 ms is only the fallback; wakeup is immediate */
  }
  if (!aborted) {
    int left = 0;
    CURLMsg *msg;
    while ((msg = curl.multi_info_read(m, &left)) != NULL)
      if (msg->msg == K_CURLMSG_DONE && msg->easy == e) result = msg->data.result;
  }
  pthread_mutex_lock(&r->lock);
  r->multi = NULL;
  pthread_mutex_unlock(&r->lock);
  curl.multi_remove_handle(m, e);
  if (aborted) { fail(r, ST_CANCELLED, "cancelled"); goto done; }
  if (timed_out) { fail(r, ST_TIMEOUT, "stream idle timeout"); goto done; }
  if (result == K_CURLE_OK) {
    long code = 0;
    curl.easy_getinfo(e, K_INFO_RESPONSE_CODE, &code);
    if (!r->stream) r->http_status = (int)code; /* a stream took it from the status line */
    r->status = ST_OK;
  } else if (atomic_load(&r->cancel_flag) || result == K_CURLE_ABORTED_BY_CALLBACK) {
    fail(r, ST_CANCELLED, "cancelled");
  } else if (r->too_large) {
    fail(r, ST_TOO_LARGE, "response too large");
  } else {
    const char *why = errbuf[0] ? errbuf : curl.easy_strerror(result);
    int st = ST_NETWORK;
    if (result == K_CURLE_OPERATION_TIMEDOUT) st = ST_TIMEOUT;
    else if (is_tls_error(result)) st = ST_TLS;
    else if (result == K_CURLE_URL_MALFORMAT) st = ST_URL;
    else if (result == K_CURLE_UNSUPPORTED_PROTOCOL) st = ST_SCHEME;
    fail(r, st, why);
  }
done:
  if (hl) curl.slist_free_all(hl);
  if (m) curl.multi_cleanup(m);
  if (e) curl.easy_cleanup(e);
}

static void *worker(void *arg) {
  Req *r = arg;
  perform(r);
  complete(r);
  req_unref(r);
  return NULL;
}

/* ---- the shim ABI ---- */
static char *dup_n(const uint8_t *p, int n) {
  char *s = malloc((size_t)n + 1);
  if (!s) return NULL;
  if (n > 0) memcpy(s, p, (size_t)n);
  s[n] = 0;
  return s;
}

void *luna_net_linux_start(const uint8_t *method, int mlen, const uint8_t *url, int ulen,
                           const uint8_t *headers, int hlen, const uint8_t *body, int blen,
                           int has_body, int timeout_ms, int64_t max_bytes, int stream) {
  pthread_once(&curl_once, load_curl);
  Req *r = calloc(1, sizeof *r);
  if (!r) return NULL;
  atomic_fetch_add(&live_reqs, 1);
  int fds[2];
  if (pipe(fds) != 0) { free(r); atomic_fetch_sub(&live_reqs, 1); return NULL; }
  fcntl(fds[0], F_SETFD, FD_CLOEXEC); fcntl(fds[1], F_SETFD, FD_CLOEXEC);
  fcntl(fds[0], F_SETFL, fcntl(fds[0], F_GETFL) | O_NONBLOCK);
  r->rfd = fds[0]; r->wfd = fds[1];
  atomic_init(&r->refs, 2); /* the caller's and the worker's */
  atomic_init(&r->cancel_flag, 0);
  pthread_mutex_init(&r->lock, NULL);
  pthread_cond_init(&r->space, NULL);
  r->stream = stream != 0;
  r->method = dup_n(method, mlen); r->url = dup_n(url, ulen); r->header_blob = dup_n(headers, hlen);
  r->has_body = has_body;
  if (has_body && blen > 0) {
    r->req_body = malloc((size_t)blen);
    if (r->req_body) { memcpy(r->req_body, body, (size_t)blen); r->req_body_len = (size_t)blen; }
  }
  r->timeout_ms = timeout_ms;
  r->max_bytes = (max_bytes < 0 && !r->stream) ? 0 : max_bytes;
  if (!r->method || !r->url || !r->header_blob || (has_body && blen > 0 && !r->req_body)) {
    close(r->rfd); r->rfd = -1;
    atomic_store(&r->refs, 1);
    req_unref(r);
    return NULL;
  }
  pthread_t th;
  pthread_attr_t attr;
  pthread_attr_init(&attr);
  pthread_attr_setdetachstate(&attr, PTHREAD_CREATE_DETACHED);
  if (pthread_create(&th, &attr, worker, r) != 0) {
    pthread_attr_destroy(&attr);
    fail(r, ST_NETWORK, "cannot start request thread");
    atomic_fetch_sub(&r->refs, 1); /* the worker's reference */
    complete(r);
    return r;
  }
  pthread_attr_destroy(&attr);
  return r;
}

int luna_net_linux_valid(void *h) { return h != NULL; }
int luna_net_linux_fd(void *h) { int fd = ((Req *)h)->rfd; ((Req *)h)->rfd = -1; return fd; }

void luna_net_linux_cancel(void *h) {
  Req *r = h;
  atomic_store(&r->cancel_flag, 1);
  pthread_mutex_lock(&r->lock);
  pthread_cond_broadcast(&r->space); /* a write callback parked on backpressure */
  if (r->multi && curl.multi_wakeup) curl.multi_wakeup(r->multi);
  pthread_mutex_unlock(&r->lock);
  if (r->stream) notify_event(r); else signal_done(r); /* wake the waiter now; the worker winds down on its own */
}

/* Streaming: the next event for the awaiting task. 0 nothing yet (the wake-up
 * flag is re-armed: wait on the pipe), 1 head ready (http_status and part 1
 * are valid), 2 a body chunk (part 3), 3 finished (status() is valid), 4
 * cancelled. Chunks queued before the end are delivered before 3. */
int luna_net_linux_stream_next(void *h) {
  Req *r = h;
  int k;
  pthread_mutex_lock(&r->lock);
  free(r->cur); r->cur = NULL;
  if (atomic_load(&r->cancel_flag)) k = 4;
  else if (r->head_ready && !r->head_taken) { r->head_taken = 1; k = 1; }
  else if (r->q_head) {
    Chunk *c = r->q_head;
    r->q_head = c->next;
    if (!r->q_head) r->q_tail = NULL;
    r->q_bytes -= c->len;
    r->cur = c;
    pthread_cond_broadcast(&r->space);
    k = 2;
  } else if (r->done) k = 3;
  else { r->notified = 0; k = 0; }
  pthread_mutex_unlock(&r->lock);
  return k;
}

void luna_net_linux_close_gate(void *h) {
  Req *r = h;
  pthread_mutex_lock(&r->lock);
  r->gate_closed = 1;
  pthread_mutex_unlock(&r->lock);
}

int luna_net_linux_status(void *h) { return ((Req *)h)->status; }
int luna_net_linux_http_status(void *h) { return ((Req *)h)->http_status; }

int luna_net_linux_part_len(void *h, int part) {
  Req *r = h;
  switch (part) {
  case 0: return (int)strlen(r->err);
  case 1: return (int)r->hdrs_len;
  case 2: return (int)r->body_len;
  case 3: return r->cur ? (int)r->cur->len : 0;
  default: return 0;
  }
}

int luna_net_linux_part_copy(void *h, int part, uint8_t *dst, int cap) {
  Req *r = h;
  const void *src = NULL;
  int n = luna_net_linux_part_len(h, part);
  if (part == 0) src = r->err; else if (part == 1) src = r->hdrs; else if (part == 2) src = r->body; else if (part == 3 && r->cur) src = r->cur->data;
  if (n > cap) n = cap;
  if (n > 0 && src) memcpy(dst, src, (size_t)n); else n = 0;
  return n;
}

void luna_net_linux_release(void *h) { req_unref((Req *)h); }

/* Test hook: requests not yet fully released (MoonBit side and worker). */
int luna_net_linux_live(void) { return atomic_load(&live_reqs); }
int luna_net_linux_supported(void) { return 1; }

#else /* !__linux__: the symbols exist so every platform links; they never run */
void *luna_net_linux_start(const uint8_t *method, int mlen, const uint8_t *url, int ulen,
                           const uint8_t *headers, int hlen, const uint8_t *body, int blen,
                           int has_body, int timeout_ms, int64_t max_bytes, int stream) {
  (void)stream; (void)method; (void)mlen; (void)url; (void)ulen; (void)headers; (void)hlen; (void)body; (void)blen;
  (void)has_body; (void)timeout_ms; (void)max_bytes;
  return 0;
}
int luna_net_linux_valid(void *h) { (void)h; return 0; }
int luna_net_linux_stream_next(void *h) { (void)h; return 3; }
int luna_net_linux_fd(void *h) { (void)h; return -1; }
void luna_net_linux_cancel(void *h) { (void)h; }
void luna_net_linux_close_gate(void *h) { (void)h; }
int luna_net_linux_status(void *h) { (void)h; return 1; }
int luna_net_linux_http_status(void *h) { (void)h; return 0; }
int luna_net_linux_part_len(void *h, int part) { (void)h; (void)part; return 0; }
int luna_net_linux_part_copy(void *h, int part, uint8_t *dst, int cap) { (void)h; (void)part; (void)dst; (void)cap; return 0; }
void luna_net_linux_release(void *h) { (void)h; }
int luna_net_linux_live(void) { return 0; }
int luna_net_linux_supported(void) { return 0; }
#endif
