///|
/// Wave 2 consolidation: leaf text padding, per-side borders, rounded images
/// and horizontal scrolling on the GTK backend (protocol v7 `VisualBox`).
extern "C" fn w2_style(id : Int32, what : Int32) -> Int32 = "luna_gtk_test_style"

///|
extern "C" fn w2_widget(id : Int32, what : Int32) -> Int32 = "luna_gtk_test_widget"

///|
extern "C" fn w2_image_pixel(id : Int32, x : Int32, y : Int32) -> Int64 = "luna_gtk_test_image_pixel"

///|
extern "C" fn w2_screen_ink(
  win : Int32,
  x : Int32,
  y : Int32,
  w : Int32,
  h : Int32,
  bg : Int64,
) -> Int64 = "luna_gtk_test_screen_ink"

///|
extern "C" fn w2_pending() -> Int32 = "luna_gtk_test_pending"

///|
fn w2_vis(
  color? : @core.Color,
  bg? : @core.Color,
  border? : @core.Color,
  radius~ : Double = 0.0,
) -> @core.VisualStyle {
  {
    ..@core.VisualStyle::new(),
    color,
    background_color: bg,
    border_color: border,
    border_radius: radius,
  }
}

///|
fn w2_settle() -> Unit {
  for _ in 0..<12 {
    ignore(host_poll(5))
    while host_try_next() >= 0 {

    }
  }
}

///|
test "GTK insets a padded leaf <Text> inside its pill, so the outer frame is filled evenly" {
  let host = open_host().unwrap()
  defer {
    host.close()
    w2_settle()
  }
  let white = @core.Color::rgb(255, 255, 255)
  let green = @core.Color::rgb(22, 163, 74)
  let pill = @core.VisualBox::{
    ..@core.VisualBox::none(),
    padding: @core.BoxInsets::uniform(4.0),
  }
  assert_true(
    host.apply([
      Create(1, 0, 0, "column", ""),
      Create(2, 1, 0, "label", "open"),
      SetVisualStyle(2, w2_vis(color=green, bg=white), pill),
    ]),
  )
  // The CSS box is the outer frame; GTK computed the padding from the rule.
  assert_eq(w2_style(2, 20), 4)
  assert_eq(w2_style(2, 21), 4)
  assert_eq(w2_style(2, 22), 4)
  assert_eq(w2_style(2, 23), 4)
  // outer = text + 2 * padding, as Taffy lays it out
  let (tw, th) = @core.Host::measure(host, "label", "open", 0)
  assert_true(tw > 0 && th > 0)
  let ow = tw + 8
  let oh = th + 8
  rg_place(host, [
    @core.Frame::new(1, 0, 0, 200, 100),
    @core.Frame::new(2, 10, 10, ow, oh),
  ])
  w2_settle()
  let s = host_scale() / 100
  // text ink lies inside the padding box: none in the 4px ring around it
  let all = w2_screen_ink(0, 10 * s, 10 * s, ow * s, oh * s, 0xffffffL)
  let inside = w2_screen_ink(
    0,
    14 * s,
    14 * s,
    (ow - 8) * s,
    (oh - 8) * s,
    0xffffffL,
  )
  let ink_inside = inside
  let ink_ring = all - inside
  assert_true(ink_inside > 0)
  assert_eq(ink_ring, 0)
}

///|
test "GTK draws only the borderBottomWidth side and keeps each side's width" {
  let host = open_host().unwrap()
  defer {
    host.close()
    w2_settle()
  }
  let line = @core.Color::rgb(209, 213, 219)
  let bottom = @core.VisualBox::{
    ..@core.VisualBox::none(),
    border: { top: 0.0, right: 0.0, bottom: 1.0, left: 0.0, },
  }
  assert_true(
    host.apply([
      Create(1, 0, 0, "column", ""),
      Create(2, 1, 0, "label", "row"),
      SetVisualStyle(2, w2_vis(border=line), bottom),
    ]),
  )
  assert_eq(
    (w2_style(2, 16), w2_style(2, 17), w2_style(2, 18), w2_style(2, 19)),
    (0, 0, 1, 0),
  )
  // and a different shape afterwards replaces it
  let uneven = @core.VisualBox::{
    ..@core.VisualBox::none(),
    border: { top: 2.0, right: 0.0, bottom: 0.0, left: 3.0, },
  }
  assert_true(host.apply([SetVisualStyle(2, w2_vis(border=line), uneven)]))
  assert_eq(
    (w2_style(2, 16), w2_style(2, 17), w2_style(2, 18), w2_style(2, 19)),
    (2, 0, 0, 3),
  )
  // padding is reset when the style goes plain again
  assert_true(
    host.apply([
      SetVisualStyle(2, @core.VisualStyle::new(), @core.VisualBox::none()),
    ]),
  )
  assert_eq(w2_style(2, 18), 0)
  assert_eq(w2_style(2, 22), 0)
}

///|
fn w2_solid(w : Int32, h : Int32) -> Bytes {
  let out : Array[Byte] = []
  for _ in 0..<(w * h) {
    out.push(b'\xff')
    out.push(b'\x00')
    out.push(b'\x00')
    out.push(b'\xff')
  }
  Bytes::from_array(out)
}

///|
fn w2_alpha(p : Int64) -> Int64 {
  p & 255L
}

///|
test "GTK clips a rounded <Image> to its radius: corners transparent, centre pixels kept" {
  let host = open_host().unwrap()
  defer {
    host.close()
    w2_settle()
  }
  assert_true(
    host.apply([
      Create(1, 0, 0, "column", ""),
      Create(2, 1, 0, "image", ""),
      SetImage(2, Rgba(8, 8, w2_solid(8, 8))),
      SetImageFit(2, Fill),
    ]),
  )
  assert_eq(host.next_typed_event(), @core.ImageDecoded(2, 8, 8))
  // square: every pixel is kept
  assert_true(@core.Host::place(host, [@core.Frame::new(2, 0, 0, 40, 40)]))
  assert_eq(w2_alpha(w2_image_pixel(2, 0, 0)), 255L)
  // circle: radius >= half the frame
  assert_true(
    host.apply([
      SetVisualStyle(
        2,
        { ..@core.VisualStyle::new(), border_radius: 999.0, },
        @core.VisualBox::none(),
      ),
    ]),
  )
  let s = host_scale().to_int64() / 100L
  let size = 40L * s
  assert_eq(w2_alpha(w2_image_pixel(2, 0, 0)), 0L)
  assert_eq(w2_alpha(w2_image_pixel(2, (size - 1L).to_int(), 0)), 0L)
  assert_eq(w2_alpha(w2_image_pixel(2, 0, (size - 1L).to_int())), 0L)
  assert_eq(
    w2_alpha(w2_image_pixel(2, (size - 1L).to_int(), (size - 1L).to_int())),
    0L,
  )
  assert_eq(
    w2_image_pixel(2, (size / 2L).to_int(), (size / 2L).to_int()),
    0xff0000ffL,
  )
  // the middle of an edge is (all but anti-aliasing) inside the circle
  assert_true(w2_alpha(w2_image_pixel(2, (size / 2L).to_int(), 0)) >= 240L)
  // a small radius only rounds the very corner
  assert_true(
    host.apply([
      SetVisualStyle(
        2,
        { ..@core.VisualStyle::new(), border_radius: 10.0, },
        @core.VisualBox::none(),
      ),
    ]),
  )
  assert_eq(w2_alpha(w2_image_pixel(2, 0, 0)), 0L)
  assert_eq(
    w2_alpha(w2_image_pixel(2, (size / 2L).to_int(), (size / 2L).to_int())),
    255L,
  )
  assert_eq(
    w2_alpha(w2_image_pixel(2, (12L * s).to_int(), (12L * s).to_int())),
    255L,
  )
  // back to square: the corners return
  assert_true(
    host.apply([
      SetVisualStyle(2, @core.VisualStyle::new(), @core.VisualBox::none()),
    ]),
  )
  assert_eq(w2_alpha(w2_image_pixel(2, 0, 0)), 255L)
}

///|
test "GTK fits an <Image> inside its border (the picture never covers the frame)" {
  let host = open_host().unwrap()
  defer {
    host.close()
    w2_settle()
  }
  let line = @core.Color::rgb(0, 0, 0)
  assert_true(
    host.apply([
      Create(1, 0, 0, "column", ""),
      Create(2, 1, 0, "image", ""),
      SetImage(2, Rgba(8, 8, w2_solid(8, 8))),
      SetImageFit(2, Fill),
      SetVisualStyle(2, w2_vis(border=line), @core.VisualBox::bordered(3.0)),
    ]),
  )
  assert_eq(host.next_typed_event(), @core.ImageDecoded(2, 8, 8))
  assert_true(@core.Host::place(host, [@core.Frame::new(2, 0, 0, 40, 40)]))
  let s = host_scale() / 100
  assert_eq(wt_image_dim(2, 2), (40 - 6) * s)
  assert_eq(wt_image_dim(2, 3), (40 - 6) * s)
}

///|
extern "C" fn wt_image_dim(id : Int32, what : Int32) -> Int32 = "luna_gtk_test_image"

///|
test "GTK enables the horizontal scroller only for overflowX scroll, scrolls to x and does not echo it" {
  let host = open_host().unwrap()
  defer {
    host.close()
    w2_settle()
  }
  assert_true(
    host.apply([
      Create(1, 0, 0, "column", ""),
      Create(2, 1, 0, "scroll", ""),
      Create(3, 2, 0, "label", "wide"),
    ]),
  )
  // vertical only by default: horizontal policy NEVER (2)
  assert_eq(w2_widget(2, 8), 2)
  let frames = [
    @core.Frame::new(1, 0, 0, 300, 200),
    @core.Frame::{
      id: 2,
      x: 0,
      y: 0,
      width: 100,
      height: 80,
      content_width: 400,
      content_height: 80,
    },
    @core.Frame::new(3, 0, 0, 400, 20),
  ]
  rg_place(host, frames)
  assert_true(
    host.apply([
      SetVisualStyle(2, @core.VisualStyle::new(), {
        ..@core.VisualBox::none(),
        scroll_x: true,
      }),
    ]),
  )
  assert_eq(w2_widget(2, 8), 1) // AUTOMATIC: shows when content is wider
  rg_place(host, frames)
  assert_true(w2_widget(2, 9) >= 400) // the content is wider than the viewport
  assert_true(w2_widget(2, 10) <= 100)
  assert_true(host.apply([ScrollTo(2, 150, 0)]))
  assert_eq(w2_widget(2, 7), 150)
  assert_eq(w2_pending(), 0)
  // turning it off again restores vertical-only scrolling
  assert_true(
    host.apply([
      SetVisualStyle(2, @core.VisualStyle::new(), @core.VisualBox::none()),
    ]),
  )
  assert_eq(w2_widget(2, 8), 2)
}
