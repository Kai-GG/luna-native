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
test "config: defaults, overrides and the per-platform data directory" {
  let c = Config::resolve("linux", env_of([("HOME", "/home/u")]))
  assert_eq(c.api_base, "https://api.github.com")
  assert_true(c.token is None)
  assert_eq(c.data_file(), c.data_dir + "/repo_explorer.json")
  assert_true(c.data_dir.has_prefix("/home/u"))
  let m = Config::resolve("macos", env_of([("HOME", "/Users/u")]))
  assert_eq(
    m.data_dir,
    "/Users/u/Library/Application Support/Luna Repo Explorer",
  )
  let w = Config::resolve(
    "windows",
    env_of([("APPDATA", "C:\\Users\\u\\AppData\\Roaming")]),
  )
  assert_eq(w.data_dir, "C:\\Users\\u\\AppData\\Roaming/Luna Repo Explorer")
  let o = Config::resolve(
    "linux",
    env_of([
      ("LUNA_API_BASE_URL", "http://127.0.0.1:9000///"),
      ("LUNA_DATA_DIR", "/tmp/x"),
      ("GITHUB_TOKEN", "  tok  "),
    ]),
  )
  assert_eq(o.api_base, "http://127.0.0.1:9000")
  assert_eq(o.data_dir, "/tmp/x")
  assert_eq(o.token, Some("tok"))
  assert_eq(o.export_dir(), "/tmp/x/exports")
  // blank values mean "not set"
  let b = Config::resolve(
    "linux",
    env_of([("LUNA_API_BASE_URL", "  "), ("GITHUB_TOKEN", "")]),
  )
  assert_eq(b.api_base, "https://api.github.com")
  assert_true(b.token is None)
  assert_eq(join_path("C:\\d\\", "f.json"), "C:\\d\\f.json")
}

///|
test "repository references: owner/name, URLs and everything that is not one" {
  assert_eq(parse_repo_ref("moonbitlang/core"), Some("moonbitlang/core"))
  assert_eq(parse_repo_ref("  moonbitlang/core \n"), Some("moonbitlang/core"))
  assert_eq(
    parse_repo_ref("https://github.com/Kai-GG/luna-native"),
    Some("Kai-GG/luna-native"),
  )
  assert_eq(parse_repo_ref("github.com/a/b.c.git"), Some("a/b.c"))
  assert_eq(parse_repo_ref("https://github.com/a/b/"), Some("a/b"))
  for
    bad in [
      "", "core", "a/b/c", "a/", "/b", "a b/c", "../x", "a/..", "a/b?x=1", "a/b#c",
    ] {
    assert_true(parse_repo_ref(bad) is None)
  }
}

///|
test "format_count shortens thousands and millions" {
  assert_eq(format_count(0), "0")
  assert_eq(format_count(999), "999")
  assert_eq(format_count(1000), "1.0k")
  assert_eq(format_count(1234), "1.2k")
  assert_eq(format_count(2500000), "2.5M")
}

///|
fn mk_issue(
  n : Int32,
  title : String,
  comments : Int32,
  created : String,
) -> Issue {
  {
    number: n,
    title,
    state: "open",
    comments,
    author: "x",
    label: "",
    created_at: created,
  }
}

///|
fn numbers(list : Array[Issue]) -> Array[Int32] {
  list.map(fn(i) { i.number })
}

///|
test "sorting: newest, most comments and a real A-Z by title (stable on ties)" {
  let a = [
    mk_issue(14, "Crash", 3, "2026-05-02T00:00:00Z"),
    mk_issue(12, "add dark mode", 7, "2026-04-01T00:00:00Z"),
    mk_issue(9, "Docs", 1, "2026-03-01T00:00:00Z"),
    mk_issue(7, "Zebra", 3, "2026-02-01T00:00:00Z"),
    mk_issue(6, "Crasher", 0, "2026-02-01T00:00:00Z"),
  ]
  assert_eq(numbers(sort_issues(a, 0)), [14, 12, 9, 7, 6])
  assert_eq(numbers(sort_issues(a, 1)), [12, 14, 7, 9, 6])
  // "Docs" is shorter than "Crash" but sorts after it; case is ignored
  assert_eq(numbers(sort_issues(a, 2)), [12, 14, 6, 9, 7])
  assert_eq(numbers(visible_issues(a, 2, 3)), [12, 14, 6])
  assert_eq(numbers(sort_issues([], 2)), [])
}

///|
test "the model follows a fetch: begin, events, failure, cancel, dismiss" {
  let info : RepoInfo = {
    full_name: "a/b",
    description: "d",
    stars: 1,
    forks: 2,
    open_issues: 3,
    language: "MoonBit",
    license: "MIT",
    owner: "a",
    avatar_url: "",
    html_url: "",
  }
  let m0 = initial_model()
  assert_eq(model_title(m0), "No repository")
  let m1 = model_begin(m0, "a/b")
  assert_true(m1.loading)
  assert_eq(m1.fetches, 1)
  assert_eq(model_title(m1), "a/b")
  let m2 = model_apply(
    model_apply(m1, Repo(info)),
    Issues([mk_issue(1, "t", 0, "x")]),
  )
  assert_true(model_has_repo(m2))
  assert_eq(m2.issues.length(), 1)
  // refetching the same repository keeps what is shown; another one clears it
  let again = model_begin(m2, "a/b")
  assert_eq(again.issues.length(), 1)
  assert_true(again.repo is Some(_))
  let other = model_begin(m2, "c/d")
  assert_eq(other.issues.length(), 0)
  assert_true(other.repo is None)
  assert_true(other.avatar is None)
  // an avatar that failed leaves the placeholder
  let av = model_apply(model_apply(m2, Avatar(b"png")), AvatarFailed("x"))
  assert_true(av.avatar is None)
  // errors stop the spinner and show a banner that can be dismissed
  let failed = model_apply(m2, Failed(NotFound))
  assert_false(failed.loading)
  assert_true(failed.error.has_prefix("Repository not found"))
  assert_eq(model_dismiss_error(failed).error, "")
  // cancelling is not an error
  let c = model_cancelled(m1)
  assert_false(c.loading)
  assert_eq(c.error, "")
  assert_false(model_apply(m1, Finished).loading)
}

///|
test "errors: HTTP statuses and transport failures become readable messages" {
  let r = fn(status : Int32, headers : Array[(String, String)]) {
    error_of_response(@net.HttpResponse::new(status, headers~))
  }
  assert_true(r(404, []) == NotFound)
  assert_true(r(500, []) == Status(500))
  match
    r(403, [("x-ratelimit-remaining", "0"), ("x-ratelimit-reset", "1893456000")]) {
    RateLimited(d) => assert_true(d.contains("1893456000"))
    _ => abort("403 with an exhausted limit is a rate limit")
  }
  match r(429, [("retry-after", "30")]) {
    RateLimited(d) => assert_true(d.contains("30 s"))
    _ => abort("429 is a rate limit")
  }
  assert_true(FetchError::message(r(403, [])).contains("GITHUB_TOKEN"))
  assert_true(error_of_http(Timeout) == Network("the request timed out"))
  assert_true(error_of_http(Network("dns")) == Network("dns"))
  assert_true(error_of_http(Tls("bad cert")).message().contains("bad cert"))
  assert_true(Decode("x").message().contains("Unexpected response"))
}

///|
test "decoding: repositories and issues, pull requests dropped, odd bodies refused" {
  match parse_repo(fixture_repo_json("http://h", "o/n")) {
    Ok(i) => {
      assert_eq(i.full_name, "o/n")
      assert_eq(i.stars, 1234)
      assert_eq(i.license, "Apache-2.0")
      assert_eq(i.avatar_url, "http://h/avatars/o.png")
    }
    Err(e) => abort(e)
  }
  // a repository without optional fields still decodes
  match parse_repo("{\"full_name\":\"o/n\"}") {
    Ok(i) => {
      assert_eq(i.stars, 0)
      assert_eq(i.language, "")
    }
    Err(e) => abort(e)
  }
  assert_true(parse_repo("<html>") is Err(_))
  assert_true(parse_repo("[1,2]") is Err(_))
  assert_true(parse_repo("{}") is Err(_))
  match parse_issues(fixture_issues_json("all", 30)) {
    Ok(l) => {
      assert_eq(l.length(), 7)
      assert_true(!numbers(l).contains(5))
    }
    Err(e) => abort(e)
  }
  assert_true(parse_issues("{}") is Err(_))
  assert_true(parse_issues("nope") is Err(_))
  assert_eq(parse_issues("[]").unwrap().length(), 0)
}

///|
test "the data file: round trip, clamping, bad shapes and a corrupt file" {
  let s0 = default_store()
  let s = store_set_last_repo(
    store_set_font_pct(
      store_set_limit(
        store_set_sort(
          store_set_issue_state(
            store_with_note(
              store_with_bookmark(store_with_bookmark(s0, "a/b"), "c/d"),
              "a/b",
              "hello\nworld \"q\"",
            ),
            2,
          ),
          1,
        ),
        20,
      ),
      130,
    ),
    "c/d",
  )
  match store_from_text(store_to_text(s)) {
    Ok(back) => assert_true(back == s)
    Err(e) => abort(e)
  }
  // adding a bookmark twice keeps one; removing works; empty notes vanish
  assert_eq(store_with_bookmark(s, "a/b").bookmarks.length(), 2)
  assert_eq(store_without_bookmark(s, "a/b").bookmarks, ["c/d"])
  assert_eq(store_note(store_with_note(s, "a/b", ""), "a/b"), "")
  assert_eq(store_note(s, "missing/x"), "")
  // out-of-range preferences are clamped, unknown indexes fall back
  let text = "{\"version\":1,\"prefs\":{\"font_pct\":900,\"limit\":1,\"sort\":9,\"issue_state\":-1,\"last_repo\":\"x/y\"},\"bookmarks\":[\"ok/repo\",\"not a repo\",3,\"ok/repo\"],\"notes\":{\"a/b\":\"n\",\"c/d\":\"\",\"e/f\":5}}"
  match store_from_text(text) {
    Ok(t) => {
      assert_eq(t.prefs.font_pct, 160)
      assert_eq(t.prefs.limit, 5)
      assert_eq(t.prefs.sort, 0)
      assert_eq(t.prefs.issue_state, 0)
      assert_eq(t.prefs.last_repo, "x/y")
      assert_eq(t.bookmarks, ["ok/repo"])
      assert_eq(t.notes.length(), 1)
    }
    Err(e) => abort(e)
  }
  // a file from a newer or older version without prefs still opens
  assert_true(store_from_text("{}") is Ok(_))
  assert_true(store_from_text("[]") is Err(_))
  assert_true(store_from_text("{ not json") is Err(_))
  let bad = store_load_from_text(Some("garbage"))
  assert_true(bad.existed)
  assert_true(bad.message.contains("unreadable"))
  assert_true(bad.store == default_store())
  let none = store_load_from_text(None)
  assert_false(none.existed)
  assert_eq(initial_repo(default_store(), ["p/q", "r/s"]), "p/q")
  assert_eq(initial_repo(s, ["p/q"]), "c/d")
  assert_eq(export_file_name("a/b.c"), "a-b.c.md")
  assert_true(export_text("a/b", "hi").contains("hi"))
}
