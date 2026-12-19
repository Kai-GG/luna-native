///|
async test "ws: handshake, headers, subprotocols" {
  guard ws_is_supported() else { return }
  @testkit.shared(async fn() {
    @testkit.bounded("ws_handshake", 60000, () => {
      @testkit.scenario_ws_handshake(NativeWebSocketClient::new())
    })
  })
}

///|
async test "ws: text and binary echo, small and large" {
  guard ws_is_supported() else { return }
  @testkit.shared(async fn() {
    @testkit.bounded("ws_echo", 60000, () => {
      @testkit.scenario_ws_echo(NativeWebSocketClient::new())
    })
  })
}

///|
async test "ws: fragmented incoming messages" {
  guard ws_is_supported() else { return }
  @testkit.shared(async fn() {
    @testkit.bounded("ws_fragments", 60000, () => {
      @testkit.scenario_ws_fragments(NativeWebSocketClient::new())
    })
  })
}

///|
async test "ws: ping and pong" {
  guard ws_is_supported() else { return }
  @testkit.shared(async fn() {
    @testkit.bounded("ws_ping_pong", 60000, () => {
      @testkit.scenario_ws_ping_pong(NativeWebSocketClient::new(), client_ping=false)
    })
  })
}

///|
async test "ws: client close" {
  guard ws_is_supported() else { return }
  @testkit.shared(async fn() {
    @testkit.bounded("ws_client_close", 60000, () => {
      @testkit.scenario_ws_client_close(NativeWebSocketClient::new())
    })
  })
}

///|
async test "ws: server close" {
  guard ws_is_supported() else { return }
  @testkit.shared(async fn() {
    @testkit.bounded("ws_server_close", 60000, () => {
      @testkit.scenario_ws_server_close(NativeWebSocketClient::new())
    })
  })
}

///|
async test "ws: connect errors" {
  guard ws_is_supported() else { return }
  @testkit.shared(async fn() {
    @testkit.bounded("ws_connect_errors", 60000, () => {
      @testkit.scenario_ws_connect_errors(NativeWebSocketClient::new(), timeout_precise=false)
    })
  })
}

///|
async test "ws: wss rejects a self-signed certificate" {
  guard ws_is_supported() else { return }
  @testkit.shared(async fn() {
    @testkit.bounded("wss_self_signed", 60000, () => {
      @testkit.scenario_wss_self_signed_rejected(NativeWebSocketClient::new())
    })
  })
}

///|
async test "ws: cancel" {
  guard ws_is_supported() else { return }
  @testkit.shared(async fn() {
    @testkit.bounded("ws_cancel", 60000, () => {
      @testkit.scenario_ws_cancel(NativeWebSocketClient::new())
    })
  })
}

///|
async test "ws: abnormal ends" {
  guard ws_is_supported() else { return }
  @testkit.shared(async fn() {
    @testkit.bounded("ws_abnormal", 60000, () => {
      @testkit.scenario_ws_abnormal(NativeWebSocketClient::new())
    })
  })
}

///|
async test "ws: heartbeat" {
  guard ws_is_supported() else { return }
  @testkit.shared(async fn() {
    @testkit.bounded("ws_heartbeat", 60000, () => {
      @testkit.scenario_ws_heartbeat(NativeWebSocketClient::new(), detects_dead_peer=false, heartbeat_pongs=false)
    })
  })
}

///|
async test "ws: full duplex" {
  guard ws_is_supported() else { return }
  @testkit.shared(async fn() {
    @testkit.bounded("ws_duplex", 60000, () => {
      @testkit.scenario_ws_duplex(NativeWebSocketClient::new())
    })
  })
}

///|
async test "ws: saturation without deadlock" {
  guard ws_is_supported() else { return }
  @testkit.shared(async fn() {
    @testkit.bounded("ws_saturation", 90000, () => {
      @testkit.scenario_ws_saturation(NativeWebSocketClient::new())
    })
  })
}

///|
async test "ws: no leaks" {
  guard ws_is_supported() else { return }
  @testkit.exclusive(async fn() {
    @testkit.bounded("ws_no_leaks", 90000, () => {
      @testkit.scenario_ws_no_leaks(NativeWebSocketClient::new(), () => {
        live_websockets()
      })
    })
  })
}
