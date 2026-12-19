///|
/// Portable JSON persistence for Luna AI Chat: conversations, settings, and
/// `WindowBounds` geometry strings. The API Bearer token is never written to
/// disk (memory-only).

///|
pub let store_version : Int32 = 1

///|
#derive(Eq)
pub(all) struct StoreSnapshot {
  settings : AppSettings
  active_id : String
  conversations : Array[Conversation]
}

///|
pub fn default_snapshot() -> StoreSnapshot {
  {
    settings: default_settings(),
    active_id: "conv-welcome",
    conversations: default_conversations(),
  }
}

///|
pub(all) struct StoreLoad {
  snapshot : StoreSnapshot
  message : String
  existed : Bool
}

///|
fn message_to_json(m : ChatMessage) -> Json {
  let o : Map[String, Json] = Map([])
  o["id"] = Json::number(m.id.to_double())
  o["role"] = Json::string(m.role)
  o["author"] = Json::string(m.author)
  o["content"] = Json::string(m.content)
  o["meta"] = Json::string(m.meta)
  Json::object(o)
}

///|
fn conversation_to_json(c : Conversation) -> Json {
  let o : Map[String, Json] = Map([])
  o["id"] = Json::string(c.id)
  o["folder"] = Json::string(c.folder)
  o["title"] = Json::string(c.title)
  o["mode"] = Json::string(c.mode)
  o["model"] = Json::string(c.model)
  o["pinned"] = Json::boolean(c.pinned)
  // Cap persisted messages per conversation so benchmark loads stay compact
  let start = if c.messages.length() > 100 { c.messages.length() - 100 } else { 0 }
  let msgs : Array[Json] = []
  for i in start..<c.messages.length() {
    msgs.push(message_to_json(c.messages[i]))
  }
  o["messages"] = Json::array(msgs)
  Json::object(o)
}

///|
pub fn snapshot_to_text(s : StoreSnapshot) -> String {
  let root : Map[String, Json] = Map([])
  root["version"] = Json::number(store_version.to_double())
  root["active_id"] = Json::string(s.active_id)
  let cfg : Map[String, Json] = Map([])
  cfg["mode"] = Json::string(s.settings.mode)
  cfg["sse_url"] = Json::string(s.settings.sse_url)
  cfg["model_name"] = Json::string(s.settings.model_name)
  cfg["ws_url"] = Json::string(s.settings.ws_url)
  cfg["theme_mode"] = Json::string(s.settings.theme_mode)
  cfg["tray_enabled"] = Json::boolean(s.settings.tray_enabled)
  cfg["main_bounds"] = Json::string(s.settings.main_bounds)
  cfg["settings_bounds"] = Json::string(s.settings.settings_bounds)
  root["settings"] = Json::object(cfg)
  root["conversations"] = Json::array(s.conversations.map(conversation_to_json))
  Json::object(root).stringify(indent=2)
}

///|
pub fn export_conversation_json(c : Conversation) -> String {
  let root : Map[String, Json] = Map([])
  root["app"] = Json::string("Luna AI Chat")
  root["version"] = Json::string("0.6.0")
  root["conversation"] = conversation_to_json(c)
  Json::object(root).stringify(indent=2)
}

///|
fn str_field(o : Map[String, Json], key : String, fallback : String) -> String {
  match o.get(key) {
    Some(String(s)) => s
    _ => fallback
  }
}

///|
fn bool_field(o : Map[String, Json], key : String, fallback : Bool) -> Bool {
  match o.get(key) {
    Some(True) => true
    Some(False) => false
    _ => fallback
  }
}

///|
fn int_field(o : Map[String, Json], key : String, fallback : Int) -> Int {
  match o.get(key) {
    Some(Number(n, ..)) => n.to_int()
    _ => fallback
  }
}

///|
fn decode_message(j : Json, fallback_id : Int) -> ChatMessage? {
  match j {
    Object(o) =>
      Some({
        id: int_field(o, "id", fallback_id),
        role: str_field(o, "role", "assistant"),
        author: str_field(o, "author", "Luna AI"),
        content: str_field(o, "content", ""),
        meta: str_field(o, "meta", ""),
        streaming: false,
      })
    _ => None
  }
}

///|
fn decode_conversation(j : Json, index : Int) -> Conversation? {
  match j {
    Object(o) => {
      let id = str_field(o, "id", "conv-\{index + 1}")
      let title = str_field(o, "title", "Chat \{index + 1}")
      let msgs : Array[ChatMessage] = []
      match o.get("messages") {
        Some(Array(arr)) =>
          for i, item in arr {
            match decode_message(item, i + 1) {
              Some(m) => msgs.push(m)
              None => ()
            }
          }
        _ => ()
      }
      Some({
        id,
        folder: str_field(o, "folder", "ai"),
        title,
        mode: str_field(o, "mode", "demo"),
        model: str_field(o, "model", "luna-demo-v1"),
        pinned: bool_field(o, "pinned", false),
        messages: msgs,
      })
    }
    _ => None
  }
}

///|
pub fn snapshot_load_from_text(text : String?) -> StoreLoad {
  let def = default_snapshot()
  match text {
    None =>
      { snapshot: def, message: "Started fresh workspace (Demo Mode)", existed: false }
    Some(t) =>
      match (@json.parse(t) catch { _ => Json::null() }) {
        Object(o) => {
          let def_s = default_settings()
          let settings : AppSettings = match o.get("settings") {
            Some(Object(so)) =>
              {
                mode: str_field(so, "mode", def_s.mode),
                sse_url: str_field(so, "sse_url", def_s.sse_url),
                model_name: str_field(so, "model_name", def_s.model_name),
                ws_url: str_field(so, "ws_url", def_s.ws_url),
                theme_mode: str_field(so, "theme_mode", def_s.theme_mode),
                tray_enabled: bool_field(so, "tray_enabled", def_s.tray_enabled),
                main_bounds: str_field(so, "main_bounds", ""),
                settings_bounds: str_field(so, "settings_bounds", ""),
              }
            _ => def_s
          }
          let convs : Array[Conversation] = []
          match o.get("conversations") {
            Some(Array(arr)) =>
              for i, item in arr {
                match decode_conversation(item, i) {
                  Some(c) => convs.push(c)
                  None => ()
                }
              }
            _ => ()
          }
          let final_convs = if convs.length() > 0 {
            convs
          } else {
            def.conversations
          }
          let requested_active = str_field(o, "active_id", final_convs[0].id)
          let active_id = match find_conversation(final_convs, requested_active) {
            Some(c) => c.id
            None => final_convs[0].id
          }
          {
            snapshot: { settings, active_id, conversations: final_convs },
            message: "Loaded saved workspace (\{final_convs.length()} sessions)",
            existed: true,
          }
        }
        _ =>
          {
            snapshot: def,
            message: "Saved workspace was unreadable; using defaults",
            existed: true,
          }
      }
  }
}

///|
pub fn export_file_name(conv_id : String) -> String {
  let clean = conv_id.replace_all(old="/", new="-").replace_all(old=" ", new="-")
  "luna-ai-chat-\{clean}.json"
}

///|
/// Restore a stored `WindowBounds` string clamped to a standard desktop screen.
pub fn restore_saved_bounds(encoded : String) -> @core.WindowBounds? {
  if encoded == "" {
    None
  } else {
    @core.WindowBounds::restore(encoded, 1920, 1080)
  }
}
