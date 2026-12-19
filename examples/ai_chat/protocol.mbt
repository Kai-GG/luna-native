///|
/// Portable AI SSE + Demo Stream + WebSocket Live Room transport layer.
/// Compiles cleanly on both `--target native` and `--target js`, and works
/// identically with native clients and `MockHttpClient` / `MockWebSocketClient`.

///|
pub let app_user_agent : String = "luna-ai-chat/0.6.0"

///|
#derive(Eq)
pub(all) enum AiStreamEvent {
  Delta(String)
  Progress(Int)
  Done(Int, Int)
  Failed(String)
  Cancelled
}

///|
#derive(Eq)
pub(all) enum WsRoomEvent {
  Connecting(String)
  Connected(String)
  PeerMessage(String, Int)
  Pong(Int)
  Reconnecting(Int, Int, String)
  Disconnected(Int, String)
  Error(String)
}

///|
pub fn error_of_http(e : @net.HttpError) -> String {
  match e {
    InvalidUrl => "Invalid HTTP/HTTPS endpoint URL."
    UnsupportedScheme => "Only http:// and https:// endpoints are supported."
    Network(msg) => "Network error: \{msg}"
    Tls(msg) => "TLS error: \{msg}"
    Timeout => "SSE stream timed out."
    Cancelled => "Cancelled"
    TooManyRedirects => "Too many redirects."
    ResponseTooLarge => "Response exceeded maximum size."
  }
}

///|
pub fn error_of_ws(e : @net.WsError) -> String {
  match e {
    InvalidUrl => "Invalid ws:// or wss:// room URL."
    UnsupportedScheme => "Only ws:// and wss:// URLs are supported."
    Network(msg) => "WebSocket network error: \{msg}"
    Tls(msg) => "WebSocket TLS error: \{msg}"
    Timeout => "WebSocket connection timed out."
    Cancelled => "Disconnected"
    HandshakeFailed(code, msg) => "WebSocket handshake failed (\{code}): \{msg}"
    Protocol(msg) => "WebSocket protocol error: \{msg}"
    MessageTooLarge => "WebSocket message too large."
    QueueFull => "WebSocket outgoing queue is full."
    NotOpen => "WebSocket is not open."
    Unsupported(msg) => "Unsupported WebSocket operation: \{msg}"
  }
}

///|
/// Build an OpenAI-compatible `/v1/chat/completions` JSON request body with
/// `stream: true`.
pub fn build_chat_request_body(
  model : String,
  history : Array[ChatMessage],
  user_prompt : String,
) -> Bytes {
  let msgs : Array[Json] = []
  let sys : Map[String, Json] = Map([])
  sys["role"] = Json::string("system")
  sys["content"] = Json::string(
    "You are Luna AI, a helpful assistant running inside Luna Native desktop chat. Reply in concise Markdown.",
  )
  msgs.push(Json::object(sys))
  let start = if history.length() > 12 { history.length() - 12 } else { 0 }
  for i in start..<history.length() {
    let m = history[i]
    if m.role == "user" || m.role == "assistant" {
      let item : Map[String, Json] = Map([])
      item["role"] = Json::string(m.role)
      item["content"] = Json::string(m.content)
      msgs.push(Json::object(item))
    }
  }
  let latest : Map[String, Json] = Map([])
  latest["role"] = Json::string("user")
  latest["content"] = Json::string(user_prompt)
  msgs.push(Json::object(latest))

  let root : Map[String, Json] = Map([])
  root["model"] = Json::string(
    if model.trim(chars=" \t\r\n").to_owned() == "" {
      "gpt-4o-mini"
    } else {
      model
    },
  )
  root["stream"] = Json::boolean(true)
  root["messages"] = Json::array(msgs)
  @utf8.encode(Json::object(root).stringify())
}

///|
pub fn build_chat_sse_request(
  url : String,
  token : String,
  model : String,
  history : Array[ChatMessage],
  prompt : String,
) -> @net.HttpRequest {
  let headers = [
    ("Content-Type", "application/json"),
    ("Accept", "text/event-stream"),
    ("Cache-Control", "no-cache"),
    ("User-Agent", app_user_agent),
  ]
  let t = token.trim(chars=" \t\r\n").to_owned()
  if t != "" {
    headers.push(("Authorization", "Bearer \{t}"))
  }
  let body = build_chat_request_body(model, history, prompt)
  { ..@net.HttpRequest::post(url, body, headers~), timeout_ms: 45000 }
}

///|
#derive(Eq, Debug)
pub(all) enum ParsedSseChunk {
  Text(String)
  StreamDone
  Ignore
}

///|
/// Parse one SSE `data:` line from an OpenAI-compatible chat completions stream.
/// Supports `data: [DONE]`, `choices[0].delta.content`, `choices[0].text`, and
/// plain-text fallback payloads for simple SSE test servers.
pub fn parse_openai_sse_data(raw : String) -> ParsedSseChunk {
  let trimmed = raw.trim(chars=" \t\r\n").to_owned()
  if trimmed == "" {
    return Ignore
  }
  if trimmed == "[DONE]" {
    return StreamDone
  }
  match (@json.parse(trimmed) catch { _ => Json::null() }) {
    Object(obj) => {
      match obj.get("choices") {
        Some(Array(choices)) if choices.length() > 0 =>
          match choices[0] {
            Object(ch) => {
              match ch.get("delta") {
                Some(Object(delta)) =>
                  match delta.get("content") {
                    Some(String(s)) if s != "" => return Text(s)
                    _ => ()
                  }
                _ => ()
              }
              match ch.get("text") {
                Some(String(s)) if s != "" => return Text(s)
                _ => ()
              }
            }
            _ => ()
          }
        _ => ()
      }
      match obj.get("delta") {
        Some(String(s)) if s != "" => return Text(s)
        _ => ()
      }
      Ignore
    }
    _ => Text(trimmed)
  }
}

///|
/// Execute an OpenAI-compatible SSE stream through any `@net.StreamingHttpClient`
/// (`NativeHttpClient` or `MockHttpClient`) with live `CancelToken` support.
pub async fn[C : @net.StreamingHttpClient] run_ai_sse_stream(
  client : C,
  url : String,
  token : String,
  model : String,
  history : Array[ChatMessage],
  prompt : String,
  cancel : @net.CancelToken,
  emit : (AiStreamEvent) -> Unit,
) -> Unit {
  let req = build_chat_sse_request(url, token, model, history, prompt)
  let chunks : Ref[Int] = Ref(0)
  let bytes : Ref[Int] = Ref(0)
  let done_seen : Ref[Bool] = Ref(false)
  let res : Result[Unit, @net.HttpError] = Ok(
    @net.fetch_sse(
      client,
      req,
      fn(ev) raise @net.HttpError {
        if cancel.is_cancelled() {
          raise Cancelled
        }
        match parse_openai_sse_data(ev.data) {
          Text(s) => {
            chunks.val += 1
            bytes.val += s.length()
            emit(Delta(s))
          }
          StreamDone => done_seen.val = true
          Ignore => ()
        }
      },
      cancel~,
      on_progress=fn(p) {
        let b = p.bytes_received.to_int()
        if b > bytes.val {
          bytes.val = b
        }
        emit(Progress(bytes.val))
      },
    ),
  ) catch {
    e => Err(e)
  }
  match res {
    Ok(_) => {
      ignore(done_seen.val)
      emit(Done(chunks.val, bytes.val))
    }
    Err(Cancelled) => emit(Cancelled)
    Err(e) => emit(Failed(error_of_http(e)))
  }
}

///|
/// Deterministic offline Demo Mode response chunks for any prompt, showcasing
/// streaming partial Markdown: headings, bold/italic/inline-code, fenced code
/// blocks (with Copy button), clickable links, lists, blockquotes, and tables.
pub fn demo_chunks_for_prompt(prompt : String) -> Array[String] {
  let topic = if prompt.length() > 64 {
    prompt[:64].to_owned() + "..."
  } else {
    prompt
  }
  [
    "## Response to `\{topic}`\n\n",
    "Streaming live in **Demo Mode** — no API key required. ",
    "Each chunk grows this message card dynamically inside a variable-height `<VirtualList>`.\n\n",
    "### Key v0.6.0 Capabilities\n\n",
    "- **Multi-file TSX**: isolated per-file symbols compiled by `luna-tsx`\n",
    "- **Native Transport**: 3-OS SSE streaming + full-duplex RFC 6455 WebSocket\n",
    "- **Pure MoonBit Markdown**: partial mid-stream rendering with copyable code & [Luna Native Docs](https://github.com/Kai-GG/luna-native)\n\n",
    "> Tip: Click **Copy** on the fenced block below or press `Ctrl/Cmd+K` for the Command Palette.\n\n",
    "```moonbit\n",
    "pub async fn stream_reply(url : String, cancel : @net.CancelToken) -> Unit {\n",
    "  // Incremental patches keep mounted widgets bounded even at 2,000+ rows\n",
    "  println(\"Streaming from \\{url} (cancelled=\\{cancel.is_cancelled()})\")\n",
    "}\n",
    "```\n\n",
    "| Component | Protocol | Update Cost |\n",
    "| --- | --- | --- |\n",
    "| VirtualList | v10 | O(log N) height index |\n",
    "| Markdown | v10 | Incremental block sync |\n",
    "| WebSocket | RFC 6455 | Non-blocking event loop |\n",
  ]
}

///|
/// Handle for sending live text or ping frames to an active WebSocket room.
pub struct WsRoomHandle {
  priv mut socket : @net.WebSocket?
  priv cancel : @net.CancelToken
  priv mut sent_bytes : Int
}

///|
pub fn WsRoomHandle::new(cancel : @net.CancelToken) -> WsRoomHandle {
  { socket: None, cancel, sent_bytes: 0 }
}

///|
pub fn WsRoomHandle::sent_bytes(self : WsRoomHandle) -> Int {
  self.sent_bytes
}

///|
pub fn stream_ev_kind(ev : AiStreamEvent) -> String {
  match ev {
    Delta(_) => "delta"
    Progress(_) => "progress"
    Done(_, _) => "done"
    Failed(_) => "failed"
    Cancelled => "cancelled"
  }
}

///|
pub fn stream_ev_text(ev : AiStreamEvent) -> String {
  match ev {
    Delta(s) | Failed(s) => s
    _ => ""
  }
}

///|
pub fn stream_ev_chunks(ev : AiStreamEvent) -> Int {
  match ev {
    Done(c, _) => c
    _ => 0
  }
}

///|
pub fn stream_ev_bytes(ev : AiStreamEvent) -> Int {
  match ev {
    Progress(b) | Done(_, b) => b
    _ => 0
  }
}

///|
pub fn ws_ev_kind(ev : WsRoomEvent) -> String {
  match ev {
    Connecting(_) => "connecting"
    Connected(_) => "connected"
    PeerMessage(_, _) => "message"
    Pong(_) => "pong"
    Reconnecting(_, _, _) => "reconnecting"
    Disconnected(_, _) => "disconnected"
    Error(_) => "error"
  }
}

///|
pub fn ws_ev_text(ev : WsRoomEvent) -> String {
  match ev {
    Connecting(s)
    | Connected(s)
    | PeerMessage(s, _)
    | Reconnecting(_, _, s)
    | Disconnected(_, s)
    | Error(s) => s
    Pong(_) => ""
  }
}

///|
pub fn ws_ev_code(ev : WsRoomEvent) -> Int {
  match ev {
    Disconnected(c, _) => c
    Reconnecting(attempt, _, _) => attempt
    _ => 0
  }
}

///|
pub fn ws_ev_bytes(ev : WsRoomEvent) -> Int {
  match ev {
    PeerMessage(_, b) | Pong(b) => b
    Reconnecting(_, delay_ms, _) => delay_ms
    _ => 0
  }
}

///|
pub fn WsRoomHandle::is_open(self : WsRoomHandle) -> Bool {
  match self.socket {
    Some(ws) => ws.is_open()
    None => false
  }
}

///|
pub fn WsRoomHandle::send_text(
  self : WsRoomHandle,
  text : String,
) -> Result[Int, String] {
  match self.socket {
    None => Err("Not connected to a WebSocket room.")
    Some(ws) => {
      ws.send_text(text) catch {
        e => return Err(error_of_ws(e))
      }
      let n = @utf8.encode(text).length()
      self.sent_bytes += n
      Ok(n)
    }
  }
}

///|
pub fn WsRoomHandle::disconnect(self : WsRoomHandle) -> Unit {
  match self.socket {
    Some(ws) => {
      ws.close(code=1000, reason="user left room") catch {
        _ => ()
      }
      self.socket = None
    }
    None => ()
  }
  self.cancel.cancel()
}

///|
/// Connect and keep a WebSocket collaboration room alive using `@net.reconnecting`
/// + `CancelToken`. Works on native backends and `MockWebSocketClient`.
pub async fn[C : @net.WebSocketClient] run_ws_room(
  client : C,
  url : String,
  token : String,
  handle : WsRoomHandle,
  emit : (WsRoomEvent) -> Unit,
  max_attempts~ : Int32 = 3,
  initial_ms~ : Int32 = 150,
) -> Unit {
  let headers : Array[(String, String)] = []
  let t = token.trim(chars=" \t\r\n").to_owned()
  if t != "" {
    headers.push(("Authorization", "Bearer \{t}"))
  }
  emit(Connecting(url))
  let opts = @net.WsOptions::new(headers~, cancel=handle.cancel)
  let backoff = @net.Backoff::new(
    initial_ms~,
    max_ms=2000,
    factor=2.0,
    jitter=0.25,
    max_attempts~,
  )
  let res : Result[Unit, @net.WsError] = Ok(
    @net.reconnecting(
      client,
      url,
      fn(ws, ev) {
        match ev {
          Open(proto) => {
            handle.socket = Some(ws)
            emit(Connected(proto))
          }
          TextMessage(msg) => emit(PeerMessage(msg, @utf8.encode(msg).length()))
          BinaryMessage(b) =>
            emit(PeerMessage("[\{b.length()} binary bytes]", b.length()))
          Pong(b) => emit(Pong(b.length()))
          Error(e) => emit(Error(error_of_ws(e)))
          Closed(code, reason, _) => {
            handle.socket = None
            emit(Disconnected(code, reason))
          }
        }
      },
      options=opts,
      backoff~,
      reconnect_on_clean=false,
      on_retry=fn(attempt, delay_ms, err) {
        emit(Reconnecting(attempt, delay_ms, error_of_ws(err)))
      },
    ),
  ) catch {
    e => Err(e)
  }
  handle.socket = None
  match res {
    Ok(_) => ()
    Err(Cancelled) => emit(Disconnected(1000, "cancelled"))
    Err(e) => emit(Error(error_of_ws(e)))
  }
}
