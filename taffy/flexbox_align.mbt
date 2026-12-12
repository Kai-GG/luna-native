// Flexbox final alignment, item layout pass, and out-of-flow candidate collection.
// Ported from Taffy (MIT License).

///|
fn align_flex_lines_per_align_content(
  flex_lines : Array[FlexLine],
  constants : AlgoConstants,
  total_cross_size : Double,
) -> Unit {
  let num_lines = flex_lines.length()
  let gap = constants.gap.cross(constants.dir)
  let total_cross_axis_gap = sum_axis_gaps(gap, num_lines)
  let free_space = constants.inner_container_size.cross(constants.dir) -
    total_cross_size -
    total_cross_axis_gap
  let align_content_mode = apply_alignment_fallback(
    free_space,
    num_lines,
    constants.align_content,
  )
  if constants.is_wrap_reverse {
    for i = 0; i < num_lines; i = i + 1 {
      let line = flex_lines[num_lines - 1 - i]
      line.offset_cross = compute_alignment_offset(
        free_space,
        num_lines,
        gap,
        align_content_mode,
        constants.is_wrap_reverse,
        i == 0,
      )
    }
  } else {
    for i = 0; i < num_lines; i = i + 1 {
      let line = flex_lines[i]
      line.offset_cross = compute_alignment_offset(
        free_space,
        num_lines,
        gap,
        align_content_mode,
        constants.is_wrap_reverse,
        i == 0,
      )
    }
  }
}

///|
fn calculate_flex_item(
  tree : TaffyTree,
  leaf_fn : (LayoutInput, NodeId, Style) -> LayoutOutput,
  item : FlexItem,
  total_offset_main_ref : Ref[Double],
  total_offset_cross : Double,
  line_offset_cross : Double,
  total_overflow_rect_ref : Ref[Rect[Double]],
  overflow_container : ScrollableOverflowContainer,
  constants : AlgoConstants,
) -> Unit {
  let container_size = constants.container_size
  let node_inner_size = constants.node_inner_size
  let direction = constants.dir
  let layout_direction = constants.layout_direction
  let kd_def = item_known_dimension_definiteness(constants, item)

  let avail = container_size
    .sub(item.margin.sum_axes())
    .map(fn(s) { AvailableSpace::Definite(fmax(s, 0.0)) })

  let layout_output = tree.compute_child_layout(leaf_fn, item.node, {
    run_mode: PerformLayout,
    sizing_mode: ContentSize,
    axis: Both,
    known_dimensions: {
      width: Some(item.target_size.width),
      height: Some(item.target_size.height),
    },
    known_dimensions_are_definite: kd_def,
    parent_size: node_inner_size,
    available_space: avail,
    vertical_margins_are_collapsible: Line::false_line(),
  })
  let size = layout_output.size
  let scrollable_overflow_rect = layout_output.scrollable_overflow_rect

  let is_rtl_row = direction.is_row() && layout_direction.is_rtl()
  let is_rtl_column = direction.is_column() && layout_direction.is_rtl()
  let main_relative_inset = item.relative_inset.main(direction)
  let cross_relative_inset = item.relative_inset.cross(direction)
  let effective_line_offset_cross = if is_rtl_column {
    0.0
  } else {
    line_offset_cross
  }

  let offset_main = if is_rtl_row {
    total_offset_main_ref.val -
    item.offset_main -
    item.margin.main_end(direction) -
    main_relative_inset -
    size.width
  } else {
    total_offset_main_ref.val +
    item.offset_main +
    item.margin.main_start(direction) +
    main_relative_inset
  }

  let offset_cross = total_offset_cross +
    item.offset_cross +
    effective_line_offset_cross +
    item.margin.cross_start(direction) +
    cross_relative_inset

  let inner_baseline = child_first_baseline(
    layout_output.baselines.first,
    size.height,
    item.overflow.y,
  ).unwrap_or(size.height)
  if direction.is_row() {
    let baseline_offset_cross = total_offset_cross +
      item.offset_cross +
      effective_line_offset_cross +
      item.margin.cross_start(direction)
    item.baseline = baseline_offset_cross + inner_baseline
  } else {
    let baseline_offset_main = total_offset_main_ref.val +
      item.offset_main +
      item.margin.main_start(direction)
    item.baseline = baseline_offset_main + inner_baseline
  }

  let location : Point[Double] = if direction.is_row() {
    { x: offset_main, y: offset_cross, }
  } else {
    { x: offset_cross, y: offset_main, }
  }
  let scrollbar_size : Size[Double] = {
    width: if item.overflow.y == Scroll {
      item.scrollbar_width
    } else {
      0.0
    },
    height: if item.overflow.x == Scroll {
      item.scrollbar_width
    } else {
      0.0
    },
  }

  tree.set_unrounded_layout(item.node, {
    order: item.order,
    size,
    scrollable_overflow_rect,
    scrollbar_size,
    location,
    padding: item.padding,
    border: item.border,
    margin: item.margin,
  })

  if !layout_output.oof_candidates.is_empty() {
    let translated : Array[OofCandidate] = []
    for c in layout_output.oof_candidates {
      translated.push(c.translate(location))
    }
    item.oof_candidates = translated
  } else {
    item.oof_candidates = []
  }

  if is_rtl_row {
    total_offset_main_ref.val = total_offset_main_ref.val -
      (
        item.offset_main +
        item.margin.main_axis_sum(direction) +
        size.main(direction)
      )
  } else {
    total_offset_main_ref.val = total_offset_main_ref.val +
      (
        item.offset_main +
        item.margin.main_axis_sum(direction) +
        size.main(direction)
      )
  }

  let contribution_location : Point[Double] = {
    x: location.x - constants.padding_box_inset.left,
    y: location.y - constants.padding_box_inset.top,
  }
  let contribution = compute_scrollable_overflow_contribution(
    contribution_location,
    size,
    scrollable_overflow_rect.rect,
    item.border,
    item.overflow,
    item.contain,
    overflow_container,
    item.margin,
  )
  total_overflow_rect_ref.val = total_overflow_rect_ref.val.union(contribution)
}

///|
fn calculate_layout_line(
  tree : TaffyTree,
  leaf_fn : (LayoutInput, NodeId, Style) -> LayoutOutput,
  line : FlexLine,
  total_offset_cross_ref : Ref[Double],
  overflow_rect_ref : Ref[Rect[Double]],
  overflow_container : ScrollableOverflowContainer,
  constants : AlgoConstants,
) -> Unit {
  let container_size = constants.container_size
  let padding_border = constants.content_box_inset
  let direction = constants.dir
  let layout_direction = constants.layout_direction
  let total_offset_main_ref : Ref[Double] = {
    val: if layout_direction.is_rtl() && direction.is_row() {
      container_size.width - padding_border.main_end(direction)
    } else {
      padding_border.main_start(direction)
    },
  }
  let line_offset_cross = line.offset_cross
  let is_rtl_column = layout_direction.is_rtl() && direction.is_column()
  if is_rtl_column {
    total_offset_cross_ref.val = total_offset_cross_ref.val -
      (line_offset_cross + line.cross_size)
  }

  let n = line.items.length()
  if direction.is_reverse() {
    let mut i = n - 1
    while i >= 0 {
      calculate_flex_item(
        tree,
        leaf_fn,
        line.items[i],
        total_offset_main_ref,
        total_offset_cross_ref.val,
        line_offset_cross,
        overflow_rect_ref,
        overflow_container,
        constants,
      )
      i = i - 1
    }
  } else {
    for i = 0; i < n; i = i + 1 {
      calculate_flex_item(
        tree,
        leaf_fn,
        line.items[i],
        total_offset_main_ref,
        total_offset_cross_ref.val,
        line_offset_cross,
        overflow_rect_ref,
        overflow_container,
        constants,
      )
    }
  }

  if !is_rtl_column {
    total_offset_cross_ref.val = total_offset_cross_ref.val +
      line_offset_cross +
      line.cross_size
  }
}

///|
fn final_layout_pass(
  tree : TaffyTree,
  leaf_fn : (LayoutInput, NodeId, Style) -> LayoutOutput,
  flex_lines : Array[FlexLine],
  constants : AlgoConstants,
) -> Rect[Double] {
  let overflow_container : ScrollableOverflowContainer = {
    parent_is_scroll_container: constants.is_scroll_container,
    parent_size: constants.container_size
    .sub(constants.border.sum_axes())
    .sub({
      width: constants.scrollbar_gutter.x,
      height: constants.scrollbar_gutter.y,
    }),
    reversed: constants.scroll_origin_reversed(),
    padding: constants.padding,
  }
  let total_offset_cross_ref : Ref[Double] = {
    val: if constants.is_column && constants.layout_direction.is_rtl() {
      constants.container_size.width -
      constants.content_box_inset.cross_end(constants.dir)
    } else {
      constants.content_box_inset.cross_start(constants.dir)
    },
  }
  let overflow_rect_ref : Ref[Rect[Double]] = { val: Rect::zero(), }

  let num_lines = flex_lines.length()
  if constants.is_wrap_reverse {
    let mut i = num_lines - 1
    while i >= 0 {
      calculate_layout_line(
        tree,
        leaf_fn,
        flex_lines[i],
        total_offset_cross_ref,
        overflow_rect_ref,
        overflow_container,
        constants,
      )
      i = i - 1
    }
  } else {
    for i = 0; i < num_lines; i = i + 1 {
      calculate_layout_line(
        tree,
        leaf_fn,
        flex_lines[i],
        total_offset_cross_ref,
        overflow_rect_ref,
        overflow_container,
        constants,
      )
    }
  }

  let mut overflow_rect = overflow_rect_ref.val
  if constants.layout_direction.is_rtl() {
    let client_width = fmax(
      constants.container_size.width -
      constants.border.horizontal_axis_sum() -
      constants.scrollbar_gutter.x,
      0.0,
    )
    overflow_rect = overflow_rect.union({
      left: 0.0,
      right: client_width,
      top: 0.0,
      bottom: 0.0,
    })
  }
  if constants.is_scroll_container {
    let client_width = fmax(
      constants.container_size.width -
      constants.border.horizontal_axis_sum() -
      constants.scrollbar_gutter.x,
      0.0,
    )
    overflow_rect = overflow_rect.union({
      left: if constants.layout_direction.is_rtl() {
        fmin(
          client_width -
          (
            constants.content_box_inset.left -
            constants.border.left -
            constants.scrollbar_gutter.x
          ),
          0.0,
        )
      } else {
        0.0
      },
      right: if constants.layout_direction.is_rtl() {
        client_width
      } else {
        constants.content_box_inset.right -
        constants.border.right -
        constants.scrollbar_gutter.x
      },
      top: 0.0,
      bottom: constants.content_box_inset.bottom -
      constants.border.bottom -
      constants.scrollbar_gutter.y,
    })
  }
  overflow_rect
}

///|
fn flex_cross_static_edge(
  keyword : AlignItemsKeyword,
  cross_is_rtl : Bool,
  cross_axis_flex_start_reversed : Bool,
) -> AxisStaticEdge {
  let start_position = match keyword {
    Start | Baseline => !cross_is_rtl
    End => cross_is_rtl
    _ => true
  }
  match (keyword, cross_axis_flex_start_reversed) {
    (Start | End | Baseline, _) => if start_position { Start } else { End }
    (Stretch | FlexStart, false) | (FlexEnd, true) => Start
    (Stretch | FlexStart, true) | (FlexEnd, false) => End
    (Center, _) => Center
    (Normal | SelfStart | SelfEnd, _) =>
      if cross_axis_flex_start_reversed {
        End
      } else {
        Start
      }
  }
}

///|
fn collect_oof_candidates(
  tree : TaffyTree,
  node : NodeId,
  constants : AlgoConstants,
  flex_lines : Array[FlexLine],
  candidates : Array[OofCandidate],
) -> Unit {
  let items_with_cands : Array[FlexItem] = []
  for li = 0; li < flex_lines.length(); li = li + 1 {
    let line = flex_lines[li]
    for ii = 0; ii < line.items.length(); ii = ii + 1 {
      let item = line.items[ii]
      if !item.oof_candidates.is_empty() {
        items_with_cands.push(item)
      }
    }
  }
  let mut cand_cursor = 0

  let dir = constants.dir
  let container_size = constants.container_size
  let content_box_inset = constants.content_box_inset

  let main_axis_is_horizontal = constants.is_row
  let cross_axis_is_horizontal = !constants.is_row
  let main_is_rtl = main_axis_is_horizontal &&
    constants.layout_direction.is_rtl()
  let cross_is_rtl = cross_axis_is_horizontal &&
    constants.layout_direction.is_rtl()
  let main_axis_flex_start_reversed = dir.is_reverse() != main_is_rtl
  let cross_axis_flex_start_reversed = constants.is_wrap_reverse != cross_is_rtl

  let main_area : Line[Double] = {
    start: content_box_inset.main_start(dir),
    end: container_size.main(dir) - content_box_inset.main_end(dir),
  }
  let cross_area : Line[Double] = {
    start: content_box_inset.cross_start(dir),
    end: container_size.cross(dir) - content_box_inset.cross_end(dir),
  }

  let child_count = tree.child_count(node)
  for order = 0; order < child_count; order = order + 1 {
    let child = tree.get_child_id(node, order)
    let child_style = tree.get_style(child)
    let position = child_style.position
    if child_style.display == None {
      continue
    }
    if !position.is_out_of_flow() {
      if cand_cursor < items_with_cands.length() &&
        items_with_cands[cand_cursor].order == order {
        for c in items_with_cands[cand_cursor].oof_candidates {
          candidates.push(c)
        }
        cand_cursor = cand_cursor + 1
      }
      continue
    }

    let align_self = resolve_normal_alignment(
      child_style.align_self.unwrap_or(constants.align_items),
    ).resolve_self_relative(
      child_style.direction,
      constants.layout_direction,
      constants.is_column,
    )

    let main_keyword = constants.justify_content.keyword
    let main_start_position = match main_keyword {
      Start => !main_is_rtl
      End => main_is_rtl
      _ => true
    }
    let main_edge : AxisStaticEdge = match
      (main_keyword, main_axis_flex_start_reversed) {
      (SpaceBetween | Normal | Stretch | FlexStart, false) | (FlexEnd, true) =>
        Start
      (Start | End, _) => if main_start_position { Start } else { End }
      (FlexEnd, false) | (FlexStart | Normal | Stretch | SpaceBetween, true) =>
        End
      (SpaceEvenly | SpaceAround | Center, _) => Center
    }

    let cross : AxisStaticPosition = {
      area: cross_area,
      align: {
        keyword: flex_cross_static_edge(
          align_self.keyword,
          cross_is_rtl,
          cross_axis_flex_start_reversed,
        ),
        safety: align_self.safety,
        fallback: flex_cross_static_edge(
          resolve_self_alignment_safety(align_self, true),
          cross_is_rtl,
          cross_axis_flex_start_reversed,
        ),
      },
    }
    let main_pos : AxisStaticPosition = {
      area: main_area,
      align: AxisStaticAlign::from_keyword(main_edge),
    }
    let static_position : Point[AxisStaticPosition] = if constants.is_row {
      { x: main_pos, y: cross, }
    } else {
      { x: cross, y: main_pos, }
    }
    candidates.push({ node: child, order, position, static_position, })
  }
}
