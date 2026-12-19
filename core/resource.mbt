///|
/// The reactive state of an asynchronous request driven by a source signal:
/// `value` (the last successful result, kept while a newer request is in
/// flight), `loading` and `error`. They are ordinary signals, so bindings and
/// effects that read them update the UI at fine grain when a request starts,
/// succeeds or fails.
///
/// A resource is created inside an owner and ends with it: when the source
/// changes, or the owner is disposed, the request in flight is cancelled and
/// anything it reports afterwards is ignored. The state machine here is
/// plain MoonBit (native and JS, headless-testable); the native-only
/// `Runtime::create_async_resource` connects it to `moonbitlang/core/async`
/// tasks.
pub struct Resource[T] {
  priv value_sig : Signal[T?]
  priv loading_sig : Signal[Bool]
  priv error_sig : Signal[String?]
  priv trigger : Signal[Int32]
  priv core : ResourceCore
}

///|
priv struct ResourceCore {
  mut generation : Int32
  started : Signal[Int32]
  cancelled : Signal[Int32]
}

///|
/// The handle one request uses to report its outcome. A request that was
/// superseded (the source changed) or cancelled (the owner ended) is "stale":
/// its `resolve` and `reject` do nothing.
pub struct Completer[T] {
  priv resource : Resource[T]
  priv generation : Int32
}

///|
/// Whether this request is still the one the resource waits for.
pub fn[T] Completer::is_current(self : Completer[T]) -> Bool {
  self.resource.core.generation == self.generation
}

///|
/// Report success: `value` is set, `loading` cleared and `error` reset, as
/// one batch. Ignored when the request is stale.
pub fn[T : Eq] Completer::resolve(self : Completer[T], value : T) -> Unit {
  if !self.is_current() {
    return
  }
  let r = self.resource
  r.loading_sig.runtime.batch(fn() {
    r.value_sig.set(Some(value))
    r.error_sig.set(None)
    r.loading_sig.set(false)
  })
}

///|
/// Report failure: `error` is set and `loading` cleared (the previous `value`
/// stays). Ignored when the request is stale.
pub fn[T] Completer::reject(self : Completer[T], message : String) -> Unit {
  if !self.is_current() {
    return
  }
  let r = self.resource
  r.loading_sig.runtime.batch(fn() {
    r.error_sig.set(Some(message))
    r.loading_sig.set(false)
  })
}

///|
/// The last successful value, if any (subscribes the running computation).
pub fn[T] Resource::value(self : Resource[T]) -> T? {
  self.value_sig.get()
}

///|
/// Whether a request is in flight (subscribes the running computation).
pub fn[T] Resource::loading(self : Resource[T]) -> Bool {
  self.loading_sig.get()
}

///|
/// The message of the last failed request, cleared when a new one starts or
/// succeeds (subscribes the running computation).
pub fn[T] Resource::error(self : Resource[T]) -> String? {
  self.error_sig.get()
}

///|
/// Start the request again for the current source value, cancelling the one
/// in flight.
pub fn[T] Resource::refetch(self : Resource[T]) -> Unit {
  self.trigger.update(fn(n) { n + 1 })
}

///|
/// How many requests were started (reactive: subscribes the running
/// computation).
pub fn[T] Resource::started_count(self : Resource[T]) -> Int32 {
  self.core.started.get()
}

///|
/// How many requests were cancelled before they finished (reactive).
pub fn[T] Resource::cancelled_count(self : Resource[T]) -> Int32 {
  self.core.cancelled.get()
}

///|
/// A resource for `source`: whenever the value `source()` returns changes (or
/// `refetch` is called) `start(value, completer)` is called to begin a request,
/// after the previous one was cancelled. `start` returns the function that
/// cancels its request; it is called when the source changes again, when the
/// owner this was created in is disposed, or never if the request already
/// reported. Reads inside `start` are not tracked.
///
/// `loading` is `true` from the moment a request starts until it reports;
/// `value` keeps the previous result meanwhile.
pub fn[S : Eq, T] Runtime::create_resource(
  self : Runtime,
  source : () -> S,
  start : (S, Completer[T]) -> () -> Unit,
) -> Resource[T] {
  let resource : Resource[T] = {
    value_sig: Signal::new(self, None),
    loading_sig: Signal::new(self, false),
    error_sig: Signal::new(self, None),
    trigger: Signal::new(self, 0),
    core: {
      generation: 0,
      started: Signal::new(self, 0),
      cancelled: Signal::new(self, 0),
    },
  }
  // A memo, so a source that recomputes to an equal value starts nothing.
  let current = Memo::new(self, source)
  let _ = Effect::new(self, fn() {
    let s = current.get()
    ignore(resource.trigger.get())
    let core = resource.core
    core.generation = core.generation + 1
    core.started.update(fn(n) { n + 1 })
    let completer : Completer[T] = { resource, generation: core.generation, }
    let cancel = self.untrack(fn() {
      resource.error_sig.set(None)
      resource.loading_sig.set(true)
      start(s, completer)
    })
    self.on_cleanup(fn() {
      if completer.is_current() {
        // Still waiting: this request is abandoned.
        if resource.loading_sig.peek() {
          core.cancelled.update(fn(n) { n + 1 })
        }
        core.generation = core.generation + 1
      }
      cancel()
    })
  })
  resource
}
