// Block layout child sizing, positioning, and margin collapsing ported from Taffy (MIT License).

///|
fn resolve_stretch_height(
  height_style : Dimension,
  container_inner_height : Double?,
  item_margin : Rect[Double],
  margins_treated_as_zero : Line[Bool],
) -> Double? {
  if !height_style.is_stretch() {
    return None
  }
  match container_inner_height {
    None => None
    Some(h) => {
      let mut height = h
      if !margins_treated_as_zero.start {
        height = height - item_margin.top
      }
      if !margins_treated_as_zero.end {
        height = height - item_margin.bottom
      }
      Some(height)
    }
  }
}

///|
fn resolve_block_relative_offset(
  item : BlockItem,
  parent_size : Size[Double?],
  direction : Direction,
) -> Point[Double] {
  if item.position != Relative {
    return Point::zero()
  }
  let left = item.inset.left.maybe_resolve(parent_size.width)
  let right = item.inset.right.maybe_resolve(parent_size.width)
  let top = item.inset.top.maybe_resolve(parent_size.height)
  let bottom = item.inset.bottom.maybe_resolve(parent_size.height)
  let x = if direction.is_rtl() {
    match right {
      Some(r) => -r
      None => left.unwrap_or(0.0)
    }
  } else {
    match left {
      Some(l) => l
      None =>
        match right {
          Some(r) => -r
          None => 0.0
        }
    }
  }
  let y = match top {
    Some(t) => t
    None =>
      match bottom {
        Some(b) => -b
        None => 0.0
      }
  }
  { x, y, }
}

///|
fn determine_content_based_container_width(
  tree : TaffyTree,
  leaf_fn : (LayoutInput, NodeId, Style) -> LayoutOutput,
  items : Array[BlockItem],
  available_width : AvailableSpace,
) -> Double {
  let available_space : Size[AvailableSpace] = {
    width: available_width,
    height: MinContent,
  }
  let mut max_child_width = 0.0
  for i = 0; i < items.length(); i = i + 1 {
    let item = items[i]
    if item.position.is_out_of_flow() {
      continue
    }
    let known_dimensions = size_opt_clamp_opt(
      item.size,
      item.min_size,
      item.max_size,
    )
    let item_x_margin_sum = resolve_rect_lpa_or_zero(
      item.margin,
      available_space.width.into_option(),
    ).horizontal_axis_sum()
    let width = match known_dimensions.width {
      Some(w) => w
      None => {
        let item_available_width : AvailableSpace = match
          resolve_sizing_keyword(item.size_style.width, None, None) {
          Some(Measure(av_w)) => av_w
          Some(Exact(w)) => Definite(w)
          None => avs_sub_f(available_space.width, item_x_margin_sum)
        }
        let measured_w = tree.measure_child_size(
          leaf_fn,
          item.node_id,
          known_dimensions,
          Size::none(),
          { width: item_available_width, height: available_space.height, },
          InherentSize,
          Horizontal,
          if item.is_in_same_bfc {
            { start: true, end: true, }
          } else {
            Line::false_line()
          },
        )
        match (item.min_content_width_cap, item_available_width) {
          (Some(cap), MinContent) =>
            f_max_opt(fmin(measured_w, cap), item.min_size.width)
          (Some(cap), Definite(avail)) =>
            f_max_opt(fmin(measured_w, fmax(cap, avail)), item.min_size.width)
          _ => measured_w
        }
      }
    }
    let total_w = fmax(width, item.padding_border_sum.width) + item_x_margin_sum
    max_child_width = fmax(max_child_width, total_w)
  }
  max_child_width
}

///|
fn block_item_known_dimensions(
  tree : TaffyTree,
  leaf_fn : (LayoutInput, NodeId, Style) -> LayoutOutput,
  item : BlockItem,
  stretch_width : Double,
  container_inner_width : Double,
  container_percentage_resolution_height : Double?,
  item_non_auto_margin : Rect[Double],
  children_margins_adjoin_own_edges : Line[Bool],
  parent_size : Size[Double?],
  is_stretch : Bool,
  is_fit_content : Bool,
) -> Size[Double?] {
  if (item.is_table || item.is_compressible_replaced) && !is_stretch {
    return Size::none()
  }
  let width_style = if is_fit_content && item.size_style.width.is_auto() {
    Dimension::FitContentKeyword
  } else {
    item.size_style.width
  }
  let keyword_width : Double? = match
    resolve_sizing_keyword(
      width_style,
      Some(stretch_width),
      Some(container_inner_width),
    ) {
    Some(Exact(w)) => Some(w)
    Some(Measure(item_available_width)) =>
      Some(
        tree.measure_child_size(
          leaf_fn,
          item.node_id,
          Size::none(),
          parent_size,
          { width: item_available_width, height: MaxContent, },
          InherentSize,
          Horizontal,
          if item.is_in_same_bfc {
            { start: true, end: true, }
          } else {
            Line::false_line()
          },
        ),
      )
    None => None
  }
  let keyword_height = resolve_stretch_height(
    item.size_style.height,
    container_percentage_resolution_height,
    item_non_auto_margin,
    children_margins_adjoin_own_edges,
  )
  let raw_w = match item.size.width {
    Some(w) => w
    None =>
      match keyword_width {
        Some(kw) => kw
        None => stretch_width
      }
  }
  let clamped_w = f_clamp_opt(raw_w, item.min_size.width, item.max_size.width)
  let raw_h : Double? = match item.size.height {
    Some(h) => Some(h)
    None => keyword_height
  }
  size_opt_clamp_opt(
    { width: Some(clamped_w), height: raw_h, },
    item.min_size,
    item.max_size,
  )
}

///|
fn perform_final_layout_on_in_flow_children(
  tree : TaffyTree,
  leaf_fn : (LayoutInput, NodeId, Style) -> LayoutOutput,
  run_mode : RunMode,
  items : Array[BlockItem],
  container_outer_width : Double,
  container_percentage_resolution_height_in : Double?,
  resolved_content_box_inset : Rect[Double],
  resolved_border : Rect[Double],
  resolved_padding : Rect[Double],
  text_align : TextAlign,
  justify_items : AlignItems,
  direction : Direction,
  own_margins_collapse_with_children : Line[Bool],
  children_margins_adjoin_own_edges : Line[Bool],
  is_scroll_container : Bool,
) -> (Rect[Double], Double, CollapsibleMarginSet, CollapsibleMarginSet, Double?) {
  let container_inner_width = fmax(
    container_outer_width - resolved_content_box_inset.horizontal_axis_sum(),
    0.0,
  )
  let overflow_container : ScrollableOverflowContainer = {
    parent_is_scroll_container: is_scroll_container,
    parent_size: {
      width: container_inner_width + resolved_padding.horizontal_axis_sum(),
      height: 0.0,
    },
    reversed: { x: direction.is_rtl(), y: false, },
    padding: resolved_padding,
  }
  let container_percentage_resolution_height = opt_sub_f(
    container_percentage_resolution_height_in,
    resolved_content_box_inset.vertical_axis_sum(),
  )
  let parent_size : Size[Double?] = {
    width: Some(container_inner_width),
    height: container_percentage_resolution_height,
  }

  let mut inflow_overflow_rect = Rect::zero()
  let mut committed_y_offset = resolved_content_box_inset.top
  let mut y_offset_for_absolute = resolved_content_box_inset.top
  let mut first_child_top_margin_set = CollapsibleMarginSet::zero()
  let mut active_collapsible_margin_set = CollapsibleMarginSet::zero()
  let mut is_collapsing_with_first_margin_set = true
  let mut first_baseline : Double? = None

  for i = 0; i < items.length(); i = i + 1 {
    let item = items[i]
    if item.position.is_out_of_flow() {
      let x = match direction {
        Ltr => resolved_content_box_inset.left
        Rtl => container_outer_width - resolved_content_box_inset.right
      }
      item.static_position = { x, y: y_offset_for_absolute, }
      continue
    }

    let item_margin : Rect[Double?] = item.margin.map(fn(m) {
      m.resolve_to_option(container_inner_width)
    })
    let item_non_auto_margin = item_margin.map(fn(m) { m.unwrap_or(0.0) })
    let item_non_auto_x_margin_sum = item_non_auto_margin.horizontal_axis_sum()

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

    let justify_self = item.justify_self
      .unwrap_or(justify_items)
      .resolve_self_relative(item.direction, direction, true)
    let is_stretch = justify_self.keyword == Stretch
    let non_stretch_justify_self : AlignItems? = match justify_self.keyword {
      Normal | Stretch => None
      _ => Some(justify_self)
    }

    let stretch_width = fmax(
      container_inner_width - item_non_auto_x_margin_sum,
      0.0,
    )
    let mut y_margin_offset = 0.0
    if !item.is_in_same_bfc {
      if !is_collapsing_with_first_margin_set ||
        !own_margins_collapse_with_children.start {
        y_margin_offset = active_collapsible_margin_set
          .collapse_with_margin(item_non_auto_margin.top)
          .resolve()
      }
    }
    let min_y = committed_y_offset + y_margin_offset

    let item_inputs : LayoutInput = {
      run_mode,
      sizing_mode: InherentSize,
      axis: Both,
      known_dimensions: block_item_known_dimensions(
        tree,
        leaf_fn,
        item,
        stretch_width,
        container_inner_width,
        container_percentage_resolution_height,
        item_non_auto_margin,
        children_margins_adjoin_own_edges,
        parent_size,
        is_stretch,
        non_stretch_justify_self is Some(_),
      ),
      known_dimensions_are_definite: { width: true, height: true, },
      parent_size,
      available_space: { width: Definite(stretch_width), height: MaxContent, },
      vertical_margins_are_collapsible: if item.is_in_same_bfc {
        { start: true, end: true, }
      } else {
        Line::false_line()
      },
    }

    let item_layout = if item.is_in_same_bfc {
      tree.compute_block_child_layout(leaf_fn, item.node_id, item_inputs, false)
    } else {
      tree.compute_child_layout(leaf_fn, item.node_id, item_inputs)
    }
    item.oof_candidates = item_layout.oof_candidates.copy()
    let final_size = item_layout.size

    let top_margin_set = item_layout.top_margin.collapse_with_margin(
      item_margin.top.unwrap_or(0.0),
    )
    let bottom_margin_set = item_layout.bottom_margin.collapse_with_margin(
      item_margin.bottom.unwrap_or(0.0),
    )

    let free_x_space = fmax(0.0, stretch_width - final_size.width)
    let auto_margin_count = (if item_margin.left is None { 1 } else { 0 }) +
      (if item_margin.right is None { 1 } else { 0 })
    let x_axis_auto_margin_size = if auto_margin_count > 0 {
      free_x_space / auto_margin_count.to_double()
    } else {
      0.0
    }
    let resolved_margin : Rect[Double] = {
      left: item_margin.left.unwrap_or(x_axis_auto_margin_size),
      right: item_margin.right.unwrap_or(x_axis_auto_margin_size),
      top: item_margin.top.unwrap_or(0.0),
      bottom: item_margin.bottom.unwrap_or(0.0),
    }

    let inset_offset = resolve_block_relative_offset(
      item, parent_size, direction,
    )

    if item.is_in_same_bfc &&
      (
        !is_collapsing_with_first_margin_set ||
        !own_margins_collapse_with_children.start
      ) {
      y_margin_offset = active_collapsible_margin_set
        .collapse_with_set(top_margin_set)
        .resolve()
    }

    item.can_be_collapsed_through = item_layout.margins_can_collapse_through
    item.static_position = if item.is_in_same_bfc {
      let uncleared_y = committed_y_offset +
        active_collapsible_margin_set.resolve()
      {
        x: match direction {
          Ltr => resolved_content_box_inset.left
          Rtl =>
            container_outer_width -
            resolved_content_box_inset.right -
            final_size.width
        },
        y: uncleared_y,
      }
    } else {
      {
        x: match direction {
          Ltr => resolved_content_box_inset.left
          Rtl =>
            resolved_content_box_inset.left +
            container_inner_width -
            final_size.width
        },
        y: min_y,
      }
    }

    let location : Point[Double] = if item.is_in_same_bfc {
      {
        x: match direction {
          Ltr =>
            resolved_content_box_inset.left +
            inset_offset.x +
            resolved_margin.left
          Rtl =>
            container_outer_width -
            resolved_content_box_inset.right -
            final_size.width -
            resolved_margin.right +
            inset_offset.x
        },
        y: committed_y_offset + y_margin_offset + inset_offset.y,
      }
    } else {
      {
        x: match direction {
          Ltr =>
            resolved_content_box_inset.left +
            resolved_margin.left +
            inset_offset.x
          Rtl =>
            resolved_content_box_inset.left +
            container_inner_width -
            final_size.width -
            resolved_margin.right +
            inset_offset.x
        },
        y: min_y + inset_offset.y,
      }
    }

    let has_auto_x_margin = item_margin.left is None ||
      item_margin.right is None
    let item_outer_width = final_size.width +
      resolved_margin.horizontal_axis_sum()
    match (non_stretch_justify_self, has_auto_x_margin) {
      (Some(js), false) => {
        let container_start = resolved_content_box_inset.left
        let free_x = container_inner_width - item_outer_width
        let keyword = if js.safety == Safe && free_x < 0.0 {
          AlignItemsKeyword::Start
        } else {
          js.keyword
        }
        let offset = match keyword {
          Center => free_x / 2.0
          End | FlexEnd | SelfEnd =>
            if !direction.is_rtl() {
              free_x
            } else {
              0.0
            }
          _ => if direction.is_rtl() { free_x } else { 0.0 }
        }
        location.x = container_start +
          resolved_margin.left +
          inset_offset.x +
          offset
      }
      (None, _) if item_outer_width < container_inner_width => {
        let free_x = container_inner_width - item_outer_width
        match (text_align, direction) {
          (Auto, _) => ()
          (LegacyLeft, Ltr) => ()
          (LegacyLeft, Rtl) => location.x = location.x - free_x
          (LegacyRight, Ltr) => location.x = location.x + free_x
          (LegacyRight, Rtl) => ()
          (LegacyCenter, Ltr) => location.x = location.x + free_x / 2.0
          (LegacyCenter, Rtl) => location.x = location.x - free_x / 2.0
        }
      }
      _ => ()
    }

    if first_baseline is None {
      let cb = child_first_baseline(
        item_layout.baselines.first,
        final_size.height,
        item.overflow.y,
      )
      first_baseline = match cb {
        Some(b) => Some(location.y - inset_offset.y + b)
        None => None
      }
    }

    item.final_layout = Some({
      order: item.order,
      size: final_size,
      scrollable_overflow_rect: item_layout.scrollable_overflow_rect,
      scrollbar_size,
      location,
      padding: item.padding,
      border: item.border,
      margin: resolved_margin,
    })

    let contribution_location : Point[Double] = {
      x: location.x - resolved_content_box_inset.left + resolved_padding.left,
      y: location.y - resolved_border.top,
    }
    inflow_overflow_rect = inflow_overflow_rect.union(
      compute_scrollable_overflow_contribution(
        contribution_location,
        final_size,
        item_layout.scrollable_overflow_rect.rect,
        item.border,
        item.overflow,
        item.contain,
        overflow_container,
        resolved_margin.map(fn(v) { fmin(v, 0.0) }),
      ),
    )

    if is_collapsing_with_first_margin_set {
      if item.can_be_collapsed_through {
        first_child_top_margin_set = first_child_top_margin_set
          .collapse_with_set(top_margin_set)
          .collapse_with_set(bottom_margin_set)
      } else {
        first_child_top_margin_set = first_child_top_margin_set.collapse_with_set(
          top_margin_set,
        )
        is_collapsing_with_first_margin_set = false
      }
    }

    if item.can_be_collapsed_through {
      active_collapsible_margin_set = active_collapsible_margin_set
        .collapse_with_set(top_margin_set)
        .collapse_with_set(bottom_margin_set)
      y_offset_for_absolute = committed_y_offset +
        final_size.height +
        y_margin_offset
    } else {
      committed_y_offset = location.y - inset_offset.y + final_size.height
      active_collapsible_margin_set = bottom_margin_set
      y_offset_for_absolute = committed_y_offset +
        active_collapsible_margin_set.resolve()
    }
  }

  let last_child_bottom_margin_set = active_collapsible_margin_set
  let bottom_y_margin_offset = if own_margins_collapse_with_children.end ||
    (
      is_collapsing_with_first_margin_set &&
      own_margins_collapse_with_children.start
    ) {
    0.0
  } else {
    last_child_bottom_margin_set.resolve()
  }

  committed_y_offset = committed_y_offset +
    resolved_content_box_inset.bottom +
    bottom_y_margin_offset
  let content_height = fmax(0.0, committed_y_offset)
  (
    inflow_overflow_rect, content_height, first_child_top_margin_set, last_child_bottom_margin_set,
    first_baseline,
  )
}
