///|
/// One dispatched Server-Sent Event (WHATWG HTML, "Server-sent events").
#derive(Eq, Debug)
pub(all) struct SseEvent {
  /// The event type: the last `event:` field of the event, `"message"` if none.
  event : String
  /// The `data:` lines of the event joined by `\n` (no trailing newline).
  data : String
  /// The `id:` field if this event carried one (`last_event_id` of the parser
  /// holds the sticky value to send as `Last-Event-ID` when reconnecting).
  id : String?
  /// The `retry:` field (milliseconds) if this event carried a valid one.
  retry : Int32?
}

///|
/// An incremental, allocation-light SSE parser: feed it raw body chunks as
/// they arrive, in any split (inside a line, inside a UTF-8 character, between
/// the CR and the LF of a CRLF), and collect the events each chunk completes.
pub struct SseParser {
  line : Array[Byte]
  mut skip_lf : Bool
  mut started : Bool
  mut event_type : String
  data_lines : Array[String]
  mut event_id : String?
  mut event_retry : Int32?
  mut last_id : String
  mut retry_ms : Int32?
}

///|
pub fn SseParser::new() -> SseParser {
  {
    line: [],
    skip_lf: false,
    started: false,
    event_type: "",
    data_lines: [],
    event_id: None,
    event_retry: None,
    last_id: "",
    retry_ms: None,
  }
}

///|
/// The last event id seen (`""` if none): what to send as `Last-Event-ID`.
pub fn SseParser::last_event_id(self : SseParser) -> String {
  self.last_id
}

///|
/// The last valid `retry:` value (reconnection time in milliseconds), if any.
pub fn SseParser::retry_ms(self : SseParser) -> Int32? {
  self.retry_ms
}

///|
fn SseParser::process_line(self : SseParser, out : Array[SseEvent]) -> Unit {
  let text = @utf8.decode_lossy(Bytes::from_array(self.line))
  self.line.clear()
  if text.length() == 0 {
    // blank line: dispatch the pending event
    if self.data_lines.length() > 0 {
      out.push({
        event: if self.event_type.length() == 0 {
          "message"
        } else {
          self.event_type
        },
        data: self.data_lines.join("\n"),
        id: self.event_id,
        retry: self.event_retry,
      })
    }
    self.data_lines.clear()
    self.event_type = ""
    self.event_id = None
    self.event_retry = None
    return
  }
  if text[0] == ':' {
    return
  }
  let (name, value) = match text.find(":") {
    Some(i) => {
      let mut v = text[i + 1:].to_owned()
      if v.length() > 0 && v[0] == ' ' {
        v = v[1:].to_owned()
      }
      (text[:i].to_owned(), v)
    }
    None => (text, "")
  }
  match name {
    "event" => self.event_type = value
    "data" => self.data_lines.push(value)
    "id" =>
      if !value.contains_char('\u{0}') {
        self.event_id = Some(value)
        self.last_id = value
      }
    "retry" =>
      match parse_int64(value) {
        Some(n) if value.length() > 0 && n <= 2147483647L => {
          let ms = n.to_int()
          self.event_retry = Some(ms)
          self.retry_ms = Some(ms)
        }
        _ => ()
      }
    _ => ()
  }
}

///|
/// Feed the next chunk of the body; returns the events it completed (often
/// none). A leading UTF-8 byte-order mark is ignored.
pub fn SseParser::feed(self : SseParser, chunk : Bytes) -> Array[SseEvent] {
  let out : Array[SseEvent] = []
  let mut i = 0
  let n = chunk.length()
  if !self.started && n > 0 {
    self.started = true
    if n >= 3 && chunk[0] == 0xEF && chunk[1] == 0xBB && chunk[2] == 0xBF {
      i = 3
    }
  }
  while i < n {
    let b = chunk[i]
    i += 1
    if self.skip_lf {
      self.skip_lf = false
      if b == b'\n' {
        continue
      }
    }
    if b == b'\n' {
      self.process_line(out)
    } else if b == b'\r' {
      self.skip_lf = true
      self.process_line(out)
    } else {
      self.line.push(b)
    }
  }
  out
}

///|
/// The stream ended. Per the specification an event that was not terminated
/// by a blank line is **discarded**, so this returns no events by default.
/// With `flush_incomplete = true` an unterminated last line is processed and
/// the pending event is dispatched (lenient servers that close without the
/// final blank line).
pub fn SseParser::finish(
  self : SseParser,
  flush_incomplete~ : Bool = false,
) -> Array[SseEvent] {
  let out : Array[SseEvent] = []
  if flush_incomplete {
    if self.line.length() > 0 {
      self.process_line(out)
    }
    // dispatch whatever is pending
    self.process_line(out)
  }
  self.line.clear()
  self.data_lines.clear()
  self.event_type = ""
  self.event_id = None
  self.event_retry = None
  self.skip_lf = false
  out
}

///|
/// Stream a Server-Sent Events endpoint: `fetch_stream` with `Accept:
/// text/event-stream` and `Cache-Control: no-cache` (unless `req` sets them),
/// each chunk run through an `SseParser`, `on_event` called for every event.
///
/// The response must be `2xx` with a `text/event-stream` content type, else
/// `Network("...")` is raised. It runs until the server closes the stream,
/// `cancel` fires or `on_event` raises. `req.timeout_ms` is an idle timeout:
/// a stream that stays silent longer fails with `Timeout`, so servers should
/// send comment heartbeats (`: ping`) and long-lived streams may set it `<= 0`.
/// Reconnecting (using `last_event_id` / `retry`) is up to the caller.
pub async fn[C : StreamingHttpClient] fetch_sse(
  client : C,
  req : HttpRequest,
  on_event : async (SseEvent) -> Unit raise HttpError,
  cancel~ : CancelToken = CancelToken::new(),
  on_progress~ : (HttpProgress) -> Unit = _ => (),
) -> Unit raise HttpError {
  let headers = req.headers.copy()
  if find_header(headers, "accept") is None {
    headers.push(("Accept", "text/event-stream"))
  }
  if find_header(headers, "cache-control") is None {
    headers.push(("Cache-Control", "no-cache"))
  }
  let parser = SseParser::new()
  ignore(
    fetch_stream(
      client,
      { ..req, headers, },
      async fn(ev) raise HttpError {
        match ev {
          Headers(h) => {
            if !h.ok() {
              raise Network("event stream: unexpected HTTP status \{h.status}")
            }
            let ct = h.header("content-type").unwrap_or("").to_lower()
            if !ct.has_prefix("text/event-stream") {
              raise Network("event stream: unexpected content type \{ct}")
            }
          }
          Chunk(b) =>
            for e in parser.feed(b) {
              on_event(e)
            }
        }
      },
      cancel~,
      on_progress~,
    ),
  )
  for e in parser.finish() {
    on_event(e)
  }
}
