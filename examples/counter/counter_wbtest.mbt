///|
test "the sample app mounts the expected tree" {
  let host = @core.MemoryHost::new()
  assert_eq(@core.run(host, CounterApp::new()), Ok(()))
  assert_eq(
    host.dump(),
    "column#1\n  label#2 \"Count: 0\"\n  row#6\n    button#3 \"Increment\"\n    button#7 \"Reset\"\n  input#4\n  label#5 \"Type your name\"\n  scroll#8\n    checkbox#9 \"Shout\"\n    toggle#10 \"Lock counter\"\n    textarea#11\n    label#12 \"Notes length: 0\"\n    label#13 \"Ctrl/Cmd+R resets, Esc jumps to the name field, Tab moves focus.\"\n    checkbox#14 \"Confirm close\"\n    label#15 \"Theme: light\"\n    column#16\n      button#17 \"Inspector\"\n      button#18 \"Clipboard\"\n      button#19 \"Alert\"\n",
  )
}

///|
test "the same app handles buttons, typing and resizing" {
  let host = @core.MemoryHost::new(width=300, height=200)
  host.push_event(Pressed(id_increment))
  host.push_event(Pressed(id_increment))
  host.type_text(id_name, "Luna")
  host.push_resize(400, 300)
  host.push_event(Pressed(id_reset))
  host.push_event(Pressed(id_reset)) // already 0: no commit
  let app = CounterApp::new()
  assert_eq(@core.run(host, app), Ok(()))
  assert_eq(host.text_of(id_count), Some("Count: 0"))
  assert_eq(host.text_of(id_name), Some("Luna"))
  assert_eq(host.text_of(id_greeting), Some("Hello, Luna!"))
  // mount + 2 increments + typing + reset; resize is placement only.
  assert_eq(host.batches.length(), 5)
  assert_eq(host.batches[1], [SetText(id_count, "Count: 1")])
  assert_eq(host.batches[3], [SetText(id_greeting, "Hello, Luna!")])
  assert_eq(app.count.get(), 0)
  // 400 wide, 12 padding, 8 gap: the title label is 16 tall, the button row
  // starts at 12 + 16 + 8; the buttons keep their measured widths (96, 64)
  // and share the remaining 208 pixels equally.
  assert_eq(
    host.frame_of(id_increment),
    Some(@core.Frame::new(3, 12, 36, 200, 28)),
  )
  assert_eq(
    host.frame_of(id_reset),
    Some(@core.Frame::new(7, 220, 36, 168, 28)),
  )
}

///|
test "unicode text, including non-BMP, round-trips" {
  let host = @core.MemoryHost::new()
  host.type_text(id_name, "月 \u{1F319}")
  assert_eq(@core.run(host, CounterApp::new()), Ok(()))
  assert_eq(host.text_of(id_greeting), Some("Hello, 月 \u{1F319}!"))
}

///|
test "clearing the input restores the prompt" {
  let host = @core.MemoryHost::new()
  host.type_text(id_name, "a")
  host.type_text(id_name, "")
  assert_eq(@core.run(host, CounterApp::new()), Ok(()))
  assert_eq(host.text_of(id_greeting), Some("Type your name"))
}

///|
test "checkbox, toggle, notes and shortcuts drive the sample" {
  let host = @core.MemoryHost::new(width=360, height=240)
  host.type_text(id_name, "luna")
  host.toggle(id_shout)
  host.toggle(id_lock)
  host.type_text(id_notes, "a\nb")
  host.push_event(Pressed(id_increment))
  host.press_key("r", @core.mod_primary)
  host.press_key("Escape", 0)
  let app = CounterApp::new()
  assert_eq(@core.run(host, app), Ok(()))
  assert_eq(host.text_of(id_greeting), Some("HELLO, LUNA!"))
  assert_eq(host.checked_of(id_shout), Some(true))
  assert_eq(host.enabled_of(id_increment), Some(false))
  assert_eq(host.text_of(id_notes_length), Some("Notes length: 3"))
  assert_eq(host.focused_id(), id_name)
}

///|
test "the scroll area keeps the top of the sample at its natural size" {
  let host = @core.MemoryHost::new(width=360, height=240)
  assert_eq(@core.run(host, CounterApp::new()), Ok(()))
  // The scroll area takes what is left and its content overflows it.
  match host.frame_of(8) {
    Some(f) => {
      assert_true(f.height < f.content_height)
      assert_eq(f.y + f.height, 240 - 12)
    }
    None => fail("scroll frame missing")
  }
  match host.frame_of(id_increment) {
    Some(f) => assert_eq(f.height, 28)
    None => fail("button frame missing")
  }
  // Action bar id=16 is a 3-column CSS Grid (1fr 1fr 1fr, gap 6) inside scroll#8 (336 wide).
  match (
    host.frame_of(id_inspector),
    host.frame_of(id_clipboard),
    host.frame_of(id_alert),
  ) {
    (Some(f1), Some(f2), Some(f3)) => {
      assert_eq(f1.y, f2.y)
      assert_eq(f2.y, f3.y)
      assert_eq(f1.width, 108)
      assert_eq(f2.width, 108)
      assert_eq(f3.width, 108)
      assert_eq(f2.x, f1.x + f1.width + 6)
      assert_eq(f3.x, f2.x + f2.width + 6)
    }
    _ => fail("grid action buttons missing")
  }
}

///|
test "sample app exercises menus, clipboard, dialogs, secondary window and close guard" {
  let host = @core.MemoryHost::new(width=360, height=240)
  host.set_theme(Dark)
  host.type_text(id_name, "Luna")
  host.push_event(MenuSelected(id_menu_clipboard))
  host.push_event(MenuSelected(id_menu_inspector))
  host.push_event(Pressed(id_sub_increment))
  host.push_event(Pressed(id_sub_rename))
  host.push_event(CloseRequested(1))
  host.push_dialog_reply(true, "")
  host.push_event(MenuSelected(id_menu_alert))
  host.toggle(id_guard_close)
  host.push_event(CloseRequested(0))
  host.push_event(CloseRequested(0))
  let app = CounterApp::new()
  assert_eq(@core.run(host, app), Ok(()))
  assert_eq(app.count.get(), 1)
  assert_eq(host.title_of(0), Some("Luna Native - Active"))
  assert_eq(host.clipboard_text(), "Hello, Luna!")
  assert_eq(host.text_of(id_status), Some("Close cancelled"))
  assert_eq(host.window_count(), 1)
  assert_true(host.is_closed())
}

///|
test "state changes patch the bound nodes without re-evaluating the view" {
  let host = @core.MemoryHost::new(width=300, height=200)
  let app = CounterApp::new()
  let session = match @core.Session::start(host, app) {
    Ok(s) => s
    Err(_) => panic()
  }
  host.push_event(Pressed(id_increment))
  host.type_text(id_name, "Luna")
  host.push_event(Toggled(id_lock, true))
  host.push_event(Toggled(id_shout, true))
  assert_eq(session.pump(), Ok(true))
  assert_eq(host.text_of(id_count), Some("Count: 1"))
  assert_eq(host.text_of(id_greeting), Some("HELLO, LUNA!"))
  assert_eq(host.enabled_of(id_increment), Some(false))
  // Every one of those events was a targeted binding commit.
  let stats = session.stats()
  assert_eq(stats.view_evals, 1)
  assert_eq(stats.full_commits, 0)
  assert_true(stats.binding_commits >= 3)
  assert_eq(host.batches[1], [SetText(id_count, "Count: 1")])
  // Opening the Inspector changes the window set: that is the one thing the
  // (tracked) view still decides, and it then shows the bound count.
  host.push_event(Pressed(id_inspector))
  assert_eq(session.pump(), Ok(true))
  assert_eq(session.stats().view_evals, 2)
  assert_eq(
    host.text_of(id_sub_info),
    Some("Inspector count: 1 (light)"),
  )
  host.push_event(Pressed(id_sub_increment))
  assert_eq(session.pump(), Ok(true))
  assert_eq(host.text_of(id_sub_info), Some("Inspector count: 2 (light)"))
  assert_eq(host.text_of(id_count), Some("Count: 2"))
  assert_eq(session.stats().view_evals, 2)
}
