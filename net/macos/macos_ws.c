/* macOS WebSocket backend: NSURLSessionWebSocketTask (macOS 10.15+; system TLS,
 * system proxies and trust store, no OpenSSL), driven through the Objective-C
 * runtime exactly like macos.c: libobjc and Foundation are opened with dlopen,
 * so this file is plain C that builds on every OS and the binary links only
 * libSystem (the deployment target stays 13.0; the Block ABI symbols come from
 * libSystem itself).
 *
 * Exports the luna_net_macos_ws_* ABI described by `WsShim` in net/native.
 * Every connection gets its own ephemeral session (no cookie, cache or
 * credential storage) and a serial delegate queue. The delegate reports the
 * open (with the negotiated subprotocol), the close (code and reason) and the
 * completion; the receive loop re-arms receiveMessageWithCompletionHandler:
 * only while the consumer is keeping up (back-pressure); sends are accounted
 * against a bounded byte budget and released by their completion handlers.
 * Everything reaches MoonBit as events in a queue plus one coalesced byte on a
 * pipe that core/async waits on; no MoonBit memory is touched from the
 * delegate queue.
 *
 * The completion handlers NSURLSession wants are Objective-C blocks. We build
 * them by hand as stack blocks (isa = _NSConcreteStackBlock, no copy/dispose
 * helpers, captured values are a pointer and an integer): the framework copies
 * them with Block_copy, which duplicates `descriptor->size` bytes. Each
 * handler owns one reference to the connection and drops it when it has run.
 *
 * One small helper thread per connection implements the connect timeout and
 * the heartbeat (a condition variable with a timeout), so no run loop is
 * needed. */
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
#include <sys/time.h>
#include <unistd.h>

typedef void *Id;
typedef void *Sel;
typedef unsigned char Bool8;

enum { EV_OPEN = 1, EV_TEXT = 2, EV_BINARY = 3, EV_PONG = 4, EV_ERROR = 5, EV_CLOSED = 6 };
enum { ER_NETWORK = 1, ER_TLS = 2, ER_TIMEOUT = 3, ER_CANCELLED = 4, ER_HANDSHAKE = 5, ER_PROTOCOL = 6, ER_TOO_LARGE = 7, ER_UNSUPPORTED = 8, ER_URL = 9, ER_SCHEME = 10 };
enum { S_CONNECTING = 0, S_OPEN = 1, S_CLOSING = 2, S_CLOSED = 3 };

#define OUT_LIMIT ((size_t)8 * 1024 * 1024)
#define IN_HIGH ((size_t)2 * 1024 * 1024)
#define IN_LOW ((size_t)512 * 1024)

/* ---- Objective-C runtime plumbing (as in macos.c) ---- */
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
static void *block_stack_isa; /* &_NSConcreteStackBlock */
static Id delegate_class;
static void *ivar_ws;
static int objc_ok;
static pthread_once_t objc_once = PTHREAD_ONCE_INIT;
static Id cls_string, cls_url, cls_request, cls_data, cls_config, cls_queue, cls_session, cls_pool, cls_http_response, cls_ws_message;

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
static Id nsdata(const void *p, size_t n) {
  return ((Id (*)(Id, Sel, const void *, unsigned long))send_msg)(cls_data, SEL("dataWithBytes:length:"), n ? p : (const void *)"", (unsigned long)n);
}
static Id pool_new(void) { return M0(M0(cls_pool, "alloc"), "init"); }
static void pool_drain(Id pool) { MV0(pool, "drain"); }

/* ---- connection state ---- */
static atomic_int live_ws;

typedef struct Ev { struct Ev *next; int kind, code, flag; size_t len; uint8_t *data; } Ev;

typedef struct Ws {
  atomic_int refs, cancel_flag;
  pthread_mutex_t lock; /* guards everything below */
  pthread_cond_t timer_cv;
  int gate_closed, notified, terminal;
  int rfd, wfd;
  int state;
  Id task, session; /* retained while the connection lives */
  Ev *ev_head, *ev_tail, *cur;
  size_t in_bytes;
  int throttled, receiving;
  size_t out_bytes;
  int opened, timer_running;
  int close_requested, close_code, close_deferred, sends_pending;
  char close_reason[128];
  char *url, *headers, *protocols;
  int connect_timeout_ms, heartbeat_ms;
  int64_t max_msg;
  int64_t last_rx_ms, last_ping_ms;
} Ws;

static int64_t now_ms(void) {
  struct timeval tv;
  gettimeofday(&tv, NULL);
  return (int64_t)tv.tv_sec * 1000 + tv.tv_usec / 1000;
}

static void ws_unref(Ws *w) {
  if (atomic_fetch_sub(&w->refs, 1) != 1) return;
  if (w->wfd >= 0) close(w->wfd);
  if (w->rfd >= 0) close(w->rfd);
  pthread_mutex_destroy(&w->lock);
  pthread_cond_destroy(&w->timer_cv);
  while (w->ev_head) { Ev *e = w->ev_head; w->ev_head = e->next; free(e->data); free(e); }
  if (w->cur) { free(w->cur->data); free(w->cur); }
  free(w->url); free(w->headers); free(w->protocols);
  free(w);
  atomic_fetch_sub(&live_ws, 1);
}

static void notify_locked(Ws *w) {
  if (!w->gate_closed && !w->notified) {
    w->notified = 1;
    char c = 'x';
    ssize_t n;
    do { n = write(w->wfd, &c, 1); } while (n < 0 && errno == EINTR);
  }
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

/* The connection is over: queue `Error` (when err != 0) and `Closed` exactly once. */
static void finish(Ws *w, int err, int err_flag, const char *err_msg, int code, const char *reason, size_t rlen, int clean) {
  pthread_mutex_lock(&w->lock);
  if (!w->terminal) {
    w->terminal = 1;
    w->state = S_CLOSED;
    if (err) push_locked(w, EV_ERROR, err, err_flag, err_msg, strlen(err_msg));
    push_locked(w, EV_CLOSED, code, clean, reason, rlen);
    pthread_cond_broadcast(&w->timer_cv);
  }
  pthread_mutex_unlock(&w->lock);
}

static void finish_error(Ws *w, int err, int err_flag, const char *msg) {
  finish(w, err, err_flag, msg, 1006, "", 0, 0);
}

/* ---- hand-made blocks ---- */
typedef struct { unsigned long reserved, size; } BlockDesc;
typedef struct { void *isa; int flags, reserved; void *invoke; BlockDesc *desc; } BlockHead;

typedef struct { BlockHead h; Ws *w; } WsBlock;              /* captures the connection */
typedef struct { BlockHead h; Ws *w; size_t n; } WsSizeBlock; /* ... and a byte count */

static BlockDesc desc_ws = { 0, sizeof(WsBlock) };
static BlockDesc desc_ws_size = { 0, sizeof(WsSizeBlock) };

static void ws_task_stop(Ws *w); /* forward */

static void arm_receive(Ws *w);

/* receiveMessageWithCompletionHandler: (NSURLSessionWebSocketMessage *, NSError *) */
static void on_receive(WsBlock *b, Id message, Id error) {
  Ws *w = b->w;
  if (message && !error) {
    long type = ML0(message, "type"); /* 0 data, 1 string */
    int kind = type == 1 ? EV_TEXT : EV_BINARY;
    if (type == 1) {
      Id s = M0(message, "string");
      const char *p = utf8(s);
      push_event(w, kind, p ? p : "", p ? strlen(p) : 0);
    } else {
      Id d = M0(message, "data");
      push_event(w, kind, d ? MP0(d, "bytes") : "", d ? MUL0(d, "length") : 0);
    }
    pthread_mutex_lock(&w->lock);
    w->last_rx_ms = now_ms();
    w->receiving = 0;
    int more = !w->terminal && !atomic_load(&w->cancel_flag);
    if (more && w->in_bytes >= IN_HIGH) { w->throttled = 1; more = 0; }
    pthread_mutex_unlock(&w->lock);
    if (more) arm_receive(w);
  } else {
    /* The task failed or closed: the delegate reports why (didClose / didComplete). */
    pthread_mutex_lock(&w->lock);
    w->receiving = 0;
    pthread_mutex_unlock(&w->lock);
  }
  ws_unref(w);
}

static void arm_receive(Ws *w) {
  Id task;
  pthread_mutex_lock(&w->lock);
  task = (w->receiving || w->terminal || !w->task || !w->opened) ? NULL : M0(w->task, "retain");
  if (task) { w->receiving = 1; atomic_fetch_add(&w->refs, 1); }
  pthread_mutex_unlock(&w->lock);
  if (!task) return;
  WsBlock blk = { { block_stack_isa, 0, 0, (void *)on_receive, &desc_ws }, w };
  Id pool = pool_new();
  MV1(task, "receiveMessageWithCompletionHandler:", (Id)&blk);
  MV0(task, "release");
  pool_drain(pool);
}

/* Send the close frame (after every queued message went out, so nothing a
 * caller sent before close() is cut off). */
static void task_close(Ws *w) {
  pthread_mutex_lock(&w->lock);
  Id task = w->task ? M0(w->task, "retain") : NULL;
  int code = w->close_code, n = (int)strlen(w->close_reason);
  char reason[128];
  memcpy(reason, w->close_reason, sizeof reason);
  pthread_mutex_unlock(&w->lock);
  if (!task) return;
  Id pool = pool_new();
  ((void (*)(Id, Sel, long, Id))send_msg)(task, SEL("cancelWithCloseCode:reason:"), (long)code, n ? nsdata(reason, (size_t)n) : NULL);
  MV0(task, "release");
  pool_drain(pool);
}

/* sendMessage:completionHandler: (NSError *) */
static void on_sent(WsSizeBlock *b, Id error) {
  (void)error;
  Ws *w = b->w;
  pthread_mutex_lock(&w->lock);
  w->out_bytes = w->out_bytes >= b->n ? w->out_bytes - b->n : 0;
  if (w->sends_pending > 0) w->sends_pending--;
  int run_close = w->close_deferred && w->sends_pending == 0 && !w->terminal;
  if (run_close) w->close_deferred = 0;
  pthread_mutex_unlock(&w->lock);
  if (run_close) task_close(w);
  ws_unref(w);
}

/* sendPingWithPongReceiveHandler: (NSError *) */
static void on_pong(WsBlock *b, Id error) {
  Ws *w = b->w;
  if (!error) {
    pthread_mutex_lock(&w->lock);
    w->last_rx_ms = now_ms();
    pthread_mutex_unlock(&w->lock);
    push_event(w, EV_PONG, "", 0); /* NSURLSession does not expose the pong payload */
  }
  ws_unref(w);
}

static void send_ping_task(Ws *w) {
  Id task;
  pthread_mutex_lock(&w->lock);
  task = (w->terminal || !w->task) ? NULL : M0(w->task, "retain");
  if (task) atomic_fetch_add(&w->refs, 1);
  pthread_mutex_unlock(&w->lock);
  if (!task) return;
  WsBlock blk = { { block_stack_isa, 0, 0, (void *)on_pong, &desc_ws }, w };
  Id pool = pool_new();
  MV1(task, "sendPingWithPongReceiveHandler:", (Id)&blk);
  MV0(task, "release");
  pool_drain(pool);
}

/* ---- the delegate ---- */
static Ws *delegate_ws(Id self) { return (Ws *)get_ivar(self, ivar_ws); }

static void on_redirect(Id self, Sel cmd, Id session, Id task, Id response, Id request, void *handler) {
  (void)self; (void)cmd; (void)session; (void)task; (void)response; (void)request;
  ((void (*)(void *, Id))((BlockHead *)handler)->invoke)(handler, NULL); /* a WebSocket handshake never follows redirects */
}

static void on_open(Id self, Sel cmd, Id session, Id task, Id protocol) {
  (void)cmd; (void)session; (void)task;
  Ws *w = delegate_ws(self);
  if (!w) return;
  const char *p = protocol ? utf8(protocol) : NULL;
  pthread_mutex_lock(&w->lock);
  int fire = !w->terminal && !w->opened;
  if (fire) {
    w->opened = 1;
    w->state = w->close_requested ? S_CLOSING : S_OPEN;
    w->last_rx_ms = now_ms();
    push_locked(w, EV_OPEN, 0, 0, p ? p : "", p ? strlen(p) : 0);
    pthread_cond_broadcast(&w->timer_cv);
  }
  pthread_mutex_unlock(&w->lock);
  if (fire) arm_receive(w);
}

static void on_close(Id self, Sel cmd, Id session, Id task, long code, Id reason) {
  (void)cmd; (void)session; (void)task;
  Ws *w = delegate_ws(self);
  if (!w) return;
  size_t rl = reason ? MUL0(reason, "length") : 0;
  const void *rp = reason ? MP0(reason, "bytes") : NULL;
  if (code == 1009) { finish(w, ER_TOO_LARGE, 0, "message too large", 1009, (const char *)rp, rl, 0); return; }
  int clean = code != 1006 && code != 1015;
  if (code == 0) code = 1005; /* NSURLSessionWebSocketCloseCodeInvalid: no status was sent */
  finish(w, 0, 0, "", (int)code, rp ? (const char *)rp : "", rp ? rl : 0, clean);
}

static int classify_error(Id error, long *code_out, const char **desc_out) {
  long code = ML0(error, "code");
  const char *domain = utf8(M0(error, "domain"));
  const char *desc = utf8(M0(error, "localizedDescription"));
  int st = ER_NETWORK;
  if (domain && strcmp(domain, "NSURLErrorDomain") == 0) {
    Id info = M0(error, "userInfo");
    if (code == -1001) st = ER_TIMEOUT;
    else if (code >= -1206 && code <= -1200) st = ER_TLS;
    else if (info && M1(info, "objectForKey:", nsstring("NSURLErrorFailingURLPeerTrustErrorKey"))) st = ER_TLS;
    else if (code == -1000) st = ER_URL;
    else if (code == -1002) st = ER_SCHEME;
    else if (code == -1022) desc = "App Transport Security blocked cleartext ws:// (add NSAppTransportSecurity to Info.plist)";
  }
  *code_out = code;
  *desc_out = desc ? desc : "error";
  return st;
}

static void on_complete(Id self, Sel cmd, Id session, Id task, Id error) {
  (void)cmd;
  Ws *w = delegate_ws(self);
  if (!w) return;
  pthread_mutex_lock(&w->lock);
  int was_open = w->opened, term = w->terminal, closing = w->close_requested;
  int ccode = w->close_code;
  char creason[128];
  memcpy(creason, w->close_reason, sizeof creason);
  pthread_mutex_unlock(&w->lock);
  if (!term) {
    if (error) {
      long code; const char *desc;
      int st = classify_error(error, &code, &desc);
      Id resp = was_open ? NULL : M0(task, "response");
      if (resp && MB1(resp, "isKindOfClass:", cls_http_response)) {
        long status = ML0(resp, "statusCode");
        if (status != 101 && status > 0) {
          const char *phrase = utf8(((Id (*)(Id, Sel, long))send_msg)(get_class("NSHTTPURLResponse"), SEL("localizedStringForStatusCode:"), status));
          finish(w, ER_HANDSHAKE, (int)status, phrase ? phrase : "handshake refused", 1006, "", 0, 0);
          goto teardown;
        }
      }
      if (atomic_load(&w->cancel_flag) || code == -999) {
        if (closing && was_open) finish(w, 0, 0, "", ccode, creason, strlen(creason), 1);
        else finish_error(w, ER_CANCELLED, 0, "cancelled");
      } else {
        finish_error(w, st, 0, desc);
      }
    } else if (closing && was_open) {
      finish(w, 0, 0, "", ccode, creason, strlen(creason), 1);
    } else {
      finish_error(w, ER_NETWORK, 0, "connection ended");
    }
  }
teardown:;
  pthread_mutex_lock(&w->lock);
  Id t = w->task, s = w->session;
  w->task = NULL; w->session = NULL;
  pthread_mutex_unlock(&w->lock);
  MV0(session, "finishTasksAndInvalidate");
  if (t) MV0(t, "release");
  if (s) MV0(s, "release");
}

/* Called once the session is invalidated: nothing will call the delegate again. */
static void on_invalid(Id self, Sel cmd, Id session, Id error) {
  (void)cmd; (void)session; (void)error;
  Ws *w = delegate_ws(self);
  if (!w) return;
  set_ivar(self, ivar_ws, NULL);
  ws_unref(w); /* the delegate's reference */
}

static void load_objc(void) {
  void *objc = dlopen("/usr/lib/libobjc.A.dylib", RTLD_NOW | RTLD_LOCAL);
  void *foundation = dlopen("/System/Library/Frameworks/Foundation.framework/Foundation", RTLD_NOW | RTLD_LOCAL);
  void *sys = dlopen("/usr/lib/libSystem.B.dylib", RTLD_NOW | RTLD_LOCAL);
  if (!objc || !foundation || !sys) return;
#define LOAD(var, lib, name) do { *(void **)&(var) = dlsym((lib), (name)); if (!(var)) return; } while (0)
  LOAD(send_msg, objc, "objc_msgSend"); LOAD(get_class, objc, "objc_getClass"); LOAD(selector, objc, "sel_registerName");
  LOAD(allocate_class, objc, "objc_allocateClassPair"); LOAD(register_class, objc, "objc_registerClassPair");
  LOAD(add_method, objc, "class_addMethod"); LOAD(add_ivar, objc, "class_addIvar");
  LOAD(get_ivar, objc, "object_getIvar"); LOAD(set_ivar, objc, "object_setIvar"); LOAD(class_ivar, objc, "class_getInstanceVariable");
  LOAD(block_stack_isa, sys, "_NSConcreteStackBlock");
#undef LOAD
  cls_string = get_class("NSString"); cls_url = get_class("NSURL"); cls_request = get_class("NSMutableURLRequest");
  cls_data = get_class("NSData"); cls_config = get_class("NSURLSessionConfiguration"); cls_queue = get_class("NSOperationQueue");
  cls_session = get_class("NSURLSession"); cls_pool = get_class("NSAutoreleasePool"); cls_http_response = get_class("NSHTTPURLResponse");
  cls_ws_message = get_class("NSURLSessionWebSocketMessage"); /* macOS 10.15+ */
  Id nsobject = get_class("NSObject");
  if (!cls_string || !cls_url || !cls_request || !cls_data || !cls_config || !cls_queue || !cls_session || !cls_pool || !cls_http_response || !cls_ws_message || !nsobject) return;
  delegate_class = allocate_class(nsobject, "LunaNetWsDelegate", 0);
  if (!delegate_class) return;
  add_ivar(delegate_class, "ws", sizeof(void *), 3, "^v");
  add_method(delegate_class, SEL("URLSession:task:willPerformHTTPRedirection:newRequest:completionHandler:"), (void *)on_redirect, "v@:@@@@@?");
  add_method(delegate_class, SEL("URLSession:webSocketTask:didOpenWithProtocol:"), (void *)on_open, "v@:@@@");
  add_method(delegate_class, SEL("URLSession:webSocketTask:didCloseWithCode:reason:"), (void *)on_close, "v@:@@q@");
  add_method(delegate_class, SEL("URLSession:task:didCompleteWithError:"), (void *)on_complete, "v@:@@@");
  add_method(delegate_class, SEL("URLSession:didBecomeInvalidWithError:"), (void *)on_invalid, "v@:@@");
  register_class(delegate_class);
  ivar_ws = class_ivar(delegate_class, "ws");
  objc_ok = ivar_ws != NULL;
}

/* ---- the connect-timeout / heartbeat helper thread ---- */
static void ws_task_stop(Ws *w) {
  pthread_mutex_lock(&w->lock);
  Id t = w->task ? M0(w->task, "retain") : NULL;
  Id s = w->session ? M0(w->session, "retain") : NULL;
  pthread_mutex_unlock(&w->lock);
  if (t || s) {
    Id pool = pool_new();
    if (t) MV0(t, "cancel");
    if (s) MV0(s, "invalidateAndCancel"); /* drop the connection now */
    if (t) MV0(t, "release");
    if (s) MV0(s, "release");
    pool_drain(pool);
  }
}

static void *timer_thread(void *arg) {
  Ws *w = arg;
  int64_t start = now_ms();
  pthread_mutex_lock(&w->lock);
  while (!w->terminal) {
    int64_t now = now_ms();
    int64_t wake = now + 1000;
    int ping = 0, dead = 0, timeout = 0;
    if (!w->opened) {
      if (w->connect_timeout_ms > 0) {
        int64_t dl = start + w->connect_timeout_ms;
        if (now >= dl) { timeout = 1; } else if (dl < wake) wake = dl;
      }
    } else if (w->heartbeat_ms > 0 && w->state == S_OPEN) {
      if (now - w->last_rx_ms > 2LL * w->heartbeat_ms) dead = 1;
      else if (now - w->last_ping_ms >= w->heartbeat_ms) { ping = 1; w->last_ping_ms = now; }
      int64_t next = w->last_ping_ms + w->heartbeat_ms;
      if (next < wake) wake = next;
    } else if (w->opened && w->heartbeat_ms <= 0) {
      break; /* nothing left to time */
    }
    if (timeout || dead) {
      pthread_mutex_unlock(&w->lock);
      finish_error(w, ER_TIMEOUT, 0, timeout ? "connect timed out" : "heartbeat: no pong from the server");
      ws_task_stop(w);
      pthread_mutex_lock(&w->lock);
      break;
    }
    if (ping) {
      pthread_mutex_unlock(&w->lock);
      send_ping_task(w);
      pthread_mutex_lock(&w->lock);
      continue;
    }
    struct timespec ts;
    int64_t abs_ms = now_ms() + (wake - now > 0 ? wake - now : 1);
    ts.tv_sec = (time_t)(abs_ms / 1000); ts.tv_nsec = (long)(abs_ms % 1000) * 1000000L;
    pthread_cond_timedwait(&w->timer_cv, &w->lock, &ts);
  }
  w->timer_running = 0;
  pthread_mutex_unlock(&w->lock);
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

void *luna_net_macos_ws_open(const uint8_t *url, int ulen, const uint8_t *headers, int hlen,
                             const uint8_t *protocols, int plen, int connect_timeout_ms,
                             int64_t max_message, int heartbeat_ms) {
  pthread_once(&objc_once, load_objc);
  Ws *w = calloc(1, sizeof *w);
  if (!w) return NULL;
  atomic_fetch_add(&live_ws, 1);
  int fds[2];
  if (pipe(fds) != 0) { free(w); atomic_fetch_sub(&live_ws, 1); return NULL; }
  fcntl(fds[0], F_SETFD, FD_CLOEXEC); fcntl(fds[1], F_SETFD, FD_CLOEXEC);
  fcntl(fds[0], F_SETFL, fcntl(fds[0], F_GETFL) | O_NONBLOCK);
  fcntl(fds[1], F_SETNOSIGPIPE, 1);
  w->rfd = fds[0]; w->wfd = fds[1];
  atomic_init(&w->refs, 1); /* the caller's */
  atomic_init(&w->cancel_flag, 0);
  pthread_mutex_init(&w->lock, NULL);
  pthread_cond_init(&w->timer_cv, NULL);
  w->url = dup_n(url, ulen); w->headers = dup_n(headers, hlen); w->protocols = dup_n(protocols, plen);
  w->connect_timeout_ms = connect_timeout_ms;
  w->heartbeat_ms = heartbeat_ms;
  w->max_msg = max_message > 0 ? max_message : (int64_t)16 * 1024 * 1024;
  w->state = S_CONNECTING;
  w->last_rx_ms = w->last_ping_ms = now_ms();
  if (!w->url || !w->headers || !w->protocols) { ws_unref(w); return NULL; }
  if (!objc_ok) { finish_error(w, ER_NETWORK, 0, "Foundation (NSURLSessionWebSocketTask, macOS 10.15+) is not available"); return w; }

  Id pool = pool_new();
  Id nsurl = M1(cls_url, "URLWithString:", nsstring(w->url));
  const char *scheme = nsurl ? utf8(M0(nsurl, "scheme")) : NULL;
  if (!nsurl || !scheme) {
    finish_error(w, ER_URL, 0, "invalid URL");
  } else if (strcasecmp(scheme, "ws") != 0 && strcasecmp(scheme, "wss") != 0) {
    finish_error(w, ER_SCHEME, 0, "unsupported scheme");
  } else {
    double forever = 365.0 * 24 * 3600;
    Id config = M0(cls_config, "ephemeralSessionConfiguration");
    MV1(config, "setHTTPCookieStorage:", NULL);
    MVB(config, "setHTTPShouldSetCookies:", 0);
    MVL(config, "setHTTPCookieAcceptPolicy:", 1);
    MV1(config, "setURLCache:", NULL);
    MV1(config, "setURLCredentialStorage:", NULL);
    MVL(config, "setRequestCachePolicy:", 4);
    MVD(config, "setTimeoutIntervalForRequest:", forever); /* the connect timeout is ours; a quiet socket is fine */
    MVD(config, "setTimeoutIntervalForResource:", forever);
    MVB(config, "setWaitsForConnectivity:", 0);

    Id req = M1(cls_request, "requestWithURL:", nsurl);
    MVD(req, "setTimeoutInterval:", forever);
    MVB(req, "setHTTPShouldHandleCookies:", 0);
    for (char *p = w->headers; *p;) {
      char *nl = strchr(p, '\n');
      if (!nl) break;
      char *vend = strchr(nl + 1, '\n');
      if (!vend) break;
      *nl = 0; *vend = 0;
      M2(req, "addValue:forHTTPHeaderField:", nsstring(nl + 1), nsstring(p));
      *nl = '\n'; *vend = '\n';
      p = vend + 1;
    }
    if (w->protocols[0]) {
      /* "a,b" -> "a, b" */
      size_t pl = strlen(w->protocols);
      char *joined = malloc(pl * 2 + 1);
      if (joined) {
        size_t o = 0;
        for (size_t i = 0; i < pl; i++) { joined[o++] = w->protocols[i]; if (w->protocols[i] == ',') joined[o++] = ' '; }
        joined[o] = 0;
        M2(req, "setValue:forHTTPHeaderField:", nsstring(joined), nsstring("Sec-WebSocket-Protocol"));
        free(joined);
      }
    }

    Id delegate = M0(M0(delegate_class, "alloc"), "init");
    atomic_fetch_add(&w->refs, 1); /* the delegate's, dropped in didBecomeInvalidWithError: */
    set_ivar(delegate, ivar_ws, (Id)w);
    Id queue = M0(M0(cls_queue, "alloc"), "init");
    MVL(queue, "setMaxConcurrentOperationCount:", 1);
    Id session = ((Id (*)(Id, Sel, Id, Id, Id))send_msg)(cls_session, SEL("sessionWithConfiguration:delegate:delegateQueue:"), config, delegate, queue);
    Id task = M1(session, "webSocketTaskWithRequest:", req);
    MVL(task, "setMaximumMessageSize:", (long)(w->max_msg > 0x7fffffffL ? 0x7fffffffL : w->max_msg));
    pthread_mutex_lock(&w->lock);
    w->session = M0(session, "retain");
    w->task = M0(task, "retain");
    pthread_mutex_unlock(&w->lock);
    MV0(delegate, "release"); /* the session keeps the delegate and the queue until it is invalidated */
    MV0(queue, "release");
    if (connect_timeout_ms > 0 || heartbeat_ms > 0) {
      atomic_fetch_add(&w->refs, 1); /* the timer thread's */
      w->timer_running = 1;
      pthread_t th;
      pthread_attr_t attr;
      pthread_attr_init(&attr);
      pthread_attr_setdetachstate(&attr, PTHREAD_CREATE_DETACHED);
      if (pthread_create(&th, &attr, timer_thread, w) != 0) { w->timer_running = 0; ws_unref(w); }
      pthread_attr_destroy(&attr);
    }
    MV0(task, "resume");
  }
  pool_drain(pool);
  return w;
}

int luna_net_macos_ws_valid(void *h) { return h != NULL; }
int luna_net_macos_ws_fd(void *h) { int fd = ((Ws *)h)->rfd; ((Ws *)h)->rfd = -1; return fd; }

void luna_net_macos_ws_cancel(void *h) {
  Ws *w = h;
  atomic_store(&w->cancel_flag, 1);
  finish(w, ER_CANCELLED, 0, "cancelled", 1006, "", 0, 0);
  ws_task_stop(w);
}

void luna_net_macos_ws_close_gate(void *h) {
  Ws *w = h;
  pthread_mutex_lock(&w->lock);
  w->gate_closed = 1;
  pthread_mutex_unlock(&w->lock);
}

int luna_net_macos_ws_next(void *h) {
  Ws *w = h;
  int k = 0, rearm = 0;
  pthread_mutex_lock(&w->lock);
  if (w->cur) { free(w->cur->data); free(w->cur); w->cur = NULL; }
  if (w->ev_head) {
    Ev *e = w->ev_head;
    w->ev_head = e->next;
    if (!w->ev_head) w->ev_tail = NULL;
    w->in_bytes -= e->len;
    w->cur = e;
    k = e->kind;
    if (w->throttled && w->in_bytes < IN_LOW) { w->throttled = 0; rearm = 1; }
  } else {
    w->notified = 0;
  }
  pthread_mutex_unlock(&w->lock);
  if (rearm) arm_receive(w);
  return k;
}

int luna_net_macos_ws_event_code(void *h) { Ws *w = h; return w->cur ? w->cur->code : 0; }
int luna_net_macos_ws_event_flag(void *h) { Ws *w = h; return w->cur ? w->cur->flag : 0; }
int luna_net_macos_ws_part_len(void *h) { Ws *w = h; return w->cur ? (int)w->cur->len : 0; }
int luna_net_macos_ws_part_copy(void *h, uint8_t *dst, int cap) {
  Ws *w = h;
  if (!w->cur || !w->cur->data) return 0;
  int n = (int)w->cur->len;
  if (n > cap) n = cap;
  memcpy(dst, w->cur->data, (size_t)n);
  return n;
}

int luna_net_macos_ws_send(void *h, int kind, const uint8_t *data, int len) {
  Ws *w = h;
  pthread_mutex_lock(&w->lock);
  if (w->state != S_OPEN || w->close_requested || w->terminal || !w->task) { pthread_mutex_unlock(&w->lock); return 2; }
  if (kind == 3) { pthread_mutex_unlock(&w->lock); send_ping_task(w); return 0; }
  if (w->out_bytes > 0 && w->out_bytes + (size_t)len > OUT_LIMIT) { pthread_mutex_unlock(&w->lock); return 1; }
  Id task = M0(w->task, "retain");
  w->out_bytes += (size_t)len;
  w->sends_pending++;
  atomic_fetch_add(&w->refs, 1);
  pthread_mutex_unlock(&w->lock);
  Id pool = pool_new();
  Id msg;
  if (kind == 1) {
    char *s = dup_n(data, len);
    msg = M1(M0(cls_ws_message, "alloc"), "initWithString:", nsstring(s ? s : ""));
    free(s);
  } else {
    msg = M1(M0(cls_ws_message, "alloc"), "initWithData:", nsdata(data, (size_t)len));
  }
  WsSizeBlock blk = { { block_stack_isa, 0, 0, (void *)on_sent, &desc_ws_size }, w, (size_t)len };
  M2(task, "sendMessage:completionHandler:", msg, (Id)&blk);
  MV0(msg, "release");
  MV0(task, "release");
  pool_drain(pool);
  return 0;
}

int luna_net_macos_ws_close(void *h, int code, const uint8_t *reason, int rlen) {
  Ws *w = h;
  pthread_mutex_lock(&w->lock);
  if (w->state != S_OPEN || w->close_requested || w->terminal || !w->task) { pthread_mutex_unlock(&w->lock); return 2; }
  w->close_requested = 1;
  w->close_code = code;
  int n = rlen > 123 ? 123 : (rlen < 0 ? 0 : rlen);
  memcpy(w->close_reason, reason, (size_t)n);
  w->close_reason[n] = 0;
  w->state = S_CLOSING;
  int now = w->sends_pending == 0;
  if (!now) w->close_deferred = 1; /* on_sent runs it when the queue is empty */
  pthread_mutex_unlock(&w->lock);
  if (now) task_close(w);
  return 0;
}

int luna_net_macos_ws_state(void *h) {
  Ws *w = h;
  pthread_mutex_lock(&w->lock);
  int s = w->state;
  pthread_mutex_unlock(&w->lock);
  return s;
}

void luna_net_macos_ws_release(void *h) { ws_unref((Ws *)h); }
int luna_net_macos_ws_live(void) { return atomic_load(&live_ws); }
int luna_net_macos_ws_supported(void) { return 1; }

#else /* !__APPLE__: the symbols exist so every platform links; they never run */
void *luna_net_macos_ws_open(const uint8_t *url, int ulen, const uint8_t *headers, int hlen,
                             const uint8_t *protocols, int plen, int connect_timeout_ms,
                             int64_t max_message, int heartbeat_ms) {
  (void)url; (void)ulen; (void)headers; (void)hlen; (void)protocols; (void)plen;
  (void)connect_timeout_ms; (void)max_message; (void)heartbeat_ms;
  return NULL;
}
int luna_net_macos_ws_valid(void *h) { (void)h; return 0; }
int luna_net_macos_ws_fd(void *h) { (void)h; return -1; }
void luna_net_macos_ws_cancel(void *h) { (void)h; }
void luna_net_macos_ws_close_gate(void *h) { (void)h; }
int luna_net_macos_ws_next(void *h) { (void)h; return 0; }
int luna_net_macos_ws_event_code(void *h) { (void)h; return 0; }
int luna_net_macos_ws_event_flag(void *h) { (void)h; return 0; }
int luna_net_macos_ws_part_len(void *h) { (void)h; return 0; }
int luna_net_macos_ws_part_copy(void *h, uint8_t *dst, int cap) { (void)h; (void)dst; (void)cap; return 0; }
int luna_net_macos_ws_send(void *h, int kind, const uint8_t *data, int len) { (void)h; (void)kind; (void)data; (void)len; return 2; }
int luna_net_macos_ws_close(void *h, int code, const uint8_t *reason, int rlen) { (void)h; (void)code; (void)reason; (void)rlen; return 2; }
int luna_net_macos_ws_state(void *h) { (void)h; return 3; }
void luna_net_macos_ws_release(void *h) { (void)h; }
int luna_net_macos_ws_live(void) { return 0; }
int luna_net_macos_ws_supported(void) { return 0; }
#endif
