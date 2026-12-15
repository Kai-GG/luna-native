///|
test "GTK mounts, receives a native click, and applies MoonBit update" {
  let host = open_host().unwrap()
  let apply = fn(patches) { host.apply(patches) }
  let next_event = fn() { host.next_typed_event() }
  let before = counter_tree(0)
  assert_true(apply(@core.initial(before)))
  assert_false(apply([Create(2, 1, 0, "label", "duplicate")]))
  assert_false(apply([Create(4, 2, 0, "button", "bad parent")]))
  assert_eq(host_click(3), 0)
  assert_eq(next_event(), @core.Pressed(3))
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
  assert_eq(next_event(), @core.Pressed(3))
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
  assert_eq(next_event(), @core.TextChanged(6, "你好"))
  assert_eq(next_event(), @core.TextChanged(6, "🌙"))
  assert_eq(host_edit(6, first, first.length()), 0)
  assert_eq(host_remove(6), 0)
  assert_eq(host_pending(), 0)
  assert_true(apply([Create(6, 1, 0, "input", "again")]))
  let empty = @utf8.encode("")
  assert_eq(host_edit(6, empty, empty.length()), 0)
  assert_eq(next_event(), @core.TextChanged(6, ""))
  // Check boxes, toggles, enabling, scroll containers, text areas.
  assert_eq(host_remove(1), 0)
  assert_true(
    apply([
      Create(1, 0, 0, "column", ""),
      Create(10, 1, 0, "checkbox", "agree"),
      Create(11, 1, 1, "toggle", "fast"),
      SetChecked(11, true),
      Create(12, 1, 2, "scroll", ""),
      Create(13, 12, 0, "label", "inside"),
      Create(14, 12, 1, "button", "inside button"),
      Create(15, 1, 3, "textarea", "line1\nline2"),
    ]),
  )
  assert_eq(host_checked(10), 0)
  assert_eq(host_checked(11), 1)
  assert_eq(host_toggle(10), 0)
  assert_eq(next_event(), @core.Toggled(10, true))
  // a programmatic SetChecked is not echoed back as an event
  assert_true(apply([SetChecked(10, false)]))
  assert_eq(host_pending(), 0)
  assert_eq(host_checked(10), 0)
  assert_true(apply([SetEnabled(10, false), SetEnabled(10, true), Focus(10)]))
  assert_false(apply([SetChecked(13, true)]))
  assert_false(apply([ScrollTo(10, 0, 0)]))
  assert_true(apply([ScrollTo(12, 0, 0), SetSelection(15, 1, 3)]))
  assert_false(apply([Create(16, 13, 0, "label", "label is not a container")]))
  let p = @core.Frame::new
  assert_true(
    @core.Host::place(host, [
      p(1, 0, 0, 300, 200),
      p(10, 0, 0, 100, 24),
      p(11, 0, 30, 100, 28),
      {
        id: 12,
        x: 0,
        y: 60,
        width: 300,
        height: 60,
        content_width: 300,
        content_height: 200,
      },
      p(13, 0, 0, 300, 20),
      p(14, 0, 30, 120, 30),
      p(15, 0, 130, 300, 60),
    ]),
  )
  // removing a scroll container destroys the widgets inside it too
  assert_eq(host_remove(12), 0)
  assert_false(apply([SetText(13, "gone")]))
  // Desktop integration: title, RGBA icon, menus, cursor, clipboard, multi-window, theme
  assert_true(apply([SetTitle(0, "Luna Updated")]))
  let title_b = @utf8.encode("Luna Updated")
  assert_eq(host_title_is(0, title_b, title_b.length()), 1)
  let rgba = Bytes::make(16, b'\x80')
  assert_true(apply([SetIcon(0, 2, 2, rgba)]))
  assert_eq(host_has_icon(0), 1)
  assert_true(
    apply([
      SetMenu(0, [
        @core.menu("Actions", [
          @core.menu_item(101, "Reset", shortcut="r"),
          @core.menu_separator(),
          @core.menu_item(102, "Disabled", enabled=false),
        ]),
      ]),
    ]),
  )
  assert_true(apply([SetCursor(10, @core.cursor_pointer), SetCursor(10, "")]))
  assert_false(apply([SetCursor(10, "unknown")]))
  assert_true(apply([SetClipboard("Luna clip 🌙"), ReadClipboard(42)]))
  // Drain any activation/resize events before checking ClipboardRead
  let mut got_clip = false
  for _i = 0; _i < 10; _i = _i + 1 {
    match next_event() {
      @core.ClipboardRead(42, "Luna clip 🌙") => {
        got_clip = true
        break
      }
      _ => ()
    }
  }
  assert_true(got_clip)
  assert_true(
    apply([
      OpenWindow(1, "Secondary", 280, 180),
      Create(50, -1, 0, "column", ""),
      Create(51, 50, 0, "button", "In Window 1"),
      SetTitle(1, "Secondary Renamed"),
    ]),
  )
  let sub_title = @utf8.encode("Secondary Renamed")
  assert_eq(host_title_is(1, sub_title, sub_title.length()), 1)
  assert_true(
    @core.Host::place(host, [p(50, 0, 0, 280, 180), p(51, 0, 0, 120, 30)]),
  )
  assert_eq(host_click(51), 0)
  let mut got_sub_click = false
  for _i = 0; _i < 10; _i = _i + 1 {
    match next_event() {
      @core.Pressed(51) => {
        got_sub_click = true
        break
      }
      _ => ()
    }
  }
  assert_true(got_sub_click)
  assert_true(apply([CloseWindow(1)]))
  assert_false(apply([SetText(51, "closed")]))
  // Dynamic theme notification via GtkSettings
  assert_eq(host_set_prefer_dark(1), 0)
  let mut got_dark = false
  for _i = 0; _i < 10; _i = _i + 1 {
    match next_event() {
      @core.ThemeChanged(@core.Dark) => {
        got_dark = true
        break
      }
      _ => ()
    }
  }
  assert_true(got_dark)
  assert_eq(host_remove(1), 0)
  host_close_window()
  assert_eq(next_event(), @core.Closed)
  host.close()
}

///|
extern "C" fn host_toggle(id : Int32) -> Int32 = "luna_gtk_test_toggle"

///|
extern "C" fn host_checked(id : Int32) -> Int32 = "luna_gtk_test_checked"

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
#borrow(text)
extern "C" fn host_title_is(win_id : Int32, text : Bytes, len : Int32) -> Int32 = "luna_gtk_test_title_is"

///|
extern "C" fn host_has_icon(win_id : Int32) -> Int32 = "luna_gtk_test_has_icon"

///|
extern "C" fn host_set_prefer_dark(dark : Int32) -> Int32 = "luna_gtk_test_set_prefer_dark"

///|
/// The tree of a counter with a label (ID 2) and a button (ID 3).
fn counter_tree(count : Int32) -> @core.Element {
  @core.column(1, [
    @core.label(2, "Count: \{count}"),
    @core.button(3, "Increment"),
  ])
}

///|
test "GTK SetWindowSize sizes the primary window before and after it is shown" {
  let host = open_host().unwrap()
  defer host.close()
  // The host opens window 0 at its default 360x240.
  assert_eq(@core.Host::window_viewport(host, 0), (360, 240))
  // Before anything is mounted (the window is not shown yet): the way the
  // runner applies a declared primary-window size at startup.
  assert_true(host.apply([SetWindowSize(0, 460, 560)]))
  assert_eq(@core.Host::window_viewport(host, 0), (460, 560))
  assert_true(host.apply(@core.initial(counter_tree(0))))
  assert_eq(@core.Host::window_viewport(host, 0), (460, 560))
  // After it is shown: an explicit resize of the live window.
  assert_true(host.apply([SetWindowSize(0, 500, 300)]))
  assert_eq(@core.Host::window_viewport(host, 0), (500, 300))
  // Invalid requests are rejected without touching the window.
  assert_false(host.apply([SetWindowSize(0, 0, 300)]))
  assert_false(host.apply([SetWindowSize(0, 500, -5)]))
  assert_false(host.apply([SetWindowSize(7, 500, 300)]))
  assert_eq(@core.Host::window_viewport(host, 0), (500, 300))
}
