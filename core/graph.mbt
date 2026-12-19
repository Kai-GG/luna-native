///|
/// A Solid-style fine-grained reactive dependency graph, pure MoonBit, single
/// threaded and without any dependency (it compiles and is tested on native
/// and JS, headless).
///
/// - `Signal[T]`: a source. `get()` subscribes the running computation.
/// - `Memo[T]`: a lazily evaluated derived value that is itself a source.
/// - `Effect` / render effect: a side effect that re-runs when a source it read
///   changed.
/// - `Owner`: a reactive scope. Computations and `create_root` scopes own the
///   computations, scopes and `on_cleanup` callbacks created while they run;
///   re-running or disposing an owner disposes all of that first, so nothing
///   stale stays subscribed.
///
/// Propagation is the usual three-colour scheme: a write marks its direct
/// observers `Dirty` and everything downstream `Check`; effects are queued once;
/// a `Check` node first brings its memo sources up to date (a memo whose value
/// did not change does not dirty its observers) and re-runs only if one of them
/// really changed. A diamond `A -> B, C -> D` therefore evaluates `D` at most
/// once per update, and never sees `B` and `C` out of step (no glitches).
let state_clean : Int32 = 0

///|
let state_check : Int32 = 1

///|
let state_dirty : Int32 = 2

///|
/// An effect that re-runs more than this many times inside one flush is
/// assumed to be in a cycle (it keeps writing a source it reads); it is
/// stopped, an error is recorded in `Runtime::reactive_errors` and the flush
/// carries on.
let max_effect_runs_per_flush : Int32 = 100

///|
#derive(Eq)
priv enum NodeKind {
  Scope
  MemoNode
  RenderNode
  EffectNode
  ViewNode
}

///|
/// What an observer subscribes to: the observer list of a signal or memo.
priv struct Source {
  observers : Array[Owner]
  observer_slots : Array[Int32]
  /// The memo that computes this source, `None` for a signal.
  mut memo : Owner?
}

///|
fn Source::new() -> Source {
  { observers: [], observer_slots: [], memo: None, }
}

///|
/// A reactive scope: the owner of computations and cleanup callbacks. Every
/// memo and effect is an `Owner` of the computations created inside it.
pub struct Owner {
  priv rt : Runtime
  priv kind : NodeKind
  priv mut disposed : Bool
  priv mut parent : Owner?
  priv children : Array[Owner]
  priv cleanups : Array[() -> Unit]
  priv mut state : Int32
  priv mut running : Bool
  priv mut run : (() -> Bool)?
  priv sources : Array[Source]
  priv slots : Array[Int32]
  priv source : Source
  priv mut flush_epoch : Int32
  priv mut flush_runs : Int32
}

///|
priv struct ReactiveState {
  mut observer : Owner?
  mut owner : Owner?
  mut batch_depth : Int32
  mut flushing : Bool
  /// When set (a `Session` is running) effects are not flushed at the end of
  /// a write but by the session, before it commits; see `Session::flush`.
  mut deferred : Bool
  render_queue : Array[Owner]
  mut render_head : Int32
  effect_queue : Array[Owner]
  mut effect_head : Int32
  errors : Array[String]
  mut epoch : Int32
  mut view_node : Owner?
  mut view_stale : Bool
  ui : @hashmap.HashMap[Int32, NodeOverride]
  /// `on_click` & co, by element ID (see `interaction.mbt`).
  handlers : @hashmap.HashMap[Int32, NodeHandlers]
  mut drop_handler : ((Int32, Array[String]) -> Unit)?
  /// `on_tray_activate` handler (v9).
  mut tray_handler : (() -> Unit)?
  /// `on_window_file_drop` handlers by window ID.
  window_drops : @hashmap.HashMap[Int32, (Array[String]) -> Unit]
  /// `on_frame` watchers by element ID (see `interaction.mbt`).
  frame_watch : @hashmap.HashMap[Int32, FrameWatch]
  /// Elements with a non-zero pointer state, so a vanished node can be reset.
  pointer_ids : @hashset.HashSet[Int32]
  ui_dirty : Array[Int32]
  ui_dirty_set : @hashset.HashSet[Int32]
  mut next_id : Int32
  mut theme_signal : Signal[Theme]?
  /// `on_key` bindings by scope element ID (see `focus.mbt`).
  key_scopes : @hashmap.HashMap[Int32, Array[KeyBinding]]
  /// `on_window_key` bindings by window ID.
  window_keys : @hashmap.HashMap[Int32, Array[KeyBinding]]
  /// `set_timeout` callbacks by timer tag.
  timers : @hashmap.HashMap[Int32, () -> Unit]
  mut next_timer : Int32
  /// Modals and popovers bound with `bind_modal` / `bind_popover`, and the
  /// tooltips (floating, hover-driven) bound with `bind_tooltip`.
  overlays : Array[OverlayReg]
  mut overlay_seq : Int32
  /// `on_window_geometry` handlers by window ID.
  geometry : @hashmap.HashMap[Int32, (WindowBounds) -> Unit]
  /// `scroll_to_index` entry points of the lists bound with
  /// `bind_virtual_list_var`, by scroll container ID.
  list_scrollers : @hashmap.HashMap[Int32, (Int32, ScrollAlign) -> Unit]
}

///|
fn ReactiveState::new() -> ReactiveState {
  {
    observer: None,
    owner: None,
    batch_depth: 0,
    flushing: false,
    deferred: false,
    render_queue: [],
    render_head: 0,
    effect_queue: [],
    effect_head: 0,
    errors: [],
    epoch: 0,
    view_node: None,
    view_stale: false,
    ui: @hashmap.HashMap([]),
    handlers: @hashmap.HashMap([]),
    drop_handler: None,
    tray_handler: None,
    window_drops: @hashmap.HashMap([]),
    frame_watch: @hashmap.HashMap([]),
    pointer_ids: @hashset.HashSet([]),
    ui_dirty: [],
    ui_dirty_set: @hashset.HashSet([]),
    next_id: first_dynamic_id,
    theme_signal: None,
    key_scopes: @hashmap.HashMap([]),
    window_keys: @hashmap.HashMap([]),
    timers: @hashmap.HashMap([]),
    next_timer: 1,
    overlays: [],
    overlay_seq: 0,
    geometry: @hashmap.HashMap([]),
    list_scrollers: @hashmap.HashMap([]),
  }
}

///|
/// Element IDs handed out by `Runtime::new_id` start here, far above the IDs
/// an application picks by hand.
pub let first_dynamic_id : Int32 = 1073741824

///|
fn Owner::make(rt : Runtime, kind : NodeKind, parent : Owner?) -> Owner {
  let o : Owner = {
    rt,
    kind,
    disposed: false,
    parent,
    children: [],
    cleanups: [],
    state: state_clean,
    running: false,
    run: None,
    sources: [],
    slots: [],
    source: Source::new(),
    flush_epoch: 0,
    flush_runs: 0,
  }
  match parent {
    Some(p) => p.children.push(o)
    None => ()
  }
  o
}

///|
fn Runtime::record_error(self : Runtime, message : String) -> Unit {
  if self.reactive.errors.length() < 100 {
    self.reactive.errors.push(message)
  }
}

///|
/// Problems the graph survived instead of crashing: a cyclic memo read
/// (the read returned the memo's previous value) or an effect that kept
/// re-triggering itself (it was stopped after
/// `max_effect_runs_per_flush` runs). Empty in a healthy app.
pub fn Runtime::reactive_errors(self : Runtime) -> Array[String] {
  self.reactive.errors.copy()
}

///|
pub fn Runtime::clear_reactive_errors(self : Runtime) -> Unit {
  self.reactive.errors.clear()
}

///|
fn Runtime::subscribe(self : Runtime, source : Source) -> Unit {
  match self.reactive.observer {
    Some(o) =>
      if !o.disposed {
        match source.memo {
          Some(m) if physical_equal(m, o) => ()
          _ => {
            source.observers.push(o)
            source.observer_slots.push(o.sources.length())
            o.slots.push(source.observers.length() - 1)
            o.sources.push(source)
          }
        }
      }
    None => ()
  }
}

///|
fn Owner::unsubscribe_all(self : Owner) -> Unit {
  for j = self.sources.length() - 1; j >= 0; j = j - 1 {
    let src = self.sources[j]
    let k = self.slots[j]
    let last_o = src.observers.pop().unwrap()
    let last_slot = src.observer_slots.pop().unwrap()
    if k < src.observers.length() {
      src.observers[k] = last_o
      src.observer_slots[k] = last_slot
      last_o.slots[last_slot] = k
    }
  }
  self.sources.clear()
  self.slots.clear()
}

///|
fn Owner::stale(self : Owner, level : Int32) -> Unit {
  if self.disposed || self.state >= level {
    return
  }
  let was_clean = self.state == state_clean
  self.state = level
  match self.kind {
    RenderNode | ViewNode => if was_clean { self.rt.enqueue_render(self) }
    EffectNode => if was_clean { self.rt.enqueue_effect(self) }
    MemoNode =>
      for o in self.source.observers {
        o.stale(state_check)
      }
    Scope => ()
  }
}

///|
fn Runtime::enqueue_render(self : Runtime, o : Owner) -> Unit {
  self.reactive.render_queue.push(o)
  if self.reactive.deferred {
    self.mark_dirty()
  }
}

///|
fn Runtime::enqueue_effect(self : Runtime, o : Owner) -> Unit {
  self.reactive.effect_queue.push(o)
  if self.reactive.deferred {
    self.mark_dirty()
  }
}

///|
/// Run the cleanups registered while the owner last ran and dispose what it
/// owns: owned computations first (newest first), then its own cleanup
/// callbacks, newest first. Reads inside cleanups are not tracked.
fn Owner::clean(self : Owner) -> Unit {
  let kids = self.children.copy()
  self.children.clear()
  for i = kids.length() - 1; i >= 0; i = i - 1 {
    kids[i].dispose_inner()
  }
  if self.cleanups.length() > 0 {
    let fns = self.cleanups.copy()
    self.cleanups.clear()
    let rt = self.rt
    let prev_observer = rt.reactive.observer
    rt.reactive.observer = None
    for i = fns.length() - 1; i >= 0; i = i - 1 {
      fns[i]()
    }
    rt.reactive.observer = prev_observer
  }
}

///|
fn Owner::dispose_inner(self : Owner) -> Unit {
  if self.disposed {
    return
  }
  self.disposed = true
  self.clean()
  self.unsubscribe_all()
  self.run = None
}

///|
/// Dispose the scope: run its cleanups and dispose every computation and
/// scope it owns. Idempotent. A disposed memo keeps its last value; a disposed
/// effect never runs again.
pub fn Owner::dispose(self : Owner) -> Unit {
  if self.disposed {
    return
  }
  self.dispose_inner()
  match self.parent {
    Some(p) => {
      for i = p.children.length() - 1; i >= 0; i = i - 1 {
        if physical_equal(p.children[i], self) {
          let _ = p.children.remove(i)
          break
        }
      }
      self.parent = None
    }
    None => ()
  }
}

///|
pub fn Owner::is_disposed(self : Owner) -> Bool {
  self.disposed
}

///|
/// Run `f` with this scope as the current owner (and untracked), so effects,
/// memos and cleanups created by `f` belong to it. Use it from callbacks that
/// run later, outside the scope's own run, such as an async task.
pub fn[R] Owner::run(self : Owner, f : () -> R) -> R {
  self.rt.run_scoped(Some(self), f)
}

///|
fn[R] Runtime::run_scoped(self : Runtime, owner : Owner?, f : () -> R) -> R {
  let r = self.reactive
  let prev_owner = r.owner
  let prev_observer = r.observer
  r.owner = owner
  r.observer = None
  let result = f()
  r.owner = prev_owner
  r.observer = prev_observer
  result
}

///|
/// Re-evaluate a node whose sources changed. Returns nothing; a memo whose
/// value changed dirties its observers.
fn Owner::recompute(self : Owner) -> Unit {
  let rt = self.rt
  let r = rt.reactive
  self.clean()
  self.unsubscribe_all()
  self.state = state_clean
  self.running = true
  let prev_owner = r.owner
  let prev_observer = r.observer
  r.owner = Some(self)
  r.observer = Some(self)
  let changed = match self.run {
    Some(f) => f()
    None => false
  }
  r.owner = prev_owner
  r.observer = prev_observer
  self.running = false
  if changed && self.kind == MemoNode {
    for o in self.source.observers {
      o.stale(state_dirty)
    }
  }
}

///|
/// Bring the node up to date if one of its sources changed: a `Check` node
/// first updates its memo sources, in order, and re-runs only if one of them
/// really changed.
fn Owner::update_if_necessary(self : Owner) -> Unit {
  if self.disposed {
    return
  }
  if self.running {
    self.rt.record_error(
      "reactive cycle: a computation depends on itself through another memo",
    )
    return
  }
  if self.state == state_check {
    let mut i = 0
    while i < self.sources.length() && self.state == state_check {
      match self.sources[i].memo {
        Some(m) => m.update_if_necessary()
        None => ()
      }
      i = i + 1
    }
  }
  if self.state == state_dirty {
    self.recompute()
  } else if self.state == state_check {
    self.state = state_clean
  }
}

///|
/// Run every queued effect now: render effects (UI bindings) first, then user
/// effects, until nothing is queued. Called for you at the end of the outermost
/// write or `batch` (immediate mode) or by the `Session` right before it
/// commits (once a session runs the app). Re-entrant calls do nothing.
pub fn Runtime::flush(self : Runtime) -> Unit {
  let r = self.reactive
  if r.flushing {
    return
  }
  r.flushing = true
  r.epoch = r.epoch + 1
  while true {
    let o : Owner = if r.render_head < r.render_queue.length() {
      let o = r.render_queue[r.render_head]
      r.render_head = r.render_head + 1
      if r.render_head >= r.render_queue.length() {
        r.render_queue.clear()
        r.render_head = 0
      }
      o
    } else if r.effect_head < r.effect_queue.length() {
      let o = r.effect_queue[r.effect_head]
      r.effect_head = r.effect_head + 1
      if r.effect_head >= r.effect_queue.length() {
        r.effect_queue.clear()
        r.effect_head = 0
      }
      o
    } else {
      break
    }
    if o.disposed {
      continue
    }
    if o.flush_epoch != r.epoch {
      o.flush_epoch = r.epoch
      o.flush_runs = 0
    }
    o.flush_runs = o.flush_runs + 1
    if o.flush_runs > max_effect_runs_per_flush {
      self.record_error(
        "reactive cycle: an effect re-ran more than \{max_effect_runs_per_flush} times in one flush and was stopped",
      )
      o.state = state_clean
      continue
    }
    o.update_if_necessary()
  }
  r.flushing = false
}

///|
fn Runtime::after_write(self : Runtime) -> Unit {
  let r = self.reactive
  if r.batch_depth == 0 && !r.deferred {
    self.flush()
  }
}

///|
/// Whether effects are still queued (immediate mode: only inside `batch` or a
/// flush; session mode: until the session commits).
pub fn Runtime::has_pending_effects(self : Runtime) -> Bool {
  let r = self.reactive
  r.render_head < r.render_queue.length() ||
  r.effect_head < r.effect_queue.length()
}

///|
/// Group writes: effects run once, after the outermost `batch` returns,
/// instead of after every write. Reads inside the batch already see the new
/// values (memos recompute lazily and never expose an inconsistent state).
pub fn[R] Runtime::batch(self : Runtime, f : () -> R) -> R {
  let r = self.reactive
  r.batch_depth = r.batch_depth + 1
  let result = f()
  r.batch_depth = r.batch_depth - 1
  self.after_write()
  result
}

///|
/// Run `f` without subscribing the running computation to what it reads.
pub fn[R] Runtime::untrack(self : Runtime, f : () -> R) -> R {
  let r = self.reactive
  let prev = r.observer
  r.observer = None
  let result = f()
  r.observer = prev
  result
}

///|
/// The scope computations created now would belong to.
pub fn Runtime::owner(self : Runtime) -> Owner? {
  self.reactive.owner
}

///|
/// Register `f` to run when the current owner re-runs or is disposed
/// (newest first). A no-op outside any owner.
pub fn Runtime::on_cleanup(self : Runtime, f : () -> Unit) -> Unit {
  match self.reactive.owner {
    Some(o) => o.cleanups.push(f)
    None => ()
  }
}

///|
/// Create a detached reactive scope, run `f` in it (untracked, as one batch)
/// and return the function that disposes it. `f` receives the same function so
/// a scope can end itself. Roots have no parent: nothing but the returned
/// callback disposes them.
pub fn Runtime::create_root(
  self : Runtime,
  f : (() -> Unit) -> Unit,
) -> () -> Unit {
  let root = Owner::make(self, Scope, None)
  let dispose = fn() { root.dispose() }
  self.batch(fn() { self.run_scoped(Some(root), fn() { f(dispose) }) })
  dispose
}

///|
/// Like `create_root` for code that wants the result and the scope handle.
pub fn[R] Runtime::create_scope(self : Runtime, f : () -> R) -> (R, Owner) {
  let root = Owner::make(self, Scope, None)
  let result = self.batch(fn() { self.run_scoped(Some(root), f) })
  (result, root)
}

///|
/// A child scope of the current owner: disposed with it, or earlier by hand.
pub fn Runtime::create_child_scope(self : Runtime) -> Owner {
  Owner::make(self, Scope, self.reactive.owner)
}

///|
fn Runtime::new_computation(
  self : Runtime,
  kind : NodeKind,
  run : () -> Bool,
) -> Owner {
  let o = Owner::make(self, kind, self.reactive.owner)
  o.run = Some(run)
  o.state = state_dirty
  o
}

///|
/// A fresh element ID for dynamically created nodes (list rows, branches). The
/// counter starts at `first_dynamic_id`; keep hand-picked IDs below it.
pub fn Runtime::new_id(self : Runtime) -> Int32 {
  let id = self.reactive.next_id
  self.reactive.next_id = id + 1
  id
}

///|
// ---- Signal ----------------------------------------------------------

///|
/// A mutable reactive cell. Reading it with `get` inside a memo, effect or
/// binding subscribes that computation; setting an equal value is not a
/// change.
pub struct Signal[T] {
  runtime : Runtime
  mut value : T
  priv source : Source
}

///|
pub fn[T] Signal::new(runtime : Runtime, value : T) -> Signal[T] {
  { runtime, value, source: Source::new(), }
}

///|
/// The value; subscribes the running memo / effect / binding to this signal.
pub fn[T] Signal::get(self : Signal[T]) -> T {
  self.runtime.subscribe(self.source)
  self.value
}

///|
/// The value without subscribing.
pub fn[T] Signal::peek(self : Signal[T]) -> T {
  self.value
}

///|
fn Runtime::note_write(self : Runtime) -> Unit {
  if self.reactive.view_node is None {
    // No session tracks which signals the view reads: be conservative like
    // the pre-graph runtime and ask for a commit on every change.
    self.reactive.view_stale = true
    self.mark_dirty()
  }
}

///|
/// Tell every observer the value changed even if `==` cannot see it (a signal
/// holding a mutable structure that was edited in place).
pub fn[T] Signal::notify(self : Signal[T]) -> Unit {
  let rt = self.runtime
  rt.note_write()
  for o in self.source.observers {
    o.stale(state_dirty)
  }
  rt.after_write()
}

///|
pub fn[T : Eq] Signal::set(self : Signal[T], value : T) -> Unit {
  if self.value != value {
    self.value = value
    self.notify()
  }
}

///|
pub fn[T : Eq] Signal::update(self : Signal[T], f : (T) -> T) -> Unit {
  self.set(f(self.value))
}

///|
/// How many computations currently read this signal (for tests and tooling).
pub fn[T] Signal::observer_count(self : Signal[T]) -> Int32 {
  self.source.observers.length()
}

///|
pub fn[T] Runtime::create_signal(self : Runtime, value : T) -> Signal[T] {
  Signal::new(self, value)
}

///|
// ---- Memo ------------------------------------------------------------

///|
/// A derived value, evaluated lazily and cached. It re-evaluates only when a
/// source it read changed and someone reads it (or an effect depends on it),
/// and observers of a memo whose result is `==` to the previous one are not
/// notified.
pub struct Memo[T] {
  priv rt : Runtime
  priv owner : Owner
  priv cell : Ref[T?]
}

///|
/// A memo with a custom equality, for values without (or with a too strict)
/// `Eq`.
pub fn[T] Memo::new_with(
  rt : Runtime,
  f : () -> T,
  eq : (T, T) -> Bool,
) -> Memo[T] {
  let cell : Ref[T?] = Ref(None)
  let o = rt.new_computation(MemoNode, fn() {
    let v = f()
    match cell.val {
      Some(old) if eq(old, v) => false
      _ => {
        cell.val = Some(v)
        true
      }
    }
  })
  o.source.memo = Some(o)
  rt.batch(fn() { o.recompute() })
  { rt, owner: o, cell, }
}

///|
pub fn[T : Eq] Memo::new(rt : Runtime, f : () -> T) -> Memo[T] {
  Memo::new_with(rt, f, fn(a, b) { a == b })
}

///|
pub fn[T : Eq] Runtime::create_memo(self : Runtime, f : () -> T) -> Memo[T] {
  Memo::new(self, f)
}

///|
fn[T] Memo::current(self : Memo[T]) -> T {
  match self.cell.val {
    Some(v) => v
    None =>
      abort(
        "luna: reactive cycle: a memo read its own value before it was first computed",
      )
  }
}

///|
fn[T] Memo::refresh(self : Memo[T]) -> Unit {
  let o = self.owner
  if o.disposed {
    return
  }
  if o.running {
    self.rt.record_error(
      "reactive cycle: a memo was read while it was computing",
    )
    return
  }
  if o.state != state_clean {
    o.update_if_necessary()
  }
}

///|
/// The current value, brought up to date first; subscribes the running
/// computation.
pub fn[T] Memo::get(self : Memo[T]) -> T {
  self.refresh()
  if !self.owner.disposed {
    self.rt.subscribe(self.owner.source)
  }
  self.current()
}

///|
/// The current value without subscribing.
pub fn[T] Memo::peek(self : Memo[T]) -> T {
  self.refresh()
  self.current()
}

///|
/// Stop updating; the memo keeps its last value.
pub fn[T] Memo::dispose(self : Memo[T]) -> Unit {
  self.owner.dispose()
}

///|
// ---- Effects ---------------------------------------------------------

///|
/// A side effect handle. The effect re-runs when a source it read changed;
/// whatever was registered with `on_cleanup` or created inside it (effects,
/// memos, scopes) is cleaned up before each re-run and when it is disposed.
pub struct Effect {
  priv owner : Owner
}

///|
/// A user effect. It runs once immediately and then, after every change of a
/// source it read, once per flush after all render effects (UI bindings).
pub fn Effect::new(rt : Runtime, f : () -> Unit) -> Effect {
  let o = rt.new_computation(EffectNode, fn() {
    f()
    true
  })
  rt.batch(fn() { o.recompute() })
  { owner: o, }
}

///|
/// A render effect: like `Effect` but flushed before user effects, so effects
/// observe up-to-date bindings. UI bindings are render effects.
pub fn Effect::new_render(rt : Runtime, f : () -> Unit) -> Effect {
  let o = rt.new_computation(RenderNode, fn() {
    f()
    true
  })
  rt.batch(fn() { o.recompute() })
  { owner: o, }
}

///|
pub fn Effect::dispose(self : Effect) -> Unit {
  self.owner.dispose()
}

///|
pub fn Effect::is_disposed(self : Effect) -> Bool {
  self.owner.disposed
}

///|
pub fn Runtime::create_effect(self : Runtime, f : () -> Unit) -> Effect {
  Effect::new(self, f)
}

///|
pub fn Runtime::create_render_effect(self : Runtime, f : () -> Unit) -> Effect {
  Effect::new_render(self, f)
}
