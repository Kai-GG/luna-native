///|
/// Version of the host protocol (patches, events, frames, threading rules)
/// described in `docs/host-protocol.md`. It changes only with a breaking
/// change of that document.
pub let protocol_version : Int32 = 10

///|
/// A native backend. A host is opened by its platform module and then handed
/// to `run`; it is only ever called serially from the UI thread.
///
/// - `apply` executes one batch in order and returns false on the first
///   failure. A failed batch is not rolled back: the runner closes the host.
/// - `next_event` blocks until an event is available.
/// - `try_next_event` returns the next event only if one is already available
///   and never blocks; the async runner (`Session::pump`) drains a host with
///   it after the native loop woke up. The default is `None` (a host that
///   cannot report readiness only supports the blocking `run`).
/// - `viewport` is the content size in logical pixels.
/// - `scale_percent` is the display scale factor of the window in percent
///   (100 = 1x, 150, 200 ...). Layout is always in logical pixels; a host
///   whose toolkit does not scale for it (Win32) multiplies by this itself.
///   Defaults to 100.
/// - `measure` reports the logical size a control of `kind` prefers for
///   `text` when at most `max_width` pixels are available (0 =
///   unconstrained), using the platform's text engine. Defaults to the
///   deterministic `estimate_metrics`.
/// - `measure_styled` is `measure` for a control with a non-default font
///   (`FontSpec`: size in logical pixels, weight, family). The default
///   implementation forwards to `measure` for the default font and otherwise
///   uses the deterministic `estimate_metrics_styled`; native hosts measure
///   with the real font. (Protocol v5.)
/// - `place` positions the frames it is given (only the ones that changed
///   since the last call, or all of them after a scale change); see `Frame`
///   for the coordinate spaces.
/// - `window_position` is the top-left corner of a window in logical screen
///   pixels and `screen_size` the size of the primary screen's work area (`0, 0`
///   when unknown). (Protocol v10.)
/// - `close` releases native resources; it may be called more than once.
/// - `protocol_version` is the protocol the host implements; the default is
///   the current one, so only a host built for another version overrides it.
pub(open) trait Host {
  fn apply(Self, Array[Patch]) -> Bool
  fn next_event(Self) -> Event
  fn try_next_event(Self) -> Event? = _
  fn viewport(Self) -> (Int32, Int32)
  fn place(Self, Array[Frame]) -> Bool
  fn close(Self) -> Unit
  fn protocol_version(Self) -> Int32 = _
  fn scale_percent(Self) -> Int32 = _
  fn measure(Self, String, String, Int32) -> (Int32, Int32) = _
  fn measure_styled(Self, String, String, Int32, FontSpec) -> (Int32, Int32) = _
  fn window_viewport(Self, Int32) -> (Int32, Int32) = _
  fn window_scale_percent(Self, Int32) -> Int32 = _
  fn window_position(Self, Int32) -> (Int32, Int32) = _
  fn screen_size(Self) -> (Int32, Int32) = _
  fn theme(Self) -> Theme = _
}

///|
impl Host with fn try_next_event(_) {
  None
}

///|
impl Host with fn protocol_version(_) {
  protocol_version
}

///|
impl Host with fn scale_percent(_) {
  100
}

///|
impl Host with fn measure(_, kind, text, max_width) {
  estimate_metrics(kind, text, max_width)
}

///|
impl Host with fn measure_styled(self, kind, text, max_width, font) {
  if font.is_default() {
    self.measure(kind, text, max_width)
  } else {
    estimate_metrics_styled(kind, text, max_width, font)
  }
}

///|
impl Host with fn window_viewport(self, win_id) {
  if win_id == 0 {
    self.viewport()
  } else {
    (0, 0)
  }
}

///|
impl Host with fn window_scale_percent(self, _) {
  self.scale_percent()
}

///|
impl Host with fn window_position(_, _) {
  (0, 0)
}

///|
impl Host with fn screen_size(_) {
  (0, 0)
}

///|
impl Host with fn theme(_) {
  Light
}

///|
/// Recompute and place all frames for the current tree and viewport.
pub fn[H : Host] relayout(host : H, root : Element) -> Bool {
  let (width, height) = host.viewport()
  host.place(
    layout_styled(root, width, height, fn(kind, text, max_width, font) {
      host.measure_styled(kind, text, max_width, font)
    }),
  )
}
