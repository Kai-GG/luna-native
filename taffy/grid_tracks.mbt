// Explicit and implicit grid track initialization ported from Taffy (MIT License).

///|
priv enum AutoRepeatStrategy {
  MaxRepetitionsThatDoNotOverflow
  MinRepetitionsThatDoOverflow
}

///|
fn track_definite_value(
  sf : TrackSizingFunction,
  parent_size : Double?,
) -> Double {
  let max_size = sf.max.definite_value(parent_size)
  let min_size = sf.min.definite_value(parent_size)
  match (max_size, min_size) {
    (Some(mx), Some(mn)) => fmax(mx, mn)
    (Some(mx), None) => mx
    (None, Some(mn)) => mn
    (None, None) => 0.0
  }
}

///|
fn compute_explicit_grid_size_in_axis(
  style : Style,
  auto_fit_container_size : Double?,
  auto_fit_strategy : AutoRepeatStrategy,
  axis : AbsoluteAxis,
) -> (Int32, Int32) {
  let template = style.grid_template_tracks(axis)
  if template.is_empty() {
    return (0, 0)
  }

  for i = 0; i < template.length(); i = i + 1 {
    match template[i] {
      Repeat(rep) => if rep.tracks.is_empty() { return (0, 0) }
      Single(_) => ()
    }
  }

  let mut non_auto_repeating = 0
  let mut auto_repetition_count = 0
  let mut all_have_fixed = true
  for i = 0; i < template.length(); i = i + 1 {
    match template[i] {
      Single(sf) => {
        non_auto_repeating = min_int(non_auto_repeating + 1, max_grid_tracks)
        if !sf.has_fixed_component() {
          all_have_fixed = false
        }
      }
      Repeat(rep) => {
        for j = 0; j < rep.tracks.length(); j = j + 1 {
          if !rep.tracks[j].has_fixed_component() {
            all_have_fixed = false
          }
        }
        match rep.count {
          Count(c) => {
            let add_val = if c > max_grid_tracks {
              max_grid_tracks
            } else {
              min_int(c * rep.tracks.length(), max_grid_tracks)
            }
            non_auto_repeating = min_int(
              non_auto_repeating + add_val,
              max_grid_tracks,
            )
          }
          AutoFit | AutoFill =>
            auto_repetition_count = auto_repetition_count + 1
        }
      }
    }
  }

  let template_is_valid = auto_repetition_count == 0 ||
    (auto_repetition_count == 1 && all_have_fixed)
  if !template_is_valid {
    return (0, 0)
  }
  if auto_repetition_count == 0 {
    return (0, non_auto_repeating)
  }

  let mut auto_repeat_insertion_point = 0
  let mut found_rep : GridTemplateRepetition? = None
  for i = 0; i < template.length(); i = i + 1 {
    match template[i] {
      Single(_) =>
        auto_repeat_insertion_point = min_int(
          auto_repeat_insertion_point + 1,
          max_grid_tracks,
        )
      Repeat(rep) =>
        match rep.count {
          Count(c) => {
            let add_val = if c > max_grid_tracks {
              max_grid_tracks
            } else {
              min_int(c * rep.tracks.length(), max_grid_tracks)
            }
            auto_repeat_insertion_point = min_int(
              auto_repeat_insertion_point + add_val,
              max_grid_tracks,
            )
          }
          AutoFit | AutoFill => {
            found_rep = Some(rep)
            break
          }
        }
    }
  }
  let rep_def = match found_rep {
    Some(r) => r
    None => return (0, non_auto_repeating)
  }
  let rep_track_count = rep_def.tracks.length()

  let num_repetitions_raw : Int32 = match auto_fit_container_size {
    None => 1
    Some(inner_size) => {
      let parent_size = Some(inner_size)
      let mut non_rep_space = 0.0
      for i = 0; i < template.length(); i = i + 1 {
        match template[i] {
          Single(sf) =>
            non_rep_space = non_rep_space +
              track_definite_value(sf, parent_size)
          Repeat(rep) =>
            match rep.count {
              Count(c) => {
                let mut s = 0.0
                for j = 0; j < rep.tracks.length(); j = j + 1 {
                  s = s + track_definite_value(rep.tracks[j], parent_size)
                }
                non_rep_space = non_rep_space + s * c.to_double()
              }
              AutoFit | AutoFill => ()
            }
        }
      }
      let gap_size = style.gap.get_abs(axis).resolve_or_zero(parent_size)
      let mut per_rep_track_space = 0.0
      for j = 0; j < rep_def.tracks.length(); j = j + 1 {
        per_rep_track_space = per_rep_track_space +
          track_definite_value(rep_def.tracks[j], parent_size)
      }
      let total_first_tracks = non_auto_repeating + rep_track_count
      let first_gaps = max_int(total_first_tracks - 1, 0)
      let first_used = non_rep_space +
        per_rep_track_space +
        first_gaps.to_double() * gap_size
      if first_used > inner_size {
        1
      } else {
        let per_rep_gap = rep_track_count.to_double() * gap_size
        let per_rep_used = per_rep_track_space + per_rep_gap
        let fit = (inner_size - first_used) / per_rep_used
        if fit.is_nan() || fit <= 0.0 {
          1
        } else if fit.is_inf() || fit > max_grid_tracks.to_double() {
          max_grid_tracks + 1
        } else {
          let rounded = match auto_fit_strategy {
            MaxRepetitionsThatDoNotOverflow => fit.floor().to_int()
            MinRepetitionsThatDoOverflow => fit.ceil().to_int()
          }
          rounded + 1
        }
      }
    }
  }

  let remaining_tracks = max_int(
    max_grid_tracks - auto_repeat_insertion_point,
    0,
  )
  let num_repetitions = if remaining_tracks == 0 {
    0
  } else {
    let max_reps = (remaining_tracks + rep_track_count - 1) / rep_track_count
    clamp_int(num_repetitions_raw, 1, max_reps)
  }
  let total_template_tracks = min_int(
    non_auto_repeating + rep_track_count * num_repetitions,
    max_grid_tracks,
  )
  (num_repetitions, total_template_tracks)
}

///|
fn initialize_grid_tracks(
  tracks : Array[GridTrack],
  counts : TrackCounts,
  style : Style,
  axis : AbsoluteAxis,
  auto_repetition_count : Int32,
  track_has_items : (Int32) -> Bool,
) -> Unit {
  let track_template = style.grid_template_tracks(axis)
  let auto_tracks = style.grid_auto_tracks(axis)
  let gap = style.gap.get_abs(axis)

  tracks.clear()
  tracks.push(GridTrack::gutter(gap))

  let auto_track_count = auto_tracks.length()

  if counts.negative_implicit > 0 {
    if auto_track_count == 0 {
      for _i = 0; _i < counts.negative_implicit; _i = _i + 1 {
        let sf = TrackSizingFunction::auto()
        tracks.push(GridTrack::new(sf.min, sf.max))
        tracks.push(GridTrack::gutter(gap))
      }
    } else {
      let offset = (
          auto_track_count - counts.negative_implicit % auto_track_count
        ) %
        auto_track_count
      for i = 0; i < counts.negative_implicit; i = i + 1 {
        let sf = auto_tracks[(offset + i) % auto_track_count]
        tracks.push(GridTrack::new(sf.min, sf.max))
        tracks.push(GridTrack::gutter(gap))
      }
    }
  }

  let mut current_track_index = counts.negative_implicit
  let explicit_track_limit = counts.negative_implicit + counts.explicit

  if counts.explicit > 0 && !track_template.is_empty() {
    for ti = 0; ti < track_template.length(); ti = ti + 1 {
      match track_template[ti] {
        Single(sf) =>
          if current_track_index < explicit_track_limit {
            tracks.push(GridTrack::new(sf.min, sf.max))
            tracks.push(GridTrack::gutter(gap))
            current_track_index = current_track_index + 1
          }
        Repeat(rep) => {
          let rlen = rep.tracks.length()
          match rep.count {
            Count(c) => {
              let rem = explicit_track_limit - current_track_index
              let wanted = if c > max_grid_tracks {
                rem
              } else {
                min_int(rlen * c, rem)
              }
              for i = 0; i < wanted; i = i + 1 {
                let sf = rep.tracks[i % rlen]
                tracks.push(GridTrack::new(sf.min, sf.max))
                tracks.push(GridTrack::gutter(gap))
                current_track_index = current_track_index + 1
              }
            }
            AutoFit | AutoFill => {
              let rem = explicit_track_limit - current_track_index
              let wanted = min_int(rlen * auto_repetition_count, rem)
              for i = 0; i < wanted; i = i + 1 {
                let sf = rep.tracks[i % rlen]
                let track = GridTrack::new(sf.min, sf.max)
                let gutter = GridTrack::gutter(gap)
                if rep.count == AutoFit && !track_has_items(current_track_index) {
                  track.collapse()
                  gutter.collapse()
                }
                tracks.push(track)
                tracks.push(gutter)
                current_track_index = current_track_index + 1
              }
              let is_last = current_track_index == counts.len()
              if rep.count == AutoFit && is_last {
                let mut rev = tracks.length() - 1
                while rev >= 0 {
                  if tracks[rev].kind == Track && !tracks[rev].is_collapsed {
                    break
                  }
                  tracks[rev].collapse()
                  rev = rev - 1
                }
              }
            }
          }
        }
      }
    }
  }

  let grid_area_tracks = counts.negative_implicit +
    counts.explicit -
    current_track_index
  let pos_total = counts.positive_implicit + grid_area_tracks
  if auto_track_count == 0 {
    for _i = 0; _i < pos_total; _i = _i + 1 {
      let sf = TrackSizingFunction::auto()
      tracks.push(GridTrack::new(sf.min, sf.max))
      tracks.push(GridTrack::gutter(gap))
    }
  } else {
    for i = 0; i < pos_total; i = i + 1 {
      let sf = auto_tracks[i % auto_track_count]
      tracks.push(GridTrack::new(sf.min, sf.max))
      tracks.push(GridTrack::gutter(gap))
    }
  }

  tracks[0].collapse()
  tracks[tracks.length() - 1].collapse()
}

///|
/// Resolved OriginZero placements for a single in-flow grid item.
priv struct ItemPlacement {
  horizontal : Line[OzPlacement]
  vertical : Line[OzPlacement]
}

///|
fn ItemPlacement::get_abs(
  self : ItemPlacement,
  axis : AbsoluteAxis,
) -> Line[OzPlacement] {
  match axis {
    Horizontal => self.horizontal
    Vertical => self.vertical
  }
}

///|
fn child_min_line_max_line_span(
  oz_line : Line[OzPlacement],
) -> (OriginZeroLine, OriginZeroLine, Int32) {
  let mn : OriginZeroLine = match (oz_line.start, oz_line.end) {
    (Line(t1), Line(t2)) => if t1.val <= t2.val { t1 } else { t2 }
    (Line(t), Auto) | (Line(t), Span(_)) => t
    (Auto, Line(t)) => { val: t.val - 1, }
    (Span(s), Line(t)) => { val: t.val - s, }
    (Auto | Span(_), Auto | Span(_)) => { val: 0, }
  }
  let mx : OriginZeroLine = match (oz_line.start, oz_line.end) {
    (Line(t1), Line(t2)) =>
      if t1.val == t2.val {
        { val: t1.val + 1, }
      } else if t1.val >= t2.val {
        t1
      } else {
        t2
      }
    (Line(t), Auto) => { val: t.val + 1, }
    (Line(t), Span(s)) => { val: t.val + s, }
    (Auto, Line(t)) | (Span(_), Line(t)) => t
    (Auto | Span(_), Auto | Span(_)) => { val: 0, }
  }
  let span = match (oz_line.start, oz_line.end) {
    (Auto | Span(_), Auto | Span(_)) => oz_placement_indefinite_span(oz_line)
    _ => 1
  }
  let clamped_min : OriginZeroLine = { val: max_int(mn.val, min_oz_line), }
  let clamped_max : OriginZeroLine = { val: min_int(mx.val, max_oz_line), }
  (clamped_min, clamped_max, span)
}

///|
fn compute_grid_size_estimate(
  explicit_col_count : Int32,
  explicit_row_count : Int32,
  placements : Array[ItemPlacement],
) -> (TrackCounts, TrackCounts) {
  let mut col_min : OriginZeroLine = { val: 0, }
  let mut col_max : OriginZeroLine = { val: 0, }
  let mut col_max_span = 0
  let mut row_min : OriginZeroLine = { val: 0, }
  let mut row_max : OriginZeroLine = { val: 0, }
  let mut row_max_span = 0

  for i = 0; i < placements.length(); i = i + 1 {
    let p = placements[i]
    let (cmin, cmax, cspan) = child_min_line_max_line_span(p.horizontal)
    let (rmin, rmax, rspan) = child_min_line_max_line_span(p.vertical)
    if cmin.val < col_min.val {
      col_min = cmin
    }
    if cmax.val > col_max.val {
      col_max = cmax
    }
    col_max_span = max_int(col_max_span, cspan)
    if rmin.val < row_min.val {
      row_min = rmin
    }
    if rmax.val > row_max.val {
      row_max = rmax
    }
    row_max_span = max_int(row_max_span, rspan)
  }

  let neg_inline = col_min.implied_negative_implicit_tracks()
  let mut pos_inline = col_max.implied_positive_implicit_tracks(
    explicit_col_count,
  )
  let neg_block = row_min.implied_negative_implicit_tracks()
  let mut pos_block = row_max.implied_positive_implicit_tracks(
    explicit_row_count,
  )

  let tot_inline = neg_inline + explicit_col_count + pos_inline
  if tot_inline < col_max_span {
    pos_inline = col_max_span - explicit_col_count - neg_inline
  }
  let tot_block = neg_block + explicit_row_count + pos_block
  if tot_block < row_max_span {
    pos_block = row_max_span - explicit_row_count - neg_block
  }

  (
    TrackCounts::from_raw(neg_inline, explicit_col_count, pos_inline),
    TrackCounts::from_raw(neg_block, explicit_row_count, pos_block),
  )
}
