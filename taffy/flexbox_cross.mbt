// Flexbox cross-size determination, baseline calculation, and main/cross alignment.
// Ported from Taffy (MIT License).

///|
fn determine_hypothetical_cross_size(
  tree : TaffyTree,
  leaf_fn : (LayoutInput, NodeId, Style) -> LayoutOutput,
  line : FlexLine,
  constants : AlgoConstants,
  node_size : Size[Double?],
  available_space : Size[AvailableSpace],
) -> Unit {
  let dir = constants.dir
  let line_cross_size_is_known = !constants.is_wrap &&
    node_size.cross(dir) is Some(_)

  for i = 0; i < line.items.length(); i = i + 1 {
    let child = line.items[i]
    let padding_border_sum = child.padding.add(child.border).cross_axis_sum(dir)

    if line_cross_size_is_known &&
      child.is_stretched(dir) &&
      !child.participates_in_baseline_alignment(dir) {
      continue
    }

    let child_available_main : AvailableSpace = Definite(
      fmax(
        constants.container_size.main(dir) - child.margin.main_axis_sum(dir),
        0.0,
      ),
    )
    let transferred_min_cross = child.min_size
      .maybe_apply_aspect_ratio(child.aspect_ratio)
      .cross(dir)
    let transferred_max_cross = child.max_size
      .maybe_apply_aspect_ratio(child.aspect_ratio)
      .cross(dir)

    let mut child_cross = opt_max_f(
      opt_clamp_opt(
        child.size.cross(dir),
        transferred_min_cross,
        transferred_max_cross,
      ),
      padding_border_sum,
    )

    let base_avail_cross = avs_max_f(
      avs_clamp_opt(
        available_space
        .cross(dir)
        .map_definite_value(fn(val) {
          fmax(
            constants.divided_cross_space(val) -
            child.margin.cross_axis_sum(dir),
            0.0,
          )
        }),
        transferred_min_cross,
        transferred_max_cross,
      ),
      padding_border_sum,
    )

    let cross_stretch_size : Double? = match
      constants.node_inner_size.cross(dir) {
      Some(val) =>
        Some(
          fmax(
            constants.divided_cross_space(val) -
            child.margin.cross_axis_sum(dir),
            0.0,
          ),
        )
      None => None
    }
    let child_available_cross = match
      resolve_sizing_keyword(
        child.size_style.cross(dir),
        cross_stretch_size,
        constants.node_inner_size.cross(dir),
      ) {
      Some(Measure(av)) => av
      Some(Exact(sz)) => {
        child_cross = opt_max_f(
          opt_clamp_opt(
            Some(sz),
            child.min_size.cross(dir),
            child.max_size.cross(dir),
          ),
          padding_border_sum,
        )
        base_avail_cross
      }
      None => base_avail_cross
    }

    let child_inner_cross = match child_cross {
      Some(v) => v
      None => {
        let out = tree.compute_child_layout(leaf_fn, child.node, {
          run_mode: ComputeSize,
          sizing_mode: ContentSize,
          axis: RequestedAxis::from_abs(dir.cross_axis()),
          known_dimensions: {
            width: if constants.is_row {
              Some(child.target_size.width)
            } else {
              child_cross
            },
            height: if constants.is_row {
              child_cross
            } else {
              Some(child.target_size.height)
            },
          },
          known_dimensions_are_definite: item_known_dimension_definiteness(
            constants, child,
          ),
          parent_size: constants.node_inner_size,
          available_space: {
            width: if constants.is_row {
              child_available_main
            } else {
              child_available_cross
            },
            height: if constants.is_row {
              child_available_cross
            } else {
              child_available_main
            },
          },
          vertical_margins_are_collapsible: Line::false_line(),
        })
        fmax(
          f_clamp_opt(
            out.size.get_abs(dir.cross_axis()),
            transferred_min_cross,
            transferred_max_cross,
          ),
          padding_border_sum,
        )
      }
    }
    let child_outer_cross = child_inner_cross + child.margin.cross_axis_sum(dir)
    child.hypothetical_inner_size.set_cross(dir, child_inner_cross)
    child.hypothetical_outer_size.set_cross(dir, child_outer_cross)
  }
}

///|
fn calculate_children_base_lines(
  tree : TaffyTree,
  leaf_fn : (LayoutInput, NodeId, Style) -> LayoutOutput,
  node_size : Size[Double?],
  available_space : Size[AvailableSpace],
  flex_lines : Array[FlexLine],
  constants : AlgoConstants,
) -> Unit {
  if !constants.is_row {
    return
  }
  let dir = constants.dir
  for li = 0; li < flex_lines.length(); li = li + 1 {
    let line = flex_lines[li]
    let mut baseline_count = 0
    for i = 0; i < line.items.length(); i = i + 1 {
      if line.items[i].participates_in_baseline_alignment(dir) {
        baseline_count = baseline_count + 1
      }
    }
    if baseline_count <= 1 {
      continue
    }
    for i = 0; i < line.items.length(); i = i + 1 {
      let child = line.items[i]
      if !child.participates_in_baseline_alignment(dir) {
        continue
      }
      let child_avail = size_avs_max_f(
        size_avs_sub_f(
          {
            width: if constants.is_row {
              Definite(constants.container_size.width)
            } else {
              available_space.width.maybe_set(node_size.width)
            },
            height: if constants.is_row {
              available_space.height.maybe_set(node_size.height)
            } else {
              Definite(constants.container_size.height)
            },
          },
          child.margin.sum_axes(),
        ),
        Size::zero(),
      )
      let measured = tree.compute_child_layout(leaf_fn, child.node, {
        run_mode: PerformLayout,
        sizing_mode: ContentSize,
        axis: Both,
        known_dimensions: {
          width: if constants.is_row {
            Some(child.target_size.width)
          } else {
            Some(child.hypothetical_inner_size.width)
          },
          height: if constants.is_row {
            Some(child.hypothetical_inner_size.height)
          } else {
            Some(child.target_size.height)
          },
        },
        known_dimensions_are_definite: item_known_dimension_definiteness(
          constants, child,
        ),
        parent_size: constants.node_inner_size,
        available_space: child_avail,
        vertical_margins_are_collapsible: Line::false_line(),
      })
      let h = measured.size.height
      let baseline = child_first_baseline(
        measured.baselines.first,
        h,
        child.overflow.y,
      ).unwrap_or(h)
      child.baseline = baseline + child.margin.top
    }
  }
}

///|
fn calculate_cross_size(
  flex_lines : Array[FlexLine],
  node_size : Size[Double?],
  constants : AlgoConstants,
) -> Unit {
  let dir = constants.dir
  if flex_lines.is_empty() {
    return
  }
  if !constants.is_wrap && node_size.cross(dir) is Some(_) {
    let cross_pb = constants.content_box_inset.cross_axis_sum(dir)
    let cross_min = constants.min_size.cross(dir)
    let cross_max = constants.max_size.cross(dir)
    flex_lines[0].cross_size = opt_max_f(
      opt_sub_f(
        opt_clamp_opt(node_size.cross(dir), cross_min, cross_max),
        cross_pb,
      ),
      0.0,
    ).unwrap_or(0.0)
  } else {
    for li = 0; li < flex_lines.length(); li = li + 1 {
      let line = flex_lines[li]
      let mut max_baseline = 0.0
      for i = 0; i < line.items.length(); i = i + 1 {
        max_baseline = fmax(max_baseline, line.items[i].baseline)
      }
      let mut line_cross = 0.0
      for i = 0; i < line.items.length(); i = i + 1 {
        let child = line.items[i]
        let c = if child.participates_in_baseline_alignment(dir) {
          max_baseline -
          child.baseline +
          child.hypothetical_outer_size.cross(dir)
        } else {
          child.hypothetical_outer_size.cross(dir)
        }
        line_cross = fmax(line_cross, c)
      }
      line.cross_size = line_cross
    }

    if !constants.is_wrap {
      let cross_pb = constants.content_box_inset.cross_axis_sum(dir)
      let cross_min = opt_sub_f(constants.min_size.cross(dir), cross_pb)
      let cross_max = opt_sub_f(constants.max_size.cross(dir), cross_pb)
      flex_lines[0].cross_size = f_clamp_opt(
        flex_lines[0].cross_size,
        cross_min,
        cross_max,
      )
    }
  }
}

///|
fn handle_align_content_stretch(
  flex_lines : Array[FlexLine],
  node_size : Size[Double?],
  constants : AlgoConstants,
) -> Unit {
  if flex_lines.is_empty() {
    return
  }
  if constants.align_content == AlignContent::stretch() {
    let dir = constants.dir
    let cross_pb = constants.content_box_inset.cross_axis_sum(dir)
    let cross_min = constants.min_size.cross(dir)
    let cross_max = constants.max_size.cross(dir)
    let base : Double? = match node_size.cross(dir) {
      Some(v) => Some(v)
      None => cross_min
    }
    let container_min_inner_cross = opt_max_f(
      opt_sub_f(opt_clamp_opt(base, cross_min, cross_max), cross_pb),
      0.0,
    ).unwrap_or(0.0)
    let total_cross_axis_gap = sum_axis_gaps(
      constants.gap.cross(dir),
      flex_lines.length(),
    )
    let mut lines_sum = 0.0
    for i = 0; i < flex_lines.length(); i = i + 1 {
      lines_sum = lines_sum + flex_lines[i].cross_size
    }
    let lines_total_cross = lines_sum + total_cross_axis_gap
    if lines_total_cross < container_min_inner_cross {
      let remaining = container_min_inner_cross - lines_total_cross
      let addition = remaining / flex_lines.length().to_double()
      for i = 0; i < flex_lines.length(); i = i + 1 {
        flex_lines[i].cross_size = flex_lines[i].cross_size + addition
      }
    }
  }
}

///|
fn determine_used_cross_size(
  tree : TaffyTree,
  _leaf_fn : (LayoutInput, NodeId, Style) -> LayoutOutput,
  flex_lines : Array[FlexLine],
  constants : AlgoConstants,
) -> Unit {
  let dir = constants.dir
  for li = 0; li < flex_lines.length(); li = li + 1 {
    let line = flex_lines[li]
    let line_cross_size = line.cross_size
    for i = 0; i < line.items.length(); i = i + 1 {
      let child = line.items[i]
      let child_style = tree.get_style(child.node)
      let target_cross = if child.is_stretched(dir) {
        let box_sizing_adjustment = child.box_sizing_adjustment(child_style)
        let max_size_ignoring_aspect_ratio = size_opt_add_f(
          resolve_size_lpa(child_style.max_size, constants.node_inner_size),
          box_sizing_adjustment,
        )
        f_clamp_opt(
          fmax(line_cross_size - child.margin.cross_axis_sum(dir), 0.0),
          child.min_size.cross(dir),
          max_size_ignoring_aspect_ratio.cross(dir),
        )
      } else {
        child.hypothetical_inner_size.cross(dir)
      }
      child.target_size.set_cross(dir, target_cross)
      child.outer_target_size.set_cross(
        dir,
        target_cross + child.margin.cross_axis_sum(dir),
      )
    }
  }
}

///|
fn distribute_remaining_free_space(
  flex_lines : Array[FlexLine],
  constants : AlgoConstants,
) -> Unit {
  let dir = constants.dir
  for li = 0; li < flex_lines.length(); li = li + 1 {
    let line = flex_lines[li]
    let num_items = line.items.length()
    let total_main_axis_gap = sum_axis_gaps(constants.gap.main(dir), num_items)
    let mut items_main_sum = 0.0
    let mut num_auto_margins = 0
    for i = 0; i < num_items; i = i + 1 {
      let child = line.items[i]
      items_main_sum = items_main_sum + child.outer_target_size.main(dir)
      if child.margin_is_auto.main_start(dir) {
        num_auto_margins = num_auto_margins + 1
      }
      if child.margin_is_auto.main_end(dir) {
        num_auto_margins = num_auto_margins + 1
      }
    }
    let used_space = total_main_axis_gap + items_main_sum
    let mut free_space = constants.inner_container_size.main(dir) - used_space

    if free_space > 0.0 && num_auto_margins > 0 {
      let margin = free_space / num_auto_margins.to_double()
      for i = 0; i < num_items; i = i + 1 {
        let child = line.items[i]
        if child.margin_is_auto.main_start(dir) {
          if constants.is_row {
            child.margin.left = margin
          } else {
            child.margin.top = margin
          }
        }
        if child.margin_is_auto.main_end(dir) {
          if constants.is_row {
            child.margin.right = margin
          } else {
            child.margin.bottom = margin
          }
        }
      }
      free_space = 0.0
    }

    let layout_reverse = dir.is_reverse()
    let gap = constants.gap.main(dir)
    let justify_content_mode = apply_alignment_fallback(
      free_space,
      num_items,
      constants.justify_content,
    )
    if layout_reverse {
      for i = 0; i < num_items; i = i + 1 {
        let child = line.items[num_items - 1 - i]
        child.offset_main = compute_alignment_offset(
          free_space,
          num_items,
          gap,
          justify_content_mode,
          layout_reverse,
          i == 0,
        )
      }
    } else {
      for i = 0; i < num_items; i = i + 1 {
        let child = line.items[i]
        child.offset_main = compute_alignment_offset(
          free_space,
          num_items,
          gap,
          justify_content_mode,
          layout_reverse,
          i == 0,
        )
      }
    }
  }
}

///|
fn resolve_cross_axis_auto_margins(
  flex_lines : Array[FlexLine],
  constants : AlgoConstants,
) -> Unit {
  let dir = constants.dir
  for li = 0; li < flex_lines.length(); li = li + 1 {
    let line = flex_lines[li]
    let line_cross_size = line.cross_size
    let mut max_baseline = 0.0
    let mut max_baseline_to_bottom = 0.0
    for i = 0; i < line.items.length(); i = i + 1 {
      let child = line.items[i]
      max_baseline = fmax(max_baseline, child.baseline)
      if child.participates_in_baseline_alignment(dir) {
        max_baseline_to_bottom = fmax(
          max_baseline_to_bottom,
          child.outer_target_size.cross(dir) - child.baseline,
        )
      }
    }

    for i = 0; i < line.items.length(); i = i + 1 {
      let child = line.items[i]
      let free_space = line_cross_size - child.outer_target_size.cross(dir)
      if child.margin_is_auto.cross_start(dir) &&
        child.margin_is_auto.cross_end(dir) {
        if constants.is_row {
          child.margin.top = free_space / 2.0
          child.margin.bottom = free_space / 2.0
        } else {
          child.margin.left = free_space / 2.0
          child.margin.right = free_space / 2.0
        }
      } else if child.margin_is_auto.cross_start(dir) {
        if constants.is_row {
          child.margin.top = free_space
        } else {
          child.margin.left = free_space
        }
      } else if child.margin_is_auto.cross_end(dir) {
        if constants.is_row {
          child.margin.bottom = free_space
        } else {
          child.margin.right = free_space
        }
      } else {
        child.offset_cross = align_flex_items_along_cross_axis(
          child, free_space, max_baseline, max_baseline_to_bottom, constants,
        )
      }
    }
  }
}

///|
fn align_flex_items_along_cross_axis(
  child : FlexItem,
  free_space : Double,
  max_baseline : Double,
  max_baseline_to_bottom_distance : Double,
  constants : AlgoConstants,
) -> Double {
  let cross_axis_should_reverse = constants.is_column &&
    constants.layout_direction == Rtl
  let align_keyword = if child.align_self.is_safe() && free_space < 0.0 {
    AlignItemsKeyword::Start
  } else {
    child.align_self.keyword
  }
  match align_keyword {
    Start => if cross_axis_should_reverse { free_space } else { 0.0 }
    FlexStart =>
      if constants.is_wrap_reverse != cross_axis_should_reverse {
        free_space
      } else {
        0.0
      }
    End => if cross_axis_should_reverse { 0.0 } else { free_space }
    FlexEnd =>
      if constants.is_wrap_reverse != cross_axis_should_reverse {
        0.0
      } else {
        free_space
      }
    Center => free_space / 2.0
    Baseline =>
      if constants.is_row {
        if constants.is_wrap_reverse {
          let line_cross_size = free_space +
            child.outer_target_size.cross(constants.dir)
          line_cross_size - max_baseline_to_bottom_distance - child.baseline
        } else {
          max_baseline - child.baseline
        }
      } else {
        let baseline_column_should_reverse = cross_axis_should_reverse &&
          !constants.is_wrap
        if constants.is_wrap_reverse != baseline_column_should_reverse {
          free_space
        } else {
          0.0
        }
      }
    Stretch | Normal | SelfStart | SelfEnd =>
      if constants.is_wrap_reverse != cross_axis_should_reverse {
        free_space
      } else {
        0.0
      }
  }
}

///|
fn determine_container_cross_size(
  flex_lines : Array[FlexLine],
  node_size : Size[Double?],
  constants : AlgoConstants,
) -> Double {
  let dir = constants.dir
  let total_cross_axis_gap = sum_axis_gaps(
    constants.gap.cross(dir),
    flex_lines.length(),
  )
  let mut total_line_cross_size = 0.0
  for i = 0; i < flex_lines.length(); i = i + 1 {
    total_line_cross_size = total_line_cross_size + flex_lines[i].cross_size
  }
  let padding_border_sum = constants.content_box_inset.cross_axis_sum(dir)
  let cross_scrollbar_gutter = constants.scrollbar_gutter.cross(dir)
  let min_cross_size = constants.min_size.cross(dir)
  let max_cross_size = constants.max_size.cross(dir)
  let outer_container_size = fmax(
    f_clamp_opt(
      node_size
      .cross(dir)
      .unwrap_or(
        total_line_cross_size + total_cross_axis_gap + padding_border_sum,
      ),
      min_cross_size,
      max_cross_size,
    ),
    padding_border_sum - cross_scrollbar_gutter,
  )
  let inner_container_size = fmax(
    outer_container_size - padding_border_sum,
    0.0,
  )
  constants.container_size.set_cross(dir, outer_container_size)
  constants.inner_container_size.set_cross(dir, inner_container_size)
  total_line_cross_size
}
