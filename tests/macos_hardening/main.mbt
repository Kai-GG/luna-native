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
///   created and removed again (an ancestor that is itself removed).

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
  host.close()
  println("luna-hardening: passed")
  ignore(c_flush_all(0L))
}
