///|
/// Start the self-signed TLS server (a short Python script written to a temp
/// directory; `python3`, or `python` on Windows, is on every CI image) and run
/// `f` with its port. The process is killed afterwards.
pub async fn with_tls_server(f : async (Int32) -> Unit) -> Unit {
  let dir = @fs.tmpdir(prefix="luna-net-tls-")
  defer @fs.remove(dir, recursive=true, allow_missing=true)
  @fs.write_text("\{dir}/cert.pem", test_cert_pem)
  @fs.write_text("\{dir}/key.pem", test_key_pem)
  @fs.write_text("\{dir}/server.py", tls_server_py)
  let mut last_error = "no python interpreter found"
  for python in ["python3", "python"] {
    let started : Ref[Bool] = Ref(false)
    try {
      @async.with_task_group(group => {
        let (r, w) = @process.read_from_process()
        defer r.close()
        let _ = @process.spawn(
          group,
          python,
          ["\{dir}/server.py", "\{dir}/cert.pem", "\{dir}/key.pem"],
          stdout=Shared(w),
          cancel_handler=@process.hard_cancel(),
          no_wait=true,
        )
        w.close()
        let line = @async.with_timeout(15000, () => r.text.read_until("\n"))
        let port = match line {
          Some(l) => parse_port_line(l)
          None => -1
        }
        if port <= 0 {
          fail("TLS test server printed no port")
        }
        started.val = true
        f(port)
        group.return_immediately()
      })
      return
    } catch {
      e => {
        if started.val {
          raise e
        }
        last_error = "\{python}: \{e}"
      }
    }
  }
  fail("cannot start the TLS test server: \{last_error}")
}

///|
fn parse_port_line(l : String) -> Int32 {
  let mut n = 0
  let mut seen = false
  for c in l {
    if c >= '0' && c <= '9' {
      n = n * 10 + (c.to_int() - 48)
      seen = true
    } else if seen {
      break
    }
  }
  if seen {
    n
  } else {
    -1
  }
}

///|
/// A TLS server with a self-signed certificate must be refused: the handshake
/// fails on certificate validation, reported as `HttpError::Tls`, and no
/// response is ever delivered.
pub async fn[C : @net.HttpClient] scenario_tls_self_signed_rejected(
  client : C,
) -> Unit {
  with_tls_server(port => {
    for host in ["127.0.0.1", "localhost"] {
      let r = try_send(
        client,
        @net.HttpRequest::new(Get, "https://\{host}:\{port}/", timeout_ms=15000),
      )
      match expect_err(r, "self-signed \{host}") {
        Tls(_) => ()
        e => fail("self-signed cert at \{host}: expected Tls, got \{e}")
      }
    }
  })
}

///|
/// Real TLS: connect to a public HTTPS site whose certificate chains to the
/// system trust store. Needs outbound network access; retried a few times so a
/// transient DNS or connection hiccup does not fail the suite, while a
/// certificate or handshake failure (`Tls`) fails immediately.
pub async fn[C : @net.HttpClient] scenario_real_https(client : C) -> Unit {
  let mut last = "never tried"
  for attempt in 0..<4 {
    if attempt > 0 {
      @async.sleep(1500)
    }
    for url in ["https://example.com/", "https://www.iana.org/"] {
      let r = try_send(
        client,
        @net.HttpRequest::new(Get, url, timeout_ms=20000),
      )
      match r {
        Done(resp) => {
          assert_eq(resp.status, 200)
          assert_eq(resp.url, url)
          assert_true(resp.body.length() > 100)
          assert_true(
            resp.text().contains("<html") ||
            resp.text().contains("<!doctype") ||
            resp.text().contains("<!DOCTYPE"),
          )
          return
        }
        Failed(Tls(m)) => fail("TLS failure talking to \{url}: \{m}")
        Failed(e) => last = "\{url}: \{e}"
      }
    }
  }
  fail("no public HTTPS site reachable (\{last})")
}
