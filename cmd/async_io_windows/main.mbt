///|
/// The async I/O sample on windows: timers, a file round trip and a loopback HTTP
/// request run beside the window without freezing it. `--selftest` quits by
/// itself once everything arrived and fails unless it all worked;
/// `--selftest-click` also waits for the button to be clicked.
async fn main {
  let args = @env.args()
  let require_click = args.contains("--selftest-click")
  let selftest = require_click || args.contains("--selftest")
  let app = @demo.AsyncApp::new()
  let tasks = app.tasks(selftest~, require_click~)
  app.finish(@windows.run_app(app, tasks~), selftest~, require_click~)
}
