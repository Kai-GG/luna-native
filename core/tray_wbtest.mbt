///|
fn start_tray_app(
  host : MemoryHost,
  rt : Runtime,
) -> Session[MemoryHost, FnApp] {
  let app = FnApp::new(rt, fn() { column(1, [label(2, "tray")]) })
  match Session::start(host, app) {
    Ok(s) => s
    Err(_) => panic()
  }
}

///|
fn sample_tray() -> TraySpec {
  TraySpec::new(
    "Luna",
    tooltip="Luna Workbench",
    icon=Some(
      Icon::new(2, 2, Bytes::from_array(FixedArray::make(16, b'\xff')[:])),
    ),
    menu=[menu_item(101, "Show"), menu_separator(), menu_item(102, "Quit")],
  )
}

///|
test "protocol version is 10" {
  assert_eq(protocol_version, 10)
}

///|
test "set_tray shows the tray, an update replaces it, remove_tray hides it" {
  let host = MemoryHost::new(width=100, height=100)
  let rt = Runtime::new()
  let session = start_tray_app(host, rt)
  assert_true(host.tray() is None)
  assert_true(rt.set_tray(sample_tray()))
  assert_eq(session.flush(), Ok(true))
  assert_eq(host.tray(), Some(sample_tray()))
  assert_eq(host.tray_set_count(), 1)
  // An update replaces the whole spec.
  let next = TraySpec::new("Luna 2", menu=[menu_item(7, "Only")])
  assert_true(rt.set_tray(next))
  assert_eq(session.flush(), Ok(true))
  assert_eq(host.tray(), Some(next))
  assert_eq(host.tray_set_count(), 2)
  rt.remove_tray()
  assert_eq(session.flush(), Ok(true))
  assert_true(host.tray() is None)
  assert_eq(host.tray_remove_count(), 1)
  // Removing again is accepted and does nothing.
  rt.remove_tray()
  assert_eq(session.flush(), Ok(true))
  assert_eq(host.tray_remove_count(), 1)
}

///|
test "set_tray rejects invalid specs without queueing" {
  let host = MemoryHost::new(width=100, height=100)
  let rt = Runtime::new()
  let session = start_tray_app(host, rt)
  assert_false(rt.set_tray(TraySpec::new("a\u{0}b")))
  assert_false(rt.set_tray(TraySpec::new("ok", tooltip="line\nbreak")))
  assert_false(
    rt.set_tray(TraySpec::new("ok", icon=Some(Icon::new(2, 2, b"\x00\x01")))),
  )
  assert_false(
    rt.set_tray(TraySpec::new("ok", icon=Some(Icon::new(0, 0, b"")))),
  )
  assert_false(
    rt.set_tray(
      TraySpec::new("ok", menu=[menu_item(1, "a"), menu_item(1, "b")]),
    ),
  )
  assert_false(rt.set_tray(TraySpec::new("ok", menu=[menu_item(1, "")])))
  assert_eq(rt.reactive_errors().length(), 6)
  ignore(session.flush())
  assert_true(host.tray() is None)
  // The host itself refuses a spec that bypassed the core.
  assert_false(Host::apply(host, [SetTray(TraySpec::new("a\u{0}b"))]))
  assert_true(host.tray() is None)
}

///|
test "notify queues Notify and the host records title and body" {
  let host = MemoryHost::new(width=100, height=100)
  let rt = Runtime::new()
  let session = start_tray_app(host, rt)
  assert_true(rt.notify("Done", "Exported 3 files\nsecond line"))
  assert_true(rt.notify("Only title", ""))
  assert_false(rt.notify("", "no title"))
  assert_false(rt.notify("bad\u{0}", "x"))
  assert_false(rt.notify("t", "b\u{7}"))
  assert_eq(session.flush(), Ok(true))
  assert_eq(host.notifications(), [
    ("Done", "Exported 3 files\nsecond line"),
    ("Only title", ""),
  ])
  assert_eq(rt.reactive_errors().length(), 3)
  assert_false(Host::apply(host, [Notify("", "x")]))
}

///|
test "tray click reaches on_tray_activate and on_event; menu choice is MenuSelected" {
  let host = MemoryHost::new(width=100, height=100)
  let rt = Runtime::new()
  let hits : Array[String] = []
  rt.on_tray_activate(fn() { hits.push("tray") })
  let session = start_tray_app(host, rt)
  // No tray yet: a click and a menu choice are dropped like a real host's.
  host.click_tray()
  host.choose_tray_item(101)
  ignore(session.pump())
  assert_eq(hits, [])
  assert_true(rt.set_tray(sample_tray()))
  assert_eq(session.flush(), Ok(true))
  host.click_tray()
  host.choose_tray_item(102)
  host.choose_tray_item(999)
  host.choose_tray_item(0)
  ignore(session.pump())
  assert_eq(hits, ["tray"])
  ignore(session.pump())
  assert_eq(hits, ["tray"])
  assert_eq(format_event(TrayActivated), "tray-activated")
  assert_eq(format_patch(RemoveTray), "remove-tray")
  assert_eq(
    format_patch(Notify("a", "b\"c")),
    "notify title=\"a\" body=\"b\\\"c\"",
  )
}

///|
struct TrayCount {
  runtime : Runtime
  events : Array[String]
}

///|
impl App for TrayCount with fn runtime(self) {
  self.runtime
}

///|
impl App for TrayCount with fn view(_self) {
  column(1, [label(2, "t")])
}

///|
impl App for TrayCount with fn on_event(self, event) {
  self.events.push(format_event(event))
}

///|
test "tray events are delivered to App::on_event in order" {
  let host = MemoryHost::new(width=100, height=100)
  let app : TrayCount = { runtime: Runtime::new(), events: [], }
  let session = match Session::start(host, app) {
    Ok(s) => s
    Err(_) => panic()
  }
  assert_true(app.runtime.set_tray(sample_tray()))
  assert_eq(session.flush(), Ok(true))
  host.click_tray()
  host.choose_tray_item(101)
  host.click_tray()
  assert_eq(session.pump(), Ok(true))
  assert_eq(session.pump(), Ok(true))
  assert_eq(session.pump(), Ok(true))
  assert_eq(app.events, [
    "tray-activated", "menu-selected id=101", "tray-activated",
  ])
}

///|
test "a disabled tray menu item cannot be chosen" {
  let host = MemoryHost::new(width=100, height=100)
  let app : TrayCount = { runtime: Runtime::new(), events: [], }
  let session = match Session::start(host, app) {
    Ok(s) => s
    Err(_) => panic()
  }
  assert_true(
    app.runtime.set_tray(
      TraySpec::new("x", menu=[
        menu_item(5, "Off", enabled=false),
        menu_item(6, "On"),
      ]),
    ),
  )
  assert_eq(session.flush(), Ok(true))
  host.choose_tray_item(5)
  host.choose_tray_item(6)
  assert_eq(session.pump(), Ok(true))
  assert_eq(app.events, ["menu-selected id=6"])
}
