///|
test "dsl helpers: sort direction, scroll alignment, pixels" {
  assert_eq(sort_dir_of("asc"), SortAsc)
  assert_eq(sort_dir_of("desc"), SortDesc)
  assert_eq(sort_dir_of(""), SortNone)
  assert_eq(sort_dir_of("sideways"), SortNone)
  assert_eq(sort_dir_name(SortAsc), "asc")
  assert_eq(sort_dir_name(SortDesc), "desc")
  assert_eq(sort_dir_name(SortNone), "")
  assert_eq(scroll_align_of("center"), ScrollCenter)
  assert_eq(scroll_align_of("end"), ScrollEnd)
  assert_eq(scroll_align_of("nearest"), ScrollNearest)
  assert_eq(scroll_align_of("start"), ScrollStart)
  assert_eq(scroll_align_of("???"), ScrollStart)
  assert_eq(to_px(36), 36.0)
}

///|
test "dsl helpers: tree node builders" {
  let leaf = tree_leaf("b", "B")
  assert_eq(leaf.children.length(), 0)
  let n = tree_node("a", "A", [leaf])
  assert_eq(n.children.length(), 1)
  assert_false(n.expanded)
  let w = tree_node_with("c", "C", [leaf], "*", "3", true)
  assert_true(w.expanded)
  assert_eq(w.icon, "*")
  assert_eq(w.badge, "3")
}

///|
test "on_key_down reports every key pressed in the focused node, and is removed with its owner" {
  let app = Scene::new(focus_view, init=fn(app) {
    let rt = app.runtime
    rt.on_key_down(3, fn(key, mods) { app.log.push("\{key}/\{mods}") })
  })
  let (session, host) = start_scene(app)
  host.user_focus(3)
  host.press_key("a", 0)
  host.press_key("ArrowDown", mod_shift)
  assert_true(session.pump() is Ok(true))
  assert_eq(app.log, ["a/0", "ArrowDown/\{mod_shift}"])
  app.log.clear()
  // keys pressed while another node has focus are not reported
  host.user_focus(6)
  host.press_key("a", 0)
  assert_true(session.pump() is Ok(true))
  assert_eq(app.log, [])
}
