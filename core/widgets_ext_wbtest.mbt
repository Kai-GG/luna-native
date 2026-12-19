///|
let test_png : Bytes = b"\x89\x50\x4e\x47\x0d\x0a\x1a\x0a\x00\x00\x00\x0d\x49\x48\x44\x52\x00\x00\x00\x10\x00\x00\x00\x08\x08\x02\x00\x00\x00\x7f\x14\xe8\xc0\x00\x00\x00\x16\x49\x44\x41\x54\x78\xda\x63\xf8\xcf\xc0\x80\x15\xe1\x10\xfe\xcf\x30\xaa\x81\x16\x1a\x00\xa5\x37\x7f\x81\x91\x9b\x35\x55\x00\x00\x00\x00\x49\x45\x4e\x44\xae\x42\x60\x82"

///|
let test_jpeg : Bytes = b"\xff\xd8\xff\xfe\x00\x10\x4c\x61\x76\x63\x35\x39\x2e\x33\x37\x2e\x31\x30\x30\x00\xff\xdb\x00\x43\x00\x08\x04\x04\x04\x04\x04\x05\x05\x05\x05\x05\x05\x06\x06\x06\x06\x06\x06\x06\x06\x06\x06\x06\x06\x06\x07\x07\x07\x08\x08\x08\x07\x07\x07\x06\x06\x07\x07\x08\x08\x08\x08\x09\x09\x09\x08\x08\x08\x08\x09\x09\x0a\x0a\x0a\x0c\x0c\x0b\x0b\x0e\x0e\x0e\x11\x11\x14\xff\xc4\x00\x4e\x00\x01\x01\x01\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x06\x07\x01\x01\x01\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x06\x07\x10\x01\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x11\x01\x01\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x21\xff\xc0\x00\x11\x08\x00\x10\x00\x20\x03\x01\x22\x00\x02\x11\x00\x03\x11\x00\xff\xda\x00\x0c\x03\x01\x00\x02\x11\x03\x11\x00\x3f\x00\x9d\x00\x29\x3c\x6c\x80\x03\xd5\xba\xbf\xff\xd9"

///|
/// A recording app for widget tests: logs every event it gets.
struct WidgetApp {
  runtime : Runtime
  build : () -> Element
  shortcuts : Array[Shortcut]
  log : Array[String]
  setup_fn : (Runtime) -> Unit
  event_fn : (Event) -> Unit
}

///|
fn WidgetApp::new(
  build : () -> Element,
  runtime~ : Runtime = Runtime::new(),
  shortcuts~ : Array[Shortcut] = [],
  setup_fn~ : (Runtime) -> Unit = fn(_) {  },
  event_fn~ : (Event) -> Unit = fn(_) {  },
) -> WidgetApp {
  { runtime, build, shortcuts, log: [], setup_fn, event_fn, }
}

///|
impl App for WidgetApp with fn runtime(self) {
  self.runtime
}

///|
impl App for WidgetApp with fn view(self) {
  (self.build)()
}

///|
impl App for WidgetApp with fn windows(self) {
  [Window::new(0, "w", (self.build)(), shortcuts=self.shortcuts)]
}

///|
impl App for WidgetApp with fn setup(self) {
  (self.setup_fn)(self.runtime)
}

///|
impl App for WidgetApp with fn on_event(self, event) {
  self.log.push(format_event(event))
  (self.event_fn)(event)
}

///|
fn start_widgets(
  app : WidgetApp,
) -> (Session[MemoryHost, WidgetApp], MemoryHost) {
  let host = MemoryHost::new(width=400, height=300)
  match Session::start(host, app) {
    Ok(s) => (s, host)
    Err(e) => fail_run(e)
  }
}

///|
fn[T] fail_run(e : RunError) -> T {
  panic_with(describe_run_error(e))
}

///|
fn[T] panic_with(msg : String) -> T {
  println(msg)
  panic()
}

///|
test "PNG and JPEG headers give the natural size without decoding" {
  assert_eq(image_format(test_png), Some(Png))
  assert_eq(image_format(test_jpeg), Some(Jpeg))
  assert_eq(image_format(b"hello world"), None)
  assert_eq(image_dimensions(test_png), Some((16, 8)))
  assert_eq(image_dimensions(test_jpeg), Some((32, 16)))
  // truncated, empty, garbage and a PNG signature without a header
  assert_eq(image_dimensions(b""), None)
  assert_eq(image_dimensions(test_png[0:20].to_owned()), None)
  assert_eq(image_dimensions(test_jpeg[0:12].to_owned()), None)
  assert_eq(
    image_dimensions(
      b"\x89PNG\r\n\x1a\n\x00\x00\x00\x0dXXXX\x00\x00\x00\x10\x00\x00\x00\x08",
    ),
    None,
  )
  assert_eq(Encoded(test_png).natural_size(), (16, 8))
  assert_eq(Encoded(b"nope").natural_size(), (0, 0))
  assert_eq(Empty.natural_size(), (0, 0))
  assert_eq(Rgba(2, 3, Bytes::make(24, b'\x00')).natural_size(), (2, 3))
  // the data does not have the promised size
  assert_eq(Rgba(2, 3, Bytes::make(23, b'\x00')).natural_size(), (0, 0))
  assert_false(rgba_is_valid(0, 3, b""))
  assert_false(rgba_is_valid(70000, 70000, b""))
}

///|
test "slider values snap to the step and map to native positions" {
  assert_eq(snap_slider_value(0.37, 0.0, 1.0, 0.25), 0.25)
  assert_eq(snap_slider_value(0.4, 0.0, 1.0, 0.25), 0.5)
  assert_eq(snap_slider_value(7.0, 0.0, 1.0, 0.25), 1.0)
  assert_eq(snap_slider_value(-3.0, 0.0, 1.0, 0.0), 0.0)
  assert_eq(snap_slider_value(0.333, 0.0, 1.0, 0.0), 0.333)
  // a range that is not a multiple of the step never goes beyond max
  assert_eq(snap_slider_value(10.0, 0.0, 10.0, 3.0), 9.0)
  assert_eq(slider_ticks(0.0, 100.0, 5.0), 20)
  assert_eq(slider_ticks(0.0, 1.0, 0.0), 10000)
  assert_eq(slider_position(50.0, 0.0, 100.0, 5.0), 10)
  assert_eq(slider_value_at(10, 0.0, 100.0, 5.0), 50.0)
  assert_eq(slider_value_at(99, 0.0, 100.0, 5.0), 100.0)
  assert_eq(slider_value_at(-5, 0.0, 100.0, 5.0), 0.0)
}

///|
test "widget constructors normalize their state" {
  let p = progress(1, value=3.5)
  assert_eq(p.ext.value, 1.0)
  assert_eq(progress(1, value=-1.0).ext.value, 0.0)
  assert_eq(progress(1, value=0.0 / 0.0).ext.value, 0.0)
  let s = select(2, ["a", "b"], selected=5)
  assert_eq(s.ext.selected, -1)
  assert_eq(select(2, ["a", "b"]).ext.selected, 0)
  assert_eq(select(2, []).ext.selected, -1)
  let sl = slider(3, value=0.62, step=0.25)
  assert_eq(sl.ext.value, 0.5)
  assert_eq(image(4, Encoded(test_png)).ext.fit, Contain)
  assert_eq(image(4, Empty, fit=Cover).ext.fit, Cover)
  assert_eq(
    validate(column(10, [p, s, sl, image(4, Encoded(test_png))])),
    Ok(()),
  )
}

///|
test "validation rejects broken widget state" {
  let bad = fn(e : Element) { validate(column(10, [e])) }
  assert_eq(
    bad(image(1, Rgba(2, 2, Bytes::make(3, b'\x00')))),
    Err(InvalidWidget(1, "rgba image data is not width * height * 4 bytes")),
  )
  assert_eq(
    bad({ ..select(1, ["a"]), ext: { ..select(1, ["a"]).ext, selected: 3, }, }),
    Err(InvalidWidget(1, "selected option is out of range")),
  )
  assert_eq(
    bad(select(1, ["ok", "two\nlines"])),
    Err(InvalidWidget(1, "option text contains NUL or a line break")),
  )
  assert_eq(
    bad(slider(1, min=2.0, max=2.0)),
    Err(InvalidWidget(1, "slider max must be greater than min")),
  )
  assert_eq(
    bad(slider(1, step=-1.0)),
    Err(InvalidWidget(1, "slider step must not be negative")),
  )
  assert_eq(
    bad(button(1, "x").with_menu([menu_item(5, "A"), menu_item(5, "B")])),
    Err(InvalidWidget(1, "duplicate context menu item id 5")),
  )
  assert_eq(
    bad(button(1, "x").with_menu([menu_item(5, "")])),
    Err(InvalidWidget(1, "invalid context menu item text")),
  )
  // context menu item IDs are unique within a window, also against its menu bar
  assert_eq(
    validate_windows([
      Window::new(
        0,
        "w",
        column(1, [button(2, "x").with_menu([menu_item(7, "A")])]),
        menus=[menu("File", [menu_item(7, "Open")])],
      ),
    ]),
    Err(
      InvalidWidget(2, "context menu item id 7 is already used in the window"),
    ),
  )
  assert_eq(
    validate_windows([
      Window::new(
        0,
        "w",
        column(1, [
          button(2, "x").with_menu([menu_item(7, "A")]),
          label(3, "y").with_menu([menu_item(7, "B")]),
        ]),
      ),
    ]),
    Err(
      InvalidWidget(3, "context menu item id 7 is already used in the window"),
    ),
  )
}

///|
test "mounting the widgets sends their state right after Create" {
  let root = column(1, [
    image(2, Encoded(test_png), fit=Cover),
    select(3, ["a", "bb"], selected=1),
    progress(4, value=0.25),
    progress(5),
    slider(6, value=0.5, min=0.0, max=2.0, step=0.5),
    label(7, "x").with_menu([
      menu_item(9, "Copy", shortcut="c"),
      menu_separator(),
    ]),
  ])
  let p = initial(root)
  assert_eq(p[1], Create(2, 1, 0, "image", ""))
  assert_eq(p[2], SetImage(2, Encoded(test_png)))
  assert_eq(p[3], SetImageFit(2, Cover))
  assert_eq(p[4], Create(3, 1, 1, "select", ""))
  assert_eq(p[5], SetOptions(3, ["a", "bb"]))
  assert_eq(p[6], SetSelected(3, 1))
  assert_eq(p[7], Create(4, 1, 2, "progress", ""))
  assert_eq(p[8], SetProgress(4, 0.25, false))
  assert_eq(p[9], Create(5, 1, 3, "progress", ""))
  assert_eq(p[10], Create(6, 1, 4, "slider", ""))
  assert_eq(p[11], SetRange(6, 0.0, 2.0, 0.5))
  assert_eq(p[12], SetValue(6, 0.5))
  assert_eq(p[13], Create(7, 1, 5, "label", "x"))
  assert_eq(p.length(), 15)
  let host = MemoryHost::new()
  assert_true(Host::apply(host, p))
  assert_eq(host.image_of(2), Some(Encoded(test_png)))
  assert_eq(host.fit_of(2), Some(Cover))
  assert_eq(host.options_of(3), Some(["a", "bb"]))
  assert_eq(host.selected_of(3), Some(1))
  assert_eq(host.progress_of(4), Some((0.25, false)))
  assert_eq(host.slider_of(6), Some((0.5, 0.0, 2.0, 0.5)))
  assert_eq(host.context_menu_of(7).unwrap().length(), 2)
}

///|
test "updates of widget state are small targeted patches" {
  let a = column(1, [
    image(2, Empty),
    select(3, ["a", "b"]),
    progress(4, value=0.1),
    slider(5, value=0.5),
  ])
  let b = column(1, [
    image(2, Encoded(test_png)),
    select(3, ["a", "b"], selected=1),
    progress(4, value=0.1, indeterminate=true),
    slider(5, value=0.75),
  ])
  assert_eq(update(a, b), [
    SetImage(2, Encoded(test_png)),
    SetSelected(3, 1),
    SetProgress(4, 0.1, true),
    SetValue(5, 0.75),
  ])
  // new options reset the choice, so it is sent again
  let c = column(1, [
    image(2, Empty),
    select(3, ["x", "y", "z"], selected=2),
    progress(4, value=0.1),
    slider(5, value=0.5, max=2.0),
  ])
  assert_eq(update(a, c), [
    SetOptions(3, ["x", "y", "z"]),
    SetSelected(3, 2),
    SetRange(5, 0.0, 2.0, 0.0),
    SetValue(5, 0.5),
  ])
  assert_eq(update(a, a), [])
}

///|
test "the reference host enforces the widget rules" {
  let host = MemoryHost::new()
  assert_true(
    Host::apply(
      host,
      initial(
        column(1, [
          image(2, Empty),
          select(3, ["a", "b"]),
          progress(4),
          slider(5),
          button(6, "x"),
        ]),
      ),
    ),
  )
  assert_false(Host::apply(host, [SetImage(6, Empty)]))
  assert_false(Host::apply(host, [SetImage(2, Rgba(2, 2, b"short"))]))
  assert_false(Host::apply(host, [SetSelected(3, 2)]))
  assert_false(Host::apply(host, [SetSelected(3, -2)]))
  assert_false(Host::apply(host, [SetOptions(3, ["bad\nline"])]))
  assert_false(Host::apply(host, [SetProgress(4, 1.5, false)]))
  assert_false(Host::apply(host, [SetProgress(5, 0.5, false)]))
  assert_false(Host::apply(host, [SetRange(5, 1.0, 1.0, 0.0)]))
  assert_false(Host::apply(host, [SetValue(5, 2.0)]))
  assert_false(Host::apply(host, [SetRange(4, 0.0, 1.0, 0.0)]))
  assert_false(Host::apply(host, [SetContextMenu(9, [])]))
  assert_false(Host::apply(host, [SetContextMenu(6, [menu_item(1, "")])]))
  assert_true(Host::apply(host, [SetContextMenu(6, [menu_item(1, "ok")])]))
  assert_true(Host::apply(host, [SetContextMenu(6, [])]))
}

///|
test "image decoding is reported, and bad bytes are safe" {
  let host = MemoryHost::new()
  assert_true(
    Host::apply(host, [
      Create(1, 0, 0, "column", ""),
      Create(2, 1, 0, "image", ""),
      SetImage(2, Encoded(test_png)),
      SetImage(2, Encoded(b"corrupt bytes")),
      SetImage(2, Encoded(b"")),
      SetImage(2, Rgba(1, 1, b"\xff\x00\x00\xff")),
    ]),
  )
  assert_eq(Host::next_event(host), ImageDecoded(2, 16, 8))
  assert_eq(Host::next_event(host), ImageDecoded(2, 0, 0)) // corrupt
  assert_eq(Host::next_event(host), ImageDecoded(2, 0, 0)) // empty bytes
  assert_eq(Host::next_event(host), ImageDecoded(2, 1, 1))
}

///|
test "image layout: natural size, aspect ratio and explicit sides" {
  let frames_of = fn(img : Element) {
    let f = layout(
      column(1, [img], style={
        ..Style::new(),
        align_items: AlignItems::start(),
      }),
      400,
      300,
    )
    f[1]
  }
  let f = frames_of(image(2, Encoded(test_png)))
  assert_eq((f.width, f.height), (16, 8))
  let f = frames_of(image(2, Encoded(test_png), style=Style::wide(64)))
  assert_eq((f.width, f.height), (64, 32))
  let f = frames_of(image(2, Encoded(test_png), style=Style::tall(40)))
  assert_eq((f.width, f.height), (80, 40))
  let f = frames_of(image(2, Rgba(3, 5, Bytes::make(60, b'\x00'))))
  assert_eq((f.width, f.height), (3, 5))
  // an image the OS cannot decode takes no space but stays a node
  let f = frames_of(image(2, Encoded(b"garbage")))
  assert_eq((f.width, f.height), (0, 0))
  let f = frames_of(
    image(2, Empty, style={ ..Style::wide(30), height: px(20.0), }),
  )
  assert_eq((f.width, f.height), (30, 20))
  // the select is as wide as its longest option
  let narrow = frames_of(select(2, ["a", "b"]))
  let wide = frames_of(select(2, ["a", "a much longer option"]))
  assert_true(wide.width > narrow.width)
  assert_eq(narrow.width >= 96, true)
}

///|
test "user changes are recorded so a bound value does not echo back" {
  let rt = Runtime::new()
  let picked = Signal::new(rt, 0)
  let level = Signal::new(rt, 0.0)
  let app = WidgetApp::new(
    fn() {
      column(1, [
        select(2, ["a", "b", "c"]),
        slider(3, min=0.0, max=10.0, step=1.0),
        progress(4),
      ])
    },
    runtime=rt,
    setup_fn=fn(rt) {
      rt.bind_selected(2, fn() { picked.get() })
      rt.bind_value(3, fn() { level.get() })
      rt.bind_value(4, fn() { level.get() / 10.0 })
    },
    event_fn=fn(ev) {
      match ev {
        OptionSelected(2, i) => picked.set(i)
        ValueChanged(3, v) => level.set(v)
        _ => ()
      }
    },
  )
  let (session, host) = start_widgets(app)
  // the user chooses and drags; the app mirrors the values into its signals
  let before = host.batches.length()
  host.pick_option(2, 2)
  host.slide_to(3, 6.4)
  assert_eq(session.pump(), Ok(true))
  assert_eq(app.log, [
    "option-selected id=2 index=2", "value-changed id=3 value=6",
  ])
  // only the progress bar follows (its fraction is derived)
  assert_eq(host.batches.length(), before + 1)
  assert_eq(host.batches[before], [SetProgress(4, 0.6, false)])
  // the app changes them itself: patches, but no events come back
  picked.set(1)
  level.set(3.0)
  assert_eq(session.flush(), Ok(true))
  assert_eq(host.selected_of(2), Some(1))
  assert_eq(host.slider_of(3), Some((3.0, 0.0, 10.0, 1.0)))
  assert_eq(host.progress_of(4), Some((0.3, false)))
  assert_eq(app.log.length(), 2)
  assert_eq(session.pump(), Ok(true))
  assert_eq(app.log.length(), 2)
  // bound values are clamped and snapped like constructor values
  level.set(99.0)
  assert_eq(session.flush(), Ok(true))
  assert_eq(host.slider_of(3), Some((10.0, 0.0, 10.0, 1.0)))
  assert_eq(host.progress_of(4), Some((1.0, false)))
}

///|
test "bound options keep the choice in range and relayout the select" {
  let rt_slot : Ref[Runtime?] = Ref(None)
  let app = WidgetApp::new(
    fn() { column(1, [select(2, ["a", "b", "c"], selected=2)]) },
    setup_fn=fn(rt) { rt_slot.val = Some(rt) },
  )
  let (session, host) = start_widgets(app)
  let rt = rt_slot.val.unwrap()
  let options = Signal::new(rt, ["a", "b", "c"])
  rt.bind_options(2, fn() { options.get() })
  let layouts = session.stats().layouts
  options.set(["only"])
  assert_eq(session.flush(), Ok(true))
  let last = host.batches[host.batches.length() - 1]
  assert_eq(last, [SetOptions(2, ["only"]), SetSelected(2, -1)])
  assert_true(session.stats().layouts > layouts)
  assert_eq(session.stats().view_evals, 1)
  options.set(["only", "a very very long second option"])
  assert_eq(session.flush(), Ok(true))
  let f = host.frame_of(2).unwrap()
  assert_true(f.width > 200)
}

///|
test "a bound image relayouts only when its natural size changes" {
  let rt_slot : Ref[Runtime?] = Ref(None)
  let app = WidgetApp::new(
    fn() { column(1, [image(2, Empty, style=Style::wide(50)), label(3, "x")]) },
    setup_fn=fn(rt) { rt_slot.val = Some(rt) },
  )
  let (session, host) = start_widgets(app)
  let rt = rt_slot.val.unwrap()
  let src = Signal::new(rt, Encoded(test_png))
  let fit = Signal::new(rt, Contain)
  rt.bind_image(2, fn() { src.get() })
  rt.bind_image_fit(2, fn() { fit.get() })
  assert_eq(session.flush(), Ok(true))
  assert_eq(host.image_of(2), Some(Encoded(test_png)))
  // width 50 and the png's 2:1 ratio
  assert_eq(host.frame_of(2).unwrap().height, 25)
  let layouts = session.stats().layouts
  fit.set(Cover)
  assert_eq(session.flush(), Ok(true))
  assert_eq(host.fit_of(2), Some(Cover))
  assert_eq(session.stats().layouts, layouts)
  src.set(Encoded(test_jpeg))
  assert_eq(session.flush(), Ok(true))
  // the jpeg is 2:1 as well: same size, same frames, but the new pixels
  assert_eq(host.image_of(2), Some(Encoded(test_jpeg)))
  src.set(Rgba(1, 1, b"\x00\xff\x00\xff"))
  assert_eq(session.flush(), Ok(true))
  assert_eq(host.frame_of(2).unwrap().height, 50)
  assert_eq(session.stats().view_evals, 1)
}

///|
test "a keyed reorder moves the mounted widgets and creates or removes none" {
  let (session, app, host) = start_todos(6)
  let container = 3
  let before = host.children_of(container).unwrap()
  assert_eq(before.length(), 6)
  let serials = before.map(fn(id) { host.serial_of(id).unwrap() })
  // focus a button inside the second row
  let row1 = before[1]
  let button1 = host.children_of(row1).unwrap()[1]
  assert_true(Host::apply(host, [Focus(button1)]))
  assert_eq(host.focused_id(), button1)
  let list = app.items.get().copy()
  let reordered = [list[5], list[1], list[0], list[2], list[4], list[3]]
  let batches = host.batches.length()
  app.items.set(reordered)
  assert_eq(session.flush(), Ok(true))
  let batch = host.batches[batches]
  let creates = batch.filter(fn(p) { p is Create(_, _, _, _, _) }).length()
  let removes = batch.filter(fn(p) { p is Remove(_) }).length()
  let moves = batch.filter(fn(p) { p is Move(_, _, _) }).length()
  assert_eq(creates, 0)
  assert_eq(removes, 0)
  assert_true(moves > 0 && moves < 6)
  // the same native nodes, in the new order
  let after = host.children_of(container).unwrap()
  assert_eq(after.length(), 6)
  let expect = [
    before[5],
    before[1],
    before[0],
    before[2],
    before[4],
    before[3],
  ]
  assert_eq(after, expect)
  for i, id in before {
    assert_eq(host.serial_of(id), Some(serials[i]))
  }
  // state that lives in the native widget survives
  assert_eq(host.focused_id(), button1)
  assert_eq(host.children_of(row1).unwrap()[1], button1)
  assert_eq(app.log, [])
}

///|
/// Apply random edits (insert, remove, reorder, kind change) of a child list
/// and check the host ends in the same order, keeping untouched nodes.
test "diffing child lists keeps hosts in the final order" {
  let mut seed = 12345
  let next_rand = fn(n : Int32) {
    seed = (seed * 1103515245 + 12345) & 0x7fffffff
    (seed >> 8) % n
  }
  for round in 0..<200 {
    let pool = 8
    // a random sublist of 0..pool, in random order
    let pick = fn() {
      let ids : Array[Int32] = []
      for i in 0..<pool {
        if next_rand(3) != 0 {
          ids.push(i + 10)
        }
      }
      for i = ids.length() - 1; i > 0; i = i - 1 {
        let j = next_rand(i + 1)
        let t = ids[i]
        ids[i] = ids[j]
        ids[j] = t
      }
      ids
    }
    let a_ids = pick()
    let b_ids = pick()
    let mk = fn(ids : Array[Int32]) {
      column(
        1,
        ids.map(fn(i) {
          if i % 5 == 0 && round % 2 == 0 {
            button(i, "b\{i}")
          } else {
            label(i, "l\{i}")
          }
        }),
      )
    }
    let a = mk(a_ids)
    let b = mk(b_ids)
    let host = MemoryHost::new()
    assert_true(Host::apply(host, initial(a)))
    let serial_before : @hashmap.HashMap[Int32, Int32] = @hashmap.HashMap([])
    for i in a_ids {
      serial_before[i] = host.serial_of(i).unwrap()
    }
    assert_true(Host::apply(host, update(a, b)))
    assert_eq(host.children_of(1).unwrap(), b_ids)
    for i in b_ids {
      if serial_before.contains(i) {
        assert_eq(host.serial_of(i), Some(serial_before[i]))
      }
    }
    // a mounted tree is reproducible from scratch
    let fresh = MemoryHost::new()
    assert_true(Host::apply(fresh, initial(b)))
    assert_eq(fresh.dump(), host.dump())
  }
}

///|
test "shortcuts parse, validate and match like the chords the hosts report" {
  assert_eq(parse_shortcut("Mod+S"), Some(("s", mod_primary)))
  assert_eq(
    parse_shortcut("ctrl + shift + Z"),
    Some(("z", mod_ctrl | mod_shift)),
  )
  assert_eq(parse_shortcut("Alt+f4"), Some(("F4", mod_alt)))
  assert_eq(parse_shortcut("Escape"), Some(("Escape", 0)))
  assert_eq(parse_shortcut("Hyper+S"), None)
  assert_eq(parse_shortcut(""), None)
  let save = shortcut(1, "Mod+S")
  // Linux/Windows report Ctrl as primary; macOS reports Cmd as primary
  assert_true(save.matches("s", mod_ctrl | mod_primary))
  assert_true(save.matches("S", mod_ctrl | mod_primary))
  assert_true(save.matches("s", mod_meta | mod_primary))
  assert_false(save.matches("s", mod_ctrl | mod_primary | mod_shift))
  assert_false(save.matches("s", mod_alt))
  assert_false(save.matches("s", mod_ctrl)) // a chord without the primary flag
  assert_false(save.matches("x", mod_ctrl | mod_primary))
  let plain_ctrl = shortcut(2, "Ctrl+S")
  assert_true(plain_ctrl.matches("s", mod_ctrl | mod_primary))
  assert_false(plain_ctrl.matches("s", mod_meta | mod_primary))
  let meta = shortcut(3, "Meta+K")
  assert_true(meta.matches("k", mod_meta | mod_primary))
  let esc = shortcut(4, "Escape")
  assert_true(esc.matches("Escape", 0))
  assert_false(esc.matches("Escape", mod_shift))
  let root = column(1, [])
  let ok = fn(scs : Array[Shortcut]) {
    validate_windows([Window::new(0, "w", root, shortcuts=scs)])
  }
  assert_eq(ok([save, plain_ctrl, meta, esc]), Ok(()))
  assert_eq(
    ok([shortcut(1, "S")]),
    Err(
      InvalidShortcut(
        0, "shortcut 1 needs Ctrl, Alt, Meta or Mod: hosts do not report a plain character key",
      ),
    ),
  )
  assert_eq(
    ok([shortcut(1, "Bogus+S")]),
    Err(InvalidShortcut(0, "shortcut 1 has no valid key")),
  )
  assert_eq(
    ok([save, shortcut(1, "Mod+T")]),
    Err(InvalidShortcut(0, "duplicate shortcut id 1")),
  )
  assert_eq(
    ok([save, shortcut(2, "Mod+S")]),
    Err(InvalidShortcut(0, "shortcuts 1 and 2 use the same chord")),
  )
  assert_eq(
    ok([shortcut(1, "Mod+Tab")]),
    Err(
      InvalidShortcut(
        0, "shortcut 1: key must be one character, Escape, Enter, F1..F12, an arrow key, Home, End, PageUp or PageDown",
      ),
    ),
  )
  assert_eq(
    ok([shortcut(0, "Mod+T")]),
    Err(InvalidShortcut(0, "shortcut id must be positive")),
  )
}

///|
test "a declared shortcut is delivered after its key press, in the active window" {
  let app = WidgetApp::new(fn() { column(1, [button(2, "x")]) }, shortcuts=[
    shortcut(10, "Mod+S"),
    shortcut(11, "Ctrl+Shift+Z"),
    shortcut(12, "F5"),
  ])
  let (session, host) = start_widgets(app)
  host.press_key("s", mod_ctrl | mod_primary)
  host.press_key("z", mod_ctrl | mod_primary | mod_shift)
  host.press_key("s", mod_alt)
  host.press_key("F5", 0)
  host.press_key("q", mod_ctrl | mod_primary)
  assert_eq(session.pump(), Ok(true))
  assert_eq(app.log, [
    "key-pressed key=\"s\" mods=18", "shortcut-activated id=10", "key-pressed key=\"z\" mods=19",
    "shortcut-activated id=11", "key-pressed key=\"s\" mods=4", "key-pressed key=\"F5\" mods=0",
    "shortcut-activated id=12", "key-pressed key=\"q\" mods=18",
  ])
}

///|
test "context menus are delivered as menu events of their items" {
  let app = WidgetApp::new(fn() {
    column(1, [
      label(2, "right click me").with_menu([
        menu_item(20, "Copy", shortcut="c"),
        menu_separator(),
        menu_item(21, "Disabled", enabled=false),
      ]),
    ])
  })
  let (session, host) = start_widgets(app)
  assert_eq(host.context_menu_of(2).unwrap().length(), 3)
  host.choose_context_item(2, 20)
  host.choose_context_item(2, 21) // disabled: never shown as choosable
  host.choose_context_item(2, 99) // not in the menu
  host.choose_context_item(2, 0) // the separator
  assert_eq(session.pump(), Ok(true))
  assert_eq(app.log, ["menu-selected id=20"])
}

///|
test "a bound context menu is replaced in place" {
  let rt_slot : Ref[Runtime?] = Ref(None)
  let app = WidgetApp::new(fn() { column(1, [label(2, "x")]) }, setup_fn=fn(
    rt,
  ) {
    rt_slot.val = Some(rt)
  })
  let (session, host) = start_widgets(app)
  let rt = rt_slot.val.unwrap()
  let on = Signal::new(rt, false)
  rt.bind_context_menu(2, fn() {
    if on.get() {
      [menu_item(5, "Go")]
    } else {
      []
    }
  })
  assert_eq(session.flush(), Ok(true))
  assert_eq(host.context_menu_of(2).unwrap().length(), 0)
  on.set(true)
  assert_eq(session.flush(), Ok(true))
  assert_eq(host.context_menu_of(2).unwrap().length(), 1)
  assert_eq(session.stats().view_evals, 1)
  on.set(false)
  assert_eq(session.flush(), Ok(true))
  assert_eq(host.context_menu_of(2).unwrap().length(), 0)
}

///|
test "the trace shows the new patches and events" {
  assert_eq(format_patch(Move(3, 1, 0)), "move id=3 parent=1 index=0")
  assert_eq(
    format_patch(SetImage(2, Encoded(test_png))),
    "set-image id=2 source=encoded format=png bytes=79",
  )
  assert_eq(
    format_patch(SetImage(2, Rgba(2, 2, Bytes::make(16, b'\x00')))),
    "set-image id=2 source=rgba size=2x2 bytes=16",
  )
  assert_eq(
    format_patch(SetImageFit(2, Original)),
    "set-image-fit id=2 fit=none",
  )
  assert_eq(
    format_patch(SetOptions(3, ["a", "b\"c"])),
    "set-options id=3 options=\"a\",\"b\\\"c\"",
  )
  assert_eq(format_patch(SetSelected(3, -1)), "set-selected id=3 index=-1")
  assert_eq(
    format_patch(SetProgress(4, 0.5, false)),
    "set-progress id=4 value=0.5 indeterminate=false",
  )
  assert_eq(
    format_patch(SetRange(5, 0.0, 10.0, 1.0)),
    "set-range id=5 min=0 max=10 step=1",
  )
  assert_eq(format_patch(SetValue(5, 2.5)), "set-value id=5 value=2.5")
  assert_eq(format_event(OptionSelected(3, 1)), "option-selected id=3 index=1")
  assert_eq(format_event(ValueChanged(5, 2.5)), "value-changed id=5 value=2.5")
  assert_eq(
    format_event(ImageDecoded(2, 16, 8)),
    "image-decoded id=2 size=16x8",
  )
  assert_eq(format_event(ShortcutActivated(9)), "shortcut-activated id=9")
}
