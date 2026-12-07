///|
/// The C shim ABI every desktop backend exports under its own prefix
/// (`luna_gtk_*`, `luna_macos_*`, `luna_windows_*`); see
/// `docs/host-protocol.md`. A backend implements this trait with its
/// `extern "C"` declarations and gets a complete `core.Host` from
/// `NativeHost`; the mapping between protocol values and ABI integers lives
/// here once, so the three backends cannot drift apart.
pub(open) trait Shim {
  /// Open the (only) window; false if the toolkit or display is missing.
  fn open(Self) -> Bool
  fn create(Self, Int32, Int32, Int32, Int32, Bytes, Int32) -> Int32
  fn text(Self, Int32, Bytes, Int32) -> Int32
  /// `op` 1 checked, 2 enabled, 3 focus, 4 selection, 5 scroll-to.
  fn set(Self, Int32, Int32, Int32, Int32, Bytes, Int32) -> Int32
  fn remove(Self, Int32) -> Int32
  /// Block for the next event and return its kind (see `event_of`).
  fn next(Self) -> Int32
  fn event_id(Self) -> Int32
  fn event_a(Self) -> Int32
  fn event_b(Self) -> Int32
  fn event_text_len(Self) -> Int32
  fn event_text_byte(Self, Int32) -> Int32
  fn width(Self) -> Int32
  fn height(Self) -> Int32
  fn scale(Self) -> Int32
  fn frame(Self, Int32, Int32, Int32, Int32, Int32, Int32, Int32) -> Int32
  fn measure(Self, Int32, Bytes, Int32, Int32) -> Int32
  fn measure_height(Self) -> Int32
  fn close(Self) -> Unit
}

///|
/// A host made of a shim. Only one may be open per process.
pub struct NativeHost[S] {
  shim : S
}

///|
/// Open the platform window, or `None` if the toolkit or display is missing.
pub fn[S : Shim] NativeHost::open(shim : S) -> NativeHost[S]? {
  if shim.open() {
    Some({ shim, })
  } else {
    None
  }
}

///|
fn kind_code(kind : String) -> Int32 {
  match kind {
    "column" => 1
    "label" => 2
    "button" => 3
    "row" => 4
    "input" => 5
    "scroll" => 6
    "checkbox" => 7
    "toggle" => 8
    "textarea" => 9
    _ => 0
  }
}

///|
fn b2i(b : Bool) -> Int32 {
  if b {
    1
  } else {
    0
  }
}

///|
/// Execute one patch; false means the shim refused it.
pub fn[S : Shim] NativeHost::apply_one(
  self : NativeHost[S],
  patch : @core.Patch,
) -> Bool {
  let none = @utf8.encode("")
  let rc = match patch {
    Create(id, parent, index, kind, text) => {
      let b = @utf8.encode(text)
      self.shim.create(id, parent, index, kind_code(kind), b, b.length())
    }
    SetText(id, text) => {
      let b = @utf8.encode(text)
      self.shim.text(id, b, b.length())
    }
    Remove(id) => self.shim.remove(id)
    SetChecked(id, checked) => self.shim.set(1, id, b2i(checked), 0, none, 0)
    SetEnabled(id, enabled) => self.shim.set(2, id, b2i(enabled), 0, none, 0)
    Focus(id) => self.shim.set(3, id, 0, 0, none, 0)
    SetSelection(id, start, end) => self.shim.set(4, id, start, end, none, 0)
    ScrollTo(id, x, y) => self.shim.set(5, id, x, y, none, 0)
  }
  rc == 0
}

///|
/// Apply one batch on the UI thread. Failure is explicit; callers should
/// close the host.
pub fn[S : Shim] NativeHost::apply(
  self : NativeHost[S],
  patches : Array[@core.Patch],
) -> Bool {
  for patch in patches {
    if !self.apply_one(patch) {
      return false
    }
  }
  true
}

///|
fn[S : Shim] NativeHost::event_text(self : NativeHost[S]) -> String {
  let n = self.shim.event_text_len()
  let bytes : Array[Byte] = []
  for i = 0; i < n; i = i + 1 {
    bytes.push(self.shim.event_text_byte(i).to_byte())
  }
  @utf8.decode_lossy(Bytes::from_array(bytes)[:])
}

///|
/// Block for the next event and convert it to a typed event.
pub fn[S : Shim] NativeHost::next_typed_event(
  self : NativeHost[S],
) -> @core.Event {
  let kind = self.shim.next()
  let id = self.shim.event_id()
  let a = self.shim.event_a()
  let b = self.shim.event_b()
  match kind {
    1 => Resized
    2 => Pressed(id)
    3 => TextChanged(id, self.event_text())
    4 => Toggled(id, a != 0)
    5 => FocusChanged(id, a != 0)
    6 => SelectionChanged(id, a, b)
    7 => Scrolled(id, a, b)
    8 => KeyPressed(self.event_text(), a)
    9 => Composition(id, self.event_text())
    _ => Closed
  }
}

///|
pub fn[S : Shim] NativeHost::close(self : NativeHost[S]) -> Unit {
  self.shim.close()
}

///|
pub impl[S : Shim] @core.Host for NativeHost[S] with fn apply(self, patches) {
  NativeHost::apply(self, patches)
}

///|
pub impl[S : Shim] @core.Host for NativeHost[S] with fn next_event(self) {
  self.next_typed_event()
}

///|
pub impl[S : Shim] @core.Host for NativeHost[S] with fn viewport(self) {
  (self.shim.width(), self.shim.height())
}

///|
pub impl[S : Shim] @core.Host for NativeHost[S] with fn place(self, frames) {
  for f in frames {
    if self.shim.frame(
        f.id,
        f.x,
        f.y,
        f.width,
        f.height,
        f.content_width,
        f.content_height,
      ) !=
      0 {
      return false
    }
  }
  true
}

///|
pub impl[S : Shim] @core.Host for NativeHost[S] with fn close(self) {
  self.shim.close()
}

///|
pub impl[S : Shim] @core.Host for NativeHost[S] with fn scale_percent(self) {
  self.shim.scale()
}

///|
/// Ask the platform's text engine how big a control wants to be.
pub impl[S : Shim] @core.Host for NativeHost[S] with fn measure(
  self,
  kind,
  text,
  max_width,
) {
  let k = kind_code(kind)
  let b = @utf8.encode(text)
  let w = self.shim.measure(k, b, b.length(), max_width)
  if w < 0 {
    @core.estimate_metrics(kind, text, max_width)
  } else {
    (w, self.shim.measure_height())
  }
}
