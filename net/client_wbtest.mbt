///|
enum Outcome {
  Done(HttpResponse)
  Failed(HttpError)
}

///|
fn sent(mock : MockHttpClient) -> Array[String] {
  mock.requests().map(r => "\{r.method.name()} \{r.url}")
}

///|
fn hdr(r : HttpRequest, name : String) -> String {
  r.header(name).unwrap_or("-")
}

///|
fn status_of(o : Outcome) -> Int {
  match o {
    Done(r) => r.status
    Failed(_) => -1
  }
}

///|
fn len_of(o : Outcome) -> Int {
  match o {
    Done(r) => r.body.length()
    Failed(_) => -1
  }
}

///|
async fn run(
  mock : MockHttpClient,
  req : HttpRequest,
  cancel? : CancelToken = CancelToken::new(),
) -> Outcome {
  try Done(send(mock, req, cancel~)) catch {
    e => Failed(e)
  }
}

///|
fn err_of(r : Outcome) -> HttpError? {
  match r {
    Failed(e) => Some(e)
    Done(_) => None
  }
}

///|
async test "no redirect: response passes through with its url" {
  let mock = MockHttpClient::new().on("http://h/a", 200, body=b"hi")
  let r = send(mock, HttpRequest::get("http://H:80/a#frag"))
  assert_eq(r.status, 200)
  assert_eq(r.url, "http://h/a")
  assert_eq(r.text(), "hi")
  assert_eq(sent(mock), ["GET http://h/a"])
}

///|
async test "4xx and 5xx are responses, not errors" {
  let mock = MockHttpClient::new()
    .on("http://h/missing", 404, body=b"nope")
    .on("http://h/boom", 500, headers=[("Retry-After", "5")])
  let a = send(mock, HttpRequest::get("http://h/missing"))
  assert_eq(a.status, 404)
  assert_false(a.ok())
  assert_eq(a.text(), "nope")
  let b = send(mock, HttpRequest::get("http://h/boom"))
  assert_eq(b.status, 500)
  assert_eq(b.header("retry-after"), Some("5"))
}

///|
async test "301 302 303 307 308 are followed to the target" {
  for status in [301, 302, 303, 307, 308] {
    let mock = MockHttpClient::new()
      .redirect("http://h/old", "/new", status~)
      .on("http://h/new", 200, body=b"done")
    let r = send(mock, HttpRequest::get("http://h/old"))
    assert_eq(r.status, 200)
    assert_eq(r.url, "http://h/new")
    assert_eq(r.text(), "done")
    assert_eq(sent(mock), ["GET http://h/old", "GET http://h/new"])
  }
}

///|
async test "300, 304 and a redirect without Location are not followed" {
  let mock = MockHttpClient::new()
    .on("http://h/multi", 300, headers=[("Location", "/x")])
    .on("http://h/same", 304)
    .on("http://h/lost", 302)
  assert_eq(send(mock, HttpRequest::get("http://h/multi")).status, 300)
  assert_eq(send(mock, HttpRequest::get("http://h/same")).status, 304)
  assert_eq(send(mock, HttpRequest::get("http://h/lost")).status, 302)
  assert_eq(mock.request_count(), 3)
}

///|
async test "relative Location forms resolve against the current URL" {
  let mock = MockHttpClient::new()
    .redirect("http://h/a/b/c", "../d", status=302)
    .redirect("http://h/a/d", "e?x=1", status=302)
    .redirect("http://h/a/e?x=1", "//other.test/z", status=302)
    .on("http://other.test/z", 200)
  let r = send(mock, HttpRequest::get("http://h/a/b/c"))
  assert_eq(r.url, "http://other.test/z")
  assert_eq(
    sent(mock),
    [
      "GET http://h/a/b/c", "GET http://h/a/d", "GET http://h/a/e?x=1",
      "GET http://other.test/z",
    ],
  )
}

///|
async test "303 and POST-after-301/302 become GET without a body" {
  for status in [301, 302, 303] {
    let mock = MockHttpClient::new()
      .redirect("http://h/form", "/done", status~)
      .on("http://h/done", 200)
    let req = HttpRequest::post(
      "http://h/form",
      b"payload",
      headers=[
        ("Content-Type", "text/plain"),
        ("Content-Length", "7"),
        ("X-Keep", "1"),
      ],
    )
    ignore(send(mock, req))
    let hop = mock.requests()[1]
    assert_eq(hop.method, Get)
    assert_true(hop.body is None)
    assert_eq(hdr(hop, "content-type"), "-")
    assert_eq(hdr(hop, "content-length"), "-")
    assert_eq(hdr(hop, "x-keep"), "1")
  }
}

///|
async test "PUT after 301/302 keeps method and body; 303 turns it into GET" {
  let keep = MockHttpClient::new()
    .redirect("http://h/p", "/q", status=301)
    .on("http://h/q", 200)
  ignore(
    send(
      keep,
      HttpRequest::new(Put, "http://h/p", body=Some(b"b")),
    ),
  )
  assert_eq(keep.requests()[1].method, Put)
  let see_other = MockHttpClient::new()
    .redirect("http://h/p", "/q", status=303)
    .on("http://h/q", 200)
  ignore(
    send(
      see_other,
      HttpRequest::new(Put, "http://h/p", body=Some(b"b")),
    ),
  )
  assert_eq(see_other.requests()[1].method, Get)
  let head = MockHttpClient::new()
    .redirect("http://h/p", "/q", status=303)
    .on("http://h/q", 200)
  ignore(send(head, HttpRequest::new(Head, "http://h/p")))
  assert_eq(head.requests()[1].method, Head)
}

///|
async test "307 and 308 preserve method, body and headers" {
  for status in [307, 308] {
    let mock = MockHttpClient::new()
      .redirect("http://h/a", "/b", status~)
      .on("http://h/b", 200)
    let req = HttpRequest::post(
      "http://h/a",
      b"again",
      headers=[("Content-Type", "application/json")],
    )
    ignore(send(mock, req))
    let hop = mock.requests()[1]
    assert_eq(hop.method, Post)
    assert_eq(hop.body, Some(b"again"))
    assert_eq(hdr(hop, "content-type"), "application/json")
  }
}

///|
async test "same-origin redirects keep Authorization and Cookie" {
  let mock = MockHttpClient::new()
    .redirect("http://h/a", "/b", status=302)
    .on("http://h/b", 200)
  ignore(
    send(
      mock,
      HttpRequest::get(
        "http://h/a",
        headers=[("Authorization", "Bearer t"), ("Cookie", "s=1")],
      ),
    ),
  )
  let hop = mock.requests()[1]
  assert_eq(hdr(hop, "authorization"), "Bearer t")
  assert_eq(hdr(hop, "cookie"), "s=1")
}

///|
async test "cross-origin redirect strips credentials for the rest of the chain" {
  // host change, then back to the original origin, then a scheme change
  let mock = MockHttpClient::new()
    .redirect("http://a.test/1", "http://b.test/2", status=302)
    .redirect("http://b.test/2", "http://a.test/3", status=302)
    .redirect("http://a.test/3", "https://a.test/4", status=307)
    .redirect("https://a.test/4", "https://a.test:8443/5", status=307)
    .on("https://a.test:8443/5", 200)
  let req = HttpRequest::get(
    "http://a.test/1",
    headers=[
      ("Authorization", "Bearer secret"),
      ("cookie", "sid=1"),
      ("PROXY-AUTHORIZATION", "Basic x"),
      ("Accept", "*/*"),
    ],
  )
  let r = send(mock, req)
  assert_eq(r.url, "https://a.test:8443/5")
  let hops = mock.requests()
  assert_eq(hops.length(), 5)
  // the first hop carries everything
  assert_eq(hdr(hops[0], "authorization"), "Bearer secret")
  assert_eq(hdr(hops[0], "cookie"), "sid=1")
  assert_eq(hdr(hops[0], "proxy-authorization"), "Basic x")
  // every later hop, including the one back on a.test, has none of them
  for i in 1..<5 {
    assert_eq(hdr(hops[i], "authorization"), "-")
    assert_eq(hdr(hops[i], "cookie"), "-")
    assert_eq(hdr(hops[i], "proxy-authorization"), "-")
    assert_eq(hdr(hops[i], "accept"), "*/*")
  }
}

///|
async test "port-only change is a different origin" {
  let mock = MockHttpClient::new()
    .redirect("http://a.test/", "http://a.test:8080/", status=302)
    .on("http://a.test:8080/", 200)
  ignore(
    send(
      mock,
      HttpRequest::get("http://a.test/", headers=[("Authorization", "x")]),
    ),
  )
  assert_eq(hdr(mock.requests()[1], "authorization"), "-")
}

///|
async test "redirect loop raises TooManyRedirects after max_hops" {
  let mock = MockHttpClient::new()
    .redirect("http://h/a", "/b", status=302)
    .redirect("http://h/b", "/a", status=302)
  let r = run(mock, HttpRequest::new(Get, "http://h/a", redirect=Follow(5)))
  assert_eq(err_of(r), Some(TooManyRedirects))
  // 1 original request + 5 followed redirects, then the 6th redirect fails
  assert_eq(mock.request_count(), 6)
}

///|
async test "Follow(n) allows exactly n redirects" {
  let mock = MockHttpClient::new()
    .redirect("http://h/0", "/1", status=302)
    .redirect("http://h/1", "/2", status=302)
    .on("http://h/2", 200)
  let ok = run(mock, HttpRequest::new(Get, "http://h/0", redirect=Follow(2)))
  assert_eq(status_of(ok), 200)
  let too_few = run(
    mock,
    HttpRequest::new(Get, "http://h/0", redirect=Follow(1)),
  )
  assert_eq(err_of(too_few), Some(TooManyRedirects))
  let none = run(mock, HttpRequest::new(Get, "http://h/0", redirect=Follow(0)))
  assert_eq(err_of(none), Some(TooManyRedirects))
}

///|
async test "Manual returns the redirect response itself" {
  let mock = MockHttpClient::new()
    .redirect("http://h/a", "/b", status=301)
    .on("http://h/b", 200)
  let r = send(mock, HttpRequest::new(Get, "http://h/a", redirect=Manual))
  assert_eq(r.status, 301)
  assert_eq(r.header("location"), Some("/b"))
  assert_eq(mock.request_count(), 1)
}

///|
async test "redirect to a non-http scheme is refused" {
  for target in ["ftp://h/x", "file:///etc/passwd", "javascript:alert(1)"] {
    let mock = MockHttpClient::new().redirect("http://h/a", target, status=302)
    assert_eq(
      err_of(run(mock, HttpRequest::get("http://h/a"))),
      Some(UnsupportedScheme),
    )
  }
  let bad = MockHttpClient::new().redirect("http://h/a", "http://[bad/", status=302)
  assert_eq(err_of(run(bad, HttpRequest::get("http://h/a"))), Some(InvalidUrl))
}

///|
async test "max_response_bytes is enforced on every hop" {
  let mock = MockHttpClient::new()
    .redirect("http://h/a", "/big", status=302)
    .on("http://h/big", 200, body=Bytes::make(11, b'x'))
  let small = HttpRequest::new(Get, "http://h/a", max_response_bytes=10)
  assert_eq(err_of(run(mock, small)), Some(ResponseTooLarge))
  let exact = HttpRequest::new(Get, "http://h/a", max_response_bytes=11)
  assert_eq(len_of(run(mock, exact)), 11)
  let zero = HttpRequest::new(Get, "http://h/a", max_response_bytes=-5)
  assert_eq(err_of(run(mock, zero)), Some(ResponseTooLarge))
}

///|
async test "invalid URL and scheme are reported before any request" {
  let mock = MockHttpClient::new()
  assert_eq(err_of(run(mock, HttpRequest::get("nonsense"))), Some(InvalidUrl))
  assert_eq(
    err_of(run(mock, HttpRequest::get("ftp://h/"))),
    Some(UnsupportedScheme),
  )
  assert_eq(mock.request_count(), 0)
}

///|
async test "header injection is rejected" {
  let mock = MockHttpClient::new().on("http://h/", 200)
  for bad in [
    ("X-A", "v\r\nX-B: evil"),
    ("X-A", "v\nx"),
    ("X A", "v"),
    ("", "v"),
    ("X:A", "v"),
  ] {
    match err_of(run(mock, HttpRequest::get("http://h/", headers=[bad]))) {
      Some(Network(_)) => ()
      _ => abort("header \{bad.0}: expected a Network error")
    }
  }
  assert_eq(mock.request_count(), 0)
  let m = run(mock, HttpRequest::new(Custom("GE T"), "http://h/"))
  assert_true(err_of(m) is Some(Network(_)))
}

///|
async test "no route and handler errors propagate" {
  let mock = MockHttpClient::new().route("http://h/t", _ => raise Timeout)
  assert_eq(err_of(run(mock, HttpRequest::get("http://h/t"))), Some(Timeout))
  match err_of(run(mock, HttpRequest::get("http://h/other"))) {
    Some(Network(m)) => assert_true(m.contains("no route"))
    _ => abort("expected a Network error")
  }
  let tls = MockHttpClient::new().route("https://h/", _ => raise Tls("untrusted"))
  assert_eq(
    err_of(run(tls, HttpRequest::get("https://h/"))),
    Some(Tls("untrusted")),
  )
}

///|
async test "routes can match a method and see the request" {
  let mock = MockHttpClient::new()
    .route(
      "http://h/echo",
      req => HttpResponse::new(200, body=req.body.unwrap_or(b"")),
      only=Some(Post),
    )
    .on("http://h/echo", 405)
  let post = send(mock, HttpRequest::post("http://h/echo", b"ping"))
  assert_eq(post.text(), "ping")
  assert_eq(send(mock, HttpRequest::get("http://h/echo")).status, 405)
}

///|
async test "a cancelled token stops the chain between hops" {
  let token = CancelToken::new()
  let mock = MockHttpClient::new()
    .route("http://h/a", _ => {
      token.cancel()
      HttpResponse::new(302, headers=[("Location", "/b")])
    })
    .on("http://h/b", 200)
  let first = run(mock, HttpRequest::get("http://h/a"), cancel=token)
  assert_eq(err_of(first), Some(Cancelled))
  assert_eq(mock.request_count(), 1)
  let pre = CancelToken::new()
  pre.cancel()
  let second = run(mock, HttpRequest::get("http://h/a"), cancel=pre)
  assert_eq(err_of(second), Some(Cancelled))
  assert_eq(mock.request_count(), 1)
}
