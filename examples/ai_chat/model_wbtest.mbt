///|
/// Portable unit tests for Luna AI Chat domain state, store, and config
/// (runs on both `--target native` and `--target js`).

///|
test "workspace tree groups pinned, AI sessions and live rooms" {
  let convs = default_conversations()
  let nodes = workspace_tree_nodes(convs, "")
  assert_eq(nodes.length(), 3)
  assert_eq(nodes[0].id, "folder:pinned")
  assert_eq(nodes[0].children.length(), 1)
  assert_eq(nodes[0].children[0].id, "conv-welcome")
  assert_eq(nodes[1].id, "folder:ai")
  assert_eq(nodes[1].children.length(), 1)
  assert_eq(nodes[2].id, "folder:rooms")
  assert_eq(nodes[2].children.length(), 1)

  // filter narrows sessions
  let filtered = workspace_tree_nodes(convs, "collab")
  assert_eq(filtered.length(), 2)
  assert_eq(filtered[0].children.length(), 0)
  assert_eq(filtered[1].children.length(), 1)
  assert_eq(filtered[1].children[0].id, "conv-room")
}

///|
test "conversation mutations: create, rename, pin, clear, delete" {
  let base = default_conversations()
  let created = create_conversation(base, "ai", "demo", "luna-demo-v1")
  assert_eq(created.convs.length(), 4)
  assert_eq(created.id, "conv-4")

  let renamed = rename_conversation(created.convs, "conv-4", "Release Notes")
  assert_eq(active_title(renamed, "conv-4"), "Release Notes")

  let pinned = toggle_pin_conversation(renamed, "conv-4")
  assert_true(selected_conv_pinned(pinned, "conv-4"))

  let cleared = clear_conversation_messages(pinned, "conv-4")
  assert_eq(active_messages(cleared, "conv-4").length(), 0)

  let deleted = delete_conversation(cleared, "conv-4")
  assert_eq(deleted.length(), 3)
  assert_true(find_conversation(deleted, "conv-4") is None)
}

///|
test "bench_messages creates 2000 variable-height messages with varied estimates" {
  let msgs = bench_messages(2000)
  assert_eq(msgs.length(), 2000)
  let h0 = estimate_message_height(msgs, 0)
  let h1 = estimate_message_height(msgs, 1)
  let h3 = estimate_message_height(msgs, 3)
  assert_true(h0 >= 76)
  assert_true(h1 > h0)
  assert_true(h3 > h0)
}

///|
test "store JSON round-trip preserves conversations, settings and WindowBounds" {
  let b_main = @core.WindowBounds::new(100, 60, 1200, 780).encode()
  let b_set = @core.WindowBounds::new(200, 120, 480, 560).encode()
  let snap : StoreSnapshot = {
    settings: {
      ..default_settings(),
      mode: "sse",
      model_name: "gpt-4o-mini",
      theme_mode: "dark",
      tray_enabled: true,
      main_bounds: b_main,
      settings_bounds: b_set,
    },
    active_id: "conv-sse",
    conversations: default_conversations(),
  }
  let encoded = snapshot_to_text(snap)
  // Bearer tokens are never stored
  assert_false(encoded.contains("api_token"))
  let loaded = snapshot_load_from_text(Some(encoded))
  assert_true(loaded.existed)
  assert_eq(loaded.snapshot.active_id, "conv-sse")
  assert_eq(loaded.snapshot.settings.mode, "sse")
  assert_eq(loaded.snapshot.settings.theme_mode, "dark")
  assert_eq(loaded.snapshot.settings.tray_enabled, true)
  assert_eq(loaded.snapshot.settings.main_bounds, b_main)
  assert_eq(
    restore_saved_bounds(loaded.snapshot.settings.main_bounds),
    Some(@core.WindowBounds::new(100, 60, 1200, 780)),
  )
  assert_eq(
    restore_saved_bounds(loaded.snapshot.settings.settings_bounds),
    Some(@core.WindowBounds::new(200, 120, 480, 560)),
  )

  // Corrupt JSON recovers safely
  let corrupt = snapshot_load_from_text(Some("{not json"))
  assert_true(corrupt.existed)
  assert_true(corrupt.message.contains("unreadable"))
  assert_eq(corrupt.snapshot.conversations.length(), 3)
}

///|
test "config platform defaults and endpoint resolution" {
  let env_linux = fn(k : String) -> String? {
    match k {
      "HOME" => Some("/home/alice")
      "LUNA_AI_URL" => Some("https://llm.local/v1/chat/completions")
      _ => None
    }
  }
  let cfg = Config::resolve("linux", env_linux)
  assert_eq(cfg.data_dir, "/home/alice/.local/share/luna-ai-chat")
  assert_eq(cfg.ai_url, "https://llm.local/v1/chat/completions")

  assert_eq(
    resolve_sse_endpoint("fixture", "http://127.0.0.1:9999"),
    Ok("http://127.0.0.1:9999/v1/chat/completions"),
  )
  assert_eq(
    resolve_ws_endpoint("fixture", "ws://127.0.0.1:9998/ws"),
    Ok("ws://127.0.0.1:9998/ws"),
  )
  assert_true(resolve_sse_endpoint("ftp://bad", "") is Err(_))
  assert_true(resolve_ws_endpoint("http://not-ws", "") is Err(_))
}

///|
test "metrics comparator and file attachments" {
  let rows = default_metrics()
  assert_true(compare_metrics(rows[0], rows[1], "latency") < 0)
  assert_true(compare_metrics(rows[0], rows[1], "kind") > 0)
  let attached : Array[AttachedFile] = [
    { path: "/tmp/demo.mbt", name: "demo.mbt", content: "fn a() {}", bytes: 9 },
  ]
  let combined = compose_prompt_with_attachments("Review this", attached)
  assert_true(combined.contains("Review this"))
  assert_true(combined.contains("demo.mbt"))
  assert_true(combined.contains("fn a() {}"))
}
