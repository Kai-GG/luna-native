///|
/// Headless `MemoryHost` + `MockHttpClient` / `MockWebSocketClient` UI test
/// suite for Luna AI Chat. Runs on BOTH `--target native` and `--target js`.

///|
struct FakeServices {
  calls : Array[String]
  mut saved_json : String?
  mut saves : Int
  mut stream_sink : ((AiStreamEvent) -> Unit)?
  ws_sent : Array[String]
  mut ws_open : Bool
  files : Map[String, String]
  mut init_main : @core.WindowBounds?
  mut init_settings : @core.WindowBounds?
}

///|
fn FakeServices::new() -> FakeServices {
  {
    calls: [],
    saved_json: None,
    saves: 0,
    stream_sink: None,
    ws_sent: [],
    ws_open: false,
    files: Map([]),
    init_main: None,
    init_settings: None,
  }
}

///|
fn FakeServices::install(self : FakeServices) -> Unit {
  set_services({
    start_demo: fn(prompt, sink) {
      self.calls.push("demo:\{prompt}")
      self.stream_sink = Some(sink)
    },
    start_sse: fn(url, token, model, _, prompt, sink) {
      self.calls.push("sse:\{url}:\{model}:\{token != ""}:\{prompt}")
      self.stream_sink = Some(sink)
    },
    cancel_stream: fn() {
      self.calls.push("cancel-stream")
      self.stream_sink = None
    },
    ws_connect: fn(url, _, _sink) {
      self.calls.push("ws-connect:\{url}")
      self.ws_open = false
    },
    ws_send: fn(text) {
      if !self.ws_open {
        return Err("not connected")
      }
      self.ws_sent.push(text)
      self.calls.push("ws-send:\{text}")
      Ok(text.length())
    },
    ws_disconnect: fn() {
      self.calls.push("ws-disconnect")
      self.ws_open = false
    },
    load_store: fn(cb) {
      self.calls.push("load-store")
      cb(snapshot_load_from_text(self.saved_json))
    },
    save_store: fn(snap, cb) {
      self.calls.push("save-store")
      self.saved_json = Some(snapshot_to_text(snap))
      self.saves += 1
      cb("")
    },
    read_files: fn(paths, cb) {
      self.calls.push("read-files:\{paths.join(",")}")
      cb(
        paths.map(fn(p) {
          match self.files.get(p) {
            Some(t) => { path: p, text: t, error: "" }
            None => { path: p, text: "", error: "not found" }
          }
        }),
      )
    },
    export_json: fn(cid, _text, cb) {
      self.calls.push("export:\{cid}")
      cb("/tmp/exports/\{export_file_name(cid)}")
    },
    initial_main_bounds: self.init_main,
    initial_settings_bounds: self.init_settings,
    fixture_http: "http://127.0.0.1:18080",
    fixture_ws: "ws://127.0.0.1:18081/ws",
    default_sse_url: "",
    default_ws_url: "",
    location: "/tmp/ai_chat.json",
  })
}

///|
fn FakeServices::emit_stream(self : FakeServices, ev : AiStreamEvent) -> Unit {
  match self.stream_sink {
    Some(s) => s(ev)
    None => abort("no stream sink installed")
  }
}

///|
type Rig = (
  @core.Session[@core.MemoryHost, AiChat],
  @core.MemoryHost,
  FakeServices,
)

///|
fn boot(
  saved~ : String? = None,
  init_main~ : @core.WindowBounds? = None,
  init_settings~ : @core.WindowBounds? = None,
) -> Rig {
  reset_services()
  let fake = FakeServices::new()
  fake.saved_json = saved
  fake.init_main = init_main
  fake.init_settings = init_settings
  fake.install()
  let host = @core.MemoryHost::new(width=1180, height=760)
  let session = match @core.Session::start(host, AiChat::new()) {
    Ok(s) => s
    Err(e) => abort("start failed: \{@core.describe_run_error(e)}")
  }
  pump(session)
  (session, host, fake)
}

///|
fn pump(session : @core.Session[@core.MemoryHost, AiChat]) -> Unit {
  match session.pump() {
    Ok(_) => ()
    Err(e) => abort("pump failed: \{@core.describe_run_error(e)}")
  }
}

///|
fn settle(session : @core.Session[@core.MemoryHost, AiChat]) -> Unit {
  match session.flush() {
    Ok(_) => ()
    Err(e) => abort("flush failed: \{@core.describe_run_error(e)}")
  }
  pump(session)
}

///|
fn text_of(host : @core.MemoryHost, id : Int32) -> String {
  host.text_of(id).unwrap_or("")
}

///|
fn find_in(
  host : @core.MemoryHost,
  root : Int32,
  pred : (String) -> Bool,
) -> Int32? {
  match host.text_of(root) {
    Some(t) if pred(t) => return Some(root)
    _ => ()
  }
  for k in host.children_of(root).unwrap_or([]) {
    match find_in(host, k, pred) {
      Some(n) => return Some(n)
      None => ()
    }
  }
  None
}

///|
fn path_to(host : @core.MemoryHost, root : Int32, target : Int32) -> Array[Int32] {
  if root == target {
    return [root]
  }
  for k in host.children_of(root).unwrap_or([]) {
    let p = path_to(host, k, target)
    if p.length() > 0 {
      return [root, ..p]
    }
  }
  []
}

///|
fn hit_target(host : @core.MemoryHost, root : Int32, target : Int32) -> Int32 {
  let path = path_to(host, root, target)
  let mut i = path.length() - 1
  while i >= 0 {
    if host.interactive_of(path[i]).unwrap_or(0) != 0 {
      return path[i]
    }
    i -= 1
  }
  target
}

///|
fn find_draggable(host : @core.MemoryHost, root : Int32) -> Int32? {
  if (host.interactive_of(root).unwrap_or(0) & @core.interact_drag) != 0 {
    return Some(root)
  }
  for k in host.children_of(root).unwrap_or([]) {
    match find_draggable(host, k) {
      Some(n) => return Some(n)
      None => ()
    }
  }
  None
}

///|
fn count_nodes(host : @core.MemoryHost, root : Int32) -> Int {
  let mut n = 1
  for k in host.children_of(root).unwrap_or([]) {
    n += count_nodes(host, k)
  }
  n
}

///|
fn press(
  session : @core.Session[@core.MemoryHost, AiChat],
  host : @core.MemoryHost,
  id : Int32,
) -> Unit {
  host.push_event(Pressed(id))
  pump(session)
}

///|
fn click_text_in(
  session : @core.Session[@core.MemoryHost, AiChat],
  host : @core.MemoryHost,
  root : Int32,
  label : String,
) -> Unit {
  match find_in(host, root, fn(t) { t == label }) {
    Some(n) => {
      host.click(hit_target(host, root, n))
      pump(session)
    }
    None => abort("no node with text \"\{label}\" under \{root}")
  }
}

///|
fn find_last_in(
  host : @core.MemoryHost,
  root : Int32,
  label : String,
) -> Int32? {
  let kids = host.children_of(root).unwrap_or([])
  let mut i = kids.length() - 1
  while i >= 0 {
    match find_last_in(host, kids[i], label) {
      Some(n) => return Some(n)
      None => ()
    }
    i -= 1
  }
  if host.text_of(root) == Some(label) {
    Some(root)
  } else {
    None
  }
}

///|
fn press_text_in(
  session : @core.Session[@core.MemoryHost, AiChat],
  host : @core.MemoryHost,
  root : Int32,
  label : String,
) -> Unit {
  match find_last_in(host, root, label) {
    Some(n) => press(session, host, n)
    None => abort("no button with text \"\{label}\" under \{root}")
  }
}

///|
test "boot & initial tree: view_evals == 1, full_commits == 0, two windows mounted" {
  let (session, host, _) = boot()
  assert_eq(host.window_count(), 2)
  assert_eq(win_main, 0)
  assert_eq(win_settings, 1)
  assert_eq(host.window_constraints_of(0), Some((820, 540, 0, 0)))
  assert_eq(host.window_constraints_of(1), Some((380, 420, 0, 0)))
  assert_true(
    find_in(host, id_chat_list, fn(t) { t.contains("Welcome to Luna AI Chat") })
    is Some(_),
  )
  assert_eq(session.stats().view_evals, 1)
  assert_eq(session.stats().full_commits, 0)
}

///|
test "streaming message grows dynamically in variable-height VirtualList, renders Markdown, Copy & Link click" {
  let (session, host, fake) = boot()
  // Type prompt and press Enter (Submitted)
  host.push_event(TextChanged(id_prompt_input, "Explain protocol v10"))
  pump(session)
  host.push_event(Submitted(id_prompt_input))
  pump(session)
  assert_true(fake.calls.any(fn(c) { c.has_prefix("demo:Explain protocol v10") }))

  // Stream chunks dynamically — partial Markdown mid-stream grows the message card
  let before_h = host.frame_of(id_chat_list + 1).map(fn(f) { f.height }).unwrap_or(0)
  fake.emit_stream(Delta("## Streaming Heading\n\n"))
  settle(session)
  fake.emit_stream(
    Delta(
      "Visit [Luna Docs](https://github.com/Kai-GG/luna-native) now.\n\n```moonbit\nfn stream_ok() -> Int { 42 }\n```\n",
    ),
  )
  settle(session)
  fake.emit_stream(Done(4, 140))
  settle(session)

  let after_h = host.frame_of(id_chat_list + 1).map(fn(f) { f.height }).unwrap_or(0)
  assert_true(after_h >= before_h)
  assert_true(
    host.frame_of(id_chat_list).map(fn(f) { f.height }).unwrap_or(0) >= 400,
  )
  assert_true(
    find_in(host, id_chat_list, fn(t) { t.contains("Streaming Heading") })
    is Some(_),
  )
  // Native notification fires when a stream completes (>= 4 chunks)
  assert_true(host.notifications().length() >= 1)

  // Click Copy on the fenced code block -> writes clipboard
  match find_in(host, id_chat_list, fn(t) { t == "Copy" }) {
    Some(copy_id) => {
      host.click(hit_target(host, id_chat_list, copy_id))
      pump(session)
    }
    None => abort("expected Copy button in rendered Markdown")
  }
  assert_true(host.clipboard_text().contains("fn"))

  // Click link in rendered Markdown -> calls OpenExternal
  match find_in(host, id_chat_list, fn(t) { t == "Luna Docs" }) {
    Some(link_id) => {
      host.click(hit_target(host, id_chat_list, link_id))
      pump(session)
    }
    None => abort("expected Luna Docs link in rendered Markdown")
  }
  assert_true(
    host.external_opens.contains("https://github.com/Kai-GG/luna-native"),
  )
  assert_eq(session.stats().view_evals, 1)
  assert_eq(session.stats().full_commits, 0)
}

///|
test "cancelling an in-flight stream via Stop button and Escape shortcut" {
  let (session, host, fake) = boot()
  press(session, host, id_demo_btn)
  fake.emit_stream(Delta("First streaming chunk..."))
  settle(session)
  assert_eq(host.enabled_of(id_stop_btn), Some(true))

  // Cancel with Escape shortcut
  host.press_key("Escape", 0)
  pump(session)
  assert_true(fake.calls.contains("cancel-stream"))
  assert_eq(host.enabled_of(id_stop_btn), Some(false))
  assert_true(text_of(host, id_status_flash).contains("Stopped"))

  // Start another stream and cancel via Stop button
  press(session, host, id_demo_btn)
  press(session, host, id_stop_btn)
  assert_eq(host.enabled_of(id_stop_btn), Some(false))
  assert_eq(session.stats().view_evals, 1)
  assert_eq(session.stats().full_commits, 0)
}

///|
async test "WebSocket room connect -> send -> receive -> disconnect via MockWebSocketClient" {
  let (session, host, _) = boot()
  let ws_url = "wss://collab.test/room"
  let mock_ws = @net.MockWebSocketClient::new().echo(ws_url)

  // Install a custom Services backed directly by MockWebSocketClient
  let active_handle : Ref[WsRoomHandle?] = Ref(None)
  let pending_ws_sink : Ref[((WsRoomEvent) -> Unit)?] = Ref(None)
  let ws_driver : Ref[(() -> Unit)?] = Ref(None)
  ignore(ws_driver)
  let fake = FakeServices::new()
  set_services({
    start_demo: fn(_, _) {  },
    start_sse: fn(_, _, _, _, _, _) {  },
    cancel_stream: fn() {  },
    ws_connect: fn(_, _, sink) { pending_ws_sink.val = Some(sink) },
    ws_send: fn(text) {
      match active_handle.val {
        Some(h) => h.send_text(text)
        None => Err("not connected")
      }
    },
    ws_disconnect: fn() {
      match active_handle.val {
        Some(h) => h.disconnect()
        None => ()
      }
    },
    load_store: fn(cb) { cb(snapshot_load_from_text(None)) },
    save_store: fn(_, cb) { cb("") },
    read_files: fn(_, cb) { cb([]) },
    export_json: fn(_, _, cb) { cb("/tmp/out.json") },
    initial_main_bounds: None,
    initial_settings_bounds: None,
    fixture_http: "",
    fixture_ws: ws_url,
    default_sse_url: "",
    default_ws_url: ws_url,
    location: "/tmp/ai_chat.json",
  })
  ignore(fake)

  // Put WS URL in Settings window and click Connect WS
  host.push_event(TextChanged(id_settings_ws_url, ws_url))
  pump(session)
  press(session, host, id_ws_toggle_btn)
  assert_true(pending_ws_sink.val is Some(_))
  let sink = pending_ws_sink.val.unwrap()

  // Drive real run_ws_room against MockWebSocketClient directly into the UI sink
  let cancel = @net.CancelToken::new()
  let handle = WsRoomHandle::new(cancel)
  active_handle.val = Some(handle)
  let echoed : Ref[String] = Ref("")
  run_ws_room(
    mock_ws,
    ws_url,
    "",
    handle,
    fn(ev) {
      sink(ev)
      settle(session)
      match ev {
        Connected(_) => {
          // User types and sends a live room message through the UI
          host.push_event(TextChanged(id_prompt_input, "Hello WebSocket!"))
          pump(session)
          press(session, host, id_send_btn)
        }
        PeerMessage(msg, _) => {
          echoed.val = msg
          // Disconnect through UI button
          press(session, host, id_ws_toggle_btn)
        }
        _ => ()
      }
    },
    max_attempts=1,
    initial_ms=10,
  )
  assert_eq(echoed.val, "Hello WebSocket!")

  assert_eq(mock_ws.requests().length(), 1)
  assert_true(
    find_in(host, id_chat_list, fn(t) { t.contains("Hello WebSocket!") })
    is Some(_),
  )
  assert_eq(text_of(host, id_ws_toggle_btn), "Connect WS")
  assert_eq(session.stats().view_evals, 1)
  assert_eq(session.stats().full_commits, 0)
}

///|
test "Tree folder expand/collapse, conversation switch and reactive ContextMenu" {
  let (session, host, _) = boot()
  // Initially folders are expanded, so OpenAI SSE Lab is visible
  assert_true(
    find_in(host, id_workspace_tree, fn(t) { t == "OpenAI SSE Lab" }) is Some(_),
  )
  // Click AI Sessions folder and collapse with ArrowLeft
  click_text_in(session, host, id_workspace_tree, "AI Sessions")
  host.press_key("ArrowLeft", 0)
  pump(session)
  assert_true(text_of(host, id_tree_status).contains("collapsed"))
  assert_true(
    find_in(host, id_workspace_tree, fn(t) { t == "OpenAI SSE Lab" }) is None,
  )
  // On a folder, ContextMenu rename/pin items are disabled
  let folder_menu = host.context_menu_of(id_tree_context_host).unwrap()
  assert_eq(folder_menu[0].enabled, false)

  // Expand back with ArrowRight and select OpenAI SSE Lab
  host.press_key("ArrowRight", 0)
  pump(session)
  assert_true(text_of(host, id_tree_status).contains("expanded"))
  click_text_in(session, host, id_workspace_tree, "OpenAI SSE Lab")
  assert_eq(text_of(host, id_chat_title), "OpenAI SSE Lab")

  // Reactive ContextMenu updates its labels & enables items for the selected conversation
  let conv_menu = host.context_menu_of(id_tree_context_host).unwrap()
  assert_eq(conv_menu[0].enabled, true)
  assert_true(conv_menu[0].label.contains("OpenAI SSE Lab"))

  // Trigger Rename and Pin from ContextMenu
  host.push_event(MenuSelected(id_ctx_rename))
  pump(session)
  assert_true(text_of(host, id_chat_title).contains("(Renamed)"))
  host.push_event(MenuSelected(id_ctx_pin))
  pump(session)
  let after_pin_menu = host.context_menu_of(id_tree_context_host).unwrap()
  assert_true(after_pin_menu[1].label.has_prefix("Unpin"))
  assert_eq(session.stats().view_evals, 1)
  assert_eq(session.stats().full_commits, 0)
}

///|
test "Table sort, column resize and row selection inside Inspector Tabs" {
  let (session, host, _) = boot()
  // Switch Inspector Tabs to "Metrics Table"
  click_text_in(session, host, id_inspector_tabs, "Metrics Table")
  assert_true(
    find_in(host, id_inspector_pane, fn(t) { t == "Type" }) is Some(_),
  )

  // Click column header "ms" to sort ascending then descending
  click_text_in(session, host, id_inspector_pane, "ms")
  assert_true(
    find_in(host, id_inspector_pane, fn(t) { t.contains("Sort: latency:asc") })
    is Some(_),
  )
  match find_in(host, id_inspector_pane, fn(t) { t.has_prefix("ms") }) {
    Some(n) => {
      host.click(hit_target(host, id_inspector_pane, n))
      pump(session)
    }
    None => abort("ms header missing")
  }
  assert_true(
    find_in(host, id_inspector_pane, fn(t) { t.contains("Sort: latency:desc") })
    is Some(_),
  )

  // Drag a column resize grip to test onResize
  match find_draggable(host, id_inspector_tabs) {
    Some(grip) => {
      host.press_down(grip)
      host.drag(grip, 30, 0)
      pump(session)
      host.press_up(grip)
      pump(session)
    }
    None => abort("expected draggable column resize grip in Metrics Table")
  }
  assert_true(
    find_in(host, id_inspector_pane, fn(t) { t.contains("resized ") }) is Some(_),
  )

  // Click a row in the table to select it
  click_text_in(session, host, id_inspector_pane, "READY")
  assert_true(
    find_in(host, id_inspector_pane, fn(t) { t.contains("Offline scripted") })
    is Some(_),
  )
  assert_eq(session.stats().view_evals, 1)
  assert_eq(session.stats().full_commits, 0)
}

///|
test "Modal (Ctrl+K & Escape), Popover toggle, Settings window & WindowBounds persistence" {
  let saved_main = @core.WindowBounds::new(90, 70, 1200, 780)
  let saved_set = @core.WindowBounds::new(140, 110, 480, 560)
  let (session, host, fake) = boot(
    init_main=Some(saved_main),
    init_settings=Some(saved_set),
  )

  // Restored WindowBounds applied on startup
  assert_eq(@core.Host::window_position(host, win_main), (90, 70))
  assert_eq(@core.Host::window_position(host, win_settings), (140, 110))

  // Open Command Palette Modal via Mod+K shortcut
  assert_true(
    find_in(host, id_main_root, fn(t) { t == "New AI Session" }) is None,
  )
  host.press_key("k", @core.mod_primary | @core.mod_ctrl)
  pump(session)
  assert_true(
    find_in(host, id_main_root, fn(t) { t == "New AI Session" }) is Some(_),
  )

  // Escape closes the Modal
  host.press_key("Escape", 0)
  pump(session)
  assert_true(
    find_in(host, id_main_root, fn(t) { t == "New AI Session" }) is None,
  )

  // Popover toggle & pick mode
  press(session, host, id_mode_pop_btn)
  assert_true(
    find_in(host, id_main_root, fn(t) { t == "Transport Mode" }) is Some(_),
  )
  press_text_in(session, host, id_main_root, "SSE")
  assert_eq(text_of(host, id_mode_pop_btn), "OpenAI SSE")
  assert_true(
    find_in(host, id_main_root, fn(t) { t == "Transport Mode" }) is None,
  )

  // Secondary Settings window: edit settings, record moved geometry, save & close
  host.user_move_window(win_main, 120, 88)
  host.user_move_window(win_settings, 260, 150)
  pump(session)
  host.push_event(TextChanged(id_settings_model_name, "claude-3-7-sonnet"))
  host.push_event(TextChanged(id_settings_api_token, "sk-in-memory-secret"))
  pump(session)
  press(session, host, id_theme_dark_btn)
  press(session, host, id_settings_save_btn)
  assert_eq(fake.saves, 1)
  let saved = fake.saved_json.unwrap()
  assert_true(saved.contains("claude-3-7-sonnet"))
  assert_true(saved.contains("120,88"))
  assert_true(saved.contains("260,150"))
  assert_false(saved.contains("sk-in-memory-secret"))

  // Close secondary Settings window
  press(session, host, id_settings_close_btn)
  assert_eq(host.window_count(), 1)
  assert_eq(session.stats().view_evals, 1)
  assert_eq(session.stats().full_commits, 0)
}

///|
test "2,000 variable-height messages stress test keeps mounted nodes <= 50" {
  let (session, host, _) = boot()
  press(session, host, id_bench_btn)
  assert_true(text_of(host, id_chat_subtitle).contains("2000 msgs"))

  // Inner column of VirtualList is id_chat_list + 1
  let mounted_rows = host.children_of(id_chat_list + 1).unwrap_or([]).length()
  let total_nodes = count_nodes(host, id_chat_list)
  assert_true(mounted_rows >= 2 && mounted_rows <= 15)
  assert_true(total_nodes <= 50)

  // Scroll to middle and verify mounted count stays bounded <= 50
  host.push_event(Scrolled(id_chat_list, 0, 80000))
  pump(session)
  let mid_rows = host.children_of(id_chat_list + 1).unwrap_or([]).length()
  let mid_nodes = count_nodes(host, id_chat_list)
  assert_true(mid_rows >= 2 && mid_rows <= 15)
  assert_true(mid_nodes <= 50)
  assert_eq(session.stats().view_evals, 1)
  assert_eq(session.stats().full_commits, 0)
}

///|
test "file drop attaches context and tray toggle manages SetTray / RemoveTray" {
  let (session, host, fake) = boot()
  fake.files["/tmp/sample.mbt"] = "pub fn hello() -> Int { 1 }"
  host.drop_files(0, ["/tmp/sample.mbt"])
  pump(session)
  assert_true(
    find_in(host, id_chat_pane, fn(t) { t.contains("sample.mbt") }) is Some(_),
  )

  // Toggle system tray checkbox in Session Info tab
  match find_in(host, id_inspector_pane, fn(t) { t.has_prefix("System tray") }) {
    Some(cb_id) => {
      host.push_event(Toggled(cb_id, true))
      pump(session)
      assert_true(host.tray() is Some(_))
      host.click_tray()
      pump(session)
      assert_true(text_of(host, id_status_flash).contains("Tray icon activated"))
      host.push_event(Toggled(cb_id, false))
      pump(session)
      assert_true(host.tray() is None)
    }
    None => abort("tray checkbox not found")
  }
  assert_eq(session.stats().view_evals, 1)
  assert_eq(session.stats().full_commits, 0)
}
