///|
/// The scheduler of one application. Signals created from it mark it dirty
/// when their value changes; `run` turns a dirty runtime into exactly one
/// view evaluation, diff and batch per host event. One event is one commit,
/// however many signals its handler sets.
pub struct Runtime {
  mut dirty : Bool
  mut commits : Int32
}

///|
pub fn Runtime::new() -> Runtime {
  { dirty: false, commits: 0, }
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
