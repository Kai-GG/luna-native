///|
extern "C" fn fail(code : Int32) -> Unit = "exit"

///|
fn main {
  let host = match @windows.open_host() {
    Some(h) => h
    None => {
      fail(1)
      return
    }
  }
  let root = @core.column(1, [
    @core.input(2, "", style=@core.Style::flex(1)),
    @core.label(3, "waiting"),
  ])
  if !host.apply(@core.initial(root)) || !@core.relayout(host, root) {
    fail(2)
    return
  }
  while true {
    match host.next_typed_event() {
      TextChanged(2, text) =>
        if !host.apply([SetText(3, text)]) {
          fail(3)
          return
        }
      Resized =>
        if !@core.relayout(host, root) {
          fail(4)
          return
        }
      Closed | CloseRequested(0) => break
      _ => ()
    }
  }
  host.close()
}
