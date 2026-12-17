///|
/// A manual cancellation handle for one or more requests.
///
/// Cancelling the *task* that awaits a request already aborts the request
/// (that is `core/async` structured cancellation). A `CancelToken` is for the
/// other direction: code that is not the awaiting task (a button handler, a
/// timer, another task) decides to abort, and the awaiting call fails with
/// `HttpError::Cancelled`.
pub struct CancelToken {
  mut cancelled : Bool
  mut next_id : Int32
  hooks : Array[(Int32, () -> Unit)]
}

///|
pub fn CancelToken::new() -> CancelToken {
  { cancelled: false, next_id: 0, hooks: [], }
}

///|
pub fn CancelToken::is_cancelled(self : CancelToken) -> Bool {
  self.cancelled
}

///|
/// Cancel. Idempotent; every registered hook runs once, in registration order.
pub fn CancelToken::cancel(self : CancelToken) -> Unit {
  if self.cancelled {
    return
  }
  self.cancelled = true
  let hooks = self.hooks.copy()
  self.hooks.clear()
  for h in hooks {
    (h.1)()
  }
}

///|
/// Run `hook` when the token is cancelled (immediately if it already is).
/// Returns an id for `remove_hook`. Backends use this to abort the in-flight
/// native request; a hook must not block.
pub fn CancelToken::on_cancel(self : CancelToken, hook : () -> Unit) -> Int32 {
  if self.cancelled {
    hook()
    return -1
  }
  let id = self.next_id
  self.next_id += 1
  self.hooks.push((id, hook))
  id
}

///|
/// Forget a hook registered with `on_cancel` (a no-op for an unknown id).
pub fn CancelToken::remove_hook(self : CancelToken, id : Int32) -> Unit {
  let mut i = 0
  while i < self.hooks.length() {
    if self.hooks[i].0 == id {
      ignore(self.hooks.remove(i))
      return
    }
    i += 1
  }
}
