// Layout input/output types ported from Taffy (MIT License).

///|
/// An opaque node handle inside a `TaffyTree`.
#derive(Eq, Debug, Hash)
pub(all) struct NodeId {
  id : Int32
}

///|
pub fn NodeId::new(id : Int32) -> NodeId {
  { id, }
}

///|
/// Whether we are performing full layout, measuring size only, or hiding a node.
#derive(Eq, Debug)
pub(all) enum RunMode {
  PerformLayout
  ComputeSize
  PerformHiddenLayout
}

///|
/// Whether inherent size styles should be applied during sizing.
#derive(Eq, Debug)
pub(all) enum SizingMode {
  ContentSize
  InherentSize
}

///|
/// Which axis (or axes) a layout call is asked to compute.
#derive(Eq, Debug)
pub(all) enum RequestedAxis {
  Horizontal
  Vertical
  Both
}

///|
pub fn RequestedAxis::transpose(self : RequestedAxis) -> RequestedAxis {
  match self {
    Horizontal => Vertical
    Vertical => Horizontal
    Both => Both
  }
}

///|
pub fn RequestedAxis::from_abs(axis : AbsoluteAxis) -> RequestedAxis {
  match axis {
    Horizontal => Horizontal
    Vertical => Vertical
  }
}

///|
/// Collapsible vertical margins tracked during block layout.
#derive(Eq, Debug)
pub(all) struct CollapsibleMarginSet {
  mut positive : Double
  mut negative : Double
}

///|
pub fn CollapsibleMarginSet::zero() -> CollapsibleMarginSet {
  { positive: 0.0, negative: 0.0, }
}

///|
pub fn CollapsibleMarginSet::from_margin(
  margin : Double,
) -> CollapsibleMarginSet {
  if margin >= 0.0 {
    { positive: margin, negative: 0.0, }
  } else {
    { positive: 0.0, negative: margin, }
  }
}

///|
pub fn CollapsibleMarginSet::collapse_with_margin(
  self : CollapsibleMarginSet,
  margin : Double,
) -> CollapsibleMarginSet {
  if margin >= 0.0 {
    { positive: fmax(self.positive, margin), negative: self.negative, }
  } else {
    { positive: self.positive, negative: fmin(self.negative, margin), }
  }
}

///|
pub fn CollapsibleMarginSet::collapse_with_set(
  self : CollapsibleMarginSet,
  other : CollapsibleMarginSet,
) -> CollapsibleMarginSet {
  {
    positive: fmax(self.positive, other.positive),
    negative: fmin(self.negative, other.negative),
  }
}

///|
pub fn CollapsibleMarginSet::resolve(self : CollapsibleMarginSet) -> Double {
  self.positive + self.negative
}

///|
/// First and last horizontal baselines relative to the node's top border edge.
#derive(Eq, Debug)
pub(all) struct Baselines {
  first : Double?
  last : Double?
}

///|
pub fn Baselines::none() -> Baselines {
  { first: None, last: None, }
}

///|
pub fn Baselines::from_first(first : Double?) -> Baselines {
  { first, last: None, }
}

///|
/// Scrollable overflow rectangle and physical scroll origin directions.
#derive(Eq, Debug)
pub(all) struct ScrollableOverflow {
  rect : Rect[Double]
  reversed : Point[Bool]
}

///|
pub fn ScrollableOverflow::zero() -> ScrollableOverflow {
  { rect: Rect::zero(), reversed: { x: false, y: false, }, }
}

///|
pub fn ScrollableOverflow::new(
  rect : Rect[Double],
  reversed : Point[Bool],
) -> ScrollableOverflow {
  { rect, reversed, }
}

///|
pub fn ScrollableOverflow::transpose(
  self : ScrollableOverflow,
) -> ScrollableOverflow {
  { rect: self.rect.transpose(), reversed: self.reversed.transpose(), }
}

///|
/// Physical edge to which an out-of-flow box is statically aligned.
#derive(Eq, Debug)
pub(all) enum AxisStaticEdge {
  Start
  End
  Center
}

///|
/// Static alignment within a static-position area in one axis.
#derive(Eq, Debug)
pub(all) struct AxisStaticAlign {
  keyword : AxisStaticEdge
  safety : AlignmentSafety
  fallback : AxisStaticEdge
}

///|
pub fn AxisStaticAlign::from_keyword(edge : AxisStaticEdge) -> AxisStaticAlign {
  { keyword: edge, safety: Unsafe, fallback: edge, }
}

///|
/// Static position of an out-of-flow box along one axis.
#derive(Eq, Debug)
pub(all) struct AxisStaticPosition {
  area : Line[Double]
  align : AxisStaticAlign
}

///|
pub fn AxisStaticPosition::from_edge(
  pos : Double,
  edge : AxisStaticEdge,
) -> AxisStaticPosition {
  {
    area: { start: pos, end: pos, },
    align: AxisStaticAlign::from_keyword(edge),
  }
}

///|
fn static_edge_for(
  keyword : AlignItemsKeyword,
  axis_is_rtl : Bool,
) -> AxisStaticEdge {
  let is_end = keyword == End || keyword == FlexEnd
  let start_position = !is_end != axis_is_rtl
  match keyword {
    Center => Center
    _ => if start_position { Start } else { End }
  }
}

///|
pub fn AxisStaticPosition::from_alignment(
  alignment : AlignSelf,
  area : Line[Double],
  axis_is_rtl : Bool,
) -> AxisStaticPosition {
  let fallback = if alignment.safety == Safe {
    AlignItemsKeyword::Start
  } else {
    alignment.keyword
  }
  {
    area,
    align: {
      keyword: static_edge_for(alignment.keyword, axis_is_rtl),
      safety: alignment.safety,
      fallback: static_edge_for(fallback, axis_is_rtl),
    },
  }
}

///|
/// An out-of-flow (`absolute`/`fixed`) descendant bubbling up to its containing block.
#derive(Eq, Debug)
pub(all) struct OofCandidate {
  node : NodeId
  order : Int32
  position : Position
  static_position : Point[AxisStaticPosition]
}

///|
pub fn OofCandidate::translate(
  self : OofCandidate,
  offset : Point[Double],
) -> OofCandidate {
  {
    node: self.node,
    order: self.order,
    position: self.position,
    static_position: {
      x: {
        area: {
          start: self.static_position.x.area.start + offset.x,
          end: self.static_position.x.area.end + offset.x,
        },
        align: self.static_position.x.align,
      },
      y: {
        area: {
          start: self.static_position.y.area.start + offset.y,
          end: self.static_position.y.area.end + offset.y,
        },
        align: self.static_position.y.align,
      },
    },
  }
}

///|
/// Inset-resolution area of a container for out-of-flow positioning.
#derive(Eq, Debug)
pub(all) struct OofPositioningArea {
  size : Size[Double]
  offset : Point[Double]
}

///|
/// Inputs to a node's layout computation.
#derive(Eq, Debug)
pub(all) struct LayoutInput {
  run_mode : RunMode
  sizing_mode : SizingMode
  axis : RequestedAxis
  known_dimensions : Size[Double?]
  known_dimensions_are_definite : Size[Bool]
  parent_size : Size[Double?]
  available_space : Size[AvailableSpace]
  vertical_margins_are_collapsible : Line[Bool]
}

///|
pub fn LayoutInput::hidden() -> LayoutInput {
  {
    run_mode: PerformHiddenLayout,
    sizing_mode: InherentSize,
    axis: Both,
    known_dimensions: Size::none(),
    known_dimensions_are_definite: { width: true, height: true, },
    parent_size: Size::none(),
    available_space: { width: MaxContent, height: MaxContent, },
    vertical_margins_are_collapsible: Line::false_line(),
  }
}

///|
/// Outputs from a node's layout computation.
#derive(Eq, Debug)
pub(all) struct LayoutOutput {
  size : Size[Double]
  mut scrollable_overflow_rect : ScrollableOverflow
  mut baselines : Baselines
  top_margin : CollapsibleMarginSet
  bottom_margin : CollapsibleMarginSet
  margins_can_collapse_through : Bool
  mut oof_candidates : Array[OofCandidate]
  oof_positioning_area : OofPositioningArea?
}

///|
pub fn LayoutOutput::hidden() -> LayoutOutput {
  {
    size: Size::zero(),
    scrollable_overflow_rect: ScrollableOverflow::zero(),
    baselines: Baselines::none(),
    top_margin: CollapsibleMarginSet::zero(),
    bottom_margin: CollapsibleMarginSet::zero(),
    margins_can_collapse_through: false,
    oof_candidates: [],
    oof_positioning_area: None,
  }
}

///|
pub fn LayoutOutput::from_outer_size(size : Size[Double]) -> LayoutOutput {
  {
    size,
    scrollable_overflow_rect: ScrollableOverflow::zero(),
    baselines: Baselines::none(),
    top_margin: CollapsibleMarginSet::zero(),
    bottom_margin: CollapsibleMarginSet::zero(),
    margins_can_collapse_through: false,
    oof_candidates: [],
    oof_positioning_area: None,
  }
}

///|
pub fn LayoutOutput::from_sizes_and_baselines(
  size : Size[Double],
  scrollable_overflow_rect : ScrollableOverflow,
  baselines : Baselines,
) -> LayoutOutput {
  {
    size,
    scrollable_overflow_rect,
    baselines,
    top_margin: CollapsibleMarginSet::zero(),
    bottom_margin: CollapsibleMarginSet::zero(),
    margins_can_collapse_through: false,
    oof_candidates: [],
    oof_positioning_area: None,
  }
}

///|
/// Final computed layout geometry for a node.
#derive(Eq, Debug)
pub(all) struct Layout {
  order : Int32
  mut location : Point[Double]
  mut size : Size[Double]
  mut scrollable_overflow_rect : ScrollableOverflow
  mut scrollbar_size : Size[Double]
  mut border : Rect[Double]
  mut padding : Rect[Double]
  mut margin : Rect[Double]
}

///|
pub fn Layout::new() -> Layout {
  Layout::with_order(0)
}

///|
pub fn Layout::with_order(order : Int32) -> Layout {
  {
    order,
    location: Point::zero(),
    size: Size::zero(),
    scrollable_overflow_rect: ScrollableOverflow::zero(),
    scrollbar_size: Size::zero(),
    border: Rect::zero(),
    padding: Rect::zero(),
    margin: Rect::zero(),
  }
}

///|
/// Width of the box's content area (excluding border, padding, scrollbar).
pub fn Layout::content_box_width(self : Layout) -> Double {
  self.size.width -
  self.border.left -
  self.border.right -
  self.padding.left -
  self.padding.right -
  self.scrollbar_size.width
}

///|
/// Height of the box's content area (excluding border, padding, scrollbar).
pub fn Layout::content_box_height(self : Layout) -> Double {
  self.size.height -
  self.border.top -
  self.border.bottom -
  self.padding.top -
  self.padding.bottom -
  self.scrollbar_size.height
}

///|
/// Scrollable overflow width (like DOM `scrollWidth - clientWidth`).
pub fn Layout::scroll_width(self : Layout) -> Double {
  let client_w = fmax(
    self.size.width -
    self.border.left -
    self.border.right -
    self.scrollbar_size.width,
    0.0,
  )
  let r = self.scrollable_overflow_rect.rect
  fmax(0.0, fmax(r.right, client_w) - fmin(r.left, 0.0) - client_w)
}

///|
/// Scrollable overflow height (like DOM `scrollHeight - clientHeight`).
pub fn Layout::scroll_height(self : Layout) -> Double {
  let client_h = fmax(
    self.size.height -
    self.border.top -
    self.border.bottom -
    self.scrollbar_size.height,
    0.0,
  )
  let r = self.scrollable_overflow_rect.rect
  fmax(0.0, fmax(r.bottom, client_h) - fmin(r.top, 0.0) - client_h)
}

///|
/// Total scrollable content size (at least the client box size).
pub fn Layout::content_size(self : Layout) -> Size[Double] {
  let client_w = fmax(
    self.size.width -
    self.border.left -
    self.border.right -
    self.scrollbar_size.width,
    0.0,
  )
  let client_h = fmax(
    self.size.height -
    self.border.top -
    self.border.bottom -
    self.scrollbar_size.height,
    0.0,
  )
  let r = self.scrollable_overflow_rect.rect
  {
    width: fmax(r.right, client_w) - fmin(r.left, 0.0),
    height: fmax(r.bottom, client_h) - fmin(r.top, 0.0),
  }
}
