// CellOccupancyMatrix and CSS Grid item placement algorithm ported from Taffy (MIT License).

///|
#derive(Eq)
priv enum CellOccupancyState {
  DefinitelyPlaced
  AutoPlaced
}

///|
priv struct OccupiedInterval {
  start : Int32
  mut end : Int32
  state : CellOccupancyState
}

///|
fn OccupiedInterval::overlaps(
  self : OccupiedInterval,
  r_start : Int32,
  r_end : Int32,
) -> Bool {
  self.start < r_end && self.end > r_start
}

///|
priv struct TrackIntervals {
  mut intervals : Array[OccupiedInterval]
  mut auto_placement_cursor : OriginZeroLine?
}

///|
fn TrackIntervals::new() -> TrackIntervals {
  { intervals: [], auto_placement_cursor: None, }
}

///|
fn TrackIntervals::is_empty(self : TrackIntervals) -> Bool {
  self.intervals.is_empty()
}

///|
fn TrackIntervals::paint(
  self : TrackIntervals,
  r_start : Int32,
  r_end : Int32,
  state : CellOccupancyState,
) -> Unit {
  if r_start >= r_end {
    return
  }
  let n = self.intervals.length()
  if n == 0 {
    self.intervals.push({ start: r_start, end: r_end, state, })
    return
  }
  let last = self.intervals[n - 1]
  if last.end <= r_start {
    if last.state == state && last.end == r_start {
      last.end = r_end
    } else {
      self.intervals.push({ start: r_start, end: r_end, state, })
    }
    return
  }

  let result : Array[OccupiedInterval] = []
  for i = 0; i < n; i = i + 1 {
    let iv = self.intervals[i]
    if iv.end <= r_start {
      result.push({ start: iv.start, end: iv.end, state: iv.state, })
    } else if iv.start < r_start {
      result.push({ start: iv.start, end: r_start, state: iv.state, })
    }
  }

  let rlen = result.length()
  if rlen > 0 &&
    result[rlen - 1].state == state &&
    result[rlen - 1].end == r_start {
    result[rlen - 1].end = r_end
  } else {
    result.push({ start: r_start, end: r_end, state, })
  }

  for i = 0; i < n; i = i + 1 {
    let iv = self.intervals[i]
    let trimmed : OccupiedInterval? = if iv.start >= r_end {
      Some({ start: iv.start, end: iv.end, state: iv.state, })
    } else if iv.end > r_end {
      Some({ start: r_end, end: iv.end, state: iv.state, })
    } else {
      None
    }
    match trimmed {
      Some(t) => {
        let cur_len = result.length()
        if cur_len > 0 &&
          result[cur_len - 1].state == t.state &&
          result[cur_len - 1].end == t.start {
          result[cur_len - 1].end = t.end
        } else {
          result.push(t)
        }
      }
      None => ()
    }
  }
  self.intervals = result
}

///|
fn TrackIntervals::collision_extent(
  self : TrackIntervals,
  r_start : Int32,
  r_end : Int32,
) -> Int32? {
  let mut i = self.intervals.length() - 1
  while i >= 0 {
    let iv = self.intervals[i]
    if iv.end <= r_start {
      break
    }
    if iv.overlaps(r_start, r_end) {
      return Some(iv.end - 1)
    }
    i = i - 1
  }
  None
}

///|
/// Sparse per-track occupancy matrix for CSS Grid placement.
priv struct CellOccupancyMatrix {
  columns : TrackCounts
  rows : TrackCounts
  mut row_intervals : Array[TrackIntervals]
  mut column_intervals : Array[TrackIntervals]
}

///|
fn CellOccupancyMatrix::with_track_counts(
  columns : TrackCounts,
  rows : TrackCounts,
) -> CellOccupancyMatrix {
  let row_intervals : Array[TrackIntervals] = []
  for _i = 0; _i < rows.len(); _i = _i + 1 {
    row_intervals.push(TrackIntervals::new())
  }
  let column_intervals : Array[TrackIntervals] = []
  for _i = 0; _i < columns.len(); _i = _i + 1 {
    column_intervals.push(TrackIntervals::new())
  }
  { columns, rows, row_intervals, column_intervals, }
}

///|
fn CellOccupancyMatrix::track_lists(
  self : CellOccupancyMatrix,
  track_axis : AbsoluteAxis,
) -> Array[TrackIntervals] {
  match track_axis {
    Horizontal => self.column_intervals
    Vertical => self.row_intervals
  }
}

///|
fn CellOccupancyMatrix::track_counts(
  self : CellOccupancyMatrix,
  track_axis : AbsoluteAxis,
) -> TrackCounts {
  match track_axis {
    Horizontal => self.columns
    Vertical => self.rows
  }
}

///|
fn prepend_empty_tracks(
  arr : Array[TrackIntervals],
  count : Int32,
) -> Array[TrackIntervals] {
  let next : Array[TrackIntervals] = []
  for _i = 0; _i < count; _i = _i + 1 {
    next.push(TrackIntervals::new())
  }
  for i = 0; i < arr.length(); i = i + 1 {
    next.push(arr[i])
  }
  next
}

///|
fn CellOccupancyMatrix::expand_to_fit_range(
  self : CellOccupancyMatrix,
  row_span : Line[OriginZeroLine],
  col_span : Line[OriginZeroLine],
) -> Unit {
  let req_neg_rows = max_int(
    -self.rows.negative_implicit - row_span.start.val,
    0,
  )
  let req_pos_rows = max_int(
    row_span.end.val - self.rows.implicit_end_line().val,
    0,
  )
  let req_neg_cols = max_int(
    -self.columns.negative_implicit - col_span.start.val,
    0,
  )
  let req_pos_cols = max_int(
    col_span.end.val - self.columns.implicit_end_line().val,
    0,
  )

  if req_neg_rows > 0 {
    self.row_intervals = prepend_empty_tracks(self.row_intervals, req_neg_rows)
  }
  for _i = 0; _i < req_pos_rows; _i = _i + 1 {
    self.row_intervals.push(TrackIntervals::new())
  }
  if req_neg_cols > 0 {
    self.column_intervals = prepend_empty_tracks(
      self.column_intervals,
      req_neg_cols,
    )
  }
  for _i = 0; _i < req_pos_cols; _i = _i + 1 {
    self.column_intervals.push(TrackIntervals::new())
  }

  self.rows.negative_implicit = self.rows.negative_implicit + req_neg_rows
  self.rows.positive_implicit = self.rows.positive_implicit + req_pos_rows
  self.columns.negative_implicit = self.columns.negative_implicit + req_neg_cols
  self.columns.positive_implicit = self.columns.positive_implicit + req_pos_cols
}

///|
fn CellOccupancyMatrix::advance_auto_placement_cursor(
  self : CellOccupancyMatrix,
  primary_axis : AbsoluteAxis,
  secondary_start : OriginZeroLine,
  primary_end : OriginZeroLine,
) -> Unit {
  let track_index = self
    .track_counts(primary_axis.other_axis())
    .oz_line_to_next_track(secondary_start)
  let tracks = match primary_axis {
    Horizontal => self.row_intervals
    Vertical => self.column_intervals
  }
  let ti = tracks[track_index]
  match ti.auto_placement_cursor {
    None => ti.auto_placement_cursor = Some(primary_end)
    Some(cur) =>
      if primary_end.val > cur.val {
        ti.auto_placement_cursor = Some(primary_end)
      }
  }
}

///|
fn CellOccupancyMatrix::mark_area_as(
  self : CellOccupancyMatrix,
  primary_axis : AbsoluteAxis,
  primary_span : Line[OriginZeroLine],
  secondary_span : Line[OriginZeroLine],
  value : CellOccupancyState,
) -> Unit {
  let (row_span, col_span) = match primary_axis {
    Horizontal => (secondary_span, primary_span)
    Vertical => (primary_span, secondary_span)
  }
  self.expand_to_fit_range(row_span, col_span)

  if value == AutoPlaced &&
    primary_span.start.val < primary_span.end.val &&
    secondary_span.start.val < secondary_span.end.val {
    self.advance_auto_placement_cursor(
      primary_axis,
      secondary_span.start,
      primary_span.end,
    )
  }

  let r_start = self.rows.oz_line_to_next_track(row_span.start)
  let r_end = self.rows.oz_line_to_next_track(row_span.end)
  for ri = r_start; ri < r_end; ri = ri + 1 {
    self.row_intervals[ri].paint(col_span.start.val, col_span.end.val, value)
  }
  let c_start = self.columns.oz_line_to_next_track(col_span.start)
  let c_end = self.columns.oz_line_to_next_track(col_span.end)
  for ci = c_start; ci < c_end; ci = ci + 1 {
    self.column_intervals[ci].paint(row_span.start.val, row_span.end.val, value)
  }
}

///|
fn CellOccupancyMatrix::line_area_collision_jump(
  self : CellOccupancyMatrix,
  primary_axis : AbsoluteAxis,
  primary_span : Line[OriginZeroLine],
  secondary_span : Line[OriginZeroLine],
) -> OriginZeroLine? {
  let other = primary_axis.other_axis()
  let track_lists = self.track_lists(other)
  let secondary_counts = self.track_counts(other)
  let s_start = max_int(
    secondary_counts.oz_line_to_next_track(secondary_span.start),
    0,
  )
  let s_end = min_int(
    secondary_counts.oz_line_to_next_track(secondary_span.end),
    track_lists.length(),
  )
  let mut extent : Int32? = None
  for si = s_start; si < s_end; si = si + 1 {
    match
      track_lists[si].collision_extent(
        primary_span.start.val,
        primary_span.end.val,
      ) {
      Some(cell) =>
        extent = match extent {
          None => Some(cell)
          Some(best) => Some(max_int(best, cell))
        }
      None => ()
    }
  }
  match extent {
    Some(cell) => Some({ val: cell + 1, })
    None => None
  }
}

///|
fn CellOccupancyMatrix::occupied_track_jump(
  self : CellOccupancyMatrix,
  axis : AbsoluteAxis,
  span : Line[OriginZeroLine],
) -> OriginZeroLine? {
  let counts = self.track_counts(axis)
  let track_lists = self.track_lists(axis)
  let lo = max_int(counts.oz_line_to_next_track(span.start), 0)
  let hi = min_int(counts.oz_line_to_next_track(span.end), track_lists.length())
  let mut i = hi - 1
  while i >= lo {
    if !track_lists[i].is_empty() {
      let line = counts.track_to_prev_oz_line(i)
      return Some({ val: line.val + 1, })
    }
    i = i - 1
  }
  None
}

///|
fn CellOccupancyMatrix::row_is_occupied(
  self : CellOccupancyMatrix,
  row_index : Int32,
) -> Bool {
  row_index >= 0 &&
  row_index < self.row_intervals.length() &&
  !self.row_intervals[row_index].is_empty()
}

///|
fn CellOccupancyMatrix::column_is_occupied(
  self : CellOccupancyMatrix,
  col_index : Int32,
) -> Bool {
  col_index >= 0 &&
  col_index < self.column_intervals.length() &&
  !self.column_intervals[col_index].is_empty()
}

///|
fn CellOccupancyMatrix::auto_placement_cursor(
  self : CellOccupancyMatrix,
  track_type : AbsoluteAxis,
  start_at : OriginZeroLine,
) -> OriginZeroLine? {
  let other = track_type.other_axis()
  let tc = self.track_counts(other)
  let idx = tc.oz_line_to_next_track(start_at)
  let lists = self.track_lists(other)
  if idx < 0 || idx >= lists.length() {
    None
  } else {
    lists[idx].auto_placement_cursor
  }
}

// ---------------------------------------------------------------------------
// CSS Grid Item Placement Algorithm (Section 8.5)
// ---------------------------------------------------------------------------

///|
fn advance_oz_position(position : OriginZeroLine) -> OriginZeroLine {
  { val: min_int(position.val + 1, 32767), }
}

///|
fn resolve_indefinite_grid_span(
  position : OriginZeroLine,
  span : Int32,
) -> Line[OriginZeroLine] {
  let s = clamp_int(position.val, -32768, 32767)
  let e = clamp_int(position.val + span, -32768, 32767)
  { start: { val: s, }, end: { val: e, }, }
}

///|
fn clamp_span_to_limited_grid(
  span : Line[OriginZeroLine],
) -> Line[OriginZeroLine] {
  let start = clamp_int(span.start.val, min_oz_line, max_oz_line - 1)
  let end = clamp_int(span.end.val, start + 1, max_oz_line)
  { start: { val: start, }, end: { val: end, }, }
}

///|
fn record_grid_placement(
  matrix : CellOccupancyMatrix,
  item : GridItem,
  primary_axis : AbsoluteAxis,
  primary_span_in : Line[OriginZeroLine],
  secondary_span_in : Line[OriginZeroLine],
  placement_type : CellOccupancyState,
) -> Unit {
  let primary_span = clamp_span_to_limited_grid(primary_span_in)
  let secondary_span = clamp_span_to_limited_grid(secondary_span_in)
  matrix.mark_area_as(
    primary_axis, primary_span, secondary_span, placement_type,
  )
  match primary_axis {
    Horizontal => {
      item.column = primary_span
      item.row = secondary_span
    }
    Vertical => {
      item.column = secondary_span
      item.row = primary_span
    }
  }
}

///|
fn place_definite_grid_item(
  placement : ItemPlacement,
  primary_axis : AbsoluteAxis,
) -> (Line[OriginZeroLine], Line[OriginZeroLine]) {
  let primary_span = oz_placement_resolve_definite(
    placement.get_abs(primary_axis),
  )
  let secondary_span = oz_placement_resolve_definite(
    placement.get_abs(primary_axis.other_axis()),
  )
  (primary_span, secondary_span)
}

///|
fn place_definite_secondary_axis_item(
  matrix : CellOccupancyMatrix,
  placement : ItemPlacement,
  auto_flow : GridAutoFlow,
) -> (Line[OriginZeroLine], Line[OriginZeroLine]) {
  let primary_axis = auto_flow.primary_axis()
  let secondary_axis = primary_axis.other_axis()
  let primary_grid_start = matrix
    .track_counts(primary_axis)
    .implicit_start_line()
  let secondary_placement = oz_placement_resolve_definite(
    placement.get_abs(secondary_axis),
  )
  let start_pos = if auto_flow.is_dense() {
    primary_grid_start
  } else {
    matrix
    .auto_placement_cursor(primary_axis, secondary_placement.start)
    .unwrap_or(primary_grid_start)
  }
  let primary_span_len = oz_placement_indefinite_span(
    placement.get_abs(primary_axis),
  )
  let mut pos = start_pos
  while true {
    let primary_placement = resolve_indefinite_grid_span(pos, primary_span_len)
    match
      matrix.line_area_collision_jump(
        primary_axis, primary_placement, secondary_placement,
      ) {
      None => return (primary_placement, secondary_placement)
      Some(next_pos) => pos = next_pos
    }
  }
  (resolve_indefinite_grid_span(pos, primary_span_len), secondary_placement)
}

///|
fn place_indefinitely_positioned_item(
  matrix : CellOccupancyMatrix,
  placement : ItemPlacement,
  auto_flow : GridAutoFlow,
  grid_position : (OriginZeroLine, OriginZeroLine),
) -> (Line[OriginZeroLine], Line[OriginZeroLine]) {
  let primary_axis = auto_flow.primary_axis()
  let secondary_axis = primary_axis.other_axis()
  let primary_style = placement.get_abs(primary_axis)
  let secondary_style = placement.get_abs(secondary_axis)
  let secondary_span_len = oz_placement_indefinite_span(secondary_style)
  let has_def_primary = oz_placement_is_definite(primary_style)
  let primary_grid_start = matrix
    .track_counts(primary_axis)
    .implicit_start_line()
  let primary_grid_end = matrix.track_counts(primary_axis).implicit_end_line()
  let secondary_grid_start = matrix
    .track_counts(secondary_axis)
    .implicit_start_line()

  let mut primary_idx = grid_position.0
  let mut secondary_idx = grid_position.1

  if has_def_primary {
    let primary_span = oz_placement_resolve_definite(primary_style)
    secondary_idx = if auto_flow.is_dense() {
      secondary_grid_start
    } else if primary_span.start.val < primary_idx.val {
      advance_oz_position(secondary_idx)
    } else {
      secondary_idx
    }
    while true {
      let secondary_span = resolve_indefinite_grid_span(
        secondary_idx, secondary_span_len,
      )
      match
        matrix.line_area_collision_jump(
          secondary_axis, secondary_span, primary_span,
        ) {
        Some(next_pos) => secondary_idx = next_pos
        None => return (primary_span, secondary_span)
      }
    }
    (
      primary_span,
      resolve_indefinite_grid_span(secondary_idx, secondary_span_len),
    )
  } else {
    let primary_span_len = oz_placement_indefinite_span(primary_style)
    let spans_all_primary = primary_span_len >=
      matrix.track_counts(primary_axis).len()
    while true {
      let primary_span = resolve_indefinite_grid_span(
        primary_idx, primary_span_len,
      )
      let secondary_span = resolve_indefinite_grid_span(
        secondary_idx, secondary_span_len,
      )
      if primary_span.end.val > primary_grid_end.val {
        if primary_idx == primary_grid_start {
          return (primary_span, secondary_span)
        }
        secondary_idx = advance_oz_position(secondary_idx)
        primary_idx = primary_grid_start
        continue
      }
      if spans_all_primary {
        match matrix.occupied_track_jump(secondary_axis, secondary_span) {
          Some(next_pos) => {
            secondary_idx = next_pos
            primary_idx = primary_grid_start
            continue
          }
          None => return (primary_span, secondary_span)
        }
      }
      match
        matrix.line_area_collision_jump(
          primary_axis, primary_span, secondary_span,
        ) {
        Some(next_pos) => {
          primary_idx = next_pos
          continue
        }
        None => return (primary_span, secondary_span)
      }
    }
    (
      resolve_indefinite_grid_span(primary_idx, primary_span_len),
      resolve_indefinite_grid_span(secondary_idx, secondary_span_len),
    )
  }
}

///|
fn place_grid_items(
  matrix : CellOccupancyMatrix,
  items : Array[GridItem],
  placements : Array[ItemPlacement],
  grid_auto_flow : GridAutoFlow,
) -> Unit {
  let primary_axis = grid_auto_flow.primary_axis()
  let secondary_axis = primary_axis.other_axis()

  // Step 1: Definitely placed items in both axes
  for i = 0; i < items.length(); i = i + 1 {
    let p = placements[i]
    if !(oz_placement_is_definite(p.horizontal) &&
      oz_placement_is_definite(p.vertical)) {
      continue
    }
    let (primary_span, secondary_span) = place_definite_grid_item(
      p, primary_axis,
    )
    record_grid_placement(
      matrix,
      items[i],
      primary_axis,
      primary_span,
      secondary_span,
      DefinitelyPlaced,
    )
  }

  // Step 2: Definite secondary axis, auto primary axis
  for i = 0; i < items.length(); i = i + 1 {
    let p = placements[i]
    if !oz_placement_is_definite(p.get_abs(secondary_axis)) ||
      oz_placement_is_definite(p.get_abs(primary_axis)) {
      continue
    }
    let (primary_span, secondary_span) = place_definite_secondary_axis_item(
      matrix, p, grid_auto_flow,
    )
    record_grid_placement(
      matrix,
      items[i],
      primary_axis,
      primary_span,
      secondary_span,
      AutoPlaced,
    )
  }

  // Step 4: Remaining items
  let primary_grid_start = matrix
    .track_counts(primary_axis)
    .implicit_start_line()
  let secondary_grid_start = matrix
    .track_counts(secondary_axis)
    .implicit_start_line()
  let grid_start_pos = (primary_grid_start, secondary_grid_start)
  let mut grid_pos = grid_start_pos
  for i = 0; i < items.length(); i = i + 1 {
    let p = placements[i]
    if oz_placement_is_definite(p.get_abs(secondary_axis)) {
      continue
    }
    let (primary_span, secondary_span) = place_indefinitely_positioned_item(
      matrix, p, grid_auto_flow, grid_pos,
    )
    record_grid_placement(
      matrix,
      items[i],
      primary_axis,
      primary_span,
      secondary_span,
      AutoPlaced,
    )
    grid_pos = if grid_auto_flow.is_dense() {
      grid_start_pos
    } else {
      (primary_span.end, secondary_span.start)
    }
  }
}
