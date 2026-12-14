///|
/// All `async test`s of this binary share one async event loop (the runner
/// starts it once), so the GTK loop is registered once, before it starts.
let shared_loop : Ref[GtkLoop?] = Ref(None)

///|
fn init {
  let event_loop = GtkLoop::new() catch { _ => panic() }
  shared_loop.val = Some(event_loop)
  @async.set_external_event_loop(event_loop)
}

///|
/// Async tests run concurrently, but GTK allows one host per process.
let gui_lock : @async.Mutex = @async.Mutex()

///|
extern "C" fn test_wake_later(delay_ms : Int32) -> Int32 = "luna_gtk_test_wake_later"

///|
/// Milliseconds elapsed while `f` runs.
fn elapsed_ms(f : () -> Unit raise) -> Int64 raise {
  let start = @async.now()
  f()
  @async.now() - start
}

///|
fn spin_ms(ms : Int64) -> Unit {
  let start = @async.now()
  while @async.now() - start < ms {

  }
}

///|
test "poll(Some(0)) never blocks" {
  assert_eq(host_loop_init(), 0)
  let took = elapsed_ms(() => assert_eq(host_poll(0), 0))
  assert_true(took < 200L)
}

///|
test "poll(Some(t)) waits about t ms when nothing happens" {
  assert_eq(host_loop_init(), 0)
  let took = elapsed_ms(() => assert_eq(host_poll(150), 0))
  assert_true(took >= 120L)
  assert_true(took < 2000L)
}

///|
test "wakeup before poll is not lost (poll(None) returns at once)" {
  assert_eq(host_loop_init(), 0)
  host_wakeup()
  let took = elapsed_ms(() => ignore(host_poll(-1)))
  assert_true(took < 500L)
  // The wakeup was consumed: the next bounded wait really waits again.
  let again = elapsed_ms(() => ignore(host_poll(100)))
  assert_true(again >= 70L)
}

///|
test "wakeup before the loop is initialised is remembered" {
  host_loop_terminate()
  host_wakeup()
  assert_eq(host_loop_init(), 0)
  let took = elapsed_ms(() => ignore(host_poll(-1)))
  assert_true(took < 500L)
}

///|
test "foreign thread wakeup interrupts a blocked poll(None)" {
  assert_eq(host_loop_init(), 0)
  assert_eq(test_wake_later(150), 0)
  let took = elapsed_ms(() => ignore(host_poll(-1)))
  assert_true(took >= 100L)
  assert_true(took < 3000L)
}

///|
test "foreign thread wakeup interrupts a blocked poll(Some(t))" {
  assert_eq(host_loop_init(), 0)
  assert_eq(test_wake_later(100), 0)
  let took = elapsed_ms(() => ignore(host_poll(10000)))
  assert_true(took >= 70L)
  assert_true(took < 3000L)
}

///|
test "foreign thread wakeup landing before poll(None) is not missed" {
  assert_eq(host_loop_init(), 0)
  assert_eq(test_wake_later(20), 0)
  spin_ms(120L) // the wakeup fires while we are not in poll
  let took = elapsed_ms(() => ignore(host_poll(-1)))
  assert_true(took < 500L)
}

///|
test "many wakeups from many threads never wedge poll" {
  assert_eq(host_loop_init(), 0)
  for i = 0; i < 20; i = i + 1 {
    assert_eq(test_wake_later(i * 3), 0)
  }
  // Every wait below is satisfied by a wakeup, a pending one, or its timeout.
  let took = elapsed_ms(() => {
    for _ in 0..<5 {
      ignore(host_poll(1000))
    }
  })
  assert_true(took < 4000L)
}

///|
test "poll reports queued native events and try_next pops them without blocking" {
  let host = open_host().unwrap()
  defer host.close()
  assert_eq(host_loop_init(), 0)
  assert_true(host.apply(@core.initial(counter_tree(0))))
  assert_eq(host_try_next(), -1)
  assert_eq(host_click(3), 0)
  assert_eq(host_poll(0), 1)
  // Already queued: even poll(None) returns at once.
  assert_eq(host_poll(-1), 1)
  assert_eq(host.try_next_typed_event(), Some(@core.Pressed(3)))
  assert_eq(host.try_next_typed_event(), None)
  assert_eq(host_poll(0), 0)
}

///|
priv struct LoopApp {
  runtime : @core.Runtime
  ticks : @core.Signal[Int32]
  clicks : @core.Signal[Int32]
  note : @core.Signal[String]
}

///|
fn LoopApp::new() -> LoopApp {
  let runtime = @core.Runtime::new()
  {
    runtime,
    ticks: @core.Signal::new(runtime, 0),
    clicks: @core.Signal::new(runtime, 0),
    note: @core.Signal::new(runtime, "idle"),
  }
}

///|
impl @core.App for LoopApp with fn runtime(self) {
  self.runtime
}

///|
impl @core.App for LoopApp with fn view(self) {
  @core.column(1, [
    @core.label(2, "ticks=\{self.ticks.get()}"),
    @core.button(3, "Click"),
    @core.label(4, "clicks=\{self.clicks.get()}"),
    @core.label(5, self.note.get()),
  ])
}

///|
impl @core.App for LoopApp with fn on_event(self, event) {
  match event {
    @core.Pressed(3) => self.clicks.update(fn(n) { n + 1 })
    _ => ()
  }
}

///|
fn gtk_text_is(id : Int32, text : String) -> Bool {
  let b = @utf8.encode(text)
  host_text_is(id, b, b.length()) == 1
}

///|
/// Run `app` on the real GTK loop until it quits; `tasks` get the group.
async fn run_loop_app(
  app : LoopApp,
  tasks : async (@async.TaskGroup) -> Unit,
) -> Result[Unit, @core.RunError] {
  gui_lock.acquire()
  defer gui_lock.release()
  let event_loop = shared_loop.val.unwrap()
  // Re-arm: a sync contract test may have reset the wakeup state.
  assert_eq(host_loop_init(), 0)
  let host = open_host().unwrap()
  @common.run_async(host, app, event_loop.signal(), tasks~)
}

///|
async test "timers fire while GUI events are processed" {
  let app = LoopApp::new()
  let seen_in_ui : Ref[Bool] = Ref(false)
  let result = run_loop_app(app, fn(group) {
    group.spawn_bg(no_wait=true, async fn() {
      for _ in 0..<5 {
        @async.sleep(20)
        app.ticks.update(fn(n) { n + 1 })
        // A native click lands between two timer ticks.
        assert_eq(host_click(3), 0)
      }
      @async.sleep(100)
      seen_in_ui.val = gtk_text_is(2, "ticks=5") && gtk_text_is(4, "clicks=5")
      app.runtime.quit()
    })
  })
  assert_eq(result, Ok(()))
  assert_eq(app.ticks.get(), 5)
  assert_eq(app.clicks.get(), 5)
  assert_true(seen_in_ui.val)
}

///|
async test "async file I/O updates app state and the UI" {
  let app = LoopApp::new()
  let path = "luna_async_fs_test.txt"
  let ok : Ref[Bool] = Ref(false)
  let result = run_loop_app(app, fn(group) {
    group.spawn_bg(no_wait=true, async fn() {
      defer @fs.remove(path, allow_missing=true)
      @fs.write_text(path, "from a file")
      let text = @fs.read_text(path)
      app.note.set(text)
      @async.sleep(80)
      ok.val = gtk_text_is(5, "from a file")
      app.runtime.quit()
    })
  })
  assert_eq(result, Ok(()))
  assert_true(ok.val)
  assert_eq(app.note.get(), "from a file")
}

///|
async test "loopback HTTP completes while the UI stays live" {
  let app = LoopApp::new()
  let ok : Ref[Bool] = Ref(false)
  let result = run_loop_app(app, async fn(group) {
    let server = @http.Server(@socket.Addr::parse("127.0.0.1:0"))
    let port = server.local_addr().port
    group.spawn_bg(no_wait=true, async fn() {
      server.run_forever(async fn(_request, conn) {
        conn.send_response(200, "OK")
        conn.write(b"hello over loopback")
        conn.end_response()
      })
    })
    group.spawn_bg(no_wait=true, async fn() {
      let (response, body) = @http.get("http://127.0.0.1:\{port}/")
      assert_eq(response.code, 200)
      app.note.set(body.text())
      // The window answers clicks while/after the request.
      assert_eq(host_click(3), 0)
      @async.sleep(80)
      ok.val = gtk_text_is(5, "hello over loopback") &&
        gtk_text_is(4, "clicks=1")
      app.runtime.quit()
    })
  })
  assert_eq(result, Ok(()))
  assert_true(ok.val)
}

///|
async test "tasks are cancelled when the app quits" {
  let app = LoopApp::new()
  let cleaned : Ref[Bool] = Ref(false)
  let finished_long : Ref[Bool] = Ref(false)
  let result = run_loop_app(app, fn(group) {
    group.spawn_bg(async fn() {
      defer {
        cleaned.val = true
      }
      @async.sleep(60000)
      finished_long.val = true
    })
    group.spawn_bg(no_wait=true, async fn() {
      @async.sleep(50)
      app.runtime.quit()
    })
  })
  assert_eq(result, Ok(()))
  assert_true(cleaned.val)
  assert_false(finished_long.val)
}

///|
async test "closing the window cancels background tasks" {
  let app = LoopApp::new()
  let cleaned : Ref[Bool] = Ref(false)
  let result = run_loop_app(app, fn(group) {
    group.spawn_bg(async fn() {
      defer {
        cleaned.val = true
      }
      @async.sleep(60000)
    })
    group.spawn_bg(no_wait=true, async fn() {
      @async.sleep(50)
      host_close_window()
    })
  })
  assert_eq(result, Ok(()))
  assert_true(cleaned.val)
}

///|
async test "an error in a task propagates after cancelling the others" {
  let app = LoopApp::new()
  let cleaned : Ref[Bool] = Ref(false)
  let raised : Ref[Bool] = Ref(false)
  ignore(
    run_loop_app(app, fn(group) {
      group.spawn_bg(async fn() {
        defer {
          cleaned.val = true
        }
        @async.sleep(60000)
      })
      group.spawn_bg(async fn() {
        @async.sleep(30)
        fail("boom")
      })
    }),
  ) catch {
    _ => raised.val = true
  }
  assert_true(raised.val)
  assert_true(cleaned.val)
}

///|
async test "the UI thread is never blocked by a pending wakeup flood" {
  // Heavy async traffic (many short sleeps) must not starve GUI events.
  let app = LoopApp::new()
  let result = run_loop_app(app, fn(group) {
    for _ in 0..<10 {
      group.spawn_bg(no_wait=true, async fn() {
        for _ in 0..<20 {
          @async.sleep(1)
          app.ticks.update(fn(n) { n + 1 })
        }
      })
    }
    group.spawn_bg(no_wait=true, async fn() {
      @async.sleep(10)
      assert_eq(host_click(3), 0)
      @async.sleep(300)
      app.runtime.quit()
    })
  })
  assert_eq(result, Ok(()))
  assert_eq(app.clicks.get(), 1)
  assert_eq(app.ticks.get(), 200)
}
