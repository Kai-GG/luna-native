///|
/// System appearance preference reported by the host.
#derive(Eq, Debug)
pub(all) enum Theme {
  Light
  Dark
}

///|
/// Standard cross-platform cursor shapes. The empty string means the control's
/// default cursor.
pub let cursor_default : String = ""

///|
pub let cursor_pointer : String = "pointer"

///|
pub let cursor_text : String = "text"

///|
pub let cursor_wait : String = "wait"

///|
pub let cursor_crosshair : String = "crosshair"

///|
pub let cursor_not_allowed : String = "not-allowed"

///|
pub let cursor_ew_resize : String = "ew-resize"

///|
pub let cursor_ns_resize : String = "ns-resize"

///|
pub fn is_known_cursor(cursor : String) -> Bool {
  cursor == cursor_default ||
  cursor == "default" ||
  cursor == cursor_pointer ||
  cursor == cursor_text ||
  cursor == cursor_wait ||
  cursor == cursor_crosshair ||
  cursor == cursor_not_allowed ||
  cursor == cursor_ew_resize ||
  cursor == cursor_ns_resize
}

///|
/// Raw 32-bit RGBA8888 pixel data for a window (or app) icon.
#derive(Eq, Debug)
pub(all) struct Icon {
  width : Int32
  height : Int32
  rgba : Bytes
}

///|
pub fn Icon::new(width : Int32, height : Int32, rgba : Bytes) -> Icon {
  { width, height, rgba, }
}

///|
/// One entry in a native pull-down menu. `id == 0` represents a separator.
#derive(Eq, Debug)
pub(all) struct MenuItem {
  id : Int32
  label : String
  shortcut : String
  enabled : Bool
}

///|
/// A clickable native menu item. `shortcut` is an optional single key combined
/// with the platform primary modifier (Cmd on macOS, Ctrl elsewhere).
pub fn menu_item(
  id : Int32,
  label : String,
  shortcut~ : String = "",
  enabled~ : Bool = true,
) -> MenuItem {
  { id, label, shortcut, enabled, }
}

///|
/// A visual separator between menu items.
pub fn menu_separator() -> MenuItem {
  { id: 0, label: "", shortcut: "", enabled: false, }
}

///|
/// The system tray (status area / menu bar extra) icon of the app (protocol
/// v9, `Runtime::set_tray`). `title` is a short label (shown next to or in
/// place of the icon where the platform has room for text, and as the
/// tooltip's fallback), `tooltip` the hover text, `icon` an optional RGBA
/// image (`None` = a generic icon), and `menu` the entries of the context menu
/// the tray icon opens; choosing one reports `MenuSelected(id)` like any other
/// menu item (`id == 0` is a separator).
#derive(Eq, Debug)
pub(all) struct TraySpec {
  title : String
  tooltip : String
  icon : Icon?
  menu : Array[MenuItem]
}

///|
/// A tray icon spec with no icon image and no menu.
pub fn TraySpec::new(
  title : String,
  tooltip~ : String = "",
  icon~ : Icon? = None,
  menu~ : Array[MenuItem] = [],
) -> TraySpec {
  { title, tooltip, icon, menu, }
}

///|
/// A top-level menu in a window's menu bar (or the macOS application menu bar).
#derive(Eq, Debug)
pub(all) struct Menu {
  title : String
  items : Array[MenuItem]
}

///|
pub fn menu(title : String, items : Array[MenuItem]) -> Menu {
  { title, items, }
}

///|
/// A declared keyboard shortcut of a window: when the window has focus and
/// the host reports the chord (`KeyPressed(key, mods)`), the runner delivers
/// `ShortcutActivated(id)` to `App::on_event` right after that `KeyPressed`.
/// Because every host already reports the chords of a modifier key, the
/// shortcuts behave identically on GTK, AppKit and Win32.
///
/// `mods` is a bit set of `mod_shift`, `mod_ctrl`, `mod_alt`, `mod_meta` and
/// `mod_primary`; `mod_primary` stands for Cmd on macOS and Ctrl elsewhere.
/// `key` is a single lowercase character or `Escape`, `Enter`, `F1`..`F12`.
/// Hosts only report a key that is combined with Ctrl, Alt or Cmd, or one of
/// those named keys, so a shortcut must have one of them.
///
/// Do not give a shortcut the chord of a window-menu item (`MenuItem.shortcut`):
/// the host's menu would handle it too.
#derive(Eq, Debug)
pub(all) struct Shortcut {
  id : Int32
  key : String
  mods : Int32
}

///|
pub fn Shortcut::new(
  id : Int32,
  key : String,
  mods~ : Int32 = mod_primary,
) -> Shortcut {
  { id, key: normalize_key(key), mods, }
}

///|
let function_keys : Array[String] = [
  "F1", "F2", "F3", "F4", "F5", "F6", "F7", "F8", "F9", "F10", "F11", "F12",
]

///|
fn normalize_key(key : String) -> String {
  let k = key.to_lower()
  match k {
    "esc" | "escape" => "Escape"
    "enter" | "return" => "Enter"
    "up" | "arrowup" => "ArrowUp"
    "down" | "arrowdown" => "ArrowDown"
    "left" | "arrowleft" => "ArrowLeft"
    "right" | "arrowright" => "ArrowRight"
    "home" => "Home"
    "end" => "End"
    "pageup" | "pgup" => "PageUp"
    "pagedown" | "pgdn" => "PageDown"
    _ =>
      match function_keys.search_by(fn(f) { f.to_lower() == k }) {
        Some(i) => function_keys[i]
        None => k
      }
  }
}

///|
/// Parse a chord such as `"Mod+S"`, `"Ctrl+Shift+Z"`, `"Alt+F4"` or
/// `"Escape"`: modifiers `Mod`/`Primary`/`CmdOrCtrl`, `Ctrl`, `Alt`/`Option`,
/// `Shift`, `Meta`/`Cmd`/`Super`/`Win`, joined by `+`, then the key. `None`
/// when a part is not understood.
pub fn parse_shortcut(spec : String) -> (String, Int32)? {
  let parts : Array[String] = []
  for p in spec.split("+") {
    parts.push(p.trim(chars=" ").to_owned())
  }
  if parts.length() == 0 {
    return None
  }
  let mut mods = 0
  for i = 0; i < parts.length() - 1; i = i + 1 {
    match parts[i].to_lower() {
      "mod" | "primary" | "cmdorctrl" | "commandorcontrol" =>
        mods = mods | mod_primary
      "ctrl" | "control" => mods = mods | mod_ctrl
      "alt" | "option" => mods = mods | mod_alt
      "shift" => mods = mods | mod_shift
      "meta" | "cmd" | "command" | "super" | "win" => mods = mods | mod_meta
      _ => return None
    }
  }
  let key = parts[parts.length() - 1]
  if key == "" {
    return None
  }
  Some((normalize_key(key), mods))
}

///|
/// A shortcut from a chord text (see `parse_shortcut`). A chord that does not
/// parse gives an empty key, which `validate_windows` rejects.
pub fn shortcut(id : Int32, spec : String) -> Shortcut {
  match parse_shortcut(spec) {
    Some((key, mods)) => { id, key, mods, }
    None => { id, key: "", mods: 0, }
  }
}

///|
fn is_named_key(key : String) -> Bool {
  key == "Escape" ||
  key == "Enter" ||
  key == "ArrowUp" ||
  key == "ArrowDown" ||
  key == "ArrowLeft" ||
  key == "ArrowRight" ||
  key == "Home" ||
  key == "End" ||
  key == "PageUp" ||
  key == "PageDown" ||
  function_keys.contains(key)
}

///|
/// Does a chord reported by the host (`key`, `mods`) trigger `declared`?
/// A declared `Primary` matches Ctrl, or Cmd when the host reports Cmd as
/// the primary modifier; every other modifier must match exactly.
pub fn Shortcut::matches(self : Shortcut, key : String, mods : Int32) -> Bool {
  if normalize_key(key) != self.key {
    return false
  }
  let event = mods & (mod_primary ^ 31)
  if (self.mods & mod_primary) != 0 {
    if (mods & mod_primary) == 0 {
      return false
    }
    let implied = if (mods & mod_meta) != 0 { mod_meta } else { mod_ctrl }
    event == ((self.mods & (mod_primary ^ 31)) | implied)
  } else {
    event == self.mods
  }
}

///|
fn validate_shortcuts(
  win_id : Int32,
  shortcuts : Array[Shortcut],
) -> TreeError? {
  let ids : @hashset.HashSet[Int32] = @hashset.HashSet([])
  for i = 0; i < shortcuts.length(); i = i + 1 {
    let sc = shortcuts[i]
    if sc.id <= 0 {
      return Some(InvalidShortcut(win_id, "shortcut id must be positive"))
    }
    if ids.contains(sc.id) {
      return Some(InvalidShortcut(win_id, "duplicate shortcut id \{sc.id}"))
    }
    ids.insert(sc.id)
    if sc.key == "" {
      return Some(InvalidShortcut(win_id, "shortcut \{sc.id} has no valid key"))
    }
    if sc.mods < 0 || sc.mods > 31 {
      return Some(
        InvalidShortcut(win_id, "shortcut \{sc.id} has unknown modifiers"),
      )
    }
    if !(is_named_key(sc.key) || sc.key.to_array().length() == 1) {
      return Some(
        InvalidShortcut(
          win_id,
          "shortcut \{sc.id}: key must be one character, Escape, Enter, F1..F12, an arrow key, Home, End, PageUp or PageDown",
        ),
      )
    }
    if sc.key.contains("\u{0}") || has_menu_control_char(sc.key) {
      return Some(
        InvalidShortcut(
          win_id,
          "shortcut \{sc.id} has a control character in its key",
        ),
      )
    }
    if !is_named_key(sc.key) &&
      (sc.mods & (mod_ctrl | mod_alt | mod_meta | mod_primary)) == 0 {
      return Some(
        InvalidShortcut(
          win_id,
          "shortcut \{sc.id} needs Ctrl, Alt, Meta or Mod: hosts do not report a plain character key",
        ),
      )
    }
    for j = 0; j < i; j = j + 1 {
      if shortcuts[j].key == sc.key && shortcuts[j].mods == sc.mods {
        return Some(
          InvalidShortcut(
            win_id,
            "shortcuts \{shortcuts[j].id} and \{sc.id} use the same chord",
          ),
        )
      }
    }
  }
  None
}

///|
/// Declarative description of one native desktop window. `id == 0` is the
/// primary window opened at startup; positive IDs open secondary windows.
/// `width`/`height` are the content size in logical pixels; `0` keeps the
/// default (360x240). For the primary window both must be positive to apply.
#derive(Eq, Debug)
pub(all) struct Window {
  id : Int32
  title : String
  width : Int32
  height : Int32
  root : Element
  icon : Icon?
  menus : Array[Menu]
  shortcuts : Array[Shortcut]
  /// Protocol v10: size limits, position, centring and always-on-top.
  options : WindowOptions
}

///|
/// Placement and limits of a window (protocol v10). Everything is in logical
/// pixels; a `0` limit means none. `position` is the top-left corner of the
/// window in screen coordinates (`None` = where the system puts it); `center`
/// centres it on the screen when the window opens (and again whenever
/// `center` turns from `false` to `true`), and wins over `position` at open.
/// The options are declarative like the rest of the window: a change of a
/// field becomes the matching command, an unchanged window sends nothing. A
/// window the user moves keeps where the user put it until the app changes
/// its declared `position`.
#derive(Eq, Debug)
pub(all) struct WindowOptions {
  min_width : Int32
  min_height : Int32
  max_width : Int32
  max_height : Int32
  position : (Int32, Int32)?
  center : Bool
  always_on_top : Bool
}

///|
pub let default_window_options : WindowOptions = {
  min_width: 0,
  min_height: 0,
  max_width: 0,
  max_height: 0,
  position: None,
  center: false,
  always_on_top: false,
}

///|
pub fn WindowOptions::new(
  min_width~ : Int32 = 0,
  min_height~ : Int32 = 0,
  max_width~ : Int32 = 0,
  max_height~ : Int32 = 0,
  position~ : (Int32, Int32)? = None,
  center~ : Bool = false,
  always_on_top~ : Bool = false,
) -> WindowOptions {
  {
    min_width,
    min_height,
    max_width,
    max_height,
    position,
    center,
    always_on_top,
  }
}

///|
fn WindowOptions::has_limits(self : WindowOptions) -> Bool {
  self.min_width != 0 ||
  self.min_height != 0 ||
  self.max_width != 0 ||
  self.max_height != 0
}

///|
/// The commands that make a freshly opened window `win_id` match `self`.
fn WindowOptions::open_patches(
  self : WindowOptions,
  win_id : Int32,
  out : Array[Patch],
) -> Unit {
  if self.has_limits() {
    out.push(
      SetWindowConstraints(
        win_id,
        self.min_width,
        self.min_height,
        self.max_width,
        self.max_height,
      ),
    )
  }
  if self.center {
    out.push(CenterWindow(win_id))
  } else {
    match self.position {
      Some((x, y)) => out.push(SetWindowPosition(win_id, x, y))
      None => ()
    }
  }
  if self.always_on_top {
    out.push(SetAlwaysOnTop(win_id, true))
  }
}

///|
/// The commands that turn the options `old` of an open window into `self`.
fn WindowOptions::diff_patches(
  self : WindowOptions,
  old : WindowOptions,
  win_id : Int32,
  out : Array[Patch],
) -> Unit {
  if self.has_limits() != old.has_limits() ||
    self.min_width != old.min_width ||
    self.min_height != old.min_height ||
    self.max_width != old.max_width ||
    self.max_height != old.max_height {
    out.push(
      SetWindowConstraints(
        win_id,
        self.min_width,
        self.min_height,
        self.max_width,
        self.max_height,
      ),
    )
  }
  if self.center && !old.center {
    out.push(CenterWindow(win_id))
  } else if self.position != old.position {
    match self.position {
      Some((x, y)) => out.push(SetWindowPosition(win_id, x, y))
      None => ()
    }
  }
  if self.always_on_top != old.always_on_top {
    out.push(SetAlwaysOnTop(win_id, self.always_on_top))
  }
}

///|
pub fn Window::new(
  id : Int32,
  title : String,
  root : Element,
  width~ : Int32 = 0,
  height~ : Int32 = 0,
  icon~ : Icon? = None,
  menus~ : Array[Menu] = [],
  shortcuts~ : Array[Shortcut] = [],
  options~ : WindowOptions = default_window_options,
) -> Window {
  { id, title, width, height, root, icon, menus, shortcuts, options, }
}

///|
/// A window's outer geometry, for persisting and restoring it (protocol v10):
/// the top-left corner `x`, `y` in logical screen pixels and the content size
/// `width` x `height` in logical pixels. It is what `Event::WindowGeometry`
/// reports; `encode` / `decode` turn it into a short text an app can keep in a
/// settings file, and `restore` brings a stored one back onto the screen.
#derive(Eq, Debug)
pub(all) struct WindowBounds {
  x : Int32
  y : Int32
  width : Int32
  height : Int32
}

///|
pub fn WindowBounds::new(
  x : Int32,
  y : Int32,
  width : Int32,
  height : Int32,
) -> WindowBounds {
  { x, y, width, height, }
}

///|
/// A decimal integer with an optional leading `-`, within the `Int32` range.
fn parse_i32(text : String) -> Int32? {
  let chars = text.to_array()
  if chars.length() == 0 {
    return None
  }
  let neg = chars[0] == '-'
  let mut acc : Int64 = 0
  let mut digits = 0
  for i = (if neg { 1 } else { 0 }); i < chars.length(); i = i + 1 {
    let d = chars[i].to_int() - '0'.to_int()
    if d < 0 || d > 9 {
      return None
    }
    acc = acc * 10L + d.to_int64()
    digits = digits + 1
    if acc > 2147483648L {
      return None
    }
  }
  if digits == 0 {
    return None
  }
  let v = if neg { -acc } else { acc }
  if v > 2147483647L || v < -2147483648L {
    None
  } else {
    Some(v.to_int())
  }
}

///|
/// `x,y,width,height`, e.g. `"120,80,900,640"`.
pub fn WindowBounds::encode(self : WindowBounds) -> String {
  "\{self.x},\{self.y},\{self.width},\{self.height}"
}

///|
/// The bounds `encode` wrote, or `None` for anything else (wrong field count,
/// not a number, a non-positive size). Spaces around the numbers are ignored.
pub fn WindowBounds::decode(text : String) -> WindowBounds? {
  let parts = text.split(",").collect()
  if parts.length() != 4 {
    return None
  }
  let nums : Array[Int32] = []
  for p in parts {
    match parse_i32(p.trim(chars=" ").to_owned()) {
      Some(n) => nums.push(n)
      None => return None
    }
  }
  if nums[2] <= 0 || nums[3] <= 0 {
    return None
  }
  Some({ x: nums[0], y: nums[1], width: nums[2], height: nums[3], })
}

///|
/// Make stored bounds safe to restore on a screen of `screen_w` x `screen_h`
/// logical pixels (a monitor may have gone away or become smaller): the size
/// is limited to the screen and to at least `min_w` x `min_h`, and the window is
/// moved so that at least `margin` pixels of it stay visible on every side
/// that could hide it (a title bar can always be grabbed). A screen of
/// unknown size (`0`) only limits the size from below.
pub fn WindowBounds::clamp(
  self : WindowBounds,
  screen_w : Int32,
  screen_h : Int32,
  min_w~ : Int32 = 100,
  min_h~ : Int32 = 80,
  margin~ : Int32 = 80,
) -> WindowBounds {
  let mut w = if self.width < min_w { min_w } else { self.width }
  let mut h = if self.height < min_h { min_h } else { self.height }
  let mut x = self.x
  let mut y = self.y
  if screen_w > 0 && screen_h > 0 {
    if w > screen_w {
      w = screen_w
    }
    if h > screen_h {
      h = screen_h
    }
    let m = if margin > w { w } else { margin }
    let mv = if margin > h { h } else { margin }
    // At least `m` columns / `mv` rows stay on the screen.
    if x > screen_w - m {
      x = screen_w - m
    }
    if x < m - w {
      x = m - w
    }
    if y > screen_h - mv {
      y = screen_h - mv
    }
    // The title bar must not go above the top edge.
    if y < 0 {
      y = 0
    }
  }
  { x, y, width: w, height: h, }
}

///|
/// Bounds decoded from `text` and clamped for the screen, or `None` when the
/// text is not valid bounds.
pub fn WindowBounds::restore(
  text : String,
  screen_w : Int32,
  screen_h : Int32,
) -> WindowBounds? {
  match WindowBounds::decode(text) {
    Some(b) => Some(b.clamp(screen_w, screen_h))
    None => None
  }
}

///|
/// The window `win` with the size and position of `bounds`: its declared
/// `width` / `height` and `options.position`.
pub fn Window::with_bounds(self : Window, bounds : WindowBounds) -> Window {
  {
    ..self,
    width: bounds.width,
    height: bounds.height,
    options: {
      ..self.options,
      center: false,
      position: Some((bounds.x, bounds.y)),
    },
  }
}

///|
/// The `Create` parent sentinel for the root element of window `win_id`:
/// `0` for the primary window, `-win_id` for secondary windows.
pub fn window_parent(win_id : Int32) -> Int32 {
  -win_id
}

///|
fn has_menu_control_char(s : String) -> Bool {
  s.contains("\u{0}") || s.contains("\n") || s.contains("\t")
}

///|
/// Validate a full set of application windows: window 0 must be present,
/// window IDs are non-negative and unique, element IDs are positive and unique
/// across all windows, icons have matching RGBA byte lengths, and menus have
/// valid labels and unique positive item IDs.
pub fn validate_windows(windows : Array[Window]) -> Result[Unit, TreeError] {
  let seen_wins : @hashset.HashSet[Int32] = @hashset.HashSet([])
  let seen_elements : @hashset.HashSet[Int32] = @hashset.HashSet([])
  let mut has_primary = false
  for w in windows {
    if w.id < 0 {
      return Err(InvalidWindow(w.id, "window id must be non-negative"))
    }
    if seen_wins.contains(w.id) {
      return Err(DuplicateWindow(w.id))
    }
    seen_wins.insert(w.id)
    if w.id == 0 {
      has_primary = true
    }
    if w.title.contains("\u{0}") {
      return Err(InvalidWindow(w.id, "window title contains NUL"))
    }
    if w.width < 0 || w.height < 0 {
      return Err(InvalidWindow(w.id, "window size must be non-negative"))
    }
    let o = w.options
    if o.min_width < 0 ||
      o.min_height < 0 ||
      o.max_width < 0 ||
      o.max_height < 0 {
      return Err(InvalidWindow(w.id, "window size limits must be non-negative"))
    }
    if (o.max_width != 0 && o.max_width < o.min_width) ||
      (o.max_height != 0 && o.max_height < o.min_height) {
      return Err(
        InvalidWindow(w.id, "window maximum size is below its minimum"),
      )
    }
    match w.icon {
      Some(ic) =>
        if ic.width <= 0 ||
          ic.height <= 0 ||
          ic.rgba.length() != ic.width * ic.height * 4 {
          return Err(InvalidIcon(w.id))
        }
      None => ()
    }
    let seen_menu_items : @hashset.HashSet[Int32] = @hashset.HashSet([])
    for m in w.menus {
      if m.title == "" || has_menu_control_char(m.title) {
        return Err(InvalidMenu(w.id, "invalid menu title"))
      }
      for item in m.items {
        if item.id < 0 {
          return Err(InvalidMenu(w.id, "negative menu item id"))
        }
        if item.id > 0 {
          if seen_menu_items.contains(item.id) {
            return Err(InvalidMenu(w.id, "duplicate menu item id"))
          }
          seen_menu_items.insert(item.id)
          if item.label == "" ||
            has_menu_control_char(item.label) ||
            has_menu_control_char(item.shortcut) {
            return Err(InvalidMenu(w.id, "invalid menu item text"))
          }
        }
      }
    }
    match validate_shortcuts(w.id, w.shortcuts) {
      Some(e) => return Err(e)
      None => ()
    }
    match validate_node(w.root, seen_elements) {
      Err(e) => return Err(e)
      Ok(_) => ()
    }
    match validate_context_menu_ids(w.root, seen_menu_items) {
      Some(e) => return Err(e)
      None => ()
    }
  }
  if !has_primary {
    return Err(InvalidWindow(0, "primary window (id 0) is missing"))
  }
  Ok(())
}
