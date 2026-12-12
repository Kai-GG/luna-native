// Shared out-of-flow (position: absolute / fixed) layout ported from Taffy (MIT License).

///|
fn align_in_line(
  container : Line[Double],
  size : Double,
  edge : AxisStaticEdge,
) -> Double {
  match edge {
    Start => container.start
    End => container.end - size
    Center => (container.start + container.end - size) / 2.0
  }
}

///|
#derive(Eq)
priv enum OofAlignment {
  Normal
  Stretch
  Start
  Center
  End
}

///|
fn OofAlignment::from_resolved(alignment : AlignSelf) -> OofAlignment {
  match alignment.keyword {
    Normal => Normal
    Stretch => Stretch
    Center => Center
    End | FlexEnd | SelfEnd => End
    Start | FlexStart | SelfStart | Baseline => Start
  }
}

///|
fn OofAlignment::physical_edge(
  self : OofAlignment,
  reversed : Bool,
) -> AxisStaticEdge {
  match (self, reversed) {
    (Center, _) => Center
    (End, false) | (Normal | Stretch | Start, true) => End
    (End, true) | (Normal | Stretch | Start, false) => Start
  }
}

///|
priv struct OofAxis {
  cb_size : Double
  inset : Line[Double?]
  margin : Line[Double?]
  static_position : AxisStaticPosition
  alignment : OofAlignment
  safety : AlignmentSafety
  is_inline : Bool
  reversed : Bool
  is_scroll_axis : Bool
}

///|
fn OofAxis::start_edge(self : OofAxis) -> AxisStaticEdge {
  if self.reversed {
    End
  } else {
    Start
  }
}

///|
fn OofAxis::end_edge(self : OofAxis) -> AxisStaticEdge {
  if self.reversed {
    Start
  } else {
    End
  }
}

///|
fn OofAxis::inset_modified_containing_block(self : OofAxis) -> Line[Double] {
  let (imcb, weaker_edge) : (Line[Double], AxisStaticEdge) = match
    (self.inset.start, self.inset.end) {
    (Some(s), Some(e)) =>
      ({ start: s, end: self.cb_size - e, }, self.end_edge())
    (Some(s), None) => ({ start: s, end: self.cb_size, }, End)
    (None, Some(e)) => ({ start: 0.0, end: self.cb_size - e, }, Start)
    (None, None) => {
      let sp = self.static_position
      let line : Line[Double] = match sp.align.keyword {
        Start => { start: sp.area.start, end: self.cb_size, }
        End => { start: 0.0, end: sp.area.end, }
        Center => {
          let center = (sp.area.start + sp.area.end) / 2.0
          let start_dist = center
          let end_dist = self.cb_size - center
          if start_dist.abs() <= end_dist.abs() {
            { start: 0.0, end: 2.0 * start_dist, }
          } else {
            { start: self.cb_size - 2.0 * end_dist, end: self.cb_size, }
          }
        }
      }
      (line, self.end_edge())
    }
  }
  if imcb.end < imcb.start {
    match weaker_edge {
      Start => imcb.start = imcb.end
      End | Center => imcb.end = imcb.start
    }
  }
  imcb
}

///|
fn OofAxis::inset_modified_containing_block_size(self : OofAxis) -> Double {
  let imcb = self.inset_modified_containing_block()
  imcb.end - imcb.start
}

///|
fn OofAxis::stretch_fit_size(self : OofAxis) -> Double {
  let non_auto_margin = self.margin.start.unwrap_or(0.0) +
    self.margin.end.unwrap_or(0.0)
  fmax(self.inset_modified_containing_block_size() - non_auto_margin, 0.0)
}

///|
fn OofAxis::is_stretch_sized(
  self : OofAxis,
  is_replaced : Bool,
  is_table : Bool,
) -> Bool {
  let no_auto_inset = self.inset.start is Some(_) && self.inset.end is Some(_)
  no_auto_inset &&
  (match self.alignment {
    Stretch => true
    Normal => !is_replaced && !is_table
    _ => false
  })
}

///|
fn OofAxis::resolve_margins(self : OofAxis, size : Double) -> Line[Double] {
  let both_insets = self.inset.start is Some(_) && self.inset.end is Some(_)
  let imcb = self.inset_modified_containing_block()
  let free_space = imcb.end - imcb.start - size
  match (self.margin.start, self.margin.end) {
    (Some(s), Some(e)) => { start: s, end: e, }
    _ if !both_insets =>
      {
        start: self.margin.start.unwrap_or(0.0),
        end: self.margin.end.unwrap_or(0.0),
      }
    (Some(s), None) => { start: s, end: free_space - s, }
    (None, Some(e)) => { start: free_space - e, end: e, }
    (None, None) =>
      if free_space < 0.0 && self.is_inline {
        if self.reversed {
          { start: free_space, end: 0.0, }
        } else {
          { start: 0.0, end: free_space, }
        }
      } else {
        { start: free_space / 2.0, end: free_space / 2.0, }
      }
  }
}

///|
fn OofAxis::position(
  self : OofAxis,
  size : Double,
  margin : Line[Double],
) -> Double {
  let imcb = self.inset_modified_containing_block()
  match (self.inset.start, self.inset.end) {
    (None, None) => {
      let sp = self.static_position
      let margin_box_size = size + margin.start + margin.end
      let offset = if sp.align.safety == Safe &&
        margin_box_size > imcb.end - imcb.start {
        align_in_line(imcb, margin_box_size, self.start_edge())
      } else {
        align_in_line(sp.area, margin_box_size, sp.align.keyword)
      }
      offset + margin.start
    }
    (Some(_), None) => imcb.start + margin.start
    (None, Some(_)) => imcb.end - size - margin.end
    (Some(_), Some(_)) => {
      if self.margin.start is None || self.margin.end is None {
        return imcb.start + margin.start
      }
      let margin_box_size = size + margin.start + margin.end
      let imcb_size = imcb.end - imcb.start
      let edge = self.alignment.physical_edge(self.reversed)
      let margin_box_start = match self.safety {
        Unsafe => align_in_line(imcb, margin_box_size, edge)
        Safe => {
          let e = if margin_box_size > imcb_size {
            self.start_edge()
          } else {
            edge
          }
          align_in_line(imcb, margin_box_size, e)
        }
        Default =>
          if margin_box_size <= imcb_size || self.alignment == Normal {
            align_in_line(imcb, margin_box_size, edge)
          } else {
            let limit : Line[Double] = {
              start: fmin(imcb.start, 0.0),
              end: fmax(imcb.end, self.cb_size),
            }
            if self.is_scroll_axis {
              if self.reversed {
                limit.start = neg_inf
              } else {
                limit.end = pos_inf
              }
            }
            if margin_box_size <= limit.end - limit.start {
              let start = align_in_line(imcb, margin_box_size, edge)
              fmax(fmin(start, limit.end - margin_box_size), limit.start)
            } else {
              align_in_line(limit, margin_box_size, self.start_edge())
            }
          }
      }
      margin_box_start + margin.start
    }
  }
}

///|
priv struct OofBoxLayout {
  layout : Layout
  surfaced : Array[OofCandidate]
  overflow : Point[Overflow]
  contain : Contain
}

///|
fn layout_oof_box(
  tree : TaffyTree,
  leaf_fn : (LayoutInput, NodeId, Style) -> LayoutOutput,
  candidate : OofCandidate,
  area_size_in : Size[Double],
  area_offset_in : Point[Double],
  direction : Direction,
  container_overflow : Point[Overflow],
  grid_owner : NodeId?,
  before_layout : (TaffyTree, LayoutInput) -> Unit,
) -> OofBoxLayout {
  let child_style = tree.get_style(candidate.node)
  let (area_size, area_offset) : (Size[Double], Point[Double]) = match
    grid_owner {
    Some(owner) =>
      match tree.get_detailed_grid_info(owner) {
        Some(grid_info) => {
          let area_rect : Rect[Double] = {
            left: area_offset_in.x,
            right: area_offset_in.x + area_size_in.width,
            top: area_offset_in.y,
            bottom: area_offset_in.y + area_size_in.height,
          }
          let grid_area = grid_info.resolve_absolute_grid_area(
            child_style.grid_row,
            child_style.grid_column,
            direction,
            area_rect,
          )
          (
            {
              width: grid_area.right - grid_area.left,
              height: grid_area.bottom - grid_area.top,
            },
            { x: grid_area.left, y: grid_area.top, },
          )
        }
        None => (area_size_in, area_offset_in)
      }
    None => (area_size_in, area_offset_in)
  }
  let area_width = area_size.width
  let area_height = area_size.height

  let aspect_ratio = child_style.aspect_ratio
  let margin : Rect[Double?] = child_style.margin.map(fn(m) {
    m.resolve_to_option(area_width)
  })
  let padding = resolve_rect_lp_or_zero(child_style.padding, Some(area_width))
  let border = resolve_rect_lp_or_zero(child_style.border, Some(area_width))
  let padding_border_sum = padding.add(border).sum_axes()
  let box_sizing_adjustment = if child_style.box_sizing == ContentBox {
    padding_border_sum
  } else {
    Size::zero()
  }

  let left = child_style.inset.left.maybe_resolve(Some(area_width))
  let right = child_style.inset.right.maybe_resolve(Some(area_width))
  let top = child_style.inset.top.maybe_resolve(Some(area_height))
  let bottom = child_style.inset.bottom.maybe_resolve(Some(area_height))

  let area_opt : Size[Double?] = {
    width: Some(area_width),
    height: Some(area_height),
  }
  let size_style = child_style.size
  let style_size = size_opt_add_f(
    resolve_size_dim(size_style, area_opt).maybe_apply_aspect_ratio(
      aspect_ratio,
    ),
    box_sizing_adjustment,
  )
  let min_size = size_opt_max_f(
    size_opt_add_f(
      resolve_size_lpa(child_style.min_size, area_opt).maybe_apply_aspect_ratio(
        aspect_ratio,
      ),
      box_sizing_adjustment,
    ).or({
      width: Some(padding_border_sum.width),
      height: Some(padding_border_sum.height),
    }),
    padding_border_sum,
  )
  let max_size = size_opt_add_f(
    resolve_size_lpa(child_style.max_size, area_opt).maybe_apply_aspect_ratio(
      aspect_ratio,
    ),
    box_sizing_adjustment,
  )
  let mut known_dimensions = size_opt_clamp_opt(style_size, min_size, max_size)

  let is_replaced = child_style.item_is_replaced
  let is_table = child_style.item_is_table
  let item_direction = child_style.direction
  let justify_self = child_style.justify_self
    .unwrap_or(AlignItems::normal())
    .resolve_self_relative(item_direction, direction, true)
  let align_self = child_style.align_self
    .unwrap_or(AlignItems::normal())
    .resolve_self_relative(item_direction, direction, false)
  let overflow = child_style.overflow
  let scrollbar_width = child_style.scrollbar_width
  let contain = child_style.contain

  let static_position : Point[AxisStaticPosition] = {
    x: {
      area: {
        start: candidate.static_position.x.area.start - area_offset.x,
        end: candidate.static_position.x.area.end - area_offset.x,
      },
      align: candidate.static_position.x.align,
    },
    y: {
      area: {
        start: candidate.static_position.y.area.start - area_offset.y,
        end: candidate.static_position.y.area.end - area_offset.y,
      },
      align: candidate.static_position.y.align,
    },
  }

  let horizontal : OofAxis = {
    cb_size: area_width,
    inset: { start: left, end: right, },
    margin: { start: margin.left, end: margin.right, },
    static_position: static_position.x,
    alignment: OofAlignment::from_resolved(justify_self),
    safety: justify_self.safety,
    is_inline: true,
    reversed: direction.is_rtl(),
    is_scroll_axis: container_overflow.x.is_scroll_container(),
  }
  let vertical : OofAxis = {
    cb_size: area_height,
    inset: { start: top, end: bottom, },
    margin: { start: margin.top, end: margin.bottom, },
    static_position: static_position.y,
    alignment: OofAlignment::from_resolved(align_self),
    safety: align_self.safety,
    is_inline: false,
    reversed: false,
    is_scroll_axis: container_overflow.y.is_scroll_container(),
  }

  let stretch_fit_size : Size[Double] = {
    width: horizontal.stretch_fit_size(),
    height: vertical.stretch_fit_size(),
  }
  let mut avail_num = stretch_fit_size
  if is_table {
    let non_auto_margin = margin.map(fn(m) { m.unwrap_or(0.0) })
    avail_num = avail_num.fmin({
      width: fmax(area_width - non_auto_margin.horizontal_axis_sum(), 0.0),
      height: fmax(area_height - non_auto_margin.vertical_axis_sum(), 0.0),
    })
  }
  let available_space : Size[AvailableSpace] = size_f_clamp_opt(
    avail_num, min_size, max_size,
  ).map(fn(v) { AvailableSpace::Definite(v) })

  let keyword_height_is_measured = if size_style.width.is_sizing_keyword() ||
    size_style.height.is_sizing_keyword() {
    let hm = resolve_absolute_sizing_keywords(
      tree,
      leaf_fn,
      candidate.node,
      known_dimensions,
      size_style,
      area_size,
      { left, right, top, bottom, },
      margin,
      ContentSize,
    )
    known_dimensions = size_opt_clamp_opt(
      known_dimensions.maybe_apply_aspect_ratio(aspect_ratio),
      min_size,
      max_size,
    )
    hm
  } else {
    false
  }

  let stretch_width = known_dimensions.width is None &&
    horizontal.is_stretch_sized(is_replaced, is_table)
  let stretch_height = known_dimensions.height is None &&
    vertical.is_stretch_sized(is_replaced, is_table)
  let both_explicit_stretch = horizontal.alignment == Stretch &&
    vertical.alignment == Stretch
  let stretch_aspect_ratio : Double? = if stretch_width &&
    stretch_height &&
    both_explicit_stretch {
    None
  } else {
    aspect_ratio
  }
  if stretch_width {
    if is_table {
      min_size.width = Some(
        fmax(min_size.width.unwrap_or(0.0), stretch_fit_size.width),
      )
    } else {
      known_dimensions.width = Some(stretch_fit_size.width)
      known_dimensions = size_opt_clamp_opt(
        known_dimensions.maybe_apply_aspect_ratio(stretch_aspect_ratio),
        min_size,
        max_size,
      )
    }
  }
  if known_dimensions.height is None && stretch_height {
    if is_table {
      min_size.height = Some(
        fmax(min_size.height.unwrap_or(0.0), stretch_fit_size.height),
      )
    } else {
      known_dimensions.height = Some(stretch_fit_size.height)
      known_dimensions = size_opt_clamp_opt(
        known_dimensions.maybe_apply_aspect_ratio(stretch_aspect_ratio),
        min_size,
        max_size,
      )
    }
  }

  let height_is_definite = known_dimensions.height is Some(_) &&
    !keyword_height_is_measured

  let final_size_raw : Size[Double] = match
    (known_dimensions.width, known_dimensions.height) {
    (Some(w), Some(h)) => { width: w, height: h, }
    _ => {
      let measured = tree.measure_child_size_both(
        leaf_fn,
        candidate.node,
        known_dimensions,
        area_opt,
        available_space,
        ContentSize,
        Line::false_line(),
      )
      known_dimensions.unwrap_or(measured)
    }
  }
  let final_size = size_f_clamp_opt(final_size_raw, min_size, max_size)

  let layout_input : LayoutInput = {
    known_dimensions: {
      width: Some(final_size.width),
      height: Some(final_size.height),
    },
    known_dimensions_are_definite: { width: true, height: height_is_definite, },
    parent_size: area_opt,
    available_space,
    sizing_mode: ContentSize,
    axis: Both,
    run_mode: PerformLayout,
    vertical_margins_are_collapsible: Line::false_line(),
  }
  before_layout(tree, layout_input)
  let layout_output = tree.compute_child_layout(
    leaf_fn,
    candidate.node,
    layout_input,
  )

  let horizontal_margin = horizontal.resolve_margins(final_size.width)
  let vertical_margin = vertical.resolve_margins(final_size.height)
  let resolved_margin : Rect[Double] = {
    left: horizontal_margin.start,
    right: horizontal_margin.end,
    top: vertical_margin.start,
    bottom: vertical_margin.end,
  }
  let location : Point[Double] = {
    x: horizontal.position(final_size.width, horizontal_margin) + area_offset.x,
    y: vertical.position(final_size.height, vertical_margin) + area_offset.y,
  }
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
  let layout : Layout = {
    order: candidate.order,
    size: final_size,
    scrollable_overflow_rect: layout_output.scrollable_overflow_rect,
    scrollbar_size,
    location,
    padding,
    border,
    margin: resolved_margin,
  }
  tree.set_unrounded_layout(candidate.node, layout)
  let surfaced = layout_output.oof_candidates
  layout_output.oof_candidates = []
  { layout, surfaced, overflow, contain, }
}

///|
fn perform_oof_layout(
  tree : TaffyTree,
  leaf_fn : (LayoutInput, NodeId, Style) -> LayoutOutput,
  node_id : NodeId,
  candidates : Array[OofCandidate],
  area_size : Size[Double],
  area_offset : Point[Double],
  direction : Direction,
  claims : ContainingBlockClaims,
  container_overflow : Point[Overflow],
  reversed : Point[Bool],
  hoisted : Array[NodeId],
  unclaimed : Array[OofCandidate],
) -> Rect[Double] {
  let mut absolute_overflow_rect = Rect::zero()
  if direction.is_rtl() {
    absolute_overflow_rect = absolute_overflow_rect.union({
      left: 0.0,
      right: fmax(area_size.width, 0.0),
      top: 0.0,
      bottom: 0.0,
    })
  }
  if candidates.is_empty() {
    return absolute_overflow_rect
  }
  let is_scroll_container = container_overflow.x.is_scroll_container() ||
    container_overflow.y.is_scroll_container()
  let overflow_container : ScrollableOverflowContainer = {
    parent_is_scroll_container: is_scroll_container,
    parent_size: area_size,
    reversed,
    padding: Rect::zero(),
  }
  let worklist : Array[OofCandidate] = []
  for candidate in candidates {
    if claims.for_position(candidate.position) {
      worklist.push(candidate)
    } else {
      unclaimed.push(candidate)
    }
  }
  let mut idx = 0
  while idx < worklist.length() {
    let candidate = worklist[idx]
    idx = idx + 1
    hoisted.push(candidate.node)
    let box_layout = layout_oof_box(
      tree,
      leaf_fn,
      candidate,
      area_size,
      area_offset,
      direction,
      container_overflow,
      Some(node_id),
      fn(_, _) { () },
    )
    let loc = box_layout.layout.location
    let sz = box_layout.layout.size
    if !box_layout.surfaced.is_empty() {
      for sc in box_layout.surfaced {
        let translated = sc.translate(loc)
        if claims.for_position(translated.position) {
          worklist.push(translated)
        } else {
          unclaimed.push(translated)
        }
      }
    }
    let rel_loc : Point[Double] = {
      x: loc.x - area_offset.x,
      y: loc.y - area_offset.y,
    }
    absolute_overflow_rect = absolute_overflow_rect.union(
      compute_scrollable_overflow_contribution(
        rel_loc,
        sz,
        box_layout.layout.scrollable_overflow_rect.rect,
        box_layout.layout.border,
        box_layout.overflow,
        box_layout.contain,
        overflow_container,
        Rect::zero(),
      ),
    )
  }
  absolute_overflow_rect
}

///|
fn compute_oof_layout(
  tree : TaffyTree,
  leaf_fn : (LayoutInput, NodeId, Style) -> LayoutOutput,
  node_id : NodeId,
  output : LayoutOutput,
) -> Unit {
  let area = match output.oof_positioning_area {
    Some(a) => a
    None => return
  }
  if output.oof_candidates.is_empty() {
    tree.clear_hoisted_children(node_id)
    return
  }
  let style = tree.get_style(node_id)
  let direction = style.direction
  let claims = style.is_containing_block()
  let overflow = style.overflow
  let candidates = output.oof_candidates
  output.oof_candidates = []
  let reversed = output.scrollable_overflow_rect.reversed
  let hoisted : Array[NodeId] = []
  let unclaimed : Array[OofCandidate] = []
  let oof_overflow = perform_oof_layout(
    tree,
    leaf_fn,
    node_id,
    candidates,
    area.size,
    area.offset,
    direction,
    claims,
    overflow,
    reversed,
    hoisted,
    unclaimed,
  )
  tree.clear_hoisted_children(node_id)
  tree.add_hoisted_children(node_id, hoisted)
  output.oof_candidates = unclaimed
  let is_scroll_container = overflow.x.is_scroll_container() ||
    overflow.y.is_scroll_container()
  let oof_finalized = finalize_scrollable_overflow(
      oof_overflow,
      area.size,
      reversed,
      is_scroll_container,
    ).rect
  output.scrollable_overflow_rect = finalize_scrollable_overflow(
    output.scrollable_overflow_rect.rect.union(oof_finalized),
    area.size,
    reversed,
    is_scroll_container,
  )
}
