///|
/// End-to-end app for Wave 2A on GTK: the TSX app in `app.luna.tsx` (a card with
/// hover / pressed looks, a SplitPane, Tabs, a Jump button and a VirtualList of
/// 1,500 rows) on a real GTK window behind a `TracingHost`.
/// `tests/gtk-wave2.sh` drives it with real X11 pointer input and reads the trace.
extern "C" fn exit_process(code : Int32) -> Unit = "exit"

///|
extern "C" fn c_flush_all(stream : Int64) -> Int32 = "fflush"

///|
fn main {
  match @gtk.open_host() {
    Some(host) => {
      // the script derives the other IDs of a built-in component from these:
      // SplitPane: first = id + 1, divider = id + 2, second = id + 3;
      // Tabs: bar = id + 1, panel = id + 2, then (tab, label) per <Tab>;
      // VirtualList: inner column = id + 1
      println(
        "ids card=\{id_card} split=\{id_split} tabs=\{id_tabs} jump=\{id_jump} list=\{id_list}",
      )
      ignore(c_flush_all(0L))
      let traced = @core.TracingHost::new(host, fn(line) {
        println(line)
        ignore(c_flush_all(0L))
      })
      match @core.run(traced, Wave2::new()) {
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
