///|
/// A loopback WebSocket server (RFC 6455, written on the portable codec in
/// `net/ws_frame.mbt`) for the native-backend integration tests. Routes (by
/// request path):
///
/// - `/echo`             echoes text and binary messages; picks `chat.v2`, else
///                       `chat.v1`, from the client's offered subprotocols
/// - `/headers`          first sends one text message listing every request header
///                       (`name: value` lines, names lower-cased), then echoes
/// - `/send/<n>`         first sends an `n`-byte binary message as 10,000-byte
///                       fragments with a ping in the middle, then echoes
/// - `/server-ping`      first sends a ping (`srv-ping`) and records the pong, then echoes
/// - `/server-close/<c>` after the first client message sends `bye-soon`, then closes
///                       with code `c` and reason `server says bye`, then waits for
///                       the client's close frame
/// - `/reject/<status>`  answers with that HTTP status instead of upgrading
/// - `/hang`             reads the request and never answers
/// - `/drop`             upgrades, then cuts the TCP connection without a close frame
/// - `/mute`             like `/echo` but never answers pings
/// - `/fragments`        first sends `Hello, fragments!` as 3 fragments with a ping
///                       in between, then echoes
/// - `/badframe`         upgrades, then sends a frame with a reserved bit set
/// - `/duplex`           sends `s0`..`s19` 10 ms apart while echoing client messages as
///                       `e:<message>` (both directions at once)
///
/// Every route also answers pings with pongs (except `/mute`), records the
/// pongs it receives and the close frame the client sent.
pub struct WsTestServer {
  port : Int32
  /// Connections currently being served (0 once every client is gone).
  open_conns : Ref[Int32]
  total_conns : Ref[Int32]
  handshakes : Array[WsHandshake]
  /// Close frames received from clients: `(code, reason)`; code `-1` = no status.
  client_closes : Array[(Int32, String)]
  client_pongs : Array[Bytes]
  client_pings : Array[Bytes]
}

///|
/// What the server saw in one upgrade request.
pub(all) struct WsHandshake {
  path : String
  /// Request headers, names lower-cased.
  headers : Array[(String, String)]
  /// The subprotocols the client offered.
  protocols : Array[String]
  /// The one the server selected (`""` for none).
  selected : String
}

///|
pub fn WsTestServer::url(self : WsTestServer, path : String) -> String {
  "ws://127.0.0.1:\{self.port}\{path}"
}

///|
pub fn WsTestServer::header(self : WsHandshake, name : String) -> String? {
  let want = name.to_lower()
  for h in self.headers {
    if h.0 == want {
      return Some(h.1)
    }
  }
  None
}

///|
priv struct WsPeer {
  tcp : @socket.Tcp
  parser : @net.WsFrameParser
  asm : @net.WsAssembler
  out : @aqueue.Queue[Bytes?]
  pending : Array[@net.WsInbound]
  writer_done : Ref[Bool]
  mut next_pending : Int32
  mut got_close : Bool
}

///|
async fn WsPeer::writer(self : WsPeer) -> Unit {
  defer {
    self.writer_done.val = true
  }
  while true {
    match self.out.get() {
      Some(b) => self.tcp.write(b) catch { _ => break }
      None => break
    }
  }
}

///|
fn WsPeer::send(
  self : WsPeer,
  op : @net.WsOpcode,
  payload : Bytes,
  fin~ : Bool = true,
) -> Unit {
  ignore(
    self.out.try_put(Some(@net.encode_frame(op, payload, fin~))) catch {
      _ => false
    },
  )
}

///|
fn WsPeer::send_text(self : WsPeer, s : String) -> Unit {
  self.send(Text, @utf8.encode(s))
}

///|
fn WsPeer::send_close(self : WsPeer, code : Int32, reason : String) -> Unit {
  self.send(Close, @net.encode_close_payload(code, reason))
}

///|
/// Flush the queue, stop the writer.
async fn WsPeer::finish(self : WsPeer) -> Unit {
  ignore(self.out.try_put(None) catch { _ => false })
  let mut waited = 0
  while !self.writer_done.val && waited < 3000 {
    @async.sleep(2)
    waited += 2
  }
}

///|
/// The next whole message or control frame; `None` at end of stream or on
/// a protocol error from the client.
async fn WsPeer::next(self : WsPeer) -> @net.WsInbound? {
  while true {
    if self.next_pending < self.pending.length() {
      let m = self.pending[self.next_pending]
      self.next_pending += 1
      return Some(m)
    }
    let chunk = self.tcp.read() catch { _ => None }
    guard chunk is Some(data) else { return None }
    let frames = self.parser.feed(data) catch { _ => return None }
    for f in frames {
      let m = self.asm.push(f) catch { _ => return None }
      if m is Some(x) {
        self.pending.push(x)
      }
    }
  }
  None
}

///|
fn find_ci(headers : Array[(String, String)], name : String) -> String? {
  for h in headers {
    if h.0 == name {
      return Some(h.1)
    }
  }
  None
}

///|
fn split_csv(s : String) -> Array[String] {
  let out = []
  for part in s.split(",") {
    let t = part.to_string().trim(chars=" \t").to_string()
    if t.length() > 0 {
      out.push(t)
    }
  }
  out
}

///|
async fn http_reply(tcp : @socket.Tcp, status : Int32, text : String) -> Unit {
  let body = "\{text}\n"
  let resp = "HTTP/1.1 \{status} \{text}\r\nContent-Length: \{body.length()}\r\nConnection: close\r\n\r\n\{body}"
  tcp.write(@utf8.encode(resp)) catch {
    _ => ()
  }
}

///|
async fn echo_loop(
  srv : WsTestServer,
  peer : WsPeer,
  pong : Bool,
  initiated_close : Bool,
  on_message : (async (String) -> Unit)?,
) -> Unit {
  while peer.next() is Some(m) {
    match m {
      TextMsg(s) =>
        match on_message {
          Some(f) => f(s)
          None => peer.send_text(s)
        }
      BinaryMsg(b) => peer.send(Binary, b)
      PingFrame(p) => {
        srv.client_pings.push(p)
        if pong {
          peer.send(Pong, p)
        }
      }
      PongFrame(p) => srv.client_pongs.push(p)
      CloseFrame(code~, reason~) => {
        srv.client_closes.push((code, reason))
        peer.got_close = true
        if !initiated_close {
          peer.send(Close, @net.encode_close_payload(code, reason))
        }
        return
      }
    }
  }
}

///|
fn int_suffix(path : String, prefix : String) -> Int32 {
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
async fn ws_serve(srv : WsTestServer, tcp : @socket.Tcp) -> Unit {
  srv.open_conns.val += 1
  srv.total_conns.val += 1
  defer {
    srv.open_conns.val -= 1
  }
  defer tcp.close()
  let head = tcp.read_until(b"\r\n\r\n", include_delimiter=true) catch {
    _ => None
  }
  guard head is Some(hb) else { return }
  let lines = @utf8.decode_lossy(hb)
    .split("\r\n")
    .map(s => s.to_string())
    .collect()
  guard lines.length() > 0 else { return }
  let parts = lines[0].split(" ").map(s => s.to_string()).collect()
  guard parts.length() >= 2 else { return }
  let path = parts[1]
  let headers = []
  for i in 1..<lines.length() {
    let l = lines[i]
    match l.find(":") {
      Some(k) => {
        let name = l[:k].to_string().to_lower()
        let v = l[k + 1:].to_string().trim(chars=" \t").to_string()
        headers.push((name, v))
      }
      None => ()
    }
  }
  if path == "/hang" {
    // never answer, but notice when the client goes away
    while true {
      let chunk = tcp.read() catch { _ => None }
      if chunk is None {
        return
      }
    }
  }
  if path.has_prefix("/reject/") {
    http_reply(tcp, int_suffix(path, "/reject/"), "rejected")
    return
  }
  let key = find_ci(headers, "sec-websocket-key")
  let upgrade = find_ci(headers, "upgrade")
  guard key is Some(k) && upgrade is Some(_) else {
    http_reply(tcp, 400, "not a websocket request")
    return
  }
  let offered = match find_ci(headers, "sec-websocket-protocol") {
    Some(v) => split_csv(v)
    None => []
  }
  let mut selected = ""
  for want in ["chat.v2", "chat.v1"] {
    if selected == "" && offered.contains(want) {
      selected = want
    }
  }
  srv.handshakes.push({ path, headers, protocols: offered, selected, })
  let sb = StringBuilder()
  sb.write_string(
    "HTTP/1.1 101 Switching Protocols\r\nUpgrade: websocket\r\nConnection: Upgrade\r\n",
  )
  sb.write_string("Sec-WebSocket-Accept: \{@net.ws_accept_key(k)}\r\n")
  if selected != "" {
    sb.write_string("Sec-WebSocket-Protocol: \{selected}\r\n")
  }
  sb.write_string("X-Server: luna-ws-test\r\n\r\n")
  tcp.write(@utf8.encode(sb.to_string())) catch {
    _ => return
  }
  if path == "/drop" {
    return
  }
  let peer : WsPeer = {
    tcp,
    parser: @net.WsFrameParser::new(
      expect_masked=true,
      max_payload=64 * 1024 * 1024,
    ),
    asm: @net.WsAssembler::new(max_message=64 * 1024 * 1024),
    out: @aqueue.Queue(kind=Unbounded),
    pending: [],
    writer_done: Ref(false),
    next_pending: 0,
    got_close: false,
  }
  @async.with_task_group(group => {
    group.spawn_bg(no_wait=true, () => peer.writer())
    if path == "/headers" {
      let sb = StringBuilder()
      for h in headers {
        sb.write_string("\{h.0}: \{h.1}\n")
      }
      peer.send_text(sb.to_string())
      echo_loop(srv, peer, true, false, None)
    } else if path.has_prefix("/send/") {
      let n = int_suffix(path, "/send/")
      let data = Bytes::from_array(Array::makei(n, i => (i % 251).to_byte()))
      let piece = 10000
      let mut at = 0
      let mut first = true
      while at < n {
        let len = if n - at < piece { n - at } else { piece }
        let chunk = Bytes::from_array(Array::makei(len, i => data[at + i]))
        at += len
        peer.send(if first { Binary } else { Continuation }, chunk, fin=at >= n)
        if first && at < n {
          peer.send(Ping, b"mid")
        }
        first = false
      }
      if n == 0 {
        peer.send(Binary, b"")
      }
      echo_loop(srv, peer, true, false, None)
    } else if path == "/server-ping" {
      peer.send(Ping, b"srv-ping")
      echo_loop(srv, peer, true, false, None)
    } else if path.has_prefix("/server-close/") {
      let code = int_suffix(path, "/server-close/")
      if peer.next() is Some(_) {
        peer.send_text("bye-soon")
        peer.send_close(code, "server says bye")
        echo_loop(srv, peer, true, true, None)
      }
    } else if path == "/mute" {
      echo_loop(srv, peer, false, false, None)
    } else if path == "/fragments" {
      peer.send(Text, @utf8.encode("Hello"), fin=false)
      peer.send(Ping, b"between")
      peer.send(Continuation, @utf8.encode(", frag"), fin=false)
      peer.send(Continuation, @utf8.encode("ments!"))
      echo_loop(srv, peer, true, false, None)
    } else if path == "/badframe" {
      // RSV1 set on a text frame
      ignore(peer.out.try_put(Some(b"\xC1\x02hi")) catch { _ => false })
      echo_loop(srv, peer, true, false, None)
    } else if path == "/duplex" {
      group.spawn_bg(no_wait=true, () => {
        for i in 0..<20 {
          peer.send_text("s\{i}")
          @async.sleep(10)
        }
      })
      echo_loop(
        srv,
        peer,
        true,
        false,
        Some(async fn(s) { peer.send_text("e:\{s}") }),
      )
    } else {
      echo_loop(srv, peer, true, false, None)
    }
    // flush the writer queue (close replies!) before the connection is dropped
    peer.finish()
    group.return_immediately()
  })
}

///|
/// TEMP diagnostics hook (set by a platform test to print progress).
pub let trace_hook : Ref[(String) -> Unit] = Ref(_ => ())

///|
/// Run `f` with a loopback WebSocket server, then shut it down.
pub async fn with_ws_server(f : async (WsTestServer) -> Unit) -> Unit {
  @async.with_task_group(group => {
    let server = @socket.TcpServer(@socket.Addr::parse("127.0.0.1:0"))
    let srv : WsTestServer = {
      port: server.local_addr().port.to_int(),
      open_conns: Ref(0),
      total_conns: Ref(0),
      handshakes: [],
      client_closes: [],
      client_pongs: [],
      client_pings: [],
    }
    group.spawn_bg(no_wait=true, () => {
      server.run_forever(tcp => ws_serve(srv, tcp), allow_failure=true)
    })
    (trace_hook.val)("server up :\{srv.port}")
    f(srv)
    (trace_hook.val)("scenario body done :\{srv.port}")
    server.close()
    (trace_hook.val)("server closed :\{srv.port}")
    group.return_immediately()
  })
  (trace_hook.val)("server group finished")
}
