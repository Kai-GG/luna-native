// CSS Grid track alignment, item alignment/positioning, and absolute grid area resolution
// ported from Taffy (MIT License).

///|
fn align_tracks(
  grid_container_content_box_size : Double,
  padding : Line[Double],
  border : Line[Double],
  tracks : Array[GridTrack],
  track_alignment_style : AlignContent,
  axis_is_reversed : Bool,
) -> Unit {
  let n = tracks.length()
  let mut used_size = 0.0
  for i = 0; i < n; i = i + 1 {
    used_size = used_size + tracks[i].base_size
  }
  let free_space = grid_container_content_box_size - used_size
  let origin = padding.start + border.start

  let mut num_tracks = 0
  let mut idx = 1
  while idx < n {
    if !tracks[idx].is_collapsed {
      num_tracks = num_tracks + 1
    }
    idx = idx + 2
  }

  let track_alignment_base = apply_alignment_fallback(
    free_space, num_tracks, track_alignment_style,
  )
  let track_alignment = if axis_is_reversed {
    track_alignment_base.reversed()
  } else {
    track_alignment_base
  }

  let empty_grid_offset = if num_tracks == 0 {
    compute_alignment_offset(
      free_space, num_tracks, 0.0, track_alignment, false, true,
    )
  } else {
    0.0
  }

  let mut total_offset = origin + empty_grid_offset
  let mut seen_non_collapsed = false
  for step = 0; step < n; step = step + 1 {
    let track = if axis_is_reversed {
      tracks[n - 1 - step]
    } else {
      tracks[step]
    }
    let is_gutter = step % 2 == 0
    let is_non_collapsed = !is_gutter && !track.is_collapsed
    let is_first = is_non_collapsed && !seen_non_collapsed
    let offset = if is_non_collapsed {
      compute_alignment_offset(
        free_space, num_tracks, 0.0, track_alignment, false, is_first,
      )
    } else {
      0.0
    }
    track.offset = total_offset + offset
    total_offset = total_offset + offset + track.base_size
    if is_non_collapsed {
      seen_non_collapsed = true
    }
  }
}

///|
fn grid_relative_offset(
  position : Position,
  inset : Line[Double?],
  direction : Direction,
) -> Double {
  if position != Relative {
    return 0.0
  }
  let rel : Double? = if direction.is_rtl() {
    match inset.end {
      Some(p) => Some(-p)
      None => inset.start
    }
  } else {
    match inset.start {
      Some(p) => Some(p)
      None =>
        match inset.end {
          Some(p) => Some(-p)
          None => None
        }
    }
  }
  rel.unwrap_or(0.0)
}

///|
fn align_item_within_area(
  grid_area : Line[Double],
  alignment_style : AlignSelf,
  resolved_size : Double,
  position : Position,
  inset : Line[Double?],
  margin : Line[Double?],
  baseline_shim : Double,
  direction : Direction,
) -> (Double, Line[Double]) {
  let non_auto_margin : Line[Double] = {
    start: margin.start.unwrap_or(0.0) + baseline_shim,
    end: margin.end.unwrap_or(0.0),
  }
  let grid_area_size = fmax(grid_area.end - grid_area.start, 0.0)
  let free_space = fmax(
    grid_area_size - resolved_size - non_auto_margin.sum(),
    0.0,
  )

  let auto_count = (if margin.start is None { 1 } else { 0 }) +
    (if margin.end is None { 1 } else { 0 })
  let auto_size = if auto_count > 0 {
    free_space / auto_count.to_double()
  } else {
    0.0
  }
  let resolved_margin : Line[Double] = {
    start: margin.start.unwrap_or(auto_size) + baseline_shim,
    end: margin.end.unwrap_or(auto_size),
  }

  let overflows = resolved_size + non_auto_margin.sum() > grid_area_size
  let kw = resolve_self_alignment_safety(alignment_style, overflows)

  let alignment_based_offset = match kw {
    Start | FlexStart | Baseline | Stretch =>
      if direction.is_rtl() {
        grid_area_size - resolved_size - resolved_margin.end
      } else {
        resolved_margin.start
      }
    End | FlexEnd =>
      if direction.is_rtl() {
        resolved_margin.start
      } else {
        grid_area_size - resolved_size - resolved_margin.end
      }
    Center =>
      (
        grid_area_size -
        resolved_size +
        resolved_margin.start -
        resolved_margin.end
      ) /
      2.0
    Normal | SelfStart | SelfEnd =>
      if direction.is_rtl() {
        grid_area_size - resolved_size - resolved_margin.end
      } else {
        resolved_margin.start
      }
  }

  let offset_within_area = if position.is_out_of_flow() {
    match (inset.start, inset.end) {
      (Some(s), Some(e)) =>
        if direction.is_rtl() {
          grid_area_size - e - resolved_size - non_auto_margin.end
        } else {
          s + non_auto_margin.start
        }
      (Some(s), None) => s + non_auto_margin.start
      (None, Some(e)) =>
        grid_area_size - e - resolved_size - non_auto_margin.end
      (None, None) => alignment_based_offset
    }
  } else {
    alignment_based_offset
  }

  (grid_area.start + offset_within_area, resolved_margin)
}

///|
fn align_and_position_item(
  tree : TaffyTree,
  leaf_fn : (LayoutInput, NodeId, Style) -> LayoutOutput,
  node : NodeId,
  order : Int32,
  grid_area : Rect[Double],
  containing_block_size : Size[Double],
  container_justify_items : AlignItems,
  container_align_items : AlignItems,
  baseline_shim : Double,
  direction : Direction,
  padding_box_inset : Rect[Double],
  overflow_container : ScrollableOverflowContainer,
  bubbled_candidates : Array[OofCandidate],
) -> (Rect[Double], Double, Double, Double?) {
  let grid_area_size : Size[Double] = {
    width: grid_area.right - grid_area.left,
    height: grid_area.bottom - grid_area.top,
  }
  let style = tree.get_style(node)
  let overflow = style.overflow
  let contain = style.contain
  let scrollbar_width = style.scrollbar_width
  let aspect_ratio = style.aspect_ratio
  let is_replaced = style.item_is_replaced
  let item_direction = style.direction
  let justify_self = style.justify_self
    .unwrap_or(container_justify_items)
    .resolve_self_relative(item_direction, direction, true)
  let align_self = style.align_self
    .unwrap_or(container_align_items)
    .resolve_self_relative(item_direction, direction, false)
  let position = style.position
  let inset_horizontal = style.inset
    .horizontal_components()
    .map(fn(s) { s.resolve_to_option(containing_block_size.width) })
  let inset_vertical = style.inset
    .vertical_components()
    .map(fn(s) { s.resolve_to_option(containing_block_size.height) })
  let padding = resolve_rect_lp_or_zero(
    style.padding,
    Some(containing_block_size.width),
  )
  let border = resolve_rect_lp_or_zero(
    style.border,
    Some(containing_block_size.width),
  )
  let pb_size = padding.add(border).sum_axes()
  let box_sizing_adj = if style.box_sizing == ContentBox {
    pb_size
  } else {
    Size::zero()
  }

  let cb_opt : Size[Double?] = {
    width: Some(containing_block_size.width),
    height: Some(containing_block_size.height),
  }
  let size_style = style.size
  let inherent_size = size_opt_add_f(
    resolve_size_dim(size_style, cb_opt).maybe_apply_aspect_ratio(aspect_ratio),
    box_sizing_adj,
  )
  let min_size = size_opt_max_f(
    size_opt_add_f(resolve_size_lpa(style.min_size, cb_opt), box_sizing_adj).or({
        width: Some(pb_size.width),
        height: Some(pb_size.height),
      },
    ),
    pb_size,
  ).maybe_apply_aspect_ratio(aspect_ratio)
  let max_size = size_opt_add_f(
    resolve_size_lpa(style.max_size, cb_opt).maybe_apply_aspect_ratio(
      aspect_ratio,
    ),
    box_sizing_adj,
  )

  let align_h = match justify_self.keyword {
    Normal =>
      if inherent_size.width is Some(_) ||
        size_style.width.is_sizing_keyword() ||
        is_replaced {
        AlignItems::start()
      } else {
        AlignItems::stretch()
      }
    _ => justify_self
  }
  let align_v = match align_self.keyword {
    Normal =>
      if inherent_size.height is Some(_) ||
        size_style.height.is_sizing_keyword() ||
        aspect_ratio is Some(_) ||
        is_replaced {
        AlignItems::start()
      } else {
        AlignItems::stretch()
      }
    _ => align_self
  }

  let margin = style.margin.map(fn(m) {
    m.resolve_to_option(containing_block_size.width)
  })
  let area_minus_margins : Size[Double] = {
    width: fmax(
      grid_area_size.width -
      margin.left.unwrap_or(0.0) -
      margin.right.unwrap_or(0.0),
      0.0,
    ),
    height: fmax(
      grid_area_size.height -
      margin.top.unwrap_or(0.0) -
      margin.bottom.unwrap_or(0.0) -
      baseline_shim,
      0.0,
    ),
  }

  let kw_width : SizingKeywordResolution? = if inherent_size.width is None {
    resolve_sizing_keyword(
      size_style.width,
      Some(area_minus_margins.width),
      Some(containing_block_size.width),
    )
  } else {
    None
  }
  let kw_height : SizingKeywordResolution? = if inherent_size.height is None {
    resolve_sizing_keyword(
      size_style.height,
      Some(area_minus_margins.height),
      Some(containing_block_size.height),
    )
  } else {
    None
  }

  let kw_measured : Size[Double?] = match (kw_width, kw_height) {
    (Some(Measure(av_w)), Some(Measure(av_h))) if !position.is_out_of_flow() => {
      let m = tree.measure_child_size_both(
        leaf_fn,
        node,
        Size::none(),
        cb_opt,
        { width: av_w, height: av_h, },
        InherentSize,
        Line::false_line(),
      )
      { width: Some(m.width), height: Some(m.height), }
    }
    _ => Size::none()
  }

  let width0 : Double? = match inherent_size.width {
    Some(w) => Some(w)
    None =>
      if position.is_out_of_flow() &&
        inset_horizontal.start is Some(_) &&
        inset_horizontal.end is Some(_) {
        Some(
          fmax(
            area_minus_margins.width -
            inset_horizontal.start.unwrap() -
            inset_horizontal.end.unwrap(),
            0.0,
          ),
        )
      } else {
        match kw_width {
          Some(Exact(w)) => Some(w)
          Some(Measure(av_w)) =>
            match kw_measured.width {
              Some(w) => Some(w)
              None =>
                Some(
                  tree.measure_child_size(
                    leaf_fn,
                    node,
                    Size::none(),
                    cb_opt,
                    {
                      width: av_w,
                      height: Definite(area_minus_margins.height),
                    },
                    InherentSize,
                    Horizontal,
                    Line::false_line(),
                  ),
                )
            }
          None =>
            if margin.left is Some(_) &&
              margin.right is Some(_) &&
              align_h == AlignItems::stretch() &&
              !position.is_out_of_flow() {
              Some(area_minus_margins.width)
            } else {
              None
            }
        }
      }
  }
  let after_w = Size::new(width0, inherent_size.height).maybe_apply_aspect_ratio(
    aspect_ratio,
  )

  let mut height_is_definite = true
  let height0 : Double? = match after_w.height {
    Some(h) => Some(h)
    None =>
      if position.is_out_of_flow() &&
        inset_vertical.start is Some(_) &&
        inset_vertical.end is Some(_) {
        Some(
          fmax(
            area_minus_margins.height -
            inset_vertical.start.unwrap() -
            inset_vertical.end.unwrap(),
            0.0,
          ),
        )
      } else {
        match kw_height {
          Some(Exact(h)) => Some(h)
          Some(Measure(av_h)) => {
            height_is_definite = false
            match kw_measured.height {
              Some(h) => Some(h)
              None => {
                let av_w : AvailableSpace = match after_w.width {
                  Some(w) => Definite(w)
                  None => Definite(area_minus_margins.width)
                }
                Some(
                  tree.measure_child_size(
                    leaf_fn,
                    node,
                    { width: after_w.width, height: None, },
                    cb_opt,
                    { width: av_w, height: av_h, },
                    InherentSize,
                    Vertical,
                    Line::false_line(),
                  ),
                )
              }
            }
          }
          None =>
            if margin.top is Some(_) &&
              margin.bottom is Some(_) &&
              align_v == AlignItems::stretch() &&
              !position.is_out_of_flow() {
              Some(area_minus_margins.height)
            } else {
              None
            }
        }
      }
  }
  let clamped = size_opt_clamp_opt(
    Size::new(after_w.width, height0).maybe_apply_aspect_ratio(aspect_ratio),
    min_size,
    max_size,
  )

  let size_input : Size[Double?] = if position.is_out_of_flow() &&
    (clamped.width is None || clamped.height is None) {
    let m = tree.measure_child_size_both(
      leaf_fn,
      node,
      clamped,
      cb_opt,
      {
        width: Definite(area_minus_margins.width),
        height: Definite(area_minus_margins.height),
      },
      InherentSize,
      Line::false_line(),
    )
    { width: Some(m.width), height: Some(m.height), }
  } else {
    clamped
  }

  let layout_output = tree.compute_child_layout(leaf_fn, node, {
    run_mode: PerformLayout,
    sizing_mode: InherentSize,
    axis: Both,
    known_dimensions: size_input,
    known_dimensions_are_definite: { width: true, height: height_is_definite, },
    parent_size: cb_opt,
    available_space: {
      width: Definite(area_minus_margins.width),
      height: Definite(area_minus_margins.height),
    },
    vertical_margins_are_collapsible: Line::false_line(),
  })

  let final_size = size_f_clamp_opt(
    size_input.unwrap_or(layout_output.size),
    min_size,
    max_size,
  )

  let (x_base, x_margin) = align_item_within_area(
    { start: grid_area.left, end: grid_area.right, },
    align_h,
    final_size.width,
    position,
    inset_horizontal,
    margin.horizontal_components(),
    0.0,
    direction,
  )
  let (y_without_rel, y_margin) = align_item_within_area(
    { start: grid_area.top, end: grid_area.bottom, },
    align_v,
    final_size.height,
    position,
    inset_vertical,
    margin.vertical_components(),
    baseline_shim,
    Ltr,
  )
  let x = x_base + grid_relative_offset(position, inset_horizontal, direction)
  let y = y_without_rel + grid_relative_offset(position, inset_vertical, Ltr)

  let scrollbar_size : Size[Double] = {
    width: if overflow.y == Scroll {
      scrollbar_width
    } else {
      0.0
    },
    height: if overflow.x == Scroll {
      scrollbar_width
    } else {
      0.0
    },
  }
  let resolved_margin : Rect[Double] = {
    left: x_margin.start,
    right: x_margin.end,
    top: y_margin.start,
    bottom: y_margin.end,
  }

  let item_cands = layout_output.oof_candidates
  layout_output.oof_candidates = []
  for i = 0; i < item_cands.length(); i = i + 1 {
    bubbled_candidates.push(item_cands[i].translate({ x, y, }))
  }

  tree.set_unrounded_layout(node, {
    order,
    location: { x, y, },
    size: final_size,
    scrollable_overflow_rect: layout_output.scrollable_overflow_rect,
    scrollbar_size,
    padding,
    border,
    margin: resolved_margin,
  })

  let contribution = compute_scrollable_overflow_contribution(
    { x: x - padding_box_inset.left, y: y - padding_box_inset.top, },
    final_size,
    layout_output.scrollable_overflow_rect.rect,
    border,
    overflow,
    contain,
    overflow_container,
    resolved_margin,
  )
  let baseline = child_first_baseline(
    layout_output.baselines.first,
    final_size.height,
    overflow.y,
  )
  (contribution, y_without_rel, final_size.height, baseline)
}

// ---------------------------------------------------------------------------
// Detailed grid track info & out-of-flow grid area resolution
// ---------------------------------------------------------------------------

///|
priv struct CollapsedRange {
  start : Int32
  mut end : Int32
}

///|
priv struct DetailedGridTracksInfo {
  negative_implicit_tracks : Int32
  explicit_tracks : Int32
  positive_implicit_tracks : Int32
  positions : Array[Line[Double]]
  collapsed_tracks : Array[CollapsedRange]
  empty_axis_line : Double?
}

///|
fn DetailedGridTracksInfo::from_tracks(
  tc : TrackCounts,
  grid_tracks : Array[GridTrack],
) -> DetailedGridTracksInfo {
  let positions : Array[Line[Double]] = []
  let collapsed_tracks : Array[CollapsedRange] = []
  for i = 0; i < grid_tracks.length(); i = i + 1 {
    let t = grid_tracks[i]
    if t.kind == Track {
      if t.is_collapsed {
        let idx = positions.length()
        let clen = collapsed_tracks.length()
        if clen > 0 && collapsed_tracks[clen - 1].end == idx {
          collapsed_tracks[clen - 1].end = idx + 1
        } else {
          collapsed_tracks.push({ start: idx, end: idx + 1, })
        }
      }
      positions.push({ start: t.offset, end: t.offset + t.base_size, })
    }
  }
  let empty_axis_line : Double? = if positions.is_empty() &&
    !grid_tracks.is_empty() {
    Some(grid_tracks[0].offset)
  } else {
    None
  }
  {
    negative_implicit_tracks: tc.negative_implicit,
    explicit_tracks: tc.explicit,
    positive_implicit_tracks: tc.positive_implicit,
    positions,
    collapsed_tracks,
    empty_axis_line,
  }
}

///|
fn DetailedGridTracksInfo::absolute_track_edge(
  self : DetailedGridTracksInfo,
  index : Int32,
  is_start : Bool,
  is_reversed : Bool,
) -> Double {
  let mut matched_range : CollapsedRange? = None
  for i = 0; i < self.collapsed_tracks.length(); i = i + 1 {
    let r = self.collapsed_tracks[i]
    if r.start <= index && index < r.end {
      matched_range = Some(r)
      break
    }
    if r.start > index {
      break
    }
  }
  let track = match matched_range {
    Some(r) => {
      let adj = if is_start { r.end } else { r.start - 1 }
      if adj >= 0 && adj < self.positions.length() {
        self.positions[adj]
      } else {
        self.positions[index]
      }
    }
    None => self.positions[index]
  }
  if is_start != is_reversed {
    track.start
  } else {
    track.end
  }
}

///|
fn DetailedGridTracksInfo::resolve_absolute_grid_axis(
  self : DetailedGridTracksInfo,
  placement : Line[GridPlacement],
  resolver : NamedLineResolver,
  axis : GridAreaAxis,
  padding_start : Double,
  padding_end : Double,
  is_reversed : Bool,
) -> Line[Double] {
  let tc = TrackCounts::from_raw(
    self.negative_implicit_tracks,
    self.explicit_tracks,
    self.positive_implicit_tracks,
  )
  let min_line = -tc.negative_implicit
  let max_line = tc.explicit + tc.positive_implicit
  let oz = non_named_line_into_oz(
    resolver.resolve_line_names(placement, axis),
    self.explicit_tracks,
  )
  let abs_lines = oz_placement_resolve_absolute(oz)
  let start_idx : Int32? = match abs_lines.start {
    Some(l) if l.val >= min_line && l.val <= max_line =>
      match l.try_into_track_vec_index(tc) {
        Some(idx) => Some(idx / 2)
        None => None
      }
    _ => None
  }
  let end_idx : Int32? = match abs_lines.end {
    Some(l) if l.val >= min_line && l.val <= max_line =>
      match l.try_into_track_vec_index(tc) {
        Some(idx) => Some(idx / 2)
        None => None
      }
    _ => None
  }
  let plen = self.positions.length()
  let start_pos = match start_idx {
    Some(line) =>
      if line < plen {
        self.absolute_track_edge(line, true, is_reversed)
      } else if plen > 0 {
        let last = self.positions[plen - 1]
        if is_reversed {
          last.start
        } else {
          last.end
        }
      } else {
        self.empty_axis_line.unwrap_or(
          if is_reversed {
            padding_end
          } else {
            padding_start
          },
        )
      }
    None => if is_reversed { padding_end } else { padding_start }
  }
  let end_pos = match end_idx {
    Some(line) =>
      if line > 0 && line - 1 < plen {
        self.absolute_track_edge(line - 1, false, is_reversed)
      } else if plen > 0 {
        let first = self.positions[0]
        if is_reversed {
          first.end
        } else {
          first.start
        }
      } else {
        self.empty_axis_line.unwrap_or(
          if is_reversed {
            padding_start
          } else {
            padding_end
          },
        )
      }
    None => if is_reversed { padding_start } else { padding_end }
  }
  if is_reversed {
    { start: fmin(start_pos, end_pos), end: start_pos, }
  } else {
    { start: start_pos, end: fmax(start_pos, end_pos), }
  }
}

///|
priv struct DetailedGridInfo {
  rows : DetailedGridTracksInfo
  columns : DetailedGridTracksInfo
  resolver : NamedLineResolver
}

///|
fn DetailedGridInfo::resolve_absolute_grid_area(
  self : DetailedGridInfo,
  grid_row : Line[GridPlacement],
  grid_column : Line[GridPlacement],
  direction : Direction,
  padding_box : Rect[Double],
) -> Rect[Double] {
  let cols = self.columns.resolve_absolute_grid_axis(
    grid_column,
    self.resolver,
    Column,
    padding_box.left,
    padding_box.right,
    direction.is_rtl(),
  )
  let rows = self.rows.resolve_absolute_grid_axis(
    grid_row,
    self.resolver,
    Row,
    padding_box.top,
    padding_box.bottom,
    false,
  )
  { left: cols.start, right: cols.end, top: rows.start, bottom: rows.end, }
}

///|
fn line_as_start_edge(tracks : Array[GridTrack], index : Int32) -> Double {
  if index + 1 < tracks.length() {
    tracks[index + 1].offset
  } else {
    tracks[index].offset
  }
}

///|
fn line_as_end_edge(tracks : Array[GridTrack], index : Int32) -> Double {
  if index == 0 {
    if tracks.length() > 1 {
      tracks[1].offset
    } else {
      tracks[0].offset
    }
  } else {
    tracks[index].offset
  }
}

///|
fn rtl_line_as_start_edge(tracks : Array[GridTrack], index : Int32) -> Double {
  if tracks.length() > index + 1 {
    tracks[index].offset
  } else if index == 0 {
    tracks[0].offset
  } else {
    tracks[index - 1].offset
  }
}

///|
fn rtl_line_as_end_edge(tracks : Array[GridTrack], index : Int32) -> Double {
  if index == 0 {
    tracks[0].offset
  } else {
    tracks[index - 1].offset
  }
}

///|
fn resolve_static_position_grid_area(
  child_style : Style,
  name_resolver : NamedLineResolver,
  final_row_counts : TrackCounts,
  final_col_counts : TrackCounts,
  rows : Array[GridTrack],
  columns : Array[GridTrack],
  direction : Direction,
  border : Rect[Double],
  scrollbar_gutter : Point[Double],
  container_border_box : Size[Double],
) -> Rect[Double] {
  let col_abs = oz_placement_resolve_absolute(
    non_named_line_into_oz(
      name_resolver.resolve_column_names(child_style.grid_column),
      final_col_counts.explicit,
    ),
  )
  let col_start : Int32? = match col_abs.start {
    Some(l) => l.try_into_track_vec_index(final_col_counts)
    None => None
  }
  let col_end : Int32? = match col_abs.end {
    Some(l) => l.try_into_track_vec_index(final_col_counts)
    None => None
  }
  let row_abs = oz_placement_resolve_absolute(
    non_named_line_into_oz(
      name_resolver.resolve_row_names(child_style.grid_row),
      final_row_counts.explicit,
    ),
  )
  let row_start : Int32? = match row_abs.start {
    Some(l) => l.try_into_track_vec_index(final_row_counts)
    None => None
  }
  let row_end : Int32? = match row_abs.end {
    Some(l) => l.try_into_track_vec_index(final_row_counts)
    None => None
  }

  let (left, right) = if direction.is_rtl() {
    (
      match col_end {
        Some(idx) => rtl_line_as_end_edge(columns, idx)
        None => border.left + scrollbar_gutter.x
      },
      match col_start {
        Some(idx) => rtl_line_as_start_edge(columns, idx)
        None => container_border_box.width - border.right
      },
    )
  } else {
    (
      match col_start {
        Some(idx) => line_as_start_edge(columns, idx)
        None => border.left
      },
      match col_end {
        Some(idx) => line_as_end_edge(columns, idx)
        None => container_border_box.width - border.right - scrollbar_gutter.x
      },
    )
  }
  let top = match row_start {
    Some(idx) => line_as_start_edge(rows, idx)
    None => border.top
  }
  let bottom = match row_end {
    Some(idx) => line_as_end_edge(rows, idx)
    None => container_border_box.height - border.bottom - scrollbar_gutter.y
  }
  { left, right, top, bottom, }
}
