///|
/// The Luna Stream & Log Workbench's data model: the rows the list shows
/// (server-sent events, streamed lines, benchmark rows and dropped files), what
/// the connection is doing, and the pure functions that turn one into the
/// other. No I/O here, so it is tested on every target; `stream.mbt` does the
/// streaming HTTP, `store.mbt` the persistence, `hooks.mbt` the seam to both.

///|
/// One line of the list. `id` grows with arrival order (the list's key, and
/// what the selection holds); `src` says where it came from.
#derive(Eq)
pub(all) struct Row {
  id : Int32
  /// `"sse"`, `"line"`, `"bench"` or `"file"`.
  src : String
  /// The SSE event name, the log level of a bench / file line, `"line"` for a
  /// streamed line.
  kind : String
  text : String
}

///|
#derive(Eq)
pub(all) enum Phase {
  Idle
  Connecting
  Streaming
  Done
  Failed
  Cancelled
}

///|
/// Most rows the list keeps; older ones are dropped first.
pub let max_rows : Int32 = 200000

///|
#derive(Eq)
pub(all) struct Model {
  rows : Array[Row]
  next_id : Int32
  phase : Phase
  /// Events / lines received by the current (or last) connection.
  events : Int32
  /// Body bytes received by the current (or last) connection.
  bytes : Int32
  /// The declared body size, `-1` when the server did not say.
  total : Int32
  /// The banner text, `""` when there is no error.
  error : String
  /// Connections started so far.
  runs : Int32
  /// What was connected to last.
  source : String
  /// Where the rows came from last, for the status line.
  note : String
}

///|
pub fn initial_model() -> Model {
  {
    rows: [],
    next_id: 1,
    phase: Idle,
    events: 0,
    bytes: 0,
    total: -1,
    error: "",
    runs: 0,
    source: "",
    note: "",
  }
}

///|
/// What a running connection reports, in order: `Opened` (the response head),
/// any number of `Items` and `Progress`, then `Finished` or `Failed`.
/// `Stopped` is what the Stop button produces (the stream is dropped, so the
/// model does it itself, see `model_cancelled`).
#derive(Eq)
pub(all) enum StreamEvent {
  /// HTTP status, content type, declared body size (`-1` = unknown).
  Opened(Int32, String, Int32)
  /// `(kind, text)` pairs completed by one chunk.
  Items(Array[(String, String)])
  /// Bytes received so far, and the declared total (`-1` = unknown).
  Progress(Int32, Int32)
  Finished
  Failed(String)
}

///|
/// A new connection to `url` starts: counters reset, the banner clears. The
/// rows stay (a reconnect appends to what is on screen); `Clear` empties them.
pub fn model_begin(m : Model, url : String) -> Model {
  {
    ..m,
    phase: Connecting,
    events: 0,
    bytes: 0,
    total: -1,
    error: "",
    runs: m.runs + 1,
    source: url,
    note: "Connecting to \{url}",
  }
}

///|
fn append_rows(
  m : Model,
  src : String,
  items : Array[(String, String)],
) -> Model {
  let rows = m.rows.copy()
  let mut id = m.next_id
  for it in items {
    rows.push({ id, src, kind: it.0, text: it.1, })
    id += 1
  }
  let kept = if rows.length() > max_rows {
    Array::from_iter(rows[rows.length() - max_rows:].iter())
  } else {
    rows
  }
  { ..m, rows: kept, next_id: id, }
}

///|
/// Apply one report of the running connection.
pub fn model_apply(m : Model, ev : StreamEvent) -> Model {
  match ev {
    Opened(status, ctype, total) =>
      if status >= 200 && status < 300 {
        {
          ..m,
          phase: Streaming,
          total,
          note: "Streaming \{ctype} from \{m.source}",
        }
      } else {
        {
          ..m,
          phase: Failed,
          error: "The server answered HTTP \{status}.",
          note: "Failed",
        }
      }
    Items(items) => {
      let src = if items.length() > 0 && items[0].0 == "line" {
        "line"
      } else {
        "sse"
      }
      let next = append_rows(m, src, items)
      { ..next, events: m.events + items.length(), }
    }
    Progress(received, total) => { ..m, bytes: received, total, }
    Finished =>
      if m.phase == Failed || m.phase == Cancelled {
        m
      } else {
        {
          ..m,
          phase: Done,
          note: "Stream finished: \{m.events} events, \{m.bytes} bytes",
        }
      }
    Failed(msg) =>
      if m.phase == Cancelled {
        m
      } else {
        { ..m, phase: Failed, error: msg, note: "Failed", }
      }
  }
}

///|
pub fn model_cancelled(m : Model) -> Model {
  if m.phase == Connecting || m.phase == Streaming {
    { ..m, phase: Cancelled, note: "Stopped after \{m.events} events", }
  } else {
    m
  }
}

///|
pub fn model_failed(m : Model, msg : String) -> Model {
  { ..m, phase: Failed, error: msg, }
}

///|
pub fn model_dismiss_error(m : Model) -> Model {
  { ..m, error: "", }
}

///|
pub fn model_clear(m : Model) -> Model {
  { ..m, rows: [], events: 0, bytes: 0, total: -1, note: "Cleared the list", }
}

///|
/// Replace the rows by `items` of `src` (the benchmark button, a loaded
/// file). The ids keep growing so a selection never points at a new row.
pub fn model_load(
  m : Model,
  src : String,
  items : Array[(String, String)],
  note : String,
) -> Model {
  let empty = { ..m, rows: [], }
  { ..append_rows(empty, src, items), note, }
}

///|
/// Add rows to the end (dropped files after the first).
pub fn model_add(
  m : Model,
  src : String,
  items : Array[(String, String)],
  note : String,
) -> Model {
  { ..append_rows(m, src, items), note, }
}

///|
pub fn is_running(m : Model) -> Bool {
  m.phase == Connecting || m.phase == Streaming
}

///|
pub fn phase_label(m : Model) -> String {
  match m.phase {
    Idle => "Idle"
    Connecting => "Connecting"
    Streaming => "Streaming"
    Done => "Done"
    Failed => "Failed"
    Cancelled => "Stopped"
  }
}

///|
pub fn phase_tone(m : Model) -> String {
  match m.phase {
    Idle => "neutral"
    Connecting => "info"
    Streaming => "ok"
    Done => "done"
    Failed => "danger"
    Cancelled => "neutral"
  }
}

///|
/// The progress bar fraction (0 while the total is unknown).
pub fn progress_value(m : Model) -> Double {
  if m.total > 0 {
    let v = m.bytes.to_double() / m.total.to_double()
    if v > 1.0 {
      1.0
    } else {
      v
    }
  } else if m.phase == Done {
    1.0
  } else {
    0.0
  }
}

///|
/// The bar is a sweeping one while a connection is open with no known size.
pub fn progress_indeterminate(m : Model) -> Bool {
  is_running(m) && m.total <= 0
}

///|
pub fn format_bytes(n : Int32) -> String {
  if n < 1024 {
    "\{n} B"
  } else if n < 1024 * 1024 {
    let tenths = n * 10 / 1024
    "\{tenths / 10}.\{tenths % 10} KB"
  } else {
    let tenths = n / (1024 * 1024 / 10)
    "\{tenths / 10}.\{tenths % 10} MB"
  }
}

///|
pub fn progress_text(m : Model) -> String {
  let total = if m.total > 0 { " / " + format_bytes(m.total) } else { "" }
  "\{m.events} events | \{format_bytes(m.bytes)}\{total}"
}

///|
fn lower_ascii_string(s : String) -> String {
  s.to_lower()
}

///|
/// Rows whose kind or text contains `filter` (ASCII case-insensitive); an
/// empty filter keeps everything (and returns the very same array).
pub fn filter_rows(rows : Array[Row], filter : String) -> Array[Row] {
  let f = lower_ascii_string(filter.trim(chars=" \t").to_owned())
  if f == "" {
    return rows
  }
  let out : Array[Row] = []
  for r in rows {
    if lower_ascii_string(r.kind).contains(f) ||
      lower_ascii_string(r.text).contains(f) {
      out.push(r)
    }
  }
  out
}

///|
/// The row with `id` (ids ascend along the array, so a binary search).
pub fn find_row(rows : Array[Row], id : Int32) -> Row? {
  let mut lo = 0
  let mut hi = rows.length() - 1
  while lo <= hi {
    let mid = (lo + hi) / 2
    let r = rows[mid]
    if r.id == id {
      return Some(r)
    } else if r.id < id {
      lo = mid + 1
    } else {
      hi = mid - 1
    }
  }
  None
}

///|
/// The one-line text of a row in the list.
pub fn row_summary(r : Row) -> String {
  let flat = r.text.replace(old="\n", new=" ")
  if flat.length() > 160 {
    flat[:160].to_owned() + "..."
  } else {
    flat
  }
}

///|
pub fn row_tone(r : Row) -> String {
  match r.src {
    "sse" => if r.kind == "error" { "danger" } else { "info" }
    "line" => "neutral"
    _ =>
      match r.kind {
        "ERROR" | "error" => "danger"
        "WARN" | "warn" => "done"
        "INFO" | "info" => "ok"
        _ => "neutral"
      }
  }
}

///|
/// The inspector's heading for the selected row.
pub fn inspect_title(rows : Array[Row], id : Int32) -> String {
  match find_row(rows, id) {
    Some(r) => "#\{r.id} \{r.kind} (\{r.src})"
    None => "Nothing selected"
  }
}

///|
/// The full payload of the selected row: pretty-printed when it is JSON.
pub fn inspect_body(rows : Array[Row], id : Int32) -> String {
  match find_row(rows, id) {
    Some(r) =>
      match (@json.parse(r.text) catch { _ => Json::null() }) {
        Object(_) as j => j.stringify(indent=2)
        Array(_) as j => j.stringify(indent=2)
        _ => r.text
      }
    None => "Click a row in the list to inspect it."
  }
}

///|
pub fn inspect_meta(rows : Array[Row], id : Int32) -> String {
  match find_row(rows, id) {
    Some(r) =>
      "source: \{r.src}   kind: \{r.kind}   length: \{r.text.length()} chars   lines: \{r.text.split("\n").count()}"
    None => ""
  }
}

///|
/// The first `http(s)://` URL in the selected row's payload, `""` if none
/// (what the inspector's "Open link" hands to the system).
pub fn inspect_link(rows : Array[Row], id : Int32) -> String {
  match find_row(rows, id) {
    None => ""
    Some(r) => {
      let t = r.text
      let start = match t.find("https://") {
        Some(i) => Some(i)
        None => t.find("http://")
      }
      match start {
        None => ""
        Some(i) => {
          let rest = t[i:].to_owned()
          let mut end = rest.length()
          let mut k = 0
          for c in rest {
            if c == ' ' ||
              c == '"' ||
              c == '\'' ||
              c == '<' ||
              c == '>' ||
              c == '\\' ||
              c == '\n' ||
              c == ',' ||
              c == ')' ||
              c == '}' {
              end = k
              break
            }
            k += 1
          }
          rest[:end].to_owned()
        }
      }
    }
  }
}

///|
/// `Row`s of a text file or any other text, one per non-empty line. `kind` is
/// the log level the line carries (`ERROR`, `WARN`, `INFO`, `DEBUG`), else
/// `"line"`. At most `max_rows` lines.
pub fn text_items(text : String) -> Array[(String, String)] {
  let out : Array[(String, String)] = []
  for line in text.split("\n") {
    let l = line.to_owned().trim(chars=" \r\t").to_owned()
    if l != "" && out.length() < max_rows {
      out.push((level_of(l), l))
    }
  }
  out
}

///|
fn level_of(line : String) -> String {
  let u = line.to_upper()
  if u.contains("ERROR") {
    "ERROR"
  } else if u.contains("WARN") {
    "WARN"
  } else if u.contains("INFO") {
    "INFO"
  } else if u.contains("DEBUG") {
    "DEBUG"
  } else {
    "line"
  }
}

///|
fn pad2(n : Int32) -> String {
  if n < 10 {
    "0\{n}"
  } else {
    n.to_string()
  }
}

///|
/// `n` deterministic benchmark log lines (the "Load 10,000 rows" button).
pub fn bench_items(n : Int32) -> Array[(String, String)] {
  let levels = ["INFO", "INFO", "DEBUG", "WARN", "INFO", "ERROR"]
  let out : Array[(String, String)] = []
  for i in 0..<n {
    let level = levels[i % levels.length()]
    let ms = i * 37 % 900 + 3
    out.push(
      (
        level,
        "2026-12-18T10:\{pad2(i / 60 % 60)}:\{pad2(i % 60)}Z \{level} svc-\{i % 8} request \{i} handled in \{ms}ms",
      ),
    )
  }
  out
}

///|
pub let bench_rows_small : Int32 = 5000

///|
pub let bench_rows_large : Int32 = 10000

///|
/// What a dropped file is called in the status line.
pub fn base_name(path : String) -> String {
  let mut cut = -1
  let mut i = 0
  for c in path {
    if c == '/' || c == '\\' {
      cut = i
    }
    i += 1
  }
  if cut < 0 {
    path
  } else {
    path[cut + 1:].to_owned()
  }
}

///|
/// Whether a dropped path is a log-like file the app loads: `.txt`, `.log`,
/// `.jsonl`, `.ndjson`, `.json`, `.csv`, `.md` or `.out` (anything else is
/// refused with a note, never read).
pub fn is_loadable_path(path : String) -> Bool {
  let name = base_name(path).to_lower()
  for
    ext in [".txt", ".log", ".jsonl", ".ndjson", ".json", ".csv", ".md", ".out"] {
    if name.has_suffix(ext) {
      return true
    }
  }
  false
}

///|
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
/// A tint for the selected row.
pub fn select_bg(dark : Bool) -> @core.Color {
  if dark {
    @core.Color::rgb(30, 64, 175)
  } else {
    @core.Color::rgb(219, 234, 254)
  }
}

///|
pub fn hover_bg(dark : Bool) -> @core.Color {
  if dark {
    @core.Color::rgb(55, 65, 81)
  } else {
    @core.Color::rgb(238, 242, 255)
  }
}

///|
pub fn press_bg(dark : Bool) -> @core.Color {
  if dark {
    @core.Color::rgb(75, 85, 99)
  } else {
    @core.Color::rgb(199, 210, 254)
  }
}

///|
/// The tray icon: a 16x16 filled disc in the accent colour (`on` = a stream is
/// running, green; otherwise blue-grey), as RGBA8.
pub fn tray_icon_rgba(on : Bool) -> Bytes {
  let size = 16
  let px = FixedArray::make(size * size * 4, b'\x00')
  let (r, g, b) = if on { (34, 197, 94) } else { (96, 125, 220) }
  for y in 0..<size {
    for x in 0..<size {
      let dx = x * 2 + 1 - size
      let dy = y * 2 + 1 - size
      if dx * dx + dy * dy <= size * size {
        let o = (y * size + x) * 4
        px[o] = r.to_byte()
        px[o + 1] = g.to_byte()
        px[o + 2] = b.to_byte()
        px[o + 3] = b'\xff'
      }
    }
  }
  Bytes::from_array(px[:])
}
