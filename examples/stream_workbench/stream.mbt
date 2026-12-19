///|
/// The streaming side of the workbench: one GET whose body is read as it
/// arrives. `run_stream` is generic over `@net.StreamingHttpClient`, so the
/// same code runs on the platform stacks (libcurl, NSURLSession, WinHTTP) in
/// the app and on `MockHttpClient` in tests, on every target.
///
/// - `text/event-stream` bodies go through the portable `SseParser`: every
///   dispatched event is an item `(event name, data)`.
/// - anything else (`application/x-ndjson`, `text/plain`, ...) is read as
///   text lines: every non-empty line is an item `("line", text)`.
/// - download progress reaches the sink after each chunk (`Progress`).
/// Cancelling the token aborts the native transfer at once and ends the run
/// without another report.

///|
pub let user_agent : String = "luna-stream-workbench"

///|
/// The request for `url`: the stream media types, a user agent and, when a
/// token is given, `Authorization: Bearer <token>`. The token goes to this
/// one URL's origin only: the redirect engine strips it when a redirect leaves
/// the origin.
pub fn stream_request(url : String, token : String) -> @net.HttpRequest {
  let headers = [
    ("Accept", "text/event-stream, application/x-ndjson, text/plain;q=0.8"),
    ("Cache-Control", "no-cache"),
    ("User-Agent", user_agent),
  ]
  let t = token.trim(chars=" \t\r\n").to_owned()
  if t != "" {
    headers.push(("Authorization", "Bearer \{t}"))
  }
  // the timeout of a stream is an idle timeout: servers send heartbeats
  { ..@net.HttpRequest::get(url, headers~), timeout_ms: 30000, }
}

///|
pub fn error_of_http(e : @net.HttpError) -> String {
  match e {
    InvalidUrl => "That is not a valid http(s) URL."
    UnsupportedScheme => "Only http and https URLs are supported."
    Network(msg) => "Network error: \{msg}"
    Tls(msg) => "Secure connection failed (\{msg})"
    Timeout => "The stream stayed silent too long (timed out)."
    Cancelled => "Stopped"
    TooManyRedirects => "Too many redirects."
    ResponseTooLarge => "The response was too large."
  }
}

///|
/// Splits a byte stream into UTF-8 lines across chunk boundaries (a character
/// or the line break may be cut anywhere).
priv struct LineSplitter {
  pending : Array[Byte]
}

///|
fn LineSplitter::new() -> LineSplitter {
  { pending: [], }
}

///|
fn LineSplitter::decode(bytes : Array[Byte]) -> String {
  @utf8.decode_lossy(Bytes::from_array(bytes[:])[:])
}

///|
fn LineSplitter::feed(self : LineSplitter, chunk : Bytes) -> Array[String] {
  let out : Array[String] = []
  for b in chunk {
    if b == b'\n' {
      let line = LineSplitter::decode(self.pending)
        .trim(chars=" \r\t")
        .to_owned()
      self.pending.clear()
      if line != "" {
        out.push(line)
      }
    } else {
      self.pending.push(b)
    }
  }
  out
}

///|
/// The unterminated last line, if any.
fn LineSplitter::finish(self : LineSplitter) -> Array[String] {
  let line = LineSplitter::decode(self.pending).trim(chars=" \r\t").to_owned()
  self.pending.clear()
  if line == "" {
    []
  } else {
    [line]
  }
}

///|
fn sse_item(e : @net.SseEvent) -> (String, String) {
  (e.event, e.data)
}

///|
/// Stream `url` (see the module comment). Reports to `emit` in order:
/// `Opened`, `Items` / `Progress` as chunks arrive, then `Finished` or
/// `Failed`; a cancelled run reports nothing more. `emit` runs on the caller's
/// task (the UI thread's event loop).
pub async fn[C : @net.StreamingHttpClient] run_stream(
  client : C,
  url : String,
  token : String,
  cancel : @net.CancelToken,
  emit : (StreamEvent) -> Unit,
) -> Unit {
  let sse : Ref[Bool] = Ref(false)
  let parser = @net.SseParser::new()
  let lines = LineSplitter::new()
  let total : Ref[Int32] = Ref(-1)
  let failed : Ref[Bool] = Ref(false)
  let result : Result[@net.HttpProgress, @net.HttpError] = Ok(
    @net.fetch_stream(
      client,
      stream_request(url, token),
      fn(ev) raise @net.HttpError {
        match ev {
          Headers(h) => {
            let ctype = h.header("content-type").unwrap_or("").to_lower()
            sse.val = ctype.has_prefix("text/event-stream")
            total.val = match h.content_length {
              Some(n) => n.to_int()
              None => -1
            }
            emit(
              Opened(
                h.status,
                if ctype == "" {
                  "stream"
                } else {
                  ctype
                },
                total.val,
              ),
            )
            if !h.ok() {
              // the model reports the failure; skip the error body
              failed.val = true
              raise Cancelled
            }
          }
          Chunk(b) => {
            let items : Array[(String, String)] = if sse.val {
              parser.feed(b).map(sse_item)
            } else {
              lines.feed(b).map(fn(l) { ("line", l) })
            }
            if items.length() > 0 {
              emit(Items(items))
            }
          }
        }
      },
      cancel~,
      on_progress=fn(p) { emit(Progress(p.bytes_received.to_int(), total.val)) },
    ),
  ) catch {
    e => Err(e)
  }
  match result {
    Ok(_) => {
      let tail : Array[(String, String)] = if sse.val {
        parser.finish(flush_incomplete=true).map(sse_item)
      } else {
        lines.finish().map(fn(l) { ("line", l) })
      }
      if tail.length() > 0 {
        emit(Items(tail))
      }
      emit(Finished)
    }
    Err(Cancelled) => if failed.val { emit(Finished) }
    Err(e) => if !cancel.is_cancelled() { emit(Failed(error_of_http(e))) }
  }
}
