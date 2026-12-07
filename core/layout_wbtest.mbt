///|
fn find_frame(frames : Array[Frame], id : Int32) -> Frame {
  frames[frames.search_by(fn(f) { f.id == id }).unwrap()]
}

///|
test "children take their measured size and stretch across" {
  let root = column(1, [label(2, "abc"), button(3, "ok")])
  assert_eq(layout(root, 100, 200), [
    Frame::new(1, 0, 0, 100, 200),
    Frame::new(2, 0, 0, 100, 16),
    Frame::new(3, 0, 16, 100, 28),
  ])
}

///|
test "padding and gap shrink the content box" {
  let st = { ..Style::new(), padding: Insets::all(10), gap: 4, }
  let root = column(1, [label(2, "abc"), button(3, "ok")], style=st)
  assert_eq(layout(root, 100, 200), [
    Frame::new(1, 0, 0, 100, 200),
    Frame::new(2, 10, 10, 80, 16),
    Frame::new(3, 10, 30, 80, 28),
  ])
}

///|
test "grow takes the free space, fixed sizes stay" {
  let root = column(1, [
    label(2, "", style=Style::tall(20)),
    input(3, "", style=Style::flex(1)),
    button(4, "x"),
  ])
  // bases 20 + 28 + 28 = 76; the input takes the other 124.
  let f = layout(root, 100, 200)
  assert_eq(find_frame(f, 2), Frame::new(2, 0, 0, 100, 20))
  assert_eq(find_frame(f, 3), Frame::new(3, 0, 20, 100, 152))
  assert_eq(find_frame(f, 4), Frame::new(4, 0, 172, 100, 28))
}

///|
test "grow weights share by ratio and remainders go first" {
  let g = Style::flex(1)
  let root = row(1, [
    label(2, "", style=g),
    label(3, "", style=g),
    label(4, "", style=g),
  ])
  let f = layout(root, 101, 40)
  assert_eq(
    [find_frame(f, 2).width, find_frame(f, 3).width, find_frame(f, 4).width],
    [34, 34, 33],
  )
  assert_eq([find_frame(f, 2).x, find_frame(f, 3).x, find_frame(f, 4).x], [
    0, 34, 68,
  ])
  let weighted = row(1, [
    label(2, "", style=Style::flex(1)),
    label(3, "", style=Style::flex(3)),
  ])
  let f = layout(weighted, 100, 10)
  assert_eq([find_frame(f, 2).width, find_frame(f, 3).width], [25, 75])
}

///|
test "shrink is weighted by size" {
  let root = row(1, [
    label(2, "", style=Style::wide(80)),
    label(3, "", style=Style::wide(80)),
  ])
  let f = layout(root, 100, 10)
  assert_eq([find_frame(f, 2).width, find_frame(f, 3).width], [50, 50])
  let root = row(1, [
    label(2, "", style=Style::wide(60)),
    label(3, "", style=Style::wide(120)),
  ])
  let f = layout(root, 100, 10)
  assert_eq([find_frame(f, 2).width, find_frame(f, 3).width], [33, 67])
  // shrink 0 refuses to give anything up
  let root = row(1, [
    label(2, "", style={ ..Style::wide(80), shrink: 0, }),
    label(3, "", style=Style::wide(80)),
  ])
  let f = layout(root, 100, 10)
  assert_eq([find_frame(f, 2).width, find_frame(f, 3).width], [80, 20])
}

///|
test "min and max freeze an item and the rest is resolved again" {
  let root = row(1, [
    label(2, "", style={ ..Style::flex(1), max_width: 50, }),
    label(3, "", style=Style::flex(1)),
  ])
  let f = layout(root, 200, 10)
  assert_eq([find_frame(f, 2).width, find_frame(f, 3).width], [50, 150])
  let root = row(1, [
    label(2, "", style={ ..Style::wide(100), min_width: 90, }),
    label(3, "", style=Style::wide(100)),
  ])
  let f = layout(root, 120, 10)
  assert_eq([find_frame(f, 2).width, find_frame(f, 3).width], [90, 30])
}

///|
test "cross-axis alignment" {
  let make = fn(a : Align) {
    column(1, [button(2, "ok", style=Style::wide(60))], style={
      ..Style::new(),
      align: a,
    })
  }
  assert_eq(find_frame(layout(make(Stretch), 200, 100), 2).x, 0)
  assert_eq(find_frame(layout(make(Start), 200, 100), 2).x, 0)
  assert_eq(find_frame(layout(make(Center), 200, 100), 2).x, 70)
  assert_eq(find_frame(layout(make(End), 200, 100), 2).x, 140)
  // auto width + Center: the measured width, centered
  let root = column(1, [button(2, "ok")], style={
    ..Style::new(),
    align: Center,
  })
  assert_eq(find_frame(layout(root, 200, 100), 2), Frame::new(2, 80, 0, 40, 28))
  // align_self overrides
  let root = column(1, [
    button(2, "ok", style={ ..Style::new(), align_self: Some(End), }),
  ])
  assert_eq(find_frame(layout(root, 200, 100), 2).x, 160)
}

///|
test "main-axis justification" {
  let kids = fn() {
    [
      button(2, "a", style=Style::wide(20)),
      button(3, "b", style=Style::wide(20)),
    ]
  }
  let at = fn(j : Justify) {
    let f = layout(
      row(1, kids(), style={ ..Style::new(), justify: j, }),
      100,
      30,
    )
    (find_frame(f, 2).x, find_frame(f, 3).x)
  }
  assert_eq(at(JustifyStart), (0, 20))
  assert_eq(at(JustifyCenter), (30, 50))
  assert_eq(at(JustifyEnd), (60, 80))
  assert_eq(at(SpaceBetween), (0, 80))
}

///|
test "labels wrap to the width they are given" {
  // 20 ASCII characters are 160 wide: two lines at width 80.
  let root = column(1, [label(2, "aaaaaaaaaaaaaaaaaaaa"), button(3, "ok")])
  let f = layout(root, 80, 200)
  assert_eq(find_frame(f, 2), Frame::new(2, 0, 0, 80, 32))
  assert_eq(find_frame(f, 3), Frame::new(3, 0, 32, 80, 28))
  // In a row the label is shrunk first, then measured again at its new width.
  let root = row(1, [
    label(2, "aaaaaaaaaaaaaaaaaaaa", style={ ..Style::new(), align: Start, }),
  ])
  let f = layout(root, 80, 200)
  assert_eq(find_frame(f, 2).width, 80)
  let root = row(1, [label(2, "aaaaaaaaaaaaaaaaaaaa")], style={
    ..Style::new(),
    align: Start,
  })
  assert_eq(find_frame(layout(root, 80, 200), 2), Frame::new(2, 0, 0, 80, 32))
}

///|
test "scroll lays its content out in its own coordinates" {
  let rows : Array[Element] = []
  for i = 0; i < 10; i = i + 1 {
    rows.push(label(10 + i, "row", style=Style::tall(30)))
  }
  let root = column(1, [
    label(2, "title"),
    scroll(3, rows, style=Style::flex(1)),
  ])
  let f = layout(root, 100, 116)
  // The scroll container fills what the title leaves (116 - 16); its
  // content is 10 x 30 tall, and children are relative to the content.
  assert_eq(find_frame(f, 3), {
    id: 3,
    x: 0,
    y: 16,
    width: 100,
    height: 100,
    content_width: 100,
    content_height: 300,
  })
  assert_eq(find_frame(f, 10), Frame::new(10, 0, 0, 100, 30))
  assert_eq(find_frame(f, 19), Frame::new(19, 0, 270, 100, 30))
}

///|
test "a scroll container with little content has no overflow" {
  let root = scroll(1, [label(2, "x", style=Style::tall(10))])
  let f = layout(root, 50, 80)
  assert_eq(find_frame(f, 1), Frame::new(1, 0, 0, 50, 80))
  assert_eq(find_frame(f, 2), Frame::new(2, 0, 0, 50, 10))
}

///|
test "scroll padding and gap are part of the content extent" {
  let st = { ..Style::new(), padding: Insets::all(5), gap: 2, }
  let root = scroll(
    1,
    [label(2, "a", style=Style::tall(40)), label(3, "b", style=Style::tall(40))],
    style=st,
  )
  let f = layout(root, 60, 50)
  assert_eq(find_frame(f, 1).content_height, 5 + 40 + 2 + 40 + 5)
  assert_eq(find_frame(f, 2), Frame::new(2, 5, 5, 50, 40))
  assert_eq(find_frame(f, 3), Frame::new(3, 5, 47, 50, 40))
}

///|
test "tiny and negative sizes stay bounded" {
  let root = row(1, [label(2, ""), label(3, "")])
  let f = layout(root, 1, -3)
  assert_eq(f[0], Frame::new(1, 0, 0, 1, 0))
  for fr in f {
    assert_true(fr.width >= 0 && fr.height >= 0)
  }
}

///|
test "layout asks the measure function with the width it will get" {
  let calls : Array[String] = []
  let root = column(1, [label(2, "hello")])
  let f = layout_with(root, 90, 100, fn(kind, text, w) {
    calls.push("\{kind}:\{text}:\{w}")
    (30, 14)
  })
  assert_eq(find_frame(f, 2), Frame::new(2, 0, 0, 90, 14))
  assert_true(calls.contains("label:hello:90"))
}

///|
test "estimated metrics are deterministic" {
  assert_eq(estimate_text("", 0), (0, 16))
  assert_eq(estimate_text("abc", 0), (24, 16))
  assert_eq(estimate_text("a\nbcd", 0), (24, 32))
  assert_eq(estimate_text("月月", 0), (32, 16))
  assert_eq(estimate_text("\u{1F319}", 0), (16, 16))
  assert_eq(estimate_text("abcdef", 24), (24, 32))
  assert_eq(estimate_metrics(kind_input, "anything", 0), (160, 28))
  assert_eq(estimate_metrics(kind_button, "ok", 0), (40, 28))
}
