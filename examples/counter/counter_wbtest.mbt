///|
test "the sample app mounts the expected tree" {
  let host = @core.MemoryHost::new()
  assert_eq(@core.run(host, CounterApp::new()), Ok(()))
  assert_eq(
    host.dump(),
    "column#1\n  label#2 \"Count: 0\"\n  row#6\n    button#3 \"Increment\"\n    button#7 \"Reset\"\n  input#4\n  label#5 \"Type your name\"\n",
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
