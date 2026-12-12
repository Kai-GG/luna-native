// Shared alignment, scrollable overflow, and sizing-keyword helpers ported from Taffy (MIT License).

///|
fn child_first_baseline(
  first_baseline : Double?,
  height : Double,
  overflow_y : Overflow,
) -> Double? {
  if overflow_y.is_scroll_container() {
    Some(fmax(fmin(first_baseline.unwrap_or(height), height), 0.0))
  } else {
    first_baseline
  }
}

///|
fn resolve_self_alignment_safety(
  alignment : AlignItems,
  overflows : Bool,
) -> AlignItemsKeyword {
  if alignment.safety == Safe && overflows {
    Start
  } else {
    alignment.keyword
  }
}

///|
fn apply_alignment_fallback(
  free_space : Double,
  num_items : Int32,
  alignment_mode : AlignContent,
) -> AlignContentKeyword {
  let mut keyword : AlignContentKeyword = match alignment_mode.keyword {
    Normal => Stretch
    other => other
  }
  let mut is_safe = alignment_mode.safety == Safe
  if num_items <= 1 || free_space <= 0.0 {
    match keyword {
      Stretch => keyword = FlexStart
      SpaceBetween => {
        keyword = FlexStart
        is_safe = true
      }
      SpaceAround | SpaceEvenly => {
        keyword = Center
        is_safe = true
      }
      _ => ()
    }
  }
  if free_space <= 0.0 && is_safe {
    keyword = Start
  }
  keyword
}

///|
fn compute_alignment_offset(
  free_space : Double,
  num_items : Int32,
  gap : Double,
  alignment_mode : AlignContentKeyword,
  layout_is_flex_reversed : Bool,
  is_first : Bool,
) -> Double {
  if is_first {
    match alignment_mode {
      Start => 0.0
      FlexStart => if layout_is_flex_reversed { free_space } else { 0.0 }
      End => free_space
      FlexEnd => if layout_is_flex_reversed { 0.0 } else { free_space }
      Center => free_space / 2.0
      Normal | Stretch => 0.0
      SpaceBetween => 0.0
      SpaceAround =>
        if free_space >= 0.0 {
          free_space / num_items.to_double() / 2.0
        } else {
          free_space / 2.0
        }
      SpaceEvenly =>
        if free_space >= 0.0 {
          free_space / (num_items + 1).to_double()
        } else {
          free_space / 2.0
        }
    }
  } else {
    let fs = fmax(free_space, 0.0)
    gap +
    (match alignment_mode {
      Start | FlexStart | End | FlexEnd | Center | Normal | Stretch => 0.0
      SpaceBetween => fs / (num_items - 1).to_double()
      SpaceAround => fs / num_items.to_double()
      SpaceEvenly => fs / (num_items + 1).to_double()
    })
  }
}

///|
priv struct ScrollableOverflowContainer {
  parent_is_scroll_container : Bool
  parent_size : Size[Double]
  reversed : Point[Bool]
  padding : Rect[Double]
}

///|
fn compute_scrollable_overflow_contribution(
  location : Point[Double],
  size : Size[Double],
  scrollable_overflow_rect : Rect[Double],
  border : Rect[Double],
  overflow : Point[Overflow],
  contain : Contain,
  container : ScrollableOverflowContainer,
  margin : Rect[Double],
) -> Rect[Double] {
  let sor : Rect[Double] = {
    left: scrollable_overflow_rect.left + border.left,
    right: scrollable_overflow_rect.right + border.left,
    top: scrollable_overflow_rect.top + border.top,
    bottom: scrollable_overflow_rect.bottom + border.top,
  }
  let is_scroll_container = overflow.x.is_scroll_container() ||
    overflow.y.is_scroll_container()
  let overflow_is_contained = contain.contains_scrollable_overflow()
  let prop_x = !is_scroll_container &&
    !overflow_is_contained &&
    overflow.x == Visible
  let prop_y = !is_scroll_container &&
    !overflow_is_contained &&
    overflow.y == Visible
  let end_w = if prop_x { fmax(size.width, sor.right) } else { size.width }
  let end_h = if prop_y { fmax(size.height, sor.bottom) } else { size.height }
  if end_w <= 0.0 || end_h <= 0.0 {
    return Rect::zero()
  }
  let start_x = if prop_x { fmin(0.0, sor.left) } else { 0.0 }
  let start_y = if prop_y { fmin(0.0, sor.top) } else { 0.0 }
  let contribution : Rect[Double] = {
    left: location.x + start_x,
    right: location.x + end_w,
    top: location.y + start_y,
    bottom: location.y + end_h,
  }
  let is_wholly_unreachable = (if container.reversed.x {
      contribution.left >= container.parent_size.width
    } else {
      contribution.right <= 0.0
    }) ||
    (if container.reversed.y {
      contribution.top >= container.parent_size.height
    } else {
      contribution.bottom <= 0.0
    })
  if container.parent_is_scroll_container && is_wholly_unreachable {
    Rect::zero()
  } else if container.parent_is_scroll_container {
    let padded : Rect[Double] = {
      left: contribution.left,
      right: contribution.right,
      top: contribution.top,
      bottom: contribution.bottom,
    }
    if container.reversed.x {
      padded.left = fmin(
        padded.left,
        location.x - fmax(0.0, container.padding.left + margin.left),
      )
    } else {
      padded.right = fmax(
        padded.right,
        location.x +
        size.width +
        fmax(0.0, container.padding.right + margin.right),
      )
    }
    if container.reversed.y {
      padded.top = fmin(
        padded.top,
        location.y - fmax(0.0, container.padding.top + margin.top),
      )
    } else {
      padded.bottom = fmax(
        padded.bottom,
        location.y +
        size.height +
        fmax(0.0, container.padding.bottom + margin.bottom),
      )
    }
    padded
  } else {
    contribution
  }
}

///|
fn finalize_scrollable_overflow(
  rect_in : Rect[Double],
  size_in : Size[Double],
  reversed : Point[Bool],
  is_scroll_container : Bool,
) -> ScrollableOverflow {
  let rect : Rect[Double] = {
    left: rect_in.left,
    right: rect_in.right,
    top: rect_in.top,
    bottom: rect_in.bottom,
  }
  let size : Size[Double] = {
    width: fmax(size_in.width, 0.0),
    height: fmax(size_in.height, 0.0),
  }
  let rev = if is_scroll_container {
    if reversed.x {
      rect.right = fmin(rect.right, size.width)
    } else {
      rect.left = 0.0
    }
    if reversed.y {
      rect.bottom = fmin(rect.bottom, size.height)
    } else {
      rect.top = 0.0
    }
    reversed
  } else {
    { x: false, y: false, }
  }
  ScrollableOverflow::new(rect, rev)
}

///|
priv enum SizingKeywordResolution {
  Measure(AvailableSpace)
  Exact(Double)
}

///|
fn resolve_sizing_keyword(
  style : Dimension,
  stretch_size : Double?,
  percent_resolution_basis : Double?,
) -> SizingKeywordResolution? {
  match style {
    MinContent => Some(Measure(MinContent))
    MaxContent => Some(Measure(MaxContent))
    FitContentPx(v) => Some(Measure(Definite(v)))
    FitContentPercent(p) =>
      match percent_resolution_basis {
        Some(basis) => Some(Measure(Definite(basis * p)))
        None => None
      }
    FitContentKeyword =>
      match stretch_size {
        Some(sz) => Some(Measure(Definite(sz)))
        None => None
      }
    Stretch =>
      match stretch_size {
        Some(sz) => Some(Exact(sz))
        None => None
      }
    _ => None
  }
}

///|
fn resolve_absolute_sizing_keywords(
  tree : TaffyTree,
  leaf_fn : (LayoutInput, NodeId, Style) -> LayoutOutput,
  node : NodeId,
  known_dimensions : Size[Double?],
  size_style : Size[Dimension],
  area_size : Size[Double],
  inset : Rect[Double?],
  margin : Rect[Double?],
  sizing_mode : SizingMode,
) -> Bool {
  let stretch_size : Size[Double] = {
    width: fmax(
      area_size.width -
      inset.left.unwrap_or(0.0) -
      inset.right.unwrap_or(0.0) -
      margin.left.unwrap_or(0.0) -
      margin.right.unwrap_or(0.0),
      0.0,
    ),
    height: fmax(
      area_size.height -
      inset.top.unwrap_or(0.0) -
      inset.bottom.unwrap_or(0.0) -
      margin.top.unwrap_or(0.0) -
      margin.bottom.unwrap_or(0.0),
      0.0,
    ),
  }
  let keyword_width = match known_dimensions.width {
    None =>
      resolve_sizing_keyword(
        size_style.width,
        Some(stretch_size.width),
        Some(area_size.width),
      )
    Some(_) => None
  }
  let keyword_height = match known_dimensions.height {
    None =>
      resolve_sizing_keyword(
        size_style.height,
        Some(stretch_size.height),
        Some(area_size.height),
      )
    Some(_) => None
  }
  let height_is_measured = match keyword_height {
    Some(Measure(_)) => true
    _ => false
  }
  match (keyword_width, keyword_height) {
    (Some(Measure(av_w)), Some(Measure(av_h))) => {
      let measured = tree.measure_child_size_both(
        leaf_fn,
        node,
        Size::none(),
        { width: Some(area_size.width), height: Some(area_size.height), },
        { width: av_w, height: av_h, },
        sizing_mode,
        Line::false_line(),
      )
      known_dimensions.width = Some(measured.width)
      known_dimensions.height = Some(measured.height)
    }
    _ => {
      match keyword_width {
        Some(Exact(w)) => known_dimensions.width = Some(w)
        Some(Measure(av_w)) =>
          known_dimensions.width = Some(
            tree.measure_child_size(
              leaf_fn,
              node,
              known_dimensions,
              { width: Some(area_size.width), height: Some(area_size.height), },
              { width: av_w, height: Definite(stretch_size.height), },
              sizing_mode,
              Horizontal,
              Line::false_line(),
            ),
          )
        None => ()
      }
      match keyword_height {
        Some(Exact(h)) => known_dimensions.height = Some(h)
        Some(Measure(av_h)) => {
          let av_w : AvailableSpace = match known_dimensions.width {
            Some(w) => Definite(w)
            None => Definite(stretch_size.width)
          }
          known_dimensions.height = Some(
            tree.measure_child_size(
              leaf_fn,
              node,
              known_dimensions,
              { width: Some(area_size.width), height: Some(area_size.height), },
              { width: av_w, height: av_h, },
              sizing_mode,
              Vertical,
              Line::false_line(),
            ),
          )
        }
        None => ()
      }
    }
  }
  height_is_measured
}
