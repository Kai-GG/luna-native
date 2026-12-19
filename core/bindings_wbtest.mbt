///|
/// A big form whose dynamic parts are bound: `rows` rows of
/// (label, button, input) below a title and a toolbar. Everything the tests
/// poke at is a binding; `view` counts its evaluations.
struct Dash {
  runtime : Runtime
  rows : Int32
  title : Signal[String]
  width : Signal[Int32]
  flag : Signal[Bool]
  cursor : Signal[String]
  views : Ref[Int32]
}

///|
fn Dash::new(rows : Int32) -> Dash {
  let runtime = Runtime::new()
  {
    runtime,
    rows,
    title: Signal::new(runtime, "title 0"),
    width: Signal::new(runtime, 80),
    flag: Signal::new(runtime, true),
    cursor: Signal::new(runtime, ""),
    views: Ref(0),
  }
}

///|
fn Dash::tree(self : Dash) -> Element {
  let rows : Array[Element] = []
  for i in 0..<self.rows {
    let base : Int32 = 100 + i * 4
    rows.push(
      row(base, [
        label(base + 1, "row \{i}"),
        button(base + 2, "b\{i}"),
        input(base + 3, "v\{i}"),
      ]),
    )
  }
  column(1, [
    label(2, "title 0"),
    row(3, [
      button(4, "go", style=Style::wide(80)),
      checkbox(5, "flag", checked=true),
    ]),
    scroll(6, rows, style=Style::flex(1)),
  ])
}

///|
impl App for Dash with fn runtime(self) {
  self.runtime
}

///|
impl App for Dash with fn view(self) {
  self.views.val += 1
  self.tree()
}

///|
impl App for Dash with fn setup(self) {
  let rt = self.runtime
  rt.bind_text(2, fn() { self.title.get() })
  rt.bind_style(4, fn() { Style::wide(self.width.get()) })
  rt.bind_checked(5, fn() { self.flag.get() })
  rt.bind_enabled(4, fn() { self.flag.get() })
  rt.bind_cursor(4, fn() { self.cursor.get() })
}

///|
fn start_dash(rows : Int32) -> (Session[MemoryHost, Dash], Dash, MemoryHost) {
  let host = MemoryHost::new(width=800, height=600)
  let app = Dash::new(rows)
  match Session::start(host, app) {
    Ok(session) => (session, app, host)
    Err(_) => panic()
  }
}

///|
test "a bound text change in a 1000-node tree is one SetText and nothing else" {
  let (session, app, host) = start_dash(250)
  assert_eq(host.node_count(), 6 + 250 * 4)
  let before = session.stats()
  let batches = host.batches.length()
  let placements = host.placements.length()
  assert_eq(before.view_evals, 1)
  app.title.set("title 1")
  assert_true(app.runtime.is_dirty())
  assert_eq(session.flush(), Ok(true))
  assert_false(app.runtime.is_dirty())
  // One batch with exactly the targeted patch.
  assert_eq(host.batches.length(), batches + 1)
  assert_eq(host.batches[batches], [SetText(2, "title 1")])
  assert_eq(host.text_of(2), Some("title 1"))
  let after = session.stats()
  // The view was not evaluated, no tree was diffed, Taffy did not re-walk the
  // tree, text measurement was only asked for the one new string.
  assert_eq(app.views.val, 1)
  assert_eq(after.view_evals, 1)
  assert_eq(after.full_commits, 0)
  assert_eq(after.binding_commits, 1)
  assert_eq(after.binding_patches, 1)
  assert_eq(after.taffy_nodes_synced, before.taffy_nodes_synced)
  assert_true(after.measure_calls - before.measure_calls <= 2)
  // Same-length text: the title keeps its frame, so nothing was placed.
  assert_eq(host.placements.length(), placements)
  // Idempotent.
  assert_eq(session.flush(), Ok(true))
  assert_eq(host.batches.length(), batches + 1)
}

///|
test "a text change that moves geometry places only the moved frames" {
  let (session, app, host) = start_dash(250)
  let before = session.stats()
  let placements = host.placements.length()
  let long = "word ".repeat(120)
  app.title.set(long)
  assert_eq(session.flush(), Ok(true))
  assert_eq(host.batches[host.batches.length() - 1], [SetText(2, long)])
  assert_eq(host.placements.length(), placements + 1)
  let moved = host.placements[placements]
  // The label wrapped onto more lines and pushed the toolbar and the scroll
  // area down; the 1,000 nodes inside them keep their frames, so far fewer
  // frames than nodes were sent.
  assert_true(moved.any(fn(f) { f.id == 2 }))
  assert_true(moved.length() < 20)
  let after = session.stats()
  assert_eq(after.view_evals, 1)
  assert_eq(after.full_commits, 0)
  assert_eq(after.taffy_nodes_synced, before.taffy_nodes_synced)
}

///|
test "several bound writes in one event coalesce into one batch" {
  let (session, app, host) = start_dash(10)
  let batches = host.batches.length()
  app.runtime.batch(fn() {
    app.title.set("x")
    app.title.set("y")
    app.flag.set(false)
    app.cursor.set("pointer")
  })
  assert_eq(session.flush(), Ok(true))
  assert_eq(host.batches.length(), batches + 1)
  assert_eq(host.batches[batches], [
    SetText(2, "y"),
    SetChecked(5, false),
    SetEnabled(4, false),
    SetCursor(4, "pointer"),
  ])
  assert_eq(host.checked_of(5), Some(false))
  assert_eq(host.enabled_of(4), Some(false))
  assert_eq(host.cursor_of(4), Some("pointer"))
  assert_eq(session.stats().binding_commits, 1)
}

///|
test "a writes that cancel out before the commit send nothing" {
  let (session, app, host) = start_dash(10)
  let batches = host.batches.length()
  app.title.set("temp")
  app.title.set("title 0")
  assert_eq(session.flush(), Ok(true))
  assert_eq(host.batches.length(), batches)
}

///|
test "a bound style change relayouts through Taffy without a host patch" {
  let (session, app, host) = start_dash(250)
  let before = session.stats()
  let batches = host.batches.length()
  let placements = host.placements.length()
  app.width.set(120)
  assert_eq(session.flush(), Ok(true))
  // Style is layout input only: no patch, one placement with the new frames.
  assert_eq(host.batches.length(), batches)
  assert_eq(host.placements.length(), placements + 1)
  let f = host.frame_of(4).unwrap()
  assert_eq(f.width, 120)
  let after = session.stats()
  assert_eq(after.view_evals, 1)
  assert_eq(after.taffy_nodes_synced, before.taffy_nodes_synced)
  // The checkbox next to the button moved right by the difference.
  let moved = host.placements[placements]
  assert_true(moved.any(fn(fr) { fr.id == 5 }))
}

///|
test "the layout after targeted updates equals a from-scratch layout" {
  let (session, app, host) = start_dash(60)
  app.width.set(33)
  app.title.set("a title long enough to matter for the layout of the toolbar")
  assert_eq(session.flush(), Ok(true))
  app.width.set(200)
  assert_eq(session.flush(), Ok(true))
  let mw = session.mounted.get(0).unwrap()
  let scratch = layout_with(mw.win.root, 800, 600, fn(kind, text, w) {
    Host::measure(host, kind, text, w)
  })
  for f in scratch {
    assert_eq(host.frame_of(f.id), Some(f))
  }
  // And a full commit afterwards finds nothing left to correct.
  let batches = host.batches.length()
  app.runtime.request_commit()
  assert_eq(session.flush(), Ok(true))
  assert_eq(host.batches.length(), batches)
}

///|
test "a view that reads a signal still recommits the whole window" {
  let host = MemoryHost::new(width=800, height=600)
  let app = ReaderApp::new()
  let session = match Session::start(host, app) {
    Ok(s) => s
    Err(_) => panic()
  }
  app.shown.set("changed")
  assert_eq(session.flush(), Ok(true))
  assert_eq(session.stats().view_evals, 2)
  assert_eq(session.stats().full_commits, 1)
  assert_eq(host.batches[host.batches.length() - 1], [SetText(2, "changed")])
  // A signal nobody reads never causes a commit.
  app.unused.set(5)
  assert_false(app.runtime.is_dirty())
  // Bound and view-read changes together: the view wins, one batch.
  app.runtime.batch(fn() {
    app.shown.set("both")
    app.bound.set("bound!")
  })
  assert_eq(session.flush(), Ok(true))
  assert_eq(host.text_of(2), Some("both"))
  assert_eq(host.text_of(3), Some("bound!"))
  assert_eq(session.stats().full_commits, 2)
}

///|
struct ReaderApp {
  runtime : Runtime
  shown : Signal[String]
  bound : Signal[String]
  unused : Signal[Int32]
}

///|
fn ReaderApp::new() -> ReaderApp {
  let runtime = Runtime::new()
  {
    runtime,
    shown: Signal::new(runtime, "start"),
    bound: Signal::new(runtime, "b0"),
    unused: Signal::new(runtime, 0),
  }
}

///|
impl App for ReaderApp with fn runtime(self) {
  self.runtime
}

///|
impl App for ReaderApp with fn view(self) {
  column(1, [label(2, self.shown.get()), label(3, "b0")])
}

///|
impl App for ReaderApp with fn setup(self) {
  self.runtime.bind_text(3, fn() { self.bound.get() })
}

///|
test "bound values survive a full commit and the diff stays minimal" {
  let host = MemoryHost::new(width=800, height=600)
  let app = ReaderApp::new()
  let session = match Session::start(host, app) {
    Ok(s) => s
    Err(_) => panic()
  }
  app.bound.set("b1")
  assert_eq(session.flush(), Ok(true))
  assert_eq(host.batches[host.batches.length() - 1], [SetText(3, "b1")])
  // The view re-runs (it returns the static "b0" for label 3) but the bound
  // value is merged in: no SetText back to "b0".
  app.shown.set("s1")
  assert_eq(session.flush(), Ok(true))
  assert_eq(host.batches[host.batches.length() - 1], [SetText(2, "s1")])
  assert_eq(host.text_of(3), Some("b1"))
  app.bound.set("b0")
  assert_eq(session.flush(), Ok(true))
  assert_eq(host.batches[host.batches.length() - 1], [SetText(3, "b0")])
}

///|
test "user edits of a bound input are recorded and not echoed" {
  let host = MemoryHost::new(width=400, height=300)
  let app = EchoApp::new()
  host.type_text(2, "abc")
  let session = match Session::start(host, app) {
    Ok(s) => s
    Err(_) => panic()
  }
  assert_eq(session.pump(), Ok(true))
  assert_eq(app.name.get(), "abc")
  assert_eq(host.text_of(2), Some("abc"))
  assert_eq(host.text_of(3), Some("Hello abc"))
  // Mount, then one batch for the greeting only: the input was not rewritten.
  assert_eq(host.batches[host.batches.length() - 1], [SetText(3, "Hello abc")])
  for b in host.batches {
    assert_false(b.contains(SetText(2, "abc")))
  }
}

///|
struct EchoApp {
  runtime : Runtime
  name : Signal[String]
}

///|
fn EchoApp::new() -> EchoApp {
  let runtime = Runtime::new()
  { runtime, name: Signal::new(runtime, ""), }
}

///|
impl App for EchoApp with fn runtime(self) {
  self.runtime
}

///|
impl App for EchoApp with fn view(_) {
  column(1, [input(2, ""), label(3, "Hello ")])
}

///|
impl App for EchoApp with fn setup(self) {
  let rt = self.runtime
  rt.bind_text(2, fn() { self.name.get() })
  let greeting = Memo::new(rt, fn() { "Hello " + self.name.get() })
  rt.bind_text(3, fn() { greeting.get() })
}

///|
impl App for EchoApp with fn on_event(self, event) {
  match event {
    TextChanged(2, t) => self.name.set(t)
    _ => ()
  }
}

///|
test "an invalid bound value is rejected like an invalid tree" {
  let (session, app, host) = start_dash(1)
  app.title.set("bad\u{0}text")
  assert_eq(session.flush(), Err(InvalidTree(TextHasNul(2))))
  assert_true(host.is_closed())
  assert_true(session.is_finished())
  let (session2, app2, host2) = start_dash(1)
  app2.cursor.set("nope")
  assert_eq(session2.flush(), Err(InvalidTree(UnknownCursor(4, "nope"))))
  assert_true(host2.is_closed())
}

///|
test "finishing the session disposes the app scope" {
  let (session, app, _) = start_dash(3)
  assert_eq(app.title.observer_count(), 1)
  session.finish()
  assert_eq(app.title.observer_count(), 0)
  assert_eq(app.flag.observer_count(), 0)
}
