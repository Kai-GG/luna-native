///|
/// The async I/O sample: a window that stays responsive while timers, file
/// system and network requests run next to it. This package is only the
/// model and the view, on `@core` alone, so it is tested headless on every
/// target; `examples/async_tasks` holds the actual async I/O and
/// `cmd/async_io*` runs both on a desktop with `run_app`.
///
/// Element IDs: 1 root column, 2 title, 3 timer label, 4 file label,
/// 5 http label, 6 button, 7 clicks label, 8 status label.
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
pub struct AsyncApp {
  priv runtime : @core.Runtime
  priv ticks : @core.Signal[Int32]
  priv file : @core.Signal[String]
  priv http : @core.Signal[String]
  priv clicks : @core.Signal[Int32]
  priv status : @core.Signal[String]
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
  }
}

///|
pub impl @core.App for AsyncApp with fn runtime(self) {
  self.runtime
}

///|
pub impl @core.App for AsyncApp with fn view(self) {
  @core.column(
    1,
    [
      @core.label(2, "Async I/O: the window never freezes"),
      @core.label(id_ticks, "Timer ticks: \{self.ticks.get()}"),
      @core.label(id_file, "File: \{self.file.get()}"),
      @core.label(id_http, "HTTP (loopback): \{self.http.get()}"),
      @core.button(id_button, "Click me while it loads"),
      @core.label(id_clicks, "Clicks: \{self.clicks.get()}"),
      @core.label(id_status, "Status: \{self.status.get()}"),
    ],
    style={ ..@core.Style::new(), gap: @core.gap_all(8.0), },
  )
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
