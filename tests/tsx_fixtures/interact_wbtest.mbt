// Protocol v8 interaction syntax (onClick, onDoubleClick, onHover, hoverStyle,
// pressedStyle, <Input placeholder password onSubmit>, <Window onFileDrop>,
// openExternal) and the Wave 2A components (<VirtualList>, <SplitPane>,
// <Tabs>) compiled from interact.luna.tsx, on a real MemoryHost session.

///|
fn ix_start() -> (@core.Session[@core.MemoryHost, Interact], @core.MemoryHost) {
  let host = @core.MemoryHost::new(width=640, height=900)
  let session = match @core.Session::start(host, Interact::new()) {
    Ok(s) => s
    Err(e) => abort("start failed: \{@core.describe_run_error(e)}")
  }
  (session, host)
}

///|
fn ix_pump(session : @core.Session[@core.MemoryHost, Interact]) -> Unit {
  match session.pump() {
    Ok(_) => ()
    Err(e) => abort("pump failed: \{@core.describe_run_error(e)}")
  }
}

///|
fn ix_text(host : @core.MemoryHost, id : Int32) -> String {
  match host.text_of(id) {
    Some(t) => t
    None => abort("no text for node \{id}")
  }
}

///|
fn ix_kids(host : @core.MemoryHost, id : Int32) -> Array[Int32] {
  match host.children_of(id) {
    Some(k) => k
    None => []
  }
}

///|
fn ix_width(host : @core.MemoryHost, id : Int32) -> Int32 {
  match host.frame_of(id) {
    Some(f) => f.width
    None => abort("no frame for node \{id}")
  }
}

///|
test "onClick / onDoubleClick / onHover opt the element in and run the handlers" {
  let (session, host) = ix_start()
  // the card asked for click, double click, hover and (pressedStyle) press
  match host.interactive_of(id_ix_card) {
    Some(bits) => {
      assert_true((bits & @core.interact_click) != 0)
      assert_true((bits & @core.interact_double_click) != 0)
      assert_true((bits & @core.interact_hover) != 0)
      assert_true((bits & @core.interact_press) != 0)
    }
    None => abort("card missing")
  }
  assert_eq(ix_text(host, id_ix_card_label), "clicks 0 doubles 0 hot no")
  host.hover(id_ix_card)
  ix_pump(session)
  assert_eq(ix_text(host, id_ix_card_label), "clicks 0 doubles 0 hot yes")
  host.click(id_ix_card)
  ix_pump(session)
  assert_eq(ix_text(host, id_ix_card_label), "clicks 1 doubles 0 hot yes")
  host.double_click(id_ix_card)
  ix_pump(session)
  assert_eq(ix_text(host, id_ix_card_label), "clicks 2 doubles 1 hot yes")
  host.unhover(id_ix_card)
  ix_pump(session)
  assert_eq(ix_text(host, id_ix_card_label), "clicks 2 doubles 1 hot no")
  // the text with only onPointerEnter / onPointerLeave
  host.hover(id_ix_pointer_pair)
  host.unhover(id_ix_pointer_pair)
  ix_pump(session)
  assert_true(ix_text(host, id_ix_state).contains("entered 11"))
  let st = session.stats()
  assert_eq(st.view_evals, 1)
  assert_eq(st.full_commits, 0)
}

///|
test "hoverStyle and pressedStyle are incremental visual changes" {
  let (session, host) = ix_start()
  let rest = host.visual_of(id_ix_card).unwrap()
  assert_eq(rest.background_color, None)
  host.hover(id_ix_card)
  ix_pump(session)
  assert_eq(
    host.visual_of(id_ix_card).unwrap().background_color,
    @core.Color::hex("#dde8ff"),
  )
  // the reactive pressedStyle follows the signal behind it
  host.press_down(id_ix_card)
  ix_pump(session)
  assert_eq(
    host.visual_of(id_ix_card).unwrap().background_color,
    @core.Color::hex("#aac"),
  )
  host.press_up(id_ix_card)
  ix_pump(session)
  host.push_event(Pressed(id_ix_reveal))
  ix_pump(session)
  host.press_down(id_ix_card)
  ix_pump(session)
  assert_eq(
    host.visual_of(id_ix_card).unwrap().background_color,
    @core.Color::hex("#caa"),
  )
  host.press_up(id_ix_card)
  host.unhover(id_ix_card)
  ix_pump(session)
  assert_eq(host.visual_of(id_ix_card).unwrap().background_color, None)
  // a hover look alone makes the text hoverable
  assert_true(host.interactive_of(id_ix_link).unwrap() != 0)
  host.hover(id_ix_link)
  ix_pump(session)
  assert_eq(
    host.visual_of(id_ix_link).unwrap().color,
    @core.Color::hex("#0066cc"),
  )
  // the link has no handler that changes text: hovering relaid out nothing
  let mid = session.stats()
  host.unhover(id_ix_link)
  ix_pump(session)
  host.hover(id_ix_link)
  ix_pump(session)
  assert_eq(session.stats().layouts, mid.layouts)
  assert_eq(session.stats().taffy_nodes_synced, mid.taffy_nodes_synced)
  // no layout, no view, no whole-tree commit
  let after = session.stats()
  assert_eq(after.view_evals, 1)
  assert_eq(after.full_commits, 0)
}

///|
test "openExternal lowers to rt.open_external" {
  let (session, host) = ix_start()
  host.click(id_ix_link)
  ix_pump(session)
  assert_eq(host.external_opens, ["https://example.com"])
}

///|
test "Input placeholder / password are static or reactive and onSubmit runs" {
  let (session, host) = ix_start()
  assert_eq(host.placeholder_of(id_ix_q), Some("search"))
  assert_eq(host.password_of(id_ix_q), Some(true))
  assert_eq(host.placeholder_of(id_ix_plain), Some("Type here"))
  assert_eq(host.password_of(id_ix_plain), Some(true))
  host.submit(id_ix_q)
  ix_pump(session)
  assert_true(ix_text(host, id_ix_state).contains("submits 1"))
  host.push_event(Pressed(id_ix_reveal))
  ix_pump(session)
  assert_eq(host.placeholder_of(id_ix_q), Some("visible"))
  assert_eq(host.password_of(id_ix_q), Some(false))
  // the static input is untouched
  assert_eq(host.password_of(id_ix_plain), Some(true))
  assert_eq(session.stats().full_commits, 0)
}

///|
test "Window onFileDrop receives the dropped paths" {
  let (session, host) = ix_start()
  host.drop_files(0, ["/tmp/a.txt", "/tmp/b.txt"])
  ix_pump(session)
  assert_true(ix_text(host, id_ix_state).contains("drops 2"))
  host.drop_files(0, ["/tmp/c.txt"])
  ix_pump(session)
  assert_true(ix_text(host, id_ix_state).contains("drops 3"))
}

///|
test "VirtualList mounts a window of 2,000 rows and follows the scroll" {
  let (session, host) = ix_start()
  let rows = ix_kids(host, ix_kids(host, id_ix_vlist)[0])
  assert_true(rows.length() > 3 && rows.length() < 30)
  assert_eq(ix_text(host, rows[0]), "0: row 0")
  assert_eq(host.frame_of(id_ix_vlist).unwrap().content_height, 2000 * 24)
  host.user_scroll(id_ix_vlist, 0, 1500 * 24)
  ix_pump(session)
  let rows = ix_kids(host, ix_kids(host, id_ix_vlist)[0])
  assert_true(rows.length() > 3 && rows.length() < 30)
  let first = ix_text(host, rows[0])
  assert_true(first.has_prefix("14") || first.has_prefix("15"))
  assert_true(host.node_count() < 200)
  assert_eq(host.frame_of(id_ix_vlist).unwrap().content_height, 2000 * 24)
  let st = session.stats()
  assert_eq(st.view_evals, 1)
  assert_eq(st.full_commits, 0)
}

///|
test "SplitPane: the divider drags a controlled ratio inside minFirst / minSecond" {
  let (session, host) = ix_start()
  // 640 - 16 (padding) - 6 (divider) = 618 shared 0.4 / 0.6
  let kids = ix_kids(host, id_ix_split)
  assert_eq(kids.length(), 3)
  let divider = kids[1]
  let w0 = ix_width(host, kids[0])
  assert_true(w0 >= 246 && w0 <= 248)
  host.press_down(divider)
  host.drag(divider, 100, 0)
  host.press_up(divider)
  ix_pump(session)
  let w1 = ix_width(host, kids[0])
  assert_true(w1 >= w0 + 99 && w1 <= w0 + 101)
  // far past the end: the second pane keeps minSecond (120)
  host.press_down(divider)
  host.drag(divider, 5000, 0)
  host.press_up(divider)
  ix_pump(session)
  assert_eq(ix_width(host, kids[2]), 120)
  host.press_down(divider)
  host.drag(divider, -5000, 0)
  host.press_up(divider)
  ix_pump(session)
  assert_eq(ix_width(host, kids[0]), 120)
  assert_eq(session.stats().full_commits, 0)
  // the vertical split (static ratio 0.25) is laid out top / bottom
  let vk = ix_kids(host, id_ix_vsplit)
  let top = host.frame_of(vk[0]).unwrap().height
  let bottom = host.frame_of(vk[2]).unwrap().height
  assert_true(top < bottom)
}

///|
test "Tabs: controlled and uncontrolled tabs switch their panels" {
  let (session, host) = ix_start()
  let parts = ix_kids(host, id_ix_tabs)
  let bar = ix_kids(host, parts[0])
  let panel = ix_kids(host, parts[1])
  assert_eq(bar.length(), 2)
  assert_eq(ix_text(host, panel[0]), "alpha panel")
  host.click(bar[1])
  ix_pump(session)
  let panel = ix_kids(host, parts[1])
  assert_eq(ix_text(host, panel[0]), "beta panel 0")
  // the panel keeps following signals while it is shown
  host.hover(id_ix_card)
  host.click(id_ix_card)
  ix_pump(session)
  assert_eq(ix_text(host, ix_kids(host, parts[1])[0]), "beta panel 1")
  // the active tab carries the accent underline
  assert_true(host.visual_of(bar[1]).unwrap().border_color is Some(_))
  assert_true(host.visual_of(bar[0]).unwrap().border_color is None)
  // uncontrolled: the first tab starts open and a click switches
  let free = ix_kids(host, id_ix_free)
  let fbar = ix_kids(host, free[0])
  assert_eq(ix_text(host, ix_kids(host, free[1])[0]), "x panel")
  host.click(fbar[1])
  ix_pump(session)
  assert_eq(ix_text(host, ix_kids(host, free[1])[0]), "y panel")
  assert_eq(session.stats().full_commits, 0)
  assert_eq(session.stats().view_evals, 1)
}
