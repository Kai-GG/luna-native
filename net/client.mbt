///|
/// A backend that performs **one** HTTP exchange.
///
/// Implementations must not follow redirects (a `3xx` is returned as a normal
/// response), must return `4xx`/`5xx` as responses, must honour
/// `timeout_ms` and `max_response_bytes`, and must abort promptly when the
/// awaiting task or the token is cancelled. Redirect policy lives in `send`,
/// so every backend (and the mock) behaves identically.
pub(open) trait HttpClient {
  async fn execute(Self, HttpRequest, CancelToken) -> HttpResponse raise HttpError
}

///|
fn is_redirect_status(status : Int32) -> Bool {
  status == 301 ||
  status == 302 ||
  status == 303 ||
  status == 307 ||
  status == 308
}

///|
/// Headers that must never follow a request to another origin.
fn is_sensitive_header(name : String) -> Bool {
  let n = name.to_lower()
  n == "authorization" || n == "cookie" || n == "proxy-authorization"
}

///|
/// Headers that describe a body, dropped when a redirect turns the request
/// into a body-less `GET`.
fn is_body_header(name : String) -> Bool {
  let n = name.to_lower()
  n == "content-type" ||
  n == "content-length" ||
  n == "content-encoding" ||
  n == "content-language" ||
  n == "content-location" ||
  n == "transfer-encoding"
}

///|
fn is_token_char(c : Char) -> Bool {
  (c >= 'a' && c <= 'z') ||
  (c >= 'A' && c <= 'Z') ||
  (c >= '0' && c <= '9') ||
  "!#$%&'*+-.^_`|~".contains_char(c)
}

///|
/// Reject header names that are not RFC 9110 tokens and values containing
/// CR, LF or NUL (request splitting).
fn validate_request(req : HttpRequest) -> Unit raise HttpError {
  for h in req.headers {
    if h.0.length() == 0 {
      raise Network("invalid header: empty name")
    }
    for c in h.0 {
      if !is_token_char(c) {
        raise Network("invalid header name: \{h.0}")
      }
    }
    for c in h.1 {
      if c == '\r' || c == '\n' || c == '\u{0}' {
        raise Network("invalid header value for \{h.0}")
      }
    }
  }
  let m = req.method.name()
  if m.length() == 0 {
    raise Network("invalid method")
  }
  for c in m {
    if !is_token_char(c) {
      raise Network("invalid method: \{m}")
    }
  }
}

///|
/// The next hop after `resp`, or `None` when `resp` is final.
///
/// - `303` becomes `GET` (a `HEAD` stays `HEAD`) without a body; `301`/`302`
///   do the same for `POST` (the de-facto browser behaviour); `307`/`308`
///   keep method and body.
/// - When scheme, host or port change, `Authorization`, `Cookie` and
///   `Proxy-Authorization` are removed from the request for good: every
///   later hop of this chain inherits the stripped headers, even if it
///   returns to the original origin.
fn next_hop(
  req : HttpRequest,
  current : Url,
  resp : HttpResponse,
) -> HttpRequest? raise HttpError {
  if !is_redirect_status(resp.status) {
    return None
  }
  guard resp.header("location") is Some(location) else { return None }
  let target = current.resolve(location)
  let mut verb = req.method
  let mut body = req.body
  let mut headers = req.headers
  let to_get = match resp.status {
    303 => verb != Head
    301 | 302 => verb == Post
    _ => false
  }
  if to_get {
    verb = Get
    body = None
    headers = headers.filter(h => !is_body_header(h.0))
  }
  if !target.same_origin(current) {
    headers = headers.filter(h => !is_sensitive_header(h.0))
  }
  Some({ ..req, method: verb, url: target.to_string(), headers, body, })
}

///|
/// Perform `req` with `client` and apply the redirect policy.
///
/// This is the one place redirects are followed (`301`, `302`, `303`, `307`,
/// `308` with a `Location`), so Linux, macOS, Windows and the mock behave the
/// same. Relative `Location`s are resolved against the current URL; only
/// `http`/`https` targets are accepted (`UnsupportedScheme` otherwise);
/// `Follow(n)` raises `TooManyRedirects` on the (n+1)th redirect.
///
/// `timeout_ms` and `max_response_bytes` apply to every hop. `4xx`/`5xx`
/// answers are returned as responses. The returned `HttpResponse::url` is the
/// final URL.
pub async fn[C : HttpClient] send(
  client : C,
  req : HttpRequest,
  cancel~ : CancelToken = CancelToken::new(),
) -> HttpResponse raise HttpError {
  validate_request(req)
  let max_hops = match req.redirect {
    Follow(n) => if n < 0 { 0 } else { n }
    Manual => 0
  }
  let limit = if req.max_response_bytes < 0 {
    0
  } else {
    req.max_response_bytes
  }
  let mut cur = req
  let mut hops = 0
  while true {
    if cancel.is_cancelled() {
      raise Cancelled
    }
    let url = Url::parse(cur.url)
    let hop = { ..cur, url: url.to_string(), max_response_bytes: limit, }
    let resp = client.execute(hop, cancel)
    if resp.body.length() > limit {
      raise ResponseTooLarge
    }
    let resp = { ..resp, url: url.to_string(), }
    if req.redirect == Manual {
      return resp
    }
    match next_hop(hop, url, resp) {
      None => return resp
      Some(next) => {
        hops += 1
        if hops > max_hops {
          raise TooManyRedirects
        }
        cur = next
      }
    }
  }
  raise Network("unreachable")
}
