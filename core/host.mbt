///|
/// A host is opened by its platform before being passed to the runner.
/// Methods are called serially on the UI thread. Event 0 closes, -1 resizes.
pub(open) trait Host {
  fn apply(Self, Array[Patch]) -> Bool
  fn next_event(Self) -> Int32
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
    let id = host.next_event()
    if id == 0 {
      break
    }
    if id == -1 {
      if !relayout(host, state.view()) {
        host.close()
        return false
      }
      continue
    }
    let next = state.press(id)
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
