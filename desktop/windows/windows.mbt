///|
/// The Win32 backend: the C shim in `windows.c` adapted to the shared
/// `@common.NativeHost`. Only one host can be open per process, on the thread
/// that runs its message loop.
pub enum WinShim {
  WinShim
}

///|
extern "C" fn host_open() -> Int32 = "luna_windows_open"

///|
#borrow(text)
extern "C" fn host_create(
  id : Int32,
  parent : Int32,
  index : Int32,
  kind : Int32,
  text : Bytes,
  len : Int32,
) -> Int32 = "luna_windows_create"

///|
#borrow(text)
extern "C" fn host_text(id : Int32, text : Bytes, len : Int32) -> Int32 = "luna_windows_text"

///|
#borrow(text)
extern "C" fn host_set(
  op : Int32,
  id : Int32,
  a : Int32,
  b : Int32,
  text : Bytes,
  len : Int32,
) -> Int32 = "luna_windows_set"

///|
extern "C" fn host_remove(id : Int32) -> Int32 = "luna_windows_remove"

///|
extern "C" fn host_next() -> Int32 = "luna_windows_next"

///|
extern "C" fn host_event_id() -> Int32 = "luna_windows_event_id"

///|
extern "C" fn host_event_a() -> Int32 = "luna_windows_event_a"

///|
extern "C" fn host_event_b() -> Int32 = "luna_windows_event_b"

///|
extern "C" fn host_event_text_len() -> Int32 = "luna_windows_event_text_len"

///|
extern "C" fn host_event_text_byte(index : Int32) -> Int32 = "luna_windows_event_text_byte"

///|
extern "C" fn host_width() -> Int32 = "luna_windows_width"

///|
extern "C" fn host_height() -> Int32 = "luna_windows_height"

///|
extern "C" fn host_scale() -> Int32 = "luna_windows_scale"

///|
extern "C" fn host_metric(win_id : Int32, kind : Int32) -> Int32 = "luna_windows_metric"

///|
extern "C" fn host_frame(
  id : Int32,
  x : Int32,
  y : Int32,
  width : Int32,
  height : Int32,
  content_width : Int32,
  content_height : Int32,
) -> Int32 = "luna_windows_frame"

///|
#borrow(text)
extern "C" fn host_measure(
  kind : Int32,
  text : Bytes,
  len : Int32,
  max_width : Int32,
) -> Int32 = "luna_windows_measure"

///|
extern "C" fn host_measure_height() -> Int32 = "luna_windows_measure_height"

///|
extern "C" fn host_close() -> Unit = "luna_windows_close"

///|
extern "C" fn host_poll(timeout_ms : Int32) -> Int32 = "luna_windows_poll"

///|
extern "C" fn host_try_next() -> Int32 = "luna_windows_try_next"

///|
extern "C" fn host_wakeup() -> Unit = "luna_windows_wakeup"

///|
extern "C" fn host_loop_init() -> Int32 = "luna_windows_loop_init"

///|
extern "C" fn host_loop_terminate() -> Unit = "luna_windows_loop_terminate"

///|
pub impl @common.Shim for WinShim with fn open(_) {
  host_open() == 0
}

///|
pub impl @common.Shim for WinShim with fn create(
  _,
  id,
  parent,
  index,
  kind,
  text,
  len,
) {
  host_create(id, parent, index, kind, text, len)
}

///|
pub impl @common.Shim for WinShim with fn text(_, id, text, len) {
  host_text(id, text, len)
}

///|
pub impl @common.Shim for WinShim with fn set(_, op, id, a, b, text, len) {
  host_set(op, id, a, b, text, len)
}

///|
pub impl @common.Shim for WinShim with fn remove(_, id) {
  host_remove(id)
}

///|
pub impl @common.Shim for WinShim with fn next(_) {
  host_next()
}

///|
pub impl @common.Shim for WinShim with fn event_id(_) {
  host_event_id()
}

///|
pub impl @common.Shim for WinShim with fn event_a(_) {
  host_event_a()
}

///|
pub impl @common.Shim for WinShim with fn event_b(_) {
  host_event_b()
}

///|
pub impl @common.Shim for WinShim with fn event_text_len(_) {
  host_event_text_len()
}

///|
pub impl @common.Shim for WinShim with fn event_text_byte(_, i) {
  host_event_text_byte(i)
}

///|
pub impl @common.Shim for WinShim with fn width(_) {
  host_width()
}

///|
pub impl @common.Shim for WinShim with fn height(_) {
  host_height()
}

///|
pub impl @common.Shim for WinShim with fn scale(_) {
  host_scale()
}

///|
pub impl @common.Shim for WinShim with fn metric(_, win_id, kind) {
  host_metric(win_id, kind)
}

///|
pub impl @common.Shim for WinShim with fn frame(_, id, x, y, w, h, cw, ch) {
  host_frame(id, x, y, w, h, cw, ch)
}

///|
pub impl @common.Shim for WinShim with fn measure(_, kind, text, len, max_width) {
  host_measure(kind, text, len, max_width)
}

///|
pub impl @common.Shim for WinShim with fn measure_height(_) {
  host_measure_height()
}

///|
pub impl @common.Shim for WinShim with fn close(_) {
  host_close()
}

///|
pub impl @common.Shim for WinShim with fn poll(_, timeout_ms) {
  host_poll(timeout_ms)
}

///|
pub impl @common.Shim for WinShim with fn try_next(_) {
  host_try_next()
}

///|
/// Open the Win32 window, or `None` if it cannot be created.
pub fn open_host() -> @common.NativeHost[WinShim]? {
  @common.NativeHost::open(WinShim)
}

///|
/// The `ExternalEventLoop` of this backend for `moonbitlang/core/async`.
///
/// `poll` is a single step of the Win32 message loop (`PeekMessageW` and `MsgWaitForMultipleObjectsEx`) run on the calling (main) thread, so native events and the async scheduler are interleaved
/// without a second UI thread. Register it before any async work with
/// `@async.set_external_event_loop`, or just use `run_app`.
///
/// - `poll(timeout=Some(0))` never blocks; `Some(t)` waits at most `t` ms
///   and `None` waits until a native event or a wakeup.
/// - the wakeup callback is a bare C function, safe from any thread: it posts a message to a hidden message-only window created by `luna_windows_loop_init`, so it works before the first window exists and after the last one closed; a wakeup that arrives while `poll` is not waiting leaves that message queued, so the next `poll` returns immediately.
/// - `terminate` releases the wakeup state; it runs after `async fn main`.
pub struct WinLoop {
  priv signal : @common.LoopSignal
}

///|
/// Create the loop state. Raises `HostUnavailable` if the platform loop
/// cannot be armed.
pub fn WinLoop::new() -> WinLoop raise {
  if host_loop_init() != 0 {
    raise @common.HostUnavailable(
      "the Win32 wakeup window could not be created",
    )
  }
  { signal: @common.LoopSignal::new(), }
}

///|
/// The signal `poll` raises when native events are ready; pass it to
/// `@common.run_async`.
pub fn WinLoop::signal(self : WinLoop) -> @common.LoopSignal {
  self.signal
}

///|
pub impl @external_loop_integration.ExternalEventLoop for WinLoop with fn poll(
  self,
  timeout?,
) {
  self.signal.after_poll(host_poll(timeout.unwrap_or(-1)))
}

///|
pub impl @external_loop_integration.ExternalEventLoop for WinLoop with fn get_wakeup_callback_for_foreign_thread(
  _self,
) {
  () => host_wakeup()
}

///|
pub impl @external_loop_integration.ExternalEventLoop for WinLoop with fn terminate(
  _self,
) {
  host_loop_terminate()
}

///|
/// Run `app` in the Win32 window as an async task: open the host, register
/// this backend's event loop with `moonbitlang/core/async` and drive the app
/// until it ends (see `@common.run_async` for the `tasks` contract; `trace`
/// logs every patch and event). Call it
/// from `async fn main`, before any other async work.
pub async fn[A : @core.App] run_app(
  app : A,
  tasks~ : async (@async.TaskGroup) -> Unit = fn(_) { () },
  trace? : (String) -> Unit,
) -> Result[Unit, @core.RunError] {
  let event_loop = WinLoop::new()
  let host = match open_host() {
    Some(host) => host
    None => raise @common.HostUnavailable("Win32 could not create a window")
  }
  @async.set_external_event_loop(event_loop)
  // With `trace`, every batch, frame list and event is reported as a
  // `luna: ...` line (see `core.TracingHost`), as `launch --trace` does.
  match trace {
    Some(log) =>
      @common.run_async(
        @core.TracingHost::new(host, log),
        app,
        event_loop.signal(),
        tasks~,
      )
    None => @common.run_async(host, app, event_loop.signal(), tasks~)
  }
}
