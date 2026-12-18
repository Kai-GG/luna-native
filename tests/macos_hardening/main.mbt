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
  println("luna-hardening: pill pixel at (4,4) = 0x\{corner.to_string(radix=16)}")
  check(corner >= 0, "the window can be rendered into a bitmap", 105)
  let top = luna_macos_debug_pixels(0, 0, x0 + 2, y0 + 2, x0 + w - 2, y0 + 10, green)
  let left = luna_macos_debug_pixels(0, 0, x0 + 2, y0 + 2, x0 + 10, y0 + h - 2, green)
  let bottom = luna_macos_debug_pixels(
    0, 0, x0 + 2, y0 + h - 10, x0 + w - 2, y0 + h - 2, green,
  )
  let ink = luna_macos_debug_pixels(
    0, 0, x0 + 12, y0 + 12, x0 + 12 + cw / 100, y0 + 12 + ch / 100, green,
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
  check(dbg(21, 10) == 1, "a background-only input draws its own background", 113)
  // 3. an input with a custom border: no bezel, text inside the border, centred
  check(dbg(22, 8) == 1, "a bordered input has a decoration view", 114)
  check(dbg(22, 9) == 0, "a bordered input drops the native bezel", 115)
  let iy = dbg(22, 1)
  let ih = dbg(22, 3)
  let ty = dbg(22, 5)
  let th = dbg(22, 7)
  let off = (ty + th / 2) - (iy + ih / 2)
  println(
    "luna-hardening: bordered input outer y=\{iy} h=\{ih} text y=\{ty} h=\{th} centre offset \{off}",
  )
  check(dbg(22, 4) - dbg(22, 0) >= 500, "the input text clears border + margin", 116)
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
  check(dbg(24, 8) == 1 && dbg(24, 11) == 1, "padding adds a decoration view behind", 122)
  check(
    dbg(24, 4) - dbg(24, 0) == 800 && dbg(24, 5) - dbg(24, 1) == 800,
    "the new decoration insets the text by 8pt",
    123,
  )
  check(
    host.apply([
      @core.Patch::SetVisualStyle(24, @core.VisualStyle::new(), @core.VisualBox::none()),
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
