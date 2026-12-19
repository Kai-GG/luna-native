///|
/// The body of the `tests/net_fetch_<os>` tools: `net_fetch <url>` prints the
/// status line, final URL, headers and body length of a GET; `net_fetch
/// --selftest` runs a loopback HTTP check, redirect handling, streaming (chunked, SSE, progress, cancel) and a real HTTPS
/// request, prints `luna-net: selftest passed` and exits 0 (any failure raises).
/// CI builds it on macOS to prove the binary links no OpenSSL and honours the
/// deployment target, then runs it.
pub async fn[
  C : @net.HttpClient + @net.StreamingHttpClient,
  W : @net.WebSocketClient,
] fetch_tool(
  client : C,
  ws_client : W,
  ws_live : () -> Int32,
  args : Array[String],
  ws_caps~ : WsCaps = WsCaps::full(),
) -> Unit {
  let rest = args[1:].to_owned()
  if rest.length() == 1 && rest[0] == "--selftest" {
    scenario_get(client)
    scenario_redirects(client)
    scenario_cross_origin_strip(client)
    scenario_stream_incremental(client)
    scenario_sse(client)
    scenario_download_progress(client)
    scenario_stream_redirect(client)
    scenario_stream_cancel(client)
    scenario_ws_handshake(ws_client)
    scenario_ws_echo(ws_client)
    scenario_ws_ping_pong(
      ws_client,
      client_ping=ws_caps.client_ping,
      pong_payload=ws_caps.pong_payload,
    )
    scenario_ws_client_close(ws_client, echo_before_close=ws_caps.echo_before_close)
    scenario_ws_server_close(ws_client)
    scenario_ws_cancel(ws_client)
    scenario_ws_no_leaks(ws_client, ws_live)
    scenario_real_https(client)
    println("luna-net: selftest passed")
    return
  }
  if rest.length() != 1 {
    fail("usage: net_fetch <url> | --selftest")
  }
  let r = @net.send(client, @net.HttpRequest::get(rest[0]))
  println("status: \{r.status}")
  println("url: \{r.url}")
  for h in r.headers {
    println("\{h.0}: \{h.1}")
  }
  println("body bytes: \{r.body.length()}")
}

///|
/// What a platform WebSocket stack can do, so the shared scenarios assert
/// only what it promises (see docs/networking.md for the platform notes).
pub struct WsCaps {
  /// `send_ping` works (WinHTTP has no API for it).
  client_ping : Bool
  /// A pong echoes the ping payload (NSURLSession reports no payload).
  pong_payload : Bool
  /// A reply sent after the client's close frame still arrives.
  echo_before_close : Bool
}

///|
pub fn WsCaps::full() -> WsCaps {
  { client_ping: true, pong_payload: true, echo_before_close: true, }
}

///|
pub fn WsCaps::new(
  client_ping~ : Bool = true,
  pong_payload~ : Bool = true,
  echo_before_close~ : Bool = true,
) -> WsCaps {
  { client_ping, pong_payload, echo_before_close, }
}
