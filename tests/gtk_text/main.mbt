///|
extern "C" fn fail(code : Int32) -> Unit = "exit"

///|
extern "C" fn wait_for_key_release(microseconds : Int32) -> Int32 = "usleep"

///|
fn main {
  let host = match @gtk.GtkHost::open() {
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
    children: [{ id: 2, kind: "input", text: "", children: [], }],
  }
  if !@gtk.apply(@core.initial(root)) || !@core.relayout(host, root) {
    fail(2)
    return
  }
  let mut edits = 0
  while true {
    match @gtk.next_typed_event() {
      TextChanged(2, text) => {
        edits = edits + 1
        if text == "Hello world" {
          break
        }
      }
      Resized =>
        if !@core.relayout(host, root) {
          fail(3)
          return
        }
      Closed => {
        fail(4)
        return
      }
      _ => ()
    }
  }
  let _ = wait_for_key_release(200000)
  @gtk.close()
  if edits < 2 {
    fail(5)
    return
  }
  println("GTK text input passed")
}
