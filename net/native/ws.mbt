///|
/// The C ABI every platform WebSocket shim implements (`luna_net_<os>_ws_*`).
///
/// A shim owns one connection: it opens it on its own OS thread or callback
/// queue, and reports everything as **events** in a bounded queue whose
/// arrival is signalled by one coalesced byte on a pipe (`fd`), exactly like
/// the HTTP streaming shims. It never touches MoonBit memory from those
/// threads. `send`, `close`, `state` and `next` are called from the awaiting
/// thread; `cancel` is safe from any thread.
///
/// Lifecycle: `open` -> wait for events on `fd` (`next` until it returns 0,
/// then read the pipe) -> `cancel` (if the connection is still live) ->
/// `close_gate` -> close `fd` -> `release`.
pub(open) trait WsShim {
  /// Start connecting to a normalised `ws://` / `wss://` URL. `headers` is
  /// `Name\nValue\n` repeated (validated: no CR, LF, NUL), `protocols` the
  /// offered subprotocols joined by `,`. `connect_timeout_ms <= 0` disables the
  /// connect timeout; `max_message` caps one incoming message; `heartbeat_ms
  /// > 0` pings that often.
  fn open(
    Self,
    url : Bytes,
    headers : Bytes,
    protocols : Bytes,
    connect_timeout_ms : Int32,
    max_message : Int64,
    heartbeat_ms : Int32,
  ) -> Handle
  fn valid(Self, Handle) -> Bool
  /// The read end of the event pipe. Ownership passes to the caller, who
  /// closes it (through `@raw_fd.RawFd::close`).
  fn fd(Self, Handle) -> @types.Fd
  /// Abort the connection at once (no close handshake) and queue
  /// `Error(cancelled)` + `Closed(1006)` unless the connection already ended.
  /// Idempotent.
  fn cancel(Self, Handle) -> Unit
  /// Make sure nothing will write to the pipe any more. Call before closing `fd`.
  fn close_gate(Self, Handle) -> Unit
  /// The next event: 0 nothing (wait for the pipe), 1 open (part = protocol),
  /// 2 text (part = UTF-8), 3 binary, 4 pong, 5 error (`code` = error class,
  /// `flag` = HTTP status for a refused handshake, part = message), 6 closed
  /// (`code`, `flag` = clean, part = reason). Wake-ups are coalesced: call it
  /// until it returns 0 before waiting on the pipe again.
  fn next(Self, Handle) -> Int32
  fn event_code(Self, Handle) -> Int32
  fn event_flag(Self, Handle) -> Int32
  fn part_len(Self, Handle) -> Int32
  fn part_copy(Self, Handle, FixedArray[Byte]) -> Int32
  /// Queue a message (`kind` 1 text, 2 binary, 3 ping): 0 queued, 1 queue
  /// full, 2 not open, 3 unsupported on this platform.
  fn send(Self, Handle, kind : Int32, data : Bytes) -> Int32
  /// Start the close handshake: 0 started, 2 already closing or closed.
  fn close(Self, Handle, code : Int32, reason : Bytes) -> Int32
  /// 0 connecting, 1 open, 2 closing, 3 closed.
  fn state(Self, Handle) -> Int32
  fn release(Self, Handle) -> Unit
}

///|
/// The natively backed `WebSocketClient`: `S` is the platform shim.
pub struct NativeWsClient[S] {
  shim : S
}

///|
pub fn[S] NativeWsClient::new(shim : S) -> NativeWsClient[S] {
  { shim, }
}

///|
fn encode_ws_headers(headers : Array[(String, String)]) -> Bytes {
  let sb = StringBuilder()
  let mut has_ua = false
  for h in headers {
    if h.0.to_lower() == "user-agent" {
      has_ua = true
    }
    sb.write_string(h.0)
    sb.write_char('\n')
    sb.write_string(h.1)
    sb.write_char('\n')
  }
  if !has_ua {
    sb.write_string("User-Agent\nluna-native-net/0.6\n")
  }
  @utf8.encode(sb.to_string())
}

///|
fn[S : WsShim] ws_part(shim : S, h : Handle) -> Bytes {
  let n = shim.part_len(h)
  if n <= 0 {
    return b""
  }
  let buf : FixedArray[Byte] = FixedArray::make(n, 0)
  let got = shim.part_copy(h, buf)
  Bytes::from_array(buf[:if got < n { got } else { n }])
}

///|
fn[S : WsShim] ws_error_of(
  shim : S,
  h : Handle,
  code : Int32,
  flag : Int32,
) -> @net.WsError {
  let msg = @utf8.decode_lossy(ws_part(shim, h))
  match code {
    2 => Tls(msg)
    3 => Timeout
    4 => Cancelled
    5 => HandshakeFailed(flag, msg)
    6 => Protocol(msg)
    7 => MessageTooLarge
    8 => Unsupported(msg)
    9 => InvalidUrl
    10 => UnsupportedScheme
    _ => Network(msg)
  }
}

///|
/// One open native connection (the `WsConnection` the portable `WebSocket`
/// wraps). It owns the shim handle and the event pipe until `dispose`.
pub struct NativeWsConn[S] {
  priv shim : S
  priv h : Handle
  priv fd : @raw_fd.RawFd
  priv mut protocol : String
  priv mut opened : String?
  priv hook : Int32
  priv cancel : @net.CancelToken
  priv mut finished : Bool
  priv mut disposed : Bool
  priv mut closing : Bool
  priv buf : FixedArray[Byte]
}

///|
fn[S : WsShim] NativeWsConn::release(self : NativeWsConn[S]) -> Unit {
  if self.disposed {
    return
  }
  self.disposed = true
  self.cancel.remove_hook(self.hook)
  if !self.finished {
    self.shim.cancel(self.h)
  }
  self.shim.close_gate(self.h)
  self.fd.close()
  self.shim.release(self.h)
}

///|
/// Next event as the portable type; `None` when nothing is queued.
fn[S : WsShim] NativeWsConn::poll(self : NativeWsConn[S]) -> @net.WsEvent? {
  let shim = self.shim
  match shim.next(self.h) {
    0 => None
    1 => Some(Open(@utf8.decode_lossy(ws_part(shim, self.h))))
    2 => Some(TextMessage(@utf8.decode_lossy(ws_part(shim, self.h))))
    3 => Some(BinaryMessage(ws_part(shim, self.h)))
    4 => Some(Pong(ws_part(shim, self.h)))
    5 =>
      Some(
        Error(
          ws_error_of(
            shim,
            self.h,
            shim.event_code(self.h),
            shim.event_flag(self.h),
          ),
        ),
      )
    _ => {
      self.finished = true
      Some(
        Closed(
          shim.event_code(self.h),
          @utf8.decode_lossy(ws_part(shim, self.h)),
          shim.event_flag(self.h) != 0,
        ),
      )
    }
  }
}

///|
impl[S : WsShim] @net.WsConnection for NativeWsConn[S] with fn protocol(self) {
  self.protocol
}

///|
impl[S : WsShim] @net.WsConnection for NativeWsConn[S] with fn ready_state(self) {
  if self.disposed {
    return Closed
  }
  match self.shim.state(self.h) {
    0 => Connecting
    1 => Open
    2 => Closing
    _ => Closed
  }
}

///|
impl[S : WsShim] @net.WsConnection for NativeWsConn[S] with fn send(self, m) {
  if self.disposed || self.closing {
    raise NotOpen
  }
  let (kind, data) = match m {
    Text(s) => (1, @utf8.encode(s))
    Binary(b) => (2, b)
    Ping(b) => (3, b)
  }
  match self.shim.send(self.h, kind, data) {
    0 => ()
    1 => raise QueueFull
    3 =>
      raise Unsupported(
        "ping is not supported by this platform's WebSocket stack",
      )
    _ => raise NotOpen
  }
}

///|
impl[S : WsShim] @net.WsConnection for NativeWsConn[S] with fn close(
  self,
  code,
  reason,
) {
  if self.disposed || self.closing {
    return
  }
  self.closing = true
  ignore(self.shim.close(self.h, code, @utf8.encode(reason)))
}

///|
impl[S : WsShim] @net.WsConnection for NativeWsConn[S] with fn abort(self) {
  if self.disposed {
    return
  }
  self.shim.cancel(self.h)
}

///|
impl[S : WsShim] @net.WsConnection for NativeWsConn[S] with fn dispose(self) {
  self.release()
}

///|
impl[S : WsShim] @net.WsConnection for NativeWsConn[S] with fn next_event(self) {
  if self.finished || self.disposed {
    return None
  }
  if self.opened is Some(p) {
    self.opened = None
    return Some(Open(p))
  }
  while true {
    match self.poll() {
      Some(ev) => return Some(ev)
      None => {
        // nothing queued: wait for the (coalesced) wake-up byte
        let n = self.fd.read_into_once(self.buf.mut_view()) catch { _ => -1 }
        if n <= 0 {
          // the pipe is gone or broke: end the stream rather than spin
          self.finished = true
          return Some(Closed(1006, "event pipe closed", false))
        }
      }
    }
  }
  None
}

///|
pub async fn[S : WsShim] NativeWsClient::open_once(
  self : NativeWsClient[S],
  req : @net.WsRequest,
) -> &@net.WsConnection raise @net.WsError {
  let shim = self.shim
  let opts = req.options
  let h = shim.open(
    @utf8.encode(req.url),
    encode_ws_headers(opts.headers),
    @utf8.encode(opts.protocols.join(",")),
    opts.connect_timeout_ms,
    opts.max_message_bytes.to_int64(),
    opts.heartbeat_ms,
  )
  if !shim.valid(h) {
    raise Network("out of memory starting WebSocket")
  }
  let fd = @raw_fd.RawFd(shim.fd(h)) catch {
    e => {
      shim.cancel(h)
      shim.close_gate(h)
      shim.release(h)
      raise Network("cannot wait for WebSocket: \{e}")
    }
  }
  let cancel = opts.cancel
  let hook = cancel.on_cancel(() => shim.cancel(h))
  let conn : NativeWsConn[S] = {
    shim,
    h,
    fd,
    protocol: "",
    opened: None,
    hook,
    cancel,
    finished: false,
    disposed: false,
    closing: false,
    buf: FixedArray::make(1, 0),
  }
  // Until the handshake succeeds this function owns the connection: whatever
  // ends it early (a failure, or the awaiting task being cancelled, which a
  // `catch` cannot see) releases it.
  let mut keep = false
  defer (if !keep { conn.release() })
  // Wait for the handshake: `Open`, or the failure (an `Error` then `Closed`).
  let mut protocol : String? = None
  let mut failure : @net.WsError? = None
  while protocol is None && failure is None {
    match conn.poll() {
      Some(Open(p)) => protocol = Some(p)
      Some(Error(e)) => failure = Some(e)
      Some(Closed(_, reason, _)) =>
        failure = Some(Network("connection closed during handshake: \{reason}"))
      Some(_) => ()
      None => {
        let n = fd.read_into_once(conn.buf.mut_view()) catch {
          e => raise Network("waiting for WebSocket failed: \{e}")
        }
        if n <= 0 {
          raise Network("WebSocket signal closed unexpectedly")
        }
      }
    }
  }
  match failure {
    Some(e) => raise e
    None => ()
  }
  keep = true
  // `Open` was consumed above; re-deliver it as the first event of the stream.
  let p = protocol.unwrap()
  conn.protocol = p
  conn.opened = Some(p)
  conn
}

///|
pub impl[S : WsShim] @net.WebSocketClient for NativeWsClient[S] with fn open_connection(
  self,
  req,
) {
  self.open_once(req)
}
