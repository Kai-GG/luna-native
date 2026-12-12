// Top-level CSS Grid layout algorithm ported from Taffy (MIT License).

///|
priv struct GridContainerConstants {
  direction : Direction
  contain : Contain
  containing_block_claims : ContainingBlockClaims
  padding : Rect[Double]
  border : Rect[Double]
  padding_border_size : Size[Double]
  min_size : Size[Double?]
  max_size : Size[Double?]
  preferred_size : Size[Double?]
  scrollbar_gutter : Point[Double]
  is_scroll_container : Bool
  content_box_inset : Rect[Double]
  align_content : AlignContent
  justify_content : AlignContent
  align_items : AlignItems
  justify_items : AlignItems
  available_grid_space : Size[AvailableSpace]
  outer_node_size : Size[Double?]
  inner_min_size : Size[Double?]
  inner_max_size : Size[Double?]
  inner_node_size : Size[Double?]
}

///|
fn compute_grid_container_constants(
  style : Style,
  inputs : LayoutInput,
) -> GridContainerConstants {
  let known_dimensions = inputs.known_dimensions
  let parent_size = inputs.parent_size
  let available_space = inputs.available_space

  let direction = style.direction
  let contain = style.contain
  let containing_block_claims = style.is_containing_block()
  let aspect_ratio = style.aspect_ratio
  let padding = resolve_rect_lp_or_zero(style.padding, parent_size.width)
  let border = resolve_rect_lp_or_zero(style.border, parent_size.width)
  let padding_border = padding.add(border)
  let padding_border_size = padding_border.sum_axes()
  let box_sizing_adj = if style.box_sizing == ContentBox {
    padding_border_size
  } else {
    Size::zero()
  }

  let min_size = size_opt_add_f(
    resolve_size_lpa(style.min_size, parent_size).maybe_apply_aspect_ratio(
      aspect_ratio,
    ),
    box_sizing_adj,
  )
  let max_size = size_opt_add_f(
    resolve_size_lpa(style.max_size, parent_size).maybe_apply_aspect_ratio(
      aspect_ratio,
    ),
    box_sizing_adj,
  )
  let preferred_size : Size[Double?] = if inputs.sizing_mode == InherentSize {
    size_opt_add_f(
      resolve_size_dim(style.size, parent_size).maybe_apply_aspect_ratio(
        aspect_ratio,
      ),
      box_sizing_adj,
    )
  } else {
    Size::none()
  }

  let scrollbar_gutter : Point[Double] = {
    x: if style.overflow.y == Scroll {
      style.scrollbar_width
    } else {
      0.0
    },
    y: if style.overflow.x == Scroll {
      style.scrollbar_width
    } else {
      0.0
    },
  }
  let is_scroll_container = style.overflow.x.is_scroll_container() ||
    style.overflow.y.is_scroll_container()
  let content_box_inset : Rect[Double] = {
    left: padding_border.left +
    (if direction.is_rtl() { scrollbar_gutter.x } else { 0.0 }),
    right: padding_border.right +
    (if direction.is_rtl() { 0.0 } else { scrollbar_gutter.x }),
    top: padding_border.top,
    bottom: padding_border.bottom + scrollbar_gutter.y,
  }

  let align_content = style.grid_align_content(Block)
  let justify_content = style.grid_align_content(Inline)
  let align_items = style.align_items
  let justify_items = style.justify_items

  let base_size = known_dimensions.or(preferred_size)
  let constrained_w = avs_max_f(
    avs_clamp_opt(
      match base_size.width {
        Some(v) => Definite(v)
        None => available_space.width
      },
      min_size.width,
      max_size.width,
    ),
    padding_border_size.width,
  )
  let constrained_h = avs_max_f(
    avs_clamp_opt(
      match base_size.height {
        Some(v) => Definite(v)
        None => available_space.height
      },
      min_size.height,
      max_size.height,
    ),
    padding_border_size.height,
  )
  let available_grid_space : Size[AvailableSpace] = {
    width: constrained_w.map_definite_value(fn(s) {
      s - content_box_inset.horizontal_axis_sum()
    }),
    height: constrained_h.map_definite_value(fn(s) {
      s - content_box_inset.vertical_axis_sum()
    }),
  }

  let outer_node_size = size_opt_max_f(
    size_opt_clamp_opt(base_size, min_size, max_size),
    padding_border_size,
  )
  let cbi_sum = content_box_inset.sum_axes()
  let inner_min_size = size_opt_sub_f(min_size, cbi_sum)
  let inner_max_size = size_opt_sub_f(max_size, cbi_sum)
  let inner_node_size = size_opt_sub_f(outer_node_size, cbi_sum)

  {
    direction,
    contain,
    containing_block_claims,
    padding,
    border,
    padding_border_size,
    min_size,
    max_size,
    preferred_size,
    scrollbar_gutter,
    is_scroll_container,
    content_box_inset,
    align_content,
    justify_content,
    align_items,
    justify_items,
    available_grid_space,
    outer_node_size,
    inner_min_size,
    inner_max_size,
    inner_node_size,
  }
}

///|
fn sum_track_base_sizes(tracks : Array[GridTrack]) -> Double {
  let mut sum = 0.0
  for i = 0; i < tracks.length(); i = i + 1 {
    sum = sum + tracks[i].base_size
  }
  sum
}

///|
fn compute_grid_layout(
  tree : TaffyTree,
  leaf_fn : (LayoutInput, NodeId, Style) -> LayoutOutput,
  node : NodeId,
  inputs : LayoutInput,
) -> LayoutOutput {
  let style = tree.get_style(node)
  let c = compute_grid_container_constants(style, inputs)
  let direction = c.direction
  let contain = c.contain
  let containing_block_claims = c.containing_block_claims
  let padding = c.padding
  let border = c.border
  let padding_border_size = c.padding_border_size
  let min_size = c.min_size
  let max_size = c.max_size
  let preferred_size = c.preferred_size
  let scrollbar_gutter = c.scrollbar_gutter
  let is_scroll_container = c.is_scroll_container
  let content_box_inset = c.content_box_inset
  let align_content = c.align_content
  let justify_content = c.justify_content
  let align_items = c.align_items
  let justify_items = c.justify_items
  let available_grid_space = c.available_grid_space
  let outer_node_size = c.outer_node_size
  let inner_min_size = c.inner_min_size
  let inner_max_size = c.inner_max_size
  let mut inner_node_size : Size[Double?] = {
    width: c.inner_node_size.width,
    height: c.inner_node_size.height,
  }

  if inputs.run_mode == ComputeSize {
    match (outer_node_size.width, outer_node_size.height) {
      (Some(w), Some(h)) =>
        return LayoutOutput::from_outer_size({ width: w, height: h, })
      _ => ()
    }
    if inputs.axis == Horizontal {
      match outer_node_size.width {
        Some(w) =>
          return LayoutOutput::from_outer_size({ width: w, height: 0.0, })
        None => ()
      }
    }
  }

  // 2. Resolve the explicit grid
  let auto_fit_container_size = size_opt_sub_f(
    size_opt_max_f(
      size_opt_clamp_opt(
        outer_node_size.or(max_size).or(min_size),
        min_size,
        max_size,
      ),
      padding_border_size,
    ),
    content_box_inset.sum_axes(),
  )
  let auto_fit_strat_w : AutoRepeatStrategy = match
    outer_node_size.or(max_size).width {
    Some(_) => MaxRepetitionsThatDoNotOverflow
    None => MinRepetitionsThatDoOverflow
  }
  let auto_fit_strat_h : AutoRepeatStrategy = match
    outer_node_size.or(max_size).height {
    Some(_) => MaxRepetitionsThatDoNotOverflow
    None => MinRepetitionsThatDoOverflow
  }

  let (col_auto_rep_count, template_col_count) = compute_explicit_grid_size_in_axis(
    style,
    auto_fit_container_size.width,
    auto_fit_strat_w,
    Horizontal,
  )
  let (row_auto_rep_count, template_row_count) = compute_explicit_grid_size_in_axis(
    style,
    auto_fit_container_size.height,
    auto_fit_strat_h,
    Vertical,
  )

  let name_resolver = NamedLineResolver::new(
    style, col_auto_rep_count, row_auto_rep_count,
  )
  let explicit_col_count = min_int(
    max_int(template_col_count, name_resolver.area_column_count),
    max_grid_tracks,
  )
  let explicit_row_count = min_int(
    max_int(template_row_count, name_resolver.area_row_count),
    max_grid_tracks,
  )
  name_resolver.explicit_column_count = explicit_col_count
  name_resolver.explicit_row_count = explicit_row_count

  // 3. Collect in-flow items and resolve named lines
  let child_count = tree.child_count(node)
  let items : Array[GridItem] = []
  let placements : Array[ItemPlacement] = []
  for index = 0; index < child_count; index = index + 1 {
    let child_node = tree.get_child_id(node, index)
    let child_style = tree.get_style(child_node)
    if child_style.display == None || child_style.position.is_out_of_flow() {
      continue
    }
    placements.push({
      horizontal: non_named_line_into_oz(
        name_resolver.resolve_column_names(child_style.grid_column),
        explicit_col_count,
      ),
      vertical: non_named_line_into_oz(
        name_resolver.resolve_row_names(child_style.grid_row),
        explicit_row_count,
      ),
    })
    items.push(
      GridItem::new(child_node, child_style, align_items, justify_items, index),
    )
  }

  // 4. Implicit grid estimate & 5. Placement
  let (est_col_counts, est_row_counts) = compute_grid_size_estimate(
    explicit_col_count, explicit_row_count, placements,
  )
  let cell_occupancy_matrix = CellOccupancyMatrix::with_track_counts(
    est_col_counts, est_row_counts,
  )
  place_grid_items(
    cell_occupancy_matrix,
    items,
    placements,
    style.grid_auto_flow,
  )
  let final_col_counts = cell_occupancy_matrix.columns
  let final_row_counts = cell_occupancy_matrix.rows

  // 5b. Initialize tracks
  let columns : Array[GridTrack] = []
  let rows : Array[GridTrack] = []
  initialize_grid_tracks(
    columns,
    final_col_counts,
    style,
    Horizontal,
    col_auto_rep_count,
    fn(ci) { cell_occupancy_matrix.column_is_occupied(ci) },
  )
  initialize_grid_tracks(
    rows,
    final_row_counts,
    style,
    Vertical,
    row_auto_rep_count,
    fn(ri) { cell_occupancy_matrix.row_is_occupied(ri) },
  )

  // 6. Track Sizing
  resolve_item_track_indexes(items, final_col_counts, final_row_counts)
  determine_if_item_crosses_flexible_or_intrinsic_tracks(items, columns, rows)

  let mut has_baseline_aligned_item = false
  for i = 0; i < items.length(); i = i + 1 {
    if items[i].participates_in_baseline_alignment() {
      has_baseline_aligned_item = true
      break
    }
  }

  track_sizing_algorithm(
    tree,
    leaf_fn,
    Inline,
    inner_min_size.width,
    inner_max_size.width,
    justify_content,
    align_content,
    available_grid_space,
    inner_node_size,
    columns,
    rows,
    items,
    fn(track, parent_sz) {
      track.max_track_sizing_function.definite_value(parent_sz)
    },
    has_baseline_aligned_item,
  )
  let initial_column_sum = sum_track_base_sizes(columns)
  if inner_node_size.width is None {
    inner_node_size.width = Some(initial_column_sum)
  }

  if inputs.run_mode == ComputeSize && inputs.axis == Horizontal {
    let w = fmax(
      f_clamp_opt(
        initial_column_sum + content_box_inset.horizontal_axis_sum(),
        min_size.width,
        max_size.width,
      ),
      padding_border_size.width,
    )
    return LayoutOutput::from_outer_size({ width: w, height: 0.0, })
  }

  for i = 0; i < items.length(); i = i + 1 {
    items[i].grid_area_size_cache = None
  }

  track_sizing_algorithm(
    tree,
    leaf_fn,
    Block,
    inner_min_size.height,
    inner_max_size.height,
    align_content,
    justify_content,
    available_grid_space,
    inner_node_size,
    rows,
    columns,
    items,
    fn(track, _) { Some(track.base_size) },
    false,
  )
  let initial_row_sum = sum_track_base_sizes(rows)

  // Compute container size
  let resolved_style_size = inputs.known_dimensions.or(preferred_size)
  let container_border_box : Size[Double] = {
    width: fmax(
      f_clamp_opt(
        resolved_style_size.width.unwrap_or(
          initial_column_sum + content_box_inset.horizontal_axis_sum(),
        ),
        min_size.width,
        max_size.width,
      ),
      padding_border_size.width,
    ),
    height: fmax(
      f_clamp_opt(
        resolved_style_size.height.unwrap_or(
          initial_row_sum + content_box_inset.vertical_axis_sum(),
        ),
        min_size.height,
        max_size.height,
      ),
      padding_border_size.height,
    ),
  }
  let container_content_box : Size[Double] = {
    width: fmax(
      0.0,
      container_border_box.width - content_box_inset.horizontal_axis_sum(),
    ),
    height: fmax(
      0.0,
      container_border_box.height - content_box_inset.vertical_axis_sum(),
    ),
  }

  if inputs.run_mode == ComputeSize {
    return LayoutOutput::from_outer_size(container_border_box)
  }

  inner_node_size = {
    width: Some(container_content_box.width),
    height: Some(container_content_box.height),
  }

  let mut has_percentage_column = false
  for i = 0; i < columns.length(); i = i + 1 {
    if columns[i].uses_percentage() {
      has_percentage_column = true
      break
    }
  }
  let mut has_percentage_row = false
  for i = 0; i < rows.length(); i = i + 1 {
    if rows[i].uses_percentage() {
      has_percentage_row = true
      break
    }
  }
  let parent_width_indefinite = outer_node_size.width is None
  let mut rerun_column_sizing = parent_width_indefinite && has_percentage_column
  let mut intrinsic_column_contribution_changed = false

  if !rerun_column_sizing {
    let mut any_changed = false
    for i = 0; i < items.length(); i = i + 1 {
      let item = items[i]
      if !item.crosses_intrinsic_column {
        continue
      }
      let gas = item.grid_area_size(Inline, columns, rows, inner_node_size, fn(
        t,
        _,
      ) {
        Some(t.base_size)
      })
      let avs = size_with_abstract(gas, Inline, None)
      let new_mc = item.min_content_contribution(
        Inline,
        tree,
        leaf_fn,
        gas,
        avs,
      )
      let changed = match item.min_content_contribution_cache.width {
        Some(prev) => prev != new_mc
        None => true
      }
      item.grid_area_size_cache = Some(gas)
      item.min_content_contribution_cache.width = Some(new_mc)
      item.max_content_contribution_cache.width = None
      item.minimum_contribution_cache.width = None
      if changed {
        any_changed = true
      }
    }
    intrinsic_column_contribution_changed = any_changed
    rerun_column_sizing = any_changed
  } else {
    for i = 0; i < items.length(); i = i + 1 {
      let item = items[i]
      item.grid_area_size_cache = None
      item.min_content_contribution_cache.width = None
      item.max_content_contribution_cache.width = None
      item.minimum_contribution_cache.width = None
    }
  }

  let parent_height_indefinite = outer_node_size.height is None
  let mut rerun_row_sizing = parent_height_indefinite && has_percentage_row
  let mut intrinsic_row_contribution_changed = false

  if rerun_row_sizing {
    for i = 0; i < items.length(); i = i + 1 {
      let item = items[i]
      item.grid_area_size_cache = None
      item.min_content_contribution_cache.height = None
      item.max_content_contribution_cache.height = None
      item.minimum_contribution_cache.height = None
    }
  }

  if rerun_column_sizing {
    track_sizing_algorithm(
      tree,
      leaf_fn,
      Inline,
      inner_min_size.width,
      inner_max_size.width,
      justify_content,
      align_content,
      available_grid_space,
      inner_node_size,
      columns,
      rows,
      items,
      fn(t, _) { Some(t.base_size) },
      has_baseline_aligned_item,
    )
    if !rerun_row_sizing {
      let mut any_changed = false
      for i = 0; i < items.length(); i = i + 1 {
        let item = items[i]
        if !item.crosses_intrinsic_row {
          continue
        }
        let gas = item.grid_area_size(Block, rows, columns, inner_node_size, fn(
          t,
          _,
        ) {
          Some(t.base_size)
        })
        let avs = size_with_abstract(gas, Block, None)
        let new_mc = item.min_content_contribution(
          Block,
          tree,
          leaf_fn,
          gas,
          avs,
        )
        let changed = match item.min_content_contribution_cache.height {
          Some(prev) => prev != new_mc
          None => true
        }
        item.grid_area_size_cache = Some(gas)
        item.min_content_contribution_cache.height = Some(new_mc)
        item.max_content_contribution_cache.height = None
        item.minimum_contribution_cache.height = None
        if changed {
          any_changed = true
        }
      }
      intrinsic_row_contribution_changed = any_changed
      rerun_row_sizing = any_changed
    }
  }

  if rerun_row_sizing {
    track_sizing_algorithm(
      tree,
      leaf_fn,
      Block,
      inner_min_size.height,
      inner_max_size.height,
      align_content,
      justify_content,
      available_grid_space,
      inner_node_size,
      rows,
      columns,
      items,
      fn(t, _) { Some(t.base_size) },
      false,
    )
  }

  if (intrinsic_column_contribution_changed && !has_percentage_column) ||
    (intrinsic_row_contribution_changed && !has_percentage_row) {
    let final_col_sum = sum_track_base_sizes(columns)
    let final_row_sum = sum_track_base_sizes(rows)
    if intrinsic_column_contribution_changed && !has_percentage_column {
      container_border_box.width = fmax(
        f_clamp_opt(
          resolved_style_size.width.unwrap_or(
            final_col_sum + content_box_inset.horizontal_axis_sum(),
          ),
          min_size.width,
          max_size.width,
        ),
        padding_border_size.width,
      )
      container_content_box.width = fmax(
        0.0,
        container_border_box.width - content_box_inset.horizontal_axis_sum(),
      )
    }
    if intrinsic_row_contribution_changed && !has_percentage_row {
      container_border_box.height = fmax(
        f_clamp_opt(
          resolved_style_size.height.unwrap_or(
            final_row_sum + content_box_inset.vertical_axis_sum(),
          ),
          min_size.height,
          max_size.height,
        ),
        padding_border_size.height,
      )
      container_content_box.height = fmax(
        0.0,
        container_border_box.height - content_box_inset.vertical_axis_sum(),
      )
    }
  }

  if inputs.run_mode == ComputeSize {
    return LayoutOutput::from_outer_size(container_border_box)
  }

  // 8. Track Alignment
  let inline_without_sb = fmax(
    container_border_box.width - padding_border_size.width,
    0.0,
  )
  let inline_sb_align = fmin(scrollbar_gutter.x, inline_without_sb)
  align_tracks(
    container_content_box.width,
    {
      start: padding.left +
      (if direction.is_rtl() { inline_sb_align } else { 0.0 }),
      end: padding.right +
      (if direction.is_rtl() { 0.0 } else { inline_sb_align }),
    },
    { start: border.left, end: border.right, },
    columns,
    justify_content,
    direction.is_rtl(),
  )
  align_tracks(
    container_content_box.height,
    { start: padding.top, end: padding.bottom, },
    { start: border.top, end: border.bottom, },
    rows,
    align_content,
    false,
  )

  // 9. Size, Align, and Position Grid Items
  let mut item_overflow_rect = Rect::zero()
  let oof_candidates : Array[OofCandidate] = []
  let padding_box_inset = border.add({
    left: if direction.is_rtl() {
      scrollbar_gutter.x
    } else {
      0.0
    },
    right: if direction.is_rtl() {
      0.0
    } else {
      scrollbar_gutter.x
    },
    top: 0.0,
    bottom: scrollbar_gutter.y,
  })
  let overflow_container : ScrollableOverflowContainer = {
    parent_is_scroll_container: is_scroll_container,
    parent_size: {
      width: container_border_box.width -
      padding_box_inset.horizontal_axis_sum(),
      height: 0.0,
    },
    reversed: { x: direction.is_rtl(), y: false, },
    padding,
  }

  for index = 0; index < items.length(); index = index + 1 {
    let item = items[index]
    let grid_area : Rect[Double] = {
      top: rows[item.row_indexes.start + 1].offset,
      bottom: rows[item.row_indexes.end].offset,
      left: if direction.is_rtl() {
        columns[item.column_indexes.end - 1].offset
      } else {
        columns[item.column_indexes.start + 1].offset
      },
      right: if direction.is_rtl() {
        columns[item.column_indexes.start].offset
      } else {
        columns[item.column_indexes.end].offset
      },
    }
    let (contrib, y_pos, h, bl) = align_and_position_item(
      tree,
      leaf_fn,
      item.node,
      index,
      grid_area,
      {
        width: grid_area.right - grid_area.left,
        height: grid_area.bottom - grid_area.top,
      },
      justify_items,
      align_items,
      item.baseline_shim,
      direction,
      padding_box_inset,
      overflow_container,
      item.oof_candidates,
    )
    item.y_position = y_pos
    item.height = h
    item.baseline = bl
    item_overflow_rect = item_overflow_rect.union(contrib)
  }

  // Hidden and OOF children, preserving document order for OOF candidates
  let mut order = items.length()
  let mut in_flow_cursor = 0
  for index = 0; index < child_count; index = index + 1 {
    if in_flow_cursor < items.length() &&
      items[in_flow_cursor].source_order == index {
      let cands = items[in_flow_cursor].oof_candidates
      for ci = 0; ci < cands.length(); ci = ci + 1 {
        oof_candidates.push(cands[ci])
      }
      items[in_flow_cursor].oof_candidates = []
      in_flow_cursor = in_flow_cursor + 1
      continue
    }
    let child = tree.get_child_id(node, index)
    let child_style = tree.get_style(child)
    if child_style.display == None {
      tree.set_unrounded_layout(child, Layout::with_order(order))
      let _ = tree.compute_child_layout(leaf_fn, child, {
        run_mode: PerformLayout,
        sizing_mode: InherentSize,
        axis: Both,
        known_dimensions: Size::none(),
        known_dimensions_are_definite: { width: true, height: true, },
        parent_size: Size::none(),
        available_space: { width: MaxContent, height: MaxContent, },
        vertical_margins_are_collapsible: Line::false_line(),
      })
      order = order + 1
      continue
    }
    if child_style.position.is_out_of_flow() {
      let position = child_style.position
      let item_dir = child_style.direction
      let js = child_style.justify_self
        .unwrap_or(justify_items)
        .resolve_self_relative(item_dir, direction, true)
      let as_ = child_style.align_self
        .unwrap_or(align_items)
        .resolve_self_relative(item_dir, direction, false)
      let area : Rect[Double] = if containing_block_claims.for_position(
          position,
        ) {
        resolve_static_position_grid_area(
          child_style, name_resolver, final_row_counts, final_col_counts, rows, columns,
          direction, border, scrollbar_gutter, container_border_box,
        )
      } else {
        {
          left: border.left +
          padding.left +
          (if direction.is_rtl() { scrollbar_gutter.x } else { 0.0 }),
          right: container_border_box.width -
          border.right -
          padding.right -
          (if direction.is_rtl() { 0.0 } else { scrollbar_gutter.x }),
          top: border.top + padding.top,
          bottom: container_border_box.height -
          border.bottom -
          padding.bottom -
          scrollbar_gutter.y,
        }
      }
      oof_candidates.push({
        node: child,
        order,
        position,
        static_position: {
          x: AxisStaticPosition::from_alignment(
            js,
            { start: area.left, end: area.right, },
            direction.is_rtl(),
          ),
          y: AxisStaticPosition::from_alignment(
            as_,
            { start: area.top, end: area.bottom, },
            false,
          ),
        },
      })
      order = order + 1
    }
  }

  let abs_area = container_border_box.sub(padding_box_inset.sum_axes())
  let abs_offset : Point[Double] = {
    x: padding_box_inset.left,
    y: padding_box_inset.top,
  }
  tree.set_detailed_grid_info(
    node,
    Some({
      rows: DetailedGridTracksInfo::from_tracks(final_row_counts, rows),
      columns: DetailedGridTracksInfo::from_tracks(final_col_counts, columns),
      resolver: name_resolver,
    }),
  )

  let oof_positioning_area : OofPositioningArea? = Some({
    size: abs_area,
    offset: abs_offset,
  })
  let client_w = fmax(
    container_border_box.width -
    border.horizontal_axis_sum() -
    scrollbar_gutter.x,
    0.0,
  )
  let overflow_rect = if is_scroll_container {
    item_overflow_rect.union({
      left: if direction.is_rtl() {
        fmin(client_w - padding.left, 0.0)
      } else {
        0.0
      },
      right: if direction.is_rtl() {
        client_w
      } else {
        padding.right
      },
      top: 0.0,
      bottom: padding.bottom,
    })
  } else {
    item_overflow_rect.union({
      left: 0.0,
      right: if direction.is_rtl() {
        client_w
      } else {
        0.0
      },
      top: 0.0,
      bottom: 0.0,
    })
  }
  let scrollable_overflow_rect = finalize_scrollable_overflow(
    overflow_rect,
    container_border_box
    .sub(border.sum_axes())
    .sub({ width: scrollbar_gutter.x, height: scrollbar_gutter.y, }),
    { x: direction.is_rtl(), y: false, },
    is_scroll_container,
  )

  let grid_baseline : Double? = if items.is_empty() ||
    contain.suppresses_baseline() {
    None
  } else {
    let mut first_row = items[0].row_indexes.start
    for i = 1; i < items.length(); i = i + 1 {
      if items[i].row_indexes.start < first_row {
        first_row = items[i].row_indexes.start
      }
    }
    let mut chosen : GridItem? = None
    let mut first_in_row : GridItem? = None
    for i = 0; i < items.length(); i = i + 1 {
      if items[i].row_indexes.start == first_row {
        if first_in_row is None {
          first_in_row = Some(items[i])
        }
        if items[i].participates_in_baseline_alignment() {
          chosen = Some(items[i])
          break
        }
      }
    }
    let picked : GridItem? = match chosen {
      Some(_) => chosen
      None => first_in_row
    }
    match picked {
      Some(it) => Some(it.y_position + it.baseline.unwrap_or(it.height))
      None => None
    }
  }

  let output = LayoutOutput::from_sizes_and_baselines(
    container_border_box,
    scrollable_overflow_rect,
    Baselines::from_first(grid_baseline),
  )
  output.oof_candidates = oof_candidates
  { ..output, oof_positioning_area, }
}
