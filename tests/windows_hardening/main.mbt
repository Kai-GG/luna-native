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
