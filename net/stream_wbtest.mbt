///|
/// Collects what a streaming request delivered.
struct Seen {
  head : Ref[StreamHead?]
  chunks : Array[Bytes]
  progress : Array[HttpProgress]
}

///|
fn Seen::new() -> Seen {
  { head: Ref(None), chunks: [], progress: [], }
}

///|
fn Seen::text(self : Seen) -> String {
  let sb = StringBuilder()
  for c in self.chunks {
    sb.write_string(@utf8.decode_lossy(c))
  }
  sb.to_string()
}

///|
async fn stream_into(
  mock : MockHttpClient,
  req : HttpRequest,
  seen : Seen,
  cancel~ : CancelToken = CancelToken::new(),
  max_bytes~ : Int64? = None,
) -> HttpProgress raise HttpError {
  fetch_stream(
    mock,
    req,
    fn(ev) {
      match ev {
        Headers(h) => seen.head.val = Some(h)
        Chunk(b) => seen.chunks.push(b)
      }
    },
    cancel~,
    max_bytes~,
    on_progress=p => seen.progress.push(p),
  )
}

///|
async test "stream delivers head then chunks incrementally with progress" {
  let mock = MockHttpClient::new().on_stream(
    "https://s.test/dl",
    [b"abc", b"defg", b"hi"],
    headers=[("Content-Length", "9"), ("X-A", "1")],
  )
  let seen = Seen::new()
  let done = stream_into(mock, HttpRequest::get("https://s.test/dl"), seen)
  assert_eq(done, { bytes_received: 9L, total_bytes: Some(9L), })
  let h = seen.head.val.unwrap()
  assert_eq(h.status, 200)
  assert_eq(h.url, "https://s.test/dl")
  assert_eq(h.header("x-a"), Some("1"))
  assert_eq(h.content_length, Some(9L))
  assert_eq(seen.chunks.length(), 3)
  assert_eq(seen.text(), "abcdefghi")
  assert_eq(seen.progress.map(p => p.bytes_received), [0L, 3L, 7L, 9L])
  assert_true(seen.progress.all(p => p.total_bytes == Some(9L)))
}

///|
async test "chunked stream has no total; content-encoded bodies have none either" {
  let mock = MockHttpClient::new()
    .on_stream("https://s.test/c", [b"x", b"y"])
    .on_stream("https://s.test/gz", [b"x"], headers=[
      ("Content-Length", "20"),
      ("Content-Encoding", "gzip"),
    ])
  let a = Seen::new()
  ignore(stream_into(mock, HttpRequest::get("https://s.test/c"), a))
  assert_true(a.progress.all(p => p.total_bytes is None))
  let b = Seen::new()
  ignore(stream_into(mock, HttpRequest::get("https://s.test/gz"), b))
  assert_true(b.head.val.unwrap().content_length is None)
}

///|
async test "redirects are followed before the stream body, stripping credentials" {
  let mock = MockHttpClient::new()
    .redirect("https://a.test/old", "https://b.test/events", status=307)
    .on_stream("https://b.test/events", [b"one", b"two"])
  let seen = Seen::new()
  let req = HttpRequest::get("https://a.test/old", headers=[
    ("Authorization", "Bearer t"),
    ("X-Keep", "k"),
  ])
  ignore(stream_into(mock, req, seen))
  assert_eq(seen.head.val.unwrap().url, "https://b.test/events")
  assert_eq(seen.text(), "onetwo")
  // the redirect hop's head never reached the caller
  assert_eq(seen.progress.length(), 3)
  let reqs = mock.requests()
  assert_eq(reqs.length(), 2)
  assert_eq(reqs[1].header("authorization"), None)
  assert_eq(reqs[1].header("x-keep"), Some("k"))
}

///|
async test "redirect policy applies to streams: manual, too many" {
  let mock = MockHttpClient::new()
    .redirect("https://a.test/r", "/r")
    .redirect("https://a.test/m", "/x")
  let seen = Seen::new()
  let e = try
    stream_into(
      mock,
      HttpRequest::new(Get, "https://a.test/r", redirect=Follow(2)),
      seen,
    )
  catch {
    e => Some(e)
  } noraise {
    _ => None
  }
  assert_eq(e, Some(TooManyRedirects))
  assert_true(seen.head.val is None)
  // Manual: the 3xx itself is the (streamed) response
  let m = Seen::new()
  ignore(
    stream_into(
      mock,
      HttpRequest::new(Get, "https://a.test/m", redirect=Manual),
      m,
    ),
  )
  assert_eq(m.head.val.unwrap().status, 302)
}

///|
async test "max_bytes caps a stream" {
  let mock = MockHttpClient::new().on_stream("https://s.test/big", [
    b"aaaa", b"bbbb", b"cccc",
  ])
  let seen = Seen::new()
  let r = stream_into(
    mock,
    HttpRequest::get("https://s.test/big"),
    seen,
    max_bytes=Some(8L),
  ) catch {
    e =>
      HttpProgress::{
        bytes_received: -1L,
        total_bytes: Some(
          match e {
            ResponseTooLarge => 1
            _ => 2
          },
        ),
      }
  }
  assert_eq(r.bytes_received, -1L)
  assert_eq(r.total_bytes, Some(1L))
  assert_eq(seen.text(), "aaaabbbb")
  // unlimited by default
  let all = Seen::new()
  let done = stream_into(mock, HttpRequest::get("https://s.test/big"), all)
  assert_eq(done.bytes_received, 12L)
}

///|
async test "mid-stream failure and mid-stream cancellation" {
  let mock = MockHttpClient::new().route_stream("https://s.test/bad", _ => {
    MockStream::new(steps=[Chunk(b"ok"), Fail(Network("connection reset"))])
  })
  let seen = Seen::new()
  let r = stream_into(mock, HttpRequest::get("https://s.test/bad"), seen) catch {
    e =>
      HttpProgress::{
        bytes_received: 0L,
        total_bytes: Some(
          if e == Network("connection reset") {
            7L
          } else {
            0L
          },
        ),
      }
  }
  assert_eq(r.total_bytes, Some(7L))
  assert_eq(seen.text(), "ok")
  // cancel from inside the chunk callback: the next step observes it
  let mock2 = MockHttpClient::new().on_stream("https://s.test/inf", [
    b"1", b"2", b"3", b"4",
  ])
  let token = CancelToken::new()
  let got = []
  let outcome = fetch_stream(
    mock2,
    HttpRequest::get("https://s.test/inf"),
    fn(ev) {
      match ev {
        Chunk(b) => {
          got.push(@utf8.decode_lossy(b))
          if got.length() == 2 {
            token.cancel()
          }
        }
        Headers(_) => ()
      }
    },
    cancel=token,
  ) catch {
    e =>
      HttpProgress::{
        bytes_received: 0L,
        total_bytes: Some(if e == Cancelled { 1L } else { 0L }),
      }
  }
  assert_eq(outcome.total_bytes, Some(1L))
  assert_eq(got, ["1", "2"])
  // a callback may also abort by raising
  let stopped = fetch_stream(mock2, HttpRequest::get("https://s.test/inf"), fn(
    ev,
  ) raise HttpError {
    if ev is Chunk(_) {
      raise Timeout
    }
  }) catch {
    e =>
      HttpProgress::{
        bytes_received: 0L,
        total_bytes: Some(if e == Timeout { 1L } else { 0L }),
      }
  }
  assert_eq(stopped.total_bytes, Some(1L))
  // a pre-cancelled token never reaches the server
  let pre = CancelToken::new()
  pre.cancel()
  let n = mock2.request_count()
  let p = stream_into(
    mock2,
    HttpRequest::get("https://s.test/inf"),
    Seen::new(),
    cancel=pre,
  ) catch {
    _ => HttpProgress::{ bytes_received: -5L, total_bytes: None, }
  }
  assert_eq(p.bytes_received, -5L)
  assert_eq(mock2.request_count(), n)
}

///|
async test "a buffered send of a scripted stream concatenates it" {
  let mock = MockHttpClient::new().on_stream("https://s.test/b", [b"ab", b"cd"])
  let r = send(mock, HttpRequest::get("https://s.test/b"))
  assert_eq(r.text(), "abcd")
}

///|
async fn collect_sse(
  mock : MockHttpClient,
  req : HttpRequest,
) -> (Array[SseEvent], HttpError?) {
  let events = []
  fetch_sse(mock, req, fn(e) { events.push(e) }) catch {
    e => return (events, Some(e))
  }
  (events, None)
}

///|
async test "fetch_sse parses events split across chunks and sets headers" {
  let mock = MockHttpClient::new().on_stream(
    "https://s.test/sse",
    [b"event: a\nda", b"ta: h\xC3", b"\xA9llo\n\ndata: 2\n", b"\n: ping\n\n"],
    headers=[("Content-Type", "text/event-stream; charset=utf-8")],
  )
  let (events, err) = collect_sse(mock, HttpRequest::get("https://s.test/sse"))
  assert_eq(err, None)
  assert_eq(events, [
    { event: "a", data: "héllo", id: None, retry: None, },
    { event: "message", data: "2", id: None, retry: None, },
  ])
  let sent = mock.requests()[0]
  assert_eq(sent.header("accept"), Some("text/event-stream"))
  assert_eq(sent.header("cache-control"), Some("no-cache"))
  // caller-supplied Accept is kept
  let custom = HttpRequest::get("https://s.test/sse", headers=[
    ("accept", "text/x"),
  ])
  ignore(collect_sse(mock, custom))
  assert_eq(mock.requests()[1].header("accept"), Some("text/x"))
}

///|
async test "fetch_sse rejects a non-event-stream response and bad status" {
  let mock = MockHttpClient::new()
    .on_stream("https://s.test/html", [b"data: x\n\n"], headers=[
      ("Content-Type", "text/html"),
    ])
    .on_stream("https://s.test/404", [b"nope"], status=404, headers=[
      ("Content-Type", "text/event-stream"),
    ])
  let (e1, err1) = collect_sse(mock, HttpRequest::get("https://s.test/html"))
  assert_true(err1 is Some(Network(_)))
  assert_eq(e1.length(), 0)
  let (_, err2) = collect_sse(mock, HttpRequest::get("https://s.test/404"))
  assert_true(err2 is Some(Network(_)))
}

///|
async test "fetch_sse mid-stream error keeps the events already delivered" {
  let mock = MockHttpClient::new().route_stream("https://s.test/e", _ => {
    MockStream::new(headers=[("Content-Type", "text/event-stream")], steps=[
      Chunk(b"data: 1\n\ndata: 2\n\n"),
      Fail(Network("reset")),
      Chunk(b"data: 3\n\n"),
    ])
  })
  let (events, err) = collect_sse(mock, HttpRequest::get("https://s.test/e"))
  assert_eq(events.map(e => e.data), ["1", "2"])
  assert_eq(err, Some(Network("reset")))
}
