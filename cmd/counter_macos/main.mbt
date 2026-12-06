///|
extern "C" fn exit_process(code : Int32) -> Unit = "exit"

///|
fn main {
  match @macos.MacOSHost::open() {
    Some(host) =>
      if !@core.run_counter(host) {
        println("Cannot apply UI update")
        exit_process(1)
      }
    None => {
      println("Cannot initialize macOS host; use the main thread")
      exit_process(1)
    }
  }
}
