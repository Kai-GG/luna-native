///|
/// The GitHub Repo Explorer's data model: what the API returns, what the UI
/// shows while a request runs, and the pure functions that turn one into the
/// other. Everything here is plain MoonBit with no I/O, so it is tested on
/// every target; `fetch.mbt` does the HTTP and `store.mbt` the persistence.

///|
/// A repository as `GET /repos/{owner}/{repo}` describes it (the fields the
/// app uses).
#derive(Eq)
pub(all) struct RepoInfo {
  full_name : String
  description : String
  stars : Int32
  forks : Int32
  open_issues : Int32
  language : String
  license : String
  owner : String
  avatar_url : String
  html_url : String
}

///|
/// An issue of `GET /repos/{owner}/{repo}/issues` (pull requests, which the
/// API mixes in, are dropped when parsing).
#derive(Eq)
pub(all) struct Issue {
  number : Int32
  title : String
  state : String
  comments : Int32
  author : String
  /// First label, `""` when there is none.
  label : String
  created_at : String
}

///|
/// Why a fetch failed, from the user's point of view.
#derive(Eq)
pub(all) enum FetchError {
  /// HTTP 404: no such repository.
  NotFound
  /// HTTP 403/429 from the API; the text names the limit when the headers do.
  RateLimited(String)
  /// Any other non-2xx status.
  Status(Int32)
  /// The exchange itself failed (DNS, connect, TLS, timeout, policy).
  Network(String)
  /// A 2xx whose body was not what GitHub documents.
  Decode(String)
}

///|
pub fn FetchError::message(self : FetchError) -> String {
  match self {
    NotFound =>
      "Repository not found (HTTP 404). Check the owner/name and try again."
    RateLimited(detail) =>
      "GitHub API rate limit reached (HTTP 403/429). \{detail}Wait a while, or set GITHUB_TOKEN for a higher limit."
    Status(code) => "GitHub answered with HTTP \{code}."
    Network(msg) => "Network error: \{msg}"
    Decode(msg) => "Unexpected response from the server: \{msg}"
  }
}

///|
/// What a running fetch reports, in order: `Repo`, `Avatar` (or
/// `AvatarFailed`), `Issues`, then `Finished`; `Failed` ends it early.
#derive(Eq)
pub(all) enum FetchEvent {
  Repo(RepoInfo)
  Issues(Array[Issue])
  Avatar(Bytes)
  AvatarFailed(String)
  Failed(FetchError)
  Finished
}

///|
/// What the window shows of the current fetch.
#derive(Eq)
pub(all) struct Model {
  /// The `owner/name` being viewed (what notes attach to); `""` before the
  /// first fetch.
  target : String
  repo : RepoInfo?
  issues : Array[Issue]
  avatar : Bytes?
  /// A request is in flight.
  loading : Bool
  /// The banner text, `""` when there is no error.
  error : String
  /// How many fetches were started (tests and the status line use it).
  fetches : Int32
}

///|
pub fn initial_model() -> Model {
  {
    target: "",
    repo: None,
    issues: [],
    avatar: None,
    loading: false,
    error: "",
    fetches: 0,
  }
}

///|
/// A new fetch of `target` starts: what was shown for another repository goes,
/// the banner clears and the indicator turns on.
pub fn model_begin(m : Model, target : String) -> Model {
  let same = m.target == target
  {
    target,
    repo: if same {
      m.repo
    } else {
      None
    },
    issues: if same {
      m.issues
    } else {
      []
    },
    avatar: if same {
      m.avatar
    } else {
      None
    },
    loading: true,
    error: "",
    fetches: m.fetches + 1,
  }
}

///|
/// The user pressed Cancel: nothing more is coming and no error is shown.
pub fn model_cancelled(m : Model) -> Model {
  { ..m, loading: false, }
}

///|
pub fn model_dismiss_error(m : Model) -> Model {
  { ..m, error: "", }
}

///|
/// Fold one event of the running fetch into the model.
pub fn model_apply(m : Model, ev : FetchEvent) -> Model {
  match ev {
    Repo(info) => { ..m, repo: Some(info), error: "", }
    Issues(list) => { ..m, issues: list, }
    Avatar(bytes) => { ..m, avatar: Some(bytes), }
    AvatarFailed(_) => { ..m, avatar: None, }
    Failed(e) => { ..m, loading: false, error: e.message(), }
    Finished => { ..m, loading: false, }
  }
}

///|
pub fn model_has_repo(m : Model) -> Bool {
  m.repo is Some(_)
}

///|
pub fn model_title(m : Model) -> String {
  match m.repo {
    Some(r) => r.full_name
    None => if m.target == "" { "No repository" } else { m.target }
  }
}

///|
/// The picture for `<Image src=...>`: the downloaded avatar, or a small grey
/// placeholder while there is none (or it could not be decoded).
pub fn avatar_source(avatar : Bytes?) -> @core.ImageSource {
  match avatar {
    Some(b) => @core.Encoded(b)
    None => placeholder_avatar()
  }
}

///|
/// An 8x8 neutral square, drawn when no avatar is available.
pub fn placeholder_avatar() -> @core.ImageSource {
  let buf : Array[Byte] = Array::make(8 * 8 * 4, b'\x00')
  for i in 0..<64 {
    let edge = i % 8 == 0 || i % 8 == 7 || i / 8 == 0 || i / 8 == 7
    let v : Byte = if edge { b'\x9c' } else { b'\xc8' }
    buf[i * 4] = v
    buf[i * 4 + 1] = v
    buf[i * 4 + 2] = v
    buf[i * 4 + 3] = b'\xff'
  }
  @core.Rgba(8, 8, Bytes::from_array(buf))
}

///|
/// `1234` -> `1.2k`, `15` -> `15`.
pub fn format_count(n : Int32) -> String {
  if n >= 1000000 {
    "\{n / 1000000}.\{n % 1000000 / 100000}M"
  } else if n >= 1000 {
    "\{n / 1000}.\{n % 1000 / 100}k"
  } else {
    n.to_string()
  }
}

///|
/// How the issues are ordered: 0 newest first, 1 most comments, 2 title A-Z.
pub let sort_names : Array[String] = ["Newest", "Most comments", "Title A-Z"]

///|
/// The issues in `mode` order (stable: equal keys keep their API order). The
/// list is a new array, so the keyed `<For>` sees a reorder, not new rows.
pub fn sort_issues(issues : Array[Issue], mode : Int32) -> Array[Issue] {
  let out : Array[Issue] = []
  for it in issues {
    let mut i = out.length()
    while i > 0 && issue_before(it, out[i - 1], mode) {
      i -= 1
    }
    out.insert(i, it)
  }
  out
}

///|
fn issue_before(a : Issue, b : Issue, mode : Int32) -> Bool {
  match mode {
    1 => a.comments > b.comments
    2 => text_before(a.title.to_lower(), b.title.to_lower())
    _ =>
      a.created_at > b.created_at ||
      (a.created_at == b.created_at && a.number > b.number)
  }
}

///|
/// Dictionary order by code unit. `String`'s own `<` orders by length first
/// on this toolchain, which is not what a reader means by "A-Z".
fn text_before(a : String, b : String) -> Bool {
  let n = if a.length() < b.length() { a.length() } else { b.length() }
  for i = 0; i < n; i = i + 1 {
    let x = a.code_unit_at(i).to_int()
    let y = b.code_unit_at(i).to_int()
    if x != y {
      return x < y
    }
  }
  a.length() < b.length()
}

///|
/// The one-line summary of an issue row.
pub fn issue_summary(i : Issue) -> String {
  let who = if i.author == "" { "" } else { " by \{i.author}" }
  "#\{i.number} \{i.title}\{who}"
}

///|
pub fn issue_meta(i : Issue) -> String {
  "\{i.comments} comments"
}

///|
/// `owner/name` of a user's text, or `None`. Accepts `owner/name`, a
/// `github.com/owner/name` URL and surrounding blanks; owner and name use
/// the characters GitHub allows (letters, digits, `-`, `_`, `.`).
pub fn parse_repo_ref(text : String) -> String? {
  let mut t = text.trim(chars=" \t\r\n").to_owned()
  for prefix in ["https://github.com/", "http://github.com/", "github.com/"] {
    if t.has_prefix(prefix) {
      t = t[prefix.length():].to_owned()
      break
    }
  }
  if t.has_suffix("/") {
    t = t[:t.length() - 1].to_owned()
  }
  if t.has_suffix(".git") {
    t = t[:t.length() - 4].to_owned()
  }
  let parts = t.split("/").map(fn(s) { s.to_owned() }).collect()
  if parts.length() != 2 {
    return None
  }
  for p in parts {
    if p == "" || p == "." || p == ".." {
      return None
    }
    for c in p {
      let ok = (c >= 'a' && c <= 'z') ||
        (c >= 'A' && c <= 'Z') ||
        (c >= '0' && c <= '9') ||
        c == '-' ||
        c == '_' ||
        c == '.'
      if !ok {
        return None
      }
    }
  }
  Some(parts[0] + "/" + parts[1])
}

///|
/// The index of `text` (as a repo reference) among `presets`, `-1` if it is
/// not one of them: what the preset `<Select>` shows.
pub fn preset_index(text : String, presets : Array[String]) -> Int32 {
  match parse_repo_ref(text) {
    Some(r) => {
      for i in 0..<presets.length() {
        if presets[i].to_lower() == r.to_lower() {
          return i
        }
      }
      -1
    }
    None => -1
  }
}

///|
/// `"open"`, `"closed"` or `"all"` for the issue-state `<Select>` index.
pub let state_names : Array[String] = ["open", "closed", "all"]

///|
pub fn state_name(index : Int32) -> String {
  if index >= 0 && index < state_names.length() {
    state_names[index]
  } else {
    "open"
  }
}

///|
/// The smallest and largest number of issues per page the slider offers.
pub let limit_min : Int32 = 5

///|
pub let limit_max : Int32 = 30

///|
pub fn clamp_limit(n : Int32) -> Int32 {
  let stepped = (n + 2) / 5 * 5
  if stepped < limit_min {
    limit_min
  } else if stepped > limit_max {
    limit_max
  } else {
    stepped
  }
}

///|
/// UI font scale in percent: 80..160 in steps of 10.
pub fn clamp_font_pct(n : Int32) -> Int32 {
  let stepped = (n + 5) / 10 * 10
  if stepped < 80 {
    80
  } else if stepped > 160 {
    160
  } else {
    stepped
  }
}

///|
/// `owner/name` of the text, or `""` when it is not one (`parse_repo_ref` for
/// callers that cannot match on an `Option`, such as `app.luna.tsx`).
pub fn repo_ref_or_empty(text : String) -> String {
  parse_repo_ref(text).unwrap_or("")
}

///|
/// A problem that is not a fetch failure (for example an unusable input) shown
/// in the banner.
pub fn model_failed(m : Model, text : String) -> Model {
  { ..m, loading: false, error: text, }
}

///|
/// The sorted issues, at most `limit` of them: what the list shows.
pub fn visible_issues(
  issues : Array[Issue],
  mode : Int32,
  limit : Int32,
) -> Array[Issue] {
  let sorted = sort_issues(issues, mode)
  if sorted.length() > limit {
    sorted[:limit].to_owned()
  } else {
    sorted
  }
}

///|
/// The status chip's text and tone for the current fetch.
pub fn status_label(m : Model) -> String {
  if m.loading {
    "Loading"
  } else if m.error != "" {
    "Error"
  } else if m.repo is Some(_) {
    "Ready"
  } else {
    "Idle"
  }
}

///|
pub fn status_tone(m : Model) -> String {
  if m.loading {
    "info"
  } else if m.error != "" {
    "danger"
  } else if m.repo is Some(_) {
    "ok"
  } else {
    "neutral"
  }
}

///|
/// `base` scaled by a percentage (the UI font scale preference).
pub fn scaled(base : Double, pct : Int32) -> Double {
  base * pct.to_double() / 100.0
}

///|
/// Chip colours by tone: `(background, foreground)` for light and dark themes.
pub fn tone_bg(tone : String, dark : Bool) -> @core.Color {
  match (tone, dark) {
    ("ok", false) => @core.Color::rgb(220, 252, 231)
    ("ok", true) => @core.Color::rgb(20, 83, 45)
    ("danger", false) => @core.Color::rgb(254, 226, 226)
    ("danger", true) => @core.Color::rgb(127, 29, 29)
    ("info", false) => @core.Color::rgb(219, 234, 254)
    ("info", true) => @core.Color::rgb(30, 58, 138)
    ("done", false) => @core.Color::rgb(237, 233, 254)
    ("done", true) => @core.Color::rgb(76, 29, 149)
    (_, false) => @core.Color::rgb(229, 231, 235)
    (_, true) => @core.Color::rgb(55, 65, 81)
  }
}

///|
pub fn tone_fg(tone : String, dark : Bool) -> @core.Color {
  match (tone, dark) {
    ("ok", false) => @core.Color::rgb(22, 101, 52)
    ("ok", true) => @core.Color::rgb(187, 247, 208)
    ("danger", false) => @core.Color::rgb(153, 27, 27)
    ("danger", true) => @core.Color::rgb(254, 202, 202)
    ("info", false) => @core.Color::rgb(30, 64, 175)
    ("info", true) => @core.Color::rgb(191, 219, 254)
    ("done", false) => @core.Color::rgb(91, 33, 182)
    ("done", true) => @core.Color::rgb(221, 214, 254)
    (_, false) => @core.Color::rgb(55, 65, 81)
    (_, true) => @core.Color::rgb(229, 231, 235)
  }
}

///|
pub fn repo_description(r : RepoInfo?) -> String {
  match r {
    Some(i) =>
      if i.description == "" {
        "(no description)"
      } else {
        i.description
      }
    None => "Choose a repository and press Refresh"
  }
}

///|
pub fn repo_stars(r : RepoInfo?) -> String {
  match r {
    Some(i) => format_count(i.stars)
    None => "-"
  }
}

///|
pub fn repo_forks(r : RepoInfo?) -> String {
  match r {
    Some(i) => format_count(i.forks)
    None => "-"
  }
}

///|
pub fn repo_open_issues(r : RepoInfo?) -> String {
  match r {
    Some(i) => format_count(i.open_issues)
    None => "-"
  }
}

///|
pub fn repo_language(r : RepoInfo?) -> String {
  match r {
    Some(i) => if i.language == "" { "no language" } else { i.language }
    None => "language"
  }
}

///|
pub fn repo_license(r : RepoInfo?) -> String {
  match r {
    Some(i) => if i.license == "" { "no license" } else { i.license }
    None => "license"
  }
}
