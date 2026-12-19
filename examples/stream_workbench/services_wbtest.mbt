///|
/// Wait (on the async scheduler) until `cond` holds, at most ~5 s.
async fn wait_until(what : String, cond : () -> Bool) -> Unit {
  for _ in 0..<500 {
    if cond() {
      return
    }
    @async.sleep(10)
  }
  fail("timed out waiting for: \{what}")
}

///|
fn tmp_cfg(dir : String) -> Config {
  { data_dir: dir, stream_url: "", fixture_base: "", }
}

///|
async test "services: the store survives a save and a load through real files" {
  @async.with_task_group(async fn(group) {
    let dir = @fs.tmpdir(prefix="luna-stream-workbench-")
    defer @fs.remove(dir, recursive=true, allow_missing=true)
    let cfg = tmp_cfg(dir + "/nested/data")
    let svc = native_services(group, @net.MockHttpClient::new(), cfg)
    assert_eq(svc.location, cfg.data_file())
    let first : Ref[StoreLoad?] = Ref(None)
    (svc.load_store)(fn(r) { first.val = Some(r) })
    wait_until("first load", fn() { first.val is Some(_) })
    assert_false(first.val.unwrap().existed)
    let store : Store = {
      url: "http://x/e",
      filter: "tick",
      notes: "héllo ✓",
      tray: true,
    }
    let saved : Ref[String?] = Ref(None)
    (svc.save_store)(store, fn(err) { saved.val = Some(err) })
    wait_until("save", fn() { saved.val is Some(_) })
    assert_eq(saved.val, Some(""))
    assert_true(@fs.exists(cfg.data_file()))
    assert_false(@fs.exists(cfg.data_file() + ".tmp"))
    let again : Ref[StoreLoad?] = Ref(None)
    (svc.load_store)(fn(r) { again.val = Some(r) })
    wait_until("second load", fn() { again.val is Some(_) })
    assert_true(again.val.unwrap().store == store)
  })
}

///|
async test "services: a corrupt data file is reported and kept aside" {
  @async.with_task_group(async fn(group) {
    let dir = @fs.tmpdir(prefix="luna-stream-workbench-")
    defer @fs.remove(dir, recursive=true, allow_missing=true)
    let cfg = tmp_cfg(dir)
    @fs.write_text(cfg.data_file(), "{ definitely not json")
    let svc = native_services(group, @net.MockHttpClient::new(), cfg)
    let r : Ref[StoreLoad?] = Ref(None)
    (svc.load_store)(fn(x) { r.val = Some(x) })
    wait_until("load", fn() { r.val is Some(_) })
    assert_true(r.val.unwrap().message.contains("unreadable"))
    assert_true(@fs.exists(cfg.data_file() + ".corrupt"))
    // an impossible location reports the error instead of failing silently
    @fs.write_text(dir + "/blocker", "x")
    let svc2 = native_services(
      group,
      @net.MockHttpClient::new(),
      tmp_cfg(dir + "/blocker/data"),
    )
    let saved : Ref[String?] = Ref(None)
    (svc2.save_store)(default_store(), fn(err) { saved.val = Some(err) })
    wait_until("save", fn() { saved.val is Some(_) })
    assert_true(saved.val.unwrap() != "")
  })
}

///|
async test "services: dropped files are read, foreign types and missing files are refused" {
  @async.with_task_group(async fn(group) {
    let dir = @fs.tmpdir(prefix="luna-stream-workbench-")
    defer @fs.remove(dir, recursive=true, allow_missing=true)
    @fs.write_text(dir + "/a.log", "INFO one\nERROR two\n")
    @fs.write_text(dir + "/b.png", "not text")
    let svc = native_services(group, @net.MockHttpClient::new(), tmp_cfg(dir))
    let out : Ref[Array[LoadedFile]?] = Ref(None)
    (svc.read_files)([dir + "/a.log", dir + "/b.png", dir + "/missing.txt"], fn(
      r,
    ) {
      out.val = Some(r)
    })
    wait_until("read", fn() { out.val is Some(_) })
    let got = out.val.unwrap()
    assert_eq(got[0].text, "INFO one\nERROR two\n")
    assert_eq(got[0].error, "")
    assert_eq(got[1].error, "not a text or log file")
    assert_true(got[2].error != "")
    let m = model_from_files(initial_model(), got)
    assert_eq(m.rows.length(), 2)
  })
}

///|
async test "services: export writes the file under the data directory" {
  @async.with_task_group(async fn(group) {
    let dir = @fs.tmpdir(prefix="luna-stream-workbench-")
    defer @fs.remove(dir, recursive=true, allow_missing=true)
    let cfg = tmp_cfg(dir)
    let svc = native_services(group, @net.MockHttpClient::new(), cfg)
    let out : Ref[String?] = Ref(None)
    (svc.export_text)("inspect", "payload", fn(p) { out.val = Some(p) })
    wait_until("export", fn() { out.val is Some(_) })
    let path = out.val.unwrap()
    assert_eq(path, join_path(cfg.export_dir(), "stream-workbench-inspect.txt"))
    assert_eq(@fs.read_text(path), "payload")
  })
}

///|
async test "services: connect streams through the client, a new connect or cancel drops the old one" {
  @async.with_task_group(async fn(group) {
    let started : Ref[Int32] = Ref(0)
    let mock = @net.MockHttpClient::new()
      .on_stream(
        "http://s.test/e",
        [b"event: tick\ndata: 1\n\n", b"event: tick\ndata: 2\n\n"],
        headers=[("Content-Type", "text/event-stream")],
      )
      .route_stream("http://s.test/slow", _ => {
        started.val += 1
        raise @net.HttpError::Network("never answers in this test")
      })
    let svc = native_services(group, mock, tmp_cfg("/unused"))
    let seen : Array[StreamEvent] = []
    (svc.connect)("http://s.test/e", "tok", fn(ev) { seen.push(ev) })
    wait_until("the stream", fn() { seen.any(e => e == Finished) })
    assert_eq(seen.filter(e => e is Items(_)).length(), 2)
    // the superseded connection never reports once cancelled
    let late : Array[StreamEvent] = []
    (svc.connect)("http://s.test/slow", "", fn(ev) { late.push(ev) })
    (svc.cancel)()
    @async.sleep(100)
    assert_eq(late.length(), 0)
  })
}

///|
async fn get_text(
  url : String,
  auth~ : String = "",
) -> (Int32, String, @http.ResponseHeader) {
  let headers : Map[@http.CaseInsensitiveString, String] = Map([])
  if auth != "" {
    headers[@http.CaseInsensitiveString("Authorization")] = auth
  }
  let (resp, reply) = @http.get(url, headers~)
  (resp.code, reply.text(), resp)
}

///|
async test "fixture server: the routes the end-to-end scripts rely on" {
  @async.with_task_group(async fn(group) {
    let srv = start_fixture_server(group)
    let base = srv.base_url()
    let (code, body, resp) = get_text("\{base}/events")
    assert_eq(code, 200)
    assert_true(
      resp.headers.get(@http.CaseInsensitiveString("content-type"))
      is Some("text/event-stream"),
    )
    assert_true(body.contains("event: hello"))
    assert_true(body.contains("fixture tick 6"))
    assert_true(body.contains("event: done"))
    let (lcode, lbody, _) = get_text("\{base}/lines")
    assert_eq(lcode, 200)
    assert_eq(lbody.split("\n").filter(l => l.length() > 0).count(), 10)
    // the secure route wants the token
    assert_eq(get_text("\{base}/secure").0, 401)
    let (scode, sbody, _) = get_text(
      "\{base}/secure",
      auth="Bearer \{fixture_token}",
    )
    assert_eq(scode, 200)
    assert_true(sbody.contains("fixture tick 3"))
    assert_eq(srv.last_authorization(), "Bearer \{fixture_token}")
    assert_eq(get_text("\{base}/fail").0, 503)
    assert_eq(get_text("\{base}/nope").0, 404)
    assert_true(srv.requests().contains("/events"))
  })
}

///|
async test "launch options: --trace and --fixture" {
  let o = LaunchOptions::parse(["app", "--fixture", "--trace"])
  assert_true(o.fixture && o.trace)
  let n = LaunchOptions::parse(["app"])
  assert_false(n.fixture || n.trace)
}
