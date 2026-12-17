///|
/// The GTK 3 backend: the C shim in `gtk.c` adapted to the shared
/// `@common.NativeHost`. Only one host can be open per process; it needs
/// `libgtk-3.so.0` and an X11 or Wayland display.
pub enum GtkShim {
  GtkShim
}

///|
extern "C" fn host_open() -> Int32 = "luna_gtk_open"

///|
#borrow(text)
extern "C" fn host_create(
  id : Int32,
  parent : Int32,
  index : Int32,
  kind : Int32,
  text : Bytes,
  len : Int32,
) -> Int32 = "luna_gtk_create"

///|
#borrow(text)
extern "C" fn host_text(id : Int32, text : Bytes, len : Int32) -> Int32 = "luna_gtk_text"

///|
#borrow(text)
extern "C" fn host_set(
  op : Int32,
  id : Int32,
  a : Int32,
  b : Int32,
  text : Bytes,
  len : Int32,
) -> Int32 = "luna_gtk_set"

///|
extern "C" fn host_remove(id : Int32) -> Int32 = "luna_gtk_remove"

///|
extern "C" fn host_next() -> Int32 = "luna_gtk_next"

///|
extern "C" fn host_event_id() -> Int32 = "luna_gtk_event_id"

///|
extern "C" fn host_event_a() -> Int32 = "luna_gtk_event_a"

///|
extern "C" fn host_event_b() -> Int32 = "luna_gtk_event_b"

///|
extern "C" fn host_event_text_len() -> Int32 = "luna_gtk_event_text_len"

///|
extern "C" fn host_event_text_byte(index : Int32) -> Int32 = "luna_gtk_event_text_byte"

///|
extern "C" fn host_width() -> Int32 = "luna_gtk_width"

///|
extern "C" fn host_height() -> Int32 = "luna_gtk_height"

///|
extern "C" fn host_scale() -> Int32 = "luna_gtk_scale"

///|
extern "C" fn host_metric(win_id : Int32, kind : Int32) -> Int32 = "luna_gtk_metric"

///|
extern "C" fn host_frame(
  id : Int32,
  x : Int32,
  y : Int32,
  width : Int32,
  height : Int32,
  content_width : Int32,
  content_height : Int32,
) -> Int32 = "luna_gtk_frame"

///|
#borrow(text)
extern "C" fn host_measure(
  kind : Int32,
  text : Bytes,
  len : Int32,
  max_width : Int32,
) -> Int32 = "luna_gtk_measure"

///|
extern "C" fn host_measure_height() -> Int32 = "luna_gtk_measure_height"

///|
extern "C" fn host_close() -> Unit = "luna_gtk_close"

///|
extern "C" fn host_poll(timeout_ms : Int32) -> Int32 = "luna_gtk_poll"

///|
extern "C" fn host_try_next() -> Int32 = "luna_gtk_try_next"

///|
extern "C" fn host_wakeup() -> Unit = "luna_gtk_wakeup"

///|
extern "C" fn host_loop_init() -> Int32 = "luna_gtk_loop_init"

///|
extern "C" fn host_loop_terminate() -> Unit = "luna_gtk_loop_terminate"

///|
pub impl @common.Shim for GtkShim with fn open(_) {
  host_open() == 0
}

///|
pub impl @common.Shim for GtkShim with fn create(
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
pub impl @common.Shim for GtkShim with fn text(_, id, text, len) {
  host_text(id, text, len)
}

///|
pub impl @common.Shim for GtkShim with fn set(_, op, id, a, b, text, len) {
  host_set(op, id, a, b, text, len)
}

///|
pub impl @common.Shim for GtkShim with fn remove(_, id) {
  host_remove(id)
}

///|
pub impl @common.Shim for GtkShim with fn next(_) {
  host_next()
}

///|
pub impl @common.Shim for GtkShim with fn event_id(_) {
  host_event_id()
}

///|
pub impl @common.Shim for GtkShim with fn event_a(_) {
  host_event_a()
}

///|
pub impl @common.Shim for GtkShim with fn event_b(_) {
  host_event_b()
}

///|
pub impl @common.Shim for GtkShim with fn event_text_len(_) {
  host_event_text_len()
}

///|
pub impl @common.Shim for GtkShim with fn event_text_byte(_, i) {
  host_event_text_byte(i)
}

///|
pub impl @common.Shim for GtkShim with fn width(_) {
  host_width()
}

///|
pub impl @common.Shim for GtkShim with fn height(_) {
  host_height()
}

///|
pub impl @common.Shim for GtkShim with fn scale(_) {
  host_scale()
}

///|
pub impl @common.Shim for GtkShim with fn metric(_, win_id, kind) {
  host_metric(win_id, kind)
}

///|
pub impl @common.Shim for GtkShim with fn frame(_, id, x, y, w, h, cw, ch) {
  host_frame(id, x, y, w, h, cw, ch)
}

///|
pub impl @common.Shim for GtkShim with fn measure(_, kind, text, len, max_width) {
  host_measure(kind, text, len, max_width)
}

///|
pub impl @common.Shim for GtkShim with fn measure_height(_) {
  host_measure_height()
}

///|
pub impl @common.Shim for GtkShim with fn close(_) {
  host_close()
}

///|
pub impl @common.Shim for GtkShim with fn poll(_, timeout_ms) {
  host_poll(timeout_ms)
}

///|
pub impl @common.Shim for GtkShim with fn try_next(_) {
  host_try_next()
}

///|
/// Open the GTK window, or `None` if GTK or a display is unavailable.
pub fn open_host() -> @common.NativeHost[GtkShim]? {
  @common.NativeHost::open(GtkShim)
}

///|
/// The GTK `ExternalEventLoop` for `moonbitlang/core/async`.
///
/// `poll` runs single passes of GLib's default main context on the calling
/// (main) thread, so GTK signal handlers, redraws and the async scheduler
/// are interleaved without a second UI thread. Register it before any async
/// work with `@async.set_external_event_loop`, or just use `run_app`.
///
/// - `poll(timeout=Some(0))` never blocks; `Some(t)` waits at most `t` ms
///   and `None` waits until a GTK event or a wakeup.
/// - the wakeup callback is a bare C function, safe from any thread; a
///   wakeup that arrives while `poll` is not waiting makes the next `poll`
///   return immediately.
/// - `terminate` releases the wakeup state; it runs after `async fn main`.
pub struct GtkLoop {
  priv signal : @common.LoopSignal
}

///|
/// Create the loop state. Raises `HostUnavailable` if GLib cannot be loaded.
pub fn GtkLoop::new() -> GtkLoop raise {
  if host_loop_init() != 0 {
    raise @common.HostUnavailable("libglib-2.0.so.0 is not available")
  }
  { signal: @common.LoopSignal::new(), }
}

///|
/// The signal `poll` raises when native events are ready; pass it to
/// `@common.run_async`.
pub fn GtkLoop::signal(self : GtkLoop) -> @common.LoopSignal {
  self.signal
}

///|
pub impl @external_loop_integration.ExternalEventLoop for GtkLoop with fn poll(
  self,
  timeout?,
) {
  self.signal.after_poll(host_poll(timeout.unwrap_or(-1)))
}

///|
pub impl @external_loop_integration.ExternalEventLoop for GtkLoop with fn get_wakeup_callback_for_foreign_thread(
  _self,
) {
  () => host_wakeup()
}

///|
pub impl @external_loop_integration.ExternalEventLoop for GtkLoop with fn terminate(
  _self,
) {
  host_loop_terminate()
}

///|
/// Run `app` in a GTK window as an async task: open the host, register the
/// GTK event loop with `moonbitlang/core/async` and drive the app until it
/// ends (see `@common.run_async` for the `tasks` contract). Call it from
/// `async fn main`, before any other async work.
pub async fn[A : @core.App] run_app(
  app : A,
  tasks~ : async (@async.TaskGroup) -> Unit = fn(_) { () },
  trace? : (String) -> Unit,
) -> Result[Unit, @core.RunError] {
  let event_loop = GtkLoop::new()
  let host = match open_host() {
    Some(host) => host
    None => raise @common.HostUnavailable("GTK 3 or a display is unavailable")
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
