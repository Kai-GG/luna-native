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
        style={ ..Style::new(), gap: 6, },
      ),
    )
  }
  column(
    1,
    [
      label(2, "Count: \{tick}"),
      scroll(3, items, style={ ..Style::flex(1), gap: 4, }),
    ],
    style={ ..Style::new(), padding: Insets::all(12), gap: 8, },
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
        style={ ..Style::new(), gap: 8, },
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
          label(13, "Ctrl/Cmd+R resets, Esc jumps to the name field, Tab moves focus."),
        ],
        style={ ..Style::flex(1), gap: 8, },
      ),
    ],
    style={ ..Style::new(), padding: Insets::all(12), gap: 8, },
  )
}

///|
fn bench_commit(
  it : @bench.T,
  build : (Int32) -> Element,
) -> Unit {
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
fn bench_stages(
  it : @bench.T,
  rows : Int32,
  stage : String,
) -> Unit {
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
