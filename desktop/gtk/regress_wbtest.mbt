///|
/// Regression tests for the GTK backend fixes of the framework-hardening wave
/// (pixbuf leak, entry width, `display: none`, wrapped text width, context-menu
/// hit-testing inside scroll areas, text alignment, ScrollTo echo ...).
extern "C" fn rg_widget(id : Int32, what : Int32) -> Int32 = "luna_gtk_test_widget"

///|
extern "C" fn rg_image(id : Int32, what : Int32) -> Int32 = "luna_gtk_test_image"

///|
extern "C" fn rg_menu_at(win : Int32, x : Int32, y : Int32) -> Int32 = "luna_gtk_test_menu_at"

///|
extern "C" fn rg_pending() -> Int32 = "luna_gtk_test_pending"

///|
extern "C" fn rg_style(id : Int32, what : Int32) -> Int32 = "luna_gtk_test_style"

///|
let rg_png : Bytes = b"\x89\x50\x4e\x47\x0d\x0a\x1a\x0a\x00\x00\x00\x0d\x49\x48\x44\x52\x00\x00\x00\x10\x00\x00\x00\x08\x08\x02\x00\x00\x00\x7f\x14\xe8\xc0\x00\x00\x00\x16\x49\x44\x41\x54\x78\xda\x63\xf8\xcf\xc0\x80\x15\xe1\x10\xfe\xcf\x30\xaa\x81\x16\x1a\x00\xa5\x37\x7f\x81\x91\x9b\x35\x55\x00\x00\x00\x00\x49\x45\x4e\x44\xae\x42\x60\x82"

///|
/// Let GTK allocate what was placed, and drop the resize events that causes.
fn rg_settle() -> Unit {
  for _ in 0..<12 {
    ignore(host_poll(5))
    while host_try_next() >= 0 {

    }
  }
}

///|
fn rg_place(
  host : @common.NativeHost[GtkShim],
  frames : Array[@core.Frame],
) -> Unit raise {
  assert_true(@core.Host::place(host, frames))
  rg_settle()
}

///|
test "GTK cropped Cover / Original images free their pixbufs on every update" {
  let host = open_host().unwrap()
  defer {
    host.close()
    rg_settle() // let GTK finish tearing the window down: the loop tests expect a quiet main context
  }
  assert_true(
    host.apply([Create(1, 0, 0, "column", ""), Create(2, 1, 0, "image", "")]),
  )
  assert_true(host.apply([SetImage(2, Encoded(rg_png))]))
  assert_eq(host.next_typed_event(), @core.ImageDecoded(2, 16, 8))
  // 16x8 -> cover in 10x10 is scaled to 20x10 and cropped to 10x10
  assert_true(host.apply([SetImageFit(2, Cover)]))
  assert_true(@core.Host::place(host, [@core.Frame::new(2, 0, 0, 10, 10)]))
  assert_eq((rg_image(2, 2), rg_image(2, 3)), (10, 10))
  // rebuilding it releases the previous cropped pixbuf, and the scaled one it
  // was cropped from (it used to be kept alive by a stray extra reference)
  assert_eq(rg_image(2, 7), 1)
  assert_true(@core.Host::place(host, [@core.Frame::new(2, 0, 0, 12, 6)]))
  assert_eq(rg_image(2, 7), 1)
  // original, cropped to a frame smaller than the image
  assert_true(host.apply([SetImageFit(2, Original)]))
  assert_true(@core.Host::place(host, [@core.Frame::new(2, 0, 0, 10, 6)]))
  assert_eq((rg_image(2, 2), rg_image(2, 3)), (10, 6))
  assert_eq(rg_image(2, 7), 1)
  // contain and fill (no crop) never leaked, and must still not
  assert_true(host.apply([SetImageFit(2, Contain)]))
  assert_eq(rg_image(2, 7), 1)
  assert_true(host.apply([SetImageFit(2, Fill)]))
  assert_eq(rg_image(2, 7), 1)
  // replacing the image itself
  assert_true(host.apply([SetImageFit(2, Cover), SetImage(2, Encoded(rg_png))]))
  assert_eq(host.next_typed_event(), @core.ImageDecoded(2, 16, 8))
  assert_eq(rg_image(2, 7), 1)
}

///|
test "GTK re-renders an image whose scale factor changed, not only its size" {
  let host = open_host().unwrap()
  defer {
    host.close()
    rg_settle() // let GTK finish tearing the window down: the loop tests expect a quiet main context
  }
  assert_true(
    host.apply([Create(1, 0, 0, "column", ""), Create(2, 1, 0, "image", "")]),
  )
  assert_true(host.apply([SetImage(2, Encoded(rg_png))]))
  assert_eq(host.next_typed_event(), @core.ImageDecoded(2, 16, 8))
  assert_true(@core.Host::place(host, [@core.Frame::new(2, 0, 0, 32, 16)]))
  let sc = rg_image(2, 5)
  assert_true(sc >= 1)
  // pretend the pixbuf was made for another scale; the same frame again must
  // notice the real scale and re-render
  assert_eq(rg_image(2, 6), 0)
  assert_eq(rg_image(2, 5), 99)
  assert_true(@core.Host::place(host, [@core.Frame::new(2, 0, 0, 32, 16)]))
  assert_eq(rg_image(2, 5), sc)
}

///|
test "GTK lets an <Input> be narrower than GtkEntry's default width" {
  let host = open_host().unwrap()
  defer {
    host.close()
    rg_settle() // let GTK finish tearing the window down: the loop tests expect a quiet main context
  }
  assert_true(
    host.apply([
      Create(1, 0, 0, "column", ""),
      Create(2, 1, 0, "input", "hello"),
      Create(3, 1, 1, "input", "x"),
    ]),
  )
  rg_place(host, [
    @core.Frame::new(1, 0, 0, 300, 100),
    @core.Frame::new(2, 0, 0, 80, 30),
    @core.Frame::new(3, 100, 0, 40, 30),
  ])
  assert_true(rg_widget(2, 2) <= 80)
  assert_true(rg_widget(3, 2) <= 40)
  // the default measurement of an input is unchanged (about 160px)
  let (w, h) = @core.Host::measure(host, "input", "", 0)
  assert_true(w >= 120 && w <= 220)
  assert_true(h > 10)
}

///|
test "GTK hides a 0x0 frame (display: none) and shows it again" {
  let host = open_host().unwrap()
  defer {
    host.close()
    rg_settle() // let GTK finish tearing the window down: the loop tests expect a quiet main context
  }
  assert_true(
    host.apply([
      Create(1, 0, 0, "column", ""),
      Create(2, 1, 0, "button", "hidden"),
      Create(3, 1, 1, "row", ""),
      Create(4, 3, 0, "label", "in row"),
      Create(5, 1, 2, "label", "plain"),
    ]),
  )
  // creating widgets shows them (without re-showing the whole window each time)
  assert_eq(rg_widget(2, 4), 1)
  assert_eq(rg_widget(5, 4), 1)
  rg_place(host, [
    @core.Frame::new(1, 0, 0, 300, 100),
    @core.Frame::new(2, 0, 0, 0, 0),
    @core.Frame::new(3, 0, 0, 0, 0),
    @core.Frame::new(4, 0, 0, 0, 0),
    @core.Frame::new(5, 0, 40, 80, 20),
  ])
  assert_eq(rg_widget(2, 4), 0)
  assert_eq(rg_widget(3, 4), 0)
  assert_eq(rg_widget(4, 4), 0)
  assert_eq(rg_widget(5, 4), 1)
  // a later create does not bring them back
  assert_true(host.apply([Create(6, 1, 3, "label", "later")]))
  assert_eq(rg_widget(2, 4), 0)
  assert_eq(rg_widget(6, 4), 1)
  rg_place(host, [
    @core.Frame::new(2, 0, 0, 90, 24),
    @core.Frame::new(3, 0, 70, 100, 30),
    @core.Frame::new(4, 0, 0, 50, 20),
  ])
  assert_eq(rg_widget(2, 4), 1)
  assert_eq(rg_widget(3, 4), 1)
  assert_eq(rg_widget(4, 4), 1)
  assert_eq(rg_widget(2, 2), 90)
}

///|
test "GTK wrapped text measures as wide as its widest line, and a select its font" {
  let host = open_host().unwrap()
  defer {
    host.close()
    rg_settle() // let GTK finish tearing the window down: the loop tests expect a quiet main context
  }
  assert_true(host.apply([Create(1, 0, 0, "column", "")]))
  let text = "aaaaaaaaaa bbbbbbbbbb"
  let (full, one_line) = @core.Host::measure(host, "label", text, 0)
  assert_true(full > 0)
  // room for slightly less than the whole text: two lines of one word each
  let room = full - 4
  let (wrapped, two_lines) = @core.Host::measure(host, "label", text, room)
  assert_true(wrapped < room)
  assert_true(wrapped < full * 3 / 4)
  assert_true(two_lines > one_line)
  // enough room: unchanged
  assert_eq(
    @core.Host::measure(host, "label", text, full + 20),
    (full, one_line),
  )
  // the same for a styled font
  let big : @core.FontSpec = { size: 24.0, weight: Normal, family: "", }
  let (sfull, _) = @core.Host::measure_styled(host, "label", text, 0, big)
  let (swrapped, _) = @core.Host::measure_styled(
    host,
    "label",
    text,
    sfull - 4,
    big,
  )
  assert_true(swrapped < sfull - 4)
  // a select measures in its styled font
  let (sel, selh) = @core.Host::measure(host, "select", "Option", 0)
  let (sel_big, selh_big) = @core.Host::measure_styled(
    host,
    "select",
    "Option",
    0,
    { size: 30.0, weight: Bold, family: "", },
  )
  assert_true(sel_big > sel)
  assert_true(selh_big > selh)
  assert_eq(@core.Host::measure(host, "select", "Option", 0), (sel, selh))
}

///|
test "GTK context menus ignore items scrolled out of their <Scroll> viewport" {
  let host = open_host().unwrap()
  defer {
    host.close()
    rg_settle() // let GTK finish tearing the window down: the loop tests expect a quiet main context
  }
  let menu = [@core.menu_item(40, "Copy")]
  assert_true(
    host.apply([
      Create(1, 0, 0, "column", ""),
      Create(2, 1, 0, "label", "header"),
      Create(3, 1, 1, "scroll", ""),
      Create(4, 3, 0, "label", "visible item"),
      Create(5, 3, 1, "label", "far item"),
      Create(6, 1, 2, "label", "footer"),
      SetContextMenu(2, menu),
      SetContextMenu(4, menu),
      SetContextMenu(5, menu),
      SetContextMenu(6, menu),
    ]),
  )
  let scroll = @core.Frame::{
    id: 3,
    x: 0,
    y: 50,
    width: 200,
    height: 100,
    content_width: 200,
    content_height: 400,
  }
  rg_place(host, [
    @core.Frame::new(1, 0, 0, 300, 250),
    @core.Frame::new(2, 0, 0, 300, 50),
    scroll,
    @core.Frame::new(4, 0, 0, 200, 20),
    // the content has this item 120px down: outside the 100px viewport, it
    // sits (in window coordinates) over the footer
    @core.Frame::new(5, 0, 120, 200, 20),
    @core.Frame::new(6, 0, 150, 300, 80),
  ])
  assert_eq(rg_menu_at(0, 10, 10), 2) // header
  assert_eq(rg_menu_at(0, 10, 60), 4) // an item in view
  assert_eq(rg_menu_at(0, 10, 50 + 120 + 5), 6) // footer, not the item scrolled out
  assert_eq(rg_menu_at(0, 10, 200), 6)
  // a hidden node has no menu to open
  rg_place(host, [@core.Frame::new(6, 0, 150, 0, 0)])
  assert_eq(rg_menu_at(0, 10, 200), 0)
}

///|
test "GTK SetText keeps a button's text alignment" {
  let host = open_host().unwrap()
  defer {
    host.close()
    rg_settle() // let GTK finish tearing the window down: the loop tests expect a quiet main context
  }
  assert_true(
    host.apply([
      Create(1, 0, 0, "column", ""),
      Create(2, 1, 0, "button", "one"),
      Create(3, 1, 1, "checkbox", "two"),
      Create(4, 1, 2, "toggle", "three"),
    ]),
  )
  let end = @core.TextAlignment::End
  assert_true(
    host.apply([
      SetVisualStyle(2, vis(align=end), @core.VisualBox::none()),
      SetVisualStyle(3, vis(align=end), @core.VisualBox::none()),
      SetVisualStyle(4, vis(align=end), @core.VisualBox::none()),
    ]),
  )
  assert_eq(rg_style(2, 15), 1000)
  assert_true(
    host.apply([SetText(2, "uno"), SetText(3, "dos"), SetText(4, "tres")]),
  )
  assert_eq(rg_style(2, 15), 1000)
  assert_eq(rg_style(3, 15), 1000)
  assert_eq(rg_style(4, 15), 1000)
}

///|
test "GTK programmatic ScrollTo is not echoed back as a Scrolled event" {
  let host = open_host().unwrap()
  defer {
    host.close()
    rg_settle() // let GTK finish tearing the window down: the loop tests expect a quiet main context
  }
  assert_true(
    host.apply([
      Create(1, 0, 0, "column", ""),
      Create(2, 1, 0, "scroll", ""),
      Create(3, 2, 0, "label", "tall"),
    ]),
  )
  rg_place(host, [
    @core.Frame::new(1, 0, 0, 300, 200),
    @core.Frame::{
      id: 2,
      x: 0,
      y: 0,
      width: 200,
      height: 100,
      content_width: 200,
      content_height: 500,
    },
    @core.Frame::new(3, 0, 0, 200, 500),
  ])
  assert_true(host.apply([ScrollTo(2, 0, 120)]))
  assert_eq(rg_widget(2, 5), 120) // it did scroll ...
  assert_eq(rg_pending(), 0) // ... without telling the core
}

///|
test "GTK containers can own a mouse cursor" {
  let host = open_host().unwrap()
  defer {
    host.close()
    rg_settle() // let GTK finish tearing the window down: the loop tests expect a quiet main context
  }
  assert_true(
    host.apply([
      Create(1, 0, 0, "column", ""),
      Create(2, 1, 0, "row", ""),
      Create(3, 2, 0, "label", "inside"),
    ]),
  )
  rg_place(host, [
    @core.Frame::new(1, 0, 0, 300, 200),
    @core.Frame::new(2, 0, 0, 100, 50),
    @core.Frame::new(3, 0, 0, 50, 20),
  ])
  assert_eq(rg_widget(2, 6), 0)
  assert_true(host.apply([SetCursor(2, @core.cursor_pointer)]))
  assert_eq(rg_widget(2, 6), 1)
  assert_true(host.apply([SetCursor(2, "")]))
  assert_eq(rg_widget(2, 6), 0)
}

///|
test "GTK SetWindowSize leaves the content surface w x h when there is a menu bar" {
  let host = open_host().unwrap()
  defer {
    host.close()
    rg_settle()
  }
  assert_true(
    host.apply([
      SetMenu(0, [@core.menu("Actions", [@core.menu_item(101, "Reset")])]),
      SetWindowSize(0, 420, 330),
    ]),
  )
  assert_true(host.apply(@core.initial(counter_tree(0))))
  rg_settle()
  // the surface the core lays out against is exactly what was asked for: the
  // menu bar's height was added to the window, not taken out of the content
  assert_eq(@core.Host::window_viewport(host, 0), (420, 330))
  assert_true(host.apply([SetWindowSize(0, 500, 300)]))
  rg_settle()
  assert_eq(@core.Host::window_viewport(host, 0), (500, 300))
}

///|
extern "C" fn rg_screen_pixel(win : Int32, x : Int32, y : Int32) -> Int64 = "luna_gtk_test_screen_pixel"

///|
test "GTK paints a styled <Scroll> background behind its content" {
  let host = open_host().unwrap()
  defer {
    host.close()
    rg_settle()
  }
  assert_true(
    host.apply([
      Create(1, 0, 0, "column", ""),
      Create(2, 1, 0, "scroll", ""),
      Create(3, 2, 0, "label", "x"),
      SetVisualStyle(
        2,
        vis(bg=@core.Color::rgb(200, 30, 40)),
        @core.VisualBox::none(),
      ),
    ]),
  )
  rg_place(host, [
    @core.Frame::new(1, 0, 0, 300, 200),
    @core.Frame::{
      id: 2,
      x: 20,
      y: 20,
      width: 200,
      height: 100,
      content_width: 200,
      content_height: 300,
    },
    @core.Frame::new(3, 0, 0, 20, 20),
  ])
  rg_settle()
  let s = host_scale().to_int64() / 100L
  // a point inside the scroll area, away from the label and the scrollbar
  let c = rg_screen_pixel(0, 120 * s.to_int(), 80 * s.to_int())
  assert_eq(c, 0xc81e28L)
}
