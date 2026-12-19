///|
/// The Windows WebSocket backend: WinHTTP's synchronous WebSocket API
/// (`windows_ws.c`), on a reader and a writer thread per connection.
pub enum WindowsWsShim {
  WindowsWsShim
}

///|
#borrow(url, headers, protocols)
extern "C" fn ws_open(
  url : Bytes,
  url_len : Int32,
  headers : Bytes,
  headers_len : Int32,
  protocols : Bytes,
  protocols_len : Int32,
  connect_timeout_ms : Int32,
  max_message : Int64,
  heartbeat_ms : Int32,
) -> @native.Handle = "luna_net_windows_ws_open"

///|
extern "C" fn ws_valid(h : @native.Handle) -> Int32 = "luna_net_windows_ws_valid"

///|
extern "C" fn ws_fd(h : @native.Handle) -> @types.Fd = "luna_net_windows_ws_fd"

///|
extern "C" fn ws_cancel(h : @native.Handle) = "luna_net_windows_ws_cancel"

///|
extern "C" fn ws_close_gate(h : @native.Handle) = "luna_net_windows_ws_close_gate"

///|
extern "C" fn ws_next(h : @native.Handle) -> Int32 = "luna_net_windows_ws_next"

///|
extern "C" fn ws_event_code(h : @native.Handle) -> Int32 = "luna_net_windows_ws_event_code"

///|
extern "C" fn ws_event_flag(h : @native.Handle) -> Int32 = "luna_net_windows_ws_event_flag"

///|
extern "C" fn ws_part_len(h : @native.Handle) -> Int32 = "luna_net_windows_ws_part_len"

///|
#borrow(dst)
extern "C" fn ws_part_copy(
  h : @native.Handle,
  dst : FixedArray[Byte],
  cap : Int32,
) -> Int32 = "luna_net_windows_ws_part_copy"

///|
#borrow(data)
extern "C" fn ws_send(
  h : @native.Handle,
  kind : Int32,
  data : Bytes,
  len : Int32,
) -> Int32 = "luna_net_windows_ws_send"

///|
#borrow(reason)
extern "C" fn ws_close(
  h : @native.Handle,
  code : Int32,
  reason : Bytes,
  reason_len : Int32,
) -> Int32 = "luna_net_windows_ws_close"

///|
extern "C" fn ws_state(h : @native.Handle) -> Int32 = "luna_net_windows_ws_state"

///|
extern "C" fn ws_release(h : @native.Handle) = "luna_net_windows_ws_release"

///|
extern "C" fn ws_live() -> Int32 = "luna_net_windows_ws_live"

///|
extern "C" fn ws_supported() -> Int32 = "luna_net_windows_ws_supported"

///|
/// True when this package was built for the OS it targets.
pub fn ws_is_supported() -> Bool {
  ws_supported() != 0
}

///|
/// WebSocket connections not yet fully released (MoonBit side and worker
/// thread). Zero when idle; the tests use it to prove nothing leaks.
pub fn live_websockets() -> Int32 {
  ws_live()
}

///|
impl @native.WsShim for WindowsWsShim with fn open(
  _self,
  url,
  headers,
  protocols,
  connect_timeout_ms,
  max_message,
  heartbeat_ms,
) {
  ws_open(
    url,
    url.length(),
    headers,
    headers.length(),
    protocols,
    protocols.length(),
    connect_timeout_ms,
    max_message,
    heartbeat_ms,
  )
}

///|
impl @native.WsShim for WindowsWsShim with fn valid(_self, h) {
  ws_valid(h) != 0
}

///|
impl @native.WsShim for WindowsWsShim with fn fd(_self, h) {
  ws_fd(h)
}

///|
impl @native.WsShim for WindowsWsShim with fn cancel(_self, h) {
  ws_cancel(h)
}

///|
impl @native.WsShim for WindowsWsShim with fn close_gate(_self, h) {
  ws_close_gate(h)
}

///|
impl @native.WsShim for WindowsWsShim with fn next(_self, h) {
  ws_next(h)
}

///|
impl @native.WsShim for WindowsWsShim with fn event_code(_self, h) {
  ws_event_code(h)
}

///|
impl @native.WsShim for WindowsWsShim with fn event_flag(_self, h) {
  ws_event_flag(h)
}

///|
impl @native.WsShim for WindowsWsShim with fn part_len(_self, h) {
  ws_part_len(h)
}

///|
impl @native.WsShim for WindowsWsShim with fn part_copy(_self, h, dst) {
  ws_part_copy(h, dst, dst.length())
}

///|
impl @native.WsShim for WindowsWsShim with fn send(_self, h, kind, data) {
  ws_send(h, kind, data, data.length())
}

///|
impl @native.WsShim for WindowsWsShim with fn close(_self, h, code, reason) {
  ws_close(h, code, reason, reason.length())
}

///|
impl @native.WsShim for WindowsWsShim with fn state(_self, h) {
  ws_state(h)
}

///|
impl @native.WsShim for WindowsWsShim with fn release(_self, h) {
  ws_release(h)
}

///|
/// The WebSocket client of this platform: an `@net.WebSocketClient` whose
/// connections run on WinHTTP threads and wake the scheduler through a pipe, without blocking the `core/async`
/// scheduler (or the UI loop it shares).
pub struct NativeWebSocketClient {
  priv inner : @native.NativeWsClient[WindowsWsShim]
}

///|
pub fn NativeWebSocketClient::new() -> NativeWebSocketClient {
  { inner: @native.NativeWsClient::new(WindowsWsShim), }
}

///|
pub impl @net.WebSocketClient for NativeWebSocketClient with fn open_connection(
  self,
  req,
) {
  self.inner.open_once(req)
}

///|
/// `@net.websocket_connect` on this platform's client.
pub async fn connect_websocket(
  url : String,
  options~ : @net.WsOptions = @net.WsOptions::new(),
) -> @net.WebSocket raise @net.WsError {
  @net.websocket_connect(NativeWebSocketClient::new(), url, options~)
}

///|
#borrow(msg)
extern "C" fn ws_trace_raw(msg : Bytes, len : Int32) = "luna_net_windows_ws_trace"

///|
/// TEMP diagnostics.
pub fn trace(msg : String) -> Unit {
  let b = @utf8.encode(msg)
  ws_trace_raw(b, b.length())
}
