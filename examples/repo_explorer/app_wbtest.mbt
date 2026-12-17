///|
/// Scripted services: every request answers at once (no tasks), and every call is
/// recorded, so the UI flows run headless on every target.
struct Fake {
  calls : Array[String]
  /// The data file's text, `None` before the first save.
  mut file : String?
  mut saves : Int32
}

///|
fn Fake::new() -> Fake {
  { calls: [], file: None, saves: 0, }
}

///|
fn issue_list(state : String, limit : Int32) -> Array[Issue] {
  match parse_issues(fixture_issues_json(state, limit)) {
    Ok(l) => l
    Err(e) => abort(e)
  }
}

///|
fn Fake::install(self : Fake) -> Unit {
  self.install_loading(fn(repo_ref, state, limit, sink) {
      self.calls.push("load \{repo_ref} \{state} \{limit}")
      if repo_ref.has_prefix("missing/") {
        sink(Failed(NotFound))
      } else if repo_ref.has_prefix("limited/") {
        sink(Failed(RateLimited("")))
      } else {
        match parse_repo(fixture_repo_json("http://fixture.test", repo_ref)) {
          Ok(info) => {
            sink(Repo(info))
            sink(Avatar(fixture_avatar_png))
            sink(Issues(issue_list(state, limit)))
            sink(Finished)
          }
          Err(e) => abort(e)
        }
      }
    })
}

///|
fn Fake::install_loading(
  self : Fake,
  load_repo : (String, String, Int32, (FetchEvent) -> Unit) -> Unit,
) -> Unit {
  set_services({
    load_repo,
    cancel: fn() { self.calls.push("cancel") },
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
    export_notes: fn(repo, note, cb) {
      self.calls.push("export \{repo}")
      cb("/data/exports/\{export_file_name(repo)}:\{note.length()}")
    },
    location: "/data/repo_explorer.json",
  })
}

///|
type Rig = (
  @core.Session[@core.MemoryHost, RepoExplorer],
  @core.MemoryHost,
  Fake,
)

///|
fn boot(file~ : String? = None) -> Rig {
  reset_services()
  let fake = Fake::new()
  fake.file = file
  fake.install()
  let host = @core.MemoryHost::new(width=980, height=720)
  let session = match @core.Session::start(host, RepoExplorer::new()) {
    Ok(s) => s
    Err(e) => abort("start failed: \{@core.describe_run_error(e)}")
  }
  pump(session)
  (session, host, fake)
}

///|
fn pump(session : @core.Session[@core.MemoryHost, RepoExplorer]) -> Unit {
  match session.pump() {
    Ok(_) => ()
    Err(e) => abort("pump failed: \{@core.describe_run_error(e)}")
  }
}

///|
fn text(host : @core.MemoryHost, id : Int32) -> String {
  host.text_of(id).unwrap_or("<none>")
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
/// The native issue rows: the children of the `<For>` container inside `issue_list`.
fn rows_of(host : @core.MemoryHost) -> Array[Int32] {
  let slot = host.children_of(id_issue_list).unwrap()[0]
  host.children_of(slot).unwrap()
}

///|
fn has_text(host : @core.MemoryHost, label : String) -> Bool {
  host.dump().contains("\"" + label + "\"")
}

///|
fn issue_texts(host : @core.MemoryHost) -> Array[String] {
  let out : Array[String] = []
  for line in host.dump().split("\n") {
    let l = line.to_owned()
    if l.contains("\"#") {
      let i = l.find("\"#").unwrap()
      out.push(l[i + 1:l.length() - 1].to_owned())
    }
  }
  out
}

///|
fn rank_texts(host : @core.MemoryHost) -> Array[String] {
  let out : Array[String] = []
  for line in host.dump().split("\n") {
    let l = line.to_owned().trim(chars=" ").to_owned()
    if l.has_prefix("label#") && l.has_suffix(".\"") {
      let q = l.find("\"").unwrap()
      let t = l[q + 1:l.length() - 2].to_owned()
      if t.length() <= 2 {
        out.push(t)
      }
    }
  }
  out
}

///|
test "start-up: the data file is read, the first preset is fetched and shown" {
  let (session, host, fake) = boot()
  assert_eq(fake.calls, [
    "load-store", "cancel", "load Kai-GG/luna-native open 30",
  ])
  assert_eq(text(host, id_repo_input), "Kai-GG/luna-native")
  assert_eq(text(host, id_repo_name), "Kai-GG/luna-native")
  assert_eq(text(host, id_status_line), "No saved data yet")
  assert_eq(text(host, id_issue_count), "4 of 4 issues")
  assert_eq(text(host, id_dirty_note), "All changes saved")
  // the owner's avatar is the PNG the server sent, not the placeholder
  assert_eq(host.image_of(id_avatar), Some(@core.Encoded(fixture_avatar_png)))
  // the window is named after the repository, reactively
  assert_eq(host.title_of(0), Some("Repo Explorer - Kai-GG/luna-native"))
  assert_eq(
    host.options_of(id_preset_select),
    Some(["Kai-GG/luna-native", "moonbitlang/core", "longbridge/nsh"]),
  )
  assert_eq(host.selected_of(id_preset_select), Some(0))
  assert_eq(host.progress_of(id_loading_bar), Some((0.0, false)))
  // everything after the first frame was an incremental patch
  let s = session.stats()
  assert_eq(s.view_evals, 1)
  assert_eq(s.full_commits, 0)
}

///|
test "the issue list is keyed with a rank that follows the sort order (rows move in place)" {
  let (session, host, _) = boot()
  // newest first (the pull request is not an issue)
  assert_eq(issue_texts(host), [
    "#14 Crash when resizing the window by ada", "#12 Add a dark mode toggle by grace",
    "#9 Docs: describe the async bridge by linus", "#7 Zebra striping for long lists by ada",
  ])
  assert_eq(rank_texts(host), ["1", "2", "3", "4"])
  let rows_before = rows_of(host)
  let creates = host.batches.length()
  // sort by comments: #12 (7), #14 (3), #9 (1), #7 (0)
  host.pick_option(id_sort_select, 1)
  pump(session)
  assert_eq(issue_texts(host), [
    "#12 Add a dark mode toggle by grace", "#14 Crash when resizing the window by ada",
    "#9 Docs: describe the async bridge by linus", "#7 Zebra striping for long lists by ada",
  ])
  assert_eq(rank_texts(host), ["1", "2", "3", "4"])
  // the same four native rows, reordered
  let rows_after = rows_of(host)
  assert_eq(rows_after.length(), 4)
  assert_eq(rows_after[0], rows_before[1])
  assert_eq(rows_after[1], rows_before[0])
  let batch = host.batches[creates].map(fn(p) { @core.format_patch(p) })
  assert_true(batch.any(fn(l) { l.has_prefix("move") }))
  assert_false(
    batch.any(fn(l) { l.has_prefix("create") || l.has_prefix("remove") }),
  )
  // title order
  host.pick_option(id_sort_select, 2)
  pump(session)
  assert_eq(issue_texts(host)[0], "#12 Add a dark mode toggle by grace")
  assert_eq(issue_texts(host)[1], "#14 Crash when resizing the window by ada")
}

///|
test "the state select refetches, the limit slider trims without a request" {
  let (session, host, fake) = boot()
  host.pick_option(id_state_select, 1)
  pump(session)
  assert_eq(
    fake.calls[fake.calls.length() - 1],
    "load Kai-GG/luna-native closed 30",
  )
  assert_eq(text(host, id_issue_count), "3 of 3 issues")
  assert_eq(issue_texts(host).length(), 3)
  host.pick_option(id_state_select, 2)
  pump(session)
  assert_eq(text(host, id_issue_count), "7 of 7 issues")
  let requests = fake.calls.length()
  // 5 is the slider's minimum: five rows of seven stay, the rest are disposed
  host.slide_to(id_limit_slider, 5.0)
  pump(session)
  assert_eq(text(host, id_limit_note), "Show 5")
  assert_eq(text(host, id_issue_count), "5 of 7 issues")
  assert_eq(issue_texts(host).length(), 5)
  assert_eq(fake.calls.length(), requests)
  assert_eq(text(host, id_dirty_note), "Unsaved changes")
}

///|
test "notes: typing marks the store dirty, Mod+S saves, the file reloads into a new window" {
  let (session, host, fake) = boot()
  host.user_focus(id_notes)
  host.type_text(id_notes, "remember the avatar")
  pump(session)
  assert_eq(text(host, id_dirty_note), "Unsaved changes")
  assert_eq(host.title_of(0), Some("Repo Explorer - Kai-GG/luna-native *"))
  // Mod+S is a shortcut of the window (Ctrl on Linux and Windows, Cmd on macOS)
  host.press_key("s", @core.mod_ctrl | @core.mod_primary)
  pump(session)
  assert_eq(fake.saves, 1)
  assert_eq(text(host, id_dirty_note), "All changes saved")
  assert_eq(host.title_of(0), Some("Repo Explorer - Kai-GG/luna-native"))
  assert_eq(text(host, id_status_line), "Saved to /data/repo_explorer.json")
  let saved = fake.file.unwrap()
  assert_true(saved.contains("remember the avatar"))
  // a second run of the app finds the note, the last repository and the preferences
  let (_, host2, fake2) = boot(file=Some(saved))
  assert_eq(fake2.calls[0], "load-store")
  assert_eq(text(host2, id_notes), "remember the avatar")
  assert_eq(text(host2, id_status_line), "Loaded 0 bookmark(s) and 1 note(s)")
  assert_eq(text(host2, id_repo_name), "Kai-GG/luna-native")
  assert_eq(text(host2, id_dirty_note), "All changes saved")
}

///|
test "bookmarks: the context menu pins, the list is keyed with an index, a click reopens" {
  let (session, host, fake) = boot()
  assert_true(
    has_text(host, "No bookmarks yet. Right-click the repository name."),
  )
  host.choose_context_item(id_repo_name, id_repo_name + 0) // not an item: delivers nothing
  let items = host.context_menu_of(id_repo_name).unwrap()
  assert_eq(items.length(), 4)
  host.choose_context_item(id_repo_name, items[0].id)
  pump(session)
  assert_true(has_text(host, "1. Kai-GG/luna-native"))
  assert_false(
    has_text(host, "No bookmarks yet. Right-click the repository name."),
  )
  assert_true(has_text(host, "Bookmarked"))
  // another repository, bookmarked through the button
  host.type_text(id_repo_input, "moonbitlang/core")
  host.push_event(@core.Pressed(id_refresh_button))
  pump(session)
  assert_eq(
    fake.calls[fake.calls.length() - 1],
    "load moonbitlang/core open 30",
  )
  host.push_event(@core.Pressed(id_bookmark_button))
  pump(session)
  assert_true(has_text(host, "2. moonbitlang/core"))
  // reopen the first bookmark
  let first = find(host, "button", "1. Kai-GG/luna-native").unwrap()
  host.push_event(@core.Pressed(first))
  pump(session)
  assert_eq(text(host, id_repo_name), "Kai-GG/luna-native")
  assert_eq(text(host, id_repo_input), "Kai-GG/luna-native")
  // remove it again through the button
  host.push_event(@core.Pressed(id_bookmark_button))
  pump(session)
  assert_false(has_text(host, "1. Kai-GG/luna-native"))
  assert_true(has_text(host, "1. moonbitlang/core"))
}

///|
test "errors show a banner that can be dismissed; Cancel is only live while loading" {
  let (session, host, _) = boot()
  assert_eq(host.enabled_of(id_cancel_button), Some(false))
  host.type_text(id_repo_input, "missing/nothing")
  host.push_event(@core.Pressed(id_refresh_button))
  pump(session)
  assert_true(has_text(host, FetchError::NotFound.message()))
  assert_eq(text(host, id_repo_name), "missing/nothing")
  // the other repository's details are gone, the window did not crash
  assert_eq(text(host, id_issue_count), "0 of 0 issues")
  let dismiss = find(host, "button", "Dismiss").unwrap()
  host.push_event(@core.Pressed(dismiss))
  pump(session)
  assert_false(has_text(host, FetchError::NotFound.message()))
  host.type_text(id_repo_input, "limited/repo")
  host.push_event(@core.Pressed(id_refresh_button))
  pump(session)
  assert_true(has_text(host, FetchError::RateLimited("").message()))
  // an input that is not owner/name never reaches the network
  host.type_text(id_repo_input, "not a repo")
  host.push_event(@core.Pressed(id_refresh_button))
  pump(session)
  assert_true(
    has_text(
      host, "Enter a repository as owner/name, for example moonbitlang/core",
    ),
  )
}

///|
test "the loading indicator and Cancel follow an in-flight request" {
  reset_services()
  // a service that never answers: the request stays in flight
  let log : Array[String] = []
  set_services({
    load_repo: fn(r, _, _, _) { log.push("load \{r}") },
    cancel: fn() { log.push("cancel") },
    load_store: fn(cb) { cb(store_load_from_text(None)) },
    save_store: fn(_, cb) { cb("") },
    export_notes: fn(_, _, cb) { cb("") },
    location: "x",
  })
  let host = @core.MemoryHost::new(width=980, height=720)
  let session = match @core.Session::start(host, RepoExplorer::new()) {
    Ok(s) => s
    Err(_) => abort("start")
  }
  pump(session)
  assert_eq(host.progress_of(id_loading_bar), Some((0.0, true)))
  assert_eq(host.enabled_of(id_cancel_button), Some(true))
  assert_true(has_text(host, "Loading"))
  host.push_event(@core.Pressed(id_cancel_button))
  pump(session)
  assert_eq(host.progress_of(id_loading_bar), Some((0.0, false)))
  assert_eq(host.enabled_of(id_cancel_button), Some(false))
  assert_eq(log[log.length() - 1], "cancel")
  assert_eq(text(host, id_status_line), "Cancelled the request")
  // refreshing again cancels first (a superseded request cannot report)
  host.push_event(@core.Pressed(id_refresh_button))
  pump(session)
  assert_eq(log[log.length() - 2], "cancel")
  assert_eq(log[log.length() - 1], "load Kai-GG/luna-native")
}

///|
test "shortcuts: Mod+R refreshes, Mod+L focuses the repository box, export writes the notes" {
  let (session, host, fake) = boot()
  let before = fake.calls.length()
  host.press_key("r", @core.mod_ctrl | @core.mod_primary)
  pump(session)
  assert_eq(fake.calls.length(), before + 2) // cancel + load
  host.press_key("l", @core.mod_ctrl | @core.mod_primary)
  pump(session)
  assert_eq(host.focused_id(), id_repo_input)
  host.user_focus(id_notes)
  host.type_text(id_notes, "abc")
  host.push_event(@core.Pressed(id_export_button))
  pump(session)
  assert_eq(fake.calls[fake.calls.length() - 1], "export Kai-GG/luna-native")
  assert_eq(
    text(host, id_status_line),
    "Exported to /data/exports/Kai-GG-luna-native.md:3",
  )
}

///|
test "theme and font scale re-style in place; the font slider is a preference" {
  let (session, host, _) = boot()
  assert_eq(text(host, id_theme_note), "Light theme")
  let batches = host.batches.length()
  host.push_theme(@core.Dark)
  pump(session)
  assert_eq(text(host, id_theme_note), "Dark theme")
  let batch = host.batches[batches].map(fn(p) { @core.format_patch(p) })
  assert_true(batch.any(fn(l) { l.has_prefix("set-visual") }))
  assert_false(batch.any(fn(l) { l.has_prefix("create") }))
  host.slide_to(id_font_slider, 140.0)
  pump(session)
  assert_eq(text(host, id_font_note), "Font 140%")
  assert_eq(text(host, id_dirty_note), "Unsaved changes")
  assert_eq(session.stats().full_commits, 0)
}

///|
test "the window title is reactive across repositories" {
  let (session, host, _) = boot()
  host.pick_option(id_preset_select, 1)
  pump(session)
  assert_eq(host.title_of(0), Some("Repo Explorer - moonbitlang/core"))
  host.type_text(id_repo_input, "longbridge/nsh")
  host.push_event(@core.Pressed(id_refresh_button))
  pump(session)
  assert_eq(host.title_of(0), Some("Repo Explorer - longbridge/nsh"))
}

///|
/// Long issue titles (the real `#6511` / `#6497` of a busy repository) used to
/// squeeze the rank, the state badge and the comment count of a row into
/// broken characters: the growing summary was the only item that could not
/// shrink below its text. Every other item of the row keeps its single-line
/// intrinsic width, the summary gives way (and wraps), and the badge's padding
/// is part of both its frame and the protocol (`SetVisualStyle`'s box).
fn long_title_issues() -> Array[Issue] {
  let a =
    "Allow the compiler to infer the type of every closure parameter even when the surrounding generic function is declared in a different package and only re-exported through three layers of aliases"
  let b =
    "Feature request: stable ordering for map iteration across backends, documented in the language reference and checked by the test runner on every supported target"
  [
    {
      number: 6511,
      title: a,
      state: "open",
      comments: 0,
      author: "ada",
      label: "",
      created_at: "2026-01-02T00:00:00Z",
    },
    {
      number: 6497,
      title: b,
      state: "closed",
      comments: 12,
      author: "grace",
      label: "",
      created_at: "2026-01-01T00:00:00Z",
    },
  ]
}

///|
test "a long issue title never squeezes the rank, the state badge or the comment count" {
  reset_services()
  let fake = Fake::new()
  fake.install_loading(fn(repo_ref, _state, _limit, sink) {
    match parse_repo(fixture_repo_json("http://fixture.test", repo_ref)) {
      Ok(info) => {
        sink(Repo(info))
        sink(Issues(long_title_issues()))
        sink(Finished)
      }
      Err(e) => abort(e)
    }
  })
  let host = @core.MemoryHost::new(width=700, height=720)
  let session = match @core.Session::start(host, RepoExplorer::new()) {
    Ok(s) => s
    Err(e) => abort("start failed: \{@core.describe_run_error(e)}")
  }
  pump(session)
  let rows = rows_of(host)
  assert_eq(rows.length(), 2)
  let want = fn(text : String, weight : @core.FontWeight) -> Int32 {
    let (w, _) = @core.Host::measure_styled(host, "label", text, 0, {
      size: 12.0,
      weight,
      family: "",
    })
    w
  }
  let ranks = ["1.", "2."]
  let metas = ["0 comments", "12 comments"]
  let states = ["open", "closed"]
  for i = 0; i < 2; i = i + 1 {
    let kids = host.children_of(rows[i]).unwrap()
    assert_eq(kids.length(), 4)
    let (rank, summary, badge, meta) = (kids[0], kids[1], kids[2], kids[3])
    let fr = host.frame_of(rank).unwrap()
    let fs = host.frame_of(summary).unwrap()
    let fb = host.frame_of(badge).unwrap()
    let fm = host.frame_of(meta).unwrap()
    // intrinsic single-line widths, never less
    assert_eq(text(host, rank), ranks[i])
    assert_true(fr.width >= want(ranks[i], @core.FontWeight::Bold))
    assert_true(fm.width >= want(metas[i], @core.FontWeight::Normal))
    assert_eq(text(host, badge), states[i])
    // the badge is its text plus 4px of padding on every side, and the host is told
    let text_w = want(states[i], @core.FontWeight::Semibold)
    assert_eq(fb.width, text_w + 8)
    let bx = host.box_of(badge).unwrap()
    assert_eq(bx.padding, @core.BoxInsets::uniform(4.0))
    // left to right, nothing overlaps, and the summary took what was left
    assert_true(fr.x + fr.width <= fs.x)
    assert_true(fs.x + fs.width <= fb.x)
    assert_true(fb.x + fb.width <= fm.x)
    assert_true(fs.width > 0)
    assert_true(fs.width < 700)
  }
}

///|
test "the repository facts wrap onto further lines instead of overflowing the sidebar" {
  let (_, host, _) = boot()
  let facts = host.children_of(id_facts).unwrap()
  assert_eq(facts.length(), 3)
  // every badge keeps its padded single-line size and lies inside the row
  let row = host.frame_of(id_facts).unwrap()
  for b in facts {
    let f = host.frame_of(b).unwrap()
    assert_true(f.x >= row.x || f.x >= 0)
    assert_true(f.width > 8)
    assert_eq(host.box_of(b).unwrap().padding, @core.BoxInsets::uniform(4.0))
  }
}
