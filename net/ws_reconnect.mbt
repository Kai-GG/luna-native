///|
/// A small deterministic pseudo-random source for jitter (xorshift32), so the
/// backoff schedule is reproducible in tests: `Rng::new(seed)`.
pub struct JitterRng {
  priv mut state : UInt32
}

///|
pub fn JitterRng::new(seed : UInt32) -> JitterRng {
  { state: if seed == 0U { 0x9E3779B9U } else { seed }, }
}

///|
/// The next value in `[0, 1)`.
pub fn JitterRng::next_unit(self : JitterRng) -> Double {
  let mut x = self.state
  x = x ^ (x << 13)
  x = x ^ (x >> 17)
  x = x ^ (x << 5)
  self.state = x
  (x >> 8).to_double() / 16777216.0
}

///|
/// Exponential backoff with jitter: the delay before retry `n` (0-based) is
/// `initial_ms * factor^n`, capped at `max_ms`, then reduced by a random
/// fraction of up to `jitter` (`0` = exact, `0.5` = between half and the full
/// delay, `1` = anywhere from zero up to the full delay).
pub(all) struct Backoff {
  initial_ms : Int32
  max_ms : Int32
  factor : Double
  jitter : Double
  /// Consecutive failed attempts before giving up; `<= 0` never gives up.
  max_attempts : Int32
}

///|
pub fn Backoff::new(
  initial_ms~ : Int32 = 500,
  max_ms~ : Int32 = 30000,
  factor~ : Double = 2.0,
  jitter~ : Double = 0.5,
  max_attempts~ : Int32 = 0,
) -> Backoff {
  { initial_ms, max_ms, factor, jitter, max_attempts, }
}

///|
/// The delay in milliseconds before retry `attempt` (0 = first retry); `unit`
/// is a random value in `[0, 1)` (use `JitterRng::next_unit`). Pure.
pub fn Backoff::delay_ms(
  self : Backoff,
  attempt : Int32,
  unit : Double,
) -> Int32 {
  let mut d = self.initial_ms.to_double()
  let cap = self.max_ms.to_double()
  let mut i = 0
  while i < attempt && d < cap {
    d = d * self.factor
    i += 1
  }
  if d > cap {
    d = cap
  }
  let j = if self.jitter < 0.0 {
    0.0
  } else if self.jitter > 1.0 {
    1.0
  } else {
    self.jitter
  }
  let u = if unit < 0.0 { 0.0 } else if unit >= 1.0 { 0.999999 } else { unit }
  let r = d * (1.0 - j * u)
  let ms = r.to_int()
  if ms < 0 {
    0
  } else {
    ms
  }
}

///|
/// Sleep `ms` milliseconds, waking early (returning `false`) when `cancel`
/// fires. Sleeps in slices of at most 20 ms, so a cancel is noticed promptly
/// on every target.
pub async fn sleep_unless_cancelled(
  ms : Int32,
  cancel : CancelToken,
) -> Bool noraise {
  let mut left = ms
  while left > 0 {
    if cancel.is_cancelled() {
      return false
    }
    let slice = if left < 20 { left } else { 20 }
    @async.sleep(slice)
    left -= slice
  }
  !cancel.is_cancelled()
}

///|
/// Should a failed connect be retried? Transport failures, timeouts and
/// server-side errors (5xx, 408, 429) are; a bad URL, a TLS rejection, a
/// refused upgrade (other 4xx), a cancellation and unsupported operations
/// are not (retrying cannot fix them).
pub fn is_retryable_ws_error(e : WsError) -> Bool {
  match e {
    Network(_) | Timeout | QueueFull => true
    HandshakeFailed(s, _) => s >= 500 || s == 408 || s == 429
    _ => false
  }
}

///|
/// Keep a WebSocket connected: connect, deliver events until the connection
/// ends, then wait (backoff with jitter) and connect again, until the token
/// is cancelled, `max_attempts` consecutive failures happened, a non-retryable
/// error occurs or (with `reconnect_on_clean = false`) the server closes
/// cleanly.
///
/// `on_event(ws, ev)` sees every event of every connection (`Open` again after
/// each reconnect); use `ws` to send. Raising from it stops the loop and
/// disposes the connection. `options.cancel` is the stop switch: cancelling it
/// aborts the open connection, interrupts a backoff sleep and ends the loop
/// with `Cancelled`. A successful `Open` resets the attempt counter. Each
/// attempt calls `make_options` (default: `options`) so tokens in headers can
/// be refreshed. `on_retry(attempt, delay_ms, error)` is told before each wait.
pub async fn[C : WebSocketClient] reconnecting(
  client : C,
  url : String,
  on_event : async (WebSocket, WsEvent) -> Unit raise WsError,
  options~ : WsOptions = WsOptions::new(),
  make_options~ : (Int32) -> WsOptions = _ => options,
  backoff~ : Backoff = Backoff::new(),
  rng~ : JitterRng = JitterRng::new(0x1234567U),
  reconnect_on_clean~ : Bool = true,
  retry_if~ : (WsError) -> Bool = is_retryable_ws_error,
  on_retry~ : (Int32, Int32, WsError) -> Unit = (_, _, _) => (),
) -> Unit raise WsError {
  let cancel = options.cancel
  let mut failures = 0
  let mut round = 0
  while true {
    if cancel.is_cancelled() {
      raise Cancelled
    }
    let opts = { ..make_options(round), cancel, }
    round += 1
    let mut last : WsError = Network("connection closed")
    let mut clean_stop = false
    let connected : WebSocket? = Some(
      websocket_connect(client, url, options=opts),
    ) catch {
      e => {
        if !retry_if(e) {
          raise e
        }
        last = e
        None
      }
    }
    if connected is Some(ws) {
      defer ws.dispose()
      while ws.next_event() is Some(ev) {
        match ev {
          Open(_) => failures = 0
          Error(e) => last = e
          Closed(code, _, clean) =>
            if clean && !reconnect_on_clean && (code == 1000 || code == 1001) {
              clean_stop = true
            }
          _ => ()
        }
        on_event(ws, ev)
      }
    }
    if clean_stop {
      return
    }
    if cancel.is_cancelled() {
      raise Cancelled
    }
    failures += 1
    if backoff.max_attempts > 0 && failures > backoff.max_attempts {
      raise last
    }
    let delay = backoff.delay_ms(failures - 1, rng.next_unit())
    on_retry(failures, delay, last)
    if !sleep_unless_cancelled(delay, cancel) {
      raise Cancelled
    }
  }
}
