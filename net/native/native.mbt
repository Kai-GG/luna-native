///|
/// An opaque in-flight request owned by a platform shim (a pointer to a C
/// struct). It is created by `Shim::start` and must be given back to
/// `Shim::release` exactly once.
#external
pub type Handle

///|
/// The C ABI every platform shim implements (`luna_net_<os>_*`).
///
/// A shim runs one **single-hop** request (automatic redirects off) on its own
/// OS thread or callback queue, never on the thread that awaits it, and signals
/// completion by writing one byte to a pipe whose read end is `fd`. It never
/// touches MoonBit memory from that thread. Everything here is called from the
/// awaiting thread, except `cancel`, which is safe from any thread.
///
/// Lifecycle: `start` -> wait for the byte on `fd` -> read `status` and the
/// result -> `close_gate` -> close `fd` -> `release`. The shim keeps its own
/// reference to the handle until the worker finishes, so `release` can happen
/// while an abandoned request is still winding down.
pub(open) trait Shim {
  /// Start a request. `headers` is `Name\nValue\n` repeated (already validated
  /// to contain no CR, LF or NUL). `timeout_ms <= 0` means no timeout.
  /// `max_bytes` caps the response body. Returns a handle for which `valid` is
  /// true (failures such as a missing library are reported through `status`).
  fn start(
    Self,
    verb : Bytes,
    url : Bytes,
    headers : Bytes,
    body : Bytes,
    has_body : Bool,
    timeout_ms : Int32,
    max_bytes : Int32,
  ) -> Handle
  fn valid(Self, Handle) -> Bool
  /// The read end of the completion pipe. Ownership passes to the caller, who
  /// closes it (through `@raw_fd.RawFd::close`).
  fn fd(Self, Handle) -> @types.Fd
  /// Abort the request and wake the waiter immediately. Idempotent.
  fn cancel(Self, Handle) -> Unit
  /// Make sure nothing will write to the pipe any more (waits for a write that
  /// is in flight). Call before closing `fd`.
  fn close_gate(Self, Handle) -> Unit
  /// 0 ok, 1 network, 2 tls, 3 timeout, 4 cancelled, 5 response too large,
  /// 6 invalid url, 7 unsupported scheme.
  fn status(Self, Handle) -> Int32
  fn http_status(Self, Handle) -> Int32
  /// Length of a result part: 0 error message, 1 response headers
  /// (`Name\nValue\n` repeated), 2 body.
  fn part_len(Self, Handle, Int32) -> Int32
  /// Copy a result part into `dst` (at most its length); returns bytes copied.
  fn part_copy(Self, Handle, Int32, FixedArray[Byte]) -> Int32
  fn release(Self, Handle) -> Unit
}

///|
/// The natively backed `HttpClient`: `S` is the platform shim.
pub struct NativeClient[S] {
  shim : S
}

///|
pub fn[S] NativeClient::new(shim : S) -> NativeClient[S] {
  { shim, }
}

///|
fn encode_headers(headers : Array[(String, String)]) -> Bytes {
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
    sb.write_string("User-Agent\nluna-native-net/0.4\n")
  }
  @utf8.encode(sb.to_string())
}

///|
fn parse_headers(blob : Bytes) -> Array[(String, String)] {
  let text = @utf8.decode_lossy(blob)
  let lines = text.split("\n").map(s => s.to_owned()).collect()
  let out = []
  let mut i = 0
  while i + 1 < lines.length() {
    out.push((lines[i], lines[i + 1]))
    i += 2
  }
  out
}

///|
fn[S : Shim] fetch_part(shim : S, h : Handle, part : Int32) -> Bytes {
  let n = shim.part_len(h, part)
  if n <= 0 {
    return b""
  }
  let buf : FixedArray[Byte] = FixedArray::make(n, 0)
  let got = shim.part_copy(h, part, buf)
  Bytes::from_array(buf[:if got < n { got } else { n }])
}

///|
/// Run one request on the platform stack and await it without blocking the
/// calling thread (or the UI loop it shares): the native worker signals a pipe,
/// the `core/async` scheduler waits on that pipe with every other task.
///
/// Cancelling the awaiting task, or `cancel`, aborts the native request.
pub async fn[S : Shim] NativeClient::execute_once(
  self : NativeClient[S],
  req : @net.HttpRequest,
  cancel : @net.CancelToken,
) -> @net.HttpResponse raise @net.HttpError {
  let shim = self.shim
  if cancel.is_cancelled() {
    raise Cancelled
  }
  let body = match req.body {
    Some(b) => b
    None => b""
  }
  let h = shim.start(
    @utf8.encode(req.method.name()),
    @utf8.encode(req.url),
    encode_headers(req.headers),
    body,
    req.body is Some(_),
    req.timeout_ms,
    if req.max_response_bytes < 0 {
      0
    } else {
      req.max_response_bytes
    },
  )
  if !shim.valid(h) {
    raise Network("out of memory starting request")
  }
  let fd = @raw_fd.RawFd(shim.fd(h)) catch {
    e => {
      shim.cancel(h)
      shim.close_gate(h)
      shim.release(h)
      raise Network("cannot wait for request: \{e}")
    }
  }
  let hook = cancel.on_cancel(() => shim.cancel(h))
  let mut consumed = false
  defer {
    cancel.remove_hook(hook)
    // Not finished (cancelled or failed while waiting): abort the request. After
    // `close_gate` no thread can write to the pipe, so closing it is safe.
    if !consumed {
      shim.cancel(h)
    }
    shim.close_gate(h)
    fd.close()
    shim.release(h)
  }
  let buf : FixedArray[Byte] = FixedArray::make(1, 0)
  let n = fd.read_into_once(buf.mut_view()) catch {
    e => raise Network("waiting for request failed: \{e}")
  }
  consumed = true
  if cancel.is_cancelled() {
    raise Cancelled
  }
  if n <= 0 {
    raise Network("request signal closed unexpectedly")
  }
  match shim.status(h) {
    0 => {
      let status = shim.http_status(h)
      let headers = parse_headers(fetch_part(shim, h, 1))
      let body = fetch_part(shim, h, 2)
      { status, url: req.url, headers, body, }
    }
    2 => raise Tls(@utf8.decode_lossy(fetch_part(shim, h, 0)))
    3 => raise Timeout
    4 => raise Cancelled
    5 => raise ResponseTooLarge
    6 => raise InvalidUrl
    7 => raise UnsupportedScheme
    _ => raise Network(@utf8.decode_lossy(fetch_part(shim, h, 0)))
  }
}

///|
pub impl[S : Shim] @net.HttpClient for NativeClient[S] with fn execute(
  self,
  req,
  cancel,
) {
  self.execute_once(req, cancel)
}
