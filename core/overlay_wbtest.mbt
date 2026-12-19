///|
fn overlay_root(app : Scene, extra : Array[Element]) -> Array[Window] {
  ignore(app)
  let kids = [
    button(2, "open"),
    button(3, "other"),
    label(4, "page text"),
    ..extra,
    overlay_layer(90),
  ]
  [
    Window::new(
      0,
      "Main",
      column(1, kids, style={
        ..Style::new(),
        width: pct(1.0),
        height: pct(1.0),
      }),
      shortcuts=[shortcut(1, "Mod+S")],
    ),
  ]
}

///|
fn modal_scene(
  backdrop_close~ : Bool = true,
  escape_close~ : Bool = true,
) -> Scene {
  Scene::new(fn(app) { overlay_root(app, []) }, init=fn(app) {
    ignore(
      app.runtime.bind_modal(
        90,
        fn() { app.flag.get() },
        fn() { [label(11, "Title"), button(12, "OK"), button(13, "Cancel")] },
        on_close=fn() {
          app.log.push("close")
          app.flag.set(false)
        },
        close_on_backdrop=backdrop_close,
        close_on_escape=escape_close,
      ),
    )
    ignore(
      app.runtime.on_window_key(0, "Mod+K", fn() { app.log.push("win-k") }),
    )
  })
}

///|
test "modal: closed layer is empty and takes no space" {
  let app = modal_scene()
  let (_, host) = start_scene(app)
  assert_eq(host.children_of(90), Some([]))
  let f = host.frame_of(90).unwrap()
  assert_eq((f.width, f.height), (0, 0))
}

///|
test "modal: opening and closing touch only the layer, never the view" {
  let app = modal_scene()
  let (session, host) = start_scene(app)
  let views = session.stats().view_evals
  let full = session.stats().full_commits
  app.flag.set(true)
  assert_true(session.flush() is Ok(true))
  let kids = host.children_of(90).unwrap()
  assert_eq(kids.length(), 2)
  // The backdrop covers the window, the panel is centred above it.
  let layer = host.frame_of(90).unwrap()
  assert_eq((layer.width, layer.height), (400, 300))
  let backdrop = host.frame_of(kids[0]).unwrap()
  assert_eq(
    (backdrop.x, backdrop.y, backdrop.width, backdrop.height),
    (0, 0, 400, 300),
  )
  let panel = host.frame_of(kids[1]).unwrap()
  assert_eq(panel.x + panel.width / 2, 200)
  assert_eq(panel.y + panel.height / 2, 150)
  // The backdrop dims (translucent) and takes the pointer.
  assert_eq(
    host.visual_of(kids[0]).unwrap().background_color,
    Some(Color::rgba(0, 0, 0, 120)),
  )
  assert_true((host.interactive_of(kids[0]).unwrap() & interact_click) != 0)
  assert_eq(host.text_of(11), Some("Title"))
  app.flag.set(false)
  assert_true(session.flush() is Ok(true))
  assert_eq(host.children_of(90), Some([]))
  assert_eq(host.text_of(11), None)
  assert_eq(session.stats().view_evals, views)
  assert_eq(session.stats().full_commits, full)
  // The same again: a modal can reopen.
  app.flag.set(true)
  assert_true(session.flush() is Ok(true))
  assert_eq(host.text_of(12), Some("OK"))
  assert_eq(session.stats().full_commits, full)
}

///|
test "modal: focus moves in, Tab and Shift+Tab are trapped, focus returns" {
  let app = modal_scene()
  let (session, host) = start_scene(app)
  host.user_focus(3)
  assert_true(session.pump() is Ok(true))
  app.flag.set(true)
  assert_true(session.flush() is Ok(true))
  assert_true(session.pump() is Ok(true))
  assert_eq(host.focused_id(), 12)
  let seen : Array[Int32] = []
  for i = 0; i < 4; i = i + 1 {
    ignore(i)
    host.press_key("Tab", 0)
    assert_true(session.pump() is Ok(true))
    seen.push(host.focused_id())
  }
  // Never leaves the panel: 12 -> 13 -> 12 -> 13 -> 12.
  assert_eq(seen, [13, 12, 13, 12])
  host.press_key("Tab", mod_shift)
  assert_true(session.pump() is Ok(true))
  assert_eq(host.focused_id(), 13)
  // Focus that escapes (the toolkit gave it back to the page) is pulled in.
  host.user_focus(2)
  assert_true(session.pump() is Ok(true))
  assert_eq(host.focused_id(), 12)
  // Closing gives focus back to what had it.
  app.flag.set(false)
  assert_true(session.flush() is Ok(true))
  assert_true(session.pump() is Ok(true))
  assert_eq(host.focused_id(), 3)
}

///|
test "modal: Escape and backdrop click close it, options turn them off" {
  let app = modal_scene()
  let (session, host) = start_scene(app)
  app.flag.set(true)
  assert_true(session.flush() is Ok(true))
  host.press_key("Escape", 0)
  assert_true(session.pump() is Ok(true))
  assert_eq(app.log, ["close"])
  assert_eq(host.children_of(90), Some([]))
  app.log.clear()
  app.flag.set(true)
  assert_true(session.flush() is Ok(true))
  let backdrop = host.children_of(90).unwrap()[0]
  host.click(backdrop)
  assert_true(session.pump() is Ok(true))
  assert_eq(app.log, ["close"])
  // A click on the panel's own content is not a backdrop click.
  app.log.clear()
  app.flag.set(true)
  assert_true(session.flush() is Ok(true))
  host.click(12)
  assert_true(session.pump() is Ok(true))
  assert_eq(app.log, [])
  // Both off: the modal stays.
  let app2 = modal_scene(backdrop_close=false, escape_close=false)
  let (session2, host2) = start_scene(app2)
  app2.flag.set(true)
  assert_true(session2.flush() is Ok(true))
  host2.press_key("Escape", 0)
  host2.click(host2.children_of(90).unwrap()[0])
  assert_true(session2.pump() is Ok(true))
  assert_eq(app2.log, [])
  assert_eq(host2.children_of(90).unwrap().length(), 2)
}

///|
test "modal: suspends window shortcuts and window-scoped keys while open" {
  let app = modal_scene()
  let (session, host) = start_scene(app)
  host.press_key("k", mod_primary | mod_ctrl)
  host.press_key("s", mod_primary | mod_ctrl)
  assert_true(session.pump() is Ok(true))
  assert_eq(app.log, ["win-k"])
  assert_true(has_event(app, ShortcutActivated(1)))
  app.log.clear()
  app.events.clear()
  app.flag.set(true)
  assert_true(session.flush() is Ok(true))
  host.press_key("k", mod_primary | mod_ctrl)
  host.press_key("s", mod_primary | mod_ctrl)
  assert_true(session.pump() is Ok(true))
  assert_eq(app.log, [])
  assert_false(has_event(app, ShortcutActivated(1)))
  // Keys inside the modal still reach node-scoped bindings.
  ignore(app.runtime.on_key(12, "ArrowDown", fn() { app.log.push("ok-down") }))
  host.press_key("ArrowDown", 0)
  assert_true(session.pump() is Ok(true))
  assert_eq(app.log, ["ok-down"])
}

///|
test "modal: a modal without focusable content blurs the page" {
  let app = Scene::new(fn(app) { overlay_root(app, []) }, init=fn(app) {
    ignore(
      app.runtime.bind_modal(90, fn() { app.flag.get() }, fn() {
        [label(11, "Just text")]
      }),
    )
  })
  let (session, host) = start_scene(app)
  host.user_focus(2)
  assert_true(session.pump() is Ok(true))
  app.flag.set(true)
  assert_true(session.flush() is Ok(true))
  assert_true(session.pump() is Ok(true))
  assert_eq(host.focused_id(), 0)
  // Tab does nothing: no way to reach the page.
  host.press_key("Tab", 0)
  assert_true(session.pump() is Ok(true))
  assert_eq(host.focused_id(), 0)
}

///|
test "place_floating: sides, flip and clamp" {
  let anchor = (100, 100, 60, 20)
  let size = (80, 30)
  let view = (400, 300)
  // Below, centred on the anchor.
  assert_eq(place_floating(anchor, size, view, Bottom), (90, 126, Bottom))
  assert_eq(
    place_floating(anchor, size, view, BottomStart),
    (100, 126, BottomStart),
  )
  assert_eq(place_floating(anchor, size, view, BottomEnd), (80, 126, BottomEnd))
  assert_eq(place_floating(anchor, size, view, Top), (90, 64, Top))
  assert_eq(place_floating(anchor, size, view, Right), (166, 95, Right))
  assert_eq(place_floating(anchor, size, view, Left), (14, 95, Left))
  // Not enough room below: flips above.
  assert_eq(
    place_floating((100, 270, 60, 20), size, view, Bottom),
    (90, 234, Top),
  )
  // Not enough room either way: stays, clamped inside.
  let (_, y, used) = place_floating((100, 10, 60, 280), (80, 200), view, Bottom)
  assert_eq(used, Bottom)
  assert_eq(y, 300 - 200 - 4)
  // Clamped horizontally on both edges.
  assert_eq(place_floating((0, 100, 20, 20), size, view, Bottom).0, 4)
  assert_eq(
    place_floating((390, 100, 20, 20), size, view, Bottom).0,
    400 - 80 - 4,
  )
  // Right flips to the left at the edge.
  let (x, _, used2) = place_floating((380, 100, 20, 20), size, view, Right)
  assert_eq(used2, Left)
  assert_eq(x, 380 - 80 - 6)
  // An unknown viewport leaves positions alone.
  assert_eq(place_floating((0, 0, 10, 10), size, (0, 0), Top), (-35, -36, Top))
}

///|
fn popover_scene(
  placement~ : Placement = Bottom,
  outside~ : Bool = true,
  autofocus~ : Bool = false,
) -> Scene {
  Scene::new(
    fn(app) {
      overlay_root(app, [
        column(20, [], style={
          ..Style::new(),
          height: px(app.count.get().to_double()),
          flex_shrink: 0.0,
        }),
        row(21, [label(22, "anchor")], style={
          ..Style::new(),
          margin: margin_xy(30.0, 0.0),
        }),
      ])
    },
    init=fn(app) {
      ignore(
        app.runtime.bind_popover(
          90,
          21,
          fn() { app.flag.get() },
          fn() {
            [label(31, "menu"), button(32, "Item 1"), button(33, "Item 2")]
          },
          on_close=fn() {
            app.log.push("close")
            app.flag.set(false)
          },
          placement~,
          close_on_outside=outside,
          autofocus~,
        ),
      )
    },
  )
}

///|
test "popover: positioned on its anchor, incrementally, and follows the layout" {
  let app = popover_scene()
  let (session, host) = start_scene(app)
  let views = session.stats().view_evals
  app.flag.set(true)
  assert_true(session.flush() is Ok(true))
  let anchor = host.frame_of(21).unwrap()
  let kids = host.children_of(90).unwrap()
  assert_eq(kids.length(), 2)
  let panel = host.frame_of(kids[1]).unwrap()
  let (ex, ey, _) = place_floating(
    (anchor.x, anchor.y, anchor.width, anchor.height),
    (panel.width, panel.height),
    (400, 300),
    Bottom,
  )
  assert_eq((panel.x, panel.y), (ex, ey))
  assert_true(panel.y >= anchor.y + anchor.height + 6)
  assert_eq(host.text_of(31), Some("menu"))
  assert_eq(session.stats().view_evals, views)
  assert_eq(session.stats().full_commits, 0)
  // The layout moves the anchor: the next flush follows it.
  app.count.set(50)
  assert_true(session.flush() is Ok(true))
  let anchor2 = host.frame_of(21).unwrap()
  assert_true(anchor2.y > anchor.y)
  let panel2 = host.frame_of(kids[1]).unwrap()
  assert_eq(panel2.y, panel.y + (anchor2.y - anchor.y))
}

///|
test "popover: flips above near the bottom edge and clamps at the sides" {
  let app = popover_scene()
  let (session, host) = start_scene(app)
  app.count.set(120)
  app.flag.set(true)
  assert_true(session.flush() is Ok(true))
  let anchor = host.frame_of(21).unwrap()
  let panel = host.frame_of(host.children_of(90).unwrap()[1]).unwrap()
  assert_true(anchor.y + anchor.height + 6 + panel.height > 300 - 4)
  // Above the anchor.
  assert_true(panel.y + panel.height <= anchor.y)
  assert_true(panel.x >= 4)
  assert_true(panel.x + panel.width <= 400 - 4)
}

///|
test "popover: light dismiss on outside click and Escape, content survives clicks" {
  let app = popover_scene()
  let (session, host) = start_scene(app)
  app.flag.set(true)
  assert_true(session.flush() is Ok(true))
  host.click(32)
  assert_true(session.pump() is Ok(true))
  assert_eq(app.log, [])
  let backdrop = host.children_of(90).unwrap()[0]
  host.click(backdrop)
  assert_true(session.pump() is Ok(true))
  assert_eq(app.log, ["close"])
  assert_eq(host.children_of(90), Some([]))
  app.log.clear()
  app.flag.set(true)
  assert_true(session.flush() is Ok(true))
  host.press_key("Escape", 0)
  assert_true(session.pump() is Ok(true))
  assert_eq(app.log, ["close"])
  // No outside dismissal: no backdrop is mounted.
  let app2 = popover_scene(outside=false)
  let (session2, host2) = start_scene(app2)
  app2.flag.set(true)
  assert_true(session2.flush() is Ok(true))
  assert_eq(host2.children_of(90).unwrap().length(), 1)
}

///|
test "popover: autofocus moves focus in and gives it back" {
  let app = popover_scene(autofocus=true)
  let (session, host) = start_scene(app)
  host.user_focus(2)
  assert_true(session.pump() is Ok(true))
  app.flag.set(true)
  assert_true(session.flush() is Ok(true))
  assert_true(session.pump() is Ok(true))
  assert_eq(host.focused_id(), 32)
  app.flag.set(false)
  assert_true(session.flush() is Ok(true))
  assert_true(session.pump() is Ok(true))
  assert_eq(host.focused_id(), 2)
}

///|
test "overlays stack: Escape closes the topmost first" {
  let app = Scene::new(
    fn(app) {
      let kids = [
        button(2, "x"),
        row(21, [label(22, "anchor")]),
        overlay_layer(90),
        overlay_layer(91),
      ]
      ignore(app)
      [Window::new(0, "Main", column(1, kids))]
    },
    init=fn(app) {
      ignore(
        app.runtime.bind_modal(
          90,
          fn() { app.flag.get() },
          fn() { [button(12, "ok")] },
          on_close=fn() {
            app.log.push("modal")
            app.flag.set(false)
          },
        ),
      )
      ignore(
        app.runtime.bind_popover(
          91,
          21,
          fn() { app.count.get() > 0 },
          fn() { [label(32, "pop")] },
          on_close=fn() {
            app.log.push("popover")
            app.count.set(0)
          },
        ),
      )
    },
  )
  let (session, host) = start_scene(app)
  app.flag.set(true)
  assert_true(session.flush() is Ok(true))
  app.count.set(1)
  assert_true(session.flush() is Ok(true))
  host.press_key("Escape", 0)
  assert_true(session.pump() is Ok(true))
  assert_eq(app.log, ["popover"])
  host.press_key("Escape", 0)
  assert_true(session.pump() is Ok(true))
  assert_eq(app.log, ["popover", "modal"])
}

///|
fn tooltip_scene(
  text~ : String = "Save the file",
  delay~ : Int32 = 500,
) -> Scene {
  Scene::new(
    fn(app) {
      overlay_root(app, [
        row(21, [label(22, "hover me")], focusable=true, style={
          ..Style::new(),
          margin: margin_xy(20.0, 0.0),
        }),
      ])
    },
    init=fn(app) {
      ignore(
        app.runtime.bind_tooltip(
          90,
          21,
          fn() { if app.count.get() == 0 { text } else { "" } },
          delay_ms=delay,
        ),
      )
    },
  )
}

///|
fn tip_visible(host : MemoryHost) -> Bool {
  host.children_of(90).unwrap().length() > 0
}

///|
test "tooltip: appears after the delay, positioned under the target, dismissed on leave" {
  let app = tooltip_scene()
  let (session, host) = start_scene(app)
  assert_false(tip_visible(host))
  host.hover(21)
  assert_true(session.pump() is Ok(true))
  assert_false(tip_visible(host))
  assert_eq(host.timer_requests().length(), 1)
  assert_eq(host.timer_requests()[0].1, 500)
  host.advance_time(499)
  assert_true(session.pump() is Ok(true))
  assert_false(tip_visible(host))
  host.advance_time(1)
  assert_true(session.pump() is Ok(true))
  assert_true(tip_visible(host))
  let bubble = host.children_of(90).unwrap()[0]
  assert_eq(
    host.text_of(host.children_of(bubble).unwrap()[0]),
    Some("Save the file"),
  )
  let target = host.frame_of(21).unwrap()
  let f = host.frame_of(bubble).unwrap()
  assert_true(f.y >= target.y + target.height + 6)
  assert_eq(session.stats().full_commits, 0)
  host.unhover(21)
  assert_true(session.pump() is Ok(true))
  assert_false(tip_visible(host))
}

///|
test "tooltip: leaving before the delay never shows it, even when the timer fires" {
  let app = tooltip_scene()
  let (session, host) = start_scene(app)
  host.hover(21)
  host.advance_time(200)
  host.unhover(21)
  host.advance_time(2000)
  assert_true(session.pump() is Ok(true))
  assert_false(tip_visible(host))
  // Re-entering restarts the full delay.
  host.hover(21)
  host.advance_time(300)
  assert_true(session.pump() is Ok(true))
  assert_false(tip_visible(host))
  host.advance_time(250)
  assert_true(session.pump() is Ok(true))
  assert_true(tip_visible(host))
}

///|
test "tooltip: keyboard focus shows it at once, blur hides it" {
  let app = tooltip_scene()
  let (session, host) = start_scene(app)
  host.user_focus(21)
  assert_true(session.pump() is Ok(true))
  assert_true(tip_visible(host))
  host.user_focus(2)
  assert_true(session.pump() is Ok(true))
  assert_false(tip_visible(host))
}

///|
test "tooltip: pressing, Escape and window deactivation dismiss it" {
  let app = tooltip_scene(delay=0)
  let (session, host) = start_scene(app)
  host.hover(21)
  assert_true(session.pump() is Ok(true))
  assert_true(tip_visible(host))
  host.press_down(21)
  assert_true(session.pump() is Ok(true))
  assert_false(tip_visible(host))
  host.press_up(21)
  // Escape.
  host.user_focus(21)
  assert_true(session.pump() is Ok(true))
  assert_true(tip_visible(host))
  host.press_key("Escape", 0)
  assert_true(session.pump() is Ok(true))
  assert_false(tip_visible(host))
  // Deactivation.
  host.user_focus(2)
  host.user_focus(21)
  assert_true(session.pump() is Ok(true))
  assert_true(tip_visible(host))
  host.push_event(Activated(0, false))
  assert_true(session.pump() is Ok(true))
  assert_false(tip_visible(host))
}

///|
test "tooltip: empty text shows nothing and the text follows its binding" {
  let app = tooltip_scene(delay=0)
  let (session, host) = start_scene(app)
  app.count.set(1)
  assert_true(session.flush() is Ok(true))
  host.hover(21)
  assert_true(session.pump() is Ok(true))
  assert_false(tip_visible(host))
  app.count.set(0)
  assert_true(session.flush() is Ok(true))
  assert_true(tip_visible(host))
}

///|
test "tooltip does not displace the node's own on_hover handler" {
  let app = tooltip_scene(delay=0)
  let (session, host) = start_scene(app)
  app.runtime.on_hover(21, fn(on) {
    app.log.push(if on { "in" } else { "out" })
  })
  assert_true(session.flush() is Ok(true))
  host.hover(21)
  host.unhover(21)
  assert_true(session.pump() is Ok(true))
  assert_eq(app.log, ["in", "out"])
}
