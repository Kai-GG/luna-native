///|
fn two_windows(app : Scene) -> Array[Window] {
  let wins = [
    Window::new(0, "Main", column(1, [label(2, "main")]), width=500, height=400),
  ]
  if app.flag.get() {
    wins.push(
      Window::new(
        7,
        "Inspector",
        column(10, [label(11, "inspector")]),
        width=300,
        height=200,
        options=WindowOptions::new(
          min_width=200,
          min_height=120,
          max_width=800,
          max_height=600,
          center=true,
          always_on_top=true,
        ),
      ),
    )
  }
  wins
}

///|
test "window options: open, update and unchanged sends nothing" {
  let app = Scene::new(two_windows)
  let (session, host) = start_scene(app)
  assert_eq(host.window_count(), 1)
  app.flag.set(true)
  assert_true(session.flush() is Ok(true))
  assert_eq(host.window_count(), 2)
  let patches = later_patches(host)
  assert_true(patches.contains(OpenWindow(7, "Inspector", 300, 200)))
  assert_true(patches.contains(SetWindowConstraints(7, 200, 120, 800, 600)))
  assert_true(patches.contains(CenterWindow(7)))
  assert_true(patches.contains(SetAlwaysOnTop(7, true)))
  assert_eq(host.window_constraints_of(7), Some((200, 120, 800, 600)))
  assert_eq(host.always_on_top_of(7), Some(true))
  // Centred on the 1920x1080 test screen: (1920-300)/2, (1080-200)/2.
  assert_eq(Host::window_position(host, 7), (810, 440))
  // Nothing changed: a flush sends nothing.
  let before = host.batches.length()
  app.runtime.request_commit()
  assert_true(session.flush() is Ok(true))
  assert_eq(host.batches.length(), before)
}

///|
test "window options: a changed option is the matching command only" {
  let app = Scene::new(fn(app) {
    [
      Window::new(
        0,
        "Main",
        column(1, [label(2, "x")]),
        options=WindowOptions::new(
          position=if app.flag.get() { Some((40, 50)) } else { None },
          always_on_top=app.count.get() > 0,
        ),
      ),
    ]
  })
  let (session, host) = start_scene(app)
  assert_eq(Host::window_position(host, 0), (0, 0))
  app.flag.set(true)
  assert_true(session.flush() is Ok(true))
  assert_eq(later_patches(host), [SetWindowPosition(0, 40, 50)])
  assert_eq(Host::window_position(host, 0), (40, 50))
  app.count.set(1)
  assert_true(session.flush() is Ok(true))
  assert_true(later_patches(host).contains(SetAlwaysOnTop(0, true)))
  assert_eq(host.always_on_top_of(0), Some(true))
}

///|
test "primary window options apply at startup" {
  let app = Scene::new(fn(_) {
    [
      Window::new(
        0,
        "Main",
        column(1, [label(2, "x")]),
        width=640,
        height=480,
        options=WindowOptions::new(min_width=320, min_height=240, center=true),
      ),
    ]
  })
  let (_, host) = start_scene(app)
  assert_eq(host.window_constraints_of(0), Some((320, 240, 0, 0)))
  assert_eq(Host::window_position(host, 0), (640, 300))
}

///|
test "validate_windows rejects inverted or negative size limits" {
  let bad = fn(o : WindowOptions) {
    validate_windows([Window::new(0, "A", column(1, []), options=o)])
  }
  assert_true(bad(WindowOptions::new(min_width=-1)) is Err(InvalidWindow(0, _)))
  assert_true(
    bad(WindowOptions::new(min_width=300, max_width=200))
    is Err(InvalidWindow(0, _)),
  )
  assert_true(bad(WindowOptions::new(max_height=100)) is Ok(_))
}

///|
test "WindowMoved and a resize report WindowGeometry to the app and its handler" {
  let seen : Array[WindowBounds] = []
  let app = Scene::new(two_windows, init=fn(app) {
    app.runtime.on_window_geometry(7, fn(b) { seen.push(b) })
  })
  app.flag.set(true)
  let (session, host) = start_scene(app)
  host.user_move_window(7, 120, 90)
  host.push_window_resize(7, 410, 260)
  assert_true(session.pump() is Ok(true))
  assert_true(has_event(app, WindowMoved(7, 120, 90)))
  assert_true(has_event(app, WindowGeometry(7, 120, 90, 300, 200)))
  assert_true(has_event(app, WindowGeometry(7, 120, 90, 410, 260)))
  assert_eq(seen.length(), 2)
  assert_eq(seen[1], WindowBounds::new(120, 90, 410, 260))
  // The primary window reports too.
  host.push_resize(600, 500)
  assert_true(session.pump() is Ok(true))
  assert_true(has_event(app, WindowGeometry(0, 0, 0, 600, 500)))
  // A window that is not open is ignored.
  host.push_event(WindowMoved(99, 1, 2))
  assert_true(session.pump() is Ok(true))
  assert_false(has_event(app, WindowMoved(99, 1, 2)))
}

///|
struct Guard {
  runtime : Runtime
  open : Signal[Bool]
  ask : Signal[Bool]
  events : Array[Event]
}

///|
impl App for Guard with fn runtime(self) {
  self.runtime
}

///|
impl App for Guard with fn view(self) {
  column(1, [label(2, "main")])
}

///|
impl App for Guard with fn windows(self) {
  let wins = [Window::new(0, "Main", column(1, [label(2, "main")]))]
  if self.open.get() {
    wins.push(
      Window::new(
        5,
        "Doc",
        column(20, [
          label(21, if self.ask.get() { "Save changes?" } else { "doc" }),
        ]),
      ),
    )
  }
  wins
}

///|
impl App for Guard with fn on_event(self, event) {
  self.events.push(event)
  match event {
    CloseRequested(5) =>
      // Intercept: keep the window and ask in it; the user answers later.
      if !self.ask.get() {
        self.runtime.cancel_close()
        self.ask.set(true)
      }
    WindowClosed(5) => self.open.set(false)
    _ => ()
  }
}

///|
test "close interception: cancel_close keeps the window, close_window ends it" {
  let rt = Runtime::new()
  let app : Guard = {
    runtime: rt,
    open: Signal::new(rt, true),
    ask: Signal::new(rt, false),
    events: [],
  }
  let host = MemoryHost::new()
  let session = match Session::start(host, app) {
    Ok(s) => s
    Err(_) => panic()
  }
  host.push_event(CloseRequested(5))
  assert_true(session.pump() is Ok(true))
  // Still open, now asking.
  assert_eq(host.window_count(), 2)
  assert_eq(host.text_of(21), Some("Save changes?"))
  // The user said yes: the app closes the window explicitly.
  rt.close_window(5)
  assert_true(session.flush() is Ok(true))
  assert_eq(host.window_count(), 1)
  assert_true(app.events.contains(WindowClosed(5)))
  assert_false(app.open.get())
  assert_true(host.batches.any(fn(b) { b.contains(CloseWindow(5)) }))
  // The window is gone from the session: its commands are dropped.
  rt.focus_window(5)
  rt.set_window_size(5, 10, 10)
  assert_true(session.flush() is Ok(true))
  assert_eq(host.raise_count_of(5), 0)
}

///|
test "close_window(0) quits and an uncancelled request closes a secondary window" {
  let rt = Runtime::new()
  let app : Guard = {
    runtime: rt,
    open: Signal::new(rt, true),
    ask: Signal::new(rt, true),
    events: [],
  }
  let host = MemoryHost::new()
  let session = match Session::start(host, app) {
    Ok(s) => s
    Err(_) => panic()
  }
  host.push_event(CloseRequested(5))
  assert_true(session.pump() is Ok(true))
  assert_eq(host.window_count(), 1)
  assert_true(app.events.contains(WindowClosed(5)))
  rt.close_window(0)
  assert_true(session.flush() is Ok(false))
  assert_true(session.is_finished())
  assert_true(host.is_closed())
}

///|
test "focus_window raises a secondary window and the host reports activation" {
  let app = Scene::new(two_windows)
  app.flag.set(true)
  let (session, host) = start_scene(app)
  app.runtime.focus_window(7)
  assert_true(session.flush() is Ok(true))
  assert_eq(host.raise_count_of(7), 1)
  assert_eq(host.active_window_id(), 7)
  assert_true(session.pump() is Ok(true))
  assert_true(has_event(app, Activated(7, true)))
}

///|
test "runtime window commands: size, move, centre" {
  let app = Scene::new(two_windows)
  app.flag.set(true)
  let (session, host) = start_scene(app)
  app.runtime.set_window_size(7, 333, 222)
  app.runtime.move_window(7, 5, 6)
  assert_true(session.flush() is Ok(true))
  assert_eq(Host::window_viewport(host, 7), (333, 222))
  assert_eq(Host::window_position(host, 7), (5, 6))
  app.runtime.center_window(7)
  assert_true(session.flush() is Ok(true))
  assert_eq(
    Host::window_position(host, 7),
    ((1920 - 333) / 2, (1080 - 222) / 2),
  )
}

///|
test "WindowBounds: encode, decode, clamp and restore" {
  let b = WindowBounds::new(120, 80, 900, 640)
  assert_eq(b.encode(), "120,80,900,640")
  assert_eq(WindowBounds::decode("120,80,900,640"), Some(b))
  assert_eq(
    WindowBounds::decode(" -20 , 5, 300,200 "),
    Some(WindowBounds::new(-20, 5, 300, 200)),
  )
  assert_eq(WindowBounds::decode("1,2,3"), None)
  assert_eq(WindowBounds::decode("a,2,3,4"), None)
  assert_eq(WindowBounds::decode("1,2,0,4"), None)
  assert_eq(WindowBounds::decode("1,2,3,-4"), None)
  assert_eq(WindowBounds::decode("1,2,99999999999,4"), None)
  assert_eq(WindowBounds::decode(""), None)
  // Inside the screen: untouched.
  assert_eq(b.clamp(1920, 1080), b)
  // Bigger than the screen: shrunk to it.
  let big = WindowBounds::new(0, 0, 4000, 3000).clamp(1920, 1080)
  assert_eq((big.width, big.height), (1920, 1080))
  // On a monitor that no longer exists: pulled back so that 80 px stay visible.
  let off = WindowBounds::new(5000, 4000, 800, 600).clamp(1920, 1080)
  assert_eq((off.x, off.y), (1920 - 80, 1080 - 80))
  let left = WindowBounds::new(-3000, -50, 800, 600).clamp(1920, 1080)
  assert_eq((left.x, left.y), (80 - 800, 0))
  // A tiny stored size is raised to the minimum.
  let tiny = WindowBounds::new(10, 10, 5, 5).clamp(1920, 1080)
  assert_eq((tiny.width, tiny.height), (100, 80))
  // Unknown screen: only the minimum applies.
  assert_eq(
    WindowBounds::new(9000, 9000, 800, 600).clamp(0, 0),
    WindowBounds::new(9000, 9000, 800, 600),
  )
  assert_eq(
    WindowBounds::restore("9000,9000,800,600", 1920, 1080),
    Some(WindowBounds::new(1840, 1000, 800, 600)),
  )
  assert_eq(WindowBounds::restore("junk", 1920, 1080), None)
}

///|
test "Window::with_bounds restores a stored geometry onto the window" {
  let w = Window::new(
    3,
    "W",
    column(1, []),
    options=WindowOptions::new(center=true),
  )
  let r = w.with_bounds(WindowBounds::new(10, 20, 700, 500))
  assert_eq((r.width, r.height), (700, 500))
  assert_eq(r.options.position, Some((10, 20)))
  assert_false(r.options.center)
}

///|
test "geometry round trip: a moved window is saved, restored and clamped" {
  let saved : Ref[String] = Ref("")
  let app = Scene::new(two_windows, init=fn(app) {
    app.runtime.on_window_geometry(7, fn(b) { saved.val = b.encode() })
  })
  app.flag.set(true)
  let (session, host) = start_scene(app)
  host.user_move_window(7, 300, 200)
  host.push_window_resize(7, 640, 480)
  assert_true(session.pump() is Ok(true))
  assert_eq(saved.val, "300,200,640,480")
  let (sw, sh) = Host::screen_size(host)
  assert_eq(
    WindowBounds::restore(saved.val, sw, sh),
    Some(WindowBounds::new(300, 200, 640, 480)),
  )
}
