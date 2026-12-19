/* Linux WebSocket backend: RFC 6455 over libcurl's CURLOPT_CONNECT_ONLY.
 *
 * libcurl (dlopen'ed at run time, exactly like linux.c) does what it is good
 * at: DNS, the TCP connection, proxy tunnelling and TLS with the system CA
 * bundle. We ask it for a connected socket (CURLOPT_CONNECT_ONLY=1, with
 * ws:// mapped to http:// and wss:// to https://) and then speak the protocol
 * ourselves through curl_easy_send / curl_easy_recv: the HTTP upgrade, frame
 * encoding with random masks, fragmentation, ping/pong, the close handshake,
 * UTF-8 validation and the size limit. That needs only libcurl 7.45+ and none
 * of libcurl's optional (and on distributions usually disabled, experimental)
 * WebSocket support, so the same binary works on every libcurl4.
 *
 * Exports the luna_net_linux_ws_* ABI described by `WsShim` in net/native.
 * One detached pthread per connection runs a poll() loop over the socket and
 * a wake pipe (send, close, cancel and consumer back-pressure all write to it),
 * so reading, writing and heartbeats are fully duplex on one thread. Events
 * reach MoonBit through a bounded queue and one coalesced byte on a pipe that
 * core/async waits on, as for streaming HTTP. */
#define _GNU_SOURCE
#include <stdint.h>

#ifdef __linux__
#include <dlfcn.h>
#include <errno.h>
#include <fcntl.h>
#include <poll.h>
#include <pthread.h>
#include <stdatomic.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <strings.h>
#include <time.h>
#include <unistd.h>

/* ---- the slice of the libcurl ABI we use ---- */
typedef void CURL;
struct curl_slist;
typedef int (*xferinfo_fn)(void *, int64_t, int64_t, int64_t, int64_t);
typedef int (*sockopt_fn)(void *, int, int);
enum {
  K_CURLE_OK = 0, K_CURLE_UNSUPPORTED_PROTOCOL = 1, K_CURLE_URL_MALFORMAT = 3,
  K_CURLE_OPERATION_TIMEDOUT = 28, K_CURLE_SSL_CONNECT_ERROR = 35,
  K_CURLE_ABORTED_BY_CALLBACK = 42, K_CURLE_PEER_FAILED_VERIFICATION = 51,
  K_CURLE_SSL_ENGINE_NOTFOUND = 53, K_CURLE_SSL_ENGINE_SETFAILED = 54,
  K_CURLE_AGAIN = 81, K_CURLE_SSL_CERTPROBLEM = 58, K_CURLE_SSL_CIPHER = 59,
  K_CURLE_SSL_PEER_CERTIFICATE = 60, K_CURLE_USE_SSL_FAILED = 64,
  K_CURLE_SSL_CACERT_BADFILE = 77, K_CURLE_SSL_CRL_BADFILE = 82,
  K_CURLE_SSL_ISSUER_ERROR = 83, K_CURLE_SSL_PINNEDPUBKEYNOTMATCH = 90,
  K_CURLE_SSL_INVALIDCERTSTATUS = 91
};
enum {
  K_OPT_URL = 10002, K_OPT_ERRORBUFFER = 10010, K_OPT_NOPROGRESS = 43,
  K_OPT_FOLLOWLOCATION = 52, K_OPT_NOSIGNAL = 99, K_OPT_PROTOCOLS = 181,
  K_OPT_SSL_VERIFYPEER = 64, K_OPT_SSL_VERIFYHOST = 81,
  K_OPT_CONNECTTIMEOUT_MS = 156, K_OPT_CONNECT_ONLY = 141,
  K_OPT_HTTPPROXYTUNNEL = 61, K_OPT_XFERINFODATA = 10057,
  K_OPT_XFERINFOFUNCTION = 20219,
  K_INFO_ACTIVESOCKET = 0x50002C
};

typedef struct {
  void *lib;
  int (*global_init)(long);
  CURL *(*easy_init)(void);
  int (*easy_setopt)(CURL *, int, ...);
  int (*easy_getinfo)(CURL *, int, ...);
  int (*easy_perform)(CURL *);
  void (*easy_cleanup)(CURL *);
  const char *(*easy_strerror)(int);
  int (*easy_send)(CURL *, const void *, size_t, size_t *);
  int (*easy_recv)(CURL *, void *, size_t, size_t *);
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
  SYM(easy_perform, "curl_easy_perform"); SYM(easy_cleanup, "curl_easy_cleanup");
  SYM(easy_strerror, "curl_easy_strerror"); SYM(easy_send, "curl_easy_send");
  SYM(easy_recv, "curl_easy_recv");
#undef SYM
  curl.lib = h;
  if (curl.global_init(3L) != 0) return;
  curl_ok = 1;
}

/* ---- constants shared with net/native/ws.mbt ---- */
enum { EV_OPEN = 1, EV_TEXT = 2, EV_BINARY = 3, EV_PONG = 4, EV_ERROR = 5, EV_CLOSED = 6 };
enum { ER_NETWORK = 1, ER_TLS = 2, ER_TIMEOUT = 3, ER_CANCELLED = 4, ER_HANDSHAKE = 5, ER_PROTOCOL = 6, ER_TOO_LARGE = 7, ER_UNSUPPORTED = 8, ER_URL = 9, ER_SCHEME = 10 };
enum { S_CONNECTING = 0, S_OPEN = 1, S_CLOSING = 2, S_CLOSED = 3 };
enum { OP_CONT = 0, OP_TEXT = 1, OP_BINARY = 2, OP_CLOSE = 8, OP_PING = 9, OP_PONG = 10 };

#define OUT_LIMIT ((size_t)8 * 1024 * 1024)   /* queued outgoing bytes */
#define IN_HIGH ((size_t)2 * 1024 * 1024)     /* stop reading above this many unconsumed bytes */
#define IN_LOW ((size_t)512 * 1024)           /* ... and resume below this */
#define FRAME_CHUNK ((size_t)64 * 1024)       /* outgoing messages are fragmented into frames of this size */
#define CLOSE_TIMEOUT_MS 5000

static atomic_int live_ws;

typedef struct Ev { struct Ev *next; int kind, code, flag; size_t len; uint8_t *data; } Ev;
typedef struct Out { struct Out *next; int kind; size_t len; uint8_t *data; } Out;

typedef struct Ws {
  atomic_int refs, cancel_flag;
  pthread_mutex_t lock; /* guards everything below except worker-private fields */
  int gate_closed, notified, terminal;
  int rfd, wfd;        /* event pipe: MoonBit waits on rfd */
  int wake_r, wake_w;  /* worker wake pipe */
  int state;
  Ev *ev_head, *ev_tail, *cur;
  size_t in_bytes;
  int throttled;
  Out *out_head, *out_tail;
  size_t out_bytes;
  int close_requested, close_code;
  uint8_t close_reason[128];
  size_t close_reason_len;
  /* configuration (read-only after open) */
  char *url, *headers, *protocols;
  int connect_timeout_ms, heartbeat_ms;
  int64_t max_msg;
  /* worker-private */
  CURL *easy;
  int sock;
  int64_t deadline_ms; /* connect deadline, 0: none */
  char errbuf[256];
} Ws;

static int64_t now_ms(void) {
  struct timespec ts;
  clock_gettime(CLOCK_MONOTONIC, &ts);
  return (int64_t)ts.tv_sec * 1000 + ts.tv_nsec / 1000000;
}

static void ws_unref(Ws *w) {
  if (atomic_fetch_sub(&w->refs, 1) != 1) return;
  if (w->wfd >= 0) close(w->wfd);
  if (w->rfd >= 0) close(w->rfd);
  if (w->wake_r >= 0) close(w->wake_r);
  if (w->wake_w >= 0) close(w->wake_w);
  pthread_mutex_destroy(&w->lock);
  while (w->ev_head) { Ev *e = w->ev_head; w->ev_head = e->next; free(e->data); free(e); }
  if (w->cur) { free(w->cur->data); free(w->cur); }
  while (w->out_head) { Out *o = w->out_head; w->out_head = o->next; free(o->data); free(o); }
  free(w->url); free(w->headers); free(w->protocols);
  free(w);
  atomic_fetch_sub(&live_ws, 1);
}

/* One coalesced wake-up byte for the awaiting task (call with `lock` held). */
static void notify_locked(Ws *w) {
  if (!w->gate_closed && !w->notified) {
    w->notified = 1;
    char c = 'x';
    ssize_t n;
    do { n = write(w->wfd, &c, 1); } while (n < 0 && errno == EINTR);
  }
}

static void wake_worker(Ws *w) {
  char c = 'w';
  ssize_t n;
  do { n = write(w->wake_w, &c, 1); } while (n < 0 && errno == EINTR);
  (void)n; /* a full pipe already means "wake up" */
}

static void push_locked(Ws *w, int kind, int code, int flag, const void *data, size_t len) {
  Ev *e = calloc(1, sizeof *e);
  if (!e) return;
  if (len) {
    e->data = malloc(len);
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
  pthread_mutex_lock(&w->lock);
  if (!w->terminal) push_locked(w, kind, 0, 0, data, len);
  pthread_mutex_unlock(&w->lock);
}

/* The connection is over. Queue `Error` (when err != 0) and `Closed` exactly once. */
static void finish(Ws *w, int err, int err_flag, const char *err_msg, int code, const char *reason, size_t rlen, int clean) {
  pthread_mutex_lock(&w->lock);
  if (!w->terminal) {
    w->terminal = 1;
    w->state = S_CLOSED;
    if (err) push_locked(w, EV_ERROR, err, err_flag, err_msg, strlen(err_msg));
    push_locked(w, EV_CLOSED, code, clean, reason, rlen);
  }
  pthread_mutex_unlock(&w->lock);
}

static void finish_error(Ws *w, int err, int err_flag, const char *msg) {
  finish(w, err, err_flag, msg, 1006, "", 0, 0);
}

static int cancelled(Ws *w) { return atomic_load(&w->cancel_flag); }

/* ---- SHA-1, Base64, UTF-8 ---- */
typedef struct { uint32_t h[5]; uint64_t len; uint8_t buf[64]; size_t n; } Sha1;
static uint32_t rol(uint32_t x, int n) { return (x << n) | (x >> (32 - n)); }
static void sha1_block(Sha1 *s, const uint8_t *p) {
  uint32_t w[80];
  for (int i = 0; i < 16; i++) w[i] = (uint32_t)p[4 * i] << 24 | (uint32_t)p[4 * i + 1] << 16 | (uint32_t)p[4 * i + 2] << 8 | p[4 * i + 3];
  for (int i = 16; i < 80; i++) w[i] = rol(w[i - 3] ^ w[i - 8] ^ w[i - 14] ^ w[i - 16], 1);
  uint32_t a = s->h[0], b = s->h[1], c = s->h[2], d = s->h[3], e = s->h[4];
  for (int i = 0; i < 80; i++) {
    uint32_t f, k;
    if (i < 20) { f = (b & c) | (~b & d); k = 0x5A827999; }
    else if (i < 40) { f = b ^ c ^ d; k = 0x6ED9EBA1; }
    else if (i < 60) { f = (b & c) | (b & d) | (c & d); k = 0x8F1BBCDC; }
    else { f = b ^ c ^ d; k = 0xCA62C1D6; }
    uint32_t t = rol(a, 5) + f + e + k + w[i];
    e = d; d = c; c = rol(b, 30); b = a; a = t;
  }
  s->h[0] += a; s->h[1] += b; s->h[2] += c; s->h[3] += d; s->h[4] += e;
}
static void sha1_init(Sha1 *s) {
  s->h[0] = 0x67452301; s->h[1] = 0xEFCDAB89; s->h[2] = 0x98BADCFE; s->h[3] = 0x10325476; s->h[4] = 0xC3D2E1F0;
  s->len = 0; s->n = 0;
}
static void sha1_update(Sha1 *s, const uint8_t *p, size_t n) {
  s->len += n;
  while (n) {
    size_t k = 64 - s->n;
    if (k > n) k = n;
    memcpy(s->buf + s->n, p, k);
    s->n += k; p += k; n -= k;
    if (s->n == 64) { sha1_block(s, s->buf); s->n = 0; }
  }
}
static void sha1_final(Sha1 *s, uint8_t out[20]) {
  uint64_t bits = s->len * 8;
  uint8_t pad = 0x80;
  sha1_update(s, &pad, 1);
  pad = 0;
  while (s->n != 56) sha1_update(s, &pad, 1);
  uint8_t lenb[8];
  for (int i = 0; i < 8; i++) lenb[i] = (uint8_t)(bits >> (56 - 8 * i));
  sha1_update(s, lenb, 8);
  for (int i = 0; i < 5; i++) { out[4 * i] = (uint8_t)(s->h[i] >> 24); out[4 * i + 1] = (uint8_t)(s->h[i] >> 16); out[4 * i + 2] = (uint8_t)(s->h[i] >> 8); out[4 * i + 3] = (uint8_t)s->h[i]; }
}
static void b64(const uint8_t *p, size_t n, char *out) {
  static const char *al = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";
  size_t o = 0;
  for (size_t i = 0; i < n; i += 3) {
    uint32_t v = (uint32_t)p[i] << 16 | (i + 1 < n ? (uint32_t)p[i + 1] << 8 : 0) | (i + 2 < n ? p[i + 2] : 0);
    out[o++] = al[(v >> 18) & 63]; out[o++] = al[(v >> 12) & 63];
    out[o++] = i + 1 < n ? al[(v >> 6) & 63] : '=';
    out[o++] = i + 2 < n ? al[v & 63] : '=';
  }
  out[o] = 0;
}
static void accept_key(const char *key, char out[32]) {
  static const char *guid = "258EAFA5-E914-47DA-95CA-C5AB0DC85B11";
  Sha1 s; uint8_t d[20];
  sha1_init(&s);
  sha1_update(&s, (const uint8_t *)key, strlen(key));
  sha1_update(&s, (const uint8_t *)guid, strlen(guid));
  sha1_final(&s, d);
  b64(d, 20, out);
}

/* Strict UTF-8 (no overlongs, surrogates or code points above U+10FFFF). */
static int utf8_valid(const uint8_t *p, size_t n) {
  size_t i = 0;
  while (i < n) {
    uint8_t c = p[i];
    if (c < 0x80) { i++; continue; }
    size_t need; uint32_t cp, min;
    if ((c & 0xE0) == 0xC0) { need = 1; cp = c & 0x1F; min = 0x80; }
    else if ((c & 0xF0) == 0xE0) { need = 2; cp = c & 0x0F; min = 0x800; }
    else if ((c & 0xF8) == 0xF0) { need = 3; cp = c & 0x07; min = 0x10000; }
    else return 0;
    for (size_t k = 1; k <= need; k++) {
      if (i + k >= n || (p[i + k] & 0xC0) != 0x80) return 0;
      cp = (cp << 6) | (p[i + k] & 0x3F);
    }
    if (cp < min || cp > 0x10FFFF || (cp >= 0xD800 && cp <= 0xDFFF)) return 0;
    i += need + 1;
  }
  return 1;
}

static void random_bytes(uint8_t *p, size_t n) {
  static int fd = -2;
  if (fd == -2) fd = open("/dev/urandom", O_RDONLY | O_CLOEXEC);
  size_t got = 0;
  while (fd >= 0 && got < n) {
    ssize_t r = read(fd, p + got, n - got);
    if (r <= 0) { if (r < 0 && errno == EINTR) continue; break; }
    got += (size_t)r;
  }
  if (got < n) { /* extremely unlikely: fall back to the clock (masks only need to be unpredictable to intermediaries) */
    uint64_t x = (uint64_t)now_ms() * 6364136223846793005ULL + 1442695040888963407ULL;
    for (; got < n; got++) { x = x * 6364136223846793005ULL + 1442695040888963407ULL; p[got] = (uint8_t)(x >> 33); }
  }
}

/* ---- connection phase ---- */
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

/* Called by libcurl several times a second while it connects: the cancel and
 * connect-deadline check. */
static int on_progress(void *ud, int64_t dt, int64_t dn, int64_t ut, int64_t un) {
  (void)dt; (void)dn; (void)ut; (void)un;
  Ws *w = ud;
  if (cancelled(w)) return 1;
  if (w->deadline_ms && now_ms() > w->deadline_ms) return 1;
  return 0;
}

/* Wait for the socket (events) or the wake pipe. Returns bit 1 socket, bit 2 wake, 0 timeout. */
static int wait_io(Ws *w, short events, int timeout_ms) {
  struct pollfd p[2];
  p[0].fd = w->sock; p[0].events = events; p[0].revents = 0;
  p[1].fd = w->wake_r; p[1].events = POLLIN; p[1].revents = 0;
  int r;
  do { r = poll(p, 2, timeout_ms); } while (r < 0 && errno == EINTR);
  int out = 0;
  if (r > 0) {
    if (p[0].revents) out |= 1;
    if (p[1].revents) out |= 2;
  }
  return out;
}

static void drain_wake(Ws *w) {
  char b[64];
  while (read(w->wake_r, b, sizeof b) > 0) {}
}

static int deadline_left(Ws *w) { /* ms until the connect deadline, -1 = none, 0 = passed */
  if (!w->deadline_ms) return -1;
  int64_t left = w->deadline_ms - now_ms();
  return left > 0 ? (int)left : 0;
}

/* Send all of buf during the handshake. 0 ok, else an ER_* code. */
static int send_all(Ws *w, const uint8_t *buf, size_t n) {
  size_t off = 0;
  while (off < n) {
    size_t sent = 0;
    int rc = curl.easy_send(w->easy, buf + off, n - off, &sent);
    if (rc == K_CURLE_OK) { off += sent; continue; }
    if (rc != K_CURLE_AGAIN) return ER_NETWORK;
    int left = deadline_left(w);
    if (left == 0) return ER_TIMEOUT;
    int r = wait_io(w, POLLOUT, left < 0 || left > 200 ? 200 : left);
    if (cancelled(w)) return ER_CANCELLED;
    (void)r;
  }
  return 0;
}

/* Parse "Host[:port]" etc. out of the normalised URL "ws[s]://host[:port]path[?query]". */
static int split_url(const char *url, int *secure, char *host, size_t hostcap, char *hosthdr, size_t hdrcap, char *target, size_t tcap) {
  const char *p;
  if (strncmp(url, "wss://", 6) == 0) { *secure = 1; p = url + 6; }
  else if (strncmp(url, "ws://", 5) == 0) { *secure = 0; p = url + 5; }
  else return 0;
  const char *slash = strchr(p, '/');
  size_t alen = slash ? (size_t)(slash - p) : strlen(p);
  if (alen == 0 || alen >= hdrcap) return 0;
  memcpy(hosthdr, p, alen); hosthdr[alen] = 0;
  const char *colon = NULL;
  if (hosthdr[0] == '[') { const char *rb = strchr(hosthdr, ']'); if (rb && rb[1] == ':') colon = rb + 1; }
  else colon = strrchr(hosthdr, ':');
  size_t hlen = colon ? (size_t)(colon - hosthdr) : alen;
  if (hlen >= hostcap) return 0;
  memcpy(host, hosthdr, hlen); host[hlen] = 0;
  const char *t = slash ? slash : "/";
  if (strlen(t) >= tcap) return 0;
  strcpy(target, t);
  return 1;
}

typedef struct { uint8_t *p; size_t len, cap; } Buf;
static int buf_add(Buf *b, const void *d, size_t n) {
  if (b->len + n > b->cap) {
    size_t nc = b->cap ? b->cap : 4096;
    while (nc < b->len + n) nc *= 2;
    uint8_t *np = realloc(b->p, nc);
    if (!np) return 0;
    b->p = np; b->cap = nc;
  }
  if (n) memcpy(b->p + b->len, d, n);
  b->len += n;
  return 1;
}
static void buf_consume(Buf *b, size_t n) {
  if (n >= b->len) { b->len = 0; return; }
  memmove(b->p, b->p + n, b->len - n);
  b->len -= n;
}

/* Find header `name` in the response head (NUL terminated), copy the trimmed value. */
static int head_header(const char *head, const char *name, char *out, size_t cap) {
  size_t nl = strlen(name);
  const char *line = strstr(head, "\r\n");
  while (line) {
    line += 2;
    if (strncasecmp(line, name, nl) == 0 && line[nl] == ':') {
      const char *v = line + nl + 1;
      while (*v == ' ' || *v == '\t') v++;
      const char *e = strstr(v, "\r\n");
      size_t n = e ? (size_t)(e - v) : strlen(v);
      while (n > 0 && (v[n - 1] == ' ' || v[n - 1] == '\t')) n--;
      if (n >= cap) n = cap - 1;
      memcpy(out, v, n); out[n] = 0;
      return 1;
    }
    line = strstr(line, "\r\n");
  }
  return 0;
}

static int token_in_list(const char *list, const char *tok) {
  size_t tl = strlen(tok);
  const char *p = list;
  while (*p) {
    while (*p == ' ' || *p == ',' || *p == '\t') p++;
    const char *e = p;
    while (*e && *e != ',' && *e != ' ' && *e != '\t') e++;
    if ((size_t)(e - p) == tl && strncasecmp(p, tok, tl) == 0) return 1;
    p = e;
  }
  return 0;
}

/* Connect, upgrade, validate. 0 on success (leftover bytes after the head go to `extra`). */
static int handshake(Ws *w, Buf *extra, char *protocol, size_t pcap) {
  int secure; char host[256], hosthdr[300], target[2048];
  if (!split_url(w->url, &secure, host, sizeof host, hosthdr, sizeof hosthdr, target, sizeof target)) { finish_error(w, ER_URL, 0, "invalid WebSocket URL"); return -1; }
  if (!curl_ok) { finish_error(w, ER_NETWORK, 0, "libcurl.so.4 is not available (install the libcurl4 package)"); return -1; }
  if (cancelled(w)) return -1;
  w->easy = curl.easy_init();
  if (!w->easy) { finish_error(w, ER_NETWORK, 0, "cannot create curl handle"); return -1; }
  char *httpurl = malloc(strlen(w->url) + 8);
  if (!httpurl) { finish_error(w, ER_NETWORK, 0, "out of memory"); return -1; }
  sprintf(httpurl, "%s%s", secure ? "https://" : "http://", w->url + (secure ? 6 : 5));
  w->errbuf[0] = 0;
  curl.easy_setopt(w->easy, K_OPT_URL, httpurl);
  curl.easy_setopt(w->easy, K_OPT_PROTOCOLS, 3L); /* http | https */
  curl.easy_setopt(w->easy, K_OPT_FOLLOWLOCATION, 0L);
  curl.easy_setopt(w->easy, K_OPT_NOSIGNAL, 1L);
  curl.easy_setopt(w->easy, K_OPT_SSL_VERIFYPEER, 1L);
  curl.easy_setopt(w->easy, K_OPT_SSL_VERIFYHOST, 2L);
  curl.easy_setopt(w->easy, K_OPT_ERRORBUFFER, w->errbuf);
  curl.easy_setopt(w->easy, K_OPT_CONNECT_ONLY, 1L);
  curl.easy_setopt(w->easy, K_OPT_HTTPPROXYTUNNEL, 1L); /* a proxy must tunnel (CONNECT) for ws:// too */
  curl.easy_setopt(w->easy, K_OPT_NOPROGRESS, 0L);
  curl.easy_setopt(w->easy, K_OPT_XFERINFOFUNCTION, (void *)on_progress);
  curl.easy_setopt(w->easy, K_OPT_XFERINFODATA, w);
  if (w->connect_timeout_ms > 0) curl.easy_setopt(w->easy, K_OPT_CONNECTTIMEOUT_MS, (long)w->connect_timeout_ms);
  int rc = curl.easy_perform(w->easy);
  free(httpurl);
  if (cancelled(w)) return -1;
  if (rc != K_CURLE_OK) {
    const char *why = w->errbuf[0] ? w->errbuf : curl.easy_strerror(rc);
    int st = ER_NETWORK;
    if (rc == K_CURLE_OPERATION_TIMEDOUT || (rc == K_CURLE_ABORTED_BY_CALLBACK && w->deadline_ms && now_ms() > w->deadline_ms)) st = ER_TIMEOUT;
    else if (is_tls_error(rc)) st = ER_TLS;
    else if (rc == K_CURLE_URL_MALFORMAT) st = ER_URL;
    else if (rc == K_CURLE_UNSUPPORTED_PROTOCOL) st = ER_SCHEME;
    finish_error(w, st, 0, why);
    return -1;
  }
  int sockl = -1; /* curl_socket_t is an int on Linux */
  if (curl.easy_getinfo(w->easy, K_INFO_ACTIVESOCKET, &sockl) != K_CURLE_OK || sockl < 0) {
    finish_error(w, ER_NETWORK, 0, "libcurl did not hand over the connected socket");
    return -1;
  }
  w->sock = sockl;

  /* the HTTP upgrade request */
  uint8_t keyraw[16]; char key[32], expect[32];
  random_bytes(keyraw, 16);
  b64(keyraw, 16, key);
  accept_key(key, expect);
  Buf req = {0};
  char line[512];
  int n = snprintf(line, sizeof line, "GET %s HTTP/1.1\r\nHost: %s\r\nUpgrade: websocket\r\nConnection: Upgrade\r\nSec-WebSocket-Key: %s\r\nSec-WebSocket-Version: 13\r\n", target, hosthdr, key);
  int ok = buf_add(&req, line, (size_t)n);
  if (ok && w->protocols && w->protocols[0]) {
    ok = buf_add(&req, "Sec-WebSocket-Protocol: ", 24) && buf_add(&req, w->protocols, strlen(w->protocols)) && buf_add(&req, "\r\n", 2);
  }
  for (char *p = w->headers; ok && p && *p;) {
    char *nl = strchr(p, '\n');
    if (!nl) break;
    char *vend = strchr(nl + 1, '\n');
    if (!vend) break;
    ok = buf_add(&req, p, (size_t)(nl - p)) && buf_add(&req, ": ", 2) && buf_add(&req, nl + 1, (size_t)(vend - nl - 1)) && buf_add(&req, "\r\n", 2);
    p = vend + 1;
  }
  ok = ok && buf_add(&req, "\r\n", 2);
  if (!ok) { free(req.p); finish_error(w, ER_NETWORK, 0, "out of memory"); return -1; }
  int er = send_all(w, req.p, req.len);
  free(req.p);
  if (er) { if (!cancelled(w)) finish_error(w, er, 0, er == ER_TIMEOUT ? "WebSocket handshake timed out" : "sending the WebSocket upgrade request failed"); return -1; }

  /* the response head */
  Buf head = {0};
  size_t head_end = 0;
  while (!head_end) {
    uint8_t tmp[4096]; size_t got = 0;
    int rr = curl.easy_recv(w->easy, tmp, sizeof tmp, &got);
    if (rr == K_CURLE_OK) {
      if (got == 0) { free(head.p); finish_error(w, ER_NETWORK, 0, "connection closed during the WebSocket handshake"); return -1; }
      if (!buf_add(&head, tmp, got) || head.len > 65536) { free(head.p); finish_error(w, ER_PROTOCOL, 0, "WebSocket handshake response too large"); return -1; }
      for (size_t i = 3; i < head.len; i++)
        if (head.p[i - 3] == '\r' && head.p[i - 2] == '\n' && head.p[i - 1] == '\r' && head.p[i] == '\n') { head_end = i + 1; break; }
      continue;
    }
    if (rr != K_CURLE_AGAIN) { free(head.p); finish_error(w, ER_NETWORK, 0, "receiving the WebSocket handshake response failed"); return -1; }
    int left = deadline_left(w);
    if (left == 0) { free(head.p); finish_error(w, ER_TIMEOUT, 0, "WebSocket handshake timed out"); return -1; }
    wait_io(w, POLLIN, left < 0 || left > 200 ? 200 : left);
    if (cancelled(w)) { free(head.p); return -1; }
  }
  if (!buf_add(extra, head.p + head_end, head.len - head_end)) { free(head.p); finish_error(w, ER_NETWORK, 0, "out of memory"); return -1; }
  head.p[head_end - 2] = 0; /* keep the first CRLF of the blank line so header scans find the last line's end */
  char *text = malloc(head_end + 1);
  if (!text) { free(head.p); finish_error(w, ER_NETWORK, 0, "out of memory"); return -1; }
  memcpy(text, head.p, head_end - 2); memcpy(text + head_end - 2, "\r\n", 2); text[head_end] = 0;
  free(head.p);
  int status = 0;
  char reason[96] = "";
  if (strncmp(text, "HTTP/1.", 7) == 0) {
    const char *sp = strchr(text, ' ');
    if (sp) {
      status = atoi(sp + 1);
      const char *r = strchr(sp + 1, ' ');
      const char *e = strstr(text, "\r\n");
      if (r && e && r < e) { size_t rl = (size_t)(e - r - 1); if (rl >= sizeof reason) rl = sizeof reason - 1; memcpy(reason, r + 1, rl); reason[rl] = 0; }
    }
  }
  if (status != 101) {
    char msg[128];
    snprintf(msg, sizeof msg, "%s", status ? reason : "not an HTTP response");
    finish(w, ER_HANDSHAKE, status, msg, 1006, "", 0, 0);
    free(text);
    return -1;
  }
  char v[256];
  int good = head_header(text, "Upgrade", v, sizeof v) && strcasecmp(v, "websocket") == 0;
  good = good && head_header(text, "Connection", v, sizeof v) && token_in_list(v, "upgrade");
  good = good && head_header(text, "Sec-WebSocket-Accept", v, sizeof v) && strcmp(v, expect) == 0;
  if (!good) { free(text); finish(w, ER_HANDSHAKE, 101, "invalid WebSocket upgrade response (bad Upgrade, Connection or Sec-WebSocket-Accept)", 1006, "", 0, 0); return -1; }
  char ext[8];
  if (head_header(text, "Sec-WebSocket-Extensions", ext, sizeof ext)) { free(text); finish_error(w, ER_PROTOCOL, 0, "server selected an extension that was not offered"); return -1; }
  protocol[0] = 0;
  if (head_header(text, "Sec-WebSocket-Protocol", protocol, pcap)) {
    if (!w->protocols || !token_in_list(w->protocols, protocol)) { free(text); finish_error(w, ER_PROTOCOL, 0, "server selected a subprotocol that was not offered"); return -1; }
  }
  free(text);
  return 0;
}

/* ---- the open connection ---- */
typedef struct {
  Buf rbuf;            /* received bytes not yet parsed */
  Buf msg;             /* the message being reassembled */
  int msg_op;          /* OP_TEXT / OP_BINARY / -1 */
  Buf wbuf; size_t woff; /* the frame being written */
  Buf ctl;             /* queued control frames (pong replies, ping, close) */
  Out *cur; size_t cur_off; /* data message being fragmented into frames */
  int close_sent, got_close;
  int64_t close_deadline;
  int64_t last_rx, last_ping;
  int peer_code; uint8_t peer_reason[128]; size_t peer_reason_len;
} Conn;

static void frame(Buf *dst, int fin, int op, const uint8_t *payload, size_t n) {
  uint8_t hdr[14]; size_t h = 0;
  uint8_t mask[4];
  random_bytes(mask, 4);
  hdr[h++] = (uint8_t)((fin ? 0x80 : 0) | op);
  if (n < 126) hdr[h++] = (uint8_t)(0x80 | n);
  else if (n < 65536) { hdr[h++] = 0x80 | 126; hdr[h++] = (uint8_t)(n >> 8); hdr[h++] = (uint8_t)n; }
  else { hdr[h++] = 0x80 | 127; for (int i = 7; i >= 0; i--) hdr[h++] = (uint8_t)((uint64_t)n >> (8 * i)); }
  memcpy(hdr + h, mask, 4); h += 4;
  buf_add(dst, hdr, h);
  size_t at = dst->len;
  if (buf_add(dst, payload, n)) for (size_t i = 0; i < n; i++) dst->p[at + i] ^= mask[i & 3];
}

static void queue_close(Conn *c, int code, const uint8_t *reason, size_t rlen) {
  uint8_t pl[125]; size_t n = 0;
  if (code > 0) { pl[0] = (uint8_t)(code >> 8); pl[1] = (uint8_t)code; n = 2; if (rlen > 123) rlen = 123; memcpy(pl + 2, reason, rlen); n += rlen; }
  frame(&c->ctl, 1, OP_CLOSE, pl, n);
  c->close_sent = 1;
  c->close_deadline = now_ms() + CLOSE_TIMEOUT_MS;
}

/* A protocol violation: report it, answer with a close frame (flushed best
 * effort by the caller) and end the connection. Always returns 1. */
static int violation(Ws *w, Conn *c, int err, int close_code, const char *msg) {
  finish_error(w, err, 0, msg);
  queue_close(c, close_code, (const uint8_t *)"", 0);
  return 1;
}

/* Parse every complete frame in rbuf. Returns 0, or 1 when the connection is finished. */
static int parse_frames(Ws *w, Conn *c) {
  for (;;) {
    if (c->rbuf.len < 2) return 0;
    const uint8_t *p = c->rbuf.p;
    int fin = (p[0] & 0x80) != 0, op = p[0] & 0x0F, masked = (p[1] & 0x80) != 0;
    uint64_t len = p[1] & 0x7F;
    size_t hdr = 2;
    if (p[0] & 0x70) return violation(w, c, ER_PROTOCOL, 1002, "reserved bits set");
    if (masked) return violation(w, c, ER_PROTOCOL, 1002, "server frame must not be masked");
    if (len == 126) {
      if (c->rbuf.len < 4) return 0;
      len = (uint64_t)p[2] << 8 | p[3]; hdr = 4;
      if (len < 126) return violation(w, c, ER_PROTOCOL, 1002, "non-minimal 16-bit length");
    } else if (len == 127) {
      if (c->rbuf.len < 10) return 0;
      len = 0; for (int i = 0; i < 8; i++) len = len << 8 | p[2 + i];
      hdr = 10;
      if ((len >> 63) || len < 65536) return violation(w, c, ER_PROTOCOL, 1002, "invalid 64-bit length");
    }
    if (!(op == OP_CONT || op == OP_TEXT || op == OP_BINARY || op == OP_CLOSE || op == OP_PING || op == OP_PONG))
      return violation(w, c, ER_PROTOCOL, 1002, "unknown opcode");
    if (op >= 8 && (!fin || len > 125)) return violation(w, c, ER_PROTOCOL, 1002, "invalid control frame");
    if (op < 8 && len > (uint64_t)w->max_msg) return violation(w, c, ER_TOO_LARGE, 1009, "message too large");
    if (c->rbuf.len < hdr + len) return 0;
    const uint8_t *pl = p + hdr;
    if (op == OP_PING) {
      frame(&c->ctl, 1, OP_PONG, pl, (size_t)len);
    } else if (op == OP_PONG) {
      push_event(w, EV_PONG, pl, (size_t)len);
    } else if (op == OP_CLOSE) {
      int code = 1005; size_t rl = 0; const uint8_t *rs = pl;
      if (len == 1) return violation(w, c, ER_PROTOCOL, 1002, "close frame with a one-byte payload");
      if (len >= 2) {
        code = (pl[0] << 8) | pl[1];
        int valid = (code >= 1000 && code <= 1003) || (code >= 1007 && code <= 1014) || (code >= 3000 && code <= 4999);
        if (!valid) return violation(w, c, ER_PROTOCOL, 1002, "invalid close code");
        rs = pl + 2; rl = (size_t)len - 2;
        if (!utf8_valid(rs, rl)) return violation(w, c, ER_PROTOCOL, 1007, "close reason is not UTF-8");
      }
      c->got_close = 1;
      c->peer_code = code;
      c->peer_reason_len = rl > sizeof c->peer_reason ? sizeof c->peer_reason : rl;
      memcpy(c->peer_reason, rs, c->peer_reason_len);
      pthread_mutex_lock(&w->lock);
      if (w->state == S_OPEN) w->state = S_CLOSING;
      pthread_mutex_unlock(&w->lock);
      if (!c->close_sent) queue_close(c, code == 1005 ? 1000 : code, rs, rl);
      return 0; /* nothing after a close frame is read */
    } else { /* data */
      if (op == OP_CONT) {
        if (c->msg_op < 0) return violation(w, c, ER_PROTOCOL, 1002, "continuation without a message");
      } else {
        if (c->msg_op >= 0) return violation(w, c, ER_PROTOCOL, 1002, "new data frame inside a fragmented message");
        c->msg_op = op;
        c->msg.len = 0;
      }
      if (c->msg.len + len > (uint64_t)w->max_msg) return violation(w, c, ER_TOO_LARGE, 1009, "message too large");
      if (!buf_add(&c->msg, pl, (size_t)len)) { finish_error(w, ER_NETWORK, 0, "out of memory"); return 1; }
      if (fin) {
        int kind = c->msg_op == OP_TEXT ? EV_TEXT : EV_BINARY;
        if (kind == EV_TEXT && !utf8_valid(c->msg.p, c->msg.len)) return violation(w, c, ER_PROTOCOL, 1007, "text message is not valid UTF-8");
        push_event(w, kind, c->msg.p, c->msg.len);
        c->msg_op = -1;
        c->msg.len = 0;
        /* back-pressure: stop reading while the consumer is behind */
        pthread_mutex_lock(&w->lock);
        if (w->in_bytes >= IN_HIGH) w->throttled = 1;
        pthread_mutex_unlock(&w->lock);
      }
    }
    buf_consume(&c->rbuf, hdr + (size_t)len);
    pthread_mutex_lock(&w->lock);
    int thr = w->throttled;
    pthread_mutex_unlock(&w->lock);
    if (thr) return 0;
  }
}

/* Best effort: flush a final close frame (after a protocol violation) without waiting. */
static void flush_final(Ws *w, Conn *c) {
  if (c->ctl.len == 0) return;
  size_t sent = 0;
  curl.easy_send(w->easy, c->ctl.p, c->ctl.len, &sent);
}

/* Move the next frame into wbuf: a queued control frame first, else the next
 * fragment of the current data message. Returns 1 if wbuf has data. */
static int fill_wbuf(Ws *w, Conn *c) {
  if (c->wbuf.len > c->woff) return 1;
  c->wbuf.len = 0; c->woff = 0;
  if (c->ctl.len) { buf_add(&c->wbuf, c->ctl.p, c->ctl.len); c->ctl.len = 0; return 1; }
  if (c->close_sent) return 0;
  if (!c->cur) {
    pthread_mutex_lock(&w->lock);
    Out *o = w->out_head;
    if (o) { w->out_head = o->next; if (!w->out_head) w->out_tail = NULL; w->out_bytes -= o->len; }
    pthread_mutex_unlock(&w->lock);
    if (!o) return 0;
    if (o->kind == 3) { frame(&c->wbuf, 1, OP_PING, o->data, o->len); free(o->data); free(o); return 1; }
    c->cur = o; c->cur_off = 0;
  }
  size_t left = c->cur->len - c->cur_off;
  size_t n = left > FRAME_CHUNK ? FRAME_CHUNK : left;
  int first = c->cur_off == 0, last = n == left;
  frame(&c->wbuf, last, first ? (c->cur->kind == 1 ? OP_TEXT : OP_BINARY) : OP_CONT, c->cur->data + c->cur_off, n);
  c->cur_off += n;
  if (last) { free(c->cur->data); free(c->cur); c->cur = NULL; }
  return 1;
}

static void run_open(Ws *w, Buf *extra) {
  Conn c; memset(&c, 0, sizeof c);
  c.msg_op = -1;
  c.last_rx = c.last_ping = now_ms();
  if (extra->len) { buf_add(&c.rbuf, extra->p, extra->len); }
  int done = 0;
  uint8_t chunk[16384];
  int first = 1;
  while (!done) {
    if (cancelled(w)) break;
    /* 1. read everything available (TLS may hold bytes the socket no longer shows) */
    int throttled;
    pthread_mutex_lock(&w->lock); throttled = w->throttled && w->in_bytes >= IN_LOW; if (!throttled) w->throttled = 0; pthread_mutex_unlock(&w->lock);
    if (!c.got_close && !throttled) {
      if (first || c.rbuf.len) { first = 0; if (parse_frames(w, &c)) { flush_final(w, &c); done = 1; break; } }
      for (;;) {
        pthread_mutex_lock(&w->lock); throttled = w->throttled; pthread_mutex_unlock(&w->lock);
        if (throttled || c.got_close) break;
        size_t got = 0;
        int rc = curl.easy_recv(w->easy, chunk, sizeof chunk, &got);
        if (rc == K_CURLE_AGAIN) break;
        if (rc != K_CURLE_OK) { finish_error(w, ER_NETWORK, 0, "connection lost while reading"); done = 1; break; }
        if (got == 0) {
          if (c.close_sent && c.got_close) break;
          finish_error(w, ER_NETWORK, 0, "connection closed by the peer without a close handshake"); done = 1; break;
        }
        c.last_rx = now_ms();
        buf_add(&c.rbuf, chunk, got);
        if (parse_frames(w, &c)) { flush_final(w, &c); done = 1; break; }
      }
      if (done) break;
    }
    /* 2. user close request -> close frame once the data queue is flushed */
    pthread_mutex_lock(&w->lock);
    int want_close = w->close_requested && !c.close_sent && !w->out_head && !c.cur;
    int ccode = w->close_code; uint8_t creason[128]; size_t clen = w->close_reason_len;
    memcpy(creason, w->close_reason, sizeof creason);
    pthread_mutex_unlock(&w->lock);
    if (want_close && c.wbuf.len == c.woff) queue_close(&c, ccode, creason, clen);
    /* 3. heartbeat */
    int64_t now = now_ms();
    if (w->heartbeat_ms > 0 && !c.close_sent) {
      if (now - c.last_rx > 2LL * w->heartbeat_ms) { finish_error(w, ER_TIMEOUT, 0, "heartbeat: no pong from the server"); done = 1; break; }
      if (now - c.last_ping >= w->heartbeat_ms) { frame(&c.ctl, 1, OP_PING, (const uint8_t *)"hb", 2); c.last_ping = now; }
    }
    /* 4. write */
    while (fill_wbuf(w, &c)) {
      size_t sent = 0;
      int rc = curl.easy_send(w->easy, c.wbuf.p + c.woff, c.wbuf.len - c.woff, &sent);
      if (rc == K_CURLE_AGAIN) break;
      if (rc != K_CURLE_OK) { finish_error(w, ER_NETWORK, 0, "connection lost while writing"); done = 1; break; }
      c.woff += sent;
    }
    if (done) break;
    /* 5. finished? */
    int flushed = c.wbuf.len == c.woff && c.ctl.len == 0;
    if (c.got_close && c.close_sent && flushed) {
      finish(w, 0, 0, "", c.peer_code, (const char *)c.peer_reason, c.peer_reason_len, 1);
      break;
    }
    if (c.close_sent && !c.got_close && now > c.close_deadline) { finish(w, 0, 0, "", 1006, "close handshake timed out", 25, 0); break; }
    /* 6. wait for the socket, a wake-up or the next timer */
    int timeout = 1000;
    if (w->heartbeat_ms > 0 && w->heartbeat_ms < timeout) timeout = w->heartbeat_ms;
    if (c.close_sent && !c.got_close) { int64_t l = c.close_deadline - now; timeout = l < 1 ? 1 : (l < timeout ? (int)l : timeout); }
    short ev = 0;
    pthread_mutex_lock(&w->lock); throttled = w->throttled; pthread_mutex_unlock(&w->lock);
    if (!throttled && !c.got_close) ev |= POLLIN;
    if (c.wbuf.len > c.woff || c.ctl.len) ev |= POLLOUT;
    int r = wait_io(w, ev, timeout);
    if (r & 2) drain_wake(w);
  }
  free(c.rbuf.p); free(c.msg.p); free(c.wbuf.p); free(c.ctl.p);
  if (c.cur) { free(c.cur->data); free(c.cur); }
}

static void *ws_worker(void *arg) {
  Ws *w = arg;
  Buf extra = {0};
  char protocol[128];
  if (w->connect_timeout_ms > 0) w->deadline_ms = now_ms() + w->connect_timeout_ms;
  if (handshake(w, &extra, protocol, sizeof protocol) == 0) {
    pthread_mutex_lock(&w->lock);
    if (!w->terminal) { w->state = S_OPEN; push_locked(w, EV_OPEN, 0, 0, protocol, strlen(protocol)); }
    pthread_mutex_unlock(&w->lock);
    w->deadline_ms = 0;
    run_open(w, &extra);
  }
  free(extra.p);
  /* whatever happened, the stream must end with Closed */
  finish_error(w, ER_NETWORK, 0, "connection ended");
  if (w->easy) curl.easy_cleanup(w->easy); /* closes the socket */
  ws_unref(w);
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

static void set_pipe(int fds[2], int nonblock_both) {
  fcntl(fds[0], F_SETFD, FD_CLOEXEC); fcntl(fds[1], F_SETFD, FD_CLOEXEC);
  fcntl(fds[0], F_SETFL, fcntl(fds[0], F_GETFL) | O_NONBLOCK);
  if (nonblock_both) fcntl(fds[1], F_SETFL, fcntl(fds[1], F_GETFL) | O_NONBLOCK);
}

void *luna_net_linux_ws_open(const uint8_t *url, int ulen, const uint8_t *headers, int hlen,
                             const uint8_t *protocols, int plen, int connect_timeout_ms,
                             int64_t max_message, int heartbeat_ms) {
  pthread_once(&curl_once, load_curl);
  Ws *w = calloc(1, sizeof *w);
  if (!w) return NULL;
  atomic_fetch_add(&live_ws, 1);
  w->rfd = w->wfd = w->wake_r = w->wake_w = -1;
  int ev[2], wk[2];
  if (pipe(ev) != 0) { free(w); atomic_fetch_sub(&live_ws, 1); return NULL; }
  if (pipe(wk) != 0) { close(ev[0]); close(ev[1]); free(w); atomic_fetch_sub(&live_ws, 1); return NULL; }
  set_pipe(ev, 0); set_pipe(wk, 1);
  w->rfd = ev[0]; w->wfd = ev[1]; w->wake_r = wk[0]; w->wake_w = wk[1];
  atomic_init(&w->refs, 2); /* the caller's and the worker's */
  atomic_init(&w->cancel_flag, 0);
  pthread_mutex_init(&w->lock, NULL);
  w->url = dup_n(url, ulen); w->headers = dup_n(headers, hlen); w->protocols = dup_n(protocols, plen);
  w->connect_timeout_ms = connect_timeout_ms;
  w->heartbeat_ms = heartbeat_ms;
  w->max_msg = max_message > 0 ? max_message : (int64_t)16 * 1024 * 1024;
  w->state = S_CONNECTING;
  w->sock = -1;
  if (!w->url || !w->headers || !w->protocols) {
    atomic_store(&w->refs, 1);
    ws_unref(w);
    return NULL;
  }
  pthread_t th;
  pthread_attr_t attr;
  pthread_attr_init(&attr);
  pthread_attr_setdetachstate(&attr, PTHREAD_CREATE_DETACHED);
  if (pthread_create(&th, &attr, ws_worker, w) != 0) {
    pthread_attr_destroy(&attr);
    finish_error(w, ER_NETWORK, 0, "cannot start WebSocket thread");
    atomic_fetch_sub(&w->refs, 1);
    return w;
  }
  pthread_attr_destroy(&attr);
  return w;
}

int luna_net_linux_ws_valid(void *h) { return h != NULL; }
int luna_net_linux_ws_fd(void *h) { int fd = ((Ws *)h)->rfd; ((Ws *)h)->rfd = -1; return fd; }

void luna_net_linux_ws_cancel(void *h) {
  Ws *w = h;
  atomic_store(&w->cancel_flag, 1);
  finish(w, ER_CANCELLED, 0, "cancelled", 1006, "", 0, 0);
  wake_worker(w);
}

void luna_net_linux_ws_close_gate(void *h) {
  Ws *w = h;
  pthread_mutex_lock(&w->lock);
  w->gate_closed = 1;
  pthread_mutex_unlock(&w->lock);
}

int luna_net_linux_ws_next(void *h) {
  Ws *w = h;
  int k = 0;
  pthread_mutex_lock(&w->lock);
  if (w->cur) { free(w->cur->data); free(w->cur); w->cur = NULL; }
  if (w->ev_head) {
    Ev *e = w->ev_head;
    w->ev_head = e->next;
    if (!w->ev_head) w->ev_tail = NULL;
    w->in_bytes -= e->len;
    w->cur = e;
    k = e->kind;
    if (w->throttled && w->in_bytes < IN_LOW) { w->throttled = 0; wake_worker(w); }
  } else {
    w->notified = 0;
  }
  pthread_mutex_unlock(&w->lock);
  return k;
}

int luna_net_linux_ws_event_code(void *h) { Ws *w = h; return w->cur ? w->cur->code : 0; }
int luna_net_linux_ws_event_flag(void *h) { Ws *w = h; return w->cur ? w->cur->flag : 0; }
int luna_net_linux_ws_part_len(void *h) { Ws *w = h; return w->cur ? (int)w->cur->len : 0; }
int luna_net_linux_ws_part_copy(void *h, uint8_t *dst, int cap) {
  Ws *w = h;
  if (!w->cur || !w->cur->data) return 0;
  int n = (int)w->cur->len;
  if (n > cap) n = cap;
  memcpy(dst, w->cur->data, (size_t)n);
  return n;
}

int luna_net_linux_ws_send(void *h, int kind, const uint8_t *data, int len) {
  Ws *w = h;
  Out *o = calloc(1, sizeof *o);
  if (!o) return 1;
  if (len > 0) { o->data = malloc((size_t)len); if (!o->data) { free(o); return 1; } memcpy(o->data, data, (size_t)len); }
  o->kind = kind; o->len = (size_t)len;
  pthread_mutex_lock(&w->lock);
  if (w->state != S_OPEN || w->close_requested || w->terminal) { pthread_mutex_unlock(&w->lock); free(o->data); free(o); return 2; }
  if (w->out_bytes > 0 && w->out_bytes + (size_t)len > OUT_LIMIT) { pthread_mutex_unlock(&w->lock); free(o->data); free(o); return 1; }
  if (w->out_tail) w->out_tail->next = o; else w->out_head = o;
  w->out_tail = o;
  w->out_bytes += (size_t)len;
  pthread_mutex_unlock(&w->lock);
  wake_worker(w);
  return 0;
}

int luna_net_linux_ws_close(void *h, int code, const uint8_t *reason, int rlen) {
  Ws *w = h;
  pthread_mutex_lock(&w->lock);
  if (w->state != S_OPEN || w->close_requested || w->terminal) { pthread_mutex_unlock(&w->lock); return 2; }
  w->close_requested = 1;
  w->close_code = code;
  w->close_reason_len = rlen > 123 ? 123 : (size_t)(rlen < 0 ? 0 : rlen);
  memcpy(w->close_reason, reason, w->close_reason_len);
  w->state = S_CLOSING;
  pthread_mutex_unlock(&w->lock);
  wake_worker(w);
  return 0;
}

int luna_net_linux_ws_state(void *h) {
  Ws *w = h;
  pthread_mutex_lock(&w->lock);
  int s = w->state;
  pthread_mutex_unlock(&w->lock);
  return s;
}

void luna_net_linux_ws_release(void *h) { ws_unref((Ws *)h); }
int luna_net_linux_ws_live(void) { return atomic_load(&live_ws); }
int luna_net_linux_ws_supported(void) { return 1; }

#else /* !__linux__: the symbols exist so every platform links; they never run */
void *luna_net_linux_ws_open(const uint8_t *url, int ulen, const uint8_t *headers, int hlen,
                             const uint8_t *protocols, int plen, int connect_timeout_ms,
                             int64_t max_message, int heartbeat_ms) {
  (void)url; (void)ulen; (void)headers; (void)hlen; (void)protocols; (void)plen;
  (void)connect_timeout_ms; (void)max_message; (void)heartbeat_ms;
  return 0;
}
int luna_net_linux_ws_valid(void *h) { (void)h; return 0; }
int luna_net_linux_ws_fd(void *h) { (void)h; return -1; }
void luna_net_linux_ws_cancel(void *h) { (void)h; }
void luna_net_linux_ws_close_gate(void *h) { (void)h; }
int luna_net_linux_ws_next(void *h) { (void)h; return 0; }
int luna_net_linux_ws_event_code(void *h) { (void)h; return 0; }
int luna_net_linux_ws_event_flag(void *h) { (void)h; return 0; }
int luna_net_linux_ws_part_len(void *h) { (void)h; return 0; }
int luna_net_linux_ws_part_copy(void *h, uint8_t *dst, int cap) { (void)h; (void)dst; (void)cap; return 0; }
int luna_net_linux_ws_send(void *h, int kind, const uint8_t *data, int len) { (void)h; (void)kind; (void)data; (void)len; return 2; }
int luna_net_linux_ws_close(void *h, int code, const uint8_t *reason, int rlen) { (void)h; (void)code; (void)reason; (void)rlen; return 2; }
int luna_net_linux_ws_state(void *h) { (void)h; return 3; }
void luna_net_linux_ws_release(void *h) { (void)h; }
int luna_net_linux_ws_live(void) { return 0; }
int luna_net_linux_ws_supported(void) { return 0; }
#endif
