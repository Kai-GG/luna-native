///|
/// Lower a style object (the text between the outer braces of style={{ }})
/// with a signal `w` (Double) and `on` (Bool) in scope.
fn st(text : String) -> String {
  let src = Src::new("t.tsx", text)
  let g = Gen::new(src, Map([]))
  let scope = Scope::new(None)
  scope.bind_name("w", Signal, "w")
  scope.bind_name("on", Signal, "on")
  g.scope = scope
  let toks = Lexer::new(src, 0).lex_stmt() catch {
    Fail(d) => return d.to_string()
  }
  let out = g.lower_style(toks)
  let diags = g.diags.map(fn(d) { d.to_string() }).join("\n")
  if diags != "" {
    return diags
  }
  let dyn_part = if out.is_dynamic() {
    " | static: " + out.render(false)
  } else {
    ""
  }
  out.render(true) + dyn_part
}

///|
test "flexbox properties" {
  inspect(
    st(
      "{ display: 'flex', flexDirection: 'column', flexWrap: 'wrap', flexGrow: 2, flexShrink: 0, flexBasis: '25%' }",
    ),
    content=(
      #|{ ..@core.Style::new(), display: @core.Display::Flex, flex_direction: Some(@core.FlexDirection::Column), flex_wrap: @core.FlexWrap::Wrap, flex_grow: 2.0, flex_shrink: 0.0, flex_basis: @core.pct(0.25) }
    ),
  )
  inspect(
    st(
      "{ justifyContent: 'space-between', alignItems: 'center', alignSelf: 'flex-end', alignContent: 'stretch' }",
    ),
    content="{ ..@core.Style::new(), justify_content: @core.AlignContent::new(@core.AlignContentKeyword::SpaceBetween), align_items: @core.AlignItems::new(@core.AlignItemsKeyword::Center), align_self: Some(@core.AlignItems::new(@core.AlignItemsKeyword::FlexEnd)), align_content: @core.AlignContent::new(@core.AlignContentKeyword::Stretch) }",
  )
  inspect(
    st("{ alignSelf: 'auto' }"),
    content="{ ..@core.Style::new(), align_self: None }",
  )
}

///|
test "the flex shorthand" {
  inspect(
    st("{ flex: 1 }"),
    content="{ ..@core.Style::new(), flex_grow: 1.0, flex_shrink: 1.0, flex_basis: @core.pct(0.0) }",
  )
  inspect(
    st("{ flex: 'none' }"),
    content="{ ..@core.Style::new(), flex_grow: 0.0, flex_shrink: 0.0, flex_basis: @core.dim_auto() }",
  )
  inspect(
    st("{ flex: '2 0 100px' }"),
    content="{ ..@core.Style::new(), flex_grow: 2.0, flex_shrink: 0.0, flex_basis: @core.px(100.0) }",
  )
  // explicit longhands win over the shorthand whatever the order
  inspect(
    st("{ flexGrow: 3, flex: 1 }"),
    content="{ ..@core.Style::new(), flex_grow: 3.0, flex_shrink: 1.0, flex_basis: @core.pct(0.0) }",
  )
}

///|
test "sizes accept numbers, px, percentages and auto" {
  inspect(
    st(
      "{ width: 120, height: '50%', minWidth: '10px', maxWidth: 'none', minHeight: 5, maxHeight: '100%' }",
    ),
    content=(
      #|{ ..@core.Style::new(), width: @core.px(120.0), height: @core.pct(0.5), min_width: @core.lpa_px(10.0), max_width: @core.lpa_auto(), min_height: @core.lpa_px(5.0), max_height: @core.lpa_pct(1.0) }
    ),
  )
  inspect(
    st("{ width: 'auto', aspectRatio: '16 / 9' }"),
    content="{ ..@core.Style::new(), width: @core.dim_auto(), aspect_ratio: Some(16.0 / 9.0) }",
  )
  inspect(
    st("{ aspectRatio: 1.5 }"),
    content="{ ..@core.Style::new(), aspect_ratio: Some(1.5) }",
  )
}

///|
test "padding, margin and gap shorthands" {
  inspect(
    st("{ padding: 12 }"),
    content="{ ..@core.Style::new(), padding: @core.edges_all(12.0) }",
  )
  inspect(
    st("{ padding: '4px 8px', paddingTop: 1 }"),
    content="{ ..@core.Style::new(), padding: { left: @core.lp_px(8.0), right: @core.lp_px(8.0), top: @core.lp_px(1.0), bottom: @core.lp_px(4.0) } }",
  )
  inspect(
    st("{ paddingX: 6, paddingY: '10%' }"),
    content=(
      #|{ ..@core.Style::new(), padding: { left: @core.lp_px(6.0), right: @core.lp_px(6.0), top: @core.lp_pct(0.1), bottom: @core.lp_pct(0.1) } }
    ),
  )
  inspect(
    st("{ margin: 3 }"),
    content="{ ..@core.Style::new(), margin: @core.margin_all(3.0) }",
  )
  inspect(
    st("{ marginLeft: 'auto' }"),
    content="{ ..@core.Style::new(), margin: { left: @core.lpa_auto(), right: @core.lpa_px(0.0), top: @core.lpa_px(0.0), bottom: @core.lpa_px(0.0) } }",
  )
  inspect(
    st("{ gap: 8 }"),
    content="{ ..@core.Style::new(), gap: @core.gap_all(8.0) }",
  )
  inspect(
    st("{ gap: '4px 8px' }"),
    content="{ ..@core.Style::new(), gap: { width: @core.lp_px(8.0), height: @core.lp_px(4.0) } }",
  )
  inspect(
    st("{ rowGap: 2, columnGap: 6 }"),
    content="{ ..@core.Style::new(), gap: { width: @core.lp_px(6.0), height: @core.lp_px(2.0) } }",
  )
  inspect(
    st("{ borderWidth: 1 }"),
    content="{ ..@core.Style::new(), border: { left: @core.lp_px(1.0), right: @core.lp_px(1.0), top: @core.lp_px(1.0), bottom: @core.lp_px(1.0) } }",
  )
}

///|
test "positioning" {
  inspect(
    st(
      "{ position: 'absolute', top: 4, left: '10%', right: 0, bottom: 'auto' }",
    ),
    content=(
      #|{ ..@core.Style::new(), position: @core.Position::Absolute, inset: { left: @core.lpa_pct(0.1), right: @core.lpa_px(0.0), top: @core.lpa_px(4.0), bottom: @core.lpa_auto() } }
    ),
  )
  inspect(
    st("{ overflow: 'hidden', overflowY: 'scroll' }"),
    content="{ ..@core.Style::new(), overflow: { x: @core.Overflow::Hidden, y: @core.Overflow::Scroll } }",
  )
}

///|
test "CSS grid" {
  inspect(
    st(
      "{ display: 'grid', gridTemplateColumns: '1fr 2fr 100px 25% auto', gridTemplateRows: 'minmax(10px, 1fr) min-content' }",
    ),
    content=(
      #|{ ..@core.Style::new(), display: @core.Display::Grid, grid_template_columns: [@core.track_fr(1.0), @core.track_fr(2.0), @core.track_px(100.0), @core.track_pct(0.25), @core.track_auto()], grid_template_rows: [@core.GridTemplateComponent::Single(@core.TrackSizingFunction::new(@core.MinTrackSizingFunction::Length(10.0), @core.MaxTrackSizingFunction::Fr(1.0))), @core.GridTemplateComponent::Single(@core.TrackSizingFunction::min_content())] }
    ),
  )
  inspect(
    st("{ gridTemplateColumns: 'repeat(3, 1fr)' }"),
    content="{ ..@core.Style::new(), grid_template_columns: [@core.track_repeat(@core.RepetitionCount::Count(3), [@core.TrackSizingFunction::fr(1.0)])] }",
  )
  inspect(
    st("{ gridTemplateColumns: 'repeat(auto-fill, minmax(80px, 1fr))' }"),
    content="{ ..@core.Style::new(), grid_template_columns: [@core.track_repeat(@core.RepetitionCount::AutoFill, [@core.TrackSizingFunction::new(@core.MinTrackSizingFunction::Length(80.0), @core.MaxTrackSizingFunction::Fr(1.0))])] }",
  )
  inspect(
    st("{ gridColumn: '1 / 3', gridRow: 'span 2' }"),
    content="{ ..@core.Style::new(), grid_column: { start: @core.GridPlacement::Line(1), end: @core.GridPlacement::Line(3) }, grid_row: { start: @core.GridPlacement::Span(2), end: @core.GridPlacement::Auto } }",
  )
  inspect(
    st("{ gridColumn: 2, gridAutoRows: '40px', gridAutoFlow: 'column dense' }"),
    content="{ ..@core.Style::new(), grid_column: { start: @core.GridPlacement::Line(2), end: @core.GridPlacement::Auto }, grid_auto_rows: [@core.TrackSizingFunction::length(40.0)], grid_auto_flow: @core.GridAutoFlow::ColumnDense }",
  )
}

///|
test "other keyword properties" {
  inspect(
    st("{ boxSizing: 'content-box', direction: 'rtl', textAlign: 'center' }"),
    content="{ ..@core.Style::new(), box_sizing: @core.BoxSizing::ContentBox, direction: @core.Direction::Rtl, visual: { ..@core.VisualStyle::new(), text_align: Some(@core.TextAlignment::Center) } }",
  )
}

///|
test "reactive values split into a static skeleton and a full binding" {
  inspect(
    st("{ padding: 4, width: pct(w()) }"),
    content="{ ..@core.Style::new(), width: @core.pct(w.get()), padding: @core.edges_all(4.0) } | static: { ..@core.Style::new(), padding: @core.edges_all(4.0) }",
  )
  inspect(
    st("{ height: w() * 2.0, display: on() ? 'flex' : 'none' }"),
    content="{ ..@core.Style::new(), height: @core.px(w.get() * 2.0), display: if on.get() { @core.Display::Flex } else { @core.Display::None } } | static: @core.Style::new()",
  )
  inspect(
    st("{ minWidth: on() ? 100 : '50%' }"),
    content=(
      #|{ ..@core.Style::new(), min_width: if on.get() { @core.lpa_px(100.0) } else { @core.lpa_pct(0.5) } } | static: @core.Style::new()
    ),
  )
  // A spread base is the Style the properties are layered on.
  inspect(
    st("{ ...base, width: 5 }"),
    content="{ ..base, width: @core.px(5.0) }",
  )
}

///|
test "style errors name the property" {
  inspect(
    st("{ colour: 'red' }"),
    content="t.tsx:1:3: error: unknown style property 'colour'",
  )
  inspect(
    st("{ display: 'flexy' }"),
    content="t.tsx:1:3: error: invalid value \"flexy\" for style property 'display'; expected one of \"flex\", \"grid\", \"block\", \"none\", \"flow-root\"",
  )
  inspect(
    st("{ display: 3 }"),
    content="t.tsx:1:3: error: style property 'display' needs a string literal value (or a condition between literals)",
  )
  inspect(
    st("{ width: 'wide' }"),
    content="t.tsx:1:3: error: invalid value for style property 'width': expected a number, \"12px\", \"50%\" or \"auto\"",
  )
  inspect(
    st("{ padding: '1 2 3 4 5' }"),
    content="t.tsx:1:3: error: style property 'padding' takes 1 to 4 values",
  )
  inspect(
    st("{ gridTemplateColumns: '1fr 7zz' }"),
    content="t.tsx:1:3: error: invalid grid track '7zz'",
  )
  inspect(
    st("{ gridColumn: 'a / b' }"),
    content="t.tsx:1:3: error: invalid grid line 'a': expected a number, 'span N' or 'auto'\nt.tsx:1:3: error: invalid grid line 'b': expected a number, 'span N' or 'auto'",
  )
  inspect(
    st("{ padding: { top: 1 } }"),
    content="t.tsx:1:3: error: style values cannot be objects; use padding: 8 or padding: \"4px 8px\", or paddingTop / paddingLeft ...",
  )
}

///|
/// Like `st`, but the value of the `bind_visual_style` binding.
fn stv(text : String) -> String {
  let src = Src::new("t.tsx", text)
  let g = Gen::new(src, Map([]))
  let scope = Scope::new(None)
  scope.bind_name("w", Signal, "w")
  scope.bind_name("on", Signal, "on")
  g.scope = scope
  let toks = Lexer::new(src, 0).lex_stmt() catch {
    Fail(d) => return d.to_string()
  }
  let out = g.lower_style(toks)
  let diags = g.diags.map(fn(d) { d.to_string() }).join("\n")
  if diags != "" {
    return diags
  }
  "visual_only=\{out.visual_only_dynamic()} \{out.render_visual()}"
}

///|
test "static visual properties" {
  inspect(
    st(
      "{ color: '#fff', backgroundColor: '#2563eb', borderColor: '#11223344', borderRadius: 8, opacity: 0.5 }",
    ),
    content=(
      #|{ ..@core.Style::new(), visual: { ..@core.VisualStyle::new(), color: Some(@core.Color::rgb(255, 255, 255)), background_color: Some(@core.Color::rgb(37, 99, 235)), border_color: Some(@core.Color::rgba(17, 34, 51, 68)), border_radius: 8.0, opacity: 0.5 } }
    ),
  )
  inspect(
    st(
      "{ fontSize: 18, fontWeight: 'bold', fontFamily: 'monospace', textAlign: 'right' }",
    ),
    content=(
      #|{ ..@core.Style::new(), visual: { ..@core.VisualStyle::new(), font_size: Some(18.0), font_weight: Some(@core.FontWeight::Bold), font_family: Some("monospace"), text_align: Some(@core.TextAlignment::End) } }
    ),
  )
  inspect(
    st(
      "{ fontSize: '14px', fontWeight: 600, fontFamily: \"'Inter', sans-serif\" }",
    ),
    content=(
      #|{ ..@core.Style::new(), visual: { ..@core.VisualStyle::new(), font_size: Some(14.0), font_weight: Some(@core.FontWeight::Semibold), font_family: Some("Inter") } }
    ),
  )
  // layout and visual properties side by side
  inspect(
    st("{ padding: 8, color: 'transparent', borderWidth: 1 }"),
    content=(
      #|{ ..@core.Style::new(), padding: @core.edges_all(8.0), border: { left: @core.lp_px(1.0), right: @core.lp_px(1.0), top: @core.lp_px(1.0), bottom: @core.lp_px(1.0) }, visual: { ..@core.VisualStyle::new(), color: Some(@core.Color::rgba(0, 0, 0, 0)) } }
    ),
  )
}

///|
test "colour literal forms" {
  inspect(
    st("{ color: '#abc' }"),
    content=(
      #|{ ..@core.Style::new(), visual: { ..@core.VisualStyle::new(), color: Some(@core.Color::rgb(170, 187, 204)) } }
    ),
  )
  inspect(
    st("{ color: '#abcd' }"),
    content=(
      #|{ ..@core.Style::new(), visual: { ..@core.VisualStyle::new(), color: Some(@core.Color::rgba(170, 187, 204, 221)) } }
    ),
  )
  inspect(
    st("{ color: '#AABBCC' }"),
    content=(
      #|{ ..@core.Style::new(), visual: { ..@core.VisualStyle::new(), color: Some(@core.Color::rgb(170, 187, 204)) } }
    ),
  )
  inspect(
    st("{ color: 'rgb(10, 20, 30)' }"),
    content=(
      #|{ ..@core.Style::new(), visual: { ..@core.VisualStyle::new(), color: Some(@core.Color::rgb(10, 20, 30)) } }
    ),
  )
  inspect(
    st("{ color: 'rgba(10, 20, 30, 0.5)' }"),
    content=(
      #|{ ..@core.Style::new(), visual: { ..@core.VisualStyle::new(), color: Some(@core.Color::rgba(10, 20, 30, 128)) } }
    ),
  )
  inspect(
    st("{ color: 'rgb(100%, 0%, 50%)' }"),
    content=(
      #|{ ..@core.Style::new(), visual: { ..@core.VisualStyle::new(), color: Some(@core.Color::rgb(255, 0, 128)) } }
    ),
  )
  inspect(
    st("{ color: 'rgb(10 20 30 / 25%)' }"),
    content=(
      #|{ ..@core.Style::new(), visual: { ..@core.VisualStyle::new(), color: Some(@core.Color::rgba(10, 20, 30, 64)) } }
    ),
  )
  inspect(
    st("{ color: 'white', backgroundColor: 'black' }"),
    content=(
      #|{ ..@core.Style::new(), visual: { ..@core.VisualStyle::new(), color: Some(@core.Color::rgb(255, 255, 255)), background_color: Some(@core.Color::rgb(0, 0, 0)) } }
    ),
  )
}

///|
test "dynamic visual values and theme helpers" {
  inspect(
    st("{ opacity: on ? 1 : 0.4, color: '#fff' }"),
    content=(
      #|{ ..@core.Style::new(), visual: { ..@core.VisualStyle::new(), opacity: if on { 1.0 } else { 0.4 }, color: Some(@core.Color::rgb(255, 255, 255)) } } | static: { ..@core.Style::new(), visual: { ..@core.VisualStyle::new(), color: Some(@core.Color::rgb(255, 255, 255)) } }
    ),
  )
  inspect(
    stv("{ opacity: on ? 1 : 0.4, color: '#fff', padding: 4 }"),
    content=(
      #|visual_only=true { ..@core.VisualStyle::new(), opacity: if on { 1.0 } else { 0.4 }, color: Some(@core.Color::rgb(255, 255, 255)) }
    ),
  )
  inspect(
    stv("{ opacity: on ? 1 : 0.4, color: '#fff' }"),
    content=(
      #|visual_only=true { ..@core.VisualStyle::new(), opacity: if on { 1.0 } else { 0.4 }, color: Some(@core.Color::rgb(255, 255, 255)) }
    ),
  )
  inspect(
    st("{ color: on ? '#111' : '#eee', backgroundColor: palette().card }"),
    content=(
      #|{ ..@core.Style::new(), visual: { ..@core.VisualStyle::new(), color: if on { Some(@core.Color::rgb(17, 17, 17)) } else { Some(@core.Color::rgb(238, 238, 238)) }, background_color: Some(rt.palette().card) } } | static: @core.Style::new()
    ),
  )
  inspect(
    st("{ backgroundColor: rgb(1, 2, 3) }"),
    content=(
      #|{ ..@core.Style::new(), visual: { ..@core.VisualStyle::new(), background_color: Some(@core.Color::rgb(1, 2, 3)) } }
    ),
  )
  inspect(
    st("{ fontSize: w * 2, borderRadius: w }"),
    content=(
      #|{ ..@core.Style::new(), visual: { ..@core.VisualStyle::new(), font_size: Some(w * 2), border_radius: w } } | static: @core.Style::new()
    ),
  )
  inspect(
    st("{ fontWeight: on ? 700 : 400 }"),
    content=(
      #|{ ..@core.Style::new(), visual: { ..@core.VisualStyle::new(), font_weight: if on { Some(@core.FontWeight::Bold) } else { Some(@core.FontWeight::Normal) } } } | static: @core.Style::new()
    ),
  )
}

///|
test "visual properties merge into a spread style" {
  inspect(
    st("{ ...base(), color: '#fff', padding: 2 }"),
    content=(
      #|@core.Style::update_visual({ ..base(), padding: @core.edges_all(2.0) }, fn(v) { { ..v, color: Some(@core.Color::rgb(255, 255, 255)) } })
    ),
  )
}

///|
test "visual diagnostics carry the position" {
  inspect(
    st("{ color: '#12' }"),
    content=(
      #|t.tsx:1:3: error: invalid colour for style property 'color': "#12" has 2 hex digits; a hex colour has 3, 4, 6 or 8 (#rgb, #rgba, #rrggbb, #rrggbbaa)
    ),
  )
  inspect(
    st("{ color: '#12g456' }"),
    content=(
      #|t.tsx:1:3: error: invalid colour for style property 'color': "#12g456" has the non-hex digit 'g'
    ),
  )
  inspect(
    st("{ padding: 1, backgroundColor: 'rgb(300, 0, 0)' }"),
    content=(
      #|t.tsx:1:15: error: invalid colour for style property 'backgroundColor': "rgb(300, 0, 0)": red channel 300 is out of range (expected 0..255 or 0%..100%)
    ),
  )
  inspect(
    st("{ color: 'rgb(1, 2)' }"),
    content=(
      #|t.tsx:1:3: error: invalid colour for style property 'color': "rgb(1, 2)" takes 3 channels and an optional alpha, found 2 values
    ),
  )
  inspect(
    st("{ borderColor: 'rgba(1, 2, 3, 1.5)' }"),
    content=(
      #|t.tsx:1:3: error: invalid colour for style property 'borderColor': "rgba(1, 2, 3, 1.5)": alpha 1.5 is out of range (expected 0..1 or 0%..100%)
    ),
  )
  inspect(
    st("{ color: 'salmon' }"),
    content=(
      #|t.tsx:1:3: error: invalid colour for style property 'color': "salmon" is not a colour; expected "#rgb", "#rrggbb", "#rrggbbaa", "rgb(r, g, b)", "rgba(r, g, b, a)" or "transparent"
    ),
  )
  inspect(
    st("{ color: 5 }"),
    content=(
      #|t.tsx:1:3: error: style property 'color' needs a colour string such as "#2563eb" or "rgb(37, 99, 235)", or a Color expression such as palette().card
    ),
  )
  inspect(
    st("{ textAlign: 'justify' }"),
    content=(
      #|t.tsx:1:3: error: invalid value "justify" for style property 'textAlign'; expected one of "start", "left", "center", "end", "right"
    ),
  )
  inspect(
    st("{ fontWeight: 'heavy' }"),
    content=(
      #|t.tsx:1:3: error: invalid value "heavy" for style property 'fontWeight'; expected "normal", "medium", "semibold", "bold" or a number from 100 to 900
    ),
  )
  inspect(
    st("{ fontWeight: 950 }"),
    content=(
      #|t.tsx:1:3: error: invalid value "950" for style property 'fontWeight'; expected "normal", "medium", "semibold", "bold" or a number from 100 to 900
    ),
  )
  inspect(
    st("{ opacity: 1.5 }"),
    content=(
      #|t.tsx:1:3: error: style property 'opacity' must be between 0 and 1 (got 1.5)
    ),
  )
  inspect(
    st("{ opacity: -0.1 }"),
    content=(
      #|t.tsx:1:3: error: style property 'opacity' must be between 0 and 1 (got -0.1)
    ),
  )
  inspect(
    st("{ fontSize: 0 }"),
    content=(
      #|t.tsx:1:3: error: style property 'fontSize' must be greater than 0 and at most 1000 (got 0)
    ),
  )
  inspect(
    st("{ fontSize: '12em' }"),
    content=(
      #|t.tsx:1:3: error: invalid value "12em" for style property 'fontSize'; expected a number or "12px"
    ),
  )
  inspect(
    st("{ borderRadius: -4 }"),
    content=(
      #|t.tsx:1:3: error: style property 'borderRadius' must not be negative (got -4)
    ),
  )
  inspect(
    st("{ fontFamily: '' }"),
    content=(
      #|t.tsx:1:3: error: style property 'fontFamily' must not be empty
    ),
  )
  inspect(
    st("{ fontFamily: 3 }"),
    content=(
      #|t.tsx:1:3: error: style property 'fontFamily' needs a string such as "monospace" or "Inter"
    ),
  )
}

///|
test "pct_text shifts the decimal point by two places" {
  assert_eq(pct_text("50"), "0.5")
  assert_eq(pct_text("100"), "1.0")
  assert_eq(pct_text("0"), "0.0")
  assert_eq(pct_text("5"), "0.05")
  assert_eq(pct_text("0.5"), "0.005")
  assert_eq(pct_text("12.5"), "0.125")
  assert_eq(pct_text("33.3"), "0.333")
  assert_eq(pct_text("150"), "1.5")
  assert_eq(pct_text("1_000"), "10.0")
  assert_eq(pct_text("-25"), "-0.25")
  assert_eq(pct_text("2.5e1"), "(2.5e1 / 100.0)")
}

///|
test "CSS percentages lower to fractions everywhere" {
  inspect(
    st("{ width: '50%', minHeight: '12.5%', margin: '5%', gap: '10% 20%' }"),
    content="{ ..@core.Style::new(), width: @core.pct(0.5), min_height: @core.lpa_pct(0.125), margin: { left: @core.lpa_pct(0.05), right: @core.lpa_pct(0.05), top: @core.lpa_pct(0.05), bottom: @core.lpa_pct(0.05) }, gap: { width: @core.lp_pct(0.2), height: @core.lp_pct(0.1) } }",
  )
  inspect(
    st("{ flex: '1 1 25%' }"),
    content="{ ..@core.Style::new(), flex_grow: 1.0, flex_shrink: 1.0, flex_basis: @core.pct(0.25) }",
  )
  inspect(
    st(
      "{ gridTemplateColumns: '50% minmax(10%, 1fr) minmax(20px, 30%) fit-content(40%) repeat(2, 25%)', gridAutoRows: '10%' }",
    ),
    content="{ ..@core.Style::new(), grid_template_columns: [@core.track_pct(0.5), @core.GridTemplateComponent::Single(@core.TrackSizingFunction::new(@core.MinTrackSizingFunction::Percent(0.1), @core.MaxTrackSizingFunction::Fr(1.0))), @core.GridTemplateComponent::Single(@core.TrackSizingFunction::new(@core.MinTrackSizingFunction::Length(20.0), @core.MaxTrackSizingFunction::Percent(0.3))), @core.GridTemplateComponent::Single(@core.TrackSizingFunction::fit_content(@core.lp_pct(0.4))), @core.track_repeat(@core.RepetitionCount::Count(2), [@core.TrackSizingFunction::new(@core.MinTrackSizingFunction::Percent(0.25), @core.MaxTrackSizingFunction::Percent(0.25))])], grid_auto_rows: [@core.TrackSizingFunction::new(@core.MinTrackSizingFunction::Percent(0.1), @core.MaxTrackSizingFunction::Percent(0.1))] }",
  )
  // the runtime `pct(x)` helper stays a fraction, like @core.pct
  inspect(
    st("{ width: pct(w()) }"),
    content="{ ..@core.Style::new(), width: @core.pct(w.get()) } | static: @core.Style::new()",
  )
}

///|
test "omitted inset sides are auto, omitted padding / margin sides are zero" {
  inspect(
    st("{ position: 'absolute', top: 10, left: 20 }"),
    content="{ ..@core.Style::new(), position: @core.Position::Absolute, inset: { left: @core.lpa_px(20.0), right: @core.lpa_auto(), top: @core.lpa_px(10.0), bottom: @core.lpa_auto() } }",
  )
  inspect(
    st("{ position: 'relative', right: 10 }"),
    content="{ ..@core.Style::new(), position: @core.Position::Relative, inset: { left: @core.lpa_auto(), right: @core.lpa_px(10.0), top: @core.lpa_auto(), bottom: @core.lpa_auto() } }",
  )
  inspect(
    st("{ paddingTop: 4, marginLeft: 2, borderTopWidth: 1 }"),
    content="{ ..@core.Style::new(), padding: { left: @core.lp_px(0.0), right: @core.lp_px(0.0), top: @core.lp_px(4.0), bottom: @core.lp_px(0.0) }, margin: { left: @core.lpa_px(2.0), right: @core.lpa_px(0.0), top: @core.lpa_px(0.0), bottom: @core.lpa_px(0.0) }, border: { left: @core.lp_px(0.0), right: @core.lp_px(0.0), top: @core.lp_px(1.0), bottom: @core.lp_px(0.0) } }",
  )
}

///|
test "a spread base keeps the sides and axes that are not overridden" {
  inspect(
    st("{ ...card(), paddingTop: 16 }"),
    content="(fn(__base : @core.Style) { { ..__base, padding: { ..(__base.padding), top: @core.lp_px(16.0) } } })(card())",
  )
  inspect(
    st("{ ...card(), marginX: 4, borderBottomWidth: 1, top: 2, rowGap: 3 }"),
    content=(
      #|(fn(__base : @core.Style) { { ..__base, margin: { ..(__base.margin), right: @core.lpa_px(4.0), left: @core.lpa_px(4.0) }, inset: { ..(__base.inset), top: @core.lpa_px(2.0) }, border: { ..(__base.border), bottom: @core.lp_px(1.0) }, gap: { ..(__base.gap), height: @core.lp_px(3.0) } } })(card())
    ),
  )
  inspect(
    st("{ ...card(), overflowY: 'scroll' }"),
    content="(fn(__base : @core.Style) { { ..__base, overflow: { x: __base.overflow.x, y: @core.Overflow::Scroll } } })(card())",
  )
  // all four sides given: nothing to keep from the base
  inspect(
    st("{ ...card(), padding: 4 }"),
    content="{ ..card(), padding: @core.edges_all(4.0) }",
  )
  // a reactive override rebuilds the same partial update in the binding
  inspect(
    st("{ ...card(), paddingTop: w() }"),
    content=(
      #|(fn(__base : @core.Style) { { ..__base, padding: { ..(__base.padding), top: @core.lp_px(w.get()) } } })(card()) | static: card()
    ),
  )
}

///|
test "a scroll container keeps vertical scrolling when only overflowX is set" {
  fn st_scroll(text : String) -> String {
    let src = Src::new("t.tsx", text)
    let g = Gen::new(src, Map([]))
    let toks = Lexer::new(src, 0).lex_stmt() catch {
      Fail(d) => return d.to_string()
    }
    g.lower_style(toks, scroll=true).render(true)
  }

  inspect(
    st_scroll("{ overflowX: 'hidden' }"),
    content="{ ..@core.Style::new(), overflow: { x: @core.Overflow::Hidden, y: @core.Overflow::Scroll } }",
  )
  // an explicit vertical value wins
  inspect(
    st_scroll("{ overflowX: 'hidden', overflowY: 'hidden' }"),
    content="{ ..@core.Style::new(), overflow: { x: @core.Overflow::Hidden, y: @core.Overflow::Hidden } }",
  )
  inspect(
    st_scroll("{ ...card(), overflowX: 'hidden' }"),
    content="(fn(__base : @core.Style) { { ..__base, overflow: { x: @core.Overflow::Hidden, y: if __base.overflow.y == @core.Overflow::Visible { @core.Overflow::Scroll } else { __base.overflow.y } } } })(card())",
  )
  // other containers keep the CSS default of a visible vertical axis
  inspect(
    st("{ overflowX: 'hidden' }"),
    content="{ ..@core.Style::new(), overflow: { x: @core.Overflow::Hidden, y: @core.Overflow::Visible } }",
  )
}
