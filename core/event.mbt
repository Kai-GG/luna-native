///|
/// What a host reports. `Closed` ends the application; `Resized` means the
/// viewport or the display scale changed (notifications may be coalesced); `Pressed(id)` is a
/// button activation; `TextChanged(id, text)` is a snapshot of an input's
/// whole text after a user edit, in edit order.
#derive(Eq, Debug)
pub(all) enum Event {
  Closed
  Resized
  Pressed(Int32)
  TextChanged(Int32, String)
}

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
