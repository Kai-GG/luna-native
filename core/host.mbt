///|
/// A host is opened by its platform before being passed to the runner.
/// Methods are called serially on the platform UI thread. Event ID 0 means close.
pub(open) trait Host {
  fn apply(Self, Array[Patch]) -> Bool
  fn next_event(Self) -> Int32
  fn close(Self) -> Unit
}

///|
/// Minimal shared application loop; false means a batch was rejected.
pub fn[H : Host] run_counter(host : H) -> Bool {
  let mut state : Counter = { count: 0, }
  if !host.apply(initial(state.view())) {
    host.close()
    return false
  }
  while true {
    let id = host.next_event()
    if id == 0 {
      break
    }
    let next = state.press(id)
    if !host.apply(update(state.view(), next.view())) {
      host.close()
      return false
    }
    state = next
  }
  host.close()
  true
}
