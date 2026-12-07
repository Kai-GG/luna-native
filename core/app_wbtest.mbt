///|
/// A two-signal app that proves one event is one commit.
struct Probe {
  runtime : Runtime
  a : Signal[Int32]
  b : Signal[Int32]
  t : Signal[String]
  views : Array[Int32]
}

///|
fn Probe::new() -> Probe {
  let runtime = Runtime::new()
  {
    runtime,
    a: Signal::new(runtime, 0),
    b: Signal::new(runtime, 0),
    t: Signal::new(runtime, ""),
    views: [],
  }
}

///|
impl App for Probe with fn runtime(self) {
  self.runtime
}

///|
impl App for Probe with fn view(self) {
  self.views.push(0)
  column(1, [
    label(2, "a=\{self.a.get()}", size=20),
    label(3, "b=\{self.b.get()}", size=20),
    input(4, self.t.get(), size=20),
  ])
}

///|
impl App for Probe with fn on_event(self, event) {
  match event {
    Pressed(1) => {
      self.a.update(fn(n) { n + 1 })
      self.b.update(fn(n) { n + 10 })
    }
    Pressed(2) => self.a.set(self.a.get())
    TextChanged(4, text) => {
      self.t.set(text)
      self.a.set(text.length())
    }
    _ => ()
  }
}

///|
test "signals mark the runtime dirty only on change" {
  let rt = Runtime::new()
  let s = Signal::new(rt, 1)
  assert_false(rt.is_dirty())
  s.set(1)
  assert_false(rt.is_dirty())
  s.set(2)
  assert_true(rt.is_dirty())
  assert_eq(s.get(), 2)
  rt.finish_commit()
  assert_false(rt.is_dirty())
  s.update(fn(n) { n * 3 })
  assert_eq(s.get(), 6)
  assert_true(rt.is_dirty())
}

///|
test "run mounts, commits once per event and closes" {
  let host = MemoryHost::new()
  host.push_event(Pressed(1))
  host.push_event(Pressed(2)) // handler sets an equal value: no commit
  host.push_event(Pressed(99)) // unknown: no commit
  host.push_event(Pressed(1))
  let app = Probe::new()
  assert_eq(run(host, app), Ok(()))
  assert_true(host.is_closed())
  assert_eq(host.batches.length(), 3)
  assert_eq(host.batches[1], [SetText(2, "a=1"), SetText(3, "b=10")])
  assert_eq(host.batches[2], [SetText(2, "a=2"), SetText(3, "b=20")])
  assert_eq(app.runtime.commit_count(), 3)
  assert_eq(app.views.length(), 3)
  assert_eq(host.text_of(2), Some("a=2"))
  assert_eq(host.node_count(), 4)
}

///|
test "resize re-places without patching" {
  let host = MemoryHost::new(width=100, height=100)
  host.push_resize(200, 300)
  assert_eq(run(host, Probe::new()), Ok(()))
  assert_eq(host.batches.length(), 1)
  assert_eq(host.placements.length(), 2)
  assert_eq(
    host.frame_of(1),
    Some({ id: 1, x: 0, y: 0, width: 200, height: 300, }),
  )
}

///|
test "an echoed edit does not send SetText back" {
  let host = MemoryHost::new()
  host.type_text(4, "abc")
  assert_eq(run(host, Probe::new()), Ok(()))
  // Only the label depending on the edit changes; the input is not rewritten.
  assert_eq(host.batches.length(), 2)
  assert_eq(host.batches[1], [SetText(2, "a=3")])
  assert_eq(host.text_of(4), Some("abc"))
}

///|
test "a rejected batch closes the host and reports the error" {
  let host = MemoryHost::new()
  host.reject_batch_at(2)
  host.push_event(Pressed(1))
  host.push_event(Pressed(1))
  assert_eq(run(host, Probe::new()), Err(BatchRejected))
  assert_true(host.is_closed())
}

///|
test "a rejected placement closes the host and reports the error" {
  let host = MemoryHost::new()
  host.reject_placement_at(2)
  host.push_resize(50, 50)
  host.push_event(Pressed(1))
  assert_eq(run(host, Probe::new()), Err(PlacementRejected))
  assert_true(host.is_closed())
}

///|
test "a host speaking another protocol version is refused" {
  let host = MemoryHost::new()
  host.set_protocol_version(2)
  assert_eq(run(host, Probe::new()), Err(ProtocolMismatch(2)))
  assert_true(host.is_closed())
  assert_eq(host.batches.length(), 0)
}

///|
struct Broken {
  runtime : Runtime
}

///|
impl App for Broken with fn runtime(self) {
  self.runtime
}

///|
impl App for Broken with fn view(_) {
  column(1, [label(2, "x"), label(2, "y")])
}

///|
test "an invalid tree is refused before the host sees it" {
  let host = MemoryHost::new()
  let app : Broken = { runtime: Runtime::new(), }
  assert_eq(run(host, app), Err(InvalidTree(DuplicateId(2))))
  assert_true(host.is_closed())
  assert_eq(host.batches.length(), 0)
}

///|
test "legacy event codes map to typed events" {
  assert_eq(event_from_id(0), Closed)
  assert_eq(event_from_id(-1), Resized)
  assert_eq(event_from_id(42), Pressed(42))
}
