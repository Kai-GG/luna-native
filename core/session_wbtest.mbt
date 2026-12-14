///|
fn start_probe(host : MemoryHost) -> (Session[MemoryHost, Probe], Probe) {
  let app = Probe::new()
  match Session::start(host, app) {
    Ok(session) => (session, app)
    Err(_) => panic()
  }
}

///|
test "session pump drains available events and commits once per event" {
  let host = MemoryHost::new()
  host.push_event(Pressed(1))
  host.push_event(Pressed(1))
  let (session, app) = start_probe(host)
  assert_eq(session.pump(), Ok(true))
  assert_eq(app.a.get(), 2)
  assert_eq(host.batches.length(), 3)
  // Nothing left: pump neither blocks nor commits.
  assert_eq(session.pump(), Ok(true))
  assert_eq(host.batches.length(), 3)
  assert_false(session.is_finished())
  assert_false(host.is_closed())
}

///|
test "session flush commits state changed outside an event" {
  let host = MemoryHost::new()
  let (session, app) = start_probe(host)
  assert_eq(host.batches.length(), 1)
  // An async task on the UI thread sets a signal between host events.
  app.a.set(41)
  assert_true(app.runtime.is_dirty())
  assert_eq(session.flush(), Ok(true))
  assert_false(app.runtime.is_dirty())
  assert_eq(host.batches.length(), 2)
  assert_eq(host.batches[1], [SetText(2, "a=41")])
  assert_eq(host.text_of(2), Some("a=41"))
  // Idempotent when clean.
  assert_eq(session.flush(), Ok(true))
  assert_eq(host.batches.length(), 2)
}

///|
test "session flush applies queued runtime commands and relayouts" {
  let host = MemoryHost::new()
  let (session, app) = start_probe(host)
  app.runtime.focus(4)
  assert_eq(session.flush(), Ok(true))
  assert_eq(host.batches.length(), 2)
  assert_eq(host.batches[1], [Focus(4)])
}

///|
test "quit requested by a task ends the session on flush" {
  let host = MemoryHost::new()
  let (session, app) = start_probe(host)
  app.runtime.quit()
  assert_eq(session.flush(), Ok(false))
  assert_true(session.is_finished())
  assert_true(host.is_closed())
  // A finished session ignores further input.
  assert_eq(session.handle_event(Pressed(1)), Ok(false))
  assert_eq(session.flush(), Ok(false))
  assert_eq(session.pump(), Ok(false))
}

///|
test "session ends when the host reports Closed or the primary window closes" {
  let host = MemoryHost::new()
  host.push_event(CloseRequested(0))
  host.push_event(Pressed(1))
  let (session, app) = start_probe(host)
  assert_eq(session.pump(), Ok(false))
  assert_true(host.is_closed())
  // The event after the close was never delivered to the app.
  assert_eq(app.a.get(), 0)
  let host2 = MemoryHost::new()
  let (session2, _) = start_probe(host2)
  assert_eq(session2.handle_event(Closed), Ok(false))
  assert_true(host2.is_closed())
}

///|
test "session reports host rejection and closes the host" {
  let host = MemoryHost::new()
  host.reject_batch_at(2)
  let (session, app) = start_probe(host)
  app.a.set(7)
  assert_eq(session.flush(), Err(BatchRejected))
  assert_true(host.is_closed())
}

///|
test "wake hook fires once per clean to dirty transition" {
  let rt = Runtime::new()
  let s = Signal::new(rt, 0)
  let wakes : Ref[Int32] = Ref(0)
  rt.on_wake(Some(fn() { wakes.val += 1 }))
  s.set(0) // unchanged: no wake
  assert_eq(wakes.val, 0)
  s.set(1)
  s.set(2) // already dirty: no second wake
  assert_eq(wakes.val, 1)
  rt.finish_commit()
  s.set(3)
  assert_eq(wakes.val, 2)
  rt.finish_commit()
  rt.request_commit()
  assert_eq(wakes.val, 3)
  assert_true(rt.is_dirty())
  rt.finish_commit()
  rt.focus(1)
  assert_eq(wakes.val, 4)
  rt.quit()
  assert_eq(wakes.val, 5)
  rt.on_wake(None)
  s.set(4)
  assert_eq(wakes.val, 5)
}

///|
test "a wake hook can drive a commit loop without any host event" {
  let host = MemoryHost::new()
  let (session, app) = start_probe(host)
  let woken : Ref[Bool] = Ref(false)
  session.runtime().on_wake(Some(fn() { woken.val = true }))
  app.b.set(5)
  assert_true(woken.val)
  woken.val = false
  assert_eq(session.pump(), Ok(true))
  assert_eq(host.text_of(3), Some("b=5"))
  assert_false(woken.val)
}

///|
test "memory host try_next_event never blocks" {
  let host = MemoryHost::new()
  assert_eq(Host::try_next_event(host), None)
  host.push_event(Pressed(3))
  assert_eq(Host::try_next_event(host), Some(Pressed(3)))
  assert_eq(Host::try_next_event(host), None)
}
