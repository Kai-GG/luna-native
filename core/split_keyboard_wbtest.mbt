///|
fn key_divider(
  session : Session[MemoryHost, Split],
  host : MemoryHost,
  key : String,
  mods : Int32,
) -> Unit raise {
  host.press_key(key, mods)
  assert_true(session.pump() is Ok(true))
}

///|
test "split_pane keyboard: the divider takes focus and shows a focus look" {
  let (session, _, host) = start_split()
  assert_eq(host.focusable_of(4), Some(true))
  let rest = host.visual_of(4).unwrap().background_color
  host.user_focus(4)
  assert_true(session.pump() is Ok(true))
  assert_true(host.visual_of(4).unwrap().background_color != rest)
  host.user_focus(0)
  // Tab reaches it from the page.
  host.press_key("Tab", 0)
  assert_true(session.pump() is Ok(true))
  assert_eq(host.focused_id(), 4)
}

///|
test "split_pane keyboard: arrows resize by a step, Shift by a larger one" {
  let (session, app, host) = start_split()
  host.user_focus(4)
  assert_true(session.pump() is Ok(true))
  let a = size_of(host, 3, true)
  key_divider(session, host, "ArrowRight", 0)
  assert_eq(size_of(host, 3, true), a + 16)
  key_divider(session, host, "ArrowRight", mod_shift)
  assert_eq(size_of(host, 3, true), a + 16 + 64)
  key_divider(session, host, "ArrowLeft", 0)
  assert_eq(size_of(host, 3, true), a + 64)
  key_divider(session, host, "ArrowLeft", mod_shift)
  assert_eq(size_of(host, 3, true), a)
  assert_eq(size_of(host, 3, true) + size_of(host, 5, true) + 6, 400)
  assert_eq(app.resized.length(), 4)
  // Up and Down mean nothing to a horizontal split.
  key_divider(session, host, "ArrowUp", 0)
  key_divider(session, host, "ArrowDown", 0)
  assert_eq(size_of(host, 3, true), a)
  // No view evaluation, no diff: only layout.
  assert_eq(session.stats().full_commits, 0)
  assert_eq(session.stats().view_evals, 1)
}

///|
test "split_pane keyboard: Home and End go to the limits the minimums allow" {
  let (session, _, host) = start_split(min_first=90.0, min_second=110.0)
  host.user_focus(4)
  assert_true(session.pump() is Ok(true))
  key_divider(session, host, "Home", 0)
  assert_eq(size_of(host, 3, true), 90)
  key_divider(session, host, "End", 0)
  assert_eq(size_of(host, 5, true), 110)
  // An arrow cannot cross a minimum.
  key_divider(session, host, "ArrowRight", 0)
  assert_eq(size_of(host, 5, true), 110)
  key_divider(session, host, "Home", 0)
  key_divider(session, host, "ArrowLeft", mod_shift)
  assert_eq(size_of(host, 3, true), 90)
}

///|
test "split_pane keyboard: a vertical split answers to Up and Down" {
  let (session, _, host) = start_split(horizontal=false)
  host.user_focus(4)
  assert_true(session.pump() is Ok(true))
  let a = size_of(host, 3, false)
  key_divider(session, host, "ArrowDown", 0)
  assert_eq(size_of(host, 3, false), a + 16)
  key_divider(session, host, "ArrowUp", mod_shift)
  assert_eq(size_of(host, 3, false), a + 16 - 64)
  key_divider(session, host, "ArrowRight", 0)
  assert_eq(size_of(host, 3, false), a + 16 - 64)
}

///|
test "split_pane keyboard: keys do nothing unless the divider has focus" {
  let (session, _, host) = start_split()
  let a = size_of(host, 3, true)
  key_divider(session, host, "ArrowRight", 0)
  assert_eq(size_of(host, 3, true), a)
}

///|
test "split_pane keyboard: a controlled pane reports the ratio it is asked for" {
  let (session, app, host) = start_split(controlled=true)
  host.user_focus(4)
  assert_true(session.pump() is Ok(true))
  let a = size_of(host, 3, true)
  key_divider(session, host, "ArrowRight", 0)
  assert_eq(app.resized.length(), 1)
  assert_true(app.ratio.get() > 0.35)
  assert_eq(size_of(host, 3, true), a + 16)
}

///|
test "split_pane_element(keyboard=false) leaves the divider out of focus" {
  let el = split_pane_element(2, 3, 4, 5, [], [], keyboard=false)
  let divider = el.children[1]
  assert_false(divider.ext.focusable)
  assert_true(divider.ext.focus_style is None)
  let on = split_pane_element(2, 3, 4, 5, [], [])
  assert_true(on.children[1].ext.focusable)
}
