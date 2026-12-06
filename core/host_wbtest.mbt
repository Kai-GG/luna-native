///|
struct TestHost {
  events : Array[Int32]
  batches : Array[Array[Patch]]
  mut closed : Bool
  fail_at : Int32
}

///|
impl Host for TestHost with fn apply(self, patches) {
  self.batches.push(patches)
  self.batches.length() != self.fail_at
}

///|
impl Host for TestHost with fn next_event(self) {
  if self.events.length() == 0 {
    0
  } else {
    self.events.remove(0)
  }
}

///|
impl Host for TestHost with fn close(self) {
  self.closed = true
}

///|
test "host loop routes events and closes" {
  let host = { events: [3, 2, 3], batches: [], closed: false, fail_at: 0, }
  assert_true(run_counter(host))
  assert_true(host.closed)
  assert_eq(host.batches[1], [SetText(2, "Count: 1")])
  assert_eq(host.batches[2], [])
  assert_eq(host.batches[3], [SetText(2, "Count: 2")])
}

///|
test "host closes when an update fails" {
  let host = { events: [3, 3], batches: [], closed: false, fail_at: 2, }
  assert_false(run_counter(host))
  assert_true(host.closed)
  assert_eq(host.events.length(), 1)
}
