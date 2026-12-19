///|
struct Split {
  runtime : Runtime
  horizontal : Bool
  ratio : Signal[Double]
  controlled : Bool
  resized : Array[Double]
  min_first : Double
  min_second : Double
}

///|
fn Split::new(
  horizontal~ : Bool = true,
  controlled~ : Bool = false,
  min_first~ : Double = 0.0,
  min_second~ : Double = 0.0,
) -> Split {
  let runtime = Runtime::new()
  {
    runtime,
    horizontal,
    ratio: Signal::new(runtime, 0.35),
    controlled,
    resized: [],
    min_first,
    min_second,
  }
}

///|
impl App for Split with fn runtime(self) {
  self.runtime
}

///|
impl App for Split with fn view(self) {
  let pane = split_pane_element(
    2,
    3,
    4,
    5,
    [label(6, "left")],
    [label(7, "right")],
    horizontal=self.horizontal,
    initial_ratio=0.35,
    min_first=self.min_first,
    min_second=self.min_second,
    style={ ..Style::new(), flex_grow: 1.0, },
  )
  column(1, [pane])
}

///|
impl App for Split with fn setup(self) {
  let on_resize = fn(r : Double) {
    self.resized.push(r)
    if self.controlled {
      self.ratio.set(r)
    }
  }
  if self.controlled {
    self.runtime.bind_split_pane(
      2,
      3,
      4,
      5,
      horizontal=self.horizontal,
      initial_ratio=0.35,
      ratio=fn() { self.ratio.get() },
      on_resize~,
      min_first=self.min_first,
      min_second=self.min_second,
    )
  } else {
    self.runtime.bind_split_pane(
      2,
      3,
      4,
      5,
      horizontal=self.horizontal,
      initial_ratio=0.35,
      on_resize~,
      min_first=self.min_first,
      min_second=self.min_second,
    )
  }
}

///|
fn start_split(
  horizontal~ : Bool = true,
  controlled~ : Bool = false,
  min_first~ : Double = 0.0,
  min_second~ : Double = 0.0,
) -> (Session[MemoryHost, Split], Split, MemoryHost) {
  let host = MemoryHost::new(width=400, height=300)
  let app = Split::new(horizontal~, controlled~, min_first~, min_second~)
  match Session::start(host, app) {
    Ok(s) => (s, app, host)
    Err(_) => panic()
  }
}

///|
fn size_of(host : MemoryHost, id : Int32, horizontal : Bool) -> Int32 {
  let f = host.frame_of(id).unwrap()
  if horizontal {
    f.width
  } else {
    f.height
  }
}

///|
fn drag_divider(
  session : Session[MemoryHost, Split],
  host : MemoryHost,
  dx : Int32,
  dy : Int32,
) -> Unit raise {
  host.press_down(4)
  host.drag(4, dx, dy)
  host.press_up(4)
  assert_true(session.pump() is Ok(true))
}

///|
test "split_pane: initial ratio shares the space around the divider" {
  let (_, _, host) = start_split()
  // 400 - 6 (divider) = 394; 0.35 -> 138
  let a = size_of(host, 3, true)
  let b = size_of(host, 5, true)
  assert_eq(a + b + 6, 400)
  assert_true(a >= 137 && a <= 139)
  // the divider opted in to dragging
  assert_eq(host.interactive_of(4).unwrap() & interact_drag, interact_drag)
  assert_eq(host.cursor_of(4), Some(cursor_ew_resize))
}

///|
test "split_pane: dragging the divider resizes the panes without a view or a diff" {
  let (session, app, host) = start_split()
  let before = size_of(host, 3, true)
  drag_divider(session, host, 50, 0)
  let after = size_of(host, 3, true)
  assert_true(after >= before + 49 && after <= before + 51)
  assert_eq(size_of(host, 3, true) + size_of(host, 5, true) + 6, 400)
  // the vertical component is ignored by a horizontal split
  drag_divider(session, host, 0, 80)
  assert_eq(size_of(host, 3, true), after)
  // each drag starts from where the divider is now
  drag_divider(session, host, -20, 0)
  let again = size_of(host, 3, true)
  assert_true(again >= after - 21 && again <= after - 19)
  assert_true(app.resized.length() >= 3)
  let st = session.stats()
  assert_eq(st.view_evals, 1)
  assert_eq(st.full_commits, 0)
}

///|
test "split_pane: minFirst and minSecond clamp the divider" {
  let (session, _, host) = start_split(min_first=100.0, min_second=120.0)
  drag_divider(session, host, -500, 0)
  assert_eq(size_of(host, 3, true), 100)
  drag_divider(session, host, 900, 0)
  assert_eq(size_of(host, 5, true), 120)
  assert_eq(size_of(host, 3, true), 400 - 6 - 120)
  assert_eq(split_clamp(-5.0, 394.0, 100.0, 120.0), 100.0)
  assert_eq(split_clamp(999.0, 394.0, 100.0, 120.0), 274.0)
  assert_eq(split_clamp(10.0, 100.0, 80.0, 80.0), 80.0)
}

///|
test "split_pane: a vertical split uses the heights and dy" {
  let (session, _, host) = start_split(horizontal=false)
  let a = size_of(host, 3, false)
  let b = size_of(host, 5, false)
  assert_eq(a + b + 6, 300)
  drag_divider(session, host, 70, -40)
  assert_eq(size_of(host, 3, false), a - 40)
  assert_eq(host.cursor_of(4), Some(cursor_ns_resize))
  // the panes keep the full width
  assert_eq(size_of(host, 3, true), 400)
}

///|
test "split_pane: controlled ratio only moves through on_resize" {
  let (session, app, host) = start_split(controlled=true)
  drag_divider(session, host, 60, 0)
  assert_true(app.ratio.peek() > 0.45)
  assert_true(size_of(host, 3, true) > 190)
  // the app refuses the change by writing another ratio
  app.ratio.set(0.5)
  assert_true(session.pump() is Ok(true))
  assert_eq(size_of(host, 3, true), 197)
  assert_eq(session.stats().full_commits, 0)
}

///|
test "split_pane: double click resets to the initial ratio" {
  let (session, app, host) = start_split()
  let initial = size_of(host, 3, true)
  drag_divider(session, host, 100, 0)
  assert_true(size_of(host, 3, true) > initial + 90)
  host.double_click(4)
  assert_true(session.pump() is Ok(true))
  assert_eq(size_of(host, 3, true), initial)
  assert_eq(app.resized[app.resized.length() - 1], 0.35)
}

///|
test "split_pane: resizing the window keeps the ratio" {
  let (session, _, host) = start_split()
  host.push_resize(800, 300)
  assert_true(session.pump() is Ok(true))
  let a = size_of(host, 3, true)
  assert_true(a >= 275 && a <= 279)
}

///|
struct TabsApp {
  runtime : Runtime
  active : Signal[String]
  changes : Array[String]
  built : Array[String]
  cleaned : Array[String]
}

///|
fn tab_items() -> Array[TabItem] {
  [
    { key: "one", label: "One", tab_id: 11, label_id: 12, },
    { key: "two", label: "Two", tab_id: 13, label_id: 14, },
    { key: "three", label: "Three", tab_id: 15, label_id: 16, },
  ]
}

///|
impl App for TabsApp with fn runtime(self) {
  self.runtime
}

///|
impl App for TabsApp with fn view(_) {
  column(1, [tab_bar_element(10, tab_items()), column(20, [])])
}

///|
impl App for TabsApp with fn setup(self) {
  let rt = self.runtime
  rt.bind_tabs(
    tab_items(),
    fn() { self.active.get() },
    fn(k) {
      self.changes.push(k)
      self.active.set(k)
    },
    20,
    fn(k) {
      self.built.push(k)
      rt.on_cleanup(fn() { self.cleaned.push(k) })
      [label(rt.new_id(), "panel " + k)]
    },
  )
}

///|
fn start_tabs() -> (Session[MemoryHost, TabsApp], TabsApp, MemoryHost) {
  let host = MemoryHost::new(width=400, height=300)
  let runtime = Runtime::new()
  let app : TabsApp = {
    runtime,
    active: Signal::new(runtime, "one"),
    changes: [],
    built: [],
    cleaned: [],
  }
  match Session::start(host, app) {
    Ok(s) => (s, app, host)
    Err(_) => panic()
  }
}

///|
fn panel_text(host : MemoryHost) -> String? {
  match host.children_of(20) {
    Some([only]) => host.text_of(only)
    _ => None
  }
}

///|
test "tabs: the active tab is underlined and its panel mounted" {
  let (session, _, host) = start_tabs()
  assert_eq(panel_text(host), Some("panel one"))
  assert_eq(host.visual_of(11).unwrap().border_color, Some(tab_accent))
  assert_eq(host.visual_of(13).unwrap().border_color, None)
  assert_eq(host.visual_of(12).unwrap().font_weight, Some(Bold))
  // the underline is a per-side border: only the bottom edge takes space
  assert_eq(host.box_of(11).unwrap().border.bottom, 2.0)
  assert_eq(host.box_of(11).unwrap().border.top, 0.0)
  // tabs are clickable
  assert_eq(host.interactive_of(13).unwrap() & interact_click, interact_click)
  assert_eq(session.stats().view_evals, 1)
}

///|
test "tabs: clicking switches panel and underline incrementally" {
  let (session, app, host) = start_tabs()
  host.click(13)
  assert_true(session.pump() is Ok(true))
  assert_eq(app.changes, ["two"])
  assert_eq(panel_text(host), Some("panel two"))
  assert_eq(host.visual_of(11).unwrap().border_color, None)
  assert_eq(host.visual_of(13).unwrap().border_color, Some(tab_accent))
  // the panel left behind was disposed
  assert_eq(app.cleaned, ["one"])
  host.click(15)
  assert_true(session.pump() is Ok(true))
  assert_eq(panel_text(host), Some("panel three"))
  assert_eq(app.cleaned, ["one", "two"])
  // switching by the signal (controlled `active`) does the same
  app.active.set("one")
  assert_true(session.pump() is Ok(true))
  assert_eq(panel_text(host), Some("panel one"))
  // an unknown key shows no panel
  app.active.set("nope")
  assert_true(session.pump() is Ok(true))
  assert_eq(panel_text(host), None)
  let st = session.stats()
  assert_eq(st.view_evals, 1)
  assert_eq(st.full_commits, 0)
}

///|
test "tabs: a click on the active tab does not rebuild its panel" {
  let (session, app, host) = start_tabs()
  host.click(11)
  assert_true(session.pump() is Ok(true))
  assert_eq(app.built, ["one"])
  assert_eq(app.cleaned, [])
}
