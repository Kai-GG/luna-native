///|
#borrow(text)
extern "C" fn text_is(id : Int32, text : Bytes, len : Int32) -> Int32 = "luna_gtk_test_text_is"

///|
extern "C" fn fail(code : Int32) -> Unit = "exit"

///|
fn main {
  if !@gtk.open() {
    fail(1)
    return
  }
  let before : @core.Counter = { count: 0, }
  if !@gtk.apply(@core.initial(before.view())) {
    fail(2)
    return
  }
  let id = @gtk.next_event()
  let after = before.press(id)
  if !@gtk.apply(@core.update(before.view(), after.view())) {
    fail(3)
    return
  }
  let text = @utf8.encode("Count: 1")
  let ok = id == 3 && text_is(2, text, text.length()) == 1
  @gtk.close()
  if !ok {
    fail(4)
  }
  println("GTK input and update passed")
}
