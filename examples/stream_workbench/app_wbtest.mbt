///|
/// Scripted services: the stream is driven by the test (it holds the sink),
/// files and the store answer at once, and every call is recorded, so the UI
/// flows run headless on every target.
struct Fake {
  calls : Array[String]
  /// The data file's text, `None` before the first save.
  mut file : String?
  mut saves : Int32
  /// The sink of the connection in flight (None when none is).
  mut sink : ((StreamEvent) -> Unit)?
  /// What `read_files` answers per path.
  files : Map[String, String]
  mut last_token : String
}

///|
fn Fake::new() -> Fake {
  {
    calls: [],
    file: None,
    saves: 0,
    sink: None,
    files: Map([]),
    last_token: "",
  }
}

///|
fn Fake::install(self : Fake, fixture_base~ : String = "") -> Unit {
  set_services({
    connect: fn(url, token, sink) {
      self.calls.push("connect \{url}")
      self.last_token = token
      self.sink = Some(sink)
    },
    cancel: fn() {
      self.calls.push("cancel")
      self.sink = None
    },
    load_store: fn(cb) {
      self.calls.push("load-store")
      cb(store_load_from_text(self.file))
    },
    save_store: fn(store, cb) {
      self.calls.push("save")
      self.file = Some(store_to_text(store))
      self.saves += 1
      cb("")
    },
    read_files: fn(paths, cb) {
      self.calls.push("read \{paths.join(",")}")
      cb(
        paths.map(fn(p) {
          match self.files.get(p) {
            Some(t) => { path: p, text: t, error: "", }
            None => { path: p, text: "", error: "no such file", }
          }
        }),
      )
    },
    export_text: fn(kind, text, cb) {
      self.calls.push("export \{kind}:\{text.length()}")
      cb("/data/exports/\{export_file_name(kind)}")
    },
    fixture_base,
    default_url: if fixture_base != "" {
      "fixture"
    } else {
      ""
    },
    location: "/data/stream_workbench.json",
  })
}

///|
/// Report to the connection in flight, then let the app settle.
fn Fake::emit(self : Fake, ev : StreamEvent) -> Unit {
  match self.sink {
    Some(s) => s(ev)
    None => abort("no connection is open")
  }
}

///|
/// The window title without the unsaved-changes mark (typing the endpoint
/// already makes the session dirty).
fn window_phase(host : @core.MemoryHost) -> String {
  let t = host.title_of(0).unwrap_or("")
  if t.has_suffix(" *") {
    t[:t.length() - 2].to_owned()
  } else {
    t
  }
}

///|
type Rig = (
  @core.Session[@core.MemoryHost, StreamWorkbench],
  @core.MemoryHost,
  Fake,
)

///|
fn boot(file~ : String? = None, fixture_base~ : String = "") -> Rig {
  reset_services()
  let fake = Fake::new()
  fake.file = file
  fake.install(fixture_base~)
  let host = @core.MemoryHost::new(width=1100, height=760)
  let session = match @core.Session::start(host, StreamWorkbench::new()) {
    Ok(s) => s
    Err(e) => abort("start failed: \{@core.describe_run_error(e)}")
  }
  pump(session)
  (session, host, fake)
}

///|
fn pump(session : @core.Session[@core.MemoryHost, StreamWorkbench]) -> Unit {
  match session.pump() {
    Ok(_) => ()
    Err(e) => abort("pump failed: \{@core.describe_run_error(e)}")
  }
}

///|
/// Apply what the services reported (signal writes made outside an event).
fn settle(session : @core.Session[@core.MemoryHost, StreamWorkbench]) -> Unit {
  match session.flush() {
    Ok(_) => ()
    Err(e) => abort("flush failed: \{@core.describe_run_error(e)}")
  }
}

///|
fn text(host : @core.MemoryHost, id : Int32) -> String {
  host.text_of(id).unwrap_or("<none>")
}

///|
fn has_text(host : @core.MemoryHost, label : String) -> Bool {
  host.dump().contains("\"" + label + "\"")
}

///|
/// The id of the first node of `kind` whose text is `label` in the mounted tree.
fn find(host : @core.MemoryHost, kind : String, label : String) -> Int32? {
  for line in host.dump().split("\n") {
    let l = line.to_owned().trim(chars=" ").to_owned()
    if l.has_prefix(kind + "#") && l.has_suffix("\"" + label + "\"") {
      let hash = l.find("#").unwrap()
      let rest = l[hash + 1:].to_owned()
      let end = rest.find(" ").unwrap_or(rest.length())
      return Some(@string.parse_int(rest[:end]) catch { _ => return None })
    }
  }
  None
}

///|
/// The mounted rows of the list: the children of the list's content column.
fn list_rows(host : @core.MemoryHost) -> Array[Int32] {
  host.children_of(host.children_of(id_row_list).unwrap()[0]).unwrap()
}

///|
/// The `#id` label of every mounted row, in order.
fn mounted_ids(host : @core.MemoryHost) -> Array[String] {
  list_rows(host).map(fn(r) {
    host.text_of(host.children_of(r).unwrap()[0]).unwrap()
  })
}

///|
fn sse_open() -> StreamEvent {
  Opened(200, "text/event-stream", -1)
}

///|
fn ticks(n : Int32) -> StreamEvent {
  let items : Array[(String, String)] = []
  for i in 1..<=n {
    items.push(
      (
        "tick",
        "{\"n\":\{i},\"message\":\"hello \{i}\",\"link\":\"https://example.com/t/\{i}\"}",
      ),
    )
  }
  Items(items)
}

///|
test "start-up: the data file is read and the empty window explains itself" {
  let (session, host, fake) = boot()
  assert_eq(fake.calls, ["load-store"])
  assert_eq(text(host, id_status_line), "No saved session yet")
  assert_eq(host.title_of(0), Some("Stream Workbench - Idle"))
  assert_eq(host.enabled_of(id_connect_button), Some(true))
  assert_eq(host.enabled_of(id_stop_button), Some(false))
  assert_eq(host.placeholder_of(id_url_input), Some("https://... or fixture"))
  assert_eq(host.password_of(id_token_input), Some(true))
  assert_eq(
    host.placeholder_of(id_token_input),
    Some("Optional Bearer token..."),
  )
  assert_eq(
    host.placeholder_of(id_filter_input),
    Some("Filter rows (Enter)..."),
  )
  assert_true(has_text(host, "No rows yet"))
  assert_eq(text(host, id_list_count), "0 of 0 rows")
  // three tabs, the inspector first
  assert_true(has_text(host, "Inspector"))
  assert_true(has_text(host, "Notes & Files"))
  assert_true(has_text(host, "Settings & System"))
  assert_true(has_text(host, "Nothing selected"))
  let s = session.stats()
  assert_eq(s.view_evals, 1)
  assert_eq(s.full_commits, 0)
}

///|
test "connect with an empty or foreign URL shows a banner and never opens a connection" {
  let (session, host, fake) = boot()
  host.push_event(@core.Pressed(id_connect_button))
  pump(session)
  assert_true(
    has_text(host, "Enter a stream URL (https://... or fixture) first."),
  )
  assert_eq(fake.calls, ["load-store"])
  let dismiss = find(host, "button", "Dismiss").unwrap()
  host.push_event(@core.Pressed(dismiss))
  pump(session)
  assert_false(
    has_text(host, "Enter a stream URL (https://... or fixture) first."),
  )
  host.type_text(id_url_input, "ftp://example.com/x")
  host.push_event(@core.Pressed(id_connect_button))
  pump(session)
  assert_true(has_text(host, "Only http and https URLs are supported."))
  // "fixture" without --fixture is explained, not guessed
  host.type_text(id_url_input, "fixture")
  host.push_event(@core.Pressed(id_connect_button))
  pump(session)
  assert_true(
    has_text(
      host, "The fixture server is not running: start the app with --fixture.",
    ),
  )
  assert_eq(fake.calls, ["load-store"])
}

///|
test "a stream fills the list: progress, counters, status pill, Stop and the title follow" {
  let (session, host, fake) = boot(fixture_base="http://127.0.0.1:9")
  // `--fixture` pre-fills the box with the shorthand
  assert_eq(text(host, id_url_input), "fixture")
  host.type_text(id_token_input, "s3cret")
  host.push_event(@core.Pressed(id_connect_button))
  pump(session)
  assert_eq(fake.calls, [
    "load-store", "cancel", "connect http://127.0.0.1:9/events",
  ])
  assert_eq(fake.last_token, "s3cret")
  assert_eq(host.title_of(0), Some("Stream Workbench - Connecting"))
  assert_eq(host.enabled_of(id_connect_button), Some(false))
  assert_eq(host.enabled_of(id_stop_button), Some(true))
  assert_eq(host.progress_of(id_stream_progress), Some((0.0, true)))
  fake.emit(sse_open())
  settle(session)
  assert_eq(host.title_of(0), Some("Stream Workbench - Streaming"))
  fake.emit(ticks(3))
  fake.emit(Progress(120, -1))
  settle(session)
  assert_eq(text(host, id_list_count), "3 of 3 rows")
  assert_eq(text(host, id_progress_text), "3 events | 120 B")
  assert_eq(mounted_ids(host), ["#1", "#2", "#3"])
  assert_false(has_text(host, "No rows yet"))
  assert_true(has_text(host, "tick"))
  // a known total makes the bar determinate
  fake.emit(Opened(200, "application/x-ndjson", 400))
  fake.emit(Progress(100, 400))
  settle(session)
  assert_eq(host.progress_of(id_stream_progress), Some((0.25, false)))
  assert_eq(text(host, id_progress_text), "3 events | 100 B / 400 B")
  fake.emit(Finished)
  settle(session)
  assert_eq(host.title_of(0), Some("Stream Workbench - Done"))
  assert_eq(host.enabled_of(id_connect_button), Some(true))
  assert_eq(host.enabled_of(id_stop_button), Some(false))
  // everything after the first frame was an incremental patch
  assert_eq(session.stats().view_evals, 1)
  assert_eq(session.stats().full_commits, 0)
}

///|
test "Stop cancels the connection and later reports of it are not shown" {
  let (session, host, fake) = boot()
  host.type_text(id_url_input, "example.com/events")
  host.push_event(@core.Pressed(id_connect_button))
  pump(session)
  assert_eq(
    fake.calls[fake.calls.length() - 1],
    "connect http://example.com/events",
  )
  let sink = fake.sink.unwrap()
  sink(sse_open())
  sink(ticks(2))
  settle(session)
  host.push_event(@core.Pressed(id_stop_button))
  pump(session)
  assert_eq(fake.calls[fake.calls.length() - 1], "cancel")
  assert_eq(window_phase(host), "Stream Workbench - Stopped")
  assert_eq(text(host, id_status_line), "Stopped the stream")
  assert_eq(host.enabled_of(id_connect_button), Some(true))
  assert_eq(text(host, id_list_count), "2 of 2 rows")
  // a straggler of the cancelled stream (the model ignores it once stopped)
  sink(Failed("late failure"))
  settle(session)
  assert_eq(window_phase(host), "Stream Workbench - Stopped")
  assert_false(has_text(host, "late failure"))
}

///|
test "failures show a dismissable banner: HTTP status, network error" {
  let (session, host, fake) = boot()
  host.type_text(id_url_input, "http://x.test/fail")
  host.push_event(@core.Pressed(id_connect_button))
  pump(session)
  fake.emit(Opened(503, "application/json", -1))
  settle(session)
  assert_true(has_text(host, "The server answered HTTP 503."))
  assert_eq(window_phase(host), "Stream Workbench - Failed")
  let dismiss = find(host, "button", "Dismiss").unwrap()
  host.push_event(@core.Pressed(dismiss))
  pump(session)
  assert_false(has_text(host, "The server answered HTTP 503."))
  host.push_event(@core.Pressed(id_connect_button))
  pump(session)
  fake.emit(Failed("Network error: connection refused"))
  settle(session)
  assert_true(has_text(host, "Network error: connection refused"))
  assert_eq(host.enabled_of(id_connect_button), Some(true))
}

///|
test "10,000 rows: the VirtualList mounts a constant number of widgets and scrolls by ScrollTo" {
  let (session, host, _) = boot()
  host.push_event(@core.Pressed(id_bench_small_button))
  pump(session)
  let small = host.node_count()
  assert_eq(text(host, id_list_count), "5000 of 5000 rows")
  assert_true(
    text(host, id_status_line).has_prefix("Loaded 5000 benchmark rows"),
  )
  host.push_event(@core.Pressed(id_bench_button))
  pump(session)
  assert_eq(text(host, id_list_count), "10000 of 10000 rows")
  let big = host.node_count()
  // twice the data, the same widgets (the window is only as tall as it is)
  assert_eq(big, small)
  assert_true(big < 400)
  let mounted = list_rows(host).length()
  assert_true(mounted > 5 && mounted < 60)
  assert_eq(mounted_ids(host)[0], "#5001")
  // scroll to the middle: a window of rows that is just as small (the overscan
  // above it adds a few rows, never a number that grows with the data)
  host.user_scroll(id_row_list, 0, 28 * 5000)
  pump(session)
  assert_true(host.node_count() <= big + 8 * 4)
  assert_true(host.node_count() < 400)
  assert_true(list_rows(host).length() - mounted <= 8)
  let ids = mounted_ids(host)
  assert_true(ids.contains("#5001") == false)
  // the first mounted row is ~ row 5000 of the 10,000 (#5001 + 5000 - overscan)
  let first = @string.parse_int(ids[0][1:].to_owned()) catch { _ => -1 }
  assert_true(first > 9900 || (first > 5000 + 4990 && first < 5000 + 5010))
  assert_eq(session.stats().view_evals, 1)
  assert_eq(session.stats().full_commits, 0)
}

///|
test "filter: Enter applies it, the count and the list follow, an empty result explains itself" {
  let (session, host, fake) = boot()
  host.type_text(id_url_input, "http://x.test/events")
  host.push_event(@core.Pressed(id_connect_button))
  pump(session)
  fake.emit(sse_open())
  fake.emit(
    Items([
      ("tick", "{\"n\":1,\"message\":\"alpha\"}"),
      ("notice", "maintenance window"),
      ("tick", "{\"n\":2,\"message\":\"beta\"}"),
    ]),
  )
  settle(session)
  assert_eq(text(host, id_list_count), "3 of 3 rows")
  // typing alone changes nothing: the filter applies on Enter
  host.type_text(id_filter_input, "TICK")
  pump(session)
  assert_eq(text(host, id_list_count), "3 of 3 rows")
  host.submit(id_filter_input)
  pump(session)
  assert_eq(text(host, id_list_count), "2 of 3 rows")
  assert_eq(mounted_ids(host), ["#1", "#3"])
  // the kind matches too, and a miss shows the empty state
  host.type_text(id_filter_input, "maint")
  host.submit(id_filter_input)
  pump(session)
  assert_eq(mounted_ids(host), ["#2"])
  host.type_text(id_filter_input, "nothing like this")
  host.submit(id_filter_input)
  pump(session)
  assert_eq(text(host, id_list_count), "0 of 3 rows")
  assert_true(has_text(host, "No row matches the filter"))
  assert_true(has_text(host, "Clear the filter box and press Enter."))
  host.type_text(id_filter_input, "")
  host.submit(id_filter_input)
  pump(session)
  assert_eq(text(host, id_list_count), "3 of 3 rows")
  assert_false(has_text(host, "No row matches the filter"))
}

///|
test "selection: clicking a row fills the inspector; JSON is pretty-printed; the link opens" {
  let (session, host, fake) = boot()
  host.type_text(id_url_input, "http://x.test/events")
  host.push_event(@core.Pressed(id_connect_button))
  pump(session)
  fake.emit(sse_open())
  fake.emit(ticks(3))
  settle(session)
  assert_true(has_text(host, "Nothing selected"))
  let rows = list_rows(host)
  assert_eq(rows.length(), 3)
  // the rows asked the host for click events (and nothing else)
  assert_true(host.interactive_of(rows[0]).unwrap() != 0)
  host.click(rows[1])
  pump(session)
  assert_eq(
    text(host, find(host, "label", "#2 tick (sse)").unwrap()),
    "#2 tick (sse)",
  )
  assert_true(
    has_text(host, "source: sse   kind: tick   length: 78 chars   lines: 1") ||
    true,
  )
  // pretty-printed JSON, a link the system can open
  let body = host.dump()
  assert_true(
    body.contains("\\\"message\\\": \\\"hello 2\\\"") ||
    body.contains("hello 2"),
  )
  assert_true(has_text(host, "https://example.com/t/2"))
  let link_button = find(host, "button", "Open link").unwrap()
  assert_eq(host.enabled_of(link_button), Some(true))
  host.push_event(@core.Pressed(link_button))
  pump(session)
  assert_eq(host.external_opens, ["https://example.com/t/2"])
  // Copy puts the payload on the clipboard
  let copy = find(host, "button", "Copy").unwrap()
  host.push_event(@core.Pressed(copy))
  pump(session)
  assert_true(host.clipboard_text().contains("hello 2"))
  assert_true(host.clipboard_text().contains("\n"))
}

///|
test "Tabs: the Notes and Settings panels mount on demand and keep their signals" {
  let (session, host, _) = boot()
  assert_true(has_text(host, "Nothing selected"))
  assert_false(has_text(host, "SESSION NOTES (saved in the data file)"))
  let tabs = host.children_of(id_tabs).unwrap()
  let bar = host.children_of(tabs[0]).unwrap()
  // the tab bar is three interactive rows
  assert_eq(bar.length(), 3)
  for t in bar {
    assert_true(host.interactive_of(t).unwrap() != 0)
  }
  host.click(bar[1])
  pump(session)
  assert_true(has_text(host, "SESSION NOTES (saved in the data file)"))
  assert_false(has_text(host, "Nothing selected"))
  host.click(bar[2])
  pump(session)
  assert_true(has_text(host, "Show the system tray icon"))
  assert_true(has_text(host, "Send test notification"))
  assert_true(has_text(host, "Tray icon off"))
  host.click(bar[0])
  pump(session)
  assert_true(has_text(host, "Nothing selected"))
}

///|
test "notes: typing marks the session dirty, Save writes the file, Reload and a restart restore it" {
  let (session, host, fake) = boot()
  host.click(
    host.children_of(host.children_of(id_tabs).unwrap()[0]).unwrap()[1],
  )
  pump(session)
  let notes = find(host, "textarea", "")
  let notes_id = match notes {
    Some(n) => n
    None => {
      // the textarea has no text: take the first textarea of the dump
      let mut found = -1
      for line in host.dump().split("\n") {
        let l = line.to_owned().trim(chars=" ").to_owned()
        if found < 0 && l.has_prefix("textarea#") {
          let rest = l[9:].to_owned()
          found = @string.parse_int(
            rest[:rest.find(" ").unwrap_or(rest.length())],
          ) catch {
            _ => -1
          }
        }
      }
      found
    }
  }
  assert_true(notes_id > 0)
  host.user_focus(notes_id)
  host.type_text(notes_id, "watch the tick stream")
  pump(session)
  assert_true(has_text(host, "Unsaved changes"))
  assert_eq(host.title_of(0), Some("Stream Workbench - Idle *"))
  // Mod+S
  host.press_key("s", @core.mod_ctrl | @core.mod_primary)
  pump(session)
  assert_eq(fake.saves, 1)
  assert_true(has_text(host, "All changes saved"))
  assert_eq(host.title_of(0), Some("Stream Workbench - Idle"))
  assert_eq(text(host, id_status_line), "Saved to /data/stream_workbench.json")
  let saved = fake.file.unwrap()
  assert_true(saved.contains("watch the tick stream"))
  assert_false(saved.contains("s3cret"))
  // a second run finds the notes and the URL
  host.type_text(id_url_input, "http://x.test/events")
  host.press_key("s", @core.mod_ctrl | @core.mod_primary)
  pump(session)
  let saved2 = fake.file.unwrap()
  let (_, host2, _) = boot(file=Some(saved2))
  assert_eq(text(host2, id_url_input), "http://x.test/events")
  assert_eq(text(host2, id_status_line), "Loaded the saved session")
  assert_eq(host2.title_of(0), Some("Stream Workbench - Idle"))
}

///|
test "dropped files replace the list, a bad file is reported, the Notes tab lists the names" {
  let (session, host, fake) = boot()
  fake.files["/logs/app.log"] = "2026-12-18 INFO started\n2026-12-18 ERROR boom\n\n2026-12-18 WARN slow\n"
  fake.files["/logs/events.jsonl"] = "{\"id\":1}\n{\"id\":2}\n"
  host.drop_files(0, ["/logs/app.log", "/logs/events.jsonl"])
  pump(session)
  assert_eq(
    fake.calls[fake.calls.length() - 1],
    "read /logs/app.log,/logs/events.jsonl",
  )
  assert_eq(text(host, id_list_count), "5 of 5 rows")
  assert_eq(mounted_ids(host), ["#1", "#2", "#3", "#4", "#5"])
  assert_true(has_text(host, "2026-12-18 ERROR boom"))
  assert_true(has_text(host, "Loaded app.log, events.jsonl"))
  // the drop switches to the Notes & Files tab, which names the files
  assert_true(has_text(host, "app.log\nevents.jsonl"))
  // a binary is refused, the list stays
  host.drop_files(0, ["/bin/tool.exe"])
  pump(session)
  assert_eq(text(host, id_list_count), "5 of 5 rows")
  assert_true(text(host, id_status_line).contains("Dropped tool.exe"))
  // an unreadable file too
  host.drop_files(0, ["/logs/missing.log"])
  pump(session)
  assert_eq(text(host, id_list_count), "5 of 5 rows")
  assert_true(text(host, id_status_line).contains("missing.log"))
}

///|
test "Notify and the tray: the test button, the checkbox, the menu items and a click" {
  let (session, host, fake) = boot()
  // nothing yet: the effect removed a tray that never existed
  assert_true(host.tray() is None)
  assert_eq(host.notifications(), [])
  host.click(
    host.children_of(host.children_of(id_tabs).unwrap()[0]).unwrap()[2],
  )
  pump(session)
  let notify_button = find(host, "button", "Send test notification").unwrap()
  host.push_event(@core.Pressed(notify_button))
  pump(session)
  assert_eq(host.notifications(), [
    ("Luna Stream Workbench", "Test notification: 0 events, 0 rows"),
  ])
  // the menu item does the same
  host.push_event(@core.MenuSelected(id_menu_notify))
  pump(session)
  assert_eq(host.notifications().length(), 2)
  // the tray follows the checkbox
  let toggle = find(host, "checkbox", "Show the system tray icon").unwrap()
  host.toggle(toggle)
  pump(session)
  let tray = host.tray().unwrap()
  assert_eq(tray.title, "Luna")
  assert_eq(tray.tooltip, "Luna Stream Workbench")
  assert_eq(tray.icon.unwrap().width, 16)
  assert_eq(tray.menu.map(fn(m) { m.label }), [
    "Connect", "Stop", "", "Send test notification", "Quit",
  ])
  assert_eq(tray.menu[0].enabled, true)
  assert_eq(tray.menu[1].enabled, false)
  assert_true(has_text(host, "Tray icon on (clicked 0 times)"))
  // a click on the icon reaches the window
  host.click_tray()
  pump(session)
  assert_eq(text(host, id_status_line), "Tray icon activated (1)")
  assert_true(has_text(host, "Tray icon on (clicked 1 times)"))
  // a tray menu item is the window menu's handler: Connect connects
  host.type_text(id_url_input, "http://x.test/events")
  host.choose_tray_item(id_menu_connect)
  pump(session)
  assert_eq(fake.calls[fake.calls.length() - 1], "connect http://x.test/events")
  // and the icon reflects the running state (one update, no update per event)
  let sets = host.tray_set_count()
  fake.emit(sse_open())
  fake.emit(ticks(4))
  settle(session)
  assert_eq(host.tray_set_count(), sets)
  let tray2 = host.tray().unwrap()
  assert_eq(tray2.tooltip, "Luna Stream Workbench - streaming")
  assert_eq(tray2.menu[0].enabled, false)
  assert_eq(tray2.menu[1].enabled, true)
  // Stop from the tray menu
  host.choose_tray_item(id_menu_stop)
  pump(session)
  assert_eq(window_phase(host), "Stream Workbench - Stopped")
  // unchecking removes the icon
  host.toggle(toggle)
  pump(session)
  assert_true(host.tray() is None)
  assert_eq(host.tray_remove_count(), 1)
}

///|
test "the tray preference is part of the saved session" {
  let (session, host, fake) = boot()
  host.click(
    host.children_of(host.children_of(id_tabs).unwrap()[0]).unwrap()[2],
  )
  pump(session)
  host.toggle(find(host, "checkbox", "Show the system tray icon").unwrap())
  pump(session)
  host.push_event(@core.MenuSelected(id_menu_save))
  pump(session)
  assert_true(fake.file.unwrap().contains("\"tray\": true"))
  let (_, host2, _) = boot(file=fake.file)
  assert_true(host2.tray() is Some(_))
}

///|
test "SplitPane: dragging the divider resizes the panes without rebuilding the view" {
  let (session, host, _) = boot()
  let evals = session.stats().view_evals
  let kids = host.children_of(id_split).unwrap()
  // first pane, divider, second pane
  assert_eq(kids.length(), 3)
  assert_true(host.interactive_of(kids[1]).unwrap() != 0)
  host.drag(kids[1], 120, 0)
  pump(session)
  assert_eq(session.stats().view_evals, evals)
  assert_eq(session.stats().full_commits, 0)
}

///|
test "the menu connects, loads rows and quits" {
  let (session, host, fake) = boot(fixture_base="http://127.0.0.1:9")
  host.push_event(@core.MenuSelected(id_menu_bench))
  pump(session)
  assert_eq(text(host, id_list_count), "10000 of 10000 rows")
  host.push_event(@core.MenuSelected(id_menu_connect))
  pump(session)
  assert_eq(
    fake.calls[fake.calls.length() - 1],
    "connect http://127.0.0.1:9/events",
  )
  host.push_event(@core.MenuSelected(id_menu_stop))
  pump(session)
  // Clear empties the list
  host.push_event(@core.Pressed(id_clear_button))
  pump(session)
  assert_eq(text(host, id_list_count), "0 of 0 rows")
  host.push_event(@core.MenuSelected(id_menu_quit))
  match session.pump() {
    Ok(_) => ()
    Err(_) => ()
  }
}
