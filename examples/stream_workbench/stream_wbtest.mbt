///|
/// Run `run_stream` against `mock` and collect what it reports.
async fn collect(
  mock : @net.MockHttpClient,
  url : String,
  token~ : String = "",
  cancel~ : @net.CancelToken = @net.CancelToken::new(),
) -> Array[StreamEvent] {
  let out : Array[StreamEvent] = []
  run_stream(mock, url, token, cancel, ev => out.push(ev))
  out
}

///|
/// The model after applying every report (what the window would show).
fn replay(events : Array[StreamEvent]) -> Model {
  let mut m = model_begin(initial_model(), "http://s.test/e")
  for ev in events {
    m = model_apply(m, ev)
  }
  m
}

///|
async test "SSE: events split across chunks, progress and the final state" {
  let mock = @net.MockHttpClient::new().on_stream(
    "http://s.test/e",
    [
      b": hello\n\nevent: tick\ndata: {\"n\":1}\n\nevent: ti", b"ck\ndata: {\"n\":2}\n\n",
      b"event: done\ndata: bye\n\n",
    ],
    headers=[("Content-Type", "text/event-stream; charset=utf-8")],
  )
  let events = collect(mock, "http://s.test/e")
  assert_true(events[0] is Opened(200, _, -1))
  assert_true(events[events.length() - 1] == Finished)
  let m = replay(events)
  assert_true(m.phase == Done)
  assert_eq(m.rows.map(r => r.kind), ["tick", "tick", "done"])
  assert_eq(m.rows.map(r => r.text), ["{\"n\":1}", "{\"n\":2}", "bye"])
  assert_eq(m.rows[0].src, "sse")
  assert_eq(m.events, 3)
  assert_true(m.bytes > 0)
  // progress follows every chunk
  let progress = events.filter(e => e is Progress(_, _))
  assert_true(progress.length() >= 3)
}

///|
async test "the request: stream media types, user agent and the bearer token" {
  let mock = @net.MockHttpClient::new().on_stream(
    "http://s.test/e",
    [b"data: x\n\n"],
    headers=[("Content-Type", "text/event-stream")],
  )
  ignore(collect(mock, "http://s.test/e", token="  s3cret "))
  let req = mock.requests()[0]
  let find = fn(name : String) {
    for h in req.headers {
      if h.0.to_lower() == name {
        return Some(h.1)
      }
    }
    None
  }
  assert_eq(find("authorization"), Some("Bearer s3cret"))
  assert_eq(find("user-agent"), Some(user_agent))
  assert_true(find("accept").unwrap().contains("text/event-stream"))
  // no token, no header
  let mock2 = @net.MockHttpClient::new().on_stream("http://s.test/e", [b"x\n"])
  ignore(collect(mock2, "http://s.test/e"))
  assert_true(
    mock2.requests()[0].headers.all(h => h.0.to_lower() != "authorization"),
  )
}

///|
async test "NDJSON / text bodies become line rows, even across chunk and UTF-8 boundaries" {
  let text = "{\"a\":1}\nhéllo wörld\n"
  let bytes = @utf8.encode(text)
  // cut inside the two-byte `é`
  let cut = 11
  let mock = @net.MockHttpClient::new().on_stream(
    "http://s.test/lines",
    [bytes[:cut].to_owned(), bytes[cut:].to_owned(), b"last without newline"],
    headers=[
      ("Content-Type", "application/x-ndjson"),
      ("Content-Length", "\{bytes.length() + 20}"),
    ],
  )
  let events = collect(mock, "http://s.test/lines")
  assert_true(events[0] is Opened(200, "application/x-ndjson", _))
  let m = replay(events)
  assert_eq(m.rows.map(r => r.text), [
    "{\"a\":1}", "héllo wörld", "last without newline",
  ])
  assert_eq(m.rows[0].kind, "line")
  assert_eq(m.rows[0].src, "line")
  assert_eq(m.total, bytes.length() + 20)
  assert_true(progress_value(m) > 0.99)
}

///|
async test "an unterminated last SSE event is flushed at the end" {
  let mock = @net.MockHttpClient::new().on_stream(
    "http://s.test/e",
    [b"event: a\ndata: 1\n\nevent: b\ndata: 2"],
    headers=[("Content-Type", "text/event-stream")],
  )
  let m = replay(collect(mock, "http://s.test/e"))
  assert_eq(m.rows.map(r => r.kind), ["a", "b"])
  assert_true(m.phase == Done)
}

///|
async test "errors: an HTTP status, a mid-stream failure and a dead host" {
  let mock = @net.MockHttpClient::new()
    .route_stream("http://s.test/503", _ => {
      @net.MockStream::new(
        status=503,
        headers=[("Content-Type", "application/json")],
        steps=[Chunk(b"{\"error\":\"down\"}")],
      )
    })
    .route_stream("http://s.test/mid", _ => {
      @net.MockStream::new(headers=[("Content-Type", "text/event-stream")], steps=[
        Chunk(b"data: 1\n\n"),
        Fail(Network("connection reset")),
      ])
    })
  let bad = replay(collect(mock, "http://s.test/503"))
  assert_true(bad.phase == Failed)
  assert_eq(bad.error, "The server answered HTTP 503.")
  assert_eq(bad.rows.length(), 0)
  let mid = replay(collect(mock, "http://s.test/mid"))
  assert_true(mid.phase == Failed)
  assert_eq(mid.error, "Network error: connection reset")
  assert_eq(mid.rows.length(), 1)
  let dead = replay(collect(mock, "http://s.test/none"))
  assert_true(dead.phase == Failed)
  assert_true(dead.error.contains("Network error"))
}

///|
async test "Cancel: a cancelled token ends the run without reporting a failure" {
  let mock = @net.MockHttpClient::new().on_stream(
    "http://s.test/e",
    [b"data: 1\n\n", b"data: 2\n\n"],
    headers=[("Content-Type", "text/event-stream")],
  )
  let cancel = @net.CancelToken::new()
  cancel.cancel()
  let events = collect(mock, "http://s.test/e", cancel~)
  assert_false(events.any(e => e is Failed(_)))
  assert_false(events.any(e => e == Finished))
  // cancelled in the middle: whatever arrived stays, nothing after
  let cancel2 = @net.CancelToken::new()
  let out : Array[StreamEvent] = []
  run_stream(mock, "http://s.test/e", "", cancel2, fn(ev) {
    out.push(ev)
    if ev is Items(_) {
      cancel2.cancel()
    }
  })
  assert_false(out.any(e => e is Failed(_)))
  assert_eq(out.filter(e => e is Items(_)).length(), 1)
}

///|
test "error_of_http words every failure for the banner" {
  assert_eq(
    error_of_http(Timeout),
    "The stream stayed silent too long (timed out).",
  )
  assert_eq(
    error_of_http(Tls("bad cert")),
    "Secure connection failed (bad cert)",
  )
  assert_eq(
    error_of_http(UnsupportedScheme),
    "Only http and https URLs are supported.",
  )
  assert_eq(error_of_http(Cancelled), "Stopped")
}
