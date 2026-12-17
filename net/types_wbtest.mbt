///|
test "method names round-trip" {
  for m in [Get, Post, Put, Patch, Delete, Head, Custom("PROPFIND")] {
    assert_eq(HttpMethod::parse(m.name()), m)
  }
  assert_eq(HttpMethod::parse("get"), Get)
  assert_eq(HttpMethod::parse("propfind"), Custom("PROPFIND"))
}

///|
test "request defaults" {
  let r = HttpRequest::get("http://h/")
  assert_eq(r.method, Get)
  assert_eq(r.timeout_ms, 30000)
  assert_eq(r.redirect, Follow(10))
  assert_eq(r.max_response_bytes, 16 * 1024 * 1024)
  assert_true(r.body is None)
  let p = HttpRequest::post("http://h/", b"x", headers=[
    ("Content-Type", "text/plain"),
  ])
  assert_eq(p.method, Post)
  assert_eq(p.header("content-TYPE"), Some("text/plain"))
  assert_eq(p.header("accept"), None)
}

///|
test "response helpers: ok, header lookup, text" {
  let r = HttpResponse::new(
    200,
    url="http://h/",
    headers=[("Content-Type", "text/plain"), ("X-A", "1"), ("x-a", "2")],
    body=@utf8.encode("héllo 🌙"),
  )
  assert_true(r.ok())
  assert_eq(r.header("content-type"), Some("text/plain"))
  assert_eq(r.header("CONTENT-TYPE"), Some("text/plain"))
  assert_eq(r.header("x-a"), Some("1"))
  assert_eq(r.header_values("X-A"), ["1", "2"])
  assert_eq(r.header("missing"), None)
  assert_eq(r.text(), "héllo 🌙")
  assert_true(HttpResponse::new(299).ok())
  assert_false(HttpResponse::new(199).ok())
  assert_false(HttpResponse::new(300).ok())
  assert_false(HttpResponse::new(404).ok())
  assert_false(HttpResponse::new(500).ok())
}

///|
test "response text replaces invalid UTF-8" {
  let r = HttpResponse::new(200, body=b"a\xffb")
  assert_eq(r.text(), "a\u{FFFD}b")
}

///|
test "errors print readably" {
  assert_eq("\{HttpError::Network("refused")}", "Network(refused)")
  assert_eq("\{HttpError::Tls("untrusted")}", "Tls(untrusted)")
  assert_eq("\{HttpError::Timeout}", "Timeout")
}

///|
test "cancel token runs hooks once, in order, even when late" {
  let t = CancelToken::new()
  let seen = []
  let a = t.on_cancel(() => seen.push("a"))
  let _ = t.on_cancel(() => seen.push("b"))
  let c = t.on_cancel(() => seen.push("c"))
  t.remove_hook(c)
  t.remove_hook(999)
  assert_false(t.is_cancelled())
  t.cancel()
  t.cancel()
  assert_true(t.is_cancelled())
  assert_eq(seen, ["a", "b"])
  let _ = t.on_cancel(() => seen.push("late"))
  assert_eq(seen, ["a", "b", "late"])
  t.remove_hook(a)
}
