///|
/// The C shim ABI every desktop backend exports under its own prefix
/// (`luna_gtk_*`, `luna_macos_*`, `luna_windows_*`); see
/// `docs/host-protocol.md`. A backend implements this trait with its
/// `extern "C"` declarations and gets a complete `core.Host` from
/// `NativeHost`; the mapping between protocol values and ABI integers lives
/// here once, so the three backends cannot drift apart.
pub(open) trait Shim {
  /// Open the primary window (window 0); false if the toolkit or display is missing.
  fn open(Self) -> Bool
  fn create(Self, Int32, Int32, Int32, Int32, Bytes, Int32) -> Int32
  fn text(Self, Int32, Bytes, Int32) -> Int32
  /// `op`:
  ///  1 checked, 2 enabled, 3 focus, 4 selection, 5 scroll-to, 6 cursor,
  ///  7 open-window, 8 close-window, 9 set-title, 10 set-icon (RGBA bytes),
  /// 11 set-menu, 12 set-clipboard, 13 read-clipboard, 14 open-file-dialog,
  /// 15 save-file-dialog, 16 message-dialog, 17 set-window-size.
  fn set(Self, Int32, Int32, Int32, Int32, Bytes, Int32) -> Int32
  fn remove(Self, Int32) -> Int32
  /// Block for the next event and return its kind (see `next_typed_event`).
  fn next(Self) -> Int32
  fn event_id(Self) -> Int32
  fn event_a(Self) -> Int32
  fn event_b(Self) -> Int32
  fn event_text_len(Self) -> Int32
  fn event_text_byte(Self, Int32) -> Int32
  fn width(Self) -> Int32
  fn height(Self) -> Int32
  fn scale(Self) -> Int32
  /// Per-window and system metrics: `kind` 0 = width, 1 = height, 2 = scale
  /// percent, 3 = theme (0 light, 1 dark).
  fn metric(Self, Int32, Int32) -> Int32
  fn frame(Self, Int32, Int32, Int32, Int32, Int32, Int32, Int32) -> Int32
  fn measure(Self, Int32, Bytes, Int32, Int32) -> Int32
  fn measure_height(Self) -> Int32
  fn close(Self) -> Unit
  /// Async polling extension (additive to ABI v4, see `docs/host-protocol.md`):
  /// pump the native event loop once. Wait at most `timeout_ms` for native
  /// events (`0` never blocks, negative waits until an event or `wakeup`),
  /// process what is available and return 1 if `try_next` has an event ready,
  /// 0 if not and a negative number on failure. Default: unsupported (-1).
  fn poll(Self, Int32) -> Int32 = _
  /// Pop the next event without blocking: its kind, as `next` returns it
  /// (read the payload with the `event_*` accessors), or -1 if none is ready.
  fn try_next(Self) -> Int32 = _
}

///|
impl Shim with fn poll(_, _) {
  -1
}

///|
impl Shim with fn try_next(_) {
  -1
}

///|
/// A host made of a shim. Only one may be open per process (it may own
/// multiple windows).
pub struct NativeHost[S] {
  shim : S
}

///|
/// Open the platform host (primary window 0), or `None` if the toolkit or
/// display is missing.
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
fn cursor_code(cursor : String) -> Int32 {
  match cursor {
    "" | "default" => 0
    "pointer" => 1
    "text" => 2
    "wait" => 3
    "crosshair" => 4
    "not-allowed" => 5
    "ew-resize" => 6
    "ns-resize" => 7
    _ => -1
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
fn concat_bytes(a : Bytes, b : Bytes) -> Bytes {
  let out : Array[Byte] = Array(capacity=a.length() + b.length())
  for i = 0; i < a.length(); i = i + 1 {
    out.push(a[i])
  }
  for i = 0; i < b.length(); i = i + 1 {
    out.push(b[i])
  }
  Bytes::from_array(out)
}

///|
fn encode_menus(menus : Array[@core.Menu]) -> String {
  let out = StringBuilder()
  for m in menus {
    out.write_string("M\t\{m.title}\n")
    for item in m.items {
      if item.id == 0 {
        out.write_string("S\n")
      } else {
        let en = if item.enabled { "1" } else { "0" }
        out.write_string(
          "I\t\{item.id}\t\{en}\t\{item.shortcut}\t\{item.label}\n",
        )
      }
    }
  }
  out.to_string()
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
    SetCursor(id, cursor) => {
      let code = cursor_code(cursor)
      if code < 0 {
        -1
      } else {
        self.shim.set(6, id, code, 0, none, 0)
      }
    }
    OpenWindow(win_id, title, w, h) => {
      let b = @utf8.encode(title)
      self.shim.set(7, win_id, w, h, b, b.length())
    }
    CloseWindow(win_id) => self.shim.set(8, win_id, 0, 0, none, 0)
    SetWindowSize(win_id, w, h) => self.shim.set(17, win_id, w, h, none, 0)
    SetTitle(win_id, title) => {
      let b = @utf8.encode(title)
      self.shim.set(9, win_id, 0, 0, b, b.length())
    }
    SetIcon(win_id, w, h, rgba) =>
      self.shim.set(10, win_id, w, h, rgba, rgba.length())
    SetMenu(win_id, menus) => {
      let b = @utf8.encode(encode_menus(menus))
      self.shim.set(11, win_id, 0, 0, b, b.length())
    }
    SetClipboard(text) => {
      let b = @utf8.encode(text)
      self.shim.set(12, 0, 0, 0, b, b.length())
    }
    ReadClipboard(tag) => self.shim.set(13, tag, 0, 0, none, 0)
    OpenFileDialog(tag, title) => {
      let b = @utf8.encode(title)
      self.shim.set(14, tag, 0, 0, b, b.length())
    }
    SaveFileDialog(tag, title, default_name) => {
      let b1 = @utf8.encode(title)
      let b2 = @utf8.encode(default_name)
      let both = concat_bytes(b1, b2)
      self.shim.set(15, tag, b1.length(), 0, both, both.length())
    }
    MessageDialog(tag, title, message, confirm) => {
      let b1 = @utf8.encode(title)
      let b2 = @utf8.encode(message)
      let both = concat_bytes(b1, b2)
      self.shim.set(16, tag, b2i(confirm), b1.length(), both, both.length())
    }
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
fn[S : Shim] NativeHost::decode_event(
  self : NativeHost[S],
  kind : Int32,
) -> @core.Event {
  let id = self.shim.event_id()
  let a = self.shim.event_a()
  let b = self.shim.event_b()
  match kind {
    1 => if id == 0 { Resized } else { WindowResized(id) }
    2 => Pressed(id)
    3 => TextChanged(id, self.event_text())
    4 => Toggled(id, a != 0)
    5 => FocusChanged(id, a != 0)
    6 => SelectionChanged(id, a, b)
    7 => Scrolled(id, a, b)
    8 => KeyPressed(self.event_text(), a)
    9 => Composition(id, self.event_text())
    10 => CloseRequested(id)
    11 => Activated(id, a != 0)
    12 => ThemeChanged(if a != 0 { Dark } else { Light })
    13 => MenuSelected(id)
    14 => ClipboardRead(id, self.event_text())
    15 => DialogResult(id, a != 0, self.event_text())
    _ => Closed
  }
}

///|
/// Block for the next event and convert it to a typed event.
pub fn[S : Shim] NativeHost::next_typed_event(
  self : NativeHost[S],
) -> @core.Event {
  let kind = self.shim.next()
  self.decode_event(kind)
}

///|
/// The next event if the native queue already holds one; never blocks.
pub fn[S : Shim] NativeHost::try_next_typed_event(
  self : NativeHost[S],
) -> @core.Event? {
  let kind = self.shim.try_next()
  if kind < 0 {
    None
  } else {
    Some(self.decode_event(kind))
  }
}

///|
/// Pump the native event loop once (see `Shim::poll`).
pub fn[S : Shim] NativeHost::poll_native(
  self : NativeHost[S],
  timeout_ms : Int32,
) -> Int32 {
  self.shim.poll(timeout_ms)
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
pub impl[S : Shim] @core.Host for NativeHost[S] with fn try_next_event(self) {
  self.try_next_typed_event()
}

///|
pub impl[S : Shim] @core.Host for NativeHost[S] with fn viewport(self) {
  (self.shim.width(), self.shim.height())
}

///|
pub impl[S : Shim] @core.Host for NativeHost[S] with fn window_viewport(
  self,
  win_id,
) {
  (self.shim.metric(win_id, 0), self.shim.metric(win_id, 1))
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
pub impl[S : Shim] @core.Host for NativeHost[S] with fn window_scale_percent(
  self,
  win_id,
) {
  self.shim.metric(win_id, 2)
}

///|
pub impl[S : Shim] @core.Host for NativeHost[S] with fn theme(self) {
  if self.shim.metric(0, 3) != 0 {
    Dark
  } else {
    Light
  }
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
