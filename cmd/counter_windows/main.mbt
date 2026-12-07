///|
extern "C" fn exit_process(code : Int32) -> Unit = "exit"

///|
extern "C" fn c_flush_all(stream : Int64) -> Int32 = "fflush"

///|
fn main {
  match @windows.WindowsHost::open() {
    Some(host) => {
      let code = @sample.launch(host, flush=fn() { ignore(c_flush_all(0L)) })
      if code != 0 {
        exit_process(code)
      }
    }
    None => {
      println("Cannot initialize Win32 or open a window")
      exit_process(1)
    }
  }
}
