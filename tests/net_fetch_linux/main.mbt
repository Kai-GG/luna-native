///|
async fn main {
  @testkit.fetch_tool(
    @net_linux.NativeHttpClient::new(),
    @net_linux.NativeWebSocketClient::new(),
    () => @net_linux.live_websockets(),
    @env.args(),
  )
}
