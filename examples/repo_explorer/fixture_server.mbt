///|
/// A loopback HTTP server that speaks the part of the GitHub API the Repo
/// Explorer uses, for the end-to-end scripts (`tests/repo_explorer_fixture` runs
/// it) and native tests. Routes:
///
/// - `/repos/{owner}/{name}`          repository JSON, owner avatar at `/avatars/{owner}.png`
/// - `/repos/{owner}/{name}/issues`   issues for `state` and `per_page`
/// - `/avatars/{owner}.png`           the PNG avatar
/// - names with a special owner: `missing/*` answers 404, `limited/*` answers 403
///   with `x-ratelimit-remaining: 0`, `slow/*` takes 20 s to answer the repository
///   (cancel it), `garbage/*` answers 200 with a body that is not JSON
pub struct FixtureServer {
  port : Int32
  hits : Ref[Int32]
  /// Every request target seen, in order.
  log : Ref[Array[String]]
}

///|
pub fn FixtureServer::base_url(self : FixtureServer) -> String {
  "http://127.0.0.1:\{self.port}"
}

///|
pub fn FixtureServer::hits(self : FixtureServer) -> Int32 {
  self.hits.val
}

///|
pub fn FixtureServer::requests(self : FixtureServer) -> Array[String] {
  self.log.val
}

///|
fn query_param(query : String, key : String, fallback : String) -> String {
  for pair in query.split("&") {
    let p = pair.to_owned()
    match p.find("=") {
      Some(i) => if p[:i].to_owned() == key { return p[i + 1:].to_owned() }
      None => ()
    }
  }
  fallback
}

///|
async fn send(
  conn : @http.ServerConnection,
  code : Int32,
  body : Bytes,
  content_type : String,
  extra : Array[(String, String)],
) -> Unit {
  let headers : Map[@http.CaseInsensitiveString, String] = Map([])
  headers[@http.CaseInsensitiveString("Content-Type")] = content_type
  headers[@http.CaseInsensitiveString("Content-Length")] = body
    .length()
    .to_string()
  for h in extra {
    headers[@http.CaseInsensitiveString(h.0)] = h.1
  }
  conn.send_response(code, "OK", extra_headers=headers)
  if body.length() > 0 {
    conn.write(body)
  }
  conn.end_response()
}

///|
async fn serve_fixture(
  srv : FixtureServer,
  req : @http.RequestHeader,
  conn : @http.ServerConnection,
) -> Unit {
  srv.hits.val += 1
  conn.skip_request_body()
  let target = req.path
  srv.log.val.push(target)
  let (path, query) = match target.find("?") {
    Some(i) => (target[:i].to_owned(), target[i + 1:].to_owned())
    None => (target, "")
  }
  let json = "application/json; charset=utf-8"
  if path.has_prefix("/avatars/") {
    send(conn, 200, fixture_avatar_png, "image/png", [])
    return
  }
  if !path.has_prefix("/repos/") {
    send(conn, 404, b"{\"message\":\"Not Found\"}", json, [])
    return
  }
  let rest = path["/repos/".length():].to_owned()
  let parts = rest.split("/").map(fn(s) { s.to_owned() }).collect()
  if parts.length() < 2 {
    send(conn, 404, b"{\"message\":\"Not Found\"}", json, [])
    return
  }
  let repo_ref = parts[0] + "/" + parts[1]
  let want_issues = parts.length() == 3 && parts[2] == "issues"
  if parts[0] == "missing" {
    send(conn, 404, b"{\"message\":\"Not Found\"}", json, [])
  } else if parts[0] == "limited" {
    send(conn, 403, b"{\"message\":\"API rate limit exceeded\"}", json, [
      ("x-ratelimit-remaining", "0"),
      ("x-ratelimit-reset", "1893456000"),
    ])
  } else if parts[0] == "garbage" && !want_issues {
    send(conn, 200, b"<html>not json</html>", "text/html", [])
  } else if want_issues {
    let state = query_param(query, "state", "open")
    let limit = @string.parse_int(query_param(query, "per_page", "30")) catch {
      _ => 30
    }
    send(conn, 200, @utf8.encode(fixture_issues_json(state, limit)), json, [])
  } else if parts.length() == 2 {
    if parts[0] == "slow" {
      @async.sleep(20000)
    }
    send(
      conn,
      200,
      @utf8.encode(fixture_repo_json(srv.base_url(), repo_ref)),
      json,
      [],
    )
  } else {
    send(conn, 404, b"{\"message\":\"Not Found\"}", json, [])
  }
}

///|
/// Start the fixture server on a free loopback port (or `port`) as a background
/// task of `group` and return it; the group's end stops it.
pub async fn start_fixture_server(
  group : @async.TaskGroup,
  port~ : Int32 = 0,
) -> FixtureServer {
  let server = @http.Server(@socket.Addr::parse("127.0.0.1:\{port}"))
  let srv = {
    port: server.local_addr().port.to_int(),
    hits: Ref(0),
    log: Ref([]),
  }
  group.spawn_bg(no_wait=true, async fn() {
    server.run_forever(async fn(req, conn) { serve_fixture(srv, req, conn) })
  })
  srv
}
