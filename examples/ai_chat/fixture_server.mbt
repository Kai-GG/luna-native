///|
/// Loopback HTTP SSE + WebSocket fixture servers for `--fixture` mode and
/// native integration tests:
/// - HTTP `POST /v1/chat/completions` streams OpenAI-compatible SSE chunks
/// - WebSocket `ws://127.0.0.1:<ws_port>/ws` upgrades with RFC 6455 and echoes
///   messages with a `[room]` prefix after greeting the client.

///|
pub struct FixtureServer {
  http_port : Int32
  ws_port : Int32
  http_hits : Ref[Int32]
  ws_hits : Ref[Int32]
  last_auth : Ref[String]
}

///|
pub fn FixtureServer::http_base(self : FixtureServer) -> String {
  "http://127.0.0.1:\{self.http_port}"
}

///|
pub fn FixtureServer::ws_url(self : FixtureServer) -> String {
  "ws://127.0.0.1:\{self.ws_port}/ws"
}

///|
fn fixture_headers(
  items : Array[(String, String)],
) -> Map[@http.CaseInsensitiveString, String] {
  let m : Map[@http.CaseInsensitiveString, String] = Map([])
  for h in items {
    m[@http.CaseInsensitiveString(h.0)] = h.1
  }
  m
}

///|
fn sse_delta_line(delta : String) -> String {
  let d : Map[String, Json] = Map([])
  d["content"] = Json::string(delta)
  let choice : Map[String, Json] = Map([])
  choice["index"] = Json::number(0.0)
  choice["delta"] = Json::object(d)
  let root : Map[String, Json] = Map([])
  root["id"] = Json::string("chatcmpl-luna-fixture")
  root["choices"] = Json::array([Json::object(choice)])
  "data: " + Json::object(root).stringify() + "\n\n"
}

///|
async fn handle_http_fixture(
  srv : FixtureServer,
  req : @http.RequestHeader,
  conn : @http.ServerConnection,
) -> Unit {
  srv.http_hits.val += 1
  match req.headers.get(@http.CaseInsensitiveString("authorization")) {
    Some(v) => srv.last_auth.val = v
    None => srv.last_auth.val = ""
  }
  // drain request body if present
  ignore(conn.read_all() catch { _ => b"" })
  if req.path == "/v1/chat/completions" {
    conn.send_response(
      200,
      "OK",
      extra_headers=fixture_headers([
        ("Content-Type", "text/event-stream"),
        ("Cache-Control", "no-cache"),
      ]),
    )
    conn.flush_partial_data()
    let pieces = [
      "### Fixture SSE Stream\n\n",
      "Connected to the local **OpenAI-compatible** loopback server.\n\n",
      "```moonbit\nfn ok() -> Bool { true }\n```\n\n",
      "Read more at [Luna Native](https://github.com/Kai-GG/luna-native).",
    ]
    for p in pieces {
      conn.write(@utf8.encode(sse_delta_line(p)))
      conn.flush_partial_data()
      @async.sleep(25)
    }
    conn.write(@utf8.encode("data: [DONE]\n\n"))
    conn.flush_partial_data()
    conn.end_response()
  } else {
    let body = @utf8.encode("{\"error\":\"not found\"}")
    conn.send_response(
      404,
      "Not Found",
      extra_headers=fixture_headers([
        ("Content-Type", "application/json"),
        ("Content-Length", body.length().to_string()),
      ]),
    )
    conn.write(body)
    conn.end_response()
  }
}

///|
fn find_header_end(buf : Array[Byte]) -> Int? {
  let n = buf.length()
  if n < 4 {
    return None
  }
  for i in 0..<(n - 3) {
    if buf[i] == b'\r' &&
      buf[i + 1] == b'\n' &&
      buf[i + 2] == b'\r' &&
      buf[i + 3] == b'\n' {
      return Some(i + 4)
    }
  }
  None
}

///|
async fn handle_ws_client(srv : FixtureServer, tcp : @socket.Tcp) -> Unit {
  defer tcp.close()
  srv.ws_hits.val += 1
  let buf : Array[Byte] = []
  let mut head_end : Int? = None
  while head_end is None && buf.length() < 8192 {
    let chunk = tcp.read() catch { _ => None }
    match chunk {
      None => return
      Some(b) => {
        for x in b {
          buf.push(x)
        }
        head_end = find_header_end(buf)
      }
    }
  }
  guard head_end is Some(end) else { return }
  let head_bytes = Bytes::from_array(buf[:end])
  let rest_bytes = Bytes::from_array(buf[end:])
  let lines = @utf8.decode_lossy(head_bytes[:])
    .split("\r\n")
    .map(fn(s) { s.to_owned() })
    .collect()
  let mut ws_key = ""
  for i in 1..<lines.length() {
    let l = lines[i]
    match l.find(":") {
      Some(k) => {
        let name = l[:k].to_owned().to_lower()
        let v = l[k + 1:].to_owned().trim(chars=" \t").to_owned()
        if name == "sec-websocket-key" {
          ws_key = v
        }
      }
      None => ()
    }
  }
  if ws_key == "" {
    ignore(
      tcp.write(@utf8.encode("HTTP/1.1 400 Bad Request\r\nContent-Length: 0\r\n\r\n")) catch {
        _ => ()
      },
    )
    return
  }
  let accept = @net.ws_accept_key(ws_key)
  let resp = "HTTP/1.1 101 Switching Protocols\r\nUpgrade: websocket\r\nConnection: Upgrade\r\nSec-WebSocket-Accept: \{accept}\r\n\r\n"
  tcp.write(@utf8.encode(resp)) catch {
    _ => return
  }
  // Welcome greeting
  let welcome = @net.encode_frame(
    @net.WsOpcode::Text,
    @utf8.encode("Joined #luna-collab loopback room."),
  )
  tcp.write(welcome) catch {
    _ => return
  }
  let parser = @net.WsFrameParser::new(expect_masked=true)
  let assembler = @net.WsAssembler::new()
  let mut first = rest_bytes
  while true {
    let data = if first.length() > 0 {
      let d = first
      first = b""
      d
    } else {
      match (tcp.read() catch { _ => None }) {
        Some(b) if b.length() > 0 => b
        _ => break
      }
    }
    let frames = parser.feed(data) catch { _ => break }
    let mut stop = false
    for f in frames {
      let ev = assembler.push(f) catch { _ => { stop = true; None } }
      match ev {
        Some(@net.WsInbound::TextMsg(s)) => {
          let reply = @net.encode_frame(
            @net.WsOpcode::Text,
            @utf8.encode("Peer echo: \{s}"),
          )
          tcp.write(reply) catch {
            _ => { stop = true }
          }
        }
        Some(@net.WsInbound::PingFrame(p)) => {
          let pong = @net.encode_frame(@net.WsOpcode::Pong, p)
          tcp.write(pong) catch {
            _ => { stop = true }
          }
        }
        Some(@net.WsInbound::CloseFrame(code~, reason~)) => {
          let reply = @net.encode_frame(
            @net.WsOpcode::Close,
            @net.encode_close_payload(if code < 0 { 1000 } else { code }, reason),
          )
          tcp.write(reply) catch {
            _ => ()
          }
          stop = true
        }
        _ => ()
      }
      if stop {
        break
      }
    }
    if stop {
      break
    }
  }
}

///|
/// Start the loopback HTTP SSE and WebSocket fixture servers inside `group`.
pub async fn start_fixture_server(group : @async.TaskGroup) -> FixtureServer {
  let http_srv = @http.Server(@socket.Addr::parse("127.0.0.1:0"))
  let http_port = http_srv.local_addr().port.to_int()

  let ws_listener = @socket.TcpServer(@socket.Addr::parse("127.0.0.1:0"))
  let ws_port = ws_listener.local_addr().port.to_int()

  let srv : FixtureServer = {
    http_port,
    ws_port,
    http_hits: Ref(0),
    ws_hits: Ref(0),
    last_auth: Ref(""),
  }
  group.spawn_bg(no_wait=true, allow_failure=true, async fn() {
    http_srv.run_forever(async fn(req, conn) {
      handle_http_fixture(srv, req, conn)
    })
  })
  group.spawn_bg(no_wait=true, allow_failure=true, async fn() {
    ws_listener.run_forever(async fn(tcp) { handle_ws_client(srv, tcp) })
  })
  srv
}
