///|
/// The scheduler of one application. Signals created from it mark it dirty
/// when their value changes; `run` turns a dirty runtime into exactly one
/// view evaluation, diff and batch per host event. One event is one commit,
/// however many signals its handler sets.
pub struct Runtime {
  mut dirty : Bool
  mut commits : Int32
  commands : Array[Patch]
  mut current_theme : Theme
  mut close_cancelled : Bool
  mut quit_requested : Bool
  /// Called (on the UI thread) when the runtime turns dirty or a command is
  /// queued; used by async runners to wake their commit loop. See `on_wake`.
  priv mut wake_hook : (() -> Unit)?
}

///|
pub fn Runtime::new() -> Runtime {
  {
    dirty: false,
    commits: 0,
    commands: [],
    current_theme: Light,
    close_cancelled: false,
    quit_requested: false,
    wake_hook: None,
  }
}

///|
/// Install the hook that is called whenever work for the commit loop becomes
/// pending: a signal changed (clean -> dirty), a `Runtime` command was
/// queued, or `request_commit` / `quit` was called. The hook runs
/// synchronously on the UI thread, inside whatever code made the change
/// (an event handler, or an async task running on the main thread), so it
/// must be cheap and must not re-enter the runner; the async desktop runner
/// uses it to wake its wait. `None` removes the hook. This is also the hook
/// Stage 2 reactive flushes and resources use to schedule a commit.
pub fn Runtime::on_wake(self : Runtime, hook : (() -> Unit)?) -> Unit {
  self.wake_hook = hook
}

///|
fn Runtime::wake(self : Runtime) -> Unit {
  match self.wake_hook {
    Some(hook) => hook()
    None => ()
  }
}

///|
fn Runtime::queue_command(self : Runtime, patch : Patch) -> Unit {
  self.commands.push(patch)
  self.wake()
}

///|
fn Runtime::mark_dirty(self : Runtime) -> Unit {
  let was_dirty = self.dirty
  self.dirty = true
  if !was_dirty {
    self.wake()
  }
}

///|
/// Ask the runner for a commit (re-evaluate `view`, diff, apply) even though
/// no signal changed, from any code running on the UI thread, such as an
/// async task that mutated state held outside a `Signal`.
pub fn Runtime::request_commit(self : Runtime) -> Unit {
  self.mark_dirty()
}

///|
/// Ask the host to move keyboard focus to `id` after the next commit.
pub fn Runtime::focus(self : Runtime, id : Int32) -> Unit {
  self.queue_command(Focus(id))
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
  self.queue_command(SetSelection(id, start, end))
}

///|
/// Ask a `scroll` container to scroll to `x`, `y` (logical pixels).
pub fn Runtime::scroll_to(
  self : Runtime,
  id : Int32,
  x : Int32,
  y : Int32,
) -> Unit {
  self.queue_command(ScrollTo(id, x, y))
}

///|
/// Write UTF-8 text to the system clipboard on the next commit.
pub fn Runtime::set_clipboard(self : Runtime, text : String) -> Unit {
  self.queue_command(SetClipboard(text))
}

///|
/// Ask the host to read the system clipboard and reply with
/// `ClipboardRead(tag, text)`.
pub fn Runtime::read_clipboard(self : Runtime, tag : Int32) -> Unit {
  self.queue_command(ReadClipboard(tag))
}

///|
/// Ask the host to show a native open-file dialog and reply with
/// `DialogResult(tag, ok, path)`.
pub fn Runtime::open_file_dialog(
  self : Runtime,
  tag : Int32,
  title : String,
) -> Unit {
  self.queue_command(OpenFileDialog(tag, title))
}

///|
/// Ask the host to show a native save-file dialog and reply with
/// `DialogResult(tag, ok, path)`.
pub fn Runtime::save_file_dialog(
  self : Runtime,
  tag : Int32,
  title : String,
  default_name : String,
) -> Unit {
  self.queue_command(SaveFileDialog(tag, title, default_name))
}

///|
/// Ask the host to show a native message alert (`confirm=false`: OK) or
/// confirmation alert (`confirm=true`: OK / Cancel) and reply with
/// `DialogResult(tag, accepted, "")`.
pub fn Runtime::message_dialog(
  self : Runtime,
  tag : Int32,
  title : String,
  message : String,
  confirm~ : Bool = false,
) -> Unit {
  self.queue_command(MessageDialog(tag, title, message, confirm))
}

///|
/// Call inside `on_event(CloseRequested(win_id))` to keep the window open.
pub fn Runtime::cancel_close(self : Runtime) -> Unit {
  self.close_cancelled = true
}

///|
/// Ask `run` to exit cleanly after the current turn.
pub fn Runtime::quit(self : Runtime) -> Unit {
  self.quit_requested = true
  self.wake()
}

///|
/// The system appearance reported by the host (updated at startup and on
/// `ThemeChanged`).
pub fn Runtime::theme(self : Runtime) -> Theme {
  self.current_theme
}

///|
fn Runtime::set_theme_value(self : Runtime, theme : Theme) -> Unit {
  if self.current_theme != theme {
    self.current_theme = theme
    self.mark_dirty()
  }
}

///|
fn Runtime::take_cancel_close(self : Runtime) -> Bool {
  let was = self.close_cancelled
  self.close_cancelled = false
  was
}

///|
fn Runtime::take_quit(self : Runtime) -> Bool {
  let was = self.quit_requested
  self.quit_requested = false
  was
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
    self.runtime.mark_dirty()
  }
}

///|
pub fn[T : Eq] Signal::update(self : Signal[T], f : (T) -> T) -> Unit {
  self.set(f(self.value))
}
