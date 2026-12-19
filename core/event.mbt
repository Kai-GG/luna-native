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
/// - `OptionSelected(id, index)`: the user chose option `index` of a `select`
///   (never reported for a `SetSelected` patch).
/// - `ValueChanged(id, value)`: the user moved a `slider`; `value` is already
///   clamped and snapped to the slider's step (never reported for `SetValue`).
/// - `ImageDecoded(id, width, height)`: the host decoded the image of an
///   `image` element after a `SetImage`; `0, 0` means it could not (empty,
///   truncated or unsupported data), in which case nothing is drawn.
/// - `Clicked`, `DoubleClicked`, `PointerEntered`, `PointerExited`,
///   `PointerDown`, `PointerUp` (v8): pointer interaction on a container,
///   label or image that opted in with `SetInteractive`.
/// - `Submitted(id)` (v8): Enter in a single-line `input`.
/// - `FilesDropped(win_id, paths)` (v8): files dropped from the file manager.
/// - `TrayActivated` (v9): the tray icon was clicked (see `SetTray`).
/// - `WindowMoved`, `TimerFired` (v10, host events) and `WindowGeometry`,
///   `Focused`, `Blurred`, `KeyDown` (v10, synthesized by the runner).
/// - `ShortcutActivated(id)`: synthesized by the runner (see `Shortcut`)
///   right after the `KeyPressed` event of a declared shortcut.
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
  /// A secondary window (`win_id > 0`) resized or changed display scale.
  WindowResized(Int32)
  /// The user asked to close window `win_id` (titlebar close button / WM close).
  /// Call `Runtime::cancel_close()` in `on_event` to keep it open.
  CloseRequested(Int32)
  /// A secondary window (`win_id > 0`) closed after an uncancelled request.
  WindowClosed(Int32)
  /// Window `win_id` became active (`true`) or inactive (`false`).
  Activated(Int32, Bool)
  /// The system Light/Dark appearance changed.
  ThemeChanged(Theme)
  /// The user activated menu item `item_id`.
  MenuSelected(Int32)
  /// Response to `Runtime::read_clipboard(tag)`.
  ClipboardRead(Int32, String)
  /// Response to a file or message dialog: `(tag, accepted, path_or_empty)`.
  DialogResult(Int32, Bool, String)
  OptionSelected(Int32, Int32)
  ValueChanged(Int32, Double)
  ImageDecoded(Int32, Int32, Int32)
  ShortcutActivated(Int32)
  /// (v8) The primary button was pressed and released on an interactive node
  /// (`interact_click`): a container, label or image, never a `button`.
  Clicked(Int32)
  /// (v8) A double click on a node with `interact_double_click`. It follows the
  /// `Clicked` of the first click and replaces the second one.
  DoubleClicked(Int32)
  /// (v8) The pointer entered / left a node with `interact_hover`. Moving onto
  /// a child of the node does not leave it.
  PointerEntered(Int32)
  PointerExited(Int32)
  /// (v8) The primary button went down / up on a node with `interact_press`.
  PointerDown(Int32)
  PointerUp(Int32)
  /// (v8.1) The pointer moved while the primary button is held down on a node
  /// with `interact_drag` (after a press that started on it): `dx`, `dy` is the
  /// offset from the press position in logical pixels, in window space (so
  /// it stays correct while the node itself moves under the pointer). Reported
  /// on every move until the button comes up; the node also gets `PointerDown`
  /// and `PointerUp` around it.
  PointerDragged(Int32, Int32, Int32)
  /// (v8) Enter was pressed in a single-line `input` (never reported by a
  /// `textarea`, where Enter inserts a line break).
  Submitted(Int32)
  /// (v8) Local files (absolute paths) were dropped onto window `win_id`.
  FilesDropped(Int32, Array[String])
  /// (v9) The user clicked / activated the tray icon set with `SetTray`. A
  /// click on an item of the tray's menu is a `MenuSelected(id)`.
  TrayActivated
  /// (v10) Window `win_id` moved: its top-left corner is now at `(x, y)` in
  /// logical screen pixels (coalesced while dragging).
  WindowMoved(Int32, Int32, Int32)
  /// (v10) The one-shot timer `tag` started with `SetTimer` expired.
  TimerFired(Int32)
  /// (v10, synthesized by the runner) The window geometry after a move or a
  /// resize: `(win_id, x, y, width, height)`, the content size in logical
  /// pixels and the position in logical screen pixels. This is the event an
  /// app persists with `WindowBounds` (see `WindowBounds::encode`).
  WindowGeometry(Int32, Int32, Int32, Int32, Int32)
  /// (v10, synthesized by the runner from `FocusChanged`) Node `id` gained /
  /// lost keyboard focus.
  Focused(Int32)
  Blurred(Int32)
  /// (v10, synthesized by the runner from `KeyPressed`) A key went down while
  /// node `id` had keyboard focus: `(id, key, mods)`. `key` is `KeyPressed`'s
  /// key, which since v10 also names `ArrowUp`, `ArrowDown`, `ArrowLeft`,
  /// `ArrowRight`, `Home`, `End`, `PageUp` and `PageDown`.
  KeyDown(Int32, String, Int32)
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
