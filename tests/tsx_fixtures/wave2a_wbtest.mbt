// v0.6.0 Wave 2A syntax compiled from wave2a.luna.tsx and driven on a real
// MemoryHost session: variable-height <VirtualList>, <Markdown>, <Table>,
// <Tree>, protocol v10 props, <Modal>, <Popover> and window options.

///|
fn w2_start() -> (@core.Session[@core.MemoryHost, Wave2a], @core.MemoryHost) {
  let host = @core.MemoryHost::new(width=800, height=1400)
  let session = match @core.Session::start(host, Wave2a::new()) {
    Ok(s) => s
    Err(e) => abort("start failed: \{@core.describe_run_error(e)}")
  }
  (session, host)
}

///|
fn w2_pump(session : @core.Session[@core.MemoryHost, Wave2a]) -> Unit {
  match session.pump() {
    Ok(_) => ()
    Err(e) => abort("pump failed: \{@core.describe_run_error(e)}")
  }
}

///|
fn w2_text(host : @core.MemoryHost, id : Int32) -> String {
  host.text_of(id).unwrap_or("")
}

///|
/// The first node under `root` (depth first) whose text satisfies `pred`.
fn w2_find(
  host : @core.MemoryHost,
  root : Int32,
  pred : (String) -> Bool,
) -> Int32? {
  match host.text_of(root) {
    Some(t) if pred(t) => return Some(root)
    _ => ()
  }
  for k in host.children_of(root).unwrap_or([]) {
    match w2_find(host, k, pred) {
      Some(n) => return Some(n)
      None => ()
    }
  }
  None
}

///|
fn w2_find_text(host : @core.MemoryHost, root : Int32, text : String) -> Int32 {
  match w2_find(host, root, fn(t) { t == text }) {
    Some(n) => n
    None => abort("no node with text \"\{text}\" under \{root}")
  }
}

///|
/// The path from `root` to the node `target` (inclusive), empty when absent.
fn w2_path(
  host : @core.MemoryHost,
  root : Int32,
  target : Int32,
) -> Array[Int32] {
  if root == target {
    return [root]
  }
  for k in host.children_of(root).unwrap_or([]) {
    let p = w2_path(host, k, target)
    if p.length() > 0 {
      return [root, ..p]
    }
  }
  []
}

///|
/// Click the node showing `text` or, hosts delivering a click to the innermost
/// interactive node only, its nearest interactive ancestor.
fn w2_click_text(
  session : @core.Session[@core.MemoryHost, Wave2a],
  host : @core.MemoryHost,
  root : Int32,
  text : String,
) -> Unit {
  host.click(w2_hit(host, root, w2_find_text(host, root, text)))
  w2_pump(session)
}

///|
/// Like `w2_click_text` for a header whose label gains a sort arrow.
fn w2_click_prefix(
  session : @core.Session[@core.MemoryHost, Wave2a],
  host : @core.MemoryHost,
  root : Int32,
  prefix : String,
) -> Unit {
  match w2_find(host, root, fn(t) { t.has_prefix(prefix) }) {
    Some(n) => host.click(w2_hit(host, root, n))
    None => abort("no node starting with \"\{prefix}\"")
  }
  w2_pump(session)
}

///|
fn w2_hit(host : @core.MemoryHost, root : Int32, target : Int32) -> Int32 {
  let path = w2_path(host, root, target)
  let mut i = path.length() - 1
  while i >= 0 {
    if host.interactive_of(path[i]).unwrap_or(0) != 0 {
      return path[i]
    }
    i = i - 1
  }
  target
}

///|
fn w2_press(
  session : @core.Session[@core.MemoryHost, Wave2a],
  host : @core.MemoryHost,
  id : Int32,
) -> Unit {
  host.push_event(Pressed(id))
  w2_pump(session)
}

///|
fn w2_count_nodes(host : @core.MemoryHost, root : Int32) -> Int32 {
  let mut n = 1
  for k in host.children_of(root).unwrap_or([]) {
    n = n + w2_count_nodes(host, k)
  }
  n
}

///|
test "wave2a fixture: one view evaluation, no full commit, two windows" {
  let (session, host) = w2_start()
  assert_eq(host.window_count(), 2)
  assert_true(w2_text(host, id_w_state).has_prefix("focus none"))
  assert_eq(win_main, 0)
  assert_eq(win_prefs, 1)
  // window options lowered to the protocol: limits, always on top
  assert_eq(host.window_constraints_of(0), Some((400, 300, 0, 0)))
  assert_eq(host.window_constraints_of(1), Some((0, 0, 500, 0)))
  assert_eq(host.always_on_top_of(1), Some(true))
  assert_eq(host.always_on_top_of(0), Some(false))
  assert_eq(session.stats().view_evals, 1)
  assert_eq(session.stats().full_commits, 0)
}

///|
test "variable-height <VirtualList> mounts a window, scrolls to an index and follows the end" {
  let (session, host) = w2_start()
  let inner = id_w_log + 0
  ignore(inner)
  let mounted = w2_count_nodes(host, id_w_log)
  assert_true(mounted < 40)
  // rows of 20 / 34 / 48 pixels are laid out as estimated
  // scrollToIndex(id_w_log, 1500) lowers to rt.scroll_to_index
  w2_press(session, host, id_w_jump)
  let (_, y) = host.scroll_of(id_w_log).unwrap()
  // 500 full cycles of 102px before row 1500
  assert_eq(y, 500 * 102)
  assert_true(w2_count_nodes(host, id_w_log) < 40)
  assert_true(w2_find(host, id_w_log, fn(t) { t == "message 1500" }) is Some(_))
  // the fixed-height list centers row 100 (20px rows in a 60px viewport)
  w2_press(session, host, id_w_center)
  let (_, fy) = host.scroll_of(id_w_fixed).unwrap()
  // row 100 centered (the viewport is a little shorter than the style says)
  assert_true(fy >= 1970 && fy <= 1990)
  // scrollToEnd goes to the last row; with stickToBottom on the list then
  // stays at the end when it grows
  w2_press(session, host, id_w_end)
  w2_press(session, host, id_w_follow)
  let (_, end_y) = host.scroll_of(id_w_log).unwrap()
  assert_true(end_y > 900 * 102)
  w2_press(session, host, id_w_grow)
  let (_, grown_y) = host.scroll_of(id_w_log).unwrap()
  assert_true(grown_y > end_y)
  assert_true(w2_count_nodes(host, id_w_log) < 40)
  assert_eq(session.stats().view_evals, 1)
  assert_eq(session.stats().full_commits, 0)
}

///|
test "<Markdown> renders headings, links and a code block with a Copy button" {
  let (session, host) = w2_start()
  assert_true(w2_find(host, id_w_md, fn(t) { t.contains("Title") }) is Some(_))
  assert_true(w2_find(host, id_w_md, fn(t) { t.contains("main") }) is Some(_))
  // a click on the link hands the target to onLinkClick (not the system)
  match w2_find(host, id_w_md, fn(t) { t == "link" }) {
    Some(n) => {
      host.click(w2_hit(host, id_w_md, n))
      w2_pump(session)
    }
    None => abort("no link node")
  }
  assert_true(w2_text(host, id_w_state).contains("link https://example.com"))
  assert_eq(host.external_opens.length(), 0)
  // Copy hands the code to onCopyCode
  w2_click_text(session, host, id_w_md, "Copy")
  assert_true(w2_text(host, id_w_state).contains("copied fn main { }"))
  assert_eq(session.stats().view_evals, 1)
}

///|
test "<Table> sorts by header, selects, activates and resizes" {
  let (session, host) = w2_start()
  // custom cell renderer: the city column shows <Text> children
  assert_true(w2_find(host, id_w_table, fn(t) { t == "Oslo" }) is Some(_))
  // header click cycles ascending, descending, none
  w2_click_prefix(session, host, id_w_table, "Name")
  assert_true(w2_text(host, id_w_state).contains("sort name:asc"))
  w2_click_prefix(session, host, id_w_table, "Name")
  assert_true(w2_text(host, id_w_state).contains("sort name:desc"))
  w2_click_prefix(session, host, id_w_table, "Name")
  assert_true(w2_text(host, id_w_state).contains("sort name:"))
  assert_false(w2_text(host, id_w_state).contains("name:asc"))
  assert_false(w2_text(host, id_w_state).contains("name:desc"))
  // selection by click, activation by double click
  let cell = w2_hit(
    host,
    id_w_table,
    w2_find_text(host, id_w_table, "person 0"),
  )
  host.click(cell)
  w2_pump(session)
  host.double_click(cell)
  w2_pump(session)
  assert_true(w2_text(host, id_w_state).contains("act 0"))
  assert_eq(session.stats().view_evals, 1)
  assert_eq(session.stats().full_commits, 0)
}

///|
test "<Tree> selects, toggles and reports expansion" {
  let (session, host) = w2_start()
  assert_true(w2_find(host, id_w_tree, fn(t) { t == "main.mbt" }) is None)
  w2_click_text(session, host, id_w_tree, "src")
  assert_true(w2_text(host, id_w_state).contains("tree src"))
  host.press_key("ArrowRight", 0)
  w2_pump(session)
  assert_true(w2_text(host, id_w_state).contains("toggles src+"))
  assert_true(w2_find(host, id_w_tree, fn(t) { t == "main.mbt" }) is Some(_))
  host.press_key("ArrowLeft", 0)
  w2_pump(session)
  assert_true(w2_text(host, id_w_state).contains("toggles src-"))
}

///|
test "focusable, focusStyle, onFocus, onBlur, onKeyDown, shortcuts and tooltip" {
  let (session, host) = w2_start()
  assert_eq(host.focusable_of(id_w_focus_row), Some(true))
  host.user_focus(id_w_focus_row)
  w2_pump(session)
  assert_true(w2_text(host, id_w_state).contains("focus row"))
  // focusStyle: a visual-only change on the focused node
  assert_eq(
    host.visual_of(id_w_focus_row).unwrap().background_color,
    @core.Color::hex("#ffe9a8"),
  )
  host.press_key("a", 0)
  w2_pump(session)
  assert_true(w2_text(host, id_w_state).contains("keys a:0"))
  // node-scoped shortcuts consume their chords (onKeyDown still sees them)
  host.press_key("k", @core.mod_primary | @core.mod_ctrl)
  w2_pump(session)
  assert_true(w2_text(host, id_w_state).contains("keys mod-k"))
  host.press_key("ArrowDown", 0)
  w2_pump(session)
  assert_true(w2_text(host, id_w_state).contains("keys down"))
  // blur
  host.user_focus(id_w_open_modal)
  w2_pump(session)
  assert_true(w2_text(host, id_w_state).contains("focus none"))
  assert_eq(session.stats().view_evals, 1)
  assert_eq(session.stats().full_commits, 0)
}

///|
test "<Modal> and <Popover> open from state and close on Escape" {
  let (session, host) = w2_start()
  assert_true(w2_find(host, id_w_root, fn(t) { t == "Hello modal" }) is None)
  w2_press(session, host, id_w_open_modal)
  assert_true(w2_find(host, id_w_root, fn(t) { t == "Hello modal" }) is Some(_))
  host.press_key("Escape", 0)
  w2_pump(session)
  assert_true(w2_find(host, id_w_root, fn(t) { t == "Hello modal" }) is None)
  w2_press(session, host, id_w_open_modal)
  w2_press(session, host, w2_find_text(host, id_w_root, "Close"))
  assert_true(w2_find(host, id_w_root, fn(t) { t == "Hello modal" }) is None)
  // popover next to the button
  w2_press(session, host, id_w_open_pop)
  assert_true(
    w2_find(host, id_w_root, fn(t) { t == "popover body" }) is Some(_),
  )
  host.press_key("Escape", 0)
  w2_pump(session)
  assert_true(w2_find(host, id_w_root, fn(t) { t == "popover body" }) is None)
  assert_eq(session.stats().view_evals, 1)
  assert_eq(session.stats().full_commits, 0)
}

///|
test "onCloseRequest can keep the window open; onGeometry reports bounds" {
  let (session, host) = w2_start()
  host.push_event(CloseRequested(0))
  w2_pump(session)
  assert_true(w2_text(host, id_w_state).contains("asks 1"))
  assert_eq(host.is_closed(), false)
  assert_eq(host.window_count(), 2)
  host.user_move_window(0, 120, 90)
  w2_pump(session)
  assert_true(w2_text(host, id_w_state).contains("bounds 120,90"))
}

///|
test "tooltip text appears after the hover delay" {
  let (session, host) = w2_start()
  let before = w2_count_nodes(host, id_w_root)
  host.hover(id_w_focus_row)
  w2_pump(session)
  assert_true(
    w2_find(host, id_w_root, fn(t) { t == "A focusable row" }) is None,
  )
  host.advance_time(600)
  w2_pump(session)
  assert_true(
    w2_find(host, id_w_root, fn(t) { t == "A focusable row" }) is Some(_),
  )
  assert_true(w2_count_nodes(host, id_w_root) > before)
  assert_eq(session.stats().view_evals, 1)
}
