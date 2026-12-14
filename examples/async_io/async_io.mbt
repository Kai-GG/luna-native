///|
/// The async I/O sample: a window that stays responsive while timers, file
/// system and network requests run next to it. This package is only the
/// model and the view, on `@core` alone, so it is tested headless on every
/// target; `examples/async_tasks` holds the actual async I/O and
/// `cmd/async_io*` runs both on a desktop with `run_app`.
///
/// The view is a static skeleton; the `Signal`s the async tasks and events
/// write are wired to the mounted labels with fine-grained bindings
/// (`setup`), so a finished task updates exactly one label and never
/// re-evaluates the view or diffs the tree. A `core.Resource` driven by the
/// timer shows cancellation of a stale async request (`tasks.mbt`).
///
/// Element IDs: 1 root column, 2 title, 3 timer label, 4 file label,
/// 5 http label, 6 button, 7 clicks label, 8 status label, 9 lookup label.
pub let id_ticks : Int32 = 3

///|
pub let id_file : Int32 = 4

///|
pub let id_http : Int32 = 5

///|
pub let id_button : Int32 = 6

///|
pub let id_clicks : Int32 = 7

///|
pub let id_status : Int32 = 8

///|
pub let id_lookup : Int32 = 9

///|
pub struct AsyncApp {
  priv runtime : @core.Runtime
  priv ticks : @core.Signal[Int32]
  priv file : @core.Signal[String]
  priv http : @core.Signal[String]
  priv clicks : @core.Signal[Int32]
  priv status : @core.Signal[String]
  /// The app's reactive scope (set in `setup`): later-created effects and
  /// resources belong to it and end with the session.
  priv scope : Ref[@core.Owner?]
}

///|
pub fn AsyncApp::new() -> AsyncApp {
  let runtime = @core.Runtime::new()
  {
    runtime,
    ticks: @core.Signal::new(runtime, 0),
    file: @core.Signal::new(runtime, "waiting..."),
    http: @core.Signal::new(runtime, "waiting..."),
    clicks: @core.Signal::new(runtime, 0),
    status: @core.Signal::new(runtime, "starting"),
    scope: Ref(None),
  }
}

///|
pub impl @core.App for AsyncApp with fn runtime(self) {
  self.runtime
}

///|
pub impl @core.App for AsyncApp with fn view(_) {
  @core.column(
    1,
    [
      @core.label(2, "Async I/O: the window never freezes"),
      @core.label(id_ticks, "Timer ticks: 0"),
      @core.label(id_file, "File: waiting..."),
      @core.label(id_http, "HTTP (loopback): waiting..."),
      @core.button(id_button, "Click me while it loads"),
      @core.label(id_clicks, "Clicks: 0"),
      @core.label(id_status, "Status: starting"),
      @core.label(id_lookup, "Lookup: idle"),
    ],
    style={ ..@core.Style::new(), gap: @core.gap_all(8.0), },
  )
}

///|
pub impl @core.App for AsyncApp with fn setup(self) {
  let rt = self.runtime
  self.scope.val = rt.owner()
  rt.bind_text(id_ticks, fn() { "Timer ticks: \{self.ticks.get()}" })
  rt.bind_text(id_file, fn() { "File: \{self.file.get()}" })
  rt.bind_text(id_http, fn() { "HTTP (loopback): \{self.http.get()}" })
  rt.bind_text(id_clicks, fn() { "Clicks: \{self.clicks.get()}" })
  rt.bind_text(id_status, fn() { "Status: \{self.status.get()}" })
}

///|
/// The timer tick that drives the lookup resource: it changes every two ticks.
pub fn AsyncApp::lookup_key(self : AsyncApp) -> Int32 {
  self.ticks.get() / 2
}

///|
/// Run `f` as part of the app's reactive scope (effects, memos, bindings and
/// resources created inside end with the session); `None` before `setup`.
pub fn[R] AsyncApp::in_scope(self : AsyncApp, f : () -> R) -> R? {
  match self.scope.val {
    Some(owner) => Some(owner.run(f))
    None => None
  }
}

///|
pub impl @core.App for AsyncApp with fn on_event(self, event) {
  match event {
    Pressed(id) if id == id_button => self.clicks.update(fn(n) { n + 1 })
    _ => ()
  }
}

///|
/// The async tasks report here. Each call sets a `Signal`, which wakes the
/// runner; the commit follows on the runner's next turn, on the UI thread.
pub fn AsyncApp::set_ticks(self : AsyncApp, ticks : Int32) -> Unit {
  self.ticks.set(ticks)
}

///|
pub fn AsyncApp::set_file(self : AsyncApp, text : String) -> Unit {
  self.file.set(text)
}

///|
pub fn AsyncApp::set_http(self : AsyncApp, text : String) -> Unit {
  self.http.set(text)
}

///|
pub fn AsyncApp::set_status(self : AsyncApp, text : String) -> Unit {
  self.status.set(text)
}

///|
/// The app's runtime (for resources created by the tasks).
pub fn AsyncApp::runtime_of(self : AsyncApp) -> @core.Runtime {
  self.runtime
}

///|
/// End the app (and so cancel every task) from any task.
pub fn AsyncApp::quit(self : AsyncApp) -> Unit {
  self.runtime.quit()
}

///|
pub fn AsyncApp::ticks(self : AsyncApp) -> Int32 {
  self.ticks.get()
}

///|
pub fn AsyncApp::clicks(self : AsyncApp) -> Int32 {
  self.clicks.get()
}

///|
pub fn AsyncApp::status(self : AsyncApp) -> String {
  self.status.get()
}

///|
pub fn AsyncApp::file(self : AsyncApp) -> String {
  self.file.get()
}

///|
pub fn AsyncApp::http(self : AsyncApp) -> String {
  self.http.get()
}

///|
/// The one-line summary `--selftest` prints.
pub fn AsyncApp::report(self : AsyncApp) -> String {
  "luna-async: ticks=\{self.ticks.get()} clicks=\{self.clicks.get()} file=[\{self.file.get()}] http=[\{self.http.get()}]"
}

///|
/// What a completed self-test must show: the timer ran, and both the file
/// and the loopback request delivered their content (and, with
/// `require_click`, that the button was clicked while all of that ran).
pub fn AsyncApp::selftest_passed(
  self : AsyncApp,
  require_click~ : Bool = false,
) -> Bool {
  (!require_click || self.clicks.get() >= 1) &&
  self.ticks.get() >= 3 &&
  self.file.get() == expected_file_text &&
  self.http.get() == expected_http_text
}

///|
pub let expected_file_text : String = "hello from an async file"

///|
pub let expected_http_text : String = "hello over loopback HTTP"
