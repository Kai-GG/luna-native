///|
extern "C" fn c_flush_all(stream : Int64) -> Int32 = "fflush"

///|
fn say(line : String) -> Unit {
  println(line)
  ignore(c_flush_all(0L))
}

///|
/// Luna AI Chat on Windows (Win32 + WinHTTP SSE & WebSocket).
async fn main {
  let opts = @app.LaunchOptions::parse(@env.args())
  let tasks = @app.launch_tasks(
    @httpc.NativeHttpClient::new(),
    @httpc.NativeWebSocketClient::new(),
    "windows",
    opts,
    say,
  )
  let result = if opts.trace {
    @windows.run_app(@app.AiChat::new(), tasks~, trace=say)
  } else {
    @windows.run_app(@app.AiChat::new(), tasks~)
  }
  match result {
    Ok(_) => ()
    Err(e) => {
      say("ai_chat: \{@core.describe_run_error(e)}")
      fail("ai_chat failed")
    }
  }
}
