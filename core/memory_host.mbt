///|
struct MemoryNode {
  id : Int32
  /// Creation sequence number: the same number before and after a batch
  /// proves the native node was kept (moved), not destroyed and recreated.
  serial : Int32
  parent : Int32
  kind : String
  mut text : String
  children : Array[Int32]
  mut checked : Bool
  mut enabled : Bool
  mut cursor : String
  mut visual : VisualStyle
  mut visual_box : VisualBox
  mut sel_start : Int32
  mut sel_end : Int32
  mut scroll_x : Int32
  mut scroll_y : Int32
  mut image : ImageSource
  mut fit : ImageFit
  mut options : Array[String]
  mut selected : Int32
  mut progress : Double
  mut indeterminate : Bool
  mut slider_value : Double
  mut slider_min : Double
  mut slider_max : Double
  mut slider_step : Double
  mut menu : Array[MenuItem]
  mut interactive : Int32
  mut placeholder : String
  mut password : Bool
  mut focusable : Bool
}

///|
struct MemoryWindow {
  mut title : String
  mut width : Int32
  mut height : Int32
  mut scale : Int32
  mut root : Int32
  mut icon : Icon?
  mut menus : Array[Menu]
  mut x : Int32
  mut y : Int32
  mut min_width : Int32
  mut min_height : Int32
  mut max_width : Int32
  mut max_height : Int32
  mut on_top : Bool
  /// `FocusWindow` requests accepted for this window.
  mut raised : Int32
}

///|
fn MemoryWindow::fresh(
  title : String,
  width : Int32,
  height : Int32,
) -> MemoryWindow {
  {
    title,
    width,
    height,
    scale: 100,
    root: 0,
    icon: None,
    menus: [],
    x: 0,
    y: 0,
    min_width: 0,
    min_height: 0,
    max_width: 0,
    max_height: 0,
    on_top: false,
    raised: 0,
  }
}

///|
enum Step {
  Deliver(Event)
  Resize(Int32, Int32, Int32)
  Rescale(Int32, Int32)
  Toggle(Int32)
  Key(String, Int32)
  UserSelect(Int32, Int32, Int32)
  UserFocus(Int32)
  UserScroll(Int32, Int32, Int32)
  Compose(Int32, String)
  Type(Int32, String)
  ChangeTheme(Theme)
  PickOption(Int32, Int32)
  Slide(Int32, Double)
  /// A pointer event of node `id`; code 1 click, 2 double click, 3 enter,
  /// 4 exit, 5 down, 6 up. Delivered only if the node asked for it.
  Pointer(Int32, Int32)
  /// `PointerDragged(id, dx, dy)`, delivered only to a node with `interact_drag`.
  Drag(Int32, Int32, Int32)
  Submit(Int32)
  /// A click on the tray icon; dropped if no tray is shown when it is due.
  TrayClick
  /// The user chooses item `id` of the tray's menu; dropped if the tray has
  /// no such enabled item when it is due.
  TrayChoose(Int32)
  /// Move window `win` to `(x, y)` as the user would, reporting `WindowMoved`.
  MoveWindow(Int32, Int32, Int32)
  /// Let `ms` milliseconds of virtual time pass: due timers fire in order.
  Advance(Int32)
}

///|
/// A headless in-memory host. It is the reference implementation of the
/// protocol contract: it enforces the same rules as the native hosts
/// (positive unique IDs, known kinds, parent-first creation, container-only
/// parents, no NUL text, recursive removal, multi-window, menus, icons,
/// cursors, clipboard, dialogs, theme) and records everything it is given, so
/// the same application can be tested on any machine and target, including
/// JavaScript.
///
/// Events are scripted with `push_event`, `push_resize`, etc.; when the script
/// runs out, `next_event` reports `Closed`.
pub struct MemoryHost {
  nodes : @hashmap.HashMap[Int32, MemoryNode]
  windows : @hashmap.HashMap[Int32, MemoryWindow]
  script : Array[Step]
  dialog_replies : Array[(Bool, String)]
  /// Every batch passed to `apply`, including a rejected one.
  batches : Array[Array[Patch]]
  /// Every frame list passed to `place`.
  placements : Array[Array[Frame]]
  mut closed : Bool
  mut reject_batch : Int32
  mut reject_placement : Int32
  mut version : Int32
  mut focused : Int32
  mut current_theme : Theme
  mut clipboard : String
  /// How many times `measure` was called (to test measurement caching).
  mut measure_calls : Int32
  /// Of which with a non-default font.
  mut styled_measure_calls : Int32
  /// `SetVisualStyle` patches accepted.
  mut visual_patches : Int32
  /// Nodes created so far (the next `serial`).
  mut created : Int32
  /// Events queued by the current batch that keep their order.
  mut queued : Int32
  /// Every target `OpenExternal` accepted, in order.
  external_opens : Array[String]
  /// The tray icon shown by `SetTray` (`None` = none).
  mut tray : TraySpec?
  /// Every `SetTray` accepted, in order (an update counts).
  mut tray_sets : Int32
  /// Every `RemoveTray` accepted that actually removed a tray.
  mut tray_removes : Int32
  /// Every notification `Notify` accepted, `(title, body)`, in order.
  notifications : Array[(String, String)]
  /// Armed `SetTimer` timers as `(due_ms, tag)`.
  timers : Array[(Int32, Int32)]
  /// The virtual clock (`Advance`), in milliseconds.
  mut now : Int32
  /// Every timer the host accepted, `(tag, delay)`, in order.
  timer_log : Array[(Int32, Int32)]
  mut active_window : Int32
  mut screen_width : Int32
  mut screen_height : Int32
}

///|
pub fn MemoryHost::new(
  width~ : Int32 = 360,
  height~ : Int32 = 240,
) -> MemoryHost {
  let windows : @hashmap.HashMap[Int32, MemoryWindow] = @hashmap.HashMap([])
  windows[0] = MemoryWindow::fresh("Luna Native", width, height)
  {
    nodes: @hashmap.HashMap([]),
    windows,
    script: [],
    dialog_replies: [],
    batches: [],
    placements: [],
    closed: false,
    reject_batch: 0,
    reject_placement: 0,
    version: protocol_version,
    focused: 0,
    current_theme: Light,
    clipboard: "",
    measure_calls: 0,
    styled_measure_calls: 0,
    visual_patches: 0,
    created: 0,
    queued: 0,
    external_opens: [],
    tray: None,
    tray_sets: 0,
    tray_removes: 0,
    notifications: [],
    timers: [],
    now: 0,
    timer_log: [],
    active_window: 0,
    screen_width: 1920,
    screen_height: 1080,
  }
}

///|
/// Queue an event for `next_event`.
pub fn MemoryHost::push_event(self : MemoryHost, event : Event) -> Unit {
  self.script.push(Deliver(event))
}

///|
/// Queue a `Resized` event for the primary window (`0`); the viewport changes
/// when it is delivered.
pub fn MemoryHost::push_resize(
  self : MemoryHost,
  width : Int32,
  height : Int32,
) -> Unit {
  self.script.push(Resize(0, width, height))
}

///|
/// Queue a `WindowResized(win_id)` (or `Resized` when `win_id == 0`).
pub fn MemoryHost::push_window_resize(
  self : MemoryHost,
  win_id : Int32,
  width : Int32,
  height : Int32,
) -> Unit {
  self.script.push(Resize(win_id, width, height))
}

///|
/// Queue a display-scale change (in percent) for the primary window.
pub fn MemoryHost::push_scale(self : MemoryHost, percent : Int32) -> Unit {
  self.script.push(Rescale(0, percent))
}

///|
/// Queue a display-scale change (in percent) for `win_id`.
pub fn MemoryHost::push_window_scale(
  self : MemoryHost,
  win_id : Int32,
  percent : Int32,
) -> Unit {
  self.script.push(Rescale(win_id, percent))
}

///|
/// Set the initial system theme before `run` starts.
pub fn MemoryHost::set_theme(self : MemoryHost, theme : Theme) -> Unit {
  self.current_theme = theme
}

///|
/// Queue a live system theme change; `theme()` updates when delivered.
pub fn MemoryHost::push_theme(self : MemoryHost, theme : Theme) -> Unit {
  self.script.push(ChangeTheme(theme))
}

///|
/// Pre-populate the clipboard text before `run` starts.
pub fn MemoryHost::set_clipboard_text(self : MemoryHost, text : String) -> Unit {
  self.clipboard = text
}

///|
/// Queue the next dialog response `(ok, value)` returned when the app issues
/// `OpenFileDialog`, `SaveFileDialog`, or `MessageDialog`.
pub fn MemoryHost::push_dialog_reply(
  self : MemoryHost,
  ok : Bool,
  value : String,
) -> Unit {
  self.dialog_replies.push((ok, value))
}

///|
/// Simulate the user clicking a checkbox or toggle: its state flips without a
/// patch and `Toggled` is delivered.
pub fn MemoryHost::toggle(self : MemoryHost, id : Int32) -> Unit {
  self.script.push(Toggle(id))
}

///|
/// Simulate a key press the host would report (see `Event::KeyPressed`).
pub fn MemoryHost::press_key(
  self : MemoryHost,
  key : String,
  mods : Int32,
) -> Unit {
  self.script.push(Key(key, mods))
}

///|
/// Simulate the user moving the caret or selection of an input.
pub fn MemoryHost::user_select(
  self : MemoryHost,
  id : Int32,
  start : Int32,
  end : Int32,
) -> Unit {
  self.script.push(UserSelect(id, start, end))
}

///|
/// Simulate the user moving window `win` to `(x, y)` (`WindowMoved`).
pub fn MemoryHost::user_move_window(
  self : MemoryHost,
  win : Int32,
  x : Int32,
  y : Int32,
) -> Unit {
  self.script.push(MoveWindow(win, x, y))
}

///|
/// Let `ms` milliseconds of virtual time pass at this point of the script:
/// every `SetTimer` timer that comes due fires (`TimerFired`) in order.
pub fn MemoryHost::advance_time(self : MemoryHost, ms : Int32) -> Unit {
  self.script.push(Advance(ms))
}

///|
/// The timers armed and not yet fired, as `(due_ms, tag)`.
pub fn MemoryHost::pending_timers(self : MemoryHost) -> Array[(Int32, Int32)] {
  self.timers.copy()
}

///|
/// Every accepted `SetTimer` as `(tag, delay_ms)`, in order.
pub fn MemoryHost::timer_requests(self : MemoryHost) -> Array[(Int32, Int32)] {
  self.timer_log.copy()
}

///|
/// Set the screen work area `center_window` and `screen_size` report.
pub fn MemoryHost::set_screen_size(
  self : MemoryHost,
  width : Int32,
  height : Int32,
) -> Unit {
  self.screen_width = width
  self.screen_height = height
}

///|
/// `(min_width, min_height, max_width, max_height)` of window `win` (`0` =
/// no limit), as set by `SetWindowConstraints`.
pub fn MemoryHost::window_constraints_of(
  self : MemoryHost,
  win : Int32,
) -> (Int32, Int32, Int32, Int32)? {
  self.windows
  .get(win)
  .map(fn(w) { (w.min_width, w.min_height, w.max_width, w.max_height) })
}

///|
/// Whether window `win` is always on top.
pub fn MemoryHost::always_on_top_of(self : MemoryHost, win : Int32) -> Bool? {
  self.windows.get(win).map(fn(w) { w.on_top })
}

///|
/// How many `FocusWindow` requests window `win` received.
pub fn MemoryHost::raise_count_of(self : MemoryHost, win : Int32) -> Int32 {
  match self.windows.get(win) {
    Some(w) => w.raised
    None => 0
  }
}

///|
/// The window that was last activated by `FocusWindow` (0 = the primary).
pub fn MemoryHost::active_window_id(self : MemoryHost) -> Int32 {
  self.active_window
}

///|
/// Whether node `id` was made focusable with `SetFocusable`.
pub fn MemoryHost::focusable_of(self : MemoryHost, id : Int32) -> Bool? {
  self.nodes.get(id).map(fn(n) { n.focusable })
}

///|
/// Simulate the user clicking into a control.
pub fn MemoryHost::user_focus(self : MemoryHost, id : Int32) -> Unit {
  self.script.push(UserFocus(id))
}

///|
/// Simulate the user scrolling a `scroll` container.
pub fn MemoryHost::user_scroll(
  self : MemoryHost,
  id : Int32,
  x : Int32,
  y : Int32,
) -> Unit {
  self.script.push(UserScroll(id, x, y))
}

///|
/// Simulate an input method composing `preedit` in an input.
pub fn MemoryHost::compose(
  self : MemoryHost,
  id : Int32,
  preedit : String,
) -> Unit {
  self.script.push(Compose(id, preedit))
}

///|
/// Simulate the user choosing option `index` of a `select`: its choice
/// changes without a patch and `OptionSelected` is delivered.
pub fn MemoryHost::pick_option(
  self : MemoryHost,
  id : Int32,
  index : Int32,
) -> Unit {
  self.script.push(PickOption(id, index))
}

///|
/// Simulate the user dragging a `slider` to `value` (snapped to its step like
/// a native slider): `ValueChanged` is delivered with the snapped value.
pub fn MemoryHost::slide_to(
  self : MemoryHost,
  id : Int32,
  value : Double,
) -> Unit {
  self.script.push(Slide(id, value))
}

///|
/// Simulate a full click on node `id`: `PointerDown`, `PointerUp` and
/// `Clicked`, each delivered only if the node asked for it with
/// `SetInteractive`.
pub fn MemoryHost::click(self : MemoryHost, id : Int32) -> Unit {
  self.script.push(Pointer(id, 5))
  self.script.push(Pointer(id, 6))
  self.script.push(Pointer(id, 1))
}

///|
/// Simulate a double click: the events of a click, then `DoubleClicked`.
pub fn MemoryHost::double_click(self : MemoryHost, id : Int32) -> Unit {
  self.click(id)
  self.script.push(Pointer(id, 2))
}

///|
/// Simulate the pointer entering node `id` (`PointerEntered`).
pub fn MemoryHost::hover(self : MemoryHost, id : Int32) -> Unit {
  self.script.push(Pointer(id, 3))
}

///|
/// Simulate the pointer leaving node `id` (`PointerExited`).
pub fn MemoryHost::unhover(self : MemoryHost, id : Int32) -> Unit {
  self.script.push(Pointer(id, 4))
}

///|
/// Simulate the primary button going down on node `id` (`PointerDown`).
pub fn MemoryHost::press_down(self : MemoryHost, id : Int32) -> Unit {
  self.script.push(Pointer(id, 5))
}

///|
/// Simulate the primary button coming up on node `id` (`PointerUp`).
pub fn MemoryHost::press_up(self : MemoryHost, id : Int32) -> Unit {
  self.script.push(Pointer(id, 6))
}

///|
/// Simulate the primary button held down on node `id` and moved by `dx`, `dy`
/// logical pixels since the press (`PointerDragged`), delivered only if the
/// node asked for `interact_drag`. Combine with `press_down` / `press_up` for
/// a whole drag gesture.
pub fn MemoryHost::drag(
  self : MemoryHost,
  id : Int32,
  dx : Int32,
  dy : Int32,
) -> Unit {
  self.script.push(Drag(id, dx, dy))
}

///|
/// Simulate Enter in the single-line input `id` (`Submitted`).
pub fn MemoryHost::submit(self : MemoryHost, id : Int32) -> Unit {
  self.script.push(Submit(id))
}

///|
/// Simulate files dropped on window `win_id` (`FilesDropped`).
pub fn MemoryHost::drop_files(
  self : MemoryHost,
  win_id : Int32,
  paths : Array[String],
) -> Unit {
  self.script.push(Deliver(FilesDropped(win_id, paths)))
}

///|
/// Simulate a click on the tray icon (`TrayActivated`). Like a real tray, it
/// is dropped if no tray is shown when it is due.
pub fn MemoryHost::click_tray(self : MemoryHost) -> Unit {
  self.script.push(TrayClick)
}

///|
/// Simulate the user choosing item `item_id` of the tray's menu
/// (`MenuSelected(item_id)`). Dropped if the tray has no such enabled item
/// when it is due.
pub fn MemoryHost::choose_tray_item(self : MemoryHost, item_id : Int32) -> Unit {
  self.script.push(TrayChoose(item_id))
}

///|
/// The tray the app set (`None` if none is shown).
pub fn MemoryHost::tray(self : MemoryHost) -> TraySpec? {
  self.tray
}

///|
/// The notifications shown so far as `(title, body)`.
pub fn MemoryHost::notifications(self : MemoryHost) -> Array[(String, String)] {
  self.notifications.copy()
}

///|
/// How many `SetTray` patches the host accepted.
pub fn MemoryHost::tray_set_count(self : MemoryHost) -> Int32 {
  self.tray_sets
}

///|
/// How many times a shown tray was removed.
pub fn MemoryHost::tray_remove_count(self : MemoryHost) -> Int32 {
  self.tray_removes
}

///|
/// The `interact_*` bits node `id` asked for with `SetInteractive`.
pub fn MemoryHost::interactive_of(self : MemoryHost, id : Int32) -> Int32? {
  match self.nodes.get(id) {
    Some(n) => Some(n.interactive)
    None => None
  }
}

///|
/// The placeholder of input `id`.
pub fn MemoryHost::placeholder_of(self : MemoryHost, id : Int32) -> String? {
  match self.nodes.get(id) {
    Some(n) => Some(n.placeholder)
    None => None
  }
}

///|
/// Whether input `id` is in password mode.
pub fn MemoryHost::password_of(self : MemoryHost, id : Int32) -> Bool? {
  match self.nodes.get(id) {
    Some(n) => Some(n.password)
    None => None
  }
}

///|
/// Simulate the user choosing context-menu item `item_id` of the node `id`
/// (delivers `MenuSelected(item_id)` if the node's menu has such an enabled
/// item; otherwise nothing is delivered, like a menu that was never shown).
pub fn MemoryHost::choose_context_item(
  self : MemoryHost,
  id : Int32,
  item_id : Int32,
) -> Unit {
  match self.nodes.get(id) {
    Some(n) =>
      if n.menu.any(fn(m) { m.id == item_id && item_id > 0 && m.enabled }) {
        self.script.push(Deliver(MenuSelected(item_id)))
      }
    None => ()
  }
}

///|
/// The creation sequence number of a mounted node: unchanged across `Move`.
pub fn MemoryHost::serial_of(self : MemoryHost, id : Int32) -> Int32? {
  self.nodes.get(id).map(fn(n) { n.serial })
}

///|
/// The IDs of a mounted container's children, in order.
pub fn MemoryHost::children_of(self : MemoryHost, id : Int32) -> Array[Int32]? {
  self.nodes.get(id).map(fn(n) { n.children.copy() })
}

///|
pub fn MemoryHost::image_of(self : MemoryHost, id : Int32) -> ImageSource? {
  self.nodes.get(id).map(fn(n) { n.image })
}

///|
pub fn MemoryHost::fit_of(self : MemoryHost, id : Int32) -> ImageFit? {
  self.nodes.get(id).map(fn(n) { n.fit })
}

///|
pub fn MemoryHost::options_of(self : MemoryHost, id : Int32) -> Array[String]? {
  self.nodes.get(id).map(fn(n) { n.options.copy() })
}

///|
/// The chosen option of a `select` (`-1` = none).
pub fn MemoryHost::selected_of(self : MemoryHost, id : Int32) -> Int32? {
  self.nodes.get(id).map(fn(n) { n.selected })
}

///|
/// `(fraction, indeterminate)` of a `progress`.
pub fn MemoryHost::progress_of(
  self : MemoryHost,
  id : Int32,
) -> (Double, Bool)? {
  self.nodes.get(id).map(fn(n) { (n.progress, n.indeterminate) })
}

///|
/// `(value, min, max, step)` of a `slider`.
pub fn MemoryHost::slider_of(
  self : MemoryHost,
  id : Int32,
) -> (Double, Double, Double, Double)? {
  self.nodes
  .get(id)
  .map(fn(n) { (n.slider_value, n.slider_min, n.slider_max, n.slider_step) })
}

///|
pub fn MemoryHost::context_menu_of(
  self : MemoryHost,
  id : Int32,
) -> Array[MenuItem]? {
  self.nodes.get(id).map(fn(n) { n.menu.copy() })
}

///|
pub fn MemoryHost::checked_of(self : MemoryHost, id : Int32) -> Bool? {
  self.nodes.get(id).map(fn(n) { n.checked })
}

///|
pub fn MemoryHost::enabled_of(self : MemoryHost, id : Int32) -> Bool? {
  self.nodes.get(id).map(fn(n) { n.enabled })
}

///|
fn insets_valid(b : BoxInsets) -> Bool {
  b.top >= 0.0 &&
  b.right >= 0.0 &&
  b.bottom >= 0.0 &&
  b.left >= 0.0 &&
  b.top == b.top &&
  b.right == b.right &&
  b.bottom == b.bottom &&
  b.left == b.left
}

///|
fn box_is_valid(vb : VisualBox) -> Bool {
  insets_valid(vb.border) && insets_valid(vb.padding)
}

///|
/// The visual style last applied to element `id` (`VisualStyle::new()` until
/// a `SetVisualStyle` arrives).
pub fn MemoryHost::visual_of(self : MemoryHost, id : Int32) -> VisualStyle? {
  self.nodes.get(id).map(fn(n) { n.visual })
}

///|
/// The widest border side (logical px) last applied to element `id`.
pub fn MemoryHost::border_width_of(self : MemoryHost, id : Int32) -> Double? {
  self.nodes.get(id).map(fn(n) { n.visual_box.border.max_side() })
}

///|
/// The box metrics (per-side border, leaf padding, clip) last applied to
/// element `id` (`VisualBox::none()` until a `SetVisualStyle` arrives).
pub fn MemoryHost::box_of(self : MemoryHost, id : Int32) -> VisualBox? {
  self.nodes.get(id).map(fn(n) { n.visual_box })
}

///|
pub fn MemoryHost::cursor_of(self : MemoryHost, id : Int32) -> String? {
  self.nodes.get(id).map(fn(n) { n.cursor })
}

///|
/// The element that holds keyboard focus (0 = none).
pub fn MemoryHost::focused_id(self : MemoryHost) -> Int32 {
  self.focused
}

///|
pub fn MemoryHost::selection_of(
  self : MemoryHost,
  id : Int32,
) -> (Int32, Int32)? {
  self.nodes.get(id).map(fn(n) { (n.sel_start, n.sel_end) })
}

///|
pub fn MemoryHost::scroll_of(self : MemoryHost, id : Int32) -> (Int32, Int32)? {
  self.nodes.get(id).map(fn(n) { (n.scroll_x, n.scroll_y) })
}

///|
pub fn MemoryHost::window_count(self : MemoryHost) -> Int32 {
  self.windows.length()
}

///|
pub fn MemoryHost::title_of(self : MemoryHost, win_id : Int32) -> String? {
  self.windows.get(win_id).map(fn(w) { w.title })
}

///|
pub fn MemoryHost::icon_of(self : MemoryHost, win_id : Int32) -> Icon? {
  match self.windows.get(win_id) {
    Some(w) => w.icon
    None => None
  }
}

///|
pub fn MemoryHost::menus_of(self : MemoryHost, win_id : Int32) -> Array[Menu]? {
  self.windows.get(win_id).map(fn(w) { w.menus })
}

///|
pub fn MemoryHost::clipboard_text(self : MemoryHost) -> String {
  self.clipboard
}

///|
/// Make the n-th (1-based) `apply` call fail; 0 disables.
pub fn MemoryHost::reject_batch_at(self : MemoryHost, n : Int32) -> Unit {
  self.reject_batch = n
}

///|
/// Make the n-th (1-based) `place` call fail; 0 disables.
pub fn MemoryHost::reject_placement_at(self : MemoryHost, n : Int32) -> Unit {
  self.reject_placement = n
}

///|
/// Pretend to implement another protocol version.
pub fn MemoryHost::set_protocol_version(
  self : MemoryHost,
  version : Int32,
) -> Unit {
  self.version = version
}

///|
pub fn MemoryHost::is_closed(self : MemoryHost) -> Bool {
  self.closed
}

///|
pub fn MemoryHost::node_count(self : MemoryHost) -> Int32 {
  self.nodes.length()
}

///|
/// The text currently shown by a node, if it is mounted.
pub fn MemoryHost::text_of(self : MemoryHost, id : Int32) -> String? {
  self.nodes.get(id).map(fn(n) { n.text })
}

///|
/// The most recent frame passed to `place` for one node (placements are
/// incremental, so earlier calls are searched too).
pub fn MemoryHost::frame_of(self : MemoryHost, id : Int32) -> Frame? {
  for i = self.placements.length() - 1; i >= 0; i = i - 1 {
    let batch = self.placements[i]
    match batch.search_by(fn(f) { f.id == id }) {
      Some(at) => return Some(batch[at])
      None => ()
    }
  }
  None
}

///|
/// Simulate the user editing an input once the script reaches this step: the
/// node's text changes without a patch (as a native control's does) and
/// `TextChanged` is delivered.
pub fn MemoryHost::type_text(
  self : MemoryHost,
  id : Int32,
  text : String,
) -> Unit {
  self.script.push(Type(id, text))
}

///|
/// The mounted primary window tree as indented text, one `kind#id "text"` line
/// per node.
pub fn MemoryHost::dump(self : MemoryHost) -> String {
  self.dump_window(0)
}

///|
/// The mounted tree of window `win_id` as indented text.
pub fn MemoryHost::dump_window(self : MemoryHost, win_id : Int32) -> String {
  let out = StringBuilder()
  match self.windows.get(win_id) {
    Some(w) if w.root != 0 => self.dump_node(w.root, 0, out)
    _ => ()
  }
  out.to_string()
}

///|
fn MemoryHost::dump_node(
  self : MemoryHost,
  id : Int32,
  depth : Int32,
  out : StringBuilder,
) -> Unit {
  match self.nodes.get(id) {
    None => ()
    Some(n) => {
      out.write_string(String::make(depth * 2, ' '))
      out.write_string("\{n.kind}#\{n.id}")
      if n.text != "" {
        out.write_string(" \"\{n.text}\"")
      }
      if n.checked {
        out.write_string(" [x]")
      }
      if !n.enabled {
        out.write_string(" (disabled)")
      }
      out.write_char('\n')
      for c in n.children {
        self.dump_node(c, depth + 1, out)
      }
    }
  }
}

///|
fn MemoryHost::remove_subtree(self : MemoryHost, id : Int32) -> Unit {
  match self.nodes.get(id) {
    None => ()
    Some(n) => {
      for c in n.children {
        self.remove_subtree(c)
      }
      if self.focused == id {
        self.focused = 0
      }
      self.nodes.remove(id)
    }
  }
}

///|
fn MemoryHost::next_dialog_reply(self : MemoryHost) -> (Bool, String) {
  if self.dialog_replies.length() > 0 {
    self.dialog_replies.remove(0)
  } else {
    (false, "")
  }
}

///|
fn MemoryHost::apply_one(self : MemoryHost, patch : Patch) -> Bool {
  match patch {
    Create(id, parent, index, kind, text) => {
      if id <= 0 ||
        index < 0 ||
        self.nodes.contains(id) ||
        !is_known_kind(kind) ||
        text.contains("\u{0}") {
        return false
      }
      if parent <= 0 {
        let win_id = -parent
        match self.windows.get(win_id) {
          Some(w) => {
            if w.root != 0 {
              return false
            }
            w.root = id
          }
          None => return false
        }
      } else {
        match self.nodes.get(parent) {
          Some(p) if is_container(p.kind) && index <= p.children.length() =>
            p.children.insert(index, id)
          _ => return false
        }
      }
      self.created = self.created + 1
      self.nodes[id] = {
        id,
        serial: self.created,
        parent,
        kind,
        text,
        children: [],
        checked: false,
        enabled: true,
        cursor: "",
        visual: default_visual,
        visual_box: default_box,
        sel_start: 0,
        sel_end: 0,
        scroll_x: 0,
        scroll_y: 0,
        image: Empty,
        fit: Contain,
        options: [],
        selected: -1,
        progress: 0.0,
        indeterminate: false,
        slider_value: 0.0,
        slider_min: 0.0,
        slider_max: 1.0,
        slider_step: 0.0,
        menu: [],
        interactive: 0,
        placeholder: "",
        password: false,
        focusable: false,
      }
      true
    }
    SetText(id, text) =>
      match self.nodes.get(id) {
        Some(n) if !is_container(n.kind) && !text.contains("\u{0}") => {
          n.text = text
          true
        }
        _ => false
      }
    SetChecked(id, checked) =>
      match self.nodes.get(id) {
        Some(n) if n.kind == kind_checkbox || n.kind == kind_toggle => {
          n.checked = checked
          true
        }
        _ => false
      }
    SetEnabled(id, enabled) =>
      match self.nodes.get(id) {
        Some(n) if !is_container(n.kind) => {
          n.enabled = enabled
          if !enabled && self.focused == id {
            self.focused = 0
          }
          true
        }
        _ => false
      }
    Focus(id) =>
      match self.nodes.get(id) {
        Some(n) if is_focusable(n.kind) ||
          (n.focusable && is_interactive_kind(n.kind)) => {
          if n.enabled && self.focused != id {
            let old = self.focused
            self.focused = id
            // Like a native host, report the change before later user input.
            self.script.insert(0, Deliver(FocusChanged(id, true)))
            if old != 0 {
              self.script.insert(0, Deliver(FocusChanged(old, false)))
            }
          }
          true
        }
        _ => false
      }
    SetSelection(id, start, end) =>
      match self.nodes.get(id) {
        Some(n) if n.kind == kind_input || n.kind == kind_textarea => {
          let len = n.text.length()
          let clamp_to = fn(v : Int32) {
            if v < 0 {
              0
            } else if v > len {
              len
            } else {
              v
            }
          }
          n.sel_start = clamp_to(start)
          n.sel_end = clamp_to(end)
          self.script.insert(
            0,
            Deliver(SelectionChanged(id, n.sel_start, n.sel_end)),
          )
          true
        }
        _ => false
      }
    ScrollTo(id, x, y) =>
      match self.nodes.get(id) {
        Some(n) if n.kind == kind_scroll => {
          n.scroll_x = if x < 0 { 0 } else { x }
          n.scroll_y = if y < 0 { 0 } else { y }
          self.script.insert(0, Deliver(Scrolled(id, n.scroll_x, n.scroll_y)))
          true
        }
        _ => false
      }
    SetCursor(id, cursor) =>
      match self.nodes.get(id) {
        Some(n) if is_known_cursor(cursor) => {
          n.cursor = cursor
          true
        }
        _ => false
      }
    SetVisualStyle(id, v, vb) =>
      match self.nodes.get(id) {
        // Core sends normalized values; a host rejects what it cannot paint.
        Some(n) if v.normalize() == v && box_is_valid(vb) => {
          n.visual = v
          n.visual_box = vb
          self.visual_patches = self.visual_patches + 1
          true
        }
        _ => false
      }
    Move(id, parent, index) =>
      match self.nodes.get(id) {
        Some(n) if n.parent == parent =>
          if parent <= 0 {
            index == 0
          } else {
            match self.nodes.get(parent) {
              Some(p) =>
                match p.children.search(id) {
                  Some(at) =>
                    if index < 0 || index >= p.children.length() {
                      false
                    } else {
                      ignore(p.children.remove(at))
                      p.children.insert(index, id)
                      true
                    }
                  None => false
                }
              None => false
            }
          }
        _ => false
      }
    SetImage(id, src) =>
      match self.nodes.get(id) {
        Some(n) if n.kind == kind_image => {
          let valid = match src {
            Rgba(w, h, data) => rgba_is_valid(w, h, data)
            _ => true
          }
          if !valid {
            return false
          }
          n.image = src
          // The reference host cannot decode: it trusts a PNG/JPEG header,
          // so truncated pixel data still "decodes" here but not natively.
          let (w, h) = src.natural_size()
          match src {
            Empty => ()
            _ => {
              self.script.insert(self.queued, Deliver(ImageDecoded(id, w, h)))
              self.queued = self.queued + 1
            }
          }
          true
        }
        _ => false
      }
    SetImageFit(id, fit) =>
      match self.nodes.get(id) {
        Some(n) if n.kind == kind_image => {
          n.fit = fit
          true
        }
        _ => false
      }
    SetOptions(id, options) =>
      match self.nodes.get(id) {
        Some(n) if n.kind == kind_select &&
          !options.any(fn(o) { o.contains("\u{0}") || o.contains("\n") }) => {
          n.options = options
          n.selected = -1
          true
        }
        _ => false
      }
    SetSelected(id, index) =>
      match self.nodes.get(id) {
        Some(n) if n.kind == kind_select &&
          index >= -1 &&
          index < n.options.length() => {
          n.selected = index
          true
        }
        _ => false
      }
    SetProgress(id, value, indeterminate) =>
      match self.nodes.get(id) {
        Some(n) if n.kind == kind_progress && value >= 0.0 && value <= 1.0 => {
          n.progress = value
          n.indeterminate = indeterminate
          true
        }
        _ => false
      }
    SetRange(id, min, max, step) =>
      match self.nodes.get(id) {
        Some(n) if n.kind == kind_slider &&
          is_finite(min) &&
          is_finite(max) &&
          max > min &&
          step >= 0.0 &&
          is_finite(step) => {
          n.slider_min = min
          n.slider_max = max
          n.slider_step = step
          n.slider_value = clamp_double(n.slider_value, min, max)
          true
        }
        _ => false
      }
    SetValue(id, value) =>
      match self.nodes.get(id) {
        Some(n) if n.kind == kind_slider &&
          value >= n.slider_min &&
          value <= n.slider_max => {
          n.slider_value = value
          true
        }
        _ => false
      }
    SetInteractive(id, flags) =>
      match self.nodes.get(id) {
        Some(n) if is_interactive_kind(n.kind) &&
          flags >= 0 &&
          flags <= interact_all => {
          n.interactive = flags
          true
        }
        _ => false
      }
    SetPlaceholder(id, text) =>
      match self.nodes.get(id) {
        Some(n) if n.kind == kind_input &&
          !text.contains("\u{0}") &&
          !text.contains("\n") => {
          n.placeholder = text
          true
        }
        _ => false
      }
    SetPassword(id, on) =>
      match self.nodes.get(id) {
        Some(n) if n.kind == kind_input => {
          n.password = on
          true
        }
        _ => false
      }
    SetTray(spec) =>
      if tray_spec_valid(spec) {
        self.tray = Some(spec)
        self.tray_sets = self.tray_sets + 1
        true
      } else {
        false
      }
    RemoveTray => {
      if self.tray is Some(_) {
        self.tray_removes = self.tray_removes + 1
      }
      self.tray = None
      true
    }
    Notify(title, body) =>
      if title != "" && !title.contains("\u{0}") && !body.contains("\u{0}") {
        self.notifications.push((title, body))
        true
      } else {
        false
      }
    OpenExternal(target) =>
      if is_safe_external_target(target) {
        self.external_opens.push(target)
        true
      } else {
        false
      }
    SetContextMenu(id, items) =>
      match self.nodes.get(id) {
        Some(n) => {
          let seen : @hashset.HashSet[Int32] = @hashset.HashSet([])
          match validate_menu_items(id, items, seen) {
            Some(_) => false
            None => {
              n.menu = items
              true
            }
          }
        }
        None => false
      }
    OpenWindow(win_id, title, w, h) => {
      if win_id <= 0 ||
        self.windows.contains(win_id) ||
        title.contains("\u{0}") ||
        w < 0 ||
        h < 0 {
        return false
      }
      self.windows[win_id] = MemoryWindow::fresh(
        title,
        if w > 0 {
          w
        } else {
          360
        },
        if h > 0 {
          h
        } else {
          240
        },
      )
      true
    }
    FocusWindow(win_id) =>
      match self.windows.get(win_id) {
        Some(w) => {
          w.raised = w.raised + 1
          if self.active_window != win_id {
            let old = self.active_window
            self.active_window = win_id
            self.script.insert(0, Deliver(Activated(win_id, true)))
            if self.windows.contains(old) {
              self.script.insert(0, Deliver(Activated(old, false)))
            }
          }
          true
        }
        None => false
      }
    SetWindowConstraints(win_id, min_w, min_h, max_w, max_h) =>
      match self.windows.get(win_id) {
        Some(w) if min_w >= 0 &&
          min_h >= 0 &&
          max_w >= 0 &&
          max_h >= 0 &&
          (max_w == 0 || max_w >= min_w) &&
          (max_h == 0 || max_h >= min_h) => {
          w.min_width = min_w
          w.min_height = min_h
          w.max_width = max_w
          w.max_height = max_h
          // A window is kept inside its limits, like a native one.
          if w.min_width > 0 && w.width < w.min_width {
            w.width = w.min_width
          }
          if w.min_height > 0 && w.height < w.min_height {
            w.height = w.min_height
          }
          if w.max_width > 0 && w.width > w.max_width {
            w.width = w.max_width
          }
          if w.max_height > 0 && w.height > w.max_height {
            w.height = w.max_height
          }
          true
        }
        _ => false
      }
    SetWindowPosition(win_id, x, y) =>
      match self.windows.get(win_id) {
        Some(w) => {
          w.x = x
          w.y = y
          true
        }
        None => false
      }
    CenterWindow(win_id) =>
      match self.windows.get(win_id) {
        Some(w) => {
          w.x = (self.screen_width - w.width) / 2
          w.y = (self.screen_height - w.height) / 2
          true
        }
        None => false
      }
    SetAlwaysOnTop(win_id, on) =>
      match self.windows.get(win_id) {
        Some(w) => {
          w.on_top = on
          true
        }
        None => false
      }
    SetFocusable(id, on) =>
      match self.nodes.get(id) {
        Some(n) if is_interactive_kind(n.kind) => {
          n.focusable = on
          if !on && self.focused == id {
            self.focused = 0
          }
          true
        }
        _ => false
      }
    Blur => {
      if self.focused != 0 {
        let old = self.focused
        self.focused = 0
        self.script.insert(0, Deliver(FocusChanged(old, false)))
      }
      true
    }
    SetTimer(tag, delay) =>
      if tag > 0 && delay >= 0 {
        self.timers.push((self.now + delay, tag))
        self.timer_log.push((tag, delay))
        true
      } else {
        false
      }
    SetWindowSize(win_id, w, h) =>
      match self.windows.get(win_id) {
        Some(win) if w > 0 && h > 0 => {
          win.width = w
          win.height = h
          true
        }
        _ => false
      }
    CloseWindow(win_id) =>
      if win_id <= 0 {
        false
      } else {
        match self.windows.get(win_id) {
          None => false
          Some(w) => {
            if w.root != 0 {
              self.remove_subtree(w.root)
            }
            self.windows.remove(win_id)
            true
          }
        }
      }
    SetTitle(win_id, title) =>
      if title.contains("\u{0}") {
        false
      } else {
        match self.windows.get(win_id) {
          Some(w) => {
            w.title = title
            true
          }
          None => false
        }
      }
    SetIcon(win_id, width, height, rgba) =>
      if width <= 0 || height <= 0 || rgba.length() != width * height * 4 {
        false
      } else {
        match self.windows.get(win_id) {
          Some(w) => {
            w.icon = Some(Icon::new(width, height, rgba))
            true
          }
          None => false
        }
      }
    SetMenu(win_id, menus) =>
      match self.windows.get(win_id) {
        Some(w) => {
          w.menus = menus
          true
        }
        None => false
      }
    SetClipboard(text) =>
      if text.contains("\u{0}") {
        false
      } else {
        self.clipboard = text
        true
      }
    ReadClipboard(tag) => {
      self.script.insert(0, Deliver(ClipboardRead(tag, self.clipboard)))
      true
    }
    OpenFileDialog(tag, title) =>
      if title.contains("\u{0}") {
        false
      } else {
        let (ok, val) = self.next_dialog_reply()
        self.script.insert(0, Deliver(DialogResult(tag, ok, val)))
        true
      }
    SaveFileDialog(tag, title, name) =>
      if title.contains("\u{0}") || name.contains("\u{0}") {
        false
      } else {
        let (ok, val) = self.next_dialog_reply()
        self.script.insert(0, Deliver(DialogResult(tag, ok, val)))
        true
      }
    MessageDialog(tag, title, msg, _) =>
      if title.contains("\u{0}") || msg.contains("\u{0}") {
        false
      } else {
        let (ok, _) = self.next_dialog_reply()
        self.script.insert(0, Deliver(DialogResult(tag, ok, "")))
        true
      }
    Remove(id) =>
      match self.nodes.get(id) {
        None => false
        Some(n) => {
          if n.parent <= 0 {
            match self.windows.get(-n.parent) {
              Some(w) => w.root = 0
              None => ()
            }
          } else {
            match self.nodes.get(n.parent) {
              Some(p) =>
                match p.children.search(id) {
                  Some(i) => ignore(p.children.remove(i))
                  None => ()
                }
              None => ()
            }
          }
          self.remove_subtree(id)
          true
        }
      }
  }
}

///|
pub impl Host for MemoryHost with fn apply(self, patches) {
  self.batches.push(patches)
  self.queued = 0
  if self.batches.length() == self.reject_batch {
    return false
  }
  for p in patches {
    if !self.apply_one(p) {
      return false
    }
  }
  true
}

///|
/// Drop the leading scripted steps that would deliver nothing: a pointer event
/// of a node that did not opt in (or is gone), `Enter` in something that is
/// not an enabled single-line input.
fn MemoryHost::skip_dead_steps(self : MemoryHost) -> Unit {
  while self.script.length() > 0 {
    // An `Advance` is consumed here: it moves the clock and inserts the due
    // timers ahead of what follows.
    match self.script[0] {
      Advance(ms) => {
        ignore(self.script.remove(0))
        self.advance_clock(ms)
        continue
      }
      _ => ()
    }
    let dead = match self.script[0] {
      Pointer(id, code) => self.pointer_event(id, code) is None
      Drag(id, _, _) =>
        match self.nodes.get(id) {
          Some(n) => (n.interactive & interact_drag) == 0
          None => true
        }
      Submit(id) =>
        match self.nodes.get(id) {
          Some(n) => !(n.kind == kind_input && n.enabled)
          None => true
        }
      TrayClick => self.tray is None
      TrayChoose(id) =>
        match self.tray {
          Some(t) => !t.menu.any(fn(m) { m.id == id && id > 0 && m.enabled })
          None => true
        }
      _ => false
    }
    if dead {
      ignore(self.script.remove(0))
    } else {
      break
    }
  }
}

///|
/// Move the virtual clock forward: the timers that came due are delivered, in
/// order of their due time, before whatever the script holds next.
fn MemoryHost::advance_clock(self : MemoryHost, ms : Int32) -> Unit {
  self.now = self.now + ms
  let due : Array[(Int32, Int32)] = []
  let rest : Array[(Int32, Int32)] = []
  for t in self.timers {
    if t.0 <= self.now {
      due.push(t)
    } else {
      rest.push(t)
    }
  }
  self.timers.clear()
  for t in rest {
    self.timers.push(t)
  }
  due.sort_by(fn(a, b) { a.0.compare(b.0) })
  let mut at = 0
  for t in due {
    self.script.insert(at, Deliver(TimerFired(t.1)))
    at = at + 1
  }
}

///|
pub impl Host for MemoryHost with fn try_next_event(self) {
  self.skip_dead_steps()
  if self.script.length() == 0 {
    None
  } else {
    Some(Host::next_event(self))
  }
}

///|
/// The event of a scripted pointer step, or `None` when the node does not
/// exist or did not opt in to it (a real host tracks nothing for it).
fn MemoryHost::pointer_event(
  self : MemoryHost,
  id : Int32,
  code : Int32,
) -> Event? {
  match self.nodes.get(id) {
    Some(n) => {
      let need = match code {
        1 => interact_click
        2 => interact_double_click
        3 | 4 => interact_hover
        _ => interact_press
      }
      if (n.interactive & need) == 0 {
        return None
      }
      Some(
        match code {
          1 => Clicked(id)
          2 => DoubleClicked(id)
          3 => PointerEntered(id)
          4 => PointerExited(id)
          5 => PointerDown(id)
          _ => PointerUp(id)
        },
      )
    }
    None => None
  }
}

///|
pub impl Host for MemoryHost with fn next_event(self) {
  self.skip_dead_steps()
  if self.script.length() == 0 {
    return Closed
  }
  match self.script.remove(0) {
    Pointer(id, code) =>
      match self.pointer_event(id, code) {
        Some(e) => e
        None => Closed
      }
    Drag(id, dx, dy) => PointerDragged(id, dx, dy)
    Submit(id) => Submitted(id)
    TrayClick => TrayActivated
    TrayChoose(id) => MenuSelected(id)
    Advance(_) => Closed
    MoveWindow(win, x, y) => {
      match self.windows.get(win) {
        Some(w) => {
          w.x = x
          w.y = y
        }
        None => ()
      }
      WindowMoved(win, x, y)
    }
    Deliver(event) => event
    Resize(win_id, w, h) => {
      match self.windows.get(win_id) {
        Some(win) => {
          win.width = w
          win.height = h
        }
        None => ()
      }
      if win_id == 0 {
        Resized
      } else {
        WindowResized(win_id)
      }
    }
    Rescale(win_id, percent) => {
      match self.windows.get(win_id) {
        Some(win) => win.scale = percent
        None => ()
      }
      if win_id == 0 {
        Resized
      } else {
        WindowResized(win_id)
      }
    }
    ChangeTheme(theme) => {
      self.current_theme = theme
      ThemeChanged(theme)
    }
    Type(id, text) => {
      match self.nodes.get(id) {
        Some(n) => n.text = text
        None => ()
      }
      TextChanged(id, text)
    }
    Toggle(id) => {
      let mut now = false
      match self.nodes.get(id) {
        Some(n) => {
          n.checked = !n.checked
          now = n.checked
        }
        None => ()
      }
      Toggled(id, now)
    }
    Key(key, mods) => KeyPressed(key, mods)
    UserSelect(id, start, end) => {
      match self.nodes.get(id) {
        Some(n) => {
          n.sel_start = start
          n.sel_end = end
        }
        None => ()
      }
      SelectionChanged(id, start, end)
    }
    UserFocus(id) => {
      let old = self.focused
      self.focused = id
      if old != 0 && old != id {
        self.script.insert(0, Deliver(FocusChanged(id, true)))
        FocusChanged(old, false)
      } else {
        FocusChanged(id, true)
      }
    }
    UserScroll(id, x, y) => {
      match self.nodes.get(id) {
        Some(n) => {
          n.scroll_x = x
          n.scroll_y = y
        }
        None => ()
      }
      Scrolled(id, x, y)
    }
    Compose(id, preedit) => Composition(id, preedit)
    PickOption(id, index) => {
      match self.nodes.get(id) {
        Some(n) => n.selected = index
        None => ()
      }
      OptionSelected(id, index)
    }
    Slide(id, value) => {
      let mut shown = value
      match self.nodes.get(id) {
        Some(n) => {
          shown = snap_slider_value(
            value,
            n.slider_min,
            n.slider_max,
            n.slider_step,
          )
          n.slider_value = shown
        }
        None => ()
      }
      ValueChanged(id, shown)
    }
  }
}

///|
pub impl Host for MemoryHost with fn viewport(self) {
  Host::window_viewport(self, 0)
}

///|
pub impl Host for MemoryHost with fn window_viewport(self, win_id) {
  match self.windows.get(win_id) {
    Some(w) => (w.width, w.height)
    None => (0, 0)
  }
}

///|
pub impl Host for MemoryHost with fn place(self, frames) {
  self.placements.push(frames)
  if self.placements.length() == self.reject_placement {
    return false
  }
  for f in frames {
    if !self.nodes.contains(f.id) ||
      f.width < 0 ||
      f.height < 0 ||
      f.content_width < f.width ||
      f.content_height < f.height {
      return false
    }
  }
  true
}

///|
pub impl Host for MemoryHost with fn close(self) {
  self.closed = true
}

///|
pub impl Host for MemoryHost with fn protocol_version(self) {
  self.version
}

///|
pub impl Host for MemoryHost with fn scale_percent(self) {
  Host::window_scale_percent(self, 0)
}

///|
pub impl Host for MemoryHost with fn window_scale_percent(self, win_id) {
  match self.windows.get(win_id) {
    Some(w) => w.scale
    None => 100
  }
}

///|
pub impl Host for MemoryHost with fn window_position(self, win_id) {
  match self.windows.get(win_id) {
    Some(w) => (w.x, w.y)
    None => (0, 0)
  }
}

///|
pub impl Host for MemoryHost with fn screen_size(self) {
  (self.screen_width, self.screen_height)
}

///|
pub impl Host for MemoryHost with fn theme(self) {
  self.current_theme
}

///|
pub impl Host for MemoryHost with fn measure(self, kind, text, max_width) {
  self.measure_calls = self.measure_calls + 1
  estimate_metrics(kind, text, max_width)
}

///|
pub impl Host for MemoryHost with fn measure_styled(
  self,
  kind,
  text,
  max_width,
  font,
) {
  self.measure_calls = self.measure_calls + 1
  self.styled_measure_calls = self.styled_measure_calls + 1
  estimate_metrics_styled(kind, text, max_width, font)
}
