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
    ensure(live() == 0, () => "live requests/handles: \{live()}")
  })
}

///|
/// What one streaming request delivered, and how it ended.
priv struct Streamed {
  head : Ref[@net.StreamHead?]
  chunks : Array[Bytes]
  progress : Array[@net.HttpProgress]
  mut error : @net.HttpError?
}

///|
fn Streamed::new() -> Streamed {
  { head: Ref(None), chunks: [], progress: [], error: None, }
}

///|
fn Streamed::text(self : Streamed) -> String {
  let sb = StringBuilder()
  for c in self.chunks {
    sb.write_string(@utf8.decode_lossy(c))
  }
  sb.to_string()
}

///|
fn Streamed::total(self : Streamed) -> Int32 {
  let mut n = 0
  for c in self.chunks {
    n += c.length()
  }
  n
}

///|
/// Run `fetch_stream`, recording everything; an error is data, not a raise.
/// `each` runs after every chunk (it may suspend, cancel a token, ...).
async fn[C : @net.StreamingHttpClient] stream_run(
  client : C,
  req : @net.HttpRequest,
  cancel~ : @net.CancelToken = @net.CancelToken::new(),
  max_bytes~ : Int64? = None,
  each~ : async (Streamed) -> Unit = _ => (),
) -> Streamed {
  let out = Streamed::new()
  try
    @net.fetch_stream(
      client,
      req,
      async fn(ev) raise @net.HttpError {
        match ev {
          Headers(h) => out.head.val = Some(h)
          Chunk(b) => {
            out.chunks.push(b)
            each(out) catch {
              e => raise Network("callback: \{e}")
            }
          }
        }
      },
      cancel~,
      max_bytes~,
      on_progress=p => out.progress.push(p),
    )
  catch {
    e => out.error = Some(e)
  } noraise {
    _ => ()
  }
  out
}

///|
fn ensure_ok(s : Streamed, what : String) -> Unit raise {
  match s.error {
    None => ()
    Some(e) => fail("\{what}: stream failed with \{e} after \{s.total()} bytes")
  }
}

///|
fn show_err(e : @net.HttpError?) -> String {
  match e {
    None => "no error"
    Some(x) => "\{x}"
  }
}

///|
fn ensure(cond : Bool, msg : () -> String) -> Unit raise {
  if !cond {
    fail(msg())
  }
}

///|
async fn wait_until(cond : () -> Bool, ms : Int32) -> Bool {
  let mut waited = 0
  while !cond() && waited < ms {
    @async.sleep(10)
    waited += 10
  }
  cond()
}

///|
/// True streaming: the first chunk reaches the callback while the server has
/// not even produced the second one (it waits for us), and the event loop keeps
/// running (a ticker) while the stream is open.
pub async fn[C : @net.StreamingHttpClient] scenario_stream_incremental(
  client : C,
) -> Unit {
  with_server(srv => {
    let ticks = Ref(0)
    @async.with_task_group(group => {
      group.spawn_bg(no_wait=true, () => {
        while true {
          @async.sleep(20)
          ticks.val += 1
        }
      })
      let saw_first_before_second = Ref(false)
      let ticks_at_first = Ref(0)
      let s = stream_run(
        client,
        @net.HttpRequest::new(Get, srv.url("/stream/gated"), timeout_ms=5000),
        each=async fn(st) {
          if st.chunks.length() == 1 {
            saw_first_before_second.val = !srv.chunk2_sent.val
            ticks_at_first.val = ticks.val
            // hold the second chunk back for ~200 ms while the loop ticks
            @async.sleep(200)
            srv.gate.val = true
          }
        },
      )
      ensure_ok(s, "s")
      assert_true(saw_first_before_second.val)
      assert_eq(s.head.val.unwrap().status, 200)
      assert_eq(s.head.val.unwrap().content_length, None)
      assert_eq(
        s
        .text()
        .replace_all(old="first\n", new="1")
        .replace_all(old="second\n", new="2"),
        "12",
      )
      assert_true(s.chunks.length() >= 2)
      assert_true(ticks.val - ticks_at_first.val >= 5)
      assert_true(s.progress.all(p => p.total_bytes is None))
      assert_eq(s.progress[0].bytes_received, 0L)
      group.return_immediately()
    })
  })
}

///|
/// An SSE stream parsed incrementally: events arrive spaced out (not as one
/// buffered burst), UTF-8 and CRLF split across network writes are healed.
pub async fn[C : @net.StreamingHttpClient] scenario_sse(client : C) -> Unit {
  with_server(srv => {
    let events : Array[(@net.SseEvent, Int64)] = []
    @net.fetch_sse(
      client,
      @net.HttpRequest::new(Get, srv.url("/sse"), timeout_ms=5000),
      fn(e) { events.push((e, @async.now())) },
    )
    assert_eq(events.map(e => e.0), [
      { event: "first", data: "one", id: Some("1"), retry: None, },
      { event: "message", data: "héllo", id: Some("2"), retry: None, },
      { event: "message", data: "a\nb", id: None, retry: Some(2500), },
    ])
    // the first event was delivered well before the last one existed
    assert_true(events[2].1 - events[0].1 >= 60L)
    // a non-event-stream endpoint is rejected
    let err = try
      @net.fetch_sse(client, @net.HttpRequest::get(srv.url("/hello")), fn(_) {

      })
    catch {
      e => Some(e)
    } noraise {
      _ => None
    }
    assert_true(err is Some(Network(_)))
  })
}

///|
/// A download with `Content-Length`: monotonic progress ending at the total.
pub async fn[C : @net.StreamingHttpClient] scenario_download_progress(
  client : C,
) -> Unit {
  with_server(srv => {
    let n = 80000
    let s = stream_run(
      client,
      @net.HttpRequest::new(Get, srv.url("/dl/\{n}"), timeout_ms=5000),
    )
    ensure_ok(s, "s")
    assert_eq(s.head.val.unwrap().content_length, Some(n.to_int64()))
    assert_eq(s.total(), n)
    assert_true(s.progress.length() >= 3)
    assert_eq(s.progress[0].bytes_received, 0L)
    let mut prev = -1L
    for p in s.progress {
      assert_true(p.bytes_received >= prev)
      assert_eq(p.total_bytes, Some(n.to_int64()))
      prev = p.bytes_received
    }
    assert_eq(prev, n.to_int64())
  })
}

///|
/// A `302` into a streaming response; credentials are stripped on a
/// cross-origin hop before the streamed body (the redirect's own head never
/// reaches the caller).
pub async fn[C : @net.StreamingHttpClient] scenario_stream_redirect(
  client : C,
) -> Unit {
  with_servers((a, _) => {
    let s = stream_run(
      client,
      @net.HttpRequest::new(Get, a.url("/r/302/dl/4096"), timeout_ms=5000),
    )
    ensure_ok(s, "s")
    let h = s.head.val.unwrap()
    assert_eq(h.status, 200)
    assert_eq(h.url, a.url("/dl/4096"))
    assert_eq(s.total(), 4096)
    let x = stream_run(
      client,
      @net.HttpRequest::new(
        Get,
        a.url("/xo/302"),
        headers=[("Authorization", "Bearer secret"), ("X-Keep", "k")],
        timeout_ms=5000,
      ),
    )
    ensure_ok(x, "x")
    let body = x.text()
    assert_false(body.contains("authorization"))
    assert_true(body.contains("x-keep: k"))
    // Follow(0): a redirect is an error, before any body is delivered
    let z = stream_run(
      client,
      @net.HttpRequest::new(Get, a.url("/r/302/hello"), redirect=Follow(0)),
    )
    ensure(z.error == Some(@net.HttpError::TooManyRedirects), () => "z: expected TooManyRedirects, got \{show_err(z.error)} after \{z.total()} bytes")
    assert_true(z.head.val is None)
  })
}

///|
/// Mid-stream cancellation by token (from the callback and from another task)
/// and by cancelling the awaiting task: prompt, `Cancelled`, and the server
/// sees the connection go away.
pub async fn[C : @net.StreamingHttpClient] scenario_stream_cancel(
  client : C,
) -> Unit {
  with_server(srv => {
    // 1. the callback cancels the token after the third chunk
    let token = @net.CancelToken::new()
    let t0 = @async.now()
    let s = stream_run(
      client,
      @net.HttpRequest::new(Get, srv.url("/infinite"), timeout_ms=10000),
      cancel=token,
      each=fn(st) { if st.chunks.length() == 3 { token.cancel() } },
    )
    ensure(s.error == Some(@net.HttpError::Cancelled), () => "s: expected Cancelled, got \{show_err(s.error)} after \{s.total()} bytes")
    ensure(@async.now() - t0 < 2000L, () => "cancel from callback took \{@async.now() - t0} ms")
    ensure(wait_until(() => srv.infinite_open.val == 0, 5000), () => "server still serving \{srv.infinite_open.val} infinite streams")
    // 2. another task cancels the token while the stream is idle-slow
    let token2 = @net.CancelToken::new()
    @async.with_task_group(group => {
      group.spawn_bg(no_wait=true, () => {
        @async.sleep(150)
        token2.cancel()
      })
      let t1 = @async.now()
      let s2 = stream_run(
        client,
        @net.HttpRequest::new(Get, srv.url("/infinite"), timeout_ms=10000),
        cancel=token2,
      )
      ensure(s2.error == Some(@net.HttpError::Cancelled), () => "s2: expected Cancelled, got \{show_err(s2.error)} after \{s2.total()} bytes")
      assert_true(s2.chunks.length() >= 1)
      assert_true(@async.now() - t1 < 2500L)
      group.return_immediately()
    })
    ensure(wait_until(() => srv.infinite_open.val == 0, 5000), () => "server still serving \{srv.infinite_open.val} infinite streams")
    // 3. cancelling the awaiting task unwinds it
    @async.with_task_group(group => {
      let finished = Ref(false)
      let task = group.spawn(
        () => {
          defer {
            finished.val = true
          }
          ignore(
            stream_run(
              client,
              @net.HttpRequest::new(Get, srv.url("/infinite"), timeout_ms=10000),
            ),
          )
        },
        allow_failure=true,
      )
      ensure(wait_until(() => srv.infinite_open.val == 1, 5000), () => "server still serving \{srv.infinite_open.val} infinite streams")
      @async.sleep(60)
      let t2 = @async.now()
      task.cancel()
      assert_true(wait_until(() => finished.val, 3000))
      assert_true(@async.now() - t2 < 2000L)
      group.return_immediately()
    })
    ensure(wait_until(() => srv.infinite_open.val == 0, 5000), () => "server still serving \{srv.infinite_open.val} infinite streams")
  })
}

///|
/// Failure modes of a stream: byte cap, idle timeout, refused connection, a
/// server that drops the connection mid-body, a callback that raises, and a
/// large body consumed slowly (backpressure keeps it intact).
pub async fn[C : @net.StreamingHttpClient] scenario_stream_errors(
  client : C,
) -> Unit {
  with_server(srv => {
    let capped = stream_run(
      client,
      @net.HttpRequest::new(Get, srv.url("/infinite"), timeout_ms=5000),
      max_bytes=Some(20L),
    )
    ensure(capped.error == Some(@net.HttpError::ResponseTooLarge), () => "capped: expected ResponseTooLarge, got \{show_err(capped.error)} after \{capped.total()} bytes")
    assert_true(capped.total() <= 20)
    ensure(wait_until(() => srv.infinite_open.val == 0, 5000), () => "server still serving \{srv.infinite_open.val} infinite streams")
    // idle timeout: the server never answers
    let t0 = @async.now()
    let idle = stream_run(
      client,
      @net.HttpRequest::new(Get, srv.url("/hang"), timeout_ms=300),
    )
    ensure(idle.error == Some(@net.HttpError::Timeout), () => "idle: expected Timeout, got \{show_err(idle.error)} after \{idle.total()} bytes")
    assert_true(@async.now() - t0 < 5000L)
    // refused
    let port = closed_port()
    let refused = stream_run(
      client,
      @net.HttpRequest::get("http://127.0.0.1:\{port}/"),
    )
    ensure(refused.error is Some(Network(_)), () => "refused: \{show_err(refused.error)}")
    // dropped mid-body: what arrived is delivered, then the stream fails
    let cut = stream_run(
      client,
      @net.HttpRequest::new(Get, srv.url("/trunc"), timeout_ms=5000),
    )
    ensure(cut.error is Some(Network(_)), () => "cut: expected Network, got \{show_err(cut.error)} text=\{cut.text()}")
    assert_eq(cut.text(), "partial\n")
    // a raising callback aborts the transfer and surfaces its error
    let boom = try
      @net.fetch_stream(
        client,
        @net.HttpRequest::new(Get, srv.url("/infinite"), timeout_ms=5000),
        fn(ev) raise @net.HttpError {
          if ev is Chunk(_) {
            raise Network("stop")
          }
        },
      )
    catch {
      e => Some(e)
    } noraise {
      _ => None
    }
    assert_eq(boom, Some(@net.HttpError::Network("stop")))
    ensure(wait_until(() => srv.infinite_open.val == 0, 5000), () => "server still serving \{srv.infinite_open.val} infinite streams")
    // 3 MB read slowly: backpressure must not lose or reorder bytes
    let n = 3 * 1000 * 1000
    let slow = stream_run(
      client,
      @net.HttpRequest::new(Get, srv.url("/big/\{n}"), timeout_ms=10000),
      each=async fn(st) { if st.chunks.length() % 8 == 0 { @async.sleep(2) } },
    )
    ensure_ok(slow, "slow")
    assert_eq(slow.total(), n)
    assert_true(slow.chunks.all(c => c.iter().all(b => b == b'x')))
  })
}

///|
/// Streams that finish, are cancelled, fail or follow a redirect leave no
/// native request behind.
pub async fn[C : @net.StreamingHttpClient] scenario_stream_no_leaks(
  client : C,
  live : () -> Int32,
) -> Unit {
  with_server(srv => {
    for path in ["/dl/20000", "/r/302/dl/20000"] {
      for _ in 0..<5 {
        let s = stream_run(
          client,
          @net.HttpRequest::new(Get, srv.url(path), timeout_ms=5000),
        )
        assert_eq(s.total(), 20000)
      }
      ensure(wait_until(() => live() == 0, 10000), () => "live after \{path}: \{live()}")
    }
    ensure(wait_until(() => live() == 0, 10000), () => "live after completed streams: \{live()}")
    for _ in 0..<8 {
      let token = @net.CancelToken::new()
      let s = stream_run(
        client,
        @net.HttpRequest::new(Get, srv.url("/infinite"), timeout_ms=5000),
        cancel=token,
        each=fn(st) { if st.chunks.length() == 2 { token.cancel() } },
      )
      ensure(s.error == Some(@net.HttpError::Cancelled), () => "s: expected Cancelled, got \{show_err(s.error)} after \{s.total()} bytes")
    }
    ensure(wait_until(() => live() == 0, 10000), () => "live after cancelled streams: \{live()}")
    for _ in 0..<5 {
      let s = stream_run(
        client,
        @net.HttpRequest::new(Get, srv.url("/hang"), timeout_ms=60),
      )
      ensure(s.error == Some(@net.HttpError::Timeout), () => "s: expected Timeout, got \{show_err(s.error)} after \{s.total()} bytes")
    }
    ensure(wait_until(() => live() == 0, 10000), () => "live after timed-out streams: \{live()}")
    let port = closed_port()
    for _ in 0..<5 {
      let s = stream_run(
        client,
        @net.HttpRequest::get("http://127.0.0.1:\{port}/"),
      )
      assert_true(s.error is Some(_))
    }
    ensure(wait_until(() => live() == 0, 10000), () => "live after refused streams: \{live()}")
    ensure(live() == 0, () => "live requests/handles: \{live()}")
    ensure(wait_until(() => srv.infinite_open.val == 0, 5000), () => "server still serving \{srv.infinite_open.val} infinite streams")
  })
}

///|
/// The async test driver runs up to ten tests of a package concurrently on one
/// scheduler, while the native live-object counters are process-wide. Tests
/// therefore declare themselves: `shared` tests run together, an `exclusive`
/// test (the leak checks) runs alone, so its counters can be asserted to be
/// **zero** instead of relative to whatever other tests had in flight.
let iso_running : Ref[Int] = Ref(0)

///|
let iso_exclusive : Ref[Bool] = Ref(false)

///|
pub async fn shared(f : async () -> Unit) -> Unit {
  while iso_exclusive.val {
    @async.sleep(5)
  }
  iso_running.val += 1
  defer {
    iso_running.val -= 1
  }
  f()
}

///|
pub async fn exclusive(f : async () -> Unit) -> Unit {
  while iso_exclusive.val {
    @async.sleep(5)
  }
  iso_exclusive.val = true
  defer {
    iso_exclusive.val = false
  }
  while iso_running.val > 0 {
    @async.sleep(5)
  }
  f()
}

///|
/// After a test: the platform's live native object count (`live`) must fall to
/// **zero** (workers abandoned by a cancel get a few seconds to wind down), so a
/// leak is reported against the test that caused it.
pub async fn assert_idle(
  name : String,
  live : () -> Int32,
  describe~ : () -> String = () => "",
) -> Unit {
  ensure(wait_until(() => live() == 0, 10000), () => "\{name}: \{live()} native objects still alive after the test \{describe()}")
}

///|
/// Run `f` but fail with `name` in the message if it takes longer than `ms`,
/// so a hang in one scenario is reported instead of stalling the whole run.
pub async fn bounded(name : String, ms : Int, f : async () -> Unit) -> Unit {
  @async.with_timeout(ms, f) catch {
    e => fail("scenario \{name} did not finish in \{ms} ms: \{e}")
  }
}
