///|
/// The host is a single main-thread-owned window. Return false if Windows or a display is unavailable.
pub fn open() -> Bool {
  host_open() == 0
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
extern "C" fn host_remove(id : Int32) -> Int32 = "luna_windows_remove"

///|
extern "C" fn host_next() -> Int32 = "luna_windows_next"

///|
extern "C" fn host_close() -> Unit = "luna_windows_close"

///|
extern "C" fn host_width() -> Int32 = "luna_windows_width"

///|
extern "C" fn host_height() -> Int32 = "luna_windows_height"

///|
extern "C" fn host_frame(
  id : Int32,
  x : Int32,
  y : Int32,
  width : Int32,
  height : Int32,
) -> Int32 = "luna_windows_frame"

///|
/// Apply one batch on the UI thread. Failure is explicit; callers should close the host.
pub fn apply(patches : Array[@core.Patch]) -> Bool {
  for patch in patches {
    let rc = match patch {
      Create(id, parent, index, kind, text) => {
        let k = match kind {
          "column" => 1
          "row" => 4
          "label" => 2
          "button" => 3
          "input" => 5
          _ => 0
        }
        let b = @utf8.encode(text)
        host_create(id, parent, index, k, b, b.length())
      }
      SetText(id, text) => {
        let b = @utf8.encode(text)
        host_text(id, b, b.length())
      }
      Remove(id) => host_remove(id)
    }
    if rc != 0 {
      return false
    }
  }
  true
}

///|
/// Returns a button ID, or 0 when the window closes.
pub fn next_event() -> Int32 {
  host_next()
}

///|
pub fn close() -> Unit {
  host_close()
}

///|
/// Single-window Windows host. Only one instance may be opened in a process.
pub enum WindowsHost {
  WindowsHost
}

///|
pub fn WindowsHost::open() -> WindowsHost? {
  if open() {
    Some(WindowsHost)
  } else {
    None
  }
}

///|
pub impl @core.Host for WindowsHost with fn apply(_self, patches) {
  apply(patches)
}

///|
extern "C" fn host_event_kind() -> Int32 = "luna_windows_event_kind"

///|
extern "C" fn host_event_text_len() -> Int32 = "luna_windows_event_text_len"

///|
extern "C" fn host_event_text_byte(index : Int32) -> Int32 = "luna_windows_event_text_byte"

///|
/// Read one event, retaining a text snapshot for input changes.
pub fn next_typed_event() -> @core.Event {
  let id = next_event()
  if id > 0 && host_event_kind() == 2 {
    let bytes : Array[Byte] = []
    for i = 0; i < host_event_text_len(); i = i + 1 {
      bytes.push(host_event_text_byte(i).to_byte())
    }
    @core.TextChanged(id, @utf8.decode_lossy(Bytes::from_array(bytes)[:]))
  } else {
    @core.event_from_id(id)
  }
}

///|
pub impl @core.Host for WindowsHost with fn next_event(_self) {
  next_typed_event()
}

///|
pub impl @core.Host for WindowsHost with fn close(_self) {
  close()
}

///|
pub impl @core.Host for WindowsHost with fn viewport(_self) {
  (host_width(), host_height())
}

///|
pub impl @core.Host for WindowsHost with fn place(_self, frames) {
  for f in frames {
    if host_frame(f.id, f.x, f.y, f.width, f.height) != 0 {
      return false
    }
  }
  true
}

///|
extern "C" fn host_scale() -> Int32 = "luna_windows_scale"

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
pub impl @core.Host for WindowsHost with fn scale_percent(_self) {
  host_scale()
}

///|
/// Ask the platform's text engine how big a control wants to be.
pub impl @core.Host for WindowsHost with fn measure(
  _self,
  kind,
  text,
  max_width,
) {
  let k = match kind {
    "label" => 2
    "button" => 3
    "input" => 5
    _ => 0
  }
  let b = @utf8.encode(text)
  let w = host_measure(k, b, b.length(), max_width)
  if w < 0 {
    @core.estimate_metrics(kind, text, max_width)
  } else {
    (w, host_measure_height())
  }
}
