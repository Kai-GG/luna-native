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
  { api_base: "https://api.test", token: None, data_dir: dir, }
}

///|
async test "services: the store survives a save and a load through real files" {
  @async.with_task_group(async fn(group) {
    let dir = @fs.tmpdir(prefix="luna-repo-explorer-")
    defer @fs.remove(dir, recursive=true, allow_missing=true)
    let cfg = tmp_cfg(dir + "/nested/data")
    let svc = native_services(group, @net.MockHttpClient::new(), cfg)
    assert_eq(svc.location, cfg.data_file())
    // nothing yet: defaults
    let first : Ref[StoreLoad?] = Ref(None)
    (svc.load_store)(fn(r) { first.val = Some(r) })
    wait_until("first load", fn() { first.val is Some(_) })
    assert_false(first.val.unwrap().existed)
    // save (creates the directory), then read it back
    let store = store_with_note(
      store_with_bookmark(default_store(), "a/b"),
      "a/b",
      "héllo ✓ notes",
    )
    let saved : Ref[String?] = Ref(None)
    (svc.save_store)(store, fn(err) { saved.val = Some(err) })
    wait_until("save", fn() { saved.val is Some(_) })
    assert_eq(saved.val, Some(""))
    assert_true(@fs.exists(cfg.data_file()))
    assert_false(@fs.exists(cfg.data_file() + ".tmp"))
    let again : Ref[StoreLoad?] = Ref(None)
    (svc.load_store)(fn(r) { again.val = Some(r) })
    wait_until("second load", fn() { again.val is Some(_) })
    let got = again.val.unwrap()
    assert_true(got.existed)
    assert_true(got.store == store)
    // a second save replaces the file
    let store2 = store_with_note(store, "a/b", "changed")
    let saved2 : Ref[String?] = Ref(None)
    (svc.save_store)(store2, fn(err) { saved2.val = Some(err) })
    wait_until("second save", fn() { saved2.val is Some(_) })
    assert_true(@fs.read_text(cfg.data_file()).contains("changed"))
  })
}

///|
async test "services: a corrupt data file is reported and kept aside, not overwritten silently" {
  @async.with_task_group(async fn(group) {
    let dir = @fs.tmpdir(prefix="luna-repo-explorer-")
    defer @fs.remove(dir, recursive=true, allow_missing=true)
    let cfg = tmp_cfg(dir)
    @fs.write_text(cfg.data_file(), "{ definitely not json")
    let svc = native_services(group, @net.MockHttpClient::new(), cfg)
    let r : Ref[StoreLoad?] = Ref(None)
    (svc.load_store)(fn(x) { r.val = Some(x) })
    wait_until("load", fn() { r.val is Some(_) })
    let got = r.val.unwrap()
    assert_true(got.message.contains("unreadable"))
    assert_true(got.store == default_store())
    assert_true(@fs.exists(cfg.data_file() + ".corrupt"))
    assert_eq(
      @fs.read_text(cfg.data_file() + ".corrupt"),
      "{ definitely not json",
    )
  })
}

///|
async test "services: a save into an impossible location reports the error" {
  @async.with_task_group(async fn(group) {
    let dir = @fs.tmpdir(prefix="luna-repo-explorer-")
    defer @fs.remove(dir, recursive=true, allow_missing=true)
    // a regular file where the data directory should be
    @fs.write_text(dir + "/blocker", "x")
    let svc = native_services(
      group,
      @net.MockHttpClient::new(),
      tmp_cfg(dir + "/blocker/data"),
    )
    let saved : Ref[String?] = Ref(None)
    (svc.save_store)(default_store(), fn(err) { saved.val = Some(err) })
    wait_until("save", fn() { saved.val is Some(_) })
    assert_true(saved.val.unwrap() != "")
  })
}

///|
async test "services: export writes a Markdown file named after the repository" {
  @async.with_task_group(async fn(group) {
    let dir = @fs.tmpdir(prefix="luna-repo-explorer-")
    defer @fs.remove(dir, recursive=true, allow_missing=true)
    let cfg = tmp_cfg(dir)
    let svc = native_services(group, @net.MockHttpClient::new(), cfg)
    let out : Ref[String?] = Ref(None)
    (svc.export_notes)("a/b", "my notes", fn(p) { out.val = Some(p) })
    wait_until("export", fn() { out.val is Some(_) })
    let path = out.val.unwrap()
    assert_eq(path, join_path(cfg.export_dir(), "a-b.md"))
    assert_eq(@fs.read_text(path), "# Notes on a/b\n\nmy notes\n")
  })
}

///|
async test "services: a superseded fetch is dropped, Cancel aborts the one in flight" {
  @async.with_task_group(async fn(group) {
    let mock = @net.MockHttpClient::new()
    let slow_started : Ref[Int32] = Ref(0)
    // `slow/x` waits long; everything else answers at once
    let base = "https://api.test"
    let mock = mock
      .route("\{base}/repos/slow/x", _ => {
        slow_started.val += 1
        raise @net.HttpError::Network("never answered in this test")
      })
      .on("\{base}/repos/o/n", 404, body=b"{}")
    let svc = native_services(group, mock, tmp_cfg("/unused"))
    let seen : Ref[Array[String]] = Ref([])
    let sink = fn(ev : FetchEvent) { seen.val.push(ev_name(ev)) }
    (svc.load_repo)("slow/x", "open", 10, sink)
    (svc.cancel)()
    // whatever the first fetch still reports is dropped: it failed with a
    // network error, which must not reach the sink after the cancel
    (svc.load_repo)("o/n", "open", 10, sink)
    wait_until("the second fetch", fn() { seen.val.length() >= 1 })
    @async.sleep(100)
    assert_eq(seen.val.length(), 1)
    assert_true(seen.val[0].contains("not found"))
  })
}

///|
async fn get_text(url : String) -> (Int32, String, @http.ResponseHeader) {
  let (resp, reply) = @http.get(url)
  // binary bodies (the avatar) are not UTF-8: only decode what is text
  let ct = resp.headers.get(@http.CaseInsensitiveString("content-type"))
  if ct is Some("image/png") {
    (resp.code, "png \{reply.binary().length()}", resp)
  } else {
    (resp.code, reply.text(), resp)
  }
}

///|
async test "fixture server: the GitHub routes the end-to-end scripts rely on" {
  @async.with_task_group(async fn(group) {
    let srv = start_fixture_server(group)
    let base = srv.base_url()
    let (code, body, _) = get_text("\{base}/repos/o/n")
    assert_eq(code, 200)
    assert_true(body.contains("\"full_name\":\"o/n\""))
    assert_true(body.contains("\{base}/avatars/o.png"))
    let (icode, ibody, _) = get_text(
      "\{base}/repos/o/n/issues?state=closed&per_page=30",
    )
    assert_eq(icode, 200)
    assert_true(ibody.contains("Fix a typo in the README"))
    assert_false(ibody.contains("Crash when resizing"))
    let (acode, abody, aresp) = get_text("\{base}/avatars/o.png")
    assert_eq(acode, 200)
    assert_eq(abody, "png 79")
    assert_true(
      aresp.headers.get(@http.CaseInsensitiveString("content-type"))
      is Some("image/png"),
    )
    assert_eq(get_text("\{base}/repos/missing/x").0, 404)
    let (lcode, _, lresp) = get_text("\{base}/repos/limited/x")
    assert_eq(lcode, 403)
    assert_true(
      lresp.headers.get(@http.CaseInsensitiveString("x-ratelimit-remaining"))
      is Some("0"),
    )
    let (gcode, gbody, _) = get_text("\{base}/repos/garbage/x")
    assert_eq(gcode, 200)
    assert_true(gbody.contains("not json"))
    assert_eq(get_text("\{base}/nope").0, 404)
    assert_true(srv.hits() == 7)
    assert_true(srv.requests().contains("/repos/o/n"))
  })
}
