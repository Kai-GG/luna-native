///|
test "signal get/set/update/peek and equality short-circuit" {
  let rt = Runtime::new()
  let s = Signal::new(rt, 1)
  let runs = Ref(0)
  let seen : Array[Int32] = []
  let _ = Effect::new(rt, fn() {
    runs.val += 1
    seen.push(s.get())
  })
  assert_eq(runs.val, 1)
  s.set(2)
  assert_eq(runs.val, 2)
  // An equal write is not a change.
  s.set(2)
  assert_eq(runs.val, 2)
  s.update(fn(v) { v + 10 })
  assert_eq(seen, [1, 2, 12])
  assert_eq(s.peek(), 12)
  assert_eq(s.observer_count(), 1)
}

///|
test "peek and untrack read without subscribing" {
  let rt = Runtime::new()
  let a = Signal::new(rt, 1)
  let b = Signal::new(rt, 10)
  let c = Signal::new(rt, 100)
  let runs = Ref(0)
  let last = Ref(0)
  let _ = Effect::new(rt, fn() {
    runs.val += 1
    last.val = a.get() + b.peek() + rt.untrack(fn() { c.get() })
  })
  assert_eq(last.val, 111)
  b.set(20)
  c.set(200)
  assert_eq(runs.val, 1)
  assert_eq(b.observer_count(), 0)
  assert_eq(c.observer_count(), 0)
  a.set(2)
  assert_eq(runs.val, 2)
  assert_eq(last.val, 222)
}

///|
test "memo is lazy-derived, cached and equality-short-circuits observers" {
  let rt = Runtime::new()
  let n = Signal::new(rt, 1)
  let evals = Ref(0)
  let parity = Memo::new(rt, fn() {
    evals.val += 1
    n.get() % 2
  })
  assert_eq(evals.val, 1)
  assert_eq(parity.get(), 1)
  assert_eq(parity.get(), 1)
  assert_eq(evals.val, 1)
  let effect_runs = Ref(0)
  let _ = Effect::new(rt, fn() {
    effect_runs.val += 1
    ignore(parity.get())
  })
  // 1 -> 3: the memo recomputes but its value is unchanged: the effect
  // does not run.
  n.set(3)
  assert_eq(evals.val, 2)
  assert_eq(effect_runs.val, 1)
  n.set(4)
  assert_eq(evals.val, 3)
  assert_eq(effect_runs.val, 2)
  assert_eq(parity.peek(), 0)
}

///|
test "diamond dependency evaluates the join once and never glitches" {
  let rt = Runtime::new()
  let a = Signal::new(rt, 1)
  let b = Memo::new(rt, fn() { a.get() + 1 })
  let c = Memo::new(rt, fn() { a.get() * 10 })
  let d_evals = Ref(0)
  let d = Memo::new(rt, fn() {
    d_evals.val += 1
    (b.get(), c.get())
  })
  let observed : Array[(Int32, Int32)] = []
  let _ = Effect::new(rt, fn() { observed.push(d.get()) })
  assert_eq(d_evals.val, 1)
  a.set(2)
  // D ran exactly once more and the effect only saw consistent pairs.
  assert_eq(d_evals.val, 2)
  assert_eq(observed, [(2, 10), (3, 20)])
  a.set(3)
  assert_eq(d_evals.val, 3)
  assert_eq(observed, [(2, 10), (3, 20), (4, 30)])
}

///|
test "diamond whose branches do not change skips the join" {
  let rt = Runtime::new()
  let a = Signal::new(rt, 1)
  let sign = Memo::new(rt, fn() { a.get() > 0 })
  let big = Memo::new(rt, fn() { a.get() > 100 })
  let d_evals = Ref(0)
  let d = Memo::new(rt, fn() {
    d_evals.val += 1
    (sign.get(), big.get())
  })
  let effect_runs = Ref(0)
  let _ = Effect::new(rt, fn() {
    effect_runs.val += 1
    ignore(d.get())
  })
  assert_eq(d_evals.val, 1)
  a.set(2)
  a.set(50)
  assert_eq(d_evals.val, 1)
  assert_eq(effect_runs.val, 1)
  a.set(500)
  assert_eq(d_evals.val, 2)
  assert_eq(effect_runs.val, 2)
}

///|
test "dynamic dependencies unsubscribe the branch not taken" {
  let rt = Runtime::new()
  let use_a = Signal::new(rt, true)
  let a = Signal::new(rt, "a")
  let b = Signal::new(rt, "b")
  let runs = Ref(0)
  let out = Ref("")
  let _ = Effect::new(rt, fn() {
    runs.val += 1
    out.val = if use_a.get() { a.get() } else { b.get() }
  })
  assert_eq(out.val, "a")
  assert_eq(a.observer_count(), 1)
  assert_eq(b.observer_count(), 0)
  b.set("b2")
  assert_eq(runs.val, 1)
  use_a.set(false)
  assert_eq(out.val, "b2")
  assert_eq(a.observer_count(), 0)
  assert_eq(b.observer_count(), 1)
  a.set("a2")
  assert_eq(runs.val, 2)
  b.set("b3")
  assert_eq(out.val, "b3")
  assert_eq(runs.val, 3)
}

///|
test "dynamic dependencies inside a memo" {
  let rt = Runtime::new()
  let flag = Signal::new(rt, true)
  let x = Signal::new(rt, 1)
  let y = Signal::new(rt, 2)
  let evals = Ref(0)
  let m = Memo::new(rt, fn() {
    evals.val += 1
    if flag.get() {
      x.get()
    } else {
      y.get()
    }
  })
  assert_eq(m.get(), 1)
  y.set(20)
  assert_eq(m.get(), 1)
  assert_eq(evals.val, 1)
  flag.set(false)
  assert_eq(m.get(), 20)
  x.set(7)
  assert_eq(m.get(), 20)
  assert_eq(evals.val, 2)
  assert_eq(x.observer_count(), 0)
}

///|
test "effect cleanups run before each re-run, newest first, then on dispose" {
  let rt = Runtime::new()
  let s = Signal::new(rt, 0)
  let log : Array[String] = []
  let eff = Effect::new(rt, fn() {
    let v = s.get()
    log.push("run \{v}")
    rt.on_cleanup(fn() { log.push("clean-a \{v}") })
    rt.on_cleanup(fn() { log.push("clean-b \{v}") })
  })
  s.set(1)
  assert_eq(log, ["run 0", "clean-b 0", "clean-a 0", "run 1"])
  eff.dispose()
  assert_eq(log, [
    "run 0", "clean-b 0", "clean-a 0", "run 1", "clean-b 1", "clean-a 1",
  ])
  assert_true(eff.is_disposed())
  s.set(2)
  assert_eq(log.length(), 6)
  assert_eq(s.observer_count(), 0)
}

///|
test "re-running an effect disposes the effects it created" {
  let rt = Runtime::new()
  let outer = Signal::new(rt, 0)
  let inner = Signal::new(rt, 0)
  let log : Array[String] = []
  let _ = Effect::new(rt, fn() {
    let o = outer.get()
    let _ = Effect::new(rt, fn() { log.push("inner o=\{o} i=\{inner.get()}") })
    rt.on_cleanup(fn() { log.push("outer cleanup \{o}") })
  })
  inner.set(1)
  assert_eq(log, ["inner o=0 i=0", "inner o=0 i=1"])
  assert_eq(inner.observer_count(), 1)
  outer.set(1)
  // The old inner effect is gone, the outer cleanup ran, one new inner runs.
  assert_eq(log, [
    "inner o=0 i=0", "inner o=0 i=1", "outer cleanup 0", "inner o=1 i=1",
  ])
  assert_eq(inner.observer_count(), 1)
  inner.set(2)
  assert_eq(log.length(), 5)
  assert_eq(log[4], "inner o=1 i=2")
}

///|
test "create_root: nested roots, disposal order and no leaks" {
  let rt = Runtime::new()
  let s = Signal::new(rt, 0)
  let log : Array[String] = []
  let dispose_inner : Ref[() -> Unit] = Ref(fn() {  })
  let dispose_outer = rt.create_root(fn(_) {
    rt.on_cleanup(fn() { log.push("outer") })
    let _ = Effect::new(rt, fn() {
      ignore(s.get())
      rt.on_cleanup(fn() { log.push("outer effect") })
    })
    // A root inside a root is detached: disposing the outer one keeps it.
    dispose_inner.val = rt.create_root(fn(_) {
      rt.on_cleanup(fn() { log.push("inner") })
      let _ = Effect::new(rt, fn() { ignore(s.get()) })
    })
  })
  assert_eq(s.observer_count(), 2)
  dispose_outer()
  assert_eq(log, ["outer effect", "outer"])
  assert_eq(s.observer_count(), 1)
  (dispose_inner.val)()
  assert_eq(log, ["outer effect", "outer", "inner"])
  assert_eq(s.observer_count(), 0)
  // Disposing again does nothing.
  dispose_outer()
  assert_eq(log.length(), 3)
}

///|
test "a root can dispose itself and scope handles run code inside" {
  let rt = Runtime::new()
  let s = Signal::new(rt, 0)
  let runs = Ref(0)
  let _ = rt.create_root(fn(dispose) {
    let _ = Effect::new(rt, fn() {
      runs.val += 1
      if s.get() == 2 {
        dispose()
      }
    })
  })
  s.set(1)
  s.set(2)
  s.set(3)
  assert_eq(runs.val, 3)
  assert_eq(s.observer_count(), 0)
  let (_, scope) = rt.create_scope(fn() {  })
  let log : Array[String] = []
  scope.run(fn() { rt.on_cleanup(fn() { log.push("late") }) })
  assert_false(scope.is_disposed())
  scope.dispose()
  assert_true(scope.is_disposed())
  assert_eq(log, ["late"])
  assert_true(rt.owner() is None)
}

///|
test "child scopes are disposed with their parent" {
  let rt = Runtime::new()
  let log : Array[String] = []
  let dispose = rt.create_root(fn(_) {
    let child = rt.create_child_scope()
    child.run(fn() { rt.on_cleanup(fn() { log.push("child") }) })
    rt.on_cleanup(fn() { log.push("root") })
  })
  dispose()
  assert_eq(log, ["child", "root"])
}

///|
test "batch coalesces writes into one flush" {
  let rt = Runtime::new()
  let a = Signal::new(rt, 1)
  let b = Signal::new(rt, 2)
  let runs = Ref(0)
  let sum = Ref(0)
  let _ = Effect::new(rt, fn() {
    runs.val += 1
    sum.val = a.get() + b.get()
  })
  let inside : Array[Int32] = []
  rt.batch(fn() {
    a.set(10)
    b.set(20)
    // Reads inside the batch already see the new values, effects wait.
    inside.push(a.peek() + b.peek())
    inside.push(runs.val)
    rt.batch(fn() { a.set(11) })
    inside.push(runs.val)
  })
  assert_eq(inside, [30, 1, 1])
  assert_eq(runs.val, 2)
  assert_eq(sum.val, 31)
  let r = rt.batch(fn() { 42 })
  assert_eq(r, 42)
}

///|
test "memos read inside a batch are never stale" {
  let rt = Runtime::new()
  let a = Signal::new(rt, 1)
  let doubled = Memo::new(rt, fn() { a.get() * 2 })
  let reads : Array[Int32] = []
  rt.batch(fn() {
    a.set(5)
    reads.push(doubled.get())
    a.set(6)
    reads.push(doubled.get())
  })
  assert_eq(reads, [10, 12])
}

///|
test "render effects flush before user effects" {
  let rt = Runtime::new()
  let s = Signal::new(rt, 0)
  let log : Array[String] = []
  // Created in the opposite order on purpose.
  let _ = Effect::new(rt, fn() { log.push("user \{s.get()}") })
  let _ = Effect::new_render(rt, fn() { log.push("render \{s.get()}") })
  log.clear()
  s.set(1)
  assert_eq(log, ["render 1", "user 1"])
}

///|
test "effects that write signals converge and are ordered" {
  let rt = Runtime::new()
  let a = Signal::new(rt, 1)
  let b = Signal::new(rt, 0)
  let seen : Array[Int32] = []
  let _ = Effect::new(rt, fn() { b.set(a.get() * 2) })
  let _ = Effect::new(rt, fn() { seen.push(b.get()) })
  a.set(2)
  a.set(3)
  assert_eq(seen, [2, 4, 6])
  assert_eq(rt.reactive_errors().length(), 0)
}

///|
test "an effect that keeps retriggering itself is stopped, not looped forever" {
  let rt = Runtime::new()
  let n = Signal::new(rt, 0)
  let runs = Ref(0)
  let _ = Effect::new(rt, fn() {
    runs.val += 1
    // Reads and writes the same signal: a cycle.
    n.set(n.get() + 1)
  })
  assert_true(runs.val <= max_effect_runs_per_flush + 2)
  assert_true(runs.val >= 2)
  let errors = rt.reactive_errors()
  assert_true(errors.length() >= 1)
  assert_true(errors[0].contains("reactive cycle"))
  rt.clear_reactive_errors()
  assert_eq(rt.reactive_errors().length(), 0)
  // The graph is still usable.
  let m = Memo::new(rt, fn() { n.get() + 1000 })
  assert_true(m.get() > 1000)
}

///|
test "mutually dependent memos report the cycle and keep their last value" {
  let rt = Runtime::new()
  let seed = Signal::new(rt, 1)
  let toggle = Signal::new(rt, false)
  let other : Ref[Memo[Int32]?] = Ref(None)
  let a = Memo::new(rt, fn() {
    let s = seed.get()
    if toggle.get() {
      match other.val {
        Some(o) => o.get() + s
        None => s
      }
    } else {
      s
    }
  })
  let b = Memo::new(rt, fn() { a.get() + 1 })
  other.val = Some(b)
  assert_eq(a.get(), 1)
  // Closing the loop a -> b -> a: no stack overflow, a diagnostic instead.
  toggle.set(true)
  let v = a.get()
  assert_true(v >= 1)
  assert_true(rt.reactive_errors().length() >= 1)
}

///|
test "a disposed memo keeps its value and stops tracking" {
  let rt = Runtime::new()
  let a = Signal::new(rt, 1)
  let evals = Ref(0)
  let m = Memo::new(rt, fn() {
    evals.val += 1
    a.get() * 2
  })
  assert_eq(m.get(), 2)
  m.dispose()
  a.set(5)
  assert_eq(m.get(), 2)
  assert_eq(evals.val, 1)
  assert_eq(a.observer_count(), 0)
}

///|
test "Signal::notify forces observers even when == cannot see the change" {
  let rt = Runtime::new()
  let list = Signal::new(rt, [1])
  let runs = Ref(0)
  let _ = Effect::new(rt, fn() {
    runs.val += 1
    ignore(list.get())
  })
  list.value.push(2)
  list.set(list.value)
  assert_eq(runs.val, 1)
  list.notify()
  assert_eq(runs.val, 2)
}

///|
test "stress: wide fan-out, deep chain, and a clean teardown" {
  let rt = Runtime::new()
  let root = Signal::new(rt, 0)
  let total = Ref(0)
  let dispose = rt.create_root(fn(_) {
    for _ in 0..<1000 {
      let _ = Effect::new(rt, fn() { total.val += root.get() })
    }
  })
  assert_eq(root.observer_count(), 1000)
  root.set(1)
  assert_eq(total.val, 1000)
  // A 500-deep memo chain evaluates each link once per change.
  let evals = Ref(0)
  let mut prev : Memo[Int32] = Memo::new(rt, fn() {
    evals.val += 1
    root.get()
  })
  for _ in 0..<500 {
    let p = prev
    prev = Memo::new(rt, fn() {
      evals.val += 1
      p.get() + 1
    })
  }
  assert_eq(prev.get(), 501)
  evals.val = 0
  root.set(2)
  assert_eq(prev.get(), 502)
  assert_eq(evals.val, 501)
  dispose()
  assert_eq(root.observer_count(), 1)
}

///|
test "a signal can be read from a cleanup without subscribing" {
  let rt = Runtime::new()
  let a = Signal::new(rt, 1)
  let b = Signal::new(rt, 1)
  let runs = Ref(0)
  let eff = Effect::new(rt, fn() {
    runs.val += 1
    ignore(a.get())
    rt.on_cleanup(fn() { ignore(b.get()) })
  })
  a.set(2)
  b.set(2)
  assert_eq(runs.val, 2)
  assert_eq(b.observer_count(), 0)
  eff.dispose()
}
