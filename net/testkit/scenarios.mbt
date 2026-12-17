///|
/// The result of one request, as data (a request that fails is an expected
/// outcome in most of these scenarios).
pub(all) enum Outcome {
  Done(@net.HttpResponse)
  Failed(@net.HttpError)
}

///|
/// Integration scenarios for any native `HttpClient` (Linux, macOS, Windows).
/// Each platform's tests call the same functions with its own client, so the
/// three backends are held to one specification. They use only 127.0.0.1
/// (except the explicit `real_https_*` ones) and fail by raising/aborting.
async fn[C : @net.HttpClient] try_send(
  client : C,
  req : @net.HttpRequest,
  cancel~ : @net.CancelToken = @net.CancelToken::new(),
) -> Outcome {
  Done(@net.send(client, req, cancel~)) catch {
    e => Failed(e)
  }
}

///|
fn expect_err(r : Outcome, what : String) -> @net.HttpError raise {
  match r {
    Failed(e) => e
    Done(v) => fail("\{what}: expected an error, got status \{v.status}")
  }
}

///|
fn header_lines(r : @net.HttpResponse) -> Array[String] {
  r
  .text()
  .split("\n")
  .map(s => s.to_owned())
  .filter(s => s.length() > 0)
  .collect()
}

///|
fn has_line(r : @net.HttpResponse, prefix : String) -> Bool {
  header_lines(r).any(l => l.has_prefix(prefix))
}

///|
pub async fn[C : @net.HttpClient] scenario_get(client : C) -> Unit {
  with_server(srv => {
    let r = @net.send(client, @net.HttpRequest::get(srv.url("/hello")))
    assert_eq(r.status, 200)
    assert_true(r.ok())
    assert_eq(r.text(), "hello")
    assert_eq(r.url, srv.url("/hello"))
    assert_eq(r.header("x-test"), Some("yes"))
    assert_eq(r.header("X-TEST"), Some("yes"))
    // duplicate header names stay visible (order may be normalised by the stack)
    assert_true(r.header_values("x-dup").length() >= 1)
  })
}

///|
pub async fn[C : @net.HttpClient] scenario_post_headers_body(
  client : C,
) -> Unit {
  with_server(srv => {
    let payload = @utf8.encode("héllo 🌙 {\"k\": 1}")
    let r = @net.send(
      client,
      @net.HttpRequest::post(srv.url("/echo"), payload, headers=[
        ("Content-Type", "application/json"),
        ("X-Custom", "abc"),
      ]),
    )
    assert_eq(r.status, 200)
    assert_eq(r.body, payload)
    assert_eq(r.header("x-method"), Some("POST"))
    assert_eq(r.header("x-content-type"), Some("application/json"))
    // the request really carried our header
    let h = @net.send(
      client,
      @net.HttpRequest::get(srv.url("/headers"), headers=[
        ("X-Custom", "abc"),
        ("Accept", "text/x-test"),
      ]),
    )
    assert_true(has_line(h, "x-custom: abc"))
    assert_true(has_line(h, "accept: text/x-test"))
  })
}

///|
pub async fn[C : @net.HttpClient] scenario_large_body(client : C) -> Unit {
  with_server(srv => {
    let payload = Bytes::make(1024 * 1024, b'q')
    let r = @net.send(
      client,
      @net.HttpRequest::post(srv.url("/echo"), payload, headers=[
        ("Content-Type", "application/octet-stream"),
      ]),
    )
    assert_eq(r.status, 200)
    assert_eq(r.body.length(), 1024 * 1024)
    assert_true(r.body == payload)
  })
}

///|
pub async fn[C : @net.HttpClient] scenario_methods(client : C) -> Unit {
  with_server(srv => {
    for m in [@net.HttpMethod::Put, Patch, Delete, Custom("PURGE")] {
      let body = if m == Delete { None } else { Some(b"data") }
      let r = @net.send(
        client,
        @net.HttpRequest::new(m, srv.url("/echo"), body~),
      )
      assert_eq(r.status, 200)
      assert_eq(r.header("x-method"), Some(m.name()))
      assert_eq(r.body, body.unwrap_or(b""))
    }
    let head = @net.send(client, @net.HttpRequest::new(Head, srv.url("/hello")))
    assert_eq(head.status, 200)
    assert_eq(head.body.length(), 0)
    assert_eq(head.header("x-test"), Some("yes"))
    let post_empty = @net.send(
      client,
      @net.HttpRequest::new(Post, srv.url("/echo")),
    )
    assert_eq(post_empty.status, 200)
    assert_eq(post_empty.header("x-method"), Some("POST"))
    assert_eq(post_empty.body.length(), 0)
  })
}

///|
pub async fn[C : @net.HttpClient] scenario_error_statuses(client : C) -> Unit {
  with_server(srv => {
    for code in [400, 401, 403, 404, 418, 500, 502, 503] {
      let r = @net.send(
        client,
        @net.HttpRequest::get(srv.url("/status/\{code}")),
      )
      assert_eq(r.status, code)
      assert_false(r.ok())
      assert_eq(r.text(), "status \{code}")
    }
    let missing = @net.send(client, @net.HttpRequest::get(srv.url("/nope")))
    assert_eq(missing.status, 404)
  })
}

///|
pub async fn[C : @net.HttpClient] scenario_redirects(client : C) -> Unit {
  with_server(srv => {
    // 301/302/303/307/308 all end at /hello
    for code in [301, 302, 303, 307, 308] {
      let r = @net.send(
        client,
        @net.HttpRequest::get(srv.url("/r/\{code}/hello")),
      )
      assert_eq(r.status, 200)
      assert_eq(r.text(), "hello")
      assert_eq(r.url, srv.url("/hello"))
    }
    // POST: 301/302/303 become GET without a body, 307/308 keep both
    for code in [301, 302, 303] {
      let r = @net.send(
        client,
        @net.HttpRequest::post(srv.url("/r/\{code}/headers"), b"payload", headers=[
          ("Content-Type", "text/plain"),
        ]),
      )
      assert_eq(r.status, 200)
      assert_eq(r.header("x-method"), Some("GET"))
      assert_false(has_line(r, "content-type:"))
    }
    for code in [307, 308] {
      let r = @net.send(
        client,
        @net.HttpRequest::post(srv.url("/r/\{code}/echo"), b"payload", headers=[
          ("Content-Type", "text/plain"),
        ]),
      )
      assert_eq(r.status, 200)
      assert_eq(r.header("x-method"), Some("POST"))
      assert_eq(r.text(), "payload")
    }
    // Manual returns the 3xx untouched
    let m = @net.send(
      client,
      @net.HttpRequest::new(Get, srv.url("/r/302/hello"), redirect=Manual),
    )
    assert_eq(m.status, 302)
    assert_eq(m.header("location"), Some("/hello"))
  })
}

///|
pub async fn[C : @net.HttpClient] scenario_redirect_loop(client : C) -> Unit {
  with_server(srv => {
    let r = try_send(
      client,
      @net.HttpRequest::new(Get, srv.url("/loop"), redirect=Follow(4)),
    )
    assert_eq(expect_err(r, "loop"), @net.HttpError::TooManyRedirects)
    // 1 original request + 4 followed redirects + the 5th (refused) redirect response
    assert_eq(srv.hits(), 5)
  })
}

///|
pub async fn[C : @net.HttpClient] scenario_cross_origin_strip(
  client : C,
) -> Unit {
  with_servers((a, b) => {
    let secret = [
      ("Authorization", "Bearer s3cret"),
      ("Cookie", "sid=42"),
      ("Proxy-Authorization", "Basic eHg6eHg="),
      ("X-Keep", "kept"),
    ]
    // same origin: credentials stay
    let same = @net.send(
      client,
      @net.HttpRequest::get(a.url("/r/302/headers"), headers=secret),
    )
    assert_true(has_line(same, "authorization: Bearer s3cret"))
    assert_true(has_line(same, "cookie: sid=42"))
    // other port = other origin: credentials are stripped, other headers kept
    let cross = @net.send(
      client,
      @net.HttpRequest::get(a.url("/xo/307"), headers=secret),
    )
    assert_eq(cross.status, 200)
    assert_eq(cross.url, b.url("/headers"))
    assert_false(has_line(cross, "authorization:"))
    assert_false(has_line(cross, "cookie:"))
    assert_false(has_line(cross, "proxy-authorization:"))
    assert_true(has_line(cross, "x-keep: kept"))
  })
}

///|
pub async fn[C : @net.HttpClient] scenario_max_response_bytes(
  client : C,
) -> Unit {
  with_server(srv => {
    let ok = @net.send(
      client,
      @net.HttpRequest::new(Get, srv.url("/big/5000"), max_response_bytes=5000),
    )
    assert_eq(ok.body.length(), 5000)
    let over = try_send(
      client,
      @net.HttpRequest::new(Get, srv.url("/big/5001"), max_response_bytes=5000),
    )
    assert_eq(expect_err(over, "5001 > 5000"), @net.HttpError::ResponseTooLarge)
    let huge = try_send(
      client,
      @net.HttpRequest::new(
        Get,
        srv.url("/big/3000000"),
        max_response_bytes=1000,
      ),
    )
    assert_eq(expect_err(huge, "3 MB > 1000"), @net.HttpError::ResponseTooLarge)
    let none = try_send(
      client,
      @net.HttpRequest::new(Get, srv.url("/big/1"), max_response_bytes=0),
    )
    assert_eq(expect_err(none, "1 > 0"), @net.HttpError::ResponseTooLarge)
    // an empty body fits a zero cap
    let empty = @net.send(
      client,
      @net.HttpRequest::new(Get, srv.url("/empty"), max_response_bytes=0),
    )
    assert_eq(empty.status, 200)
  })
}

///|
pub async fn[C : @net.HttpClient] scenario_timeout(client : C) -> Unit {
  with_server(srv => {
    let t0 = @async.now()
    let r = try_send(
      client,
      @net.HttpRequest::new(Get, srv.url("/hang"), timeout_ms=400),
    )
    let dt = @async.now() - t0
    assert_eq(expect_err(r, "hang"), @net.HttpError::Timeout)
    assert_true(dt >= 300L && dt < 5000L)
    // a fast request still works afterwards with the same client
    let ok = @net.send(
      client,
      @net.HttpRequest::new(Get, srv.url("/hello"), timeout_ms=5000),
    )
    assert_eq(ok.status, 200)
  })
}

///|
pub async fn[C : @net.HttpClient] scenario_connection_refused(
  client : C,
) -> Unit {
  let port = closed_port()
  let r = try_send(
    client,
    @net.HttpRequest::new(Get, "http://127.0.0.1:\{port}/", timeout_ms=5000),
  )
  match expect_err(r, "closed port") {
    Network(_) => ()
    e => fail("expected Network, got \{e}")
  }
}

///|
pub async fn[C : @net.HttpClient] scenario_bad_urls(client : C) -> Unit {
  let a = try_send(client, @net.HttpRequest::get("not a url"))
  assert_eq(expect_err(a, "not a url"), @net.HttpError::InvalidUrl)
  let b = try_send(client, @net.HttpRequest::get("ftp://127.0.0.1/x"))
  assert_eq(expect_err(b, "ftp"), @net.HttpError::UnsupportedScheme)
  let c = try_send(
    client,
    @net.HttpRequest::get("http://this-host-does-not-exist.invalid/"),
  )
  match expect_err(c, "unresolvable host") {
    Network(_) => ()
    e => fail("expected Network, got \{e}")
  }
}

///|
pub async fn[C : @net.HttpClient] scenario_no_cookie_leak(client : C) -> Unit {
  with_server(srv => {
    let set = @net.send(client, @net.HttpRequest::get(srv.url("/cookie")))
    assert_eq(set.status, 200)
    assert_true(set.header("set-cookie") is Some(_))
    let after = @net.send(client, @net.HttpRequest::get(srv.url("/headers")))
    assert_false(has_line(after, "cookie:"))
    assert_true(srv.last_cookie.val is None)
  })
}

///|
/// A slow response must not stall other tasks: while `/slow` (1 s) is in
/// flight a 50 ms ticker keeps ticking, and several slow requests overlap.
pub async fn[C : @net.HttpClient] scenario_non_blocking(client : C) -> Unit {
  with_server(srv => {
    let ticks = Ref(0)
    let t0 = @async.now()
    @async.with_task_group(group => {
      group.spawn_bg(no_wait=true, () => {
        while true {
          @async.sleep(50)
          ticks.val += 1
        }
      })
      let r = @net.send(client, @net.HttpRequest::get(srv.url("/slow")))
      assert_eq(r.text(), "slow")
      let during_one = ticks.val
      // the loop kept running during the ~1000 ms request (allow generous jitter)
      assert_true(during_one >= 8)
      // five overlapping slow requests take about one second, not five
      let t1 = @async.now()
      let tasks = []
      for _ in 0..<5 {
        tasks.push(
          group.spawn(() => {
            @net.send(client, @net.HttpRequest::get(srv.url("/slow")))
          }),
        )
      }
      for t in tasks {
        assert_eq(t.wait().text(), "slow")
      }
      let dt = @async.now() - t1
      assert_true(dt < 3500L)
      group.return_immediately()
    })
    assert_true(@async.now() - t0 < 15000L)
  })
}

///|
/// Cancelling the awaiting task aborts the request promptly.
pub async fn[C : @net.HttpClient] scenario_task_cancel(client : C) -> Unit {
  with_server(srv => {
    @async.with_task_group(group => {
      let finished = Ref(false)
      let task = group.spawn(
        () => {
          defer {
            finished.val = true
          }
          ignore(
            @net.send(
              client,
              @net.HttpRequest::new(Get, srv.url("/hang"), timeout_ms=60000),
            ),
          )
        },
        allow_failure=true,
      )
      // Wait for the request to reach the server instead of a fixed sleep: on
      // a cold or busy Windows runner the worker thread can take well over
      // 300 ms to connect, which made this scenario flaky.
      let mut waited = 0
      while srv.hits() < 1 && waited < 10000 {
        @async.sleep(20)
        waited += 20
      }
      assert_eq(srv.hits(), 1)
      assert_false(finished.val)
      let t0 = @async.now()
      task.cancel()
      // The cancelled task unwinds on a later turn of the loop (the backend
      // reports the abort through its wake-up pipe); poll for it rather than
      // assuming a single 1 ms sleep is enough.
      let mut polls = 0
      while !finished.val && polls < 1500 {
        @async.sleep(5)
        polls += 5
      }
      let dt = @async.now() - t0
      assert_true(finished.val)
      assert_true(dt < 1500L)
      group.return_immediately()
    })
  })
}

///|
/// `CancelToken::cancel` from another task fails the request with `Cancelled`.
pub async fn[C : @net.HttpClient] scenario_token_cancel(client : C) -> Unit {
  with_server(srv => {
    let token = @net.CancelToken::new()
    @async.with_task_group(group => {
      group.spawn_bg(no_wait=true, () => {
        @async.sleep(300)
        token.cancel()
      })
      let t0 = @async.now()
      let r = try_send(
        client,
        @net.HttpRequest::new(Get, srv.url("/hang"), timeout_ms=60000),
        cancel=token,
      )
      let dt = @async.now() - t0
      assert_eq(expect_err(r, "token cancel"), @net.HttpError::Cancelled)
      assert_true(dt >= 250L && dt < 2500L)
      group.return_immediately()
    })
    // a token that is already cancelled never starts the request
    let hits = srv.hits()
    let pre = @net.CancelToken::new()
    pre.cancel()
    let r = try_send(
      client,
      @net.HttpRequest::get(srv.url("/hello")),
      cancel=pre,
    )
    assert_eq(expect_err(r, "pre-cancelled"), @net.HttpError::Cancelled)
    assert_eq(srv.hits(), hits)
  })
}

///|
/// Many requests, including cancelled and failed ones, leave nothing behind:
/// `live` reports the platform's live native request count.
pub async fn[C : @net.HttpClient] scenario_no_leaks(
  client : C,
  live : () -> Int32,
) -> Unit {
  with_server(srv => {
    for i in 0..<60 {
      let r = try_send(
        client,
        @net.HttpRequest::get(
          srv.url("/status/\{[200, 404, 500, 418, 503][i % 5]}"),
        ),
      )
      assert_true(r is Done(_))
    }
    for _ in 0..<10 {
      let token = @net.CancelToken::new()
      @async.with_task_group(group => {
        group.spawn_bg(no_wait=true, () => {
          @async.sleep(40)
          token.cancel()
        })
        let r = try_send(
          client,
          @net.HttpRequest::new(Get, srv.url("/hang"), timeout_ms=60000),
          cancel=token,
        )
        assert_eq(expect_err(r, "cancel"), @net.HttpError::Cancelled)
        group.return_immediately()
      })
    }
    for _ in 0..<10 {
      let r = try_send(
        client,
        @net.HttpRequest::new(Get, srv.url("/hang"), timeout_ms=60),
      )
      assert_eq(expect_err(r, "timeout"), @net.HttpError::Timeout)
    }
    let port = closed_port()
    for _ in 0..<10 {
      let r = try_send(
        client,
        @net.HttpRequest::get("http://127.0.0.1:\{port}/"),
      )
      assert_true(r is Failed(_))
    }
    // workers that were abandoned by a cancel finish on their own; give them time
    let mut waited = 0
    while live() > 0 && waited < 10000 {
      @async.sleep(50)
      waited += 50
    }
    assert_eq(live(), 0)
  })
}
