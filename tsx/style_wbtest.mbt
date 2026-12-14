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
    content="{ ..@core.Style::new(), display: @core.Display::Flex, flex_direction: Some(@core.FlexDirection::Column), flex_wrap: @core.FlexWrap::Wrap, flex_grow: 2.0, flex_shrink: 0.0, flex_basis: @core.pct(25.0) }",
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
    content="{ ..@core.Style::new(), width: @core.px(120.0), height: @core.pct(50.0), min_width: @core.lpa_px(10.0), max_width: @core.lpa_auto(), min_height: @core.lpa_px(5.0), max_height: @core.lpa_pct(100.0) }",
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
    content="{ ..@core.Style::new(), padding: { left: @core.lp_px(6.0), right: @core.lp_px(6.0), top: @core.lp_pct(10.0), bottom: @core.lp_pct(10.0) } }",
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
    content="{ ..@core.Style::new(), position: @core.Position::Absolute, inset: { left: @core.lpa_pct(10.0), right: @core.lpa_px(0.0), top: @core.lpa_px(4.0), bottom: @core.lpa_auto() } }",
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
    content="{ ..@core.Style::new(), display: @core.Display::Grid, grid_template_columns: [@core.track_fr(1.0), @core.track_fr(2.0), @core.track_px(100.0), @core.track_pct(25.0), @core.track_auto()], grid_template_rows: [@core.GridTemplateComponent::Single(@core.TrackSizingFunction::new(@core.MinTrackSizingFunction::Length(10.0), @core.MaxTrackSizingFunction::Fr(1.0))), @core.GridTemplateComponent::Single(@core.TrackSizingFunction::min_content())] }",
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
    content="{ ..@core.Style::new(), box_sizing: @core.BoxSizing::ContentBox, direction: @core.Direction::Rtl, text_align: @core.TextAlign::LegacyCenter }",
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
    content="{ ..@core.Style::new(), min_width: if on.get() { @core.lpa_px(100.0) } else { @core.lpa_pct(50.0) } } | static: @core.Style::new()",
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
