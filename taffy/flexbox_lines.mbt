// Flexbox line collection, container main-size determination, and flexible length resolution.
// Ported from Taffy (MIT License).

///|
fn slice_items(
  items : Array[FlexItem],
  start : Int32,
  end : Int32,
) -> Array[FlexItem] {
  let out : Array[FlexItem] = []
  for i = start; i < end; i = i + 1 {
    out.push(items[i])
  }
  out
}

///|
fn collect_flex_lines(
  constants : AlgoConstants,
  available_space : Size[AvailableSpace],
  flex_items : Array[FlexItem],
) -> Array[FlexLine] {
  if !constants.is_wrap || !constants.known_main_size_is_definite {
    return [{ items: flex_items, cross_size: 0.0, offset_cross: 0.0, }]
  }
  let main_axis_available_space : AvailableSpace = match
    constants.max_size.main(constants.dir) {
    Some(max_size) => {
      let avail0 = available_space
        .main(constants.dir)
        .into_option()
        .unwrap_or(max_size)
      let avail1 = if constants.has_definite_main_size {
        avail0
      } else {
        fmin(avail0, max_size)
      }
      Definite(f_max_opt(avail1, constants.min_size.main(constants.dir)))
    }
    None =>
      if !constants.dir.is_row() &&
        !constants.has_definite_main_size &&
        available_space.main(constants.dir).is_definite() {
        MaxContent
      } else {
        available_space.main(constants.dir)
      }
  }
  match main_axis_available_space {
    MaxContent => [{ items: flex_items, cross_size: 0.0, offset_cross: 0.0, }]
    MinContent => {
      let lines : Array[FlexLine] = []
      for i = 0; i < flex_items.length(); i = i + 1 {
        lines.push({
          items: [flex_items[i]],
          cross_size: 0.0,
          offset_cross: 0.0,
        })
      }
      lines
    }
    Definite(main_avail) => {
      let lines : Array[FlexLine] = []
      let main_axis_gap = constants.gap.main(constants.dir)
      let n = flex_items.length()
      let mut pos = 0
      while pos < n {
        let mut line_length = 0.0
        let mut end = n
        for idx = 0; pos + idx < n; idx = idx + 1 {
          let child = flex_items[pos + idx]
          let gap_contribution = if idx == 0 { 0.0 } else { main_axis_gap }
          line_length = line_length +
            child.hypothetical_outer_size.main(constants.dir) +
            gap_contribution
          if line_length > main_avail && idx != 0 {
            end = pos + idx
            break
          }
        }
        lines.push({
          items: slice_items(flex_items, pos, end),
          cross_size: 0.0,
          offset_cross: 0.0,
        })
        pos = end
      }
      lines
    }
  }
}

///|
fn collect_balanced_flex_lines(
  constants : AlgoConstants,
  available_space : Size[AvailableSpace],
  flex_items : Array[FlexItem],
) -> Array[FlexLine] {
  if flex_items.is_empty() {
    return []
  }
  let main_axis_available_space : AvailableSpace = if constants.known_main_size_is_definite {
    match constants.max_size.main(constants.dir) {
      Some(max_size) => {
        let avail0 = available_space
          .main(constants.dir)
          .into_option()
          .unwrap_or(max_size)
        let avail1 = if constants.has_definite_main_size {
          avail0
        } else {
          fmin(avail0, max_size)
        }
        Definite(f_max_opt(avail1, constants.min_size.main(constants.dir)))
      }
      None =>
        if !constants.dir.is_row() &&
          !constants.has_definite_main_size &&
          available_space.main(constants.dir).is_definite() {
          MaxContent
        } else {
          available_space.main(constants.dir)
        }
    }
  } else {
    MaxContent
  }

  if main_axis_available_space == MinContent {
    let lines : Array[FlexLine] = []
    for i = 0; i < flex_items.length(); i = i + 1 {
      lines.push({ items: [flex_items[i]], cross_size: 0.0, offset_cross: 0.0, })
    }
    return lines
  }

  let line_break_size = main_axis_available_space
    .into_option()
    .unwrap_or(pos_inf)
  let min_line_count = constants.line_count.unwrap_or(1)
  let item_sizes : Array[Double] = []
  for i = 0; i < flex_items.length(); i = i + 1 {
    item_sizes.push(flex_items[i].hypothetical_outer_size.main(constants.dir))
  }
  let item_counts = balanced_line_item_counts(
    item_sizes,
    line_break_size,
    constants.gap.main(constants.dir),
    min_line_count,
  )
  let lines : Array[FlexLine] = []
  let mut pos = 0
  for i = 0; i < item_counts.length(); i = i + 1 {
    let count = item_counts[i]
    lines.push({
      items: slice_items(flex_items, pos, pos + count),
      cross_size: 0.0,
      offset_cross: 0.0,
    })
    pos = pos + count
  }
  lines
}

///|
fn item_known_dimension_definiteness(
  constants : AlgoConstants,
  item : FlexItem,
) -> Size[Bool] {
  let dir = constants.dir
  let height_is_definite = if dir.is_row() {
    let has_cross_auto_margins = item.margin_is_auto.cross_start(dir) ||
      item.margin_is_auto.cross_end(dir)
    let cross_size = item.size_style.cross(dir)
    let is_stretched = !has_cross_auto_margins &&
      (
        cross_size.is_stretch() ||
        (item.align_self == AlignItems::stretch() && cross_size.is_auto())
      )
    is_stretched || item.size.cross(dir) is Some(_)
  } else {
    constants.has_definite_main_size || item.flex_basis_is_definite
  }
  { width: true, height: height_is_definite, }
}

///|
fn item_definite_main_length(child : FlexItem, dir : FlexDirection) -> Double {
  let padding_border_sum = child.padding.add(child.border).main_axis_sum(dir)
  fmax(
    f_max_opt(child.flex_basis, child.min_size.main(dir)) +
    child.margin.main_axis_sum(dir),
    padding_border_sum,
  )
}

///|
fn determine_container_main_size(
  tree : TaffyTree,
  leaf_fn : (LayoutInput, NodeId, Style) -> LayoutOutput,
  available_space : Size[AvailableSpace],
  lines : Array[FlexLine],
  constants : AlgoConstants,
) -> Unit {
  let dir = constants.dir
  let main_content_box_inset = constants.content_box_inset.main_axis_sum(dir)

  let raw_outer_main_size = match constants.node_outer_size.main(dir) {
    Some(v) => v
    None =>
      match available_space.main(dir) {
        Definite(main_axis_available_space) => {
          let main_axis_gap = constants.gap.main(dir)
          let mut longest_line_length = 0.0
          for i = 0; i < lines.length(); i = i + 1 {
            let line = lines[i]
            let line_main_axis_gap = sum_axis_gaps(
              main_axis_gap,
              line.items.length(),
            )
            let mut total_target_size = 0.0
            for j = 0; j < line.items.length(); j = j + 1 {
              total_target_size = total_target_size +
                item_definite_main_length(line.items[j], dir)
            }
            let len = total_target_size + line_main_axis_gap
            if i == 0 || len > longest_line_length {
              longest_line_length = len
            }
          }
          let size = longest_line_length + main_content_box_inset

          if constants.is_balance {
            let min_line_count = constants.line_count.unwrap_or(1)
            let item_lengths : Array[Double] = []
            for i = 0; i < lines.length(); i = i + 1 {
              let items = lines[i].items
              for j = 0; j < items.length(); j = j + 1 {
                item_lengths.push(item_definite_main_length(items[j], dir))
              }
            }
            if item_lengths.is_empty() {
              size
            } else {
              let min_lc = if min_line_count < 1 { 1 } else { min_line_count }
              let item_counts = balanced_line_item_counts(
                item_lengths, pos_inf, main_axis_gap, min_lc,
              )
              let mut widest_line_length = 0.0
              let mut index = 0
              for i = 0; i < item_counts.length(); i = i + 1 {
                let count = item_counts[i]
                let mut line_len = sum_axis_gaps(main_axis_gap, count)
                for k = 0; k < count; k = k + 1 {
                  line_len = line_len + item_lengths[index + k]
                }
                widest_line_length = fmax(widest_line_length, line_len)
                index = index + count
              }
              let max_content_size = widest_line_length + main_content_box_inset
              fmax(size, fmin(max_content_size, main_axis_available_space))
            }
          } else if lines.length() > 1 {
            fmax(size, main_axis_available_space)
          } else {
            size
          }
        }
        MinContent if constants.is_wrap => {
          let mut longest_line_length = 0.0
          for i = 0; i < lines.length(); i = i + 1 {
            let line = lines[i]
            let line_main_axis_gap = sum_axis_gaps(
              constants.gap.main(dir),
              line.items.length(),
            )
            let mut total_target_size = 0.0
            for j = 0; j < line.items.length(); j = j + 1 {
              total_target_size = total_target_size +
                item_definite_main_length(line.items[j], dir)
            }
            let len = total_target_size + line_main_axis_gap
            if i == 0 || len > longest_line_length {
              longest_line_length = len
            }
          }
          longest_line_length + main_content_box_inset
        }
        MinContent | MaxContent => {
          let mut main_size = 0.0
          for li = 0; li < lines.length(); li = li + 1 {
            let line = lines[li]
            for ii = 0; ii < line.items.length(); ii = ii + 1 {
              let item = line.items[ii]
              let style_min = item.min_size.main(dir)
              let margin_sum = item.margin.main_axis_sum(dir)
              let style_preferred = item.size.main(dir)
              let style_max = item.max_size.main(dir)

              let clamping_basis : Double? = if constants.is_row {
                opt_max_opt(Some(item.flex_basis), style_preferred)
              } else {
                Some(item.flex_basis)
              }
              let flex_basis_min : Double? = if item.flex_shrink == 0.0 {
                clamping_basis
              } else {
                None
              }
              let flex_basis_max : Double? = if item.flex_grow == 0.0 {
                clamping_basis
              } else {
                None
              }

              let min_main_size = fmax(
                match opt_max_opt(style_min, flex_basis_min) {
                  Some(v) => v
                  None =>
                    flex_basis_min.unwrap_or(item.resolved_minimum_main_size)
                },
                item.resolved_minimum_main_size,
              )
              let max_main_size = match opt_min_opt(style_max, flex_basis_max) {
                Some(v) => v
                None => flex_basis_max.unwrap_or(pos_inf)
              }

              let content_contribution = match
                (min_main_size, style_preferred, max_main_size) {
                (mn, Some(pref), mx) if mx <= mn || mx <= pref =>
                  fmax(fmin(pref, mx), mn) + margin_sum
                (mn, _, mx) if mx <= mn => mn + margin_sum
                _ if item.is_scroll_container() => item.flex_basis + margin_sum
                (_, Some(pref), _) => {
                  let item_pb_main = item.padding.main_axis_sum(dir) +
                    item.border.main_axis_sum(dir)
                  let inner_main_size = fmax(pref, item_pb_main)
                  if constants.is_row {
                    f_clamp_opt(
                      inner_main_size + margin_sum,
                      style_min,
                      style_max,
                    )
                  } else {
                    f_clamp_opt(
                      fmax(inner_main_size, item.flex_basis) + margin_sum,
                      style_min,
                      style_max,
                    )
                  }
                }
                _ => {
                  let cross_axis_parent_size = constants.node_inner_size.cross(
                    dir,
                  )
                  let child_min_cross = item.min_size.cross(dir)
                  let child_max_cross = item.max_size.cross(dir)
                  let cross_axis_available_space = avs_clamp_opt(
                    available_space
                    .cross(dir)
                    .map_definite_value(fn(val) {
                      fmax(
                        constants.divided_cross_space(
                          cross_axis_parent_size.unwrap_or(val),
                        ) -
                        item.margin.cross_axis_sum(dir),
                        0.0,
                      )
                    }),
                    child_min_cross,
                    child_max_cross,
                  )
                  let child_available_space = available_space.with_cross(
                    dir, cross_axis_available_space,
                  )

                  let child_known_dimensions = item.size.with_main(dir, None)
                  let transferred_min_size = item.min_size.maybe_apply_aspect_ratio(
                    item.aspect_ratio,
                  )
                  let transferred_max_size = item.max_size.maybe_apply_aspect_ratio(
                    item.aspect_ratio,
                  )
                  child_known_dimensions.set_cross(
                    dir,
                    opt_clamp_opt(
                      child_known_dimensions.cross(dir),
                      transferred_min_size.cross(dir),
                      transferred_max_size.cross(dir),
                    ),
                  )
                  if item.align_self == AlignItems::stretch() &&
                    child_known_dimensions.cross(dir) is None {
                    child_known_dimensions.set_cross(
                      dir,
                      cross_axis_available_space.into_option(),
                    )
                  }

                  let measured_main_size = tree.measure_child_size(
                    leaf_fn,
                    item.node,
                    child_known_dimensions,
                    constants.node_inner_size,
                    child_available_space,
                    ContentSize,
                    dir.main_axis(),
                    Line::false_line(),
                  )

                  let transferred_main_size : Double? = match
                    (item.aspect_ratio, child_known_dimensions.cross(dir)) {
                    (Some(ratio), Some(cross)) =>
                      Some(
                        if constants.is_row {
                          cross * ratio
                        } else {
                          cross / ratio
                        },
                      )
                    _ => None
                  }
                  let inner_main_size = f_max_opt(
                    measured_main_size, transferred_main_size,
                  )

                  if constants.is_row {
                    f_clamp_opt(
                      inner_main_size + margin_sum,
                      style_min,
                      style_max,
                    )
                  } else {
                    f_clamp_opt(
                      fmax(inner_main_size, item.flex_basis) + margin_sum,
                      style_min,
                      style_max,
                    )
                  }
                }
              }

              let diff = content_contribution - margin_sum - item.flex_basis
              item.content_flex_fraction = if diff > 0.0 {
                diff / fmax(1.0, item.flex_grow)
              } else if diff < 0.0 {
                let scaled_shrink_factor = fmax(1.0, item.flex_shrink) *
                  item.inner_flex_basis
                diff / scaled_shrink_factor
              } else {
                0.0
              }
            }

            let floor_by_largest_item = constants.is_wrap && constants.is_row
            let mut largest_item_size = 0.0
            let mut item_main_size_sum = 0.0
            for ii = 0; ii < line.items.length(); ii = ii + 1 {
              let item = line.items[ii]
              let flex_fraction = item.content_flex_fraction
              let flex_contribution = if flex_fraction > 0.0 {
                if item.flex_grow == 0.0 {
                  0.0
                } else {
                  fmax(1.0, item.flex_grow) * flex_fraction
                }
              } else if flex_fraction < 0.0 {
                let scaled_shrink_factor = fmax(1.0, item.flex_shrink) *
                  item.inner_flex_basis
                if scaled_shrink_factor == 0.0 {
                  0.0
                } else {
                  scaled_shrink_factor * flex_fraction
                }
              } else {
                0.0
              }
              let sz = f_clamp_opt(
                  item.flex_basis + flex_contribution,
                  Some(item.resolved_minimum_main_size),
                  item.max_size.main(dir),
                ) +
                item.margin.main_axis_sum(dir)
              if floor_by_largest_item {
                let unclamped_contribution = if flex_fraction > 0.0 {
                  fmax(1.0, item.flex_grow) * flex_fraction
                } else {
                  flex_contribution
                }
                let unclamped_size = item.flex_basis +
                  unclamped_contribution +
                  item.margin.main_axis_sum(dir)
                largest_item_size = fmax(largest_item_size, unclamped_size)
              }
              item_main_size_sum = item_main_size_sum + sz
            }
            let gap_sum = sum_axis_gaps(
              constants.gap.main(dir),
              line.items.length(),
            )
            main_size = fmax(
              main_size,
              fmax(largest_item_size, item_main_size_sum + gap_sum),
            )
          }
          main_size + main_content_box_inset
        }
      }
  }

  let outer_main_size = fmax(
    f_clamp_opt(
      raw_outer_main_size,
      constants.min_size.main(dir),
      constants.max_size.main(dir),
    ),
    main_content_box_inset - constants.scrollbar_gutter.main(dir),
  )
  let inner_main_size = fmax(outer_main_size - main_content_box_inset, 0.0)
  constants.container_size.set_main(dir, outer_main_size)
  constants.inner_container_size.set_main(dir, inner_main_size)
  constants.node_inner_size.set_main(dir, Some(inner_main_size))
}

///|
fn resolve_flexible_lengths(line : FlexLine, constants : AlgoConstants) -> Unit {
  let dir = constants.dir
  let total_main_axis_gap = sum_axis_gaps(
    constants.gap.main(dir),
    line.items.length(),
  )
  let mut total_hypothetical_outer_main_size = 0.0
  for i = 0; i < line.items.length(); i = i + 1 {
    total_hypothetical_outer_main_size = total_hypothetical_outer_main_size +
      line.items[i].hypothetical_outer_size.main(dir)
  }
  let used_flex_factor = total_main_axis_gap +
    total_hypothetical_outer_main_size
  let node_inner_main = constants.node_inner_size.main(dir)
  let growing = used_flex_factor < node_inner_main.unwrap_or(0.0)
  let shrinking = used_flex_factor > node_inner_main.unwrap_or(0.0)
  let exactly_sized = !growing && !shrinking

  for i = 0; i < line.items.length(); i = i + 1 {
    let child = line.items[i]
    let inner_target_size = child.hypothetical_inner_size.main(dir)
    child.target_size.set_main(dir, inner_target_size)
    if exactly_sized ||
      (child.flex_grow == 0.0 && child.flex_shrink == 0.0) ||
      (growing && child.flex_basis > inner_target_size) ||
      (shrinking && child.flex_basis < inner_target_size) {
      child.frozen = true
      let outer_target_size = inner_target_size +
        child.margin.main_axis_sum(dir)
      child.outer_target_size.set_main(dir, outer_target_size)
    }
  }

  if exactly_sized {
    return
  }

  let mut init_items_space = 0.0
  for i = 0; i < line.items.length(); i = i + 1 {
    let child = line.items[i]
    if child.frozen {
      init_items_space = init_items_space + child.outer_target_size.main(dir)
    } else {
      init_items_space = init_items_space +
        child.flex_basis +
        child.margin.main_axis_sum(dir)
    }
  }
  let initial_free_space = opt_sub_f(
    node_inner_main,
    total_main_axis_gap + init_items_space,
  ).unwrap_or(0.0)

  while true {
    let mut all_frozen = true
    let mut items_space = 0.0
    let mut sum_flex_grow = 0.0
    let mut sum_flex_shrink = 0.0
    for i = 0; i < line.items.length(); i = i + 1 {
      let child = line.items[i]
      if child.frozen {
        items_space = items_space + child.outer_target_size.main(dir)
      } else {
        all_frozen = false
        items_space = items_space +
          child.flex_basis +
          child.margin.main_axis_sum(dir)
        sum_flex_grow = sum_flex_grow + child.flex_grow
        sum_flex_shrink = sum_flex_shrink + child.flex_shrink
      }
    }
    if all_frozen {
      break
    }

    let used_space = total_main_axis_gap + items_space
    let free_space = if growing && sum_flex_grow < 1.0 {
      f_min_opt(
        initial_free_space * sum_flex_grow - total_main_axis_gap,
        opt_sub_f(node_inner_main, used_space),
      )
    } else if shrinking && sum_flex_shrink < 1.0 {
      f_max_opt(
        initial_free_space * sum_flex_shrink - total_main_axis_gap,
        opt_sub_f(node_inner_main, used_space),
      )
    } else {
      opt_sub_f(node_inner_main, used_space).unwrap_or(
        used_flex_factor - used_space,
      )
    }

    let is_normal = free_space != 0.0 &&
      !free_space.is_nan() &&
      !free_space.is_inf()
    if is_normal {
      if growing && sum_flex_grow > 0.0 {
        for i = 0; i < line.items.length(); i = i + 1 {
          let child = line.items[i]
          if !child.frozen {
            child.target_size.set_main(
              dir,
              child.flex_basis + free_space * (child.flex_grow / sum_flex_grow),
            )
          }
        }
      } else if shrinking && sum_flex_shrink > 0.0 {
        let mut sum_scaled_shrink_factor = 0.0
        for i = 0; i < line.items.length(); i = i + 1 {
          let child = line.items[i]
          if !child.frozen {
            sum_scaled_shrink_factor = sum_scaled_shrink_factor +
              child.inner_flex_basis * child.flex_shrink
          }
        }
        if sum_scaled_shrink_factor > 0.0 {
          for i = 0; i < line.items.length(); i = i + 1 {
            let child = line.items[i]
            if !child.frozen {
              let scaled_shrink_factor = child.inner_flex_basis *
                child.flex_shrink
              child.target_size.set_main(
                dir,
                child.flex_basis +
                free_space * (scaled_shrink_factor / sum_scaled_shrink_factor),
              )
            }
          }
        }
      }
    }

    let mut total_violation = 0.0
    for i = 0; i < line.items.length(); i = i + 1 {
      let child = line.items[i]
      if !child.frozen {
        let resolved_min_main : Double? = Some(child.resolved_minimum_main_size)
        let max_main = child.max_size.main(dir)
        let target_main = child.target_size.main(dir)
        let clamped = fmax(
          f_clamp_opt(target_main, resolved_min_main, max_main),
          0.0,
        )
        child.violation = clamped - target_main
        child.target_size.set_main(dir, clamped)
        child.outer_target_size.set_main(
          dir,
          clamped + child.margin.main_axis_sum(dir),
        )
        total_violation = total_violation + child.violation
      }
    }

    for i = 0; i < line.items.length(); i = i + 1 {
      let child = line.items[i]
      if !child.frozen {
        if total_violation > 0.0 {
          child.frozen = child.violation > 0.0
        } else if total_violation < 0.0 {
          child.frozen = child.violation < 0.0
        } else {
          child.frozen = true
        }
      }
    }
  }
}
