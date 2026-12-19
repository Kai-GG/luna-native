///|
extern "C" fn c_flush_all(stream : Int64) -> Int32 = "fflush"

///|
fn say(line : String) -> Unit {
  println(line)
  ignore(c_flush_all(0L))
}

///|
/// Luna Stream & Log Workbench on windows: real HTTPS (or, with `--fixture`, a built-in
/// loopback fixture server) and a local data file; see `examples/stream_workbench`.
/// `--trace` prints the `luna:` protocol lines the end-to-end script reads.
async fn main {
  let opts = @app.LaunchOptions::parse(@env.args())
  let tasks = @app.launch_tasks(
    @httpc.NativeHttpClient::new(),
    "windows",
    opts,
    say,
  )
  let result = if opts.trace {
    @windows.run_app(@app.StreamWorkbench::new(), tasks~, trace=say)
  } else {
    @windows.run_app(@app.StreamWorkbench::new(), tasks~)
  }
  match result {
    Ok(_) => ()
    Err(e) => {
      say("stream_workbench: \{@core.describe_run_error(e)}")
      fail("stream_workbench failed")
    }
  }
}
