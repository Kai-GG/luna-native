// CSS Grid style types and internal coordinate/track primitives ported from Taffy (MIT License).

///|
/// Maximum number of tracks in each direction from line 0 in OriginZero coordinates.
let max_grid_tracks : Int32 = 10000

///|
let min_oz_line : Int32 = -10000

///|
let max_oz_line : Int32 = 10000

///|
/// Minimum track sizing function for a CSS Grid track.
#derive(Eq, Debug)
pub(all) enum MinTrackSizingFunction {
  Length(Double)
  Percent(Double)
  Auto
  MinContent
  MaxContent
}

///|
pub fn MinTrackSizingFunction::zero() -> MinTrackSizingFunction {
  Length(0.0)
}

///|
pub fn MinTrackSizingFunction::length(v : Double) -> MinTrackSizingFunction {
  Length(v)
}

///|
pub fn MinTrackSizingFunction::percent(v : Double) -> MinTrackSizingFunction {
  Percent(v)
}

///|
pub fn MinTrackSizingFunction::auto() -> MinTrackSizingFunction {
  Auto
}

///|
pub fn MinTrackSizingFunction::min_content() -> MinTrackSizingFunction {
  MinContent
}

///|
pub fn MinTrackSizingFunction::max_content() -> MinTrackSizingFunction {
  MaxContent
}

///|
pub fn MinTrackSizingFunction::from_lp(
  lp : LengthPercentage,
) -> MinTrackSizingFunction {
  match lp {
    Length(v) => Length(v)
    Percent(p) => Percent(p)
  }
}

///|
pub fn MinTrackSizingFunction::is_intrinsic(
  self : MinTrackSizingFunction,
) -> Bool {
  match self {
    Auto | MinContent | MaxContent => true
    Length(_) | Percent(_) => false
  }
}

///|
pub fn MinTrackSizingFunction::is_min_or_max_content(
  self : MinTrackSizingFunction,
) -> Bool {
  match self {
    MinContent | MaxContent => true
    _ => false
  }
}

///|
pub fn MinTrackSizingFunction::is_auto(self : MinTrackSizingFunction) -> Bool {
  self == Auto
}

///|
pub fn MinTrackSizingFunction::is_min_content(
  self : MinTrackSizingFunction,
) -> Bool {
  self == MinContent
}

///|
pub fn MinTrackSizingFunction::is_max_content(
  self : MinTrackSizingFunction,
) -> Bool {
  self == MaxContent
}

///|
pub fn MinTrackSizingFunction::uses_percentage(
  self : MinTrackSizingFunction,
) -> Bool {
  match self {
    Percent(_) => true
    _ => false
  }
}

///|
pub fn MinTrackSizingFunction::is_fixed(self : MinTrackSizingFunction) -> Bool {
  match self {
    Length(_) | Percent(_) => true
    _ => false
  }
}

///|
pub fn MinTrackSizingFunction::behaves_as_auto(
  self : MinTrackSizingFunction,
  parent_size : Double?,
) -> Bool {
  self.is_auto() || (parent_size is None && self.uses_percentage())
}

///|
pub fn MinTrackSizingFunction::definite_value(
  self : MinTrackSizingFunction,
  parent_size : Double?,
) -> Double? {
  match self {
    Length(v) => Some(v)
    Percent(p) =>
      match parent_size {
        Some(s) => Some(p * s)
        None => None
      }
    Auto | MinContent | MaxContent => None
  }
}

///|
pub fn MinTrackSizingFunction::resolved_percentage_size(
  self : MinTrackSizingFunction,
  parent_size : Double,
) -> Double? {
  match self {
    Percent(p) => Some(p * parent_size)
    _ => None
  }
}

///|
/// Maximum track sizing function for a CSS Grid track.
#derive(Eq, Debug)
pub(all) enum MaxTrackSizingFunction {
  Length(Double)
  Percent(Double)
  Auto
  MinContent
  MaxContent
  FitContentPx(Double)
  FitContentPercent(Double)
  Fr(Double)
}

///|
pub fn MaxTrackSizingFunction::zero() -> MaxTrackSizingFunction {
  Length(0.0)
}

///|
pub fn MaxTrackSizingFunction::length(v : Double) -> MaxTrackSizingFunction {
  Length(v)
}

///|
pub fn MaxTrackSizingFunction::percent(v : Double) -> MaxTrackSizingFunction {
  Percent(v)
}

///|
pub fn MaxTrackSizingFunction::auto() -> MaxTrackSizingFunction {
  Auto
}

///|
pub fn MaxTrackSizingFunction::min_content() -> MaxTrackSizingFunction {
  MinContent
}

///|
pub fn MaxTrackSizingFunction::max_content() -> MaxTrackSizingFunction {
  MaxContent
}

///|
pub fn MaxTrackSizingFunction::fit_content(
  arg : LengthPercentage,
) -> MaxTrackSizingFunction {
  match arg {
    Length(v) => FitContentPx(v)
    Percent(p) => FitContentPercent(p)
  }
}

///|
pub fn MaxTrackSizingFunction::fit_content_px(
  v : Double,
) -> MaxTrackSizingFunction {
  FitContentPx(v)
}

///|
pub fn MaxTrackSizingFunction::fit_content_percent(
  p : Double,
) -> MaxTrackSizingFunction {
  FitContentPercent(p)
}

///|
pub fn MaxTrackSizingFunction::fr(v : Double) -> MaxTrackSizingFunction {
  Fr(v)
}

///|
pub fn MaxTrackSizingFunction::from_lp(
  lp : LengthPercentage,
) -> MaxTrackSizingFunction {
  match lp {
    Length(v) => Length(v)
    Percent(p) => Percent(p)
  }
}

///|
pub fn MaxTrackSizingFunction::is_intrinsic(
  self : MaxTrackSizingFunction,
) -> Bool {
  match self {
    Auto | MinContent | MaxContent | FitContentPx(_) | FitContentPercent(_) =>
      true
    Length(_) | Percent(_) | Fr(_) => false
  }
}

///|
pub fn MaxTrackSizingFunction::is_max_content_alike(
  self : MaxTrackSizingFunction,
) -> Bool {
  match self {
    Auto | MaxContent | FitContentPx(_) | FitContentPercent(_) => true
    _ => false
  }
}

///|
pub fn MaxTrackSizingFunction::is_fr(self : MaxTrackSizingFunction) -> Bool {
  match self {
    Fr(_) => true
    _ => false
  }
}

///|
pub fn MaxTrackSizingFunction::fr_value(
  self : MaxTrackSizingFunction,
) -> Double {
  match self {
    Fr(v) => v
    _ => 0.0
  }
}

///|
pub fn MaxTrackSizingFunction::is_auto(self : MaxTrackSizingFunction) -> Bool {
  self == Auto
}

///|
pub fn MaxTrackSizingFunction::is_min_content(
  self : MaxTrackSizingFunction,
) -> Bool {
  self == MinContent
}

///|
pub fn MaxTrackSizingFunction::is_max_content(
  self : MaxTrackSizingFunction,
) -> Bool {
  self == MaxContent
}

///|
pub fn MaxTrackSizingFunction::is_fit_content(
  self : MaxTrackSizingFunction,
) -> Bool {
  match self {
    FitContentPx(_) | FitContentPercent(_) => true
    _ => false
  }
}

///|
pub fn MaxTrackSizingFunction::is_max_or_fit_content(
  self : MaxTrackSizingFunction,
) -> Bool {
  match self {
    MaxContent | FitContentPx(_) | FitContentPercent(_) => true
    _ => false
  }
}

///|
pub fn MaxTrackSizingFunction::is_fixed(self : MaxTrackSizingFunction) -> Bool {
  match self {
    Length(_) | Percent(_) => true
    _ => false
  }
}

///|
pub fn MaxTrackSizingFunction::uses_percentage(
  self : MaxTrackSizingFunction,
) -> Bool {
  match self {
    Percent(_) | FitContentPercent(_) => true
    _ => false
  }
}

///|
pub fn MaxTrackSizingFunction::has_definite_value(
  self : MaxTrackSizingFunction,
  parent_size : Double?,
) -> Bool {
  match self {
    Length(_) => true
    Percent(_) => parent_size is Some(_)
    _ => false
  }
}

///|
pub fn MaxTrackSizingFunction::definite_value(
  self : MaxTrackSizingFunction,
  parent_size : Double?,
) -> Double? {
  match self {
    Length(v) => Some(v)
    Percent(p) =>
      match parent_size {
        Some(s) => Some(p * s)
        None => None
      }
    _ => None
  }
}

///|
pub fn MaxTrackSizingFunction::fit_content_limit(
  self : MaxTrackSizingFunction,
  parent_size : Double?,
) -> Double? {
  match self {
    FitContentPx(v) => Some(v)
    FitContentPercent(p) =>
      match parent_size {
        Some(s) => Some(p * s)
        None => None
      }
    _ => None
  }
}

///|
pub fn MaxTrackSizingFunction::definite_limit(
  self : MaxTrackSizingFunction,
  parent_size : Double?,
) -> Double? {
  match self {
    FitContentPx(v) => Some(v)
    FitContentPercent(p) =>
      match parent_size {
        Some(s) => Some(p * s)
        None => None
      }
    _ => self.definite_value(parent_size)
  }
}

///|
pub fn MaxTrackSizingFunction::resolved_percentage_size(
  self : MaxTrackSizingFunction,
  parent_size : Double,
) -> Double? {
  match self {
    Percent(p) => Some(p * parent_size)
    _ => None
  }
}

///|
/// Min/max sizing pair for a single grid track.
#derive(Eq, Debug)
pub(all) struct TrackSizingFunction {
  min : MinTrackSizingFunction
  max : MaxTrackSizingFunction
}

///|
pub fn TrackSizingFunction::new(
  min : MinTrackSizingFunction,
  max : MaxTrackSizingFunction,
) -> TrackSizingFunction {
  { min, max, }
}

///|
pub fn TrackSizingFunction::zero() -> TrackSizingFunction {
  { min: Length(0.0), max: Length(0.0), }
}

///|
pub fn TrackSizingFunction::auto() -> TrackSizingFunction {
  { min: Auto, max: Auto, }
}

///|
pub fn TrackSizingFunction::min_content() -> TrackSizingFunction {
  { min: MinContent, max: MinContent, }
}

///|
pub fn TrackSizingFunction::max_content() -> TrackSizingFunction {
  { min: MaxContent, max: MaxContent, }
}

///|
pub fn TrackSizingFunction::length(v : Double) -> TrackSizingFunction {
  { min: Length(v), max: Length(v), }
}

///|
pub fn TrackSizingFunction::percent(p : Double) -> TrackSizingFunction {
  { min: Percent(p), max: Percent(p), }
}

///|
pub fn TrackSizingFunction::fr(v : Double) -> TrackSizingFunction {
  { min: Auto, max: Fr(v), }
}

///|
pub fn TrackSizingFunction::fit_content(
  arg : LengthPercentage,
) -> TrackSizingFunction {
  { min: Auto, max: MaxTrackSizingFunction::fit_content(arg), }
}

///|
pub fn TrackSizingFunction::has_fixed_component(
  self : TrackSizingFunction,
) -> Bool {
  self.min.is_fixed() || self.max.is_fixed()
}

///|
/// Repetition count for CSS `repeat(...)` in `grid-template-*`.
#derive(Eq, Debug)
pub(all) enum RepetitionCount {
  AutoFill
  AutoFit
  Count(Int32)
}

///|
/// A `repeat(...)` clause in `grid-template-rows` / `grid-template-columns`.
#derive(Eq, Debug)
pub(all) struct GridTemplateRepetition {
  count : RepetitionCount
  tracks : Array[TrackSizingFunction]
  line_names : Array[Array[String]]
}

///|
/// One element of `grid-template-rows` / `grid-template-columns`.
#derive(Eq, Debug)
pub(all) enum GridTemplateComponent {
  Single(TrackSizingFunction)
  Repeat(GridTemplateRepetition)
}

///|
pub fn GridTemplateComponent::is_auto_repetition(
  self : GridTemplateComponent,
) -> Bool {
  match self {
    Single(_) => false
    Repeat(rep) =>
      match rep.count {
        AutoFill | AutoFit => true
        Count(_) => false
      }
  }
}

///|
/// A rectangular named area in `grid-template-areas`.
#derive(Eq, Debug)
pub(all) struct GridTemplateArea {
  name : String
  row_start : Int32
  row_end : Int32
  column_start : Int32
  column_end : Int32
}

///|
/// Named grid areas plus overall area template track counts.
#derive(Eq, Debug)
pub(all) struct GridTemplateAreas {
  areas : Array[GridTemplateArea]
  row_count : Int32
  column_count : Int32
}

///|
/// CSS `grid-auto-flow` property.
#derive(Eq, Debug)
pub(all) enum GridAutoFlow {
  Row
  Column
  RowDense
  ColumnDense
}

///|
pub fn GridAutoFlow::is_dense(self : GridAutoFlow) -> Bool {
  match self {
    Row | Column => false
    RowDense | ColumnDense => true
  }
}

///|
pub fn GridAutoFlow::primary_axis(self : GridAutoFlow) -> AbsoluteAxis {
  match self {
    Row | RowDense => Horizontal
    Column | ColumnDense => Vertical
  }
}

///|
/// CSS `grid-row-start`/`end` or `grid-column-start`/`end` value.
#derive(Eq, Debug)
pub(all) enum GridPlacement {
  Auto
  Line(Int32)
  NamedLine(String, Int32)
  Span(Int32)
  NamedSpan(String, Int32)
}

///|
pub fn GridPlacement::auto() -> GridPlacement {
  Auto
}

///|
pub fn GridPlacement::line(index : Int32) -> GridPlacement {
  Line(index)
}

///|
pub fn GridPlacement::span(count : Int32) -> GridPlacement {
  Span(count)
}

// ---------------------------------------------------------------------------
// Internal grid coordinate and track structures
// ---------------------------------------------------------------------------

///|
priv enum GridAreaAxis {
  Row
  Column
}

///|
priv enum GridAreaEnd {
  Start
  End
}

///|
fn clamp_int(v : Int32, lo : Int32, hi : Int32) -> Int32 {
  if v < lo {
    lo
  } else if v > hi {
    hi
  } else {
    v
  }
}

///|
fn min_int(a : Int32, b : Int32) -> Int32 {
  if a <= b {
    a
  } else {
    b
  }
}

///|
fn max_int(a : Int32, b : Int32) -> Int32 {
  if a >= b {
    a
  } else {
    b
  }
}

///|
/// Normalized OriginZero grid line (0 = start of explicit grid).
#derive(Eq)
priv struct OriginZeroLine {
  val : Int32
}

///|
fn OriginZeroLine::clamped(line : Int32) -> OriginZeroLine {
  { val: clamp_int(line, min_oz_line, max_oz_line), }
}

///|
fn grid_line_to_oz(
  line : Int32,
  explicit_track_count : Int32,
) -> OriginZeroLine {
  let explicit_line_count = explicit_track_count + 1
  let oz = if line > 0 { line - 1 } else { line + explicit_line_count }
  OriginZeroLine::clamped(oz)
}

///|
fn OriginZeroLine::into_grid_line(
  self : OriginZeroLine,
  explicit_track_count : Int32,
) -> Int32 {
  let explicit_line_count = explicit_track_count + 1
  if self.val >= 0 {
    self.val + 1
  } else {
    self.val - explicit_line_count
  }
}

///|
fn OriginZeroLine::try_into_track_vec_index(
  self : OriginZeroLine,
  tc : TrackCounts,
) -> Int32? {
  if self.val < -tc.negative_implicit {
    return None
  }
  if self.val > tc.explicit + tc.positive_implicit {
    return None
  }
  Some(2 * (self.val + tc.negative_implicit))
}

///|
fn OriginZeroLine::into_track_vec_index(
  self : OriginZeroLine,
  tc : TrackCounts,
) -> Int32 {
  match self.try_into_track_vec_index(tc) {
    Some(idx) => idx
    None => if self.val < -tc.negative_implicit { 0 } else { 2 * tc.len() }
  }
}

///|
fn OriginZeroLine::implied_negative_implicit_tracks(
  self : OriginZeroLine,
) -> Int32 {
  if self.val < 0 {
    -self.val
  } else {
    0
  }
}

///|
fn OriginZeroLine::implied_positive_implicit_tracks(
  self : OriginZeroLine,
  explicit_track_count : Int32,
) -> Int32 {
  if self.val > explicit_track_count {
    self.val - explicit_track_count
  } else {
    0
  }
}

///|
fn oz_line_span(line : Line[OriginZeroLine]) -> Int32 {
  max_int(line.end.val - line.start.val, 0)
}

///|
/// Placement using OriginZero lines (named lines already resolved).
priv enum OzPlacement {
  Auto
  Line(OriginZeroLine)
  Span(Int32)
}

///|
/// Placement using CSS GridLine integers (named lines already resolved).
priv enum NonNamedPlacement {
  Auto
  Line(Int32)
  Span(Int32)
}

///|
fn NonNamedPlacement::into_oz(
  self : NonNamedPlacement,
  explicit_track_count : Int32,
) -> OzPlacement {
  match self {
    Auto => Auto
    Span(s) => Span(clamp_int(s, 1, max_grid_tracks))
    Line(0) => Auto
    Line(l) => Line(grid_line_to_oz(l, explicit_track_count))
  }
}

///|
fn non_named_line_into_oz(
  line : Line[NonNamedPlacement],
  explicit_track_count : Int32,
) -> Line[OzPlacement] {
  {
    start: line.start.into_oz(explicit_track_count),
    end: line.end.into_oz(explicit_track_count),
  }
}

///|
fn oz_placement_is_definite(line : Line[OzPlacement]) -> Bool {
  match (line.start, line.end) {
    (Line(_), _) | (_, Line(_)) => true
    _ => false
  }
}

///|
fn oz_placement_indefinite_span(line : Line[OzPlacement]) -> Int32 {
  match (line.start, line.end) {
    (Line(_), Auto) | (Auto, Line(_)) | (Auto, Auto) => 1
    (Line(_), Span(s))
    | (Span(s), Line(_))
    | (Span(s), Auto)
    | (Auto, Span(s))
    | (Span(s), Span(_)) => s
    (Line(_), Line(_)) => 1
  }
}

///|
fn oz_placement_resolve_definite(
  line : Line[OzPlacement],
) -> Line[OriginZeroLine] {
  match (line.start, line.end) {
    (Line(l1), Line(l2)) =>
      if l1.val == l2.val {
        { start: l1, end: { val: l1.val + 1, }, }
      } else if l1.val < l2.val {
        { start: l1, end: l2, }
      } else {
        { start: l2, end: l1, }
      }
    (Line(l), Span(s)) => { start: l, end: { val: l.val + s, }, }
    (Line(l), Auto) => { start: l, end: { val: l.val + 1, }, }
    (Span(s), Line(l)) => { start: { val: l.val - s, }, end: l, }
    (Auto, Line(l)) => { start: { val: l.val - 1, }, end: l, }
    _ => { start: { val: 0, }, end: { val: 1, }, }
  }
}

///|
fn oz_placement_resolve_absolute(
  line : Line[OzPlacement],
) -> Line[OriginZeroLine?] {
  match (line.start, line.end) {
    (Line(l1), Line(l2)) =>
      if l1.val == l2.val {
        { start: Some(l1), end: Some({ val: l1.val + 1, }), }
      } else if l1.val < l2.val {
        { start: Some(l1), end: Some(l2), }
      } else {
        { start: Some(l2), end: Some(l1), }
      }
    (Line(l), Span(s)) => { start: Some(l), end: Some({ val: l.val + s, }), }
    (Line(l), Auto) => { start: Some(l), end: None, }
    (Span(s), Line(l)) => { start: Some({ val: l.val - s, }), end: Some(l), }
    (Auto, Line(l)) => { start: None, end: Some(l), }
    _ => { start: None, end: None, }
  }
}

///|
/// Number of negative implicit, explicit, and positive implicit tracks in an axis.
priv struct TrackCounts {
  mut negative_implicit : Int32
  explicit : Int32
  mut positive_implicit : Int32
}

///|
fn TrackCounts::from_raw(
  negative_implicit : Int32,
  explicit : Int32,
  positive_implicit : Int32,
) -> TrackCounts {
  { negative_implicit, explicit, positive_implicit, }
}

///|
fn TrackCounts::len(self : TrackCounts) -> Int32 {
  self.negative_implicit + self.explicit + self.positive_implicit
}

///|
fn TrackCounts::implicit_start_line(self : TrackCounts) -> OriginZeroLine {
  { val: -self.negative_implicit, }
}

///|
fn TrackCounts::implicit_end_line(self : TrackCounts) -> OriginZeroLine {
  { val: self.explicit + self.positive_implicit, }
}

///|
fn TrackCounts::oz_line_to_next_track(
  self : TrackCounts,
  line : OriginZeroLine,
) -> Int32 {
  line.val + self.negative_implicit
}

///|
fn TrackCounts::track_to_prev_oz_line(
  self : TrackCounts,
  index : Int32,
) -> OriginZeroLine {
  { val: index - self.negative_implicit, }
}

///|
#derive(Eq)
priv enum GridTrackKind {
  Track
  Gutter
}

///|
/// Internal sizing state for a single grid track or gutter.
priv struct GridTrack {
  kind : GridTrackKind
  mut is_collapsed : Bool
  mut min_track_sizing_function : MinTrackSizingFunction
  mut max_track_sizing_function : MaxTrackSizingFunction
  mut offset : Double
  mut base_size : Double
  mut growth_limit : Double
  mut content_alignment_adjustment : Double
  mut item_incurred_increase : Double
  mut base_size_planned_increase : Double
  mut growth_limit_planned_increase : Double
  mut infinitely_growable : Bool
  mut fit_content_limit : Double
}

///|
fn GridTrack::new(
  min_fn : MinTrackSizingFunction,
  max_fn : MaxTrackSizingFunction,
) -> GridTrack {
  {
    kind: Track,
    is_collapsed: false,
    min_track_sizing_function: min_fn,
    max_track_sizing_function: max_fn,
    offset: 0.0,
    base_size: 0.0,
    growth_limit: 0.0,
    content_alignment_adjustment: 0.0,
    item_incurred_increase: 0.0,
    base_size_planned_increase: 0.0,
    growth_limit_planned_increase: 0.0,
    infinitely_growable: false,
    fit_content_limit: pos_inf,
  }
}

///|
fn GridTrack::gutter(size : LengthPercentage) -> GridTrack {
  {
    kind: Gutter,
    is_collapsed: false,
    min_track_sizing_function: MinTrackSizingFunction::from_lp(size),
    max_track_sizing_function: MaxTrackSizingFunction::from_lp(size),
    offset: 0.0,
    base_size: 0.0,
    growth_limit: 0.0,
    content_alignment_adjustment: 0.0,
    item_incurred_increase: 0.0,
    base_size_planned_increase: 0.0,
    growth_limit_planned_increase: 0.0,
    infinitely_growable: false,
    fit_content_limit: pos_inf,
  }
}

///|
fn GridTrack::collapse(self : GridTrack) -> Unit {
  self.is_collapsed = true
  self.min_track_sizing_function = MinTrackSizingFunction::zero()
  self.max_track_sizing_function = MaxTrackSizingFunction::zero()
  self.fit_content_limit = pos_inf
}

///|
fn GridTrack::is_flexible(self : GridTrack) -> Bool {
  self.max_track_sizing_function.is_fr()
}

///|
fn GridTrack::uses_percentage(self : GridTrack) -> Bool {
  self.min_track_sizing_function.uses_percentage() ||
  self.max_track_sizing_function.uses_percentage()
}

///|
fn GridTrack::has_intrinsic_sizing_function(self : GridTrack) -> Bool {
  self.min_track_sizing_function.is_intrinsic() ||
  self.max_track_sizing_function.is_intrinsic()
}

///|
fn GridTrack::resolve_fit_content_limit(
  self : GridTrack,
  axis_inner_node_size : Double?,
) -> Unit {
  self.fit_content_limit = self.max_track_sizing_function
    .fit_content_limit(axis_inner_node_size)
    .unwrap_or(pos_inf)
}

///|
fn GridTrack::fit_content_limited_growth_limit(self : GridTrack) -> Double {
  fmin(self.growth_limit, self.fit_content_limit)
}

///|
fn GridTrack::flex_factor(self : GridTrack) -> Double {
  self.max_track_sizing_function.fr_value()
}

///|
fn Style::grid_align_content(self : Style, axis : AbstractAxis) -> AlignContent {
  let alignment = match axis {
    Inline => self.justify_content
    Block => self.align_content
  }
  match alignment.keyword {
    Normal => AlignContent::stretch()
    _ => alignment
  }
}

///|
fn Style::grid_template_tracks(
  self : Style,
  axis : AbsoluteAxis,
) -> Array[GridTemplateComponent] {
  match axis {
    Horizontal => self.grid_template_columns
    Vertical => self.grid_template_rows
  }
}

///|
fn Style::grid_auto_tracks(
  self : Style,
  axis : AbsoluteAxis,
) -> Array[TrackSizingFunction] {
  match axis {
    Horizontal => self.grid_auto_columns
    Vertical => self.grid_auto_rows
  }
}

///|
fn Style::grid_template_area_row_count(self : Style) -> Int32 {
  match self.grid_template_areas {
    Some(a) => a.row_count
    None => 0
  }
}

///|
fn Style::grid_template_area_column_count(self : Style) -> Int32 {
  match self.grid_template_areas {
    Some(a) => a.column_count
    None => 0
  }
}
