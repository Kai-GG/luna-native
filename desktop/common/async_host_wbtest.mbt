///|
priv struct TestApp {
  runtime : @core.Runtime
  n : @core.Signal[Int32]
  clicks : @core.Signal[Int32]
}

///|
fn TestApp::new() -> TestApp {
  let runtime = @core.Runtime::new()
  {
    runtime,
    n: @core.Signal::new(runtime, 0),
    clicks: @core.Signal::new(runtime, 0),
  }
}

///|
impl @core.App for TestApp with fn runtime(self) {
  self.runtime
}

///|
impl @core.App for TestApp with fn view(self) {
  @core.column(1, [
    @core.label(2, "n=\{self.n.get()}"),
    @core.button(3, "go"),
    @core.label(4, "clicks=\{self.clicks.get()}"),
  ])
}

///|
impl @core.App for TestApp with fn on_event(self, event) {
  match event {
    @core.Pressed(3) => self.clicks.update(fn(c) { c + 1 })
    _ => ()
  }
}

///|
async test "a notification before wait is not lost" {
  let signal = LoopSignal::new()
  signal.notify()
  signal.notify()
  assert_true(signal.is_pending())
  @async.with_timeout(1000, () => signal.wait())
  assert_false(signal.is_pending())
}

///|
async test "wait blocks until notified, clear forgets" {
  let signal = LoopSignal::new()
  signal.notify()
  signal.clear()
  assert_eq(@async.with_timeout_opt(50, () => signal.wait()), None)
  let woke : Ref[Bool] = Ref(false)
  @async.with_task_group(async fn(group) {
    group.spawn_bg(async fn() {
      signal.wait()
      woke.val = true
    })
    @async.sleep(20)
    assert_false(woke.val)
    signal.notify()
    @async.sleep(20)
    assert_true(woke.val)
  })
}

///|
test "after_poll notifies on ready and raises on failure" {
  let signal = LoopSignal::new()
  signal.after_poll(0)
  assert_false(signal.is_pending())
  signal.after_poll(1)
  assert_true(signal.is_pending())
  let failed = try {
    signal.after_poll(-1)
    false
  } catch {
    PollFailed(-1) => true
    _ => false
  }
  assert_true(failed)
}

///|
async test "run_async commits state set by tasks without any host event" {
  let host = @core.MemoryHost::new()
  let app = TestApp::new()
  let signal = LoopSignal::new()
  let result = run_async(host, app, signal, tasks=fn(group) {
    group.spawn_bg(no_wait=true, async fn() {
      for i in 1..<=3 {
        @async.sleep(10)
        app.n.set(i)
      }
      @async.sleep(30)
      app.runtime.quit()
    })
  })
  assert_eq(result, Ok(()))
  assert_true(host.is_closed())
  assert_eq(host.text_of(2), Some("n=3"))
  // mount + one commit per task update (each task turn commits once).
  assert_eq(host.batches.length(), 4)
}

///|
async test "run_async handles host events announced by the loop signal" {
  let host = @core.MemoryHost::new()
  let app = TestApp::new()
  let signal = LoopSignal::new()
  let result = run_async(host, app, signal, tasks=fn(group) {
    group.spawn_bg(no_wait=true, async fn() {
      // What a backend's poll does: native events appeared, notify.
      for _ in 0..<3 {
        @async.sleep(10)
        host.push_event(@core.Pressed(3))
        signal.notify()
      }
      @async.sleep(30)
      host.push_event(@core.CloseRequested(0))
      signal.notify()
    })
  })
  assert_eq(result, Ok(()))
  assert_eq(app.clicks.get(), 3)
  assert_true(host.is_closed())
  assert_eq(host.text_of(4), Some("clicks=3"))
}

///|
async test "run_async cancels tasks when the app ends and reports a rejected batch" {
  let host = @core.MemoryHost::new()
  host.reject_batch_at(2)
  let app = TestApp::new()
  let cleaned : Ref[Bool] = Ref(false)
  let result = run_async(host, app, LoopSignal::new(), tasks=fn(group) {
    group.spawn_bg(async fn() {
      defer {
        cleaned.val = true
      }
      @async.sleep(60000)
    })
    group.spawn_bg(no_wait=true, async fn() {
      @async.sleep(10)
      app.n.set(1)
    })
  })
  assert_eq(result, Err(@core.BatchRejected))
  assert_true(host.is_closed())
  assert_true(cleaned.val)
}

///|
async test "run_async returns at once when the app quits during startup" {
  let host = @core.MemoryHost::new()
  let app = TestApp::new()
  app.runtime.quit()
  let ran : Ref[Bool] = Ref(false)
  let result = run_async(host, app, LoopSignal::new(), tasks=fn(_) {
    ran.val = true
  })
  assert_eq(result, Ok(()))
  assert_true(host.is_closed())
  assert_false(ran.val)
}
