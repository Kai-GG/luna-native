// Named grid line and area resolution ported from Taffy (MIT License).

///|
priv struct AreaLines {
  mut row_start : Int32
  mut row_end : Int32
  mut column_start : Int32
  mut column_end : Int32
}

///|
fn AreaLines::zero() -> AreaLines {
  { row_start: 0, row_end: 0, column_start: 0, column_end: 0, }
}

///|
fn AreaLines::line(
  self : AreaLines,
  axis : GridAreaAxis,
  end : GridAreaEnd,
) -> Int32? {
  let v = match (axis, end) {
    (Row, Start) => self.row_start
    (Row, End) => self.row_end
    (Column, Start) => self.column_start
    (Column, End) => self.column_end
  }
  if v != 0 {
    Some(v)
  } else {
    None
  }
}

///|
fn AreaLines::get_raw(
  self : AreaLines,
  axis : GridAreaAxis,
  end : GridAreaEnd,
) -> Int32 {
  match (axis, end) {
    (Row, Start) => self.row_start
    (Row, End) => self.row_end
    (Column, Start) => self.column_start
    (Column, End) => self.column_end
  }
}

///|
fn AreaLines::set_raw(
  self : AreaLines,
  axis : GridAreaAxis,
  end : GridAreaEnd,
  val : Int32,
) -> Unit {
  match (axis, end) {
    (Row, Start) => self.row_start = val
    (Row, End) => self.row_end = val
    (Column, Start) => self.column_start = val
    (Column, End) => self.column_end = val
  }
}

///|
fn grid_strip_suffix(s : String, suffix : String) -> String? {
  let slen = s.length()
  let suflen = suffix.length()
  if slen < suflen {
    return None
  }
  let start = slen - suflen
  for i = 0; i < suflen; i = i + 1 {
    if s[start + i] != suffix[i] {
      return None
    }
  }
  let buf = StringBuilder()
  for i = 0; i < start; i = i + 1 {
    buf.write_char(s[i].to_int().unsafe_to_char())
  }
  Some(buf.to_string())
}

///|
fn split_area_edge_name(name : String) -> (String, GridAreaEnd)? {
  match grid_strip_suffix(name, "-start") {
    Some(area) => Some((area, Start))
    None =>
      match grid_strip_suffix(name, "-end") {
        Some(area) => Some((area, End))
        None => None
      }
  }
}

///|
fn upsert_line_name_map(
  map : Map[String, Array[Int32]],
  areas : Map[String, AreaLines],
  axis : GridAreaAxis,
  key : String,
  value : Int32,
) -> Unit {
  let mut area_line = 0
  match split_area_edge_name(key) {
    Some((area_name, end)) => {
      let al = match areas.get(area_name) {
        Some(existing) => existing
        None => {
          let fresh = AreaLines::zero()
          areas.set(area_name, fresh)
          fresh
        }
      }
      let prev = al.get_raw(axis, end)
      area_line = prev
      al.set_raw(
        axis,
        end,
        if prev == 0 {
          value
        } else {
          min_int(prev, value)
        },
      )
    }
    None => ()
  }
  match map.get(key) {
    Some(lines) => lines.push(value)
    None =>
      if area_line == 0 {
        map.set(key, [value])
      } else {
        map.set(key, [area_line, value])
      }
  }
}

///|
fn sort_and_dedup_ints(arr : Array[Int32]) -> Unit {
  arr.sort()
  if arr.length() <= 1 {
    return
  }
  let mut write = 1
  for read = 1; read < arr.length(); read = read + 1 {
    if arr[read] != arr[write - 1] {
      arr[write] = arr[read]
      write = write + 1
    }
  }
  while arr.length() > write {
    let _ = arr.pop()
  }
}

///|
fn oz_from_one_based(line : Int32) -> Int32 {
  line - 1
}

///|
/// Resolver for named grid lines and named grid areas.
priv struct NamedLineResolver {
  row_lines : Map[String, Array[Int32]]
  column_lines : Map[String, Array[Int32]]
  areas : Map[String, AreaLines]
  area_column_count : Int32
  area_row_count : Int32
  mut explicit_column_count : Int32
  mut explicit_row_count : Int32
}

///|
fn populate_axis_line_names(
  tracks : Array[GridTemplateComponent],
  line_names_list : Array[Array[String]],
  auto_repetitions : Int32,
  axis : GridAreaAxis,
  lines_map : Map[String, Array[Int32]],
  areas : Map[String, AreaLines],
) -> Unit {
  if tracks.is_empty() || line_names_list.is_empty() {
    return
  }
  let mut current_line = 0
  let mut track_idx = 0
  for i = 0; i < line_names_list.length(); i = i + 1 {
    current_line = current_line + 1
    let names = line_names_list[i]
    for j = 0; j < names.length(); j = j + 1 {
      upsert_line_name_map(lines_map, areas, axis, names[j], current_line)
    }
    if track_idx < tracks.length() {
      let comp = tracks[track_idx]
      track_idx = track_idx + 1
      match comp {
        Repeat(rep) => {
          let repeat_count = match rep.count {
            Count(c) => c
            AutoFill | AutoFit => auto_repetitions
          }
          let lines_per_rep = rep.tracks.length()
          let rep_names = rep.line_names
          for _r = 0; _r < repeat_count; _r = _r + 1 {
            for k = 0; k < rep_names.length(); k = k + 1 {
              let line = current_line + k
              let set = rep_names[k]
              for m = 0; m < set.length(); m = m + 1 {
                upsert_line_name_map(lines_map, areas, axis, set[m], line)
              }
            }
            current_line = current_line + lines_per_rep
            if current_line > max_grid_tracks {
              break
            }
          }
          if repeat_count > 0 && current_line > 0 {
            current_line = current_line - 1
          }
        }
        Single(_) => ()
      }
    }
  }
  lines_map.each(fn(_k, v) { sort_and_dedup_ints(v) })
}

///|
fn NamedLineResolver::new(
  style : Style,
  column_auto_repetitions : Int32,
  row_auto_repetitions : Int32,
) -> NamedLineResolver {
  let column_lines : Map[String, Array[Int32]] = Map([])
  let row_lines : Map[String, Array[Int32]] = Map([])
  let areas : Map[String, AreaLines] = Map([])
  let area_column_count = style.grid_template_area_column_count()
  let area_row_count = style.grid_template_area_row_count()
  match style.grid_template_areas {
    Some(ta) =>
      for area in ta.areas {
        areas.set(area.name, {
          row_start: area.row_start,
          row_end: area.row_end,
          column_start: area.column_start,
          column_end: area.column_end,
        })
      }
    None => ()
  }
  populate_axis_line_names(
    style.grid_template_columns,
    style.grid_template_column_names,
    column_auto_repetitions,
    Column,
    column_lines,
    areas,
  )
  populate_axis_line_names(
    style.grid_template_rows,
    style.grid_template_row_names,
    row_auto_repetitions,
    Row,
    row_lines,
    areas,
  )
  {
    row_lines,
    column_lines,
    areas,
    area_column_count,
    area_row_count,
    explicit_column_count: 0,
    explicit_row_count: 0,
  }
}

///|
fn NamedLineResolver::lines_named(
  self : NamedLineResolver,
  axis : GridAreaAxis,
  name : String,
) -> Array[Int32] {
  let map = match axis {
    Row => self.row_lines
    Column => self.column_lines
  }
  match map.get(name) {
    Some(lines) => lines
    None =>
      match split_area_edge_name(name) {
        Some((area_name, area_end)) =>
          match self.areas.get(area_name) {
            Some(al) =>
              match al.line(axis, area_end) {
                Some(v) => [v]
                None => []
              }
            None => []
          }
        None => []
      }
  }
}

///|
fn NamedLineResolver::nth_line_forwards(
  self : NamedLineResolver,
  axis : GridAreaAxis,
  lines : Array[Int32],
  first_line : OriginZeroLine,
  n : Int32,
) -> OriginZeroLine {
  let explicit_track_count = match axis {
    Row => self.explicit_row_count
    Column => self.explicit_column_count
  }
  let fl = max_int(first_line.val, 0)
  let mut start_idx = 0
  while start_idx < lines.length() && oz_from_one_based(lines[start_idx]) < fl {
    start_idx = start_idx + 1
  }
  let remaining = lines.length() - start_idx
  let line = if n - 1 < remaining {
    oz_from_one_based(lines[start_idx + n - 1])
  } else {
    max_int(fl, explicit_track_count + 1) + (n - remaining) - 1
  }
  OriginZeroLine::clamped(line)
}

///|
fn NamedLineResolver::nth_line_backwards(
  self : NamedLineResolver,
  axis : GridAreaAxis,
  lines : Array[Int32],
  last_line : OriginZeroLine,
  n : Int32,
) -> OriginZeroLine {
  let explicit_track_count = match axis {
    Row => self.explicit_row_count
    Column => self.explicit_column_count
  }
  let ll = min_int(last_line.val, explicit_track_count)
  let mut end_idx = 0
  while end_idx < lines.length() && oz_from_one_based(lines[end_idx]) <= ll {
    end_idx = end_idx + 1
  }
  let line = if end_idx >= n {
    oz_from_one_based(lines[end_idx - n])
  } else {
    min_int(ll, -1) - (n - end_idx) + 1
  }
  OriginZeroLine::clamped(line)
}

///|
fn NamedLineResolver::find_named_line(
  self : NamedLineResolver,
  axis : GridAreaAxis,
  name : String,
  idx : Int32,
  end : GridAreaEnd,
) -> Int32 {
  let explicit_track_count = match axis {
    Row => self.explicit_row_count
    Column => self.explicit_column_count
  }
  if idx == 0 {
    match self.areas.get(name) {
      Some(al) =>
        match al.line(axis, end) {
          Some(first_line) =>
            return OriginZeroLine::clamped(oz_from_one_based(first_line)).into_grid_line(
              explicit_track_count,
            )
          None => ()
        }
      None => ()
    }
  }
  let lines = self.lines_named(axis, name)
  let line = if idx >= 0 {
    self.nth_line_forwards(axis, lines, { val: 0, }, max_int(idx, 1))
  } else {
    self.nth_line_backwards(axis, lines, { val: explicit_track_count, }, -idx)
  }
  line.into_grid_line(explicit_track_count)
}

///|
fn NamedLineResolver::resolve_line_names(
  self : NamedLineResolver,
  line : Line[GridPlacement],
  axis : GridAreaAxis,
) -> Line[NonNamedPlacement] {
  let explicit_track_count = match axis {
    Row => self.explicit_row_count
    Column => self.explicit_column_count
  }
  let start_resolved : GridPlacement = match line.start {
    NamedLine(name, idx) => Line(self.find_named_line(axis, name, idx, Start))
    other => other
  }
  let end_resolved : GridPlacement = match line.end {
    NamedLine(name, idx) => Line(self.find_named_line(axis, name, idx, End))
    other => other
  }
  match (start_resolved, end_resolved) {
    (Line(start_line), NamedSpan(name, idx)) if start_line != 0 => {
      let after_start : OriginZeroLine = {
        val: grid_line_to_oz(start_line, explicit_track_count).val + 1,
      }
      let end_line = self.nth_line_forwards(
        axis,
        self.lines_named(axis, name),
        after_start,
        max_int(idx, 1),
      )
      {
        start: Line(start_line),
        end: Line(end_line.into_grid_line(explicit_track_count)),
      }
    }
    (NamedSpan(name, idx), Line(end_line)) if end_line != 0 => {
      let before_end : OriginZeroLine = {
        val: grid_line_to_oz(end_line, explicit_track_count).val - 1,
      }
      let start_line = self.nth_line_backwards(
        axis,
        self.lines_named(axis, name),
        before_end,
        max_int(idx, 1),
      )
      {
        start: Line(start_line.into_grid_line(explicit_track_count)),
        end: Line(end_line),
      }
    }
    (s, e) =>
      {
        start: match s {
          Auto => Auto
          Line(gl) => Line(gl)
          Span(sp) => Span(sp)
          NamedSpan(_, _) => Span(1)
          NamedLine(_, _) => Auto
        },
        end: match e {
          Auto => Auto
          Line(gl) => Line(gl)
          Span(sp) => Span(sp)
          NamedSpan(_, _) => Span(1)
          NamedLine(_, _) => Auto
        },
      }
  }
}

///|
fn NamedLineResolver::resolve_row_names(
  self : NamedLineResolver,
  line : Line[GridPlacement],
) -> Line[NonNamedPlacement] {
  self.resolve_line_names(line, Row)
}

///|
fn NamedLineResolver::resolve_column_names(
  self : NamedLineResolver,
  line : Line[GridPlacement],
) -> Line[NonNamedPlacement] {
  self.resolve_line_names(line, Column)
}
