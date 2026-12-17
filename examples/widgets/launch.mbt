///|
/// Run the TSX widgets gallery on an already opened host and return a process exit
/// code. Every platform launcher is `open host; launch(host)`.
///
/// With `--trace` among the arguments, every batch, frame list and event is
/// printed as a `luna: ...` line (see `core.TracingHost`), and `flush` is
/// called after each line so an observer can follow a running app.
pub fn[H : @core.Host] launch(
  host : H,
  flush~ : () -> Unit = fn() {  },
) -> Int32 {
  let trace = @env.args().contains("--trace")
  let result = if trace {
    @core.run(
      @core.TracingHost::new(host, fn(line) {
        println(line)
        flush()
      }),
      WidgetsApp::new(),
    )
  } else {
    @core.run(host, WidgetsApp::new())
  }
  match result {
    Ok(_) => 0
    Err(e) => {
      println("luna: run failed: \{@core.describe_run_error(e)}")
      1
    }
  }
}
