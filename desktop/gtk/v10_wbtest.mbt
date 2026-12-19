///|
/// Protocol v10 on the GTK backend: keyboard focus on containers, navigation
/// keys, timers, window commands (limits, position, centre, always-on-top),
/// move events and the pointer pass-through of plain containers. Focus
/// handlers are run directly (`luna_gtk_test_focus`): Xvfb has no window
/// manager to give a toplevel input focus. `tests/gtk-wave1a.sh` drives the
/// real X11 keyboard and pointer.
extern "C" fn v10_focus(id : Int32, what : Int32) -> Int32 = "luna_gtk_test_focus"

///|
extern "C" fn v10_key(win : Int32, keyval : UInt32, state : UInt32) -> Int32 = "luna_gtk_test_key"

///|
extern "C" fn v10_window(win : Int32, what : Int32) -> Int32 = "luna_gtk_test_window"

///|
extern "C" fn v10_configure(win : Int32) -> Int32 = "luna_gtk_test_configure"

///|
fn v10_settle() -> Unit {
  for _ in 0..<12 {
    ignore(host_poll(5))
    while host_try_next() >= 0 {

    }
  }
}

///|
/// Let GTK process what is pending without discarding the events it reports.
fn v10_pump() -> Unit {
  for _ in 0..<12 {
    ignore(host_poll(5))
  }
}

///|
fn v10_drain(host : @common.NativeHost[GtkShim]) -> Array[@core.Event] {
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
fn v10_frames(host : @common.NativeHost[GtkShim], count : Int32) -> Unit raise {
  let all = [
    @core.Frame::new(1, 0, 0, 300, 200),
    @core.Frame::new(2, 10, 10, 200, 80),
    @core.Frame::new(3, 4, 4, 60, 20),
    @core.Frame::new(4, 10, 100, 120, 24),
    @core.Frame::new(5, 10, 140, 50, 30),
  ]
  assert_true(@core.Host::place(host, all[:count].to_owned()))
  v10_settle()
}

///|
test "GTK focusable containers, labels and images take keyboard focus and report it" {
  let host = open_host().unwrap()
  defer {
    host.close()
    v10_settle()
  }
  assert_true(
    host.apply([
      Create(1, 0, 0, "column", ""),
      Create(2, 1, 0, "column", ""),
      Create(3, 2, 0, "label", "card"),
      Create(4, 1, 1, "label", "link"),
      Create(5, 1, 2, "image", ""),
    ]),
  )
  v10_frames(host, 5)
  // Nothing is focusable until asked; Focus on a plain container is refused.
  assert_eq(v10_focus(2, 0), 0)
  assert_false(host.apply([Focus(2)]))
  assert_false(host.apply([Focus(4)]))
  assert_false(host.apply([SetFocusable(99, true)]))
  assert_true(host.apply([SetFocusable(2, true), SetFocusable(4, true)]))
  v10_settle()
  assert_eq(v10_focus(2, 0), 1)
  assert_eq(v10_focus(2, 3), 1)
  assert_eq(v10_focus(4, 3), 1)
  assert_true(host.apply([Focus(2), Focus(4)]))
  // GTK reports focus moving between nodes as FocusChanged; the handlers are
  // the ones the focus widgets are wired to.
  ignore(v10_drain(host))
  assert_eq(v10_focus(2, 5), 0)
  assert_eq(v10_focus(2, 1), 1)
  assert_eq(v10_drain(host), [FocusChanged(2, true)])
  assert_eq(v10_focus(2, 6), 0)
  assert_eq(v10_focus(2, 1), 0)
  assert_eq(v10_drain(host), [FocusChanged(2, false)])
  // Turning focusable off clears the flag again.
  assert_true(host.apply([SetFocusable(2, false)]))
  assert_eq(v10_focus(2, 0), 0)
  assert_eq(v10_focus(2, 3), 0)
  assert_false(host.apply([Focus(2)]))
  // An image takes focus the same way (through its event window).
  assert_true(host.apply([SetFocusable(5, true)]))
  assert_eq(v10_focus(5, 3), 1)
  // Blur is accepted with or without a focused node.
  assert_true(host.apply([Blur]))
}

///|
test "GTK reports navigation keys and only a focused container swallows them" {
  let host = open_host().unwrap()
  defer {
    host.close()
    v10_settle()
  }
  assert_true(
    host.apply([
      Create(1, 0, 0, "column", ""),
      Create(2, 1, 0, "column", ""),
      Create(3, 1, 1, "input", "x"),
    ]),
  )
  v10_frames(host, 3)
  assert_true(host.apply([SetFocusable(2, true)]))
  ignore(v10_drain(host))
  // Nothing focused: the arrows are reported, GTK keeps them.
  assert_eq(v10_key(0, 0xff54, 0), 0)
  assert_eq(v10_drain(host), [KeyPressed("ArrowDown", 0)])
  // Tab stays swallowed (the core moves focus), Escape and Enter are reported.
  assert_eq(v10_key(0, 0xff09, 0), 1)
  assert_eq(v10_key(0, 0xfe20, 1), 1)
  assert_eq(v10_key(0, 0xff1b, 0), 0)
  assert_eq(v10_drain(host), [
    KeyPressed("Tab", 0),
    KeyPressed("Tab", 1),
    KeyPressed("Escape", 0),
  ])
  // A focused container owns every navigation key.
  assert_eq(v10_focus(2, 5), 0)
  ignore(v10_drain(host))
  let keys : Array[(UInt32, String)] = [
    (0xff52, "ArrowUp"),
    (0xff54, "ArrowDown"),
    (0xff51, "ArrowLeft"),
    (0xff53, "ArrowRight"),
    (0xff50, "Home"),
    (0xff57, "End"),
    (0xff55, "PageUp"),
    (0xff56, "PageDown"),
    (0xff98, "ArrowRight"),
  ]
  for pair in keys {
    assert_eq(v10_key(0, pair.0, 0), 1)
  }
  let got = v10_drain(host)
  assert_eq(got.length(), keys.length())
  assert_eq(got[0], KeyPressed("ArrowUp", 0))
  assert_eq(got[7], KeyPressed("PageDown", 0))
  // A modified arrow carries the modifier (Ctrl = GDK 4).
  assert_eq(v10_key(0, 0xff53, 4), 1)
  assert_eq(v10_drain(host), [KeyPressed("ArrowRight", 2 | 16)])
  // An input keeps its arrows (the caret) while the core still hears them.
  assert_eq(v10_focus(2, 6), 0)
  assert_eq(v10_focus(3, 5), 0)
  ignore(v10_drain(host))
  assert_eq(v10_key(0, 0xff51, 0), 0)
  assert_eq(v10_drain(host), [KeyPressed("ArrowLeft", 0)])
}

///|
test "GTK plain containers let the pointer through; a handler, cursor or focus takes it back" {
  let host = open_host().unwrap()
  defer {
    host.close()
    v10_settle()
  }
  assert_true(
    host.apply([
      Create(1, 0, 0, "column", ""),
      Create(2, 1, 0, "column", ""),
      Create(3, 1, 1, "column", ""),
      Create(4, 1, 2, "column", ""),
      Create(5, 1, 3, "column", ""),
    ]),
  )
  v10_frames(host, 5)
  assert_eq(v10_focus(2, 2), 1)
  assert_true(host.apply([SetInteractive(3, 1)]))
  assert_eq(v10_focus(3, 2), 0)
  assert_true(host.apply([SetCursor(4, "pointer")]))
  assert_eq(v10_focus(4, 2), 0)
  assert_true(host.apply([SetFocusable(5, true)]))
  assert_eq(v10_focus(5, 2), 0)
  // and back
  assert_true(
    host.apply([
      SetInteractive(3, 0),
      SetCursor(4, "default"),
      SetFocusable(5, false),
    ]),
  )
  assert_eq(v10_focus(3, 2), 1)
  assert_eq(v10_focus(4, 2), 1)
  assert_eq(v10_focus(5, 2), 1)
}

///|
test "GTK SetTimer is one-shot and reports TimerFired(tag)" {
  let host = open_host().unwrap()
  defer {
    host.close()
    v10_settle()
  }
  assert_false(host.apply([SetTimer(0, 10)]))
  assert_false(host.apply([SetTimer(7, -1)]))
  assert_true(host.apply([SetTimer(7, 15), SetTimer(8, 40)]))
  ignore(v10_drain(host))
  let fired = []
  for _ in 0..<60 {
    ignore(host_poll(10))
    fired.append(v10_drain(host))
  }
  assert_eq(fired, [TimerFired(7), TimerFired(8)])
}

///|
test "GTK window commands: limits, position, centre, always-on-top, focus and move events" {
  let host = open_host().unwrap()
  defer {
    host.close()
    v10_settle()
  }
  assert_true(host.apply([OpenWindow(2, "Second", 240, 160)]))
  v10_settle()
  // Limits are stored per window and the unknown window is refused.
  assert_true(host.apply([SetWindowConstraints(2, 200, 120, 800, 600)]))
  assert_eq(v10_window(2, 0), 200)
  assert_eq(v10_window(2, 1), 120)
  assert_eq(v10_window(2, 2), 800)
  assert_eq(v10_window(2, 3), 600)
  assert_true(host.apply([SetWindowConstraints(2, 0, 0, 0, 0)]))
  assert_eq(v10_window(2, 0), 0)
  assert_eq(v10_window(2, 3), 0)
  assert_false(host.apply([SetWindowConstraints(9, 1, 1, 0, 0)]))
  assert_false(host.apply([SetWindowPosition(9, 1, 1)]))
  assert_false(host.apply([CenterWindow(9)]))
  assert_false(host.apply([FocusWindow(9)]))
  assert_false(host.apply([SetAlwaysOnTop(9, true)]))
  assert_true(host.apply([FocusWindow(2), SetAlwaysOnTop(2, true)]))
  assert_true(host.apply([SetAlwaysOnTop(2, false)]))
  // The screen has a size.
  let (sw, sh) = @core.Host::screen_size(host)
  assert_true(sw > 0 && sh > 0)
  // A position round-trips (the first configure only records where it is).
  assert_true(host.apply([SetWindowPosition(2, 20, 30)]))
  v10_pump()
  assert_eq(v10_configure(2), 0)
  ignore(v10_drain(host))
  assert_true(host.apply([SetWindowPosition(2, 60, 70)]))
  v10_pump()
  assert_eq(v10_configure(2), 0)
  let (x, y) = @core.Host::window_position(host, 2)
  assert_eq((x, y), (60, 70))
  let events = v10_drain(host)
  assert_true(events.contains(WindowMoved(2, 60, 70)))
  // Centre: the window sits in the middle of the work area.
  assert_true(host.apply([CenterWindow(2)]))
  v10_pump()
  let (cx, cy) = @core.Host::window_position(host, 2)
  let (vw, vh) = @core.Host::window_viewport(host, 2)
  assert_true((cx * 2 + vw - sw).abs() <= 2)
  assert_true((cy * 2 + vh - sh).abs() <= 2)
}
