///|
fn hover_look() -> VisualStyle {
  { ..VisualStyle::new(), background_color: Color::hex("#ff0000"), }
}

///|
fn press_look() -> VisualStyle {
  {
    ..VisualStyle::new(),
    background_color: Color::hex("#0000ff"),
    opacity: 0.5,
  }
}

///|
fn base_look() -> VisualStyle {
  {
    ..VisualStyle::new(),
    background_color: Color::hex("#ffffff"),
    color: Color::hex("#111111"),
    border_radius: 6.0,
  }
}

///|
struct Card {
  runtime : Runtime
  seen : Array[String]
  title : Signal[String]
}

///|
fn Card::new() -> Card {
  let runtime = Runtime::new()
  { runtime, seen: [], title: Signal::new(runtime, "card"), }
}

///|
impl App for Card with fn runtime(self) {
  self.runtime
}

///|
impl App for Card with fn view(self) {
  column(1, [
    column(
      2,
      [label(3, self.title.get()), button(4, "inner")],
      style=Style::new().with_visual(base_look()),
      interactive=interact_click | interact_double_click,
      hover_style=Some(hover_look()),
      pressed_style=Some(press_look()),
    ),
    label(5, "static"),
    input(6, "", placeholder="name", password=true),
    textarea(7, ""),
  ])
}

///|
impl App for Card with fn on_event(self, event) {
  self.seen.push(format_event(event))
}

///|
fn start_card() -> (MemoryHost, Card, Session[MemoryHost, Card]) {
  let host = MemoryHost::new(width=300, height=300)
  let app = Card::new()
  let session = match Session::start(host, app) {
    Ok(s) => s
    Err(_) => panic()
  }
  (host, app, session)
}

///|
test "interactive nodes opt in with SetInteractive, plain nodes cost nothing" {
  let (host, _, _) = start_card()
  // Click and hover are asked for explicitly; the hover look adds hover and
  // the pressed look adds press (so it can end when the pointer leaves).
  assert_eq(host.interactive_of(2), Some(15))
  assert_eq(host.interactive_of(3), Some(0))
  assert_eq(host.interactive_of(5), Some(0))
  assert_eq(host.placeholder_of(6), Some("name"))
  assert_eq(host.password_of(6), Some(true))
  assert_eq(host.placeholder_of(7), Some(""))
  let creates = host.batches[0].filter(fn(p) {
    match p {
      SetInteractive(_, _) => true
      _ => false
    }
  })
  assert_eq(creates, [SetInteractive(2, 15)])
}

///|
test "click and double click reach the app; unlistened events are never delivered" {
  let (host, app, session) = start_card()
  host.click(2)
  host.double_click(2)
  host.click(5)
  host.hover(5)
  host.click(3)
  assert_eq(session.pump(), Ok(true))
  assert_eq(app.seen, [
    "pointer-down id=2",
    "pointer-up id=2",
    "clicked id=2",
    "pointer-down id=2",
    "pointer-up id=2",
    "clicked id=2",
    "double-clicked id=2",
  ])
}

///|
test "interactive bits can be chosen per event kind" {
  let host = MemoryHost::new(width=100, height=100)
  let app = FnApp::new(Runtime::new(), fn() {
    column(1, [
      row(2, [], interactive=interact_click),
      row(3, [], interactive=interact_hover),
      label(4, "x").clickable(double=true),
      image(5, Empty).with_interactive(interact_press),
    ])
  })
  let session = match Session::start(host, app) {
    Ok(s) => s
    Err(_) => panic()
  }
  assert_eq(host.interactive_of(2), Some(1))
  assert_eq(host.interactive_of(3), Some(4))
  assert_eq(host.interactive_of(4), Some(3))
  assert_eq(host.interactive_of(5), Some(8))
  ignore(session)
}

///|
test "hover and pressed looks are one SetVisualStyle each, with no layout" {
  let (host, app, session) = start_card()
  let before = session.stats()
  let patches_before = host.visual_patches
  host.hover(2)
  assert_eq(session.pump(), Ok(true))
  let hovered = host.visual_of(2).unwrap()
  assert_eq(hovered.background_color, Color::hex("#ff0000"))
  // The rest of the base look stays.
  assert_eq(hovered.color, Color::hex("#111111"))
  assert_eq(hovered.border_radius, 6.0)
  host.press_down(2)
  assert_eq(session.pump(), Ok(true))
  let pressed = host.visual_of(2).unwrap()
  assert_eq(pressed.background_color, Color::hex("#0000ff"))
  assert_eq(pressed.opacity, 0.5)
  assert_eq(pressed.color, Color::hex("#111111"))
  host.press_up(2)
  assert_eq(session.pump(), Ok(true))
  assert_eq(host.visual_of(2).unwrap().background_color, Color::hex("#ff0000"))
  assert_eq(host.visual_of(2).unwrap().opacity, 1.0)
  host.unhover(2)
  assert_eq(session.pump(), Ok(true))
  assert_eq(host.visual_of(2).unwrap(), base_look())
  let after = session.stats()
  assert_eq(host.visual_patches - patches_before, 4)
  assert_eq(after.view_evals, before.view_evals)
  assert_eq(after.full_commits, before.full_commits)
  assert_eq(after.layouts, before.layouts)
  assert_eq(after.taffy_nodes_synced, before.taffy_nodes_synced)
  assert_eq(after.measure_calls, before.measure_calls)
  // The app still saw the events.
  assert_true(app.seen.contains("pointer-entered id=2"))
  assert_true(app.seen.contains("pointer-exited id=2"))
}

///|
test "leaving while the button is down ends the pressed look too" {
  let (host, _, session) = start_card()
  host.hover(2)
  host.press_down(2)
  assert_eq(session.pump(), Ok(true))
  assert_eq(host.visual_of(2).unwrap().opacity, 0.5)
  host.unhover(2)
  assert_eq(session.pump(), Ok(true))
  assert_eq(host.visual_of(2).unwrap(), base_look())
  // A late PointerUp changes nothing.
  host.press_up(2)
  assert_eq(session.pump(), Ok(true))
  assert_eq(host.visual_of(2).unwrap(), base_look())
}

///|
test "a view re-evaluation keeps the hover look and sends no flicker" {
  let (host, app, session) = start_card()
  host.hover(2)
  assert_eq(session.pump(), Ok(true))
  let patches = host.visual_patches
  app.title.set("renamed")
  assert_eq(session.pump(), Ok(true))
  assert_eq(host.text_of(3), Some("renamed"))
  assert_eq(host.visual_of(2).unwrap().background_color, Color::hex("#ff0000"))
  assert_eq(host.visual_patches, patches)
  host.unhover(2)
  assert_eq(session.pump(), Ok(true))
  assert_eq(host.visual_of(2).unwrap(), base_look())
}

///|
struct ThemedCard {
  runtime : Runtime
}

///|
impl App for ThemedCard with fn runtime(self) {
  self.runtime
}

///|
impl App for ThemedCard with fn view(_) {
  column(1, [column(2, [label(3, "x")], hover_style=Some(hover_look()))])
}

///|
impl App for ThemedCard with fn setup(self) {
  let rt = self.runtime
  rt.bind_visual_style(2, fn() {
    { ..VisualStyle::new(), background_color: Some(rt.palette().card), }
  })
}

///|
test "hover never breaks bound visual styles or theme changes" {
  let host = MemoryHost::new(width=200, height=100)
  host.set_theme(Light)
  let app : ThemedCard = { runtime: Runtime::new() }
  let session = match Session::start(host, app) {
    Ok(s) => s
    Err(_) => panic()
  }
  let light = ThemePalette::of(Light)
  let dark = ThemePalette::of(Dark)
  assert_eq(host.interactive_of(2), Some(4))
  assert_eq(host.visual_of(2).unwrap().background_color, Some(light.card))
  host.hover(2)
  assert_eq(session.pump(), Ok(true))
  assert_eq(host.visual_of(2).unwrap().background_color, Color::hex("#ff0000"))
  // The theme flips while hovered: the hover look stays on top...
  host.push_theme(Dark)
  assert_eq(session.pump(), Ok(true))
  assert_eq(host.visual_of(2).unwrap().background_color, Color::hex("#ff0000"))
  // ... and the new theme colour is what the card returns to.
  host.unhover(2)
  assert_eq(session.pump(), Ok(true))
  assert_eq(host.visual_of(2).unwrap().background_color, Some(dark.card))
  assert_eq(session.stats().full_commits, 0)
}

///|
struct Grow {
  runtime : Runtime
}

///|
impl App for Grow with fn runtime(self) {
  self.runtime
}

///|
impl App for Grow with fn view(_) {
  column(1, [
    label(
      2,
      "word",
      hover_style=Some({ ..VisualStyle::new(), font_size: Some(30.0), }),
    ),
  ])
}

///|
test "a hover look that changes the font re-measures, one that does not never does" {
  let host = MemoryHost::new(width=300, height=200)
  let app : Grow = { runtime: Runtime::new() }
  let session = match Session::start(host, app) {
    Ok(s) => s
    Err(_) => panic()
  }
  let before = session.stats()
  host.hover(2)
  assert_eq(session.pump(), Ok(true))
  assert_eq(host.visual_of(2).unwrap().font_size, Some(30.0))
  let mid = session.stats()
  assert_true(mid.layouts > before.layouts)
  assert_eq(mid.view_evals, before.view_evals)
  host.unhover(2)
  assert_eq(session.pump(), Ok(true))
  assert_eq(host.visual_of(2).unwrap().font_size, None)
  assert_true(session.stats().layouts > mid.layouts)
}

///|
struct Handlers {
  runtime : Runtime
  log : Array[String]
  armed : Signal[Bool]
}

///|
impl App for Handlers with fn runtime(self) {
  self.runtime
}

///|
impl App for Handlers with fn view(_) {
  column(1, [label(2, "tap me"), input(3, ""), textarea(4, "")])
}

///|
impl App for Handlers with fn setup(self) {
  let rt = self.runtime
  let log = self.log
  rt.on_click(2, fn() { log.push("click") })
  rt.on_double_click(2, fn() { log.push("double") })
  rt.on_hover(2, fn(on) { log.push("hover=\{on}") })
  rt.on_press(2, fn(on) { log.push("press=\{on}") })
  rt.on_submit(3, fn() { log.push("submit") })
  rt.on_file_drop(fn(win, paths) { log.push("drop \{win} \{paths.join(",")}") })
  rt.bind_hover_style(2, fn() {
    if self.armed.get() {
      Some(hover_look())
    } else {
      None
    }
  })
}

///|
test "Runtime callbacks opt the node in and are dispatched" {
  let host = MemoryHost::new(width=200, height=100)
  let app : Handlers = {
    runtime: Runtime::new(),
    log: [],
    armed: Signal::new(Runtime::new(), false),
  }
  let session = match Session::start(host, app) {
    Ok(s) => s
    Err(_) => panic()
  }
  // Bits come from the handlers alone: click, double click, hover, press.
  assert_eq(host.interactive_of(2), Some(15))
  host.click(2)
  host.double_click(2)
  host.hover(2)
  host.unhover(2)
  host.type_text(3, "x")
  host.submit(3)
  host.submit(4)
  host.drop_files(0, ["/tmp/a.txt", "/tmp/b c.txt"])
  assert_eq(session.pump(), Ok(true))
  assert_eq(app.log, [
    "press=true",
    "press=false",
    "click",
    "press=true",
    "press=false",
    "click",
    "double",
    "hover=true",
    "hover=false",
    "submit",
    "drop 0 /tmp/a.txt,/tmp/b c.txt",
  ])
}

///|
test "a handler registered in a scope that ends takes its SetInteractive with it" {
  let host = MemoryHost::new(width=200, height=100)
  let runtime = Runtime::new()
  let app = FnApp::new(runtime, fn() { column(1, [column(2, [label(3, "row")])]) })
  let session = match Session::start(host, app) {
    Ok(s) => s
    Err(_) => panic()
  }
  assert_eq(host.interactive_of(2), Some(0))
  let clicks : Ref[Int32] = Ref(0)
  let dispose = runtime.create_root(fn(_) {
    runtime.on_click(2, fn() { clicks.val += 1 })
  })
  assert_eq(session.flush(), Ok(true))
  assert_eq(host.interactive_of(2), Some(1))
  host.click(2)
  assert_eq(session.pump(), Ok(true))
  assert_eq(clicks.val, 1)
  dispose()
  assert_eq(session.flush(), Ok(true))
  assert_eq(host.interactive_of(2), Some(0))
  host.click(2)
  assert_eq(session.pump(), Ok(true))
  assert_eq(clicks.val, 1)
}

///|
test "Submitted is for single-line inputs only and honours enabled" {
  let host = MemoryHost::new(width=200, height=100)
  let app = FnApp::new(Runtime::new(), fn() {
    column(1, [input(2, ""), textarea(3, ""), input(4, "", enabled=false)])
  })
  let seen : Array[Event] = []
  let session = match Session::start(host, app) {
    Ok(s) => s
    Err(_) => panic()
  }
  host.submit(2)
  host.submit(3)
  host.submit(4)
  host.submit(99)
  while true {
    match Host::try_next_event(host) {
      Some(Closed) | None => break
      Some(e) => seen.push(e)
    }
  }
  assert_eq(seen, [Submitted(2)])
  ignore(session)
}

///|
test "placeholder and password are diffed, bound and validated" {
  let before = input(2, "", placeholder="a")
  let next = input(2, "", placeholder="b", password=true)
  assert_eq(update(column(1, [before]), column(1, [next])), [
    SetPlaceholder(2, "b"),
    SetPassword(2, true),
  ])
  assert_eq(initial(column(1, [before])), [
    Create(1, 0, 0, "column", ""),
    Create(2, 1, 0, "input", ""),
    SetPlaceholder(2, "a"),
  ])
  assert_eq(validate(column(1, [label(2, "x").with_placeholder("no")])), Err(
    InvalidWidget(2, "placeholder and password are for input"),
  ))
  assert_eq(
    validate(column(1, [input(2, "", placeholder="a\nb")])),
    Err(InvalidWidget(2, "placeholder contains NUL or a line break")),
  )
  assert_eq(
    validate(column(1, [button(2, "x").with_interactive(1)])),
    Err(InvalidWidget(2, "only containers, labels and images are interactive")),
  )
  assert_eq(
    validate(column(1, [row(2, []).with_interactive(16)])),
    Err(InvalidWidget(2, "unknown interactive bits")),
  )
  let host = MemoryHost::new(width=100, height=100)
  assert_false(Host::apply(host, [Create(1, 0, 0, "label", ""), SetPlaceholder(1, "x")]))
}

///|
struct Fields {
  runtime : Runtime
  hint : Signal[String]
  secret : Signal[Bool]
}

///|
impl App for Fields with fn runtime(self) {
  self.runtime
}

///|
impl App for Fields with fn view(_) {
  column(1, [input(2, "")])
}

///|
impl App for Fields with fn setup(self) {
  self.runtime.bind_placeholder(2, fn() { self.hint.get() })
  self.runtime.bind_password(2, fn() { self.secret.get() })
}

///|
test "bound placeholder and password update with one patch each and no view" {
  let host = MemoryHost::new(width=100, height=100)
  let runtime = Runtime::new()
  let app : Fields = {
    runtime,
    hint: Signal::new(runtime, "first"),
    secret: Signal::new(runtime, false),
  }
  let session = match Session::start(host, app) {
    Ok(s) => s
    Err(_) => panic()
  }
  assert_eq(host.placeholder_of(2), Some("first"))
  assert_eq(host.password_of(2), Some(false))
  let before = session.stats()
  app.hint.set("second")
  app.secret.set(true)
  assert_eq(session.pump(), Ok(true))
  assert_eq(host.placeholder_of(2), Some("second"))
  assert_eq(host.password_of(2), Some(true))
  let after = session.stats()
  assert_eq(after.view_evals, before.view_evals)
  assert_eq(after.binding_patches, before.binding_patches + 2)
  assert_eq(after.layouts, before.layouts)
}

///|
test "open_external validates the target and queues OpenExternal" {
  let good = [
    "https://example.com/a?b=c#d", "http://localhost:8080", "mailto:kai@example.com",
    "file:///home/kai/notes.txt", "/home/kai/notes.txt", "relative/doc.pdf",
    "C:\\Users\\kai\\doc.pdf", "~/x.png", "HTTPS://EXAMPLE.COM",
  ]
  for t in good {
    assert_true(is_safe_external_target(t))
  }
  let bad = [
    "", " ", " https://a.b", "https://a.b ", "javascript:alert(1)", "data:text/html,x",
    "vbscript:x", "ftp://a.b/c", "ms-msdt:/id", "shell:startup", "http:///x", "https://",
    "http:/a", "mailto:", "file:/etc/passwd", "file://", "-rf", "--version",
    "a\u{0}b", "https://a.b/\n", "https://a.b/\r\nX: y", "https://a\u{7}.b", "/tmp/run.sh",
    "C:\\Windows\\system32\\calc.exe", "x.EXE", "x.exe.", "file:///tmp/a.desktop",
    "/Applications/Foo.app", "payload.bat", "x.lnk",
  ]
  for t in bad {
    assert_false(is_safe_external_target(t))
  }
  let host = MemoryHost::new(width=100, height=100)
  let rt = Runtime::new()
  let app = FnApp::new(rt, fn() { column(1, []) })
  let session = match Session::start(host, app) {
    Ok(s) => s
    Err(_) => panic()
  }
  assert_true(rt.open_external("https://example.com"))
  assert_false(rt.open_external("javascript:alert(1)"))
  assert_false(rt.open_external(""))
  assert_true(rt.open_external("/tmp/report.pdf"))
  assert_eq(session.flush(), Ok(true))
  assert_eq(host.external_opens, ["https://example.com", "/tmp/report.pdf"])
  assert_eq(rt.reactive_errors().length(), 2)
  // A host refuses an unsafe target even if the core was bypassed.
  assert_false(Host::apply(host, [OpenExternal("javascript:1")]))
  assert_eq(host.external_opens.length(), 2)
}

///|
test "FilesDropped reaches on_event with the window and paths" {
  let host = MemoryHost::new(width=100, height=100)
  let app = Card::new()
  let session = match Session::start(host, app) {
    Ok(s) => s
    Err(_) => panic()
  }
  host.drop_files(0, ["/a/b.txt"])
  assert_eq(session.pump(), Ok(true))
  assert_eq(app.seen, ["files-dropped window=0 paths=\"/a/b.txt\""])
}

///|
test "format_patch and format_event render the v8 messages" {
  assert_eq(format_patch(SetInteractive(2, 5)), "set-interactive id=2 flags=5")
  assert_eq(format_patch(SetPlaceholder(2, "q")), "set-placeholder id=2 text=\"q\"")
  assert_eq(format_patch(SetPassword(2, true)), "set-password id=2 password=true")
  assert_eq(
    format_patch(OpenExternal("https://a.b")),
    "open-external target=\"https://a.b\"",
  )
  assert_eq(format_event(Submitted(3)), "submitted id=3")
  assert_eq(format_event(Clicked(3)), "clicked id=3")
}

///|
test "VisualStyle::overlay lays only the set fields on top" {
  let base = base_look()
  let over = { ..VisualStyle::new(), opacity: 0.4, border_radius: 2.0, }
  let merged = base.overlay(over)
  assert_eq(merged.background_color, base.background_color)
  assert_eq(merged.opacity, 0.4)
  assert_eq(merged.border_radius, 2.0)
  assert_eq(base.overlay(VisualStyle::new()), base)
}
