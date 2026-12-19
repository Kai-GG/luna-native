// Reactive <ContextMenu> entries compiled from ctxmenu.luna.tsx on a real
// MemoryHost session: the menu follows the signals through one binding (the
// view is evaluated once, nothing is re-committed), a static menu stays a
// constructor argument, and the helpers of the imported file work.

///|
fn cm_start() -> (@core.Session[@core.MemoryHost, CtxMenu], @core.MemoryHost) {
  let host = @core.MemoryHost::new(width=320, height=240)
  let session = match @core.Session::start(host, CtxMenu::new()) {
    Ok(s) => s
    Err(e) => abort("start failed: \{@core.describe_run_error(e)}")
  }
  (session, host)
}

///|
fn cm_pump(session : @core.Session[@core.MemoryHost, CtxMenu]) -> Unit {
  match session.pump() {
    Ok(_) => ()
    Err(e) => abort("pump failed: \{@core.describe_run_error(e)}")
  }
}

///|
fn cm_labels(host : @core.MemoryHost, id : Int32) -> Array[String] {
  match host.context_menu_of(id) {
    Some(items) => items.map(fn(i) { if i.id == 0 { "---" } else { i.label } })
    None => abort("no node \{id}")
  }
}

///|
test "context menu labels, items and states follow the signals" {
  let (session, host) = cm_start()
  assert_eq(cm_labels(host, id_cx_target), [
    "lib:Save:0", "Clear 0", "Mode zero",
  ])
  // the helper and the constant of the imported file are in use
  let items = host.context_menu_of(id_cx_target).unwrap()
  assert_eq(items[0].shortcut, "Mod+S")
  assert_true(items[0].enabled)
  // a click raises the count: new labels, and the memo adds the entries
  host.click(id_cx_target)
  cm_pump(session)
  assert_eq(cm_labels(host, id_cx_target), [
    "lib:Save:1", "Clear 1", "---", "Drop first", "Mode zero",
  ])
  assert_eq(host.text_of(id_cx_target).unwrap(), "lib:count:1")
  // a disabled state
  host.push_event(Pressed(id_cx_lock))
  cm_pump(session)
  assert_false(host.context_menu_of(id_cx_target).unwrap()[0].enabled)
  host.push_event(Pressed(id_cx_lock))
  cm_pump(session)
  assert_true(host.context_menu_of(id_cx_target).unwrap()[0].enabled)
  // nested ternary: mode 1, then mode 2 (nothing)
  host.push_event(Pressed(id_cx_next))
  cm_pump(session)
  assert_eq(cm_labels(host, id_cx_target), [
    "lib:Save:1", "Clear 1", "---", "Drop first", "Mode one",
  ])
  host.push_event(Pressed(id_cx_next))
  cm_pump(session)
  assert_eq(cm_labels(host, id_cx_target), [
    "lib:Save:1", "Clear 1", "---", "Drop first",
  ])
  // the handlers of the entries that are in the menu run
  host.choose_context_item(id_cx_target, id_cx_drop)
  cm_pump(session)
  assert_eq(host.text_of(id_cx_status).unwrap(), "drop")
  host.choose_context_item(id_cx_target, id_cx_clear)
  cm_pump(session)
  assert_eq(cm_labels(host, id_cx_target), ["lib:Save:0", "Clear 0"])
  // incremental: the view was evaluated once, nothing was re-committed
  let st = session.stats()
  assert_eq(st.view_evals, 1)
  assert_eq(st.full_commits, 0)
}

///|
test "a static context menu stays a constructor argument" {
  let (_, host) = cm_start()
  assert_eq(cm_labels(host, id_cx_fixed), ["Static"])
}
