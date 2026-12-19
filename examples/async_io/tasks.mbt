///|
/// A task that ticks every `period_ms` until it is cancelled. It never
/// returns, which is the point: the app's task group stops it when the
/// window closes, and its `defer` runs then.
async fn AsyncApp::tick_forever(
  self : AsyncApp,
  period_ms : Int32,
  after_tick : (Int32) -> Unit,
) -> Unit {
  defer self.set_status("timer task cancelled")
  let mut n : Int32 = 0
  while true {
    @async.sleep(period_ms)
    n += 1
    self.set_ticks(n)
    after_tick(n)
  }
}

///|
/// Write a file, read it back and return its text, all without blocking the
/// thread that drives the window.
pub async fn file_round_trip(text : String) -> String {
  let dir = @fs.tmpdir(prefix="luna-async-")
  defer @fs.remove(dir, recursive=true, allow_missing=true)
  let path = "\{dir}/note.txt"
  @fs.write_text(path, text)
  @fs.read_text(path)
}

///|
/// Serve `body` on a loopback port in `group`, fetch it with the HTTP client
/// and return the response text. Needs no network access beyond 127.0.0.1.
pub async fn loopback_http(group : @async.TaskGroup, body : String) -> String {
  // `run_forever` closes the server itself when it is cancelled with the group.
  let server = @http.Server(@socket.Addr::parse("127.0.0.1:0"))
  let port = server.local_addr().port
  group.spawn_bg(no_wait=true, async fn() {
    server.run_forever(async fn(_request, conn) {
      conn.send_response(200, "OK")
      conn.write(@utf8.encode(body))
      conn.end_response()
    })
  })
  let (response, reply) = @http.get("http://127.0.0.1:\{port}/")
  if response.code == 200 {
    reply.text()
  } else {
    "HTTP \{response.code}"
  }
}

///|
/// The lookup the resource performs for `key`: a slow request that takes
/// `delay_ms`, so the key changing while it runs cancels it.
pub async fn lookup_fetch(key : Int32, delay_ms : Int32) -> String {
  @async.sleep(delay_ms)
  "answer-\{key}"
}

///|
/// Create the lookup resource in the app's scope: it re-runs whenever the
/// timer-derived key changes, cancels the request still in flight, and shows
/// `loading` / `value` / `error` and the number of cancelled requests in label
/// `id_lookup` through one binding. Returns the resource.
pub fn AsyncApp::start_lookup(
  self : AsyncApp,
  group : @async.TaskGroup,
  delay_ms~ : Int32 = 600,
) -> @core.Resource[String]? {
  let rt = self.runtime_of()
  self.in_scope(fn() {
    let key = @core.Memo::new(rt, fn() { self.lookup_key() })
    let res = rt.create_async_resource(group, fn() { key.get() }, async fn(k) {
      lookup_fetch(k, delay_ms)
    })
    rt.bind_text(id_lookup, fn() {
      let state = match (res.error(), res.value()) {
        (Some(e), _) => "failed (\{e})"
        (None, Some(v)) => if res.loading() { "loading, last \{v}" } else { v }
        (None, None) => "loading"
      }
      "Lookup: \{state}, cancelled \{res.cancelled_count()}"
    })
    res
  })
}

///|
/// The app's background work, for `run_app(app, tasks=...)`: a timer that
/// runs until the app ends, a file round trip and a loopback HTTP request.
/// Each reports through the app's signals; none of them blocks the window.
///
/// With `selftest`, the app quits by itself as soon as both round trips
/// arrived and the timer ticked three times (and, with `require_click`, the
/// button was clicked), so a script can run it and check the printed report.
pub fn AsyncApp::tasks(
  self : AsyncApp,
  selftest~ : Bool = false,
  require_click~ : Bool = false,
) -> async (@async.TaskGroup) -> Unit {
  fn(group) {
    let arrived : Ref[Int32] = Ref(0)
    let ticked : Ref[Int32] = Ref(0)
    let check = () => {
      if selftest &&
        arrived.val >= 2 &&
        ticked.val >= 3 &&
        (!require_click || self.clicks() >= 1) {
        self.quit()
      }
    }
    self.set_status("running")
    ignore(self.start_lookup(group))
    group.spawn_bg(no_wait=true, async fn() {
      self.tick_forever(100, n => {
        ticked.val = n
        check()
      })
    })
    group.spawn_bg(no_wait=true, async fn() {
      self.set_file(file_round_trip(expected_file_text))
      arrived.val += 1
      check()
    })
    group.spawn_bg(no_wait=true, async fn() {
      self.set_http(loopback_http(group, expected_http_text))
      arrived.val += 1
      check()
    })
  }
}

///|
/// Print how the run ended, as `--selftest` expects, and fail unless it
/// passed. `Err` carries the runner error.
pub fn AsyncApp::finish(
  self : AsyncApp,
  result : Result[Unit, @core.RunError],
  selftest~ : Bool = false,
  require_click~ : Bool = false,
) -> Unit raise {
  match result {
    Ok(_) => ()
    Err(e) => fail("luna: run failed: \{@core.describe_run_error(e)}")
  }
  if selftest {
    println(self.report())
    if !self.selftest_passed(require_click~) {
      fail("luna-async: selftest FAILED")
    }
    println("luna-async: selftest passed")
  }
}
