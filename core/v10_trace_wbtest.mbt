///|
test "protocol v10 patches and events have stable trace lines" {
  assert_eq(
    format_patch(SetFocusable(5, true)),
    "set-focusable id=5 focusable=true",
  )
  assert_eq(format_patch(Blur), "blur")
  assert_eq(format_patch(SetTimer(3, 500)), "set-timer tag=3 delay=500")
  assert_eq(format_patch(FocusWindow(2)), "focus-window window=2")
  assert_eq(
    format_patch(SetWindowConstraints(2, 100, 80, 0, 600)),
    "set-window-constraints window=2 min=100x80 max=0x600",
  )
  assert_eq(
    format_patch(SetWindowPosition(2, -5, 40)),
    "set-window-position window=2 x=-5 y=40",
  )
  assert_eq(format_patch(CenterWindow(2)), "center-window window=2")
  assert_eq(
    format_patch(SetAlwaysOnTop(2, true)),
    "set-always-on-top window=2 on=true",
  )
  assert_eq(
    format_event(WindowMoved(2, 10, 20)),
    "window-moved window=2 x=10 y=20",
  )
  assert_eq(format_event(TimerFired(7)), "timer-fired tag=7")
  assert_eq(
    format_event(WindowGeometry(2, 10, 20, 300, 200)),
    "window-geometry window=2 x=10 y=20 size=300x200",
  )
  assert_eq(format_event(Focused(4)), "focused id=4")
  assert_eq(format_event(Blurred(4)), "blurred id=4")
  assert_eq(
    format_event(KeyDown(4, "ArrowUp", 1)),
    "key-down id=4 key=\"ArrowUp\" mods=1",
  )
}

///|
test "TracingHost forwards the v10 window queries and keeps the version" {
  let lines : Array[String] = []
  let inner = MemoryHost::new()
  inner.set_screen_size(800, 600)
  let host = TracingHost::new(inner, fn(l) { lines.push(l) })
  assert_eq(Host::screen_size(host), (800, 600))
  assert_eq(Host::window_position(host, 0), (0, 0))
  assert_true(Host::apply(host, [SetWindowPosition(0, 9, 8), SetTimer(1, 5)]))
  assert_eq(Host::window_position(host, 0), (9, 8))
  assert_true(
    lines.contains("luna: patch set-window-position window=0 x=9 y=8"),
  )
  assert_true(lines.contains("luna: patch set-timer tag=1 delay=5"))
  assert_eq(Host::protocol_version(host), 10)
}
