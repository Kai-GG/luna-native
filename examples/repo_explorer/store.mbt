///|
/// What the app keeps between runs: bookmarks, one note per repository and
/// the interface preferences. It is one small JSON file
/// (`repo_explorer.json` in the data directory); this file is the pure part
/// (encode, decode, edit), `services.mbt` reads and writes the file.

///|
#derive(Eq)
pub(all) struct Prefs {
  /// UI font scale in percent (80..160, steps of 10).
  font_pct : Int32
  /// Issue state filter index (`state_names`).
  issue_state : Int32
  /// Issues per page (5..30, steps of 5).
  limit : Int32
  /// Sort mode index (`sort_names`).
  sort : Int32
  /// The repository open when the app last ran.
  last_repo : String
}

///|
#derive(Eq)
pub(all) struct Store {
  /// Pinned `owner/name`s in the order they were added.
  bookmarks : Array[String]
  /// `(owner/name, text)`; a repository with an empty note has no entry.
  notes : Array[(String, String)]
  prefs : Prefs
}

///|
pub fn default_prefs() -> Prefs {
  { font_pct: 100, issue_state: 0, limit: 10, sort: 0, last_repo: "", }
}

///|
pub fn default_store() -> Store {
  { bookmarks: [], notes: [], prefs: default_prefs(), }
}

///|
/// The file format version; bumped when a field changes meaning.
pub let store_version : Int32 = 1

///|
/// The JSON text of a store (stable key order, two-space indent).
pub fn store_to_text(s : Store) -> String {
  let notes : Map[String, Json] = Map([])
  for n in s.notes {
    notes[n.0] = Json::string(n.1)
  }
  let prefs : Map[String, Json] = Map([])
  prefs["font_pct"] = Json::number(s.prefs.font_pct.to_double())
  prefs["issue_state"] = Json::number(s.prefs.issue_state.to_double())
  prefs["limit"] = Json::number(s.prefs.limit.to_double())
  prefs["sort"] = Json::number(s.prefs.sort.to_double())
  prefs["last_repo"] = Json::string(s.prefs.last_repo)
  let root : Map[String, Json] = Map([])
  root["version"] = Json::number(store_version.to_double())
  root["bookmarks"] = Json::array(s.bookmarks.map(fn(b) { Json::string(b) }))
  root["notes"] = Json::object(notes)
  root["prefs"] = Json::object(prefs)
  Json::object(root).stringify(indent=2) + "\n"
}

///|
fn json_int(j : Json?, fallback : Int32) -> Int32 {
  match j {
    Some(Number(n, ..)) => n.to_int()
    _ => fallback
  }
}

///|
fn json_str(j : Json?, fallback : String) -> String {
  match j {
    Some(String(s)) => s
    _ => fallback
  }
}

///|
/// Decode a store. Missing or mistyped fields fall back to their defaults
/// (an older or hand-edited file still opens); text that is not a JSON object
/// is an error and `Err` carries why.
pub fn store_from_text(text : String) -> Result[Store, String] {
  let json = @json.parse(text) catch {
    e => return Err("not valid JSON (\{e})")
  }
  match json {
    Object(root) => {
      let d = default_prefs()
      let prefs = match root.get("prefs") {
        Some(Object(p)) =>
          {
            font_pct: clamp_font_pct(json_int(p.get("font_pct"), d.font_pct)),
            issue_state: {
              let i = json_int(p.get("issue_state"), d.issue_state)
              if i >= 0 && i < state_names.length() {
                i
              } else {
                d.issue_state
              }
            },
            limit: clamp_limit(json_int(p.get("limit"), d.limit)),
            sort: {
              let i = json_int(p.get("sort"), d.sort)
              if i >= 0 && i < sort_names.length() {
                i
              } else {
                d.sort
              }
            },
            last_repo: json_str(p.get("last_repo"), d.last_repo),
          }
        _ => d
      }
      let bookmarks : Array[String] = []
      match root.get("bookmarks") {
        Some(Array(items)) =>
          for it in items {
            match it {
              String(s) =>
                match parse_repo_ref(s) {
                  Some(r) => if !bookmarks.contains(r) { bookmarks.push(r) }
                  None => ()
                }
              _ => ()
            }
          }
        _ => ()
      }
      let notes : Array[(String, String)] = []
      match root.get("notes") {
        Some(Object(m)) =>
          for k, v in m {
            match v {
              String(t) => if t != "" { notes.push((k, t)) }
              _ => ()
            }
          }
        _ => ()
      }
      notes.sort_by(fn(a, b) { a.0.compare(b.0) })
      Ok({ bookmarks, notes, prefs, })
    }
    _ => Err("the top level is not a JSON object")
  }
}

///|
/// The note of `repo`, `""` if it has none.
pub fn store_note(s : Store, repo : String) -> String {
  for n in s.notes {
    if n.0 == repo {
      return n.1
    }
  }
  ""
}

///|
/// `s` with the note of `repo` set to `text` (an empty text removes it).
pub fn store_with_note(s : Store, repo : String, text : String) -> Store {
  if repo == "" {
    return s
  }
  let notes : Array[(String, String)] = []
  let mut placed = false
  for n in s.notes {
    if n.0 == repo {
      if text != "" {
        notes.push((repo, text))
      }
      placed = true
    } else {
      notes.push(n)
    }
  }
  if !placed && text != "" {
    notes.push((repo, text))
  }
  notes.sort_by(fn(a, b) { a.0.compare(b.0) })
  { ..s, notes, }
}

///|
pub fn store_is_bookmarked(s : Store, repo : String) -> Bool {
  s.bookmarks.contains(repo)
}

///|
pub fn store_with_bookmark(s : Store, repo : String) -> Store {
  if repo == "" || s.bookmarks.contains(repo) {
    s
  } else {
    { ..s, bookmarks: [..s.bookmarks, repo], }
  }
}

///|
pub fn store_without_bookmark(s : Store, repo : String) -> Store {
  { ..s, bookmarks: s.bookmarks.filter(fn(b) { b != repo }), }
}

///|
pub fn store_set_issue_state(s : Store, i : Int32) -> Store {
  {
    ..s,
    prefs: {
      ..s.prefs,
      issue_state: if i >= 0 && i < state_names.length() {
        i
      } else {
        0
      },
    },
  }
}

///|
pub fn store_set_sort(s : Store, i : Int32) -> Store {
  {
    ..s,
    prefs: {
      ..s.prefs,
      sort: if i >= 0 && i < sort_names.length() {
        i
      } else {
        0
      },
    },
  }
}

///|
pub fn store_set_limit(s : Store, n : Int32) -> Store {
  { ..s, prefs: { ..s.prefs, limit: clamp_limit(n), }, }
}

///|
pub fn store_set_font_pct(s : Store, n : Int32) -> Store {
  { ..s, prefs: { ..s.prefs, font_pct: clamp_font_pct(n), }, }
}

///|
pub fn store_set_last_repo(s : Store, repo : String) -> Store {
  { ..s, prefs: { ..s.prefs, last_repo: repo, }, }
}

///|
/// What reading the data file produced: a store (the default one when there
/// is no file yet or it cannot be used) and a one-line message for the
/// status bar (`""` when nothing is worth saying).
#derive(Eq)
pub(all) struct StoreLoad {
  store : Store
  message : String
  /// The file existed.
  existed : Bool
}

///|
pub fn store_load_from_text(text : String?) -> StoreLoad {
  match text {
    None =>
      { store: default_store(), message: "No saved data yet", existed: false, }
    Some(t) =>
      match store_from_text(t) {
        Ok(s) =>
          {
            store: s,
            message: "Loaded \{s.bookmarks.length()} bookmark(s) and \{s.notes.length()} note(s)",
            existed: true,
          }
        Err(e) =>
          {
            store: default_store(),
            message: "The data file was unreadable (\{e}); starting fresh",
            existed: true,
          }
      }
  }
}

///|
/// The repository to open at start: the last one, or the first preset.
pub fn initial_repo(s : Store, presets : Array[String]) -> String {
  if s.prefs.last_repo != "" {
    s.prefs.last_repo
  } else if presets.length() > 0 {
    presets[0]
  } else {
    ""
  }
}

///|
/// The notes of one repository as a Markdown file for Export.
pub fn export_text(repo : String, note : String) -> String {
  "# Notes on \{repo}\n\n\{note}\n"
}

///|
/// A file name for an export: `owner-name.md`.
pub fn export_file_name(repo : String) -> String {
  let sb = StringBuilder()
  for c in repo {
    sb.write_char(if c == '/' { '-' } else { c })
  }
  sb.to_string() + ".md"
}
