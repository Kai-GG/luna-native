///|
let wt_png : Bytes = b"\x89\x50\x4e\x47\x0d\x0a\x1a\x0a\x00\x00\x00\x0d\x49\x48\x44\x52\x00\x00\x00\x10\x00\x00\x00\x08\x08\x02\x00\x00\x00\x7f\x14\xe8\xc0\x00\x00\x00\x16\x49\x44\x41\x54\x78\xda\x63\xf8\xcf\xc0\x80\x15\xe1\x10\xfe\xcf\x30\xaa\x81\x16\x1a\x00\xa5\x37\x7f\x81\x91\x9b\x35\x55\x00\x00\x00\x00\x49\x45\x4e\x44\xae\x42\x60\x82"

///|
let wt_jpeg : Bytes = b"\xff\xd8\xff\xfe\x00\x10\x4c\x61\x76\x63\x35\x39\x2e\x33\x37\x2e\x31\x30\x30\x00\xff\xdb\x00\x43\x00\x08\x04\x04\x04\x04\x04\x05\x05\x05\x05\x05\x05\x06\x06\x06\x06\x06\x06\x06\x06\x06\x06\x06\x06\x06\x07\x07\x07\x08\x08\x08\x07\x07\x07\x06\x06\x07\x07\x08\x08\x08\x08\x09\x09\x09\x08\x08\x08\x08\x09\x09\x0a\x0a\x0a\x0c\x0c\x0b\x0b\x0e\x0e\x0e\x11\x11\x14\xff\xc4\x00\x4e\x00\x01\x01\x01\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x06\x07\x01\x01\x01\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x06\x07\x10\x01\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x11\x01\x01\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x00\x21\xff\xc0\x00\x11\x08\x00\x10\x00\x20\x03\x01\x22\x00\x02\x11\x00\x03\x11\x00\xff\xda\x00\x0c\x03\x01\x00\x02\x11\x03\x11\x00\x3f\x00\x9d\x00\x29\x3c\x6c\x80\x03\xd5\xba\xbf\xff\xd9"

///|
extern "C" fn wt_handle(id : Int32) -> Int64 = "luna_gtk_test_handle"

///|
extern "C" fn wt_image(id : Int32, what : Int32) -> Int32 = "luna_gtk_test_image"

///|
extern "C" fn wt_image_pixel(id : Int32, x : Int32, y : Int32) -> Int64 = "luna_gtk_test_image_pixel"

///|
extern "C" fn wt_choose(id : Int32, index : Int32) -> Int32 = "luna_gtk_test_choose"

///|
extern "C" fn wt_active(id : Int32) -> Int32 = "luna_gtk_test_active"

///|
extern "C" fn wt_slide(id : Int32, pos : Int32) -> Int32 = "luna_gtk_test_slide"

///|
extern "C" fn wt_position(id : Int32) -> Int32 = "luna_gtk_test_position"

///|
extern "C" fn wt_ticks(id : Int32) -> Int32 = "luna_gtk_test_ticks"

///|
extern "C" fn wt_progress(id : Int32, what : Int32) -> Int32 = "luna_gtk_test_progress"

///|
extern "C" fn wt_menu(id : Int32, what : Int32, k : Int32) -> Int32 = "luna_gtk_test_menu"

///|
extern "C" fn wt_pending() -> Int32 = "luna_gtk_test_pending"

///|
fn px(rgba : Int64) -> (Int32, Int32, Int32) {
  (
    ((rgba >> 24) & 0xffL).to_int(),
    ((rgba >> 16) & 0xffL).to_int(),
    ((rgba >> 8) & 0xffL).to_int(),
  )
}

///|
fn near(
  a : (Int32, Int32, Int32),
  b : (Int32, Int32, Int32),
  tol : Int32,
) -> Bool {
  (a.0 - b.0).abs() <= tol &&
  (a.1 - b.1).abs() <= tol &&
  (a.2 - b.2).abs() <= tol
}

///|
fn place_node(
  host : @common.NativeHost[GtkShim],
  id : Int32,
  w : Int32,
  h : Int32,
) -> Bool {
  @core.Host::place(host, [@core.Frame::new(id, 0, 0, w, h)])
}

///|
test "GTK decodes PNG, JPEG and raw RGBA with the OS decoder and fits them" {
  let host = open_host().unwrap()
  defer host.close()
  assert_true(
    host.apply([Create(1, 0, 0, "column", ""), Create(2, 1, 0, "image", "")]),
  )
  // PNG: 16x8, red left half, blue right half
  assert_true(host.apply([SetImage(2, Encoded(wt_png))]))
  assert_eq(host.next_typed_event(), @core.ImageDecoded(2, 16, 8))
  assert_eq(wt_image(2, 0), 16)
  assert_eq(wt_image(2, 1), 8)
  // contain (the default): 2:1 into 100x100 is 100x50, letterboxed
  assert_true(place_node(host, 2, 100, 100))
  assert_eq((wt_image(2, 2), wt_image(2, 3)), (100, 50))
  assert_true(near(px(wt_image_pixel(2, 10, 25)), (255, 0, 0), 2))
  assert_true(near(px(wt_image_pixel(2, 90, 25)), (0, 0, 255), 2))
  // cover: scaled to 200x100 and cropped to the 100x100 frame
  assert_true(host.apply([SetImageFit(2, Cover)]))
  assert_eq((wt_image(2, 2), wt_image(2, 3)), (100, 100))
  assert_true(near(px(wt_image_pixel(2, 10, 50)), (255, 0, 0), 2))
  assert_true(near(px(wt_image_pixel(2, 90, 50)), (0, 0, 255), 2))
  // fill: stretched
  assert_true(host.apply([SetImageFit(2, Fill)]))
  assert_eq((wt_image(2, 2), wt_image(2, 3)), (100, 100))
  // original: its own pixels, centred, never larger than the frame
  assert_true(host.apply([SetImageFit(2, Original)]))
  assert_eq((wt_image(2, 2), wt_image(2, 3)), (16, 8))
  assert_true(place_node(host, 2, 10, 6))
  assert_eq((wt_image(2, 2), wt_image(2, 3)), (10, 6))
  // JPEG: 32x16, green left, orange right
  assert_true(place_node(host, 2, 64, 32))
  assert_true(host.apply([SetImageFit(2, Fill), SetImage(2, Encoded(wt_jpeg))]))
  assert_eq(host.next_typed_event(), @core.ImageDecoded(2, 32, 16))
  assert_true(near(px(wt_image_pixel(2, 8, 16)), (0, 160, 0), 12))
  assert_true(near(px(wt_image_pixel(2, 56, 16)), (255, 200, 0), 12))
  // raw RGBA8: 2x1, red then translucent green (not premultiplied)
  assert_true(
    host.apply([SetImage(2, Rgba(2, 1, b"\xff\x00\x00\xff\x00\xff\x00\x80"))]),
  )
  assert_eq(host.next_typed_event(), @core.ImageDecoded(2, 2, 1))
  let left = wt_image_pixel(2, 8, 16)
  assert_true(near(px(left), (255, 0, 0), 2))
  assert_eq(left & 0xffL, 255L)
  let right = wt_image_pixel(2, 56, 16)
  assert_true(near(px(right), (0, 255, 0), 2))
  assert_eq(right & 0xffL, 128L)
  // a raw image whose bytes do not match its size is refused, nothing changes
  assert_false(host.apply([SetImage(2, Rgba(2, 2, b"\xff\x00\x00\xff"))]))
  assert_eq(wt_image(2, 0), 2)
}

///|
test "GTK shows nothing, and does not crash, for corrupt images" {
  let host = open_host().unwrap()
  defer host.close()
  assert_true(
    host.apply([Create(1, 0, 0, "column", ""), Create(2, 1, 0, "image", "")]),
  )
  assert_true(place_node(host, 2, 64, 32))
  let bad : Array[Bytes] = [
    b"",
    b"not an image at all",
    wt_png[0:40].to_owned(),
    wt_jpeg[0:60].to_owned(),
    b"\x89PNG\r\n\x1a\n\x00\x00\x00\x0dIHDR\xff\xff\xff\xff\xff\xff\xff\xff",
    Bytes::make(5000, b'\xff'),
  ]
  for b in bad {
    assert_true(host.apply([SetImage(2, Encoded(b))]))
    assert_eq(host.next_typed_event(), @core.ImageDecoded(2, 0, 0))
    assert_eq(wt_image(2, 4), 0)
  }
  // a good image afterwards still works, and clearing shows nothing again
  assert_true(host.apply([SetImage(2, Encoded(wt_png))]))
  assert_eq(host.next_typed_event(), @core.ImageDecoded(2, 16, 8))
  assert_eq(wt_image(2, 4), 1)
  assert_true(host.apply([SetImage(2, Empty)]))
  assert_eq(wt_image(2, 4), 0)
  assert_eq(wt_pending(), 0)
  // the widget kinds only accept their own patches
  assert_true(host.apply([Create(3, 1, 1, "button", "b")]))
  assert_false(host.apply([SetImage(3, Empty)]))
  assert_false(host.apply([SetSelected(2, 0)]))
}

///|
test "GTK select: options, selection without echo, user choice" {
  let host = open_host().unwrap()
  defer host.close()
  assert_true(
    host.apply([
      Create(1, 0, 0, "column", ""),
      Create(2, 1, 0, "select", ""),
      SetOptions(2, ["Red", "Green", "Blue"]),
      SetSelected(2, 1),
    ]),
  )
  assert_eq(wt_active(2), 1)
  assert_eq(wt_pending(), 0)
  // programmatic changes never report an event
  assert_true(
    host.apply([SetSelected(2, 2), SetSelected(2, -1), SetSelected(2, 0)]),
  )
  assert_eq(wt_active(2), 0)
  assert_eq(wt_pending(), 0)
  assert_true(host.apply([SetOptions(2, ["One", "Two"]), SetSelected(2, 1)]))
  assert_eq(wt_active(2), 1)
  assert_eq(wt_pending(), 0)
  // the user picks
  assert_eq(wt_choose(2, 0), 0)
  assert_eq(host.next_typed_event(), @core.OptionSelected(2, 0))
  assert_true(host.apply([SetEnabled(2, false), SetEnabled(2, true), Focus(2)]))
  // an option text may be anything but NUL and a line break
  assert_true(
    host.apply([SetOptions(2, ["a b", "日本語", ""]), SetSelected(2, 2)]),
  )
  assert_eq(wt_active(2), 2)
  assert_false(host.apply([SetOptions(1, ["x"])]))
  // a select measures as wide as its longest option
  let (w1, h1) = @core.Host::measure(host, "select", "ab", 0)
  let (w2, _) = @core.Host::measure(
    host, "select", "a much longer option text", 0,
  )
  assert_true(w2 > w1)
  assert_true(h1 > 10)
}

///|
test "GTK progress shows a fraction or pulses" {
  let host = open_host().unwrap()
  defer host.close()
  assert_true(
    host.apply([Create(1, 0, 0, "column", ""), Create(2, 1, 0, "progress", "")]),
  )
  assert_eq(wt_progress(2, 0), 0)
  assert_true(host.apply([SetProgress(2, 0.25, false)]))
  assert_eq(wt_progress(2, 0), 2500)
  assert_eq(wt_progress(2, 1), 0)
  assert_true(host.apply([SetProgress(2, 1.0, false)]))
  assert_eq(wt_progress(2, 0), 10000)
  assert_true(host.apply([SetProgress(2, 0.5, true)]))
  assert_eq(wt_progress(2, 1), 1)
  // (a timer keeps it pulsing while the main loop runs)
  assert_true(host.apply([SetProgress(2, 0.5, false)]))
  assert_eq(wt_progress(2, 1), 0)
  assert_eq(wt_progress(2, 0), 5000)
  assert_false(host.apply([SetProgress(2, 1.5, false)]))
  assert_eq(wt_pending(), 0)
  // removing it while it pulses must not leave a timer behind
  assert_true(host.apply([SetProgress(2, 0.5, true)]))
  assert_true(host.apply([Remove(2)]))
  assert_eq(wt_pending(), 0)
}

///|
test "GTK slider maps values to positions and reports only user drags" {
  let host = open_host().unwrap()
  defer host.close()
  assert_true(
    host.apply([
      Create(1, 0, 0, "column", ""),
      Create(2, 1, 0, "slider", ""),
      SetRange(2, 0.0, 100.0, 5.0),
      SetValue(2, 50.0),
    ]),
  )
  assert_eq(wt_ticks(2), 20)
  assert_eq(wt_position(2), 10)
  assert_eq(wt_pending(), 0)
  assert_true(
    host.apply([
      SetValue(2, 75.0),
      SetRange(2, 0.0, 10.0, 0.5),
      SetValue(2, 2.5),
    ]),
  )
  assert_eq(wt_ticks(2), 20)
  assert_eq(wt_position(2), 5)
  assert_eq(wt_pending(), 0)
  // the user drags to position 12 of 20: 6.0 on 0..10 step 0.5
  assert_eq(wt_slide(2, 12), 0)
  assert_eq(host.next_typed_event(), @core.ValueChanged(2, 6.0))
  // a continuous range
  assert_true(host.apply([SetRange(2, -1.0, 1.0, 0.0), SetValue(2, 0.0)]))
  assert_eq(wt_ticks(2), 10000)
  assert_eq(wt_position(2), 5000)
  assert_eq(wt_slide(2, 7500), 0)
  assert_eq(host.next_typed_event(), @core.ValueChanged(2, 0.5))
  assert_false(host.apply([SetValue(3, 0.0)]))
  assert_false(host.apply([SetRange(2, 1.0, 1.0, 0.0)]))
  assert_true(host.apply([SetEnabled(2, false), SetEnabled(2, true), Focus(2)]))
  assert_eq(wt_pending(), 0)
}

///|
test "GTK context menus are built from items and dispatch menu events" {
  let host = open_host().unwrap()
  defer host.close()
  assert_true(
    host.apply([
      Create(1, 0, 0, "column", ""),
      Create(2, 1, 0, "label", "target"),
      Create(3, 1, 1, "button", "b"),
      SetContextMenu(2, [
        @core.menu_item(40, "Copy", shortcut="c"),
        @core.menu_separator(),
        @core.menu_item(41, "Paste", shortcut="v"),
        @core.menu_item(42, "Off", enabled=false),
      ]),
    ]),
  )
  assert_eq(wt_menu(2, 0, 0), 3)
  // activating the items (child 0 and child 2; child 1 is the separator)
  assert_eq(wt_menu(2, 1, 0), 0)
  assert_eq(host.next_typed_event(), @core.MenuSelected(40))
  assert_eq(wt_menu(2, 1, 2), 0)
  assert_eq(host.next_typed_event(), @core.MenuSelected(41))
  assert_eq(wt_menu(2, 1, 9), -1)
  // replaced, then removed
  assert_true(host.apply([SetContextMenu(2, [@core.menu_item(50, "Only")])]))
  assert_eq(wt_menu(2, 0, 0), 1)
  assert_true(host.apply([SetContextMenu(2, [])]))
  assert_eq(wt_menu(2, 0, 0), 0)
  assert_false(host.apply([SetContextMenu(9, [])]))
  // a node that goes away takes its menu with it
  assert_true(host.apply([SetContextMenu(3, [@core.menu_item(60, "Bye")])]))
  assert_true(host.apply([Remove(3)]))
  assert_eq(wt_pending(), 0)
}

///|
test "GTK Move reorders in place and keeps the native widgets" {
  let host = open_host().unwrap()
  defer host.close()
  assert_true(
    host.apply([
      Create(1, 0, 0, "column", ""),
      Create(2, 1, 0, "label", "a"),
      Create(3, 1, 1, "input", "b"),
      Create(4, 1, 2, "checkbox", "c"),
    ]),
  )
  let h2 = wt_handle(2)
  let h3 = wt_handle(3)
  let h4 = wt_handle(4)
  assert_true(h2 != 0L && h3 != 0L && h4 != 0L)
  assert_true(host.apply([Move(4, 1, 0), Move(2, 1, 2)]))
  assert_eq(wt_handle(2), h2)
  assert_eq(wt_handle(3), h3)
  assert_eq(wt_handle(4), h4)
  // a created node may go in at any position up to the end
  assert_true(
    host.apply([
      Create(5, 1, 1, "button", "mid"),
      Create(6, 1, 4, "label", "end"),
    ]),
  )
  assert_false(host.apply([Create(7, 1, 9, "label", "too far")]))
  assert_false(host.apply([Move(2, 1, 9)]))
  assert_false(host.apply([Move(2, 3, 0)]))
  assert_false(host.apply([Move(99, 1, 0)]))
  assert_false(host.apply([Move(1, 1, 0)]))
  assert_eq(wt_handle(3), h3)
}
