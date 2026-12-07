///|
test "GTK mounts, receives a native click, and applies MoonBit update" {
  assert_true(open())
  let before = counter_tree(0)
  assert_true(apply(@core.initial(before)))
  assert_false(apply([Create(2, 1, 0, "label", "duplicate")]))
  assert_false(apply([Create(4, 2, 0, "button", "bad parent")]))
  assert_eq(host_click(3), 0)
  assert_eq(next_event(), 3)
  let after = counter_tree(1)
  assert_true(apply(@core.update(before, after)))
  let text = @utf8.encode("Count: 1")
  assert_eq(host_text_is(2, text, text.length()), 1)
  assert_eq(host_remove(1), 0)
  assert_true(apply(@core.initial(after)))
  assert_eq(host_text_is(2, text, text.length()), 1)
  let unicode = @utf8.encode("你好 🌙")
  assert_eq(host_text(2, unicode, unicode.length()), 0)
  assert_eq(host_text_is(2, unicode, unicode.length()), 1)
  assert_eq(host_click(3), 0)
  assert_eq(host_pending(), 1)
  assert_eq(host_remove(1), 0)
  assert_eq(host_pending(), 0)
  assert_true(apply(@core.initial(after)))
  assert_eq(host_click(3), 0)
  assert_eq(next_event(), 3)
  assert_eq(host_remove(1), 0)
  assert_true(
    apply([
      Create(1, 0, 0, "column", ""),
      Create(4, 1, 0, "row", ""),
      Create(5, 4, 0, "label", "nested"),
    ]),
  )
  assert_eq(host_remove(1), 0)
  assert_true(apply(@core.initial(after)))
  assert_eq(host_remove(1), 0)
  assert_true(
    apply([Create(1, 0, 0, "column", ""), Create(6, 1, 0, "input", "initial")]),
  )
  assert_true(apply([SetText(6, "controlled")]))
  assert_eq(host_pending(), 0)
  let first = @utf8.encode("你好")
  let second = @utf8.encode("🌙")
  assert_eq(host_edit(6, first, first.length()), 0)
  assert_eq(host_edit(6, second, second.length()), 0)
  assert_eq(next_typed_event(), @core.TextChanged(6, "你好"))
  assert_eq(next_typed_event(), @core.TextChanged(6, "🌙"))
  assert_eq(host_edit(6, first, first.length()), 0)
  assert_eq(host_remove(6), 0)
  assert_eq(host_pending(), 0)
  assert_true(apply([Create(6, 1, 0, "input", "again")]))
  let empty = @utf8.encode("")
  assert_eq(host_edit(6, empty, empty.length()), 0)
  assert_eq(next_typed_event(), @core.TextChanged(6, ""))
  host_close_window()
  assert_eq(next_event(), 0)
  close()
}

///|
#borrow(text)
extern "C" fn host_text_is(id : Int32, text : Bytes, len : Int32) -> Int32 = "luna_gtk_test_text_is"

///|
extern "C" fn host_click(id : Int32) -> Int32 = "luna_gtk_test_click"

///|
extern "C" fn host_pending() -> Int32 = "luna_gtk_test_pending"

///|
extern "C" fn host_close_window() -> Unit = "luna_gtk_test_close_window"

///|
#borrow(text)
extern "C" fn host_edit(id : Int32, text : Bytes, len : Int32) -> Int32 = "luna_gtk_test_edit"

///|
/// The tree of a counter with a label (ID 2) and a button (ID 3).
fn counter_tree(count : Int32) -> @core.Element {
  @core.column(1, [
    @core.label(2, "Count: \{count}"),
    @core.button(3, "Increment"),
  ])
}
