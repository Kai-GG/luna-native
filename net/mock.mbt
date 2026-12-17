///|
/// A scripted `HttpClient` for deterministic, headless tests on every target.
///
/// Register routes with `on` (a canned response) or `route` (a function of the
/// request), then pass the mock to `send` or to code that takes an
/// `HttpClient`. Every hop that reaches the mock is recorded, so a test can
/// assert which method, URL, headers and body the redirect engine produced.
/// A request with no matching route fails with `Network("mock: no route ...")`.
pub struct MockHttpClient {
  routes : Array[
    (HttpMethod?, String, (HttpRequest) -> HttpResponse raise HttpError),
  ]
  log : Array[HttpRequest]
}

///|
pub fn MockHttpClient::new() -> MockHttpClient {
  { routes: [], log: [], }
}

///|
/// Answer `url` (exact match after `Url` normalisation) with `handler`.
/// `only = None` matches any method. Earlier routes win.
pub fn MockHttpClient::route(
  self : MockHttpClient,
  url : String,
  handler : (HttpRequest) -> HttpResponse raise HttpError,
  only~ : HttpMethod? = None,
) -> MockHttpClient {
  let key = Url::parse(url).to_string() catch { _ => url }
  self.routes.push((only, key, handler))
  self
}

///|
/// Answer `url` with a fixed response.
pub fn MockHttpClient::on(
  self : MockHttpClient,
  url : String,
  status : Int32,
  headers~ : Array[(String, String)] = [],
  body~ : Bytes = b"",
  only~ : HttpMethod? = None,
) -> MockHttpClient {
  self.route(url, _ => HttpResponse::new(status, headers~, body~), only~)
}

///|
/// Answer `url` with a `3xx` pointing at `location`.
pub fn MockHttpClient::redirect(
  self : MockHttpClient,
  url : String,
  location : String,
  status~ : Int32 = 302,
  only~ : HttpMethod? = None,
) -> MockHttpClient {
  self.on(url, status, headers=[("Location", location)], only~)
}

///|
/// Every request that reached the mock, oldest first (one per redirect hop).
pub fn MockHttpClient::requests(self : MockHttpClient) -> Array[HttpRequest] {
  self.log.copy()
}

///|
/// The number of requests seen so far.
pub fn MockHttpClient::request_count(self : MockHttpClient) -> Int32 {
  self.log.length()
}

///|
pub impl HttpClient for MockHttpClient with fn execute(self, req, cancel) {
  if cancel.is_cancelled() {
    raise Cancelled
  }
  self.log.push(req)
  let url = Url::parse(req.url)
  let key = url.to_string()
  for r in self.routes {
    let method_ok = match r.0 {
      None => true
      Some(m) => m == req.method
    }
    if method_ok && r.1 == key {
      let resp = (r.2)(req)
      return { ..resp, url: key, }
    }
  }
  raise Network("mock: no route for \{req.method.name()} \{key}")
}
