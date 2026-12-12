///|
/// The AppKit backend: the C shim in `macos.c` adapted to the shared
/// `@common.NativeHost`. Only one host can be open per process and it must be
/// opened on the main thread of a macOS login session.
pub enum MacShim {
  MacShim
}

///|
extern "C" fn host_open() -> Int32 = "luna_macos_open"

///|
#borrow(text)
extern "C" fn host_create(
  id : Int32,
  parent : Int32,
  index : Int32,
  kind : Int32,
  text : Bytes,
  len : Int32,
) -> Int32 = "luna_macos_create"

///|
#borrow(text)
extern "C" fn host_text(id : Int32, text : Bytes, len : Int32) -> Int32 = "luna_macos_text"

///|
#borrow(text)
extern "C" fn host_set(
  op : Int32,
  id : Int32,
  a : Int32,
  b : Int32,
  text : Bytes,
  len : Int32,
) -> Int32 = "luna_macos_set"

///|
extern "C" fn host_remove(id : Int32) -> Int32 = "luna_macos_remove"

///|
extern "C" fn host_next() -> Int32 = "luna_macos_next"

///|
extern "C" fn host_event_id() -> Int32 = "luna_macos_event_id"

///|
extern "C" fn host_event_a() -> Int32 = "luna_macos_event_a"

///|
extern "C" fn host_event_b() -> Int32 = "luna_macos_event_b"

///|
extern "C" fn host_event_text_len() -> Int32 = "luna_macos_event_text_len"

///|
extern "C" fn host_event_text_byte(index : Int32) -> Int32 = "luna_macos_event_text_byte"

///|
extern "C" fn host_width() -> Int32 = "luna_macos_width"

///|
extern "C" fn host_height() -> Int32 = "luna_macos_height"

///|
extern "C" fn host_scale() -> Int32 = "luna_macos_scale"

///|
extern "C" fn host_metric(win_id : Int32, kind : Int32) -> Int32 = "luna_macos_metric"

///|
extern "C" fn host_frame(
  id : Int32,
  x : Int32,
  y : Int32,
  width : Int32,
  height : Int32,
  content_width : Int32,
  content_height : Int32,
) -> Int32 = "luna_macos_frame"

///|
#borrow(text)
extern "C" fn host_measure(
  kind : Int32,
  text : Bytes,
  len : Int32,
  max_width : Int32,
) -> Int32 = "luna_macos_measure"

///|
extern "C" fn host_measure_height() -> Int32 = "luna_macos_measure_height"

///|
extern "C" fn host_close() -> Unit = "luna_macos_close"

///|
pub impl @common.Shim for MacShim with fn open(_) {
  host_open() == 0
}

///|
pub impl @common.Shim for MacShim with fn create(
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
pub impl @common.Shim for MacShim with fn text(_, id, text, len) {
  host_text(id, text, len)
}

///|
pub impl @common.Shim for MacShim with fn set(_, op, id, a, b, text, len) {
  host_set(op, id, a, b, text, len)
}

///|
pub impl @common.Shim for MacShim with fn remove(_, id) {
  host_remove(id)
}

///|
pub impl @common.Shim for MacShim with fn next(_) {
  host_next()
}

///|
pub impl @common.Shim for MacShim with fn event_id(_) {
  host_event_id()
}

///|
pub impl @common.Shim for MacShim with fn event_a(_) {
  host_event_a()
}

///|
pub impl @common.Shim for MacShim with fn event_b(_) {
  host_event_b()
}

///|
pub impl @common.Shim for MacShim with fn event_text_len(_) {
  host_event_text_len()
}

///|
pub impl @common.Shim for MacShim with fn event_text_byte(_, i) {
  host_event_text_byte(i)
}

///|
pub impl @common.Shim for MacShim with fn width(_) {
  host_width()
}

///|
pub impl @common.Shim for MacShim with fn height(_) {
  host_height()
}

///|
pub impl @common.Shim for MacShim with fn scale(_) {
  host_scale()
}

///|
pub impl @common.Shim for MacShim with fn metric(_, win_id, kind) {
  host_metric(win_id, kind)
}

///|
pub impl @common.Shim for MacShim with fn frame(_, id, x, y, w, h, cw, ch) {
  host_frame(id, x, y, w, h, cw, ch)
}

///|
pub impl @common.Shim for MacShim with fn measure(_, kind, text, len, max_width) {
  host_measure(kind, text, len, max_width)
}

///|
pub impl @common.Shim for MacShim with fn measure_height(_) {
  host_measure_height()
}

///|
pub impl @common.Shim for MacShim with fn close(_) {
  host_close()
}

///|
/// Open the AppKit window, or `None` if it cannot be created.
pub fn open_host() -> @common.NativeHost[MacShim]? {
  @common.NativeHost::open(MacShim)
}
