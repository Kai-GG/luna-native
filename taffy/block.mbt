// CSS Block layout algorithm ported from Taffy (MIT License).

///|
/// Compute the block-axis offset that `align-content` applies to the in-flow
/// content of a block container, given the free space between the container's
/// content box and its content.
pub fn compute_block_align_content_offset(
  align_content : AlignContent,
  free_space : Double,
) -> Double {
  let keyword = apply_alignment_fallback(free_space, 1, align_content)
  compute_alignment_offset(free_space, 1, 0.0, keyword, false, true)
}

///|
priv struct BlockItem {
  node_id : NodeId
  order : Int32
  is_table : Bool
  is_compressible_replaced : Bool
  min_content_width_cap : Double?
  is_in_same_bfc : Bool
  size_style : Size[Dimension]
  size : Size[Double?]
  min_size : Size[Double?]
  max_size : Size[Double?]
  overflow : Point[Overflow]
  contain : Contain
  scrollbar_width : Double
  position : Position
  direction : Direction
  align_self : AlignSelf?
  justify_self : AlignSelf?
  inset : Rect[LengthPercentageAuto]
  margin : Rect[LengthPercentageAuto]
  padding : Rect[Double]
  border : Rect[Double]
  padding_border_sum : Size[Double]
  mut static_position : Point[Double]
  mut can_be_collapsed_through : Bool
  mut final_layout : Layout?
  mut oof_candidates : Array[OofCandidate]
}

///|
fn compute_block_layout(
  tree : TaffyTree,
  leaf_fn : (LayoutInput, NodeId, Style) -> LayoutOutput,
  node_id : NodeId,
  inputs : LayoutInput,
  inherited_is_bfc_root : Bool,
) -> LayoutOutput {
  let known_dimensions = inputs.known_dimensions
  let parent_size = inputs.parent_size
  let run_mode = inputs.run_mode
  let style = tree.get_style(node_id)

  let overflow = style.overflow
  let is_scroll_container = overflow.x.is_scroll_container() ||
    overflow.y.is_scroll_container()
  let contain = style.contain
  let establishes_new_bfc = is_scroll_container ||
    style.align_content.keyword != Normal ||
    contain.establishes_independent_formatting_context()
  let aspect_ratio = style.aspect_ratio
  let padding = resolve_rect_lp_or_zero(style.padding, parent_size.width)
  let border = resolve_rect_lp_or_zero(style.border, parent_size.width)
  let padding_border_size = padding.add(border).sum_axes()
  let box_sizing_adjustment = if style.box_sizing == ContentBox {
    padding_border_size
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

  let styled_based_known_dimensions = size_opt_max_f(
    known_dimensions.or(min_max_definite_size).or(clamped_style_size),
    padding_border_size,
  )

  if run_mode == ComputeSize {
    match
      (
        styled_based_known_dimensions.width,
        styled_based_known_dimensions.height,
      ) {
      (Some(width), Some(height)) =>
        return LayoutOutput::from_outer_size({ width, height, })
      _ => ()
    }
    if inputs.axis == Horizontal {
      match styled_based_known_dimensions.width {
        Some(width) =>
          return LayoutOutput::from_outer_size({ width, height: 0.0, })
        None => ()
      }
    }
  }

  let is_bfc_root = if establishes_new_bfc {
    true
  } else {
    inherited_is_bfc_root
  }
  let output = compute_block_inner(
    tree,
    leaf_fn,
    node_id,
    { ..inputs, known_dimensions: styled_based_known_dimensions, },
    is_bfc_root,
  )
  if contain.suppresses_baseline() {
    output.baselines = Baselines::none()
  }
  output
}

///|
fn compute_block_inner(
  tree : TaffyTree,
  leaf_fn : (LayoutInput, NodeId, Style) -> LayoutOutput,
  node_id : NodeId,
  inputs : LayoutInput,
  is_bfc_root : Bool,
) -> LayoutOutput {
  let parent_size = inputs.parent_size
  let available_space = inputs.available_space
  let run_mode = inputs.run_mode
  let vertical_margins_are_collapsible = inputs.vertical_margins_are_collapsible

  let style = tree.get_style(node_id)
  let raw_padding = style.padding
  let raw_border = style.border
  let raw_margin = style.margin
  let aspect_ratio = style.aspect_ratio
  let padding = resolve_rect_lp_or_zero(raw_padding, parent_size.width)
  let border = resolve_rect_lp_or_zero(raw_border, parent_size.width)
  let direction = style.direction

  let scrollbar_offsets : Point[Double] = {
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
  let scrollbar_gutter : Rect[Double] = match direction {
    Ltr =>
      {
        top: 0.0,
        left: 0.0,
        right: scrollbar_offsets.x,
        bottom: scrollbar_offsets.y,
      }
    Rtl =>
      {
        top: 0.0,
        left: scrollbar_offsets.x,
        right: 0.0,
        bottom: scrollbar_offsets.y,
      }
  }
  let padding_border = padding.add(border)
  let padding_border_size = padding_border.sum_axes()
  let content_box_inset = padding_border.add(scrollbar_gutter)

  let box_sizing_adjustment = if style.box_sizing == ContentBox {
    padding_border_size
  } else {
    Size::zero()
  }
  let size = size_opt_add_f(
    resolve_size_dim(style.size, parent_size).maybe_apply_aspect_ratio(
      aspect_ratio,
    ),
    box_sizing_adjustment,
  )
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

  let derived = size_opt_clamp_opt(
    inputs.known_dimensions.maybe_apply_aspect_ratio(aspect_ratio),
    min_size,
    max_size,
  )
  let known_dimensions : Size[Double?] = {
    width: match inputs.known_dimensions.width {
      Some(w) => Some(w)
      None => derived.width
    },
    height: match inputs.known_dimensions.height {
      Some(h) => Some(h)
      None => derived.height
    },
  }
  let percentage_basis_dimensions : Size[Double?] = {
    width: known_dimensions.width,
    height: if inputs.known_dimensions_are_definite.height {
      known_dimensions.height
    } else {
      None
    },
  }
  let container_content_box_size = size_opt_sub_f(
    percentage_basis_dimensions,
    content_box_inset.sum_axes(),
  )

  let overflow = style.overflow
  let is_scroll_container = overflow.x.is_scroll_container() ||
    overflow.y.is_scroll_container()
  let establishes_new_bfc = is_scroll_container ||
    style.align_content.keyword != Normal ||
    style.contain.establishes_independent_formatting_context()

  let children_margins_adjoin_own_edges : Line[Bool] = {
    start: vertical_margins_are_collapsible.start &&
    !establishes_new_bfc &&
    !style.position.is_out_of_flow() &&
    padding.top == 0.0 &&
    border.top == 0.0,
    end: vertical_margins_are_collapsible.end &&
    !establishes_new_bfc &&
    !style.position.is_out_of_flow() &&
    padding.bottom == 0.0 &&
    border.bottom == 0.0,
  }
  let own_margins_collapse_with_children : Line[Bool] = {
    start: children_margins_adjoin_own_edges.start,
    end: children_margins_adjoin_own_edges.end && size.height is None,
  }
  let has_styles_preventing_being_collapsed_through = !style.is_block() ||
    is_bfc_root ||
    establishes_new_bfc ||
    style.position.is_out_of_flow() ||
    padding.top > 0.0 ||
    padding.bottom > 0.0 ||
    border.top > 0.0 ||
    border.bottom > 0.0

  let text_align = style.text_align
  let align_content = style.align_content
  let justify_items = style.justify_items

  // 1. Generate items
  let items = generate_block_item_list(
    tree, node_id, container_content_box_size,
  )

  // 2. Compute container width
  let container_outer_width = match known_dimensions.width {
    Some(w) => w
    None => {
      let avail_w = avs_sub_f(
        available_space.width,
        content_box_inset.horizontal_axis_sum(),
      )
      let intrinsic_w = determine_content_based_container_width(
          tree, leaf_fn, items, avail_w,
        ) +
        content_box_inset.horizontal_axis_sum()
      fmax(
        f_clamp_opt(intrinsic_w, min_size.width, max_size.width),
        padding_border_size.width,
      )
    }
  }

  if run_mode == ComputeSize {
    match known_dimensions.height {
      Some(container_outer_height) =>
        return LayoutOutput::from_outer_size({
          width: container_outer_width,
          height: container_outer_height,
        })
      None => ()
    }
    if inputs.axis == Horizontal {
      return LayoutOutput::from_outer_size({
        width: container_outer_width,
        height: 0.0,
      })
    }
  }

  let container_percentage_resolution_height : Double? = match
    percentage_basis_dimensions.height {
    Some(h) => Some(h)
    None =>
      if inputs.sizing_mode == InherentSize {
        opt_max_opt(size.height, min_size.height)
      } else {
        None
      }
  }

  // 3. Perform final item layout and return content height
  let percentage_resolution_width = parent_size.width.unwrap_or(
    container_outer_width,
  )
  let resolved_padding = resolve_rect_lp_or_zero(
    raw_padding,
    Some(percentage_resolution_width),
  )
  let resolved_border = resolve_rect_lp_or_zero(
    raw_border,
    Some(percentage_resolution_width),
  )
  let resolved_content_box_inset = resolved_padding
    .add(resolved_border)
    .add(scrollbar_gutter)

  let (
    inflow_overflow_rect_init,
    intrinsic_outer_height,
    first_child_top_margin_set,
    last_child_bottom_margin_set,
    first_baseline_init,
  ) = perform_final_layout_on_in_flow_children(
    tree, leaf_fn, run_mode, items, container_outer_width, container_percentage_resolution_height,
    resolved_content_box_inset, resolved_border, resolved_padding, text_align, justify_items,
    direction, own_margins_collapse_with_children, children_margins_adjoin_own_edges,
    is_scroll_container,
  )
  let mut inflow_overflow_rect = inflow_overflow_rect_init
  let mut first_baseline = first_baseline_init

  let container_outer_height = fmax(
    known_dimensions.height.unwrap_or(
      f_clamp_opt(intrinsic_outer_height, min_size.height, max_size.height),
    ),
    padding_border_size.height,
  )
  let final_outer_size : Size[Double] = {
    width: container_outer_width,
    height: container_outer_height,
  }

  let height_constrained_by_min_height = match min_size.height {
    Some(h) => h > 0.0 && h >= container_outer_height
    None => false
  }
  let own_bottom_margin_collapses_with_children = own_margins_collapse_with_children.end &&
    !height_constrained_by_min_height

  if align_content.keyword != Normal {
    let container_inner_height = container_outer_height -
      resolved_content_box_inset.vertical_axis_sum()
    let inflow_content_height = intrinsic_outer_height -
      resolved_content_box_inset.vertical_axis_sum()
    let free_space = container_inner_height - inflow_content_height
    let group_offset = compute_block_align_content_offset(
      align_content, free_space,
    )
    first_baseline = opt_add_f(first_baseline, group_offset)
    let mut any_in_flow = false
    for i = 0; i < items.length(); i = i + 1 {
      let item = items[i]
      match item.final_layout {
        Some(l) => {
          any_in_flow = true
          l.location.y = l.location.y + group_offset
        }
        None => ()
      }
      if item.position.is_out_of_flow() {
        item.static_position.y = item.static_position.y + group_offset
      }
    }
    if any_in_flow {
      inflow_overflow_rect = Rect::zero()
      let overflow_container : ScrollableOverflowContainer = {
        parent_is_scroll_container: is_scroll_container,
        parent_size: final_outer_size
        .sub(resolved_border.sum_axes())
        .sub(scrollbar_gutter.sum_axes()),
        reversed: { x: direction.is_rtl(), y: false, },
        padding: resolved_padding,
      }
      for i = 0; i < items.length(); i = i + 1 {
        let item = items[i]
        match item.final_layout {
          Some(layout) => {
            let contribution_location : Point[Double] = {
              x: layout.location.x -
              resolved_border.left -
              scrollbar_gutter.left,
              y: layout.location.y - resolved_border.top,
            }
            inflow_overflow_rect = inflow_overflow_rect.union(
              compute_scrollable_overflow_contribution(
                contribution_location,
                layout.size,
                layout.scrollable_overflow_rect.rect,
                layout.border,
                item.overflow,
                item.contain,
                overflow_container,
                layout.margin.map(fn(v) { fmin(v, 0.0) }),
              ),
            )
          }
          None => ()
        }
      }
    }
  }

  let mut all_in_flow_children_can_be_collapsed_through = true
  for i = 0; i < items.length(); i = i + 1 {
    let item = items[i]
    if !item.position.is_out_of_flow() && !item.can_be_collapsed_through {
      all_in_flow_children_can_be_collapsed_through = false
      break
    }
  }
  let can_be_collapsed_through = !has_styles_preventing_being_collapsed_through &&
    container_outer_height == 0.0 &&
    all_in_flow_children_can_be_collapsed_through

  let top_margin = if own_margins_collapse_with_children.start {
    first_child_top_margin_set
  } else {
    CollapsibleMarginSet::from_margin(
      raw_margin.top.resolve_or_zero(parent_size.width),
    )
  }
  let bottom_margin = if own_bottom_margin_collapses_with_children {
    last_child_bottom_margin_set
  } else {
    CollapsibleMarginSet::from_margin(
      raw_margin.bottom.resolve_or_zero(parent_size.width),
    )
  }

  let output : LayoutOutput = {
    size: final_outer_size,
    scrollable_overflow_rect: ScrollableOverflow::zero(),
    baselines: Baselines::from_first(first_baseline),
    top_margin,
    bottom_margin,
    margins_can_collapse_through: can_be_collapsed_through,
    oof_candidates: [],
    oof_positioning_area: None,
  }

  if run_mode == ComputeSize {
    return output
  }

  for i = 0; i < items.length(); i = i + 1 {
    match items[i].final_layout {
      Some(layout) => tree.set_unrounded_layout(items[i].node_id, layout)
      None => ()
    }
  }

  // 4. Collect out-of-flow candidates
  let candidates : Array[OofCandidate] = []
  for i = 0; i < items.length(); i = i + 1 {
    let item = items[i]
    if item.position.is_out_of_flow() {
      let inline_area : Line[Double] = {
        start: resolved_content_box_inset.left,
        end: container_outer_width - resolved_content_box_inset.right,
      }
      let block_area : Line[Double] = {
        start: item.static_position.y,
        end: item.static_position.y,
      }
      let justify_self = item.justify_self
        .unwrap_or(justify_items)
        .resolve_self_relative(item.direction, direction, true)
      let align_self = item.align_self
        .unwrap_or(AlignItems::normal())
        .resolve_self_relative(item.direction, direction, false)
      candidates.push({
        node: item.node_id,
        order: item.order,
        position: item.position,
        static_position: {
          x: AxisStaticPosition::from_alignment(
            justify_self,
            inline_area,
            direction.is_rtl(),
          ),
          y: AxisStaticPosition::from_alignment(align_self, block_area, false),
        },
      })
    } else if !item.oof_candidates.is_empty() {
      match item.final_layout {
        Some(layout) =>
          for c in item.oof_candidates {
            candidates.push(c.translate(layout.location))
          }
        None =>
          for c in item.oof_candidates {
            candidates.push(c)
          }
      }
    }
  }

  let absolute_position_inset = resolved_border.add(scrollbar_gutter)
  let absolute_position_area = final_outer_size.sub(
    absolute_position_inset.sum_axes(),
  )
  let absolute_position_offset : Point[Double] = {
    x: absolute_position_inset.left,
    y: absolute_position_inset.top,
  }
  output.oof_candidates = candidates
  let final_output : LayoutOutput = {
    ..output,
    oof_positioning_area: Some({
      size: absolute_position_area,
      offset: absolute_position_offset,
    }),
  }

  let client_width = fmax(
    final_outer_size.width -
    resolved_border.horizontal_axis_sum() -
    scrollbar_gutter.horizontal_axis_sum(),
    0.0,
  )
  if direction.is_rtl() {
    inflow_overflow_rect = inflow_overflow_rect.union({
      left: 0.0,
      right: client_width,
      top: 0.0,
      bottom: 0.0,
    })
  }
  if is_scroll_container {
    inflow_overflow_rect = inflow_overflow_rect.union({
      left: if direction.is_rtl() {
        fmin(client_width - resolved_padding.left, 0.0)
      } else {
        0.0
      },
      right: if direction.is_rtl() {
        client_width
      } else {
        resolved_padding.right
      },
      top: 0.0,
      bottom: resolved_padding.bottom,
    })
  }
  final_output.scrollable_overflow_rect = finalize_scrollable_overflow(
    inflow_overflow_rect,
    final_outer_size
    .sub(resolved_border.sum_axes())
    .sub(scrollbar_gutter.sum_axes()),
    { x: direction.is_rtl(), y: false, },
    is_scroll_container,
  )

  // 5. Perform hidden layout on hidden children
  let len = tree.child_count(node_id)
  for order = 0; order < len; order = order + 1 {
    let child = tree.get_child_id(node_id, order)
    if tree.get_style(child).display == None {
      tree.set_unrounded_layout(child, Layout::with_order(order))
      let _ = tree.compute_child_layout(leaf_fn, child, LayoutInput::hidden())
    }
  }

  final_output
}

///|
fn generate_block_item_list(
  tree : TaffyTree,
  node : NodeId,
  node_inner_size : Size[Double?],
) -> Array[BlockItem] {
  let result : Array[BlockItem] = []
  let len = tree.child_count(node)
  let mut order = 0
  for i = 0; i < len; i = i + 1 {
    let child_node_id = tree.get_child_id(node, i)
    let child_style = tree.get_style(child_node_id)
    if child_style.display == None {
      continue
    }
    let aspect_ratio = child_style.aspect_ratio
    let padding = resolve_rect_lp_or_zero(
      child_style.padding,
      node_inner_size.width,
    )
    let border = resolve_rect_lp_or_zero(
      child_style.border,
      node_inner_size.width,
    )
    let pb_sum = padding.add(border).sum_axes()
    let box_sizing_adjustment = if child_style.box_sizing == ContentBox {
      pb_sum
    } else {
      Size::zero()
    }
    let position = child_style.position
    let overflow = child_style.overflow
    let is_block = child_style.is_block()
    let is_table = child_style.item_is_table
    let is_compressible_replaced = child_style.is_compressible_replaced()
    let min_content_width_cap : Double? = if is_compressible_replaced {
      let w = child_style.size.width.maybe_resolve(Some(0.0))
      let mw = child_style.max_size.width.maybe_resolve(Some(0.0))
      let capped : Double? = match w {
        Some(wv) => Some(f_min_opt(wv, mw))
        None => mw
      }
      opt_add_f(capped, box_sizing_adjustment.width)
    } else {
      None
    }
    let is_scroll_container = overflow.x.is_scroll_container() ||
      overflow.y.is_scroll_container()
    let contain = child_style.contain
    let is_in_same_bfc = is_block &&
      !is_table &&
      !position.is_out_of_flow() &&
      !is_scroll_container &&
      !contain.establishes_independent_formatting_context() &&
      child_style.align_content.keyword == Normal

    result.push({
      node_id: child_node_id,
      order,
      is_table,
      is_compressible_replaced,
      min_content_width_cap,
      is_in_same_bfc,
      size_style: child_style.size,
      size: size_opt_add_f(
        resolve_size_dim(child_style.size, node_inner_size).maybe_apply_aspect_ratio(
          aspect_ratio,
        ),
        box_sizing_adjustment,
      ),
      min_size: size_opt_add_f(
        resolve_size_lpa(child_style.min_size, node_inner_size).maybe_apply_aspect_ratio(
          aspect_ratio,
        ),
        box_sizing_adjustment,
      ),
      max_size: size_opt_add_f(
        resolve_size_lpa(child_style.max_size, node_inner_size).maybe_apply_aspect_ratio(
          aspect_ratio,
        ),
        box_sizing_adjustment,
      ),
      overflow,
      contain,
      scrollbar_width: child_style.scrollbar_width,
      position,
      direction: child_style.direction,
      align_self: child_style.align_self,
      justify_self: child_style.justify_self,
      inset: child_style.inset,
      margin: child_style.margin,
      padding,
      border,
      padding_border_sum: pb_sum,
      static_position: Point::zero(),
      can_be_collapsed_through: false,
      final_layout: None,
      oof_candidates: [],
    })
    order = order + 1
  }
  result
}
