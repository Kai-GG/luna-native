///|
/// Native desktop services for Luna AI Chat:
/// - Streaming SSE via `@net.StreamingHttpClient`
/// - Full-duplex WebSocket via `@net.WebSocketClient`
/// - Deterministic offline Demo Mode chunked streaming via `@async.sleep`
/// - Atomic workspace JSON + WindowBounds persistence via `@fs`

///|
pub fn config_from_env(platform : String) -> Config {
  Config::resolve(platform, fn(name) { @env.get_env_var(name) })
}

///|
async fn read_store(cfg : Config) -> StoreLoad {
  let path = cfg.data_file()
  if !@fs.exists(path) {
    return snapshot_load_from_text(None)
  }
  let text = @fs.read_text(path) catch {
    e =>
      return {
        snapshot: default_snapshot(),
        message: "Could not read saved workspace: \{e}",
        existed: true,
      }
  }
  let r = snapshot_load_from_text(Some(text))
  if r.existed && r.message.contains("unreadable") {
    @fs.rename(path, path + ".corrupt", replace=true) catch {
      _ => ()
    }
  }
  r
}

///|
async fn write_atomic(dir : String, path : String, text : String) -> Unit {
  @fs.mkdir(dir, recursive=true, allow_existing=true)
  let tmp = path + ".tmp"
  @fs.write_text(tmp, text)
  @fs.rename(tmp, path, replace=true)
}

///|
pub let max_attach_bytes : Int64 = 2L * 1024L * 1024L

///|
async fn read_one_file(path : String) -> LoadedFile {
  if !is_attachable_path(path) {
    return { path, text: "", error: "unsupported file type" }
  }
  try {
    let size = @fs.file_size(path)
    if size > max_attach_bytes {
      return { path, text: "", error: "file exceeds 2 MB limit" }
    }
    { path, text: @fs.read_text(path), error: "" }
  } catch {
    e => { path, text: "", error: "\{e}" }
  }
}

///|
pub fn[H : @net.StreamingHttpClient, W : @net.WebSocketClient] native_services(
  group : @async.TaskGroup,
  http_client : H,
  ws_client : W,
  cfg : Config,
  preloaded~ : StoreLoad? = None,
) -> Services {
  let stream_gen : Ref[Int32] = Ref(0)
  let stream_cancel : Ref[@net.CancelToken?] = Ref(None)
  let ws_gen : Ref[Int32] = Ref(0)
  let ws_handle : Ref[WsRoomHandle?] = Ref(None)

  let cancel_stream = fn() {
    match stream_cancel.val {
      Some(t) => t.cancel()
      None => ()
    }
    stream_cancel.val = None
    stream_gen.val += 1
  }

  let ws_disconnect = fn() {
    match ws_handle.val {
      Some(h) => h.disconnect()
      None => ()
    }
    ws_handle.val = None
    ws_gen.val += 1
  }

  let init_main : @core.WindowBounds? = match preloaded {
    Some(p) => restore_saved_bounds(p.snapshot.settings.main_bounds)
    None => None
  }
  let init_settings : @core.WindowBounds? = match preloaded {
    Some(p) => restore_saved_bounds(p.snapshot.settings.settings_bounds)
    None => None
  }

  {
    start_demo: fn(prompt, sink) {
      let token = @net.CancelToken::new()
      stream_cancel.val = Some(token)
      stream_gen.val += 1
      let gen = stream_gen.val
      group.spawn_bg(no_wait=true, allow_failure=true, async fn() {
        let chunks = demo_chunks_for_prompt(prompt)
        let mut bytes = 0
        for c in chunks {
          if token.is_cancelled() || stream_gen.val != gen {
            if stream_gen.val == gen {
              sink(Cancelled)
            }
            return
          }
          bytes += c.length()
          sink(Delta(c))
          sink(Progress(bytes))
          if !@net.sleep_unless_cancelled(30, token) {
            if stream_gen.val == gen {
              sink(Cancelled)
            }
            return
          }
        }
        if stream_gen.val == gen && !token.is_cancelled() {
          sink(Done(chunks.length(), bytes))
        }
      })
    },
    start_sse: fn(url, bearer, model, history, prompt, sink) {
      let token = @net.CancelToken::new()
      stream_cancel.val = Some(token)
      stream_gen.val += 1
      let gen = stream_gen.val
      group.spawn_bg(no_wait=true, allow_failure=true, async fn() {
        run_ai_sse_stream(http_client, url, bearer, model, history, prompt, token, fn(ev) {
          if stream_gen.val == gen {
            sink(ev)
          }
        })
      })
    },
    cancel_stream,
    ws_connect: fn(url, bearer, sink) {
      let token = @net.CancelToken::new()
      let handle = WsRoomHandle::new(token)
      ws_handle.val = Some(handle)
      ws_gen.val += 1
      let gen = ws_gen.val
      group.spawn_bg(no_wait=true, allow_failure=true, async fn() {
        run_ws_room(ws_client, url, bearer, handle, fn(ev) {
          if ws_gen.val == gen {
            sink(ev)
          }
        })
      })
    },
    ws_send: fn(text) {
      match ws_handle.val {
        Some(h) => h.send_text(text)
        None => Err("Connect to a WebSocket room first.")
      }
    },
    ws_disconnect,
    load_store: fn(cb) {
      match preloaded {
        Some(p) => cb(p)
        None =>
          group.spawn_bg(no_wait=true, allow_failure=true, async fn() {
            cb(read_store(cfg))
          })
      }
    },
    save_store: fn(snapshot, cb) {
      group.spawn_bg(no_wait=true, allow_failure=true, async fn() {
        let err = try {
          write_atomic(cfg.data_dir, cfg.data_file(), snapshot_to_text(snapshot))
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
          out.push(read_one_file(p))
        }
        cb(out)
      })
    },
    export_json: fn(conv_id, json_text, cb) {
      group.spawn_bg(no_wait=true, allow_failure=true, async fn() {
        let path = join_path(cfg.export_dir(), export_file_name(conv_id))
        let res = try {
          write_atomic(cfg.export_dir(), path, json_text)
          path
        } catch {
          e => "error: \{e}"
        }
        cb(res)
      })
    },
    initial_main_bounds: init_main,
    initial_settings_bounds: init_settings,
    fixture_http: cfg.fixture_http,
    fixture_ws: cfg.fixture_ws,
    default_sse_url: if cfg.ai_url != "" {
      cfg.ai_url
    } else if cfg.fixture_http != "" {
      "fixture"
    } else {
      ""
    },
    default_ws_url: if cfg.ws_url != "" {
      cfg.ws_url
    } else if cfg.fixture_ws != "" {
      "fixture"
    } else {
      ""
    },
    location: cfg.data_file(),
  }
}

///|
pub(all) struct LaunchOptions {
  trace : Bool
  fixture : Bool
}

///|
pub fn LaunchOptions::parse(args : Array[String]) -> LaunchOptions {
  { trace: args.contains("--trace"), fixture: args.contains("--fixture") }
}

///|
pub fn[H : @net.StreamingHttpClient, W : @net.WebSocketClient] launch_tasks(
  http_client : H,
  ws_client : W,
  platform : String,
  opts : LaunchOptions,
  say : (String) -> Unit,
) -> async (@async.TaskGroup) -> Unit {
  async fn(group) {
    let cfg = config_from_env(platform)
    let loaded = read_store(cfg)
    if opts.fixture {
      let srv = start_fixture_server(group)
      say("luna-fixture-http: \{srv.http_base()}")
      say("luna-fixture-ws: \{srv.ws_url()}")
      say("luna-data: \{cfg.data_file()}")
      set_services(
        native_services(
          group,
          http_client,
          ws_client,
          { ..cfg, fixture_http: srv.http_base(), fixture_ws: srv.ws_url() },
          preloaded=Some(loaded),
        ),
      )
    } else {
      set_services(
        native_services(group, http_client, ws_client, cfg, preloaded=Some(loaded)),
      )
    }
  }
}
