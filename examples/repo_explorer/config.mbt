///|
/// Where the app talks to and where it keeps its data. Everything comes from
/// the environment so tests and CI can point it at a loopback server and a
/// temporary directory without a command line.
///
/// - `LUNA_API_BASE_URL`  the API root (default `https://api.github.com`)
/// - `GITHUB_TOKEN`       optional bearer token for the API origin only
/// - `LUNA_DATA_DIR`      the data directory (default: the OS's user data dir)
pub(all) struct Config {
  api_base : String
  token : String?
  data_dir : String
}

///|
pub let default_api_base : String = "https://api.github.com"

///|
/// The data file inside `data_dir`.
pub fn Config::data_file(self : Config) -> String {
  join_path(self.data_dir, "repo_explorer.json")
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
/// Build the configuration from `get_env` (the process environment, or a fake
/// one in tests). `platform` is `"linux"`, `"macos"` or `"windows"` and picks
/// the default data directory when `LUNA_DATA_DIR` is not set.
pub fn Config::resolve(
  platform : String,
  get_env : (String) -> String?,
) -> Config {
  let mut base = match non_empty(get_env("LUNA_API_BASE_URL")) {
    Some(b) => b
    None => default_api_base
  }
  while base.has_suffix("/") {
    base = base[:base.length() - 1].to_owned()
  }
  let data_dir = match non_empty(get_env("LUNA_DATA_DIR")) {
    Some(d) => d
    None => default_data_dir(platform, get_env)
  }
  { api_base: base, token: non_empty(get_env("GITHUB_TOKEN")), data_dir, }
}

///|
fn default_data_dir(platform : String, get_env : (String) -> String?) -> String {
  let home = non_empty(get_env("HOME"))
  match platform {
    "macos" =>
      match home {
        Some(h) => "\{h}/Library/Application Support/Luna Repo Explorer"
        None => "Luna Repo Explorer"
      }
    "windows" =>
      match non_empty(get_env("APPDATA")) {
        Some(a) => join_path(a, "Luna Repo Explorer")
        None =>
          match non_empty(get_env("USERPROFILE")) {
            Some(u) => join_path(u, "AppData/Roaming/Luna Repo Explorer")
            None => "Luna Repo Explorer"
          }
      }
    _ =>
      match non_empty(get_env("XDG_DATA_HOME")) {
        Some(x) => join_path(x, "luna-repo-explorer")
        None =>
          match home {
            Some(h) => "\{h}/.local/share/luna-repo-explorer"
            None => "luna-repo-explorer"
          }
      }
  }
}
