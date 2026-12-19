///|
/// The real services of the desktop app: streaming HTTP through a platform
/// `@net.StreamingHttpClient` (libcurl, NSURLSession or WinHTTP) and files
/// through `moonbitlang/core/async/fs`. Every operation is a task of the app's
/// task group on the UI thread's event loop, so a slow server or disk never
/// blocks the window; results come back through callbacks that set signals.

///|
/// The configuration from the process environment (see `Config`).
pub fn config_from_env(platform : String) -> Config {
  Config::resolve(platform, fn(name) { @env.get_env_var(name) })
}

///|
async fn read_store(cfg : Config) -> StoreLoad {
  let path = cfg.data_file()
  if !@fs.exists(path) {
    return store_load_from_text(None)
  }
  let text = @fs.read_text(path) catch {
    e =>
      return {
        store: default_store(),
        message: "Could not read the data file: \{e}",
        existed: true,
      }
  }
  let r = store_load_from_text(Some(text))
  if r.existed && r.message.contains("unreadable") {
    // keep what the user had instead of overwriting it at the next save
    @fs.rename(path, path + ".corrupt", replace=true) catch {
      _ => ()
    }
  }
  r
}

///|
/// Write `text` to `path` through a temporary file and a rename, so a crash or
/// a full disk never leaves a half-written data file behind.
async fn write_atomic(dir : String, path : String, text : String) -> Unit {
  @fs.mkdir(dir, recursive=true, allow_existing=true)
  let tmp = path + ".tmp"
  @fs.write_text(tmp, text)
  @fs.rename(tmp, path, replace=true)
}

///|
/// The most a dropped file may weigh: a bigger one is refused, not read.
pub let max_file_bytes : Int64 = 32L * 1024L * 1024L

///|
async fn read_one(path : String) -> LoadedFile {
  if !is_loadable_path(path) {
    return { path, text: "", error: "not a text or log file", }
  }
  try {
    let size = @fs.file_size(path)
    if size > max_file_bytes {
      return { path, text: "", error: "larger than 32 MB", }
    }
    { path, text: @fs.read_text(path), error: "", }
  } catch {
    e => { path, text: "", error: "\{e}", }
  }
}

///|
/// The services backed by `client` and the file system under `cfg.data_dir`;
/// `group` runs their tasks.
pub fn[C : @net.StreamingHttpClient] native_services(
  group : @async.TaskGroup,
  client : C,
  cfg : Config,
) -> Services {
  let generation : Ref[Int32] = Ref(0)
  let token : Ref[@net.CancelToken?] = Ref(None)
  let cancel = fn() {
    match token.val {
      Some(t) => t.cancel()
      None => ()
    }
    token.val = None
    // whatever the aborted stream still reports is dropped
    generation.val += 1
  }
  {
    connect: fn(url, bearer, sink) {
      let mine = @net.CancelToken::new()
      token.val = Some(mine)
      generation.val += 1
      let gen = generation.val
      group.spawn_bg(no_wait=true, allow_failure=true, async fn() {
        run_stream(client, url, bearer, mine, fn(ev) {
          if generation.val == gen {
            sink(ev)
          }
        })
      })
    },
    cancel,
    load_store: fn(cb) {
      group.spawn_bg(no_wait=true, allow_failure=true, async fn() {
        cb(read_store(cfg))
      })
    },
    save_store: fn(store, cb) {
      group.spawn_bg(no_wait=true, allow_failure=true, async fn() {
        let err = try {
          write_atomic(cfg.data_dir, cfg.data_file(), store_to_text(store))
          ""
        } catch {
          e => "\{e}"
        }
        cb(err)
      })
    },
    read_files: fn(paths, cb) {
      group.spawn_bg(no_wait=true, allow_failure=true, async fn() {
        let out : Array[LoadedFile] = []
        for p in paths {
          out.push(read_one(p))
        }
        cb(out)
      })
    },
    export_text: fn(kind, text, cb) {
      group.spawn_bg(no_wait=true, allow_failure=true, async fn() {
        let path = join_path(cfg.export_dir(), export_file_name(kind))
        let result = try {
          write_atomic(cfg.export_dir(), path, text)
          path
        } catch {
          e => "error: \{e}"
        }
        cb(result)
      })
    },
    fixture_base: cfg.fixture_base,
    default_url: if cfg.stream_url != "" {
      cfg.stream_url
    } else if cfg.fixture_base != "" {
      "fixture"
    } else {
      ""
    },
    location: cfg.data_file(),
  }
}

///|
/// The background work of the app for `run_app(app, tasks=...)`: install the
/// real services (which starts the app's own start-up: loading the data file).
pub fn[C : @net.StreamingHttpClient] app_tasks(
  client : C,
  cfg : Config,
) -> async (@async.TaskGroup) -> Unit {
  fn(group) { set_services(native_services(group, client, cfg)) }
}

///|
/// What the command line of `cmd/stream_workbench*` asks for.
pub(all) struct LaunchOptions {
  /// `--trace`: report every patch, frame and event as a `luna:` line on stdout.
  trace : Bool
  /// `--fixture`: serve the built-in streams on a loopback port, so the app
  /// runs offline and deterministically (a banner line names the URL).
  fixture : Bool
}

///|
pub fn LaunchOptions::parse(args : Array[String]) -> LaunchOptions {
  { trace: args.contains("--trace"), fixture: args.contains("--fixture"), }
}

///|
/// Like `app_tasks`, honoring `opts`. `say` prints a diagnostic line (and
/// should flush, the end-to-end scripts read it from a pipe).
pub fn[C : @net.StreamingHttpClient] launch_tasks(
  client : C,
  platform : String,
  opts : LaunchOptions,
  say : (String) -> Unit,
) -> async (@async.TaskGroup) -> Unit {
  async fn(group) {
    let cfg = config_from_env(platform)
    if opts.fixture {
      let srv = start_fixture_server(group)
      say("luna-fixture: \{srv.base_url()}")
      say("luna-data: \{cfg.data_file()}")
      set_services(
        native_services(group, client, { ..cfg, fixture_base: srv.base_url(), }),
      )
    } else {
      set_services(native_services(group, client, cfg))
    }
  }
}
