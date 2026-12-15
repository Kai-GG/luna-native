///|
/// System appearance preference reported by the host.
#derive(Eq, Debug)
pub(all) enum Theme {
  Light
  Dark
}

///|
/// Standard cross-platform cursor shapes. The empty string means the control's
/// default cursor.
pub let cursor_default : String = ""

///|
pub let cursor_pointer : String = "pointer"

///|
pub let cursor_text : String = "text"

///|
pub let cursor_wait : String = "wait"

///|
pub let cursor_crosshair : String = "crosshair"

///|
pub let cursor_not_allowed : String = "not-allowed"

///|
pub let cursor_ew_resize : String = "ew-resize"

///|
pub let cursor_ns_resize : String = "ns-resize"

///|
pub fn is_known_cursor(cursor : String) -> Bool {
  cursor == cursor_default ||
  cursor == "default" ||
  cursor == cursor_pointer ||
  cursor == cursor_text ||
  cursor == cursor_wait ||
  cursor == cursor_crosshair ||
  cursor == cursor_not_allowed ||
  cursor == cursor_ew_resize ||
  cursor == cursor_ns_resize
}

///|
/// Raw 32-bit RGBA8888 pixel data for a window (or app) icon.
#derive(Eq, Debug)
pub(all) struct Icon {
  width : Int32
  height : Int32
  rgba : Bytes
}

///|
pub fn Icon::new(width : Int32, height : Int32, rgba : Bytes) -> Icon {
  { width, height, rgba, }
}

///|
/// One entry in a native pull-down menu. `id == 0` represents a separator.
#derive(Eq, Debug)
pub(all) struct MenuItem {
  id : Int32
  label : String
  shortcut : String
  enabled : Bool
}

///|
/// A clickable native menu item. `shortcut` is an optional single key combined
/// with the platform primary modifier (Cmd on macOS, Ctrl elsewhere).
pub fn menu_item(
  id : Int32,
  label : String,
  shortcut~ : String = "",
  enabled~ : Bool = true,
) -> MenuItem {
  { id, label, shortcut, enabled, }
}

///|
/// A visual separator between menu items.
pub fn menu_separator() -> MenuItem {
  { id: 0, label: "", shortcut: "", enabled: false, }
}

///|
/// A top-level menu in a window's menu bar (or the macOS application menu bar).
#derive(Eq, Debug)
pub(all) struct Menu {
  title : String
  items : Array[MenuItem]
}

///|
pub fn menu(title : String, items : Array[MenuItem]) -> Menu {
  { title, items, }
}

///|
/// Declarative description of one native desktop window. `id == 0` is the
/// primary window opened at startup; positive IDs open secondary windows.
/// `width`/`height` are the content size in logical pixels; `0` keeps the
/// default (360x240). For the primary window both must be positive to apply.
#derive(Eq, Debug)
pub(all) struct Window {
  id : Int32
  title : String
  width : Int32
  height : Int32
  root : Element
  icon : Icon?
  menus : Array[Menu]
}

///|
pub fn Window::new(
  id : Int32,
  title : String,
  root : Element,
  width~ : Int32 = 0,
  height~ : Int32 = 0,
  icon~ : Icon? = None,
  menus~ : Array[Menu] = [],
) -> Window {
  { id, title, width, height, root, icon, menus, }
}

///|
/// The `Create` parent sentinel for the root element of window `win_id`:
/// `0` for the primary window, `-win_id` for secondary windows.
pub fn window_parent(win_id : Int32) -> Int32 {
  -win_id
}

///|
fn has_menu_control_char(s : String) -> Bool {
  s.contains("\u{0}") || s.contains("\n") || s.contains("\t")
}

///|
/// Validate a full set of application windows: window 0 must be present,
/// window IDs are non-negative and unique, element IDs are positive and unique
/// across all windows, icons have matching RGBA byte lengths, and menus have
/// valid labels and unique positive item IDs.
pub fn validate_windows(windows : Array[Window]) -> Result[Unit, TreeError] {
  let seen_wins : @hashset.HashSet[Int32] = @hashset.HashSet([])
  let seen_elements : @hashset.HashSet[Int32] = @hashset.HashSet([])
  let mut has_primary = false
  for w in windows {
    if w.id < 0 {
      return Err(InvalidWindow(w.id, "window id must be non-negative"))
    }
    if seen_wins.contains(w.id) {
      return Err(DuplicateWindow(w.id))
    }
    seen_wins.insert(w.id)
    if w.id == 0 {
      has_primary = true
    }
    if w.title.contains("\u{0}") {
      return Err(InvalidWindow(w.id, "window title contains NUL"))
    }
    if w.width < 0 || w.height < 0 {
      return Err(InvalidWindow(w.id, "window size must be non-negative"))
    }
    match w.icon {
      Some(ic) =>
        if ic.width <= 0 ||
          ic.height <= 0 ||
          ic.rgba.length() != ic.width * ic.height * 4 {
          return Err(InvalidIcon(w.id))
        }
      None => ()
    }
    let seen_menu_items : @hashset.HashSet[Int32] = @hashset.HashSet([])
    for m in w.menus {
      if m.title == "" || has_menu_control_char(m.title) {
        return Err(InvalidMenu(w.id, "invalid menu title"))
      }
      for item in m.items {
        if item.id < 0 {
          return Err(InvalidMenu(w.id, "negative menu item id"))
        }
        if item.id > 0 {
          if seen_menu_items.contains(item.id) {
            return Err(InvalidMenu(w.id, "duplicate menu item id"))
          }
          seen_menu_items.insert(item.id)
          if item.label == "" ||
            has_menu_control_char(item.label) ||
            has_menu_control_char(item.shortcut) {
            return Err(InvalidMenu(w.id, "invalid menu item text"))
          }
        }
      }
    }
    match validate_node(w.root, seen_elements) {
      Err(e) => return Err(e)
      Ok(_) => ()
    }
  }
  if !has_primary {
    return Err(InvalidWindow(0, "primary window (id 0) is missing"))
  }
  Ok(())
}
