///|
extern "C" fn exit_process(code : Int32) -> Unit = "exit"

///|
fn main {
  match @windows.WindowsHost::open() {
    Some(host) =>
      if !@core.run_counter(host) {
        println("Cannot apply UI update")
        exit_process(1)
      }
    None => {
      println("Cannot initialize Windows host")
      exit_process(1)
    }
  }
}
