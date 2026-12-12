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
  let host = match @gtk.open_host() {
    Some(h) => h
    None => {
      fail(1)
      return
    }
  }
  let before = counter_tree(0)
  if !host.apply(@core.initial(before)) || !@core.relayout(host, before) {
    fail(2)
    return
  }
  let mut ev = host.next_typed_event()
  // Focus, key and resize notifications may come before the press.
  while ev != @core.Pressed(3) && ev != @core.Closed {
    if ev == @core.Resized && !@core.relayout(host, before) {
      fail(5)
      return
    }
    // The host swallows Tab; moving focus is the runner's job, done here by hand.
    if ev == @core.KeyPressed("Tab", 0) && !host.apply([@core.Focus(3)]) {
      fail(6)
      return
    }
    ev = host.next_typed_event()
  }
  let after = counter_tree(1)
  if !host.apply(@core.update(before, after)) {
    fail(3)
    return
  }
  let text = @utf8.encode("Count: 1")
  let ok = ev == @core.Pressed(3) &&
    text_is(2, text, text.length()) == 1 &&
    frame_is(2, 0, 0, 300, 96) == 1 &&
    frame_is(3, 0, 104, 300, 96) == 1
  host.close()
  if !ok {
    fail(4)
  }
  println("GTK input and update passed")
}

///|
fn counter_tree(count : Int32) -> @core.Element {
  // Two 96-tall rows and an 8 gap fill a 300x200 window exactly.
  @core.column(
    1,
    [
      @core.label(2, "Count: \{count}", style=@core.Style::tall(96)),
      @core.button(3, "Increment", style=@core.Style::tall(96)),
    ],
    style={ ..@core.Style::new(), gap: @core.gap_all(8.0), },
  )
}
