///|
extern "C" fn exit_process(code : Int32) -> Unit = "exit"

///|
fn main {
  match @gtk.GtkHost::open() {
    Some(host) =>
      if !@core.run_counter(host) {
        println("Cannot apply UI update")
        exit_process(1)
      }
    None => {
      println("Cannot initialize GTK 3 or connect to a display")
      exit_process(1)
    }
  }
}
