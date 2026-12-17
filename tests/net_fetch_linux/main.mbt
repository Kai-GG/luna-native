///|
async fn main {
  @testkit.fetch_tool(@net_linux.NativeHttpClient::new(), @env.args())
}
