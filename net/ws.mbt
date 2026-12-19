///|
/// Why a WebSocket operation failed.
#derive(Eq, Debug)
pub(all) suberror WsError {
  /// The URL could not be parsed (or a header or protocol token was malformed).
  InvalidUrl
  /// Only `ws` and `wss` are supported.
  UnsupportedScheme
  /// DNS, connect, reset, proxy and other transport failures.
  Network(String)
  /// Handshake or certificate failures (untrusted, expired, wrong host).
  Tls(String)
  /// The connect timeout or a heartbeat timeout expired.
  Timeout
  /// The task or the `CancelToken` was cancelled.
  Cancelled
  /// The server did not upgrade: its HTTP status and a short description
  /// (for example `HandshakeFailed(401, "Unauthorized")`, or `200` when a
  /// plain HTTP server answered).
  HandshakeFailed(Int32, String)
  /// The peer broke RFC 6455 (bad frame, bad UTF-8, ...).
  Protocol(String)
  /// An incoming message exceeded `max_message_bytes`.
  MessageTooLarge
  /// The outgoing queue is full: wait for the peer to drain it.
  QueueFull
  /// The operation needs an open connection.
  NotOpen
  /// The platform backend cannot do this (for example `send_ping` on WinHTTP).
  Unsupported(String)
}

///|
pub impl Show for WsError with fn output(self, logger) {
  logger.write_string(
    match self {
      InvalidUrl => "InvalidUrl"
      UnsupportedScheme => "UnsupportedScheme"
      Network(m) => "Network(\{m})"
      Tls(m) => "Tls(\{m})"
      Timeout => "Timeout"
      Cancelled => "Cancelled"
      HandshakeFailed(s, m) => "HandshakeFailed(\{s}, \{m})"
      Protocol(m) => "Protocol(\{m})"
      MessageTooLarge => "MessageTooLarge"
      QueueFull => "QueueFull"
      NotOpen => "NotOpen"
      Unsupported(m) => "Unsupported(\{m})"
    },
  )
}

///|
/// The state of a connection, as in the browser's `WebSocket.readyState`.
#derive(Eq, Debug)
pub(all) enum WsReadyState {
  /// The handshake is in progress.
  Connecting
  Open
  /// A close handshake has started (by either side).
  Closing
  Closed
}

///|
/// An outgoing message.
#derive(Eq, Debug)
pub(all) enum WsMessage {
  Text(String)
  Binary(Bytes)
  /// A ping; the peer answers with a pong carrying the same payload (<= 125 bytes).
  Ping(Bytes)
}

///|
/// What a connection reports, in order: `Open` first, then messages and pongs,
/// then (only if something went wrong) `Error`, and always `Closed` last.
/// After `Closed` the stream ends (`next_event` returns `None`).
#derive(Eq, Debug)
pub(all) enum WsEvent {
  /// The handshake succeeded; carries the negotiated subprotocol (`""` if none).
  Open(String)
  TextMessage(String)
  BinaryMessage(Bytes)
  /// A pong answering `send_ping` (macOS reports an empty payload: `NSURLSession`
  /// does not expose it) or a heartbeat.
  Pong(Bytes)
  /// The connection is over: status code, reason and whether the close
  /// handshake completed (`clean`). Abnormal ends are `Closed(1006, _, false)`.
  Closed(Int32, String, Bool)
  /// A failure; always followed by `Closed`.
  Error(WsError)
}

///|
/// Payloads print as lengths (and the first characters of text) so a log line
/// stays readable.
pub impl Show for WsEvent with fn output(self, logger) {
  logger.write_string(
    match self {
      Open(p) => "Open(\{p})"
      TextMessage(s) =>
        if s.length() <= 60 {
          "TextMessage(\{s})"
        } else {
          "TextMessage(\{s.length()} chars)"
        }
      BinaryMessage(b) => "BinaryMessage(\{b.length()} bytes)"
      Pong(b) => "Pong(\{b.length()} bytes)"
      Closed(c, r, clean) => "Closed(\{c}, \{r}, clean=\{clean})"
      Error(e) => "Error(\{e})"
    },
  )
}

///|
pub impl Show for WsMessage with fn output(self, logger) {
  logger.write_string(
    match self {
      Text(s) => "Text(\{s.length()} chars)"
      Binary(b) => "Binary(\{b.length()} bytes)"
      Ping(b) => "Ping(\{b.length()} bytes)"
    },
  )
}

///|
/// Default for `WsOptions::connect_timeout_ms`.
pub let default_ws_connect_timeout_ms : Int32 = 15000

///|
/// Default for `WsOptions::max_message_bytes`: 16 MiB.
pub let default_ws_max_message_bytes : Int32 = 16 * 1024 * 1024

///|
/// Connection options.
pub(all) struct WsOptions {
  /// Extra request headers (`Authorization`, `Cookie`, `Origin`, ...). The
  /// handshake headers (`Host`, `Upgrade`, `Connection`, `Sec-WebSocket-*`)
  /// belong to the stack and are rejected here.
  headers : Array[(String, String)]
  /// Offered subprotocols, most preferred first (`Sec-WebSocket-Protocol`).
  protocols : Array[String]
  /// Bound on resolving, connecting, TLS and the upgrade; `<= 0` disables it.
  connect_timeout_ms : Int32
  /// Largest incoming message (after reassembly). Bigger ones close the
  /// connection with 1009 and report `Error(MessageTooLarge)`.
  max_message_bytes : Int32
  /// `> 0`: ping every that many milliseconds and treat two intervals of
  /// silence as a dead connection (`Error(Timeout)` then `Closed(1006, ..)`).
  /// Linux and macOS ping themselves; Windows uses WinHTTP's keep-alive.
  heartbeat_ms : Int32
  /// `cancel()` aborts the connect, or the open connection.
  cancel : CancelToken
}

///|
pub fn WsOptions::new(
  headers~ : Array[(String, String)] = [],
  protocols~ : Array[String] = [],
  connect_timeout_ms~ : Int32 = default_ws_connect_timeout_ms,
  max_message_bytes~ : Int32 = default_ws_max_message_bytes,
  heartbeat_ms~ : Int32 = 0,
  cancel~ : CancelToken = CancelToken::new(),
) -> WsOptions {
  {
    headers,
    protocols,
    connect_timeout_ms,
    max_message_bytes,
    heartbeat_ms,
    cancel,
  }
}

///|
/// A normalised connect request, as backends receive it.
pub(all) struct WsRequest {
  /// Normalised `ws://` / `wss://` URL (lower-case scheme and host, explicit
  /// non-default port, non-empty path, no fragment).
  url : String
  host : String
  port : Int32
  secure : Bool
  /// Path and query.
  target : String
  options : WsOptions
}

///|
/// The `http://` / `https://` form of a `ws://` / `wss://` URL.
pub fn WsRequest::http_url(self : WsRequest) -> String {
  (if self.secure { "https://" } else { "http://" }) +
  self.url[if self.secure { 6 } else { 5 }:].to_owned()
}

///|
fn ws_reserved_header(name : String) -> Bool {
  let n = name.to_lower()
  n == "host" ||
  n == "upgrade" ||
  n == "connection" ||
  n == "content-length" ||
  n == "transfer-encoding" ||
  n.has_prefix("sec-websocket-")
}

///|
/// Check the URL and options and normalise the URL; every backend (and the
/// mock) goes through here so they reject the same inputs.
pub fn WsRequest::parse(
  url : String,
  options : WsOptions,
) -> WsRequest raise WsError {
  // Url::parse takes http/https only: swap the scheme, parse, swap back.
  let lower = url.to_lower()
  let (secure, rest) = if lower.has_prefix("wss://") {
    (true, url[6:].to_owned())
  } else if lower.has_prefix("ws://") {
    (false, url[5:].to_owned())
  } else if lower.has_prefix("http://") || lower.has_prefix("https://") {
    raise UnsupportedScheme
  } else {
    raise InvalidUrl
  }
  let parsed = Url::parse((if secure { "https://" } else { "http://" }) + rest) catch {
    _ => raise InvalidUrl
  }
  for h in options.headers {
    if h.0.length() == 0 {
      raise Network("invalid header: empty name")
    }
    for c in h.0 {
      if !is_token_char(c) {
        raise Network("invalid header name: \{h.0}")
      }
    }
    if ws_reserved_header(h.0) {
      raise Network("header \{h.0} is set by the WebSocket handshake itself")
    }
    for c in h.1 {
      if c == '\r' || c == '\n' || c == '\u{0}' {
        raise Network("invalid header value for \{h.0}")
      }
    }
  }
  for p in options.protocols {
    if p.length() == 0 {
      raise Network("invalid subprotocol: empty")
    }
    for c in p {
      if !is_token_char(c) {
        raise Network("invalid subprotocol: \{p}")
      }
    }
  }
  let query = match parsed.query {
    Some(q) => "?\{q}"
    None => ""
  }
  let secure_url = parsed.to_string()
  let norm = (if secure { "wss://" } else { "ws://" }) +
    secure_url[if secure { 8 } else { 7 }:].to_owned()
  {
    url: norm,
    host: parsed.host,
    port: parsed.port,
    secure,
    target: "\{parsed.path}\{query}",
    options,
  }
}

///|
/// One open (or opening) connection. Implemented by the three native
/// backends and by `MockWebSocketClient`; applications use `WebSocket`.
pub(open) trait WsConnection {
  /// The negotiated subprotocol (`""` if none).
  fn protocol(Self) -> String
  fn ready_state(Self) -> WsReadyState
  /// Queue a message without blocking. Raises `NotOpen` after a close started
  /// and `QueueFull` when the bounded outgoing queue is full.
  fn send(Self, WsMessage) -> Unit raise WsError
  /// Start the close handshake (idempotent; a no-op once closing or closed).
  fn close(Self, Int32, String) -> Unit
  /// Drop the connection at once, without a close handshake (idempotent).
  fn abort(Self) -> Unit
  /// Release the native resources (idempotent; aborts a live connection).
  fn dispose(Self) -> Unit
  /// The next event; `None` once `Closed` has been delivered.
  async fn next_event(Self) -> WsEvent? noraise
}

///|
/// A backend that can open WebSocket connections.
pub(open) trait WebSocketClient {
  /// Connect and complete the handshake; the returned connection is `Open`
  /// and its first event is `Open(protocol)`. Raises `WsError` when the
  /// handshake fails (nothing to dispose in that case).
  async fn open_connection(Self, WsRequest) -> &WsConnection raise WsError
}

///|
/// A WebSocket connection: non-blocking sends, an async event stream.
///
/// ```moonbit nocheck
/// let ws = @net.websocket_connect(client, "wss://echo.example/ws",
///   options=@net.WsOptions::new(protocols=["chat.v1"]))
/// defer ws.dispose()
/// ws.send_text("hello")
/// while ws.next_event() is Some(ev) {
///   match ev {
///     TextMessage(s) => show(s)
///     Closed(code, reason, _) => println("closed \{code} \{reason}")
///     _ => ()
///   }
/// }
/// ```
pub struct WebSocket {
  priv conn : &WsConnection
  priv url : String
}

///|
/// The normalised URL this socket was opened with.
pub fn WebSocket::url(self : WebSocket) -> String {
  self.url
}

///|
/// The negotiated subprotocol (`""` if none).
pub fn WebSocket::protocol(self : WebSocket) -> String {
  self.conn.protocol()
}

///|
pub fn WebSocket::ready_state(self : WebSocket) -> WsReadyState {
  self.conn.ready_state()
}

///|
pub fn WebSocket::is_open(self : WebSocket) -> Bool {
  self.conn.ready_state() == Open
}

///|
/// Queue a text message. Never blocks; raises `NotOpen` or `QueueFull`.
pub fn WebSocket::send_text(
  self : WebSocket,
  text : String,
) -> Unit raise WsError {
  self.conn.send(Text(text))
}

///|
/// Queue a binary message. Never blocks; raises `NotOpen` or `QueueFull`.
pub fn WebSocket::send_binary(
  self : WebSocket,
  data : Bytes,
) -> Unit raise WsError {
  self.conn.send(Binary(data))
}

///|
/// Send a ping (payload at most 125 bytes). The answer arrives as `Pong`.
pub fn WebSocket::send_ping(
  self : WebSocket,
  payload~ : Bytes = b"",
) -> Unit raise WsError {
  if payload.length() > 125 {
    raise Protocol("ping payload longer than 125 bytes")
  }
  self.conn.send(Ping(payload))
}

///|
/// Start the close handshake with a status code (default 1000) and reason
/// (at most 123 UTF-8 bytes). Idempotent and safe in any state: after the
/// first call, or once the socket is closed, it does nothing. Raises
/// `Protocol` only for a code that may not be sent (1005, 1006, ...) or a
/// reason that is too long. Keep reading events: `Closed` arrives when the
/// peer has answered (or the connection dropped).
pub fn WebSocket::close(
  self : WebSocket,
  code~ : Int32 = 1000,
  reason~ : String = "",
) -> Unit raise WsError {
  if !is_sendable_close_code(code) {
    raise Protocol("close code \{code} cannot be sent")
  }
  if @utf8.encode(reason).length() > 123 {
    raise Protocol("close reason longer than 123 bytes")
  }
  self.conn.close(code, reason)
}

///|
/// Drop the connection immediately, without a close handshake. Idempotent.
/// The event stream then ends with `Error(Cancelled)` / `Closed(1006, ..)`.
pub fn WebSocket::abort(self : WebSocket) -> Unit {
  self.conn.abort()
}

///|
/// Release the connection's native resources. Idempotent; aborts the
/// connection if it is still live. Call it (or use `with_websocket`) when you
/// are done with a socket, whether or not you read it to the end.
pub fn WebSocket::dispose(self : WebSocket) -> Unit {
  self.conn.dispose()
}

///|
/// The next event, or `None` once `Closed` has been delivered. Suspends the
/// calling task (never the thread or the UI loop) until something happens.
pub async fn WebSocket::next_event(self : WebSocket) -> WsEvent? noraise {
  self.conn.next_event()
}

///|
/// Deliver every remaining event to `on_event` until `Closed` (callback style).
/// An error raised by the callback aborts the connection and is re-raised.
pub async fn WebSocket::run(
  self : WebSocket,
  on_event : async (WsEvent) -> Unit raise WsError,
) -> Unit raise WsError {
  errdefer self.abort()
  while self.next_event() is Some(ev) {
    on_event(ev)
  }
}

///|
/// Open a WebSocket on `client` and wait for the handshake.
///
/// Raises `WsError` for a bad URL or option, a failed handshake, a timeout or
/// a cancelled token (`options.cancel`). Cancelling the awaiting task aborts
/// the attempt too.
pub async fn[C : WebSocketClient] websocket_connect(
  client : C,
  url : String,
  options~ : WsOptions = WsOptions::new(),
) -> WebSocket raise WsError {
  let req = WsRequest::parse(url, options)
  if options.cancel.is_cancelled() {
    raise Cancelled
  }
  let conn = client.open_connection(req)
  { conn, url: req.url, }
}

///|
/// Connect, run `f`, and always dispose the socket afterwards.
pub async fn[C : WebSocketClient, T] with_websocket(
  client : C,
  url : String,
  f : async (WebSocket) -> T raise WsError,
  options~ : WsOptions = WsOptions::new(),
) -> T raise WsError {
  let ws = websocket_connect(client, url, options~)
  defer ws.dispose()
  f(ws)
}
