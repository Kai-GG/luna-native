///|
/// Run the sample app on an already opened host and return a process exit
/// code. Every platform launcher is `open host; launch(host)`, so the code
/// that differs per desktop is only how the host is opened.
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
      CounterApp::new(),
    )
  } else {
    @core.run(host, CounterApp::new())
  }
  match result {
    Ok(_) => 0
    Err(e) => {
      println("luna: run failed: \{describe(e)}")
      1
    }
  }
}

///|
fn describe(error : @core.RunError) -> String {
  match error {
    ProtocolMismatch(v) =>
      "host speaks protocol \{v}, core speaks \{@core.protocol_version}"
    InvalidTree(e) => "invalid element tree: \{@core.describe_tree_error(e)}"
    BatchRejected => "the host rejected a patch batch"
    PlacementRejected => "the host rejected frame placement"
  }
}
