// GridItem representation and intrinsic contribution helpers ported from Taffy (MIT License).

///|
fn[T] size_get_abstract(s : Size[T], axis : AbstractAxis) -> T {
  s.get_abs(axis.to_abs())
}

///|
fn[T] size_set_abstract(s : Size[T], axis : AbstractAxis, v : T) -> Unit {
  s.set_abs(axis.to_abs(), v)
}

///|
fn[T] point_get_abstract(p : Point[T], axis : AbstractAxis) -> T {
  p.get_abs(axis.to_abs())
}

///|
fn dim_uses_percentage(d : Dimension) -> Bool {
  match d {
    Percent(_) | FitContentPercent(_) => true
    _ => false
  }
}

///|
priv struct KnownDimensionsCacheEntry {
  grid_area_size : Size[Double?]
  known_dimensions : Size[Double?]
}

///|
/// Represents a single in-flow CSS Grid item during layout.
priv struct GridItem {
  node : NodeId
  source_order : Int32
  mut row : Line[OriginZeroLine]
  mut column : Line[OriginZeroLine]
  is_compressible_replaced : Bool
  is_replaced : Bool
  overflow : Point[Overflow]
  box_sizing : BoxSizing
  size : Size[Dimension]
  min_size : Size[LengthPercentageAuto]
  max_size : Size[LengthPercentageAuto]
  aspect_ratio : Double?
  padding : Rect[LengthPercentage]
  border : Rect[LengthPercentage]
  margin : Rect[LengthPercentageAuto]
  align_self : AlignSelf
  justify_self : AlignSelf
  mut baseline : Double?
  mut baseline_shim : Double
  mut row_indexes : Line[Int32]
  mut column_indexes : Line[Int32]
  mut crosses_flexible_row : Bool
  mut crosses_flexible_column : Bool
  mut crosses_intrinsic_row : Bool
  mut crosses_intrinsic_column : Bool
  mut grid_area_size_cache : Size[Double?]?
  mut known_dimensions_cache : KnownDimensionsCacheEntry?
  min_content_contribution_cache : Size[Double?]
  minimum_contribution_cache : Size[Double?]
  max_content_contribution_cache : Size[Double?]
  mut y_position : Double
  mut height : Double
  mut oof_candidates : Array[OofCandidate]
}

///|
fn GridItem::new(
  node : NodeId,
  style : Style,
  parent_align_items : AlignItems,
  parent_justify_items : AlignItems,
  source_order : Int32,
) -> GridItem {
  let unplaced : Line[OriginZeroLine] = {
    start: { val: 0, },
    end: { val: 0, },
  }
  {
    node,
    source_order,
    row: unplaced,
    column: unplaced,
    is_compressible_replaced: style.is_compressible_replaced(),
    is_replaced: style.item_is_replaced,
    overflow: style.overflow,
    box_sizing: style.box_sizing,
    size: style.size,
    min_size: style.min_size,
    max_size: style.max_size,
    aspect_ratio: style.aspect_ratio,
    padding: style.padding,
    border: style.border,
    margin: style.margin,
    align_self: style.align_self.unwrap_or(parent_align_items),
    justify_self: style.justify_self.unwrap_or(parent_justify_items),
    baseline: None,
    baseline_shim: 0.0,
    row_indexes: { start: 0, end: 0, },
    column_indexes: { start: 0, end: 0, },
    crosses_flexible_row: false,
    crosses_flexible_column: false,
    crosses_intrinsic_row: false,
    crosses_intrinsic_column: false,
    grid_area_size_cache: None,
    known_dimensions_cache: None,
    min_content_contribution_cache: Size::none(),
    minimum_contribution_cache: Size::none(),
    max_content_contribution_cache: Size::none(),
    y_position: 0.0,
    height: 0.0,
    oof_candidates: [],
  }
}

///|
fn GridItem::has_auto_block_margin(self : GridItem) -> Bool {
  self.margin.top.is_auto() || self.margin.bottom.is_auto()
}

///|
fn GridItem::has_cyclic_block_size_dependency(self : GridItem) -> Bool {
  dim_uses_percentage(self.size.height) &&
  (self.crosses_intrinsic_row || self.crosses_flexible_row)
}

///|
fn GridItem::participates_in_baseline_alignment(self : GridItem) -> Bool {
  self.align_self.keyword == Baseline &&
  !self.has_auto_block_margin() &&
  !self.has_cyclic_block_size_dependency()
}

///|
fn GridItem::placement(
  self : GridItem,
  axis : AbstractAxis,
) -> Line[OriginZeroLine] {
  match axis {
    Block => self.row
    Inline => self.column
  }
}

///|
fn GridItem::placement_indexes(
  self : GridItem,
  axis : AbstractAxis,
) -> Line[Int32] {
  match axis {
    Block => self.row_indexes
    Inline => self.column_indexes
  }
}

///|
fn GridItem::track_range_start(self : GridItem, axis : AbstractAxis) -> Int32 {
  self.placement_indexes(axis).start + 1
}

///|
fn GridItem::track_range_end(self : GridItem, axis : AbstractAxis) -> Int32 {
  self.placement_indexes(axis).end
}

///|
fn GridItem::spans_track_matching(
  self : GridItem,
  axis : AbstractAxis,
  axis_tracks : Array[GridTrack],
  predicate : (GridTrack) -> Bool,
) -> Bool {
  let lo = self.track_range_start(axis)
  let hi = self.track_range_end(axis)
  for i = lo; i < hi; i = i + 1 {
    if predicate(axis_tracks[i]) {
      return true
    }
  }
  false
}

///|
fn GridItem::span(self : GridItem, axis : AbstractAxis) -> Int32 {
  match axis {
    Block => oz_line_span(self.row)
    Inline => oz_line_span(self.column)
  }
}

///|
fn GridItem::crosses_flexible_track(
  self : GridItem,
  axis : AbstractAxis,
) -> Bool {
  match axis {
    Inline => self.crosses_flexible_column
    Block => self.crosses_flexible_row
  }
}

///|
fn GridItem::crosses_intrinsic_track(
  self : GridItem,
  axis : AbstractAxis,
) -> Bool {
  match axis {
    Inline => self.crosses_intrinsic_column
    Block => self.crosses_intrinsic_row
  }
}

///|
fn GridItem::spanned_track_limit(
  self : GridItem,
  axis : AbstractAxis,
  axis_tracks : Array[GridTrack],
  axis_parent_size : Double?,
) -> Double? {
  let lo = self.track_range_start(axis)
  let hi = self.track_range_end(axis)
  let mut sum = 0.0
  for i = lo; i < hi; i = i + 1 {
    match
      axis_tracks[i].max_track_sizing_function.definite_limit(axis_parent_size) {
      Some(v) => sum = sum + v
      None => return None
    }
  }
  Some(sum)
}

///|
fn GridItem::spanned_fixed_track_limit(
  self : GridItem,
  axis : AbstractAxis,
  axis_tracks : Array[GridTrack],
  axis_parent_size : Double?,
) -> Double? {
  let lo = self.track_range_start(axis)
  let hi = self.track_range_end(axis)
  let mut sum = 0.0
  for i = lo; i < hi; i = i + 1 {
    match
      axis_tracks[i].max_track_sizing_function.definite_value(axis_parent_size) {
      Some(v) => sum = sum + v
      None => return None
    }
  }
  Some(sum)
}

///|
fn GridItem::is_stretch_aligned(self : GridItem, alignment : AlignSelf) -> Bool {
  match alignment.keyword {
    Stretch => true
    Normal => !self.is_replaced
    _ => false
  }
}

///|
fn GridItem::margins_axis_sums_with_baseline_shims(
  self : GridItem,
  inner_node_width : Double?,
) -> Size[Double] {
  let left = self.margin.left.resolve_or_zero(Some(0.0))
  let right = self.margin.right.resolve_or_zero(Some(0.0))
  let top = self.margin.top.resolve_or_zero(inner_node_width) +
    self.baseline_shim
  let bottom = self.margin.bottom.resolve_or_zero(inner_node_width)
  { width: left + right, height: top + bottom, }
}

///|
fn GridItem::known_dimensions(
  self : GridItem,
  grid_area_size : Size[Double?],
) -> Size[Double?] {
  let margins = self.margins_axis_sums_with_baseline_shims(grid_area_size.width)
  let aspect_ratio = self.aspect_ratio
  let padding = resolve_rect_lp_or_zero(self.padding, grid_area_size.width)
  let border = resolve_rect_lp_or_zero(self.border, grid_area_size.width)
  let pb_size = padding.add(border).sum_axes()
  let box_sizing_adj = if self.box_sizing == ContentBox {
    pb_size
  } else {
    Size::zero()
  }
  let inherent_size = size_opt_add_f(
    resolve_size_dim(self.size, grid_area_size).maybe_apply_aspect_ratio(
      aspect_ratio,
    ),
    box_sizing_adj,
  )
  let min_size = size_opt_max_f(
    size_opt_add_f(
      resolve_size_lpa(self.min_size, grid_area_size).maybe_apply_aspect_ratio(
        aspect_ratio,
      ),
      box_sizing_adj,
    ).or({ width: Some(pb_size.width), height: Some(pb_size.height), }),
    pb_size,
  )
  let max_size = size_opt_add_f(
    resolve_size_lpa(self.max_size, grid_area_size).maybe_apply_aspect_ratio(
      aspect_ratio,
    ),
    box_sizing_adj,
  )
  let area_minus_margins = size_opt_max_f(
    size_opt_sub_f(grid_area_size, margins),
    Size::zero(),
  )

  let width : Double? = match inherent_size.width {
    Some(w) => Some(w)
    None =>
      if self.size.width.is_sizing_keyword() {
        match
          resolve_sizing_keyword(
            self.size.width,
            area_minus_margins.width,
            grid_area_size.width,
          ) {
          Some(Exact(w)) => Some(w)
          _ => None
        }
      } else if !self.margin.left.is_auto() &&
        !self.margin.right.is_auto() &&
        self.is_stretch_aligned(self.justify_self) {
        area_minus_margins.width
      } else {
        None
      }
  }
  let after_w = Size::new(width, inherent_size.height).maybe_apply_aspect_ratio(
    aspect_ratio,
  )
  let height : Double? = match after_w.height {
    Some(h) => Some(h)
    None =>
      if self.size.height.is_sizing_keyword() {
        match
          resolve_sizing_keyword(
            self.size.height,
            area_minus_margins.height,
            grid_area_size.height,
          ) {
          Some(Exact(h)) => Some(h)
          _ => None
        }
      } else if !self.margin.top.is_auto() &&
        !self.margin.bottom.is_auto() &&
        self.is_stretch_aligned(self.align_self) {
        area_minus_margins.height
      } else {
        None
      }
  }
  let after_h = Size::new(after_w.width, height).maybe_apply_aspect_ratio(
    aspect_ratio,
  )
  size_opt_clamp_opt(after_h, min_size, max_size)
}

///|
fn GridItem::known_dimensions_cached(
  self : GridItem,
  grid_area_size : Size[Double?],
) -> Size[Double?] {
  match self.known_dimensions_cache {
    Some(entry) if entry.grid_area_size == grid_area_size =>
      return entry.known_dimensions
    _ => ()
  }
  let kd = self.known_dimensions(grid_area_size)
  self.known_dimensions_cache = Some({ grid_area_size, known_dimensions: kd, })
  kd
}

///|
fn GridItem::grid_area_size(
  self : GridItem,
  axis : AbstractAxis,
  axis_tracks : Array[GridTrack],
  other_axis_tracks : Array[GridTrack],
  available_space : Size[Double?],
  get_track_size_estimate : (GridTrack, Double?) -> Double?,
) -> Size[Double?] {
  let size : Size[Double?] = Size::none()
  let axis_avail = size_get_abstract(available_space, axis)
  let lo1 = self.track_range_start(axis)
  let hi1 = self.track_range_end(axis)
  let mut sum1 = 0.0
  let mut all1 = true
  for i = lo1; i < hi1; i = i + 1 {
    let t = axis_tracks[i]
    match
      (
        t.min_track_sizing_function.definite_value(axis_avail),
        t.max_track_sizing_function.definite_value(axis_avail),
      ) {
      (Some(mn), Some(mx)) if mn == mx => sum1 = sum1 + t.base_size
      _ => {
        all1 = false
        break
      }
    }
  }
  if all1 {
    size_set_abstract(size, axis, Some(sum1))
  }

  let other = axis.other()
  let other_avail = size_get_abstract(available_space, other)
  let lo2 = self.track_range_start(other)
  let hi2 = self.track_range_end(other)
  let mut sum2 = 0.0
  let mut all2 = true
  for i = lo2; i < hi2; i = i + 1 {
    let t = other_axis_tracks[i]
    match get_track_size_estimate(t, other_avail) {
      Some(s) => sum2 = sum2 + s + t.content_alignment_adjustment
      None => {
        all2 = false
        break
      }
    }
  }
  if all2 {
    size_set_abstract(size, other, Some(sum2))
  }
  size
}

///|
fn GridItem::grid_area_size_cached(
  self : GridItem,
  axis : AbstractAxis,
  axis_tracks : Array[GridTrack],
  other_axis_tracks : Array[GridTrack],
  available_space : Size[Double?],
  get_track_size_estimate : (GridTrack, Double?) -> Double?,
) -> Size[Double?] {
  match self.grid_area_size_cache {
    Some(v) => v
    None => {
      let v = self.grid_area_size(
        axis, axis_tracks, other_axis_tracks, available_space, get_track_size_estimate,
      )
      self.grid_area_size_cache = Some(v)
      v
    }
  }
}

///|
fn GridItem::available_space_minus_margins(
  self : GridItem,
  grid_area_size : Size[Double?],
  available_space : Size[Double?],
) -> Size[Double?] {
  if available_space.width is None && available_space.height is None {
    return available_space
  }
  let margin = resolve_rect_lpa_or_zero(self.margin, grid_area_size.width)
  {
    width: match available_space.width {
      Some(w) => Some(fmax(w - margin.horizontal_axis_sum(), 0.0))
      None => None
    },
    height: match available_space.height {
      Some(h) =>
        Some(fmax(h - margin.vertical_axis_sum() - self.baseline_shim, 0.0))
      None => None
    },
  }
}

///|
fn GridItem::keyword_adjusted_available_space(
  self : GridItem,
  grid_area_size : Size[Double?],
  available_space : Size[AvailableSpace],
) -> Size[AvailableSpace] {
  if !self.size.width.is_sizing_keyword() &&
    !self.size.height.is_sizing_keyword() {
    return available_space
  }
  let margins = self.margins_axis_sums_with_baseline_shims(grid_area_size.width)
  let adjusted : Size[AvailableSpace] = {
    width: available_space.width,
    height: available_space.height,
  }
  let axes : Array[AbstractAxis] = [Inline, Block]
  for i = 0; i < axes.length(); i = i + 1 {
    let ax = axes[i]
    let size_style = size_get_abstract(self.size, ax)
    if !size_style.is_sizing_keyword() {
      continue
    }
    let area_val = size_get_abstract(grid_area_size, ax)
    let stretch_size = opt_max_f(
      opt_sub_f(area_val, size_get_abstract(margins, ax)),
      0.0,
    )
    match resolve_sizing_keyword(size_style, stretch_size, area_val) {
      Some(Measure(av)) => size_set_abstract(adjusted, ax, av)
      _ => ()
    }
  }
  adjusted
}

///|
fn GridItem::min_content_contribution(
  self : GridItem,
  axis : AbstractAxis,
  tree : TaffyTree,
  leaf_fn : (LayoutInput, NodeId, Style) -> LayoutOutput,
  grid_area_size : Size[Double?],
  available_space : Size[Double?],
) -> Double {
  let kd = self.known_dimensions_cached(grid_area_size)
  match size_get_abstract(kd, axis) {
    Some(s) => return s
    None => ()
  }
  let minus_m = self.available_space_minus_margins(
    grid_area_size, available_space,
  )
  let base_avail : Size[AvailableSpace] = {
    width: match minus_m.width {
      Some(v) => Definite(v)
      None => MinContent
    },
    height: match minus_m.height {
      Some(v) => Definite(v)
      None => MinContent
    },
  }
  let avail = self.keyword_adjusted_available_space(grid_area_size, base_avail)
  tree.measure_child_size(
    leaf_fn,
    self.node,
    kd,
    grid_area_size,
    avail,
    InherentSize,
    axis.to_abs(),
    Line::false_line(),
  )
}

///|
fn GridItem::min_content_contribution_cached(
  self : GridItem,
  axis : AbstractAxis,
  tree : TaffyTree,
  leaf_fn : (LayoutInput, NodeId, Style) -> LayoutOutput,
  grid_area_size : Size[Double?],
  available_space : Size[Double?],
) -> Double {
  match size_get_abstract(self.min_content_contribution_cache, axis) {
    Some(v) => v
    None => {
      let v = self.min_content_contribution(
        axis, tree, leaf_fn, grid_area_size, available_space,
      )
      size_set_abstract(self.min_content_contribution_cache, axis, Some(v))
      v
    }
  }
}

///|
fn GridItem::max_content_contribution(
  self : GridItem,
  axis : AbstractAxis,
  tree : TaffyTree,
  leaf_fn : (LayoutInput, NodeId, Style) -> LayoutOutput,
  grid_area_size : Size[Double?],
  available_space : Size[Double?],
) -> Double {
  let kd = self.known_dimensions_cached(grid_area_size)
  match size_get_abstract(kd, axis) {
    Some(s) => return s
    None => ()
  }
  let minus_m = self.available_space_minus_margins(
    grid_area_size, available_space,
  )
  let base_avail : Size[AvailableSpace] = {
    width: match minus_m.width {
      Some(v) => Definite(v)
      None => MaxContent
    },
    height: match minus_m.height {
      Some(v) => Definite(v)
      None => MaxContent
    },
  }
  let avail = self.keyword_adjusted_available_space(grid_area_size, base_avail)
  tree.measure_child_size(
    leaf_fn,
    self.node,
    kd,
    grid_area_size,
    avail,
    InherentSize,
    axis.to_abs(),
    Line::false_line(),
  )
}

///|
fn GridItem::max_content_contribution_cached(
  self : GridItem,
  axis : AbstractAxis,
  tree : TaffyTree,
  leaf_fn : (LayoutInput, NodeId, Style) -> LayoutOutput,
  grid_area_size : Size[Double?],
  available_space : Size[Double?],
) -> Double {
  match size_get_abstract(self.max_content_contribution_cache, axis) {
    Some(v) => v
    None => {
      let v = self.max_content_contribution(
        axis, tree, leaf_fn, grid_area_size, available_space,
      )
      size_set_abstract(self.max_content_contribution_cache, axis, Some(v))
      v
    }
  }
}

///|
fn GridItem::minimum_contribution(
  self : GridItem,
  tree : TaffyTree,
  leaf_fn : (LayoutInput, NodeId, Style) -> LayoutOutput,
  axis : AbstractAxis,
  axis_tracks : Array[GridTrack],
  grid_area_size : Size[Double?],
  inner_node_size : Size[Double?],
) -> Double {
  let padding = resolve_rect_lp_or_zero(self.padding, grid_area_size.width)
  let border = resolve_rect_lp_or_zero(self.border, grid_area_size.width)
  let pb_size = padding.add(border).sum_axes()
  let box_sizing_adj = if self.box_sizing == ContentBox {
    pb_size
  } else {
    Size::zero()
  }

  let resolved_pref = size_get_abstract(
    size_opt_add_f(
      resolve_size_dim(self.size, grid_area_size).maybe_apply_aspect_ratio(
        self.aspect_ratio,
      ),
      box_sizing_adj,
    ),
    axis,
  )
  match resolved_pref {
    Some(sz) => {
      let min_s = size_get_abstract(self.min_size, axis)
      let max_s = size_get_abstract(self.max_size, axis)
      if min_s.is_auto() && max_s.is_auto() {
        return sz
      }
      let basis = size_get_abstract(grid_area_size, axis)
      let max_basis = if self.is_replaced {
        match basis {
          Some(_) => basis
          None => Some(0.0)
        }
      } else {
        basis
      }
      let adj = size_get_abstract(box_sizing_adj, axis)
      let mn = opt_add_f(min_s.maybe_resolve(basis), adj)
      let mx = opt_add_f(max_s.maybe_resolve(max_basis), adj)
      return f_clamp_opt(sz, mn, mx)
    }
    None => ()
  }

  let size_kw = size_get_abstract(self.size, axis)
  if size_kw.is_sizing_keyword() && !size_kw.is_stretch() {
    return self.min_content_contribution_cached(
      axis, tree, leaf_fn, grid_area_size, grid_area_size,
    )
  }

  let zero_area : Size[Double?] = {
    width: Some(grid_area_size.width.unwrap_or(0.0)),
    height: Some(grid_area_size.height.unwrap_or(0.0)),
  }
  let resolved_min = size_get_abstract(
    size_opt_add_f(
      resolve_size_lpa(self.min_size, zero_area).maybe_apply_aspect_ratio(
        self.aspect_ratio,
      ),
      box_sizing_adj,
    ),
    axis,
  )
  match resolved_min {
    Some(v) => return v
    None => ()
  }

  match
    point_get_abstract(self.overflow, axis).maybe_into_automatic_min_size() {
    Some(v) => return v
    None => ()
  }

  let lo = self.track_range_start(axis)
  let hi = self.track_range_end(axis)
  let inner_axis = size_get_abstract(inner_node_size, axis)
  let mut spans_auto_min = false
  let mut spans_flex = false
  for i = lo; i < hi; i = i + 1 {
    let t = axis_tracks[i]
    if t.min_track_sizing_function.behaves_as_auto(inner_axis) {
      spans_auto_min = true
    }
    if t.max_track_sizing_function.is_fr() {
      spans_flex = true
    }
  }
  let only_one_track = hi - lo == 1
  if spans_auto_min && (only_one_track || !spans_flex) {
    let mut min_contrib = self.min_content_contribution_cached(
      axis, tree, leaf_fn, grid_area_size, grid_area_size,
    )
    if self.is_compressible_replaced {
      let s_cap = size_get_abstract(self.size, axis).maybe_resolve(Some(0.0))
      let mx_cap = size_get_abstract(self.max_size, axis).maybe_resolve(
        Some(0.0),
      )
      min_contrib = f_min_opt(f_min_opt(min_contrib, s_cap), mx_cap)
    }
    let limit = self.spanned_fixed_track_limit(axis, axis_tracks, inner_axis)
    let margins = self.margins_axis_sums_with_baseline_shims(
      grid_area_size.width,
    )
    let cap : Double? = match limit {
      Some(lim) =>
        Some(
          fmax(
            lim - size_get_abstract(margins, axis),
            size_get_abstract(pb_size, axis),
          ),
        )
      None => None
    }
    f_min_opt(min_contrib, cap)
  } else {
    0.0
  }
}

///|
fn GridItem::minimum_contribution_cached(
  self : GridItem,
  tree : TaffyTree,
  leaf_fn : (LayoutInput, NodeId, Style) -> LayoutOutput,
  axis : AbstractAxis,
  axis_tracks : Array[GridTrack],
  grid_area_size : Size[Double?],
  inner_node_size : Size[Double?],
) -> Double {
  match size_get_abstract(self.minimum_contribution_cache, axis) {
    Some(v) => v
    None => {
      let v = self.minimum_contribution(
        tree, leaf_fn, axis, axis_tracks, grid_area_size, inner_node_size,
      )
      size_set_abstract(self.minimum_contribution_cache, axis, Some(v))
      v
    }
  }
}
