///|
test "Color hex parsing and formatting" {
  assert_eq(Color::hex("#fff"), Some(Color::rgb(255, 255, 255)))
  assert_eq(Color::hex("#1a2"), Some(Color::rgb(0x11, 0xaa, 0x22)))
  assert_eq(Color::hex("#1a2b"), Some(Color::rgba(0x11, 0xaa, 0x22, 0xbb)))
  assert_eq(Color::hex("#112233"), Some(Color::rgb(0x11, 0x22, 0x33)))
  assert_eq(Color::hex("#11223344"), Some(Color::rgba(0x11, 0x22, 0x33, 0x44)))
  assert_eq(Color::hex("FFAA00"), Some(Color::rgb(255, 170, 0)))
  assert_eq(Color::hex("#12"), None)
  assert_eq(Color::hex("#12345"), None)
  assert_eq(Color::hex("#gg0000"), None)
  assert_eq(Color::hex(""), None)
  assert_eq(Color::rgb(300, -4, 7), Color::rgb(255, 0, 7))
  assert_eq(Color::rgba(1, 2, 3, 999).a, 255)
  assert_eq(Color::rgb(17, 24, 39).to_hex(), "#111827")
  assert_eq(Color::rgba(17, 24, 39, 128).to_hex(), "#11182780")
  assert_eq(Color::rgb(17, 24, 39).to_rgba_hex(), "111827ff")
  assert_eq(Color::transparent().to_hex(), "#00000000")
  assert_eq("\{Color::rgb(1, 2, 3)}", "#010203")
  assert_true(Color::rgb(1, 2, 3) == Color::rgb(1, 2, 3))
  assert_true(Color::rgb(1, 2, 3) != Color::rgba(1, 2, 3, 4))
}

///|
test "FontWeight numeric mapping" {
  assert_eq(FontWeight::Normal.to_int(), 400)
  assert_eq(FontWeight::Bold.to_int(), 700)
  assert_eq(FontWeight::from_int(100), Normal)
  assert_eq(FontWeight::from_int(400), Normal)
  assert_eq(FontWeight::from_int(500), Medium)
  assert_eq(FontWeight::from_int(600), Semibold)
  assert_eq(FontWeight::from_int(700), Bold)
  assert_eq(FontWeight::from_int(900), Bold)
}

///|
test "VisualStyle normalizes opacity, radius, size and family" {
  let v = { ..VisualStyle::new(), opacity: 3.5, border_radius: -2.0, }.normalize()
  assert_eq(v.opacity, 1.0)
  assert_eq(v.border_radius, 0.0)
  assert_eq({ ..VisualStyle::new(), opacity: -1.0, }.normalize().opacity, 0.0)
  assert_eq({ ..VisualStyle::new(), opacity: 0.25, }.normalize().opacity, 0.25)
  let nan = 0.0 / 0.0
  assert_eq({ ..VisualStyle::new(), opacity: nan, }.normalize().opacity, 1.0)
  assert_eq(
    { ..VisualStyle::new(), font_size: Some(-3.0), }.normalize().font_size,
    None,
  )
  assert_eq(
    { ..VisualStyle::new(), font_size: Some(0.0), }.normalize().font_size,
    None,
  )
  assert_eq(
    { ..VisualStyle::new(), font_size: Some(14.0), }.normalize().font_size,
    Some(14.0),
  )
  assert_eq(
    { ..VisualStyle::new(), font_family: Some(""), }.normalize().font_family,
    None,
  )
  assert_true(VisualStyle::new().is_plain())
  assert_true({ ..VisualStyle::new(), opacity: 7.0, }.is_plain())
  assert_false(
    { ..VisualStyle::new(), color: Some(Color::rgb(1, 2, 3)), }.is_plain(),
  )
}

///|
test "FontSpec: default, key and weight/family" {
  assert_true(FontSpec::of(VisualStyle::new()).is_default())
  // Colours are not text metrics.
  assert_true(
    FontSpec::of({ ..VisualStyle::new(), color: Some(Color::rgb(1, 2, 3)), }).is_default(),
  )
  let f = FontSpec::of({
    ..VisualStyle::new(),
    font_size: Some(18.0),
    font_weight: Some(Bold),
    font_family: Some("monospace"),
  })
  assert_false(f.is_default())
  assert_eq(f.size, 18.0)
  assert_eq(f.weight, Bold)
  assert_eq(f.family, "monospace")
  assert_true(f.key() != "")
  assert_eq(FontSpec::default().key(), "")
}

///|
test "border width is only drawn when a border colour is set (no double counting)" {
  let bordered = { ..Style::new(), border: edges_all(2.0), }
  assert_eq(bordered.visual_border_width(), 0.0)
  assert_true(bordered.is_visually_plain("column"))
  let coloured = bordered.with_visual({
    ..VisualStyle::new(),
    border_color: Some(Color::rgb(0, 0, 0)),
  })
  assert_eq(coloured.visual_border_width(), 2.0)
  assert_false(coloured.is_visually_plain("column"))
  // The widest pixel edge wins; percentages are layout-only.
  let uneven = {
    ..coloured,
    border: {
      left: Length(1.0),
      right: Percent(0.5),
      top: Length(3.0),
      bottom: Length(0.0),
    },
  }
  assert_eq(uneven.visual_border_width(), 3.0)
}

///|
test "layout_eq and layout_changed separate visual from layout" {
  let a = Style::wide(80)
  let b = a.with_visual({
    ..VisualStyle::new(),
    background_color: Some(Color::rgb(1, 2, 3)),
    opacity: 0.5,
    border_radius: 6.0,
  })
  assert_true(a != b)
  assert_true(Style::layout_eq(a, b))
  assert_false(Style::layout_changed(a, b))
  let c = b.with_visual({ ..b.visual, font_size: Some(20.0), })
  assert_true(Style::layout_eq(b, c))
  assert_true(Style::layout_changed(b, c))
  assert_true(Style::layout_changed(a, Style::wide(81)))
}

///|
test "ThemePalette differs between light and dark" {
  let l = ThemePalette::of(Light)
  let d = ThemePalette::of(Dark)
  assert_eq(l.theme, Light)
  assert_eq(d.theme, Dark)
  assert_true(l.surface != d.surface)
  assert_true(l.text != d.text)
  assert_true(l.card != d.card)
  assert_true(l.accent != d.accent)
  assert_true(l.border != d.border)
  assert_true(l.input != d.input)
}

///|
fn plain_blue() -> VisualStyle {
  { ..VisualStyle::new(), color: Some(Color::rgb(0, 0, 255)), }
}

///|
test "mount sends SetVisualStyle after Create only for styled nodes" {
  let blue = Style::new().with_visual(plain_blue())
  let patches = initial(column(1, [label(2, "a", style=blue), label(3, "b")]))
  assert_eq(patches.length(), 4)
  assert_eq(patches[0], Create(1, 0, 0, "column", ""))
  assert_eq(patches[1], Create(2, 1, 0, "label", "a"))
  assert_eq(patches[2], SetVisualStyle(2, plain_blue(), VisualBox::none()))
  assert_eq(patches[3], Create(3, 1, 1, "label", "b"))
}

///|
test "update diffs only the visual part and re-sends it whole" {
  let a = column(1, [
    label(2, "x", style=Style::new().with_visual(plain_blue())),
  ])
  let red = { ..plain_blue(), color: Some(Color::rgb(255, 0, 0)), }
  let b = column(1, [label(2, "x", style=Style::new().with_visual(red))])
  assert_eq(update(a, b), [SetVisualStyle(2, red, VisualBox::none())])
  assert_eq(update(b, b), [])
  // Back to plain: an explicit neutral patch so the host resets.
  let plain = column(1, [label(2, "x")])
  assert_eq(update(b, plain), [
    SetVisualStyle(2, VisualStyle::new(), VisualBox::none()),
  ])
  // Opacity is clamped before comparing: 7.0 and 1.0 are the same state.
  let c = column(1, [
    label(2, "x", style=Style::new().with_visual({ ..red, opacity: 7.0, })),
  ])
  assert_eq(update(b, c), [])
}

///|
test "a layout border change re-sends the visual state only if a colour is set" {
  let vs = { ..VisualStyle::new(), border_color: Some(Color::rgb(9, 9, 9)), }
  let thin = { ..Style::new(), border: edges_all(1.0), visual: vs, }
  let thick = { ..Style::new(), border: edges_all(3.0), visual: vs, }
  let a = column(1, [label(2, "x", style=thin)])
  let b = column(1, [label(2, "x", style=thick)])
  assert_eq(update(a, b), [SetVisualStyle(2, vs, VisualBox::bordered(3.0))])
  // Without a colour the border is layout-only and the host is not told.
  let t1 = { ..Style::new(), border: edges_all(1.0), }
  let t2 = { ..Style::new(), border: edges_all(3.0), }
  assert_eq(
    update(
      column(1, [label(2, "x", style=t1)]),
      column(1, [label(2, "x", style=t2)]),
    ),
    [],
  )
}

///|
/// An app whose label's colours and font are bound to signals.
struct Skin {
  runtime : Runtime
  tint : Signal[Color]
  fill : Signal[Color]
  size : Signal[Double]
  weight : Signal[FontWeight]
  radius : Signal[Double]
  opacity : Signal[Double]
  views : Ref[Int32]
}

///|
fn Skin::new() -> Skin {
  let runtime = Runtime::new()
  {
    runtime,
    tint: Signal::new(runtime, Color::rgb(10, 10, 10)),
    fill: Signal::new(runtime, Color::rgb(250, 250, 250)),
    size: Signal::new(runtime, 13.0),
    weight: Signal::new(runtime, Normal),
    radius: Signal::new(runtime, 4.0),
    opacity: Signal::new(runtime, 1.0),
    views: Ref(0),
  }
}

///|
impl App for Skin with fn runtime(self) {
  self.runtime
}

///|
impl App for Skin with fn view(self) {
  self.views.val += 1
  column(
    1,
    [
      label(2, "a fairly long title that wraps in a narrow column"),
      label(3, "second"),
      button(4, "Go"),
      input(5, ""),
    ],
    style={ ..Style::new(), width: Length(120.0), },
  )
}

///|
impl App for Skin with fn setup(self) {
  let rt = self.runtime
  rt.bind_visual_style(2, fn() {
    {
      ..VisualStyle::new(),
      color: Some(self.tint.get()),
      background_color: Some(self.fill.get()),
      border_radius: self.radius.get(),
      opacity: self.opacity.get(),
    }
  })
  rt.bind_visual_style(3, fn() {
    {
      ..VisualStyle::new(),
      font_size: Some(self.size.get()),
      font_weight: Some(self.weight.get()),
    }
  })
  // The unified style binding must obey the same rules.
  rt.bind_style(4, fn() {
    Style::new().with_visual({
      ..VisualStyle::new(),
      background_color: Some(self.fill.get()),
    })
  })
  rt.bind_style(5, fn() {
    Style::new().with_visual({
      ..VisualStyle::new(),
      font_size: Some(self.size.get()),
    })
  })
}

///|
fn start_skin() -> (Session[MemoryHost, Skin], Skin, MemoryHost) {
  let host = MemoryHost::new(width=300, height=400)
  let app = Skin::new()
  match Session::start(host, app) {
    Ok(s) => (s, app, host)
    Err(_) => panic()
  }
}

///|
test "bindings are applied at mount and are visible on the host" {
  let (_, app, host) = start_skin()
  let v2 = host.visual_of(2).unwrap()
  assert_eq(v2.color, Some(app.tint.peek()))
  assert_eq(v2.background_color, Some(Color::rgb(250, 250, 250)))
  assert_eq(v2.border_radius, 4.0)
  assert_eq(host.visual_of(3).unwrap().font_size, Some(13.0))
  assert_eq(host.visual_of(1), Some(VisualStyle::new()))
  assert_eq(host.visual_of(99), None)
}

///|
test "a colour-only change is one SetVisualStyle: no view, no Taffy, no layout, no measure" {
  let (session, app, host) = start_skin()
  let before = session.stats()
  let batches = host.batches.length()
  let placements = host.placements.length()
  app.tint.set(Color::rgb(200, 0, 0))
  assert_eq(session.flush(), Ok(true))
  let after = session.stats()
  assert_eq(host.batches.length(), batches + 1)
  match host.batches[batches] {
    [SetVisualStyle(2, v, _)] => {
      assert_eq(v.color, Some(Color::rgb(200, 0, 0)))
      assert_eq(v.background_color, Some(Color::rgb(250, 250, 250)))
    }
    _ => panic()
  }
  assert_eq(app.views.val, 1)
  assert_eq(after.view_evals, 1)
  assert_eq(after.full_commits, 0)
  assert_eq(after.binding_commits, before.binding_commits + 1)
  assert_eq(after.binding_patches, before.binding_patches + 1)
  assert_eq(after.taffy_nodes_synced, before.taffy_nodes_synced)
  assert_eq(after.layouts, before.layouts)
  assert_eq(after.measure_calls, before.measure_calls)
  assert_eq(host.placements.length(), placements)
  assert_eq(host.visual_of(2).unwrap().color, Some(Color::rgb(200, 0, 0)))
}

///|
test "background, radius, opacity and border colour changes never relayout" {
  let (session, app, host) = start_skin()
  let before = session.stats()
  let placements = host.placements.length()
  app.fill.set(Color::rgb(1, 2, 3))
  assert_eq(session.flush(), Ok(true))
  app.radius.set(12.0)
  assert_eq(session.flush(), Ok(true))
  app.opacity.set(0.5)
  assert_eq(session.flush(), Ok(true))
  let after = session.stats()
  assert_eq(after.layouts, before.layouts)
  assert_eq(after.full_commits, 0)
  assert_eq(after.view_evals, 1)
  assert_eq(host.placements.length(), placements)
  let v = host.visual_of(2).unwrap()
  assert_eq(v.background_color, Some(Color::rgb(1, 2, 3)))
  assert_eq(v.border_radius, 12.0)
  assert_eq(v.opacity, 0.5)
  // The unified bind_style on a button: the fill reached the host too, again
  // without Taffy.
  assert_eq(
    host.visual_of(4).unwrap().background_color,
    Some(Color::rgb(1, 2, 3)),
  )
}

///|
test "an out-of-range opacity is clamped before it reaches the host" {
  let (session, app, host) = start_skin()
  app.opacity.set(9.0)
  assert_eq(session.flush(), Ok(true))
  assert_eq(host.visual_of(2).unwrap().opacity, 1.0)
  app.opacity.set(-3.0)
  assert_eq(session.flush(), Ok(true))
  assert_eq(host.visual_of(2).unwrap().opacity, 0.0)
}

///|
test "font size dirties Taffy, is measured with the font and changes the frame" {
  let (session, app, host) = start_skin()
  let before = session.stats()
  let h_before = host.frame_of(3).unwrap().height
  let w_before = host.frame_of(3).unwrap().width
  app.size.set(26.0)
  assert_eq(session.flush(), Ok(true))
  let after = session.stats()
  assert_eq(after.view_evals, 1)
  assert_eq(after.full_commits, 0)
  assert_eq(after.layouts, before.layouts + 1)
  assert_true(after.measure_calls > before.measure_calls)
  assert_true(host.styled_measure_calls > 0)
  let f = host.frame_of(3).unwrap()
  assert_true(f.height > h_before)
  // A label stretches across the column, so its width is unchanged.
  assert_eq(f.width, w_before)
  // 13 -> 26 px doubles the deterministic estimate (16 px lines -> 32).
  assert_eq(f.height, 32)
  assert_eq(host.visual_of(3).unwrap().font_size, Some(26.0))
  // Everything below moved down by the growth.
  assert_true(host.frame_of(4).unwrap().y > 0)
}

///|
test "font weight is a text metric: bold text is wider and relayouts" {
  let (session, app, host) = start_skin()
  let before = session.stats()
  app.weight.set(Bold)
  assert_eq(session.flush(), Ok(true))
  let after = session.stats()
  assert_eq(after.layouts, before.layouts + 1)
  assert_eq(after.full_commits, 0)
  assert_eq(host.visual_of(3).unwrap().font_weight, Some(Bold))
  let normal = estimate_metrics_styled(
    "button",
    "Weight",
    0,
    FontSpec::default(),
  )
  let bold = estimate_metrics_styled("button", "Weight", 0, {
    size: 0.0,
    weight: Bold,
    family: "",
  })
  assert_true(bold.0 > normal.0)
}

///|
test "wrapped text height follows the font size" {
  let host = MemoryHost::new(width=100, height=300)
  let small = {
    ..Style::new(),
    visual: { ..VisualStyle::new(), font_size: Some(13.0), },
  }
  let big = {
    ..Style::new(),
    visual: { ..VisualStyle::new(), font_size: Some(26.0), },
  }
  let text = "abcdefghijklmnop"
  let frames_small = layout_styled(
    column(1, [label(2, text, style=small)]),
    80,
    300,
    fn(kind, t, w, font) { Host::measure_styled(host, kind, t, w, font) },
  )
  let frames_big = layout_styled(
    column(1, [label(2, text, style=big)]),
    80,
    300,
    fn(kind, t, w, font) { Host::measure_styled(host, kind, t, w, font) },
  )
  let hs = frames_small.filter(fn(f) { f.id == 2 })[0].height
  let hb = frames_big.filter(fn(f) { f.id == 2 })[0].height
  // 16 chars at 8 px in 80 px: 2 lines of 16 px; at 26 px: 16 px per glyph, 5
  // glyphs per line, 4 lines of 32 px.
  assert_eq(hs, 32)
  assert_eq(hb, 128)
}

///|
test "bind_style on a text-bearing node: a font-only change relayouts, a colour-only one does not" {
  let (session, app, host) = start_skin()
  let before = session.stats()
  app.fill.set(Color::rgb(5, 5, 5))
  assert_eq(session.flush(), Ok(true))
  let mid = session.stats()
  assert_eq(mid.layouts, before.layouts)
  app.size.set(30.0)
  assert_eq(session.flush(), Ok(true))
  let end_ = session.stats()
  assert_eq(end_.layouts, before.layouts + 1)
  assert_true(host.frame_of(5).unwrap().height > 28)
}

///|
test "a view that re-evaluates with a colour change diffs a patch and skips layout" {
  let rt = Runtime::new()
  let tint = Signal::new(rt, Color::rgb(0, 0, 0))
  let views = Ref(0)
  let app = FnApp::new(rt, fn() {
    views.val += 1
    column(1, [
      label(
        2,
        "x",
        style=Style::new().with_visual({
          ..VisualStyle::new(),
          color: Some(tint.get()),
        }),
      ),
    ])
  })
  let host = MemoryHost::new(width=100, height=100)
  let session = match Session::start(host, app) {
    Ok(s) => s
    Err(_) => panic()
  }
  let before = session.stats()
  tint.set(Color::rgb(9, 9, 9))
  assert_eq(session.flush(), Ok(true))
  let after = session.stats()
  assert_eq(views.val, 2)
  assert_eq(after.full_commits, 1)
  assert_eq(after.layouts, before.layouts)
  assert_eq(host.visual_of(2).unwrap().color, Some(Color::rgb(9, 9, 9)))
}

///|
/// The smallest app: a runtime and a view closure.
struct FnApp {
  runtime : Runtime
  build : () -> Element
}

///|
fn FnApp::new(runtime : Runtime, build : () -> Element) -> FnApp {
  { runtime, build, }
}

///|
impl App for FnApp with fn runtime(self) {
  self.runtime
}

///|
impl App for FnApp with fn view(self) {
  (self.build)()
}

///|
/// An app that styles itself from the theme palette, through bindings only.
struct Themed {
  runtime : Runtime
  views : Ref[Int32]
}

///|
impl App for Themed with fn runtime(self) {
  self.runtime
}

///|
impl App for Themed with fn view(self) {
  self.views.val += 1
  column(1, [label(2, "hello"), button(3, "ok")])
}

///|
impl App for Themed with fn setup(self) {
  let rt = self.runtime
  rt.bind_visual_style(1, fn() {
    { ..VisualStyle::new(), background_color: Some(rt.palette().surface), }
  })
  rt.bind_visual_style(2, fn() {
    { ..VisualStyle::new(), color: Some(rt.palette().text), }
  })
  rt.bind_visual_style(3, fn() {
    let p = rt.palette()
    {
      ..VisualStyle::new(),
      background_color: Some(p.accent),
      color: Some(p.on_accent),
    }
  })
}

///|
test "ThemeChanged restyles bound nodes incrementally (no view, no full commit, no layout)" {
  let host = MemoryHost::new(width=200, height=100)
  host.set_theme(Light)
  let app : Themed = { runtime: Runtime::new(), views: Ref(0), }
  let session = match Session::start(host, app) {
    Ok(s) => s
    Err(_) => panic()
  }
  let light = ThemePalette::of(Light)
  let dark = ThemePalette::of(Dark)
  assert_eq(host.visual_of(1).unwrap().background_color, Some(light.surface))
  assert_eq(host.visual_of(2).unwrap().color, Some(light.text))
  assert_eq(host.visual_of(3).unwrap().background_color, Some(light.accent))
  assert_eq(app.runtime.theme(), Light)
  let before = session.stats()
  host.push_theme(Dark)
  assert_eq(session.pump(), Ok(true))
  let after = session.stats()
  assert_eq(app.runtime.theme(), Dark)
  assert_eq(host.visual_of(1).unwrap().background_color, Some(dark.surface))
  assert_eq(host.visual_of(2).unwrap().color, Some(dark.text))
  assert_eq(host.visual_of(3).unwrap().background_color, Some(dark.accent))
  assert_eq(host.visual_of(3).unwrap().color, Some(dark.on_accent))
  assert_eq(app.views.val, 1)
  assert_eq(after.view_evals, 1)
  assert_eq(after.full_commits, 0)
  assert_eq(after.binding_patches, before.binding_patches + 3)
  assert_eq(after.layouts, before.layouts)
  assert_eq(after.taffy_nodes_synced, before.taffy_nodes_synced)
  // And back.
  host.push_theme(Light)
  assert_eq(session.pump(), Ok(true))
  assert_eq(host.visual_of(1).unwrap().background_color, Some(light.surface))
  assert_eq(session.stats().full_commits, 0)
}

///|
test "the app starts in the host's current theme" {
  let host = MemoryHost::new(width=200, height=100)
  host.set_theme(Dark)
  let app : Themed = { runtime: Runtime::new(), views: Ref(0), }
  let _ = Session::start(host, app)
  assert_eq(
    host.visual_of(1).unwrap().background_color,
    Some(ThemePalette::of(Dark).surface),
  )
}

///|
test "a view that reads the theme is still re-evaluated on ThemeChanged" {
  let rt = Runtime::new()
  let views = Ref(0)
  let app = FnApp::new(rt, fn() {
    views.val += 1
    let tone = if rt.theme() == Dark { "dark" } else { "light" }
    column(1, [label(2, tone)])
  })
  let host = MemoryHost::new(width=100, height=100)
  let session = match Session::start(host, app) {
    Ok(s) => s
    Err(_) => panic()
  }
  assert_eq(host.text_of(2), Some("light"))
  host.push_theme(Dark)
  assert_eq(session.pump(), Ok(true))
  assert_eq(host.text_of(2), Some("dark"))
  assert_eq(views.val, 2)
}

///|
test "MemoryHost rejects visual patches for unknown nodes and unnormalized values" {
  let host = MemoryHost::new(width=100, height=100)
  assert_true(Host::apply(host, [Create(1, 0, 0, "column", "")]))
  assert_true(
    Host::apply(host, [SetVisualStyle(1, plain_blue(), VisualBox::none())]),
  )
  assert_false(
    Host::apply(host, [SetVisualStyle(9, plain_blue(), VisualBox::none())]),
  )
  let host2 = MemoryHost::new(width=100, height=100)
  assert_true(Host::apply(host2, [Create(1, 0, 0, "column", "")]))
  assert_false(
    Host::apply(host2, [
      SetVisualStyle(1, { ..plain_blue(), opacity: 2.0, }, VisualBox::none()),
    ]),
  )
  let host3 = MemoryHost::new(width=100, height=100)
  assert_true(Host::apply(host3, [Create(1, 0, 0, "column", "")]))
  assert_false(
    Host::apply(host3, [
      SetVisualStyle(1, plain_blue(), VisualBox::bordered(-1.0)),
    ]),
  )
}

///|
test "protocol version is 10 and a v4 host is refused" {
  assert_eq(protocol_version, 10)
  let host = MemoryHost::new(width=100, height=100)
  host.version = 4
  let app = FnApp::new(Runtime::new(), fn() { column(1, []) })
  assert_eq(
    Session::start(host, app).map(fn(_) { () }),
    Err(ProtocolMismatch(4)),
  )
}

///|
test "TracingHost prints a stable set-visual line" {
  let lines : Array[String] = []
  let inner = MemoryHost::new(width=100, height=100)
  let host = TracingHost::new(inner, fn(l) { lines.push(l) })
  let v = {
    color: Some(Color::rgb(17, 24, 39)),
    background_color: Some(Color::rgba(255, 255, 255, 128)),
    font_size: Some(14.0),
    font_weight: Some(Semibold),
    font_family: Some("monospace"),
    text_align: Some(Center),
    border_color: Some(Color::rgb(209, 213, 219)),
    border_radius: 8.0,
    opacity: 0.5,
  }
  assert_true(
    Host::apply(host, [
      Create(1, 0, 0, "column", ""),
      SetVisualStyle(1, v, VisualBox::bordered(1.0)),
    ]),
  )
  assert_eq(
    lines[1],
    "luna: patch set-visual id=1 color=#111827 bg=#ffffff80 font=14/600/monospace align=center border=#d1d5db/1 radius=8 opacity=0.5",
  )
  assert_eq(
    format_patch(SetVisualStyle(2, VisualStyle::new(), VisualBox::none())),
    "set-visual id=2 color=- bg=- font=-/-/- align=- border=-/0 radius=0 opacity=1",
  )
}

///|
test "removing and remounting a styled subtree re-sends its visual state" {
  let a = column(1, [
    row(2, [label(3, "x", style=Style::new().with_visual(plain_blue()))]),
  ])
  // Moving the label under a new parent id remounts it.
  let b = column(1, [
    column(4, [label(3, "x", style=Style::new().with_visual(plain_blue()))]),
  ])
  let patches = update(a, b)
  assert_true(
    patches.contains(SetVisualStyle(3, plain_blue(), VisualBox::none())),
  )
}

///|
test "per-side border widths reach the host side by side (borderBottomWidth: 1 only paints the bottom)" {
  let coloured = {
    ..VisualStyle::new(),
    border_color: Some(Color::rgb(9, 9, 9)),
  }
  let bottom_only = {
    ..Style::new(),
    border: {
      left: Length(0.0),
      right: Length(0.0),
      top: Length(0.0),
      bottom: Length(1.0),
    },
    visual: coloured,
  }
  let (_, b) = bottom_only.visual_state("column")
  assert_eq(b.border, { top: 0.0, right: 0.0, bottom: 1.0, left: 0.0, })
  assert_false(b.border.is_uniform())
  assert_eq(b.border.max_side(), 1.0)
  assert_eq(bottom_only.visual_border_width(), 1.0)
  assert_eq(
    initial(column(1, [label(2, "x", style=bottom_only)]))[2],
    SetVisualStyle(2, coloured, {
      border: { top: 0.0, right: 0.0, bottom: 1.0, left: 0.0, },
      padding: BoxInsets::zero(),
      clip: false,
      scroll_x: false,
    }),
  )
  // Changing one side re-sends the whole state, a no-colour border sends nothing.
  let thicker = {
    ..bottom_only,
    border: { ..bottom_only.border, left: Length(2.0), },
  }
  let a = column(1, [label(2, "x", style=bottom_only)])
  let c = column(1, [label(2, "x", style=thicker)])
  match update(a, c) {
    [SetVisualStyle(2, _, nb)] => {
      assert_eq(nb.border.left, 2.0)
      assert_eq(nb.border.bottom, 1.0)
    }
    _ => fail("unexpected patches")
  }
  // Percentages are layout-only and count as 0.
  let pct = {
    ..bottom_only,
    border: { ..bottom_only.border, top: Percent(0.5), },
  }
  assert_eq(pct.visual_state("column").1.border.top, 0.0)
}

///|
test "leaf text padding is reported for labels only, with the pill style" {
  let pill = {
    ..Style::new(),
    padding: edges_all(4.0),
    visual: {
      ..VisualStyle::new(),
      background_color: Some(Color::rgb(220, 252, 231)),
      border_radius: 10.0,
    },
  }
  let (v, b) = pill.visual_state("label")
  assert_eq(b.padding, BoxInsets::uniform(4.0))
  assert_eq(b.border, BoxInsets::zero())
  assert_eq(v.border_radius, 10.0)
  // Containers and controls place their children by frames; no padding is sent.
  assert_eq(pill.visual_state("column").1.padding, BoxInsets::zero())
  assert_eq(pill.visual_state("button").1.padding, BoxInsets::zero())
  // A padded, unstyled label still needs the inset.
  let padded = { ..Style::new(), padding: edges_all(6.0), }
  assert_false(padded.is_visually_plain("label"))
  assert_true(padded.is_visually_plain("column"))
  let patches = initial(column(1, [label(2, "x", style=padded)]))
  assert_eq(patches.length(), 3)
  match patches[2] {
    SetVisualStyle(2, v, b) => {
      assert_true(v == VisualStyle::new())
      assert_eq(b.padding, BoxInsets::uniform(6.0))
    }
    _ => fail("unexpected patch")
  }
  // Uneven padding keeps each side; a padding change re-sends the state.
  let uneven = {
    ..Style::new(),
    padding: {
      left: Length(1.0),
      right: Length(2.0),
      top: Length(3.0),
      bottom: Length(4.0),
    },
  }
  assert_eq(uneven.visual_state("label").1.padding, {
    top: 3.0,
    right: 2.0,
    bottom: 4.0,
    left: 1.0,
  })
  let a = column(1, [label(2, "x", style=padded)])
  let b2 = column(1, [label(2, "x", style=uneven)])
  assert_eq(update(a, b2).length(), 1)
  assert_eq(update(a, a), [])
}

///|
test "overflow hidden or clip is sent as clip intent; scroll always clips on its own" {
  let hidden = { ..Style::new(), overflow: { x: Hidden, y: Visible, }, }
  assert_true(hidden.visual_state("column").1.clip)
  assert_false(hidden.is_visually_plain("column"))
  let clipped = { ..Style::new(), overflow: { x: Visible, y: Clip, }, }
  assert_true(clipped.visual_state("row").1.clip)
  assert_false(Style::new().visual_state("column").1.clip)
  let scroll = { ..Style::new(), overflow: { x: Hidden, y: Scroll, }, }
  assert_false(scroll.visual_state("scroll").1.clip)
  assert_false(scroll.visual_state("scroll").1.scroll_x)
  let hscroll = { ..Style::new(), overflow: { x: Scroll, y: Scroll, }, }
  assert_true(hscroll.visual_state("scroll").1.scroll_x)
  assert_false(hscroll.visual_state("scroll").1.clip)
  // Only a scroll container has a horizontal scroller.
  assert_false(hscroll.visual_state("column").1.scroll_x)
  // A `Scroll` overflow on a non-scroll container is not a clip request.
  let sv = { ..Style::new(), overflow: { x: Visible, y: Scroll, }, }
  assert_false(sv.visual_state("column").1.clip)
  // The trace line shows the box parts only when they are not the default.
  assert_eq(
    format_patch(
      SetVisualStyle(2, VisualStyle::new(), {
        border: { top: 0.0, right: 0.0, bottom: 1.0, left: 0.0, },
        padding: BoxInsets::uniform(4.0),
        clip: true,
        scroll_x: false,
      }),
    ).contains(" border-sides=0,0,1,0 padding=4 clip"),
    true,
  )
  let mh = MemoryHost::new()
  assert_true(
    Host::apply(mh, [
      Create(1, 0, 0, "label", "x"),
      SetVisualStyle(1, VisualStyle::new(), { ..VisualBox::none(), clip: true, }),
    ]),
  )
  assert_eq(mh.box_of(1).map(fn(b) { b.clip }), Some(true))
  assert_false(
    Host::apply(mh, [
      SetVisualStyle(1, VisualStyle::new(), {
        ..VisualBox::none(),
        padding: { ..BoxInsets::zero(), top: -1.0, },
      }),
    ]),
  )
}
