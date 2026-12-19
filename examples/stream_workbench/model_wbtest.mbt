///|
fn env_of(pairs : Array[(String, String)]) -> (String) -> String? {
  fn(name) {
    for p in pairs {
      if p.0 == name {
        return Some(p.1)
      }
    }
    None
  }
}

///|
test "config: LUNA_DATA_DIR wins, the per-platform default otherwise" {
  let c = Config::resolve(
    "linux",
    env_of([("LUNA_DATA_DIR", "/tmp/d"), ("LUNA_STREAM_URL", " http://x/e ")]),
  )
  assert_eq(c.data_dir, "/tmp/d")
  assert_eq(c.data_file(), "/tmp/d/stream_workbench.json")
  assert_eq(c.export_dir(), "/tmp/d/exports")
  assert_eq(c.stream_url, "http://x/e")
  assert_eq(c.fixture_base, "")
  assert_eq(
    Config::resolve("linux", env_of([("HOME", "/home/u")])).data_dir,
    "/home/u/.local/share/luna-stream-workbench",
  )
  assert_eq(
    Config::resolve("linux", env_of([("XDG_DATA_HOME", "/x")])).data_dir,
    "/x/luna-stream-workbench",
  )
  assert_eq(
    Config::resolve("macos", env_of([("HOME", "/Users/u")])).data_dir,
    "/Users/u/Library/Application Support/Luna Stream Workbench",
  )
  assert_eq(
    Config::resolve("windows", env_of([("APPDATA", "C:\\A")])).data_dir,
    "C:\\A/Luna Stream Workbench",
  )
  // an empty LUNA_DATA_DIR is the same as none
  assert_eq(
    Config::resolve("linux", env_of([("LUNA_DATA_DIR", "  "), ("HOME", "/h")])).data_dir,
    "/h/.local/share/luna-stream-workbench",
  )
}

///|
test "resolve_endpoint: fixture shorthand, schemes and refusals" {
  assert_eq(
    resolve_endpoint("fixture", "http://127.0.0.1:5"),
    Ok("http://127.0.0.1:5/events"),
  )
  assert_eq(
    resolve_endpoint("Fixture:lines", "http://127.0.0.1:5"),
    Ok("http://127.0.0.1:5/lines"),
  )
  assert_true(resolve_endpoint("fixture", "") is Err(_))
  assert_eq(resolve_endpoint("https://a.test/s", ""), Ok("https://a.test/s"))
  assert_eq(resolve_endpoint(" a.test/s ", ""), Ok("http://a.test/s"))
  assert_true(resolve_endpoint("ftp://a.test/s", "") is Err(_))
  assert_true(resolve_endpoint("   ", "") is Err(_))
}

///|
test "model: a stream moves through Connecting, Streaming and Done" {
  let m0 = model_begin(initial_model(), "http://a/e")
  assert_true(m0.phase == Connecting)
  assert_true(is_running(m0))
  assert_true(progress_indeterminate(m0))
  let m1 = model_apply(m0, Opened(200, "text/event-stream", -1))
  assert_true(m1.phase == Streaming)
  let m2 = model_apply(m1, Items([("tick", "a"), ("tick", "b")]))
  assert_eq(m2.events, 2)
  assert_eq(m2.rows.map(r => r.id), [1, 2])
  assert_eq(m2.rows[0].src, "sse")
  let m3 = model_apply(m2, Progress(2048, 4096))
  assert_eq(progress_value(m3), 0.5)
  assert_false(progress_indeterminate(m3))
  assert_eq(progress_text(m3), "2 events | 2.0 KB / 4.0 KB")
  let m4 = model_apply(m3, Finished)
  assert_true(m4.phase == Done)
  assert_false(is_running(m4))
  // a reconnect appends, ids keep growing, counters reset
  let m5 = model_apply(model_begin(m4, "http://a/e"), Items([("line", "x")]))
  assert_eq(m5.rows.map(r => r.id), [1, 2, 3])
  assert_eq(m5.rows[2].src, "line")
  assert_eq(m5.runs, 2)
  assert_eq(m5.events, 1)
}

///|
test "model: HTTP errors, failures, Stop and late reports" {
  let begun = model_begin(initial_model(), "http://a/e")
  let bad = model_apply(begun, Opened(503, "application/json", -1))
  assert_true(bad.phase == Failed)
  assert_eq(bad.error, "The server answered HTTP 503.")
  // Finished after a failed head does not turn it into Done
  assert_true(model_apply(bad, Finished).phase == Failed)
  assert_eq(model_dismiss_error(bad).error, "")
  let streaming = model_apply(begun, Opened(200, "text/event-stream", -1))
  let stopped = model_cancelled(streaming)
  assert_true(stopped.phase == Cancelled)
  assert_eq(phase_label(stopped), "Stopped")
  // stragglers of the cancelled stream change nothing
  assert_true(model_apply(stopped, Failed("late")) == stopped)
  assert_true(model_apply(stopped, Finished) == stopped)
  // Stop on an idle model is a no-op
  assert_true(model_cancelled(initial_model()) == initial_model())
  assert_eq(model_apply(streaming, Failed("boom")).error, "boom")
}

///|
test "model: load replaces, add appends, the row cap drops the oldest" {
  let m = model_load(initial_model(), "bench", bench_items(5000), "n")
  assert_eq(m.rows.length(), 5000)
  assert_eq(m.rows[0].id, 1)
  let m2 = model_load(m, "bench", bench_items(10000), "n")
  assert_eq(m2.rows.length(), 10000)
  // ids keep growing: a selection never points at a new row
  assert_eq(m2.rows[0].id, 5001)
  assert_eq(find_row(m2.rows, 5001).unwrap().id, 5001)
  assert_eq(find_row(m2.rows, 15000).unwrap().id, 15000)
  assert_true(find_row(m2.rows, 1) is None)
  assert_true(find_row(m2.rows, 15001) is None)
  let m3 = model_add(m2, "file", [("line", "z")], "added")
  assert_eq(m3.rows.length(), 10001)
  assert_eq(m3.note, "added")
  assert_eq(model_clear(m3).rows.length(), 0)
}

///|
test "bench_items are deterministic log lines with levels" {
  let a = bench_items(12)
  assert_true(a == bench_items(12))
  assert_eq(a.length(), 12)
  assert_eq(a[0].0, "INFO")
  assert_eq(a[5].0, "ERROR")
  assert_true(a[3].1.contains("WARN svc-3 request 3 handled in"))
  assert_eq(bench_rows_small, 5000)
  assert_eq(bench_rows_large, 10000)
}

///|
test "filter_rows: kind or text, ASCII case-insensitive, empty keeps all" {
  let m = model_load(
    initial_model(),
    "x",
    [("tick", "Alpha one"), ("notice", "maintenance"), ("ERROR", "disk full")],
    "",
  )
  assert_true(filter_rows(m.rows, "") == m.rows)
  assert_true(filter_rows(m.rows, "  ") == m.rows)
  assert_eq(filter_rows(m.rows, "ALPHA").map(r => r.id), [1])
  assert_eq(filter_rows(m.rows, "error").map(r => r.id), [3])
  assert_eq(filter_rows(m.rows, "n").map(r => r.id), [1, 2])
  assert_eq(filter_rows(m.rows, "zzz").length(), 0)
}

///|
test "text_items: one row per non-empty line, the log level is the kind" {
  let items = text_items(
    "2026 INFO started\n\n  \nWARN disk\r\nplain\nan ERROR here\ndebug line",
  )
  assert_eq(items.map(i => i.0), ["INFO", "WARN", "line", "ERROR", "DEBUG"])
  assert_eq(items[1].1, "WARN disk")
}

///|
test "inspector helpers: pretty JSON, link, meta, empty selection" {
  let m = model_load(
    initial_model(),
    "sse",
    [
      ("tick", "{\"n\":1,\"link\":\"https://e.test/a?b=1\"}"),
      ("note", "see http://plain.test/x, ok"),
      ("note", "no link here"),
    ],
    "",
  )
  assert_eq(inspect_title(m.rows, -1), "Nothing selected")
  assert_eq(inspect_title(m.rows, 1), "#1 tick (sse)")
  assert_true(inspect_body(m.rows, 1).contains("\"n\": 1"))
  assert_eq(inspect_body(m.rows, 3), "no link here")
  assert_eq(inspect_link(m.rows, 1), "https://e.test/a?b=1")
  assert_eq(inspect_link(m.rows, 2), "http://plain.test/x")
  assert_eq(inspect_link(m.rows, 3), "")
  assert_eq(inspect_link(m.rows, -1), "")
}

///|
test "paths: base_name and which dropped files are loadable" {
  assert_eq(base_name("/a/b/c.log"), "c.log")
  assert_eq(base_name("C:\\x\\y.TXT"), "y.TXT")
  assert_eq(base_name("plain"), "plain")
  assert_true(is_loadable_path("/a/b.log"))
  assert_true(is_loadable_path("/a/B.JSONL"))
  assert_true(is_loadable_path("n.txt"))
  assert_false(is_loadable_path("/a/b.png"))
  assert_false(is_loadable_path("/a/noext"))
}

///|
test "model_from_files: loadable files replace the list, the rest is reported" {
  let loaded : Array[LoadedFile] = [
    { path: "/d/a.log", text: "INFO one\nERROR two\n", error: "", },
    { path: "/d/b.png", text: "", error: "", },
    { path: "/d/c.txt", text: "", error: "no such file", },
  ]
  let m = model_from_files(initial_model(), loaded)
  assert_eq(m.rows.map(r => r.kind), ["INFO", "ERROR"])
  assert_eq(m.rows[0].src, "file")
  assert_true(m.note.contains("Loaded 1 file(s), skipped 2"))
  let none = model_from_files(m, [{ path: "/d/x.bin", text: "", error: "", }])
  assert_eq(none.rows.length(), 2)
  assert_true(none.note.contains("not a .txt, .log or .jsonl"))
  assert_eq(model_from_files(m, []).note, "Nothing was dropped")
}

///|
test "store: round trip, version, defaults and a corrupt file" {
  let s : Store = {
    url: "http://a/e",
    filter: "tick",
    notes: "héllo ✓\nline 2",
    tray: true,
  }
  let text = store_to_text(s)
  assert_true(text.contains("\"version\": 1"))
  assert_false(text.contains("token"))
  let back = store_load_from_text(Some(text))
  assert_true(back.existed)
  assert_true(back.store == s)
  let none = store_load_from_text(None)
  assert_false(none.existed)
  assert_true(none.store == default_store())
  let bad = store_load_from_text(Some("{ nope"))
  assert_true(bad.existed)
  assert_true(bad.message.contains("unreadable"))
  assert_true(bad.store == default_store())
  // unknown / missing fields fall back to defaults
  assert_true(
    store_load_from_text(Some("{\"url\":\"u\"}")).store ==
    { url: "u", filter: "", notes: "", tray: false, },
  )
  assert_eq(export_file_name("inspect"), "stream-workbench-inspect.txt")
  assert_true(export_text("n", "T", "B").contains("## T\n\nB"))
}

///|
test "format_bytes and the progress bar fraction" {
  assert_eq(format_bytes(0), "0 B")
  assert_eq(format_bytes(1023), "1023 B")
  assert_eq(format_bytes(1536), "1.5 KB")
  assert_eq(format_bytes(5 * 1024 * 1024), "5.0 MB")
  let done = { ..initial_model(), phase: Done, }
  assert_eq(progress_value(done), 1.0)
  assert_eq(
    progress_value({ ..initial_model(), bytes: 9000, total: 100, }),
    1.0,
  )
  assert_eq(progress_value(initial_model()), 0.0)
}

///|
test "the tray spec: icon, menu ids and the running state" {
  let idle = tray_spec(false)
  assert_eq(idle.title, "Luna")
  let icon = idle.icon.unwrap()
  assert_eq(icon.width, 16)
  assert_eq(icon.height, 16)
  assert_eq(icon.rgba.length(), 16 * 16 * 4)
  assert_true(tray_icon_rgba(true) != tray_icon_rgba(false))
  // corners are transparent, the centre is opaque
  assert_eq(icon.rgba[3], b'\x00')
  assert_eq(icon.rgba[(8 * 16 + 8) * 4 + 3], b'\xff')
  assert_eq(idle.menu[0].enabled, true)
  assert_eq(idle.menu[1].enabled, false)
  let running = tray_spec(true)
  assert_eq(running.menu[0].enabled, false)
  assert_eq(running.menu[1].enabled, true)
  assert_true(running.tooltip.contains("streaming"))
  assert_eq(idle.menu[2].id, 0)
}
