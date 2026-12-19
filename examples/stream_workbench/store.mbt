///|
/// What the workbench keeps between runs: the endpoint, the filter, the
/// session notes and the tray preference. One small JSON file
/// (`stream_workbench.json` in the data directory). The bearer token is
/// deliberately **not** saved. This file is the pure part (encode, decode);
/// `services.mbt` reads and writes the file.

///|
#derive(Eq)
pub(all) struct Store {
  url : String
  filter : String
  notes : String
  tray : Bool
}

///|
pub fn default_store() -> Store {
  { url: "", filter: "", notes: "", tray: false, }
}

///|
pub let store_version : Int32 = 1

///|
pub fn store_to_text(s : Store) -> String {
  let root : Map[String, Json] = Map([])
  root["version"] = Json::number(store_version.to_double())
  root["url"] = Json::string(s.url)
  root["filter"] = Json::string(s.filter)
  root["notes"] = Json::string(s.notes)
  root["tray"] = Json::boolean(s.tray)
  Json::object(root).stringify(indent=2)
}

///|
/// What reading the data file gave: the store, a line for the status bar, and
/// whether a file existed.
pub(all) struct StoreLoad {
  store : Store
  message : String
  existed : Bool
}

///|
fn text_field(o : Map[String, Json], key : String) -> String {
  match o.get(key) {
    Some(String(s)) => s
    _ => ""
  }
}

///|
/// Decode the text of the data file; `None` means there was no file. A file
/// that cannot be read gives the defaults and a message saying so.
pub fn store_load_from_text(text : String?) -> StoreLoad {
  match text {
    None =>
      {
        store: default_store(),
        message: "No saved session yet",
        existed: false,
      }
    Some(t) =>
      match (@json.parse(t) catch { _ => Json::null() }) {
        Object(o) =>
          {
            store: {
              url: text_field(o, "url"),
              filter: text_field(o, "filter"),
              notes: text_field(o, "notes"),
              tray: match o.get("tray") {
                Some(True) => true
                _ => false
              },
            },
            message: "Loaded the saved session",
            existed: true,
          }
        _ =>
          {
            store: default_store(),
            message: "The data file was unreadable; starting empty",
            existed: true,
          }
      }
  }
}

///|
pub fn export_file_name(kind : String) -> String {
  "stream-workbench-\{kind}.txt"
}

///|
/// The text of an export: the notes and the row currently inspected.
pub fn export_text(notes : String, title : String, body : String) -> String {
  "# Luna Stream Workbench export\n\n## Notes\n\n\{notes}\n\n## \{title}\n\n\{body}\n"
}
