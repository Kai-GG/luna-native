///|
/// The Windows backend: WinHTTP (Schannel TLS, system trust store and proxy
/// settings) in `windows.c`, on its own worker thread per request.
pub enum WindowsShim {
  WindowsShim
}

///|
#borrow(verb, url, headers, body)
extern "C" fn shim_start(
  verb : Bytes,
  verb_len : Int32,
  url : Bytes,
  url_len : Int32,
  headers : Bytes,
  headers_len : Int32,
  body : Bytes,
  body_len : Int32,
  has_body : Int32,
  timeout_ms : Int32,
  max_bytes : Int64,
  stream : Int32,
) -> @native.Handle = "luna_net_windows_start"

///|
extern "C" fn shim_stream_next(h : @native.Handle) -> Int32 = "luna_net_windows_stream_next"

///|
extern "C" fn shim_valid(h : @native.Handle) -> Int32 = "luna_net_windows_valid"

///|
extern "C" fn shim_fd(h : @native.Handle) -> @types.Fd = "luna_net_windows_fd"

///|
extern "C" fn shim_cancel(h : @native.Handle) = "luna_net_windows_cancel"

///|
extern "C" fn shim_close_gate(h : @native.Handle) = "luna_net_windows_close_gate"

///|
extern "C" fn shim_status(h : @native.Handle) -> Int32 = "luna_net_windows_status"

///|
extern "C" fn shim_http_status(h : @native.Handle) -> Int32 = "luna_net_windows_http_status"

///|
extern "C" fn shim_part_len(h : @native.Handle, part : Int32) -> Int32 = "luna_net_windows_part_len"

///|
#borrow(dst)
extern "C" fn shim_part_copy(
  h : @native.Handle,
  part : Int32,
  dst : FixedArray[Byte],
  cap : Int32,
) -> Int32 = "luna_net_windows_part_copy"

///|
extern "C" fn shim_release(h : @native.Handle) = "luna_net_windows_release"

///|
extern "C" fn shim_live() -> Int32 = "luna_net_windows_live"

///|
extern "C" fn shim_live_handles() -> Int32 = "luna_net_windows_live_handles"

///|
/// How many WinHTTP `HINTERNET` handles are still open. Zero when idle; every
/// success, error and cancel path closes what it opened.
pub fn live_handles() -> Int32 {
  shim_live_handles()
}

///|
extern "C" fn shim_stage_count(stage : Int32) -> Int32 = "luna_net_windows_stage_count"

///|
#borrow(dst)
extern "C" fn shim_describe(
  i : Int32,
  dst : FixedArray[Byte],
  cap : Int32,
) -> Int32 = "luna_net_windows_describe"

///|
extern "C" fn shim_supported() -> Int32 = "luna_net_windows_supported"

///|
/// True when this package was built for the OS it targets. On any other OS the
/// C shim is a stub that always fails, so callers (and the tests) check this first.
pub fn supported() -> Bool {
  shim_supported() != 0
}

///|
/// How many native requests are still alive (not yet released by both the caller
/// and the worker thread). Zero when idle; tests use it to prove nothing leaks.
pub fn live_requests() -> Int32 {
  shim_live()
}

///|
impl @native.Shim for WindowsShim with fn start(
  _self,
  verb,
  url,
  headers,
  body,
  has_body,
  timeout_ms,
  max_bytes,
  stream,
) {
  shim_start(
    verb,
    verb.length(),
    url,
    url.length(),
    headers,
    headers.length(),
    body,
    body.length(),
    if has_body {
      1
    } else {
      0
    },
    timeout_ms,
    max_bytes,
    if stream {
      1
    } else {
      0
    },
  )
}

///|
impl @native.Shim for WindowsShim with fn stream_next(_self, h) {
  shim_stream_next(h)
}

///|
impl @native.Shim for WindowsShim with fn valid(_self, h) {
  shim_valid(h) != 0
}

///|
impl @native.Shim for WindowsShim with fn fd(_self, h) {
  shim_fd(h)
}

///|
impl @native.Shim for WindowsShim with fn cancel(_self, h) {
  shim_cancel(h)
}

///|
impl @native.Shim for WindowsShim with fn close_gate(_self, h) {
  shim_close_gate(h)
}

///|
impl @native.Shim for WindowsShim with fn status(_self, h) {
  shim_status(h)
}

///|
impl @native.Shim for WindowsShim with fn http_status(_self, h) {
  shim_http_status(h)
}

///|
impl @native.Shim for WindowsShim with fn part_len(_self, h, part) {
  shim_part_len(h, part)
}

///|
impl @native.Shim for WindowsShim with fn part_copy(_self, h, part, dst) {
  shim_part_copy(h, part, dst, dst.length())
}

///|
impl @native.Shim for WindowsShim with fn release(_self, h) {
  shim_release(h)
}

///|
/// The HTTP client of this platform: an `@net.HttpClient` whose requests run in
/// WinHTTP without blocking the `core/async` scheduler.
pub struct NativeHttpClient {
  inner : @native.NativeClient[WindowsShim]
}

///|
pub fn NativeHttpClient::new() -> NativeHttpClient {
  { inner: @native.NativeClient::new(WindowsShim), }
}

///|
pub impl @net.HttpClient for NativeHttpClient with fn execute(self, req, cancel) {
  self.inner.execute_once(req, cancel)
}

///|
pub impl @net.StreamingHttpClient for NativeHttpClient with fn execute_stream(
  self,
  req,
  cancel,
  max_bytes,
  on_event,
) {
  self.inner.execute_stream_once(req, cancel, max_bytes, on_event)
}

///|
/// Perform `req` (redirects, timeout, size cap and cancellation as documented
/// in `docs/networking.md`) on the native stack. Await it inside any
/// `core/async` task; it never blocks the thread that runs the UI loop.
pub async fn fetch(
  req : @net.HttpRequest,
) -> @net.HttpResponse raise @net.HttpError {
  @net.send(NativeHttpClient::new(), req)
}

///|
/// Like `fetch`, but `token.cancel()` from anywhere aborts the request and
/// fails it with `HttpError::Cancelled`.
pub async fn fetch_with_cancel(
  req : @net.HttpRequest,
  token : @net.CancelToken,
) -> @net.HttpResponse raise @net.HttpError {
  @net.send(NativeHttpClient::new(), req, cancel=token)
}

///|
/// Stream `req` (see `@net.fetch_stream`): head and body chunks reach
/// `on_event` as they arrive from the network, with the shared redirect engine,
/// `max_bytes` cap (default unlimited), `on_progress` and cancellation. Await
/// it inside any `core/async` task; it never blocks the thread that runs the
/// UI loop.
pub async fn fetch_stream(
  req : @net.HttpRequest,
  on_event : async (@net.StreamEvent) -> Unit raise @net.HttpError,
  cancel~ : @net.CancelToken = @net.CancelToken::new(),
  max_bytes~ : Int64? = None,
  on_progress~ : (@net.HttpProgress) -> Unit = _ => (),
) -> @net.HttpProgress raise @net.HttpError {
  @net.fetch_stream(
    NativeHttpClient::new(),
    req,
    on_event,
    cancel~,
    max_bytes~,
    on_progress~,
  )
}

///|
/// Stream a Server-Sent Events endpoint (see `@net.fetch_sse`).
pub async fn fetch_sse(
  req : @net.HttpRequest,
  on_event : async (@net.SseEvent) -> Unit raise @net.HttpError,
  cancel~ : @net.CancelToken = @net.CancelToken::new(),
  on_progress~ : (@net.HttpProgress) -> Unit = _ => (),
) -> Unit raise @net.HttpError {
  @net.fetch_sse(NativeHttpClient::new(), req, on_event, cancel~, on_progress~)
}

///|
/// Test hook: how many worker threads are in each stage of a request (1 open,
/// 2 connect, 4 send, 5 receive response, 6 query data, 7 read data, 8 waiting
/// for the consumer, 9 closing handles, 10 finished), as `stage=count` pairs.
pub fn debug_stages() -> String {
  let sb = StringBuilder()
  for i in 1..<11 {
    let n = shim_stage_count(i)
    if n != 0 {
      sb.write_string("stage\{i}=\{n} ")
    }
  }
  for i in 0..<64 {
    let buf : FixedArray[Byte] = FixedArray::make(640, 0)
    let n = shim_describe(i, buf, 640)
    if n > 0 {
      for k in 0..<n {
        sb.write_char(buf[k].to_int().unsafe_to_char())
      }
    }
  }
  sb.to_string()
}
