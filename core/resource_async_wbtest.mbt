///|
/// A fetcher that sleeps `delay` ms, then returns "item-N". `log` records
/// starts, finishes and cancellations (the `defer`).
async fn slow_fetch(n : Int32, delay : Int32, log : Array[String]) -> String {
  log.push("start \{n}")
  defer log.push("end \{n}")
  @async.sleep(delay)
  log.push("done \{n}")
  "item-\{n}"
}

///|
async test "async resource cancels the in-flight task when the source changes" {
  let rt = Runtime::new()
  let id = Signal::new(rt, 1)
  let log : Array[String] = []
  let box : Ref[Resource[String]?] = Ref(None)
  @async.with_task_group(async fn(group) {
    box.val = Some(
      rt.create_async_resource(group, fn() { id.get() }, async fn(n) {
        slow_fetch(n, if n == 1 { 200 } else { 20 }, log)
      }),
    )
    // Let request 1 start, then supersede it before it can finish.
    @async.sleep(5)
    id.set(2)
    @async.sleep(100)
  })
  let res = box.val.unwrap()
  assert_eq(res.value(), Some("item-2"))
  assert_false(res.loading())
  // Request 1 ran its defer (it was cancelled) and never completed.
  assert_true(log.contains("start 1"))
  assert_true(log.contains("end 1"))
  assert_false(log.contains("done 1"))
  assert_true(log.contains("done 2"))
  assert_eq(res.cancelled_count(), 1)
}

///|
async test "async resource cancels its task when the owner is disposed" {
  let rt = Runtime::new()
  let log : Array[String] = []
  let box : Ref[Resource[String]?] = Ref(None)
  @async.with_task_group(async fn(group) {
    let dispose = rt.create_root(fn(_) {
      box.val = Some(
        rt.create_async_resource(group, fn() { 9 }, async fn(n) {
          slow_fetch(n, 300, log)
        }),
      )
    })
    @async.sleep(10)
    dispose()
    @async.sleep(20)
  })
  let res = box.val.unwrap()
  assert_eq(res.value(), None)
  assert_true(log.contains("start 9"))
  assert_true(log.contains("end 9"))
  assert_false(log.contains("done 9"))
}

///|
async test "async resource reports a failing fetcher through error" {
  let rt = Runtime::new()
  let box : Ref[Resource[String]?] = Ref(None)
  @async.with_task_group(async fn(group) {
    box.val = Some(
      rt.create_async_resource(group, fn() { 1 }, async fn(_) {
        @async.sleep(1)
        fail("nope")
      }),
    )
    @async.sleep(50)
  })
  let res = box.val.unwrap()
  assert_false(res.loading())
  assert_eq(res.value(), None)
  assert_true(res.error() is Some(_))
}

///|
async test "async resource updates a bound label in a running session" {
  let host = MemoryHost::new()
  let app = ResourceApp::new()
  let session = match Session::start(host, app) {
    Ok(s) => s
    Err(_) => panic()
  }
  let view_evals_before = session.stats().view_evals
  @async.with_task_group(async fn(group) {
    app.attach(group)
    app.id.set(2)
    while app.res.val.unwrap().loading() {
      ignore(session.pump())
      @async.sleep(5)
    }
    ignore(session.pump())
  })
  assert_eq(host.text_of(2), Some("result: item-2"))
  assert_eq(session.stats().view_evals, view_evals_before)
  assert_true(session.stats().binding_commits >= 1)
  session.finish()
}

///|
struct ResourceApp {
  runtime : Runtime
  id : Signal[Int32]
  res : Ref[Resource[String]?]
  group : Ref[@async.TaskGroup?]
}

///|
fn ResourceApp::new() -> ResourceApp {
  let runtime = Runtime::new()
  { runtime, id: Signal::new(runtime, 1), res: Ref(None), group: Ref(None), }
}

///|
fn ResourceApp::attach(self : ResourceApp, group : @async.TaskGroup) -> Unit {
  self.group.val = Some(group)
  // Created later than setup, in the app's own scope.
  let rt = self.runtime
  let log : Array[String] = []
  self.res.val = Some(
    rt.create_async_resource(group, fn() { self.id.get() }, async fn(n) {
      slow_fetch(n, 10, log)
    }),
  )
  let res = self.res.val.unwrap()
  rt.bind_text(2, fn() {
    match res.value() {
      Some(v) => "result: \{v}"
      None => "result: -"
    }
  })
}

///|
impl App for ResourceApp with fn runtime(self) {
  self.runtime
}

///|
impl App for ResourceApp with fn view(_) {
  column(1, [label(2, "result: -")])
}
