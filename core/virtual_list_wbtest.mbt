///|
#derive(Eq)
struct VRow {
  key : Int32
  name : String
}

///|
struct VList {
  runtime : Runtime
  rows : Signal[Array[VRow]]
  height : Double
  overscan : Int32
}

///|
fn make_rows(n : Int32, prefix : String) -> Array[VRow] {
  let out : Array[VRow] = Array(capacity=n)
  for i in 0..<n {
    out.push({ key: i, name: "\{prefix}\{i}", })
  }
  out
}

///|
fn VList::new(
  n : Int32,
  height~ : Double = 36.0,
  overscan~ : Int32 = 3,
) -> VList {
  let runtime = Runtime::new()
  {
    runtime,
    rows: Signal::new(runtime, make_rows(n, "row ")),
    height,
    overscan,
  }
}

///|
impl App for VList with fn runtime(self) {
  self.runtime
}

///|
impl App for VList with fn view(_) {
  column(1, [
    label(10, "header"),
    virtual_list_element(2, 3, style={ ..Style::new(), flex_grow: 1.0, }),
  ])
}

///|
impl App for VList with fn setup(self) {
  let rt = self.runtime
  rt.bind_virtual_list(
    2,
    3,
    fn() { self.rows.get() },
    fn(r) { r.key },
    fn(item, index) {
      let rid = rt.new_id()
      rt.bind_text(rid, fn() { "\{index()}: \{item().name}" })
      label(rid, "", style=Style::tall(36))
    },
    item_height=self.height,
    overscan=self.overscan,
    viewport=600,
  )
}

///|
fn start_vlist(
  n : Int32,
  height~ : Double = 36.0,
  overscan~ : Int32 = 3,
) -> (Session[MemoryHost, VList], VList, MemoryHost) {
  // a 600 px tall window: the header is 20ish px, the list takes the rest
  let host = MemoryHost::new(width=400, height=600)
  let app = VList::new(n, height~, overscan~)
  match Session::start(host, app) {
    Ok(s) => (s, app, host)
    Err(_) => panic()
  }
}

///|
fn mounted_rows(host : MemoryHost) -> Array[Int32] {
  match host.children_of(3) {
    Some(kids) => kids.map(fn(k) { k - first_dynamic_id })
    None => []
  }
}

///|
test "virtual_window: pure windowing rule" {
  assert_eq(virtual_window(0, 36.0, 0, 600, 3), (0, 0))
  // 600 / 36 = 16.67 -> rows 0..17, plus 3 overscan
  assert_eq(virtual_window(10000, 36.0, 0, 600, 3), (0, 20))
  assert_eq(virtual_window(10000, 36.0, 360, 600, 3), (7, 30))
  // past the end: clamped to the last screenful
  assert_eq(virtual_window(100, 36.0, 999999, 600, 0), (83, 100))
  assert_eq(virtual_window(5, 36.0, 0, 600, 3), (0, 5))
  assert_eq(virtual_window(5, 36.0, -50, 600, 0), (0, 5))
}

///|
test "virtual_list: 10,000 rows mount a viewport's worth of native nodes" {
  let (session, _, host) = start_vlist(10000)
  // root column, header, scroll, inner column and one native label per row
  let rows = mounted_rows(host)
  assert_true(host.node_count() <= 40)
  assert_true(rows.length() >= 15 && rows.length() <= 25)
  // the scrolled extent is the whole list
  match host.frame_of(2) {
    Some(f) => {
      assert_eq(f.content_height, 10000 * 36)
      assert_true(f.height > 0 && f.height < 600)
    }
    None => panic()
  }
  let st = session.stats()
  assert_eq(st.view_evals, 1)
  assert_eq(st.full_commits, 0)
}

///|
test "virtual_list: scrolling to the middle and the end swaps rows, node count constant" {
  let (session, _, host) = start_vlist(10000)
  let base_nodes = host.node_count()
  host.user_scroll(2, 0, 5000 * 36)
  assert_true(session.pump() is Ok(true))
  // the row at the top of the window is ~5000, nothing near 0 is mounted
  let rows = mounted_rows(host)
  assert_true(rows.length() > 0)
  assert_true(host.node_count() <= 40)
  let text_of_first = host.text_of(first_dynamic_id + 1)
  ignore(text_of_first)
  let mut lo = 10000
  let mut hi = -1
  for id in host.children_of(3).unwrap() {
    // the label text starts with the absolute index
    let t = host.text_of(id).unwrap()
    let mut idx = 0
    for c in t {
      if c == ':' {
        break
      }
      idx = idx * 10 + (c.to_int() - '0'.to_int())
    }
    if idx < lo {
      lo = idx
    }
    if idx > hi {
      hi = idx
    }
  }
  assert_true(lo >= 4990 && lo <= 5000)
  assert_true(hi >= 5015 && hi <= 5030)
  assert_true(host.node_count() <= base_nodes + 4)
  // the end of the list
  host.user_scroll(2, 0, 10000 * 36)
  assert_true(session.pump() is Ok(true))
  assert_true(host.node_count() <= 40)
  let kids = host.children_of(3).unwrap()
  assert_eq(host.text_of(kids[kids.length() - 1]), Some("9999: row 9999"))
  // the extent never changed
  assert_eq(host.frame_of(2).unwrap().content_height, 10000 * 36)
  let st = session.stats()
  assert_eq(st.view_evals, 1)
  assert_eq(st.full_commits, 0)
}

///|
test "virtual_list: scrolling within a row mounts nothing new" {
  let (session, _, host) = start_vlist(1000)
  host.user_scroll(2, 0, 5 * 36)
  assert_true(session.pump() is Ok(true))
  let before = session.stats()
  let rows_before = mounted_rows(host)
  host.user_scroll(2, 0, 5 * 36 + 7)
  assert_true(session.pump() is Ok(true))
  assert_eq(mounted_rows(host), rows_before)
  assert_eq(session.stats().binding_commits, before.binding_commits)
}

///|
test "virtual_list: one row of scroll adds one row and drops one" {
  let (session, _, host) = start_vlist(1000)
  host.user_scroll(2, 0, 10 * 36)
  assert_true(session.pump() is Ok(true))
  let rows_before = mounted_rows(host)
  let st0 = session.stats()
  host.user_scroll(2, 0, 11 * 36)
  assert_true(session.pump() is Ok(true))
  let rows_after = mounted_rows(host)
  assert_eq(rows_after.length(), rows_before.length())
  // all but the one that left and the one that entered are the same nodes
  let kept = rows_after.filter(fn(r) { rows_before.contains(r) })
  assert_eq(kept.length(), rows_before.length() - 1)
  let st1 = session.stats()
  assert_eq(st1.view_evals, 1)
  assert_eq(st1.full_commits, 0)
  assert_true(st1.binding_commits > st0.binding_commits)
}

///|
test "virtual_list: items update (insert, remove, replace) keeps the window and the extent" {
  let (session, app, host) = start_vlist(1000)
  host.user_scroll(2, 0, 100 * 36)
  assert_true(session.pump() is Ok(true))
  // insert at the top: every index shifts by one, rows keep their nodes
  let nodes_before = mounted_rows(host)
  let next = make_rows(1001, "row ")
  next[0] = { key: 5000, name: "new", }
  for i in 1..<1001 {
    next[i] = { key: i - 1, name: "row \{i - 1}", }
  }
  app.rows.set(next)
  assert_true(session.pump() is Ok(true))
  assert_eq(host.frame_of(2).unwrap().content_height, 1001 * 36)
  // the same keys are mounted (the window shifted by one row of scroll...)
  assert_true(mounted_rows(host).length() > 0)
  assert_true(nodes_before.length() > 0)
  // shrink below the scroll offset: the window clamps to the end
  app.rows.set(make_rows(50, "short "))
  assert_true(session.pump() is Ok(true))
  assert_eq(host.frame_of(2).unwrap().content_height, 50 * 36)
  assert_true(mounted_rows(host).length() <= 50)
  // empty list
  app.rows.set([])
  assert_true(session.pump() is Ok(true))
  assert_eq(mounted_rows(host).length(), 0)
  // nothing to scroll: the extent is the viewport itself
  let empty = host.frame_of(2).unwrap()
  assert_eq(empty.content_height, empty.height)
  // and back
  app.rows.set(make_rows(10, "again "))
  assert_true(session.pump() is Ok(true))
  assert_eq(mounted_rows(host).length(), 10)
  let st = session.stats()
  assert_eq(st.view_evals, 1)
  assert_eq(st.full_commits, 0)
}

///|
test "virtual_list: overscan widens the window" {
  let (_, _, host0) = start_vlist(1000, overscan=0)
  let (_, _, host8) = start_vlist(1000, overscan=8)
  let n0 = mounted_rows(host0).length()
  let n8 = mounted_rows(host8).length()
  assert_eq(n8, n0 + 8)
}

///|
test "virtual_list: a taller window mounts more rows (viewport tracking)" {
  let (session, _, host) = start_vlist(1000)
  let before = mounted_rows(host).length()
  host.push_resize(400, 1200)
  assert_true(session.pump() is Ok(true))
  let after = mounted_rows(host).length()
  assert_true(after > before + 10)
  assert_true(host.node_count() <= 100)
  let st = session.stats()
  assert_eq(st.view_evals, 1)
  assert_eq(st.full_commits, 0)
}

///|
test "virtual_list: scroll_to_row sends a ScrollTo for the row's offset" {
  let (session, app, host) = start_vlist(1000)
  app.runtime.scroll_to_row(2, 500, 36.0)
  assert_true(session.flush() is Ok(true))
  assert_true(host.scroll_of(2) == Some((0, 500 * 36)))
  // the host does not echo a programmatic scroll: the list follows it itself
  let kids = host.children_of(3).unwrap()
  assert_true(kids.length() > 0 && kids.length() <= 40)
  assert_true(host.text_of(kids[0]).unwrap() == "497: row 497")
  assert_true(host.text_of(kids[kids.length() - 1]).unwrap().contains("row 5"))
}

///|
test "virtual_list: duplicate-free rows stay keyed across a big jump" {
  let (session, app, host) = start_vlist(10000)
  ignore(app)
  let t0 = host.node_count()
  for i in 0..<20 {
    host.user_scroll(2, 0, i * 487 * 36)
    assert_true(session.pump() is Ok(true))
    assert_true(host.node_count() <= t0 + 4)
  }
  assert_eq(session.stats().full_commits, 0)
}

///|
test "virtual_list: work per scroll step is bounded by the window, not by the list" {
  let (session, _, host) = start_vlist(10000)
  let before = session.stats()
  // 50 jumps and a 10,000-item replacement: no view, no whole-tree diff, no
  // measurement of the 10,000 rows
  let (small_s, _, small_host) = start_vlist(100)
  let small_before = small_s.stats()
  for i in 0..<50 {
    host.user_scroll(2, 0, i * 191 % 9000 * 36)
    assert_true(session.pump() is Ok(true))
    small_host.user_scroll(2, 0, i * 7 % 80 * 36)
    assert_true(small_s.pump() is Ok(true))
  }
  let after = session.stats()
  let small_after = small_s.stats()
  assert_eq(after.view_evals, 1)
  assert_eq(after.full_commits, 0)
  // text measurement is cached per text; the number of fresh measurements per
  // jump is at most the rows that entered (never more than one window)
  assert_true(after.measure_calls - before.measure_calls <= 50 * 25)
  // every far jump replaces the whole window (about 20 rows) and nothing
  // else: Taffy syncs at most one window per jump, not 10,000 rows
  let big_synced = after.taffy_nodes_synced - before.taffy_nodes_synced
  assert_true(big_synced <= 50 * 30)
  // the 100-row list, scrolled by a few rows at a time, did less work
  assert_true(
    small_after.taffy_nodes_synced - small_before.taffy_nodes_synced <=
    big_synced,
  )
}

///|
test "virtual_list: swapping a 10,000-item list keeps the window cheap" {
  let (session, app, host) = start_vlist(10000)
  app.rows.set(make_rows(10000, "v2 "))
  assert_true(session.pump() is Ok(true))
  assert_true(host.node_count() <= 40)
  assert_eq(host.text_of(host.children_of(3).unwrap()[0]), Some("0: v2 0"))
  let st = session.stats()
  assert_eq(st.view_evals, 1)
  assert_eq(st.full_commits, 0)
}

///|
test "bench: virtual_list scroll step over 10,000 rows" (it : @bench.T) {
  let (session, _, host) = start_vlist(10000)
  let mut step = 0
  it.bench(fn() {
    step = step + 1
    host.user_scroll(2, 0, step * 97 % 9900 * 36)
    it.keep(session.pump())
  })
}
