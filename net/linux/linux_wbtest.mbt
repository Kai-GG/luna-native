///|
async test "get" {
  @testkit.scenario_get(NativeHttpClient::new())
}

///|
async test "post headers body" {
  @testkit.scenario_post_headers_body(NativeHttpClient::new())
}

///|
async test "large body" {
  @testkit.scenario_large_body(NativeHttpClient::new())
}

///|
async test "methods" {
  @testkit.scenario_methods(NativeHttpClient::new())
}

///|
async test "error statuses" {
  @testkit.scenario_error_statuses(NativeHttpClient::new())
}

///|
async test "redirects" {
  @testkit.scenario_redirects(NativeHttpClient::new())
}

///|
async test "redirect loop" {
  @testkit.scenario_redirect_loop(NativeHttpClient::new())
}

///|
async test "cross origin strip" {
  @testkit.scenario_cross_origin_strip(NativeHttpClient::new())
}

///|
async test "max response bytes" {
  @testkit.scenario_max_response_bytes(NativeHttpClient::new())
}

///|
async test "timeout" {
  @testkit.scenario_timeout(NativeHttpClient::new())
}

///|
async test "connection refused" {
  @testkit.scenario_connection_refused(NativeHttpClient::new())
}

///|
async test "bad urls" {
  @testkit.scenario_bad_urls(NativeHttpClient::new())
}

///|
async test "no cookie leak" {
  @testkit.scenario_no_cookie_leak(NativeHttpClient::new())
}

///|
async test "non blocking" {
  @testkit.scenario_non_blocking(NativeHttpClient::new())
}

///|
async test "task cancel" {
  @testkit.scenario_task_cancel(NativeHttpClient::new())
}

///|
async test "token cancel" {
  @testkit.scenario_token_cancel(NativeHttpClient::new())
}

///|
async test "no leaks" {
  @testkit.scenario_no_leaks(NativeHttpClient::new(), live_requests)
}

///|
async test "tls rejects a self-signed certificate" {
  @testkit.scenario_tls_self_signed_rejected(NativeHttpClient::new())
}

///|
async test "real https to a public site (system trust store)" {
  @testkit.scenario_real_https(NativeHttpClient::new())
}
