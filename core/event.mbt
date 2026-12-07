///|
/// What a host reports. `Closed` ends the application; `Resized` means the
/// viewport or the display scale changed (notifications may be coalesced); `Pressed(id)` is a
/// button activation; `TextChanged(id, text)` is a snapshot of an input's
/// whole text after a user edit, in edit order.
///
/// - `Toggled(id, checked)`: the user changed a checkbox or toggle.
/// - `FocusChanged(id, gained)`: a control gained or lost keyboard focus
///   (also after a `Focus` patch).
/// - `SelectionChanged(id, start, end)`: the caret/selection of an input or
///   textarea moved, as UTF-16 offsets into its text (`start == end` is a
///   caret).
/// - `Scrolled(id, x, y)`: a `scroll` container's offset, in logical pixels.
/// - `KeyPressed(key, mods)`: a key the host reports for shortcuts: `Tab`,
///   `Escape`, `Enter`, `F1`..`F12` and any key pressed with Ctrl/Alt/Cmd.
///   `key` is a lowercase character or one of those names; `mods` is a
///   bit set of `mod_shift`, `mod_ctrl`, `mod_alt`, `mod_meta` and
///   `mod_primary` (Cmd on macOS, Ctrl elsewhere). Observation only, except
///   that the runner moves focus on `Tab`.
/// - `Composition(id, preedit)`: the text an input method is composing
///   (empty when it ends); `TextChanged` follows when it is committed.
#derive(Eq, Debug)
pub(all) enum Event {
  Closed
  Resized
  Pressed(Int32)
  TextChanged(Int32, String)
  Toggled(Int32, Bool)
  FocusChanged(Int32, Bool)
  SelectionChanged(Int32, Int32, Int32)
  Scrolled(Int32, Int32, Int32)
  KeyPressed(String, Int32)
  Composition(Int32, String)
}

///|
pub let mod_shift : Int32 = 1

///|
pub let mod_ctrl : Int32 = 2

///|
pub let mod_alt : Int32 = 4

///|
/// The Command key on macOS, the Windows key elsewhere.
pub let mod_meta : Int32 = 8

///|
/// Cmd on macOS, Ctrl on Linux and Windows: the key for "the" shortcut.
pub let mod_primary : Int32 = 16

///|
/// Convert the integer event codes of the native shims to a typed event:
/// 0 is close, -1 is resize and a positive number is a pressed button.
pub fn event_from_id(id : Int32) -> Event {
  if id == 0 {
    Closed
  } else if id == -1 {
    Resized
  } else {
    Pressed(id)
  }
}
