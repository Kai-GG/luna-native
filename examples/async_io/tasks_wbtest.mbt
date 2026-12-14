///|
async test "file round trip returns what was written" {
  inspect(file_round_trip("abc ✓ 月"), content="abc ✓ 月")
}

///|
async test "loopback HTTP serves and fetches without internet" {
  let mut text = ""
  @async.with_task_group(async fn(group) { text = loopback_http(group, "hi") })
  inspect(text, content="hi")
}

///|
async test "the ticker ticks until cancelled and then cleans up" {
  let app = AsyncApp::new()
  @async.with_task_group(async fn(group) {
    group.spawn_bg(no_wait=true, async fn() { app.tick_forever(10, _ => ()) })
    @async.sleep(120)
  })
  assert_true(app.ticks() >= 3)
  assert_eq(app.status(), "timer task cancelled")
}

///|
async test "the selftest tasks finish and quit a session" {
  let host = @core.MemoryHost::new()
  let app = AsyncApp::new()
  let session = match @core.Session::start(host, app) {
    Ok(s) => s
    Err(_) => panic()
  }
  let ended : Ref[Bool] = Ref(false)
  @async.with_task_group(async fn(group) {
    app.tasks(selftest=true)(group)
    // A stand-in for the desktop runner: pump, then yield to the tasks.
    while !session.is_finished() {
      ignore(session.pump())
      @async.sleep(5)
    }
    ended.val = true
  })
  assert_true(ended.val)
  assert_true(host.is_closed())
  assert_true(app.selftest_passed())
  assert_eq(app.finish(Ok(()), selftest=true), ())
}
