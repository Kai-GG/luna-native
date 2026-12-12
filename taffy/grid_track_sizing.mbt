// CSS Grid track sizing algorithm (Sections 11.4 - 11.8) ported from Taffy (MIT License).

///|
fn avs_compute_free_space(avs : AvailableSpace, used_space : Double) -> Double {
  match avs {
    MaxContent => pos_inf
    MinContent => 0.0
    Definite(v) => v - used_space
  }
}

///|
priv enum IntrinsicContributionType {
  Minimum
  Maximum
}

///|
priv struct IntrinsicSizeMeasurer {
  tree : TaffyTree
  leaf_fn : (LayoutInput, NodeId, Style) -> LayoutOutput
  other_axis_tracks : Array[GridTrack]
  get_track_size_estimate : (GridTrack, Double?) -> Double?
  axis : AbstractAxis
  inner_node_size : Size[Double?]
}

///|
fn IntrinsicSizeMeasurer::grid_area_size(
  self : IntrinsicSizeMeasurer,
  item : GridItem,
  axis_tracks : Array[GridTrack],
) -> Size[Double?] {
  item.grid_area_size_cached(
    self.axis,
    axis_tracks,
    self.other_axis_tracks,
    self.inner_node_size,
    self.get_track_size_estimate,
  )
}

///|
fn size_with_abstract(
  s : Size[Double?],
  axis : AbstractAxis,
  val : Double?,
) -> Size[Double?] {
  match axis {
    Inline => { width: val, height: s.height, }
    Block => { width: s.width, height: val, }
  }
}

///|
fn IntrinsicSizeMeasurer::min_content_contribution(
  self : IntrinsicSizeMeasurer,
  item : GridItem,
  axis_tracks : Array[GridTrack],
) -> Double {
  let grid_area_size = self.grid_area_size(item, axis_tracks)
  let available_space = size_with_abstract(grid_area_size, self.axis, None)
  let margin_sums = item.margins_axis_sums_with_baseline_shims(
    available_space.width,
  )
  let contribution = item.min_content_contribution_cached(
    self.axis,
    self.tree,
    self.leaf_fn,
    grid_area_size,
    available_space,
  )
  contribution + size_get_abstract(margin_sums, self.axis)
}

///|
fn IntrinsicSizeMeasurer::max_content_contribution(
  self : IntrinsicSizeMeasurer,
  item : GridItem,
  axis_tracks : Array[GridTrack],
) -> Double {
  let grid_area_size = self.grid_area_size(item, axis_tracks)
  let available_space = size_with_abstract(grid_area_size, self.axis, None)
  let margin_sums = item.margins_axis_sums_with_baseline_shims(
    available_space.width,
  )
  let contribution = item.max_content_contribution_cached(
    self.axis,
    self.tree,
    self.leaf_fn,
    grid_area_size,
    available_space,
  )
  contribution + size_get_abstract(margin_sums, self.axis)
}

///|
fn IntrinsicSizeMeasurer::minimum_contribution(
  self : IntrinsicSizeMeasurer,
  item : GridItem,
  axis_tracks : Array[GridTrack],
) -> Double {
  let grid_area_size = self.grid_area_size(item, axis_tracks)
  let available_space = size_with_abstract(grid_area_size, self.axis, None)
  let margin_sums = item.margins_axis_sums_with_baseline_shims(
    available_space.width,
  )
  let contribution = item.minimum_contribution_cached(
    self.tree,
    self.leaf_fn,
    self.axis,
    axis_tracks,
    grid_area_size,
    self.inner_node_size,
  )
  contribution + size_get_abstract(margin_sums, self.axis)
}

///|
fn compute_alignment_gutter_adjustment(
  alignment : AlignContent,
  axis_inner_node_size : Double?,
  get_track_size_estimate : (GridTrack, Double?) -> Double?,
  tracks : Array[GridTrack],
) -> Double {
  if tracks.length() <= 1 {
    return 0.0
  }
  let outer_gutter_weight = match alignment.keyword {
    Start | FlexStart | End | FlexEnd | Center | SpaceAround | SpaceEvenly => 1
    Normal | Stretch | SpaceBetween => 0
  }
  let inner_gutter_weight = match alignment.keyword {
    FlexStart | Start | FlexEnd | End | Center | Normal | Stretch => 0
    SpaceBetween | SpaceEvenly => 1
    SpaceAround => 2
  }
  if inner_gutter_weight == 0 {
    return 0.0
  }
  match axis_inner_node_size {
    Some(inner_size) => {
      let mut sum = 0.0
      let mut all_some = true
      for i = 0; i < tracks.length(); i = i + 1 {
        match get_track_size_estimate(tracks[i], Some(inner_size)) {
          Some(s) => sum = sum + s
          None => {
            all_some = false
            break
          }
        }
      }
      let free_space = if all_some { fmax(0.0, inner_size - sum) } else { 0.0 }
      let weighted_count = (tracks.length() - 3) / 2 * inner_gutter_weight +
        2 * outer_gutter_weight
      free_space / weighted_count.to_double() * inner_gutter_weight.to_double()
    }
    None => 0.0
  }
}

///|
fn resolve_item_track_indexes(
  items : Array[GridItem],
  column_counts : TrackCounts,
  row_counts : TrackCounts,
) -> Unit {
  for i = 0; i < items.length(); i = i + 1 {
    let item = items[i]
    item.column_indexes = {
      start: item.column.start.into_track_vec_index(column_counts),
      end: item.column.end.into_track_vec_index(column_counts),
    }
    item.row_indexes = {
      start: item.row.start.into_track_vec_index(row_counts),
      end: item.row.end.into_track_vec_index(row_counts),
    }
  }
}

///|
fn determine_if_item_crosses_flexible_or_intrinsic_tracks(
  items : Array[GridItem],
  columns : Array[GridTrack],
  rows : Array[GridTrack],
) -> Unit {
  for i = 0; i < items.length(); i = i + 1 {
    let item = items[i]
    let c_lo = item.track_range_start(Inline)
    let c_hi = item.track_range_end(Inline)
    let mut cf = false
    let mut ci = false
    for j = c_lo; j < c_hi; j = j + 1 {
      if columns[j].is_flexible() {
        cf = true
      }
      if columns[j].has_intrinsic_sizing_function() {
        ci = true
      }
    }
    item.crosses_flexible_column = cf
    item.crosses_intrinsic_column = ci

    let r_lo = item.track_range_start(Block)
    let r_hi = item.track_range_end(Block)
    let mut rf = false
    let mut ri = false
    for j = r_lo; j < r_hi; j = j + 1 {
      if rows[j].is_flexible() {
        rf = true
      }
      if rows[j].has_intrinsic_sizing_function() {
        ri = true
      }
    }
    item.crosses_flexible_row = rf
    item.crosses_intrinsic_row = ri
  }
}

///|
fn flush_planned_base_size_increases(tracks : Array[GridTrack]) -> Unit {
  for i = 0; i < tracks.length(); i = i + 1 {
    let t = tracks[i]
    t.base_size = t.base_size + t.base_size_planned_increase
    t.base_size_planned_increase = 0.0
  }
}

///|
fn flush_planned_growth_limit_increases(
  tracks : Array[GridTrack],
  set_infinitely_growable : Bool,
) -> Unit {
  for i = 0; i < tracks.length(); i = i + 1 {
    let t = tracks[i]
    if t.growth_limit_planned_increase > 0.0 {
      t.growth_limit = if t.growth_limit == pos_inf {
        t.base_size + t.growth_limit_planned_increase
      } else {
        t.growth_limit + t.growth_limit_planned_increase
      }
      t.infinitely_growable = set_infinitely_growable
    } else {
      t.infinitely_growable = false
    }
    t.growth_limit_planned_increase = 0.0
  }
}

///|
fn initialize_track_sizes(
  axis_tracks : Array[GridTrack],
  axis_inner_node_size : Double?,
) -> Unit {
  for i = 0; i < axis_tracks.length(); i = i + 1 {
    let t = axis_tracks[i]
    t.base_size = t.min_track_sizing_function
      .definite_value(axis_inner_node_size)
      .unwrap_or(0.0)
    t.growth_limit = t.max_track_sizing_function
      .definite_value(axis_inner_node_size)
      .unwrap_or(pos_inf)
    if t.growth_limit < t.base_size {
      t.growth_limit = t.base_size
    }
  }
}

///|
fn resolve_item_baselines(
  tree : TaffyTree,
  leaf_fn : (LayoutInput, NodeId, Style) -> LayoutOutput,
  axis : AbstractAxis,
  items : Array[GridItem],
  inner_node_size : Size[Double?],
) -> Unit {
  let other_axis = axis.other()
  let sorted : Array[GridItem] = []
  for i = 0; i < items.length(); i = i + 1 {
    sorted.push(items[i])
  }
  sorted.sort_by(fn(a, b) {
    a.placement(other_axis).start.val - b.placement(other_axis).start.val
  })

  let mut idx = 0
  let n = sorted.length()
  while idx < n {
    let current_row = sorted[idx].placement(other_axis).start.val
    let mut end_idx = idx + 1
    while end_idx < n &&
          sorted[end_idx].placement(other_axis).start.val == current_row {
      end_idx = end_idx + 1
    }

    let mut baseline_count = 0
    for i = idx; i < end_idx; i = i + 1 {
      if sorted[i].participates_in_baseline_alignment() {
        baseline_count = baseline_count + 1
      }
    }
    if baseline_count <= 1 {
      idx = end_idx
      continue
    }

    for i = idx; i < end_idx; i = i + 1 {
      let item = sorted[i]
      if !item.participates_in_baseline_alignment() {
        continue
      }
      let out = tree.compute_child_layout(leaf_fn, item.node, {
        known_dimensions: Size::none(),
        known_dimensions_are_definite: { width: true, height: true, },
        parent_size: inner_node_size,
        available_space: { width: MinContent, height: MinContent, },
        sizing_mode: InherentSize,
        axis: Both,
        run_mode: PerformLayout,
        vertical_margins_are_collapsible: Line::false_line(),
      })
      let h = out.size.height
      let bl = child_first_baseline(out.baselines.first, h, item.overflow.y).unwrap_or(
        h,
      )
      item.baseline = Some(bl)
    }

    let mut row_max_baseline = neg_inf
    for i = idx; i < end_idx; i = i + 1 {
      let item = sorted[i]
      if item.participates_in_baseline_alignment() {
        let mb = item.baseline.unwrap_or(0.0) +
          item.margin.top.resolve_or_zero(inner_node_size.width)
        if mb > row_max_baseline {
          row_max_baseline = mb
        }
      }
    }

    for i = idx; i < end_idx; i = i + 1 {
      let item = sorted[i]
      if item.participates_in_baseline_alignment() {
        let mb = item.baseline.unwrap_or(0.0) +
          item.margin.top.resolve_or_zero(inner_node_size.width)
        item.baseline_shim = row_max_baseline - mb
        item.known_dimensions_cache = None
      }
    }

    idx = end_idx
  }
}

///|
fn crossed_flex_factor_sum(
  tracks : Array[GridTrack],
  lo : Int32,
  hi : Int32,
) -> Double {
  let mut sum = 0.0
  for i = lo; i < hi; i = i + 1 {
    if tracks[i].is_flexible() {
      sum = sum + tracks[i].flex_factor()
    }
  }
  sum
}

///|
fn distribute_space_up_to_limits(
  space_in : Double,
  tracks : Array[GridTrack],
  lo : Int32,
  hi : Int32,
  track_is_affected : (GridTrack) -> Bool,
  track_proportion : (GridTrack) -> Double,
  track_prop_val : (GridTrack) -> Double,
  track_limit : (GridTrack) -> Double,
) -> Double {
  let threshold = 0.01
  let max_iters = hi - lo + 1
  let mut space = space_in
  for _iter = 0; _iter < max_iters; _iter = _iter + 1 {
    if space <= threshold {
      break
    }
    let mut prop_sum = 0.0
    let mut min_increase_limit = pos_inf
    let mut has_growable = false
    for i = lo; i < hi; i = i + 1 {
      let t = tracks[i]
      let lim = track_limit(t)
      let cur = track_prop_val(t) + t.item_incurred_increase
      if cur < lim && track_is_affected(t) {
        let p = track_proportion(t)
        prop_sum = prop_sum + p
        let candidate = (lim - cur) / p
        if !has_growable || candidate < min_increase_limit {
          min_increase_limit = candidate
          has_growable = true
        }
      }
    }
    if prop_sum == 0.0 || !has_growable {
      break
    }
    let iter_inc = fmin(min_increase_limit, space / prop_sum)
    for i = lo; i < hi; i = i + 1 {
      let t = tracks[i]
      if track_is_affected(t) {
        let inc = iter_inc * track_proportion(t)
        if inc > 0.0 &&
          track_prop_val(t) + t.item_incurred_increase + inc <=
          track_limit(t) + threshold {
          t.item_incurred_increase = t.item_incurred_increase + inc
          space = space - inc
        }
      }
    }
  }
  space
}

///|
fn distribute_item_space_to_base_size_inner(
  space : Double,
  tracks : Array[GridTrack],
  lo : Int32,
  hi : Int32,
  track_is_affected : (GridTrack) -> Bool,
  track_proportion : (GridTrack) -> Double,
  track_limit : (GridTrack) -> Double,
  contrib_type : IntrinsicContributionType,
) -> Unit {
  if space == 0.0 {
    return
  }
  let mut any_affected = false
  let mut track_sizes = 0.0
  for i = lo; i < hi; i = i + 1 {
    if track_is_affected(tracks[i]) {
      any_affected = true
    }
    track_sizes = track_sizes + tracks[i].base_size
  }
  if !any_affected {
    return
  }

  let get_base = fn(t : GridTrack) { t.base_size }
  let extra_space0 = fmax(0.0, space - track_sizes)
  let threshold = 0.000001
  let extra_space = distribute_space_up_to_limits(
    extra_space0, tracks, lo, hi, track_is_affected, track_proportion, get_base,
    track_limit,
  )

  if extra_space > threshold {
    let mut filter_fn : (GridTrack) -> Bool = match contrib_type {
      Minimum => fn(t) { t.max_track_sizing_function.is_intrinsic() }
      Maximum => fn(t) { t.max_track_sizing_function.is_max_or_fit_content() }
    }
    let mut match_count = 0
    for i = lo; i < hi; i = i + 1 {
      let t = tracks[i]
      if track_is_affected(t) && filter_fn(t) {
        match_count = match_count + 1
      }
    }
    if match_count == 0 {
      filter_fn = fn(_) { true }
    }
    let _ = distribute_space_up_to_limits(
      extra_space,
      tracks,
      lo,
      hi,
      fn(t) { track_is_affected(t) && filter_fn(t) },
      track_proportion,
      get_base,
      fn(t) { t.fit_content_limit },
    )
  }

  for i = lo; i < hi; i = i + 1 {
    let t = tracks[i]
    if t.item_incurred_increase > t.base_size_planned_increase {
      t.base_size_planned_increase = t.item_incurred_increase
    }
    t.item_incurred_increase = 0.0
  }
}

///|
fn distribute_item_space_to_base_size(
  is_flex : Bool,
  space : Double,
  tracks : Array[GridTrack],
  lo : Int32,
  hi : Int32,
  track_is_affected : (GridTrack) -> Bool,
  track_limit : (GridTrack) -> Double,
  contrib_type : IntrinsicContributionType,
) -> Unit {
  if is_flex {
    let filter = fn(t : GridTrack) { t.is_flexible() && track_is_affected(t) }
    let mut flex_sum = 0.0
    for i = lo; i < hi; i = i + 1 {
      if filter(tracks[i]) {
        flex_sum = flex_sum + tracks[i].flex_factor()
      }
    }
    if flex_sum > 0.0 {
      distribute_item_space_to_base_size_inner(
        space,
        tracks,
        lo,
        hi,
        filter,
        fn(t) { t.flex_factor() },
        track_limit,
        contrib_type,
      )
    } else {
      distribute_item_space_to_base_size_inner(
        space,
        tracks,
        lo,
        hi,
        filter,
        fn(_) { 1.0 },
        track_limit,
        contrib_type,
      )
    }
  } else {
    distribute_item_space_to_base_size_inner(
      space,
      tracks,
      lo,
      hi,
      track_is_affected,
      fn(_) { 1.0 },
      track_limit,
      contrib_type,
    )
  }
}

///|
fn distribute_item_space_to_growth_limit(
  space : Double,
  tracks : Array[GridTrack],
  lo : Int32,
  hi : Int32,
  track_is_affected : (GridTrack) -> Bool,
) -> Unit {
  if space == 0.0 {
    return
  }
  let mut any_affected = false
  let mut track_sizes = 0.0
  for i = lo; i < hi; i = i + 1 {
    let t = tracks[i]
    if track_is_affected(t) {
      any_affected = true
    }
    track_sizes = track_sizes +
      (if t.growth_limit == pos_inf { t.base_size } else { t.growth_limit })
  }
  if !any_affected {
    return
  }

  let extra_space0 = fmax(0.0, space - track_sizes)
  let gl_or_base = fn(t : GridTrack) {
    if t.growth_limit == pos_inf {
      t.base_size
    } else {
      t.growth_limit
    }
  }
  let extra_space = distribute_space_up_to_limits(
    extra_space0,
    tracks,
    lo,
    hi,
    fn(t) {
      track_is_affected(t) &&
      (t.infinitely_growable || t.growth_limit == pos_inf)
    },
    fn(_) { 1.0 },
    gl_or_base,
    fn(t) { t.fit_content_limit },
  )
  if extra_space > 0.0 {
    let _ = distribute_space_up_to_limits(
      extra_space,
      tracks,
      lo,
      hi,
      track_is_affected,
      fn(_) { 1.0 },
      gl_or_base,
      fn(t) { t.fit_content_limit },
    )
  }
  for i = lo; i < hi; i = i + 1 {
    let t = tracks[i]
    if t.item_incurred_increase > t.growth_limit_planned_increase {
      t.growth_limit_planned_increase = t.item_incurred_increase
    }
    t.item_incurred_increase = 0.0
  }
}

///|
fn resolve_intrinsic_track_sizes(
  tree : TaffyTree,
  leaf_fn : (LayoutInput, NodeId, Style) -> LayoutOutput,
  axis : AbstractAxis,
  axis_tracks : Array[GridTrack],
  other_axis_tracks : Array[GridTrack],
  items : Array[GridItem],
  axis_available_grid_space : AvailableSpace,
  inner_node_size : Size[Double?],
  get_track_size_estimate : (GridTrack, Double?) -> Double?,
) -> Unit {
  let non_flex : Array[GridItem] = []
  let flex_items : Array[GridItem] = []
  let mut needs_sort = false
  for i = 0; i < items.length(); i = i + 1 {
    let it = items[i]
    if it.crosses_flexible_track(axis) {
      flex_items.push(it)
    } else {
      if it.span(axis) > 1 {
        needs_sort = true
      }
      non_flex.push(it)
    }
  }
  if needs_sort {
    non_flex.sort_by(fn(a, b) { a.span(axis) - b.span(axis) })
  }
  let ordered : Array[GridItem] = []
  for i = 0; i < non_flex.length(); i = i + 1 {
    ordered.push(non_flex[i])
  }
  for i = 0; i < flex_items.length(); i = i + 1 {
    ordered.push(flex_items[i])
  }

  let axis_inner_node_size = size_get_abstract(inner_node_size, axis)
  let sizer : IntrinsicSizeMeasurer = {
    tree,
    leaf_fn,
    other_axis_tracks,
    get_track_size_estimate,
    axis,
    inner_node_size,
  }

  let total = ordered.length()
  let mut batch_start = 0
  let mut processed_flex = false
  while !processed_flex && batch_start < total {
    let first = ordered[batch_start]
    let current_span = first.span(axis)
    let is_flex = first.crosses_flexible_track(axis)
    if is_flex {
      processed_flex = true
    }
    let batch_end = if is_flex {
      total
    } else {
      let mut e = batch_start + 1
      while e < total &&
            !ordered[e].crosses_flexible_track(axis) &&
            ordered[e].span(axis) <= current_span {
        e = e + 1
      }
      e
    }

    // Fast path: non-flex items spanning 1 track
    if !is_flex && current_span == 1 {
      for bi = batch_start; bi < batch_end; bi = bi + 1 {
        let item = ordered[bi]
        let track_index = item.placement_indexes(axis).start + 1
        let track = axis_tracks[track_index]
        let new_base_size = match track.min_track_sizing_function {
          MinContent =>
            fmax(
              track.base_size,
              sizer.min_content_contribution(item, axis_tracks),
            )
          MaxContent =>
            fmax(
              track.base_size,
              sizer.max_content_contribution(item, axis_tracks),
            )
          _ if track.min_track_sizing_function.behaves_as_auto(
              axis_inner_node_size,
            ) => {
            let space = match axis_available_grid_space {
              MinContent | MaxContent if !point_get_abstract(
                  item.overflow,
                  axis,
                ).is_scroll_container() => {
                let min_sz = sizer.minimum_contribution(item, axis_tracks)
                let min_c = sizer.min_content_contribution(item, axis_tracks)
                let lim = track.max_track_sizing_function.definite_limit(
                  axis_inner_node_size,
                )
                fmax(f_min_opt(min_c, lim), min_sz)
              }
              _ => sizer.minimum_contribution(item, axis_tracks)
            }
            fmax(track.base_size, space)
          }
          _ => track.base_size
        }
        track.base_size = new_base_size

        let max_fn = track.max_track_sizing_function
        let fc_limit = track.fit_content_limit
        let min_c_opt : Double? = if track.has_intrinsic_sizing_function() {
          Some(sizer.min_content_contribution(item, axis_tracks))
        } else {
          None
        }
        let planned_inc : Double? = if max_fn.is_fit_content() {
          let max_c = fmin(
            sizer.max_content_contribution(item, axis_tracks),
            fc_limit,
          )
          match min_c_opt {
            Some(mc) if !point_get_abstract(item.overflow, axis).is_scroll_container() =>
              Some(fmax(mc, max_c))
            _ => Some(max_c)
          }
        } else if max_fn.is_max_content_alike() ||
          (max_fn.uses_percentage() && axis_inner_node_size is None) {
          Some(sizer.max_content_contribution(item, axis_tracks))
        } else if max_fn.is_intrinsic() {
          min_c_opt
        } else {
          None
        }
        match planned_inc {
          Some(pi) =>
            track.growth_limit_planned_increase = fmax(
              track.growth_limit_planned_increase,
              pi,
            )
          None => ()
        }
      }
      for ti = 0; ti < axis_tracks.length(); ti = ti + 1 {
        let t = axis_tracks[ti]
        if t.growth_limit_planned_increase > 0.0 {
          t.growth_limit = if t.growth_limit == pos_inf {
            t.growth_limit_planned_increase
          } else {
            fmax(t.growth_limit, t.growth_limit_planned_increase)
          }
        }
        t.infinitely_growable = false
        t.growth_limit_planned_increase = 0.0
        if t.growth_limit < t.base_size {
          t.growth_limit = t.base_size
        }
      }
      batch_start = batch_end
      continue
    }

    // 1. Intrinsic minimums
    let has_intrinsic_min = fn(t : GridTrack) {
      t.min_track_sizing_function.definite_value(axis_inner_node_size) is None
    }
    for bi = batch_start; bi < batch_end; bi = bi + 1 {
      let item = ordered[bi]
      if !item.crosses_intrinsic_track(axis) {
        continue
      }
      let is_scroll = point_get_abstract(item.overflow, axis).is_scroll_container()
      let lo = item.track_range_start(axis)
      let hi = item.track_range_end(axis)
      let space = match axis_available_grid_space {
        MinContent | MaxContent if !is_scroll => {
          let min_sz = sizer.minimum_contribution(item, axis_tracks)
          let min_c = sizer.min_content_contribution(item, axis_tracks)
          let lim = item.spanned_track_limit(
            axis, axis_tracks, axis_inner_node_size,
          )
          let limited_min_c = fmax(f_min_opt(min_c, lim), min_sz)
          if is_flex {
            let mut inflex_sum = 0.0
            for ti = lo; ti < hi; ti = ti + 1 {
              if !axis_tracks[ti].is_flexible() {
                inflex_sum = inflex_sum + axis_tracks[ti].base_size
              }
            }
            let scale = fmin(crossed_flex_factor_sum(axis_tracks, lo, hi), 1.0)
            let excess = fmax(limited_min_c - inflex_sum, 0.0)
            fmax(min_sz, inflex_sum + excess * scale)
          } else {
            limited_min_c
          }
        }
        _ => sizer.minimum_contribution(item, axis_tracks)
      }
      if space > 0.0 {
        let lim_fn : (GridTrack) -> Double = if is_scroll {
          fn(t) { t.fit_content_limited_growth_limit() }
        } else {
          fn(t) { t.growth_limit }
        }
        distribute_item_space_to_base_size(
          is_flex,
          space,
          axis_tracks,
          lo,
          hi,
          has_intrinsic_min,
          lim_fn,
          Minimum,
        )
      }
    }
    flush_planned_base_size_increases(axis_tracks)

    // 2. Content-based minimums
    let has_min_or_max_min = fn(t : GridTrack) {
      t.min_track_sizing_function.is_min_or_max_content()
    }
    for bi = batch_start; bi < batch_end; bi = bi + 1 {
      let item = ordered[bi]
      if !item.spans_track_matching(axis, axis_tracks, has_min_or_max_min) {
        continue
      }
      let space = sizer.min_content_contribution(item, axis_tracks)
      if space > 0.0 {
        let lo = item.track_range_start(axis)
        let hi = item.track_range_end(axis)
        let lim_fn : (GridTrack) -> Double = if point_get_abstract(
            item.overflow,
            axis,
          ).is_scroll_container() {
          fn(t) { t.fit_content_limited_growth_limit() }
        } else {
          fn(t) { t.growth_limit }
        }
        distribute_item_space_to_base_size(
          is_flex,
          space,
          axis_tracks,
          lo,
          hi,
          has_min_or_max_min,
          lim_fn,
          Minimum,
        )
      }
    }
    flush_planned_base_size_increases(axis_tracks)

    // 3. Max-content minimums (under MaxContent constraint)
    if axis_available_grid_space == MaxContent {
      let has_auto_min = fn(t : GridTrack) {
        t.min_track_sizing_function.is_auto() &&
        !t.max_track_sizing_function.is_min_content()
      }
      let has_max_min = fn(t : GridTrack) {
        t.min_track_sizing_function.is_max_content()
      }
      for bi = batch_start; bi < batch_end; bi = bi + 1 {
        let item = ordered[bi]
        if !item.spans_track_matching(axis, axis_tracks, fn(t) {
            has_auto_min(t) || has_max_min(t)
          }) {
          continue
        }
        let max_c = sizer.max_content_contribution(item, axis_tracks)
        let lim = item.spanned_track_limit(
          axis, axis_tracks, axis_inner_node_size,
        )
        let mut space = f_min_opt(max_c, lim)
        let lo = item.track_range_start(axis)
        let hi = item.track_range_end(axis)
        if is_flex {
          let mut inflex_sum = 0.0
          for ti = lo; ti < hi; ti = ti + 1 {
            if !axis_tracks[ti].is_flexible() {
              inflex_sum = inflex_sum + axis_tracks[ti].base_size
            }
          }
          let scale = fmin(crossed_flex_factor_sum(axis_tracks, lo, hi), 1.0)
          space = inflex_sum + fmax(space - inflex_sum, 0.0) * scale
        }
        if space > 0.0 {
          let mut any_max = false
          for ti = lo; ti < hi; ti = ti + 1 {
            if has_max_min(axis_tracks[ti]) {
              any_max = true
              break
            }
          }
          if any_max {
            distribute_item_space_to_base_size(
              is_flex,
              space,
              axis_tracks,
              lo,
              hi,
              has_max_min,
              fn(_) { pos_inf },
              Maximum,
            )
          } else {
            distribute_item_space_to_base_size(
              is_flex,
              space,
              axis_tracks,
              lo,
              hi,
              has_auto_min,
              fn(t) { t.fit_content_limited_growth_limit() },
              Maximum,
            )
          }
        }
      }
      flush_planned_base_size_increases(axis_tracks)
    }

    // Max-content minimums (always for max-content min tracks)
    let has_max_min_always = fn(t : GridTrack) {
      t.min_track_sizing_function.is_max_content()
    }
    for bi = batch_start; bi < batch_end; bi = bi + 1 {
      let item = ordered[bi]
      if !item.spans_track_matching(axis, axis_tracks, has_max_min_always) {
        continue
      }
      let space = sizer.max_content_contribution(item, axis_tracks)
      if space > 0.0 {
        let lo = item.track_range_start(axis)
        let hi = item.track_range_end(axis)
        distribute_item_space_to_base_size(
          is_flex,
          space,
          axis_tracks,
          lo,
          hi,
          has_max_min_always,
          fn(t) { t.growth_limit },
          Maximum,
        )
      }
    }
    flush_planned_base_size_increases(axis_tracks)

    // 4. Floor growth limit by base size
    for ti = 0; ti < axis_tracks.length(); ti = ti + 1 {
      let t = axis_tracks[ti]
      if t.growth_limit < t.base_size {
        t.growth_limit = t.base_size
      }
    }

    // 5 & 6. Growth limits for non-flex batches
    if !is_flex {
      let has_intrinsic_max = fn(t : GridTrack) {
        !t.max_track_sizing_function.has_definite_value(axis_inner_node_size)
      }
      for bi = batch_start; bi < batch_end; bi = bi + 1 {
        let item = ordered[bi]
        if !item.spans_track_matching(axis, axis_tracks, has_intrinsic_max) {
          continue
        }
        let space = sizer.min_content_contribution(item, axis_tracks)
        if space > 0.0 {
          let lo = item.track_range_start(axis)
          let hi = item.track_range_end(axis)
          distribute_item_space_to_growth_limit(
            space, axis_tracks, lo, hi, has_intrinsic_max,
          )
        }
      }
      flush_planned_growth_limit_increases(axis_tracks, true)

      let has_max_content_max = fn(t : GridTrack) {
        t.max_track_sizing_function.is_max_content_alike() ||
        (
          t.max_track_sizing_function.uses_percentage() &&
          axis_inner_node_size is None
        )
      }
      for bi = batch_start; bi < batch_end; bi = bi + 1 {
        let item = ordered[bi]
        if !item.spans_track_matching(axis, axis_tracks, has_max_content_max) {
          continue
        }
        let space = sizer.max_content_contribution(item, axis_tracks)
        if space > 0.0 {
          let lo = item.track_range_start(axis)
          let hi = item.track_range_end(axis)
          distribute_item_space_to_growth_limit(
            space, axis_tracks, lo, hi, has_max_content_max,
          )
        }
      }
      flush_planned_growth_limit_increases(axis_tracks, false)
    }

    batch_start = batch_end
  }

  // Step 5: Set remaining infinite growth limits to base_size
  for ti = 0; ti < axis_tracks.length(); ti = ti + 1 {
    if axis_tracks[ti].growth_limit == pos_inf {
      axis_tracks[ti].growth_limit = axis_tracks[ti].base_size
    }
  }
}

///|
fn maximise_tracks(
  axis_tracks : Array[GridTrack],
  axis_available_grid_space : AvailableSpace,
) -> Unit {
  let mut used_space = 0.0
  for i = 0; i < axis_tracks.length(); i = i + 1 {
    used_space = used_space + axis_tracks[i].base_size
  }
  let free_space = avs_compute_free_space(axis_available_grid_space, used_space)
  if free_space == pos_inf {
    for i = 0; i < axis_tracks.length(); i = i + 1 {
      axis_tracks[i].base_size = axis_tracks[i].growth_limit
    }
  } else if free_space > 0.0 {
    let _ = distribute_space_up_to_limits(
      free_space,
      axis_tracks,
      0,
      axis_tracks.length(),
      fn(_) { true },
      fn(_) { 1.0 },
      fn(t) { t.base_size },
      fn(t) { t.fit_content_limited_growth_limit() },
    )
    for i = 0; i < axis_tracks.length(); i = i + 1 {
      let t = axis_tracks[i]
      t.base_size = t.base_size + t.item_incurred_increase
      t.item_incurred_increase = 0.0
    }
  }
}

///|
fn find_size_of_fr(
  tracks : Array[GridTrack],
  lo : Int32,
  hi : Int32,
  space_to_fill : Double,
) -> Double {
  if space_to_fill == 0.0 {
    return 0.0
  }
  let mut hypothetical_fr_size = pos_inf
  let max_iters = hi - lo + 1
  for _iter = 0; _iter < max_iters; _iter = _iter + 1 {
    let mut used_space = 0.0
    let mut naive_flex_sum = 0.0
    for i = lo; i < hi; i = i + 1 {
      let t = tracks[i]
      if t.max_track_sizing_function.is_fr() &&
        t.flex_factor() * hypothetical_fr_size >= t.base_size {
        naive_flex_sum = naive_flex_sum + t.flex_factor()
      } else {
        used_space = used_space + t.base_size
      }
    }
    let leftover = space_to_fill - used_space
    let flex_factor = fmax(naive_flex_sum, 1.0)
    let prev_fr = hypothetical_fr_size
    hypothetical_fr_size = leftover / flex_factor
    let mut valid = true
    for i = lo; i < hi; i = i + 1 {
      let t = tracks[i]
      if t.max_track_sizing_function.is_fr() {
        let ff = t.flex_factor()
        if !(ff * hypothetical_fr_size >= t.base_size ||
          ff * prev_fr < t.base_size) {
          valid = false
          break
        }
      }
    }
    if valid {
      break
    }
  }
  hypothetical_fr_size
}

///|
fn expand_flexible_tracks(
  tree : TaffyTree,
  leaf_fn : (LayoutInput, NodeId, Style) -> LayoutOutput,
  axis : AbstractAxis,
  axis_tracks : Array[GridTrack],
  other_axis_tracks : Array[GridTrack],
  items : Array[GridItem],
  axis_min_size : Double?,
  axis_max_size : Double?,
  axis_avail_for_expansion : AvailableSpace,
  inner_node_size : Size[Double?],
  get_track_size_estimate : (GridTrack, Double?) -> Double?,
) -> Unit {
  let sizer : IntrinsicSizeMeasurer = {
    tree,
    leaf_fn,
    other_axis_tracks,
    get_track_size_estimate,
    axis,
    inner_node_size,
  }
  let n_tracks = axis_tracks.length()
  let flex_fraction = match axis_avail_for_expansion {
    Definite(avail) => {
      let mut used = 0.0
      for i = 0; i < n_tracks; i = i + 1 {
        used = used + axis_tracks[i].base_size
      }
      if avail - used <= 0.0 {
        0.0
      } else {
        find_size_of_fr(axis_tracks, 0, n_tracks, avail)
      }
    }
    MinContent => 0.0
    MaxContent => {
      let mut max_track_fr = 0.0
      let mut has_flex_track = false
      for i = 0; i < n_tracks; i = i + 1 {
        let t = axis_tracks[i]
        if t.max_track_sizing_function.is_fr() {
          let ff = t.flex_factor()
          let v = if ff > 1.0 { t.base_size / ff } else { t.base_size }
          if !has_flex_track || v > max_track_fr {
            max_track_fr = v
            has_flex_track = true
          }
        }
      }
      let mut max_item_fr = 0.0
      let mut has_flex_item = false
      for i = 0; i < items.length(); i = i + 1 {
        let item = items[i]
        if item.crosses_flexible_track(axis) {
          let max_c = sizer.max_content_contribution(item, axis_tracks)
          let lo = item.track_range_start(axis)
          let hi = item.track_range_end(axis)
          let v = find_size_of_fr(axis_tracks, lo, hi, max_c)
          if !has_flex_item || v > max_item_fr {
            max_item_fr = v
            has_flex_item = true
          }
        }
      }
      let ff_cand = fmax(
        if has_flex_track {
          max_track_fr
        } else {
          0.0
        },
        if has_flex_item {
          max_item_fr
        } else {
          0.0
        },
      )
      let mut hypothetical_grid_size = 0.0
      for i = 0; i < n_tracks; i = i + 1 {
        let t = axis_tracks[i]
        if t.max_track_sizing_function.is_fr() {
          hypothetical_grid_size = hypothetical_grid_size +
            fmax(t.base_size, t.flex_factor() * ff_cand)
        } else {
          hypothetical_grid_size = hypothetical_grid_size + t.base_size
        }
      }
      let min_sz = axis_min_size.unwrap_or(0.0)
      let max_sz = axis_max_size.unwrap_or(pos_inf)
      if hypothetical_grid_size < min_sz {
        find_size_of_fr(axis_tracks, 0, n_tracks, min_sz)
      } else if hypothetical_grid_size > max_sz {
        find_size_of_fr(axis_tracks, 0, n_tracks, max_sz)
      } else {
        ff_cand
      }
    }
  }

  for i = 0; i < n_tracks; i = i + 1 {
    let t = axis_tracks[i]
    if t.max_track_sizing_function.is_fr() {
      t.base_size = fmax(t.base_size, t.flex_factor() * flex_fraction)
    }
  }
}

///|
fn stretch_auto_tracks(
  axis_tracks : Array[GridTrack],
  axis_min_size : Double?,
  axis_avail_for_expansion : AvailableSpace,
) -> Unit {
  let mut num_auto = 0
  let mut used_space = 0.0
  for i = 0; i < axis_tracks.length(); i = i + 1 {
    let t = axis_tracks[i]
    if t.max_track_sizing_function.is_auto() {
      num_auto = num_auto + 1
    }
    used_space = used_space + t.base_size
  }
  if num_auto > 0 {
    let free_space = if axis_avail_for_expansion.is_definite() {
      avs_compute_free_space(axis_avail_for_expansion, used_space)
    } else {
      match axis_min_size {
        Some(sz) => sz - used_space
        None => 0.0
      }
    }
    if free_space > 0.0 {
      let extra = free_space / num_auto.to_double()
      for i = 0; i < axis_tracks.length(); i = i + 1 {
        if axis_tracks[i].max_track_sizing_function.is_auto() {
          axis_tracks[i].base_size = axis_tracks[i].base_size + extra
        }
      }
    }
  }
}

///|
fn track_sizing_algorithm(
  tree : TaffyTree,
  leaf_fn : (LayoutInput, NodeId, Style) -> LayoutOutput,
  axis : AbstractAxis,
  axis_min_size : Double?,
  axis_max_size : Double?,
  axis_alignment : AlignContent,
  other_axis_alignment : AlignContent,
  available_grid_space : Size[AvailableSpace],
  inner_node_size : Size[Double?],
  axis_tracks : Array[GridTrack],
  other_axis_tracks : Array[GridTrack],
  items : Array[GridItem],
  get_track_size_estimate : (GridTrack, Double?) -> Double?,
  has_baseline_aligned_item : Bool,
) -> Unit {
  let percentage_basis = match size_get_abstract(inner_node_size, axis) {
    Some(v) => Some(v)
    None => axis_min_size
  }
  initialize_track_sizes(axis_tracks, percentage_basis)

  let axis_inner_node_size = size_get_abstract(inner_node_size, axis)
  for i = 0; i < axis_tracks.length(); i = i + 1 {
    axis_tracks[i].resolve_fit_content_limit(axis_inner_node_size)
  }

  if has_baseline_aligned_item {
    resolve_item_baselines(tree, leaf_fn, axis, items, inner_node_size)
  }

  let mut all_final = true
  for i = 0; i < axis_tracks.length(); i = i + 1 {
    let t = axis_tracks[i]
    if !(t.base_size == t.growth_limit &&
      t.min_track_sizing_function.definite_value(percentage_basis) is Some(_)) {
      all_final = false
      break
    }
  }
  if all_final {
    return
  }

  let gutter_adj = compute_alignment_gutter_adjustment(
    other_axis_alignment,
    size_get_abstract(inner_node_size, axis.other()),
    get_track_size_estimate,
    other_axis_tracks,
  )
  if other_axis_tracks.length() > 3 {
    let mut i = 2
    while i < other_axis_tracks.length() {
      other_axis_tracks[i].content_alignment_adjustment = gutter_adj
      i = i + 2
    }
  }

  resolve_intrinsic_track_sizes(
    tree,
    leaf_fn,
    axis,
    axis_tracks,
    other_axis_tracks,
    items,
    size_get_abstract(available_grid_space, axis),
    inner_node_size,
    get_track_size_estimate,
  )

  maximise_tracks(axis_tracks, size_get_abstract(available_grid_space, axis))

  let avail_for_expansion : AvailableSpace = match
    size_get_abstract(inner_node_size, axis) {
    Some(v) => Definite(v)
    None =>
      match size_get_abstract(available_grid_space, axis) {
        MinContent if axis == Inline => MinContent
        _ => MaxContent
      }
  }

  expand_flexible_tracks(
    tree, leaf_fn, axis, axis_tracks, other_axis_tracks, items, axis_min_size, axis_max_size,
    avail_for_expansion, inner_node_size, get_track_size_estimate,
  )

  if axis_alignment == AlignContent::stretch() {
    stretch_auto_tracks(axis_tracks, axis_min_size, avail_for_expansion)
  }
}
