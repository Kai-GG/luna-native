///|
async test "get" {
  guard supported() else { return }
  @testkit.scenario_get(NativeHttpClient::new())
  @testkit.assert_idle("get", () => live_requests() + live_handles(), describe=() => debug_stages())
}

///|
async test "post headers body" {
  guard supported() else { return }
  @testkit.scenario_post_headers_body(NativeHttpClient::new())
  @testkit.assert_idle("post headers body", () => live_requests() + live_handles(), describe=() => debug_stages())
}

///|
async test "large body" {
  guard supported() else { return }
  @testkit.scenario_large_body(NativeHttpClient::new())
  @testkit.assert_idle("large body", () => live_requests() + live_handles(), describe=() => debug_stages())
}

///|
async test "methods" {
  guard supported() else { return }
  @testkit.scenario_methods(NativeHttpClient::new())
  @testkit.assert_idle("methods", () => live_requests() + live_handles(), describe=() => debug_stages())
}

///|
async test "error statuses" {
  guard supported() else { return }
  @testkit.scenario_error_statuses(NativeHttpClient::new())
  @testkit.assert_idle("error statuses", () => live_requests() + live_handles(), describe=() => debug_stages())
}

///|
async test "redirects" {
  guard supported() else { return }
  @testkit.scenario_redirects(NativeHttpClient::new())
  @testkit.assert_idle("redirects", () => live_requests() + live_handles(), describe=() => debug_stages())
}

///|
async test "redirect loop" {
  guard supported() else { return }
  @testkit.scenario_redirect_loop(NativeHttpClient::new())
  @testkit.assert_idle("redirect loop", () => live_requests() + live_handles(), describe=() => debug_stages())
}

///|
async test "cross origin strip" {
  guard supported() else { return }
  @testkit.scenario_cross_origin_strip(NativeHttpClient::new())
  @testkit.assert_idle("cross origin strip", () => live_requests() + live_handles(), describe=() => debug_stages())
}

///|
async test "max response bytes" {
  guard supported() else { return }
  @testkit.scenario_max_response_bytes(NativeHttpClient::new())
  @testkit.assert_idle("max response bytes", () => live_requests() + live_handles(), describe=() => debug_stages())
}

///|
async test "timeout" {
  guard supported() else { return }
  @testkit.scenario_timeout(NativeHttpClient::new())
  @testkit.assert_idle("timeout", () => live_requests() + live_handles(), describe=() => debug_stages())
}

///|
async test "connection refused" {
  guard supported() else { return }
  @testkit.scenario_connection_refused(NativeHttpClient::new())
  @testkit.assert_idle("connection refused", () => live_requests() + live_handles(), describe=() => debug_stages())
}

///|
async test "bad urls" {
  guard supported() else { return }
  @testkit.scenario_bad_urls(NativeHttpClient::new())
  @testkit.assert_idle("bad urls", () => live_requests() + live_handles(), describe=() => debug_stages())
}

///|
async test "no cookie leak" {
  guard supported() else { return }
  @testkit.scenario_no_cookie_leak(NativeHttpClient::new())
  @testkit.assert_idle("no cookie leak", () => live_requests() + live_handles(), describe=() => debug_stages())
}

///|
async test "non blocking" {
  guard supported() else { return }
  @testkit.scenario_non_blocking(NativeHttpClient::new())
  @testkit.assert_idle("non blocking", () => live_requests() + live_handles(), describe=() => debug_stages())
}

///|
async test "task cancel" {
  guard supported() else { return }
  @testkit.scenario_task_cancel(NativeHttpClient::new())
  @testkit.assert_idle("task cancel", () => live_requests() + live_handles(), describe=() => debug_stages())
}

///|
async test "token cancel" {
  guard supported() else { return }
  @testkit.scenario_token_cancel(NativeHttpClient::new())
  @testkit.assert_idle("token cancel", () => live_requests() + live_handles(), describe=() => debug_stages())
}

///|
async test "no leaks" {
  guard supported() else { return }
  @testkit.scenario_no_leaks(NativeHttpClient::new(), () => {
    live_requests() + live_handles()
  })
  @testkit.assert_idle("no leaks", () => live_requests() + live_handles(), describe=() => debug_stages())
}

///|
async test "tls rejects a self-signed certificate" {
  guard supported() else { return }
  @testkit.scenario_tls_self_signed_rejected(NativeHttpClient::new())
  @testkit.assert_idle("tls rejects a self-signed certificate", () => live_requests() + live_handles(), describe=() => debug_stages())
}

///|
async test "real https to a public site (system trust store)" {
  guard supported() else { return }
  @testkit.scenario_real_https(NativeHttpClient::new())
}

///|
async test "stream: incremental delivery" {
  guard supported() else { return }
  @testkit.bounded("scenario_stream_incremental", 60000, () => @testkit.scenario_stream_incremental(NativeHttpClient::new()))
  @testkit.assert_idle("stream: incremental delivery", () => live_requests() + live_handles(), describe=() => debug_stages())
}

///|
async test "stream: sse" {
  guard supported() else { return }
  @testkit.bounded("scenario_sse", 60000, () => @testkit.scenario_sse(NativeHttpClient::new()))
  @testkit.assert_idle("stream: sse", () => live_requests() + live_handles(), describe=() => debug_stages())
}

///|
async test "stream: download progress" {
  guard supported() else { return }
  @testkit.bounded("scenario_download_progress", 60000, () => @testkit.scenario_download_progress(NativeHttpClient::new()))
  @testkit.assert_idle("stream: download progress", () => live_requests() + live_handles(), describe=() => debug_stages())
}

///|
async test "stream: redirect then stream" {
  guard supported() else { return }
  @testkit.bounded("scenario_stream_redirect", 60000, () => @testkit.scenario_stream_redirect(NativeHttpClient::new()))
  @testkit.assert_idle("stream: redirect then stream", () => live_requests() + live_handles(), describe=() => debug_stages())
}

///|
async test "stream: cancel" {
  guard supported() else { return }
  @testkit.bounded("scenario_stream_cancel", 60000, () => @testkit.scenario_stream_cancel(NativeHttpClient::new()))
  @testkit.assert_idle("stream: cancel", () => live_requests() + live_handles(), describe=() => debug_stages())
}

///|
async test "stream: errors, cap, idle timeout, backpressure" {
  guard supported() else { return }
  @testkit.bounded("scenario_stream_errors", 60000, () => @testkit.scenario_stream_errors(NativeHttpClient::new()))
  @testkit.assert_idle("stream: errors, cap, idle timeout, backpressure", () => live_requests() + live_handles(), describe=() => debug_stages())
}

///|
async test "stream: no leaks" {
  guard supported() else { return }
  @testkit.bounded("scenario_stream_no_leaks", 60000, () => {
    @testkit.scenario_stream_no_leaks(
      NativeHttpClient::new(),
      () => live_requests() + live_handles(),
    )
  })
  @testkit.assert_idle("stream: no leaks", () => live_requests() + live_handles(), describe=() => debug_stages())
}
