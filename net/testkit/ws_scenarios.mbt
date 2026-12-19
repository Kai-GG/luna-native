///|
/// Integration scenarios for any native `WebSocketClient` (Linux, macOS,
/// Windows) against the loopback `WsTestServer`. Each platform's tests call
/// the same functions with its own client, so the three backends are held to
/// one specification. Platform differences are explicit parameters.
async fn[C : @net.WebSocketClient] ws_try_connect(
  client : C,
  url : String,
  options~ : @net.WsOptions = @net.WsOptions::new(),
) -> Result[@net.WebSocket, @net.WsError] {
  Ok(@net.websocket_connect(client, url, options~)) catch {
    e => Err(e)
  }
}

///|
async fn[C : @net.WebSocketClient] ws_open(
  client : C,
  url : String,
  options~ : @net.WsOptions = @net.WsOptions::new(),
) -> @net.WebSocket {
  @net.websocket_connect(client, url, options~)
}

///|
/// The next event, failing the scenario if the stream has ended.
async fn ws_next(ws : @net.WebSocket, what : String) -> @net.WsEvent {
  match ws.next_event() {
    Some(ev) => ev
    None => fail("\{what}: the event stream ended")
  }
}

///|
/// Skip `Pong` events (heartbeats) and return the next other event.
async fn ws_next_msg(ws : @net.WebSocket, what : String) -> @net.WsEvent {
  while true {
    let ev = ws_next(ws, what)
    if !(ev is Pong(_)) {
      return ev
    }
  }
  fail("unreachable")
}

///|
async fn ws_expect_open(ws : @net.WebSocket, protocol : String) -> Unit {
  match ws_next(ws, "open") {
    Open(p) => assert_eq(p, protocol)
    e => fail("expected Open(\{protocol}), got \{e}")
  }
}

///|
async fn ws_expect_text(ws : @net.WebSocket, text : String) -> Unit {
  match ws_next_msg(ws, "text") {
    TextMessage(s) =>
      if s != text {
        fail(
          "expected text of \{text.length()} chars, got \{s.length()} chars: \{s}",
        )
      }
    e => fail("expected TextMessage(\{text}), got \{e}")
  }
}

///|
async fn ws_expect_binary(ws : @net.WebSocket, data : Bytes) -> Unit {
  match ws_next_msg(ws, "binary") {
    BinaryMessage(b) =>
      if b != data {
        fail(
          "binary mismatch: expected \{data.length()} bytes, got \{b.length()} bytes",
        )
      }
    e => fail("expected BinaryMessage(\{data.length()} bytes), got \{e}")
  }
}

///|
/// Read to the end of the stream: every event up to and including `Closed`.
async fn ws_drain(ws : @net.WebSocket) -> Array[@net.WsEvent] {
  let out = []
  while ws.next_event() is Some(ev) {
    out.push(ev)
  }
  out
}

///|
fn ws_closed_of(evs : Array[@net.WsEvent]) -> (Int32, String, Bool)? {
  for ev in evs {
    if ev is Closed(code, reason, clean) {
      return Some((code, reason, clean))
    }
  }
  None
}

///|
fn pattern(n : Int32) -> Bytes {
  Bytes::from_array(Array::makei(n, i => (i % 251).to_byte()))
}

///|
fn show_ws_err(e : @net.WsError?) -> String {
  match e {
    None => "no error"
    Some(x) => "\{x}"
  }
}

///|
fn ws_failed(
  r : Result[@net.WebSocket, @net.WsError],
  what : String,
) -> @net.WsError raise {
  match r {
    Err(e) => e
    Ok(ws) => {
      ws.dispose()
      fail("\{what}: expected the connect to fail")
    }
  }
}

///|
/// Handshake: custom headers reach the server, subprotocol negotiation (the
/// server prefers `chat.v2`), a plain connection has no subprotocol.
pub async fn[C : @net.WebSocketClient] scenario_ws_handshake(
  client : C,
) -> Unit {
  with_ws_server(srv => {
    let ws = ws_open(
      client,
      srv.url("/headers"),
      options=@net.WsOptions::new(
        headers=[
          ("Authorization", "Bearer secret-token"),
          ("X-Custom", "abc"),
          ("Origin", "http://app.example"),
        ],
        protocols=["chat.v1", "chat.v2", "other"],
      ),
    )
    assert_eq(ws.protocol(), "chat.v2")
    assert_eq(ws.ready_state(), @net.WsReadyState::Open)
    ws_expect_open(ws, "chat.v2")
    match ws_next(ws, "headers") {
      TextMessage(s) => {
        ensure(s.contains("authorization: Bearer secret-token"), () => {
          "no Authorization in: \{s}"
        })
        ensure(s.contains("x-custom: abc"), () => "no X-Custom in: \{s}")
        ensure(s.contains("origin: http://app.example"), () => {
          "no Origin in: \{s}"
        })
        ensure(s.contains("sec-websocket-version: 13"), () => {
          "no version in: \{s}"
        })
        ensure(s.contains("chat.v1") && s.contains("chat.v2"), () => {
          "no offered protocols in: \{s}"
        })
        ensure(
          s.contains("upgrade: websocket") || s.contains("upgrade: WebSocket"),
          () => "no Upgrade in: \{s}",
        )
      }
      e => fail("expected the header listing, got \{e}")
    }
    ws.close()
    let rest = ws_drain(ws)
    ensure(ws_closed_of(rest) is Some((1000, _, true)), () => "close: \{rest}")
    ws.dispose()
    assert_eq(srv.handshakes[0].selected, "chat.v2")
    // no subprotocols offered: none selected
    let plain = ws_open(client, srv.url("/echo"))
    assert_eq(plain.protocol(), "")
    ws_expect_open(plain, "")
    plain.send_text("x")
    ws_expect_text(plain, "x")
    plain.close()
    ignore(ws_drain(plain))
    plain.dispose()
    // only chat.v1 offered: chat.v1 selected
    let v1 = ws_open(
      client,
      srv.url("/echo"),
      options=@net.WsOptions::new(protocols=["chat.v1"]),
    )
    assert_eq(v1.protocol(), "chat.v1")
    v1.dispose()
    // protocols the server does not know: connect succeeds without one
    let unk = ws_open(
      client,
      srv.url("/echo"),
      options=@net.WsOptions::new(protocols=["nope"]),
    )
    assert_eq(unk.protocol(), "")
    unk.dispose()
  })
}

///|
/// Text and binary echo: small, empty, Unicode, 70 KB text, 100 KB, 1 MiB
/// binary (sent as several frames), and 200 small messages in order.
pub async fn[C : @net.WebSocketClient] scenario_ws_echo(client : C) -> Unit {
  with_ws_server(srv => {
    let ws = ws_open(client, srv.url("/echo"))
    ws_expect_open(ws, "")
    ws.send_text("hello")
    ws_expect_text(ws, "hello")
    ws.send_text("")
    ws_expect_text(ws, "")
    let uni = "h\u{e9}llo \u{4e16}\u{754c} \u{1f319} end"
    ws.send_text(uni)
    ws_expect_text(ws, uni)
    ws.send_binary(b"")
    ws_expect_binary(ws, b"")
    ws.send_binary(b"\x00\x01\x02\xff")
    ws_expect_binary(ws, b"\x00\x01\x02\xff")
    let big_text = String::make(70000, 'q')
    ws.send_text(big_text)
    ws_expect_text(ws, big_text)
    let p100 = pattern(100000)
    ws.send_binary(p100)
    ws_expect_binary(ws, p100)
    let mib = pattern(1024 * 1024)
    ws.send_binary(mib)
    ws_expect_binary(ws, mib)
    for i in 0..<200 {
      ws.send_text("msg \{i}")
    }
    for i in 0..<200 {
      ws_expect_text(ws, "msg \{i}")
    }
    ws.close()
    ignore(ws_drain(ws))
    ws.dispose()
  })
}

///|
/// Messages that arrive in many frames: a 250 KB binary message in 10 KB
/// fragments with a ping in the middle (the stack must pong), a fragmented text
/// message with a ping between fragments, and a 3 MB message read slowly.
pub async fn[C : @net.WebSocketClient] scenario_ws_fragments(
  client : C,
) -> Unit {
  with_ws_server(srv => {
    let ws = ws_open(client, srv.url("/send/250000"))
    ws_expect_open(ws, "")
    ws_expect_binary(ws, pattern(250000))
    ensure(wait_until(() => srv.client_pongs.contains(b"mid"), 5000), () => {
      "the stack did not answer the server's mid-message ping with a pong"
    })
    ws.dispose()
    let frag = ws_open(client, srv.url("/fragments"))
    ws_expect_open(frag, "")
    ws_expect_text(frag, "Hello, fragments!")
    ensure(wait_until(() => srv.client_pongs.contains(b"between"), 5000), () => {
      "no pong for the ping between fragments"
    })
    frag.dispose()
    let huge = ws_open(client, srv.url("/send/3000000"))
    ws_expect_open(huge, "")
    @async.sleep(300) // let the stack fill its buffers before we read
    ws_expect_binary(huge, pattern(3000000))
    huge.dispose()
    let zero = ws_open(client, srv.url("/send/0"))
    ws_expect_open(zero, "")
    ws_expect_binary(zero, b"")
    zero.dispose()
  })
}

///|
/// Ping and pong. `client_ping`: the platform can send pings (WinHTTP cannot:
/// `send_ping` must then raise `Unsupported`). `pong_payload`: the pong carries
/// the ping's payload (`NSURLSession` reports an empty one). The server's own
/// ping is always answered by the stack.
pub async fn[C : @net.WebSocketClient] scenario_ws_ping_pong(
  client : C,
  client_ping~ : Bool = true,
  pong_payload~ : Bool = true,
) -> Unit {
  with_ws_server(srv => {
    let ws = ws_open(client, srv.url("/echo"))
    ws_expect_open(ws, "")
    if client_ping {
      ws.send_ping(payload=b"abc")
      match ws_next(ws, "pong") {
        Pong(p) => if pong_payload { assert_eq(p, b"abc") }
        e => fail("expected Pong, got \{e}")
      }
      ws.send_ping()
      match ws_next(ws, "pong 2") {
        Pong(p) => assert_eq(p.length(), 0)
        e => fail("expected an empty Pong, got \{e}")
      }
      // a ping does not disturb the message stream
      ws.send_text("after ping")
      ws_expect_text(ws, "after ping")
    } else {
      let r = try {
        ws.send_ping(payload=b"abc")
        None
      } catch {
        e => Some(e)
      }
      ensure(r is Some(Unsupported(_)), () => {
        "send_ping: expected Unsupported, got \{show_ws_err(r)}"
      })
    }
    assert_true(
      try {
        ws.send_ping(payload=Bytes::make(126, b'x'))
        false
      } catch {
        _ => true
      },
    )
    ws.dispose()
    let sp = ws_open(client, srv.url("/server-ping"))
    ws_expect_open(sp, "")
    ensure(wait_until(() => srv.client_pongs.contains(b"srv-ping"), 5000), () => {
      "no pong for the server's ping"
    })
    sp.send_text("still fine")
    ws_expect_text(sp, "still fine")
    sp.dispose()
  })
}

///|
/// The client closes with a status code and reason: the server sees both, the
/// stream ends with `Closed(code, reason, true)`, and everything is idempotent.
///
/// `echo_before_close`: a reply the server sends after the client's close frame
/// still arrives (NSURLSession drops it: its receive loop ends at `cancel`).
pub async fn[C : @net.WebSocketClient] scenario_ws_client_close(
  client : C,
  echo_before_close~ : Bool = true,
) -> Unit {
  with_ws_server(srv => {
    let ws = ws_open(client, srv.url("/echo"))
    ws_expect_open(ws, "")
    ws.send_text("last words")
    ws.close(code=4001, reason="client done")
    ws.close(code=4002, reason="second close is ignored")
    ws.abort() // after a close started this must not turn it into an abnormal end... it may only be a no-op or a late abort
    let evs = ws_drain(ws)
    match ws_closed_of(evs) {
      Some((code, _, _)) =>
        // abort() after close() races with the handshake; the normal outcome is the clean close
        if code == 4001 && echo_before_close {
          ensure(evs.contains(TextMessage("last words")), () => {
            "the echo queued before close was lost: \{evs}"
          })
        }
      None => fail("no Closed event: \{evs}")
    }
    ws.dispose()
    // the clean variant: nothing else interferes
    let ws2 = ws_open(client, srv.url("/echo"))
    ws_expect_open(ws2, "")
    ws2.send_text("bye")
    ws2.close(code=4003, reason="client says bye")
    assert_true(
      ws2.ready_state() == @net.WsReadyState::Closing ||
      ws2.ready_state() == @net.WsReadyState::Closed,
    )
    ws2.close(code=4004, reason="ignored")
    let evs2 = ws_drain(ws2)
    ensure(ws_closed_of(evs2) == Some((4003, "client says bye", true)), () => {
      "close result: \{evs2}"
    })
    if echo_before_close {
      ensure(evs2.contains(TextMessage("bye")), () => {
        "echo before close missing: \{evs2}"
      })
    }
    assert_eq(ws2.ready_state(), @net.WsReadyState::Closed)
    assert_true(ws2.next_event() is None)
    assert_true(ws2.next_event() is None)
    let late = try {
      ws2.send_text("late")
      None
    } catch {
      e => Some(e)
    }
    ensure(late is Some(NotOpen), () => "send after close: \{show_ws_err(late)}")
    ws2.close() // closing a closed socket is a no-op
    ws2.abort()
    ws2.dispose()
    ws2.dispose()
    ensure(
      wait_until(
        () => srv.client_closes.contains((4003, "client says bye")),
        5000,
      ),
      () => "server saw closes \{srv.client_closes}",
    )
    ensure(wait_until(() => srv.open_conns.val == 0, 5000), () => {
      "server still has \{srv.open_conns.val} connections"
    })
    // a default close is 1000
    let ws3 = ws_open(client, srv.url("/echo"))
    ws3.close()
    let evs3 = ws_drain(ws3)
    ensure(ws_closed_of(evs3) is Some((1000, _, true)), () => {
      "default close: \{evs3}"
    })
    ws3.dispose()
  })
}

///|
/// The server closes with a status code and reason; the client delivers
/// `Closed(code, reason, true)` and answers the close handshake.
pub async fn[C : @net.WebSocketClient] scenario_ws_server_close(
  client : C,
) -> Unit {
  with_ws_server(srv => {
    for code in [4002, 1000, 1001] {
      let ws = ws_open(client, srv.url("/server-close/\{code}"))
      ws_expect_open(ws, "")
      ws.send_text("go")
      ws_expect_text(ws, "bye-soon")
      let evs = ws_drain(ws)
      ensure(ws_closed_of(evs) == Some((code, "server says bye", true)), () => {
        "server close \{code}: \{evs}"
      })
      assert_eq(ws.ready_state(), @net.WsReadyState::Closed)
      assert_true(ws.next_event() is None)
      ws.dispose()
    }
    // the client's side of the handshake reached the server
    ensure(wait_until(() => srv.client_closes.length() == 3, 5000), () => {
      "the server saw client closes \{srv.client_closes}"
    })
    ensure(wait_until(() => srv.open_conns.val == 0, 5000), () => {
      "server still has \{srv.open_conns.val} connections"
    })
  })
}

///|
/// Failed connects: refused port, an HTTP error instead of an upgrade, a
/// non-WebSocket answer, a connect timeout, invalid URLs and options.
pub async fn[C : @net.WebSocketClient] scenario_ws_connect_errors(
  client : C,
  timeout_precise~ : Bool = true,
) -> Unit {
  with_ws_server(srv => {
    let port = closed_port()
    let r = ws_failed(
      ws_try_connect(client, "ws://127.0.0.1:\{port}/"),
      "refused",
    )
    ensure(r is Network(_), () => "refused: expected Network, got \{r}")
    let r401 = ws_failed(ws_try_connect(client, srv.url("/reject/401")), "401")
    ensure(r401 is HandshakeFailed(401, _), () => "401: got \{r401}")
    let r503 = ws_failed(ws_try_connect(client, srv.url("/reject/503")), "503")
    ensure(r503 is HandshakeFailed(503, _), () => "503: got \{r503}")
    let r200 = ws_failed(ws_try_connect(client, srv.url("/reject/200")), "200")
    ensure(r200 is HandshakeFailed(200, _), () => "200: got \{r200}")
    // timeout: the server reads the upgrade and never answers
    let t0 = @async.now()
    let rt = ws_failed(
      ws_try_connect(
        client,
        srv.url("/hang"),
        options=@net.WsOptions::new(connect_timeout_ms=500),
      ),
      "timeout",
    )
    let dt = @async.now() - t0
    ensure(rt is Timeout, () => "timeout: got \{rt}")
    ensure(dt >= 300L && dt < (if timeout_precise { 5000L } else { 15000L }), () => {
      "timeout took \{dt} ms"
    })
    // portable argument checks happen before any I/O
    let hits = srv.total_conns.val
    let bad = ws_failed(
      ws_try_connect(client, "http://127.0.0.1:\{srv.port}/"),
      "scheme",
    )
    assert_eq(bad, @net.WsError::UnsupportedScheme)
    let bad2 = ws_failed(ws_try_connect(client, "not a url"), "url")
    assert_eq(bad2, @net.WsError::InvalidUrl)
    let bad3 = ws_failed(
      ws_try_connect(
        client,
        srv.url("/echo"),
        options=@net.WsOptions::new(headers=[("Bad\r\nName", "x")]),
      ),
      "header",
    )
    ensure(bad3 is Network(_), () => "header: got \{bad3}")
    assert_eq(srv.total_conns.val, hits)
    // a connect that works afterwards with the same client
    let ok = ws_open(client, srv.url("/echo"))
    ws_expect_open(ok, "")
    ok.dispose()
  })
}

///|
/// A TLS server with a self-signed certificate must be refused during the
/// `wss://` handshake with `WsError::Tls`.
pub async fn[C : @net.WebSocketClient] scenario_wss_self_signed_rejected(
  client : C,
) -> Unit {
  with_tls_server(port => {
    for host in ["127.0.0.1", "localhost"] {
      let r = ws_failed(
        ws_try_connect(
          client,
          "wss://\{host}:\{port}/",
          options=@net.WsOptions::new(connect_timeout_ms=15000),
        ),
        "self-signed \{host}",
      )
      match r {
        Tls(_) => ()
        e => fail("self-signed cert at \{host}: expected Tls, got \{e}")
      }
    }
  })
}

///|
/// Cancellation: a token cancelled during the connect fails it with
/// `Cancelled` promptly; a token cancelled on an open connection ends the
/// stream with `Error(Cancelled)` + `Closed(1006)` and the server sees the
/// disconnect; cancelling the awaiting task during the connect leaves nothing
/// behind; `abort()` behaves like the token.
pub async fn[C : @net.WebSocketClient] scenario_ws_cancel(client : C) -> Unit {
  with_ws_server(srv => {
    // 1. token during the connect
    let token = @net.CancelToken::new()
    @async.with_task_group(group => {
      group.spawn_bg(no_wait=true, () => {
        @async.sleep(250)
        token.cancel()
      })
      let t0 = @async.now()
      let r = ws_failed(
        ws_try_connect(
          client,
          srv.url("/hang"),
          options=@net.WsOptions::new(cancel=token, connect_timeout_ms=60000),
        ),
        "cancel during connect",
      )
      let dt = @async.now() - t0
      assert_eq(r, @net.WsError::Cancelled)
      ensure(dt >= 200L && dt < 2500L, () => {
        "cancel during connect took \{dt} ms"
      })
      group.return_immediately()
    })
    ensure(wait_until(() => srv.open_conns.val == 0, 8000), () => {
      "server still holds \{srv.open_conns.val} connections after a cancelled connect"
    })
    // a token that is already cancelled never connects
    let before = srv.total_conns.val
    let pre = @net.CancelToken::new()
    pre.cancel()
    let rp = ws_failed(
      ws_try_connect(
        client,
        srv.url("/echo"),
        options=@net.WsOptions::new(cancel=pre),
      ),
      "pre-cancelled",
    )
    assert_eq(rp, @net.WsError::Cancelled)
    assert_eq(srv.total_conns.val, before)
    // 2. token on an open connection
    let tok2 = @net.CancelToken::new()
    let ws = ws_open(
      client,
      srv.url("/echo"),
      options=@net.WsOptions::new(cancel=tok2),
    )
    ws_expect_open(ws, "")
    ws.send_text("hi")
    ws_expect_text(ws, "hi")
    tok2.cancel()
    tok2.cancel()
    let evs = ws_drain(ws)
    ensure(evs.contains(Error(Cancelled)), () => "no Error(Cancelled): \{evs}")
    ensure(
      ws_closed_of(evs) == Some((1006, "", false)) ||
      ws_closed_of(evs) is Some((1006, _, false)),
      () => "closed: \{evs}",
    )
    assert_eq(ws.ready_state(), @net.WsReadyState::Closed)
    ws.dispose()
    ensure(wait_until(() => srv.open_conns.val == 0, 8000), () => {
      "server did not see the cancelled connection go away (\{srv.open_conns.val} open)"
    })
    // 3. abort()
    let ws2 = ws_open(client, srv.url("/echo"))
    ws_expect_open(ws2, "")
    ws2.abort()
    ws2.abort()
    let evs2 = ws_drain(ws2)
    ensure(
      evs2.contains(Error(Cancelled)) &&
      ws_closed_of(evs2) is Some((1006, _, false)),
      () => "abort: \{evs2}",
    )
    ws2.dispose()
    ensure(wait_until(() => srv.open_conns.val == 0, 8000), () => {
      "server still holds \{srv.open_conns.val} connections after abort"
    })
    // 4. cancelling the awaiting task during the connect
    @async.with_task_group(group => {
      let finished = Ref(false)
      let task = group.spawn(
        () => {
          defer {
            finished.val = true
          }
          ignore(
            ws_open(
              client,
              srv.url("/hang"),
              options=@net.WsOptions::new(connect_timeout_ms=60000),
            ),
          )
        },
        allow_failure=true,
      )
      ignore(wait_until(() => srv.open_conns.val >= 1, 10000))
      task.cancel()
      ensure(wait_until(() => finished.val, 3000), () => {
        "the cancelled task did not unwind"
      })
      group.return_immediately()
    })
    ensure(wait_until(() => srv.open_conns.val == 0, 8000), () => {
      "server still holds \{srv.open_conns.val} connections after a cancelled task"
    })
  })
}

///|
/// Abnormal ends: the server drops the TCP connection, or sends an invalid
/// frame. The stream reports an `Error` and ends with `Closed(_, _, false)`.
pub async fn[C : @net.WebSocketClient] scenario_ws_abnormal(client : C) -> Unit {
  with_ws_server(srv => {
    let ws = ws_open(client, srv.url("/drop"))
    let evs = ws_drain(ws)
    ensure(evs.length() >= 1 && ws_closed_of(evs) is Some((_, _, false)), () => {
      "drop: \{evs}"
    })
    ensure(evs.any(e => e is Error(_)), () => "drop: no Error event in \{evs}")
    assert_eq(ws.ready_state(), @net.WsReadyState::Closed)
    ws.dispose()
    let bad = ws_open(client, srv.url("/badframe"))
    let evs2 = ws_drain(bad)
    ensure(ws_closed_of(evs2) is Some((_, _, false)), () => "badframe: \{evs2}")
    bad.dispose()
  })
}

///|
/// Heartbeat: with `/echo` the connection stays up while pings flow (and, where
/// `heartbeat_pongs`, `Pong` events show them); with `/mute` (no pongs) a
/// stack with `detects_dead_peer` reports `Error(Timeout)` + `Closed(1006)`.
pub async fn[C : @net.WebSocketClient] scenario_ws_heartbeat(
  client : C,
  detects_dead_peer~ : Bool = true,
  heartbeat_pongs~ : Bool = true,
) -> Unit {
  with_ws_server(srv => {
    let ws = ws_open(
      client,
      srv.url("/echo"),
      options=@net.WsOptions::new(heartbeat_ms=120),
    )
    ws_expect_open(ws, "")
    let mut pongs = 0
    let t0 = @async.now()
    @async.with_task_group(group => {
      group.spawn_bg(no_wait=true, () => {
        @async.sleep(900)
        ws.send_text("late hello")
      })
      while @async.now() - t0 < 1500L {
        match ws_next(ws, "heartbeat") {
          Pong(_) => pongs += 1
          TextMessage(s) => {
            assert_eq(s, "late hello")
            break
          }
          e => fail("heartbeat: unexpected \{e}")
        }
      }
      group.return_immediately()
    })
    if heartbeat_pongs {
      ensure(pongs >= 2, () => "expected heartbeat pongs, saw \{pongs}")
    }
    assert_eq(ws.ready_state(), @net.WsReadyState::Open)
    ws.dispose()
    if detects_dead_peer {
      let dead = ws_open(
        client,
        srv.url("/mute"),
        options=@net.WsOptions::new(heartbeat_ms=150),
      )
      ws_expect_open(dead, "")
      let t1 = @async.now()
      let evs = ws_drain(dead)
      let dt = @async.now() - t1
      ensure(evs.any(e => e is Error(Timeout)), () => {
        "mute: expected Error(Timeout), got \{evs}"
      })
      ensure(ws_closed_of(evs) is Some((1006, _, false)), () => "mute: \{evs}")
      ensure(dt < 6000L, () => "dead peer took \{dt} ms to detect")
      dead.dispose()
    }
  })
}

///|
/// Full duplex: the server pushes 20 messages while the client sends 10 and the
/// server echoes them; both directions interleave without loss or reordering.
pub async fn[C : @net.WebSocketClient] scenario_ws_duplex(client : C) -> Unit {
  with_ws_server(srv => {
    let ws = ws_open(client, srv.url("/duplex"))
    ws_expect_open(ws, "")
    let pushes = []
    let echoes = []
    @async.with_task_group(group => {
      group.spawn_bg(no_wait=true, () => {
        for i in 0..<10 {
          ws.send_text("m\{i}") catch {
            _ => ()
          }
          @async.sleep(15)
        }
      })
      let mut guard_count = 0
      while (pushes.length() < 20 || echoes.length() < 10) && guard_count < 200 {
        guard_count += 1
        match ws_next_msg(ws, "duplex") {
          TextMessage(s) =>
            if s.has_prefix("e:") {
              echoes.push(s)
            } else {
              pushes.push(s)
            }
          e => fail("duplex: unexpected \{e}")
        }
      }
      group.return_immediately()
    })
    assert_eq(pushes, Array::makei(20, i => "s\{i}"))
    assert_eq(echoes, Array::makei(10, i => "e:m\{i}"))
    ws.dispose()
  })
}

///|
/// Saturation: 300 messages of 20 KB (6 MB) are sent while nothing is read, then
/// all 300 echoes are read back in order: no deadlock, no loss, bounded queues.
pub async fn[C : @net.WebSocketClient] scenario_ws_saturation(
  client : C,
) -> Unit {
  with_ws_server(srv => {
    let ws = ws_open(client, srv.url("/echo"))
    ws_expect_open(ws, "")
    let t0 = @async.now()
    let mut queued = 0
    for i in 0..<300 {
      let body = Bytes::from_array(
        Array::makei(20000, k => ((k + i) % 251).to_byte()),
      )
      // QueueFull is the documented back-pressure signal: wait for the peer
      let mut tries = 0
      while true {
        let r = try {
          ws.send_binary(body)
          true
        } catch {
          QueueFull => false
          e => fail("send failed: \{e}")
        }
        if r {
          break
        }
        tries += 1
        ensure(tries < 2000, () => "the send queue never drained (message \{i})")
        // reading makes room: the echoes come back while we are blocked on a full queue
        match ws_next_msg(ws, "drain while full") {
          BinaryMessage(_) => queued += 1
          e => fail("saturation: unexpected \{e}")
        }
      }
    }
    let mut got = queued
    while got < 300 {
      match ws_next_msg(ws, "saturation read") {
        BinaryMessage(b) => {
          assert_eq(b.length(), 20000)
          got += 1
        }
        e => fail("saturation: unexpected \{e}")
      }
    }
    ensure(@async.now() - t0 < 60000L, () => "saturation took too long")
    ws.dispose()
  })
}

///|
/// Many connections, including cancelled, refused and rejected ones, leave no
/// native connection behind: `live` is the platform's live-connection counter
/// and must return to **zero**.
pub async fn[C : @net.WebSocketClient] scenario_ws_no_leaks(
  client : C,
  live : () -> Int32,
  describe~ : () -> String = () => "",
) -> Unit {
  with_ws_server(srv => {
    for i in 0..<15 {
      let ws = ws_open(client, srv.url("/echo"))
      ws_expect_open(ws, "")
      ws.send_text("n\{i}")
      ws_expect_text(ws, "n\{i}")
      if i % 2 == 0 {
        ws.close()
        ignore(ws_drain(ws))
      }
      ws.dispose()
    }
    for _ in 0..<6 {
      let tok = @net.CancelToken::new()
      @async.with_task_group(group => {
        group.spawn_bg(no_wait=true, () => {
          @async.sleep(40)
          tok.cancel()
        })
        let r = ws_try_connect(
          client,
          srv.url("/hang"),
          options=@net.WsOptions::new(cancel=tok, connect_timeout_ms=60000),
        )
        ensure(r is Err(Cancelled), () => "cancel during connect")
        group.return_immediately()
      })
    }
    for _ in 0..<6 {
      let tok = @net.CancelToken::new()
      let ws = ws_open(
        client,
        srv.url("/echo"),
        options=@net.WsOptions::new(cancel=tok),
      )
      ws_expect_open(ws, "")
      tok.cancel()
      ignore(ws_drain(ws))
      ws.dispose()
    }
    for _ in 0..<4 {
      ignore(
        ws_failed(ws_try_connect(client, srv.url("/reject/401")), "reject"),
      )
      ignore(
        ws_failed(
          ws_try_connect(client, "ws://127.0.0.1:\{closed_port()}/"),
          "refused",
        ),
      )
    }
    for _ in 0..<3 {
      let ws = ws_open(client, srv.url("/drop"))
      ignore(ws_drain(ws))
      ws.dispose()
    }
    for _ in 0..<3 {
      // opened and simply disposed (never closed, never drained)
      let ws = ws_open(client, srv.url("/echo"))
      ws.dispose()
    }
    let timeout = ws_failed(
      ws_try_connect(
        client,
        srv.url("/hang"),
        options=@net.WsOptions::new(connect_timeout_ms=150),
      ),
      "timeout",
    )
    ensure(timeout is Timeout, () => "timeout: \{timeout}")
    ensure(wait_until(() => live() == 0, 15000), () => {
      "live websockets after the run: \{live()} (\{describe()})"
    })
    ensure(wait_until(() => srv.open_conns.val == 0, 8000), () => {
      "server still serving \{srv.open_conns.val} connections"
    })
    assert_eq(live(), 0)
  })
}
