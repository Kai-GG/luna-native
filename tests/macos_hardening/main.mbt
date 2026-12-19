///|
/// AppKit backend hardening checks (run by CI on macOS, see tests/macos-hardening.sh).
///
/// Drives the shim ABI directly with the calls that used to raise an
/// Objective-C exception (an uncaught one aborts the process) or to fall back
/// to hardcoded sizes, and asserts the process is still alive and answering:
///
/// - `SetEnabled` on an image and a progress bar (plain `NSView`s, no
///   `setEnabled:`);
/// - `SetSelected` outside the options and `SetSelection` outside the text;
/// - native measurements of select / progress / slider;
/// - a component tree deeper than the 24 levels `fill_path` used to hold,
///   created and removed again (an ancestor that is itself removed);
/// - the box of a padded `<Text>` pill and of an `<Input>`: the decoration view
///   covers the whole frame, the NSTextField sits inside the padding and the
///   border (frames read back from AppKit), and the window rendered into a
///   bitmap has the pill's background in the padding band and the text ink
///   inside it; an input with only a background keeps its native bezel, one
///   with a border drops it and centres the text inside the border.

///|
extern "C" fn exit_process(code : Int32) -> Unit = "exit"

///|
extern "C" fn c_flush_all(stream : Int64) -> Int32 = "fflush"

///|
/// Test hooks of `desktop/macos/macos.c` (not part of the shim ABI).
extern "C" fn luna_macos_debug(id : Int32, what : Int32) -> Int32 = "luna_macos_debug"

///|
extern "C" fn luna_macos_debug_pixels(
  win : Int32,
  what : Int32,
  x0 : Int32,
  y0 : Int32,
  x1 : Int32,
  y1 : Int32,
  rgb : Int32,
) -> Int32 = "luna_macos_debug_pixels"

///|
extern "C" fn luna_macos_debug_mouse(
  win : Int32,
  kind : Int32,
  x : Int32,
  y : Int32,
  clicks : Int32,
) -> Int32 = "luna_macos_debug_mouse"

///|
extern "C" fn luna_macos_debug_hit(win : Int32, x : Int32, y : Int32) -> Int32 = "luna_macos_debug_hit"

///|
extern "C" fn luna_macos_debug_return(id : Int32) -> Int32 = "luna_macos_debug_return"

///|
extern "C" fn luna_macos_debug_rect(id : Int32, what : Int32) -> Int32 = "luna_macos_debug_rect"

///|
#borrow(text)
extern "C" fn luna_macos_debug_drop(
  win : Int32,
  text : Bytes,
  len : Int32,
) -> Int32 = "luna_macos_debug_drop"

///|
extern "C" fn luna_macos_debug_drop_registered(win : Int32) -> Int32 = "luna_macos_debug_drop_registered"

///|
#borrow(text)
extern "C" fn luna_macos_debug_external_ok(text : Bytes, len : Int32) -> Int32 = "luna_macos_debug_external_ok"

///|
#borrow(text)
extern "C" fn luna_macos_debug_last_external_is(
  text : Bytes,
  len : Int32,
) -> Int32 = "luna_macos_debug_last_external_is"

///|
/// Tray / notification probes: what 0 shown, 1 selectable menu items, 2 choose item k, 3 left click, 4 has an image,
/// 5 notifications requested, 6 delivered to the notification centre, 7 clicks seen, 8 bundled.
extern "C" fn luna_macos_debug_tray(what : Int32, k : Int32) -> Int32 = "luna_macos_debug_tray"

///|
#borrow(text)
extern "C" fn luna_macos_debug_tray_title_is(
  text : Bytes,
  len : Int32,
) -> Int32 = "luna_macos_debug_tray_title_is"

///|
#borrow(text)
extern "C" fn luna_macos_debug_last_notify_is(
  text : Bytes,
  len : Int32,
) -> Int32 = "luna_macos_debug_last_notify_is"

///|
/// Protocol v10 probes: what 0 focusable, 1 the focus view accepts first responder, 2 it is the first responder.
extern "C" fn luna_macos_debug_focus(id : Int32, what : Int32) -> Int32 = "luna_macos_debug_focus"

///|
/// Window probes: 0 / 1 content min width / height, 2 / 3 content max width / height, 4 level, 5 visible.
extern "C" fn luna_macos_debug_window(win : Int32, what : Int32) -> Int32 = "luna_macos_debug_window"

///|
/// A synthetic key-down through the backend's key reporting, as if node `focused` had keyboard focus: 1 when the
/// key was swallowed, 0 when it is left to AppKit.
extern "C" fn luna_macos_debug_key(
  code : Int32,
  flags : Int32,
  focused : Int32,
) -> Int32 = "luna_macos_debug_key"

///|
#borrow(name, value)
extern "C" fn c_setenv(name : Bytes, value : Bytes, overwrite : Int32) -> Int32 = "setenv"

///|
fn dbg(id : Int32, what : Int32) -> Int32 {
  luna_macos_debug(id, what)
}

///|
fn pill_style(opacity : Double) -> @core.Style {
  {
    ..@core.Style::new(),
    padding: @core.edges_all(12.0),
    flex_shrink: 0.0,
    visual: {
      ..@core.VisualStyle::new(),
      color: Some(@core.Color::rgb(0, 0, 0)),
      background_color: Some(@core.Color::rgb(0, 255, 0)),
      opacity,
    },
  }
}

///|
fn bg_input_style() -> @core.Style {
  {
    ..@core.Style::new(),
    flex_shrink: 0.0,
    visual: {
      ..@core.VisualStyle::new(),
      background_color: Some(@core.Color::rgb(219, 234, 254)),
    },
  }
}

///|
fn border_input_style() -> @core.Style {
  {
    ..@core.Style::new(),
    flex_shrink: 0.0,
    border: @core.edges_all(1.0),
    height: Length(30.0),
    visual: {
      ..@core.VisualStyle::new(),
      border_color: Some(@core.Color::rgb(220, 38, 38)),
    },
  }
}

///|
fn check(ok : Bool, what : String, code : Int32) -> Unit {
  if !ok {
    println("luna-hardening: FAILED " + what)
    ignore(c_flush_all(0L))
    exit_process(code)
  }
}

///|
fn main {
  let host = match @macos.open_host() {
    Some(h) => h
    None => {
      println("luna-hardening: cannot open the AppKit host")
      ignore(c_flush_all(0L))
      exit_process(1)
      return
    }
  }
  let shim = host.shim
  let none = b""
  let pixels : Array[Byte] = []
  for _ in 0..<64 {
    pixels.push(b'\xff')
  }
  let root = @core.column(1, [
    // the padded pills and the styled inputs come first: they sit at the top of the window
    @core.label(20, "TEST", style=pill_style(1.0)),
    @core.input(21, "bg only", style=bg_input_style()),
    @core.input(22, "bordered", style=border_input_style()),
    @core.label(23, "faded", style=pill_style(0.5)),
    @core.label(24, "plain"),
    @core.image(2, @core.ImageSource::Rgba(4, 4, Bytes::from_array(pixels))),
    @core.progress(3, value=0.5),
    @core.select(4, ["One", "Two", "A much longer option"], selected=1),
    @core.slider(5, max=10.0, step=1.0),
    @core.input(6, "hello"),
    @core.textarea(7, "one\ntwo"),
    @core.label(8, "label"),
  ])
  check(host.apply(@core.initial(root)), "initial patches", 2)
  check(@core.relayout(host, root), "initial layout", 3)

  // SetEnabled on every kind, NSControl or not.
  for id in [2, 3, 4, 5, 6, 7, 8] {
    check(
      @common.Shim::set(shim, 2, id, 0, 0, none, 0) == 0,
      "set-enabled false id=\{id}",
      10 + id,
    )
    check(
      @common.Shim::set(shim, 2, id, 1, 0, none, 0) == 0,
      "set-enabled true id=\{id}",
      20 + id,
    )
  }
  check(
    host.apply([
      @core.Patch::SetEnabled(2, false),
      @core.Patch::SetEnabled(3, false),
    ]),
    "SetEnabled patches on image and progress",
    4,
  )
  println("luna-hardening: set-enabled on image/progress ok")

  // SetSelected outside the options, negative, and back in range.
  for index in [99, -5, 3, 2147483647, -2147483647, 0, 2, -1] {
    check(
      @common.Shim::set(shim, 23, 4, index, 0, none, 0) == 0,
      "set-selected \{index}",
      30,
    )
  }
  println("luna-hardening: out-of-range set-selected ok")

  // SetSelection outside the text, negative, reversed.
  check(host.apply([@core.Patch::Focus(7)]), "focus textarea", 5)
  for r in [(-5, 99999), (7, 2), (-1, -1), (0, 2147483647), (3, 3), (2, 400)] {
    let (a, b) = r
    check(
      @common.Shim::set(shim, 4, 7, a, b, none, 0) == 0,
      "set-selection textarea \{a},\{b}",
      40,
    )
  }
  check(host.apply([@core.Patch::Focus(6)]), "focus input", 6)
  for r in [(-5, 99999), (7, 2), (-1, -1), (0, 2147483647), (2, 2), (1, 400)] {
    let (a, b) = r
    check(
      @common.Shim::set(shim, 4, 6, a, b, none, 0) == 0,
      "set-selection input \{a},\{b}",
      50,
    )
  }
  println("luna-hardening: out-of-range set-selection ok")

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
  }
  // The Host-level measure agrees with the shim (positive, native).
  let (sw, sh) = @core.Host::measure(host, "select", "Two", 0)
  check(sw > 0 && sh > 0, "Host::measure select", 71)
  println("luna-hardening: native measurement of select/progress/slider ok")

  // A tree deeper than 24 levels: created, laid out by the host, and removed
  // together with a removed ancestor.
  let patches : Array[@core.Patch] = [
    @core.Patch::Create(100, 1, 7, "scroll", ""),
  ]
  let mut parent = 100
  for i in 0..<40 {
    let id = 101 + i * 2
    patches.push(@core.Patch::Create(id, parent, 0, "column", ""))
    patches.push(@core.Patch::Create(id + 1, id, 0, "label", "level \{i}"))
    parent = id
  }
  check(host.apply(patches), "deep tree", 80)
  check(host.apply([@core.Patch::Remove(100)]), "remove deep tree", 81)
  check(
    host.apply([@core.Patch::SetText(8, "still alive")]),
    "after removal",
    82,
  )
  println("luna-hardening: deep tree create/remove ok")
  check_boxes(host)
  check_interactions(host)
  check_tray(host)
  check_v10(host)
  host.close()
  println("luna-hardening: passed")
  ignore(c_flush_all(0L))
}

///|
/// The box of a padded pill, a background-only input and a bordered input.
fn check_boxes(host : &@core.Host) -> Unit {
  // 1. the padded `<Text>` pill: padding 12 on every side, bright green background, black text
  let ox = dbg(20, 0)
  let oy = dbg(20, 1)
  let ow = dbg(20, 2)
  let oh = dbg(20, 3)
  let cx = dbg(20, 4)
  let cy = dbg(20, 5)
  let cw = dbg(20, 6)
  let ch = dbg(20, 7)
  println(
    "luna-hardening: pill outer=\{ox},\{oy} \{ow}x\{oh} text=\{cx},\{cy} \{cw}x\{ch} (x100 pt)",
  )
  check(dbg(20, 8) == 1, "the padded pill has a decoration view", 100)
  check(dbg(20, 11) == 1, "the decoration is right behind the text field", 101)
  check(
    cx - ox == 1200 && cy - oy == 1200,
    "the text field is inset by the padding (12pt) from the decoration",
    102,
  )
  check(
    cw == ow - 2400 && ch == oh - 2400,
    "the text field is the decoration minus the padding on both sides",
    103,
  )
  check(ow > 2400 && oh > 2400, "the pill has a real size", 104)
  let x0 = ox / 100
  let y0 = oy / 100
  let w = ow / 100
  let h = oh / 100
  let green = 0x00ff00
  let corner = luna_macos_debug_pixels(0, 1, x0 + 4, y0 + 4, 0, 0, 0)
  println(
    "luna-hardening: pill pixel at (4,4) = 0x\{corner.to_string(radix=16)}",
  )
  check(corner >= 0, "the window can be rendered into a bitmap", 105)
  let top = luna_macos_debug_pixels(
    0,
    0,
    x0 + 2,
    y0 + 2,
    x0 + w - 2,
    y0 + 10,
    green,
  )
  let left = luna_macos_debug_pixels(
    0,
    0,
    x0 + 2,
    y0 + 2,
    x0 + 10,
    y0 + h - 2,
    green,
  )
  let bottom = luna_macos_debug_pixels(
    0,
    0,
    x0 + 2,
    y0 + h - 10,
    x0 + w - 2,
    y0 + h - 2,
    green,
  )
  let ink = luna_macos_debug_pixels(
    0,
    0,
    x0 + 12,
    y0 + 12,
    x0 + 12 + cw / 100,
    y0 + 12 + ch / 100,
    green,
  )
  println(
    "luna-hardening: pill pixels off the background: top band \{top}, left band \{left}, bottom band \{bottom}, text box \{ink}",
  )
  check(top == 0, "no text pixels in the top padding band", 106)
  check(left == 0, "no text pixels in the left padding band", 107)
  check(bottom == 0, "no text pixels in the bottom padding band", 108)
  check(ink > 0, "the text is drawn inside the padding", 109)
  println("luna-hardening: padded text pill is inset and painted ok")

  // opacity: both views fade by the same alpha
  check(
    dbg(23, 12) == 500 && dbg(23, 13) == 500,
    "a faded pill fades its decoration and its text field alike",
    110,
  )

  // 2. an input with only a background keeps its native bezel
  check(dbg(21, 8) == 0, "a background-only input has no decoration view", 111)
  check(dbg(21, 9) == 1, "a background-only input stays bezeled", 112)
  check(
    dbg(21, 10) == 1,
    "a background-only input draws its own background",
    113,
  )
  // 3. an input with a custom border: no bezel, text inside the border, centred
  check(dbg(22, 8) == 1, "a bordered input has a decoration view", 114)
  check(dbg(22, 9) == 0, "a bordered input drops the native bezel", 115)
  let iy = dbg(22, 1)
  let ih = dbg(22, 3)
  let ty = dbg(22, 5)
  let th = dbg(22, 7)
  let off = ty + th / 2 - (iy + ih / 2)
  println(
    "luna-hardening: bordered input outer y=\{iy} h=\{ih} text y=\{ty} h=\{th} centre offset \{off}",
  )
  check(
    dbg(22, 4) - dbg(22, 0) >= 500,
    "the input text clears border + margin",
    116,
  )
  check(off >= -100 && off <= 100, "the input text is vertically centred", 117)
  check(dbg(22, 11) == 1, "the input decoration is right behind the field", 118)
  println("luna-hardening: input bezel and border ok")

  // 4. a decoration view appears and goes away with the style
  check(dbg(24, 8) == 0, "a plain label has no decoration view", 120)
  let padded : @core.VisualBox = {
    ..@core.VisualBox::none(),
    padding: @core.BoxInsets::uniform(8.0),
  }
  let green_visual : @core.VisualStyle = {
    ..@core.VisualStyle::new(),
    background_color: Some(@core.Color::rgb(0, 255, 0)),
  }
  check(
    host.apply([@core.Patch::SetVisualStyle(24, green_visual, padded)]),
    "pad a plain label",
    121,
  )
  check(
    dbg(24, 8) == 1 && dbg(24, 11) == 1,
    "padding adds a decoration view behind",
    122,
  )
  check(
    dbg(24, 4) - dbg(24, 0) == 800 && dbg(24, 5) - dbg(24, 1) == 800,
    "the new decoration insets the text by 8pt",
    123,
  )
  check(
    host.apply([
      @core.Patch::SetVisualStyle(
        24,
        @core.VisualStyle::new(),
        @core.VisualBox::none(),
      ),
    ]),
    "unstyle the label",
    124,
  )
  check(
    dbg(24, 8) == 0 && dbg(24, 4) == dbg(24, 0) && dbg(24, 5) == dbg(24, 1),
    "an unstyled label is its text field again",
    125,
  )
  check(
    host.apply([@core.Patch::SetVisualStyle(24, green_visual, padded)]),
    "pad the label again",
    126,
  )
  // the pills, the inputs and the dynamic label go away with their decoration views
  check(
    host.apply([
      @core.Patch::Remove(20),
      @core.Patch::Remove(21),
      @core.Patch::Remove(22),
      @core.Patch::Remove(23),
      @core.Patch::Remove(24),
    ]),
    "remove the decorated nodes",
    127,
  )
  check(
    host.apply([@core.Patch::SetText(8, "after the pills")]),
    "after removing them",
    128,
  )
  println("luna-hardening: decoration lifecycle ok")
}

///|
/// The v8 events and nothing else (focus, resize ... come from the other checks).
fn drain_interaction(
  host : @common.NativeHost[@macos.MacShim],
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
fn mouse(
  win : Int32,
  kind : Int32,
  x : Int32,
  y : Int32,
  clicks : Int32,
) -> Unit {
  check(
    luna_macos_debug_mouse(win, kind, x, y, clicks) == 0,
    "inject mouse kind \{kind} at \{x},\{y}",
    200,
  )
}

///|
fn text_arg(s : String) -> (Bytes, Int32) {
  let b = @utf8.encode(s)
  (b, b.length())
}

///|
fn expect_events(
  host : @common.NativeHost[@macos.MacShim],
  expected : Array[@core.Event],
  what : String,
  code : Int32,
) -> Unit {
  let got = drain_interaction(host)
  if got != expected {
    for id in [51, 52, 54] {
      println(
        "luna-hardening: window rect of \{id}: \{luna_macos_debug_rect(id, 0)},\{luna_macos_debug_rect(id, 1)} \{luna_macos_debug_rect(id, 2)}x\{luna_macos_debug_rect(id, 3)}",
      )
    }
    println(
      "luna-hardening: \{what}: expected \{@debug.to_string(expected)} but got \{@debug.to_string(got)}",
    )
  }
  check(got == expected, what, code)
}

///|
/// Protocol v8: pointer interaction, placeholder / password / Return, dropped files, OpenExternal.
/// Presses and releases are real NSEvents sent through NSWindow (hit test, mouseDown:, mouseUp:); the tracking-area
/// callbacks are fed by `luna_macos_debug_mouse` kind 0/3, and a button is probed with the hit test only (a real
/// press would make NSButton track the mouse until a real release).
fn check_interactions(host : @common.NativeHost[@macos.MacShim]) -> Unit {
  let win : Int32 = 7
  check(
    host.apply([
      @core.Patch::OpenWindow(win, "Interact", 400, 300),
      @core.Patch::Create(50, -win, 0, "column", ""),
      @core.Patch::Create(51, 50, 0, "column", ""),
      @core.Patch::Create(52, 51, 0, "label", "inside the card"),
      @core.Patch::Create(53, 51, 1, "button", "Inner"),
      @core.Patch::Create(54, 50, 1, "label", "link"),
      @core.Patch::Create(55, 50, 2, "input", ""),
      @core.Patch::Create(56, 50, 3, "input", ""),
    ]),
    "interaction tree",
    201,
  )
  check(
    @core.Host::place(host, [
      @core.Frame::new(50, 0, 0, 400, 300),
      @core.Frame::new(51, 10, 10, 200, 80),
      @core.Frame::new(52, 14, 14, 100, 20),
      @core.Frame::new(53, 110, 40, 80, 30),
      @core.Frame::new(54, 10, 100, 120, 24),
      @core.Frame::new(55, 10, 140, 150, 28),
      @core.Frame::new(56, 10, 180, 150, 28),
    ]),
    "place the interaction tree",
    202,
  )
  ignore(drain_interaction(host))
  check(
    luna_macos_debug_drop_registered(win) == 1,
    "the window accepts file drops",
    203,
  )
  check(
    luna_macos_debug_drop_registered(0) == 1,
    "the main window accepts file drops",
    204,
  )

  // Nothing was asked for: plain nodes track nothing.
  mouse(win, 0, 20, 20, 0)
  mouse(win, 1, 20, 20, 1)
  mouse(win, 2, 20, 20, 1)
  expect_events(host, [], "a plain card reports nothing", 205)
  // Kinds that cannot be interactive, and bits that do not exist, are refused.
  check(
    !host.apply([@core.Patch::SetInteractive(53, 1)]),
    "a button is not interactive",
    206,
  )
  check(
    !host.apply([@core.Patch::SetInteractive(51, 32)]),
    "unknown bits are refused",
    207,
  )
  check(
    !host.apply([@core.Patch::SetInteractive(51, -1)]),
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
      @core.Patch::SetInteractive(51, 15),
      @core.Patch::SetInteractive(54, 5),
    ]),
    "SetInteractive on a card and a label",
    210,
  )
  check(
    dbg(51, 14) == 15 && dbg(54, 14) == 5,
    "the interactive bits are kept",
    211,
  )
  // The hit test: the label and the button inside the card keep their own clicks, the empty card is the card's.
  check(
    luna_macos_debug_hit(win, 20, 20) == 52,
    "the label inside the card is hit first",
    212,
  )
  check(
    luna_macos_debug_hit(win, 120, 50) == 53,
    "the button inside the card is hit first",
    213,
  )
  check(
    luna_macos_debug_hit(win, 190, 80) == 51,
    "the empty card area is the interactive card",
    214,
  )

  // hover, then a click on the label inside the card clicks the card (the label itself is not interactive)
  mouse(win, 0, 20, 20, 0)
  mouse(win, 1, 20, 20, 1)
  mouse(win, 2, 20, 20, 1)
  expect_events(
    host,
    [PointerEntered(51), PointerDown(51), PointerUp(51), Clicked(51)],
    "a click on a label inside the card",
    215,
  )
  // a double click: the first click reports Clicked, the second one DoubleClicked instead of a second Clicked
  mouse(win, 1, 190, 80, 1)
  mouse(win, 2, 190, 80, 1)
  mouse(win, 1, 190, 80, 2)
  mouse(win, 2, 190, 80, 2)
  expect_events(
    host,
    [
      PointerDown(51),
      PointerUp(51),
      Clicked(51),
      PointerDown(51),
      PointerUp(51),
      DoubleClicked(51),
    ],
    "a double click on the card",
    216,
  )
  // released away from the card: no click, and the pointer has left
  mouse(win, 1, 190, 80, 1)
  mouse(win, 2, 300, 250, 1)
  expect_events(
    host,
    [PointerDown(51), PointerUp(51), PointerExited(51)],
    "released away from the card",
    217,
  )
  // moving over the card and out of the window
  mouse(win, 0, 100, 60, 0)
  mouse(win, 3, 0, 0, 0)
  expect_events(
    host,
    [PointerEntered(51), PointerExited(51)],
    "hover in and out",
    218,
  )
  // drag (protocol v8): the offset from the press while the button is held, in points with y down
  check(
    host.apply([@core.Patch::SetInteractive(51, 31)]) && dbg(51, 14) == 31,
    "the card asks for drags too",
    280,
  )
  mouse(win, 0, 200, 80, 0)
  mouse(win, 4, 150, 80, 0)
  expect_events(
    host,
    [PointerEntered(51)],
    "a drag event without a press is not reported",
    281,
  )
  mouse(win, 1, 190, 80, 1)
  mouse(win, 4, 200, 70, 0)
  mouse(win, 4, 200, 70, 0)
  mouse(win, 4, 150, 85, 0)
  mouse(win, 2, 150, 85, 1)
  expect_events(
    host,
    [
      PointerDown(51),
      PointerDragged(51, 10, -10),
      PointerDragged(51, -40, 5),
      PointerUp(51),
      Clicked(51),
    ],
    "dragging the card reports offsets from the press",
    282,
  )
  mouse(win, 4, 100, 60, 0)
  expect_events(host, [], "a drag event after the release is not reported", 283)
  check(
    host.apply([@core.Patch::SetInteractive(51, 15)]) && dbg(51, 14) == 15,
    "the card stops asking for drags",
    284,
  )
  mouse(win, 3, 0, 0, 0)
  ignore(drain_interaction(host))

  // the label: click + hover bits, no press
  mouse(win, 0, 20, 105, 0)
  mouse(win, 1, 20, 105, 1)
  mouse(win, 2, 20, 105, 1)
  expect_events(
    host,
    [PointerEntered(54), Clicked(54)],
    "a click on an interactive label",
    219,
  )
  check(
    host.apply([@core.Patch::SetInteractive(54, 4)]),
    "the label keeps hover only",
    220,
  )
  mouse(win, 1, 20, 105, 1)
  mouse(win, 2, 20, 105, 1)
  expect_events(host, [], "hover-only labels do not click", 221)
  check(
    host.apply([@core.Patch::SetInteractive(54, 0)]),
    "the label stops tracking",
    222,
  )
  expect_events(host, [PointerExited(54)], "turning it off ends the hover", 223)
  check(
    host.apply([@core.Patch::SetInteractive(51, 0)]),
    "the card stops tracking",
    224,
  )
  mouse(win, 1, 190, 80, 1)
  mouse(win, 2, 190, 80, 1)
  expect_events(host, [], "an uninteractive card reports nothing", 225)
  check(
    luna_macos_debug_hit(win, 190, 80) != 51,
    "an uninteractive card is not hit",
    226,
  )
  println("luna-hardening: interactive containers, labels and hit testing ok")

  // <Input>: placeholder, password, Return
  check(
    host.apply([
      @core.Patch::SetPlaceholder(55, "Search..."),
      @core.Patch::SetPlaceholder(56, "Password"),
    ]),
    "placeholders",
    230,
  )
  check(
    dbg(55, 18) == 9 && dbg(56, 18) == 8,
    "the placeholder reaches the field",
    231,
  )
  check(
    !host.apply([@core.Patch::SetPlaceholder(54, "no")]),
    "only an input has a placeholder",
    232,
  )
  check(dbg(55, 17) == 0 && dbg(55, 19) == 0, "an input shows its text", 233)
  check(host.apply([@core.Patch::SetPassword(56, true)]), "SetPassword on", 234)
  check(
    dbg(56, 17) == 1 && dbg(56, 19) == 1,
    "a password input is a secure field",
    235,
  )
  check(dbg(56, 18) == 8, "a password input keeps its placeholder", 236)
  check(
    host.apply([@core.Patch::SetText(56, "secret")]),
    "text into the password input",
    237,
  )
  check(
    !host.apply([@core.Patch::SetPassword(54, true)]),
    "only an input is a password",
    238,
  )
  ignore(drain_interaction(host))
  check(luna_macos_debug_return(55) == 0, "Return in the input", 239)
  expect_events(host, [Submitted(55)], "Return reports Submitted", 240)
  check(luna_macos_debug_return(56) == 0, "Return in the password input", 241)
  expect_events(
    host,
    [Submitted(56)],
    "Return in a password input reports Submitted",
    242,
  )
  check(
    host.apply([@core.Patch::SetPassword(56, false)]),
    "SetPassword off",
    243,
  )
  check(
    dbg(56, 17) == 0 && dbg(56, 19) == 0,
    "the field shows its text again",
    244,
  )
  println("luna-hardening: input placeholder, password and Submitted ok")

  // dropped files
  let (drop, drop_len) = text_arg("/tmp/a b.txt\n/tmp/c.txt")
  check(
    luna_macos_debug_drop(win, drop, drop_len) == 2,
    "a drop of two files",
    250,
  )
  expect_events(
    host,
    [FilesDropped(win, ["/tmp/a b.txt", "/tmp/c.txt"])],
    "the drop reports the paths",
    251,
  )
  println("luna-hardening: file drop ok")

  // OpenExternal: validated by the core and again by the backend; tests never launch anything
  ignore(c_setenv(b"LUNA_DISABLE_EXTERNAL_OPEN\x00", b"1\x00", 1))
  let unsafe_targets = [
    "javascript:alert(1)", "file:///tmp/a.app", "http:///x", "-rf", "C:\\a.exe",
    "/tmp/run.sh", "tel:123", "ftp://example.com/x", "", " https://example.com",
  ]
  for t in unsafe_targets {
    let (b, n) = text_arg(t)
    check(
      luna_macos_debug_external_ok(b, n) == 0,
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
    "https://example.com/docs?a=1", "mailto:a@example.com", "/tmp/report.pdf", "file:///tmp/report.pdf",
  ]
  for t in safe_targets {
    let (b, n) = text_arg(t)
    check(
      luna_macos_debug_external_ok(b, n) == 1,
      "the backend accepts \{t}",
      262,
    )
    check(
      host.apply([@core.Patch::OpenExternal(t)]),
      "the shim accepts \{t}",
      263,
    )
    check(
      luna_macos_debug_last_external_is(b, n) == 1,
      "the target was recorded: \{t}",
      264,
    )
  }
  println("luna-hardening: OpenExternal safety ok")
}

///|
/// Protocol v9: the status item and its menu, and notifications. This tool is an unbundled binary (no bundle
/// identifier), like every CLI run in CI: a notification must be recorded and must neither raise nor reach the
/// notification centre.
fn check_tray(host : @common.NativeHost[@macos.MacShim]) -> Unit {
  check(
    host.apply([@core.Patch::Notify("Hello", "from an unbundled binary")]),
    "Notify never fails",
    300,
  )
  check(luna_macos_debug_tray(5, 0) == 1, "the notification was counted", 301)
  let (note, note_len) = text_arg("Hello\nfrom an unbundled binary")
  check(
    luna_macos_debug_last_notify_is(note, note_len) == 1,
    "the notification text was recorded",
    302,
  )
  if luna_macos_debug_tray(8, 0) == 0 {
    check(
      luna_macos_debug_tray(6, 0) == 0,
      "an unbundled binary never reaches the notification centre",
      303,
    )
  }
  // an empty title is refused (by the core, and by the backend if it got there): no crash, no state change
  ignore(host.apply([@core.Patch::Notify("", "body")]))
  ignore(c_setenv(b"LUNA_DISABLE_NOTIFY\x00", b"1\x00", 1))
  check(
    host.apply([@core.Patch::Notify("Muted", "body")]),
    "Notify with LUNA_DISABLE_NOTIFY",
    305,
  )
  check(
    luna_macos_debug_tray(5, 0) >= 2,
    "the muted notification is counted",
    306,
  )
  check(luna_macos_debug_tray(6, 0) == 0, "nothing was delivered", 307)
  // no tray yet
  check(luna_macos_debug_tray(0, 0) == 0, "no tray before SetTray", 310)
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
  check(luna_macos_debug_tray(0, 0) == 1, "the status item is shown", 313)
  check(luna_macos_debug_tray(1, 0) == 3, "three menu items carry an id", 314)
  check(luna_macos_debug_tray(4, 0) == 1, "the status item shows the icon", 315)
  let (title, title_len) = text_arg("Luna")
  check(
    luna_macos_debug_tray_title_is(title, title_len) == 1,
    "the status item title",
    316,
  )
  // a menu choice is MenuSelected, a click is TrayActivated
  check(luna_macos_debug_tray(2, 0) == 0, "choose the first item", 317)
  check(luna_macos_debug_tray(2, 2) == -1, "a separator is not selectable", 318)
  check(luna_macos_debug_tray(3, 0) == 0, "a left click", 319)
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
  check(luna_macos_debug_tray(1, 0) == 0, "the menu was replaced", 322)
  check(luna_macos_debug_tray(4, 0) == 0, "the icon was cleared", 323)
  // the notification of a shown tray
  check(
    host.apply([@core.Patch::Notify("Tray", "with a tray")]),
    "Notify with a tray",
    324,
  )
  check(host.apply([@core.Patch::RemoveTray]), "RemoveTray", 325)
  check(luna_macos_debug_tray(0, 0) == 0, "the status item is gone", 326)
  check(host.apply([@core.Patch::RemoveTray]), "a second RemoveTray", 327)
  // and back, to be removed again by close
  check(host.apply([@core.Patch::SetTray(spec)]), "SetTray again", 328)
  println("luna-hardening: tray and notifications ok")
}

///|
fn drain_all(host : @common.NativeHost[@macos.MacShim]) -> Array[@core.Event] {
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
/// Protocol v10: keyboard focus on containers and labels (the Focus patch, a real click through NSWindow, Blur), the
/// navigation keys (reported by name; a focused container swallows them, an input keeps its arrows), window limits,
/// position, centring, always-on-top and focus, and one-shot timers.
fn check_v10(host : @common.NativeHost[@macos.MacShim]) -> Unit {
  let win : Int32 = 9
  check(
    host.apply([
      @core.Patch::OpenWindow(win, "V10", 400, 300),
      @core.Patch::Create(600, -win, 0, "column", ""),
      @core.Patch::Create(601, 600, 0, "column", ""),
      @core.Patch::Create(602, 601, 0, "label", "inside the card"),
      @core.Patch::Create(603, 600, 1, "label", "link"),
      @core.Patch::Create(604, 600, 2, "input", ""),
    ]),
    "v10 tree",
    400,
  )
  check(
    @core.Host::place(host, [
      @core.Frame::new(600, 0, 0, 400, 300),
      @core.Frame::new(601, 10, 10, 200, 80),
      @core.Frame::new(602, 14, 14, 100, 20),
      @core.Frame::new(603, 10, 100, 120, 24),
      @core.Frame::new(604, 10, 140, 150, 28),
    ]),
    "place the v10 tree",
    401,
  )
  ignore(drain_all(host))
  // nothing is focusable until asked
  check(
    luna_macos_debug_focus(601, 0) == 0 && luna_macos_debug_focus(601, 1) == 0,
    "a plain container does not accept first responder",
    402,
  )
  check(
    !host.apply([@core.Patch::Focus(601)]),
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
      @core.Patch::SetFocusable(601, true),
      @core.Patch::SetFocusable(603, true),
    ]),
    "SetFocusable",
    405,
  )
  check(
    luna_macos_debug_focus(601, 1) == 1 && luna_macos_debug_focus(603, 1) == 1,
    "a focusable container and label accept first responder",
    406,
  )
  // the Focus patch moves the first responder
  check(host.apply([@core.Patch::Focus(601)]), "Focus a container", 407)
  check(
    luna_macos_debug_focus(601, 2) == 1,
    "the container is first responder",
    408,
  )
  check(host.apply([@core.Patch::Focus(603)]), "Focus a label", 409)
  check(
    luna_macos_debug_focus(603, 2) == 1 && luna_macos_debug_focus(601, 2) == 0,
    "focus moved to the label",
    410,
  )
  check(host.apply([@core.Patch::Blur]), "Blur", 411)
  check(
    luna_macos_debug_focus(603, 2) == 0 && luna_macos_debug_focus(601, 2) == 0,
    "nothing keeps focus after Blur",
    412,
  )
  // a real click: on the empty card, then on the link label; a click on nothing focusable keeps focus
  mouse(win, 1, 150, 70, 1)
  mouse(win, 2, 150, 70, 1)
  check(luna_macos_debug_focus(601, 2) == 1, "a click focuses the card", 413)
  mouse(win, 1, 380, 280, 1)
  mouse(win, 2, 380, 280, 1)
  check(
    luna_macos_debug_focus(601, 2) == 1,
    "a click elsewhere keeps focus",
    414,
  )
  mouse(win, 1, 40, 110, 1)
  mouse(win, 2, 40, 110, 1)
  check(
    luna_macos_debug_focus(603, 2) == 1,
    "a click focuses the link label",
    415,
  )
  check(
    host.apply([@core.Patch::SetFocusable(603, false)]),
    "SetFocusable off",
    416,
  )
  check(
    luna_macos_debug_focus(603, 1) == 0,
    "a label that is no longer focusable refuses first responder",
    417,
  )
  ignore(drain_all(host))
  // navigation keys: reported by name; a focused container swallows them, an input keeps its arrows
  check(
    luna_macos_debug_key(125, 0, 601) == 1,
    "ArrowDown is swallowed by a focused container",
    420,
  )
  check(
    luna_macos_debug_key(125, 0, 604) == 0,
    "ArrowDown is left to an input",
    421,
  )
  check(
    luna_macos_debug_key(125, 0, 0) == 0,
    "ArrowDown is left to AppKit with nothing focused",
    422,
  )
  check(
    luna_macos_debug_key(124, 0x20000, 601) == 1,
    "Shift+ArrowRight is swallowed",
    423,
  )
  check(luna_macos_debug_key(115, 0, 601) == 1, "Home", 424)
  check(luna_macos_debug_key(119, 0, 601) == 1, "End", 425)
  check(luna_macos_debug_key(116, 0, 601) == 1, "PageUp", 426)
  check(luna_macos_debug_key(121, 0, 601) == 1, "PageDown", 427)
  check(luna_macos_debug_key(126, 0, 601) == 1, "ArrowUp", 428)
  check(luna_macos_debug_key(123, 0, 601) == 1, "ArrowLeft", 429)
  check(luna_macos_debug_key(48, 0, 0) == 1, "Tab is still swallowed", 430)
  let keys = drain_all(host)
  let want : Array[@core.Event] = [
    KeyPressed("ArrowDown", 0),
    KeyPressed("ArrowDown", 0),
    KeyPressed("ArrowDown", 0),
    KeyPressed("ArrowRight", 1),
    KeyPressed("Home", 0),
    KeyPressed("End", 0),
    KeyPressed("PageUp", 0),
    KeyPressed("PageDown", 0),
    KeyPressed("ArrowUp", 0),
    KeyPressed("ArrowLeft", 0),
    KeyPressed("Tab", 0),
  ]
  if keys != want {
    println(
      "luna-hardening: keys: expected \{@debug.to_string(want)} but got \{@debug.to_string(keys)}",
    )
  }
  check(keys == want, "the keys reach the core by name", 431)
  println("luna-hardening: focus and navigation keys ok")
  // window commands on the second window
  check(
    !host.apply([@core.Patch::SetWindowPosition(99, 1, 1)]),
    "an unknown window is refused (position)",
    440,
  )
  check(
    !host.apply([@core.Patch::SetWindowConstraints(99, 1, 1, 0, 0)]),
    "an unknown window is refused (limits)",
    441,
  )
  check(
    !host.apply([@core.Patch::CenterWindow(99)]),
    "an unknown window is refused (centre)",
    442,
  )
  check(
    host.apply([@core.Patch::SetWindowConstraints(win, 200, 120, 800, 600)]),
    "SetWindowConstraints",
    443,
  )
  check(
    luna_macos_debug_window(win, 0) == 200 &&
    luna_macos_debug_window(win, 1) == 120 &&
    luna_macos_debug_window(win, 2) == 800 &&
    luna_macos_debug_window(win, 3) == 600,
    "the content size limits are on the window",
    444,
  )
  check(
    host.apply([@core.Patch::SetWindowConstraints(win, 0, 0, 0, 0)]),
    "SetWindowConstraints clears",
    445,
  )
  check(
    luna_macos_debug_window(win, 0) == 0 &&
    luna_macos_debug_window(win, 2) == 100000,
    "no limit again",
    446,
  )
  check(
    host.apply([@core.Patch::SetAlwaysOnTop(win, true)]) &&
    luna_macos_debug_window(win, 4) == 3,
    "always on top is the floating level",
    447,
  )
  check(
    host.apply([@core.Patch::SetAlwaysOnTop(win, false)]) &&
    luna_macos_debug_window(win, 4) == 0,
    "and the normal level again",
    448,
  )
  check(host.apply([@core.Patch::FocusWindow(win)]), "FocusWindow", 449)
  let (sw, sh) = @core.Host::screen_size(host)
  check(sw > 0 && sh > 0, "the screen has a size", 450)
  check(
    host.apply([@core.Patch::SetWindowPosition(win, 120, 140)]),
    "SetWindowPosition",
    451,
  )
  check(
    @core.Host::window_position(host, win) == (120, 140),
    "the position reads back: \{@debug.to_string(@core.Host::window_position(host, win))}",
    452,
  )
  let moved = drain_all(host).contains(@core.Event::WindowMoved(win, 120, 140))
  println(
    "luna-hardening: WindowMoved reported for the programmatic move: \{moved}",
  )
  check(host.apply([@core.Patch::CenterWindow(win)]), "CenterWindow", 453)
  let (cx, cy) = @core.Host::window_position(host, win)
  check(
    cx >= 0 && cy >= 0 && cx < sw && cy < sh,
    "the centred window is on the screen: \{cx},\{cy} of \{sw}x\{sh}",
    454,
  )
  println("luna-hardening: window commands ok")
  // a one-shot timer
  check(!host.apply([@core.Patch::SetTimer(0, 10)]), "a timer needs a tag", 460)
  check(
    !host.apply([@core.Patch::SetTimer(7, -1)]),
    "a timer needs a delay",
    461,
  )
  check(host.apply([@core.Patch::SetTimer(7, 20)]), "SetTimer", 462)
  let fired : Array[@core.Event] = []
  for _ in 0..<100 {
    if fired.length() == 0 {
      ignore(@common.Shim::poll(host.shim, 20))
      for e in drain_all(host) {
        if e is TimerFired(_) {
          fired.push(e)
        }
      }
    }
  }
  check(fired == [TimerFired(7)], "the timer fired once", 463)
  println("luna-hardening: timers ok")
}
