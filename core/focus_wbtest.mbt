///|
fn pane_style_box() -> Style {
  { ..Style::new(), width: px(100.0), height: px(40.0), }
}

///|
fn focus_view(_ : Scene) -> Array[Window] {
  [
    Window::new(
      0,
      "Main",
      column(1, [
        button(2, "first"),
        column(
          3,
          [label(4, "list item")],
          style=pane_style_box(),
          focusable=true,
          focus_style=Some({
            ..VisualStyle::new(),
            border_color: Some(Color::rgb(0, 0, 255)),
          }),
        ),
        row(5, [button(6, "inner")], focusable=true),
        button(7, "last"),
        label(8, "plain label"),
      ]),
    ),
  ]
}

///|
test "focusable containers: SetFocusable, Focus command and Tab order" {
  let app = Scene::new(focus_view)
  let (session, host) = start_scene(app)
  assert_eq(host.focusable_of(3), Some(true))
  assert_eq(host.focusable_of(5), Some(true))
  assert_eq(host.focusable_of(4), Some(false))
  // Programmatic focus reaches a container.
  app.runtime.focus(3)
  assert_true(session.flush() is Ok(true))
  assert_true(session.pump() is Ok(true))
  assert_eq(host.focused_id(), 3)
  assert_true(has_event(app, FocusChanged(3, true)))
  assert_true(has_event(app, Focused(3)))
  // Tab walks tree order, containers included, and wraps.
  let order : Array[Int32] = []
  for i = 0; i < 6; i = i + 1 {
    ignore(i)
    host.press_key("Tab", 0)
    assert_true(session.pump() is Ok(true))
    order.push(host.focused_id())
  }
  assert_eq(order, [5, 6, 7, 2, 3, 5])
  // Shift+Tab goes back.
  host.press_key("Tab", mod_shift)
  assert_true(session.pump() is Ok(true))
  assert_eq(host.focused_id(), 3)
  host.press_key("Tab", mod_shift)
  assert_true(session.pump() is Ok(true))
  assert_eq(host.focused_id(), 2)
}

///|
test "Focus is rejected for a node that is not focusable" {
  let app = Scene::new(focus_view)
  let (_, host) = start_scene(app)
  // 4 is a label, 8 a plain label: neither takes focus.
  assert_false(Host::apply(host, [Focus(4)]))
  assert_false(Host::apply(host, [SetFocusable(2, true)]))
}

///|
test "Blur clears focus and reports FocusChanged / Blurred" {
  let app = Scene::new(focus_view)
  let (session, host) = start_scene(app)
  host.user_focus(3)
  assert_true(session.pump() is Ok(true))
  assert_eq(host.focused_id(), 3)
  app.runtime.blur()
  assert_true(session.flush() is Ok(true))
  assert_true(session.pump() is Ok(true))
  assert_eq(host.focused_id(), 0)
  assert_true(has_event(app, Blurred(3)))
  assert_true(later_patches(host).contains(Blur))
}

///|
test "focus_style: shown on focus, hidden on blur, incremental only" {
  let app = Scene::new(focus_view)
  let (session, host) = start_scene(app)
  let full = session.stats().full_commits
  let views = session.stats().view_evals
  assert_eq(host.visual_of(3).map(fn(v) { v.border_color }), Some(None))
  host.user_focus(3)
  assert_true(session.pump() is Ok(true))
  assert_eq(
    host.visual_of(3).map(fn(v) { v.border_color }),
    Some(Some(Color::rgb(0, 0, 255))),
  )
  host.user_focus(2)
  assert_true(session.pump() is Ok(true))
  assert_eq(host.visual_of(3).map(fn(v) { v.border_color }), Some(None))
  // Only visual patches, no relayout of the tree, no view evaluation.
  assert_eq(session.stats().full_commits, full)
  assert_eq(session.stats().view_evals, views)
}

///|
test "KeyDown goes to the focused node, nothing when nothing is focused" {
  let app = Scene::new(focus_view)
  let (session, host) = start_scene(app)
  host.press_key("ArrowDown", 0)
  assert_true(session.pump() is Ok(true))
  assert_true(has_event(app, KeyPressed("ArrowDown", 0)))
  assert_false(app.events.any(fn(e) { e is KeyDown(_, _, _) }))
  host.user_focus(3)
  host.press_key("ArrowDown", 0)
  host.press_key("ArrowUp", mod_shift)
  assert_true(session.pump() is Ok(true))
  assert_true(has_event(app, KeyDown(3, "ArrowDown", 0)))
  assert_true(has_event(app, KeyDown(3, "ArrowUp", mod_shift)))
}

///|
test "scoped key bindings: innermost wins, siblings and others do not fire" {
  let app = Scene::new(focus_view, init=fn(app) {
    let rt = app.runtime
    ignore(rt.on_key(1, "ArrowDown", fn() { app.log.push("root-down") }))
    ignore(rt.on_key(3, "ArrowDown", fn() { app.log.push("list-down") }))
    ignore(rt.on_key(3, "Mod+K", fn() { app.log.push("list-k") }))
    ignore(rt.on_key(5, "ArrowDown", fn() { app.log.push("row-down") }))
    ignore(rt.on_key(1, "Escape", fn() { app.log.push("root-esc") }))
    ignore(rt.on_window_key(0, "Mod+K", fn() { app.log.push("win-k") }))
    ignore(rt.on_window_key(0, "ArrowDown", fn() { app.log.push("win-down") }))
  })
  let (session, host) = start_scene(app)
  assert_false(app.runtime.on_key(3, "Hyper+Z", fn() { () }))
  host.user_focus(3)
  host.press_key("ArrowDown", 0)
  host.press_key("k", mod_primary | mod_ctrl)
  assert_true(session.pump() is Ok(true))
  // Focus in the list: its own binding, then the window one is NOT reached.
  assert_eq(app.log, ["list-down", "list-k"])
  app.log.clear()
  // Focus in the button inside row 5: the row binds ArrowDown, the root
  // binding is not reached (consumed); Escape bubbles up to the root.
  host.user_focus(6)
  host.press_key("ArrowDown", 0)
  host.press_key("Escape", 0)
  assert_true(session.pump() is Ok(true))
  assert_eq(app.log, ["row-down", "root-esc"])
  app.log.clear()
  // Focus in a plain button: root's ArrowDown applies; Mod+K reaches the window.
  host.user_focus(7)
  host.press_key("ArrowDown", 0)
  host.press_key("k", mod_primary | mod_ctrl)
  assert_true(session.pump() is Ok(true))
  assert_eq(app.log, ["root-down", "win-k"])
  app.log.clear()
  // Nothing focused: only window bindings.
  host.user_focus(7)
  assert_true(session.pump() is Ok(true))
  app.runtime.blur()
  assert_true(session.flush() is Ok(true))
  assert_true(session.pump() is Ok(true))
  host.press_key("ArrowDown", 0)
  assert_true(session.pump() is Ok(true))
  assert_eq(app.log, ["win-down"])
}

///|
test "node-scoped bindings follow their owner's lifetime" {
  let app = Scene::new(focus_view)
  let (session, host) = start_scene(app)
  let owner = app.runtime.create_child_scope()
  owner.run(fn() {
    ignore(app.runtime.on_key(3, "ArrowRight", fn() { app.log.push("x") }))
  })
  host.user_focus(3)
  host.press_key("ArrowRight", 0)
  assert_true(session.pump() is Ok(true))
  assert_eq(app.log, ["x"])
  owner.dispose()
  host.press_key("ArrowRight", 0)
  assert_true(session.pump() is Ok(true))
  assert_eq(app.log, ["x"])
}

///|
test "declared window shortcuts accept arrow keys and still fire" {
  let app = Scene::new(fn(_) {
    [
      Window::new(0, "Main", column(1, [button(2, "b")]), shortcuts=[
        shortcut(1, "ArrowDown"),
        shortcut(2, "Mod+K"),
      ]),
    ]
  })
  let (session, host) = start_scene(app)
  host.press_key("ArrowDown", 0)
  host.press_key("k", mod_primary | mod_ctrl)
  assert_true(session.pump() is Ok(true))
  assert_true(has_event(app, ShortcutActivated(1)))
  assert_true(has_event(app, ShortcutActivated(2)))
}

///|
test "bind_focusable switches SetFocusable incrementally" {
  let app = Scene::new(
    fn(_) { [Window::new(0, "Main", column(1, [column(2, [label(3, "x")])]))] },
    init=fn(app) { app.runtime.bind_focusable(2, fn() { app.flag.get() }) },
  )
  let (session, host) = start_scene(app)
  assert_eq(host.focusable_of(2), Some(false))
  let full = session.stats().full_commits
  app.flag.set(true)
  assert_true(session.flush() is Ok(true))
  assert_eq(host.focusable_of(2), Some(true))
  assert_eq(later_patches(host), [SetFocusable(2, true)])
  app.flag.set(false)
  assert_true(session.flush() is Ok(true))
  assert_eq(host.focusable_of(2), Some(false))
  assert_eq(session.stats().full_commits, full)
}

///|
test "bind_focus_style merges a bound focus look" {
  let app = Scene::new(
    fn(_) {
      [
        Window::new(
          0,
          "Main",
          column(1, [column(2, [label(3, "x")], focusable=true)]),
        ),
      ]
    },
    init=fn(app) {
      app.runtime.bind_focus_style(2, fn() {
        if app.flag.get() {
          Some({
            ..VisualStyle::new(),
            background_color: Some(Color::rgb(1, 2, 3)),
          })
        } else {
          None
        }
      })
    },
  )
  let (session, host) = start_scene(app)
  app.flag.set(true)
  assert_true(session.flush() is Ok(true))
  assert_eq(host.visual_of(2).map(fn(v) { v.background_color }), Some(None))
  host.user_focus(2)
  assert_true(session.pump() is Ok(true))
  assert_eq(
    host.visual_of(2).map(fn(v) { v.background_color }),
    Some(Some(Color::rgb(1, 2, 3))),
  )
}

///|
test "a disabled or display:none focusable container is skipped by Tab" {
  let app = Scene::new(fn(_) {
    [
      Window::new(
        0,
        "Main",
        column(1, [
          column(2, [], focusable=true),
          column(3, [column(4, [], focusable=true)], style={
            ..Style::new(),
            display: None,
          }),
          button(5, "x"),
        ]),
      ),
    ]
  })
  let (session, host) = start_scene(app)
  host.press_key("Tab", 0)
  assert_true(session.pump() is Ok(true))
  assert_eq(host.focused_id(), 2)
  host.press_key("Tab", 0)
  assert_true(session.pump() is Ok(true))
  assert_eq(host.focused_id(), 5)
}

///|
test "set_timeout fires on the host's clock; clear_timeout cancels" {
  let app = Scene::new(focus_view)
  let (session, host) = start_scene(app)
  let a = app.runtime.set_timeout(100, fn() { app.log.push("a") })
  let b = app.runtime.set_timeout(300, fn() { app.log.push("b") })
  let c = app.runtime.set_timeout(200, fn() { app.log.push("c") })
  assert_true(a != b && b != c)
  app.runtime.clear_timeout(c)
  assert_true(session.flush() is Ok(true))
  assert_eq(host.timer_requests(), [(a, 100), (b, 300), (c, 200)])
  host.advance_time(150)
  assert_true(session.pump() is Ok(true))
  assert_eq(app.log, ["a"])
  host.advance_time(500)
  assert_true(session.pump() is Ok(true))
  // `c` was cancelled: its callback is gone though the host still fired it.
  assert_eq(app.log, ["a", "b"])
  assert_eq(host.pending_timers(), [])
  // A scope's timers die with it.
  let owner = app.runtime.create_child_scope()
  owner.run(fn() {
    ignore(app.runtime.set_timeout(10, fn() { app.log.push("scoped") }))
  })
  owner.dispose()
  assert_true(session.flush() is Ok(true))
  host.advance_time(50)
  assert_true(session.pump() is Ok(true))
  assert_eq(app.log, ["a", "b"])
}

///|
test "protocol v10 patches are validated by the reference host" {
  let host = MemoryHost::new()
  assert_false(Host::apply(host, [SetTimer(0, 10)]))
  assert_false(Host::apply(host, [SetTimer(1, -1)]))
  assert_true(Host::apply(host, [SetTimer(1, 0)]))
  assert_false(Host::apply(host, [FocusWindow(5)]))
  assert_false(Host::apply(host, [SetWindowConstraints(0, -1, 0, 0, 0)]))
  assert_false(Host::apply(host, [SetWindowConstraints(0, 300, 0, 200, 0)]))
  assert_true(Host::apply(host, [SetWindowConstraints(0, 300, 200, 0, 0)]))
  assert_false(Host::apply(host, [CenterWindow(9)]))
  assert_false(Host::apply(host, [SetAlwaysOnTop(9, true)]))
  assert_false(Host::apply(host, [SetWindowPosition(9, 1, 1)]))
  assert_true(Host::apply(host, [Blur]))
}
