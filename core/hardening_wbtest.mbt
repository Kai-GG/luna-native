// Regression tests for layout measurement, the incremental Taffy session and
// reactive state (framework hardening).

///|
fn rgba_img(
  id : Int32,
  w : Int32,
  h : Int32,
  style~ : Style = Style::new(),
) -> Element {
  image(id, Rgba(w, h, Bytes::make(w * h * 4, b'\x00')), style~)
}

///|
fn start_edge() -> Style {
  { ..Style::new(), align_items: AlignItems::start(), }
}

// ---------------------------------------------------------------- measuring

///|
test "a short label is not crushed below its word when a row is too narrow" {
  // Before: MinContent was 0, so flex-shrink squeezed "open" into "ope/n".
  let filler = label(3, "aaaa bbbb cccc dddd eeee ffff gggg hhhh")
  for text in ["4.", "open", "NOASSERTION", "comments"] {
    let root = row(1, [label(2, text), filler], style=start_edge())
    let f = layout(root, 100, 200)
    let (w, h) = estimate_text(text, 0)
    let fr = find_frame(f, 2)
    // The label keeps the width of its word, on one line.
    assert_true(fr.width >= w)
    assert_eq(fr.height, h)
  }
}

///|
test "min-content of a label is its widest word, and CJK characters may break" {
  let m = fn(k, t, mw, f) { estimate_metrics_styled(k, t, mw, f) }
  let meta = fn(text : String) -> LeafMeta {
    { kind: kind_label, text, font: default_font, iw: 0, ih: 0, }
  }
  let min_of = fn(text : String) {
    measure_leaf(
      meta(text),
      None,
      { width: None, height: None, },
      { width: MinContent, height: MinContent, },
      m,
    ).width
  }
  assert_eq(min_of("open"), 32.0)
  assert_eq(min_of("ab cdef  gh"), 32.0)
  assert_eq(min_of("ab\ncdefg\thi"), 40.0)
  assert_eq(min_of(""), 0.0)
  assert_eq(min_of("   "), 0.0)
  // each ideograph is a run of its own, a Latin word stays together
  assert_eq(min_of("月月月月"), 16.0)
  assert_eq(min_of("ab月cd"), 16.0)
  assert_eq(min_of("abcd月"), 32.0)
  // an explicit width wins
  let w = measure_leaf(
      meta("open"),
      None,
      { width: Some(10.0), height: None, },
      { width: MinContent, height: MinContent, },
      m,
    ).width
  assert_eq(w, 10.0)
}

///|
test "a long CJK label still shrinks in a narrow row" {
  let root = row(1, [
    label(2, "月月月月月月月月", style=Style::new()),
    label(3, "月月月月月月月月"),
  ])
  let f = layout(root, 64, 200)
  // both wrap character by character instead of overflowing the row
  assert_true(find_frame(f, 2).width <= 32)
  assert_true(find_frame(f, 3).width <= 32)
  assert_true(find_frame(f, 2).height >= 32)
}

///|
test "flex-grown textarea, slider and progress shrink in a narrow row" {
  // Before: only label and input could shrink below their natural width.
  let fixed = button(2, "x", style={ ..Style::wide(60), flex_shrink: 0.0, })
  let cases : Array[(String, Element)] = [
    ("textarea", textarea(3, "", style=Style::flex(1))),
    ("slider", slider(3, style=Style::flex(1))),
    ("progress", progress(3, style=Style::flex(1))),
    ("input", input(3, "", style=Style::flex(1))),
  ]
  for c in cases {
    let (name, w) = c
    let f = layout(row(1, [fixed, w]), 100, 100)
    let fr = find_frame(f, 3)
    assert_eq((name, fr.x, fr.width), (name, 60, 40))
  }
}

///|
test "text is measured at the width Taffy already decided" {
  let seen : Array[Int32] = []
  let m = fn(_k, t, mw, f) {
    seen.push(mw)
    estimate_metrics_styled(kind_label, t, mw, f)
  }
  let meta : LeafMeta = {
    kind: kind_label,
    text: "aaaa bbbb cccc",
    font: default_font,
    iw: 0,
    ih: 0,
  }
  // a decided width is the wrap width, whatever space is on offer
  let known_w = measure_leaf(
    meta,
    None,
    { width: Some(50.0), height: None, },
    { width: MaxContent, height: MaxContent, },
    m,
  )
  assert_eq(seen, [50])
  assert_eq(known_w.height, 48.0)
  assert_eq(known_w.width, 50.0)
  // a fraction of a pixel is still a constraint, never "unconstrained"
  seen.clear()
  ignore(
    measure_leaf(
      meta,
      None,
      { width: None, height: None, },
      { width: Definite(0.5), height: MaxContent, },
      m,
    ),
  )
  ignore(
    measure_leaf(
      meta,
      None,
      { width: Some(0.25), height: None, },
      { width: MaxContent, height: MaxContent, },
      m,
    ),
  )
  ignore(
    measure_leaf(
      meta,
      None,
      { width: None, height: None, },
      { width: Definite(0.0), height: MaxContent, },
      m,
    ),
  )
  ignore(
    measure_leaf(
      meta,
      None,
      { width: None, height: None, },
      { width: Definite(100.9), height: MaxContent, },
      m,
    ),
  )
  assert_eq(seen, [1, 1, 1, 100])
}

///|
test "a label in a fractionally narrow slot wraps instead of overflowing" {
  // The root is the viewport; wrap in a box with a fractional width.
  let boxed = column(1, [
    column(3, [label(2, "abc def")], style={
      ..start_edge(),
      width: Length(0.5),
    }),
  ])
  let f = layout(boxed, 100, 400)
  // at least one line per word: more than a single 16px line
  assert_true(find_frame(f, 2).height >= 32)
}

///|
test "a 400x400 image in a 200px wide block or grid cell is 200x200" {
  let b = layout(
    column(1, [block(2, [rgba_img(3, 400, 400)], style=Style::wide(200))]),
    600,
    600,
  )
  assert_eq(find_frame(b, 3), Frame::new(3, 0, 0, 200, 200))
  assert_eq(find_frame(b, 2).height, 200)
  let g = layout(
    column(1, [
      grid(2, [rgba_img(3, 400, 400)], style=Style::grid([track_px(200.0)])),
    ]),
    600,
    600,
  )
  assert_eq(find_frame(g, 3), Frame::new(3, 0, 0, 200, 200))
  // not stretched, an image still never outgrows the width it is offered
  let c = layout(
    column(1, [
      column(2, [rgba_img(3, 400, 400)], style={
        ..start_edge(),
        width: Length(200.0),
      }),
    ]),
    600,
    600,
  )
  assert_eq(find_frame(c, 3), Frame::new(3, 0, 0, 200, 200))
  // and a small image keeps its size
  let s = layout(
    column(1, [block(2, [rgba_img(3, 40, 20)], style=Style::wide(200))]),
    600,
    600,
  )
  assert_eq(find_frame(s, 3).height > 0, true)
}

///|
test "padding and border of an image are counted once on the derived axis" {
  let pb = { ..Style::new(), padding: edges_all(5.0), border: edges_all(2.0), }
  // natural 40x20 + 14 on each axis, nothing counted twice (it was 82 wide)
  let f = layout(
    column(1, [rgba_img(2, 40, 20, style=pb)], style=start_edge()),
    600,
    600,
  )
  assert_eq(find_frame(f, 2), Frame::new(2, 0, 0, 54, 34))
  // a stretched height: flex applies the (border-box) ratio itself
  let r = layout(
    row(1, [rgba_img(2, 40, 20, style=pb)], style={
      ..Style::new(),
      align_items: AlignItems::stretch(),
    }),
    600,
    100,
  )
  assert_eq(find_frame(r, 2), Frame::new(2, 0, 0, 200, 100))
  // a given height takes the same path
  let h = layout(
    column(
      1,
      [rgba_img(2, 40, 20, style={ ..pb, height: Length(50.0), })],
      style=start_edge(),
    ),
    600,
    600,
  )
  assert_eq(find_frame(h, 2), Frame::new(2, 0, 0, 100, 50))
}

///|
test "an explicit aspect ratio is not overridden by the natural one" {
  // stretched to 60 tall, 1:1 gives 60 wide (natural 2:1 would give 120)
  let r = layout(
    row(
      1,
      [rgba_img(2, 40, 20, style={ ..Style::new(), aspect_ratio: Some(1.0), })],
      style={ ..Style::new(), align_items: AlignItems::stretch(), },
    ),
    600,
    60,
  )
  assert_eq(find_frame(r, 2), Frame::new(2, 0, 0, 60, 60))
  // a given width with an explicit ratio
  let w = layout(
    column(
      1,
      [
        rgba_img(2, 40, 20, style={
          ..Style::wide(100),
          aspect_ratio: Some(4.0),
        }),
      ],
      style=start_edge(),
    ),
    600,
    600,
  )
  assert_eq(find_frame(w, 2), Frame::new(2, 0, 0, 100, 25))
  // without one the natural ratio is used
  let n = layout(
    column(1, [rgba_img(2, 40, 20, style=Style::wide(100))], style=start_edge()),
    600,
    600,
  )
  assert_eq(find_frame(n, 2), Frame::new(2, 0, 0, 100, 50))
}

// ------------------------------------------------------ incremental session

///|
fn session_measure(
  kind : String,
  text : String,
  max_width : Int32,
  font : FontSpec,
) -> (Int32, Int32) {
  estimate_metrics_styled(kind, text, max_width, font)
}

///|
test "rebuilt children with the same ids keep their place in the Taffy tree" {
  let session = TaffySession::new()
  let root = column(1, [
    column(2, [label(3, "abc"), button(4, "ok")]),
    label(5, "tail"),
  ])
  let before = session.compute(root, 200, 200, session_measure)
  // the same ids in the same order, but new element objects
  let rebuilt = [label(3, "abc"), button(4, "ok")]
  session.sync_children(root.children[0], rebuilt)
  let root2 = {
    ..root,
    children: [{ ..root.children[0], children: rebuilt, }, root.children[1]],
  }
  let after = session.compute_cached(root2, 200, 200, session_measure)
  assert_eq(after, before)
  assert_eq(after, layout(root2, 200, 200))
  // the container holds its (new) children
  assert_eq(find_frame(after, 3).width, 200)
  assert_eq(find_frame(after, 4).height, 28)
}

///|
test "a bound child list rebuilt with the same ids does not collapse" {
  let host = MemoryHost::new(width=300, height=200)
  let app = RebuildApp::new()
  let session = match Session::start(host, app) {
    Ok(s) => s
    Err(_) => panic()
  }
  let first = host.frame_of(11).unwrap()
  assert_true(first.width > 0 && first.height > 0)
  app.tick.set(1)
  assert_eq(session.flush(), Ok(true))
  let second = host.frame_of(11).unwrap()
  assert_eq(second, first)
  let other = host.frame_of(12).unwrap()
  assert_true(other.width > 0 && other.height > 0)
  // a later change still lays out right (the session's tree is intact)
  app.tick.set(2)
  app.names.set("renamed")
  assert_eq(session.flush(), Ok(true))
  assert_eq(host.text_of(11), Some("renamed"))
  let third = host.frame_of(11).unwrap()
  assert_true(third.width > 0 && third.height > 0)
  assert_eq(host.frame_of(2).unwrap().height, 200 - 16)
}

///|
struct RebuildApp {
  runtime : Runtime
  tick : Signal[Int32]
  names : Signal[String]
}

///|
fn RebuildApp::new() -> RebuildApp {
  let runtime = Runtime::new()
  {
    runtime,
    tick: Signal::new(runtime, 0),
    names: Signal::new(runtime, "one"),
  }
}

///|
impl App for RebuildApp with fn runtime(self) {
  self.runtime
}

///|
impl App for RebuildApp with fn view(_) {
  column(1, [column(2, [], style=Style::flex(1)), label(9, "footer")])
}

///|
impl App for RebuildApp with fn setup(self) {
  self.runtime.bind_children(2, fn() {
    ignore(self.tick.get())
    [label(11, self.names.get()), label(12, "second")]
  })
}

///|
test "compute_cached follows a resized viewport" {
  let session = TaffySession::new()
  let root = column(1, [label(2, "a")])
  let a = session.compute(root, 100, 80, session_measure)
  assert_eq(find_frame(a, 1), Frame::new(1, 0, 0, 100, 80))
  let b = session.compute_cached(root, 200, 150, session_measure)
  assert_eq(find_frame(b, 1), Frame::new(1, 0, 0, 200, 150))
  assert_eq(find_frame(b, 2).width, 200)
  // and back, still without a full sync
  let synced = session.synced_nodes
  let c = session.compute_cached(root, 100, 80, session_measure)
  assert_eq(find_frame(c, 1), Frame::new(1, 0, 0, 100, 80))
  assert_eq(session.synced_nodes, synced)
}

// -------------------------------------------------------------- coordinates

///|
test "children of a bordered scroll container are in padding-box coordinates" {
  let rows : Array[Element] = []
  for i = 0; i < 6; i = i + 1 {
    rows.push(label(10 + i, "row", style=Style::tall(30)))
  }
  let root = column(
    1,
    [
      scroll(2, rows, style={
        ..Style::wide(100),
        height: Length(100.0),
        border: edges_all(10.0),
        flex_shrink: 0.0,
      }),
    ],
    style=start_edge(),
  )
  let f = layout(root, 300, 300)
  let sc = find_frame(f, 2)
  assert_eq((sc.width, sc.height), (100, 100))
  // the first row starts at the surface origin, not 10px down and right
  assert_eq(find_frame(f, 10), Frame::new(10, 0, 0, 80, 30))
  assert_eq(find_frame(f, 11).y, 30)
  assert_eq(find_frame(f, 15).y, 150)
  // and the extent matches what the rows add up to
  assert_true(sc.content_height >= 180)
}

///|
test "out-of-flow children of an offset root are not double-subtracted" {
  let abs_style = {
    ..Style::new(),
    position: Absolute,
    width: Length(10.0),
    height: Length(10.0),
    inset: { left: Length(5.0), right: Auto, top: Length(7.0), bottom: Auto, },
  }
  let fixed_style = { ..abs_style, position: Fixed, }
  let root_style = { ..Style::new(), margin: margin_all(20.0), }
  let root = column(
    1,
    [
      label(2, "x"),
      column(3, [], style=abs_style),
      column(4, [], style=fixed_style),
    ],
    style=root_style,
  )
  let f = layout(root, 200, 200)
  assert_eq(find_frame(f, 1).x, 20)
  // measured from the window, as for a root with no margin
  assert_eq(find_frame(f, 3), Frame::new(3, 5, 7, 10, 10))
  assert_eq(find_frame(f, 4), Frame::new(4, 5, 7, 10, 10))
  // a positioned root is the containing block itself: relative to its box
  let rel = layout(
    column(1, [column(3, [], style=abs_style)], style={
      ..root_style,
      position: Relative,
    }),
    200,
    200,
  )
  assert_eq(find_frame(rel, 3), Frame::new(3, 25, 27, 10, 10))
  // the same without a margin
  let plain = layout(column(1, [column(3, [], style=abs_style)]), 200, 200)
  assert_eq(find_frame(plain, 3), Frame::new(3, 5, 7, 10, 10))
}

// ------------------------------------------------------------------- focus

///|
test "Tab skips display none subtrees" {
  let hidden = { ..Style::new(), display: None, }
  let root = column(1, [
    button(2, "a"),
    column(3, [button(4, "b"), column(5, [input(6, "")])], style=hidden),
    button(7, "hidden itself", style=hidden),
    button(8, "c"),
  ])
  assert_eq(next_focus(root, 2, false), 8)
  assert_eq(next_focus(root, 8, false), 2)
  assert_eq(next_focus(root, 2, true), 8)
  assert_eq(next_focus(root, 0, false), 2)
  assert_eq(next_focus(root, 0, true), 8)
  // an all hidden tree has nothing to focus
  let none = column(1, [button(2, "a")], style=hidden)
  assert_eq(next_focus(none, 0, false), 0)
}

// ---------------------------------------------------------- reactive state

///|
/// Bound controls whose handler refuses every edit: the signals never move.
struct StubbornApp {
  runtime : Runtime
  text : Signal[String]
  note : Signal[String]
  on : Signal[Bool]
  pick : Signal[Int32]
  level : Signal[Double]
  events : Array[String]
  mut normalize : Bool
}

///|
fn StubbornApp::new() -> StubbornApp {
  let runtime = Runtime::new()
  {
    runtime,
    text: Signal::new(runtime, "fixed"),
    note: Signal::new(runtime, "memo"),
    on: Signal::new(runtime, false),
    pick: Signal::new(runtime, 0),
    level: Signal::new(runtime, 2.0),
    events: [],
    normalize: false,
  }
}

///|
impl App for StubbornApp with fn runtime(self) {
  self.runtime
}

///|
impl App for StubbornApp with fn view(_) {
  column(1, [
    input(2, "fixed"),
    textarea(3, "memo"),
    checkbox(4, "c"),
    checkbox(5, "t"),
    select(6, ["a", "b", "c"]),
    slider(7, min=0.0, max=10.0, step=1.0, value=2.0),
  ])
}

///|
impl App for StubbornApp with fn setup(self) {
  let rt = self.runtime
  rt.bind_text(2, fn() { self.text.get() })
  rt.bind_text(3, fn() { self.note.get() })
  rt.bind_checked(4, fn() { self.on.get() })
  rt.bind_checked(5, fn() { self.on.get() })
  rt.bind_selected(6, fn() { self.pick.get() })
  rt.bind_value(7, fn() { self.level.get() })
}

///|
impl App for StubbornApp with fn on_event(self, event) {
  self.events.push(format_event(event))
  if self.normalize {
    match event {
      TextChanged(2, t) => self.text.set(t.to_upper())
      _ => ()
    }
  }
}

///|
fn start_stubborn() -> (
  Session[MemoryHost, StubbornApp],
  StubbornApp,
  MemoryHost,
) {
  let host = MemoryHost::new(width=400, height=300)
  let app = StubbornApp::new()
  match Session::start(host, app) {
    Ok(s) => (s, app, host)
    Err(_) => panic()
  }
}

///|
test "a controlled input shows the signal again when the handler rejects an edit" {
  let (session, app, host) = start_stubborn()
  host.type_text(2, "typed")
  host.type_text(3, "typed too")
  assert_eq(session.pump(), Ok(true))
  assert_eq(app.events.length(), 2)
  assert_eq(app.text.get(), "fixed")
  assert_eq(host.text_of(2), Some("fixed"))
  assert_eq(host.text_of(3), Some("memo"))
  // the next edit starts from what the signal says, and is refused again
  host.type_text(2, "again")
  assert_eq(session.pump(), Ok(true))
  assert_eq(host.text_of(2), Some("fixed"))
}

///|
test "a controlled checkbox, toggle, select and slider snap back too" {
  let (session, _, host) = start_stubborn()
  host.toggle(4)
  host.toggle(5)
  host.pick_option(6, 2)
  host.slide_to(7, 8.0)
  assert_eq(session.pump(), Ok(true))
  assert_eq(host.checked_of(4), Some(false))
  assert_eq(host.checked_of(5), Some(false))
  assert_eq(host.selected_of(6), Some(0))
  assert_eq(host.slider_of(7), Some((2.0, 0.0, 10.0, 1.0)))
}

///|
test "a handler that normalises the value gets the normalised value back" {
  let (session, app, host) = start_stubborn()
  app.normalize = true
  host.type_text(2, "shout")
  assert_eq(session.pump(), Ok(true))
  assert_eq(app.text.get(), "SHOUT")
  assert_eq(host.text_of(2), Some("SHOUT"))
  // A handler that normalises to the value that is already bound.
  host.type_text(2, "SHOUT")
  assert_eq(session.pump(), Ok(true))
  host.type_text(2, "shout")
  app.normalize = false
  app.text.set("SHOUT")
  assert_eq(session.pump(), Ok(true))
  assert_eq(host.text_of(2), Some("SHOUT"))
}

///|
test "an accepted edit is still not echoed back" {
  let host = MemoryHost::new(width=400, height=300)
  let app = EchoApp::new()
  let session = match Session::start(host, app) {
    Ok(s) => s
    Err(_) => panic()
  }
  let before = host.batches.length()
  host.type_text(2, "abc")
  assert_eq(session.pump(), Ok(true))
  assert_eq(host.batches.length(), before + 1)
  assert_eq(host.batches[before], [SetText(3, "Hello abc")])
}

///|
struct TitleApp {
  runtime : Runtime
  title : Signal[String]
  open : Signal[Bool]
}

///|
fn TitleApp::new() -> TitleApp {
  let runtime = Runtime::new()
  {
    runtime,
    title: Signal::new(runtime, "one"),
    open: Signal::new(runtime, true),
  }
}

///|
impl App for TitleApp with fn runtime(self) {
  self.runtime
}

///|
impl App for TitleApp with fn view(_) {
  column(1, [label(2, "main")])
}

///|
impl App for TitleApp with fn windows(self) {
  let out = [Window::new(0, "main", column(1, [label(2, "main")]))]
  if self.open.get() {
    out.push(Window::new(1, "second", column(10, [label(11, "second")])))
  }
  out
}

///|
impl App for TitleApp with fn setup(self) {
  self.runtime.bind_window_title(1, fn() { self.title.get() })
}

///|
test "a bound title of a secondary window the user closed does not fail the batch" {
  let host = MemoryHost::new(width=400, height=300)
  let app = TitleApp::new()
  let session = match Session::start(host, app) {
    Ok(s) => s
    Err(_) => panic()
  }
  assert_eq(host.title_of(1), Some("one"))
  host.push_event(CloseRequested(1))
  assert_eq(session.pump(), Ok(true))
  assert_eq(host.window_count(), 1)
  app.title.set("two")
  assert_eq(session.flush(), Ok(true))
  assert_false(host.is_closed())
  assert_false(session.is_finished())
  app.title.set("three")
  assert_eq(session.flush(), Ok(true))
}

///|
test "a bound title of a window the app stopped declaring does not fail either" {
  let host = MemoryHost::new(width=400, height=300)
  let app = TitleApp::new()
  let session = match Session::start(host, app) {
    Ok(s) => s
    Err(_) => panic()
  }
  // same turn: the window goes away and its title changes
  app.title.set("two")
  app.open.set(false)
  assert_eq(session.flush(), Ok(true))
  assert_eq(host.window_count(), 1)
  assert_false(session.is_finished())
  // an open window still follows its title
  let host2 = MemoryHost::new(width=400, height=300)
  let app2 = TitleApp::new()
  let s2 = match Session::start(host2, app2) {
    Ok(s) => s
    Err(_) => panic()
  }
  app2.title.set("two")
  assert_eq(s2.flush(), Ok(true))
  assert_eq(host2.title_of(1), Some("two"))
}

///|
/// Records the order of what a session does to its host.
struct OrderHost {
  inner : MemoryHost
  log : Array[String]
}

///|
impl Host for OrderHost with fn apply(self, patches) {
  for p in patches {
    match p {
      ScrollTo(id, x, y) => self.log.push("scroll \{id} \{x},\{y}")
      Create(id, _, _, _, _) => self.log.push("create \{id}")
      _ => ()
    }
  }
  Host::apply(self.inner, patches)
}

///|
impl Host for OrderHost with fn next_event(self) {
  Host::next_event(self.inner)
}

///|
impl Host for OrderHost with fn try_next_event(self) {
  Host::try_next_event(self.inner)
}

///|
impl Host for OrderHost with fn viewport(self) {
  Host::viewport(self.inner)
}

///|
impl Host for OrderHost with fn window_viewport(self, win_id) {
  Host::window_viewport(self.inner, win_id)
}

///|
impl Host for OrderHost with fn place(self, frames) {
  self.log.push("place \{frames.length()}")
  Host::place(self.inner, frames)
}

///|
impl Host for OrderHost with fn close(self) {
  Host::close(self.inner)
}

///|
struct ScrollGrowApp {
  runtime : Runtime
  count : Signal[Int32]
}

///|
fn ScrollGrowApp::new() -> ScrollGrowApp {
  let runtime = Runtime::new()
  { runtime, count: Signal::new(runtime, 2), }
}

///|
impl App for ScrollGrowApp with fn runtime(self) {
  self.runtime
}

///|
impl App for ScrollGrowApp with fn view(_) {
  column(1, [scroll(2, [], style=Style::flex(1))])
}

///|
impl App for ScrollGrowApp with fn setup(self) {
  self.runtime.bind_children(2, fn() {
    let kids : Array[Element] = []
    for i in 0..<self.count.get() {
      kids.push(label(100 + i, "item", style=Style::tall(40)))
    }
    kids
  })
}

///|
test "ScrollTo is applied after the windows are placed again" {
  let host : OrderHost = {
    inner: MemoryHost::new(width=200, height=100),
    log: [],
  }
  let app = ScrollGrowApp::new()
  let session = match Session::start(host, app) {
    Ok(s) => s
    Err(_) => panic()
  }
  host.log.clear()
  // append items and scroll to the end in the same turn
  app.count.set(10)
  app.runtime.scroll_to(2, 0, 300)
  assert_eq(session.flush(), Ok(true))
  let scroll_at = host.log.search("scroll 2 0,300").unwrap()
  let place_at = host.log.search_by(fn(l) { l.has_prefix("place") }).unwrap()
  assert_true(host.log.contains("create 109"))
  assert_true(place_at < scroll_at)
  assert_eq(host.inner.scroll_of(2), Some((0, 300)))
  assert_eq(host.inner.frame_of(2).unwrap().content_height, 400)
}

///|
test "ScrollTo after an event is applied after the relayout too" {
  let host : OrderHost = {
    inner: MemoryHost::new(width=200, height=100),
    log: [],
  }
  let app = ScrollGrowApp::new()
  let session = match Session::start(host, app) {
    Ok(s) => s
    Err(_) => panic()
  }
  host.log.clear()
  app.count.set(10)
  app.runtime.scroll_to(2, 0, 300)
  host.inner.push_event(Pressed(1))
  assert_eq(session.pump(), Ok(true))
  let scroll_at = host.log.search("scroll 2 0,300").unwrap()
  let place_at = host.log.search_by(fn(l) { l.has_prefix("place") }).unwrap()
  assert_true(place_at < scroll_at)
}
