///|
/// Portable transport tests using `MockHttpClient` and `MockWebSocketClient`
/// (runs on both `--target native` and `--target js`).

///|
test "parse_openai_sse_data handles JSON deltas, [DONE] and plain text" {
  assert_eq(
    parse_openai_sse_data(
      "{\"choices\":[{\"delta\":{\"content\":\"Hello \"}}]}",
    ),
    Text("Hello "),
  )
  assert_eq(parse_openai_sse_data("[DONE]"), StreamDone)
  assert_eq(parse_openai_sse_data(""), Ignore)
  assert_eq(parse_openai_sse_data("plain line"), Text("plain line"))
}

///|
async test "run_ai_sse_stream streams chunks via MockHttpClient with Bearer auth" {
  let url = "https://mock.llm/v1/chat/completions"
  let chunk1 = @utf8.encode(
    "data: {\"choices\":[{\"delta\":{\"content\":\"# Hi\\n\\n\"}}]}\n\n",
  )
  let chunk2 = @utf8.encode(
    "data: {\"choices\":[{\"delta\":{\"content\":\"from **SSE**\"}}]}\n\ndata: [DONE]\n\n",
  )
  let mock = @net.MockHttpClient::new().on_stream(
    url,
    [chunk1, chunk2],
    headers=[("Content-Type", "text/event-stream")],
    only=Some(@net.HttpMethod::Post),
  )
  let cancel = @net.CancelToken::new()
  let events : Array[AiStreamEvent] = []
  run_ai_sse_stream(
    mock,
    url,
    "sk-secret-token",
    "gpt-4o-mini",
    [],
    "Say hi",
    cancel,
    fn(ev) { events.push(ev) },
  )
  assert_eq(mock.request_count(), 1)
  assert_eq(
    mock.requests()[0].header("authorization"),
    Some("Bearer sk-secret-token"),
  )
  let mut joined = ""
  let mut saw_done = false
  for ev in events {
    match ev {
      Delta(s) => joined = joined + s
      Done(chunks, _) => {
        assert_eq(chunks, 2)
        saw_done = true
      }
      _ => ()
    }
  }
  assert_eq(joined, "# Hi\n\nfrom **SSE**")
  assert_true(saw_done)
}

///|
async test "run_ai_sse_stream stops immediately when CancelToken fires mid-stream" {
  let url = "https://mock.llm/v1/chat/completions"
  let chunk1 = @utf8.encode(
    "data: {\"choices\":[{\"delta\":{\"content\":\"part-1\"}}]}\n\n",
  )
  let chunk2 = @utf8.encode(
    "data: {\"choices\":[{\"delta\":{\"content\":\"part-2\"}}]}\n\n",
  )
  let mock = @net.MockHttpClient::new().on_stream(
    url,
    [chunk1, chunk2],
    headers=[("Content-Type", "text/event-stream")],
    only=Some(@net.HttpMethod::Post),
  )
  let cancel = @net.CancelToken::new()
  let deltas : Array[String] = []
  let mut cancelled = false
  run_ai_sse_stream(mock, url, "", "gpt-4o-mini", [], "Cancel me", cancel, fn(
    ev,
  ) {
    match ev {
      Delta(s) => {
        deltas.push(s)
        cancel.cancel()
      }
      Cancelled => cancelled = true
      _ => ()
    }
  })
  assert_eq(deltas, ["part-1"])
  assert_true(cancelled)
}

///|
async test "run_ws_room connects, sends, receives echo and disconnects via MockWebSocketClient" {
  let url = "wss://collab.test/ws"
  let mock = @net.MockWebSocketClient::new().echo(url)
  let cancel = @net.CancelToken::new()
  let handle = WsRoomHandle::new(cancel)
  let seen : Array[WsRoomEvent] = []
  let sent_ok : Ref[Bool] = Ref(false)
  let echoed_text : Ref[String] = Ref("")
  run_ws_room(
    mock,
    url,
    "room-token",
    handle,
    fn(ev) {
      seen.push(ev)
      match ev {
        Connected(_) =>
          match handle.send_text("hello room") {
            Ok(_) => sent_ok.val = true
            Err(_) => ()
          }
        PeerMessage(msg, _) => {
          echoed_text.val = msg
          handle.disconnect()
        }
        _ => ()
      }
    },
    max_attempts=1,
    initial_ms=10,
  )
  assert_true(sent_ok.val)
  assert_eq(echoed_text.val, "hello room")
  assert_eq(mock.requests().length(), 1)
  assert_true(handle.sent_bytes() > 0)
  assert_true(seen.any(fn(e) { match e { Connected(_) => true; _ => false } }))
  assert_true(
    seen.any(fn(e) {
      match e {
        PeerMessage(m, _) => m == "hello room"
        _ => false
      }
    }),
  )
  assert_true(
    seen.any(fn(e) { match e { Disconnected(_, _) => true; _ => false } }),
  )
}
