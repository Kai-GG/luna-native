///|
/// The seam between the window and the outside world. The TSX app
/// (`app.luna.tsx`) is only a view: when the user asks to connect, to save, to
/// export or drops a file it calls the functions below, and the answer comes
/// back as a callback on the UI thread. What runs behind them is a `Services`
/// value set before the window starts working:
///
/// - the desktop launchers install the real ones (`services.mbt`: the platform
///   HTTP stack through `run_stream`, files through `moonbitlang/core/async/fs`,
///   all as tasks of the app's task group so the window never blocks);
/// - headless tests install fakes that answer at once, or that script a stream
///   event by event.
///
/// Until something is installed every request reports that no service is available.

///|
/// One file the user dropped on the window, as read: its text, or why it could
/// not be read (`error` is `""` on success).
pub(all) struct LoadedFile {
  path : String
  text : String
  error : String
}

///|
pub struct Services {
  /// Start streaming `(url, bearer token)`; reports go to the sink while the
  /// connection is current.
  connect : (String, String, (StreamEvent) -> Unit) -> Unit
  /// Abort the running connection (if any) and drop whatever it still reports.
  cancel : () -> Unit
  load_store : ((StoreLoad) -> Unit) -> Unit
  /// Write the store; the callback gets `""` on success or the error text.
  save_store : (Store, (String) -> Unit) -> Unit
  /// Read the dropped files.
  read_files : (Array[String], (Array[LoadedFile]) -> Unit) -> Unit
  /// Write an export `(kind, text)`; the callback gets the path that was
  /// written, or `error: ...`.
  export_text : (String, String, (String) -> Unit) -> Unit
  /// The base URL of the fixture server, `""` when it is not running.
  fixture_base : String
  /// The endpoint the URL box starts with when nothing was saved.
  default_url : String
  /// The data file's path, for the status bar.
  location : String
}

///|
fn unavailable() -> Services {
  {
    connect: fn(_, _, sink) { sink(Failed("no network service is available")) },
    cancel: fn() {  },
    load_store: fn(cb) { cb(store_load_from_text(None)) },
    save_store: fn(_, cb) { cb("no storage service is available") },
    read_files: fn(paths, cb) {
      cb(
        paths.map(fn(p) {
          { path: p, text: "", error: "no storage service is available", }
        }),
      )
    },
    export_text: fn(_, _, cb) { cb("error: no storage service is available") },
    fixture_base: "",
    default_url: "",
    location: "",
  }
}

///|
let current : Ref[Services?] = Ref(None)

///|
let waiting : Ref[Array[() -> Unit]] = Ref([])

///|
/// Install the services and run what was waiting for them (`on_ready`). Call
/// it on the UI thread.
pub fn set_services(s : Services) -> Unit {
  current.val = Some(s)
  let todo = waiting.val
  waiting.val = []
  for f in todo {
    f()
  }
}

///|
/// Forget the installed services (tests).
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
/// Run `f` once services are installed (at once if they already are). The app
/// uses it to load its data file at start.
pub fn on_ready(f : () -> Unit) -> Unit {
  match current.val {
    Some(_) => f()
    None => waiting.val.push(f)
  }
}

///|
/// Stream `url`; a connection already running is cancelled first and can no
/// longer report.
pub fn start_stream(
  url : String,
  token : String,
  sink : (StreamEvent) -> Unit,
) -> Unit {
  let s = services()
  (s.cancel)()
  (s.connect)(url, token, sink)
}

///|
pub fn stop_stream() -> Unit {
  (services().cancel)()
}

///|
pub fn load_store_async(cb : (StoreLoad) -> Unit) -> Unit {
  (services().load_store)(cb)
}

///|
pub fn save_store_async(store : Store, cb : (String) -> Unit) -> Unit {
  (services().save_store)(store, cb)
}

///|
pub fn read_files_async(
  paths : Array[String],
  cb : (Array[LoadedFile]) -> Unit,
) -> Unit {
  (services().read_files)(paths, cb)
}

///|
pub fn export_async(
  kind : String,
  text : String,
  cb : (String) -> Unit,
) -> Unit {
  (services().export_text)(kind, text, cb)
}

///|
pub fn data_location() -> String {
  services().location
}

///|
/// The URL the box means, `""` when it cannot be used (see `endpoint_error`).
pub fn endpoint_or_empty(input : String) -> String {
  match resolve_endpoint(input, services().fixture_base) {
    Ok(u) => u
    Err(_) => ""
  }
}

///|
/// Why the box cannot be used, `""` when it can.
pub fn endpoint_error(input : String) -> String {
  match resolve_endpoint(input, services().fixture_base) {
    Ok(_) => ""
    Err(e) => e
  }
}

///|
/// The model after files were dropped: the rows of every loadable file in
/// order replace the list. `LoadedFile`s with an error or an unknown type are
/// reported in the note and skipped.
pub fn model_from_files(m : Model, loaded : Array[LoadedFile]) -> Model {
  let items : Array[(String, String)] = []
  let mut files = 0
  let mut skipped = 0
  for f in loaded {
    if f.error != "" || !is_loadable_path(f.path) {
      skipped += 1
    } else {
      files += 1
      for it in text_items(f.text) {
        if items.length() < max_rows {
          items.push(it)
        }
      }
    }
  }
  if files == 0 {
    { ..m, note: dropped_note(loaded, 0, skipped), }
  } else {
    model_load(m, "file", items, dropped_note(loaded, files, skipped))
  }
}

///|
/// The status line for a drop.
pub fn dropped_note(
  loaded : Array[LoadedFile],
  files : Int32,
  skipped : Int32,
) -> String {
  if files == 0 {
    if loaded.length() == 0 {
      "Nothing was dropped"
    } else {
      "Dropped " +
      loaded_names(loaded) +
      ": not a .txt, .log or .jsonl text file that could be read"
    }
  } else if skipped == 0 {
    "Loaded " + loaded_names(loaded)
  } else {
    "Loaded \{files} file(s), skipped \{skipped}: " + loaded_names(loaded)
  }
}

///|
pub fn loaded_names(loaded : Array[LoadedFile]) -> String {
  loaded.map(fn(f) { base_name(f.path) }).join(", ")
}

///|
/// The tray icon and its menu. The menu items reuse the window menu's ids, so
/// choosing one runs the same `<MenuItem onSelect>` handler (`MenuSelected`).
pub fn tray_spec(running : Bool) -> @core.TraySpec {
  @core.TraySpec::new(
    "Luna",
    tooltip=if running {
      "Luna Stream Workbench - streaming"
    } else {
      "Luna Stream Workbench"
    },
    icon=Some(@core.Icon::new(16, 16, tray_icon_rgba(running))),
    menu=[
      @core.menu_item(id_menu_connect, "Connect", enabled=!running),
      @core.menu_item(id_menu_stop, "Stop", enabled=running),
      @core.menu_separator(),
      @core.menu_item(id_menu_notify, "Send test notification"),
      @core.menu_item(id_menu_quit, "Quit"),
    ],
  )
}

///|
/// The text of the dropped files' list for the Notes & Files tab.
pub fn files_text(names : Array[String]) -> String {
  if names.length() == 0 {
    "No files loaded yet. Drop a .txt, .log or .jsonl file on the window."
  } else {
    names.join("\n")
  }
}

///|
/// The endpoint the box starts with: the saved one, else the configured
/// default (`LUNA_STREAM_URL`, or `fixture` while the fixture server runs).
pub fn initial_url(saved : String) -> String {
  if saved != "" {
    saved
  } else {
    services().default_url
  }
}

///|
/// The settings tab's description of the stream (never prints the token).
pub fn endpoint_summary(url : String, token : String) -> String {
  let target = match resolve_endpoint(url, services().fixture_base) {
    Ok(u) => u
    Err(_) => "(none)"
  }
  let auth = if token.trim(chars=" \t").to_owned() == "" {
    "no bearer token"
  } else {
    "bearer token set (kept in memory only)"
  }
  "Endpoint: \{target}\n\{auth}"
}
