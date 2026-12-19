///|
/// Service seam between the TSX UI (`app.luna.tsx`) and platform/mock I/O.
/// Desktop entrypoints install `native_services` (`services.mbt`); headless
/// tests install deterministic fakes so every UI workflow runs on both native
/// and JS targets.

///|
pub(all) struct LoadedFile {
  path : String
  text : String
  error : String
}

///|
pub struct Services {
  /// Stream a reply in offline Demo Mode (scripted Markdown chunks).
  start_demo : (String, (AiStreamEvent) -> Unit) -> Unit
  /// Stream a reply from an OpenAI-compatible SSE endpoint.
  start_sse : (
    String,
    String,
    String,
    Array[ChatMessage],
    String,
    (AiStreamEvent) -> Unit,
  ) -> Unit
  /// Cancel any in-flight Demo or SSE stream.
  cancel_stream : () -> Unit
  /// Connect to a WebSocket collaboration room.
  ws_connect : (String, String, (WsRoomEvent) -> Unit) -> Unit
  /// Send a text message to the connected WebSocket room.
  ws_send : (String) -> Result[Int, String]
  /// Disconnect from the WebSocket room (and stop reconnects).
  ws_disconnect : () -> Unit
  /// Load saved workspace JSON.
  load_store : ((StoreLoad) -> Unit) -> Unit
  /// Persist workspace JSON.
  save_store : (StoreSnapshot, (String) -> Unit) -> Unit
  /// Read dropped files for prompt context attachment.
  read_files : (Array[String], (Array[LoadedFile]) -> Unit) -> Unit
  /// Write an exported conversation JSON file.
  export_json : (String, String, (String) -> Unit) -> Unit
  /// Optional initial bounds restored before Window creation.
  initial_main_bounds : @core.WindowBounds?
  initial_settings_bounds : @core.WindowBounds?
  fixture_http : String
  fixture_ws : String
  default_sse_url : String
  default_ws_url : String
  location : String
}

///|
fn unavailable() -> Services {
  {
    start_demo: fn(prompt, sink) {
      let chunks = demo_chunks_for_prompt(prompt)
      let mut bytes = 0
      for c in chunks {
        bytes += c.length()
        sink(Delta(c))
      }
      sink(Done(chunks.length(), bytes))
    },
    start_sse: fn(_, _, _, _, _, sink) {
      sink(Failed("no network service is available"))
    },
    cancel_stream: fn() {  },
    ws_connect: fn(_, _, sink) {
      sink(Error("no WebSocket service is available"))
    },
    ws_send: fn(_) { Err("not connected") },
    ws_disconnect: fn() {  },
    load_store: fn(cb) { cb(snapshot_load_from_text(None)) },
    save_store: fn(_, cb) { cb("no storage service is available") },
    read_files: fn(paths, cb) {
      cb(
        paths.map(fn(p) {
          { path: p, text: "", error: "no storage service is available" }
        }),
      )
    },
    export_json: fn(_, _, cb) { cb("error: no storage service is available") },
    initial_main_bounds: None,
    initial_settings_bounds: None,
    fixture_http: "",
    fixture_ws: "",
    default_sse_url: "",
    default_ws_url: "",
    location: "",
  }
}

///|
let current : Ref[Services?] = Ref(None)

///|
let waiting : Ref[Array[() -> Unit]] = Ref([])

///|
pub fn set_services(s : Services) -> Unit {
  current.val = Some(s)
  let todo = waiting.val
  waiting.val = []
  for f in todo {
    f()
  }
}

///|
pub fn reset_services() -> Unit {
  current.val = None
  waiting.val = []
}

///|
fn services() -> Services {
  match current.val {
    Some(s) => s
    None => unavailable()
  }
}

///|
pub fn on_ready(f : () -> Unit) -> Unit {
  match current.val {
    Some(_) => f()
    None => waiting.val.push(f)
  }
}

///|
pub fn initial_main_bounds() -> @core.WindowBounds? {
  services().initial_main_bounds
}

///|
pub fn initial_settings_bounds() -> @core.WindowBounds? {
  services().initial_settings_bounds
}

///|
pub fn start_demo_stream(
  prompt : String,
  sink : (AiStreamEvent) -> Unit,
) -> Unit {
  let s = services()
  (s.cancel_stream)()
  (s.start_demo)(prompt, sink)
}

///|
pub fn start_sse_stream(
  url : String,
  token : String,
  model : String,
  history : Array[ChatMessage],
  prompt : String,
  sink : (AiStreamEvent) -> Unit,
) -> Unit {
  let s = services()
  (s.cancel_stream)()
  (s.start_sse)(url, token, model, history, prompt, sink)
}

///|
pub fn stop_ai_stream() -> Unit {
  (services().cancel_stream)()
}

///|
pub fn connect_ws_room(
  url : String,
  token : String,
  sink : (WsRoomEvent) -> Unit,
) -> Unit {
  let s = services()
  (s.ws_disconnect)()
  (s.ws_connect)(url, token, sink)
}

///|
pub fn send_ws_message(text : String) -> Result[Int, String] {
  (services().ws_send)(text)
}

///|
pub fn send_ws_error(text : String) -> String {
  match send_ws_message(text) {
    Ok(_) => ""
    Err(e) => e
  }
}

///|
pub fn disconnect_ws_room() -> Unit {
  (services().ws_disconnect)()
}

///|
pub fn load_store_async(cb : (StoreLoad) -> Unit) -> Unit {
  (services().load_store)(cb)
}

///|
pub fn save_store_async(
  snapshot : StoreSnapshot,
  cb : (String) -> Unit,
) -> Unit {
  (services().save_store)(snapshot, cb)
}

///|
pub fn read_files_async(
  paths : Array[String],
  cb : (Array[LoadedFile]) -> Unit,
) -> Unit {
  (services().read_files)(paths, cb)
}

///|
pub fn export_json_async(
  conv_id : String,
  json_text : String,
  cb : (String) -> Unit,
) -> Unit {
  (services().export_json)(conv_id, json_text, cb)
}

///|
pub fn data_location() -> String {
  services().location
}

///|
pub fn sse_url_or_default(saved : String) -> String {
  let d = services().default_sse_url
  if d != "" && (saved == "" || saved == default_settings().sse_url) {
    d
  } else if saved != "" {
    saved
  } else {
    default_settings().sse_url
  }
}

///|
pub fn ws_url_or_default(saved : String) -> String {
  let d = services().default_ws_url
  if d != "" && (saved == "" || saved == default_settings().ws_url) {
    d
  } else if saved != "" {
    saved
  } else {
    default_settings().ws_url
  }
}

///|
pub fn sse_endpoint_error(input : String) -> String {
  match resolve_sse_endpoint(input, services().fixture_http) {
    Ok(_) => ""
    Err(e) => e
  }
}

///|
pub fn sse_endpoint_resolved(input : String) -> String {
  match resolve_sse_endpoint(input, services().fixture_http) {
    Ok(u) => u
    Err(_) => ""
  }
}

///|
pub fn ws_endpoint_error(input : String) -> String {
  match resolve_ws_endpoint(input, services().fixture_ws) {
    Ok(_) => ""
    Err(e) => e
  }
}

///|
pub fn ws_endpoint_resolved(input : String) -> String {
  match resolve_ws_endpoint(input, services().fixture_ws) {
    Ok(u) => u
    Err(_) => ""
  }
}

///|
pub(all) struct DropResult {
  files : Array[AttachedFile]
  note : String
}

///|
pub fn convert_loaded_files(loaded : Array[LoadedFile]) -> DropResult {
  let ok : Array[AttachedFile] = []
  let mut skipped = 0
  for f in loaded {
    if f.error != "" || !is_attachable_path(f.path) {
      skipped += 1
    } else {
      let bytes = @utf8.encode(f.text).length()
      ok.push({ path: f.path, name: base_name(f.path), content: f.text, bytes })
    }
  }
  let note = if ok.length() == 0 {
    if loaded.length() == 0 {
      "No files dropped"
    } else {
      "Skipped \{skipped} unsupported/unreadable file(s)"
    }
  } else if skipped == 0 {
    "Attached \{ok.length()} file(s) to prompt context"
  } else {
    "Attached \{ok.length()} file(s), skipped \{skipped}"
  }
  { files: ok, note }
}

///|
pub fn tray_spec(active : Bool, mode : String) -> @core.TraySpec {
  @core.TraySpec::new(
    "Luna AI",
    tooltip=if active {
      "Luna AI Chat — \{mode_label(mode)} active"
    } else {
      "Luna AI Chat — ready"
    },
    icon=Some(@core.Icon::new(16, 16, tray_icon_rgba(active))),
    menu=[
      @core.menu_item(id_menu_new_chat, "New AI Chat"),
      @core.menu_item(id_menu_demo_stream, "Run Demo Stream"),
      @core.menu_item(id_menu_settings, "Settings Window"),
      @core.menu_separator(),
      @core.menu_item(id_menu_quit, "Quit"),
    ],
  )
}
