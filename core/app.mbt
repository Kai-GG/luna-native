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
fn[H : Host] abort_run(host : H, error : RunError) -> Result[Unit, RunError] {
  host.close()
  Err(error)
}

///|
/// Run `app` on `host` until the host reports `Closed`.
///
/// The runner checks the protocol version, mounts the first view, places it
/// and then loops: a resize re-places the tree; any other event goes to the
/// app, and if that made its runtime dirty, one new view is validated,
/// diffed against the mounted tree and applied as a single batch. The host is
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
  if !relayout(host, tree) {
    return abort_run(host, PlacementRejected)
  }
  runtime.finish_commit()
  while true {
    let event = host.next_event()
    match event {
      Closed => break
      Resized =>
        if !relayout(host, tree) {
          return abort_run(host, PlacementRejected)
        }
      _ => {
        // The host already shows an edit; record it so it is not echoed back.
        match event {
          TextChanged(id, text) => tree = with_text(tree, id, text)
          _ => ()
        }
        app.on_event(event)
        if runtime.is_dirty() {
          let next = app.view()
          match validate(next) {
            Err(e) => return abort_run(host, InvalidTree(e))
            Ok(_) => ()
          }
          let patches = update(tree, next)
          if patches.length() > 0 && !host.apply(patches) {
            return abort_run(host, BatchRejected)
          }
          if changes_structure(patches) && !relayout(host, next) {
            return abort_run(host, PlacementRejected)
          }
          tree = next
          runtime.finish_commit()
        }
      }
    }
  }
  host.close()
  Ok(())
}
