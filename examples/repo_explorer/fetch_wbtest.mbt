///|
/// The bytes of an ASCII-only fixture body.
fn ascii(s : String) -> Bytes {
  let out : Array[Byte] = []
  for c in s {
    out.push(c.to_int().to_byte())
  }
  Bytes::from_array(out)
}

///|
fn ev_name(ev : FetchEvent) -> String {
  match ev {
    Repo(i) => "repo:\{i.full_name}"
    Issues(l) => "issues:\{l.length()}"
    Avatar(b) => "avatar:\{b.length()}"
    AvatarFailed(why) => "avatar-failed:\{why}"
    Failed(e) => "failed:\{e.message()}"
    Finished => "finished"
  }
}

///|
const BASE : String = "https://api.test"

///|
fn test_cfg(token : String?) -> Config {
  { api_base: BASE, token, data_dir: "/unused", }
}

///|
fn routes_ok(mock : @net.MockHttpClient) -> @net.MockHttpClient {
  mock
  .on(
    "\{BASE}/repos/o/n",
    200,
    body=ascii(fixture_repo_json("https://cdn.test", "o/n")),
  )
  .on("https://cdn.test/avatars/o.png", 200, body=fixture_avatar_png)
  .on(
    "\{BASE}/repos/o/n/issues?state=open&per_page=10&sort=created&direction=desc",
    200,
    body=ascii(fixture_issues_json("open", 10)),
  )
}

///|
async fn run_fetch(
  mock : @net.MockHttpClient,
  cfg : Config,
  repo_ref : String,
  cancel~ : @net.CancelToken = @net.CancelToken::new(),
) -> Array[String] {
  let out : Array[String] = []
  fetch_repo(mock, cfg, repo_ref, "open", 10, cancel, fn(ev) {
    out.push(ev_name(ev))
  })
  out
}

///|
async test "fetch: repository, avatar and issues arrive in order" {
  let mock = routes_ok(@net.MockHttpClient::new())
  let evs = run_fetch(mock, test_cfg(None), "o/n")
  assert_eq(evs, ["repo:o/n", "avatar:79", "issues:4", "finished"])
  assert_eq(mock.request_count(), 3)
  let first = mock.requests()[0]
  assert_eq(first.header("accept"), Some("application/vnd.github+json"))
  assert_eq(first.header("user-agent"), Some("luna-repo-explorer"))
  assert_true(first.header("authorization") is None)
}

///|
async test "fetch: the token goes to the API origin only, never to the avatar host" {
  let mock = routes_ok(@net.MockHttpClient::new())
  let evs = run_fetch(mock, test_cfg(Some("sekret")), "o/n")
  assert_eq(evs[evs.length() - 1], "finished")
  let reqs = mock.requests()
  assert_eq(reqs[0].header("authorization"), Some("Bearer sekret"))
  assert_true(reqs[1].header("authorization") is None)
  assert_true(reqs[2].header("authorization") is Some("Bearer sekret"))
}

///|
async test "fetch: 404, 403 rate limit, 500 and an HTML body each end with one error" {
  let notfound = @net.MockHttpClient::new().on(
    "\{BASE}/repos/x/y",
    404,
    body=b"{}",
  )
  assert_eq(run_fetch(notfound, test_cfg(None), "x/y").length(), 1)
  assert_true(
    run_fetch(notfound, test_cfg(None), "x/y")[0].contains("not found"),
  )
  let limited = @net.MockHttpClient::new().on(
    "\{BASE}/repos/x/y",
    403,
    headers=[
      ("X-RateLimit-Remaining", "0"),
      ("X-RateLimit-Reset", "1893456000"),
    ],
    body=b"{\"message\":\"API rate limit exceeded\"}",
  )
  let r = run_fetch(limited, test_cfg(None), "x/y")
  assert_eq(r.length(), 1)
  assert_true(r[0].contains("rate limit") && r[0].contains("1893456000"))
  let broken = @net.MockHttpClient::new().on("\{BASE}/repos/x/y", 500)
  assert_true(run_fetch(broken, test_cfg(None), "x/y")[0].contains("HTTP 500"))
  let html = @net.MockHttpClient::new().on(
    "\{BASE}/repos/x/y",
    200,
    body=b"<html>",
  )
  assert_true(
    run_fetch(html, test_cfg(None), "x/y")[0].contains("Unexpected response"),
  )
  // no route at all: the mock raises a network error
  let offline = @net.MockHttpClient::new()
  assert_true(
    run_fetch(offline, test_cfg(None), "x/y")[0].contains("Network error"),
  )
}

///|
async test "fetch: a failing avatar only keeps the placeholder; issues still load" {
  let mock = @net.MockHttpClient::new()
    .on(
      "\{BASE}/repos/o/n",
      200,
      body=ascii(fixture_repo_json("https://cdn.test", "o/n")),
    )
    .on("https://cdn.test/avatars/o.png", 404)
    .on(
      "\{BASE}/repos/o/n/issues?state=open&per_page=10&sort=created&direction=desc",
      200,
      body=b"[]",
    )
  let evs = run_fetch(mock, test_cfg(None), "o/n")
  assert_eq(evs, ["repo:o/n", "avatar-failed:HTTP 404", "issues:0", "finished"])
  // the avatar host being unreachable is the same
  let mock2 = @net.MockHttpClient::new()
    .on(
      "\{BASE}/repos/o/n",
      200,
      body=ascii(fixture_repo_json("https://cdn.test", "o/n")),
    )
    .on(
      "\{BASE}/repos/o/n/issues?state=open&per_page=10&sort=created&direction=desc",
      200,
      body=b"[]",
    )
  let evs2 = run_fetch(mock2, test_cfg(None), "o/n")
  assert_eq(evs2[1].has_prefix("avatar-failed:"), true)
  assert_eq(evs2[evs2.length() - 1], "finished")
}

///|
async test "fetch: a cancelled token ends the fetch silently, before or during" {
  // before: nothing is sent
  let mock = routes_ok(@net.MockHttpClient::new())
  let token = @net.CancelToken::new()
  token.cancel()
  assert_eq(run_fetch(mock, test_cfg(None), "o/n", cancel=token), [])
  assert_eq(mock.request_count(), 0)
  // during: the avatar request cancels the token; no avatar, no issues, no
  // "finished", no error
  let token2 = @net.CancelToken::new()
  let mock2 = @net.MockHttpClient::new()
    .on(
      "\{BASE}/repos/o/n",
      200,
      body=ascii(fixture_repo_json("https://cdn.test", "o/n")),
    )
    .route("https://cdn.test/avatars/o.png", _ => {
      token2.cancel()
      raise @net.HttpError::Cancelled
    })
  let evs = run_fetch(mock2, test_cfg(None), "o/n", cancel=token2)
  assert_eq(evs, ["repo:o/n"])
}

///|
test "request URLs: the API root, the issue query and token handling" {
  let cfg = test_cfg(None)
  assert_eq(repo_url(cfg, "o/n"), "https://api.test/repos/o/n")
  assert_eq(
    issues_url(cfg, "o/n", "closed", 5),
    "https://api.test/repos/o/n/issues?state=closed&per_page=5&sort=created&direction=desc",
  )
}
