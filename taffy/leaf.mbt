// Leaf node layout computation ported from Taffy (MIT License).

///|
priv struct LeafSizing {
  min_size : Size[Double?]
  max_size : Size[Double?]
  padding_border : Size[Double]
  box_sizing_adjustment : Size[Double]
  aspect_ratio : Double?
}

///|
fn LeafSizing::clamp_width(self : LeafSizing, width : Double) -> Double {
  fmax(
    f_clamp_opt(width, self.min_size.width, self.max_size.width),
    self.padding_border.width,
  )
}

///|
fn LeafSizing::clamp_height(self : LeafSizing, height : Double) -> Double {
  fmax(
    f_clamp_opt(height, self.min_size.height, self.max_size.height),
    self.padding_border.height,
  )
}

///|
fn LeafSizing::height_from_width(
  self : LeafSizing,
  width : Double,
  ratio : Double,
) -> Double {
  (width - self.box_sizing_adjustment.width) / ratio +
  self.box_sizing_adjustment.height
}

///|
fn LeafSizing::preferred_size(
  self : LeafSizing,
  known_dimensions : Size[Double?],
  style_size : Size[Double?],
) -> Size[Double?] {
  let size = known_dimensions.or(style_size)
  match self.aspect_ratio {
    None => size
    Some(ratio) =>
      match (size.width, size.height) {
        (Some(width), None) if style_size.width is Some(_) =>
          {
            width: size.width,
            height: Some(self.height_from_width(self.clamp_width(width), ratio)),
          }
        (None, Some(height)) if style_size.height is Some(_) => {
          let h = self.clamp_height(height) - self.box_sizing_adjustment.height
          {
            width: Some(h * ratio + self.box_sizing_adjustment.width),
            height: size.height,
          }
        }
        _ => size
      }
  }
}

///|
fn LeafSizing::used_size(
  self : LeafSizing,
  preferred : Size[Double?],
  measured : Size[Double],
) -> Size[Double] {
  let width = self.clamp_width(preferred.width.unwrap_or(measured.width))
  let height = match (preferred.height, self.aspect_ratio) {
    (Some(h), _) => h
    (None, Some(ratio)) =>
      fmax(measured.height, self.height_from_width(width, ratio))
    (None, None) => measured.height
  }
  { width, height: self.clamp_height(height), }
}

///|
/// Compute the layout of a leaf node using `measure_function` to determine its
/// intrinsic content size when not fully determined by styles/constraints.
pub fn compute_leaf_layout(
  inputs : LayoutInput,
  style : Style,
  measure_function : (Size[Double?], Size[AvailableSpace]) -> Size[Double],
) -> LayoutOutput {
  let known_dimensions = inputs.known_dimensions
  let parent_size = inputs.parent_size
  let available_space = inputs.available_space
  let sizing_mode = inputs.sizing_mode
  let run_mode = inputs.run_mode

  let padding = resolve_rect_lp_or_zero(style.padding, parent_size.width)
  let border = resolve_rect_lp_or_zero(style.border, parent_size.width)
  let padding_border = padding.add(border)
  let pb_sum = padding_border.sum_axes()
  let box_sizing_adjustment = if style.box_sizing == ContentBox {
    pb_sum
  } else {
    Size::zero()
  }

  let (style_size, node_min_size, node_max_size, aspect_ratio) : (
    Size[Double?],
    Size[Double?],
    Size[Double?],
    Double?,
  ) = match sizing_mode {
    ContentSize => (Size::none(), Size::none(), Size::none(), None)
    InherentSize => {
      let ar = style.aspect_ratio
      let ss = size_opt_add_f(
        resolve_size_dim(style.size, parent_size),
        box_sizing_adjustment,
      )
      let smi = size_opt_add_f(
        resolve_size_lpa(style.min_size, parent_size).maybe_apply_aspect_ratio(
          ar,
        ),
        box_sizing_adjustment,
      )
      let sma = size_opt_add_f(
        resolve_size_lpa(style.max_size, parent_size),
        box_sizing_adjustment,
      )
      (ss, smi, sma, ar)
    }
  }

  let sizing : LeafSizing = {
    min_size: node_min_size,
    max_size: node_max_size,
    padding_border: pb_sum,
    box_sizing_adjustment,
    aspect_ratio,
  }
  let node_size = sizing.preferred_size(known_dimensions, style_size)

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
  let content_box_inset : Rect[Double] = {
    left: padding_border.left,
    right: padding_border.right + scrollbar_gutter.x,
    top: padding_border.top,
    bottom: padding_border.bottom + scrollbar_gutter.y,
  }

  let has_styles_preventing_collapse = !style.is_block() ||
    style.overflow.x.is_scroll_container() ||
    style.overflow.y.is_scroll_container() ||
    style.position.is_out_of_flow() ||
    style.contain.establishes_independent_formatting_context() ||
    padding.top > 0.0 ||
    padding.bottom > 0.0 ||
    border.top > 0.0 ||
    border.bottom > 0.0 ||
    (match node_size.height {
      Some(h) => h > 0.0
      None => false
    }) ||
    (match node_min_size.height {
      Some(h) => h > 0.0
      None => false
    })

  if run_mode == ComputeSize &&
    has_styles_preventing_collapse &&
    node_size.both_axis_defined() {
    return {
      size: sizing.used_size(node_size, Size::zero()),
      scrollable_overflow_rect: ScrollableOverflow::zero(),
      baselines: Baselines::none(),
      top_margin: CollapsibleMarginSet::zero(),
      bottom_margin: CollapsibleMarginSet::zero(),
      margins_can_collapse_through: false,
      oof_candidates: [],
      oof_positioning_area: None,
    }
  }

  let avail : Size[AvailableSpace] = {
    width: available_space.width
    .maybe_set(node_size.width)
    .map_definite_value(fn(size) {
      f_clamp_opt(size, node_min_size.width, node_max_size.width) -
      content_box_inset.horizontal_axis_sum()
    }),
    height: available_space.height
    .maybe_set(node_size.height)
    .map_definite_value(fn(size) {
      f_clamp_opt(size, node_min_size.height, node_max_size.height) -
      content_box_inset.vertical_axis_sum()
    }),
  }

  // `known_dimensions` are border-box sizes, but the measure function works in
  // content-box terms (its result gets `content_box_inset` added back), so hand
  // it the content-box part: otherwise padding and border of the node would be
  // counted twice on an axis it derives from the known one.
  let measure_known = match run_mode {
    ComputeSize =>
      {
        width: match known_dimensions.width {
          Some(w) =>
            Some(fmax(w - content_box_inset.horizontal_axis_sum(), 0.0))
          None => None
        },
        height: match known_dimensions.height {
          Some(h) => Some(fmax(h - content_box_inset.vertical_axis_sum(), 0.0))
          None => None
        },
      }
    PerformLayout | PerformHiddenLayout => Size::none()
  }
  let measured_size = measure_function(measure_known, avail)
  let size = sizing.used_size(
    node_size,
    measured_size.add(content_box_inset.sum_axes()),
  )

  let is_scroll_container = style.overflow.x.is_scroll_container() ||
    style.overflow.y.is_scroll_container()
  let is_rtl = style.direction.is_rtl()
  let start_padding = if is_rtl { padding.right } else { padding.left }
  let end_padding = if is_rtl { padding.left } else { padding.right }
  let client_width = fmax(
    size.width - border.horizontal_axis_sum() - scrollbar_gutter.x,
    0.0,
  )
  let content_end = start_padding +
    measured_size.width +
    (if is_scroll_container { end_padding } else { 0.0 })
  let rect : Rect[Double] = {
    left: if is_rtl {
      fmin(client_width - content_end, 0.0)
    } else {
      0.0
    },
    right: if is_rtl {
      client_width
    } else {
      content_end
    },
    top: 0.0,
    bottom: padding.top +
    measured_size.height +
    (if is_scroll_container { padding.bottom } else { 0.0 }),
  }
  let scrollable_overflow_rect = finalize_scrollable_overflow(
    rect,
    size
    .sub(border.sum_axes())
    .sub({ width: scrollbar_gutter.x, height: scrollbar_gutter.y, }),
    { x: is_rtl, y: false, },
    is_scroll_container,
  )

  {
    size,
    scrollable_overflow_rect,
    baselines: Baselines::none(),
    top_margin: CollapsibleMarginSet::zero(),
    bottom_margin: CollapsibleMarginSet::zero(),
    margins_can_collapse_through: !has_styles_preventing_collapse &&
    size.height == 0.0 &&
    measured_size.height == 0.0,
    oof_candidates: [],
    oof_positioning_area: None,
  }
}
