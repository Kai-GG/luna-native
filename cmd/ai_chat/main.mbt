///|
extern "C" fn c_flush_all(stream : Int64) -> Int32 = "fflush"

///|
fn say(line : String) -> Unit {
  println(line)
  ignore(c_flush_all(0L))
}

///|
/// Luna AI Chat on Linux (GTK 3): multi-file TSX client with native SSE
/// streaming, full-duplex WebSocket live rooms, variable-height VirtualList,
/// Markdown, Table, Tree, Modal, Popover, secondary Settings window and
/// persistence. `--fixture` starts loopback SSE + WebSocket fixture servers;
/// `--trace` prints `luna:` protocol lines and `luna-ids:` for E2E scripts.
async fn main {
  let opts = @app.LaunchOptions::parse(@env.args())
  if opts.trace {
    say(
      "luna-ids: chat_list=\{@app.id_chat_list} prompt_input=\{@app.id_prompt_input} send_btn=\{@app.id_send_btn} stop_btn=\{@app.id_stop_btn} demo_btn=\{@app.id_demo_btn} bench_btn=\{@app.id_bench_btn} palette_btn=\{@app.id_palette_btn} mode_pop_btn=\{@app.id_mode_pop_btn} ws_toggle_btn=\{@app.id_ws_toggle_btn} settings_btn=\{@app.id_settings_btn} clear_btn=\{@app.id_clear_btn} workspace_tree=\{@app.id_workspace_tree} inspector_tabs=\{@app.id_inspector_tabs} status_flash=\{@app.id_status_flash} settings_save_btn=\{@app.id_settings_save_btn} settings_close_btn=\{@app.id_settings_close_btn} new_chat_btn=\{@app.id_new_chat_btn}",
    )
  }
  let tasks = @app.launch_tasks(
    @httpc.NativeHttpClient::new(),
    @httpc.NativeWebSocketClient::new(),
    "linux",
    opts,
    say,
  )
  let result = if opts.trace {
    @gtk.run_app(@app.AiChat::new(), tasks~, trace=say)
  } else {
    @gtk.run_app(@app.AiChat::new(), tasks~)
  }
  match result {
    Ok(_) => ()
    Err(e) => {
      say("ai_chat: \{@core.describe_run_error(e)}")
      fail("ai_chat failed")
    }
  }
}
