///|
/// TextChanged carries a snapshot of the edit; resize events may be coalesced.
#derive(Eq, Debug)
pub(all) enum Event {
  Closed
  Resized
  Pressed(Int32)
  TextChanged(Int32, String)
}

///|
/// Convert the legacy native button/resize protocol to a typed event.
pub fn event_from_id(id : Int32) -> Event {
  if id == 0 {
    Closed
  } else if id == -1 {
    Resized
  } else {
    Pressed(id)
  }
}

///|
/// A host is opened by its platform before being passed to the runner.
/// Methods are called serially on the UI thread.
pub(open) trait Host {
  fn apply(Self, Array[Patch]) -> Bool
  fn next_event(Self) -> Event
  fn viewport(Self) -> (Int32, Int32)
  fn place(Self, Array[Frame]) -> Bool
  fn close(Self) -> Unit
}

///|
/// Recompute all frames after mounting, resizing, or changing tree structure.
pub fn[H : Host] relayout(host : H, root : Element) -> Bool {
  let (width, height) = host.viewport()
  host.place(layout(root, width, height))
}

///|
/// Minimal shared application loop; false means a batch was rejected.
pub fn[H : Host] run_counter(host : H) -> Bool {
  let mut state : Counter = { count: 0, }
  if !host.apply(initial(state.view())) || !relayout(host, state.view()) {
    host.close()
    return false
  }
  while true {
    let event = host.next_event()
    if event == Closed {
      break
    }
    if event == Resized {
      if !relayout(host, state.view()) {
        host.close()
        return false
      }
      continue
    }
    let next = match event {
      Pressed(id) => state.press(id)
      _ => state
    }
    if !host.apply(update(state.view(), next.view())) ||
      !relayout(host, next.view()) {
      host.close()
      return false
    }
    state = next
  }
  host.close()
  true
}
