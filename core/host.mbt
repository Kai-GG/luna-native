///|
/// Version of the host protocol (patches, events, frames, threading rules)
/// described in `docs/host-protocol.md`. It changes only with a breaking
/// change of that document.
pub let protocol_version : Int32 = 1

///|
/// A native backend. A host is opened by its platform module and then handed
/// to `run`; it is only ever called serially from the UI thread.
///
/// - `apply` executes one batch in order and returns false on the first
///   failure. A failed batch is not rolled back: the runner closes the host.
/// - `next_event` blocks until an event is available.
/// - `viewport` is the content size in logical pixels.
/// - `place` positions mounted nodes by absolute frame.
/// - `close` releases native resources; it may be called more than once.
/// - `protocol_version` is the protocol the host implements; the default is
///   the current one, so only a host built for another version overrides it.
pub(open) trait Host {
  fn apply(Self, Array[Patch]) -> Bool
  fn next_event(Self) -> Event
  fn viewport(Self) -> (Int32, Int32)
  fn place(Self, Array[Frame]) -> Bool
  fn close(Self) -> Unit
  fn protocol_version(Self) -> Int32 = _
}

///|
impl Host with fn protocol_version(_) {
  protocol_version
}

///|
/// Recompute and place all frames for the current tree and viewport.
pub fn[H : Host] relayout(host : H, root : Element) -> Bool {
  let (width, height) = host.viewport()
  host.place(layout(root, width, height))
}
