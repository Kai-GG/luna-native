///|
extern "C" fn host_style(id : Int32, what : Int32) -> Int32 = "luna_gtk_test_style"

///|
fn vis(
  color? : @core.Color,
  bg? : @core.Color,
  border? : @core.Color,
  size? : Double,
  weight? : @core.FontWeight,
  family? : String,
  align? : @core.TextAlignment,
  radius~ : Double = 0.0,
  opacity~ : Double = 1.0,
) -> @core.VisualStyle {
  {
    color,
    background_color: bg,
    border_color: border,
    font_size: size,
    font_weight: weight,
    font_family: family,
    text_align: align,
    border_radius: radius,
    opacity,
  }
}

///|
fn rgb_of(id : Int32, base : Int32) -> (Int32, Int32, Int32, Int32) {
  (
    host_style(id, base),
    host_style(id, base + 1),
    host_style(id, base + 2),
    host_style(id, base + 3),
  )
}

///|
test "GTK applies colours, opacity and font from a per-widget CSS provider" {
  let host = open_host().unwrap()
  defer host.close()
  assert_true(
    host.apply([
      Create(1, 0, 0, "column", ""),
      Create(2, 1, 0, "label", "Styled"),
      Create(3, 1, 1, "label", "Plain"),
      Create(4, 1, 2, "button", "Go"),
      Create(5, 1, 3, "input", "text"),
    ]),
  )
  let red = @core.Color::rgb(200, 10, 20)
  let cream = @core.Color::rgb(250, 240, 220)
  let navy = @core.Color::rgba(0, 0, 128, 255)
  assert_true(
    host.apply([
      SetVisualStyle(
        2,
        vis(
          color=red,
          bg=cream,
          border=navy,
          size=20.0,
          weight=Bold,
          family="monospace",
          opacity=0.5,
          radius=6.0,
        ),
        @core.VisualBox::bordered(2.0),
      ),
      SetVisualStyle(4, vis(color=red, bg=cream), @core.VisualBox::none()),
      SetVisualStyle(5, vis(color=red, bg=cream), @core.VisualBox::none()),
    ]),
  )
  assert_eq(rgb_of(2, 0), (200, 10, 20, 255))
  assert_eq(rgb_of(2, 4), (250, 240, 220, 255))
  assert_eq(rgb_of(2, 8), (0, 0, 128, 255))
  assert_true(host_style(2, 12) >= 495 && host_style(2, 12) <= 505)
  assert_eq(host_style(2, 13), 2000)
  assert_eq(host_style(2, 14), 700)
  assert_eq(rgb_of(4, 100), (200, 10, 20, 255))
  assert_eq(rgb_of(4, 0), (200, 10, 20, 255))
  assert_eq(rgb_of(4, 4), (250, 240, 220, 255))
  assert_eq(rgb_of(5, 0), (200, 10, 20, 255))
  // An untouched sibling keeps the theme's colours (not ours) and full opacity.
  assert_true(rgb_of(3, 0) != (200, 10, 20, 255))
  assert_eq(host_style(3, 12), 1000)
  // Updating replaces the old rules; a plain style resets everything.
  assert_true(
    host.apply([SetVisualStyle(2, vis(color=navy), @core.VisualBox::none())]),
  )
  assert_eq(rgb_of(2, 0), (0, 0, 128, 255))
  assert_true(host_style(2, 13) != 2000)
  assert_eq(host_style(2, 12), 1000)
  assert_true(rgb_of(2, 4) != (250, 240, 220, 255))
  assert_true(
    host.apply([
      SetVisualStyle(2, @core.VisualStyle::new(), @core.VisualBox::none()),
    ]),
  )
  assert_true(rgb_of(2, 0) != (0, 0, 128, 255))
  // Unknown node.
  assert_false(
    host.apply([SetVisualStyle(99, vis(color=red), @core.VisualBox::none())]),
  )
}

///|
test "GTK text alignment maps to label x-alignment" {
  let host = open_host().unwrap()
  defer host.close()
  assert_true(
    host.apply([
      Create(1, 0, 0, "column", ""),
      Create(2, 1, 0, "label", "a"),
      Create(3, 1, 1, "button", "b"),
      Create(4, 1, 2, "checkbox", "c"),
    ]),
  )
  assert_eq(host_style(2, 15), 0)
  assert_eq(host_style(3, 15), 500)
  assert_true(
    host.apply([
      SetVisualStyle(2, vis(align=Center), @core.VisualBox::none()),
      SetVisualStyle(3, vis(align=End), @core.VisualBox::none()),
      SetVisualStyle(4, vis(align=Center), @core.VisualBox::none()),
    ]),
  )
  assert_eq(host_style(2, 15), 500)
  assert_eq(host_style(3, 15), 1000)
  assert_eq(host_style(4, 15), 500)
  assert_true(
    host.apply([
      SetVisualStyle(2, vis(align=Start), @core.VisualBox::none()),
      SetVisualStyle(3, @core.VisualStyle::new(), @core.VisualBox::none()),
    ]),
  )
  assert_eq(host_style(2, 15), 0)
  // Back to the control's own default.
  assert_eq(host_style(3, 15), 500)
}

///|
test "GTK containers paint their own background and survive restyling and removal" {
  let host = open_host().unwrap()
  defer host.close()
  let card = @core.Color::rgb(30, 41, 55)
  assert_true(
    host.apply([
      Create(1, 0, 0, "column", ""),
      SetVisualStyle(1, vis(bg=card, radius=8.0), @core.VisualBox::none()),
      Create(2, 1, 0, "row", ""),
      SetVisualStyle(
        2,
        vis(bg=@core.Color::rgb(1, 2, 3), border=@core.Color::rgb(9, 9, 9)),
        @core.VisualBox::bordered(1.0),
      ),
      Create(3, 2, 0, "label", "inside"),
      Create(4, 1, 1, "scroll", ""),
      SetVisualStyle(4, vis(bg=card), @core.VisualBox::none()),
      Create(5, 4, 0, "label", "scrolled"),
    ]),
  )
  assert_eq(rgb_of(1, 4), (30, 41, 55, 255))
  assert_eq(rgb_of(2, 4), (1, 2, 3, 255))
  assert_eq(rgb_of(2, 8), (9, 9, 9, 255))
  assert_eq(rgb_of(4, 4), (30, 41, 55, 255))
  assert_true(
    @core.Host::place(host, [
      @core.Frame::new(1, 0, 0, 300, 200),
      @core.Frame::new(2, 10, 10, 200, 40),
      @core.Frame::new(3, 4, 4, 60, 20),
      @core.Frame::new(4, 10, 60, 200, 100),
      @core.Frame::new(5, 0, 0, 80, 20),
    ]),
  )
  // Re-style many times: the provider is reloaded in place, not stacked.
  for i in 0..<300 {
    let c = @core.Color::rgb(i % 256, 10, 10)
    assert_true(
      host.apply([
        SetVisualStyle(2, vis(bg=c, opacity=0.9), @core.VisualBox::none()),
      ]),
    )
  }
  assert_eq(rgb_of(2, 4), (299 % 256, 10, 10, 255))
  // Remove and remount the styled subtree repeatedly (providers are freed).
  for _ in 0..<50 {
    assert_true(host.apply([Remove(2)]))
    assert_true(
      host.apply([
        Create(2, 1, 0, "row", ""),
        SetVisualStyle(2, vis(bg=card, color=card), @core.VisualBox::none()),
        Create(3, 2, 0, "label", "again"),
        SetVisualStyle(3, vis(color=card, size=15.0), @core.VisualBox::none()),
      ]),
    )
  }
  assert_true(host.apply([Remove(1)]))
}

///|
test "GTK measures text with the requested font" {
  let host = open_host().unwrap()
  defer host.close()
  assert_true(host.apply([Create(1, 0, 0, "column", "")]))
  let normal = @core.Host::measure(host, "label", "Hello world", 0)
  let big = @core.Host::measure_styled(host, "label", "Hello world", 0, {
    size: 32.0,
    weight: Bold,
    family: "",
  })
  assert_true(big.0 > normal.0 * 3 / 2)
  assert_true(big.1 > normal.1)
  let btn = @core.Host::measure(host, "button", "Go", 0)
  let btn_big = @core.Host::measure_styled(host, "button", "Go", 0, {
    size: 30.0,
    weight: Normal,
    family: "",
  })
  assert_true(btn_big.0 > btn.0)
  assert_true(btn_big.1 > btn.1)
  // The font is reset: an unstyled measurement afterwards is the original.
  assert_eq(@core.Host::measure(host, "label", "Hello world", 0), normal)
  // Wrapping: a big font wraps to more lines in the same width.
  let wrapped = @core.Host::measure_styled(
    host,
    "label",
    "alpha beta gamma delta epsilon",
    120,
    { size: 24.0, weight: Normal, family: "", },
  )
  let wrapped_small = @core.Host::measure(
    host, "label", "alpha beta gamma delta epsilon", 120,
  )
  assert_true(wrapped.1 > wrapped_small.1)
}

///|
test "GTK styles a textarea, a checkbox and a toggle" {
  let host = open_host().unwrap()
  defer host.close()
  assert_true(
    host.apply([
      Create(1, 0, 0, "column", ""),
      Create(2, 1, 0, "textarea", "line one\nline two"),
      Create(3, 1, 1, "checkbox", "Agree"),
      Create(4, 1, 2, "toggle", "Wide"),
    ]),
  )
  let ink = @core.Color::rgb(30, 40, 50)
  let paper = @core.Color::rgb(240, 250, 245)
  assert_true(
    host.apply([
      SetVisualStyle(
        2,
        vis(color=ink, bg=paper, size=16.0, family="monospace"),
        @core.VisualBox::none(),
      ),
      SetVisualStyle(
        3,
        vis(color=ink, size=15.0, weight=Bold),
        @core.VisualBox::none(),
      ),
      SetVisualStyle(4, vis(color=ink, bg=paper), @core.VisualBox::none()),
    ]),
  )
  // The text of a textarea lives in its inner text view: the font is read back
  // from there (one stylesheet, so it also proves the colour rules parsed), the
  // paper colour from the scrolled window around it.
  assert_eq(rgb_of(2, 4), (240, 250, 245, 255))
  assert_eq(host_style(2, 13), 1600)
  assert_eq(rgb_of(3, 0), (30, 40, 50, 255))
  assert_eq(host_style(3, 13), 1500)
  assert_eq(host_style(3, 14), 700)
  assert_eq(rgb_of(4, 100), (30, 40, 50, 255))
  assert_eq(rgb_of(4, 4), (240, 250, 245, 255))
  // The text is untouched by styling, and a reset puts the platform look back.
  assert_true(host.apply([SetVisualStyle(2, vis(), @core.VisualBox::none())]))
  assert_true(host_style(2, 13) != 1600)
  assert_eq(@core.Host::measure(host, "label", "x", 0).0 > 0, true)
}
