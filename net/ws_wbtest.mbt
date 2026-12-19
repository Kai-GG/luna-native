///|
async fn collect(ws : WebSocket, n : Int32) -> Array[WsEvent] {
  let out = []
  while out.length() < n {
    match ws.next_event() {
      Some(ev) => out.push(ev)
      None => break
    }
  }
  out
}

///|
fn werr(f : () -> Unit raise WsError) -> WsError? {
  try {
    f()
    None
  } catch {
    e => Some(e)
  }
}

///|
test "url: ws and wss are normalised, others rejected" {
  let o = WsOptions::new()
  let a = WsRequest::parse("WS://Example.COM/chat?x=1#frag", o)
  assert_eq(a.url, "ws://example.com/chat?x=1")
  assert_eq(a.host, "example.com")
  assert_eq(a.port, 80)
  assert_false(a.secure)
  assert_eq(a.target, "/chat?x=1")
  assert_eq(a.http_url(), "http://example.com/chat?x=1")
  let b = WsRequest::parse("wss://h.test:8443", o)
  assert_eq(b.url, "wss://h.test:8443/")
  assert_eq(b.port, 8443)
  assert_true(b.secure)
  assert_eq(b.http_url(), "https://h.test:8443/")
  let c = WsRequest::parse("wss://h.test:443/p", o)
  assert_eq(c.url, "wss://h.test/p")
  assert_eq(c.port, 443)
  let bad = (u : String) => {
    try {
      ignore(WsRequest::parse(u, o))
      None
    } catch {
      e => Some(e)
    }
  }
  assert_eq(bad("http://x.test/"), Some(UnsupportedScheme))
  assert_eq(bad("https://x.test/"), Some(UnsupportedScheme))
  assert_eq(bad("x.test/ws"), Some(InvalidUrl))
  assert_eq(bad("ws://"), Some(InvalidUrl))
  assert_eq(bad("ws://a b/"), Some(InvalidUrl))
  assert_eq(bad("ws://user:pw@x.test/"), Some(InvalidUrl))
}

///|
test "options: headers and subprotocols are validated" {
  let parse = (o : WsOptions) => {
    try {
      ignore(WsRequest::parse("ws://x.test/", o))
      None
    } catch {
      e => Some(e)
    }
  }
  assert_eq(
    parse(
      WsOptions::new(headers=[("Authorization", "Bearer t")], protocols=[
        "chat.v1", "chat.v2",
      ]),
    ),
    None,
  )
  assert_true(
    parse(WsOptions::new(headers=[("X-A", "a\r\nInjected: 1")]))
    is Some(WsError::Network(_)),
  )
  assert_true(
    parse(WsOptions::new(headers=[("Bad Name", "v")]))
    is Some(WsError::Network(_)),
  )
  assert_true(
    parse(WsOptions::new(headers=[("", "v")])) is Some(WsError::Network(_)),
  )
  for
    reserved in [
      "Host", "upgrade", "Connection", "Sec-WebSocket-Key", "sec-websocket-protocol",
      "Content-Length",
    ] {
    assert_true(
      parse(WsOptions::new(headers=[(reserved, "x")]))
      is Some(WsError::Network(_)),
    )
  }
  assert_true(
    parse(WsOptions::new(protocols=["a b"])) is Some(WsError::Network(_)),
  )
  assert_true(
    parse(WsOptions::new(protocols=[""])) is Some(WsError::Network(_)),
  )
}

///|
async test "mock: open, echo text and binary, protocol negotiation" {
  let mock = MockWebSocketClient::new().echo(
    "wss://chat.test/ws",
    protocol=Some("v2"),
  )
  let ws = websocket_connect(
    mock,
    "wss://chat.test/ws",
    options=WsOptions::new(protocols=["v1", "v2"], headers=[
      ("Authorization", "Bearer t"),
    ]),
  )
  assert_eq(ws.protocol(), "v2")
  assert_eq(ws.ready_state(), Open)
  assert_true(ws.is_open())
  ws.send_text("hi")
  ws.send_binary(b"\x00\x01")
  let evs = collect(ws, 3)
  assert_eq(evs, [Open("v2"), TextMessage("hi"), BinaryMessage(b"\x00\x01")])
  // the request the mock saw
  let req = mock.requests()[0]
  assert_eq(req.url, "wss://chat.test/ws")
  assert_eq(req.options.headers, [("Authorization", "Bearer t")])
  assert_eq(req.options.protocols, ["v1", "v2"])
  ws.dispose()
}

///|
async test "mock: a protocol the client did not offer is not selected" {
  let mock = MockWebSocketClient::new().on(
    "ws://a.test/",
    protocol=Some("secret"),
  )
  let ws = websocket_connect(
    mock,
    "ws://a.test/",
    options=WsOptions::new(protocols=["v1"]),
  )
  assert_eq(ws.protocol(), "")
  assert_eq(ws.next_event(), Some(Open("")))
  ws.dispose()
}

///|
async test "mock: client close handshake with code and reason, then the stream ends" {
  let mock = MockWebSocketClient::new().echo("ws://a.test/")
  let ws = websocket_connect(mock, "ws://a.test/")
  ws.close(code=4001, reason="done here")
  assert_eq(ws.ready_state(), Closed)
  assert_eq(collect(ws, 10), [Open(""), Closed(4001, "done here", true)])
  assert_eq(ws.next_event(), None)
  assert_eq(ws.next_event(), None)
  assert_eq(mock.connections()[0].client_closes, [(4001, "done here")])
  // idempotent in every state
  ws.close()
  ws.abort()
  ws.dispose()
  ws.dispose()
  assert_true(werr(() => ws.send_text("late")) is Some(NotOpen))
}

///|
async test "mock: closing state until the server answers" {
  let mock = MockWebSocketClient::new().on("ws://a.test/", script=p => {
    p.set_auto_close(false)
  })
  let ws = websocket_connect(mock, "ws://a.test/")
  ws.close()
  assert_eq(ws.ready_state(), Closing)
  assert_true(werr(() => ws.send_text("x")) is Some(NotOpen))
  ws.close(code=4000) // second close is a no-op
  mock.connections()[0].close(1000, reason="ok")
  assert_eq(collect(ws, 5), [Open(""), Closed(1000, "ok", true)])
  assert_eq(ws.ready_state(), Closed)
}

///|
async test "mock: server-initiated close" {
  let mock = MockWebSocketClient::new().on("ws://a.test/", script=p => {
    p.send_text("welcome")
    p.close(1001, reason="going away")
    p.send_text("after close is ignored")
  })
  let ws = websocket_connect(mock, "ws://a.test/")
  assert_eq(collect(ws, 10), [
    Open(""),
    TextMessage("welcome"),
    Closed(1001, "going away", true),
  ])
  assert_eq(ws.next_event(), None)
  assert_eq(ws.ready_state(), Closed)
}

///|
async test "mock: ping, pong and server ping" {
  let mock = MockWebSocketClient::new().on("ws://a.test/")
  let ws = websocket_connect(mock, "ws://a.test/")
  ws.send_ping(payload=b"abc")
  ws.send_ping()
  assert_eq(collect(ws, 3), [Open(""), Pong(b"abc"), Pong(b"")])
  mock.connections()[0].send_ping(payload=b"srv")
  assert_eq(mock.connections()[0].client_pongs, [b"srv"])
  assert_true(
    werr(() => ws.send_ping(payload=Bytes::make(126, b'x')))
    is Some(Protocol(_)),
  )
  // a silent server: no pong
  let quiet = MockWebSocketClient::new().on("ws://q.test/", script=p => {
    p.set_auto_pong(false)
  })
  let q = websocket_connect(quiet, "ws://q.test/")
  q.send_ping()
  q.abort()
  assert_eq(collect(q, 5), [
    Open(""),
    Error(WsError::Cancelled),
    Closed(1006, "", false),
  ])
}

///|
async test "mock: abnormal drop reports Error then Closed(1006)" {
  let mock = MockWebSocketClient::new().on("ws://a.test/")
  let ws = websocket_connect(mock, "ws://a.test/")
  mock.connections()[0].drop()
  assert_eq(collect(ws, 5), [
    Open(""),
    Error(WsError::Network("connection reset by peer")),
    Closed(1006, "", false),
  ])
  assert_eq(ws.ready_state(), Closed)
  assert_eq(ws.next_event(), None)
}

///|
async test "mock: handshake rejection, no route, bad close arguments" {
  let mock = MockWebSocketClient::new()
    .reject("wss://x.test/private", 401, message="Unauthorized")
    .on("wss://x.test/ok")
  let e = try {
    ignore(websocket_connect(mock, "wss://x.test/private"))
    None
  } catch {
    e => Some(e)
  }
  assert_eq(e, Some(HandshakeFailed(401, "Unauthorized")))
  let e2 = try {
    ignore(websocket_connect(mock, "wss://nowhere.test/"))
    None
  } catch {
    e => Some(e)
  }
  assert_true(e2 is Some(WsError::Network(_)))
  let ws = websocket_connect(mock, "wss://x.test/ok")
  assert_true(werr(() => ws.close(code=1005)) is Some(Protocol(_)))
  assert_true(werr(() => ws.close(code=1006)) is Some(Protocol(_)))
  assert_true(werr(() => ws.close(code=999)) is Some(Protocol(_)))
  assert_true(
    werr(() => ws.close(reason=String::make(124, 'x'))) is Some(Protocol(_)),
  )
  assert_eq(ws.ready_state(), Open) // nothing started
  ws.close(code=3000, reason=String::make(123, 'x'))
  ws.dispose()
}

///|
async test "mock: send queue limit" {
  let mock = MockWebSocketClient::new().on("ws://a.test/", script=p => {
    p.set_send_limit(10)
  })
  let ws = websocket_connect(mock, "ws://a.test/")
  ws.send_text("12345")
  ws.send_binary(b"12345")
  assert_true(werr(() => ws.send_text("1")) is Some(QueueFull))
  ws.dispose()
}

///|
async test "mock: cancel token before and after connecting" {
  let mock = MockWebSocketClient::new().on("ws://a.test/")
  let pre = CancelToken::new()
  pre.cancel()
  let e = try {
    ignore(
      websocket_connect(
        mock,
        "ws://a.test/",
        options=WsOptions::new(cancel=pre),
      ),
    )
    None
  } catch {
    e => Some(e)
  }
  assert_eq(e, Some(WsError::Cancelled))
  assert_eq(mock.requests().length(), 0)
  // cancelling an open connection ends the stream with Error(WsError::Cancelled), Closed(1006)
  let tok = CancelToken::new()
  let ws = websocket_connect(
    mock,
    "ws://a.test/",
    options=WsOptions::new(cancel=tok),
  )
  tok.cancel()
  tok.cancel()
  assert_eq(ws.ready_state(), Closed)
  assert_eq(collect(ws, 5), [
    Open(""),
    Error(WsError::Cancelled),
    Closed(1006, "", false),
  ])
  ws.dispose()
}

///|
async test "run delivers every event; a raising callback aborts" {
  let mock = MockWebSocketClient::new().on("ws://a.test/", script=p => {
    p.send_text("a")
    p.send_text("b")
    p.close(1000, reason="end")
  })
  let ws = websocket_connect(mock, "ws://a.test/")
  let seen = []
  ws.run(async fn(ev) raise WsError { seen.push(ev) })
  assert_eq(seen, [
    Open(""),
    TextMessage("a"),
    TextMessage("b"),
    Closed(1000, "end", true),
  ])
  let mock2 = MockWebSocketClient::new().on("ws://b.test/", script=p => {
    p.send_text("x")
  })
  let ws2 = websocket_connect(mock2, "ws://b.test/")
  let r = try {
    ws2.run(async fn(ev) raise WsError {
      if ev is TextMessage(_) {
        raise WsError::Network("boom")
      }
    })
    None
  } catch {
    e => Some(e)
  }
  assert_eq(r, Some(WsError::Network("boom")))
  assert_eq(ws2.ready_state(), Closed)
}

///|
async test "with_websocket always disposes" {
  let mock = MockWebSocketClient::new().echo("ws://a.test/")
  let got = with_websocket(mock, "ws://a.test/", async fn(ws) raise WsError {
    ws.send_text("ping?")
    ignore(ws.next_event())
    ws.next_event()
  })
  assert_eq(got, Some(TextMessage("ping?")))
  assert_eq(mock.connections()[0].state(), Closed)
}

///|
test "backoff: exponential, capped, jittered" {
  let b = Backoff::new(initial_ms=100, max_ms=1000, factor=2.0, jitter=0.0)
  assert_eq([0, 1, 2, 3, 4, 5, 50].map(i => b.delay_ms(i, 0.5)), [
    100, 200, 400, 800, 1000, 1000, 1000,
  ])
  let j = Backoff::new(initial_ms=100, max_ms=10000, factor=2.0, jitter=0.5)
  // unit 0 => the full delay, unit near 1 => half of it
  assert_eq(j.delay_ms(2, 0.0), 400)
  assert_true(j.delay_ms(2, 0.999) >= 200 && j.delay_ms(2, 0.999) <= 201)
  let full = Backoff::new(initial_ms=100, max_ms=10000, jitter=1.0)
  assert_true(full.delay_ms(3, 0.999) <= 1)
  // out-of-range inputs are clamped
  let odd = Backoff::new(initial_ms=100, jitter=7.0)
  assert_true(odd.delay_ms(0, 0.5) >= 0)
  assert_eq(Backoff::new(initial_ms=100, jitter=-1.0).delay_ms(0, 0.9), 100)
}

///|
test "jitter rng is deterministic and in [0, 1)" {
  let a = JitterRng::new(42U)
  let b = JitterRng::new(42U)
  for _ in 0..<1000 {
    let x = a.next_unit()
    assert_eq(x, b.next_unit())
    assert_true(x >= 0.0 && x < 1.0)
  }
  assert_true(JitterRng::new(0U).next_unit() != JitterRng::new(1U).next_unit())
}

///|
test "retryable errors" {
  assert_true(is_retryable_ws_error(WsError::Network("x")))
  assert_true(is_retryable_ws_error(Timeout))
  assert_true(is_retryable_ws_error(HandshakeFailed(503, "")))
  assert_true(is_retryable_ws_error(HandshakeFailed(429, "")))
  assert_false(is_retryable_ws_error(HandshakeFailed(401, "")))
  assert_false(is_retryable_ws_error(HandshakeFailed(404, "")))
  assert_false(is_retryable_ws_error(Tls("x")))
  assert_false(is_retryable_ws_error(InvalidUrl))
  assert_false(is_retryable_ws_error(Cancelled))
}

///|
async test "reconnecting: backs off, reconnects after a drop, resets on success" {
  let attempts = Ref(0)
  let mock = MockWebSocketClient::new().route("ws://r.test/", _ => {
    attempts.val += 1
    // 1: refused; 2: refused; 3: opens then drops; 4: opens and closes cleanly
    if attempts.val <= 2 {
      raise WsError::Network("refused")
    }
    MockWsAccept::new(script=p => {
      if attempts.val == 3 {
        p.drop()
      } else {
        p.send_text("hello")
        p.close(1000, reason="bye")
      }
    })
  })
  let log = []
  let delays = []
  reconnecting(
    mock,
    "ws://r.test/",
    async fn(_, ev) raise WsError { log.push(ev) },
    backoff=Backoff::new(initial_ms=5, max_ms=40, jitter=0.0),
    reconnect_on_clean=false,
    on_retry=(n, d, _) => delays.push((n, d)),
  )
  assert_eq(attempts.val, 4)
  // two refusals (1, 2), then the drop after a successful open resets the counter (1)
  assert_eq(delays, [(1, 5), (2, 10), (1, 5)])
  assert_eq(log, [
    Open(""),
    Error(WsError::Network("connection reset by peer")),
    Closed(1006, "", false),
    Open(""),
    TextMessage("hello"),
    Closed(1000, "bye", true),
  ])
}

///|
async test "reconnecting: gives up after max_attempts and raises the last error" {
  let mock = MockWebSocketClient::new().route("ws://r.test/", _ => {
    raise WsError::Network("down")
  })
  let r = try {
    reconnecting(
      mock,
      "ws://r.test/",
      async fn(_, _) raise WsError { () },
      backoff=Backoff::new(initial_ms=1, max_ms=2, max_attempts=3),
    )
    None
  } catch {
    e => Some(e)
  }
  assert_eq(r, Some(WsError::Network("down")))
  assert_eq(mock.requests().length(), 4)
}

///|
async test "reconnecting: a non-retryable error stops at once" {
  let mock = MockWebSocketClient::new().reject(
    "ws://r.test/",
    401,
    message="no",
  )
  let r = try {
    reconnecting(
      mock,
      "ws://r.test/",
      async fn(_, _) raise WsError { () },
      backoff=Backoff::new(initial_ms=1),
    )
    None
  } catch {
    e => Some(e)
  }
  assert_eq(r, Some(HandshakeFailed(401, "no")))
  assert_eq(mock.requests().length(), 1)
}

///|
async test "reconnecting: cancel interrupts the backoff sleep and an open connection" {
  // cancel during a long backoff
  let mock = MockWebSocketClient::new().route("ws://r.test/", _ => {
    raise WsError::Network("down")
  })
  let tok = CancelToken::new()
  let t0 = @async.now()
  @async.with_task_group(group => {
    group.spawn_bg(no_wait=true, () => {
      @async.sleep(60)
      tok.cancel()
    })
    let r = try {
      reconnecting(
        mock,
        "ws://r.test/",
        async fn(_, _) raise WsError { () },
        options=WsOptions::new(cancel=tok),
        backoff=Backoff::new(initial_ms=60000, max_ms=60000, jitter=0.0),
      )
      None
    } catch {
      e => Some(e)
    }
    assert_eq(r, Some(WsError::Cancelled))
    group.return_immediately()
  })
  assert_true(@async.now() - t0 < 5000L)
  // cancel while a connection is open: it is aborted and the loop ends
  let mock2 = MockWebSocketClient::new().on("ws://c.test/")
  let tok2 = CancelToken::new()
  let events = []
  let r2 = try {
    reconnecting(
      mock2,
      "ws://c.test/",
      async fn(_, ev) raise WsError {
        events.push(ev)
        if ev is Open(_) {
          tok2.cancel()
        }
      },
      options=WsOptions::new(cancel=tok2),
      backoff=Backoff::new(initial_ms=1),
    )
    None
  } catch {
    e => Some(e)
  }
  assert_eq(r2, Some(WsError::Cancelled))
  assert_eq(events, [
    Open(""),
    Error(WsError::Cancelled),
    Closed(1006, "", false),
  ])
  assert_eq(mock2.connections()[0].state(), Closed)
}

///|
test "WsError and WsEvent print" {
  assert_eq(
    "\{HandshakeFailed(401, "Unauthorized")} \{WsError::Network("x")} \{WsError::Cancelled} \{Unsupported("ping")}",
    "HandshakeFailed(401, Unauthorized) Network(x) Cancelled Unsupported(ping)",
  )
}
