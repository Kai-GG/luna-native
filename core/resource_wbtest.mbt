///|
priv struct FakeRequests {
  started : Array[(Int32, Completer[String])]
  cancelled : Array[Int32]
}

///|
fn make_fake(
  rt : Runtime,
  source : () -> Int32,
) -> (Resource[String], FakeRequests) {
  let fake : FakeRequests = { started: [], cancelled: [], }
  let res = rt.create_resource(source, fn(s, c) {
    fake.started.push((s, c))
    fn() { fake.cancelled.push(s) }
  })
  (res, fake)
}

///|
test "resource starts a request, tracks loading/value/error" {
  let rt = Runtime::new()
  let id = Signal::new(rt, 1)
  let (res, fake) = make_fake(rt, fn() { id.get() })
  assert_eq(fake.started.length(), 1)
  assert_true(res.loading())
  assert_eq(res.value(), None)
  let (s, c) = fake.started[0]
  assert_eq(s, 1)
  c.resolve("one")
  assert_false(res.loading())
  assert_eq(res.value(), Some("one"))
  assert_eq(res.error(), None)
  // A failing request keeps the previous value.
  id.set(2)
  assert_true(res.loading())
  assert_eq(res.value(), Some("one"))
  let (_, c2) = fake.started[1]
  c2.reject("boom")
  assert_false(res.loading())
  assert_eq(res.error(), Some("boom"))
  assert_eq(res.value(), Some("one"))
  // The next request clears the error.
  res.refetch()
  assert_eq(fake.started.length(), 3)
  assert_eq(res.error(), None)
  assert_true(res.loading())
}

///|
test "resource cancels the stale request when the source changes" {
  let rt = Runtime::new()
  let id = Signal::new(rt, 1)
  let (res, fake) = make_fake(rt, fn() { id.get() })
  let (_, first) = fake.started[0]
  id.set(2)
  id.set(3)
  assert_eq(fake.started.length(), 3)
  // Each superseded request was cancelled, in order.
  assert_eq(fake.cancelled, [1, 2])
  assert_eq(res.cancelled_count(), 2)
  assert_false(first.is_current())
  // A late result of a cancelled request is ignored (race condition).
  first.resolve("stale one")
  let (_, second) = fake.started[1]
  second.resolve("stale two")
  assert_eq(res.value(), None)
  assert_true(res.loading())
  let (_, third) = fake.started[2]
  third.resolve("three")
  assert_eq(res.value(), Some("three"))
  assert_false(res.loading())
  // Resolving it again later changes nothing but is not a "stale" write.
  assert_eq(res.started_count(), 3)
}

///|
test "resource ignores a source that recomputes to an equal value" {
  let rt = Runtime::new()
  let n = Signal::new(rt, 1)
  let (_, fake) = make_fake(rt, fn() { n.get() / 10 })
  n.set(2)
  n.set(9)
  assert_eq(fake.started.length(), 1)
  n.set(10)
  assert_eq(fake.started.length(), 2)
}

///|
test "disposing the owner cancels the request and late results are dropped" {
  let rt = Runtime::new()
  let id = Signal::new(rt, 7)
  let box : Ref[(Resource[String], FakeRequests)?] = Ref(None)
  let dispose = rt.create_root(fn(_) {
    box.val = Some(make_fake(rt, fn() { id.get() }))
  })
  let (res, fake) = box.val.unwrap()
  assert_true(res.loading())
  dispose()
  assert_eq(fake.cancelled, [7])
  let (_, c) = fake.started[0]
  assert_false(c.is_current())
  c.resolve("too late")
  assert_eq(res.value(), None)
  // Changing the source after disposal starts nothing.
  id.set(8)
  assert_eq(fake.started.length(), 1)
  assert_eq(id.observer_count(), 0)
}

///|
test "a finished request is not cancelled when the source changes" {
  let rt = Runtime::new()
  let id = Signal::new(rt, 1)
  let (res, fake) = make_fake(rt, fn() { id.get() })
  let (_, c) = fake.started[0]
  c.resolve("done")
  id.set(2)
  // The cancel callback still runs (idempotent for the request) but it is
  // not counted as an abandoned request.
  assert_eq(res.cancelled_count(), 0)
  assert_eq(res.started_count(), 2)
}

///|
test "resource signals drive effects at fine grain" {
  let rt = Runtime::new()
  let id = Signal::new(rt, 1)
  let (res, fake) = make_fake(rt, fn() { id.get() })
  let log : Array[String] = []
  let _ = Effect::new(rt, fn() {
    log.push(
      "loading=\{res.loading()} value=\{res.value().unwrap_or("-")} error=\{res.error().unwrap_or("-")}",
    )
  })
  let (_, c) = fake.started[0]
  c.resolve("x")
  // One batch: a single effect run for the whole outcome.
  assert_eq(log, [
    "loading=true value=- error=-", "loading=false value=x error=-",
  ])
}
