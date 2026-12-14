///|
/// Raised by a backend's `ExternalEventLoop::poll` when the native event
/// loop reports a failure (the negative `Shim::poll` result).
pub suberror LoopError {
  PollFailed(Int32)
}

///|
/// Raised by a backend's `run_app` when the toolkit or display is missing.
pub(all) suberror HostUnavailable {
  HostUnavailable(String)
}

///|
/// The bridge between the native loop and the async task that drives the
/// app (`run_async`).
///
/// A backend's `ExternalEventLoop::poll` calls `after_poll` once the native
/// loop was pumped; the runner task sleeps in `wait` and is woken by it, and
/// also by `Runtime::on_wake` when an async task changed app state. All of
/// it runs on the UI thread, so a plain flag plus a `Cond` is enough: the
/// flag makes a notification that arrives before `wait` is entered
/// (`Cond::signal` forgets it) stick.
pub struct LoopSignal {
  priv cond : @async.Cond
  priv mut pending : Bool
}

///|
pub fn LoopSignal::new() -> LoopSignal {
  { cond: @async.Cond(), pending: false, }
}

///|
/// Wake the runner (UI thread only).
pub fn LoopSignal::notify(self : LoopSignal) -> Unit {
  self.pending = true
  self.cond.signal()
}

///|
/// Wait until `notify` was called since the last `wait` returned.
pub async fn LoopSignal::wait(self : LoopSignal) -> Unit {
  while !self.pending {
    self.cond.wait()
  }
  self.pending = false
}

///|
/// Forget a notification that was already served (used by the runner before
/// each pump, which commits everything pending).
pub fn LoopSignal::clear(self : LoopSignal) -> Unit {
  self.pending = false
}

///|
/// Whether a notification is waiting to be consumed by `wait`.
pub fn LoopSignal::is_pending(self : LoopSignal) -> Bool {
  self.pending
}

///|
/// What a backend's `poll` does with the native result: raise on failure,
/// notify the runner when native events are ready.
pub fn LoopSignal::after_poll(self : LoopSignal, ready : Int32) -> Unit raise {
  if ready < 0 {
    raise PollFailed(ready)
  }
  if ready > 0 {
    self.notify()
  }
}

///|
/// Run `app` on `host` (a `NativeHost`, or any `@core.Host` that implements
/// `try_next_event`) as an async task, on the UI thread, next to every
/// other task of `moonbitlang/core/async`.
///
/// This is `@core.run` turned inside out: instead of blocking in
/// `next_event`, the task sleeps on `signal`. The external event loop the
/// backend registered with `@async.set_external_event_loop` pumps the OS
/// events from inside the async scheduler (`poll`); events and state changes
/// made by other tasks wake this task, which then commits them
/// (`Session::pump`). So timers, files, sockets and processes make progress
/// while the window stays responsive, and no MoonBit code runs off the UI
/// thread.
///
/// `tasks` runs as a background task of the app's task group and may spawn
/// more tasks into that group. They are cancelled, running their `defer`
/// blocks, as soon as the app ends (last window closed, `Runtime::quit()`
/// or an error). Tasks mutate the app through its `Signal`s (or
/// `Runtime::request_commit()`); the commit follows on this task's next turn.
///
/// Returns like `@core.run`; an error raised by a task is raised after all
/// tasks were cancelled. The host is closed in every case.
pub async fn[H : @core.Host, A : @core.App] run_async(
  host : H,
  app : A,
  signal : LoopSignal,
  tasks~ : async (@async.TaskGroup) -> Unit = fn(_) { () },
) -> Result[Unit, @core.RunError] {
  let session = match @core.Session::start(host, app) {
    Ok(session) => session
    Err(e) => return Err(e)
  }
  let runtime = session.runtime()
  defer {
    runtime.on_wake(None)
    session.finish()
  }
  if session.is_finished() {
    return Ok(())
  }
  runtime.on_wake(Some(fn() { signal.notify() }))
  let outcome : Ref[Result[Unit, @core.RunError]] = Ref(Ok(()))
  @async.with_task_group(async fn(group) {
    group.spawn_bg(no_wait=true, async fn() { tasks(group) })
    while true {
      signal.clear()
      match session.pump() {
        Ok(true) => ()
        Ok(false) => break
        Err(e) => {
          outcome.val = Err(e)
          break
        }
      }
      signal.wait()
    }
    // End of the app: cancel every remaining task of the group.
    group.return_immediately()
  })
  outcome.val
}
