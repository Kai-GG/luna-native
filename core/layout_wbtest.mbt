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
  let st = { ..Style::new(), padding: edges_all(10.0), gap: gap_all(4.0), }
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
test "grow weights share by ratio with pixel-snapped edges" {
  let g = Style::flex(1)
  let root = row(1, [
    label(2, "", style=g),
    label(3, "", style=g),
    label(4, "", style=g),
  ])
  let f = layout(root, 101, 40)
  // Taffy rounds cumulative edges: 0 -> 34 -> 67 -> 101 (widths 34, 33, 34).
  assert_eq(
    [find_frame(f, 2).width, find_frame(f, 3).width, find_frame(f, 4).width],
    [34, 33, 34],
  )
  assert_eq([find_frame(f, 2).x, find_frame(f, 3).x, find_frame(f, 4).x], [
    0, 34, 67,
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
  // flex_shrink 0 refuses to give anything up
  let root = row(1, [
    label(2, "", style={ ..Style::wide(80), flex_shrink: 0.0, }),
    label(3, "", style=Style::wide(80)),
  ])
  let f = layout(root, 100, 10)
  assert_eq([find_frame(f, 2).width, find_frame(f, 3).width], [80, 20])
}

///|
test "min and max freeze an item and the rest is resolved again" {
  let root = row(1, [
    label(2, "", style={ ..Style::flex(1), max_width: lpa_px(50.0), }),
    label(3, "", style=Style::flex(1)),
  ])
  let f = layout(root, 200, 10)
  assert_eq([find_frame(f, 2).width, find_frame(f, 3).width], [50, 150])
  let root = row(1, [
    label(2, "", style={ ..Style::wide(100), min_width: lpa_px(90.0), }),
    label(3, "", style=Style::wide(100)),
  ])
  let f = layout(root, 120, 10)
  assert_eq([find_frame(f, 2).width, find_frame(f, 3).width], [90, 30])
}

///|
test "cross-axis alignment" {
  let make = fn(a : AlignItems) {
    column(1, [button(2, "ok", style=Style::wide(60))], style={
      ..Style::new(),
      align_items: a,
    })
  }
  assert_eq(find_frame(layout(make(AlignItems::stretch()), 200, 100), 2).x, 0)
  assert_eq(find_frame(layout(make(AlignItems::start()), 200, 100), 2).x, 0)
  assert_eq(find_frame(layout(make(AlignItems::center()), 200, 100), 2).x, 70)
  assert_eq(find_frame(layout(make(AlignItems::end()), 200, 100), 2).x, 140)
  // auto width + Center: the measured width, centered
  let root = column(1, [button(2, "ok")], style={
    ..Style::new(),
    align_items: AlignItems::center(),
  })
  assert_eq(find_frame(layout(root, 200, 100), 2), Frame::new(2, 80, 0, 40, 28))
  // align_self overrides
  let root = column(1, [
    button(2, "ok", style={
      ..Style::new(),
      align_self: Some(AlignItems::end()),
    }),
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
  let at = fn(j : JustifyContent) {
    let f = layout(
      row(1, kids(), style={ ..Style::new(), justify_content: j, }),
      100,
      30,
    )
    (find_frame(f, 2).x, find_frame(f, 3).x)
  }
  assert_eq(at(AlignContent::start()), (0, 20))
  assert_eq(at(AlignContent::center()), (30, 50))
  assert_eq(at(AlignContent::end()), (60, 80))
  assert_eq(at(AlignContent::space_between()), (0, 80))
}

///|
test "labels wrap to the width they are given" {
  // 20 ASCII characters are 160 wide: two lines at width 80.
  let root = column(1, [label(2, "aaaaaaaaaaaaaaaaaaaa"), button(3, "ok")])
  let f = layout(root, 80, 200)
  assert_eq(find_frame(f, 2), Frame::new(2, 0, 0, 80, 32))
  assert_eq(find_frame(f, 3), Frame::new(3, 0, 32, 80, 28))
  // In a row the label is shrunk first, then measured again at its new width
  // (down to its widest word: here two words of 9 and 10 letters).
  let root = row(1, [label(2, "aaaaaaaaa aaaaaaaaaa")], style={
    ..Style::new(),
    align_items: AlignItems::start(),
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
  let st = { ..Style::new(), padding: edges_all(5.0), gap: gap_all(2.0), }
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

///|
test "taffy flex-wrap wraps items across multiple lines with gap" {
  let box_st = { ..Style::new(), width: px(60.0), height: px(20.0), }
  let root = row(
    1,
    [
      button(2, "a", style=box_st),
      button(3, "b", style=box_st),
      button(4, "c", style=box_st),
    ],
    style={
      ..Style::new(),
      flex_wrap: Wrap,
      align_content: AlignContent::start(),
      gap: gap_xy(10.0, 8.0),
    },
  )
  // Container 150 wide: 60 + 10 + 60 = 130 fits on line 1; item 4 wraps to line 2 (y = 20 + 8 = 28).
  let f = layout(root, 150, 100)
  assert_eq(find_frame(f, 2), Frame::new(2, 0, 0, 60, 20))
  assert_eq(find_frame(f, 3), Frame::new(3, 70, 0, 60, 20))
  assert_eq(find_frame(f, 4), Frame::new(4, 0, 28, 60, 20))
}

///|
test "taffy css grid places tracks, fr units, spans and gaps" {
  let root = grid(
    1,
    [
      label(2, "header", style={
        ..Style::tall(30),
        grid_column: grid_span(3),
      }),
      button(3, "nav", style=Style::tall(40)),
      button(4, "main", style=Style::tall(40)),
      button(5, "aside", style=Style::tall(40)),
    ],
    style={
      ..Style::grid(
        [track_px(50.0), track_fr(2.0), track_fr(1.0)],
        gap=gap_xy(10.0, 6.0),
      ),
      padding: edges_all(10.0),
      align_content: AlignContent::start(),
    },
  )
  // Viewport 320 wide, 10 padding each side -> inner 300 wide.
  // Two 10px column gaps -> 280 for tracks: 50px + 2fr + 1fr -> 230 / 3 = 76.67 -> 153 + 77.
  let f = layout(root, 320, 200)
  assert_eq(find_frame(f, 2), Frame::new(2, 10, 10, 300, 30))
  assert_eq(find_frame(f, 3), Frame::new(3, 10, 46, 50, 40))
  assert_eq(find_frame(f, 4), Frame::new(4, 70, 46, 153, 40))
  assert_eq(find_frame(f, 5), Frame::new(5, 233, 46, 77, 40))
}

///|
test "taffy margin, border, padding and percentage sizing" {
  let root = column(
    1,
    [
      label(2, "", style={
        ..Style::new(),
        width: pct(0.5),
        height: pct(0.25),
        margin: margin_sides(top=10.0, left=20.0),
      }),
    ],
    style={
      ..Style::new(),
      padding: edges_all(8.0),
      border: edges_all(2.0),
      align_items: AlignItems::start(),
    },
  )
  // Content box of root = (220 - 20) x (120 - 20) = 200 x 100.
  // Child: 50% of 200 = 100 wide, 25% of 100 = 25 tall; origin = (2+8+20, 2+8+10) = (30, 20).
  let f = layout(root, 220, 120)
  assert_eq(find_frame(f, 2), Frame::new(2, 30, 20, 100, 25))
}

///|
test "taffy block layout and display none" {
  let root = block(1, [
    label(2, "a", style={ ..Style::tall(20), margin: margin_sides(bottom=10.0), }),
    label(3, "hidden", style={ ..Style::tall(50), display: None, }),
    label(4, "b", style={ ..Style::tall(25), margin: margin_sides(top=15.0), }),
  ])
  // Block vertical margins collapse: max(10, 15) = 15; display:None takes 0 space.
  let f = layout(root, 100, 200)
  assert_eq(find_frame(f, 2), Frame::new(2, 0, 0, 100, 20))
  assert_eq(find_frame(f, 3), Frame::new(3, 0, 0, 0, 0))
  assert_eq(find_frame(f, 4), Frame::new(4, 0, 35, 100, 25))
}

///|
test "taffy absolute positioning relative to containing block" {
  let root = column(
    1,
    [
      column(
        2,
        [
          label(3, "badge", style={
            ..Style::new(),
            position: Absolute,
            width: px(30.0),
            height: px(16.0),
            inset: {
              left: Auto,
              right: lpa_px(4.0),
              top: lpa_px(6.0),
              bottom: Auto,
            },
          }),
        ],
        style={
          ..Style::new(),
          position: Relative,
          width: px(100.0),
          height: px(80.0),
          margin: margin_sides(top=10.0, left=15.0),
        },
      ),
    ],
    style={ ..Style::new(), align_items: AlignItems::start(), },
  )
  let f = layout(root, 200, 200)
  assert_eq(find_frame(f, 2), Frame::new(2, 15, 10, 100, 80))
  // Inside relative box at (15, 10): right=4 -> x = 15 + 100 - 4 - 30 = 81; top=6 -> y = 10 + 6 = 16.
  assert_eq(find_frame(f, 3), Frame::new(3, 81, 16, 30, 16))
}

///|
test "taffy aspect ratio resolves height from width" {
  let root = column(1, [
    label(2, "", style={
      ..Style::new(),
      width: px(120.0),
      aspect_ratio: Some(2.0),
    }),
  ])
  let f = layout(root, 200, 200)
  assert_eq(find_frame(f, 2), Frame::new(2, 0, 0, 120, 60))
}

///|
test "taffy scroll container wraps grid content and reports full content extent" {
  let items : Array[Element] = []
  for i = 0; i < 6; i = i + 1 {
    items.push(button(10 + i, "b", style=Style::tall(40)))
  }
  let root = scroll(
    1,
    [
      grid(
        2,
        items,
        style=Style::grid(
          [track_fr(1.0), track_fr(1.0)],
          gap=gap_xy(8.0, 10.0),
        ),
      ),
    ],
    style={ ..Style::new(), padding: edges_all(6.0), },
  )
  // 3 rows * 40 + 2 * 10 gap = 140 grid height + 12 scroll padding = 152 content_height.
  let f = layout(root, 212, 100)
  assert_eq(find_frame(f, 1), {
    id: 1,
    x: 0,
    y: 0,
    width: 212,
    height: 100,
    content_width: 212,
    content_height: 152,
  })
  // Grid is at (6, 6), 200 wide -> two columns of (200 - 8)/2 = 96.
  assert_eq(find_frame(f, 10), Frame::new(10, 6, 6, 96, 40))
  assert_eq(find_frame(f, 11), Frame::new(11, 110, 6, 96, 40))
  assert_eq(find_frame(f, 15), Frame::new(15, 110, 106, 96, 40))
}

///|
struct StyleToggleApp {
  rt : Runtime
  compact : Signal[Bool]
}

///|
impl App for StyleToggleApp with fn runtime(self) {
  self.rt
}

///|
impl App for StyleToggleApp with fn view(self) {
  let cols = if self.compact.get() {
    [track_fr(1.0), track_fr(1.0)]
  } else {
    [track_px(60.0), track_fr(1.0)]
  }
  grid(
    1,
    [button(2, "A", style=Style::tall(30)), button(3, "B", style=Style::tall(30))],
    style=Style::grid(cols, gap=gap_all(10.0)),
  )
}

///|
impl App for StyleToggleApp with fn on_event(self, event) {
  match event {
    Pressed(2) => self.compact.update(fn(v) { !v })
    _ => ()
  }
}

///|
test "style-only reactive change triggers incremental Taffy relayout in run()" {
  let host = MemoryHost::new(width=210, height=100)
  let log : Array[String] = []
  let traced = TracingHost::new(host, fn(line) { log.push(line) })
  host.push_event(Pressed(2))
  let rt = Runtime::new()
  let app : StyleToggleApp = { rt, compact: Signal::new(rt, false), }
  assert_eq(run(traced, app), Ok(()))
  // Initial layout: 60 + 10 + 140; after Pressed(2) (style-only change): 100 + 10 + 100.
  assert_eq(host.batches.length(), 1) // no DOM/text patches needed
  assert_eq(host.placements.length(), 2)
  assert_eq(host.frame_of(2), Some(Frame::new(2, 0, 0, 100, 30)))
  assert_eq(host.frame_of(3), Some(Frame::new(3, 110, 0, 100, 30)))
  assert_true(log.any(fn(s) { s.contains("luna: frame id=3 x=110 y=0 w=100 h=30") }))
}
