///|
/// The callbacks registered for one element with `Runtime::on_click` & co.
priv struct NodeHandlers {
  mut click : (() -> Unit)?
  mut double_click : (() -> Unit)?
  mut hover : ((Bool) -> Unit)?
  mut press : ((Bool) -> Unit)?
  mut submit : (() -> Unit)?
  mut drag : ((Int32, Int32) -> Unit)?
  mut scroll : ((Int32, Int32) -> Unit)?
  mut key_down : ((String, Int32) -> Unit)?
  /// Additional listeners (`Runtime::observe_node`) that coexist with the
  /// single handler slots above: a tooltip must not displace `on_hover`.
  observers : Array[NodeObserver]
}

///|
/// A listener on a node that never replaces another (see `observe_node`).
priv struct NodeObserver {
  hover : ((Bool) -> Unit)?
  press : ((Bool) -> Unit)?
  focus : ((Bool) -> Unit)?
  active : Ref[Bool]
}

///|
fn NodeHandlers::interactive_bits(self : NodeHandlers) -> Int32 {
  let mut m = 0
  if self.click is Some(_) {
    m = m | interact_click
  }
  if self.double_click is Some(_) {
    m = m | interact_double_click
  }
  if self.hover is Some(_) {
    m = m | interact_hover
  }
  if self.press is Some(_) {
    m = m | interact_press
  }
  if self.drag is Some(_) {
    m = m | interact_drag
  }
  m
}

///|
/// The pointer bits the `observe_node` listeners of a node ask for. They are
/// best effort: only containers, labels and images report the pointer, so
/// on any other kind they are dropped instead of making the tree invalid.
fn NodeHandlers::observer_bits(self : NodeHandlers) -> Int32 {
  let mut m = 0
  for o in self.observers {
    if o.active.val {
      if o.hover is Some(_) {
        m = m | interact_hover
      }
      if o.press is Some(_) {
        m = m | interact_press
      }
    }
  }
  m
}

///|
fn Runtime::handlers_of(self : Runtime, id : Int32) -> NodeHandlers {
  match self.reactive.handlers.get(id) {
    Some(h) => h
    None => {
      let h : NodeHandlers = {
        click: None,
        double_click: None,
        hover: None,
        press: None,
        submit: None,
        drag: None,
        scroll: None,
        key_down: None,
        observers: [],
      }
      self.reactive.handlers[id] = h
      h
    }
  }
}

///|
/// Recompute the interactive bits the registered handlers of `id` ask for and
/// tell the session if they changed (a `SetInteractive` follows).
fn Runtime::sync_handler_bits(self : Runtime, id : Int32) -> Unit {
  let (bits, observed) = match self.reactive.handlers.get(id) {
    Some(h) => (h.interactive_bits(), h.observer_bits())
    None => (0, 0)
  }
  let ov = self.override_of(id)
  if ov.interactive != bits || ov.observed != observed {
    ov.interactive = bits
    ov.observed = observed
    self.touch_ui(id)
  }
}

///|
fn Runtime::register_handler(
  self : Runtime,
  id : Int32,
  set : (NodeHandlers, Bool) -> Unit,
) -> Unit {
  let h = self.handlers_of(id)
  set(h, true)
  self.sync_handler_bits(id)
  // The handler lives as long as the scope that registered it.
  self.on_cleanup(fn() {
    set(h, false)
    self.sync_handler_bits(id)
  })
}

///|
/// Run `f` when the primary button is pressed and released on element `id`
/// (a container, label or image): the element opts in to `Clicked(id)` with a
/// `SetInteractive` patch, so a node nobody listens to costs the host
/// nothing. The handler belongs to the current owner and is removed when it is
/// disposed. `Event::Clicked(id)` also reaches `App::on_event`.
pub fn Runtime::on_click(self : Runtime, id : Int32, f : () -> Unit) -> Unit {
  self.register_handler(id, fn(h, on) {
    h.click = if on { Some(f) } else { None }
  })
}

///|
/// Run `f` on a double click of element `id` (see `on_click`).
pub fn Runtime::on_double_click(
  self : Runtime,
  id : Int32,
  f : () -> Unit,
) -> Unit {
  self.register_handler(id, fn(h, on) {
    h.double_click = if on { Some(f) } else { None }
  })
}

///|
/// Run `f(key, mods)` for every key pressed while element `id` has keyboard
/// focus (a `focusable` node or a control), before the node-scoped `on_key`
/// bindings. `key` is the key name (`"a"`, `"ArrowDown"`, `"Enter"`) and
/// `mods` the modifier bits.
pub fn Runtime::on_key_down(
  self : Runtime,
  id : Int32,
  f : (String, Int32) -> Unit,
) -> Unit {
  self.register_handler(id, fn(h, on) {
    h.key_down = if on { Some(f) } else { None }
  })
}

///|
/// Run `f(true)` when the pointer enters element `id` and `f(false)` when it
/// leaves it (see `on_click`). A visual hover effect needs no handler: use
/// `hover_style`.
pub fn Runtime::on_hover(
  self : Runtime,
  id : Int32,
  f : (Bool) -> Unit,
) -> Unit {
  self.register_handler(id, fn(h, on) {
    h.hover = if on { Some(f) } else { None }
  })
}

///|
/// Run `f(true)` when the primary button goes down on element `id` and
/// `f(false)` when it comes up (see `on_click`).
pub fn Runtime::on_press(
  self : Runtime,
  id : Int32,
  f : (Bool) -> Unit,
) -> Unit {
  self.register_handler(id, fn(h, on) {
    h.press = if on { Some(f) } else { None }
  })
}

///|
/// Run `f(dx, dy)` while the primary button is held down on element `id` and
/// the pointer moves: `dx`, `dy` is the offset in logical pixels from where the
/// button went down (`Event::PointerDragged`). Like `on_click` the node opts in
/// with `SetInteractive` (`interact_drag`).
pub fn Runtime::on_drag(
  self : Runtime,
  id : Int32,
  f : (Int32, Int32) -> Unit,
) -> Unit {
  self.register_handler(id, fn(h, on) {
    h.drag = if on { Some(f) } else { None }
  })
}

///|
/// Run `f(x, y)` when the `scroll` container `id` reports its offset
/// (`Event::Scrolled`) and with the requested offset when the app calls
/// `scroll_to` (hosts do not echo that). The host reports scroll containers
/// without asking, so nothing is sent for this.
pub fn Runtime::on_scroll(
  self : Runtime,
  id : Int32,
  f : (Int32, Int32) -> Unit,
) -> Unit {
  let h = self.handlers_of(id)
  h.scroll = Some(f)
  self.on_cleanup(fn() { h.scroll = None })
}

///|
/// Run `f(width, height)` with the placed size (logical pixels) of element
/// `id`, once after its first layout and again whenever the size changes. The
/// callback runs right after the session placed the window, may set signals
/// and then commits again before the next event, so a binding can follow the
/// size of the node (`virtual_list` sizes its row window to its viewport this
/// way). One watcher per element; it is removed with the current owner.
pub fn Runtime::on_frame(
  self : Runtime,
  id : Int32,
  f : (Int32, Int32) -> Unit,
) -> Unit {
  let w : FrameWatch = { last: None, f, }
  self.reactive.frame_watch[id] = w
  self.on_cleanup(fn() {
    match self.reactive.frame_watch.get(id) {
      Some(cur) if physical_equal(cur, w) =>
        self.reactive.frame_watch.remove(id)
      _ => ()
    }
  })
}

///|
priv struct FrameWatch {
  mut last : (Int32, Int32)?
  f : (Int32, Int32) -> Unit
}

///|
/// Tell the frame watchers the sizes the placer found; true when one ran.
fn Runtime::notify_frame(
  self : Runtime,
  id : Int32,
  w : Int32,
  h : Int32,
) -> Bool {
  match self.reactive.frame_watch.get(id) {
    Some(fw) =>
      if fw.last != Some((w, h)) {
        fw.last = Some((w, h))
        (fw.f)(w, h)
        true
      } else {
        false
      }
    None => false
  }
}

///|
/// Run `f` when Enter is pressed in the single-line `input` `id`
/// (`Event::Submitted(id)`).
pub fn Runtime::on_submit(self : Runtime, id : Int32, f : () -> Unit) -> Unit {
  self.register_handler(id, fn(h, on) {
    h.submit = if on { Some(f) } else { None }
  })
}

///|
/// Run `f(win_id, paths)` when files are dropped on a window
/// (`Event::FilesDropped`), with absolute local paths. One handler per
/// runtime; a later call replaces it, and it is removed with the current
/// owner.
pub fn Runtime::on_file_drop(
  self : Runtime,
  f : (Int32, Array[String]) -> Unit,
) -> Unit {
  self.reactive.drop_handler = Some(f)
  self.on_cleanup(fn() { self.reactive.drop_handler = None })
}

///|
/// Run `f(paths)` when files are dropped on window `win_id` only (see
/// `on_file_drop`, which sees the drops of every window). One handler per
/// window; a later call replaces it, and it is removed with the current
/// owner. What `<Window onFileDrop>` of the TSX DSL compiles to.
pub fn Runtime::on_window_file_drop(
  self : Runtime,
  win_id : Int32,
  f : (Array[String]) -> Unit,
) -> Unit {
  self.reactive.window_drops[win_id] = f
  self.on_cleanup(fn() { self.reactive.window_drops.remove(win_id) })
}

///|
/// Whether `spec` is a tray spec the hosts accept: no NUL or control
/// characters in the texts, valid menu items (positive unique IDs, non-empty
/// labels), and an icon whose RGBA data matches its size.
pub fn tray_spec_valid(spec : TraySpec) -> Bool {
  if has_control_char(spec.title) || has_control_char(spec.tooltip) {
    return false
  }
  match spec.icon {
    Some(i) =>
      if i.width <= 0 ||
        i.height <= 0 ||
        i.width > 512 ||
        i.height > 512 ||
        i.rgba.length() != i.width.to_int() * i.height.to_int() * 4 {
        return false
      }
    None => ()
  }
  let seen : @hashset.HashSet[Int32] = @hashset.HashSet([])
  validate_menu_items(0, spec.menu, seen) is None
}

///|
/// Show (or update) the system tray icon after the next commit
/// (`Patch::SetTray`, protocol v9): the whole spec replaces the previous one.
/// The icon's menu reports `MenuSelected(id)`; a click on the icon itself
/// reports `TrayActivated` (see `on_tray_activate`). Returns `false`, and
/// queues nothing, for an invalid spec (see `tray_spec_valid`). On a host
/// without a tray (a minimal Linux session) it is a quiet no-op.
pub fn Runtime::set_tray(self : Runtime, spec : TraySpec) -> Bool {
  if !tray_spec_valid(spec) {
    self.record_error("set_tray: invalid tray spec")
    return false
  }
  self.queue_command(SetTray(spec))
  true
}

///|
/// Remove the system tray icon after the next commit (`Patch::RemoveTray`).
pub fn Runtime::remove_tray(self : Runtime) -> Unit {
  self.queue_command(RemoveTray)
}

///|
/// Show a native desktop notification after the next commit
/// (`Patch::Notify`). It is best effort: a host that cannot show one (no
/// notification service, an unbundled macOS binary, `LUNA_DISABLE_NOTIFY=1`)
/// accepts the patch and shows nothing. Returns `false`, and queues nothing,
/// for an empty title or a text with control characters.
pub fn Runtime::notify(self : Runtime, title : String, body : String) -> Bool {
  if title == "" ||
    has_notify_control_char(title) ||
    has_notify_control_char(body) {
    self.record_error("notify: invalid notification text")
    return false
  }
  self.queue_command(Notify(title, body))
  true
}

///|
/// Notification text may contain line breaks (a body) but no other control
/// character (and never NUL).
fn has_notify_control_char(text : String) -> Bool {
  for c in text {
    let n = c.to_int()
    if (n < 32 && n != 10 && n != 9) || n == 127 || (n >= 128 && n < 160) {
      return true
    }
  }
  false
}

///|
/// Run `f` when the tray icon is clicked (`Event::TrayActivated`). One
/// handler per runtime; a later call replaces it, and it is removed with the
/// current owner.
pub fn Runtime::on_tray_activate(self : Runtime, f : () -> Unit) -> Unit {
  self.reactive.tray_handler = Some(f)
  self.on_cleanup(fn() { self.reactive.tray_handler = None })
}

///|
fn NodeHandlers::notify_observers(
  self : NodeHandlers,
  pick : (NodeObserver) -> ((Bool) -> Unit)?,
  value : Bool,
) -> Unit {
  // A snapshot: a callback may add or drop observers.
  for o in self.observers.copy() {
    if o.active.val {
      match pick(o) {
        Some(f) => f(value)
        None => ()
      }
    }
  }
}

///|
/// Call the handlers registered for `event`.
fn Runtime::dispatch_handlers(self : Runtime, event : Event) -> Unit {
  match event {
    TrayActivated =>
      match self.reactive.tray_handler {
        Some(f) => f()
        None => ()
      }
    FilesDropped(win_id, paths) => {
      match self.reactive.drop_handler {
        Some(f) => f(win_id, paths)
        None => ()
      }
      match self.reactive.window_drops.get(win_id) {
        Some(f) => f(paths)
        None => ()
      }
    }
    Clicked(id) =>
      match self.reactive.handlers.get(id) {
        Some({ click: Some(f), .. }) => f()
        _ => ()
      }
    DoubleClicked(id) =>
      match self.reactive.handlers.get(id) {
        Some({ double_click: Some(f), .. }) => f()
        _ => ()
      }
    PointerEntered(id) =>
      match self.reactive.handlers.get(id) {
        Some(h) => {
          match h.hover {
            Some(f) => f(true)
            None => ()
          }
          h.notify_observers(fn(o) { o.hover }, true)
        }
        None => ()
      }
    PointerExited(id) =>
      match self.reactive.handlers.get(id) {
        Some(h) => {
          match h.hover {
            Some(f) => f(false)
            None => ()
          }
          h.notify_observers(fn(o) { o.hover }, false)
        }
        None => ()
      }
    PointerDown(id) =>
      match self.reactive.handlers.get(id) {
        Some(h) => {
          match h.press {
            Some(f) => f(true)
            None => ()
          }
          h.notify_observers(fn(o) { o.press }, true)
        }
        None => ()
      }
    PointerUp(id) =>
      match self.reactive.handlers.get(id) {
        Some(h) => {
          match h.press {
            Some(f) => f(false)
            None => ()
          }
          h.notify_observers(fn(o) { o.press }, false)
        }
        None => ()
      }
    KeyDown(id, key, mods) =>
      match self.reactive.handlers.get(id) {
        Some({ key_down: Some(f), .. }) => f(key, mods)
        _ => ()
      }
    Focused(id) =>
      match self.reactive.handlers.get(id) {
        Some(h) => h.notify_observers(fn(o) { o.focus }, true)
        None => ()
      }
    Blurred(id) =>
      match self.reactive.handlers.get(id) {
        Some(h) => h.notify_observers(fn(o) { o.focus }, false)
        None => ()
      }
    TimerFired(tag) =>
      match self.reactive.timers.get(tag) {
        Some(f) => {
          self.reactive.timers.remove(tag)
          f()
        }
        None => ()
      }
    WindowGeometry(win, x, y, w, h) =>
      match self.reactive.geometry.get(win) {
        Some(f) => f({ x, y, width: w, height: h, })
        None => ()
      }
    Submitted(id) =>
      match self.reactive.handlers.get(id) {
        Some({ submit: Some(f), .. }) => f()
        _ => ()
      }
    PointerDragged(id, dx, dy) =>
      match self.reactive.handlers.get(id) {
        Some({ drag: Some(f), .. }) => f(dx, dy)
        _ => ()
      }
    Scrolled(id, x, y) =>
      match self.reactive.handlers.get(id) {
        Some({ scroll: Some(f), .. }) => f(x, y)
        _ => ()
      }
    _ => ()
  }
}

///|
/// Record what the pointer does to a node, so its hover and pressed looks
/// follow. Returns nothing: a change just marks the node dirty and the next
/// commit sends one `SetVisualStyle`.
fn Runtime::track_pointer(
  self : Runtime,
  id : Int32,
  set : Int32,
  clear : Int32,
) -> Unit {
  let ov = match self.reactive.ui.get(id) {
    Some(o) => o
    None => if set == 0 { return } else { self.override_of(id) }
  }
  let next = (ov.pointer | set) & (clear ^ -1)
  if next == ov.pointer {
    return
  }
  ov.pointer = next
  if next == 0 {
    self.reactive.pointer_ids.remove(id)
  } else {
    self.reactive.pointer_ids.insert(id)
  }
  self.touch_ui(id)
}

///|
let external_blocked_extensions : Array[String] = [
  "exe", "bat", "cmd", "com", "scr", "msi", "ps1", "vbs", "vbe", "wsf", "jar", "lnk",
  "pif", "app", "command", "sh", "desktop", "reg", "hta", "cpl", "dll",
]

///|
fn has_control_char(text : String) -> Bool {
  for c in text {
    let n = c.to_int()
    if n < 32 || n == 127 || (n >= 128 && n < 160) {
      return true
    }
  }
  false
}

///|
fn lower_ascii(c : Char) -> Char {
  if c >= 'A' && c <= 'Z' {
    (c.to_int() + 32).unsafe_to_char()
  } else {
    c
  }
}

///|
/// The URL scheme of `chars` (lower-case), if they start with one: a letter,
/// then letters, digits, `+`, `-`, `.`, then `:`. A single letter followed by
/// `:` and a path separator (or nothing) is a Windows drive, not a scheme.
fn url_scheme(chars : Array[Char]) -> String? {
  let out = StringBuilder()
  let mut i = 0
  while i < chars.length() {
    let c = chars[i]
    if c == ':' && i > 0 {
      if i == 1 &&
        (i + 1 >= chars.length() || chars[i + 1] == '\\' || chars[i + 1] == '/') {
        return None
      }
      return Some(out.to_string())
    }
    let alpha = (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z')
    let ok = alpha ||
      (i > 0 && ((c >= '0' && c <= '9') || c == '+' || c == '-' || c == '.'))
    if !ok {
      return None
    }
    out.write_char(lower_ascii(c))
    i = i + 1
  }
  None
}

///|
/// Whether the last path component of `chars` (a path, or the path part of a
/// `file://` URL) has an extension of a program or script. Trailing dots and
/// spaces are ignored (Windows strips them), as are a query and a fragment.
fn external_blocked_extension(chars : Array[Char]) -> Bool {
  let mut end = chars.length()
  for i = 0; i < chars.length(); i = i + 1 {
    if chars[i] == '?' || chars[i] == '#' {
      end = i
      break
    }
  }
  while end > 0 && (chars[end - 1] == '.' || chars[end - 1] == ' ') {
    end = end - 1
  }
  let mut dot = -1
  let mut sep = -1
  for i = 0; i < end; i = i + 1 {
    if chars[i] == '.' {
      dot = i
    } else if chars[i] == '/' || chars[i] == '\\' {
      sep = i
    }
  }
  if dot < 0 || dot < sep {
    return false
  }
  let ext = StringBuilder()
  for i = dot + 1; i < end; i = i + 1 {
    ext.write_char(lower_ascii(chars[i]))
  }
  external_blocked_extensions.contains(ext.to_string())
}

///|
fn starts_with_chars(chars : Array[Char], prefix : String) -> Bool {
  let p = prefix.to_array()
  if chars.length() < p.length() {
    return false
  }
  for i = 0; i < p.length(); i = i + 1 {
    if lower_ascii(chars[i]) != p[i] {
      return false
    }
  }
  true
}

///|
/// Whether `target` is something `Runtime::open_external` may hand to the
/// system: an `http://`, `https://`, `mailto:` or `file://` URL, or a local
/// path. Rejected: empty text, control characters (including NUL and line
/// breaks), surrounding spaces, a leading `-` (a path that looks like a
/// command-line option), any other scheme (`javascript:`, `data:`, `ms-*:`,
/// `shell:` ...), a web URL without a host (`http:///x`), and paths to
/// programs and scripts (`.exe`, `.bat`, `.sh`, `.app`, `.desktop` ...),
/// because the system would run them rather than show them.
pub fn is_safe_external_target(target : String) -> Bool {
  if target == "" || target.length() > 8192 || has_control_char(target) {
    return false
  }
  let chars = target.to_array()
  if chars[0] == ' ' || chars[chars.length() - 1] == ' ' {
    return false
  }
  match url_scheme(chars) {
    Some(scheme) =>
      if scheme == "http" || scheme == "https" {
        let host_at = scheme.length() + 3
        starts_with_chars(chars, scheme + "://") &&
        chars.length() > host_at &&
        chars[host_at] != '/' &&
        chars[host_at] != '?' &&
        chars[host_at] != '#'
      } else if scheme == "mailto" {
        chars.length() > 7
      } else if scheme == "file" {
        starts_with_chars(chars, "file://") &&
        chars.length() > 7 &&
        !external_blocked_extension(chars)
      } else {
        false
      }
    None => chars[0] != '-' && !external_blocked_extension(chars)
  }
}

///|
/// Ask the system to open `target` with its default handler (a browser for a
/// URL, the associated application for a file) after the next commit
/// (`Patch::OpenExternal`). Returns `false`, and queues nothing, when the
/// target is not safe (see `is_safe_external_target`).
pub fn Runtime::open_external(self : Runtime, target : String) -> Bool {
  if !is_safe_external_target(target) {
    self.record_error("open_external: refused unsafe target")
    return false
  }
  self.queue_command(OpenExternal(target))
  true
}
