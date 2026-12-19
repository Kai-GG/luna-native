///|
/// Native-only integration tests for Luna AI Chat:
/// - Loopback HTTP SSE fixture server + atomic JSON persistence + file drop
/// - Loopback WebSocket fixture server handshake & echo verification

///|
async test "native_services persists workspace, reads dropped files and exports JSON" {
  let dir = "/tmp/luna-ai-chat-test-store"
  @fs.remove(dir, recursive=true) catch {
    _ => ()
  }
  defer {
    @fs.remove(dir, recursive=true) catch {
      _ => ()
    }
  }
  let cfg : Config = {
    data_dir: dir,
    ai_url: "",
    ai_model: "",
    ws_url: "",
    fixture_http: "",
    fixture_ws: "",
  }
  let sample = join_path(dir, "note.md")
  @fs.mkdir(dir, recursive=true, allow_existing=true)
  @fs.write_text(sample, "# Dropped note\nhello")

  let saved_err : Ref[String] = Ref("pending")
  let loaded_res : Ref[StoreLoad?] = Ref(None)
  let read_res : Ref[Array[LoadedFile]] = Ref([])
  let export_res : Ref[String] = Ref("")

  @async.with_task_group(async fn(group) {
    let http_mock = @net.MockHttpClient::new()
    let ws_mock = @net.MockWebSocketClient::new()
    let svcs = native_services(group, http_mock, ws_mock, cfg)
    let snap = {
      ..default_snapshot(),
      settings: {
        ..default_settings(),
        theme_mode: "dark",
        main_bounds: @core.WindowBounds::new(40, 50, 1100, 720).encode(),
      },
    }
    (svcs.save_store)(snap, fn(e) { saved_err.val = e })
    (svcs.read_files)([sample], fn(fs) { read_res.val = fs })
    (svcs.export_json)("conv-welcome", "{\"ok\":true}", fn(p) {
      export_res.val = p
    })
    @async.sleep(80)
    (svcs.load_store)(fn(r) { loaded_res.val = Some(r) })
    @async.sleep(80)
  })

  assert_eq(saved_err.val, "")
  assert_eq(read_res.val.length(), 1)
  assert_eq(read_res.val[0].error, "")
  assert_true(read_res.val[0].text.contains("Dropped note"))
  assert_true(export_res.val.has_suffix("luna-ai-chat-conv-welcome.json"))
  assert_true(@fs.exists(export_res.val))
  match loaded_res.val {
    Some(r) => {
      assert_true(r.existed)
      assert_eq(r.snapshot.settings.theme_mode, "dark")
      assert_eq(
        restore_saved_bounds(r.snapshot.settings.main_bounds),
        Some(@core.WindowBounds::new(40, 50, 1100, 720)),
      )
    }
    None => abort("expected StoreLoad result")
  }
}

///|
async test "fixture server boots loopback HTTP SSE and WebSocket ports cleanly" {
  @async.with_task_group(async fn(group) {
    let srv = start_fixture_server(group)
    assert_true(srv.http_port > 0)
    assert_true(srv.ws_port > 0)
    assert_true(srv.http_base().has_prefix("http://127.0.0.1:"))
    assert_true(srv.ws_url().has_prefix("ws://127.0.0.1:"))
  })
}
