///|
/// Download progress. `total_bytes` is the `Content-Length` when the server
/// sent one and the body is not content-encoded (compressed bodies are decoded
/// by the platform, so their wire length says nothing about decoded bytes);
/// it is `None` for chunked responses and event streams.
#derive(Eq, Debug)
pub(all) struct HttpProgress {
  bytes_received : Int64
  total_bytes : Int64?
}

///|
/// The head of a streaming response, delivered as soon as the status line and
/// headers have arrived (after redirects were followed).
pub(all) struct StreamHead {
  status : Int32
  /// The final URL (after redirects).
  url : String
  headers : Array[(String, String)]
  /// Declared body size, or `None` (chunked, unknown, or content-encoded).
  content_length : Int64?
}

///|
/// The first header named `name` (ASCII case-insensitive), or `None`.
pub fn StreamHead::header(self : StreamHead, name : String) -> String? {
  find_header(self.headers, name)
}

///|
/// True for a `2xx` status.
pub fn StreamHead::ok(self : StreamHead) -> Bool {
  self.status >= 200 && self.status < 300
}

///|
/// What a streaming request delivers, in order: exactly one `Headers`, then
/// zero or more `Chunk`s (each a fresh `Bytes` the callback may keep).
pub(all) enum StreamEvent {
  Headers(StreamHead)
  Chunk(Bytes)
}

///|
/// A backend that can stream **one** HTTP exchange (no redirects).
///
/// `execute_stream` calls `on_event` with the head as soon as it arrives and
/// with each body chunk as it arrives, without buffering the body. When
/// `on_event` returns `false` the transfer is aborted and `execute_stream`
/// returns normally (the redirect engine uses this to skip the body of a
/// `3xx`). An error raised by `on_event` aborts the transfer and propagates.
/// `max_bytes < 0` means unlimited; otherwise a body larger than `max_bytes`
/// fails with `ResponseTooLarge`. `req.timeout_ms` is an **idle** timeout for
/// streams: the longest silence tolerated while connecting or between bytes,
/// so a long-lived event stream is not cut off while it keeps talking.
/// `cancel` aborts promptly with `Cancelled`.
pub(open) trait StreamingHttpClient {
  async fn execute_stream(
    Self,
    HttpRequest,
    CancelToken,
    Int64,
    async (StreamEvent) -> Bool raise HttpError,
  ) -> Unit raise HttpError
}

///|
/// Parse a non-negative decimal `Int64`.
fn parse_int64(s : String) -> Int64? {
  let t = s.trim(chars=" \t").to_owned()
  if t.length() == 0 || t.length() > 18 {
    return None
  }
  let mut n = 0L
  for c in t {
    if c < '0' || c > '9' {
      return None
    }
    n = n * 10L + (c.to_int() - 48).to_int64()
  }
  Some(n)
}

///|
/// The declared body size: `Content-Length`, unless the body is
/// content-encoded (then the wire length is not the decoded length).
fn declared_length(headers : Array[(String, String)]) -> Int64? {
  match find_header(headers, "content-encoding") {
    Some(enc) if enc.trim(chars=" \t").to_owned().to_lower() != "identity" =>
      None
    _ =>
      match find_header(headers, "content-length") {
        Some(v) => parse_int64(v)
        None => None
      }
  }
}

///|
/// Stream `req` with `client`: the redirect policy of `send` (one engine for
/// every backend, credentials stripped across origins), then the body in
/// pieces as they arrive.
///
/// - `on_event` receives `Headers` once the final response head is known (a
///   followed redirect never reaches it), then every `Chunk`. It may suspend;
///   native backends apply backpressure (a bounded queue) while it does. It
///   may raise any `HttpError` (for example `Cancelled`) to abort the transfer.
/// - `on_progress` is called with `bytes_received = 0` when the head arrives
///   and again after every chunk. It must not block.
/// - `max_bytes` caps the **body** (default `None`: unlimited, for event
///   streams); exceeding it raises `ResponseTooLarge` and aborts the transfer.
///   `req.max_response_bytes` is not used for streams.
/// - `cancel` aborts the native transfer at once and raises `Cancelled`.
/// - `req.timeout_ms` is an idle timeout (see `StreamingHttpClient`); `<= 0`
///   disables it.
///
/// Returns the final progress (total bytes of the body).
pub async fn[C : StreamingHttpClient] fetch_stream(
  client : C,
  req : HttpRequest,
  on_event : async (StreamEvent) -> Unit raise HttpError,
  cancel~ : CancelToken = CancelToken::new(),
  max_bytes~ : Int64? = None,
  on_progress~ : (HttpProgress) -> Unit = _ => (),
) -> HttpProgress raise HttpError {
  validate_request(req)
  let max_hops = match req.redirect {
    Follow(n) => if n < 0 { 0 } else { n }
    Manual => 0
  }
  let cap : Int64 = match max_bytes {
    Some(n) => if n < 0L { 0L } else { n }
    None => -1L
  }
  let mut cur = req
  let mut hops = 0
  let mut received = 0L
  while true {
    if cancel.is_cancelled() {
      raise Cancelled
    }
    let url = Url::parse(cur.url)
    let hop = { ..cur, url: url.to_string(), }
    let mut next : HttpRequest? = None
    let mut too_large = false
    let mut total : Int64? = None
    client.execute_stream(hop, cancel, cap, async fn(ev) raise HttpError {
      match ev {
        Headers(h) => {
          let resp = HttpResponse::new(h.status, headers=h.headers)
          if req.redirect != Manual {
            match next_hop(hop, url, resp) {
              Some(n) => {
                next = Some(n)
                return false
              }
              None => ()
            }
          }
          total = declared_length(h.headers)
          let head = {
            status: h.status,
            url: url.to_string(),
            headers: h.headers,
            content_length: total,
          }
          on_event(Headers(head))
          on_progress({ bytes_received: 0L, total_bytes: total, })
          true
        }
        Chunk(b) => {
          if cancel.is_cancelled() {
            raise Cancelled
          }
          received += b.length().to_int64()
          if cap >= 0L && received > cap {
            too_large = true
            return false
          }
          on_event(Chunk(b))
          on_progress({ bytes_received: received, total_bytes: total, })
          true
        }
      }
    })
    if too_large {
      raise ResponseTooLarge
    }
    match next {
      None => return { bytes_received: received, total_bytes: total, }
      Some(n) => {
        hops += 1
        if hops > max_hops {
          raise TooManyRedirects
        }
        cur = n
      }
    }
  }
  raise Network("unreachable")
}
