///|
/// Environment-driven configuration for Luna AI Chat:
/// - `LUNA_DATA_DIR`   data directory for persisted workspace JSON + exports
/// - `LUNA_AI_URL`     optional default OpenAI-compatible SSE endpoint
/// - `LUNA_AI_MODEL`   optional default model name
/// - `LUNA_WS_URL`     optional default WebSocket collaboration room URL
pub(all) struct Config {
  data_dir : String
  ai_url : String
  ai_model : String
  ws_url : String
  fixture_http : String
  fixture_ws : String
}

///|
pub fn Config::data_file(self : Config) -> String {
  join_path(self.data_dir, "ai_chat.json")
}

///|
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
      if t == "" { None } else { Some(t) }
    }
    None => None
  }
}

///|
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
    ai_url: non_empty(get_env("LUNA_AI_URL")).unwrap_or(""),
    ai_model: non_empty(get_env("LUNA_AI_MODEL")).unwrap_or(""),
    ws_url: non_empty(get_env("LUNA_WS_URL")).unwrap_or(""),
    fixture_http: "",
    fixture_ws: "",
  }
}

///|
fn default_data_dir(platform : String, get_env : (String) -> String?) -> String {
  let home = non_empty(get_env("HOME"))
  match platform {
    "macos" =>
      match home {
        Some(h) => "\{h}/Library/Application Support/Luna AI Chat"
        None => "Luna AI Chat"
      }
    "windows" =>
      match non_empty(get_env("APPDATA")) {
        Some(a) => join_path(a, "Luna AI Chat")
        None =>
          match non_empty(get_env("USERPROFILE")) {
            Some(u) => join_path(u, "AppData/Roaming/Luna AI Chat")
            None => "Luna AI Chat"
          }
      }
    _ =>
      match non_empty(get_env("XDG_DATA_HOME")) {
        Some(x) => join_path(x, "luna-ai-chat")
        None =>
          match home {
            Some(h) => "\{h}/.local/share/luna-ai-chat"
            None => "luna-ai-chat"
          }
      }
  }
}

///|
/// Resolve user-entered SSE endpoint; supports `fixture` shorthand when `--fixture` is active.
pub fn resolve_sse_endpoint(
  input : String,
  fixture_http : String,
) -> Result[String, String] {
  let t = input.trim(chars=" \t\r\n").to_owned()
  if t == "" {
    return Err("Enter an OpenAI-compatible SSE URL (or use Demo Mode).")
  }
  let l = t.to_lower()
  if l == "fixture" || l == "fixture:chat" {
    if fixture_http == "" {
      return Err("Fixture server is not running: launch with --fixture.")
    }
    return Ok("\{fixture_http}/v1/chat/completions")
  }
  if l.has_prefix("http://") || l.has_prefix("https://") {
    Ok(t)
  } else {
    Err("SSE endpoint must start with http:// or https://")
  }
}

///|
/// Resolve user-entered WebSocket URL; supports `fixture` shorthand when `--fixture` is active.
pub fn resolve_ws_endpoint(
  input : String,
  fixture_ws : String,
) -> Result[String, String] {
  let t = input.trim(chars=" \t\r\n").to_owned()
  if t == "" {
    return Err("Enter a ws:// or wss:// room URL first.")
  }
  let l = t.to_lower()
  if l == "fixture" || l == "fixture:ws" {
    if fixture_ws == "" {
      return Err("Fixture WebSocket server is not running: launch with --fixture.")
    }
    return Ok(fixture_ws)
  }
  if l.has_prefix("ws://") || l.has_prefix("wss://") {
    Ok(t)
  } else {
    Err("Room URL must start with ws:// or wss://")
  }
}
