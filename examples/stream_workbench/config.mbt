///|
/// Where the workbench keeps its data. Everything comes from the environment
/// so tests and CI can point it at a temporary directory without a command
/// line.
///
/// - `LUNA_DATA_DIR`    the data directory (default: the OS's user data dir)
/// - `LUNA_STREAM_URL`  the endpoint pre-filled at start (default: none)
pub(all) struct Config {
  data_dir : String
  stream_url : String
  /// The base URL of the built-in fixture server (`--fixture`), `""` when it
  /// is not running; `fixture` and `fixture:events` in the URL box mean it.
  fixture_base : String
}

///|
pub fn Config::data_file(self : Config) -> String {
  join_path(self.data_dir, "stream_workbench.json")
}

///|
/// Where exports go.
pub fn Config::export_dir(self : Config) -> String {
  join_path(self.data_dir, "exports")
}

///|
pub fn join_path(dir : String, name : String) -> String {
  if dir.has_suffix("/") || dir.has_suffix("\\") {
    dir + name
  } else {
    dir + "/" + name
  }
}

///|
fn non_empty(v : String?) -> String? {
  match v {
    Some(s) => {
      let t = s.trim(chars=" \t\r\n").to_owned()
      if t == "" {
        None
      } else {
        Some(t)
      }
    }
    None => None
  }
}

///|
/// Build the configuration from `get_env`. `platform` is `"linux"`,
/// `"macos"` or `"windows"` and picks the default data directory when
/// `LUNA_DATA_DIR` is not set.
pub fn Config::resolve(
  platform : String,
  get_env : (String) -> String?,
) -> Config {
  let data_dir = match non_empty(get_env("LUNA_DATA_DIR")) {
    Some(d) => d
    None => default_data_dir(platform, get_env)
  }
  {
    data_dir,
    stream_url: non_empty(get_env("LUNA_STREAM_URL")).unwrap_or(""),
    fixture_base: "",
  }
}

///|
fn default_data_dir(platform : String, get_env : (String) -> String?) -> String {
  let home = non_empty(get_env("HOME"))
  match platform {
    "macos" =>
      match home {
        Some(h) => "\{h}/Library/Application Support/Luna Stream Workbench"
        None => "Luna Stream Workbench"
      }
    "windows" =>
      match non_empty(get_env("APPDATA")) {
        Some(a) => join_path(a, "Luna Stream Workbench")
        None =>
          match non_empty(get_env("USERPROFILE")) {
            Some(u) => join_path(u, "AppData/Roaming/Luna Stream Workbench")
            None => "Luna Stream Workbench"
          }
      }
    _ =>
      match non_empty(get_env("XDG_DATA_HOME")) {
        Some(x) => join_path(x, "luna-stream-workbench")
        None =>
          match home {
            Some(h) => "\{h}/.local/share/luna-stream-workbench"
            None => "luna-stream-workbench"
          }
      }
  }
}

///|
/// What the URL box means. `fixture` (or `fixture:NAME`) is the built-in
/// fixture server's route `NAME` (default `events`); anything else is used as
/// typed, with `http://` prepended when it has no scheme. Returns `Err` with
/// the text for the banner when the input cannot be used.
pub fn resolve_endpoint(
  input : String,
  fixture_base : String,
) -> Result[String, String] {
  let t = input.trim(chars=" \t\r\n").to_owned()
  if t == "" {
    return Err("Enter a stream URL (https://... or fixture) first.")
  }
  let lower = t.to_lower()
  if lower == "fixture" || lower.has_prefix("fixture:") {
    if fixture_base == "" {
      return Err(
        "The fixture server is not running: start the app with --fixture.",
      )
    }
    let name = if lower == "fixture" {
      "events"
    } else {
      t["fixture:".length():].to_owned()
    }
    return Ok("\{fixture_base}/\{name}")
  }
  if lower.has_prefix("http://") || lower.has_prefix("https://") {
    Ok(t)
  } else if t.contains("://") {
    Err("Only http and https URLs are supported.")
  } else {
    Ok("http://" + t)
  }
}
