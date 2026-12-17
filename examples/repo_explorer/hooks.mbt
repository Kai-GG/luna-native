///|
/// The seam between the window and the outside world. The TSX app (`app.luna.tsx`)
/// is only a view: when the user asks for a fetch, a save or an export it calls
/// `start_load`, `save_store_async` or `export_notes_async`, and the answer comes
/// back as a callback on the UI thread. What runs behind them is a `Services`
/// value set before the window starts working:
///
/// - the desktop launchers install the real ones (`services.mbt`: HTTP through the
///   platform stack, files through `moonbitlang/core/async/fs`, all as tasks of the
///   app's task group so the window never blocks);
/// - headless tests install fakes that answer at once.
///
/// Until something is installed every request reports that no service is available.
pub struct Services {
  /// Start fetching `owner/name` with issue state and page size; events go to the
  /// sink while the fetch is current.
  load_repo : (String, String, Int32, (FetchEvent) -> Unit) -> Unit
  /// Abort the running fetch (if any) and drop whatever it still reports.
  cancel : () -> Unit
  load_store : ((StoreLoad) -> Unit) -> Unit
  /// Write the store; the callback gets `""` on success or the error text.
  save_store : (Store, (String) -> Unit) -> Unit
  /// Write one repository's notes as a Markdown file; the callback gets the path
  /// that was written, or `error: ...`.
  export_notes : (String, String, (String) -> Unit) -> Unit
  /// The data file's path, for the status bar.
  location : String
}

///|
fn unavailable() -> Services {
  {
    load_repo: fn(_, _, _, sink) {
      sink(Failed(Network("no network service is available")))
    },
    cancel: fn() {  },
    load_store: fn(cb) { cb(store_load_from_text(None)) },
    save_store: fn(_, cb) { cb("no storage service is available") },
    export_notes: fn(_, _, cb) { cb("error: no storage service is available") },
    location: "",
  }
}

///|
let current : Ref[Services?] = Ref(None)

///|
let waiting : Ref[Array[() -> Unit]] = Ref([])

///|
/// Install the services and run what was waiting for them (`on_ready`). Call it
/// on the UI thread.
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
/// uses it to load its data file and open the last repository at start.
pub fn on_ready(f : () -> Unit) -> Unit {
  match current.val {
    Some(_) => f()
    None => waiting.val.push(f)
  }
}

///|
/// Fetch `repo_ref` (`owner/name`); a fetch already running is cancelled first and
/// can no longer report. `state_index` indexes `state_names`.
pub fn start_load(
  repo_ref : String,
  state_index : Int32,
  limit : Int32,
  sink : (FetchEvent) -> Unit,
) -> Unit {
  let s = services()
  (s.cancel)()
  (s.load_repo)(repo_ref, state_name(state_index), limit, sink)
}

///|
pub fn cancel_load() -> Unit {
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
pub fn export_notes_async(
  repo : String,
  note : String,
  cb : (String) -> Unit,
) -> Unit {
  (services().export_notes)(repo, note, cb)
}

///|
pub fn data_location() -> String {
  services().location
}
