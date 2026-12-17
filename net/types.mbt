///|
/// An HTTP request method. `Custom` carries any other token (for example
/// `"PROPFIND"`); it is sent upper-cased exactly as given.
#derive(Eq, Debug)
pub(all) enum HttpMethod {
  Get
  Post
  Put
  Patch
  Delete
  Head
  Custom(String)
}

///|
/// The method as it goes on the wire.
pub fn HttpMethod::name(self : HttpMethod) -> String {
  match self {
    Get => "GET"
    Post => "POST"
    Put => "PUT"
    Patch => "PATCH"
    Delete => "DELETE"
    Head => "HEAD"
    Custom(m) => m
  }
}

///|
/// Parse a method token. The seven names above map to their constructors
/// (case-insensitively); anything else becomes `Custom`.
pub fn HttpMethod::parse(s : String) -> HttpMethod {
  match s.to_upper() {
    "GET" => Get
    "POST" => Post
    "PUT" => Put
    "PATCH" => Patch
    "DELETE" => Delete
    "HEAD" => Head
    other => Custom(other)
  }
}

///|
/// What to do when the server answers `301`, `302`, `303`, `307` or `308`.
///
/// `Follow(max_hops)` follows at most `max_hops` redirects (the portable
/// engine in `send` does it, never the platform stack) and fails with
/// `TooManyRedirects` after that. `Manual` returns the redirect response
/// itself so the caller can inspect `Location`.
#derive(Eq, Debug)
pub(all) enum RedirectPolicy {
  Follow(Int32)
  Manual
}

///|
/// Default for `HttpRequest::timeout_ms`: 30 seconds (per hop).
pub let default_timeout_ms : Int32 = 30000

///|
/// Default for `HttpRequest::max_response_bytes`: 16 MiB.
pub let default_max_response_bytes : Int32 = 16 * 1024 * 1024

///|
/// Default number of redirects followed.
pub let default_max_redirects : Int32 = 10

///|
/// A request. `timeout_ms` bounds each single hop (connect through the last
/// body byte); `max_response_bytes` bounds the body of each hop so a hostile
/// or broken server cannot exhaust memory.
pub(all) struct HttpRequest {
  method : HttpMethod
  url : String
  headers : Array[(String, String)]
  body : Bytes?
  timeout_ms : Int32
  redirect : RedirectPolicy
  max_response_bytes : Int32
}

///|
pub fn HttpRequest::new(
  method : HttpMethod,
  url : String,
  headers~ : Array[(String, String)] = [],
  body~ : Bytes? = None,
  timeout_ms~ : Int32 = default_timeout_ms,
  redirect~ : RedirectPolicy = Follow(default_max_redirects),
  max_response_bytes~ : Int32 = default_max_response_bytes,
) -> HttpRequest {
  { method, url, headers, body, timeout_ms, redirect, max_response_bytes, }
}

///|
/// `GET url` with the defaults.
pub fn HttpRequest::get(
  url : String,
  headers~ : Array[(String, String)] = [],
) -> HttpRequest {
  HttpRequest::new(Get, url, headers~)
}

///|
/// `POST url` with `body`.
pub fn HttpRequest::post(
  url : String,
  body : Bytes,
  headers~ : Array[(String, String)] = [],
) -> HttpRequest {
  HttpRequest::new(Post, url, headers~, body=Some(body))
}

///|
/// The first header named `name` (ASCII case-insensitive), or `None`.
pub fn HttpRequest::header(self : HttpRequest, name : String) -> String? {
  find_header(self.headers, name)
}

///|
/// A response. Error statuses (`4xx`, `5xx`) are ordinary responses, not
/// `HttpError`s. `url` is the URL that produced it (after any followed
/// redirects). Header names keep the case the server sent.
pub(all) struct HttpResponse {
  status : Int32
  url : String
  headers : Array[(String, String)]
  body : Bytes
}

///|
pub fn HttpResponse::new(
  status : Int32,
  url~ : String = "",
  headers~ : Array[(String, String)] = [],
  body~ : Bytes = b"",
) -> HttpResponse {
  { status, url, headers, body, }
}

///|
/// True for a `2xx` status.
pub fn HttpResponse::ok(self : HttpResponse) -> Bool {
  self.status >= 200 && self.status < 300
}

///|
/// The first header named `name` (ASCII case-insensitive), or `None`.
pub fn HttpResponse::header(self : HttpResponse, name : String) -> String? {
  find_header(self.headers, name)
}

///|
/// Every header named `name` (ASCII case-insensitive), in order.
pub fn HttpResponse::header_values(
  self : HttpResponse,
  name : String,
) -> Array[String] {
  header_values(self.headers, name)
}

///|
/// The body decoded as UTF-8 (invalid sequences become U+FFFD).
pub fn HttpResponse::text(self : HttpResponse) -> String {
  @utf8.decode_lossy(self.body)
}

///|
/// Why a request failed. A server answering with an error status is **not**
/// an error; only transport-level and policy failures are.
#derive(Eq, Debug)
pub(all) suberror HttpError {
  /// The URL could not be parsed (or a header was malformed).
  InvalidUrl
  /// Only `http` and `https` are supported.
  UnsupportedScheme
  /// DNS, connect, reset, proxy and other transport failures.
  Network(String)
  /// Handshake or certificate failures (untrusted, expired, wrong host).
  Tls(String)
  Timeout
  /// The task or `CancelToken` was cancelled.
  Cancelled
  TooManyRedirects
  /// The body exceeded `max_response_bytes`.
  ResponseTooLarge
}

///|
pub impl Show for HttpError with fn output(self, logger) {
  logger.write_string(
    match self {
      InvalidUrl => "InvalidUrl"
      UnsupportedScheme => "UnsupportedScheme"
      Network(m) => "Network(\{m})"
      Tls(m) => "Tls(\{m})"
      Timeout => "Timeout"
      Cancelled => "Cancelled"
      TooManyRedirects => "TooManyRedirects"
      ResponseTooLarge => "ResponseTooLarge"
    },
  )
}

///|
/// ASCII-lowercase, which is what header names compare by.
fn lower_ascii(s : String) -> String {
  s.to_lower()
}

///|
fn find_header(headers : Array[(String, String)], name : String) -> String? {
  let want = lower_ascii(name)
  for h in headers {
    if lower_ascii(h.0) == want {
      return Some(h.1)
    }
  }
  None
}

///|
fn header_values(
  headers : Array[(String, String)],
  name : String,
) -> Array[String] {
  let want = lower_ascii(name)
  let out = []
  for h in headers {
    if lower_ascii(h.0) == want {
      out.push(h.1)
    }
  }
  out
}
