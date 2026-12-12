// Style types ported from Taffy (MIT License).

///|
/// A length or percentage (cannot be auto).
#derive(Eq, Debug)
pub(all) enum LengthPercentage {
  Length(Double)
  Percent(Double)
}

///|
pub fn LengthPercentage::zero() -> LengthPercentage {
  Length(0.0)
}

///|
pub fn LengthPercentage::length(v : Double) -> LengthPercentage {
  Length(v)
}

///|
pub fn LengthPercentage::percent(v : Double) -> LengthPercentage {
  Percent(v)
}

///|
pub fn LengthPercentage::to_auto(
  self : LengthPercentage,
) -> LengthPercentageAuto {
  match self {
    Length(v) => LengthPercentageAuto::Length(v)
    Percent(v) => LengthPercentageAuto::Percent(v)
  }
}

///|
/// A length, percentage, or auto.
#derive(Eq, Debug)
pub(all) enum LengthPercentageAuto {
  Length(Double)
  Percent(Double)
  Auto
}

///|
pub fn LengthPercentageAuto::zero() -> LengthPercentageAuto {
  Length(0.0)
}

///|
pub fn LengthPercentageAuto::length(v : Double) -> LengthPercentageAuto {
  Length(v)
}

///|
pub fn LengthPercentageAuto::percent(v : Double) -> LengthPercentageAuto {
  Percent(v)
}

///|
pub fn LengthPercentageAuto::auto() -> LengthPercentageAuto {
  Auto
}

///|
pub fn LengthPercentageAuto::is_auto(self : LengthPercentageAuto) -> Bool {
  match self {
    Auto => true
    _ => false
  }
}

///|
/// A dimension value (used for width, height, flex-basis).
#derive(Eq, Debug)
pub(all) enum Dimension {
  Length(Double)
  Percent(Double)
  Auto
  Content
  MinContent
  MaxContent
  FitContentPx(Double)
  FitContentPercent(Double)
  FitContentKeyword
  Stretch
}

///|
pub fn Dimension::zero() -> Dimension {
  Length(0.0)
}

///|
pub fn Dimension::length(v : Double) -> Dimension {
  Length(v)
}

///|
pub fn Dimension::percent(v : Double) -> Dimension {
  Percent(v)
}

///|
pub fn Dimension::auto() -> Dimension {
  Auto
}

///|
pub fn Dimension::is_auto(self : Dimension) -> Bool {
  match self {
    Auto => true
    _ => false
  }
}

///|
pub fn Dimension::is_content(self : Dimension) -> Bool {
  match self {
    Content => true
    _ => false
  }
}

///|
pub fn Dimension::is_stretch(self : Dimension) -> Bool {
  match self {
    Stretch => true
    _ => false
  }
}

///|
pub fn Dimension::is_sizing_keyword(self : Dimension) -> Bool {
  match self {
    MinContent
    | MaxContent
    | FitContentPx(_)
    | FitContentPercent(_)
    | FitContentKeyword
    | Stretch => true
    _ => false
  }
}

///|
pub fn Dimension::uses_percentage(self : Dimension) -> Bool {
  match self {
    Percent(_) | FitContentPercent(_) => true
    _ => false
  }
}

///|
/// Space available for laying out a node in a single axis.
#derive(Eq, Debug)
pub(all) enum AvailableSpace {
  Definite(Double)
  MinContent
  MaxContent
}

///|
pub fn AvailableSpace::is_definite(self : AvailableSpace) -> Bool {
  match self {
    Definite(_) => true
    _ => false
  }
}

///|
pub fn AvailableSpace::into_option(self : AvailableSpace) -> Double? {
  match self {
    Definite(v) => Some(v)
    MinContent | MaxContent => None
  }
}

///|
pub fn AvailableSpace::unwrap_or(
  self : AvailableSpace,
  fallback : Double,
) -> Double {
  match self {
    Definite(v) => v
    MinContent | MaxContent => fallback
  }
}

///|
pub fn AvailableSpace::map_definite_value(
  self : AvailableSpace,
  f : (Double) -> Double,
) -> AvailableSpace {
  match self {
    Definite(v) => Definite(f(v))
    MinContent => MinContent
    MaxContent => MaxContent
  }
}

///|
pub fn AvailableSpace::maybe_set(
  self : AvailableSpace,
  val : Double?,
) -> AvailableSpace {
  match val {
    Some(v) => Definite(v)
    None => self
  }
}

///|
pub fn AvailableSpace::from_option(val : Double?) -> AvailableSpace {
  match val {
    Some(v) => Definite(v)
    None => MaxContent
  }
}

///|
pub fn Size::into_options(self : Size[AvailableSpace]) -> Size[Double?] {
  { width: self.width.into_option(), height: self.height.into_option(), }
}

///|
/// Layout mode of a node.
#derive(Eq, Debug)
pub(all) enum Display {
  Block
  FlowRoot
  Flex
  Grid
  None
}

///|
/// Inline writing direction.
#derive(Eq, Debug)
pub(all) enum Direction {
  Ltr
  Rtl
}

///|
pub fn Direction::is_rtl(self : Direction) -> Bool {
  self == Rtl
}

///|
/// Box sizing model.
#derive(Eq, Debug)
pub(all) enum BoxSizing {
  BorderBox
  ContentBox
}

///|
/// Overflow handling in one axis.
#derive(Eq, Debug)
pub(all) enum Overflow {
  Visible
  Clip
  Hidden
  Scroll
}

///|
pub fn Overflow::is_scroll_container(self : Overflow) -> Bool {
  match self {
    Hidden | Scroll => true
    Visible | Clip => false
  }
}

///|
pub fn Overflow::maybe_into_automatic_min_size(self : Overflow) -> Double? {
  if self.is_scroll_container() {
    Some(0.0)
  } else {
    None
  }
}

///|
/// CSS `position` property.
#derive(Eq, Debug)
pub(all) enum Position {
  Static
  Relative
  Absolute
  Fixed
  Sticky
}

///|
pub fn Position::is_positioned(self : Position) -> Bool {
  match self {
    Static => false
    Relative | Absolute | Fixed | Sticky => true
  }
}

///|
pub fn Position::is_out_of_flow(self : Position) -> Bool {
  match self {
    Absolute | Fixed => true
    Static | Relative | Sticky => false
  }
}

///|
/// Which out-of-flow boxes a containing block claims.
#derive(Eq, Debug)
pub(all) struct ContainingBlockClaims {
  absolute : Bool
  fixed : Bool
}

///|
pub fn ContainingBlockClaims::all() -> ContainingBlockClaims {
  { absolute: true, fixed: true, }
}

///|
pub fn ContainingBlockClaims::for_position(
  self : ContainingBlockClaims,
  pos : Position,
) -> Bool {
  match pos {
    Absolute => self.absolute
    Fixed => self.fixed
    Static | Relative | Sticky => false
  }
}

///|
/// CSS `contain` property flags.
#derive(Eq, Debug)
pub(all) struct Contain {
  size : Bool
  inline_size : Bool
  layout : Bool
  paint : Bool
}

///|
pub fn Contain::none() -> Contain {
  { size: false, inline_size: false, layout: false, paint: false, }
}

///|
pub fn Contain::establishes_independent_formatting_context(
  self : Contain,
) -> Bool {
  self.layout || self.paint
}

///|
pub fn Contain::contains_scrollable_overflow(self : Contain) -> Bool {
  self.layout || self.paint
}

///|
pub fn Contain::establishes_containing_block(self : Contain) -> Bool {
  self.layout || self.paint
}

///|
pub fn Contain::suppresses_baseline(self : Contain) -> Bool {
  self.layout
}

///|
/// Legacy text-align used by block layout for centering/aligning blocks.
#derive(Eq, Debug)
pub(all) enum TextAlign {
  Auto
  LegacyLeft
  LegacyRight
  LegacyCenter
}

///|
/// Position keyword for `align-items`, `align-self`, `justify-items`, `justify-self`.
#derive(Eq, Debug)
pub(all) enum AlignItemsKeyword {
  Normal
  Start
  End
  FlexStart
  FlexEnd
  SelfStart
  SelfEnd
  Center
  Baseline
  Stretch
}

///|
/// Position keyword for `align-content` and `justify-content`.
#derive(Eq, Debug)
pub(all) enum AlignContentKeyword {
  Normal
  Start
  End
  FlexStart
  FlexEnd
  Center
  Stretch
  SpaceBetween
  SpaceEvenly
  SpaceAround
}

///|
pub fn AlignContentKeyword::reversed(
  self : AlignContentKeyword,
) -> AlignContentKeyword {
  match self {
    Start => End
    End => Start
    FlexStart => FlexEnd
    FlexEnd => FlexStart
    Stretch => End
    Normal | Center | SpaceBetween | SpaceEvenly | SpaceAround => self
  }
}

///|
/// Overflow-position safety modifier (`safe` / `unsafe` / default).
#derive(Eq, Debug)
pub(all) enum AlignmentSafety {
  Default
  Unsafe
  Safe
}

///|
/// Alignment value for `align-items`, `align-self`, `justify-items`, `justify-self`.
#derive(Eq, Debug)
pub(all) struct AlignItems {
  keyword : AlignItemsKeyword
  safety : AlignmentSafety
}

///|
pub type AlignSelf = AlignItems

///|
pub type JustifyItems = AlignItems

///|
pub type JustifySelf = AlignItems

///|
pub fn AlignItems::new(
  keyword : AlignItemsKeyword,
  safety~ : AlignmentSafety = Default,
) -> AlignItems {
  { keyword, safety, }
}

///|
pub fn AlignItems::normal() -> AlignItems {
  { keyword: Normal, safety: Default, }
}

///|
pub fn AlignItems::start() -> AlignItems {
  { keyword: Start, safety: Default, }
}

///|
pub fn AlignItems::end() -> AlignItems {
  { keyword: End, safety: Default, }
}

///|
pub fn AlignItems::flex_start() -> AlignItems {
  { keyword: FlexStart, safety: Default, }
}

///|
pub fn AlignItems::flex_end() -> AlignItems {
  { keyword: FlexEnd, safety: Default, }
}

///|
pub fn AlignItems::self_start() -> AlignItems {
  { keyword: SelfStart, safety: Default, }
}

///|
pub fn AlignItems::self_end() -> AlignItems {
  { keyword: SelfEnd, safety: Default, }
}

///|
pub fn AlignItems::center() -> AlignItems {
  { keyword: Center, safety: Default, }
}

///|
pub fn AlignItems::baseline() -> AlignItems {
  { keyword: Baseline, safety: Default, }
}

///|
pub fn AlignItems::stretch() -> AlignItems {
  { keyword: Stretch, safety: Default, }
}

///|
pub fn AlignItems::safe_start() -> AlignItems {
  { keyword: Start, safety: Safe, }
}

///|
pub fn AlignItems::safe_end() -> AlignItems {
  { keyword: End, safety: Safe, }
}

///|
pub fn AlignItems::safe_flex_start() -> AlignItems {
  { keyword: FlexStart, safety: Safe, }
}

///|
pub fn AlignItems::safe_flex_end() -> AlignItems {
  { keyword: FlexEnd, safety: Safe, }
}

///|
pub fn AlignItems::safe_center() -> AlignItems {
  { keyword: Center, safety: Safe, }
}

///|
pub fn AlignItems::is_safe(self : AlignItems) -> Bool {
  self.safety == Safe
}

///|
pub fn AlignItems::with_safety(
  self : AlignItems,
  safety : AlignmentSafety,
) -> AlignItems {
  { keyword: self.keyword, safety, }
}

///|
pub fn AlignItems::is_stretch_or_normal(self : AlignItems) -> Bool {
  match self.keyword {
    Stretch | Normal => true
    _ => false
  }
}

///|
pub fn AlignItems::resolve_self_relative(
  self : AlignItems,
  item_direction : Direction,
  container_direction : Direction,
  axis_is_inline : Bool,
) -> AlignItems {
  let flip = axis_is_inline && item_direction != container_direction
  let keyword : AlignItemsKeyword = match self.keyword {
    SelfStart => if flip { End } else { Start }
    SelfEnd => if flip { Start } else { End }
    other => other
  }
  { keyword, safety: self.safety, }
}

///|
/// Alignment value for `align-content` and `justify-content`.
#derive(Eq, Debug)
pub(all) struct AlignContent {
  keyword : AlignContentKeyword
  safety : AlignmentSafety
}

///|
pub type JustifyContent = AlignContent

///|
pub fn AlignContent::new(
  keyword : AlignContentKeyword,
  safety~ : AlignmentSafety = Default,
) -> AlignContent {
  { keyword, safety, }
}

///|
pub fn AlignContent::normal() -> AlignContent {
  { keyword: Normal, safety: Default, }
}

///|
pub fn AlignContent::start() -> AlignContent {
  { keyword: Start, safety: Default, }
}

///|
pub fn AlignContent::end() -> AlignContent {
  { keyword: End, safety: Default, }
}

///|
pub fn AlignContent::flex_start() -> AlignContent {
  { keyword: FlexStart, safety: Default, }
}

///|
pub fn AlignContent::flex_end() -> AlignContent {
  { keyword: FlexEnd, safety: Default, }
}

///|
pub fn AlignContent::center() -> AlignContent {
  { keyword: Center, safety: Default, }
}

///|
pub fn AlignContent::stretch() -> AlignContent {
  { keyword: Stretch, safety: Default, }
}

///|
pub fn AlignContent::space_between() -> AlignContent {
  { keyword: SpaceBetween, safety: Default, }
}

///|
pub fn AlignContent::space_evenly() -> AlignContent {
  { keyword: SpaceEvenly, safety: Default, }
}

///|
pub fn AlignContent::space_around() -> AlignContent {
  { keyword: SpaceAround, safety: Default, }
}

///|
pub fn AlignContent::with_safety(
  self : AlignContent,
  safety : AlignmentSafety,
) -> AlignContent {
  { keyword: self.keyword, safety, }
}

///|
pub fn AlignContent::reversed(self : AlignContent) -> AlignContent {
  { keyword: self.keyword.reversed(), safety: self.safety, }
}

///|
/// Flexbox main axis direction.
#derive(Eq, Debug)
pub(all) enum FlexDirection {
  Row
  Column
  RowReverse
  ColumnReverse
}

///|
pub fn FlexDirection::is_row(self : FlexDirection) -> Bool {
  match self {
    Row | RowReverse => true
    Column | ColumnReverse => false
  }
}

///|
pub fn FlexDirection::is_column(self : FlexDirection) -> Bool {
  match self {
    Column | ColumnReverse => true
    Row | RowReverse => false
  }
}

///|
pub fn FlexDirection::is_reverse(self : FlexDirection) -> Bool {
  match self {
    RowReverse | ColumnReverse => true
    Row | Column => false
  }
}

///|
pub fn FlexDirection::main_axis(self : FlexDirection) -> AbsoluteAxis {
  if self.is_row() {
    Horizontal
  } else {
    Vertical
  }
}

///|
pub fn FlexDirection::cross_axis(self : FlexDirection) -> AbsoluteAxis {
  if self.is_row() {
    Vertical
  } else {
    Horizontal
  }
}

///|
pub fn FlexDirection::main_axis_is_requested_axis(
  self : FlexDirection,
  axis : RequestedAxis,
) -> Bool {
  match (self.is_row(), axis) {
    (true, Horizontal) | (false, Vertical) => true
    _ => false
  }
}

///|
/// Flexbox wrapping behavior.
#derive(Eq, Debug)
pub(all) enum FlexWrap {
  NoWrap
  Wrap
  WrapReverse
  Balance
  BalanceReverse
}

///|
pub fn FlexWrap::is_multi_line(self : FlexWrap) -> Bool {
  self != NoWrap
}

///|
pub fn FlexWrap::is_reverse(self : FlexWrap) -> Bool {
  match self {
    WrapReverse | BalanceReverse => true
    NoWrap | Wrap | Balance => false
  }
}

///|
pub fn FlexWrap::is_balance(self : FlexWrap) -> Bool {
  match self {
    Balance | BalanceReverse => true
    NoWrap | Wrap | WrapReverse => false
  }
}

///|
/// Full layout style for a node.
#derive(Eq, Debug)
pub(all) struct Style {
  display : Display
  direction : Direction
  item_is_table : Bool
  item_is_replaced : Bool
  item_is_compressible_replaced : Bool
  box_sizing : BoxSizing
  overflow : Point[Overflow]
  scrollbar_width : Double
  contain : Contain
  position : Position
  inset : Rect[LengthPercentageAuto]
  size : Size[Dimension]
  min_size : Size[LengthPercentageAuto]
  max_size : Size[LengthPercentageAuto]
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
  flex_direction : FlexDirection
  flex_wrap : FlexWrap
  flex_line_count : Int32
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
}

///|
pub fn Style::default() -> Style {
  {
    display: Flex,
    direction: Ltr,
    item_is_table: false,
    item_is_replaced: false,
    item_is_compressible_replaced: false,
    box_sizing: BorderBox,
    overflow: { x: Visible, y: Visible, },
    scrollbar_width: 0.0,
    contain: Contain::none(),
    position: Static,
    inset: { left: Auto, right: Auto, top: Auto, bottom: Auto, },
    size: { width: Auto, height: Auto, },
    min_size: { width: Auto, height: Auto, },
    max_size: { width: Auto, height: Auto, },
    aspect_ratio: None,
    margin: {
      left: Length(0.0),
      right: Length(0.0),
      top: Length(0.0),
      bottom: Length(0.0),
    },
    padding: {
      left: Length(0.0),
      right: Length(0.0),
      top: Length(0.0),
      bottom: Length(0.0),
    },
    border: {
      left: Length(0.0),
      right: Length(0.0),
      top: Length(0.0),
      bottom: Length(0.0),
    },
    gap: { width: Length(0.0), height: Length(0.0), },
    align_items: AlignItems::normal(),
    align_self: None,
    justify_items: AlignItems::normal(),
    justify_self: None,
    align_content: AlignContent::normal(),
    justify_content: AlignContent::normal(),
    text_align: Auto,
    flex_direction: Row,
    flex_wrap: NoWrap,
    flex_line_count: 1,
    flex_grow: 0.0,
    flex_shrink: 1.0,
    flex_basis: Auto,
    grid_template_rows: [],
    grid_template_columns: [],
    grid_auto_rows: [],
    grid_auto_columns: [],
    grid_auto_flow: Row,
    grid_template_areas: None,
    grid_template_column_names: [],
    grid_template_row_names: [],
    grid_row: { start: Auto, end: Auto, },
    grid_column: { start: Auto, end: Auto, },
  }
}

///|
pub fn Style::is_block(self : Style) -> Bool {
  self.display == Block
}

///|
pub fn Style::is_compressible_replaced(self : Style) -> Bool {
  self.item_is_replaced || self.item_is_compressible_replaced
}

///|
pub fn Style::is_containing_block(self : Style) -> ContainingBlockClaims {
  let fixed = self.contain.establishes_containing_block()
  { absolute: self.position.is_positioned() || fixed, fixed, }
}
