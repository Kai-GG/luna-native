///|
test "the async app mounts the expected tree" {
  let host = @core.MemoryHost::new()
  assert_eq(@core.run(host, AsyncApp::new()), Ok(()))
  assert_eq(
    host.dump(),
    "column#1\n  label#2 \"Async I/O: the window never freezes\"\n  label#3 \"Timer ticks: 0\"\n  label#4 \"File: waiting...\"\n  label#5 \"HTTP (loopback): waiting...\"\n  button#6 \"Click me while it loads\"\n  label#7 \"Clicks: 0\"\n  label#8 \"Status: starting\"\n  label#9 \"Lookup: idle\"\n",
  )
}

///|
test "task results become one commit per turn, events stay live" {
  let host = @core.MemoryHost::new()
  let app = AsyncApp::new()
  let session = match @core.Session::start(host, app) {
    Ok(s) => s
    Err(_) => panic()
  }
  // Three "tasks" report between host events, as async tasks would.
  app.set_ticks(1)
  app.set_file(expected_file_text)
  app.set_status("loading")
  assert_eq(session.pump(), Ok(true))
  assert_eq(host.batches.length(), 2)
  assert_eq(host.text_of(id_ticks), Some("Timer ticks: 1"))
  assert_eq(host.text_of(id_file), Some("File: \{expected_file_text}"))
  // A click arrives while more results are pending: both are applied.
  host.push_event(Pressed(id_button))
  app.set_http(expected_http_text)
  app.set_ticks(3)
  assert_eq(session.pump(), Ok(true))
  assert_eq(app.clicks(), 1)
  assert_eq(host.text_of(id_clicks), Some("Clicks: 1"))
  assert_eq(
    host.text_of(id_http),
    Some("HTTP (loopback): \{expected_http_text}"),
  )
  assert_true(app.selftest_passed())
  assert_eq(
    app.report(),
    "luna-async: ticks=3 clicks=1 file=[hello from an async file] http=[hello over loopback HTTP]",
  )
}

///|
test "quit from a task ends the session" {
  let host = @core.MemoryHost::new()
  let app = AsyncApp::new()
  let session = match @core.Session::start(host, app) {
    Ok(s) => s
    Err(_) => panic()
  }
  app.quit()
  assert_eq(session.pump(), Ok(false))
  assert_true(host.is_closed())
  assert_false(app.selftest_passed())
}

///|
test "each task result patches one label and never evaluates the view again" {
  let host = @core.MemoryHost::new()
  let app = AsyncApp::new()
  let session = match @core.Session::start(host, app) {
    Ok(s) => s
    Err(_) => panic()
  }
  app.set_ticks(1)
  assert_eq(session.pump(), Ok(true))
  assert_eq(host.batches.length(), 2)
  assert_eq(host.batches[1], [SetText(id_ticks, "Timer ticks: 1")])
  let stats = session.stats()
  assert_eq(stats.view_evals, 1)
  assert_eq(stats.full_commits, 0)
  assert_eq(stats.binding_commits, 1)
}
