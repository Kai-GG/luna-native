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
  /// 15 save-file-dialog, 16 message-dialog, 17 set-window-size,
  /// 18 set-visual-style (see `encode_visual`), 19 set-measure-font,
  /// 20 set-image (`a` x `b` raw RGBA8 when both are positive, `a == -1`
  /// clears the image, otherwise the payload is an encoded PNG/JPEG), 21 set-image-fit
  /// (`a`: 0 contain, 1 cover, 2 fill, 3 original), 22 set-options (payload:
  /// the options joined by `\n`), 23 set-selected (`a`: index or -1),
  /// 24 set-progress (`a`: fraction * 10000, `b`: 1 if indeterminate),
  /// 25 set-slider-ticks (`a`: the highest position), 26 set-slider-position
  /// (`a`), 27 set-context-menu (payload: `encode_menu_items`, empty clears),
  /// 28 move (`a`: parent, `b`: the new index among its children),
  /// 29 set-interactive (`a`: the `interact_*` bit set, `0` = none; 16 asks
  /// for `PointerDragged`),
  /// 30 set-placeholder (payload: the hint, empty clears),
  /// 31 set-password (`a`: 1 = hide the characters),
  /// 32 open-external (payload: a URL or a local path; the host re-checks it
  /// and refuses with -1 what `core.is_safe_external_target` would refuse),
  /// 33 set-tray (protocol v9; `id`: byte length of the menu text, `a`: byte
  /// length of the title, `b`: byte length of the tooltip; payload: title,
  /// tooltip and `encode_menu_items` text, concatenated; shows the tray icon
  /// or replaces its title, tooltip and menu, and keeps its image),
  /// 34 set-tray-icon (`a` x `b` raw RGBA8; `a == 0` restores the default
  /// icon; a no-op while no tray is shown),
  /// 35 remove-tray (a no-op while none is shown),
  /// 36 notify (`id`: byte length of the title; payload: title and body
  /// concatenated; best effort, a host without a notification service
  /// returns 0 and shows nothing),
  /// 37 set-focusable (protocol v10; `a`: 1 = the container, label or image
  /// takes keyboard focus by click and `Focus`, reporting event kind 5),
  /// 38 blur (no node keeps keyboard focus; the window does),
  /// 39 set-timer (`id`: the tag, `a`: the delay in ms; a one-shot timer that
  /// reports event kind 30),
  /// 40 focus-window (`id`: the window; raise and activate it),
  /// 41 set-window-min-size (`id`: the window, `a` x `b`: content size in
  /// logical px, `0` = no limit), 42 set-window-max-size (same),
  /// 43 set-window-position (`id`: the window, `a`, `b`: the top-left corner
  /// in logical screen px), 44 center-window, 45 set-always-on-top (`a`: 1/0).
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
  /// percent, 3 = theme (0 light, 1 dark), 4 = window x, 5 = window y (the
  /// top-left corner in logical screen px), 6 = screen width, 7 = screen
  /// height (the primary work area; protocol v10).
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
  /// `(min, max, step)` of each mounted slider: the shim only knows integer
  /// positions, this adapter converts to and from the protocol's values.
  priv sliders : @hashmap.HashMap[Int32, (Double, Double, Double)]
}

///|
/// Open the platform host (primary window 0), or `None` if the toolkit or
/// display is missing.
pub fn[S : Shim] NativeHost::open(shim : S) -> NativeHost[S]? {
  if shim.open() {
    Some({ shim, sliders: @hashmap.HashMap([]), })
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
    "image" => 10
    "select" => 11
    "progress" => 12
    "slider" => 13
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
fn round_x100(v : Double) -> Int32 {
  (v * 100.0 + 0.5).to_int()
}

///|
fn color_field(c : @core.Color?) -> String {
  match c {
    Some(c) => c.to_rgba_hex()
    None => "-"
  }
}

///|
/// The payload of shim `set` op 18 (`SetVisualStyle`, line format `v2`): one
/// UTF-8 line of tab-separated fields,
/// `v2 <color> <bg> <border-color> <size*100> <weight> <align> <radius*100>
/// <opacity*1000> <bt*100> <br*100> <bb*100> <bl*100> <pt*100> <pr*100>
/// <pb*100> <pl*100> <clip> <scroll-x> <family>`; colours are `rrggbbaa` hex
/// or `-` (unset), `size*100` is 0 for the platform default, `weight` is 0
/// (default) or 400/500/600/700, `align` is 0 start / 1 center / 2 end / -1
/// (unset), `bt..bl` are the per-side border widths (top, right, bottom,
/// left) and `pt..pl` the leaf text padding, both in logical px * 100, `clip`
/// and `scroll-x` are 0/1, and `family` (last, so it may hold anything but a
/// newline) is empty for the default. The widest border side also travels in
/// `a` (logical px * 100). Hosts apply the whole line every time: a field
/// that is unset resets that property to the platform default.
pub fn encode_visual(v : @core.VisualStyle, vb : @core.VisualBox) -> String {
  let size = match v.font_size {
    Some(s) => round_x100(s)
    None => 0
  }
  let weight = match v.font_weight {
    Some(w) => w.to_int()
    None => 0
  }
  let align = match v.text_align {
    Some(Start) => 0
    Some(Center) => 1
    Some(End) => 2
    None => -1
  }
  let family = match v.font_family {
    Some(f) => f
    None => ""
  }
  let opacity = (v.opacity * 1000.0 + 0.5).to_int()
  let b = vb.border
  let p = vb.padding
  let clip = b2i(vb.clip)
  let scroll_x = b2i(vb.scroll_x)
  "v2\t\{color_field(v.color)}\t\{color_field(v.background_color)}\t\{color_field(v.border_color)}\t\{size}\t\{weight}\t\{align}\t\{round_x100(v.border_radius)}\t\{opacity}\t\{round_x100(b.top)}\t\{round_x100(b.right)}\t\{round_x100(b.bottom)}\t\{round_x100(b.left)}\t\{round_x100(p.top)}\t\{round_x100(p.right)}\t\{round_x100(p.bottom)}\t\{round_x100(p.left)}\t\{clip}\t\{scroll_x}\t\{family}"
}

///|
fn encode_menu_item(item : @core.MenuItem, out : StringBuilder) -> Unit {
  if item.id == 0 {
    out.write_string("S\n")
  } else {
    let en = if item.enabled { "1" } else { "0" }
    out.write_string("I\t\{item.id}\t\{en}\t\{item.shortcut}\t\{item.label}\n")
  }
}

///|
/// The payload of shim `set` op 27: one line per item, `S` for a separator or
/// `I<TAB>id<TAB>enabled<TAB>shortcut<TAB>label`, like the lines of a menu
/// bar's menu (see `encode_menus`) but without the `M` title lines.
pub fn encode_menu_items(items : Array[@core.MenuItem]) -> String {
  let out = StringBuilder()
  for item in items {
    encode_menu_item(item, out)
  }
  out.to_string()
}

///|
fn fit_code(fit : @core.ImageFit) -> Int32 {
  match fit {
    Contain => 0
    Cover => 1
    Fill => 2
    Original => 3
  }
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
    Move(id, parent, index) => self.shim.set(28, id, parent, index, none, 0)
    SetImage(id, src) =>
      match src {
        Empty => self.shim.set(20, id, -1, 0, none, 0)
        Encoded(data) => self.shim.set(20, id, 0, 0, data, data.length())
        Rgba(w, h, data) => self.shim.set(20, id, w, h, data, data.length())
      }
    SetImageFit(id, fit) => self.shim.set(21, id, fit_code(fit), 0, none, 0)
    SetOptions(id, options) => {
      let b = @utf8.encode(options.join("\n"))
      self.shim.set(22, id, options.length(), 0, b, b.length())
    }
    SetSelected(id, index) => self.shim.set(23, id, index, 0, none, 0)
    SetProgress(id, value, indeterminate) =>
      self.shim.set(
        24,
        id,
        (value * 10000.0 + 0.5).to_int(),
        b2i(indeterminate),
        none,
        0,
      )
    SetRange(id, min, max, step) =>
      if !(min - min == 0.0 &&
        max - max == 0.0 &&
        max > min &&
        step >= 0.0 &&
        step - step == 0.0) {
        -1
      } else {
        self.sliders[id] = (min, max, step)
        self.shim.set(25, id, @core.slider_ticks(min, max, step), 0, none, 0)
      }
    SetValue(id, value) =>
      match self.sliders.get(id) {
        Some((min, max, step)) =>
          self.shim.set(
            26,
            id,
            @core.slider_position(value, min, max, step),
            0,
            none,
            0,
          )
        None => -1
      }
    SetContextMenu(id, items) => {
      let b = @utf8.encode(encode_menu_items(items))
      self.shim.set(27, id, 0, 0, b, b.length())
    }
    SetInteractive(id, flags) => self.shim.set(29, id, flags, 0, none, 0)
    SetPlaceholder(id, text) => {
      let b = @utf8.encode(text)
      self.shim.set(30, id, 0, 0, b, b.length())
    }
    SetPassword(id, on) => self.shim.set(31, id, b2i(on), 0, none, 0)
    OpenExternal(target) =>
      if @core.is_safe_external_target(target) {
        let b = @utf8.encode(target)
        self.shim.set(32, 0, 0, 0, b, b.length())
      } else {
        -1
      }
    SetTray(spec) => {
      let t = @utf8.encode(spec.title)
      let tip = @utf8.encode(spec.tooltip)
      let m = @utf8.encode(encode_menu_items(spec.menu))
      let all = concat_bytes(concat_bytes(t, tip), m)
      let rc = self.shim.set(
        33,
        m.length(),
        t.length(),
        tip.length(),
        all,
        all.length(),
      )
      if rc < 0 {
        rc
      } else {
        match spec.icon {
          Some(i) =>
            self.shim.set(34, 0, i.width, i.height, i.rgba, i.rgba.length())
          None => self.shim.set(34, 0, 0, 0, none, 0)
        }
      }
    }
    RemoveTray => self.shim.set(35, 0, 0, 0, none, 0)
    SetFocusable(id, on) => self.shim.set(37, id, b2i(on), 0, none, 0)
    Blur => self.shim.set(38, 0, 0, 0, none, 0)
    SetTimer(tag, delay) => self.shim.set(39, tag, delay, 0, none, 0)
    FocusWindow(win) => self.shim.set(40, win, 0, 0, none, 0)
    SetWindowConstraints(win, min_w, min_h, max_w, max_h) => {
      let rc = self.shim.set(41, win, min_w, min_h, none, 0)
      if rc < 0 {
        rc
      } else {
        self.shim.set(42, win, max_w, max_h, none, 0)
      }
    }
    SetWindowPosition(win, x, y) => self.shim.set(43, win, x, y, none, 0)
    CenterWindow(win) => self.shim.set(44, win, 0, 0, none, 0)
    SetAlwaysOnTop(win, on) => self.shim.set(45, win, b2i(on), 0, none, 0)
    Notify(title, body) => {
      let t = @utf8.encode(title)
      let all = concat_bytes(t, @utf8.encode(body))
      self.shim.set(36, t.length(), 0, 0, all, all.length())
    }
    Create(id, parent, index, kind, text) => {
      let b = @utf8.encode(text)
      self.shim.create(id, parent, index, kind_code(kind), b, b.length())
    }
    SetText(id, text) => {
      let b = @utf8.encode(text)
      self.shim.text(id, b, b.length())
    }
    Remove(id) => {
      self.sliders.remove(id)
      self.shim.remove(id)
    }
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
    SetVisualStyle(id, visual, vb) => {
      let b = @utf8.encode(encode_visual(visual, vb))
      self.shim.set(18, id, round_x100(vb.border.max_side()), 0, b, b.length())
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
/// The paths of a `FilesDropped` event: the shim reports them joined by `\n`.
fn split_paths(text : String) -> Array[String] {
  let out : Array[String] = []
  if text == "" {
    return out
  }
  for p in text.split("\n") {
    let s = p.to_owned()
    if s != "" {
      out.push(s)
    }
  }
  out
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
    16 => OptionSelected(id, a)
    17 =>
      match self.sliders.get(id) {
        Some((min, max, step)) =>
          ValueChanged(id, @core.slider_value_at(a, min, max, step))
        None => ValueChanged(id, 0.0)
      }
    18 => ImageDecoded(id, a, b)
    19 => Clicked(id)
    20 => DoubleClicked(id)
    21 => PointerEntered(id)
    22 => PointerExited(id)
    23 => PointerDown(id)
    24 => PointerUp(id)
    25 => Submitted(id)
    26 => FilesDropped(id, split_paths(self.event_text()))
    27 => PointerDragged(id, a, b)
    28 => TrayActivated
    29 => WindowMoved(id, a, b)
    30 => TimerFired(id)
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
pub impl[S : Shim] @core.Host for NativeHost[S] with fn window_position(
  self,
  win_id,
) {
  (self.shim.metric(win_id, 4), self.shim.metric(win_id, 5))
}

///|
pub impl[S : Shim] @core.Host for NativeHost[S] with fn screen_size(self) {
  (self.shim.metric(0, 6), self.shim.metric(0, 7))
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

///|
/// Measure with a font: the shim is told the font (`set` op 19: `a` = size *
/// 100, `b` = weight, payload = family), measures, and the font is reset so
/// unstyled measurements are unaffected. A shim that does not know op 19 makes
/// this fall back to the deterministic estimate.
pub impl[S : Shim] @core.Host for NativeHost[S] with fn measure_styled(
  self,
  kind,
  text,
  max_width,
  font,
) {
  if font.is_default() {
    return @core.Host::measure(self, kind, text, max_width)
  }
  let none = @utf8.encode("")
  let fam = @utf8.encode(font.family)
  if self.shim.set(
      19,
      0,
      round_x100(font.size),
      font.weight.to_int(),
      fam,
      fam.length(),
    ) <
    0 {
    return @core.estimate_metrics_styled(kind, text, max_width, font)
  }
  let k = kind_code(kind)
  let b = @utf8.encode(text)
  let w = self.shim.measure(k, b, b.length(), max_width)
  let h = if w < 0 { 0 } else { self.shim.measure_height() }
  ignore(self.shim.set(19, 0, 0, 0, none, 0))
  if w < 0 {
    @core.estimate_metrics_styled(kind, text, max_width, font)
  } else {
    (w, h)
  }
}
