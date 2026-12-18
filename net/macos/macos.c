/* macOS HTTP/HTTPS backend: NSURLSession (system TLS, system proxies, no
 * OpenSSL), driven through the Objective-C runtime like desktop/macos/macos.c:
 * libobjc and Foundation are opened with dlopen, so this file is plain C that
 * builds on every OS (and with no extra link flags, the binary links only
 * libSystem; Foundation is a system library resolved at run time).
 *
 * Exports the luna_net_macos_* shim ABI described by `Shim` in net/native.
 * Every request gets its own ephemeral session with no cookie storage, no
 * cache and no credential storage, so nothing leaks between requests. The
 * redirect delegate answers every redirect with nil: a hop is one request, and
 * the portable redirect policy in MoonBit (which strips credentials across
 * origins) sees every 3xx. NSURLSession calls the delegate on its own queue;
 * completion is one byte written to a pipe the MoonBit side waits on through
 * core/async, and no MoonBit memory is touched from the delegate queue.
 *
 * Streaming mode (start(..., stream=1)): the delegate pushes the response head
 * and every didReceiveData chunk into a bounded queue (the callback blocks on
 * a condition variable while the queue is full, which stops NSURLSession
 * reading the socket: backpressure) and wakes the pipe once per burst; the
 * awaiting task drains it with luna_net_macos_stream_next. In this mode
 * timeout_ms is an idle timeout (timeoutIntervalForRequest), not a limit on
 * the whole transfer. */
#include <stdint.h>
#include <stdlib.h>
#include <string.h>

#ifdef __APPLE__
#include <dlfcn.h>
#include <errno.h>
#include <fcntl.h>
#include <pthread.h>
#include <stdatomic.h>
#include <stdio.h>
#include <strings.h>
#include <unistd.h>

typedef void *Id;
typedef void *Sel;
typedef unsigned char Bool8;

enum { ST_OK = 0, ST_NETWORK = 1, ST_TLS = 2, ST_TIMEOUT = 3, ST_CANCELLED = 4, ST_TOO_LARGE = 5, ST_URL = 6, ST_SCHEME = 7 };

/* ---- Objective-C runtime plumbing ---- */
static void *send_msg;
static Id (*get_class)(const char *);
static Sel (*selector)(const char *);
static Id (*allocate_class)(Id, const char *, size_t);
static void (*register_class)(Id);
static int (*add_method)(Id, Sel, void *, const char *);
static int (*add_ivar)(Id, const char *, size_t, uint8_t, const char *);
static Id (*get_ivar)(Id, void *);
static void (*set_ivar)(Id, void *, Id);
static void *(*class_ivar)(Id, const char *);
static Id delegate_class;
static void *ivar_req;
static int objc_ok;
static pthread_once_t objc_once = PTHREAD_ONCE_INIT;
static Id cls_string, cls_url, cls_request, cls_data, cls_config, cls_queue, cls_session, cls_pool, cls_http_response;

#define SEL(name) selector(name)
#define M0(o, n) ((Id (*)(Id, Sel))send_msg)((o), SEL(n))
#define M1(o, n, a) ((Id (*)(Id, Sel, Id))send_msg)((o), SEL(n), (a))
#define M2(o, n, a, b) ((Id (*)(Id, Sel, Id, Id))send_msg)((o), SEL(n), (a), (b))
#define MV0(o, n) ((void (*)(Id, Sel))send_msg)((o), SEL(n))
#define MV1(o, n, a) ((void (*)(Id, Sel, Id))send_msg)((o), SEL(n), (a))
#define MVB(o, n, a) ((void (*)(Id, Sel, Bool8))send_msg)((o), SEL(n), (Bool8)(a))
#define MVL(o, n, a) ((void (*)(Id, Sel, long))send_msg)((o), SEL(n), (long)(a))
#define MVD(o, n, a) ((void (*)(Id, Sel, double))send_msg)((o), SEL(n), (double)(a))
#define ML0(o, n) ((long (*)(Id, Sel))send_msg)((o), SEL(n))
#define MUL0(o, n) ((unsigned long (*)(Id, Sel))send_msg)((o), SEL(n))
#define MP0(o, n) ((const void *(*)(Id, Sel))send_msg)((o), SEL(n))
#define MB1(o, n, a) ((Bool8 (*)(Id, Sel, Id))send_msg)((o), SEL(n), (a))
#define MIDX(o, n, i) ((Id (*)(Id, Sel, unsigned long))send_msg)((o), SEL(n), (i))

static Id nsstring(const char *s) { return M1(cls_string, "stringWithUTF8String:", (Id)s); }
static const char *utf8(Id s) { return s ? (const char *)MP0(s, "UTF8String") : NULL; }

/* ---- request state ---- */
static atomic_int live_reqs; /* requests started and not yet fully released */

#define STREAM_QUEUE_HIGH ((size_t)256 * 1024) /* backpressure: the delegate waits above this */

typedef struct Chunk { struct Chunk *next; size_t len; uint8_t data[]; } Chunk;

typedef struct Req {
  atomic_int refs;
  atomic_int cancel_flag;
  pthread_mutex_t lock; /* guards signaled, gate_closed, wfd writes, task and session */
  int signaled, gate_closed;
  int rfd, wfd;
  Id task, session; /* retained until the request completes */
  int64_t max_bytes; /* < 0: unlimited (streaming only) */
  /* streaming state, all guarded by `lock` */
  int stream, head_ready, head_taken, done, notified;
  Chunk *q_head, *q_tail, *cur; /* `cur` is the chunk handed to the awaiting task */
  size_t q_bytes;
  pthread_cond_t space;
  int64_t total; /* delegate queue only */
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
  free(r->body); free(r->hdrs);
  free(r);
  atomic_fetch_sub(&live_reqs, 1);
}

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

static void set_error(Req *r, int status, const char *msg) {
  r->status = status;
  snprintf(r->err, sizeof r->err, "%s", msg ? msg : "error");
}

static Id pool_new(void) { return M0(M0(cls_pool, "alloc"), "init"); }
static void pool_drain(Id pool) { MV0(pool, "drain"); }

/* ---- the delegate (a class built at run time) ---- */
typedef struct { void *isa; int flags, reserved; void (*invoke)(void *, ...); } Block;

static Req *delegate_req(Id self) { return (Req *)get_ivar(self, ivar_req); }

/* A redirect is just another response: never follow it here. */
static void on_redirect(Id self, Sel cmd, Id session, Id task, Id response, Id request, void *handler) {
  (void)self; (void)cmd; (void)session; (void)task; (void)response; (void)request;
  ((void (*)(void *, Id))((Block *)handler)->invoke)(handler, NULL);
}

static void on_response(Id self, Sel cmd, Id session, Id data_task, Id response, void *handler) {
  (void)cmd; (void)session; (void)data_task;
  Req *r = delegate_req(self);
  if (r && MB1(response, "isKindOfClass:", cls_http_response)) {
    r->http_status = (int)ML0(response, "statusCode");
    r->hdrs_len = 0;
    Id dict = M0(response, "allHeaderFields");
    Id keys = M0(dict, "allKeys");
    unsigned long n = MUL0(keys, "count");
    for (unsigned long i = 0; i < n; i++) {
      Id key = MIDX(keys, "objectAtIndex:", i);
      Id val = M1(dict, "objectForKey:", key);
      const char *k = utf8(M0(key, "description")), *v = utf8(val ? M0(val, "description") : NULL);
      if (!k || !v) continue;
      buf_append(&r->hdrs, &r->hdrs_len, &r->hdrs_cap, k, strlen(k));
      buf_append(&r->hdrs, &r->hdrs_len, &r->hdrs_cap, "\n", 1);
      buf_append(&r->hdrs, &r->hdrs_len, &r->hdrs_cap, v, strlen(v));
      buf_append(&r->hdrs, &r->hdrs_len, &r->hdrs_cap, "\n", 1);
    }
  }
  if (r && r->stream) {
    pthread_mutex_lock(&r->lock);
    r->head_ready = 1;
    pthread_mutex_unlock(&r->lock);
    notify_event(r);
  }
  ((void (*)(void *, long))((Block *)handler)->invoke)(handler, 1 /* NSURLSessionResponseAllow */);
}

static void on_data(Id self, Sel cmd, Id session, Id data_task, Id data) {
  (void)cmd; (void)session;
  Req *r = delegate_req(self);
  if (!r || r->too_large) return;
  unsigned long n = MUL0(data, "length");
  if (r->stream) {
    if (r->max_bytes >= 0 && r->total + (int64_t)n > r->max_bytes) {
      r->too_large = 1;
      MV0(data_task, "cancel");
      return;
    }
    if (n == 0) return;
    Chunk *c = malloc(sizeof *c + n);
    if (!c) { r->too_large = 1; MV0(data_task, "cancel"); return; } /* out of memory: abort the transfer */
    c->next = NULL; c->len = n;
    memcpy(c->data, MP0(data, "bytes"), n);
    pthread_mutex_lock(&r->lock);
    while (r->q_bytes >= STREAM_QUEUE_HIGH && !atomic_load(&r->cancel_flag))
      pthread_cond_wait(&r->space, &r->lock); /* backpressure: the consumer is behind */
    if (atomic_load(&r->cancel_flag)) { pthread_mutex_unlock(&r->lock); free(c); return; }
    if (r->q_tail) r->q_tail->next = c; else r->q_head = c;
    r->q_tail = c;
    r->q_bytes += n;
    pthread_mutex_unlock(&r->lock);
    r->total += (int64_t)n;
    notify_event(r);
    return;
  }
  if ((int64_t)(r->body_len + n) > r->max_bytes) {
    r->too_large = 1;
    MV0(data_task, "cancel");
    return;
  }
  if (n) buf_append(&r->body, &r->body_len, &r->body_cap, MP0(data, "bytes"), n);
}

static void on_complete(Id self, Sel cmd, Id session, Id task, Id error) {
  (void)cmd; (void)task;
  Req *r = delegate_req(self);
  if (!r) return;
  if (!error) {
    r->status = ST_OK;
  } else {
    long code = ML0(error, "code");
    const char *domain = utf8(M0(error, "domain"));
    const char *desc = utf8(M0(error, "localizedDescription"));
    if (r->too_large) {
      set_error(r, ST_TOO_LARGE, "response too large");
    } else if (atomic_load(&r->cancel_flag) || code == -999 /* NSURLErrorCancelled */) {
      set_error(r, ST_CANCELLED, "cancelled");
    } else {
      int st = ST_NETWORK;
      if (domain && strcmp(domain, "NSURLErrorDomain") == 0) {
        Id info = M0(error, "userInfo");
        if (code == -1001) st = ST_TIMEOUT;                          /* NSURLErrorTimedOut */
        else if (code >= -1206 && code <= -1200) st = ST_TLS;         /* secure connection failed .. client certificate required */
        else if (info && M1(info, "objectForKey:", nsstring("NSURLErrorFailingURLPeerTrustErrorKey"))) st = ST_TLS;
        else if (code == -1000) st = ST_URL;                         /* NSURLErrorBadURL */
        else if (code == -1002) st = ST_SCHEME;                      /* NSURLErrorUnsupportedURL */
        else if (code == -1022) desc = "App Transport Security blocked cleartext HTTP (add NSAppTransportSecurity to Info.plist)";
      }
      set_error(r, st, desc);
    }
  }
  /* Teardown: release our task/session references, let the session go (it holds
   * the delegate until invalidated), wake the waiter and drop the delegate's
   * request reference. */
  pthread_mutex_lock(&r->lock);
  Id t = r->task, s = r->session;
  r->task = NULL; r->session = NULL;
  pthread_mutex_unlock(&r->lock);
  complete(r);
  set_ivar(self, ivar_req, NULL);
  MV0(session, "finishTasksAndInvalidate");
  if (t) MV0(t, "release");
  if (s) MV0(s, "release");
  req_unref(r);
}

static void load_objc(void) {
  void *objc = dlopen("/usr/lib/libobjc.A.dylib", RTLD_NOW | RTLD_LOCAL);
  void *foundation = dlopen("/System/Library/Frameworks/Foundation.framework/Foundation", RTLD_NOW | RTLD_LOCAL);
  if (!objc || !foundation) return;
#define LOAD(var, lib, name) do { *(void **)&(var) = dlsym((lib), (name)); if (!(var)) return; } while (0)
  LOAD(send_msg, objc, "objc_msgSend"); LOAD(get_class, objc, "objc_getClass"); LOAD(selector, objc, "sel_registerName");
  LOAD(allocate_class, objc, "objc_allocateClassPair"); LOAD(register_class, objc, "objc_registerClassPair");
  LOAD(add_method, objc, "class_addMethod"); LOAD(add_ivar, objc, "class_addIvar");
  LOAD(get_ivar, objc, "object_getIvar"); LOAD(set_ivar, objc, "object_setIvar"); LOAD(class_ivar, objc, "class_getInstanceVariable");
#undef LOAD
  cls_string = get_class("NSString"); cls_url = get_class("NSURL"); cls_request = get_class("NSMutableURLRequest");
  cls_data = get_class("NSData"); cls_config = get_class("NSURLSessionConfiguration"); cls_queue = get_class("NSOperationQueue");
  cls_session = get_class("NSURLSession"); cls_pool = get_class("NSAutoreleasePool"); cls_http_response = get_class("NSHTTPURLResponse");
  Id nsobject = get_class("NSObject");
  if (!cls_string || !cls_url || !cls_request || !cls_data || !cls_config || !cls_queue || !cls_session || !cls_pool || !cls_http_response || !nsobject) return;
  delegate_class = allocate_class(nsobject, "LunaNetSessionDelegate", 0);
  if (!delegate_class) return;
  add_ivar(delegate_class, "req", sizeof(void *), 3, "^v");
  add_method(delegate_class, SEL("URLSession:task:willPerformHTTPRedirection:newRequest:completionHandler:"), (void *)on_redirect, "v@:@@@@@?");
  add_method(delegate_class, SEL("URLSession:dataTask:didReceiveResponse:completionHandler:"), (void *)on_response, "v@:@@@@?");
  add_method(delegate_class, SEL("URLSession:dataTask:didReceiveData:"), (void *)on_data, "v@:@@@");
  add_method(delegate_class, SEL("URLSession:task:didCompleteWithError:"), (void *)on_complete, "v@:@@@");
  register_class(delegate_class);
  ivar_req = class_ivar(delegate_class, "req");
  objc_ok = ivar_req != NULL;
}

/* ---- the shim ABI ---- */
static char *dup_n(const uint8_t *p, int n) {
  char *s = malloc((size_t)n + 1);
  if (!s) return NULL;
  if (n > 0) memcpy(s, p, (size_t)n);
  s[n] = 0;
  return s;
}

/* A request that failed before it started: completed at once, never touches the network. */
static void *failed_start(Req *r, int status, const char *msg) {
  set_error(r, status, msg);
  atomic_fetch_sub(&r->refs, 1); /* no delegate will hold one */
  complete(r);
  return r;
}

void *luna_net_macos_start(const uint8_t *method, int mlen, const uint8_t *url, int ulen,
                           const uint8_t *headers, int hlen, const uint8_t *body, int blen,
                           int has_body, int timeout_ms, int64_t max_bytes, int stream) {
  pthread_once(&objc_once, load_objc);
  Req *r = calloc(1, sizeof *r);
  if (!r) return NULL;
  atomic_fetch_add(&live_reqs, 1);
  int fds[2];
  if (pipe(fds) != 0) { free(r); atomic_fetch_sub(&live_reqs, 1); return NULL; }
  fcntl(fds[0], F_SETFD, FD_CLOEXEC); fcntl(fds[1], F_SETFD, FD_CLOEXEC);
  fcntl(fds[0], F_SETFL, fcntl(fds[0], F_GETFL) | O_NONBLOCK);
  fcntl(fds[1], F_SETNOSIGPIPE, 1);
  r->rfd = fds[0]; r->wfd = fds[1];
  atomic_init(&r->refs, 2); /* the caller's and the delegate's */
  atomic_init(&r->cancel_flag, 0);
  pthread_mutex_init(&r->lock, NULL);
  pthread_cond_init(&r->space, NULL);
  r->stream = stream != 0;
  r->max_bytes = (max_bytes < 0 && !r->stream) ? 0 : max_bytes;
  if (!objc_ok) return failed_start(r, ST_NETWORK, "Foundation (NSURLSession) is not available");

  char *verb = dup_n(method, mlen), *url_c = dup_n(url, ulen), *blob = dup_n(headers, hlen);
  if (!verb || !url_c || !blob) { free(verb); free(url_c); free(blob); return failed_start(r, ST_NETWORK, "out of memory"); }
  Id pool = pool_new();
  void *result = r;
  Id nsurl = M1(cls_url, "URLWithString:", nsstring(url_c));
  const char *scheme = nsurl ? utf8(M0(nsurl, "scheme")) : NULL;
  if (!nsurl || !scheme) {
    failed_start(r, ST_URL, "invalid URL");
  } else if (strcasecmp(scheme, "http") != 0 && strcasecmp(scheme, "https") != 0) {
    failed_start(r, ST_SCHEME, "unsupported scheme");
  } else {
    double seconds = timeout_ms > 0 ? timeout_ms / 1000.0 : 365.0 * 24 * 3600;
    Id config = M0(cls_config, "ephemeralSessionConfiguration");
    MV1(config, "setHTTPCookieStorage:", NULL);
    MVB(config, "setHTTPShouldSetCookies:", 0);
    MVL(config, "setHTTPCookieAcceptPolicy:", 1); /* NSHTTPCookieAcceptPolicyNever */
    MV1(config, "setURLCache:", NULL);
    MV1(config, "setURLCredentialStorage:", NULL);
    MVL(config, "setRequestCachePolicy:", 4); /* NSURLRequestReloadIgnoringLocalAndRemoteCacheData */
    /* a stream is bounded by silence (the request timeout is an idle timeout), not by total time */
    MVD(config, "setTimeoutIntervalForRequest:", seconds);
    MVD(config, "setTimeoutIntervalForResource:", stream ? 365.0 * 24 * 3600 : seconds);
    MVB(config, "setWaitsForConnectivity:", 0);

    Id req = M1(cls_request, "requestWithURL:", nsurl);
    MVL(req, "setCachePolicy:", 4);
    MVD(req, "setTimeoutInterval:", seconds);
    MVB(req, "setHTTPShouldHandleCookies:", 0);
    MV1(req, "setHTTPMethod:", nsstring(verb));
    for (char *p = blob; *p;) {
      char *nl = strchr(p, '\n');
      if (!nl) break;
      char *vend = strchr(nl + 1, '\n');
      if (!vend) break;
      *nl = 0; *vend = 0;
      M2(req, "addValue:forHTTPHeaderField:", nsstring(nl + 1), nsstring(p));
      p = vend + 1;
    }
    int is_body_method = strcmp(verb, "POST") == 0 || strcmp(verb, "PUT") == 0 || strcmp(verb, "PATCH") == 0;
    if (has_body || is_body_method) {
      Id data = ((Id (*)(Id, Sel, const void *, unsigned long))send_msg)(cls_data, SEL("dataWithBytes:length:"), has_body ? body : (const uint8_t *)"", has_body ? (unsigned long)blen : 0UL);
      MV1(req, "setHTTPBody:", data);
    }

    Id delegate = M0(M0(delegate_class, "alloc"), "init");
    set_ivar(delegate, ivar_req, (Id)r);
    Id queue = M0(M0(cls_queue, "alloc"), "init");
    MVL(queue, "setMaxConcurrentOperationCount:", 1);
    Id session = ((Id (*)(Id, Sel, Id, Id, Id))send_msg)(cls_session, SEL("sessionWithConfiguration:delegate:delegateQueue:"), config, delegate, queue);
    Id task = M1(session, "dataTaskWithRequest:", req);
    pthread_mutex_lock(&r->lock);
    r->session = M0(session, "retain");
    r->task = M0(task, "retain");
    pthread_mutex_unlock(&r->lock);
    MV0(delegate, "release"); /* the session keeps the delegate and the queue until it is invalidated */
    MV0(queue, "release");
    MV0(task, "resume");
  }
  pool_drain(pool);
  free(verb); free(url_c); free(blob);
  return result;
}

int luna_net_macos_valid(void *h) { return h != NULL; }
int luna_net_macos_fd(void *h) { int fd = ((Req *)h)->rfd; ((Req *)h)->rfd = -1; return fd; }

void luna_net_macos_cancel(void *h) {
  Req *r = h;
  atomic_store(&r->cancel_flag, 1);
  pthread_mutex_lock(&r->lock);
  pthread_cond_broadcast(&r->space); /* a delegate callback parked on backpressure */
  Id t = r->task ? M0(r->task, "retain") : NULL;
  Id s = r->session ? M0(r->session, "retain") : NULL;
  pthread_mutex_unlock(&r->lock);
  if (t || s) {
    Id pool = pool_new();
    if (t) MV0(t, "cancel");
    if (s && r->stream) MV0(s, "invalidateAndCancel"); /* drop the connection now */
    if (t) MV0(t, "release");
    if (s) MV0(s, "release");
    pool_drain(pool);
  }
  /* wake the waiter now; the delegate callback finishes the teardown */
  if (r->stream) notify_event(r); else signal_done(r);
}

/* Streaming: the next event for the awaiting task. 0 nothing yet (the wake-up
 * flag is re-armed: wait on the pipe), 1 head ready (http_status and part 1
 * are valid), 2 a body chunk (part 3), 3 finished (status() is valid), 4
 * cancelled. Chunks queued before the end are delivered before 3. */
int luna_net_macos_stream_next(void *h) {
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

void luna_net_macos_close_gate(void *h) {
  Req *r = h;
  pthread_mutex_lock(&r->lock);
  r->gate_closed = 1;
  pthread_mutex_unlock(&r->lock);
}

int luna_net_macos_status(void *h) { return ((Req *)h)->status; }
int luna_net_macos_http_status(void *h) { return ((Req *)h)->http_status; }

int luna_net_macos_part_len(void *h, int part) {
  Req *r = h;
  switch (part) {
  case 0: return (int)strlen(r->err);
  case 1: return (int)r->hdrs_len;
  case 2: return (int)r->body_len;
  case 3: return r->cur ? (int)r->cur->len : 0;
  default: return 0;
  }
}

int luna_net_macos_part_copy(void *h, int part, uint8_t *dst, int cap) {
  Req *r = h;
  const void *src = NULL;
  int n = luna_net_macos_part_len(h, part);
  if (part == 0) src = r->err; else if (part == 1) src = r->hdrs; else if (part == 2) src = r->body; else if (part == 3 && r->cur) src = r->cur->data;
  if (n > cap) n = cap;
  if (n > 0 && src) memcpy(dst, src, (size_t)n); else n = 0;
  return n;
}

void luna_net_macos_release(void *h) { req_unref((Req *)h); }

/* Test hook: requests not yet fully released (MoonBit side and delegate). */
int luna_net_macos_live(void) { return atomic_load(&live_reqs); }
int luna_net_macos_supported(void) { return 1; }

#else /* !__APPLE__: the symbols exist so every platform links; they never run */
void *luna_net_macos_start(const uint8_t *method, int mlen, const uint8_t *url, int ulen,
                           const uint8_t *headers, int hlen, const uint8_t *body, int blen,
                           int has_body, int timeout_ms, int64_t max_bytes, int stream) {
  (void)stream; (void)method; (void)mlen; (void)url; (void)ulen; (void)headers; (void)hlen; (void)body; (void)blen;
  (void)has_body; (void)timeout_ms; (void)max_bytes;
  return NULL;
}
int luna_net_macos_valid(void *h) { (void)h; return 0; }
int luna_net_macos_stream_next(void *h) { (void)h; return 3; }
int luna_net_macos_fd(void *h) { (void)h; return -1; }
void luna_net_macos_cancel(void *h) { (void)h; }
void luna_net_macos_close_gate(void *h) { (void)h; }
int luna_net_macos_status(void *h) { (void)h; return 1; }
int luna_net_macos_http_status(void *h) { (void)h; return 0; }
int luna_net_macos_part_len(void *h, int part) { (void)h; (void)part; return 0; }
int luna_net_macos_part_copy(void *h, int part, uint8_t *dst, int cap) { (void)h; (void)part; (void)dst; (void)cap; return 0; }
void luna_net_macos_release(void *h) { (void)h; }
int luna_net_macos_live(void) { return 0; }
int luna_net_macos_supported(void) { return 0; }
#endif
