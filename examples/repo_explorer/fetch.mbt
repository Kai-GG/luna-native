///|
/// The HTTP side of the Repo Explorer: three requests (repository, avatar,
/// issues) against GitHub's REST API or any server with the same routes.
/// `fetch_repo` is generic over `@net.HttpClient`, so the same code runs on
/// the platform stacks (libcurl, NSURLSession, WinHTTP) in the app and on
/// `MockHttpClient` in tests, on every target.

///|
pub let user_agent : String = "luna-repo-explorer"

///|
/// The request headers for `url`: the GitHub media type and user agent
/// always, the token only when `url` is on the API's own origin (an avatar
/// CDN must not see it).
fn request_headers(cfg : Config, url : String) -> Array[(String, String)] {
  let headers = [
    ("Accept", "application/vnd.github+json"),
    ("User-Agent", user_agent),
    ("X-GitHub-Api-Version", "2022-11-28"),
  ]
  match cfg.token {
    Some(t) => {
      let same = @net.Url::parse(url).same_origin(@net.Url::parse(cfg.api_base)) catch {
        _ => false
      }
      if same {
        headers.push(("Authorization", "Bearer \{t}"))
      }
    }
    None => ()
  }
  headers
}

///|
pub fn repo_url(cfg : Config, repo_ref : String) -> String {
  "\{cfg.api_base}/repos/\{repo_ref}"
}

///|
pub fn issues_url(
  cfg : Config,
  repo_ref : String,
  state : String,
  limit : Int32,
) -> String {
  "\{cfg.api_base}/repos/\{repo_ref}/issues?state=\{state}&per_page=\{limit}&sort=created&direction=desc"
}

///|
fn @net.HttpRequest::with_max_bytes(
  self : @net.HttpRequest,
  n : Int32,
) -> @net.HttpRequest {
  { ..self, max_response_bytes: n, timeout_ms: 20000, }
}

///|
/// Map a non-2xx response to the error the UI shows. GitHub signals its rate
/// limit with 403 (and `x-ratelimit-remaining: 0`) or 429; a plain 403 is
/// also reported as the limit because that is what an unauthenticated client
/// almost always means by it.
pub fn error_of_response(r : @net.HttpResponse) -> FetchError {
  match r.status {
    404 => NotFound
    403 | 429 => {
      let remaining = r.header("x-ratelimit-remaining")
      let reset = r.header("x-ratelimit-reset")
      let retry = r.header("retry-after")
      let detail = if remaining == Some("0") {
        match reset {
          Some(t) => "No requests left (resets at Unix time \{t}). "
          None => "No requests left. "
        }
      } else {
        match retry {
          Some(s) => "Retry after \{s} s. "
          None => ""
        }
      }
      RateLimited(detail)
    }
    n => Status(n)
  }
}

///|
pub fn error_of_http(e : @net.HttpError) -> FetchError {
  match e {
    InvalidUrl => Network("the API address is not a valid http(s) URL")
    UnsupportedScheme => Network("only http and https are supported")
    Network(msg) => Network(msg)
    Tls(msg) => Network("secure connection failed (\{msg})")
    Timeout => Network("the request timed out")
    Cancelled => Network("cancelled")
    TooManyRedirects => Network("too many redirects")
    ResponseTooLarge => Network("the response was too large")
  }
}

///|
fn field_str(o : Map[String, Json], key : String) -> String {
  match o.get(key) {
    Some(String(s)) => s
    _ => ""
  }
}

///|
fn field_int(o : Map[String, Json], key : String) -> Int32 {
  match o.get(key) {
    Some(Number(n, ..)) => n.to_int()
    _ => 0
  }
}

///|
/// Decode the body of `GET /repos/{owner}/{repo}`.
pub fn parse_repo(text : String) -> Result[RepoInfo, String] {
  let json = @json.parse(text) catch { e => return Err("not JSON (\{e})") }
  match json {
    Object(o) => {
      let full_name = field_str(o, "full_name")
      if full_name == "" {
        return Err("the repository has no full_name")
      }
      let owner = match o.get("owner") {
        Some(Object(ow)) => ow
        _ => Map([])
      }
      let license = match o.get("license") {
        Some(Object(l)) => field_str(l, "spdx_id")
        _ => ""
      }
      Ok({
        full_name,
        description: field_str(o, "description"),
        stars: field_int(o, "stargazers_count"),
        forks: field_int(o, "forks_count"),
        open_issues: field_int(o, "open_issues_count"),
        language: field_str(o, "language"),
        license,
        owner: field_str(owner, "login"),
        avatar_url: field_str(owner, "avatar_url"),
        html_url: field_str(o, "html_url"),
      })
    }
    _ => Err("expected a JSON object")
  }
}

///|
/// Decode the body of `GET /repos/{owner}/{repo}/issues`; pull requests (items
/// with a `pull_request` key) are not issues and are dropped.
pub fn parse_issues(text : String) -> Result[Array[Issue], String] {
  let json = @json.parse(text) catch { e => return Err("not JSON (\{e})") }
  match json {
    Array(items) => {
      let out : Array[Issue] = []
      for it in items {
        match it {
          Object(o) =>
            if !o.contains("pull_request") {
              let author = match o.get("user") {
                Some(Object(u)) => field_str(u, "login")
                _ => ""
              }
              let label = match o.get("labels") {
                Some(Array([Object(l), ..])) => field_str(l, "name")
                _ => ""
              }
              out.push({
                number: field_int(o, "number"),
                title: field_str(o, "title"),
                state: field_str(o, "state"),
                comments: field_int(o, "comments"),
                author,
                label,
                created_at: field_str(o, "created_at"),
              })
            }
          _ => ()
        }
      }
      Ok(out)
    }
    _ => Err("expected a JSON array")
  }
}

///|
/// Fetch a repository, its avatar and its issues, reporting each piece to
/// `emit` as it arrives (`FetchEvent`). Cancelling `cancel` aborts whichever
/// request is in flight; the function then returns without another event, so
/// a superseded fetch can never overwrite a newer one. Any other failure ends
/// the fetch with `Failed`.
pub async fn[C : @net.HttpClient] fetch_repo(
  client : C,
  cfg : Config,
  repo_ref : String,
  state : String,
  limit : Int32,
  cancel : @net.CancelToken,
  emit : (FetchEvent) -> Unit,
) -> Unit {
  // repository
  let url = repo_url(cfg, repo_ref)
  let info = match get(client, cfg, url, cancel, 4 * 1024 * 1024) {
    Resp(r) =>
      if r.ok() {
        match parse_repo(r.text()) {
          Ok(i) => i
          Err(e) => {
            emit(Failed(Decode(e)))
            return
          }
        }
      } else {
        emit(Failed(error_of_response(r)))
        return
      }
    Aborted => return
    Failed(e) => {
      emit(Failed(e))
      return
    }
  }
  if cancel.is_cancelled() {
    return
  }
  emit(Repo(info))
  // avatar: a failure here only means the placeholder stays
  if info.avatar_url != "" {
    match get(client, cfg, info.avatar_url, cancel, 2 * 1024 * 1024) {
      Resp(r) =>
        if r.ok() && r.body.length() > 0 {
          emit(Avatar(r.body))
        } else {
          emit(AvatarFailed("HTTP \{r.status}"))
        }
      Aborted => return
      Failed(e) => emit(AvatarFailed(e.message()))
    }
    if cancel.is_cancelled() {
      return
    }
  }
  // issues
  match
    get(
      client,
      cfg,
      issues_url(cfg, repo_ref, state, limit),
      cancel,
      4 * 1024 * 1024,
    ) {
    Resp(r) =>
      if r.ok() {
        match parse_issues(r.text()) {
          Ok(list) => emit(Issues(list))
          Err(e) => {
            emit(Failed(Decode(e)))
            return
          }
        }
      } else {
        emit(Failed(error_of_response(r)))
        return
      }
    Aborted => return
    Failed(e) => {
      emit(Failed(e))
      return
    }
  }
  if !cancel.is_cancelled() {
    emit(Finished)
  }
}

///|
/// One request's outcome as the fetch logic needs it.
priv enum Got {
  Resp(@net.HttpResponse)
  Aborted
  Failed(FetchError)
}

///|
async fn[C : @net.HttpClient] get(
  client : C,
  cfg : Config,
  url : String,
  cancel : @net.CancelToken,
  max_bytes : Int32,
) -> Got {
  Resp(
    @net.send(
      client,
      @net.HttpRequest::get(url, headers=request_headers(cfg, url)).with_max_bytes(
        max_bytes,
      ),
      cancel~,
    ),
  ) catch {
    @net.HttpError::Cancelled => Aborted
    e => Failed(error_of_http(e))
  }
}
