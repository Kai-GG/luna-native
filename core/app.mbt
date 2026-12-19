///|
/// An application: a runtime, a pure view of its signals and an event
/// handler. The same implementation runs on every backend.
///
/// Single-window apps implement `runtime`, `view` and `on_event`. Apps that
/// customize the window title, icon, menu bar or open multiple windows
/// override `windows` (whose default wraps `view` in primary window `0`).
pub(open) trait App {
  /// The runtime its signals belong to.
  fn runtime(Self) -> Runtime
  /// The primary window's element tree. Must be a pure read of the app's state.
  fn view(Self) -> Element
  /// Handle host events; set signals or call `Runtime` commands to request a commit.
  fn on_event(Self, Event) -> Unit = _
  /// All open windows (`id == 0` is the primary window). Defaults to a single
  /// `"Luna Native"` window showing `view()`.
  fn windows(Self) -> Array[Window] = _
  /// Called once when a `Session` starts, inside a reactive root scope, before
  /// the first view: declare memos, effects and UI bindings here
  /// (`Runtime::bind_text`, `bind_style`, `show`, `for_each`, resources).
  /// Their scope is disposed when the session ends, which stops the effects,
  /// runs the `on_cleanup` callbacks and cancels resource requests.
  fn setup(Self) -> Unit = _
}

///|
impl App with fn setup(_) {
  ()
}

///|
impl App with fn on_event(_, _) {
  ()
}

///|
impl App with fn windows(self) {
  [Window::new(0, "Luna Native", self.view())]
}

///|
#derive(Eq, Debug)
pub(all) enum RunError {
  ProtocolMismatch(Int32)
  InvalidTree(TreeError)
  BatchRejected
  PlacementRejected
}

///|
/// A one-line description of a run failure, for logs and exit messages.
pub fn describe_run_error(error : RunError) -> String {
  match error {
    ProtocolMismatch(v) =>
      "host speaks protocol \{v}, core speaks \{protocol_version}"
    InvalidTree(e) => "invalid element tree: \{describe_tree_error(e)}"
    BatchRejected => "the host rejected a patch batch"
    PlacementRejected => "the host rejected frame placement"
  }
}

///|
/// Lays the mounted tree of one window out for the host and sends only the
/// frames that changed. Text measurements are cached by kind, text and width
/// (dropped when the display scale changes), because asking the host crosses
/// the FFI and a native text engine is the slowest part of a layout.
priv struct Placer {
  session : TaffySession
  frames : @hashmap.HashMap[Int32, Frame]
  cache : @hashmap.HashMap[String, (Int32, Int32)]
  mut scale : Int32
  mut measure_calls : Int32
}

///|
fn Placer::new() -> Placer {
  {
    session: TaffySession::new(),
    frames: @hashmap.HashMap([]),
    cache: @hashmap.HashMap([]),
    scale: 0,
    measure_calls: 0,
  }
}

///|
fn[H : Host] Placer::measure_cached(
  self : Placer,
  host : H,
  kind : String,
  text : String,
  max_width : Int32,
  font : FontSpec,
) -> (Int32, Int32) {
  let fk = font.key()
  let key = "\{kind}|\{max_width}|\{fk}|\{text}"
  match self.cache.get(key) {
    Some(size) => size
    None => {
      self.measure_calls = self.measure_calls + 1
      let size = if font.is_default() {
        host.measure(kind, text, max_width)
      } else {
        host.measure_styled(kind, text, max_width, font)
      }
      self.cache[key] = size
      size
    }
  }
}

///|
fn[H : Host] Placer::relayout_window(
  self : Placer,
  host : H,
  win_id : Int32,
  root : Element,
  targeted~ : Bool = false,
) -> Bool {
  let scale = if win_id == 0 {
    host.scale_percent()
  } else {
    host.window_scale_percent(win_id)
  }
  if scale != self.scale {
    // A new scale invalidates metrics, Taffy caches, and every native frame.
    self.scale = scale
    self.cache.clear()
    self.frames.clear()
    self.session.invalidate_all()
  }
  if self.cache.length() > 4096 {
    self.cache.clear()
  }
  let (width, height) = if win_id == 0 {
    host.viewport()
  } else {
    host.window_viewport(win_id)
  }
  let measure = fn(kind, text, max_width, font) {
    // Text that fits on one line measures the same at any width that holds
    // it, so a resize reuses the unconstrained measurement.
    let (nw, nh) = self.measure_cached(host, kind, text, 0, font)
    // Only labels wrap; other controls have one size at any width.
    if max_width <= 0 || nw <= max_width || kind != kind_label {
      (nw, nh)
    } else {
      self.measure_cached(host, kind, text, max_width, font)
    }
  }
  let frames = if targeted {
    self.session.compute_cached(root, width, height, measure)
  } else {
    self.session.compute(root, width, height, measure)
  }
  let changed : Array[Frame] = []
  for f in frames {
    match self.frames.get(f.id) {
      Some(old) if old == f => ()
      _ => {
        changed.push(f)
        self.frames[f.id] = f
      }
    }
  }
  if self.frames.length() != frames.length() {
    // Nodes vanished: forget their frames.
    let live : @hashset.HashSet[Int32] = @hashset.HashSet([])
    for f in frames {
      live.insert(f.id)
    }
    let gone : Array[Int32] = []
    for id, _ in self.frames {
      if !live.contains(id) {
        gone.push(id)
      }
    }
    for id in gone {
      self.frames.remove(id)
    }
  }
  changed.length() == 0 || host.place(changed)
}

///|
priv struct MountedWindow {
  mut win : Window
  placer : Placer
  /// element ID -> parent ID (0 for the root): where a bound node sits, so a
  /// binding update finds and path-copies it without walking the tree. Rebuilt
  /// lazily after the structure changed.
  index : @hashmap.HashMap[Int32, Int32]
  mut index_valid : Bool
}

///|
fn MountedWindow::new(win : Window) -> MountedWindow {
  {
    win,
    placer: Placer::new(),
    index: @hashmap.HashMap([]),
    index_valid: false,
  }
}

///|
fn tree_contains(node : Element, id : Int32) -> Bool {
  if node.id == id {
    return true
  }
  for c in node.children {
    if tree_contains(c, id) {
      return true
    }
  }
  false
}

///|
fn window_of_element(
  mounted : @hashmap.HashMap[Int32, MountedWindow],
  id : Int32,
) -> Int32? {
  for win_id, mw in mounted {
    if tree_contains(mw.win.root, id) {
      return Some(win_id)
    }
  }
  None
}

///|
fn[H : Host, T] abort_with(host : H, error : RunError) -> Result[T, RunError] {
  host.close()
  Err(error)
}

///|
fn styles_changed(old : Element, next : Element) -> Bool {
  if old.id != next.id ||
    old.kind != next.kind ||
    Style::layout_changed(old.style, next.style) ||
    old.children.length() != next.children.length() {
    return true
  }
  for i = 0; i < old.children.length(); i = i + 1 {
    if styles_changed(old.children[i], next.children[i]) {
      return true
    }
  }
  false
}

///|
fn commit_windows(
  mounted : @hashmap.HashMap[Int32, MountedWindow],
  next_windows : Array[Window],
) -> (Array[Patch], Array[Int32]) {
  let next_by_id : @hashmap.HashMap[Int32, Window] = @hashmap.HashMap([])
  for w in next_windows {
    next_by_id[w.id] = w
  }
  let removes : Array[Patch] = []
  let creates : Array[Patch] = []
  let relayout_ids : Array[Int32] = []
  // Close windows that disappeared first, so their element IDs can be reused.
  let gone : Array[Int32] = []
  for win_id, _ in mounted {
    if !next_by_id.contains(win_id) {
      gone.push(win_id)
    }
  }
  for win_id in gone {
    removes.push(CloseWindow(win_id))
    mounted.remove(win_id)
  }
  for nw in next_windows {
    match mounted.get(nw.id) {
      None => {
        creates.push(OpenWindow(nw.id, nw.title, nw.width, nw.height))
        match nw.icon {
          Some(ic) => creates.push(SetIcon(nw.id, ic.width, ic.height, ic.rgba))
          None => ()
        }
        if nw.menus.length() > 0 {
          creates.push(SetMenu(nw.id, nw.menus))
        }
        nw.options.open_patches(nw.id, creates)
        creates.append(initial_window(nw.id, nw.root))
        mounted[nw.id] = MountedWindow::new(nw)
        relayout_ids.push(nw.id)
      }
      Some(mw) => {
        if mw.win.title != nw.title {
          creates.push(SetTitle(nw.id, nw.title))
        }
        if mw.win.icon != nw.icon {
          match nw.icon {
            Some(ic) =>
              creates.push(SetIcon(nw.id, ic.width, ic.height, ic.rgba))
            None => ()
          }
        }
        let menus_changed = mw.win.menus != nw.menus
        if menus_changed {
          creates.push(SetMenu(nw.id, nw.menus))
        }
        if mw.win.options != nw.options {
          nw.options.diff_patches(mw.win.options, nw.id, creates)
        }
        let diff = update_window(nw.id, mw.win.root, nw.root)
        // A purely visual patch never moves anything, so it does not by
        // itself ask for a relayout.
        let mut structural = false
        for p in diff {
          match p {
            Remove(_) => {
              structural = true
              removes.push(p)
            }
            SetVisualStyle(_, _, _) => creates.push(p)
            _ => {
              structural = true
              creates.push(p)
            }
          }
        }
        if structural || menus_changed || styles_changed(mw.win.root, nw.root) {
          relayout_ids.push(nw.id)
        }
        mw.win = nw
        mw.index_valid = false
      }
    }
  }
  removes.append(creates)
  (removes, relayout_ids)
}

///|
/// A running application: the stepwise, non-blocking form of `run`.
///
/// `run` owns the thread until the app ends. A `Session` instead lets the
/// caller own the loop, which is what an async runner needs: it feeds events
/// with `handle_event` (or lets `pump` drain whatever the host already has),
/// commits state changed outside an event with `flush`, and decides itself
/// when to block. Everything is synchronous and runs on the UI thread; the
/// type has no dependency on an async runtime, so it is testable headless
/// with `MemoryHost` on every target.
///
/// Every method returns `Ok(true)` while the app keeps running, `Ok(false)`
/// once it ended cleanly (the host is closed) and `Err` when the host
/// rejected something (the host is closed as well).
pub struct Session[H, A] {
  priv host : H
  priv app : A
  priv runtime : Runtime
  priv mounted : @hashmap.HashMap[Int32, MountedWindow]
  priv mut focused : Int32
  priv mut active_window : Int32
  priv mut finished : Bool
  priv mut scope : Owner?
  priv mut views : Int32
  priv mut full_commits : Int32
  priv mut binding_commits : Int32
  priv mut binding_patches : Int32
  /// Controlled widgets the user just edited: their mounted state is checked
  /// against the bound values at the next commit (see `reconcile_edited`).
  priv recheck : Array[Int32]
  /// The last reported (or requested) offset of each `scroll` container, to
  /// turn a frame in its content space into window space (see `window_rect`).
  priv scroll_offsets : @hashmap.HashMap[Int32, (Int32, Int32)]
  /// Secondary windows `Runtime::close_window` closed since the app was told.
  priv closed_by_command : Array[Int32]
}

///|
/// Start `app` on `host`: check the protocol version, sync the system theme,
/// mount and place all initial windows and run startup commands. If the app
/// already requested `Runtime::quit()` the session is returned finished.
pub fn[H : Host, A : App] Session::start(
  host : H,
  app : A,
) -> Result[Session[H, A], RunError] {
  if host.protocol_version() != protocol_version {
    return abort_with(host, ProtocolMismatch(host.protocol_version()))
  }
  let runtime = app.runtime()
  runtime.current_theme = host.theme()
  match runtime.reactive.theme_signal {
    Some(sig) => sig.set(runtime.current_theme)
    None => ()
  }
  // Declare bindings and effects first (they run at once, immediately), then
  // switch the runtime to session mode: from here on effects are flushed by
  // the session right before each commit.
  let (_, scope) = runtime.create_scope(fn() { app.setup() })
  runtime.reactive.deferred = true
  let bail = fn(e : RunError) {
    scope.dispose()
    runtime.reactive.deferred = false
    runtime.reactive.view_node = None
    abort_with(host, e)
  }
  let raw_windows = runtime.track_view(fn() { app.windows() })
  let initial_windows = runtime.overlay_windows(raw_windows)
  match validate_windows(initial_windows) {
    Err(e) => return bail(InvalidTree(e))
    Ok(_) => ()
  }
  let init_patches : Array[Patch] = []
  let mounted : @hashmap.HashMap[Int32, MountedWindow] = @hashmap.HashMap([])
  for w in initial_windows {
    if w.id > 0 {
      init_patches.push(OpenWindow(w.id, w.title, w.width, w.height))
    } else if w.title != "Luna Native" {
      // The host opens the primary window itself (default 360x240, title
      // "Luna Native"); apply what the app declares for it.
      init_patches.push(SetTitle(0, w.title))
    }
    match w.icon {
      Some(ic) => init_patches.push(SetIcon(w.id, ic.width, ic.height, ic.rgba))
      None => ()
    }
    if w.menus.length() > 0 {
      init_patches.push(SetMenu(w.id, w.menus))
    }
    // After the menu: on Win32 the menu bar sits outside the client area, so
    // the host needs to know about it to size the client area to `w` x `h`.
    if w.id == 0 && w.width > 0 && w.height > 0 {
      init_patches.push(SetWindowSize(0, w.width, w.height))
    }
    w.options.open_patches(w.id, init_patches)
    init_patches.append(initial_window(w.id, w.root))
    mounted[w.id] = MountedWindow::new(w)
  }
  if !host.apply(init_patches) {
    return bail(BatchRejected)
  }
  for w in initial_windows {
    match mounted.get(w.id) {
      Some(mw) =>
        if !mw.placer.relayout_window(host, w.id, mw.win.root) {
          return bail(PlacementRejected)
        }
      None => ()
    }
  }
  // The mounted tree already carries every bound value.
  ignore(runtime.take_ui_dirty())
  runtime.reactive.view_stale = false
  runtime.finish_commit()
  runtime.settle()
  let session : Session[H, A] = {
    host,
    app,
    runtime,
    mounted,
    focused: 0,
    active_window: 0,
    finished: false,
    scope: Some(scope),
    views: 1,
    full_commits: 0,
    binding_commits: 0,
    binding_patches: 0,
    recheck: [],
    scroll_offsets: @hashmap.HashMap([]),
    closed_by_command: [],
  }
  let (startup, startup_scrolls) = session.take_runtime_commands()
  startup.append(startup_scrolls)
  if startup.length() > 0 && !host.apply(startup) {
    return bail(BatchRejected)
  }
  if runtime.take_quit() {
    session.finish()
  }
  match session.settle_frames() {
    Ok(_) => ()
    Err(e) => return Err(e)
  }
  Ok(session)
}

///|
/// Whether the session ended (the host is closed).
pub fn[H, A] Session::is_finished(self : Session[H, A]) -> Bool {
  self.finished
}

///|
/// The application's runtime, for wiring `Runtime::on_wake`.
pub fn[H, A] Session::runtime(self : Session[H, A]) -> Runtime {
  self.runtime
}

///|
/// End the session and close the host (idempotent).
pub fn[H : Host, A] Session::finish(self : Session[H, A]) -> Unit {
  if !self.finished {
    self.finished = true
    self.host.close()
    // End the app's reactive scope: effects stop, cleanups run and resource
    // requests are cancelled.
    match self.scope {
      Some(scope) => {
        self.scope = None
        scope.dispose()
      }
      None => ()
    }
    self.runtime.reactive.deferred = false
    self.runtime.reactive.view_node = None
  }
}

///|
fn[H : Host, A, T] Session::fail(
  self : Session[H, A],
  error : RunError,
) -> Result[T, RunError] {
  self.finish()
  Err(error)
}

///|
/// What the session did so far; see `SessionStats`.
pub fn[H, A] Session::stats(self : Session[H, A]) -> SessionStats {
  let mut synced = 0
  let mut measured = 0
  let mut layouts = 0
  for _, mw in self.mounted {
    synced = synced + mw.placer.session.synced_nodes
    measured = measured + mw.placer.measure_calls
    layouts = layouts + mw.placer.session.layout_runs
  }
  {
    view_evals: self.views,
    full_commits: self.full_commits,
    binding_commits: self.binding_commits,
    binding_patches: self.binding_patches,
    taffy_nodes_synced: synced,
    measure_calls: measured,
    layouts,
  }
}

///|
/// Run the reactive flush, then turn whatever changed into patches: effects
/// and bindings first (`Runtime::flush`), then either a whole-tree commit (the
/// view read a signal that changed, or `request_commit`) or, when only bound
/// values changed, a targeted update of those mounted nodes that never
/// evaluates the view. Loops while the commit itself caused more work.
fn[H, A : App] Session::commit(
  self : Session[H, A],
) -> Result[Committed, RunError] {
  let rt = self.runtime
  let r = rt.reactive
  let out = Committed::new()
  self.reconcile_edited()
  let mut rounds = 0
  while rt.is_dirty() && rounds < 8 {
    rounds = rounds + 1
    rt.dirty = false
    if !r.view_stale && !rt.has_ui_dirty() && !rt.has_pending_effects() {
      // Dirty with no recorded cause (a runner or test set the flag
      // directly): the safe reading is "re-evaluate the view".
      r.view_stale = true
    }
    rt.flush()
    if r.view_stale {
      r.view_stale = false
      let raw = rt.track_view(fn() { self.app.windows() })
      self.views = self.views + 1
      let next_windows = rt.overlay_windows(raw)
      match validate_windows(next_windows) {
        Err(e) => return Err(InvalidTree(e))
        Ok(_) => ()
      }
      // The whole-tree diff below covers every bound value.
      ignore(rt.take_ui_dirty())
      let (diff_patches, dirty_wins) = commit_windows(
        self.mounted,
        next_windows,
      )
      out.patches.append(diff_patches)
      for w in dirty_wins {
        out.want_layout(w, false)
      }
      self.full_commits = self.full_commits + 1
      self.forget_vanished_pointers()
    } else if rt.has_ui_dirty() {
      let before = out.patches.length()
      match self.commit_bindings(rt.take_ui_dirty(), out) {
        Err(e) => return Err(e)
        Ok(_) => ()
      }
      self.binding_commits = self.binding_commits + 1
      self.binding_patches = self.binding_patches +
        out.patches.length() -
        before
    }
    rt.settle()
  }
  if rounds > 0 {
    rt.commits = rt.commits + 1
  }
  if rt.is_dirty() {
    // Still more to do after the round limit: make sure the runner comes back.
    rt.wake()
  }
  Ok(out)
}

///|
/// Whether node `id` has a hover or pressed look, i.e. whether pointer events
/// change what it shows.
fn[H, A] Session::has_pointer_look(self : Session[H, A], id : Int32) -> Bool {
  match find_mounted(self.mounted, id) {
    Some((_, mw, path)) =>
      match find_in_path(mw.win.root, path) {
        Some(n) =>
          n.ext.hover_style is Some(_) || n.ext.pressed_style is Some(_)
        None => false
      }
    None => false
  }
}

///|
/// Drop the pointer state of nodes a full commit unmounted: the host forgets
/// them with the nodes, and an ID that is reused must not start hovered.
fn[H, A] Session::forget_vanished_pointers(self : Session[H, A]) -> Unit {
  let r = self.runtime.reactive
  if r.pointer_ids.length() == 0 {
    return
  }
  let gone : Array[Int32] = []
  for id in r.pointer_ids {
    if find_mounted(self.mounted, id) is None {
      gone.push(id)
    }
  }
  for id in gone {
    r.pointer_ids.remove(id)
    match r.ui.get(id) {
      Some(o) => {
        o.pointer = 0
        o.base_style = None
      }
      None => ()
    }
  }
}

///|
/// The commands the app queued since the last call, split in two: those that
/// go into the batch with the patches, and `ScrollTo`s, which must wait until
/// the windows are placed again so that they clamp against the new content
/// size. A command aimed at a window that is no longer open (a bound title of
/// a closed secondary window) is dropped: the host would reject the batch.
fn[H, A] Session::take_runtime_commands(
  self : Session[H, A],
) -> (Array[Patch], Array[Patch]) {
  let now : Array[Patch] = []
  let scrolls : Array[Patch] = []
  for cmd in self.runtime.take_commands() {
    match cmd {
      ScrollTo(id, x, y) => {
        self.scroll_offsets[id] = (
          if x < 0 {
            0
          } else {
            x
          },
          if y < 0 {
            0
          } else {
            y
          },
        )
        scrolls.push(cmd)
      }
      SetTitle(win_id, _) =>
        if win_id == 0 || self.mounted.contains(win_id) {
          now.push(cmd)
        }
      FocusWindow(win_id)
      | SetWindowSize(win_id, _, _)
      | SetWindowPosition(win_id, _, _)
      | CenterWindow(win_id)
      | SetAlwaysOnTop(win_id, _)
      | SetWindowConstraints(win_id, _, _, _, _) =>
        if win_id == 0 || self.mounted.contains(win_id) {
          now.push(cmd)
        }
      CloseWindow(win_id) =>
        // The primary window closing ends the app; a secondary one is
        // dropped from the session here and the app hears `WindowClosed`
        // once the host did it. A window already gone (the view stopped
        // listing it) needs nothing.
        if win_id == 0 {
          self.runtime.quit()
        } else if self.mounted.contains(win_id) {
          now.push(cmd)
          self.forget_window(win_id)
          self.closed_by_command.push(win_id)
        }
      _ => now.push(cmd)
    }
  }
  (now, scrolls)
}

///|
/// Drop window `win_id` from the session after it was closed: its focus and
/// active-window state are reset.
fn[H, A] Session::forget_window(self : Session[H, A], win_id : Int32) -> Unit {
  match self.mounted.get(win_id) {
    Some(mw) =>
      if self.focused != 0 && tree_contains(mw.win.root, self.focused) {
        self.focused = 0
      }
    None => ()
  }
  self.mounted.remove(win_id)
  if self.active_window == win_id {
    self.active_window = 0
  }
}

///|
/// Tell the app about the secondary windows `Runtime::close_window` closed.
fn[H : Host, A : App] Session::announce_closed(
  self : Session[H, A],
) -> Result[Bool, RunError] {
  if self.closed_by_command.length() == 0 {
    return Ok(true)
  }
  let ids = self.closed_by_command.copy()
  self.closed_by_command.clear()
  for id in ids {
    self.runtime.dispatch_handlers(WindowClosed(id))
    self.app.on_event(WindowClosed(id))
  }
  self.flush()
}

///|
/// Remember that the user edited a controlled widget (`id`). The host already
/// shows the edit and the session recorded it in the mounted tree, so a bound
/// value that the handler refused or normalised (the signal did not change)
/// would otherwise never be sent back: the next commit compares them.
fn[H, A] Session::note_edit(self : Session[H, A], event : Event) -> Unit {
  let id = match event {
    TextChanged(id, _) => id
    Toggled(id, _) => id
    OptionSelected(id, _) => id
    ValueChanged(id, _) => id
    _ => return
  }
  if self.runtime.reactive.ui.contains(id) {
    self.recheck.push(id)
  }
}

///|
/// Bring the host back in line with the bound values of the widgets the user
/// edited since the last commit: where the mounted state (the edit) differs
/// from what the bindings want, mark the node changed so the commit sends
/// the bound value.
fn[H, A] Session::reconcile_edited(self : Session[H, A]) -> Unit {
  if self.recheck.length() == 0 {
    return
  }
  let rt = self.runtime
  // Let the handler's signal writes reach their bindings first.
  rt.flush()
  let ids = self.recheck.copy()
  self.recheck.clear()
  for id in ids {
    let ov = match rt.reactive.ui.get(id) {
      Some(o) => o
      None => continue
    }
    let node = match find_mounted(self.mounted, id) {
      Some((_, mw, path)) => find_in_path(mw.win.root, path)
      None => None
    }
    match node {
      Some(n) => {
        let text_differs = match ov.text {
          Some(t) => t != n.text
          None => false
        }
        let checked_differs = match ov.checked {
          Some(c) => c != n.checked
          None => false
        }
        let ext = ext_with_override(n.kind, n.ext, ov)
        if text_differs ||
          checked_differs ||
          (!physical_equal(ext, n.ext) && ext != n.ext) {
          rt.touch_ui(id)
        }
      }
      None => ()
    }
  }
}

///|
fn[H : Host, A] Session::relayout(
  self : Session[H, A],
  relayouts : Array[Relayout],
) -> Result[Unit, RunError] {
  for rl in relayouts {
    match self.mounted.get(rl.win_id) {
      Some(mw) =>
        if !mw.placer.relayout_window(
            self.host,
            rl.win_id,
            mw.win.root,
            targeted=rl.targeted,
          ) {
          return Err(PlacementRejected)
        }
      None => ()
    }
  }
  Ok(())
}

///|
/// Apply whatever changed outside an event handler: queued effects run, then
/// the changed bindings (or, if the view depends on what changed, the window
/// trees) are validated and applied as one batch together with queued
/// `Runtime` commands, changed frames are placed, and a pending
/// `Runtime::quit()` ends the session. Cheap when nothing is pending. Call it
/// after code running on the UI thread (an async task, a timer) set signals.
pub fn[H : Host, A : App] Session::flush(
  self : Session[H, A],
) -> Result[Bool, RunError] {
  match self.flush_once() {
    Ok(true) => self.settle_frames()
    other => other
  }
}

///|
/// The frame sizes `Runtime::on_frame` watchers asked about, as placed now;
/// true when one of them changed and ran its callback.
fn[H, A] Session::notify_frames(self : Session[H, A]) -> Bool {
  let rt = self.runtime
  if rt.reactive.frame_watch.length() == 0 {
    return false
  }
  let ids : Array[Int32] = []
  for id, _ in rt.reactive.frame_watch {
    ids.push(id)
  }
  let mut ran = false
  for id in ids {
    let mut found : Frame? = None
    for _, mw in self.mounted {
      if found is None {
        found = mw.placer.frames.get(id)
      }
    }
    match found {
      Some(f) => if rt.notify_frame(id, f.width, f.height) { ran = true }
      None => ()
    }
  }
  ran
}

///|
/// After a window was placed: let the `on_frame` watchers see their new sizes
/// and commit what they changed (a viewport-sized list mounts its rows).
/// Bounded, so a layout that never settles cannot spin.
fn[H : Host, A : App] Session::settle_frames(
  self : Session[H, A],
) -> Result[Bool, RunError] {
  match self.sync_overlays() {
    Ok(_) => ()
    Err(e) => return Err(e)
  }
  let mut rounds = 0
  while rounds < 8 && !self.finished {
    // Both must run: the watchers see the sizes, the floats follow them.
    let watched = self.notify_frames()
    let floated = self.place_floats()
    if !(watched || floated) {
      break
    }
    rounds = rounds + 1
    match self.flush_once() {
      Ok(true) => ()
      other => return other
    }
    match self.sync_overlays() {
      Ok(_) => ()
      Err(e) => return Err(e)
    }
  }
  Ok(!self.finished)
}

///|
fn[H : Host, A : App] Session::flush_once(
  self : Session[H, A],
) -> Result[Bool, RunError] {
  if self.finished {
    return Ok(false)
  }
  let host = self.host
  let runtime = self.runtime
  let out = match self.commit() {
    Ok(o) => o
    Err(e) => return self.fail(e)
  }
  let patches = out.patches
  let (commands, scrolls) = self.take_runtime_commands()
  patches.append(commands)
  if patches.length() > 0 && !host.apply(patches) {
    return self.fail(BatchRejected)
  }
  if runtime.take_quit() {
    self.finish()
    return Ok(false)
  }
  match self.relayout(out.relayouts) {
    Ok(_) => ()
    Err(e) => return self.fail(e)
  }
  if scrolls.length() > 0 && !host.apply(scrolls) {
    return self.fail(BatchRejected)
  }
  if self.closed_by_command.length() > 0 {
    return self.announce_closed()
  }
  Ok(true)
}

///|
/// Drain every event the host already has (`Host::try_next_event`, never
/// blocking), then `flush`, repeating while the flush's own batch produced
/// more events. This is one turn of an async runner: when it returns
/// `Ok(true)` nothing is pending and the caller may block.
pub fn[H : Host, A : App] Session::pump(
  self : Session[H, A],
) -> Result[Bool, RunError] {
  while !self.finished {
    let mut handled = false
    while !self.finished {
      match self.host.try_next_event() {
        Some(event) => {
          handled = true
          match self.handle_event(event) {
            Ok(true) => ()
            other => return other
          }
        }
        None => break
      }
    }
    match self.flush() {
      Ok(true) => ()
      other => return other
    }
    // Applying a batch can make the toolkit report new events synchronously
    // (focus, resize); drain those too so the caller may block afterwards.
    if !handled {
      break
    }
  }
  Ok(!self.finished)
}

///|
/// The declared shortcut of the active window (the primary window when none
/// is known) that the reported chord triggers.
fn[H, A] Session::find_shortcut(
  self : Session[H, A],
  key : String,
  mods : Int32,
) -> Int32? {
  let mw = match self.mounted.get(self.active_window) {
    Some(mw) => Some(mw)
    None => self.mounted.get(0)
  }
  match mw {
    Some(mw) =>
      match mw.win.shortcuts.search_by(fn(sc) { sc.matches(key, mods) }) {
        Some(i) => Some(mw.win.shortcuts[i].id)
        None => None
      }
    None => None
  }
}

///|
/// Whether node `id` shows a different look while it has keyboard focus.
fn[H, A] Session::has_focus_look(self : Session[H, A], id : Int32) -> Bool {
  match find_mounted(self.mounted, id) {
    Some((_, mw, path)) =>
      match find_in_path(mw.win.root, path) {
        Some(n) => n.ext.focus_style is Some(_)
        None => false
      }
    None => false
  }
}

///|
/// Hide the tooltips (the window was deactivated).
fn[H, A] Session::dismiss_tooltips(self : Session[H, A]) -> Unit {
  for r in self.runtime.reactive.overlays.copy() {
    if r.kind == overlay_tooltip && r.open {
      (r.on_close)()
    }
  }
}

///|
/// Route a key the host reported: `KeyDown` to the app for the focused node,
/// the node-scoped bindings of the focused node and its ancestors (the
/// innermost wins and consumes the key), Escape to the topmost overlay that
/// closes on it, and, unless a modal owns the keyboard, the window-scoped
/// bindings and declared shortcuts of the active window.
fn[H, A : App] Session::route_key(
  self : Session[H, A],
  key : String,
  mods : Int32,
) -> Unit {
  let rt = self.runtime
  let mut consumed = false
  if self.focused != 0 {
    let ev = KeyDown(self.focused, key, mods)
    rt.dispatch_handlers(ev)
    self.app.on_event(ev)
    match find_mounted(self.mounted, self.focused) {
      Some((_, _, path)) => {
        let mut i = path.length() - 1
        while i >= 0 && !consumed {
          match find_key_binding(rt.reactive.key_scopes, path[i], key, mods) {
            Some(f) => {
              consumed = true
              f()
            }
            None => ()
          }
          i = i - 1
        }
      }
      None => ()
    }
  }
  if !consumed && key == "Escape" && mods == 0 {
    match rt.top_overlay(fn(r) { r.close_on_escape }) {
      Some(r) => {
        consumed = true
        (r.on_close)()
      }
      None => ()
    }
  }
  if !consumed && self.trap_panel() == 0 {
    let win = if self.mounted.contains(self.active_window) {
      self.active_window
    } else {
      0
    }
    match find_key_binding(rt.reactive.window_keys, win, key, mods) {
      Some(f) => {
        consumed = true
        f()
      }
      None => ()
    }
    if !consumed {
      match self.find_shortcut(key, mods) {
        Some(id) => self.app.on_event(ShortcutActivated(id))
        None => ()
      }
    }
  }
}

///|
/// After a window moved or resized: tell the app (`WindowMoved`, then the
/// synthesized `WindowGeometry` with the position and content size the host
/// reports now) and commit what it changed.
fn[H : Host, A : App] Session::after_geometry(
  self : Session[H, A],
  win_id : Int32,
  moved : Event?,
) -> Result[Bool, RunError] {
  match moved {
    Some(ev) => {
      self.runtime.dispatch_handlers(ev)
      self.app.on_event(ev)
    }
    None => ()
  }
  let (x, y) = self.host.window_position(win_id)
  let (w, h) = if win_id == 0 {
    self.host.viewport()
  } else {
    self.host.window_viewport(win_id)
  }
  let ev = WindowGeometry(win_id, x, y, w, h)
  self.runtime.dispatch_handlers(ev)
  self.app.on_event(ev)
  match self.flush() {
    Ok(true) => Ok(true)
    other => other
  }
}

///|
/// Handle one host event exactly as `run` does: record host-side state,
/// call `App::on_event`, commit if the runtime is dirty, apply commands and
/// resolve close requests.
pub fn[H : Host, A : App] Session::handle_event(
  self : Session[H, A],
  event : Event,
) -> Result[Bool, RunError] {
  if self.finished {
    return Ok(false)
  }
  let host = self.host
  let app = self.app
  let runtime = self.runtime
  let mounted = self.mounted
  match event {
    Closed => {
      self.finish()
      return Ok(false)
    }
    Resized => {
      match mounted.get(0) {
        Some(mw) =>
          if !mw.placer.relayout_window(host, 0, mw.win.root) {
            return self.fail(PlacementRejected)
          }
        None => ()
      }
      return self.after_geometry(0, None)
    }
    WindowResized(win_id) => {
      match mounted.get(win_id) {
        Some(mw) =>
          if !mw.placer.relayout_window(host, win_id, mw.win.root) {
            return self.fail(PlacementRejected)
          }
        None => ()
      }
      return self.after_geometry(win_id, None)
    }
    WindowMoved(win_id, _, _) =>
      if win_id == 0 || mounted.contains(win_id) {
        return self.after_geometry(win_id, Some(event))
      }
    _ => {
      // The host already shows what the user did; record it so it is not
      // echoed back.
      match event {
        TextChanged(id, text) =>
          match window_of_element(mounted, id) {
            Some(win_id) =>
              match mounted.get(win_id) {
                Some(mw) =>
                  mw.win = { ..mw.win, root: with_text(mw.win.root, id, text), }
                None => ()
              }
            None => ()
          }
        Toggled(id, checked) =>
          match window_of_element(mounted, id) {
            Some(win_id) =>
              match mounted.get(win_id) {
                Some(mw) =>
                  mw.win = {
                    ..mw.win,
                    root: with_checked(mw.win.root, id, checked),
                  }
                None => ()
              }
            None => ()
          }
        OptionSelected(id, index) =>
          match window_of_element(mounted, id) {
            Some(win_id) =>
              match mounted.get(win_id) {
                Some(mw) =>
                  mw.win = {
                    ..mw.win,
                    root: with_selected(mw.win.root, id, index),
                  }
                None => ()
              }
            None => ()
          }
        ValueChanged(id, value) =>
          match window_of_element(mounted, id) {
            Some(win_id) =>
              match mounted.get(win_id) {
                Some(mw) =>
                  mw.win = {
                    ..mw.win,
                    root: with_value(mw.win.root, id, value),
                  }
                None => ()
              }
            None => ()
          }
        FocusChanged(id, gained) => {
          if gained {
            self.focused = id
            match window_of_element(mounted, id) {
              Some(win_id) => self.active_window = win_id
              None => ()
            }
          } else if self.focused == id {
            self.focused = 0
          }
          if self.has_focus_look(id) {
            if gained {
              runtime.track_pointer(id, pointer_focus, 0)
            } else {
              runtime.track_pointer(id, 0, pointer_focus)
            }
          }
        }
        Scrolled(id, x, y) => self.scroll_offsets[id] = (x, y)
        Activated(win_id, active) =>
          if active {
            self.active_window = win_id
          } else {
            self.dismiss_tooltips()
          }
        ThemeChanged(theme) => runtime.set_theme_value(theme)
        PointerEntered(id) =>
          if self.has_pointer_look(id) {
            runtime.track_pointer(id, pointer_hover, 0)
          }
        PointerExited(id) =>
          runtime.track_pointer(id, 0, pointer_hover | pointer_down)
        PointerDown(id) =>
          if self.has_pointer_look(id) {
            runtime.track_pointer(id, pointer_down, 0)
          }
        PointerUp(id) => runtime.track_pointer(id, 0, pointer_down)
        _ => ()
      }
      ignore(runtime.take_cancel_close())
      self.note_edit(event)
      runtime.dispatch_handlers(event)
      app.on_event(event)
      match event {
        KeyPressed(key, mods) => self.route_key(key, mods)
        FocusChanged(id, gained) => {
          let ev = if gained { Focused(id) } else { Blurred(id) }
          runtime.dispatch_handlers(ev)
          app.on_event(ev)
        }
        _ => ()
      }
      let close_cancelled = runtime.take_cancel_close()
      let out = match self.commit() {
        Ok(o) => o
        Err(e) => return self.fail(e)
      }
      let patches = out.patches
      let (commands, scrolls) = self.take_runtime_commands()
      patches.append(commands)
      // Tab and Shift+Tab move focus in tree order within the active window.
      match event {
        KeyPressed("Tab", mods) => {
          let trap = self.trap_panel()
          let target_win = if trap != 0 {
            match find_mounted(mounted, trap) {
              Some((_, mw, _)) => Some(mw)
              None => None
            }
          } else {
            match mounted.get(self.active_window) {
              Some(mw) => Some(mw)
              None => mounted.get(0)
            }
          }
          match target_win {
            Some(mw) => {
              let back = (mods & mod_shift) != 0
              let id = if trap != 0 {
                next_focus_within(mw.win.root, trap, self.focused, back)
              } else {
                next_focus(mw.win.root, self.focused, back)
              }
              if id != 0 {
                patches.push(Focus(id))
              }
            }
            None => ()
          }
        }
        FocusChanged(id, true) => {
          // A modal traps focus: bring back what left the panel.
          let trap = self.trap_panel()
          if trap != 0 {
            match find_mounted(mounted, trap) {
              Some((_, mw, _)) =>
                if !node_inside(mw, trap, id) {
                  let t = first_focus_within(mw.win.root, trap)
                  if t != 0 && t != id {
                    patches.push(Focus(t))
                  }
                }
              None => ()
            }
          }
        }
        _ => ()
      }
      let mut close_primary = false
      let mut closed_secondary : Int32 = 0
      match event {
        CloseRequested(win_id) =>
          if !close_cancelled {
            if win_id == 0 {
              close_primary = true
            } else if mounted.contains(win_id) {
              patches.push(CloseWindow(win_id))
              match mounted.get(win_id) {
                Some(mw) =>
                  if self.focused != 0 &&
                    tree_contains(mw.win.root, self.focused) {
                    self.focused = 0
                  }
                None => ()
              }
              mounted.remove(win_id)
              if self.active_window == win_id {
                self.active_window = 0
              }
              closed_secondary = win_id
            }
          }
        _ => ()
      }
      if patches.length() > 0 && !host.apply(patches) {
        return self.fail(BatchRejected)
      }
      if close_primary || runtime.take_quit() {
        self.finish()
        return Ok(false)
      }
      match self.relayout(out.relayouts) {
        Ok(_) => ()
        Err(e) => return self.fail(e)
      }
      if scrolls.length() > 0 && !host.apply(scrolls) {
        return self.fail(BatchRejected)
      }
      if closed_secondary != 0 {
        runtime.dispatch_handlers(WindowClosed(closed_secondary))
        app.on_event(WindowClosed(closed_secondary))
        return self.flush()
      }
      if self.closed_by_command.length() > 0 {
        return self.announce_closed()
      }
    }
  }
  self.settle_frames()
}

///|
/// Run `app` on `host` until the primary window closes or `Runtime::quit()` is
/// called.
///
/// The runner checks the protocol version, syncs the initial system theme,
/// mounts all initial windows, places them and then loops: a resize (or scale
/// change) re-places that window; any other event goes to the app, and if that
/// made its runtime dirty, the next window trees are validated, diffed and
/// applied as a single batch (together with any `Runtime` commands) before
/// changed frames are placed. `CloseRequested(win_id)` closes the window
/// unless `app.on_event` calls `Runtime::cancel_close()`. The host is always
/// closed before returning.
///
/// `run` blocks the calling thread in `Host::next_event`. Apps that need
/// async I/O run a `Session` from an async task instead (see
/// `docs/architecture.md`, "Async I/O").
pub fn[H : Host, A : App] run(host : H, app : A) -> Result[Unit, RunError] {
  let session = match Session::start(host, app) {
    Ok(session) => session
    Err(e) => return Err(e)
  }
  while !session.is_finished() {
    match session.handle_event(host.next_event()) {
      Ok(true) => ()
      Ok(false) => break
      Err(e) => return Err(e)
    }
  }
  session.finish()
  Ok(())
}
