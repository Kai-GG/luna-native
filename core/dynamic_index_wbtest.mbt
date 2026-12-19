///|
#derive(Eq)
struct Entry {
  id : Int
  name : String
}

///|
struct Ranked {
  runtime : Runtime
  items : Signal[Array[Entry]]
  show_pair : Signal[Bool]
  title : Signal[String]
}

///|
fn Ranked::new(items : Array[Entry]) -> Ranked {
  let runtime = Runtime::new()
  {
    runtime,
    items: Signal::new(runtime, items),
    show_pair: Signal::new(runtime, false),
    title: Signal::new(runtime, "first"),
  }
}

///|
impl App for Ranked with fn runtime(self) {
  self.runtime
}

///|
impl App for Ranked with fn view(_) {
  column(1, [column(2, []), column(3, [])])
}

///|
impl App for Ranked with fn setup(self) {
  let rt = self.runtime
  rt.for_each_indexed(
    2,
    fn() { self.items.get() },
    fn(e) { e.id },
    fn(item, index) {
      let id = rt.new_id()
      rt.bind_text(id, fn() { "#\{index() + 1} \{item().name}" })
      label(id, "")
    },
  )
  rt.show_many(
    3,
    fn() { self.show_pair.get() },
    fn() { [label(rt.new_id(), "one"), label(rt.new_id(), "two")] },
    else_=fn() { [] },
  )
  rt.bind_window_title(0, fn() { "Title: \{self.title.get()}" })
}

///|
fn texts_under(host : MemoryHost, id : Int) -> Array[String] {
  let out : Array[String] = []
  match host.children_of(id) {
    Some(kids) =>
      for k in kids {
        out.push(host.text_of(k).unwrap_or(""))
      }
    None => ()
  }
  out
}

///|
fn start_ranked() -> (Session[MemoryHost, Ranked], Ranked, MemoryHost) {
  let host = MemoryHost::new(width=600, height=400)
  let app = Ranked::new([
    { id: 1, name: "a" },
    { id: 2, name: "b" },
    { id: 3, name: "c" },
  ])
  match Session::start(host, app) {
    Ok(s) => (s, app, host)
    Err(_) => panic()
  }
}

///|
test "for_each_indexed: the index accessor follows reordering without recreating rows" {
  let (session, app, host) = start_ranked()
  assert_eq(texts_under(host, 2), ["#1 a", "#2 b", "#3 c"])
  let before = session.stats()
  app.items.set([
    { id: 3, name: "c" },
    { id: 1, name: "a" },
    { id: 2, name: "b" },
  ])
  assert_eq(session.flush(), Ok(true))
  assert_eq(texts_under(host, 2), ["#1 c", "#2 a", "#3 b"])
  let after = session.stats()
  assert_eq(after.view_evals, before.view_evals)
  assert_eq(after.full_commits, before.full_commits)
}

///|
test "for_each_indexed: removing a row shifts the indexes of the rows behind it" {
  let (session, app, host) = start_ranked()
  app.items.set([{ id: 1, name: "a" }, { id: 3, name: "c" }])
  assert_eq(session.flush(), Ok(true))
  assert_eq(texts_under(host, 2), ["#1 a", "#2 c"])
}

///|
test "show_many: a fragment branch mounts all its elements in order and disposes them" {
  let (session, app, host) = start_ranked()
  assert_eq(texts_under(host, 3), [])
  app.show_pair.set(true)
  assert_eq(session.flush(), Ok(true))
  assert_eq(texts_under(host, 3), ["one", "two"])
  app.show_pair.set(false)
  assert_eq(session.flush(), Ok(true))
  assert_eq(texts_under(host, 3), [])
}

///|
test "bind_window_title: sets the title at start and once per change" {
  let (session, app, host) = start_ranked()
  assert_eq(host.title_of(0), Some("Title: first"))
  let batches = host.batches.length()
  app.title.set("second")
  assert_eq(session.flush(), Ok(true))
  assert_eq(host.title_of(0), Some("Title: second"))
  assert_eq(host.batches.length(), batches + 1)
  assert_eq(host.batches[batches], [SetTitle(0, "Title: second")])
  // an equal value sends nothing
  app.title.set("second")
  assert_eq(session.flush(), Ok(true))
  assert_eq(host.batches.length(), batches + 1)
  let stats = session.stats()
  assert_eq(stats.view_evals, 1)
  assert_eq(stats.full_commits, 0)
}

///|
test "bind_window_title: NUL characters are stripped so the host accepts the title" {
  let (session, app, host) = start_ranked()
  app.title.set("a\u{0}b")
  assert_eq(session.flush(), Ok(true))
  assert_eq(host.title_of(0), Some("Title: ab"))
}
