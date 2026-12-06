///|
extern "C" fn fail(code : Int32) -> Unit = "exit"

///|
fn main {
  let host = match @windows.WindowsHost::open() {
    Some(h) => h
    None => {
      fail(1)
      return
    }
  }
  let root : @core.Element = {
    id: 1,
    kind: "column",
    text: "",
    children: [
      { id: 2, kind: "input", text: "", children: [], },
      { id: 3, kind: "label", text: "waiting", children: [], },
    ],
  }
  if !@windows.apply(@core.initial(root)) || !@core.relayout(host, root) {
    fail(2)
    return
  }
  while true {
    match @windows.next_typed_event() {
      TextChanged(2, text) =>
        if !@windows.apply([SetText(3, text)]) {
          fail(3)
          return
        }
      Resized =>
        if !@core.relayout(host, root) {
          fail(4)
          return
        }
      Closed => break
      _ => ()
    }
  }
  @windows.close()
}
