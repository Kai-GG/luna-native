///|
struct TestHost {
  events : Array[Int32]
  batches : Array[Array[Patch]]
  mut closed : Bool
  fail_at : Int32
  fail_place_at : Int32
  frames : Array[Array[Frame]]
  mut width : Int32
  mut height : Int32
}

///|
impl Host for TestHost with fn apply(self, patches) {
  self.batches.push(patches)
  self.batches.length() != self.fail_at
}

///|
impl Host for TestHost with fn next_event(self) {
  if self.events.length() == 0 {
    Closed
  } else {
    let event = self.events.remove(0)
    if event == -1 {
      self.width = 200
      self.height = 120
    }
    event_from_id(event)
  }
}

///|
impl Host for TestHost with fn close(self) {
  self.closed = true
}

///|
impl Host for TestHost with fn viewport(self) {
  (self.width, self.height)
}

///|
impl Host for TestHost with fn place(self, frames) {
  self.frames.push(frames)
  self.frames.length() != self.fail_place_at
}

///|
test "host loop routes events and closes" {
  let host = {
    events: [-1, 3, 2, 3],
    batches: [],
    closed: false,
    fail_at: 0,
    fail_place_at: 0,
    frames: [],
    width: 100,
    height: 100,
  }
  assert_true(run_counter(host))
  assert_true(host.closed)
  assert_eq(host.batches[1], [SetText(2, "Count: 1")])
  assert_eq(host.batches[2], [])
  assert_eq(host.batches[3], [SetText(2, "Count: 2")])
  assert_eq(host.frames.length(), 5)
  assert_eq(host.frames[1][1], { id: 2, x: 0, y: 0, width: 200, height: 56, })
}

///|
test "host closes when an update fails" {
  let host = {
    events: [3, 3],
    batches: [],
    closed: false,
    fail_at: 2,
    fail_place_at: 0,
    frames: [],
    width: 100,
    height: 100,
  }
  assert_false(run_counter(host))
  assert_true(host.closed)
  assert_eq(host.events.length(), 1)
}

///|
test "host closes when resize placement fails" {
  let host = {
    events: [-1, 3],
    batches: [],
    closed: false,
    fail_at: 0,
    fail_place_at: 2,
    frames: [],
    width: 100,
    height: 100,
  }
  assert_false(run_counter(host))
  assert_true(host.closed)
  assert_eq(host.events.length(), 1)
}

///|
test "legacy event codes map to typed events" {
  assert_eq(event_from_id(0), Closed)
  assert_eq(event_from_id(-1), Resized)
  assert_eq(event_from_id(42), Pressed(42))
}
