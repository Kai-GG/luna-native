///|
async test "get" {
  guard supported() else { return }
  @testkit.shared(async fn() {
    @testkit.scenario_get(NativeHttpClient::new())
  })
}

///|
async test "post headers body" {
  guard supported() else { return }
  @testkit.shared(async fn() {
    @testkit.scenario_post_headers_body(NativeHttpClient::new())
  })
}

///|
async test "large body" {
  guard supported() else { return }
  @testkit.shared(async fn() {
    @testkit.scenario_large_body(NativeHttpClient::new())
  })
}

///|
async test "methods" {
  guard supported() else { return }
  @testkit.shared(async fn() {
    @testkit.scenario_methods(NativeHttpClient::new())
  })
}

///|
async test "error statuses" {
  guard supported() else { return }
  @testkit.shared(async fn() {
    @testkit.scenario_error_statuses(NativeHttpClient::new())
  })
}

///|
async test "redirects" {
  guard supported() else { return }
  @testkit.shared(async fn() {
    @testkit.scenario_redirects(NativeHttpClient::new())
  })
}

///|
async test "redirect loop" {
  guard supported() else { return }
  @testkit.shared(async fn() {
    @testkit.scenario_redirect_loop(NativeHttpClient::new())
  })
}

///|
async test "cross origin strip" {
  guard supported() else { return }
  @testkit.shared(async fn() {
    @testkit.scenario_cross_origin_strip(NativeHttpClient::new())
  })
}

///|
async test "max response bytes" {
  guard supported() else { return }
  @testkit.shared(async fn() {
    @testkit.scenario_max_response_bytes(NativeHttpClient::new())
  })
}

///|
async test "timeout" {
  guard supported() else { return }
  @testkit.shared(async fn() {
    @testkit.scenario_timeout(NativeHttpClient::new())
  })
}

///|
async test "connection refused" {
  guard supported() else { return }
  @testkit.shared(async fn() {
    @testkit.scenario_connection_refused(NativeHttpClient::new())
  })
}

///|
async test "bad urls" {
  guard supported() else { return }
  @testkit.shared(async fn() {
    @testkit.scenario_bad_urls(NativeHttpClient::new())
  })
}

///|
async test "no cookie leak" {
  guard supported() else { return }
  @testkit.shared(async fn() {
    @testkit.scenario_no_cookie_leak(NativeHttpClient::new())
  })
}

///|
async test "non blocking" {
  guard supported() else { return }
  @testkit.shared(async fn() {
    @testkit.scenario_non_blocking(NativeHttpClient::new())
  })
}

///|
async test "task cancel" {
  guard supported() else { return }
  @testkit.shared(async fn() {
    @testkit.scenario_task_cancel(NativeHttpClient::new())
  })
}

///|
async test "token cancel" {
  guard supported() else { return }
  @testkit.shared(async fn() {
    @testkit.scenario_token_cancel(NativeHttpClient::new())
  })
}

///|
async test "no leaks" {
  guard supported() else { return }
  @testkit.exclusive(async fn() {
    @testkit.scenario_no_leaks(NativeHttpClient::new(), () => {
      live_requests() + live_handles()
    })
  })
}

///|
async test "tls rejects a self-signed certificate" {
  guard supported() else { return }
  @testkit.shared(async fn() {
    @testkit.scenario_tls_self_signed_rejected(NativeHttpClient::new())
  })
}

///|
async test "real https to a public site (system trust store)" {
  guard supported() else { return }
  @testkit.shared(async fn() {
    @testkit.scenario_real_https(NativeHttpClient::new())
  })
}

///|
async test "stream: incremental delivery" {
  guard supported() else { return }
  @testkit.shared(async fn() {
    @testkit.bounded("scenario_stream_incremental", 60000, () => @testkit.scenario_stream_incremental(NativeHttpClient::new()))
  })
}

///|
async test "stream: sse" {
  guard supported() else { return }
  @testkit.shared(async fn() {
    @testkit.bounded("scenario_sse", 60000, () => @testkit.scenario_sse(NativeHttpClient::new()))
  })
}

///|
async test "stream: download progress" {
  guard supported() else { return }
  @testkit.shared(async fn() {
    @testkit.bounded("scenario_download_progress", 60000, () => @testkit.scenario_download_progress(NativeHttpClient::new()))
  })
}

///|
async test "stream: redirect then stream" {
  guard supported() else { return }
  @testkit.shared(async fn() {
    @testkit.bounded("scenario_stream_redirect", 60000, () => @testkit.scenario_stream_redirect(NativeHttpClient::new()))
  })
}

///|
async test "stream: cancel" {
  guard supported() else { return }
  @testkit.shared(async fn() {
    @testkit.bounded("scenario_stream_cancel", 60000, () => @testkit.scenario_stream_cancel(NativeHttpClient::new()))
  })
}

///|
async test "stream: errors, cap, idle timeout, backpressure" {
  guard supported() else { return }
  @testkit.shared(async fn() {
    @testkit.bounded("scenario_stream_errors", 60000, () => @testkit.scenario_stream_errors(NativeHttpClient::new()))
  })
}

///|
async test "stream: no leaks" {
  guard supported() else { return }
  @testkit.exclusive(async fn() {
    @testkit.bounded("scenario_stream_no_leaks", 60000, () => {
      @testkit.scenario_stream_no_leaks(
        NativeHttpClient::new(),
        () => live_requests() + live_handles(),
      )
    })
  })
}
