///|
/// A loopback HTTP server for the native-backend integration tests. Routes:
///
/// - `/hello`            200 `hello`, headers `X-Test: yes` and a duplicate `X-Dup`
/// - `/echo`             200 with the request body; `X-Method`, `X-Content-Type`
/// - `/headers`          200 listing every request header as `name: value` lines
/// - `/status/<code>`    that status with body `status <code>`
/// - `/r/<code>/<path>`  a redirect with `Location: /<path>`
/// - `/xo/<code>`        a redirect to `/headers` on the *other* server (cross-origin)
/// - `/loop`             redirects to itself forever
/// - `/slow`             waits 1 s, then 200 `slow`
/// - `/hang`             never answers
/// - `/big/<n>`          200 with n bytes of `x`
/// - `/empty`            200 with an empty body
/// - `/cookie`           sets a cookie; `/headers` then must not see it back
///
/// Streaming routes (each write is flushed, so the client sees it at once). They
/// answer `text/event-stream`: NSURLSession (macOS) may hold back the first
/// small pieces of other content types until it has a few hundred bytes, so a
/// test of *incremental* delivery has to use a type it streams immediately:
///
/// - `/stream/gated`     chunked: `first\n`, then waits for `gate` and sends `second\n`
///                       (`chunk2_sent` records that it did, so a test can prove
///                       the first chunk arrived before the second existed)
/// - `/sse`              `text/event-stream`: 3 events 40 ms apart, one split mid-UTF-8
/// - `/dl/<n>`           `Content-Length: n` body of `n` bytes in 8 pieces, 20 ms apart
/// - `/infinite`         chunked `tick\n` every 20 ms until the client goes away
///                       (`infinite_open` counts the connections still being served)
/// - `/trunc`            declares `Content-Length: 1000`, sends 8 bytes, then drops the connection
///                       (a chunked body cut short is not reliably an error: NSURLSession reports a clean end)
pub struct TestServer {
  port : Int32
  other_port : Ref[Int32]
  hits : Ref[Int32]
  /// The last `Cookie` header any request carried (for the cookie-leak test).
  last_cookie : Ref[String?]
  /// `/stream/gated` waits for this before it sends its second chunk.
  gate : Ref[Bool]
  /// True once `/stream/gated` has written its second chunk.
  chunk2_sent : Ref[Bool]
  /// Connections currently inside `/infinite` (0 once every client is gone).
  infinite_open : Ref[Int32]
}

///|
pub fn TestServer::url(self : TestServer, path : String) -> String {
  "http://127.0.0.1:\{self.port}\{path}"
}

///|
/// The number of requests this server has started handling.
pub fn TestServer::hits(self : TestServer) -> Int32 {
  self.hits.val
}

///|
fn hmap(
  headers : Array[(String, String)],
) -> Map[@http.CaseInsensitiveString, String] {
  let m : Map[@http.CaseInsensitiveString, String] = Map([])
  for h in headers {
    m[@http.CaseInsensitiveString(h.0)] = h.1
  }
  m
}

///|
async fn reply(
  conn : @http.ServerConnection,
  code : Int32,
  body : Bytes,
  headers~ : Array[(String, String)] = [],
  head~ : Bool = false,
) -> Unit {
  let all = [("Content-Length", body.length().to_string())]
  for h in headers {
    all.push(h)
  }
  conn.send_response(code, "T", extra_headers=hmap(all))
  // a response to HEAD carries the headers (including Content-Length) but no body
  if body.length() > 0 && !head {
    conn.write(body)
  }
  conn.end_response()
}

///|
/// Start a streaming (chunked unless `length` is given) response.
async fn stream_head(
  conn : @http.ServerConnection,
  content_type : String,
  length~ : Int32? = None,
) -> Unit {
  let headers = [("Content-Type", content_type)]
  match length {
    Some(n) => headers.push(("Content-Length", n.to_string()))
    None => ()
  }
  conn.send_response(200, "T", extra_headers=hmap(headers))
  conn.flush_partial_data()
}

///|
async fn stream_write(conn : @http.ServerConnection, data : Bytes) -> Unit {
  conn.write(data)
  conn.flush_partial_data()
}

///|
fn int_after(path : String, prefix : String) -> Int32 {
  let rest = path[prefix.length():].to_owned()
  let mut n = 0
  for c in rest {
    if c < '0' || c > '9' {
      break
    }
    n = n * 10 + (c.to_int() - 48)
  }
  n
}

///|
async fn serve(
  srv : TestServer,
  req : @http.RequestHeader,
  conn : @http.ServerConnection,
) -> Unit {
  srv.hits.val += 1
  let body = conn.read_all()
  let path = req.path
  let head = req.meth == Head
  let cookie_key = @http.CaseInsensitiveString("cookie")
  srv.last_cookie.val = req.headers.get(cookie_key)
  if path == "/hello" {
    reply(
      conn,
      200,
      b"hello",
      headers=[("X-Test", "yes"), ("X-Dup", "1"), ("X-Dup", "2")],
      head~,
    )
  } else if path == "/echo" {
    let ct = req.headers.get(@http.CaseInsensitiveString("content-type"))
    reply(conn, 200, body, headers=[
      ("X-Method", req.meth.to_string()),
      ("X-Content-Type", ct.unwrap_or("-")),
    ])
  } else if path == "/headers" {
    let sb = StringBuilder()
    for k, v in req.headers {
      sb.write_string("\{k.to_string().to_lower()}: \{v}\n")
    }
    reply(conn, 200, @utf8.encode(sb.to_string()), headers=[
      ("X-Method", req.meth.to_string()),
    ])
  } else if path.has_prefix("/status/") {
    let code = int_after(path, "/status/")
    reply(conn, code, @utf8.encode("status \{code}"))
  } else if path.has_prefix("/r/") {
    let code = int_after(path, "/r/")
    let rest = path["/r/".length():].to_owned()
    let target = match rest.find("/") {
      Some(i) => rest[i:].to_owned()
      None => "/hello"
    }
    reply(conn, code, b"", headers=[
      ("Location", target),
      ("X-Method", req.meth.to_string()),
    ])
  } else if path.has_prefix("/xo/") {
    let code = int_after(path, "/xo/")
    reply(conn, code, b"", headers=[
      ("Location", "http://127.0.0.1:\{srv.other_port.val}/headers"),
    ])
  } else if path == "/loop" {
    reply(conn, 302, b"", headers=[("Location", "/loop")])
  } else if path == "/slow" {
    @async.sleep(1000)
    reply(conn, 200, b"slow")
  } else if path == "/hang" {
    @async.sleep(600000)
  } else if path.has_prefix("/big/") {
    let n = int_after(path, "/big/")
    reply(conn, 200, Bytes::make(n, b'x'))
  } else if path == "/empty" {
    reply(conn, 200, b"")
  } else if path == "/stream/gated" {
    stream_head(conn, "text/event-stream")
    stream_write(conn, b"first\n")
    let mut waited = 0
    while !srv.gate.val && waited < 8000 {
      @async.sleep(10)
      waited += 10
    }
    srv.chunk2_sent.val = true
    stream_write(conn, b"second\n")
    conn.end_response()
  } else if path == "/sse" {
    stream_head(conn, "text/event-stream")
    stream_write(conn, b": hello\n\nid: 1\nevent: first\ndata: one\n\n")
    @async.sleep(40)
    // "é" (C3 A9) split across two writes, and the CR LF of the blank line too
    stream_write(conn, b"id: 2\ndata: h\xC3")
    @async.sleep(40)
    stream_write(conn, b"\xA9llo\r")
    @async.sleep(40)
    stream_write(conn, b"\n\r\n: ping\n\ndata: a\ndata: b\nretry: 2500\n\n")
    conn.end_response()
  } else if path.has_prefix("/dl/") {
    let n = int_after(path, "/dl/")
    stream_head(conn, "application/octet-stream", length=Some(n))
    let piece = n / 8
    let mut sent = 0
    for i in 0..<8 {
      let len = if i == 7 { n - sent } else { piece }
      stream_write(conn, Bytes::make(len, b'd'))
      sent += len
      @async.sleep(20)
    }
    conn.end_response()
  } else if path == "/infinite" {
    stream_head(conn, "text/event-stream")
    srv.infinite_open.val += 1
    defer {
      srv.infinite_open.val -= 1
    }
    while true {
      stream_write(conn, b"tick\n")
      @async.sleep(20)
    }
  } else if path == "/trunc" {
    stream_head(conn, "text/event-stream", length=Some(1000))
    stream_write(conn, b"partial\n")
    @async.sleep(50)
    conn.close()
  } else if path == "/cookie" {
    reply(conn, 200, b"set", headers=[("Set-Cookie", "session=abc123; Path=/")])
  } else {
    reply(conn, 404, @utf8.encode("no route \{path}"))
  }
}

///|
/// Run `f` with two loopback servers `a` and `b` (different ports, so `a`'s
/// `/xo/<code>` redirects are cross-origin), then shut both down.
pub async fn with_servers(f : async (TestServer, TestServer) -> Unit) -> Unit {
  @async.with_task_group(group => {
    let sa = @http.Server(@socket.Addr::parse("127.0.0.1:0"))
    let sb = @http.Server(@socket.Addr::parse("127.0.0.1:0"))
    let a = {
      port: sa.local_addr().port.to_int(),
      other_port: Ref(0),
      hits: Ref(0),
      last_cookie: Ref(None),
      gate: Ref(false),
      chunk2_sent: Ref(false),
      infinite_open: Ref(0),
    }
    let b = {
      port: sb.local_addr().port.to_int(),
      other_port: Ref(0),
      hits: Ref(0),
      last_cookie: Ref(None),
      gate: Ref(false),
      chunk2_sent: Ref(false),
      infinite_open: Ref(0),
    }
    a.other_port.val = b.port
    b.other_port.val = a.port
    group.spawn_bg(no_wait=true, () => {
      sa.run_forever((req, conn) => serve(a, req, conn))
    })
    group.spawn_bg(no_wait=true, () => {
      sb.run_forever((req, conn) => serve(b, req, conn))
    })
    f(a, b)
    group.return_immediately()
  })
}

///|
/// Run `f` with one loopback server.
pub async fn with_server(f : async (TestServer) -> Unit) -> Unit {
  with_servers((a, _) => f(a))
}

///|
/// A port with nothing listening on it (it was bound, then released).
pub async fn closed_port() -> Int32 {
  let s = @socket.TcpServer(@socket.Addr::parse("127.0.0.1:0"))
  let port = s.local_addr().port.to_int()
  s.close()
  port
}
