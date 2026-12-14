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
) -> (Int32, Int32) {
  let key = "\{kind}|\{max_width}|\{text}"
  match self.cache.get(key) {
    Some(size) => size
    None => {
      self.measure_calls = self.measure_calls + 1
      let size = host.measure(kind, text, max_width)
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
  let frames = self.session.compute(root, width, height, fn(
    kind,
    text,
    max_width,
  ) {
    // Text that fits on one line measures the same at any width that holds
    // it, so a resize reuses the unconstrained measurement.
    let (nw, nh) = self.measure_cached(host, kind, text, 0)
    // Only labels wrap; other controls have one size at any width.
    if max_width <= 0 || nw <= max_width || kind != kind_label {
      (nw, nh)
    } else {
      self.measure_cached(host, kind, text, max_width)
    }
  })
  let changed : Array[Frame] = []
  let next : @hashmap.HashMap[Int32, Frame] = @hashmap.HashMap([])
  for f in frames {
    next[f.id] = f
    match self.frames.get(f.id) {
      Some(old) if old == f => ()
      _ => changed.push(f)
    }
  }
  self.frames.clear()
  for id, f in next {
    self.frames[id] = f
  }
  changed.length() == 0 || host.place(changed)
}

///|
priv struct MountedWindow {
  mut win : Window
  placer : Placer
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
    old.style != next.style ||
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
        creates.append(initial_window(nw.id, nw.root))
        mounted[nw.id] = { win: nw, placer: Placer::new(), }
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
        let diff = update_window(nw.id, mw.win.root, nw.root)
        for p in diff {
          match p {
            Remove(_) => removes.push(p)
            _ => creates.push(p)
          }
        }
        if diff.length() > 0 ||
          menus_changed ||
          styles_changed(mw.win.root, nw.root) {
          relayout_ids.push(nw.id)
        }
        mw.win = nw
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
  let initial_windows = app.windows()
  match validate_windows(initial_windows) {
    Err(e) => return abort_with(host, InvalidTree(e))
    Ok(_) => ()
  }
  let init_patches : Array[Patch] = []
  let mounted : @hashmap.HashMap[Int32, MountedWindow] = @hashmap.HashMap([])
  for w in initial_windows {
    if w.id > 0 {
      init_patches.push(OpenWindow(w.id, w.title, w.width, w.height))
    } else if w.title != "Luna Native" {
      init_patches.push(SetTitle(0, w.title))
    }
    match w.icon {
      Some(ic) => init_patches.push(SetIcon(w.id, ic.width, ic.height, ic.rgba))
      None => ()
    }
    if w.menus.length() > 0 {
      init_patches.push(SetMenu(w.id, w.menus))
    }
    init_patches.append(initial_window(w.id, w.root))
    mounted[w.id] = { win: w, placer: Placer::new(), }
  }
  if !host.apply(init_patches) {
    return abort_with(host, BatchRejected)
  }
  for w in initial_windows {
    match mounted.get(w.id) {
      Some(mw) =>
        if !mw.placer.relayout_window(host, w.id, mw.win.root) {
          return abort_with(host, PlacementRejected)
        }
      None => ()
    }
  }
  runtime.finish_commit()
  let session : Session[H, A] = {
    host,
    app,
    runtime,
    mounted,
    focused: 0,
    active_window: 0,
    finished: false,
  }
  let startup = runtime.take_commands()
  if startup.length() > 0 && !host.apply(startup) {
    return abort_with(host, BatchRejected)
  }
  if runtime.take_quit() {
    session.finish()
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
  }
}

///|
/// Apply whatever changed outside an event handler: if the runtime is dirty
/// the window trees are validated, diffed and applied as one batch together
/// with queued `Runtime` commands, changed frames are placed, and a pending
/// `Runtime::quit()` ends the session. Cheap when nothing is pending. Call it
/// after code running on the UI thread (an async task, a timer) set signals.
pub fn[H : Host, A : App] Session::flush(
  self : Session[H, A],
) -> Result[Bool, RunError] {
  if self.finished {
    return Ok(false)
  }
  let host = self.host
  let runtime = self.runtime
  let mut patches : Array[Patch] = []
  let mut relayout_ids : Array[Int32] = []
  if runtime.is_dirty() {
    let next_windows = self.app.windows()
    match validate_windows(next_windows) {
      Err(e) => return abort_with(host, InvalidTree(e))
      Ok(_) => ()
    }
    let (diff_patches, dirty_wins) = commit_windows(self.mounted, next_windows)
    patches = diff_patches
    relayout_ids = dirty_wins
    runtime.finish_commit()
  }
  patches.append(runtime.take_commands())
  if patches.length() > 0 && !host.apply(patches) {
    return abort_with(host, BatchRejected)
  }
  if runtime.take_quit() {
    self.finish()
    return Ok(false)
  }
  for win_id in relayout_ids {
    match self.mounted.get(win_id) {
      Some(mw) =>
        if !mw.placer.relayout_window(host, win_id, mw.win.root) {
          return abort_with(host, PlacementRejected)
        }
      None => ()
    }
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
    Resized =>
      match mounted.get(0) {
        Some(mw) =>
          if !mw.placer.relayout_window(host, 0, mw.win.root) {
            return abort_with(host, PlacementRejected)
          }
        None => ()
      }
    WindowResized(win_id) =>
      match mounted.get(win_id) {
        Some(mw) =>
          if !mw.placer.relayout_window(host, win_id, mw.win.root) {
            return abort_with(host, PlacementRejected)
          }
        None => ()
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
        FocusChanged(id, gained) =>
          if gained {
            self.focused = id
            match window_of_element(mounted, id) {
              Some(win_id) => self.active_window = win_id
              None => ()
            }
          } else if self.focused == id {
            self.focused = 0
          }
        Activated(win_id, active) => if active { self.active_window = win_id }
        ThemeChanged(theme) => runtime.set_theme_value(theme)
        _ => ()
      }
      ignore(runtime.take_cancel_close())
      app.on_event(event)
      let close_cancelled = runtime.take_cancel_close()
      let mut patches : Array[Patch] = []
      let mut relayout_ids : Array[Int32] = []
      if runtime.is_dirty() {
        let next_windows = app.windows()
        match validate_windows(next_windows) {
          Err(e) => return abort_with(host, InvalidTree(e))
          Ok(_) => ()
        }
        let (diff_patches, dirty_wins) = commit_windows(mounted, next_windows)
        patches = diff_patches
        relayout_ids = dirty_wins
        runtime.finish_commit()
      }
      patches.append(runtime.take_commands())
      // Tab and Shift+Tab move focus in tree order within the active window.
      match event {
        KeyPressed("Tab", mods) => {
          let target_win = match mounted.get(self.active_window) {
            Some(mw) => Some(mw)
            None => mounted.get(0)
          }
          match target_win {
            Some(mw) => {
              let id = next_focus(
                mw.win.root,
                self.focused,
                (mods & mod_shift) != 0,
              )
              if id != 0 {
                patches.push(Focus(id))
              }
            }
            None => ()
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
        return abort_with(host, BatchRejected)
      }
      if close_primary || runtime.take_quit() {
        self.finish()
        return Ok(false)
      }
      for win_id in relayout_ids {
        match mounted.get(win_id) {
          Some(mw) =>
            if !mw.placer.relayout_window(host, win_id, mw.win.root) {
              return abort_with(host, PlacementRejected)
            }
          None => ()
        }
      }
      if closed_secondary != 0 {
        app.on_event(WindowClosed(closed_secondary))
        return self.flush()
      }
    }
  }
  Ok(true)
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
