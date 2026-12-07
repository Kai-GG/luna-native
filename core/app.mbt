///|
/// An application: a runtime, a pure view of its signals and an event
/// handler. The same implementation runs on every backend.
pub(open) trait App {
  /// The runtime its signals belong to.
  fn runtime(Self) -> Runtime
  /// The current element tree. Must be a pure read of the app's state.
  fn view(Self) -> Element
  /// Handle `Pressed` and `TextChanged`; set signals to request a commit.
  fn on_event(Self, Event) -> Unit = _
}

///|
impl App with fn on_event(_, _) {
  ()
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
/// Lays the mounted tree out for the host and sends only the frames that
/// changed. Text measurements are cached by kind, text and width (dropped
/// when the display scale changes), because asking the host crosses the FFI
/// and a native text engine is the slowest part of a layout.
priv struct Placer {
  frames : @hashmap.HashMap[Int32, Frame]
  cache : @hashmap.HashMap[String, (Int32, Int32)]
  mut scale : Int32
  mut measure_calls : Int32
}

///|
fn Placer::new() -> Placer {
  {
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
fn[H : Host] Placer::relayout(self : Placer, host : H, root : Element) -> Bool {
  let scale = host.scale_percent()
  if scale != self.scale {
    // A new scale invalidates metrics and every native frame.
    self.scale = scale
    self.cache.clear()
    self.frames.clear()
  }
  if self.cache.length() > 4096 {
    self.cache.clear()
  }
  let (width, height) = host.viewport()
  let frames = layout_with(root, width, height, fn(kind, text, max_width) {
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
fn[H : Host] abort_run(host : H, error : RunError) -> Result[Unit, RunError] {
  host.close()
  Err(error)
}

///|
/// Run `app` on `host` until the host reports `Closed`.
///
/// The runner checks the protocol version, mounts the first view, places it
/// and then loops: a resize (or scale change) re-places the tree; any other
/// event goes to the app, and if that made its runtime dirty, one new view is
/// validated, diffed against the mounted tree, applied as a single batch and
/// the tree is laid out again; only changed frames are sent to the host. The host is
/// always closed before returning. A rejected batch or placement ends the
/// run, because the host's state is then unknown.
pub fn[H : Host, A : App] run(host : H, app : A) -> Result[Unit, RunError] {
  if host.protocol_version() != protocol_version {
    return abort_run(host, ProtocolMismatch(host.protocol_version()))
  }
  let runtime = app.runtime()
  let mut tree = app.view()
  match validate(tree) {
    Err(e) => return abort_run(host, InvalidTree(e))
    Ok(_) => ()
  }
  if !host.apply(initial(tree)) {
    return abort_run(host, BatchRejected)
  }
  let placer = Placer::new()
  if !placer.relayout(host, tree) {
    return abort_run(host, PlacementRejected)
  }
  runtime.finish_commit()
  let mut focused : Int32 = 0
  let startup = runtime.take_commands()
  if startup.length() > 0 && !host.apply(startup) {
    return abort_run(host, BatchRejected)
  }
  while true {
    let event = host.next_event()
    match event {
      Closed => break
      Resized =>
        if !placer.relayout(host, tree) {
          return abort_run(host, PlacementRejected)
        }
      _ => {
        // The host already shows what the user did; record it so it is not
        // echoed back.
        match event {
          TextChanged(id, text) => tree = with_text(tree, id, text)
          Toggled(id, checked) => tree = with_checked(tree, id, checked)
          FocusChanged(id, gained) =>
            if gained {
              focused = id
            } else if focused == id {
              focused = 0
            }
          _ => ()
        }
        app.on_event(event)
        let mut patches : Array[Patch] = []
        if runtime.is_dirty() {
          let next = app.view()
          match validate(next) {
            Err(e) => return abort_run(host, InvalidTree(e))
            Ok(_) => ()
          }
          patches = update(tree, next)
          tree = next
          runtime.finish_commit()
        }
        let relayout_needed = patches.length() > 0
        patches.append(runtime.take_commands())
        // Tab and Shift+Tab move focus in tree order, the same on every host.
        match event {
          KeyPressed("Tab", mods) => {
            let id = next_focus(tree, focused, (mods & mod_shift) != 0)
            if id != 0 {
              patches.push(Focus(id))
            }
          }
          _ => ()
        }
        if patches.length() > 0 && !host.apply(patches) {
          return abort_run(host, BatchRejected)
        }
        // Text changes can change a measured size, so any batch re-places.
        if relayout_needed && !placer.relayout(host, tree) {
          return abort_run(host, PlacementRejected)
        }
      }
    }
  }
  host.close()
  Ok(())
}
