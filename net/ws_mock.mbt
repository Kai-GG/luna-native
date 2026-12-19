///|
/// A scripted `WebSocketClient` for deterministic, headless tests on every
/// target: no sockets, no threads, no timers. A test (or the route's script)
/// plays the *server* through a `MockWsPeer` while the code under test uses
/// the ordinary `WebSocket` API.
///
/// ```moonbit nocheck
/// let mock = MockWebSocketClient::new().echo("wss://chat.test/ws", protocol="v1")
/// let ws = websocket_connect(mock, "wss://chat.test/ws", options=WsOptions::new(protocols=["v1"]))
/// ws.send_text("hi")
/// ws.next_event()   // Some(Open("v1")), then Some(TextMessage("hi"))
/// mock.connections()[0].close(4001, "bye")   // the server hangs up
/// ```
pub struct MockWebSocketClient {
  priv routes : Array[(String, (WsRequest) -> MockWsAccept raise WsError)]
  priv peers : Array[MockWsPeer]
  priv log : Array[WsRequest]
}

///|
/// How a route accepts a connection.
pub(all) struct MockWsAccept {
  /// The subprotocol the server selects; it only takes effect when the client
  /// offered it (otherwise the connection has none).
  protocol : String?
  /// Called with the new peer right after the handshake (before the client
  /// sees `Open`): script initial server messages here.
  script : (MockWsPeer) -> Unit
  /// Called for every message the client sends.
  on_message : (MockWsPeer, WsMessage) -> Unit
}

///|
pub fn MockWsAccept::new(
  protocol~ : String? = None,
  script~ : (MockWsPeer) -> Unit = _ => (),
  on_message~ : (MockWsPeer, WsMessage) -> Unit = (_, _) => (),
) -> MockWsAccept {
  { protocol, script, on_message, }
}

///|
pub fn MockWebSocketClient::new() -> MockWebSocketClient {
  { routes: [], peers: [], log: [], }
}

///|
fn mock_key(url : String) -> String {
  WsRequest::parse(url, WsOptions::new()).url catch {
    _ => url
  }
}

///|
/// Answer `url` with `handler` (which may raise a `WsError`, for example
/// `HandshakeFailed(401, ..)`, to refuse the connection). Earlier routes win.
pub fn MockWebSocketClient::route(
  self : MockWebSocketClient,
  url : String,
  handler : (WsRequest) -> MockWsAccept raise WsError,
) -> MockWebSocketClient {
  self.routes.push((mock_key(url), handler))
  self
}

///|
/// Accept connections to `url`; `script` runs on each new peer, `on_message`
/// on each client message.
pub fn MockWebSocketClient::on(
  self : MockWebSocketClient,
  url : String,
  protocol~ : String? = None,
  script~ : (MockWsPeer) -> Unit = _ => (),
  on_message~ : (MockWsPeer, WsMessage) -> Unit = (_, _) => (),
) -> MockWebSocketClient {
  self.route(url, _ => MockWsAccept::new(protocol~, script~, on_message~))
}

///|
/// Accept connections to `url` and echo every text and binary message back.
pub fn MockWebSocketClient::echo(
  self : MockWebSocketClient,
  url : String,
  protocol~ : String? = None,
) -> MockWebSocketClient {
  self.on(url, protocol~, on_message=(peer, m) => {
    match m {
      Text(s) => peer.send_text(s)
      Binary(b) => peer.send_binary(b)
      Ping(_) => ()
    }
  })
}

///|
/// Refuse connections to `url` with an HTTP status (the handshake fails with
/// `HandshakeFailed(status, message)`).
pub fn MockWebSocketClient::reject(
  self : MockWebSocketClient,
  url : String,
  status : Int32,
  message~ : String = "",
) -> MockWebSocketClient {
  self.route(url, _ => raise HandshakeFailed(status, message))
}

///|
/// Every connect request that reached the mock, oldest first.
pub fn MockWebSocketClient::requests(
  self : MockWebSocketClient,
) -> Array[WsRequest] {
  self.log.copy()
}

///|
/// The server side of every connection that was accepted, oldest first.
pub fn MockWebSocketClient::connections(
  self : MockWebSocketClient,
) -> Array[MockWsPeer] {
  self.peers.copy()
}

///|
/// The server end of one mock connection and (through `WsConnection`) the
/// client end. Methods named `send_*`, `close`, `drop` and `fail` act as the
/// server; `received` and `client_closes` record what the client did.
pub struct MockWsPeer {
  request : WsRequest
  /// Every message the client sent, in order.
  received : Array[WsMessage]
  /// Every `(code, reason)` the client asked to close with.
  client_closes : Array[(Int32, String)]
  /// Pong payloads the (mock) client sent in answer to server pings.
  client_pongs : Array[Bytes]
  priv selected : String
  priv inbox : @aqueue.Queue[WsEvent]
  priv mut state : WsReadyState
  priv mut finished : Bool
  priv mut disposed : Bool
  priv mut auto_pong : Bool
  priv mut auto_close : Bool
  priv on_message : (MockWsPeer, WsMessage) -> Unit
  /// Cap on queued outgoing bytes simulated for `QueueFull` (`<= 0`: none).
  priv mut send_limit : Int32
}

///|
fn MockWsPeer::push(self : MockWsPeer, ev : WsEvent) -> Unit {
  ignore(self.inbox.try_put(ev) catch { _ => false })
}

///|
/// Server -> client text message. Ignored once the connection has ended.
pub fn MockWsPeer::send_text(self : MockWsPeer, text : String) -> Unit {
  if self.state == Open || self.state == Closing {
    self.push(TextMessage(text))
  }
}

///|
/// Server -> client binary message.
pub fn MockWsPeer::send_binary(self : MockWsPeer, data : Bytes) -> Unit {
  if self.state == Open || self.state == Closing {
    self.push(BinaryMessage(data))
  }
}

///|
/// Server -> client ping: the mock client answers with a pong (recorded in
/// `client_pongs`) as every real stack does.
pub fn MockWsPeer::send_ping(self : MockWsPeer, payload~ : Bytes = b"") -> Unit {
  if self.state == Open {
    self.client_pongs.push(payload)
  }
}

///|
/// Server-initiated close: the client sees `Closed(code, reason, true)`.
pub fn MockWsPeer::close(
  self : MockWsPeer,
  code : Int32,
  reason~ : String = "",
) -> Unit {
  if self.state == Closed {
    return
  }
  self.state = Closed
  self.push(Closed(code, reason, true))
}

///|
/// The connection dies without a close handshake (reset by peer):
/// `Error(Network(message))` then `Closed(1006, "", false)`.
pub fn MockWsPeer::drop(
  self : MockWsPeer,
  message~ : String = "connection reset by peer",
) -> Unit {
  self.fail(Network(message))
}

///|
/// The connection fails with `err` (then `Closed(1006, "", false)`).
pub fn MockWsPeer::fail(self : MockWsPeer, err : WsError) -> Unit {
  if self.state == Closed {
    return
  }
  self.state = Closed
  self.push(Error(err))
  self.push(Closed(1006, "", false))
}

///|
/// When false the mock does not answer client pings (to test heartbeat loss).
pub fn MockWsPeer::set_auto_pong(self : MockWsPeer, on : Bool) -> Unit {
  self.auto_pong = on
}

///|
/// When false the server does not answer a client close until it calls
/// `close` itself (to observe the `Closing` state).
pub fn MockWsPeer::set_auto_close(self : MockWsPeer, on : Bool) -> Unit {
  self.auto_close = on
}

///|
/// Make `send` raise `QueueFull` once more than `bytes` bytes of messages were
/// sent (to test back-pressure handling); `<= 0` removes the limit.
pub fn MockWsPeer::set_send_limit(self : MockWsPeer, bytes : Int32) -> Unit {
  self.send_limit = bytes
}

///|
/// Texts the client sent, in order.
pub fn MockWsPeer::received_texts(self : MockWsPeer) -> Array[String] {
  let out = []
  for m in self.received {
    if m is Text(s) {
      out.push(s)
    }
  }
  out
}

///|
/// The client-side state of this connection.
pub fn MockWsPeer::state(self : MockWsPeer) -> WsReadyState {
  self.state
}

///|
/// Has the client disposed the socket?
pub fn MockWsPeer::is_disposed(self : MockWsPeer) -> Bool {
  self.disposed
}

///|
fn WsMessage::size(self : WsMessage) -> Int32 {
  match self {
    Text(s) => @utf8.encode(s).length()
    Binary(b) => b.length()
    Ping(b) => b.length()
  }
}

///|
impl WsConnection for MockWsPeer with fn protocol(self) {
  self.selected
}

///|
impl WsConnection for MockWsPeer with fn ready_state(self) {
  self.state
}

///|
impl WsConnection for MockWsPeer with fn send(self, m) {
  if self.state != Open {
    raise NotOpen
  }
  if self.send_limit > 0 {
    let mut total = m.size()
    for r in self.received {
      total += r.size()
    }
    if total > self.send_limit {
      raise QueueFull
    }
  }
  self.received.push(m)
  match m {
    Ping(p) => if self.auto_pong { self.push(Pong(p)) }
    _ => ()
  }
  (self.on_message)(self, m)
}

///|
impl WsConnection for MockWsPeer with fn close(self, code, reason) {
  if self.state != Open {
    return
  }
  self.state = Closing
  self.client_closes.push((code, reason))
  if self.auto_close {
    self.state = Closed
    self.push(Closed(code, reason, true))
  }
}

///|
impl WsConnection for MockWsPeer with fn abort(self) {
  if self.state == Closed {
    return
  }
  self.state = Closed
  self.push(Error(Cancelled))
  self.push(Closed(1006, "", false))
}

///|
impl WsConnection for MockWsPeer with fn dispose(self) {
  if self.disposed {
    return
  }
  self.disposed = true
  WsConnection::abort(self)
}

///|
impl WsConnection for MockWsPeer with fn next_event(self) {
  if self.finished {
    return None
  }
  let ev = self.inbox.get() catch {
    _ => {
      self.finished = true
      return None
    }
  }
  if ev is Closed(_, _, _) {
    self.finished = true
  }
  Some(ev)
}

///|
pub impl WebSocketClient for MockWebSocketClient with fn open_connection(
  self,
  req,
) {
  self.log.push(req)
  if req.options.cancel.is_cancelled() {
    raise Cancelled
  }
  let mut found : ((WsRequest) -> MockWsAccept raise WsError)? = None
  for r in self.routes {
    if r.0 == req.url {
      found = Some(r.1)
      break
    }
  }
  let handler = match found {
    Some(h) => h
    None => raise Network("mock: no route for \{req.url}")
  }
  let accept = handler(req)
  let selected = match accept.protocol {
    Some(p) if req.options.protocols.contains(p) => p
    _ => ""
  }
  let peer : MockWsPeer = {
    request: req,
    received: [],
    client_closes: [],
    client_pongs: [],
    selected,
    inbox: @aqueue.Queue(kind=Unbounded),
    state: Open,
    finished: false,
    disposed: false,
    auto_pong: true,
    auto_close: true,
    on_message: accept.on_message,
    send_limit: 0,
  }
  peer.push(Open(selected))
  self.peers.push(peer)
  (accept.script)(peer)
  ignore(req.options.cancel.on_cancel(() => WsConnection::abort(peer)))
  peer
}
