///|
fn start() -> (@core.Session[@core.MemoryHost, WidgetsApp], @core.MemoryHost) {
  let host = @core.MemoryHost::new(width=520, height=640)
  let session = match @core.Session::start(host, WidgetsApp::new()) {
    Ok(s) => s
    Err(e) => abort("start failed: \{@core.describe_run_error(e)}")
  }
  (session, host)
}

///|
fn pump(session : @core.Session[@core.MemoryHost, WidgetsApp]) -> Unit {
  match session.pump() {
    Ok(_) => ()
    Err(e) => abort("pump failed: \{@core.describe_run_error(e)}")
  }
}

///|
fn last_batch(host : @core.MemoryHost) -> Array[String] {
  host.batches[host.batches.length() - 1].map(fn(p) { @core.format_patch(p) })
}

///|
fn text(host : @core.MemoryHost, id : Int32) -> String {
  host.text_of(id).unwrap()
}

///|
fn row_ids(host : @core.MemoryHost) -> Array[Int32] {
  host.children_of(id_list).unwrap()
}

///|
test "the gallery mounts every widget and decodes its images" {
  let (session, host) = start()
  pump(session)
  assert_eq(host.image_of(id_img_png), Some(@core.Encoded(sample_png)))
  assert_eq(host.image_of(id_img_rgba), Some(card_rgba()))
  assert_eq(host.fit_of(id_img_rgba), Some(@core.Fill))
  assert_eq(host.fit_of(id_img_jpeg), Some(@core.Cover))
  assert_eq(host.options_of(id_theme_select), Some(["Light", "Dark", "System"]))
  assert_eq(host.selected_of(id_theme_select), Some(0))
  assert_eq(host.slider_of(id_volume), Some((40.0, 0.0, 100.0, 5.0)))
  assert_eq(host.progress_of(id_volume_bar), Some((0.4, false)))
  assert_eq(host.progress_of(id_busy_bar), Some((0.0, false)))
  assert_eq(host.context_menu_of(id_menu_target).unwrap().length(), 4)
  // the host reported what it decoded; the app turned that into text
  assert_eq(text(host, id_png_note), "png: 16x8")
  assert_eq(text(host, id_jpeg_note), "jpeg: 32x16")
  assert_eq(text(host, id_bad_note), "corrupt: rejected")
  // an image with no size of its own is as big as its pixels
  let f = host.frame_of(id_img_natural).unwrap()
  assert_eq((f.width, f.height), (16, 8))
  assert_eq(text(host, id_order_note), "Order: alpha,beta,gamma,delta")
  assert_eq(row_ids(host).length(), 4)
}

///|
test "the select, the slider and the progress bars follow the user without echo" {
  let (session, host) = start()
  pump(session)
  host.pick_option(id_theme_select, 2)
  pump(session)
  assert_eq(text(host, id_theme_note), "Theme: System")
  assert_eq(host.selected_of(id_theme_select), Some(2))
  assert_eq(last_batch(host), [
    "set-text id=\{id_theme_note} text=\"Theme: System\"",
  ])
  host.slide_to(id_volume, 62.0)
  pump(session)
  // the slider snaps to its step of 5, the bar and the text follow
  assert_eq(host.slider_of(id_volume), Some((60.0, 0.0, 100.0, 5.0)))
  assert_eq(text(host, id_volume_note), "Volume: 60")
  assert_eq(host.progress_of(id_volume_bar), Some((0.6, false)))
  let batch = last_batch(host)
  assert_false(batch.any(fn(l) { l.has_prefix("set-value") }))
  // the menu item that resets the volume goes the other way
  host.push_event(@core.MenuSelected(id_menu_reset))
  pump(session)
  assert_eq(host.slider_of(id_volume), Some((40.0, 0.0, 100.0, 5.0)))
  // the busy checkbox turns the second bar indeterminate
  host.toggle(id_busy_box)
  pump(session)
  assert_eq(host.progress_of(id_busy_bar), Some((0.0, true)))
  assert_eq(last_batch(host), [
    "set-progress id=\{id_busy_bar} value=0 indeterminate=true",
  ])
}

///|
test "the context menu and the shortcuts reach the app" {
  let (session, host) = start()
  pump(session)
  host.choose_context_item(id_menu_target, id_ctx_copy)
  pump(session)
  assert_eq(text(host, id_menu_note), "menu: copy")
  host.choose_context_item(id_menu_target, id_ctx_off) // disabled: not delivered
  host.choose_context_item(id_menu_target, id_ctx_paste)
  pump(session)
  assert_eq(text(host, id_menu_note), "menu: paste")
  host.press_key("s", @core.mod_ctrl | @core.mod_primary)
  host.press_key("s", @core.mod_meta | @core.mod_primary) // Cmd+S on macOS
  pump(session)
  assert_eq(text(host, id_save_note), "Saved 2 times (Mod+S, undo Mod+Shift+Z)")
  host.press_key("z", @core.mod_ctrl | @core.mod_primary | @core.mod_shift)
  pump(session)
  assert_eq(text(host, id_save_note), "Saved 0 times (Mod+S, undo Mod+Shift+Z)")
  // the plain key handler keeps working next to the shortcuts
  host.press_key("Escape", 0)
  pump(session)
  assert_eq(text(host, id_menu_note), "menu: escape")
}

///|
test "reordering the keyed list moves the rows and creates or removes none" {
  let (session, host) = start()
  pump(session)
  let before = row_ids(host)
  let serials = before.map(fn(id) { host.serial_of(id).unwrap() })
  let inputs = before.map(fn(id) { host.children_of(id).unwrap()[0] })
  let input_serials = inputs.map(fn(id) { host.serial_of(id).unwrap() })
  host.push_event(@core.Pressed(id_reverse_button))
  pump(session)
  let batch = host.batches[host.batches.length() - 1]
  assert_false(
    batch.any(fn(p) { p is (@core.Create(_, _, _, _, _) | @core.Remove(_)) }),
  )
  assert_true(batch.any(fn(p) { p is @core.Move(_, _, _) }))
  assert_eq(row_ids(host), [before[3], before[2], before[1], before[0]])
  assert_eq(text(host, id_order_note), "Order: delta,gamma,beta,alpha")
  for i, id in before {
    assert_eq(host.serial_of(id), Some(serials[i]))
    assert_eq(host.serial_of(inputs[i]), Some(input_serials[i]))
  }
  host.push_event(@core.Pressed(id_rotate_button))
  pump(session)
  assert_eq(text(host, id_order_note), "Order: gamma,beta,alpha,delta")
  assert_eq(row_ids(host), [before[2], before[1], before[0], before[3]])
  for i, id in before {
    assert_eq(host.serial_of(id), Some(serials[i]))
  }
  // each row still shows its own name
  let names = row_ids(host).map(fn(id) {
    text(host, host.children_of(id).unwrap()[1])
  })
  assert_eq(names, ["gamma", "beta", "alpha", "delta"])
}

///|
test "toggling the fit only sends the fit" {
  let (session, host) = start()
  pump(session)
  host.push_event(@core.Pressed(id_fit_button))
  pump(session)
  let batch = last_batch(host)
  assert_true(batch.contains("set-image-fit id=\{id_img_jpeg} fit=contain"))
  assert_false(batch.any(fn(l) { l.has_prefix("set-image id=") }))
  assert_eq(host.fit_of(id_img_jpeg), Some(@core.Contain))
}
