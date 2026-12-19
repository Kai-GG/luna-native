///|
/// End-to-end app for v0.6.0 Wave 2A on GTK: the TSX app in `app.luna.tsx`
/// (variable-height VirtualList, Markdown, Table, Tree, focus / key props and
/// a Modal) on a real GTK window behind a `TracingHost`.
/// `tests/gtk-wave2a-v060.sh` drives it with real X11 input and reads the trace.
extern "C" fn exit_process(code : Int32) -> Unit = "exit"

///|
extern "C" fn c_flush_all(stream : Int64) -> Int32 = "fflush"

///|
fn main {
  match @gtk.open_host() {
    Some(host) => {
      // the script derives the IDs of a built-in component from these:
      // Table: header = id + 1, body = id + 2, inner = id + 3, then
      // (head, label, grip) per column; Tree: body = id + 1, inner = id + 2;
      // VirtualList: inner = id + 1
      println(
        "ids status=\{id_status} jump=\{id_jump} end=\{id_end} grow=\{id_grow} modal_btn=\{id_modal_btn} log=\{id_log} md=\{id_md} table=\{id_table} tree=\{id_tree} focus_row=\{id_focus_row}",
      )
      ignore(c_flush_all(0L))
      let traced = @core.TracingHost::new(host, fn(line) {
        println(line)
        ignore(c_flush_all(0L))
      })
      match @core.run(traced, Wave2aV060::new()) {
        Ok(_) => ()
        Err(e) => {
          println(@core.describe_run_error(e))
          exit_process(1)
        }
      }
    }
    None => {
      println("Cannot initialize GTK 3 or open a window")
      exit_process(1)
    }
  }
}
