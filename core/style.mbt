///|
/// Re-exported CSS layout types from `@taffy` so applications only need to
/// import `@core`.
pub using @taffy {
  type AlignContent,
  type AlignContentKeyword,
  type AlignItems,
  type AlignItemsKeyword,
  type AlignSelf,
  type AlignmentSafety,
  type BoxSizing,
  type Contain,
  type Dimension,
  type Direction,
  type Display,
  type FlexDirection,
  type FlexWrap,
  type GridAutoFlow,
  type GridPlacement,
  type GridTemplateArea,
  type GridTemplateAreas,
  type GridTemplateComponent,
  type GridTemplateRepetition,
  type JustifyContent,
  type JustifyItems,
  type JustifySelf,
  type LengthPercentage,
  type LengthPercentageAuto,
  type Line,
  type MaxTrackSizingFunction,
  type MinTrackSizingFunction,
  type Overflow,
  type Point,
  type Position,
  type Rect,
  type RepetitionCount,
  type Size,
  type TextAlign,
  type TrackSizingFunction,
}

///|
/// Fixed length `Dimension` in logical pixels.
pub fn px(v : Double) -> Dimension {
  Dimension::Length(v)
}

///|
/// Percentage `Dimension` as a fraction (`0.5` = 50%).
pub fn pct(fraction : Double) -> Dimension {
  Dimension::Percent(fraction)
}

///|
/// Auto `Dimension`.
pub fn dim_auto() -> Dimension {
  Dimension::Auto
}

///|
/// Fixed length `LengthPercentage` in logical pixels.
pub fn lp_px(v : Double) -> LengthPercentage {
  LengthPercentage::Length(v)
}

///|
/// Percentage `LengthPercentage` as a fraction (`0.5` = 50%).
pub fn lp_pct(fraction : Double) -> LengthPercentage {
  LengthPercentage::Percent(fraction)
}

///|
/// Fixed length `LengthPercentageAuto` in logical pixels.
pub fn lpa_px(v : Double) -> LengthPercentageAuto {
  LengthPercentageAuto::Length(v)
}

///|
/// Percentage `LengthPercentageAuto` as a fraction (`0.5` = 50%).
pub fn lpa_pct(fraction : Double) -> LengthPercentageAuto {
  LengthPercentageAuto::Percent(fraction)
}

///|
/// Auto `LengthPercentageAuto`.
pub fn lpa_auto() -> LengthPercentageAuto {
  LengthPercentageAuto::Auto
}

///|
/// Zero padding / border edges.
pub fn edges_zero() -> Rect[LengthPercentage] {
  {
    left: Length(0.0),
    right: Length(0.0),
    top: Length(0.0),
    bottom: Length(0.0),
  }
}

///|
/// Uniform padding / border edges in logical pixels.
pub fn edges_all(v : Double) -> Rect[LengthPercentage] {
  let lp = LengthPercentage::Length(v)
  { left: lp, right: lp, top: lp, bottom: lp, }
}

///|
/// Horizontal (`x`) and vertical (`y`) padding / border edges in logical pixels.
pub fn edges_xy(x : Double, y : Double) -> Rect[LengthPercentage] {
  let lx = LengthPercentage::Length(x)
  let ly = LengthPercentage::Length(y)
  { left: lx, right: lx, top: ly, bottom: ly, }
}

///|
/// Per-side padding / border edges in logical pixels.
pub fn edges(
  top~ : Double = 0.0,
  right~ : Double = 0.0,
  bottom~ : Double = 0.0,
  left~ : Double = 0.0,
) -> Rect[LengthPercentage] {
  {
    left: Length(left),
    right: Length(right),
    top: Length(top),
    bottom: Length(bottom),
  }
}

///|
/// Zero margin / inset edges.
pub fn margin_zero() -> Rect[LengthPercentageAuto] {
  {
    left: Length(0.0),
    right: Length(0.0),
    top: Length(0.0),
    bottom: Length(0.0),
  }
}

///|
/// Uniform margin in logical pixels.
pub fn margin_all(v : Double) -> Rect[LengthPercentageAuto] {
  let lpa = LengthPercentageAuto::Length(v)
  { left: lpa, right: lpa, top: lpa, bottom: lpa, }
}

///|
/// Horizontal (`x`) and vertical (`y`) margin in logical pixels.
pub fn margin_xy(x : Double, y : Double) -> Rect[LengthPercentageAuto] {
  let lx = LengthPercentageAuto::Length(x)
  let ly = LengthPercentageAuto::Length(y)
  { left: lx, right: lx, top: ly, bottom: ly, }
}

///|
/// Per-side margin in logical pixels.
pub fn margin_sides(
  top~ : Double = 0.0,
  right~ : Double = 0.0,
  bottom~ : Double = 0.0,
  left~ : Double = 0.0,
) -> Rect[LengthPercentageAuto] {
  {
    left: Length(left),
    right: Length(right),
    top: Length(top),
    bottom: Length(bottom),
  }
}

///|
/// Auto inset edges (default for `Style.inset`).
pub fn inset_auto() -> Rect[LengthPercentageAuto] {
  { left: Auto, right: Auto, top: Auto, bottom: Auto, }
}

///|
/// Zero gap between children / grid tracks.
pub fn gap_zero() -> Size[LengthPercentage] {
  { width: Length(0.0), height: Length(0.0), }
}

///|
/// Uniform column and row gap in logical pixels.
pub fn gap_all(v : Double) -> Size[LengthPercentage] {
  let lp = LengthPercentage::Length(v)
  { width: lp, height: lp, }
}

///|
/// Separate horizontal (`column`) and vertical (`row`) gaps in logical pixels.
pub fn gap_xy(column : Double, row : Double) -> Size[LengthPercentage] {
  { width: Length(column), height: Length(row), }
}

///|
/// Single fixed-length CSS Grid track (`Npx`).
pub fn track_px(v : Double) -> GridTemplateComponent {
  GridTemplateComponent::Single(TrackSizingFunction::length(v))
}

///|
/// Single flexible CSS Grid track (`Nfr`).
pub fn track_fr(v : Double) -> GridTemplateComponent {
  GridTemplateComponent::Single(TrackSizingFunction::fr(v))
}

///|
/// Single percentage CSS Grid track (`0.5` = 50%).
pub fn track_pct(fraction : Double) -> GridTemplateComponent {
  GridTemplateComponent::Single(TrackSizingFunction::percent(fraction))
}

///|
/// Single `auto` CSS Grid track.
pub fn track_auto() -> GridTemplateComponent {
  GridTemplateComponent::Single(TrackSizingFunction::auto())
}

///|
/// Single `minmax(min, max)` CSS Grid track.
pub fn track_minmax(
  min : MinTrackSizingFunction,
  max : MaxTrackSizingFunction,
) -> GridTemplateComponent {
  GridTemplateComponent::Single(TrackSizingFunction::new(min, max))
}

///|
/// Repeated CSS Grid tracks (`repeat(count, tracks)`).
pub fn track_repeat(
  count : RepetitionCount,
  tracks : Array[TrackSizingFunction],
  line_names~ : Array[Array[String]] = [],
) -> GridTemplateComponent {
  GridTemplateComponent::Repeat({ count, tracks, line_names, })
}

///|
/// Grid placement starting at a 1-based line (end auto).
pub fn grid_line(line : Int32) -> Line[GridPlacement] {
  { start: GridPlacement::Line(line), end: Auto, }
}

///|
/// Grid placement spanning `count` tracks (auto start).
pub fn grid_span(count : Int32) -> Line[GridPlacement] {
  { start: Auto, end: GridPlacement::Span(count), }
}

///|
/// Grid placement from `start` line to `end` line (1-based).
pub fn grid_range(start : Int32, end : Int32) -> Line[GridPlacement] {
  { start: GridPlacement::Line(start), end: GridPlacement::Line(end), }
}

///|
/// CSS layout properties of an element, backed by the pure MoonBit `taffy`
/// engine (Block, Flexbox, CSS Grid, out-of-flow positioning, margins, borders,
/// padding, gaps, percentages, aspect ratio, and scroll overflow).
///
/// Layout properties are used by `core.layout` only: a host never sees them, it
/// receives placed `Frame`s. The `visual` part (colours, font, radius, opacity)
/// is the one thing of a style that reaches the host, as `SetVisualStyle`. When `flex_direction` is `None`, `row` defaults to `Row`
/// and `column` / `scroll` default to `Column`.
#derive(Eq, Debug)
pub(all) struct Style {
  display : Display
  direction : Direction
  box_sizing : BoxSizing
  overflow : Point[Overflow]
  scrollbar_width : Double
  contain : Contain
  position : Position
  inset : Rect[LengthPercentageAuto]
  width : Dimension
  height : Dimension
  min_width : LengthPercentageAuto
  min_height : LengthPercentageAuto
  max_width : LengthPercentageAuto
  max_height : LengthPercentageAuto
  aspect_ratio : Double?
  margin : Rect[LengthPercentageAuto]
  padding : Rect[LengthPercentage]
  border : Rect[LengthPercentage]
  gap : Size[LengthPercentage]
  align_items : AlignItems
  align_self : AlignSelf?
  justify_items : JustifyItems
  justify_self : JustifySelf?
  align_content : AlignContent
  justify_content : JustifyContent
  text_align : TextAlign
  flex_direction : FlexDirection?
  flex_wrap : FlexWrap
  flex_grow : Double
  flex_shrink : Double
  flex_basis : Dimension
  grid_template_rows : Array[GridTemplateComponent]
  grid_template_columns : Array[GridTemplateComponent]
  grid_auto_rows : Array[TrackSizingFunction]
  grid_auto_columns : Array[TrackSizingFunction]
  grid_auto_flow : GridAutoFlow
  grid_template_areas : GridTemplateAreas?
  grid_template_column_names : Array[Array[String]]
  grid_template_row_names : Array[Array[String]]
  grid_row : Line[GridPlacement]
  grid_column : Line[GridPlacement]
  /// Non-layout appearance (colours, font, radius, opacity); see `VisualStyle`.
  visual : VisualStyle
}

///|
let empty_grid_components : Array[GridTemplateComponent] = []

///|
let empty_auto_tracks : Array[TrackSizingFunction] = []

///|
let empty_line_names : Array[Array[String]] = []

///|
let default_edges_zero : Rect[LengthPercentage] = {
  left: Length(0.0),
  right: Length(0.0),
  top: Length(0.0),
  bottom: Length(0.0),
}

///|
let default_margin_zero : Rect[LengthPercentageAuto] = {
  left: Length(0.0),
  right: Length(0.0),
  top: Length(0.0),
  bottom: Length(0.0),
}

///|
let default_inset_auto : Rect[LengthPercentageAuto] = {
  left: Auto,
  right: Auto,
  top: Auto,
  bottom: Auto,
}

///|
let default_gap_zero : Size[LengthPercentage] = {
  width: Length(0.0),
  height: Length(0.0),
}

///|
let default_style : Style = {
  display: Flex,
  direction: Ltr,
  box_sizing: BorderBox,
  overflow: { x: Visible, y: Visible, },
  scrollbar_width: 0.0,
  contain: Contain::none(),
  position: Static,
  inset: default_inset_auto,
  width: Auto,
  height: Auto,
  min_width: Auto,
  min_height: Auto,
  max_width: Auto,
  max_height: Auto,
  aspect_ratio: None,
  margin: default_margin_zero,
  padding: default_edges_zero,
  border: default_edges_zero,
  gap: default_gap_zero,
  align_items: AlignItems::normal(),
  align_self: None,
  justify_items: AlignItems::normal(),
  justify_self: None,
  align_content: AlignContent::normal(),
  justify_content: AlignContent::normal(),
  text_align: Auto,
  flex_direction: None,
  flex_wrap: NoWrap,
  flex_grow: 0.0,
  flex_shrink: 1.0,
  flex_basis: Auto,
  grid_template_rows: empty_grid_components,
  grid_template_columns: empty_grid_components,
  grid_auto_rows: empty_auto_tracks,
  grid_auto_columns: empty_auto_tracks,
  grid_auto_flow: Row,
  grid_template_areas: None,
  grid_template_column_names: empty_line_names,
  grid_template_row_names: empty_line_names,
  grid_row: { start: Auto, end: Auto, },
  grid_column: { start: Auto, end: Auto, },
  visual: default_visual,
}

///|
let flex_one_style : Style = { ..default_style, flex_grow: 1.0, }

///|
let default_taffy_style : @taffy.Style = @taffy.Style::default()

///|
/// Default CSS layout style (`display: Flex`, `flex_shrink: 1.0`,
/// `align_items: Normal`, auto dimensions, zero padding/margin/border/gap).
pub fn Style::new() -> Style {
  default_style
}

///|
/// A fixed height in logical pixels (the usual main-axis size in a column).
pub fn Style::tall(height : Int32) -> Style {
  { ..default_style, height: Length(height.to_double()), }
}

///|
/// A fixed width in logical pixels.
pub fn Style::wide(width : Int32) -> Style {
  { ..default_style, width: Length(width.to_double()), }
}

///|
/// Take a share of the free space, like CSS `flex-grow`.
pub fn Style::flex(grow : Int32) -> Style {
  if grow == 1 {
    flex_one_style
  } else {
    { ..default_style, flex_grow: grow.to_double(), }
  }
}

///|
/// A CSS Grid container style with the given column tracks (and optional row
/// tracks and gap).
pub fn Style::grid(
  columns : Array[GridTemplateComponent],
  rows~ : Array[GridTemplateComponent] = [],
  gap~ : Size[LengthPercentage] = gap_zero(),
) -> Style {
  {
    ..Style::new(),
    display: Grid,
    grid_template_columns: columns,
    grid_template_rows: rows,
    gap,
  }
}

///|
fn Style::to_taffy(
  self : Style,
  kind : String,
  in_scroll : Bool,
  root_viewport : (Int32, Int32)?,
) -> @taffy.Style {
  let flex_direction : FlexDirection = match self.flex_direction {
    Some(dir) => dir
    None => if kind == kind_row { Row } else { Column }
  }
  let overflow : Point[Overflow] = if kind == kind_scroll &&
    self.overflow.x == Visible &&
    self.overflow.y == Visible {
    { x: Visible, y: Scroll, }
  } else {
    self.overflow
  }
  let flex_basis : Dimension = if kind == kind_scroll &&
    self.flex_grow > 0.0 &&
    self.flex_basis == Auto {
    // Like CSS `flex: 1`: a growing scroll container starts at 0 so it takes
    // the remaining space instead of squeezing its siblings.
    Length(0.0)
  } else {
    self.flex_basis
  }
  let flex_shrink : Double = if in_scroll { 0.0 } else { self.flex_shrink }
  let size : Size[Dimension] = match root_viewport {
    Some((w, h)) =>
      { width: Length(w.to_double()), height: Length(h.to_double()), }
    None => { width: self.width, height: self.height, }
  }
  let min_size : Size[LengthPercentageAuto] = match root_viewport {
    Some(_) => { width: Auto, height: Auto, }
    None => { width: self.min_width, height: self.min_height, }
  }
  let max_size : Size[LengthPercentageAuto] = match root_viewport {
    Some(_) => { width: Auto, height: Auto, }
    None => { width: self.max_width, height: self.max_height, }
  }
  {
    ..default_taffy_style,
    display: self.display,
    direction: self.direction,
    box_sizing: self.box_sizing,
    overflow,
    scrollbar_width: self.scrollbar_width,
    contain: self.contain,
    position: self.position,
    inset: self.inset,
    size,
    min_size,
    max_size,
    aspect_ratio: self.aspect_ratio,
    margin: self.margin,
    padding: self.padding,
    border: self.border,
    gap: self.gap,
    align_items: self.align_items,
    align_self: self.align_self,
    justify_items: self.justify_items,
    justify_self: self.justify_self,
    align_content: self.align_content,
    justify_content: self.justify_content,
    text_align: self.text_align,
    flex_direction,
    flex_wrap: self.flex_wrap,
    flex_grow: self.flex_grow,
    flex_shrink,
    flex_basis,
    grid_template_rows: self.grid_template_rows,
    grid_template_columns: self.grid_template_columns,
    grid_auto_rows: self.grid_auto_rows,
    grid_auto_columns: self.grid_auto_columns,
    grid_auto_flow: self.grid_auto_flow,
    grid_template_areas: self.grid_template_areas,
    grid_template_column_names: self.grid_template_column_names,
    grid_template_row_names: self.grid_template_row_names,
    grid_row: self.grid_row,
    grid_column: self.grid_column,
  }
}
