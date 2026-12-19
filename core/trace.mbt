///|
fn quote(text : String) -> String {
  let out = StringBuilder()
  out.write_char('"')
  for c in text {
    match c {
      '"' => out.write_string("\\\"")
      '\\' => out.write_string("\\\\")
      '\n' => out.write_string("\\n")
      '\r' => out.write_string("\\r")
      '\t' => out.write_string("\\t")
      _ => out.write_char(c)
    }
  }
  out.write_char('"')
  out.to_string()
}

///|
fn theme_name(theme : Theme) -> String {
  match theme {
    Light => "light"
    Dark => "dark"
  }
}

///|
fn color_text(c : Color?) -> String {
  match c {
    Some(c) => c.to_hex()
    None => "-"
  }
}

///|
fn weight_text(w : FontWeight?) -> String {
  match w {
    Some(w) => w.to_int().to_string()
    None => "-"
  }
}

///|
fn align_text(a : TextAlignment?) -> String {
  match a {
    Some(Start) => "start"
    Some(Center) => "center"
    Some(End) => "end"
    None => "-"
  }
}

///|
fn insets_text(b : BoxInsets) -> String {
  if b.is_uniform() {
    b.top.to_string()
  } else {
    "\{b.top},\{b.right},\{b.bottom},\{b.left}"
  }
}

///|
/// The box part of the `set-visual` trace line: ` border-sides=t,r,b,l` only
/// when the sides differ, ` padding=...` and ` clip` only when set, so a line
/// for a plain uniform border is unchanged.
fn format_box(vb : VisualBox) -> String {
  let out = StringBuilder()
  if !vb.border.is_uniform() {
    out.write_string(" border-sides=\{insets_text(vb.border)}")
  }
  if !vb.padding.is_zero() {
    out.write_string(" padding=\{insets_text(vb.padding)}")
  }
  if vb.clip {
    out.write_string(" clip")
  }
  if vb.scroll_x {
    out.write_string(" scroll-x")
  }
  out.to_string()
}

///|
/// The stable rendering of a visual style used by the `set-visual` trace line:
/// `color=#111827 bg=#ffffff font=14/600/system align=start border=#d1d5db/1
/// radius=8 opacity=1` (`-` = unset); the border width is the widest side.
pub fn format_visual(v : VisualStyle, border_width : Double) -> String {
  let size = match v.font_size {
    Some(s) => s.to_string()
    None => "-"
  }
  let family = match v.font_family {
    Some(f) => f
    None => "-"
  }
  "color=\{color_text(v.color)} bg=\{color_text(v.background_color)} font=\{size}/\{weight_text(v.font_weight)}/\{family} align=\{align_text(v.text_align)} border=\{color_text(v.border_color)}/\{border_width} radius=\{v.border_radius} opacity=\{v.opacity}"
}

///|

///|
fn format_options(options : Array[String]) -> String {
  options.map(quote).join(",")
}

///|
fn fit_name(fit : ImageFit) -> String {
  match fit {
    Contain => "contain"
    Cover => "cover"
    Fill => "fill"
    Original => "none"
  }
}

///|
fn format_image_source(src : ImageSource) -> String {
  match src {
    Empty => "source=empty"
    Encoded(data) => {
      let format = match image_format(data) {
        Some(Png) => "png"
        Some(Jpeg) => "jpeg"
        None => "unknown"
      }
      "source=encoded format=\{format} bytes=\{data.length()}"
    }
    Rgba(w, h, data) => "source=rgba size=\{w}x\{h} bytes=\{data.length()}"
  }
}

///|
/// A stable one-line rendering of a patch, used by `TracingHost`:
/// `create id=2 parent=1 index=0 kind=label text="Count: 0"`,
/// `set-text id=2 text="Count: 1"`, `remove id=2`.
pub fn format_patch(patch : Patch) -> String {
  match patch {
    Create(id, parent, index, kind, text) =>
      "create id=\{id} parent=\{parent} index=\{index} kind=\{kind} text=\{quote(text)}"
    SetText(id, text) => "set-text id=\{id} text=\{quote(text)}"
    Remove(id) => "remove id=\{id}"
    SetChecked(id, checked) => "set-checked id=\{id} checked=\{checked}"
    SetEnabled(id, enabled) => "set-enabled id=\{id} enabled=\{enabled}"
    Focus(id) => "focus id=\{id}"
    SetSelection(id, start, end) =>
      "set-selection id=\{id} start=\{start} end=\{end}"
    ScrollTo(id, x, y) => "scroll-to id=\{id} x=\{x} y=\{y}"
    SetCursor(id, cursor) => "set-cursor id=\{id} cursor=\{quote(cursor)}"
    OpenWindow(id, title, w, h) =>
      "open-window id=\{id} title=\{quote(title)} size=\{w}x\{h}"
    CloseWindow(id) => "close-window id=\{id}"
    SetTitle(id, title) => "set-title window=\{id} title=\{quote(title)}"
    SetWindowSize(id, w, h) => "set-window-size window=\{id} size=\{w}x\{h}"
    SetIcon(id, w, h, _) => "set-icon window=\{id} size=\{w}x\{h}"
    SetMenu(id, menus) => "set-menu window=\{id} menus=\{menus.length()}"
    SetClipboard(text) => "set-clipboard text=\{quote(text)}"
    ReadClipboard(tag) => "read-clipboard tag=\{tag}"
    OpenFileDialog(tag, title) =>
      "open-file-dialog tag=\{tag} title=\{quote(title)}"
    SaveFileDialog(tag, title, name) =>
      "save-file-dialog tag=\{tag} title=\{quote(title)} name=\{quote(name)}"
    MessageDialog(tag, title, message, confirm) =>
      "message-dialog tag=\{tag} title=\{quote(title)} message=\{quote(message)} confirm=\{confirm}"
    SetVisualStyle(id, v, vb) =>
      "set-visual id=\{id} \{format_visual(v, vb.border.max_side())}\{format_box(vb)}"
    Move(id, parent, index) => "move id=\{id} parent=\{parent} index=\{index}"
    SetImage(id, src) => "set-image id=\{id} \{format_image_source(src)}"
    SetImageFit(id, fit) => "set-image-fit id=\{id} fit=\{fit_name(fit)}"
    SetOptions(id, options) =>
      "set-options id=\{id} options=\{format_options(options)}"
    SetSelected(id, index) => "set-selected id=\{id} index=\{index}"
    SetProgress(id, value, indeterminate) =>
      "set-progress id=\{id} value=\{value} indeterminate=\{indeterminate}"
    SetRange(id, min, max, step) =>
      "set-range id=\{id} min=\{min} max=\{max} step=\{step}"
    SetValue(id, value) => "set-value id=\{id} value=\{value}"
    SetContextMenu(id, items) =>
      "set-context-menu id=\{id} items=\{items.length()}"
    SetInteractive(id, flags) => "set-interactive id=\{id} flags=\{flags}"
    SetPlaceholder(id, text) =>
      "set-placeholder id=\{id} text=\{quote(text)}"
    SetPassword(id, on) => "set-password id=\{id} password=\{on}"
    OpenExternal(target) => "open-external target=\{quote(target)}"
    SetTray(spec) =>
      "set-tray title=\{quote(spec.title)} tooltip=\{quote(spec.tooltip)} icon=\{spec.icon is Some(_)} items=\{spec.menu.length()}"
    RemoveTray => "remove-tray"
    Notify(title, body) => "notify title=\{quote(title)} body=\{quote(body)}"
    SetFocusable(id, on) => "set-focusable id=\{id} focusable=\{on}"
    Blur => "blur"
    SetTimer(tag, delay) => "set-timer tag=\{tag} delay=\{delay}"
    FocusWindow(win) => "focus-window window=\{win}"
    SetWindowConstraints(win, min_w, min_h, max_w, max_h) =>
      "set-window-constraints window=\{win} min=\{min_w}x\{min_h} max=\{max_w}x\{max_h}"
    SetWindowPosition(win, x, y) =>
      "set-window-position window=\{win} x=\{x} y=\{y}"
    CenterWindow(win) => "center-window window=\{win}"
    SetAlwaysOnTop(win, on) => "set-always-on-top window=\{win} on=\{on}"
  }
}

///|
/// A stable one-line rendering of an event: `closed`, `resized`,
/// `pressed id=3`, `text-changed id=4 text="Luna"`, `toggled id=8 checked=true`,
/// `key-pressed key="s" mods=18`.
pub fn format_event(event : Event) -> String {
  match event {
    Closed => "closed"
    Resized => "resized"
    Pressed(id) => "pressed id=\{id}"
    TextChanged(id, text) => "text-changed id=\{id} text=\{quote(text)}"
    Toggled(id, checked) => "toggled id=\{id} checked=\{checked}"
    FocusChanged(id, gained) => "focus-changed id=\{id} gained=\{gained}"
    SelectionChanged(id, start, end) =>
      "selection-changed id=\{id} start=\{start} end=\{end}"
    Scrolled(id, x, y) => "scrolled id=\{id} x=\{x} y=\{y}"
    KeyPressed(key, mods) => "key-pressed key=\{quote(key)} mods=\{mods}"
    Composition(id, preedit) => "composition id=\{id} text=\{quote(preedit)}"
    WindowResized(win) => "window-resized window=\{win}"
    CloseRequested(win) => "close-requested window=\{win}"
    WindowClosed(win) => "window-closed window=\{win}"
    Activated(win, active) => "activated window=\{win} active=\{active}"
    ThemeChanged(theme) => "theme-changed theme=\{theme_name(theme)}"
    MenuSelected(id) => "menu-selected id=\{id}"
    ClipboardRead(tag, text) => "clipboard-read tag=\{tag} text=\{quote(text)}"
    DialogResult(tag, ok, value) =>
      "dialog-result tag=\{tag} ok=\{ok} value=\{quote(value)}"
    OptionSelected(id, index) => "option-selected id=\{id} index=\{index}"
    ValueChanged(id, value) => "value-changed id=\{id} value=\{value}"
    ImageDecoded(id, w, h) => "image-decoded id=\{id} size=\{w}x\{h}"
    ShortcutActivated(id) => "shortcut-activated id=\{id}"
    Clicked(id) => "clicked id=\{id}"
    DoubleClicked(id) => "double-clicked id=\{id}"
    PointerEntered(id) => "pointer-entered id=\{id}"
    PointerExited(id) => "pointer-exited id=\{id}"
    PointerDown(id) => "pointer-down id=\{id}"
    PointerUp(id) => "pointer-up id=\{id}"
    PointerDragged(id, dx, dy) => "pointer-dragged id=\{id} dx=\{dx} dy=\{dy}"
    Submitted(id) => "submitted id=\{id}"
    TrayActivated => "tray-activated"
    WindowMoved(win, x, y) => "window-moved window=\{win} x=\{x} y=\{y}"
    TimerFired(tag) => "timer-fired tag=\{tag}"
    WindowGeometry(win, x, y, w, h) =>
      "window-geometry window=\{win} x=\{x} y=\{y} size=\{w}x\{h}"
    Focused(id) => "focused id=\{id}"
    Blurred(id) => "blurred id=\{id}"
    KeyDown(id, key, mods) => "key-down id=\{id} key=\{quote(key)} mods=\{mods}"
    FilesDropped(win, paths) =>
      "files-dropped window=\{win} paths=\{paths.map(quote).join(",")}"
  }
}

///|
/// A host wrapper that reports every batch, frame list and event through
/// `log` as one `luna: ...` line and otherwise forwards to the host it wraps.
/// The lines are a stable, platform-independent record of what the shared
/// core and the native backend exchanged, which the end-to-end tests use to
/// check the real applications on each desktop.
pub struct TracingHost[H] {
  inner : H
  log : (String) -> Unit
}

///|
pub fn[H] TracingHost::new(inner : H, log : (String) -> Unit) -> TracingHost[H] {
  { inner, log, }
}

///|
pub impl[H : Host] Host for TracingHost[H] with fn apply(self, patches) {
  for p in patches {
    (self.log)("luna: patch \{format_patch(p)}")
  }
  let ok = self.inner.apply(patches)
  if !ok {
    (self.log)("luna: batch rejected")
  }
  ok
}

///|
pub impl[H : Host] Host for TracingHost[H] with fn next_event(self) {
  let event = self.inner.next_event()
  (self.log)("luna: event \{format_event(event)}")
  event
}

///|
/// The non-blocking read the async runner uses (`desktop/common`'s
/// `run_async`): forwarded, and traced when an event was ready.
pub impl[H : Host] Host for TracingHost[H] with fn try_next_event(self) {
  match self.inner.try_next_event() {
    Some(event) => {
      (self.log)("luna: event \{format_event(event)}")
      Some(event)
    }
    None => None
  }
}

///|
pub impl[H : Host] Host for TracingHost[H] with fn viewport(self) {
  let (w, h) = self.inner.viewport()
  (self.log)("luna: viewport \{w}x\{h}")
  (w, h)
}

///|
pub impl[H : Host] Host for TracingHost[H] with fn place(self, frames) {
  for f in frames {
    let extra = if f.content_width != f.width || f.content_height != f.height {
      " content=\{f.content_width}x\{f.content_height}"
    } else {
      ""
    }
    (self.log)(
      "luna: frame id=\{f.id} x=\{f.x} y=\{f.y} w=\{f.width} h=\{f.height}\{extra}",
    )
  }
  self.inner.place(frames)
}

///|
pub impl[H : Host] Host for TracingHost[H] with fn close(self) {
  (self.log)("luna: close")
  self.inner.close()
}

///|
pub impl[H : Host] Host for TracingHost[H] with fn protocol_version(self) {
  self.inner.protocol_version()
}

///|
pub impl[H : Host] Host for TracingHost[H] with fn scale_percent(self) {
  let s = self.inner.scale_percent()
  (self.log)("luna: scale \{s}")
  s
}

///|
pub impl[H : Host] Host for TracingHost[H] with fn measure(
  self,
  kind,
  text,
  max_width,
) {
  self.inner.measure(kind, text, max_width)
}

///|
pub impl[H : Host] Host for TracingHost[H] with fn measure_styled(
  self,
  kind,
  text,
  max_width,
  font,
) {
  self.inner.measure_styled(kind, text, max_width, font)
}

///|
pub impl[H : Host] Host for TracingHost[H] with fn window_viewport(self, win_id) {
  let (w, h) = self.inner.window_viewport(win_id)
  if win_id == 0 {
    (self.log)("luna: viewport \{w}x\{h}")
  } else {
    (self.log)("luna: window-viewport window=\{win_id} \{w}x\{h}")
  }
  (w, h)
}

///|
pub impl[H : Host] Host for TracingHost[H] with fn window_scale_percent(
  self,
  win_id,
) {
  let s = self.inner.window_scale_percent(win_id)
  if win_id == 0 {
    (self.log)("luna: scale \{s}")
  } else {
    (self.log)("luna: window-scale window=\{win_id} \{s}")
  }
  s
}

///|
pub impl[H : Host] Host for TracingHost[H] with fn theme(self) {
  let t = self.inner.theme()
  (self.log)("luna: theme \{theme_name(t)}")
  t
}

///|
pub impl[H : Host] Host for TracingHost[H] with fn window_position(self, win_id) {
  self.inner.window_position(win_id)
}

///|
pub impl[H : Host] Host for TracingHost[H] with fn screen_size(self) {
  self.inner.screen_size()
}
