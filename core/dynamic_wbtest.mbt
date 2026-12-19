///|
#derive(Eq)
struct Todo {
  id : Int
  text : String
}

///|
struct Todos {
  runtime : Runtime
  items : Signal[Array[Todo]]
  log : Array[String]
  show_extra : Signal[Bool]
  extra_cancels : Array[String]
  views : Ref[Int]
}

///|
fn Todos::new(items : Array[Todo]) -> Todos {
  let runtime = Runtime::new()
  {
    runtime,
    items: Signal::new(runtime, items),
    log: [],
    show_extra: Signal::new(runtime, false),
    extra_cancels: [],
    views: Ref(0),
  }
}

///|
impl App for Todos with fn runtime(self) {
  self.runtime
}

///|
impl App for Todos with fn view(self) {
  self.views.val += 1
  column(1, [
    label(2, "todos"),
    column(3, []),
    column(4, []),
  ])
}

///|
impl App for Todos with fn setup(self) {
  let rt = self.runtime
  rt.for_each(
    3,
    fn() { self.items.get() },
    fn(t) { t.id },
    fn(item) {
      let rid = rt.new_id()
      let lid = rt.new_id()
      let bid = rt.new_id()
      let first = item()
      rt.bind_text(lid, fn() { item().text })
      rt.on_cleanup(fn() { self.log.push("cleanup row \{first.id}") })
      row(rid, [label(lid, first.text), button(bid, "x")])
    },
  )
  rt.show(
    4,
    fn() { self.show_extra.get() },
    fn() {
      let id = rt.new_id()
      rt.on_cleanup(fn() { self.extra_cancels.push("extra gone") })
      label(id, "extra")
    },
    else_=fn() { label(rt.new_id(), "no extra") },
  )
}

///|
fn start_todos(n : Int) -> (Session[MemoryHost, Todos], Todos, MemoryHost) {
  let host = MemoryHost::new(width=600, height=400)
  let items : Array[Todo] = []
  for i in 0..<n {
    items.push({ id: i, text: "todo \{i}" })
  }
  let app = Todos::new(items)
  match Session::start(host, app) {
    Ok(s) => (s, app, host)
    Err(_) => panic()
  }
}

///|
fn creates_of(batch : Array[Patch]) -> Int {
  batch.filter(fn(p) {
    match p {
      Create(_, _, _, _, _) => true
      _ => false
    }
  }).length()
}

///|
test "for_each mounts one row per item inside its container" {
  let (_, _, host) = start_todos(3)
  // root, label, 2 containers, 3 rows * 3 nodes, + the Show fallback label
  assert_eq(host.node_count(), 4 + 9 + 1)
  assert_eq(host.text_of(first_dynamic_id + 1), Some("todo 0"))
}

///|
test "for_each: appending a row syncs and patches only the new row" {
  let (session, app, host) = start_todos(300)
  let before = session.stats()
  let batches = host.batches.length()
  let list = app.items.get().copy()
  list.push({ id: 300, text: "todo 300" })
  app.items.set(list)
  assert_eq(session.flush(), Ok(true))
  assert_eq(host.batches.length(), batches + 1)
  let batch = host.batches[batches]
  // Create row, label, button: three nodes and nothing else.
  assert_eq(batch.length(), 3)
  assert_eq(creates_of(batch), 3)
  let after = session.stats()
  assert_eq(after.view_evals, 1)
  assert_eq(after.full_commits, 0)
  assert_eq(after.taffy_nodes_synced - before.taffy_nodes_synced, 3)
  assert_eq(host.node_count(), 4 + 301 * 3 + 1)
  assert_eq(app.views.val, 1)
}

///|
test "for_each: a changed item updates only its bound label" {
  let (session, app, host) = start_todos(50)
  let batches = host.batches.length()
  let list = app.items.get().copy()
  list[7] = { id: 7, text: "renamed" }
  app.items.set(list)
  assert_eq(session.flush(), Ok(true))
  assert_eq(host.batches.length(), batches + 1)
  assert_eq(host.batches[batches].length(), 1)
  match host.batches[batches][0] {
    SetText(_, "renamed") => ()
    _ => panic()
  }
  assert_eq(app.log, [])
  assert_eq(session.stats().full_commits, 0)
}

///|
test "for_each: removing a row disposes its scope and removes only its nodes" {
  let (session, app, host) = start_todos(20)
  let observers_before = app.items.observer_count()
  let batches = host.batches.length()
  let list = app.items.get().copy()
  let _ = list.remove(5)
  app.items.set(list)
  assert_eq(session.flush(), Ok(true))
  assert_eq(app.log, ["cleanup row 5"])
  assert_eq(host.batches.length(), batches + 1)
  assert_eq(host.batches[batches].length(), 1)
  match host.batches[batches][0] {
    Remove(_) => ()
    _ => panic()
  }
  assert_eq(host.node_count(), 4 + 19 * 3 + 1)
  assert_eq(app.items.observer_count(), observers_before)
  // Frames of the removed nodes are forgotten by the placer.
  let mw = session.mounted.get(0).unwrap()
  assert_eq(mw.placer.frames.length(), host.node_count())
  assert_eq(session.stats().full_commits, 0)
}

///|
test "for_each: reordering remounts rows but keeps their scopes alive" {
  let (session, app, host) = start_todos(4)
  let list = app.items.get().copy()
  let a = list[0]
  list[0] = list[3]
  list[3] = a
  app.items.set(list)
  assert_eq(session.flush(), Ok(true))
  assert_eq(app.log, [])
  assert_eq(host.node_count(), 4 + 12 + 1)
  // The label of row id 3 is now first.
  let mw = session.mounted.get(0).unwrap()
  let container = mw.win.root.children[1]
  assert_eq(container.children.length(), 4)
  let first_label = container.children[0].children[0]
  assert_eq(first_label.text, "todo 3")
  // Rows are still live: renaming one works.
  let l2 = app.items.get().copy()
  l2[1] = { id: 1, text: "one!" }
  app.items.set(l2)
  assert_eq(session.flush(), Ok(true))
  let last = host.batches[host.batches.length() - 1]
  assert_eq(last.length(), 1)
}

///|
/// Hosts take a `Create` at the final index of the child among its siblings
/// (any position up to the current child count) and `Move` reorders in
/// place: replay the container's direct-child patches of a batch against a
/// model of the host's child list.
fn replay_children(
  batch : Array[Patch],
  row_ids : Array[Int32],
  parent : Int32,
) -> Array[Int32] raise {
  let cur = row_ids.copy()
  for p in batch {
    match p {
      Remove(id) =>
        match cur.search(id) {
          Some(i) => ignore(cur.remove(i))
          None => ()
        }
      Create(id, par, index, _, _) =>
        if par == parent {
          assert_true(index >= 0 && index <= cur.length())
          cur.insert(index, id)
        }
      Move(id, par, index) => {
        assert_eq(par, parent)
        match cur.search(id) {
          Some(i) => ignore(cur.remove(i))
          None => fail("move of an unmounted child")
        }
        assert_true(index >= 0 && index <= cur.length())
        cur.insert(index, id)
      }
      _ => ()
    }
  }
  cur
}

///|
test "for_each: inserting in front of mounted rows creates only the new rows" {
  let (session, app, host) = start_todos(3)
  let mw = session.mounted.get(0).unwrap()
  let before = mw.win.root.children[1].children.map(fn(c) { c.id })
  let list = app.items.get().copy()
  // a new row first, one in the middle, one at the end
  let next = [
    { id: 10, text: "front" },
    list[0],
    { id: 11, text: "middle" },
    list[1],
    list[2],
    { id: 12, text: "end" },
  ]
  app.items.set(next)
  assert_eq(session.flush(), Ok(true))
  let batch = host.batches[host.batches.length() - 1]
  // No mounted row is removed, moved or recreated: three rows are created.
  assert_false(batch.any(fn(p) { p is (Remove(_) | Move(_, _, _)) }))
  assert_eq(creates_of(batch), 9)
  let order = replay_children(batch, before, 3)
  let container0 = session.mounted.get(0).unwrap().win.root.children[1]
  assert_eq(order, container0.children.map(fn(c) { c.id }))
  // rows still carry their scopes and text, in the new order
  let container = session.mounted.get(0).unwrap().win.root.children[1]
  assert_eq(container.children.length(), 6)
  assert_eq(container.children[0].children[0].text, "front")
  assert_eq(container.children[1].children[0].text, "todo 0")
  assert_eq(app.log, [])
  // an append at the end still creates only the new row
  let batches = host.batches.length()
  let longer = next.copy()
  longer.push({ id: 13, text: "last" })
  app.items.set(longer)
  assert_eq(session.flush(), Ok(true))
  assert_eq(creates_of(host.batches[batches]), 3)
  assert_eq(host.batches[batches].length(), 3)
}

///|
test "for_each: removing everything disposes every row; session end too" {
  let (session, app, _) = start_todos(5)
  app.items.set([])
  assert_eq(session.flush(), Ok(true))
  assert_eq(app.log.length(), 5)
  app.items.set([{ id: 9, text: "again" }])
  assert_eq(session.flush(), Ok(true))
  session.finish()
  assert_eq(app.log.length(), 6)
  assert_eq(app.log[5], "cleanup row 9")
  assert_eq(app.items.observer_count(), 0)
}

///|
test "show swaps branches and disposes the one that left" {
  let (session, app, host) = start_todos(1)
  assert_eq(app.extra_cancels, [])
  let n = host.node_count()
  app.show_extra.set(true)
  assert_eq(session.flush(), Ok(true))
  assert_eq(host.node_count(), n)
  assert_eq(session.stats().full_commits, 0)
  let last = host.batches[host.batches.length() - 1]
  // Remove the old branch (the fallback), create the new one.
  assert_eq(last.length(), 2)
  app.show_extra.set(false)
  assert_eq(session.flush(), Ok(true))
  assert_eq(app.extra_cancels, ["extra gone"])
  // Writing the same value is not a transition.
  let batches = host.batches.length()
  app.show_extra.set(false)
  assert_eq(session.flush(), Ok(true))
  assert_eq(host.batches.length(), batches)
}

///|
test "layout after structural updates equals a from-scratch layout" {
  let (session, app, host) = start_todos(30)
  let list = app.items.get().copy()
  list.push({ id: 100, text: "wrap ".repeat(60) })
  let _ = list.remove(3)
  list[10] = { id: 10, text: "short" }
  app.items.set(list)
  assert_eq(session.flush(), Ok(true))
  let l2 = list.copy()
  l2.insert(2, { id: 101, text: "inserted" })
  app.items.set(l2)
  assert_eq(session.flush(), Ok(true))
  let mw = session.mounted.get(0).unwrap()
  let scratch = layout_with(mw.win.root, 600, 400, fn(kind, text, w) {
    Host::measure(host, kind, text, w)
  })
  for f in scratch {
    assert_eq(host.frame_of(f.id), Some(f))
  }
  assert_eq(scratch.length(), host.node_count())
  // The mounted snapshot is exactly what a full commit would produce: a
  // forced whole-tree commit has nothing to send.
  let batches = host.batches.length()
  app.runtime.request_commit()
  assert_eq(session.flush(), Ok(true))
  assert_eq(host.batches.length(), batches)
}

///|
test "for_each: a duplicate key is skipped and reported" {
  let (session, app, host) = start_todos(0)
  app.items.set([{ id: 1, text: "a" }, { id: 1, text: "b" }])
  assert_eq(session.flush(), Ok(true))
  assert_true(app.runtime.reactive_errors().length() >= 1)
  assert_eq(host.node_count(), 4 + 3 + 1)
}

///|
test "a dynamic region that reuses a mounted ID is rejected" {
  let host = MemoryHost::new()
  let app = ClashApp::new()
  let session = match Session::start(host, app) {
    Ok(s) => s
    Err(_) => panic()
  }
  app.clash.set(true)
  assert_eq(session.flush(), Err(InvalidTree(DuplicateId(2))))
  assert_true(host.is_closed())
}

///|
struct ClashApp {
  runtime : Runtime
  clash : Signal[Bool]
}

///|
fn ClashApp::new() -> ClashApp {
  let runtime = Runtime::new()
  { runtime, clash: Signal::new(runtime, false) }
}

///|
impl App for ClashApp with fn runtime(self) {
  self.runtime
}

///|
impl App for ClashApp with fn view(_) {
  column(1, [label(2, "fixed"), column(3, [])])
}

///|
impl App for ClashApp with fn setup(self) {
  self.runtime.bind_children(3, fn() {
    if self.clash.get() {
      [label(2, "again")]
    } else {
      []
    }
  })
}

///|
test "a dynamic region inside a leaf is rejected" {
  let host = MemoryHost::new()
  let app = LeafApp::new()
  let session = match Session::start(host, app) {
    Ok(s) => s
    Err(_) => panic()
  }
  app.on.set(true)
  assert_eq(session.flush(), Err(InvalidTree(LeafHasChildren(2))))
}

///|
struct LeafApp {
  runtime : Runtime
  on : Signal[Bool]
}

///|
fn LeafApp::new() -> LeafApp {
  let runtime = Runtime::new()
  { runtime, on: Signal::new(runtime, false) }
}

///|
impl App for LeafApp with fn runtime(self) {
  self.runtime
}

///|
impl App for LeafApp with fn view(_) {
  column(1, [label(2, "leaf")])
}

///|
impl App for LeafApp with fn setup(self) {
  self.runtime.bind_children(2, fn() {
    if self.on.get() {
      [label(5, "child")]
    } else {
      []
    }
  })
}
