///|
async test "ws: handshake, headers, subprotocols" {
  guard ws_is_supported() else { return }
  @testkit.bounded("ws_handshake", 20000, () => {
    @testkit.scenario_ws_handshake(NativeWebSocketClient::new())
  })
  @testkit.assert_idle("ws: handshake, headers, subprotocols", () => live_websockets())
}

///|
async test "ws: text and binary echo, small and large" {
  guard ws_is_supported() else { return }
  @testkit.bounded("ws_echo", 20000, () => {
    @testkit.scenario_ws_echo(NativeWebSocketClient::new())
  })
  @testkit.assert_idle("ws: text and binary echo, small and large", () => live_websockets())
}

///|
async test "ws: fragmented incoming messages" {
  guard ws_is_supported() else { return }
  @testkit.bounded("ws_fragments", 20000, () => {
    @testkit.scenario_ws_fragments(NativeWebSocketClient::new())
  })
  @testkit.assert_idle("ws: fragmented incoming messages", () => live_websockets())
}

///|
async test "ws: ping and pong" {
  guard ws_is_supported() else { return }
  @testkit.bounded("ws_ping_pong", 20000, () => {
    @testkit.scenario_ws_ping_pong(
      NativeWebSocketClient::new(),
      client_ping=false,
    )
  })
  @testkit.assert_idle("ws: ping and pong", () => live_websockets())
}

///|
async test "ws: client close" {
  guard ws_is_supported() else { return }
  @testkit.bounded("ws_client_close", 20000, () => {
    @testkit.scenario_ws_client_close(NativeWebSocketClient::new())
  })
  @testkit.assert_idle("ws: client close", () => live_websockets())
}

///|
async test "ws: server close" {
  guard ws_is_supported() else { return }
  @testkit.bounded("ws_server_close", 20000, () => {
    @testkit.scenario_ws_server_close(NativeWebSocketClient::new())
  })
  @testkit.assert_idle("ws: server close", () => live_websockets())
}

///|
async test "ws: connect errors" {
  guard ws_is_supported() else { return }
  @testkit.bounded("ws_connect_errors", 20000, () => {
    @testkit.scenario_ws_connect_errors(
      NativeWebSocketClient::new(),
      timeout_precise=false,
    )
  })
  @testkit.assert_idle("ws: connect errors", () => live_websockets())
}

///|
async test "ws: wss rejects a self-signed certificate" {
  guard ws_is_supported() else { return }
  @testkit.bounded("wss_self_signed", 20000, () => {
    @testkit.scenario_wss_self_signed_rejected(NativeWebSocketClient::new())
  })
  @testkit.assert_idle("ws: wss rejects a self-signed certificate", () => live_websockets())
}

///|
async test "ws: cancel" {
  guard ws_is_supported() else { return }
  @testkit.bounded("ws_cancel", 20000, () => {
    @testkit.scenario_ws_cancel(NativeWebSocketClient::new())
  })
  @testkit.assert_idle("ws: cancel", () => live_websockets())
}

///|
async test "ws: abnormal ends" {
  guard ws_is_supported() else { return }
  @testkit.bounded("ws_abnormal", 20000, () => {
    @testkit.scenario_ws_abnormal(NativeWebSocketClient::new())
  })
  @testkit.assert_idle("ws: abnormal ends", () => live_websockets())
}

///|
async test "ws: heartbeat" {
  guard ws_is_supported() else { return }
  @testkit.bounded("ws_heartbeat", 20000, () => {
    @testkit.scenario_ws_heartbeat(
      NativeWebSocketClient::new(),
      detects_dead_peer=false,
      heartbeat_pongs=false,
    )
  })
  @testkit.assert_idle("ws: heartbeat", () => live_websockets())
}

///|
async test "ws: full duplex" {
  guard ws_is_supported() else { return }
  @testkit.bounded("ws_duplex", 20000, () => {
    @testkit.scenario_ws_duplex(NativeWebSocketClient::new())
  })
  @testkit.assert_idle("ws: full duplex", () => live_websockets())
}

///|
async test "ws: saturation without deadlock" {
  guard ws_is_supported() else { return }
  @testkit.bounded("ws_saturation", 20000, () => {
    @testkit.scenario_ws_saturation(NativeWebSocketClient::new())
  })
  @testkit.assert_idle("ws: saturation without deadlock", () => live_websockets())
}

///|
async test "ws: no leaks" {
  guard ws_is_supported() else { return }
  @testkit.bounded("ws_no_leaks", 20000, () => {
    @testkit.scenario_ws_no_leaks(NativeWebSocketClient::new(), () => {
      live_websockets()
    })
  })
}
