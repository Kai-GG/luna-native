///|
/// The body of the `tests/net_fetch_<os>` tools: `net_fetch <url>` prints the
/// status line, final URL, headers and body length of a GET; `net_fetch
/// --selftest` runs a loopback HTTP check, redirect handling and a real HTTPS
/// request, prints `luna-net: selftest passed` and exits 0 (any failure raises).
/// CI builds it on macOS to prove the binary links no OpenSSL and honours the
/// deployment target, then runs it.
pub async fn[C : @net.HttpClient] fetch_tool(
  client : C,
  args : Array[String],
) -> Unit {
  let rest = args[1:].to_owned()
  if rest.length() == 1 && rest[0] == "--selftest" {
    scenario_get(client)
    scenario_redirects(client)
    scenario_cross_origin_strip(client)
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
