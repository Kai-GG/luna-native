///|
/// Win32 backend hardening checks (run by CI on Windows, see
/// tests/windows-hardening.ps1).
///
/// Drives the shim ABI and the core patches directly with what used to crash,
/// leak or fall back to hardcoded sizes, and asserts the process is still alive
/// and answering:
///
/// - a secondary window whose `<Input>` / `<TextArea>` have a context menu (a
///   subclassed EDIT) is closed with `CloseWindow`, repeatedly;
/// - native measurements of select / progress / slider;
/// - a component tree deeper than the 24 levels the z-order path used to hold,
///   with `Create` at an index, `Move` and `Remove`;
/// - styles on `<Scroll>` (border, radius, background) and on a plain button
///   (opacity), a container with a cursor.
///
/// With `--hold` it keeps the window (a padded green pill, and a dark card
/// holding an unstyled label and a styled input) open until it is closed, so the script can read pixels.

///|
extern "C" fn exit_process(code : Int32) -> Unit = "exit"

///|
extern "C" fn c_flush_all(stream : Int64) -> Int32 = "fflush"

///|
/// Test hooks of `desktop/windows/windows.c` (not part of the shim ABI).
extern "C" fn luna_windows_debug(id : Int32, what : Int32) -> Int32 = "luna_windows_debug"

///|
extern "C" fn luna_windows_debug_mouse(
  win : Int32,
  kind : Int32,
  x : Int32,
  y : Int32,
) -> Int32 = "luna_windows_debug_mouse"

///|
extern "C" fn luna_windows_debug_hit(
  win : Int32,
  x : Int32,
  y : Int32,
) -> Int32 = "luna_windows_debug_hit"

///|
extern "C" fn luna_windows_debug_return(id : Int32) -> Int32 = "luna_windows_debug_return"

///|
#borrow(text)
extern "C" fn luna_windows_debug_drop(
  win : Int32,
  text : Bytes,
  len : Int32,
) -> Int32 = "luna_windows_debug_drop"

///|
extern "C" fn luna_windows_debug_drop_registered(win : Int32) -> Int32 = "luna_windows_debug_drop_registered"

///|
#borrow(text)
extern "C" fn luna_windows_debug_external_ok(
  text : Bytes,
  len : Int32,
) -> Int32 = "luna_windows_debug_external_ok"

///|
#borrow(text)
extern "C" fn luna_windows_debug_last_external_is(
  text : Bytes,
  len : Int32,
) -> Int32 = "luna_windows_debug_last_external_is"

///|
extern "C" fn luna_windows_debug_disable_external_open() -> Int32 = "luna_windows_debug_disable_external_open"

///|
/// Tray / notification probes: what 0 shown, 1 menu items with an id, 2 choose item k, 3 left click (through the
/// window procedure), 4 has an icon, 5 notifications requested, 6 balloons shown, 7 clicks seen.
extern "C" fn luna_windows_debug_tray(what : Int32, k : Int32) -> Int32 = "luna_windows_debug_tray"

///|
#borrow(text)
extern "C" fn luna_windows_debug_tray_title_is(
  text : Bytes,
  len : Int32,
) -> Int32 = "luna_windows_debug_tray_title_is"

///|
#borrow(text)
extern "C" fn luna_windows_debug_last_notify_is(
  text : Bytes,
  len : Int32,
) -> Int32 = "luna_windows_debug_last_notify_is"

///|
/// Protocol v10 probes: what 0 focusable, 1 holds the virtual focus, 2 is the node the core is told has focus.
extern "C" fn luna_windows_debug_focus(id : Int32, what : Int32) -> Int32 = "luna_windows_debug_focus"

///|
/// Window probes: 0..3 min width / min height / max width / max height, 4 topmost, 5 visible.
extern "C" fn luna_windows_debug_window(win : Int32, what : Int32) -> Int32 = "luna_windows_debug_window"

///|
/// A synthetic key-down of virtual key `vk` through the backend's key reporting, as if node `focused` had keyboard
/// focus: 1 when the key was swallowed, 0 when it is left to the controls.
extern "C" fn luna_windows_debug_key(vk : Int32, focused : Int32) -> Int32 = "luna_windows_debug_key"

///|
fn check(ok : Bool, what : String, code : Int32) -> Unit {
  if !ok {
    println("luna-hardening: FAILED " + what)
    ignore(c_flush_all(0L))
    exit_process(code)
  }
}

///|
fn card_style() -> @core.Style {
  let base = @core.Style::wide(300)
  {
    ..base,
    padding: @core.edges_all(16.0),
    visual: {
      ..@core.VisualStyle::new(),
      background_color: Some(@core.Color::rgb(32, 48, 64)),
    },
  }
}

///|
/// A padded `<Text>` pill: 12 on every side, bright green, black text. The
/// text box is inset by the padding and the host paints the ring around it.
fn pill_style() -> @core.Style {
  {
    ..@core.Style::new(),
    padding: @core.edges_all(12.0),
    flex_shrink: 0.0,
    visual: {
      ..@core.VisualStyle::new(),
      color: Some(@core.Color::rgb(0, 0, 0)),
      background_color: Some(@core.Color::rgb(0, 255, 0)),
    },
  }
}

///|
fn input_style() -> @core.Style {
  // a visual style without a background: the input keeps its own surface
  let base = @core.Style::wide(200)
  { ..base, visual: { ..@core.VisualStyle::new(), font_size: Some(16.0), }, }
}

///|
fn scroll_style() -> @core.Style {
  let base = @core.Style::wide(300)
  {
    ..base,
    height: Length(80.0),
    border: @core.edges_all(2.0),
    visual: {
      ..@core.VisualStyle::new(),
      background_color: Some(@core.Color::rgb(240, 240, 255)),
      border_color: Some(@core.Color::rgb(200, 0, 0)),
      border_radius: 8.0,
    },
  }
}

///|
fn faded_style() -> @core.Style {
  {
    ..@core.Style::new(),
    visual: { ..@core.VisualStyle::new(), opacity: 0.3, },
  }
}

///|
fn main {
  let hold = @env.args().contains("--hold")
  let host = match @windows.open_host() {
    Some(h) => h
    None => {
      println("luna-hardening: cannot open the Win32 host")
      ignore(c_flush_all(0L))
      exit_process(1)
      return
    }
  }
  let shim = host.shim
  let menu = [@core.menu_item(1, "Copy"), @core.menu_separator()]
  let kids : Array[@core.Element] = [
    @core.label(80, "PILL", style=pill_style()),
    @core.column(
      10,
      [
        @core.label(11, "On card   "),
        @core.input(12, "hi", style=input_style()),
      ],
      style=card_style(),
    ),
    @core.scroll(
      20,
      [@core.label(21, "inside a bordered scroll")],
      style=scroll_style(),
    ),
    @core.button(30, "Faded", style=faded_style()),
    @core.column(40, [@core.label(41, "pointer card")], cursor="pointer"),
    @core.select(50, ["One", "Two", "A much longer option"], selected=1),
    @core.progress(51, value=0.5),
    @core.slider(52, max=10.0, step=1.0),
    @core.input(60, "menu", menu~),
    @core.label(70, "label"),
  ]
  let root = @core.column(1, kids)
  check(host.apply(@core.initial(root)), "initial patches", 2)
  check(@core.relayout(host, root), "initial layout", 3)
  println("luna-hardening: scroll border, button opacity and cursor styles ok")

  // A secondary window with subclassed EDIT controls (context menus), closed
  // while the controls still exist; over and over so a leak or a stale node
  // shows up.
  for round in 0..<4 {
    let sub = @core.column(200, [
      @core.input(201, "abc", menu~),
      @core.textarea(202, "x\ny", menu~),
      @core.label(203, "second"),
    ])
    let opened = [@core.Patch::OpenWindow(1, "Second \{round}", 300, 200)]
    check(host.apply(opened), "open secondary window", 10)
    check(host.apply(@core.initial_window(1, sub)), "mount secondary tree", 11)
    check(
      @common.Shim::metric(shim, 1, 0) > 0,
      "secondary window has a client area",
      12,
    )
    check(
      host.apply([
        @core.Patch::SetContextMenu(201, [@core.menu_item(2, "Paste")]),
        @core.Patch::SetText(201, "changed"),
      ]),
      "restyle the menu of a mounted input",
      13,
    )
    check(
      host.apply([@core.Patch::CloseWindow(1)]),
      "close secondary window",
      14,
    )
    check(@common.Shim::metric(shim, 1, 0) == 0, "closed window is gone", 15)
    // the primary window still answers
    check(
      host.apply([@core.Patch::SetText(70, "after \{round}")]),
      "primary window alive after the close",
      16,
    )
  }
  // removing a mounted input with a context menu from the primary window
  check(host.apply([@core.Patch::Remove(60)]), "remove input with a menu", 17)
  println("luna-hardening: secondary window with context menus closes ok")

  // Native measurement (not the -1 that makes core use its estimate).
  let probes : Array[(Int32, String, Bytes)] = [
    (11, "select", b"One"),
    (11, "select", b"A much longer option"),
    (12, "progress", b""),
    (13, "slider", b""),
  ]
  let mut short_select = 0
  for p in probes {
    let (kind, name, text) = p
    let w = @common.Shim::measure(shim, kind, text, text.length(), 0)
    let h = @common.Shim::measure_height(shim)
    println("luna-hardening: measure \{name} \{text.length()}b -> \{w}x\{h}")
    check(w > 0 && h > 0, "native measure of \{name} is positive", 60 + kind)
    if kind == 11 && text.length() == 3 {
      short_select = w
    }
    if kind == 11 && text.length() > 3 {
      check(w > short_select, "select width follows its longest option", 70)
    }
    if kind == 13 {
      // taller than the trackbar thumb (about 20 px at 100%): never clipped
      check(h >= 22, "slider is tall enough for its thumb", 72)
    }
  }
  let (sw, sh) = @core.Host::measure(host, "select", "Two", 0)
  check(sw > 0 && sh > 0, "Host::measure select", 71)
  println("luna-hardening: native measurement of select/progress/slider ok")

  // A tree deeper than 24 levels in a scroll: created, inserted into at an
  // index, moved around, and removed together with a removed ancestor.
  let patches : Array[@core.Patch] = [
    @core.Patch::Create(100, 1, kids.length() - 1, "scroll", ""), // input 60 is gone
  ]
  let mut parent = 100
  for i in 0..<40 {
    let id = 101 + i * 2
    patches.push(@core.Patch::Create(id, parent, 0, "column", ""))
    patches.push(@core.Patch::Create(id + 1, id, 0, "label", "level \{i}"))
    parent = id
  }
  check(host.apply(patches), "deep tree", 80)
  // insert at an index (not an append), then move children of deep levels
  check(
    host.apply([
      @core.Patch::Create(300, 101, 0, "label", "first"),
      @core.Patch::Move(102, 101, 2),
      @core.Patch::Move(300, 101, 1),
      @core.Patch::Create(301, 177, 0, "input", "deep"),
      @core.Patch::SetText(301, "deeper"),
    ]),
    "create at an index and move in a deep tree",
    81,
  )
  check(host.apply([@core.Patch::Remove(100)]), "remove deep tree", 82)
  check(
    host.apply([@core.Patch::SetText(70, "still alive")]),
    "after removal",
    83,
  )
  println("luna-hardening: deep tree create/move/remove ok")
  check_interactions(host)
  check_tray(host)
  check_v10(host)
  println("luna-hardening: passed")
  ignore(c_flush_all(0L))
  if !hold {
    host.close()
    return
  }
  println("luna-hardening: holding")
  ignore(c_flush_all(0L))
  while true {
    match host.next_typed_event() {
      Resized => ignore(@core.relayout(host, root))
      Closed | CloseRequested(0) => break
      _ => ()
    }
  }
  host.close()
}

///|
/// The v8 events and nothing else (focus, resize, key presses ... come from the other checks).
fn drain_interaction(
  host : @common.NativeHost[@windows.WinShim],
) -> Array[@core.Event] {
  let out = []
  while true {
    match host.try_next_typed_event() {
      Some(e) =>
        match e {
          Clicked(_)
          | DoubleClicked(_)
          | PointerEntered(_)
          | PointerExited(_)
          | PointerDown(_)
          | PointerUp(_)
          | PointerDragged(_, _, _)
          | Submitted(_)
          | FilesDropped(_, _) => out.push(e)
          _ => ()
        }
      None => break
    }
  }
  out
}

///|
/// Pump the message loop until the posted pointer messages have been handled.
fn settle(host : @common.NativeHost[@windows.WinShim]) -> Unit {
  for _ in 0..<8 {
    ignore(host.poll_native(10))
  }
}

///|
fn mouse(
  host : @common.NativeHost[@windows.WinShim],
  win : Int32,
  kind : Int32,
  x : Int32,
  y : Int32,
) -> Unit {
  check(
    luna_windows_debug_mouse(win, kind, x, y) == 0,
    "inject mouse kind \{kind} at \{x},\{y}",
    200,
  )
  settle(host)
}

///|
fn text_arg(s : String) -> (Bytes, Int32) {
  let b = @utf8.encode(s)
  (b, b.length())
}

///|
fn expect_events(
  host : @common.NativeHost[@windows.WinShim],
  expected : Array[@core.Event],
  what : String,
  code : Int32,
) -> Unit {
  settle(host)
  let got = drain_interaction(host)
  if got != expected {
    println(
      "luna-hardening: \{what}: expected \{@debug.to_string(expected)} but got \{@debug.to_string(got)}",
    )
  }
  check(got == expected, what, code)
}

///|
/// Protocol v8: pointer interaction, placeholder / password / Enter, dropped files, OpenExternal.
/// The pointer messages are delivered to the window under the point through the message loop's own `pump_message`;
/// hover is fed to the geometry tracking directly, and a button is probed with the hit test only.
fn check_interactions(host : @common.NativeHost[@windows.WinShim]) -> Unit {
  let win : Int32 = 2
  check(
    host.apply([
      @core.Patch::OpenWindow(win, "Interact", 400, 300),
      @core.Patch::Create(500, -win, 0, "column", ""),
      @core.Patch::Create(501, 500, 0, "column", ""),
      @core.Patch::Create(502, 501, 0, "label", "inside the card"),
      @core.Patch::Create(503, 501, 1, "button", "Inner"),
      @core.Patch::Create(504, 500, 1, "label", "link"),
      @core.Patch::Create(505, 500, 2, "input", ""),
      @core.Patch::Create(506, 500, 3, "input", ""),
    ]),
    "interaction tree",
    201,
  )
  check(
    @core.Host::place(host, [
      @core.Frame::new(500, 0, 0, 400, 300),
      @core.Frame::new(501, 10, 10, 200, 80),
      @core.Frame::new(502, 14, 14, 100, 20),
      @core.Frame::new(503, 110, 40, 80, 30),
      @core.Frame::new(504, 10, 100, 120, 24),
      @core.Frame::new(505, 10, 140, 150, 28),
      @core.Frame::new(506, 10, 180, 150, 28),
    ]),
    "place the interaction tree",
    202,
  )
  settle(host)
  ignore(drain_interaction(host))
  check(
    luna_windows_debug_drop_registered(win) == 1,
    "the window accepts file drops",
    203,
  )
  check(
    luna_windows_debug_drop_registered(0) == 1,
    "the main window accepts file drops",
    204,
  )

  // Nothing was asked for: plain nodes track nothing.
  mouse(host, win, 0, 20, 20)
  mouse(host, win, 1, 20, 20)
  mouse(host, win, 2, 20, 20)
  expect_events(host, [], "a plain card reports nothing", 205)
  check(
    !host.apply([@core.Patch::SetInteractive(503, 1)]),
    "a button is not interactive",
    206,
  )
  check(
    !host.apply([@core.Patch::SetInteractive(501, 32)]),
    "unknown bits are refused",
    207,
  )
  check(
    !host.apply([@core.Patch::SetInteractive(501, -1)]),
    "negative bits are refused",
    208,
  )
  check(
    !host.apply([@core.Patch::SetInteractive(99, 1)]),
    "an unknown node is refused",
    209,
  )
  check(
    host.apply([
      @core.Patch::SetInteractive(501, 15),
      @core.Patch::SetInteractive(504, 5),
    ]),
    "SetInteractive on a card and a label",
    210,
  )
  check(
    luna_windows_debug(501, 0) == 15 && luna_windows_debug(504, 0) == 5,
    "the interactive bits are kept",
    211,
  )
  // The windows under the pointer: the label and the button keep their own windows, a card has none.
  check(
    luna_windows_debug_hit(win, 20, 20) == 502,
    "the label inside the card is hit first",
    212,
  )
  check(
    luna_windows_debug_hit(win, 120, 50) == 503,
    "the button inside the card has its own window",
    213,
  )
  check(
    luna_windows_debug_hit(win, 190, 80) == 0,
    "the empty card area is a plain surface",
    214,
  )

  // hover, then a click on the label inside the card clicks the card (the label itself is not interactive)
  mouse(host, win, 0, 20, 20)
  mouse(host, win, 1, 20, 20)
  mouse(host, win, 2, 20, 20)
  expect_events(
    host,
    [PointerEntered(501), PointerDown(501), PointerUp(501), Clicked(501)],
    "a click on a label inside the card",
    215,
  )
  // a double click: the first click reports Clicked, the second one DoubleClicked instead of a second Clicked
  mouse(host, win, 1, 190, 80)
  mouse(host, win, 2, 190, 80)
  mouse(host, win, 4, 190, 80)
  mouse(host, win, 2, 190, 80)
  expect_events(
    host,
    [
      PointerDown(501),
      PointerUp(501),
      Clicked(501),
      PointerDown(501),
      PointerUp(501),
      DoubleClicked(501),
    ],
    "a double click on the card",
    216,
  )
  // released away from the card: no click, and the pointer has left
  mouse(host, win, 1, 190, 80)
  mouse(host, win, 2, 300, 250)
  expect_events(
    host,
    [PointerDown(501), PointerUp(501), PointerExited(501)],
    "released away from the card",
    217,
  )
  // moving over the card and out of the window
  mouse(host, win, 0, 100, 60)
  mouse(host, win, 3, 0, 0)
  expect_events(
    host,
    [PointerEntered(501), PointerExited(501)],
    "hover in and out",
    218,
  )
  // drag (protocol v8): the offset from the press while the button is held, in logical pixels
  check(
    host.apply([@core.Patch::SetInteractive(501, 31)]) &&
    luna_windows_debug(501, 0) == 31,
    "the card asks for drags too",
    280,
  )
  mouse(host, win, 5, 200, 80)
  mouse(host, win, 5, 150, 80)
  expect_events(
    host,
    [PointerEntered(501)],
    "a move without the button is not a drag",
    281,
  )
  mouse(host, win, 1, 190, 80)
  mouse(host, win, 5, 200, 70)
  mouse(host, win, 5, 200, 70)
  mouse(host, win, 5, 150, 85)
  mouse(host, win, 2, 150, 85)
  expect_events(
    host,
    [
      PointerDown(501),
      PointerDragged(501, 10, -10),
      PointerDragged(501, -40, 5),
      PointerUp(501),
      Clicked(501),
    ],
    "dragging the card reports offsets from the press",
    282,
  )
  mouse(host, win, 5, 100, 60)
  expect_events(host, [], "a move after the release is not a drag", 283)
  check(
    host.apply([@core.Patch::SetInteractive(501, 15)]) &&
    luna_windows_debug(501, 0) == 15,
    "the card stops asking for drags",
    284,
  )
  mouse(host, win, 3, 0, 0)
  ignore(drain_interaction(host))

  // the label: click + hover bits, no press
  mouse(host, win, 0, 20, 105)
  mouse(host, win, 1, 20, 105)
  mouse(host, win, 2, 20, 105)
  expect_events(
    host,
    [PointerEntered(504), Clicked(504)],
    "a click on an interactive label",
    219,
  )
  check(
    host.apply([@core.Patch::SetInteractive(504, 4)]),
    "the label keeps hover only",
    220,
  )
  mouse(host, win, 1, 20, 105)
  mouse(host, win, 2, 20, 105)
  expect_events(host, [], "hover-only labels do not click", 221)
  check(
    host.apply([@core.Patch::SetInteractive(504, 0)]),
    "the label stops tracking",
    222,
  )
  expect_events(
    host,
    [PointerExited(504)],
    "turning it off ends the hover",
    223,
  )
  check(
    host.apply([@core.Patch::SetInteractive(501, 0)]),
    "the card stops tracking",
    224,
  )
  mouse(host, win, 1, 190, 80)
  mouse(host, win, 2, 190, 80)
  expect_events(host, [], "an uninteractive card reports nothing", 225)
  println("luna-hardening: interactive containers, labels and hit testing ok")

  // <Input>: placeholder, password, Enter
  check(
    host.apply([
      @core.Patch::SetPlaceholder(505, "Search..."),
      @core.Patch::SetPlaceholder(506, "Password"),
    ]),
    "placeholders",
    230,
  )
  check(
    luna_windows_debug(505, 4) == 9 && luna_windows_debug(506, 4) == 8,
    "the placeholder reaches the field",
    231,
  )
  check(
    !host.apply([@core.Patch::SetPlaceholder(504, "no")]),
    "only an input has a placeholder",
    232,
  )
  check(luna_windows_debug(505, 3) == 0, "an input shows its text", 233)
  check(
    host.apply([@core.Patch::SetPassword(506, true)]),
    "SetPassword on",
    234,
  )
  check(
    luna_windows_debug(506, 3) != 0,
    "a password input has a password character",
    235,
  )
  check(
    host.apply([@core.Patch::SetText(506, "secret")]),
    "text into the password input",
    236,
  )
  check(
    !host.apply([@core.Patch::SetPassword(504, true)]),
    "only an input is a password",
    237,
  )
  settle(host)
  ignore(drain_interaction(host))
  check(luna_windows_debug_return(505) == 0, "Enter in the input", 238)
  expect_events(host, [Submitted(505)], "Enter reports Submitted", 239)
  check(luna_windows_debug_return(506) == 0, "Enter in the password input", 240)
  expect_events(
    host,
    [Submitted(506)],
    "Enter in a password input reports Submitted",
    241,
  )
  check(
    host.apply([@core.Patch::SetPassword(506, false)]),
    "SetPassword off",
    242,
  )
  check(luna_windows_debug(506, 3) == 0, "the field shows its text again", 243)
  println("luna-hardening: input placeholder, password and Submitted ok")

  // dropped files (a real WM_DROPFILES)
  let (drop, drop_len) = text_arg("C:\\tmp\\a b.txt\nC:\\tmp\\c.txt")
  check(
    luna_windows_debug_drop(win, drop, drop_len) == 2,
    "a drop of two files",
    250,
  )
  expect_events(
    host,
    [FilesDropped(win, ["C:\\tmp\\a b.txt", "C:\\tmp\\c.txt"])],
    "the drop reports the paths",
    251,
  )
  println("luna-hardening: file drop ok")

  // OpenExternal: validated by the core and again by the backend; tests never launch anything
  check(
    luna_windows_debug_disable_external_open() == 0,
    "disable the real launch",
    259,
  )
  let unsafe_targets = [
    "javascript:alert(1)", "file:///C:/a.app", "http:///x", "-rf", "C:\\a.exe", "report.bat",
    "tel:123", "ftp://example.com/x", "", " https://example.com",
  ]
  for t in unsafe_targets {
    let (b, n) = text_arg(t)
    check(
      luna_windows_debug_external_ok(b, n) == 0,
      "the backend refuses \{t}",
      260,
    )
    check(
      !host.apply([@core.Patch::OpenExternal(t)]),
      "the shim refuses \{t}",
      261,
    )
  }
  let safe_targets = [
    "https://example.com/docs?a=1", "mailto:a@example.com", "C:\\tmp\\report.pdf",
    "file:///C:/tmp/report.pdf",
  ]
  for t in safe_targets {
    let (b, n) = text_arg(t)
    check(
      luna_windows_debug_external_ok(b, n) == 1,
      "the backend accepts \{t}",
      262,
    )
    check(
      host.apply([@core.Patch::OpenExternal(t)]),
      "the shim accepts \{t}",
      263,
    )
    check(
      luna_windows_debug_last_external_is(b, n) == 1,
      "the target was recorded: \{t}",
      264,
    )
  }
  println("luna-hardening: OpenExternal safety ok")
  check(
    host.apply([@core.Patch::CloseWindow(win)]),
    "close the interaction window",
    270,
  )
}

///|
/// Protocol v9: the notification-area icon and its popup menu, and notifications. The shell may be missing (a bare
/// session): then nothing is shown, which is never an error, so only the bookkeeping that does not depend on the
/// shell is asserted strictly.
fn check_tray(host : @common.NativeHost[@windows.WinShim]) -> Unit {
  check(
    host.apply([@core.Patch::Notify("Hello", "from an unbundled binary")]),
    "Notify never fails",
    300,
  )
  check(luna_windows_debug_tray(5, 0) == 1, "the notification was counted", 301)
  let (note, note_len) = text_arg("Hello\nfrom an unbundled binary")
  check(
    luna_windows_debug_last_notify_is(note, note_len) == 1,
    "the notification text was recorded",
    302,
  )
  // an empty title is refused (by the core, and by the backend if it got there): no crash, no state change
  ignore(host.apply([@core.Patch::Notify("", "body")]))
  // no tray yet
  check(luna_windows_debug_tray(0, 0) == 0, "no tray before SetTray", 310)
  check(host.apply([@core.Patch::RemoveTray]), "RemoveTray without a tray", 311)
  let rgba : Array[Byte] = []
  for i in 0..<(16 * 16) {
    rgba.push(if i % 2 == 0 { b'\x20' } else { b'\xc0' })
    rgba.push(b'\x80')
    rgba.push(b'\xe0')
    rgba.push(b'\xff')
  }
  let spec = @core.TraySpec::new(
    "Luna",
    tooltip="Luna tray",
    icon=Some(@core.Icon::new(16, 16, Bytes::from_array(rgba))),
    menu=[
      @core.menu_item(41, "Connect"),
      @core.menu_item(42, "Stop", enabled=false),
      @core.menu_separator(),
      @core.menu_item(43, "Quit"),
    ],
  )
  check(host.apply([@core.Patch::SetTray(spec)]), "SetTray", 312)
  let shown = luna_windows_debug_tray(0, 0) == 1
  println("luna-hardening: the notification-area icon is shown: \{shown}")
  check(luna_windows_debug_tray(1, 0) == 3, "three menu items carry an id", 314)
  check(luna_windows_debug_tray(4, 0) == 1, "the tray keeps the icon", 315)
  let (title, title_len) = text_arg("Luna")
  check(
    luna_windows_debug_tray_title_is(title, title_len) == 1,
    "the tray title",
    316,
  )
  // a menu choice is MenuSelected, a click is TrayActivated
  check(luna_windows_debug_tray(2, 0) == 0, "choose the first item", 317)
  check(
    luna_windows_debug_tray(2, 2) == -1,
    "a separator is not selectable",
    318,
  )
  check(luna_windows_debug_tray(3, 0) == 0, "a left click", 319)
  let got : Array[@core.Event] = []
  while true {
    match host.try_next_typed_event() {
      Some(MenuSelected(id)) => got.push(MenuSelected(id))
      Some(TrayActivated) => got.push(TrayActivated)
      Some(_) => ()
      None => break
    }
  }
  check(
    got == [MenuSelected(41), TrayActivated],
    "events: \{@debug.to_string(got)}",
    320,
  )
  // updating replaces the whole spec; a spec without icon and menu is fine
  check(
    host.apply([@core.Patch::SetTray(@core.TraySpec::new("L2"))]),
    "SetTray update",
    321,
  )
  check(luna_windows_debug_tray(1, 0) <= 0, "the menu was replaced", 322)
  check(luna_windows_debug_tray(4, 0) == 0, "the icon was cleared", 323)
  // the notification of a shown tray
  check(
    host.apply([@core.Patch::Notify("Tray", "with a tray")]),
    "Notify with a tray",
    324,
  )
  check(host.apply([@core.Patch::RemoveTray]), "RemoveTray", 325)
  check(luna_windows_debug_tray(0, 0) == 0, "the tray is gone", 326)
  check(host.apply([@core.Patch::RemoveTray]), "a second RemoveTray", 327)
  // and back, to be removed again by close
  check(host.apply([@core.Patch::SetTray(spec)]), "SetTray again", 328)
  println("luna-hardening: tray and notifications ok")
}

///|
fn drain_all(host : @common.NativeHost[@windows.WinShim]) -> Array[@core.Event] {
  let out = []
  while true {
    match host.try_next_typed_event() {
      Some(e) => out.push(e)
      None => break
    }
  }
  out
}

///|
/// Protocol v10: keyboard focus on containers and labels (the Focus patch, a real click, Blur), the navigation keys
/// (reported by name; a focused container swallows them, an input keeps its arrows), an overlay painted after the page
/// takes the clicks of the native controls under it, window limits, position, centring, always-on-top and focus, and
/// one-shot timers.
fn check_v10(host : @common.NativeHost[@windows.WinShim]) -> Unit {
  let win : Int32 = 3
  check(
    host.apply([
      @core.Patch::OpenWindow(win, "V10", 400, 300),
      @core.Patch::Create(700, -win, 0, "column", ""),
      @core.Patch::Create(701, 700, 0, "column", ""),
      @core.Patch::Create(702, 701, 0, "label", "inside the card"),
      @core.Patch::Create(703, 700, 1, "button", "Inner"),
      @core.Patch::Create(704, 700, 2, "label", "link"),
      @core.Patch::Create(705, 700, 3, "input", ""),
    ]),
    "v10 tree",
    400,
  )
  check(
    @core.Host::place(host, [
      @core.Frame::new(700, 0, 0, 400, 300),
      @core.Frame::new(701, 10, 10, 200, 80),
      @core.Frame::new(702, 14, 14, 100, 20),
      @core.Frame::new(703, 10, 150, 100, 30),
      @core.Frame::new(704, 10, 100, 120, 24),
      @core.Frame::new(705, 10, 200, 150, 28),
    ]),
    "place the v10 tree",
    401,
  )
  settle(host)
  ignore(drain_all(host))
  check(
    luna_windows_debug_focus(701, 0) == 0,
    "nothing is focusable by default",
    402,
  )
  check(
    !host.apply([@core.Patch::Focus(701)]),
    "Focus on a plain container is refused",
    403,
  )
  check(
    !host.apply([@core.Patch::SetFocusable(99, true)]),
    "SetFocusable on an unknown node is refused",
    404,
  )
  check(
    host.apply([
      @core.Patch::SetFocusable(701, true),
      @core.Patch::SetFocusable(704, true),
    ]),
    "SetFocusable",
    405,
  )
  check(
    luna_windows_debug_focus(701, 0) == 1 &&
    luna_windows_debug_focus(704, 0) == 1,
    "the focusable flags are kept",
    406,
  )
  check(host.apply([@core.Patch::Focus(701)]), "Focus a container", 407)
  check(
    luna_windows_debug_focus(701, 1) == 1,
    "the container holds the focus",
    408,
  )
  check(host.apply([@core.Patch::Focus(704)]), "Focus a label", 409)
  check(
    luna_windows_debug_focus(704, 1) == 1 &&
    luna_windows_debug_focus(701, 1) == 0,
    "focus moved to the label",
    410,
  )
  check(host.apply([@core.Patch::Blur]), "Blur", 411)
  check(
    luna_windows_debug_focus(704, 1) == 0 &&
    luna_windows_debug_focus(701, 1) == 0,
    "nothing keeps focus after Blur",
    412,
  )
  // a real press: on the empty card, on nothing focusable, then on the link label
  mouse(host, win, 1, 150, 70)
  mouse(host, win, 2, 150, 70)
  check(luna_windows_debug_focus(701, 1) == 1, "a click focuses the card", 413)
  mouse(host, win, 1, 380, 280)
  mouse(host, win, 2, 380, 280)
  check(
    luna_windows_debug_focus(701, 1) == 1,
    "a click elsewhere keeps focus",
    414,
  )
  mouse(host, win, 1, 40, 110)
  mouse(host, win, 2, 40, 110)
  check(
    luna_windows_debug_focus(704, 1) == 1,
    "a click focuses the link label",
    415,
  )
  check(
    host.apply([@core.Patch::SetFocusable(704, false)]),
    "SetFocusable off",
    416,
  )
  check(
    luna_windows_debug_focus(704, 1) == 0,
    "turning it off drops the focus",
    417,
  )
  ignore(drain_all(host))
  // navigation keys: reported by name; a focused container swallows them, an input keeps its arrows
  check(
    luna_windows_debug_key(0x28, 701) == 1,
    "ArrowDown is swallowed by a focused container",
    420,
  )
  check(
    luna_windows_debug_key(0x28, 705) == 0,
    "ArrowDown is left to an input",
    421,
  )
  check(
    luna_windows_debug_key(0x28, 0) == 0,
    "ArrowDown is left to the controls with nothing focused",
    422,
  )
  check(luna_windows_debug_key(0x26, 701) == 1, "ArrowUp", 423)
  check(luna_windows_debug_key(0x25, 701) == 1, "ArrowLeft", 424)
  check(luna_windows_debug_key(0x27, 701) == 1, "ArrowRight", 425)
  check(luna_windows_debug_key(0x24, 701) == 1, "Home", 426)
  check(luna_windows_debug_key(0x23, 701) == 1, "End", 427)
  check(luna_windows_debug_key(0x21, 701) == 1, "PageUp", 428)
  check(luna_windows_debug_key(0x22, 701) == 1, "PageDown", 429)
  check(luna_windows_debug_key(0x09, 0) == 1, "Tab is still swallowed", 430)
  let keys = drain_all(host)
  let want : Array[@core.Event] = [
    KeyPressed("ArrowDown", 0),
    KeyPressed("ArrowDown", 0),
    KeyPressed("ArrowDown", 0),
    KeyPressed("ArrowUp", 0),
    KeyPressed("ArrowLeft", 0),
    KeyPressed("ArrowRight", 0),
    KeyPressed("Home", 0),
    KeyPressed("End", 0),
    KeyPressed("PageUp", 0),
    KeyPressed("PageDown", 0),
    KeyPressed("Tab", 0),
  ]
  if keys != want {
    println(
      "luna-hardening: keys: expected \{@debug.to_string(want)} but got \{@debug.to_string(keys)}",
    )
  }
  check(keys == want, "the keys reach the core by name", 431)
  println("luna-hardening: focus and navigation keys ok")
  // an overlay painted after the page takes the click of the native button under it
  check(
    host.apply([
      @core.Patch::Create(710, 700, 4, "column", ""),
      @core.Patch::SetInteractive(710, 1),
    ]),
    "an overlay backdrop",
    440,
  )
  check(
    @core.Host::place(host, [@core.Frame::new(710, 0, 0, 400, 300)]),
    "place the backdrop",
    441,
  )
  settle(host)
  ignore(drain_all(host))
  mouse(host, win, 1, 40, 160)
  mouse(host, win, 2, 40, 160)
  let blocked = drain_all(host)
  check(
    blocked.contains(@core.Event::Clicked(710)) &&
    !blocked.contains(@core.Event::Pressed(703)),
    "the backdrop took the click, the button under it did not: \{@debug.to_string(blocked)}",
    442,
  )
  check(host.apply([@core.Patch::Remove(710)]), "remove the backdrop", 443)
  settle(host)
  ignore(drain_all(host))
  mouse(host, win, 1, 40, 160)
  mouse(host, win, 2, 40, 160)
  // (informational: a synthetic press and release make BUTTON track the mouse itself)
  let back = drain_all(host).contains(@core.Event::Pressed(703))
  println(
    "luna-hardening: the button gets its click back once the backdrop is gone: \{back}",
  )
  println("luna-hardening: overlay click blocking ok")
  // window commands
  check(
    !host.apply([@core.Patch::SetWindowPosition(99, 1, 1)]),
    "an unknown window is refused (position)",
    450,
  )
  check(
    !host.apply([@core.Patch::SetWindowConstraints(99, 1, 1, 0, 0)]),
    "an unknown window is refused (limits)",
    451,
  )
  check(
    !host.apply([@core.Patch::CenterWindow(99)]),
    "an unknown window is refused (centre)",
    452,
  )
  check(
    host.apply([@core.Patch::SetWindowConstraints(win, 200, 120, 800, 600)]),
    "SetWindowConstraints",
    453,
  )
  check(
    luna_windows_debug_window(win, 0) == 200 &&
    luna_windows_debug_window(win, 1) == 120 &&
    luna_windows_debug_window(win, 2) == 800 &&
    luna_windows_debug_window(win, 3) == 600,
    "the content size limits are kept",
    454,
  )
  check(
    host.apply([@core.Patch::SetWindowConstraints(win, 0, 0, 0, 0)]),
    "SetWindowConstraints clears",
    455,
  )
  check(
    luna_windows_debug_window(win, 0) == 0 &&
    luna_windows_debug_window(win, 2) == 0,
    "no limit again",
    456,
  )
  check(
    host.apply([@core.Patch::SetAlwaysOnTop(win, true)]) &&
    luna_windows_debug_window(win, 4) == 1,
    "the window is topmost",
    457,
  )
  check(
    host.apply([@core.Patch::SetAlwaysOnTop(win, false)]) &&
    luna_windows_debug_window(win, 4) == 0,
    "and not topmost again",
    458,
  )
  check(host.apply([@core.Patch::FocusWindow(win)]), "FocusWindow", 459)
  let (sw, sh) = @core.Host::screen_size(host)
  check(sw > 0 && sh > 0, "the screen has a size", 460)
  check(
    host.apply([@core.Patch::SetWindowPosition(win, 120, 140)]),
    "SetWindowPosition",
    461,
  )
  settle(host)
  let (px, py) = @core.Host::window_position(host, win)
  check(
    (px - 120).abs() <= 1 && (py - 140).abs() <= 1,
    "the position reads back: \{px},\{py}",
    462,
  )
  let moved = drain_all(host).contains(@core.Event::WindowMoved(win, px, py))
  println(
    "luna-hardening: WindowMoved reported for the programmatic move: \{moved}",
  )
  check(host.apply([@core.Patch::CenterWindow(win)]), "CenterWindow", 463)
  settle(host)
  let (cx, cy) = @core.Host::window_position(host, win)
  check(
    cx >= 0 && cy >= 0 && cx < sw && cy < sh,
    "the centred window is on the screen: \{cx},\{cy} of \{sw}x\{sh}",
    464,
  )
  println("luna-hardening: window commands ok")
  // a one-shot timer
  check(!host.apply([@core.Patch::SetTimer(0, 10)]), "a timer needs a tag", 470)
  check(
    !host.apply([@core.Patch::SetTimer(7, -1)]),
    "a timer needs a delay",
    471,
  )
  check(host.apply([@core.Patch::SetTimer(7, 20)]), "SetTimer", 472)
  let fired : Array[@core.Event] = []
  for _ in 0..<100 {
    if fired.length() == 0 {
      ignore(host.poll_native(20))
      for e in drain_all(host) {
        if e is TimerFired(_) {
          fired.push(e)
        }
      }
    }
  }
  check(fired == [TimerFired(7)], "the timer fired once", 473)
  println("luna-hardening: timers ok")
  // leave only the primary window: the --hold run reads the pixels of the main window of the process
  check(
    host.apply([@core.Patch::CloseWindow(win)]),
    "close the v10 window",
    474,
  )
}
