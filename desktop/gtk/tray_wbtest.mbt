///|
/// Protocol v9 on the GTK backend: the GtkStatusIcon tray and `notify-send`
/// notifications. Under Xvfb there is no tray manager, so the icon is never
/// embedded; the object, its menu and its signals still exist, which is what
/// is checked (`luna_gtk_test_tray`). `LUNA_DISABLE_NOTIFY=1` records a
/// notification without launching `notify-send`.
extern "C" fn tr_probe(what : Int32, k : Int32) -> Int32 = "luna_gtk_test_tray"

///|
#borrow(text)
extern "C" fn tr_title_is(text : Bytes, len : Int32) -> Int32 = "luna_gtk_test_tray_title_is"

///|
#borrow(text)
extern "C" fn tr_last_notify_is(text : Bytes, len : Int32) -> Int32 = "luna_gtk_test_last_notify_is"

///|
#borrow(name, value)
extern "C" fn tr_setenv(
  name : Bytes,
  value : Bytes,
  overwrite : Int32,
) -> Int32 = "setenv"

///|
fn tr_settle() -> Unit {
  for _ in 0..<12 {
    ignore(host_poll(5))
    while host_try_next() >= 0 {

    }
  }
}

///|
fn tr_drain(host : @common.NativeHost[GtkShim]) -> Array[@core.Event] {
  let out = []
  while true {
    match host.try_next_typed_event() {
      Some(e) => out.push(e)
      None => break
    }
  }
  out
}

///|
fn tr_spec(items : Array[@core.MenuItem], icon? : @core.Icon) -> @core.TraySpec {
  @core.TraySpec::new("Luna", tooltip="Luna tray", icon~, menu=items)
}

///|
test "GTK SetTray shows, updates and removes the tray; clicks and menu items become events" {
  ignore(
    tr_setenv(
      @utf8.encode("LUNA_DISABLE_NOTIFY\u{0}"),
      @utf8.encode("1\u{0}"),
      1,
    ),
  )
  let host = open_host().unwrap()
  defer {
    host.close()
    tr_settle()
  }
  assert_eq(tr_probe(0, 0), 0)
  let items = [
    @core.menu_item(11, "Show"),
    @core.menu_separator(),
    @core.menu_item(12, "Quit"),
  ]
  assert_true(host.apply([SetTray(tr_spec(items))]))
  // Shown, with the title, the menu (two selectable items) and no custom icon.
  assert_eq(tr_probe(0, 0), 1)
  assert_eq(tr_probe(1, 0), 2)
  assert_eq(tr_probe(4, 0), 0)
  let (b, n) = (@utf8.encode("Luna"), 4)
  assert_eq(tr_title_is(b, n), 1)
  // A click on the icon is TrayActivated; a menu entry is MenuSelected(id).
  assert_eq(tr_probe(3, 0), 0)
  assert_eq(tr_probe(2, 0), 0)
  assert_eq(tr_probe(2, 2), 0)
  assert_eq(tr_probe(2, 9), -1)
  assert_eq(tr_drain(host), [TrayActivated, MenuSelected(11), MenuSelected(12)])
  // An update replaces the title and the menu and keeps one icon.
  assert_true(
    host.apply([
      SetTray(@core.TraySpec::new("Second", menu=[@core.menu_item(21, "Only")])),
    ]),
  )
  assert_eq(tr_probe(1, 0), 1)
  assert_eq(tr_title_is(@utf8.encode("Second"), 6), 1)
  assert_eq(tr_probe(2, 0), 0)
  assert_eq(tr_drain(host), [MenuSelected(21)])
  // A custom RGBA icon, then back to the generic one.
  let px = Bytes::from_array(FixedArray::make(4 * 4 * 4, b'\x80')[:])
  assert_true(
    host.apply([SetTray(tr_spec(items, icon=@core.Icon::new(4, 4, px)))]),
  )
  assert_eq(tr_probe(4, 0), 1)
  assert_true(host.apply([SetTray(tr_spec(items))]))
  assert_eq(tr_probe(4, 0), 0)
  // Remove, and a second remove is fine.
  assert_true(host.apply([RemoveTray]))
  assert_eq(tr_probe(0, 0), 0)
  assert_true(host.apply([RemoveTray]))
  assert_eq(tr_probe(3, 0), -1)
  // Re-created after a removal.
  assert_true(host.apply([SetTray(tr_spec(items))]))
  assert_eq(tr_probe(0, 0), 1)
}

///|
test "GTK Notify records the notification and spawns nothing under LUNA_DISABLE_NOTIFY" {
  ignore(
    tr_setenv(
      @utf8.encode("LUNA_DISABLE_NOTIFY\u{0}"),
      @utf8.encode("1\u{0}"),
      1,
    ),
  )
  let host = open_host().unwrap()
  defer {
    host.close()
    tr_settle()
  }
  let before = tr_probe(5, 0)
  let spawned = tr_probe(6, 0)
  assert_true(host.apply([Notify("Build done", "3 files\nexported")]))
  assert_eq(tr_probe(5, 0), before + 1)
  assert_eq(tr_probe(6, 0), spawned)
  let (b, n) = (@utf8.encode("Build done\n3 files\nexported"), 27)
  assert_eq(tr_last_notify_is(b, n), 1)
  // An empty title is refused by the adapter's shim.
  assert_false(host.apply([Notify("", "x")]))
  assert_eq(tr_probe(5, 0), before + 1)
}

///|
test "GTK close removes the tray and a stale TrayActivated is not left behind" {
  ignore(
    tr_setenv(
      @utf8.encode("LUNA_DISABLE_NOTIFY\u{0}"),
      @utf8.encode("1\u{0}"),
      1,
    ),
  )
  let host = open_host().unwrap()
  assert_true(host.apply([SetTray(tr_spec([@core.menu_item(1, "x")]))]))
  assert_eq(tr_probe(0, 0), 1)
  host.close()
  tr_settle()
  assert_eq(tr_probe(0, 0), 0)
  assert_eq(tr_probe(8, 0), 0)
  // A host opened afterwards starts without a tray.
  let h2 = open_host().unwrap()
  assert_eq(tr_probe(0, 0), 0)
  h2.close()
  tr_settle()
}
