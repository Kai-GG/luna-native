///|
test "validate_windows checks windows, cross-window IDs, icons, menus and cursors" {
  let root0 = column(1, [button(2, "OK", cursor=cursor_pointer)])
  let root1 = column(10, [label(11, "Inspector")])
  let valid_icon = Icon::new(2, 2, Bytes::make(16, b'\xFF'))
  let valid_menu = [
    menu("File", [
      menu_item(100, "Open", shortcut="o"),
      menu_separator(),
      menu_item(101, "Quit", shortcut="q"),
    ]),
  ]
  assert_eq(
    validate_windows([
      Window::new(0, "Main", root0, icon=Some(valid_icon), menus=valid_menu),
      Window::new(1, "Inspector", root1, width=300, height=200),
    ]),
    Ok(()),
  )
  // Missing primary window 0
  assert_true(
    match validate_windows([Window::new(1, "Only", root1)]) {
      Err(InvalidWindow(0, _)) => true
      _ => false
    },
  )
  // Duplicate window id
  assert_eq(
    validate_windows([Window::new(0, "A", root0), Window::new(0, "B", root1)]),
    Err(DuplicateWindow(0)),
  )
  // Duplicate element id across two different windows
  assert_eq(
    validate_windows([
      Window::new(0, "A", column(1, [label(2, "a")])),
      Window::new(1, "B", column(10, [label(2, "dup")])),
    ]),
    Err(DuplicateId(2)),
  )
  // Unknown cursor
  assert_eq(
    validate(button(1, "X", cursor="bogus")),
    Err(UnknownCursor(1, "bogus")),
  )
  // Bad RGBA length
  assert_eq(
    validate_windows([
      Window::new(
        0,
        "A",
        root0,
        icon=Some(Icon::new(2, 2, Bytes::make(8, b'\x00'))),
      ),
    ]),
    Err(InvalidIcon(0)),
  )
  // Duplicate menu item id & invalid menu tab/newline
  assert_true(
    match
      validate_windows([
        Window::new(0, "A", root0, menus=[
          menu("File", [menu_item(1, "A"), menu_item(1, "B")]),
        ]),
      ]) {
      Err(InvalidMenu(0, _)) => true
      _ => false
    },
  )
  assert_true(
    match
      validate_windows([
        Window::new(0, "A", root0, menus=[menu("Bad\tTitle", [])]),
      ]) {
      Err(InvalidMenu(0, _)) => true
      _ => false
    },
  )
}

///|
struct DesktopTestApp {
  rt : Runtime
  title : Signal[String]
  show_inspector : Signal[Bool]
  guard_close : Signal[Bool]
  count : Signal[Int32]
  status : Signal[String]
  pointer_mode : Signal[Bool]
  closed_windows : Array[Int32]
}

///|
fn DesktopTestApp::new() -> DesktopTestApp {
  let rt = Runtime::new()
  {
    rt,
    title: Signal::new(rt, "Main Window"),
    show_inspector: Signal::new(rt, false),
    guard_close: Signal::new(rt, true),
    count: Signal::new(rt, 0),
    status: Signal::new(rt, ""),
    pointer_mode: Signal::new(rt, true),
    closed_windows: [],
  }
}

///|
impl App for DesktopTestApp with fn runtime(self) {
  self.rt
}

///|
impl App for DesktopTestApp with fn view(self) {
  let theme_tag = match self.rt.theme() {
    Light => "light"
    Dark => "dark"
  }
  column(1, [
    label(2, "Count: \{self.count.get()} (\{theme_tag})"),
    button(
      3,
      "Open Inspector",
      cursor=if self.pointer_mode.get() { cursor_pointer } else { "" },
    ),
    label(4, self.status.get()),
  ])
}

///|
impl App for DesktopTestApp with fn windows(self) {
  let icon = Icon::new(
    1,
    1,
    Bytes::from_array([b'\x10', b'\x20', b'\x30', b'\xFF']),
  )
  let menus = [
    menu("Actions", [
      menu_item(101, "Copy Status", shortcut="c"),
      menu_item(102, "Paste Status", shortcut="v"),
      menu_separator(),
      menu_item(103, "Open File"),
      menu_item(104, "Save File"),
      menu_item(105, "Confirm"),
      menu_item(106, "Quit", shortcut="q"),
    ]),
  ]
  let out = [
    Window::new(0, self.title.get(), App::view(self), icon=Some(icon), menus~),
  ]
  if self.show_inspector.get() {
    out.push(
      Window::new(
        1,
        "Inspector",
        column(20, [
          label(21, "Inspecting \{self.count.get()}"),
          button(22, "Bump"),
          button(23, "Toggle Cursor"),
        ]),
        width=300,
        height=180,
      ),
    )
  }
  out
}

///|
impl App for DesktopTestApp with fn on_event(self, event) {
  match event {
    Pressed(3) => self.show_inspector.set(true)
    Pressed(22) => {
      self.count.update(fn(n) { n + 1 })
      self.title.set("Count is \{self.count.get()}")
    }
    Pressed(23) => self.pointer_mode.update(fn(p) { !p })
    MenuSelected(101) => self.rt.set_clipboard("count=\{self.count.get()}")
    MenuSelected(102) => self.rt.read_clipboard(1)
    MenuSelected(103) => self.rt.open_file_dialog(2, "Open Note")
    MenuSelected(104) => self.rt.save_file_dialog(3, "Save Note", "note.txt")
    MenuSelected(105) =>
      self.rt.message_dialog(4, "Confirm", "Continue?", confirm=true)
    MenuSelected(106) => self.rt.quit()
    ClipboardRead(1, text) => self.status.set("clip:\{text}")
    DialogResult(2, ok, path) => self.status.set("open:\{ok}:\{path}")
    DialogResult(3, ok, path) => self.status.set("save:\{ok}:\{path}")
    DialogResult(4, ok, _) => self.status.set("confirm:\{ok}")
    CloseRequested(0) =>
      if self.guard_close.get() {
        self.rt.cancel_close()
        self.guard_close.set(false)
        self.status.set("close vetoed once")
      }
    CloseRequested(1) => ()
    WindowClosed(1) => {
      self.closed_windows.push(1)
      self.show_inspector.set(false)
    }
    _ => ()
  }
}

///|
test "Protocol v4 end-to-end on MemoryHost: multi-window, theme, menus, clipboard, dialogs, cursors, close veto" {
  let host = MemoryHost::new()
  host.set_theme(Dark)
  let app = DesktopTestApp::new()

  // Open secondary window, activate it, test Tab focus inside window 1, resize window 1, bump count
  host.push_event(Pressed(3))
  host.push_event(Activated(1, true))
  host.press_key("Tab", 0)
  host.push_window_resize(1, 420, 260)
  host.push_event(Pressed(22))
  host.push_event(Pressed(23))

  // Close secondary window (not cancelled -> CloseWindow(1) + WindowClosed(1))
  host.push_event(CloseRequested(1))

  // Theme change Dark -> Light
  host.push_theme(Light)

  // Menu -> clipboard write + read
  host.push_event(MenuSelected(101))
  host.push_event(MenuSelected(102))

  // Menu -> open, save, confirm dialogs
  host.push_dialog_reply(true, "/tmp/hello.txt")
  host.push_event(MenuSelected(103))
  host.push_dialog_reply(true, "/tmp/out.txt")
  host.push_event(MenuSelected(104))
  host.push_dialog_reply(true, "")
  host.push_event(MenuSelected(105))

  // First CloseRequested(0) is vetoed; second closes the app
  host.push_event(CloseRequested(0))
  host.push_event(CloseRequested(0))

  assert_eq(run(host, app), Ok(()))
  assert_true(host.is_closed())
  assert_eq(host.window_count(), 1)
  assert_eq(app.closed_windows, [1])
  assert_eq(host.title_of(0), Some("Count is 1"))
  assert_true(host.icon_of(0) is Some(_))
  assert_eq(host.cursor_of(3), Some(""))
  assert_eq(host.clipboard_text(), "count=1")
  assert_eq(host.text_of(2), Some("Count: 1 (light)"))
  assert_eq(host.text_of(4), Some("close vetoed once"))
  // Verify Tab focused button 22 in window 1 (not window 0's button 3)
  let focused_22 = host.batches.any(fn(b) { b.contains(Focus(22)) })
  assert_true(focused_22)
  // Verify window 1 was laid out at its resized width 420
  let frame_20 = host.frame_of(20)
  assert_eq(frame_20, Some(Frame::new(20, 0, 0, 420, 260)))
}

///|
test "Runtime::quit exits cleanly and TracingHost formats Protocol v4 lines" {
  let host = MemoryHost::new()
  host.set_theme(Dark)
  let lines : Array[String] = []
  let traced = TracingHost::new(host, fn(line) { lines.push(line) })
  let app = DesktopTestApp::new()
  host.push_event(MenuSelected(106)) // calls rt.quit()
  assert_eq(run(traced, app), Ok(()))
  assert_true(lines.contains("luna: theme dark"))
  assert_true(
    lines.contains("luna: patch set-title window=0 title=\"Main Window\""),
  )
  assert_true(lines.contains("luna: patch set-icon window=0 size=1x1"))
  assert_true(lines.contains("luna: patch set-menu window=0 menus=1"))
  assert_true(lines.contains("luna: patch set-cursor id=3 cursor=\"pointer\""))
  assert_true(lines.contains("luna: event menu-selected id=106"))
  assert_true(lines.contains("luna: close"))
}

///|
/// A one-window app whose primary window declares `width` x `height`.
struct SizedApp {
  rt : Runtime
  width : Int32
  height : Int32
}

///|
impl App for SizedApp with fn runtime(self) {
  self.rt
}

///|
impl App for SizedApp with fn view(_self) {
  column(1, [label(2, "sized")])
}

///|
impl App for SizedApp with fn windows(self) {
  [
    Window::new(
      0,
      "Sized",
      App::view(self),
      width=self.width,
      height=self.height,
    ),
  ]
}

///|
fn start_sized(
  width : Int32,
  height : Int32,
) -> (MemoryHost, Array[String]) raise {
  let host = MemoryHost::new()
  let lines : Array[String] = []
  let traced = TracingHost::new(host, fn(line) { lines.push(line) })
  host.push_event(Closed)
  let app : SizedApp = { rt: Runtime::new(), width, height, }
  assert_eq(run(traced, app), Ok(()))
  (host, lines)
}

///|
test "primary window declared size is applied before the first layout" {
  let (host, lines) = start_sized(460, 560)
  assert_eq(Host::window_viewport(host, 0), (460, 560))
  assert_true(
    lines.contains("luna: patch set-window-size window=0 size=460x560"),
  )
  // Sent before the tree is mounted, so the first layout already uses it.
  let size_at = lines.search(
    "luna: patch set-window-size window=0 size=460x560",
  )
  let create_at = lines.search(
    "luna: patch create id=1 parent=0 index=0 kind=column text=\"\"",
  )
  assert_true(size_at.unwrap() < create_at.unwrap())
  match host.frame_of(1) {
    Some(f) => assert_eq(f.width, 460)
    None => abort("root was not placed")
  }
}

///|
test "primary window without a declared size keeps the host default" {
  for pair in [(0, 0), (460, 0), (0, 560)] {
    let (w, h) = pair
    let (host, lines) = start_sized(w, h)
    assert_eq(Host::window_viewport(host, 0), (360, 240))
    for line in lines {
      assert_false(line.contains("set-window-size"))
    }
  }
}

///|
test "MemoryHost SetWindowSize resizes existing windows and rejects bad input" {
  let host = MemoryHost::new()
  assert_true(Host::apply(host, [SetWindowSize(0, 800, 600)]))
  assert_eq(Host::window_viewport(host, 0), (800, 600))
  assert_true(Host::apply(host, [OpenWindow(1, "Second", 280, 180)]))
  assert_true(Host::apply(host, [SetWindowSize(1, 300, 200)]))
  assert_eq(Host::window_viewport(host, 1), (300, 200))
  assert_false(Host::apply(host, [SetWindowSize(0, 0, 600)]))
  assert_false(Host::apply(host, [SetWindowSize(0, 800, -1)]))
  assert_false(Host::apply(host, [SetWindowSize(9, 800, 600)]))
  assert_eq(Host::window_viewport(host, 0), (800, 600))
}
