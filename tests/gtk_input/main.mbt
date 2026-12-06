///|
#borrow(text)
extern "C" fn text_is(id : Int32, text : Bytes, len : Int32) -> Int32 = "luna_gtk_test_text_is"

///|
extern "C" fn fail(code : Int32) -> Unit = "exit"

///|
extern "C" fn frame_is(
  id : Int32,
  x : Int32,
  y : Int32,
  width : Int32,
  height : Int32,
) -> Int32 = "luna_gtk_test_frame"

///|
fn main {
  let host = match @gtk.GtkHost::open() {
    Some(h) => h
    None => {
      fail(1)
      return
    }
  }
  let before : @core.Counter = { count: 0, }
  if !@gtk.apply(@core.initial(before.view())) ||
    !@core.relayout(host, before.view()) {
    fail(2)
    return
  }
  let mut id = @gtk.next_event()
  while id == -1 {
    if !@core.relayout(host, before.view()) {
      fail(5)
      return
    }
    id = @gtk.next_event()
  }
  let after = before.press(id)
  if !@gtk.apply(@core.update(before.view(), after.view())) {
    fail(3)
    return
  }
  let text = @utf8.encode("Count: 1")
  let ok = id == 3 &&
    text_is(2, text, text.length()) == 1 &&
    frame_is(2, 0, 0, 300, 96) == 1 &&
    frame_is(3, 0, 104, 300, 96) == 1
  @gtk.close()
  if !ok {
    fail(4)
  }
  println("GTK input and update passed")
}
