///|
/// The scheduler of one application. Signals created from it mark it dirty
/// when their value changes; `run` turns a dirty runtime into exactly one
/// view evaluation, diff and batch per host event. One event is one commit,
/// however many signals its handler sets.
pub struct Runtime {
  mut dirty : Bool
  mut commits : Int32
  commands : Array[Patch]
}

///|
pub fn Runtime::new() -> Runtime {
  { dirty: false, commits: 0, commands: [], }
}

///|
/// Ask the host to move keyboard focus to `id` after the next commit.
pub fn Runtime::focus(self : Runtime, id : Int32) -> Unit {
  self.commands.push(Focus(id))
}

///|
/// Ask the host to select `start..end` (UTF-16 offsets) in an input or
/// textarea; `start == end` places the caret.
pub fn Runtime::select(
  self : Runtime,
  id : Int32,
  start : Int32,
  end : Int32,
) -> Unit {
  self.commands.push(SetSelection(id, start, end))
}

///|
/// Ask a `scroll` container to scroll to `x`, `y` (logical pixels).
pub fn Runtime::scroll_to(
  self : Runtime,
  id : Int32,
  x : Int32,
  y : Int32,
) -> Unit {
  self.commands.push(ScrollTo(id, x, y))
}

///|
/// The commands requested since the last call; the runner appends them to the
/// next batch.
pub fn Runtime::take_commands(self : Runtime) -> Array[Patch] {
  let out = self.commands.copy()
  self.commands.clear()
  out
}

///|
pub fn Runtime::is_dirty(self : Runtime) -> Bool {
  self.dirty
}

///|
/// Number of commits `run` has performed (for tests and diagnostics).
pub fn Runtime::commit_count(self : Runtime) -> Int32 {
  self.commits
}

///|
/// Mark the end of a commit; used by the runner.
pub fn Runtime::finish_commit(self : Runtime) -> Unit {
  self.dirty = false
  self.commits = self.commits + 1
}

///|
/// A mutable reactive cell. Setting an equal value is not a change.
pub struct Signal[T] {
  runtime : Runtime
  mut value : T
}

///|
pub fn[T] Signal::new(runtime : Runtime, value : T) -> Signal[T] {
  { runtime, value, }
}

///|
pub fn[T] Signal::get(self : Signal[T]) -> T {
  self.value
}

///|
pub fn[T : Eq] Signal::set(self : Signal[T], value : T) -> Unit {
  if self.value != value {
    self.value = value
    self.runtime.dirty = true
  }
}

///|
pub fn[T : Eq] Signal::update(self : Signal[T], f : (T) -> T) -> Unit {
  self.set(f(self.value))
}
