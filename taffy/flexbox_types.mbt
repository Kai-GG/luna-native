// Flexbox intermediate data structures and top-level driver ported from Taffy (MIT License).

///|
priv struct FlexItem {
  node : NodeId
  order : Int32
  size : Size[Double?]
  size_style : Size[Dimension]
  min_size : Size[Double?]
  max_size : Size[Double?]
  aspect_ratio : Double?
  align_self : AlignSelf
  overflow : Point[Overflow]
  contain : Contain
  scrollbar_width : Double
  flex_shrink : Double
  flex_grow : Double
  mut flex_basis_is_definite : Bool
  mut resolved_minimum_main_size : Double
  relative_inset : Size[Double]
  margin : Rect[Double]
  margin_is_auto : Rect[Bool]
  padding : Rect[Double]
  border : Rect[Double]
  mut flex_basis : Double
  mut inner_flex_basis : Double
  mut violation : Double
  mut frozen : Bool
  mut content_flex_fraction : Double
  hypothetical_inner_size : Size[Double]
  hypothetical_outer_size : Size[Double]
  target_size : Size[Double]
  outer_target_size : Size[Double]
  mut baseline : Double
  mut offset_main : Double
  mut offset_cross : Double
  mut oof_candidates : Array[OofCandidate]
}

///|
fn FlexItem::box_sizing_adjustment(
  self : FlexItem,
  style : Style,
) -> Size[Double] {
  if style.box_sizing == ContentBox {
    self.padding.add(self.border).sum_axes()
  } else {
    Size::zero()
  }
}

///|
fn FlexItem::is_scroll_container(self : FlexItem) -> Bool {
  self.overflow.x.is_scroll_container() || self.overflow.y.is_scroll_container()
}

///|
fn FlexItem::is_stretched(self : FlexItem, dir : FlexDirection) -> Bool {
  let cross_size = self.size_style.cross(dir)
  !self.margin_is_auto.cross_start(dir) &&
  !self.margin_is_auto.cross_end(dir) &&
  (
    cross_size.is_stretch() ||
    (self.align_self == AlignItems::stretch() && cross_size.is_auto())
  )
}

///|
fn FlexItem::participates_in_baseline_alignment(
  self : FlexItem,
  dir : FlexDirection,
) -> Bool {
  self.align_self == AlignItems::baseline() &&
  !self.margin_is_auto.cross_start(dir) &&
  !self.margin_is_auto.cross_end(dir)
}

///|
priv struct FlexLine {
  items : Array[FlexItem]
  mut cross_size : Double
  mut offset_cross : Double
}

///|
priv struct AlgoConstants {
  dir : FlexDirection
  layout_direction : Direction
  is_row : Bool
  is_column : Bool
  is_wrap : Bool
  is_wrap_reverse : Bool
  is_balance : Bool
  line_count : Int32?
  min_size : Size[Double?]
  max_size : Size[Double?]
  border : Rect[Double]
  content_box_inset : Rect[Double]
  padding_box_inset : Rect[Double]
  padding : Rect[Double]
  scrollbar_gutter : Point[Double]
  is_scroll_container : Bool
  gap : Size[Double]
  align_items : AlignItems
  align_content : AlignContent
  justify_content : JustifyContent
  node_outer_size : Size[Double?]
  node_inner_size : Size[Double?]
  known_main_size_is_definite : Bool
  known_cross_size_is_definite : Bool
  has_definite_main_size : Bool
  has_definite_cross_size : Bool
  container_size : Size[Double]
  inner_container_size : Size[Double]
}

///|
fn AlgoConstants::divided_cross_space(
  self : AlgoConstants,
  cross_available_space : Double,
) -> Double {
  match self.line_count {
    Some(lc) if lc > 1 => {
      let lcf = lc.to_double()
      (cross_available_space - (lcf - 1.0) * self.gap.cross(self.dir)) / lcf
    }
    _ => cross_available_space
  }
}

///|
fn AlgoConstants::scroll_origin_reversed(self : AlgoConstants) -> Point[Bool] {
  let main_rev = self.dir.is_reverse()
  let cross_rev = self.is_wrap_reverse
  let (x, y) = if self.is_column {
    (cross_rev, main_rev)
  } else {
    (main_rev, cross_rev)
  }
  { x: x != self.layout_direction.is_rtl(), y, }
}

///|
fn resolve_normal_alignment(alignment : AlignItems) -> AlignItems {
  match alignment.keyword {
    Normal => AlignItems::stretch()
    _ => alignment
  }
}

///|
fn sum_axis_gaps(gap : Double, num_items : Int32) -> Double {
  if num_items <= 1 {
    0.0
  } else {
    gap * (num_items - 1).to_double()
  }
}

///|
fn compute_flexbox_layout(
  tree : TaffyTree,
  leaf_fn : (LayoutInput, NodeId, Style) -> LayoutOutput,
  node : NodeId,
  inputs : LayoutInput,
) -> LayoutOutput {
  let known_dimensions = inputs.known_dimensions
  let parent_size = inputs.parent_size
  let run_mode = inputs.run_mode
  let style = tree.get_style(node)

  let contain = style.contain
  let aspect_ratio = style.aspect_ratio
  let padding = resolve_rect_lp_or_zero(style.padding, parent_size.width)
  let border = resolve_rect_lp_or_zero(style.border, parent_size.width)
  let padding_border_sum = padding.sum_axes().add(border.sum_axes())
  let box_sizing_adjustment = if style.box_sizing == ContentBox {
    padding_border_sum
  } else {
    Size::zero()
  }

  let min_size = size_opt_add_f(
    resolve_size_lpa(style.min_size, parent_size).maybe_apply_aspect_ratio(
      aspect_ratio,
    ),
    box_sizing_adjustment,
  )
  let max_size = size_opt_add_f(
    resolve_size_lpa(style.max_size, parent_size).maybe_apply_aspect_ratio(
      aspect_ratio,
    ),
    box_sizing_adjustment,
  )
  let clamped_style_size = if inputs.sizing_mode == InherentSize {
    size_opt_clamp_opt(
      size_opt_add_f(
        resolve_size_dim(style.size, parent_size).maybe_apply_aspect_ratio(
          aspect_ratio,
        ),
        box_sizing_adjustment,
      ),
      min_size,
      max_size,
    )
  } else {
    Size::none()
  }

  let min_max_definite_size = min_size.zip_map(max_size, fn(mn, mx) {
    match (mn, mx) {
      (Some(lo), Some(hi)) if hi <= lo => Some(lo)
      _ => None
    }
  })

  let styled_based_known_dimensions = known_dimensions.or(
    size_opt_max_f(
      min_max_definite_size.or(clamped_style_size),
      padding_border_sum,
    ),
  )

  if run_mode == ComputeSize &&
    styled_based_known_dimensions.width is Some(_) &&
    (
      styled_based_known_dimensions.height is Some(_) ||
      inputs.axis == Horizontal
    ) {
    let dir = style.flex_direction
    let cross_size : Double? = match styled_based_known_dimensions.cross(dir) {
      None => None
      Some(sz) => {
        let inset = padding.add(border)
        let mut gutter = 0.0
        if style.overflow.main(dir) == Scroll {
          gutter = style.scrollbar_width
          if dir.is_row() {
            inset.bottom = inset.bottom + gutter
          } else if style.direction.is_rtl() {
            inset.left = inset.left + gutter
          } else {
            inset.right = inset.right + gutter
          }
        }
        let floor = inset.cross_axis_sum(dir) - gutter
        Some(
          fmax(f_clamp_opt(sz, min_size.cross(dir), max_size.cross(dir)), floor),
        )
      }
    }
    let size = styled_based_known_dimensions
      .with_cross(dir, cross_size)
      .unwrap_or(Size::zero())
    return LayoutOutput::from_outer_size(size)
  }

  let known_dimensions_are_definite = inputs.known_dimensions_are_definite.zip_map(
    known_dimensions,
    fn(is_def, kd) { is_def || kd is None },
  )

  let output = compute_preliminary(tree, leaf_fn, node, {
    ..inputs,
    known_dimensions: styled_based_known_dimensions,
    known_dimensions_are_definite,
  })
  if contain.suppresses_baseline() {
    output.baselines = Baselines::none()
  }
  output
}

///|
fn compute_preliminary(
  tree : TaffyTree,
  leaf_fn : (LayoutInput, NodeId, Style) -> LayoutOutput,
  node : NodeId,
  inputs : LayoutInput,
) -> LayoutOutput {
  let known_dimensions = inputs.known_dimensions
  let parent_size = inputs.parent_size
  let available_space_in = inputs.available_space
  let run_mode = inputs.run_mode

  let constants = compute_constants(
    tree.get_style(node),
    known_dimensions,
    inputs.known_dimensions_are_definite,
    parent_size,
  )

  if tree.child_count(node) == 0 {
    return compute_empty_container_layout(tree, leaf_fn, inputs, constants)
  }

  // 1. Generate anonymous flex items
  let flex_items = generate_anonymous_flex_items(tree, node, constants)

  // 2. Determine available main and cross space
  let available_space = determine_available_space(
    known_dimensions, available_space_in, constants,
  )

  // 3. Determine flex base size and hypothetical main size
  determine_flex_base_size(
    tree, leaf_fn, constants, available_space, flex_items,
  )

  // 5. Collect flex items into flex lines
  let flex_lines = if constants.is_balance {
    collect_balanced_flex_lines(constants, available_space, flex_items)
  } else {
    collect_flex_lines(constants, available_space, flex_items)
  }

  // Determine container main size if undefined, and re-resolve percentage main gap
  if constants.node_outer_size.main(constants.dir) is None {
    determine_container_main_size(
      tree, leaf_fn, available_space, flex_lines, constants,
    )
    constants.node_inner_size.set_main(
      constants.dir,
      Some(constants.inner_container_size.main(constants.dir)),
    )
    constants.node_outer_size.set_main(
      constants.dir,
      Some(constants.container_size.main(constants.dir)),
    )
    let style = tree.get_style(node)
    let inner_main = constants.inner_container_size.main(constants.dir)
    let new_gap = style.gap
      .main(constants.dir)
      .resolve_or_zero(Some(inner_main))
    constants.gap.set_main(constants.dir, new_gap)
  }

  if run_mode == ComputeSize &&
    constants.dir.main_axis_is_requested_axis(inputs.axis) {
    let size = Size::zero().with_main(
      constants.dir,
      constants.container_size.main(constants.dir),
    )
    return LayoutOutput::from_outer_size(size)
  }

  // 6. Resolve flexible lengths
  for i = 0; i < flex_lines.length(); i = i + 1 {
    resolve_flexible_lengths(flex_lines[i], constants)
  }

  // 7. Determine hypothetical cross size of each item
  for i = 0; i < flex_lines.length(); i = i + 1 {
    determine_hypothetical_cross_size(
      tree,
      leaf_fn,
      flex_lines[i],
      constants,
      known_dimensions,
      available_space,
    )
  }

  // Calculate child baselines if needed
  calculate_children_base_lines(
    tree, leaf_fn, known_dimensions, available_space, flex_lines, constants,
  )

  // 8. Calculate cross size of each flex line
  calculate_cross_size(flex_lines, known_dimensions, constants)

  // 9. Handle align-content: stretch
  handle_align_content_stretch(flex_lines, known_dimensions, constants)

  // 11. Determine used cross size of each flex item
  determine_used_cross_size(tree, leaf_fn, flex_lines, constants)

  // 12. Distribute remaining free space (main-axis alignment)
  distribute_remaining_free_space(flex_lines, constants)

  // 13 & 14. Resolve cross-axis auto margins & cross-axis alignment
  resolve_cross_axis_auto_margins(flex_lines, constants)

  // 15. Determine flex container's used cross size
  let total_line_cross_size = determine_container_cross_size(
    flex_lines, known_dimensions, constants,
  )

  if run_mode == ComputeSize {
    return LayoutOutput::from_outer_size(constants.container_size)
  }

  // 16. Align flex lines per align-content
  align_flex_lines_per_align_content(
    flex_lines, constants, total_line_cross_size,
  )

  // Final layout pass
  let inflow_overflow_rect = final_layout_pass(
    tree, leaf_fn, flex_lines, constants,
  )

  // Collect OOF candidates
  let candidates : Array[OofCandidate] = []
  collect_oof_candidates(tree, node, constants, flex_lines, candidates)

  let absolute_position_area = constants.container_size.sub(
    constants.padding_box_inset.sum_axes(),
  )
  let absolute_position_offset : Point[Double] = {
    x: constants.padding_box_inset.left,
    y: constants.padding_box_inset.top,
  }

  // Hidden layout on display:none children
  let len = tree.child_count(node)
  for order = 0; order < len; order = order + 1 {
    let child = tree.get_child_id(node, order)
    if tree.get_style(child).display == None {
      tree.set_unrounded_layout(child, Layout::with_order(order))
      let _ = tree.compute_child_layout(leaf_fn, child, LayoutInput::hidden())
    }
  }

  // 8.5. Flex container baselines
  let first_line : FlexLine? = if flex_lines.is_empty() {
    None
  } else if constants.is_wrap_reverse {
    Some(flex_lines[flex_lines.length() - 1])
  } else {
    Some(flex_lines[0])
  }
  let first_vertical_baseline : Double? = match first_line {
    None => None
    Some(line) =>
      if line.items.is_empty() {
        None
      } else if constants.is_column {
        let item = if constants.dir.is_reverse() {
          line.items[line.items.length() - 1]
        } else {
          line.items[0]
        }
        Some(item.baseline)
      } else {
        let mut found : Double? = None
        for i = 0; i < line.items.length(); i = i + 1 {
          if line.items[i].participates_in_baseline_alignment(constants.dir) {
            found = Some(line.items[i].baseline)
            break
          }
        }
        match found {
          Some(b) => Some(b)
          None => Some(line.items[0].baseline)
        }
      }
  }

  let scrollable_overflow_rect = finalize_scrollable_overflow(
    inflow_overflow_rect,
    constants.container_size
    .sub(constants.border.sum_axes())
    .sub({
      width: constants.scrollbar_gutter.x,
      height: constants.scrollbar_gutter.y,
    }),
    constants.scroll_origin_reversed(),
    constants.is_scroll_container,
  )

  {
    size: constants.container_size,
    scrollable_overflow_rect,
    baselines: Baselines::from_first(first_vertical_baseline),
    top_margin: CollapsibleMarginSet::zero(),
    bottom_margin: CollapsibleMarginSet::zero(),
    margins_can_collapse_through: false,
    oof_candidates: candidates,
    oof_positioning_area: Some({
      size: absolute_position_area,
      offset: absolute_position_offset,
    }),
  }
}

///|
fn compute_empty_container_layout(
  tree : TaffyTree,
  leaf_fn : (LayoutInput, NodeId, Style) -> LayoutOutput,
  inputs : LayoutInput,
  constants : AlgoConstants,
) -> LayoutOutput {
  let known_dimensions = inputs.known_dimensions
  let available_space_in = inputs.available_space
  let run_mode = inputs.run_mode
  let dir = constants.dir

  let available_space = determine_available_space(
    known_dimensions, available_space_in, constants,
  )

  if constants.node_outer_size.main(dir) is None {
    determine_container_main_size(tree, leaf_fn, available_space, [], constants)
  }

  if run_mode == ComputeSize && dir.main_axis_is_requested_axis(inputs.axis) {
    let size = Size::zero().with_main(dir, constants.container_size.main(dir))
    return LayoutOutput::from_outer_size(size)
  }

  let _ = determine_container_cross_size([], known_dimensions, constants)

  let scrollable_overflow_rect = finalize_scrollable_overflow(
    {
      left: 0.0,
      right: if constants.layout_direction.is_rtl() {
        fmax(
          constants.container_size.width -
          constants.border.horizontal_axis_sum() -
          constants.scrollbar_gutter.x,
          0.0,
        )
      } else {
        0.0
      },
      top: 0.0,
      bottom: 0.0,
    },
    constants.container_size
    .sub(constants.border.sum_axes())
    .sub({
      width: constants.scrollbar_gutter.x,
      height: constants.scrollbar_gutter.y,
    }),
    constants.scroll_origin_reversed(),
    constants.is_scroll_container,
  )

  {
    size: constants.container_size,
    scrollable_overflow_rect,
    baselines: Baselines::none(),
    top_margin: CollapsibleMarginSet::zero(),
    bottom_margin: CollapsibleMarginSet::zero(),
    margins_can_collapse_through: false,
    oof_candidates: [],
    oof_positioning_area: Some({ size: Size::zero(), offset: Point::zero(), }),
  }
}
