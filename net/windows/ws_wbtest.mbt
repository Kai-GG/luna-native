///|
async test "ws: handshake, headers, subprotocols" {
  guard ws_is_supported() else { return }
  @testkit.shared(async fn() {
    @testkit.trace_hook.val = trace
    trace("begin ws: handshake, headers, subprotocols")
    try {
      @testkit.bounded("ws_handshake", 20000, () => {
      @testkit.scenario_ws_handshake(NativeWebSocketClient::new())
    })
    } catch {
      e => {
        trace("FAIL ws: handshake, headers, subprotocols: \{e}")
        raise e
      }
    }
    trace("end ws: handshake, headers, subprotocols live=\{live_websockets()}")
  })
}

///|
async test "ws: text and binary echo, small and large" {
  guard ws_is_supported() else { return }
  @testkit.shared(async fn() {
    @testkit.trace_hook.val = trace
    trace("begin ws: text and binary echo, small and large")
    try {
      @testkit.bounded("ws_echo", 20000, () => {
      @testkit.scenario_ws_echo(NativeWebSocketClient::new())
    })
    } catch {
      e => {
        trace("FAIL ws: text and binary echo, small and large: \{e}")
        raise e
      }
    }
    trace("end ws: text and binary echo, small and large live=\{live_websockets()}")
  })
}

///|
async test "ws: fragmented incoming messages" {
  guard ws_is_supported() else { return }
  @testkit.shared(async fn() {
    @testkit.trace_hook.val = trace
    trace("begin ws: fragmented incoming messages")
    try {
      @testkit.bounded("ws_fragments", 20000, () => {
      @testkit.scenario_ws_fragments(NativeWebSocketClient::new())
    })
    } catch {
      e => {
        trace("FAIL ws: fragmented incoming messages: \{e}")
        raise e
      }
    }
    trace("end ws: fragmented incoming messages live=\{live_websockets()}")
  })
}

///|
async test "ws: ping and pong" {
  guard ws_is_supported() else { return }
  @testkit.shared(async fn() {
    @testkit.trace_hook.val = trace
    trace("begin ws: ping and pong")
    try {
      @testkit.bounded("ws_ping_pong", 20000, () => {
      @testkit.scenario_ws_ping_pong(
        NativeWebSocketClient::new(),
        client_ping=false,
      )
    })
    } catch {
      e => {
        trace("FAIL ws: ping and pong: \{e}")
        raise e
      }
    }
    trace("end ws: ping and pong live=\{live_websockets()}")
  })
}

///|
async test "ws: client close" {
  guard ws_is_supported() else { return }
  @testkit.shared(async fn() {
    @testkit.trace_hook.val = trace
    trace("begin ws: client close")
    try {
      @testkit.bounded("ws_client_close", 20000, () => {
      @testkit.scenario_ws_client_close(NativeWebSocketClient::new())
    })
    } catch {
      e => {
        trace("FAIL ws: client close: \{e}")
        raise e
      }
    }
    trace("end ws: client close live=\{live_websockets()}")
  })
}

///|
async test "ws: server close" {
  guard ws_is_supported() else { return }
  @testkit.shared(async fn() {
    @testkit.trace_hook.val = trace
    trace("begin ws: server close")
    try {
      @testkit.bounded("ws_server_close", 20000, () => {
      @testkit.scenario_ws_server_close(NativeWebSocketClient::new())
    })
    } catch {
      e => {
        trace("FAIL ws: server close: \{e}")
        raise e
      }
    }
    trace("end ws: server close live=\{live_websockets()}")
  })
}

///|
async test "ws: connect errors" {
  guard ws_is_supported() else { return }
  @testkit.shared(async fn() {
    @testkit.trace_hook.val = trace
    trace("begin ws: connect errors")
    try {
      @testkit.bounded("ws_connect_errors", 20000, () => {
      @testkit.scenario_ws_connect_errors(
        NativeWebSocketClient::new(),
        timeout_precise=false,
      )
    })
    } catch {
      e => {
        trace("FAIL ws: connect errors: \{e}")
        raise e
      }
    }
    trace("end ws: connect errors live=\{live_websockets()}")
  })
}

///|
async test "ws: wss rejects a self-signed certificate" {
  guard ws_is_supported() else { return }
  @testkit.shared(async fn() {
    @testkit.trace_hook.val = trace
    trace("begin ws: wss rejects a self-signed certificate")
    try {
      @testkit.bounded("wss_self_signed", 20000, () => {
      @testkit.scenario_wss_self_signed_rejected(NativeWebSocketClient::new())
    })
    } catch {
      e => {
        trace("FAIL ws: wss rejects a self-signed certificate: \{e}")
        raise e
      }
    }
    trace("end ws: wss rejects a self-signed certificate live=\{live_websockets()}")
  })
}

///|
async test "ws: cancel" {
  guard ws_is_supported() else { return }
  @testkit.shared(async fn() {
    @testkit.trace_hook.val = trace
    trace("begin ws: cancel")
    try {
      @testkit.bounded("ws_cancel", 20000, () => {
      @testkit.scenario_ws_cancel(NativeWebSocketClient::new())
    })
    } catch {
      e => {
        trace("FAIL ws: cancel: \{e}")
        raise e
      }
    }
    trace("end ws: cancel live=\{live_websockets()}")
  })
}

///|
async test "ws: abnormal ends" {
  guard ws_is_supported() else { return }
  @testkit.shared(async fn() {
    @testkit.trace_hook.val = trace
    trace("begin ws: abnormal ends")
    try {
      @testkit.bounded("ws_abnormal", 20000, () => {
      @testkit.scenario_ws_abnormal(NativeWebSocketClient::new())
    })
    } catch {
      e => {
        trace("FAIL ws: abnormal ends: \{e}")
        raise e
      }
    }
    trace("end ws: abnormal ends live=\{live_websockets()}")
  })
}

///|
async test "ws: heartbeat" {
  guard ws_is_supported() else { return }
  @testkit.shared(async fn() {
    @testkit.trace_hook.val = trace
    trace("begin ws: heartbeat")
    try {
      @testkit.bounded("ws_heartbeat", 20000, () => {
      @testkit.scenario_ws_heartbeat(
        NativeWebSocketClient::new(),
        detects_dead_peer=false,
        heartbeat_pongs=false,
      )
    })
    } catch {
      e => {
        trace("FAIL ws: heartbeat: \{e}")
        raise e
      }
    }
    trace("end ws: heartbeat live=\{live_websockets()}")
  })
}

///|
async test "ws: full duplex" {
  guard ws_is_supported() else { return }
  @testkit.shared(async fn() {
    @testkit.trace_hook.val = trace
    trace("begin ws: full duplex")
    try {
      @testkit.bounded("ws_duplex", 20000, () => {
      @testkit.scenario_ws_duplex(NativeWebSocketClient::new())
    })
    } catch {
      e => {
        trace("FAIL ws: full duplex: \{e}")
        raise e
      }
    }
    trace("end ws: full duplex live=\{live_websockets()}")
  })
}

///|
async test "ws: saturation without deadlock" {
  guard ws_is_supported() else { return }
  @testkit.shared(async fn() {
    @testkit.trace_hook.val = trace
    trace("begin ws: saturation without deadlock")
    try {
      @testkit.bounded("ws_saturation", 20000, () => {
      @testkit.scenario_ws_saturation(NativeWebSocketClient::new())
    })
    } catch {
      e => {
        trace("FAIL ws: saturation without deadlock: \{e}")
        raise e
      }
    }
    trace("end ws: saturation without deadlock live=\{live_websockets()}")
  })
}

///|
async test "ws: no leaks" {
  guard ws_is_supported() else { return }
  @testkit.exclusive(async fn() {
    @testkit.trace_hook.val = trace
    trace("begin ws: no leaks")
    try {
      @testkit.bounded("ws_no_leaks", 20000, () => {
      @testkit.scenario_ws_no_leaks(NativeWebSocketClient::new(), () => {
        live_websockets()
      })
    })
    } catch {
      e => {
        trace("FAIL ws: no leaks: \{e}")
        raise e
      }
    }
    trace("end ws: no leaks live=\{live_websockets()}")
  })
}
