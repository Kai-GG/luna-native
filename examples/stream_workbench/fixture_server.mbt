///|
/// A loopback HTTP server for `--fixture` and the native tests: the streams
/// the workbench is built for, deterministic and offline. Every write is
/// flushed, so the client sees each piece as it is produced. Routes:
///
/// - `/events`   `text/event-stream`: a comment, a `hello` event, six `tick`
///               events (`id` 1..6, 60 ms apart) and a closing `done` event
/// - `/lines`    `application/x-ndjson` with a `Content-Length`: ten JSON lines
///               40 ms apart, so the progress bar is determinate
/// - `/secure`   like `/events` with three events, but only with
///               `Authorization: Bearer fixture-token`; `401` otherwise
/// - `/forever`  `text/event-stream`: a `tick` every 100 ms until the client
///               disconnects (the Stop button's test)
/// - `/fail`     `503`
pub struct FixtureServer {
  port : Int32
  hits : Ref[Int32]
  /// Every request target seen, in order.
  log : Ref[Array[String]]
  /// The `Authorization` header of the last request (`""` if it had none).
  last_auth : Ref[String]
  /// Connections currently inside `/forever`.
  forever_open : Ref[Int32]
}

///|
pub let fixture_token : String = "fixture-token"

///|
pub fn FixtureServer::base_url(self : FixtureServer) -> String {
  "http://127.0.0.1:\{self.port}"
}

///|
pub fn FixtureServer::hits(self : FixtureServer) -> Int32 {
  self.hits.val
}

///|
pub fn FixtureServer::requests(self : FixtureServer) -> Array[String] {
  self.log.val
}

///|
pub fn FixtureServer::last_authorization(self : FixtureServer) -> String {
  self.last_auth.val
}

///|
pub fn FixtureServer::forever_connections(self : FixtureServer) -> Int32 {
  self.forever_open.val
}

///|
fn headers_of(
  items : Array[(String, String)],
) -> Map[@http.CaseInsensitiveString, String] {
  let m : Map[@http.CaseInsensitiveString, String] = Map([])
  for h in items {
    m[@http.CaseInsensitiveString(h.0)] = h.1
  }
  m
}

///|
async fn begin_stream(
  conn : @http.ServerConnection,
  content_type : String,
  length~ : Int32? = None,
) -> Unit {
  let headers = [("Content-Type", content_type)]
  match length {
    Some(n) => headers.push(("Content-Length", n.to_string()))
    None => ()
  }
  conn.send_response(200, "OK", extra_headers=headers_of(headers))
  conn.flush_partial_data()
}

///|
async fn put(conn : @http.ServerConnection, text : String) -> Unit {
  conn.write(@utf8.encode(text))
  conn.flush_partial_data()
}

///|
async fn reply_plain(
  conn : @http.ServerConnection,
  code : Int32,
  text : String,
) -> Unit {
  let body = @utf8.encode(text)
  conn.send_response(
    code,
    "Fixture",
    extra_headers=headers_of([
      ("Content-Type", "application/json"),
      ("Content-Length", body.length().to_string()),
    ]),
  )
  conn.write(body)
  conn.end_response()
}

///|
fn event_text(name : String, data : String, id~ : Int32 = 0) -> String {
  (if id > 0 { "id: \{id}\n" } else { "" }) +
  "event: \{name}\ndata: \{data}\n\n"
}

///|
/// The body of `/lines`, one JSON object per line.
pub fn fixture_lines() -> Array[String] {
  let out : Array[String] = []
  for i in 1..<11 {
    let level = if i % 5 == 0 { "WARN" } else { "INFO" }
    out.push(
      "{\"seq\":\{i},\"level\":\"\{level}\",\"msg\":\"fixture line \{i}\",\"link\":\"https://example.com/lines/\{i}\"}\n",
    )
  }
  out
}

///|
async fn serve_events(conn : @http.ServerConnection, count : Int32) -> Unit {
  begin_stream(conn, "text/event-stream")
  put(conn, ": fixture stream\n\n")
  put(
    conn,
    event_text("hello", "{\"server\":\"luna-fixture\",\"stream\":\"events\"}"),
  )
  for i in 1..<=count {
    @async.sleep(60)
    put(
      conn,
      event_text(
        "tick",
        "{\"n\":\{i},\"message\":\"fixture tick \{i}\",\"link\":\"https://example.com/events/\{i}\"}",
        id=i,
      ),
    )
  }
  @async.sleep(60)
  put(conn, event_text("done", "{\"total\":\{count}}"))
  conn.end_response()
}

///|
async fn serve_fixture(
  srv : FixtureServer,
  req : @http.RequestHeader,
  conn : @http.ServerConnection,
) -> Unit {
  srv.hits.val += 1
  conn.skip_request_body()
  let target = req.path
  srv.log.val.push(target)
  srv.last_auth.val = req.headers
    .get(@http.CaseInsensitiveString("Authorization"))
    .unwrap_or("")
  let path = match target.find("?") {
    Some(i) => target[:i].to_owned()
    None => target
  }
  if path == "/events" {
    serve_events(conn, 6)
  } else if path == "/lines" {
    let lines = fixture_lines()
    let mut total = 0
    for l in lines {
      total += @utf8.encode(l).length()
    }
    begin_stream(conn, "application/x-ndjson", length=Some(total))
    for l in lines {
      put(conn, l)
      @async.sleep(40)
    }
    conn.end_response()
  } else if path == "/secure" {
    if srv.last_auth.val == "Bearer \{fixture_token}" {
      serve_events(conn, 3)
    } else {
      reply_plain(conn, 401, "{\"error\":\"unauthorized\"}")
    }
  } else if path == "/forever" {
    begin_stream(conn, "text/event-stream")
    srv.forever_open.val += 1
    defer {
      srv.forever_open.val -= 1
    }
    let mut i = 1
    while true {
      put(
        conn,
        event_text(
          "tick",
          "{\"n\":\{i},\"message\":\"forever tick \{i}\"}",
          id=i,
        ),
      )
      i += 1
      @async.sleep(100)
    }
  } else if path == "/fail" {
    reply_plain(conn, 503, "{\"error\":\"unavailable\"}")
  } else {
    reply_plain(conn, 404, "{\"error\":\"no route \{path}\"}")
  }
}

///|
/// Start the fixture server on a free loopback port (or `port`) as a
/// background task of `group` and return it; the group's end stops it.
pub async fn start_fixture_server(
  group : @async.TaskGroup,
  port~ : Int32 = 0,
) -> FixtureServer {
  let server = @http.Server(@socket.Addr::parse("127.0.0.1:\{port}"))
  let srv = {
    port: server.local_addr().port.to_int(),
    hits: Ref(0),
    log: Ref([]),
    last_auth: Ref(""),
    forever_open: Ref(0),
  }
  group.spawn_bg(no_wait=true, async fn() {
    server.run_forever(async fn(req, conn) { serve_fixture(srv, req, conn) })
  })
  srv
}
