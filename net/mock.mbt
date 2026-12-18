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
  /// Scripted streaming routes; consulted after the plain `routes`.
  streams : Array[
    (HttpMethod?, String, (HttpRequest) -> MockStream raise HttpError),
  ]
}

///|
/// One step of a scripted stream.
pub(all) enum MockStep {
  /// Deliver these bytes as one chunk.
  Chunk(Bytes)
  /// The connection fails here with this error (a mid-stream failure).
  Fail(HttpError)
}

///|
/// A scripted streaming response: the head, then the steps in order. After the
/// last step the stream ends normally.
pub(all) struct MockStream {
  status : Int32
  headers : Array[(String, String)]
  steps : Array[MockStep]
}

///|
pub fn MockStream::new(
  status~ : Int32 = 200,
  headers~ : Array[(String, String)] = [],
  steps~ : Array[MockStep] = [],
) -> MockStream {
  { status, headers, steps, }
}

///|
pub fn MockHttpClient::new() -> MockHttpClient {
  { routes: [], log: [], streams: [], }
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
/// Answer `url` with a scripted stream computed from the request.
pub fn MockHttpClient::route_stream(
  self : MockHttpClient,
  url : String,
  handler : (HttpRequest) -> MockStream raise HttpError,
  only~ : HttpMethod? = None,
) -> MockHttpClient {
  let key = Url::parse(url).to_string() catch { _ => url }
  self.streams.push((only, key, handler))
  self
}

///|
/// Answer `url` with a `200` stream of `chunks`, delivered one by one.
/// Use `route_stream` for other statuses, mid-stream failures or per-request
/// scripts.
pub fn MockHttpClient::on_stream(
  self : MockHttpClient,
  url : String,
  chunks : Array[Bytes],
  status~ : Int32 = 200,
  headers~ : Array[(String, String)] = [],
  only~ : HttpMethod? = None,
) -> MockHttpClient {
  let steps = chunks.map(c => MockStep::Chunk(c))
  self.route_stream(url, _ => { status, headers, steps, }, only~)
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
  for r in self.streams {
    let method_ok = match r.0 {
      None => true
      Some(m) => m == req.method
    }
    if method_ok && r.1 == key {
      let s = (r.2)(req)
      let sb = Bytes::from_array( // concatenate the chunks of a scripted stream for a buffered caller
        {
          let all : Array[Byte] = []
          for step in s.steps {
            match step {
              Chunk(c) =>
                for b in c {
                  all.push(b)
                }
              Fail(e) => raise e
            }
          }
          all
        },
      )
      return HttpResponse::new(s.status, url=key, headers=s.headers, body=sb)
    }
  }
  raise Network("mock: no route for \{req.method.name()} \{key}")
}

///|
/// Streams a scripted route chunk by chunk (a plain route is delivered as its
/// head plus one chunk). Honours `cancel` before the head and before every
/// step, and `max_bytes`.
pub impl StreamingHttpClient for MockHttpClient with fn execute_stream(
  self,
  req,
  cancel,
  max_bytes,
  on_event,
) {
  if cancel.is_cancelled() {
    raise Cancelled
  }
  self.log.push(req)
  let url = Url::parse(req.url)
  let key = url.to_string()
  let mut script : MockStream? = None
  for r in self.routes {
    let method_ok = match r.0 {
      None => true
      Some(m) => m == req.method
    }
    if script is None && method_ok && r.1 == key {
      let resp = (r.2)(req)
      let steps = if resp.body.length() > 0 {
        [MockStep::Chunk(resp.body)]
      } else {
        []
      }
      script = Some({ status: resp.status, headers: resp.headers, steps, })
    }
  }
  if script is None {
    for r in self.streams {
      let method_ok = match r.0 {
        None => true
        Some(m) => m == req.method
      }
      if script is None && method_ok && r.1 == key {
        script = Some((r.2)(req))
      }
    }
  }
  guard script is Some(s) else {
    raise Network("mock: no route for \{req.method.name()} \{key}")
  }
  let head = {
    status: s.status,
    url: key,
    headers: s.headers,
    content_length: None,
  }
  if !on_event(Headers(head)) {
    return
  }
  let mut total = 0L
  for step in s.steps {
    if cancel.is_cancelled() {
      raise Cancelled
    }
    match step {
      Fail(e) => raise e
      Chunk(c) => {
        total += c.length().to_int64()
        if max_bytes >= 0L && total > max_bytes {
          raise ResponseTooLarge
        }
        if !on_event(Chunk(c)) {
          return
        }
      }
    }
  }
}
