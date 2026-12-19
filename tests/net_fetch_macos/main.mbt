///|
async fn main {
  @testkit.fetch_tool(
    @net_macos.NativeHttpClient::new(),
    @net_macos.NativeWebSocketClient::new(),
    () => @net_macos.live_websockets(),
    @env.args(),
    ws_caps=@testkit.WsCaps::new(pong_payload=false, echo_before_close=false),
  )
}
