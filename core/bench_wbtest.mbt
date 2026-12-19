///|
/// Build a realistic desktop tree with `rows` sections inside a scroll
/// container, roughly `5 * rows + 3` nodes total (each section is a row with
/// a label, button, checkbox and input), plus a live counter label at the top
/// whose text changes with `tick`.
fn build_bench_tree(rows : Int32, tick : Int32) -> Element {
  let items : Array[Element] = []
  let mut id : Int32 = 10
  for i = 0; i < rows; i = i + 1 {
    let row_id = id
    id = id + 1
    let lbl_id = id
    id = id + 1
    let btn_id = id
    id = id + 1
    let chk_id = id
    id = id + 1
    let inp_id = id
    id = id + 1
    items.push(
      row(
        row_id,
        [
          label(lbl_id, "Item \{i}"),
          button(btn_id, "Edit", style=Style::flex(1)),
          checkbox(chk_id, "On", checked=i % 2 == 0),
          input(inp_id, "value-\{i}", style=Style::flex(1)),
        ],
        style={ ..Style::new(), gap: gap_all(6.0), },
      ),
    )
  }
  column(
    1,
    [
      label(2, "Count: \{tick}"),
      scroll(3, items, style={ ..Style::flex(1), gap: gap_all(4.0), }),
    ],
    style={ ..Style::new(), padding: edges_all(12.0), gap: gap_all(8.0), },
  )
}

///|
/// Build a CSS Grid tree with `rows` rows x 4 columns inside a scroll container
/// (`4 * rows + 4` nodes total, e.g. 125 rows = 504 nodes).
fn build_grid_bench_tree(rows : Int32, tick : Int32) -> Element {
  let cells : Array[Element] = []
  let mut id : Int32 = 10
  for i = 0; i < rows; i = i + 1 {
    let lbl_id = id
    id = id + 1
    let btn_id = id
    id = id + 1
    let chk_id = id
    id = id + 1
    let inp_id = id
    id = id + 1
    cells.push(label(lbl_id, "Item \{i}"))
    cells.push(button(btn_id, "Edit"))
    cells.push(checkbox(chk_id, "On", checked=i % 2 == 0))
    cells.push(input(inp_id, "value-\{i}"))
  }
  column(
    1,
    [
      label(2, "Count: \{tick}"),
      scroll(
        3,
        [
          grid(
            4,
            cells,
            style=Style::grid(
              [track_px(80.0), track_fr(1.0), track_px(60.0), track_fr(2.0)],
              gap=gap_xy(6.0, 4.0),
            ),
          ),
        ],
        style=Style::flex(1),
      ),
    ],
    style={ ..Style::new(), padding: edges_all(12.0), gap: gap_all(8.0), },
  )
}

///|
/// Build a tree with the exact shape and size (13 nodes) of `examples/counter`.
fn build_sample_tree(tick : Int32) -> Element {
  column(
    1,
    [
      label(2, "Count: \{tick}"),
      row(
        6,
        [
          button(3, "Increment", style=Style::flex(1)),
          button(7, "Reset", style=Style::flex(1)),
        ],
        style={ ..Style::new(), gap: gap_all(8.0), },
      ),
      input(4, "Luna"),
      label(5, "Hello, Luna!"),
      scroll(
        8,
        [
          checkbox(9, "Shout", checked=false),
          toggle(10, "Lock counter", checked=false),
          textarea(11, "Notes line 1\nNotes line 2"),
          label(12, "Notes length: 25"),
          label(
            13, "Ctrl/Cmd+R resets, Esc jumps to the name field, Tab moves focus.",
          ),
        ],
        style={ ..Style::flex(1), gap: gap_all(8.0), },
      ),
    ],
    style={ ..Style::new(), padding: edges_all(12.0), gap: gap_all(8.0), },
  )
}

///|
fn bench_commit(it : @bench.T, build : (Int32) -> Element) -> Unit {
  let host = MemoryHost::new(width=800, height=600)
  let mut tree = build(0)
  let _ = Host::apply(host, initial(tree))
  let placer = Placer::new()
  let _ = placer.relayout_window(host, 0, tree)
  let mut tick : Int32 = 1
  it.bench(fn() {
    tick = tick + 1
    let next = build(tick)
    let valid = validate(next)
    let patches = update(tree, next)
    tree = next
    let ok = placer.relayout_window(host, 0, tree)
    it.keep((valid, patches.length(), ok))
  })
}

///|
fn bench_stages(it : @bench.T, rows : Int32, stage : String) -> Unit {
  let old = build_bench_tree(rows, 0)
  let next = build_bench_tree(rows, 1)
  let host = MemoryHost::new(width=800, height=600)
  let _ = Host::apply(host, initial(old))
  let placer = Placer::new()
  let _ = placer.relayout_window(host, 0, old)
  let mut tick : Int32 = 1
  match stage {
    "view" =>
      it.bench(fn() {
        tick = tick + 1
        it.keep(build_bench_tree(rows, tick))
      })
    "validate" => it.bench(fn() { it.keep(validate(next)) })
    "diff" => it.bench(fn() { it.keep(update(old, next)) })
    "relayout" =>
      it.bench(fn() {
        let t = if tick % 2 == 0 { old } else { next }
        tick = tick + 1
        it.keep(placer.relayout_window(host, 0, t))
      })
    _ => ()
  }
}

///|
test "commit: sample (13 nodes)" (it : @bench.T) {
  bench_commit(it, build_sample_tree)
}

///|
test "commit: 103 nodes (20 rows)" (it : @bench.T) {
  bench_commit(it, fn(t) { build_bench_tree(20, t) })
}

///|
test "commit: 503 nodes (100 rows)" (it : @bench.T) {
  bench_commit(it, fn(t) { build_bench_tree(100, t) })
}

///|
test "commit: 1003 nodes (200 rows)" (it : @bench.T) {
  bench_commit(it, fn(t) { build_bench_tree(200, t) })
}

///|
test "stage view: 503 nodes" (it : @bench.T) {
  bench_stages(it, 100, "view")
}

///|
test "stage validate: 503 nodes" (it : @bench.T) {
  bench_stages(it, 100, "validate")
}

///|
test "stage diff: 503 nodes" (it : @bench.T) {
  bench_stages(it, 100, "diff")
}

///|
test "stage relayout (warm cache): 503 nodes" (it : @bench.T) {
  bench_stages(it, 100, "relayout")
}

///|
test "commit: grid 504 nodes (125x4)" (it : @bench.T) {
  bench_commit(it, fn(t) { build_grid_bench_tree(125, t) })
}

///|
/// An app for the session-level before/after comparison. `bound == false`:
/// the view reads the `tick` signal, so every update evaluates the view,
/// validates and diffs the whole tree and relayouts (the pre-reactive path).
/// `bound == true`: the view is static and one binding (`bind_text` or
/// `bind_style` on label 2) carries the change, so an update touches that one
/// node only. `style_mode` changes the label's width instead of its text.
struct BenchApp {
  runtime : Runtime
  rows : Int32
  tick : Signal[Int32]
  bound : Bool
  style_mode : Bool
}

///|
fn BenchApp::new(rows : Int32, bound : Bool, style_mode : Bool) -> BenchApp {
  let runtime = Runtime::new()
  { runtime, rows, tick: Signal::new(runtime, 0), bound, style_mode, }
}

///|
fn BenchApp::label_style(tick : Int32) -> Style {
  Style::wide(100 + tick % 50)
}

///|
impl App for BenchApp with fn runtime(self) {
  self.runtime
}

///|
impl App for BenchApp with fn view(self) {
  let tree = build_bench_tree(self.rows, 0)
  if self.bound {
    tree
  } else if self.style_mode {
    let t = self.tick.get()
    column(
      1,
      [label(2, "Count: 0", style=BenchApp::label_style(t)), tree.children[1]],
      style=tree.style,
    )
  } else {
    build_bench_tree(self.rows, self.tick.get())
  }
}

///|
impl App for BenchApp with fn setup(self) {
  if self.bound {
    if self.style_mode {
      self.runtime.bind_style(2, fn() { BenchApp::label_style(self.tick.get()) })
    } else {
      self.runtime.bind_text(2, fn() { "Count: \{self.tick.get()}" })
    }
  }
}

///|
fn bench_session(
  it : @bench.T,
  rows : Int32,
  bound : Bool,
  style_mode : Bool,
) -> Unit raise {
  let host = MemoryHost::new(width=800, height=600)
  let app = BenchApp::new(rows, bound, style_mode)
  let session = match Session::start(host, app) {
    Ok(s) => s
    Err(_) => panic()
  }
  let mut tick : Int32 = 0
  it.bench(fn() {
    tick = tick + 1
    app.tick.set(tick)
    it.keep(session.flush())
  })
  // Sanity: the two paths do the same amount of work per update.
  let stats = session.stats()
  if bound {
    assert_eq(stats.view_evals, 1)
  }
}

///|
test "session text update, whole-tree rebuild+diff: 103 nodes" (it : @bench.T) {
  bench_session(it, 20, false, false)
}

///|
test "session text update, fine-grained binding: 103 nodes" (it : @bench.T) {
  bench_session(it, 20, true, false)
}

///|
test "session text update, whole-tree rebuild+diff: 503 nodes" (it : @bench.T) {
  bench_session(it, 100, false, false)
}

///|
test "session text update, fine-grained binding: 503 nodes" (it : @bench.T) {
  bench_session(it, 100, true, false)
}

///|
test "session text update, whole-tree rebuild+diff: 1003 nodes" (it : @bench.T) {
  bench_session(it, 200, false, false)
}

///|
test "session text update, fine-grained binding: 1003 nodes" (it : @bench.T) {
  bench_session(it, 200, true, false)
}

///|
test "session style update, whole-tree rebuild+diff: 103 nodes" (it : @bench.T) {
  bench_session(it, 20, false, true)
}

///|
test "session style update, fine-grained binding: 103 nodes" (it : @bench.T) {
  bench_session(it, 20, true, true)
}

///|
test "session style update, whole-tree rebuild+diff: 503 nodes" (it : @bench.T) {
  bench_session(it, 100, false, true)
}

///|
test "session style update, fine-grained binding: 503 nodes" (it : @bench.T) {
  bench_session(it, 100, true, true)
}

///|
test "session style update, whole-tree rebuild+diff: 1003 nodes" (it : @bench.T) {
  bench_session(it, 200, false, true)
}

///|
test "session style update, fine-grained binding: 1003 nodes" (it : @bench.T) {
  bench_session(it, 200, true, true)
}

///|
/// Reactive graph micro-benchmarks: one signal write that reaches a memo and
/// `n` effects, and a diamond.
fn bench_fanout(it : @bench.T, n : Int32) -> Unit {
  let rt = Runtime::new()
  let s = Signal::new(rt, 0)
  let m = Memo::new(rt, fn() { s.get() % 1000 })
  let sink = Ref(0)
  for _ in 0..<n {
    let _ = Effect::new(rt, fn() { sink.val += m.get() })
  }
  let mut v = 0
  it.bench(fn() {
    v = v + 1
    s.set(v)
    it.keep(sink.val)
  })
}

///|
test "graph: one write, memo and 100 effects" (it : @bench.T) {
  bench_fanout(it, 100)
}

///|
test "graph: one write, memo and 1000 effects" (it : @bench.T) {
  bench_fanout(it, 1000)
}
