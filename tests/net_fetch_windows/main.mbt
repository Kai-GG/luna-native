///|
async fn main {
  @testkit.fetch_tool(
    @net_windows.NativeHttpClient::new(),
    @net_windows.NativeWebSocketClient::new(),
    () => @net_windows.live_websockets(),
    @env.args(),
    ws_caps=@testkit.WsCaps::new(client_ping=false),
  )
}
