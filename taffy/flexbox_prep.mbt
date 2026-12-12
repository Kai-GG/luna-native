// Flexbox preparation steps: constants, item generation, available space, and flex base size.
// Ported from Taffy (MIT License).

///|
fn compute_constants(
  style : Style,
  known_dimensions : Size[Double?],
  known_dimensions_are_definite : Size[Bool],
  parent_size : Size[Double?],
) -> AlgoConstants {
  let dir = style.flex_direction
  let is_row = dir.is_row()
  let is_column = dir.is_column()
  let flex_wrap = style.flex_wrap
  let is_wrap = flex_wrap.is_multi_line()
  let is_wrap_reverse = flex_wrap.is_reverse()
  let is_balance = flex_wrap.is_balance()
  let line_count : Int32? = if is_wrap {
    let lc = if style.flex_line_count < 1 { 1 } else { style.flex_line_count }
    Some(lc)
  } else {
    None
  }

  let aspect_ratio = style.aspect_ratio
  let padding = resolve_rect_lp_or_zero(style.padding, parent_size.width)
  let border = resolve_rect_lp_or_zero(style.border, parent_size.width)
  let padding_border_sum = padding.sum_axes().add(border.sum_axes())
  let box_sizing_adjustment = if style.box_sizing == ContentBox {
    padding_border_sum
  } else {
    Size::zero()
  }

  let align_items = resolve_normal_alignment(style.align_items)
  let align_content = match style.align_content.keyword {
    Normal => AlignContent::stretch()
    _ => style.align_content
  }
  let justify_content = match style.justify_content.keyword {
    Normal => AlignContent::flex_start()
    _ => style.justify_content
  }
  let layout_direction = style.direction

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
  let content_box_inset = padding.add(border)
  content_box_inset.bottom = content_box_inset.bottom + scrollbar_gutter.y
  match layout_direction {
    Ltr =>
      content_box_inset.right = content_box_inset.right + scrollbar_gutter.x
    Rtl => content_box_inset.left = content_box_inset.left + scrollbar_gutter.x
  }

  let padding_box_inset = border.add({
    left: if layout_direction.is_rtl() {
      scrollbar_gutter.x
    } else {
      0.0
    },
    right: if layout_direction.is_rtl() {
      0.0
    } else {
      scrollbar_gutter.x
    },
    top: 0.0,
    bottom: scrollbar_gutter.y,
  })
  let resolved_padding : Rect[Double] = {
    left: content_box_inset.left -
    border.left -
    (if layout_direction.is_rtl() { scrollbar_gutter.x } else { 0.0 }),
    right: content_box_inset.right -
    border.right -
    (if layout_direction.is_rtl() { 0.0 } else { scrollbar_gutter.x }),
    top: content_box_inset.top - border.top,
    bottom: content_box_inset.bottom - border.bottom - scrollbar_gutter.y,
  }

  let node_outer_size = known_dimensions
  let node_inner_size = size_opt_sub_f(
    node_outer_size,
    content_box_inset.sum_axes(),
  )
  let known_main_size_is_definite = known_dimensions_are_definite.main(dir)
  let has_definite_main_size = known_main_size_is_definite &&
    known_dimensions.main(dir) is Some(_)
  let known_cross_size_is_definite = known_dimensions_are_definite.cross(dir)
  let has_definite_cross_size = known_cross_size_is_definite &&
    known_dimensions.cross(dir) is Some(_)
  let gap = resolve_size_lp_or_zero(style.gap, node_inner_size)

  let container_size = Size::zero().with_main(
    dir,
    node_outer_size.main(dir).unwrap_or(0.0),
  )
  let inner_container_size = Size::zero().with_main(
    dir,
    node_inner_size.main(dir).unwrap_or(0.0),
  )

  {
    dir,
    layout_direction,
    is_row,
    is_column,
    is_wrap,
    is_wrap_reverse,
    is_balance,
    line_count,
    min_size: size_opt_add_f(
      resolve_size_lpa(style.min_size, parent_size).maybe_apply_aspect_ratio(
        aspect_ratio,
      ),
      box_sizing_adjustment,
    ),
    max_size: size_opt_add_f(
      resolve_size_lpa(style.max_size, parent_size).maybe_apply_aspect_ratio(
        aspect_ratio,
      ),
      box_sizing_adjustment,
    ),
    border,
    gap,
    content_box_inset,
    padding_box_inset,
    padding: resolved_padding,
    scrollbar_gutter,
    is_scroll_container,
    align_items,
    align_content,
    justify_content,
    node_outer_size,
    node_inner_size,
    known_main_size_is_definite,
    known_cross_size_is_definite,
    has_definite_main_size,
    has_definite_cross_size,
    container_size,
    inner_container_size,
  }
}

///|
fn resolve_relative_inset(
  inset : Rect[Double?],
  constants : AlgoConstants,
) -> Size[Double] {
  let direction = constants.dir
  let is_rtl_row = direction.is_row() && constants.layout_direction.is_rtl()
  let is_rtl_column = direction.is_column() &&
    constants.layout_direction.is_rtl()
  let main_val = if is_rtl_row {
    match inset.main_end(direction) {
      Some(v) => v
      None =>
        match inset.main_start(direction) {
          Some(p) => -p
          None => 0.0
        }
    }
  } else {
    match inset.main_start(direction) {
      Some(v) => v
      None =>
        match inset.main_end(direction) {
          Some(p) => -p
          None => 0.0
        }
    }
  }
  let cross_val = if is_rtl_column {
    match inset.cross_end(direction) {
      Some(p) => -p
      None => inset.cross_start(direction).unwrap_or(0.0)
    }
  } else {
    match inset.cross_start(direction) {
      Some(v) => v
      None =>
        match inset.cross_end(direction) {
          Some(p) => -p
          None => 0.0
        }
    }
  }
  let out = Size::zero()
  out.set_main(direction, main_val)
  out.set_cross(direction, cross_val)
  out
}

///|
fn generate_anonymous_flex_items(
  tree : TaffyTree,
  node : NodeId,
  constants : AlgoConstants,
) -> Array[FlexItem] {
  let percent_resolution_size : Size[Double?] = {
    width: constants.node_inner_size.width,
    height: constants.node_inner_size.height,
  }
  if !constants.known_main_size_is_definite {
    percent_resolution_size.set_main(constants.dir, None)
  }
  if !constants.known_cross_size_is_definite {
    percent_resolution_size.set_cross(constants.dir, None)
  }

  let flex_items : Array[FlexItem] = []
  let child_count = tree.child_count(node)
  for index = 0; index < child_count; index = index + 1 {
    let child = tree.get_child_id(node, index)
    let child_style = tree.get_style(child)
    if child_style.position.is_out_of_flow() || child_style.display == None {
      continue
    }
    let aspect_ratio = child_style.aspect_ratio
    let padding = resolve_rect_lp_or_zero(
      child_style.padding,
      constants.node_inner_size.width,
    )
    let border = resolve_rect_lp_or_zero(
      child_style.border,
      constants.node_inner_size.width,
    )
    let box_sizing_adjustment = if child_style.box_sizing == ContentBox {
      padding.add(border).sum_axes()
    } else {
      Size::zero()
    }
    let relative_inset = if child_style.position == Relative {
      let inset : Rect[Double?] = {
        left: child_style.inset.left.maybe_resolve(
          constants.node_inner_size.width,
        ),
        right: child_style.inset.right.maybe_resolve(
          constants.node_inner_size.width,
        ),
        top: child_style.inset.top.maybe_resolve(
          constants.node_inner_size.height,
        ),
        bottom: child_style.inset.bottom.maybe_resolve(
          constants.node_inner_size.height,
        ),
      }
      resolve_relative_inset(inset, constants)
    } else {
      Size::zero()
    }
    let align_self = resolve_normal_alignment(
      child_style.align_self.unwrap_or(constants.align_items),
    ).resolve_self_relative(
      child_style.direction,
      constants.layout_direction,
      constants.is_column,
    )
    flex_items.push({
      node: child,
      order: index,
      size: size_opt_add_f(
        resolve_size_dim(child_style.size, percent_resolution_size).maybe_apply_aspect_ratio(
          aspect_ratio,
        ),
        box_sizing_adjustment,
      ),
      size_style: child_style.size,
      min_size: size_opt_add_f(
        resolve_size_lpa(child_style.min_size, percent_resolution_size),
        box_sizing_adjustment,
      ),
      max_size: size_opt_add_f(
        resolve_size_lpa(child_style.max_size, percent_resolution_size),
        box_sizing_adjustment,
      ),
      aspect_ratio,
      relative_inset,
      margin: resolve_rect_lpa_or_zero(
        child_style.margin,
        constants.node_inner_size.width,
      ),
      margin_is_auto: child_style.margin.map(fn(m) { m.is_auto() }),
      padding,
      border,
      align_self,
      overflow: child_style.overflow,
      contain: child_style.contain,
      scrollbar_width: child_style.scrollbar_width,
      flex_grow: child_style.flex_grow,
      flex_shrink: child_style.flex_shrink,
      flex_basis_is_definite: false,
      flex_basis: 0.0,
      inner_flex_basis: 0.0,
      violation: 0.0,
      frozen: false,
      resolved_minimum_main_size: 0.0,
      hypothetical_inner_size: Size::zero(),
      hypothetical_outer_size: Size::zero(),
      target_size: Size::zero(),
      outer_target_size: Size::zero(),
      content_flex_fraction: 0.0,
      baseline: 0.0,
      offset_main: 0.0,
      offset_cross: 0.0,
      oof_candidates: [],
    })
  }
  flex_items
}

///|
fn determine_available_space(
  known_dimensions : Size[Double?],
  outer_available_space : Size[AvailableSpace],
  constants : AlgoConstants,
) -> Size[AvailableSpace] {
  let width = match known_dimensions.width {
    Some(nw) =>
      AvailableSpace::Definite(
        fmax(nw - constants.content_box_inset.horizontal_axis_sum(), 0.0),
      )
    None =>
      avs_max_f(
        avs_sub_f(
          outer_available_space.width,
          constants.content_box_inset.horizontal_axis_sum(),
        ),
        0.0,
      )
  }
  let height = match known_dimensions.height {
    Some(nh) =>
      AvailableSpace::Definite(
        fmax(nh - constants.content_box_inset.vertical_axis_sum(), 0.0),
      )
    None =>
      avs_max_f(
        avs_sub_f(
          outer_available_space.height,
          constants.content_box_inset.vertical_axis_sum(),
        ),
        0.0,
      )
  }
  { width, height, }
}

///|
fn compute_child_flex_basis(
  tree : TaffyTree,
  leaf_fn : (LayoutInput, NodeId, Style) -> LayoutOutput,
  constants : AlgoConstants,
  available_space : Size[AvailableSpace],
  child : FlexItem,
  flex_basis_style : Dimension,
  flex_basis : Double?,
  percent_resolution_main_size : Double?,
  child_known_dimensions : Size[Double?],
  child_parent_size : Size[Double?],
  cross_axis_available_space : AvailableSpace,
  child_cross_size_is_definite : Bool,
) -> Double {
  let dir = constants.dir
  let main_size = child.size.main(dir)
  let main_stretch_size = opt_max_f(
    opt_sub_f(percent_resolution_main_size, child.margin.main_axis_sum(dir)),
    0.0,
  )

  let keyword_main_available_space : AvailableSpace? = if flex_basis_style.is_content() {
    None
  } else if flex_basis_style.is_sizing_keyword() {
    match
      resolve_sizing_keyword(
        flex_basis_style, main_stretch_size, percent_resolution_main_size,
      ) {
      Some(Exact(sz)) => {
        child.flex_basis_is_definite = true
        return sz
      }
      Some(Measure(av)) => Some(av)
      None => None
    }
  } else {
    let resolved_fb : Double? = match flex_basis {
      Some(fb) => Some(fb)
      None => if flex_basis_style.is_auto() { main_size } else { None }
    }
    match resolved_fb {
      Some(fb) => {
        child.flex_basis_is_definite = true
        return fb
      }
      None => ()
    }
    if flex_basis_style.is_auto() {
      match
        resolve_sizing_keyword(
          child.size_style.main(dir),
          main_stretch_size,
          percent_resolution_main_size,
        ) {
        Some(Exact(sz)) => {
          child.flex_basis_is_definite = true
          return sz
        }
        Some(Measure(av)) => Some(av)
        None => None
      }
    } else {
      None
    }
  }

  if child_cross_size_is_definite {
    match (child.aspect_ratio, child_known_dimensions.cross(dir)) {
      (Some(ratio), Some(cross)) => {
        child.flex_basis_is_definite = true
        return if dir.is_row() { cross * ratio } else { cross / ratio }
      }
      _ => ()
    }
  }

  let main_avail : AvailableSpace = match keyword_main_available_space {
    Some(av) => av
    None =>
      if available_space.main(dir) == MinContent {
        MinContent
      } else {
        MaxContent
      }
  }
  let child_available_space : Size[AvailableSpace] = {
    width: MaxContent,
    height: MaxContent,
  }
  child_available_space.set_main(dir, main_avail)
  child_available_space.set_cross(dir, cross_axis_available_space)

  tree.measure_child_size(
    leaf_fn,
    child.node,
    child_known_dimensions,
    child_parent_size,
    child_available_space,
    ContentSize,
    dir.main_axis(),
    Line::false_line(),
  )
}

///|
fn determine_flex_base_size(
  tree : TaffyTree,
  leaf_fn : (LayoutInput, NodeId, Style) -> LayoutOutput,
  constants : AlgoConstants,
  available_space : Size[AvailableSpace],
  flex_items : Array[FlexItem],
) -> Unit {
  let dir = constants.dir
  for i = 0; i < flex_items.length(); i = i + 1 {
    let child = flex_items[i]
    let child_style = tree.get_style(child.node)

    let cross_axis_parent_size = constants.node_inner_size.cross(dir)
    let child_parent_size = Size::from_cross(dir, cross_axis_parent_size)

    let transferred_min_size = child.min_size.maybe_apply_aspect_ratio(
      child.aspect_ratio,
    )
    let transferred_max_size = child.max_size.maybe_apply_aspect_ratio(
      child.aspect_ratio,
    )
    let child_min_cross = transferred_min_size.cross(dir)
    let child_max_cross = transferred_max_size.cross(dir)

    let cross_axis_available_space : AvailableSpace = match
      available_space.cross(dir) {
      Definite(val) =>
        Definite(
          f_clamp_opt(
            fmax(
              constants.divided_cross_space(
                cross_axis_parent_size.unwrap_or(val),
              ) -
              child.margin.cross_axis_sum(dir),
              0.0,
            ),
            child_min_cross,
            child_max_cross,
          ),
        )
      MinContent =>
        match child_min_cross {
          Some(mn) => Definite(mn)
          None => MinContent
        }
      MaxContent =>
        match child_max_cross {
          Some(mx) => Definite(mx)
          None => MaxContent
        }
    }

    let mut child_cross_size_is_definite = child.size.cross(dir) is Some(_)
    let child_known_dimensions : Size[Double?] = child.size.with_main(dir, None)
    child_known_dimensions.set_cross(
      dir,
      opt_clamp_opt(
        child_known_dimensions.cross(dir),
        transferred_min_size.cross(dir),
        transferred_max_size.cross(dir),
      ),
    )
    if child.align_self == AlignItems::stretch() &&
      !child.margin_is_auto.cross_start(constants.dir) &&
      !child.margin_is_auto.cross_end(constants.dir) &&
      child_known_dimensions.cross(dir) is None {
      child_known_dimensions.set_cross(
        dir,
        cross_axis_available_space.into_option(),
      )
      child_cross_size_is_definite = !constants.is_wrap &&
        constants.has_definite_cross_size &&
        cross_axis_parent_size is Some(_)
    }

    let box_sizing_adjustment = child
      .box_sizing_adjustment(child_style)
      .main(dir)
    let percent_resolution_main_size : Double? = if constants.known_main_size_is_definite {
      constants.node_inner_size.main(dir)
    } else {
      None
    }
    let flex_basis_style = child_style.flex_basis
    let flex_basis = opt_add_f(
      flex_basis_style.maybe_resolve(percent_resolution_main_size),
      box_sizing_adjustment,
    )

    child.flex_basis = compute_child_flex_basis(
      tree, leaf_fn, constants, available_space, child, flex_basis_style, flex_basis,
      percent_resolution_main_size, child_known_dimensions, child_parent_size, cross_axis_available_space,
      child_cross_size_is_definite,
    )

    let padding_border_sum = child.padding.main_axis_sum(constants.dir) +
      child.border.main_axis_sum(constants.dir)
    child.flex_basis = fmax(child.flex_basis, padding_border_sum)
    child.inner_flex_basis = child.flex_basis - padding_border_sum

    let pb_axes = child.padding.add(child.border).sum_axes()
    let pb_axes_opt : Size[Double?] = {
      width: Some(pb_axes.width),
      height: Some(pb_axes.height),
    }
    let overflow_min : Size[Double?] = {
      width: child.overflow.x.maybe_into_automatic_min_size(),
      height: child.overflow.y.maybe_into_automatic_min_size(),
    }
    let style_min_main_size = child.min_size.or(overflow_min).main(dir)

    child.resolved_minimum_main_size = match style_min_main_size {
      Some(v) => v
      None => {
        let child_av : Size[AvailableSpace] = {
          width: MinContent,
          height: MinContent,
        }
        child_av.set_cross(dir, cross_axis_available_space)
        let min_content_main_size = tree.measure_child_size(
          leaf_fn,
          child.node,
          child_known_dimensions,
          child_parent_size,
          child_av,
          ContentSize,
          dir.main_axis(),
          Line::false_line(),
        )
        let clamped_min = f_min_opt(
          f_min_opt(min_content_main_size, child.size.main(dir)),
          transferred_max_size.main(dir),
        )
        f_max_opt(clamped_min, pb_axes_opt.main(dir))
      }
    }

    let hypothetical_inner_min_main = f_max_opt(
      f_max_opt(
        child.resolved_minimum_main_size,
        transferred_min_size.main(constants.dir),
      ),
      pb_axes_opt.main(constants.dir),
    )
    let hypothetical_inner_size = f_clamp_opt(
      child.flex_basis,
      Some(hypothetical_inner_min_main),
      transferred_max_size.main(constants.dir),
    )
    let hypothetical_outer_size = hypothetical_inner_size +
      child.margin.main_axis_sum(constants.dir)

    child.hypothetical_inner_size.set_main(
      constants.dir,
      hypothetical_inner_size,
    )
    child.hypothetical_outer_size.set_main(
      constants.dir,
      hypothetical_outer_size,
    )
  }
}
