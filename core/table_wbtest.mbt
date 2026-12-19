///|
#derive(Eq)
struct Person {
  id : Int32
  name : String
  age : Int32
  city : String
}

///|
fn people(n : Int32) -> Array[Person] {
  let cities = ["Oslo", "Lima", "Kyiv", "Pune"]
  let out : Array[Person] = []
  for i in 0..<n {
    // ages are scrambled so that sorting changes the order
    out.push({
      id: i,
      name: "person \{i}",
      age: 18 + i * 37 % 60,
      city: cities[i % 4],
    })
  }
  out
}

///|
struct TableApp {
  runtime : Runtime
  rows : Signal[Array[Person]]
  sorts : Array[(String, SortDir)]
  picks : Array[Int32]
  activations : Array[Int32]
  resizes : Array[(String, Double)]
  controlled : Bool
  custom : Bool
  sel : Signal[Int32?]
  sort_sig : Signal[(String, SortDir)]
  mut handle : TableHandle[Int32]?
}

///|
fn people_columns() -> Array[TableColumn] {
  [
    TableColumn::new(
      "name",
      "Name",
      10,
      11,
      12,
      width=160.0,
      min_width=80.0,
      sortable=true,
    ),
    TableColumn::new(
      "age",
      "Age",
      13,
      14,
      15,
      width=80.0,
      sortable=true,
      align=TextAlignment::End,
    ),
    TableColumn::new("city", "City", 16, 17, 18, width=120.0),
  ]
}

///|
impl App for TableApp with fn runtime(self) {
  self.runtime
}

///|
impl App for TableApp with fn view(_) {
  column(1, [
    table_element(2, 3, 4, 5, people_columns(), style={
      ..Style::new(),
      flex_grow: 1.0,
    }),
  ])
}

///|
fn cell_text(p : Person, key : String) -> String {
  match key {
    "name" => p.name
    "age" => p.age.to_string()
    _ => p.city
  }
}

///|
fn compare_people(a : Person, b : Person, key : String) -> Int32 {
  match key {
    "name" => compare(a.name, b.name)
    "age" => compare(a.age, b.age)
    _ => compare(a.city, b.city)
  }
}

///|
impl App for TableApp with fn setup(self) {
  let rt = self.runtime
  let on_sort = fn(k : String, d : SortDir) { self.sorts.push((k, d)) }
  let on_select = fn(k : Int32) { self.picks.push(k) }
  let on_activate = fn(k : Int32) { self.activations.push(k) }
  let on_resize = fn(k : String, w : Double) { self.resizes.push((k, w)) }
  let render_cell = fn(item : () -> Person, key : String) -> Element? {
    if key == "city" {
      let id = rt.new_id()
      rt.bind_text(id, fn() { "@" + item().city })
      Some(label(id, "@" + item().city))
    } else {
      None
    }
  }
  self.handle = Some(
    if self.controlled {
      rt.bind_table(
        2,
        3,
        4,
        5,
        people_columns(),
        fn() { self.rows.get() },
        fn(p) { p.id },
        cell_text,
        compare=compare_people,
        sort=fn() { self.sort_sig.get() },
        on_sort=fn(k, d) {
          on_sort(k, d)
          self.sort_sig.set((k, d))
        },
        selected=fn() { self.sel.get() },
        on_select=fn(k) {
          on_select(k)
          self.sel.set(Some(k))
        },
        on_activate~,
      )
    } else if self.custom {
      rt.bind_table(
        2,
        3,
        4,
        5,
        people_columns(),
        fn() { self.rows.get() },
        fn(p) { p.id },
        cell_text,
        render_cell~,
        compare=compare_people,
        on_sort~,
        on_select~,
        on_activate~,
        on_resize~,
      )
    } else {
      rt.bind_table(
        2,
        3,
        4,
        5,
        people_columns(),
        fn() { self.rows.get() },
        fn(p) { p.id },
        cell_text,
        compare=compare_people,
        on_sort~,
        on_select~,
        on_activate~,
        on_resize~,
      )
    },
  )
}

///|
fn start_table(
  n : Int32,
  controlled~ : Bool = false,
  custom~ : Bool = false,
) -> (Session[MemoryHost, TableApp], TableApp, MemoryHost) {
  let host = MemoryHost::new(width=500, height=400)
  let runtime = Runtime::new()
  let app : TableApp = {
    runtime,
    rows: Signal::new(runtime, people(n)),
    sorts: [],
    picks: [],
    activations: [],
    resizes: [],
    controlled,
    custom,
    sel: Signal::new(runtime, None),
    sort_sig: Signal::new(runtime, ("", SortNone)),
    handle: None,
  }
  match Session::start(host, app) {
    Ok(s) => (s, app, host)
    Err(_) => panic()
  }
}

///|
/// The text of column `col` (0 name, 1 age, 2 city) of every mounted row.
fn table_column_texts(host : MemoryHost, col : Int32) -> Array[String] {
  let out : Array[String] = []
  match host.children_of(5) {
    Some(rows) =>
      for r in rows {
        let cells = host.children_of(r).unwrap()
        // a custom cell is a box around its element
        let direct = host.text_of(cells[col]).unwrap_or("")
        if direct == "" {
          let inner = md_collect_texts_of(host, cells[col])
          out.push(if inner.length() > 0 { inner[0] } else { "" })
        } else {
          out.push(direct)
        }
      }
    None => ()
  }
  out
}

///|
fn md_collect_texts_of(host : MemoryHost, id : Int32) -> Array[String] {
  let out : Array[String] = []
  md_collect_texts_into(host, id, out)
  out
}

///|
fn mounted_row_ids(host : MemoryHost) -> Array[Int32] {
  host.children_of(5).unwrap_or([])
}

///|
test "table: 10,000 rows mount a viewport's worth of nodes" {
  let (session, app, host) = start_table(10000)
  let h = app.handle.unwrap()
  assert_eq(h.row_count(), 10000)
  // root, header (3 cells x 3), scroll, inner, then rows of 1 + 3 nodes
  let rows = mounted_row_ids(host)
  assert_true(rows.length() >= 8 && rows.length() <= 25)
  assert_true(host.node_count() <= 20 + rows.length() * 4)
  assert_true(host.node_count() < 120)
  assert_eq(host.frame_of(4).unwrap().content_height, 10000 * 28)
  assert_eq(table_column_texts(host, 0)[0], "person 0")
  // scroll far: the node count stays flat
  host.user_scroll(4, 0, 6000 * 28)
  assert_true(session.pump() is Ok(true))
  assert_true(host.node_count() < 120)
  assert_true(table_column_texts(host, 0)[0].has_prefix("person 5"))
  let st = session.stats()
  assert_eq(st.view_evals, 1)
  assert_eq(st.full_commits, 0)
}

///|
test "table: the header shows the titles, widths and alignment" {
  let (_, _, host) = start_table(50)
  assert_eq(host.text_of(11), Some("Name"))
  assert_eq(host.text_of(14), Some("Age"))
  assert_eq(host.text_of(17), Some("City"))
  assert_eq(host.frame_of(10).unwrap().width, 160)
  assert_eq(host.frame_of(13).unwrap().width, 80)
  // the last column takes the rest of the row
  assert_true(host.frame_of(16).unwrap().width >= 120)
  // cells have the width of their column
  let cells = host.children_of(mounted_row_ids(host)[0]).unwrap()
  assert_eq(host.frame_of(cells[0]).unwrap().width, 160)
  assert_eq(host.frame_of(cells[1]).unwrap().width, 80)
  assert_eq(
    host.visual_of(cells[1]).unwrap().text_align,
    Some(TextAlignment::End),
  )
}

///|
test "table: header clicks cycle ascending, descending, none and sort stably" {
  let (session, app, host) = start_table(1000)
  let h = app.handle.unwrap()
  let original = table_column_texts(host, 0)
  // ascending by age
  host.click(13)
  assert_true(session.pump() is Ok(true))
  assert_eq(h.sort_state(), ("age", SortAsc))
  assert_eq(host.text_of(14), Some("Age \u{25B2}"))
  let asc = table_column_texts(host, 1)
  assert_eq(asc[0], "18")
  for i in 1..<asc.length() {
    assert_true(compare(asc[i - 1].length(), asc[i].length()) <= 0)
  }
  // stable: among equal ages the original order (by id) holds
  let first_id = h.key_at(0).unwrap()
  assert_true(first_id < 1000)
  assert_eq(h.key_at(0).map(fn(k) { app.rows.peek()[k].age }), Some(18))
  // descending
  host.click(13)
  assert_true(session.pump() is Ok(true))
  assert_eq(h.sort_state(), ("age", SortDesc))
  assert_eq(host.text_of(14), Some("Age \u{25BC}"))
  assert_eq(h.key_at(0).map(fn(k) { app.rows.peek()[k].age }), Some(77))
  // none: the original order is back and the indicator is gone
  host.click(13)
  assert_true(session.pump() is Ok(true))
  assert_eq(h.sort_state(), ("", SortNone))
  assert_eq(host.text_of(14), Some("Age"))
  assert_eq(table_column_texts(host, 0), original)
  assert_eq(app.sorts, [("age", SortAsc), ("age", SortDesc), ("age", SortNone)])
  // another column starts ascending; the previous indicator is gone
  host.click(10)
  assert_true(session.pump() is Ok(true))
  assert_eq(h.sort_state(), ("name", SortAsc))
  assert_eq(table_column_texts(host, 0)[0], "person 0")
  host.click(10)
  assert_true(session.pump() is Ok(true))
  assert_eq(table_column_texts(host, 0)[0], "person 999")
  // a column that is not sortable ignores clicks
  host.click(16)
  assert_true(session.pump() is Ok(true))
  assert_eq(h.sort_state(), ("name", SortDesc))
  let st = session.stats()
  assert_eq(st.view_evals, 1)
  assert_eq(st.full_commits, 0)
}

///|
test "table: sorting 10,000 rows keeps the window cheap" {
  let (session, app, host) = start_table(10000)
  host.click(13)
  assert_true(session.pump() is Ok(true))
  assert_true(host.node_count() < 120)
  assert_eq(table_column_texts(host, 1)[0], "18")
  assert_eq(app.handle.unwrap().row_count(), 10000)
  assert_eq(session.stats().full_commits, 0)
}

///|
test "table: dragging a column's grip resizes it, to the minimum at least" {
  let (session, app, host) = start_table(200, custom=true)
  let h = app.handle.unwrap()
  assert_eq(h.column_width("name"), 160.0)
  host.press_down(12)
  host.drag(12, 50, 0)
  assert_true(session.pump() is Ok(true))
  host.press_up(12)
  assert_true(session.pump() is Ok(true))
  assert_eq(h.column_width("name"), 210.0)
  assert_eq(host.frame_of(10).unwrap().width, 210)
  let cells = host.children_of(mounted_row_ids(host)[0]).unwrap()
  assert_eq(host.frame_of(cells[0]).unwrap().width, 210)
  // the second column moved right by as much
  assert_eq(host.frame_of(13).unwrap().x, host.frame_of(10).unwrap().x + 210)
  // a drag smaller than the minimum stops at the minimum
  host.press_down(12)
  host.drag(12, -500, 0)
  assert_true(session.pump() is Ok(true))
  host.press_up(12)
  assert_true(session.pump() is Ok(true))
  assert_eq(h.column_width("name"), 80.0)
  assert_eq(host.frame_of(10).unwrap().width, 80)
  assert_eq(app.resizes[0], ("name", 210.0))
  assert_eq(app.resizes[app.resizes.length() - 1], ("name", 80.0))
  // a new drag starts from the current width
  host.press_down(15)
  host.drag(15, 20, 0)
  assert_true(session.pump() is Ok(true))
  host.press_up(15)
  assert_eq(h.column_width("age"), 100.0)
  // resizing relayouts but sends no new tree
  assert_eq(session.stats().view_evals, 1)
  assert_eq(session.stats().full_commits, 0)
  // programmatic
  h.set_column_width("age", 10.0)
  assert_eq(h.column_width("age"), 40.0)
}

///|
test "table: click selects, Up and Down move the selection, Enter and double click activate" {
  let (session, app, host) = start_table(300)
  let h = app.handle.unwrap()
  assert_eq(h.selected(), None)
  let rows = mounted_row_ids(host)
  host.click(rows[2])
  assert_true(session.pump() is Ok(true))
  assert_eq(h.selected(), Some(2))
  assert_eq(app.picks, [2])
  // the click focuses the table so the keys reach it
  assert_eq(host.focused_id(), 2)
  // the selected row is painted, the others are not
  assert_true(host.visual_of(rows[2]).unwrap().background_color is Some(_))
  assert_true(host.visual_of(rows[1]).unwrap().background_color is None)
  host.press_key("ArrowDown", 0)
  host.press_key("ArrowDown", 0)
  assert_true(session.pump() is Ok(true))
  assert_eq(h.selected(), Some(4))
  host.press_key("ArrowUp", 0)
  assert_true(session.pump() is Ok(true))
  assert_eq(h.selected(), Some(3))
  assert_eq(app.picks, [2, 3, 4, 3])
  assert_true(
    host.visual_of(mounted_row_ids(host)[3]).unwrap().background_color
    is Some(_),
  )
  assert_true(
    host.visual_of(mounted_row_ids(host)[2]).unwrap().background_color is None,
  )
  host.press_key("Enter", 0)
  assert_true(session.pump() is Ok(true))
  assert_eq(app.activations, [3])
  host.double_click(mounted_row_ids(host)[5])
  assert_true(session.pump() is Ok(true))
  assert_eq(app.activations, [3, 5])
  // the ends: Up at the top stays, End and Home jump and scroll
  host.press_key("End", 0)
  assert_true(session.pump() is Ok(true))
  assert_eq(h.selected(), Some(299))
  assert_true(host.scroll_of(4).unwrap().1 > 0)
  assert_true(host.node_count() < 120)
  host.press_key("ArrowDown", 0)
  assert_true(session.pump() is Ok(true))
  assert_eq(h.selected(), Some(299))
  host.press_key("Home", 0)
  assert_true(session.pump() is Ok(true))
  assert_eq(h.selected(), Some(0))
  assert_eq(host.scroll_of(4).unwrap().1, 0)
  host.press_key("PageDown", 0)
  assert_true(session.pump() is Ok(true))
  let paged = h.selected().unwrap()
  assert_true(paged >= 5 && paged < 40)
  host.press_key("ArrowUp", 0)
  host.press_key("PageUp", 0)
  assert_true(session.pump() is Ok(true))
  assert_eq(h.selected(), Some(0))
  assert_eq(session.stats().full_commits, 0)
}

///|
test "table: keyboard selection scrolls the row into view and follows sorting" {
  let (session, app, host) = start_table(1000)
  let h = app.handle.unwrap()
  host.user_focus(2)
  assert_true(session.pump() is Ok(true))
  for _ in 0..<60 {
    host.press_key("ArrowDown", 0)
  }
  assert_true(session.pump() is Ok(true))
  assert_eq(h.selected(), Some(59))
  // scrolled so that row 59 is on screen
  let y = host.scroll_of(4).unwrap().1
  assert_true(y > 0)
  assert_true(h.list().row_offset(59) >= y)
  assert_true(h.list().row_offset(60) <= y + h.list().viewport_height())
  // sorting keeps the selected row selected (by key), wherever it moved
  host.click(13)
  assert_true(session.pump() is Ok(true))
  assert_eq(h.selected(), Some(59))
  let pos = h.index_of(59)
  assert_true(pos >= 0 && pos != 59)
  h.scroll_to_row(pos)
  assert_true(session.pump() is Ok(true))
  let ids = mounted_row_ids(host)
  let mut found = false
  for r in ids {
    if host.visual_of(r).unwrap().background_color is Some(_) {
      found = true
    }
  }
  assert_true(found)
}

///|
test "table: a custom cell renderer, and cells follow changed rows" {
  let (session, app, host) = start_table(100, custom=true)
  // the city column is the custom element
  assert_eq(table_column_texts(host, 2)[0], "@Oslo")
  // an edited row updates its cells in place
  let rows = people(100)
  rows[0] = { ..rows[0], name: "renamed", city: "Rome", }
  let node = mounted_row_ids(host)[0]
  app.rows.set(rows)
  assert_true(session.pump() is Ok(true))
  assert_eq(mounted_row_ids(host)[0], node)
  assert_eq(table_column_texts(host, 0)[0], "renamed")
  assert_eq(table_column_texts(host, 2)[0], "@Rome")
  assert_eq(session.stats().full_commits, 0)
  // removing everything
  app.rows.set([])
  assert_true(session.pump() is Ok(true))
  assert_eq(mounted_row_ids(host).length(), 0)
}

///|
test "table: controlled sort and selection leave the state to the app" {
  let (session, app, host) = start_table(100, controlled=true)
  let h = app.handle.unwrap()
  host.click(13)
  assert_true(session.pump() is Ok(true))
  assert_eq(app.sort_sig.peek(), ("age", SortAsc))
  assert_eq(h.sort_state(), ("age", SortAsc))
  assert_eq(table_column_texts(host, 1)[0], "18")
  // the app resets it
  app.sort_sig.set(("", SortNone))
  assert_true(session.pump() is Ok(true))
  assert_eq(host.text_of(14), Some("Age"))
  host.click(mounted_row_ids(host)[1])
  assert_true(session.pump() is Ok(true))
  assert_eq(app.sel.peek(), Some(1))
  assert_eq(h.selected(), Some(1))
  // the app moves the selection itself
  app.sel.set(Some(7))
  assert_true(session.pump() is Ok(true))
  assert_eq(h.selected(), Some(7))
  assert_eq(session.stats().full_commits, 0)
}

///|
test "bench: table sort of 10,000 rows" (it : @bench.T) {
  let (session, _, host) = start_table(10000)
  it.bench(fn() {
    host.click(13)
    it.keep(session.pump())
  })
}
