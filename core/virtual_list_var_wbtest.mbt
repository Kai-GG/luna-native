///|
fn naive_offset(hs : Array[Int32], i : Int32) -> Int32 {
  let mut s = 0
  for j in 0..<i {
    s += hs[j]
  }
  s
}

///|
test "height index: offsets, rows above and the row at an offset" {
  let idx = HeightIndex::new(5, 10.0)
  assert_eq(idx.count(), 5)
  assert_eq(idx.total(), 50)
  assert_eq(idx.offset(0), 0)
  assert_eq(idx.offset(3), 30)
  assert_eq(idx.offset(5), 50)
  assert_eq(idx.offset(99), 50)
  assert_true(idx.set_height(2, 40.0))
  assert_true(!idx.set_height(2, 40.0))
  assert_true(!idx.set_height(7, 40.0))
  assert_eq(idx.total(), 80)
  assert_eq(idx.offset(3), 60)
  // the row that contains an offset; a boundary belongs to the row below it
  assert_eq(idx.index_at(0), 0)
  assert_eq(idx.index_at(19), 1)
  assert_eq(idx.index_at(20), 2)
  assert_eq(idx.index_at(59), 2)
  assert_eq(idx.index_at(60), 3)
  assert_eq(idx.index_at(1000), 4)
  assert_eq(idx.index_at(-5), 0)
  assert_eq(idx.rows_above(60), 3)
  // heights are whole pixels, at least one
  assert_true(idx.set_height(0, 0.2))
  assert_eq(idx.height(0), 1)
  assert_true(idx.set_height(0, 2.6))
  assert_eq(idx.height(0), 3)
  let empty = HeightIndex::new(0, 10.0)
  assert_eq(empty.index_at(5), -1)
  assert_eq(empty.total(), 0)
  assert_eq(virtual_window_var(empty, 0, 600, 3), (0, 0))
}

///|
test "height index: agrees with a naive prefix sum over many changes" {
  let n = 777
  let naive : Array[Int32] = Array::make(n, 0)
  let idx = HeightIndex::new(n, 1.0)
  let mut seed = 12345
  let next = fn() {
    seed = (seed * 1103515245 + 12345) & 0x7fffffff
    seed
  }
  for i in 0..<n {
    naive[i] = 1
  }
  for _ in 0..<2000 {
    let i = next() % n
    let h = 1 + next() % 90
    naive[i] = h
    ignore(idx.set_height(i, h.to_double()))
  }
  assert_eq(idx.total(), naive_offset(naive, n))
  for _ in 0..<500 {
    let i = next() % (n + 1)
    assert_eq(idx.offset(i), naive_offset(naive, i))
    let y = next() % (idx.total() + 50)
    // the row containing y, by scanning
    let mut want = n - 1
    let mut acc = 0
    for j in 0..<n {
      if y < acc + naive[j] {
        want = j
        break
      }
      acc += naive[j]
    }
    assert_eq(idx.index_at(y), want)
  }
  // rebuilding keeps the same answers
  idx.reset(n, fn(i) { naive[i].to_double() })
  assert_eq(idx.total(), naive_offset(naive, n))
}

///|
test "virtual_window_var: matches the fixed rule for equal heights" {
  for total in [0, 1, 5, 100, 10000] {
    for scroll in [0, 7, 360, 5000, 999999] {
      for over in [0, 3] {
        let idx = HeightIndex::new(total, 36.0)
        assert_eq(
          virtual_window_var(idx, scroll, 600, over),
          virtual_window(total, 36.0, scroll, 600, over),
        )
      }
    }
  }
}

///|
#derive(Eq)
struct VarRow {
  key : Int32
  lines : Int32
}

///|
struct VarList {
  runtime : Runtime
  rows : Signal[Array[VarRow]]
  mut handle : VirtualListHandle[Int32]?
  stick : Bool
  mode : Int32
}

///|
fn var_rows(n : Int32) -> Array[VarRow] {
  let out : Array[VarRow] = []
  for i in 0..<n {
    out.push({ key: i, lines: 1 + i % 5, })
  }
  out
}

///|
fn var_height(lines : Int32) -> Double {
  (10 + lines * 12).to_double()
}

///|
impl App for VarList with fn runtime(self) {
  self.runtime
}

///|
impl App for VarList with fn view(_) {
  column(1, [
    label(10, "header"),
    virtual_list_element(2, 3, style={ ..Style::new(), flex_grow: 1.0, }),
  ])
}

///|
impl App for VarList with fn setup(self) {
  let rt = self.runtime
  let stick = self.stick
  let render = fn(item : () -> VarRow, index : () -> Int32) -> Element {
    let rid = rt.new_id()
    rt.bind_text(rid, fn() { "\{index()}: \{item().key}" })
    label(rid, "")
  }
  let render_lines = fn(item : () -> VarRow, _ : () -> Int32) -> Element {
    // as tall as its content: one label per line
    let rid = rt.new_id()
    let lid = rt.new_id()
    rt.bind_style(lid, fn() { Style::tall(12 * item().lines) })
    column(rid, [label(lid, "line", style=Style::tall(12 * item().lines))])
  }
  self.handle = Some(
    match self.mode {
      0 =>
        rt.bind_virtual_list_var(
          2,
          3,
          fn() { self.rows.get() },
          fn(r) { r.key },
          render,
          estimate_height=fn(i) { var_height(1 + i % 5) },
          stick_to_bottom=fn() { stick },
          viewport=600,
        )
      _ =>
        rt.bind_virtual_list_var(
          2,
          3,
          fn() { self.rows.get() },
          fn(r) { r.key },
          render_lines,
          default_height=22.0,
          measure=true,
          viewport=600,
        )
    },
  )
}

///|
fn start_var(
  n : Int32,
  measure~ : Bool = false,
  stick~ : Bool = false,
) -> (Session[MemoryHost, VarList], VarList, MemoryHost) {
  let host = MemoryHost::new(width=400, height=600)
  let runtime = Runtime::new()
  let app : VarList = {
    runtime,
    rows: Signal::new(runtime, var_rows(n)),
    handle: None,
    stick,
    mode: if measure {
      1
    } else {
      0
    },
  }
  match Session::start(host, app) {
    Ok(s) => (s, app, host)
    Err(_) => panic()
  }
}

///|
fn mounted_keys(host : MemoryHost) -> Array[Int32] {
  match host.children_of(3) {
    Some(kids) =>
      kids.map(fn(k) {
        let t = host.text_of(k).unwrap_or("")
        let mut idx = 0
        for c in t {
          if c == ':' {
            break
          }
          idx = idx * 10 + (c.to_int() - '0'.to_int())
        }
        idx
      })
    None => []
  }
}

///|
test "virtual_list_var: 10,000 rows of different heights mount a viewport's worth" {
  let (session, app, host) = start_var(10000)
  let h = app.handle.unwrap()
  assert_true(host.node_count() <= 50)
  assert_eq(h.row_count(), 10000)
  let mut want = 0
  for i in 0..<10000 {
    want += var_height(1 + i % 5).to_int()
  }
  assert_eq(h.total_height(), want)
  assert_eq(host.frame_of(2).unwrap().content_height, want)
  let keys = mounted_keys(host)
  assert_true(keys.length() >= 8 && keys.length() <= 40)
  assert_eq(keys[0], 0)
  // each mounted row is exactly its own height
  let kids = host.children_of(3).unwrap()
  for i in 0..<kids.length() {
    assert_eq(host.frame_of(kids[i]).unwrap().height, h.row_height(keys[i]))
  }
  let st = session.stats()
  assert_eq(st.view_evals, 1)
  assert_eq(st.full_commits, 0)
}

///|
test "virtual_list_var: scrolling swaps rows and keeps the node count and the extent" {
  let (session, app, host) = start_var(10000)
  let h = app.handle.unwrap()
  let total = h.total_height()
  let base = host.node_count()
  for y in [123456, 5000, 987, total - 600, 3] {
    host.user_scroll(2, 0, y)
    assert_true(session.pump() is Ok(true))
    assert_true(host.node_count() <= 50)
    assert_true(host.node_count() <= base + 12)
    let keys = mounted_keys(host)
    // the first row that touches the viewport is mounted (minus overscan)
    let clamped = if y > total - 600 { total - 600 } else { y }
    let first = h.row_at(clamped)
    assert_true(keys[0] <= first && keys[0] >= first - 3)
    let (s, e) = h.mounted_range()
    assert_eq(keys[0], s)
    assert_eq(keys[keys.length() - 1], e - 1)
    // the rows cover the viewport
    assert_true(h.row_offset(e) >= clamped + 600 || e == 10000)
    assert_eq(host.frame_of(2).unwrap().content_height, total)
  }
  let st = session.stats()
  assert_eq(st.view_evals, 1)
  assert_eq(st.full_commits, 0)
}

///|
test "virtual_list_var: set_row_height changes one row, the extent and the rows below" {
  let (session, app, host) = start_var(10000)
  let h = app.handle.unwrap()
  let total0 = h.total_height()
  let nodes0 = host.node_count()
  let st0 = session.stats()
  let kids0 = host.children_of(3).unwrap()
  let h2 = h.row_height(2)
  h.set_row_height(2, 200.0)
  assert_true(session.pump() is Ok(true))
  assert_eq(h.total_height(), total0 - h2 + 200)
  assert_eq(h.row_height(2), 200)
  assert_eq(host.frame_of(2).unwrap().content_height, total0 - h2 + 200)
  // the same native rows (fewer fit now that one is taller)
  assert_true(host.children_of(3).unwrap().length() <= kids0.length())
  assert_eq(host.children_of(3).unwrap()[2], kids0[2])
  assert_eq(host.frame_of(kids0[2]).unwrap().height, 200)
  assert_true(host.node_count() <= nodes0)
  let st1 = session.stats()
  assert_eq(st1.view_evals, 1)
  assert_eq(st1.full_commits, 0)
  assert_true(st1.binding_commits > st0.binding_commits)
  // a row far below the viewport: only the extent moves
  let before = host.children_of(3).unwrap()
  h.set_row_height_of(7000, 500.0)
  assert_true(session.pump() is Ok(true))
  assert_eq(host.children_of(3).unwrap(), before)
  assert_eq(
    h.total_height(),
    total0 - h2 + 200 - var_height(1 + 7000 % 5).to_int() + 500,
  )
  // the height follows the key when rows are inserted before it
  let more = var_rows(10000)
  more.insert(0, { key: 20000, lines: 1, })
  app.rows.set(more)
  assert_true(session.pump() is Ok(true))
  assert_eq(h.row_height(7001), 500)
  assert_eq(h.row_count(), 10001)
  // clearing it goes back to the estimate
  h.clear_row_height_of(7000)
  assert_true(session.pump() is Ok(true))
  assert_eq(h.row_height(7001), var_height(1 + 7001 % 5).to_int())
  assert_eq(session.stats().full_commits, 0)
}

///|
test "virtual_list_var: scroll_to_index is exact for variable heights, every alignment" {
  let (session, app, host) = start_var(10000)
  let h = app.handle.unwrap()
  h.scroll_to_index(5000)
  assert_true(session.flush() is Ok(true))
  assert_eq(host.scroll_of(2), Some((0, h.row_offset(5000))))
  let keys = mounted_keys(host)
  assert_true(keys.contains(5000) && keys[0] >= 4995)
  assert_true(host.node_count() <= 50)
  h.scroll_to_index(100, align=ScrollEnd)
  assert_true(session.flush() is Ok(true))
  let vh = h.viewport_height()
  assert_eq(
    host.scroll_of(2),
    Some((0, h.row_offset(100) + h.row_height(100) - vh)),
  )
  h.scroll_to_index(200, align=ScrollCenter)
  assert_true(session.flush() is Ok(true))
  assert_eq(
    host.scroll_of(2),
    Some((0, h.row_offset(200) + h.row_height(200) / 2 - vh / 2)),
  )
  // Nearest leaves a visible row alone and scrolls to a hidden one
  let y_now = host.scroll_of(2).unwrap().1
  h.scroll_to_index(200, align=ScrollNearest)
  assert_true(session.flush() is Ok(true))
  assert_eq(host.scroll_of(2).unwrap().1, y_now)
  h.scroll_to_index(9999, align=ScrollNearest)
  assert_true(session.flush() is Ok(true))
  assert_true(mounted_keys(host).contains(9999))
  // through the runtime, by the container's ID (what TSX scrollToIndex uses)
  app.runtime.scroll_to_index(2, 42)
  assert_true(session.flush() is Ok(true))
  assert_eq(host.scroll_of(2), Some((0, h.row_offset(42))))
  // out of range is clamped, an unknown list is ignored
  h.scroll_to_index(1000000)
  h.scroll_to_index(-4)
  app.runtime.scroll_to_index(99, 1)
  assert_true(session.flush() is Ok(true))
  assert_eq(session.stats().full_commits, 0)
}

///|
test "virtual_list_var: scroll_to_index on a fixed-height list" {
  let (session, app, host) = start_vlist(1000)
  app.runtime.scroll_to_index(2, 500)
  assert_true(session.flush() is Ok(true))
  assert_eq(host.scroll_of(2), Some((0, 500 * 36)))
  app.runtime.scroll_to_index(2, 3, align=ScrollNearest)
  assert_true(session.flush() is Ok(true))
  assert_eq(host.scroll_of(2), Some((0, 3 * 36)))
  app.runtime.scroll_to_index(2, 100, align=ScrollEnd)
  assert_true(session.flush() is Ok(true))
  let y = host.scroll_of(2).unwrap().1
  assert_true(y > 0 && y < 100 * 36)
}

///|
test "virtual_list_var: stick to bottom follows appended and growing rows until the user scrolls away" {
  let (session, app, host) = start_var(200, stick=true)
  let h = app.handle.unwrap()
  assert_true(session.pump() is Ok(true))
  let max0 = h.total_height() - h.viewport_height()
  assert_eq(host.scroll_of(2).unwrap().1, max0)
  assert_true(mounted_keys(host).contains(199))
  // append: the end stays in view
  let rows = var_rows(260)
  app.rows.set(rows)
  assert_true(session.pump() is Ok(true))
  assert_eq(
    host.scroll_of(2).unwrap().1,
    h.total_height() - h.viewport_height(),
  )
  assert_true(mounted_keys(host).contains(259))
  // the last row grows (a streaming message): still at the end
  h.set_row_height(259, 300.0)
  assert_true(session.pump() is Ok(true))
  assert_eq(
    host.scroll_of(2).unwrap().1,
    h.total_height() - h.viewport_height(),
  )
  assert_true(h.is_following())
  assert_true(host.node_count() <= 50)
  // the user scrolls up: appending no longer drags the view down
  host.user_scroll(2, 0, 1000)
  assert_true(session.pump() is Ok(true))
  assert_true(!h.is_following())
  app.rows.set(var_rows(300))
  assert_true(session.pump() is Ok(true))
  assert_eq(host.scroll_of(2).unwrap().1, 1000)
  // scrolling back to the end resumes following
  host.user_scroll(2, 0, h.total_height())
  assert_true(session.pump() is Ok(true))
  assert_true(h.is_following())
  app.rows.set(var_rows(320))
  assert_true(session.pump() is Ok(true))
  assert_eq(
    host.scroll_of(2).unwrap().1,
    h.total_height() - h.viewport_height(),
  )
  // scroll_to_bottom jumps and follows again
  host.user_scroll(2, 0, 0)
  assert_true(session.pump() is Ok(true))
  assert_true(!h.is_following())
  h.scroll_to_bottom()
  assert_true(session.flush() is Ok(true))
  assert_true(h.is_following())
  assert_eq(session.stats().view_evals, 1)
  assert_eq(session.stats().full_commits, 0)
}

///|
test "virtual_list_var: set_stick_to_bottom switches the behaviour at runtime" {
  let (session, app, host) = start_var(200)
  let h = app.handle.unwrap()
  assert_eq(host.scroll_of(2), Some((0, 0)))
  app.rows.set(var_rows(230))
  assert_true(session.pump() is Ok(true))
  assert_eq(host.scroll_of(2), Some((0, 0)))
  h.set_stick_to_bottom(true)
  assert_true(session.pump() is Ok(true))
  assert_eq(
    host.scroll_of(2).unwrap().1,
    h.total_height() - h.viewport_height(),
  )
}

///|
test "virtual_list_var: measured rows feed their placed heights back" {
  let (session, app, host) = start_var(5000, measure=true)
  let h = app.handle.unwrap()
  assert_true(session.pump() is Ok(true))
  // mounted rows are as tall as their content (lines * 12 in 1..5 lines)
  let kids = host.children_of(3).unwrap()
  assert_true(kids.length() > 5 && kids.length() <= 50)
  let (start, _) = h.mounted_range()
  for i in 0..<kids.length() {
    let lines = 1 + (start + i) % 5
    assert_eq(host.frame_of(kids[i]).unwrap().height, lines * 12)
    assert_eq(h.row_height(start + i), lines * 12)
  }
  // the unmounted rows are estimated at the default height
  assert_eq(h.row_height(4000), 22)
  // the extent is the sum of measured rows and the estimates
  assert_eq(host.frame_of(2).unwrap().content_height, h.total_height())
  // growth of a measured row (its item changes: one more line)
  let rows = var_rows(5000)
  rows[start] = { key: start, lines: 9, }
  app.rows.set(rows)
  assert_true(session.pump() is Ok(true))
  assert_eq(h.row_height(start), 108)
  assert_eq(host.frame_of(2).unwrap().content_height, h.total_height())
  // far scroll: rows that were estimated get measured on arrival
  host.user_scroll(2, 0, 3000 * 22)
  assert_true(session.pump() is Ok(true))
  let (s2, e2) = h.mounted_range()
  assert_true(e2 - s2 <= 50)
  for i in s2..<e2 {
    assert_eq(h.row_height(i), (1 + i % 5) * 12)
  }
  assert_true(host.node_count() < 120)
  assert_eq(session.stats().view_evals, 1)
  assert_eq(session.stats().full_commits, 0)
}

///|
test "virtual_list_var: item_heights array and an empty list" {
  let host = MemoryHost::new(width=400, height=600)
  let runtime = Runtime::new()
  let rows : Signal[Array[VarRow]] = Signal::new(runtime, var_rows(50))
  let hs : Signal[Array[Double]] = Signal::new(runtime, Array::make(50, 30.0))
  let holder : Ref[VirtualListHandle[Int32]?] = Ref(None)
  let app : GenericVarApp = {
    runtime,
    setup_fn: fn() {
      holder.val = Some(
        runtime.bind_virtual_list_var(
          2,
          3,
          fn() { rows.get() },
          fn(r) { r.key },
          fn(item, _) {
            let rid = runtime.new_id()
            runtime.bind_text(rid, fn() { "\{item().key}:" })
            label(rid, "")
          },
          item_heights=fn() { hs.get() },
        ),
      )
    },
  }
  let session = match Session::start(host, app) {
    Ok(s) => s
    Err(_) => panic()
  }
  let h = holder.val.unwrap()
  assert_eq(h.total_height(), 50 * 30)
  hs.set(Array::make(50, 44.0))
  assert_true(session.pump() is Ok(true))
  assert_eq(h.total_height(), 50 * 44)
  assert_eq(host.frame_of(2).unwrap().content_height, 50 * 44)
  // a shorter array: the rest use the default
  hs.set([100.0, 100.0])
  assert_true(session.pump() is Ok(true))
  assert_eq(h.total_height(), 200 + 48 * 36)
  rows.set([])
  assert_true(session.pump() is Ok(true))
  assert_eq(h.row_count(), 0)
  assert_eq(host.children_of(3).unwrap().length(), 0)
  assert_eq(session.stats().full_commits, 0)
}

///|
struct GenericVarApp {
  runtime : Runtime
  setup_fn : () -> Unit
}

///|
impl App for GenericVarApp with fn runtime(self) {
  self.runtime
}

///|
impl App for GenericVarApp with fn view(_) {
  column(1, [
    label(10, "header"),
    virtual_list_element(2, 3, style={ ..Style::new(), flex_grow: 1.0, }),
  ])
}

///|
impl App for GenericVarApp with fn setup(self) {
  (self.setup_fn)()
}

///|
test "bench: virtual_list_var scroll step over 10,000 variable rows" (
  it : @bench.T,
) {
  let (session, app, host) = start_var(10000)
  let h = app.handle.unwrap()
  let total = h.total_height()
  let mut step = 0
  it.bench(fn() {
    step = step + 1
    host.user_scroll(2, 0, step * 7919 % (total - 600))
    it.keep(session.pump())
  })
}
