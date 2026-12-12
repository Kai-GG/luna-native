// Compact data-driven harness for upstream Taffy Gentest XML fixtures (MIT License).

///|
priv struct AhemText {
  word_lens : Array[Int32]
  is_vertical : Bool
}

///|
priv struct ExpectedNode {
  node_id : @taffy.NodeId
  x : Double
  y : Double
  w : Double
  h : Double
  scroll_w : Double?
  scroll_h : Double?
  children : Array[ExpectedNode]
}

///|
fn t_max(a : Double, b : Double) -> Double {
  if a >= b {
    a
  } else {
    b
  }
}

///|
fn t_min(a : Double, b : Double) -> Double {
  if a <= b {
    a
  } else {
    b
  }
}

///|
fn parse_test_int(s : String) -> Int32 {
  let mut neg = false
  let mut i = 0
  let n = s.length()
  if i < n && s[i] == '-' {
    neg = true
    i = i + 1
  }
  let mut acc = 0
  while i < n {
    let c = s[i].to_int()
    if c >= 48 && c <= 57 {
      acc = acc * 10 + (c - 48)
    }
    i = i + 1
  }
  if neg {
    -acc
  } else {
    acc
  }
}

///|
fn parse_test_double(s : String) -> Double {
  let mut neg = false
  let mut i = 0
  let n = s.length()
  if i < n && s[i] == '-' {
    neg = true
    i = i + 1
  }
  let mut int_part = 0.0
  while i < n && s[i] != '.' {
    let c = s[i].to_int()
    if c >= 48 && c <= 57 {
      int_part = int_part * 10.0 + (c - 48).to_double()
    }
    i = i + 1
  }
  let mut frac_part = 0.0
  let mut scale = 0.1
  if i < n && s[i] == '.' {
    i = i + 1
    while i < n {
      let c = s[i].to_int()
      if c >= 48 && c <= 57 {
        frac_part = frac_part + (c - 48).to_double() * scale
        scale = scale * 0.1
      }
      i = i + 1
    }
  }
  let val = int_part + frac_part
  if neg {
    -val
  } else {
    val
  }
}

///|
fn sub_str(s : String, start : Int32, end : Int32) -> String {
  let buf = StringBuilder()
  for i = start; i < end; i = i + 1 {
    buf.write_char(s[i].to_int().unsafe_to_char())
  }
  buf.to_string()
}

///|
fn split_char(s : String, sep : UInt16) -> Array[String] {
  let out : Array[String] = []
  let n = s.length()
  let mut start = 0
  for i = 0; i < n; i = i + 1 {
    if s[i] == sep {
      out.push(sub_str(s, start, i))
      start = i + 1
    }
  }
  out.push(sub_str(s, start, n))
  out
}

///|
fn parse_lp(v : String) -> @taffy.LengthPercentage {
  let n = v.length()
  if n > 0 && v[n - 1] == '%' {
    Percent(parse_test_double(sub_str(v, 0, n - 1)) / 100.0)
  } else {
    Length(parse_test_double(v))
  }
}

///|
fn parse_lpa(v : String) -> @taffy.LengthPercentageAuto {
  if v == "a" {
    Auto
  } else {
    let n = v.length()
    if n > 0 && v[n - 1] == '%' {
      Percent(parse_test_double(sub_str(v, 0, n - 1)) / 100.0)
    } else {
      Length(parse_test_double(v))
    }
  }
}

///|
fn parse_dim(v : String) -> @taffy.Dimension {
  match v {
    "a" => Auto
    "c" => Content
    "mn" => MinContent
    "mx" => MaxContent
    "fc" => FitContentKeyword
    "st" => Stretch
    _ => {
      let n = v.length()
      if n > 3 && v[0] == 'f' && v[1] == 'c' && v[2] == ':' {
        let inner = sub_str(v, 3, n)
        let ilen = inner.length()
        if ilen > 0 && inner[ilen - 1] == '%' {
          FitContentPercent(
            parse_test_double(sub_str(inner, 0, ilen - 1)) / 100.0,
          )
        } else {
          FitContentPx(parse_test_double(inner))
        }
      } else if n > 0 && v[n - 1] == '%' {
        Percent(parse_test_double(sub_str(v, 0, n - 1)) / 100.0)
      } else {
        Length(parse_test_double(v))
      }
    }
  }
}

///|
fn parse_min_tsf(v : String) -> @taffy.MinTrackSizingFunction {
  match v {
    "a" => Auto
    "mn" => MinContent
    "mx" => MaxContent
    _ => {
      let n = v.length()
      if n > 0 && v[n - 1] == '%' {
        Percent(parse_test_double(sub_str(v, 0, n - 1)) / 100.0)
      } else {
        Length(parse_test_double(v))
      }
    }
  }
}

///|
fn parse_max_tsf(v : String) -> @taffy.MaxTrackSizingFunction {
  match v {
    "a" => Auto
    "mn" => MinContent
    "mx" => MaxContent
    _ => {
      let n = v.length()
      if n > 3 && v[0] == 'f' && v[1] == 'c' && v[2] == ':' {
        let inner = sub_str(v, 3, n)
        let ilen = inner.length()
        if ilen > 0 && inner[ilen - 1] == '%' {
          FitContentPercent(
            parse_test_double(sub_str(inner, 0, ilen - 1)) / 100.0,
          )
        } else {
          FitContentPx(parse_test_double(inner))
        }
      } else if n > 2 && v[n - 2] == 'f' && v[n - 1] == 'r' {
        Fr(parse_test_double(sub_str(v, 0, n - 2)))
      } else if n > 0 && v[n - 1] == '%' {
        Percent(parse_test_double(sub_str(v, 0, n - 1)) / 100.0)
      } else {
        Length(parse_test_double(v))
      }
    }
  }
}

///|
fn parse_tsf(v : String) -> @taffy.TrackSizingFunction {
  let n = v.length()
  if n > 3 && v[0] == 'm' && v[1] == 'm' && v[2] == ':' {
    let body = sub_str(v, 3, n)
    let parts = split_char(body, '~')
    { min: parse_min_tsf(parts[0]), max: parse_max_tsf(parts[1]), }
  } else {
    let mx = parse_max_tsf(v)
    let mn : @taffy.MinTrackSizingFunction = match mx {
      Length(x) => Length(x)
      Percent(p) => Percent(p)
      MinContent => MinContent
      MaxContent => MaxContent
      Auto | FitContentPx(_) | FitContentPercent(_) | Fr(_) => Auto
    }
    { min: mn, max: mx, }
  }
}

///|
fn parse_line_name_group(tok : String) -> Array[String] {
  let n = tok.length()
  if n <= 2 {
    return []
  }
  let inner = sub_str(tok, 1, n - 1)
  if inner.is_empty() {
    []
  } else {
    split_char(inner, ',')
  }
}

///|
fn expand_rle_tokens(tokens : Array[String]) -> Array[String] {
  let out : Array[String] = []
  for i = 0; i < tokens.length(); i = i + 1 {
    let tok = tokens[i]
    let is_rep = tok.length() > 4 &&
      tok[0] == 'r' &&
      tok[1] == 'e' &&
      tok[2] == 'p' &&
      tok[3] == ':'
    let mut star = -1
    if !is_rep {
      for j = 0; j < tok.length(); j = j + 1 {
        if tok[j] == '*' {
          star = j
          break
        }
      }
    }
    if star > 0 {
      let base = sub_str(tok, 0, star)
      let cnt = parse_test_int(sub_str(tok, star + 1, tok.length()))
      for _k = 0; _k < cnt; _k = _k + 1 {
        out.push(base)
      }
    } else {
      out.push(tok)
    }
  }
  out
}

///|
fn parse_tsf_list_with_names(
  tokens : Array[String],
) -> (Array[@taffy.TrackSizingFunction], Array[Array[String]]) {
  let expanded = expand_rle_tokens(tokens)
  let tracks : Array[@taffy.TrackSizingFunction] = []
  let names : Array[Array[String]] = []
  let mut has_any_names = false
  let mut idx = 0
  let n = expanded.length()
  if idx < n && expanded[idx].length() >= 2 && expanded[idx][0] == '[' {
    let g = parse_line_name_group(expanded[idx])
    if !g.is_empty() {
      has_any_names = true
    }
    names.push(g)
    idx = idx + 1
  } else {
    names.push([])
  }
  while idx < n {
    tracks.push(parse_tsf(expanded[idx]))
    idx = idx + 1
    if idx < n && expanded[idx].length() >= 2 && expanded[idx][0] == '[' {
      let g = parse_line_name_group(expanded[idx])
      if !g.is_empty() {
        has_any_names = true
      }
      names.push(g)
      idx = idx + 1
    } else {
      names.push([])
    }
  }
  if has_any_names {
    (tracks, names)
  } else {
    (tracks, [])
  }
}

///|
fn parse_grid_template(
  v : String,
) -> (Array[@taffy.GridTemplateComponent], Array[Array[String]]) {
  if v.is_empty() {
    return ([], [])
  }
  let raw_tokens = expand_rle_tokens(split_char(v, ' '))
  let comps : Array[@taffy.GridTemplateComponent] = []
  let names : Array[Array[String]] = []
  let mut has_any_names = false
  let mut idx = 0
  let n = raw_tokens.length()
  if idx < n && raw_tokens[idx].length() >= 2 && raw_tokens[idx][0] == '[' {
    let g = parse_line_name_group(raw_tokens[idx])
    if !g.is_empty() {
      has_any_names = true
    }
    names.push(g)
    idx = idx + 1
  } else {
    names.push([])
  }
  while idx < n {
    let tok = raw_tokens[idx]
    idx = idx + 1
    if tok.length() > 4 &&
      tok[0] == 'r' &&
      tok[1] == 'e' &&
      tok[2] == 'p' &&
      tok[3] == ':' {
      // rep:COUNT:{INNER}
      let rest = sub_str(tok, 4, tok.length())
      let mut colon = -1
      for j = 0; j < rest.length(); j = j + 1 {
        if rest[j] == ':' {
          colon = j
          break
        }
      }
      let cnt_str = sub_str(rest, 0, colon)
      let count : @taffy.RepetitionCount = match cnt_str {
        "af" => AutoFill
        "at" => AutoFit
        _ => Count(parse_test_int(cnt_str))
      }
      // strip surrounding { ... }
      let inner_str = sub_str(rest, colon + 2, rest.length() - 1)
      let inner_tokens = if inner_str.is_empty() {
        []
      } else {
        split_char(inner_str, '+')
      }
      let (rep_tracks, rep_names) = parse_tsf_list_with_names(inner_tokens)
      if !rep_names.is_empty() {
        has_any_names = true
      }
      comps.push(Repeat({ count, tracks: rep_tracks, line_names: rep_names, }))
    } else {
      comps.push(Single(parse_tsf(tok)))
    }
    if idx < n && raw_tokens[idx].length() >= 2 && raw_tokens[idx][0] == '[' {
      let g = parse_line_name_group(raw_tokens[idx])
      if !g.is_empty() {
        has_any_names = true
      }
      names.push(g)
      idx = idx + 1
    } else {
      names.push([])
    }
  }
  if has_any_names {
    (comps, names)
  } else {
    (comps, [])
  }
}

///|
fn parse_grid_auto_tracks(v : String) -> Array[@taffy.TrackSizingFunction] {
  if v.is_empty() {
    return []
  }
  let toks = expand_rle_tokens(split_char(v, ' '))
  let out : Array[@taffy.TrackSizingFunction] = []
  for i = 0; i < toks.length(); i = i + 1 {
    out.push(parse_tsf(toks[i]))
  }
  out
}

///|
fn parse_grid_placement(v : String) -> @taffy.GridPlacement {
  if v == "a" {
    return Auto
  }
  let n = v.length()
  if n > 2 && v[0] == 's' && v[1] == ':' {
    Span(parse_test_int(sub_str(v, 2, n)))
  } else if n > 3 && v[0] == 'n' && v[1] == 's' && v[2] == ':' {
    let parts = split_char(sub_str(v, 3, n), ':')
    NamedSpan(parts[0], parse_test_int(parts[1]))
  } else if n > 3 && v[0] == 'n' && v[1] == 'l' && v[2] == ':' {
    let parts = split_char(sub_str(v, 3, n), ':')
    NamedLine(parts[0], parse_test_int(parts[1]))
  } else {
    Line(parse_test_int(v))
  }
}

///|
fn parse_align_items(v : String) -> @taffy.AlignItems {
  let (safety, kw_str) : (@taffy.AlignmentSafety, String) = if v.length() > 2 &&
    v[1] == ':' {
    let s : @taffy.AlignmentSafety = if v[0] == 'S' { Safe } else { Unsafe }
    (s, sub_str(v, 2, v.length()))
  } else {
    (Default, v)
  }
  let keyword : @taffy.AlignItemsKeyword = match kw_str {
    "n" => Normal
    "s" => Start
    "e" => End
    "fs" => FlexStart
    "fe" => FlexEnd
    "ss" => SelfStart
    "se" => SelfEnd
    "c" => Center
    "b" => Baseline
    "st" => Stretch
    _ => Normal
  }
  { keyword, safety, }
}

///|
fn parse_align_content(v : String) -> @taffy.AlignContent {
  let (safety, kw_str) : (@taffy.AlignmentSafety, String) = if v.length() > 2 &&
    v[1] == ':' {
    let s : @taffy.AlignmentSafety = if v[0] == 'S' { Safe } else { Unsafe }
    (s, sub_str(v, 2, v.length()))
  } else {
    (Default, v)
  }
  let keyword : @taffy.AlignContentKeyword = match kw_str {
    "n" => Normal
    "s" => Start
    "e" => End
    "fs" => FlexStart
    "fe" => FlexEnd
    "c" => Center
    "st" => Stretch
    "sb" => SpaceBetween
    "se" => SpaceEvenly
    "sa" => SpaceAround
    _ => Normal
  }
  { keyword, safety, }
}

///|
fn parse_overflow(v : String) -> @taffy.Overflow {
  match v {
    "c" => Clip
    "h" => Hidden
    "s" => Scroll
    _ => Visible
  }
}

///|
fn parse_avail(v : String) -> @taffy.AvailableSpace {
  match v {
    "M" => MaxContent
    "m" => MinContent
    _ => Definite(parse_test_double(v))
  }
}

///|
fn parse_props(props_str : String) -> (@taffy.Style, AhemText?, String?) {
  let mut style = @taffy.Style::default()
  let mut text_words : Array[Int32]? = None
  let mut is_vertical = false
  if props_str.is_empty() {
    return (style, None, None)
  }
  let pairs = split_char(props_str, ';')
  for i = 0; i < pairs.length(); i = i + 1 {
    let kv = pairs[i]
    let mut eq = -1
    for j = 0; j < kv.length(); j = j + 1 {
      if kv[j] == '=' {
        eq = j
        break
      }
    }
    if eq < 0 {
      return (style, None, Some("malformed prop: \{kv}"))
    }
    let k = sub_str(kv, 0, eq)
    let v = sub_str(kv, eq + 1, kv.length())
    match k {
      "d" =>
        style = {
          ..style,
          display: match v {
            "b" => Block
            "r" => FlowRoot
            "f" => Flex
            "g" => Grid
            "n" => None
            _ => Flex
          },
        }
      "dir" => style = { ..style, direction: if v == "r" { Rtl } else { Ltr }, }
      "bs" =>
        style = {
          ..style,
          box_sizing: if v == "c" {
            ContentBox
          } else {
            BorderBox
          },
        }
      "ox" =>
        style = {
          ..style,
          overflow: { x: parse_overflow(v), y: style.overflow.y, },
        }
      "oy" =>
        style = {
          ..style,
          overflow: { x: style.overflow.x, y: parse_overflow(v), },
        }
      "sb" => style = { ..style, scrollbar_width: parse_test_double(v), }
      "ct" =>
        style = {
          ..style,
          contain: match v {
            "l" =>
              { size: false, inline_size: false, layout: true, paint: false, }
            "p" =>
              { size: false, inline_size: false, layout: false, paint: true, }
            "c" =>
              { size: false, inline_size: false, layout: true, paint: true, }
            _ => @taffy.Contain::none()
          },
        }
      "pos" =>
        style = {
          ..style,
          position: match v {
            "s" => Static
            "r" => Relative
            "a" => Absolute
            "f" => Fixed
            "k" => Sticky
            _ => Static
          },
        }
      "w" =>
        style = {
          ..style,
          size: { width: parse_dim(v), height: style.size.height, },
        }
      "h" =>
        style = {
          ..style,
          size: { width: style.size.width, height: parse_dim(v), },
        }
      "mw" =>
        style = {
          ..style,
          min_size: { width: parse_lpa(v), height: style.min_size.height, },
        }
      "mh" =>
        style = {
          ..style,
          min_size: { width: style.min_size.width, height: parse_lpa(v), },
        }
      "xw" =>
        style = {
          ..style,
          max_size: { width: parse_lpa(v), height: style.max_size.height, },
        }
      "xh" =>
        style = {
          ..style,
          max_size: { width: style.max_size.width, height: parse_lpa(v), },
        }
      "it" => style = { ..style, inset: { ..style.inset, top: parse_lpa(v), }, }
      "ir" =>
        style = { ..style, inset: { ..style.inset, right: parse_lpa(v), }, }
      "ib" =>
        style = { ..style, inset: { ..style.inset, bottom: parse_lpa(v), }, }
      "il" =>
        style = { ..style, inset: { ..style.inset, left: parse_lpa(v), }, }
      "mt" =>
        style = { ..style, margin: { ..style.margin, top: parse_lpa(v), }, }
      "mr" =>
        style = { ..style, margin: { ..style.margin, right: parse_lpa(v), }, }
      "mb" =>
        style = { ..style, margin: { ..style.margin, bottom: parse_lpa(v), }, }
      "ml" =>
        style = { ..style, margin: { ..style.margin, left: parse_lpa(v), }, }
      "pt" =>
        style = { ..style, padding: { ..style.padding, top: parse_lp(v), }, }
      "pr" =>
        style = { ..style, padding: { ..style.padding, right: parse_lp(v), }, }
      "pb" =>
        style = { ..style, padding: { ..style.padding, bottom: parse_lp(v), }, }
      "pl" =>
        style = { ..style, padding: { ..style.padding, left: parse_lp(v), }, }
      "bt" =>
        style = { ..style, border: { ..style.border, top: parse_lp(v), }, }
      "br" =>
        style = { ..style, border: { ..style.border, right: parse_lp(v), }, }
      "bb" =>
        style = { ..style, border: { ..style.border, bottom: parse_lp(v), }, }
      "bl" =>
        style = { ..style, border: { ..style.border, left: parse_lp(v), }, }
      "cg" =>
        style = {
          ..style,
          gap: { width: parse_lp(v), height: style.gap.height, },
        }
      "rg" =>
        style = {
          ..style,
          gap: { width: style.gap.width, height: parse_lp(v), },
        }
      "ar" => style = { ..style, aspect_ratio: Some(parse_test_double(v)), }
      "ai" => style = { ..style, align_items: parse_align_items(v), }
      "as" => style = { ..style, align_self: Some(parse_align_items(v)), }
      "ji" => style = { ..style, justify_items: parse_align_items(v), }
      "js" => style = { ..style, justify_self: Some(parse_align_items(v)), }
      "ac" => style = { ..style, align_content: parse_align_content(v), }
      "jc" => style = { ..style, justify_content: parse_align_content(v), }
      "ta" =>
        style = {
          ..style,
          text_align: match v {
            "l" => LegacyLeft
            "r" => LegacyRight
            "c" => LegacyCenter
            _ => Auto
          },
        }
      "fd" =>
        style = {
          ..style,
          flex_direction: match v {
            "c" => Column
            "rr" => RowReverse
            "cr" => ColumnReverse
            _ => Row
          },
        }
      "fw" =>
        style = {
          ..style,
          flex_wrap: match v {
            "w" => Wrap
            "wr" => WrapReverse
            "b" => Balance
            "br" => BalanceReverse
            _ => NoWrap
          },
        }
      "flc" => style = { ..style, flex_line_count: parse_test_int(v), }
      "fg" => style = { ..style, flex_grow: parse_test_double(v), }
      "fs" => style = { ..style, flex_shrink: parse_test_double(v), }
      "fb" => style = { ..style, flex_basis: parse_dim(v), }
      "gaf" =>
        style = {
          ..style,
          grid_auto_flow: match v {
            "c" => Column
            "rd" => RowDense
            "cd" => ColumnDense
            _ => Row
          },
        }
      "gar" => style = { ..style, grid_auto_rows: parse_grid_auto_tracks(v), }
      "gac" =>
        style = { ..style, grid_auto_columns: parse_grid_auto_tracks(v), }
      "gtr" => {
        let (tracks, names) = parse_grid_template(v)
        style = {
          ..style,
          grid_template_rows: tracks,
          grid_template_row_names: names,
        }
      }
      "gtc" => {
        let (tracks, names) = parse_grid_template(v)
        style = {
          ..style,
          grid_template_columns: tracks,
          grid_template_column_names: names,
        }
      }
      "grs" =>
        style = {
          ..style,
          grid_row: { start: parse_grid_placement(v), end: style.grid_row.end, },
        }
      "gre" =>
        style = {
          ..style,
          grid_row: {
            start: style.grid_row.start,
            end: parse_grid_placement(v),
          },
        }
      "gcs" =>
        style = {
          ..style,
          grid_column: {
            start: parse_grid_placement(v),
            end: style.grid_column.end,
          },
        }
      "gce" =>
        style = {
          ..style,
          grid_column: {
            start: style.grid_column.start,
            end: parse_grid_placement(v),
          },
        }
      "wm" => is_vertical = v == "v"
      "tx" => {
        let parts = split_char(v, '.')
        let lens : Array[Int32] = []
        for pi = 0; pi < parts.length(); pi = pi + 1 {
          lens.push(parse_test_int(parts[pi]))
        }
        text_words = Some(lens)
      }
      _ => return (style, None, Some("unknown prop key: \{k}=\{v}"))
    }
  }
  let ahem : AhemText? = match text_words {
    Some(word_lens) => Some({ word_lens, is_vertical, })
    None => None
  }
  (style, ahem, None)
}

///|
fn parse_node_rec(
  s : String,
  pos : Ref[Int32],
  tree : @taffy.TaffyTree,
  texts : Array[AhemText?],
  parse_err : Ref[String?],
) -> ExpectedNode {
  if s[pos.val] != '(' {
    parse_err.val = Some("expected '(' at \{pos.val}")
  }
  pos.val = pos.val + 1
  let props_start = pos.val
  while s[pos.val] != '#' {
    pos.val = pos.val + 1
  }
  let props_str = sub_str(s, props_start, pos.val)
  pos.val = pos.val + 1
  let exp_start = pos.val
  while s[pos.val] != '(' && s[pos.val] != ')' {
    pos.val = pos.val + 1
  }
  let exp_str = sub_str(s, exp_start, pos.val)
  let exp_parts = split_char(exp_str, ',')
  let x = parse_test_double(exp_parts[0])
  let y = parse_test_double(exp_parts[1])
  let w = parse_test_double(exp_parts[2])
  let h = parse_test_double(exp_parts[3])
  let (scroll_w, scroll_h) : (Double?, Double?) = if exp_parts.length() >= 6 {
    (
      Some(parse_test_double(exp_parts[4])),
      Some(parse_test_double(exp_parts[5])),
    )
  } else {
    (None, None)
  }

  let (style, ahem, err) = parse_props(props_str)
  if err is Some(_) && parse_err.val is None {
    parse_err.val = err
  }
  let node_id = tree.new_leaf(style)
  while texts.length() <= node_id.id {
    texts.push(None)
  }

  let children : Array[ExpectedNode] = []
  while s[pos.val] == '(' {
    let child_exp = parse_node_rec(s, pos, tree, texts, parse_err)
    tree.add_child(node_id, child_exp.node_id)
    children.push(child_exp)
  }
  if children.is_empty() {
    texts[node_id.id] = ahem
  }
  if s[pos.val] != ')' {
    parse_err.val = Some("expected ')' at \{pos.val}")
  }
  pos.val = pos.val + 1
  { node_id, x, y, w, h, scroll_w, scroll_h, children, }
}

///|
fn measure_ahem(
  ahem : AhemText,
  known_dimensions : @taffy.Size[Double?],
  available_space : @taffy.Size[@taffy.AvailableSpace],
) -> @taffy.Size[Double] {
  let h_width = 10.0
  let h_height = 10.0
  let inline_axis : @taffy.AbsoluteAxis = if ahem.is_vertical {
    Vertical
  } else {
    Horizontal
  }
  let block_axis = inline_axis.other_axis()
  let lines = ahem.word_lens
  if lines.is_empty() {
    return @taffy.Size::zero()
  }
  let mut min_line_len = 0
  let mut max_line_len = 0
  for i = 0; i < lines.length(); i = i + 1 {
    if lines[i] > min_line_len {
      min_line_len = lines[i]
    }
    max_line_len = max_line_len + lines[i]
  }
  let raw_inline = match known_dimensions.get_abs(inline_axis) {
    Some(v) => v
    None =>
      match available_space.get_abs(inline_axis) {
        MinContent => min_line_len.to_double() * h_width
        MaxContent => max_line_len.to_double() * h_width
        Definite(av) => t_min(av, max_line_len.to_double() * h_width)
      }
  }
  let inline_size = t_max(raw_inline, min_line_len.to_double() * h_width)
  let block_size = match known_dimensions.get_abs(block_axis) {
    Some(v) => v
    None => {
      let inline_line_length = (inline_size / h_width).floor().to_int()
      let mut line_count = 1
      let mut cur_len = 0
      for i = 0; i < lines.length(); i = i + 1 {
        let len = lines[i]
        if cur_len + len > inline_line_length {
          if cur_len > 0 {
            line_count = line_count + 1
          }
          cur_len = len
        } else {
          cur_len = cur_len + len
        }
      }
      line_count.to_double() * h_height
    }
  }
  if ahem.is_vertical {
    { width: block_size, height: inline_size, }
  } else {
    { width: inline_size, height: block_size, }
  }
}

///|
fn check_expected_rec(
  tree : @taffy.TaffyTree,
  exp : ExpectedNode,
  name : String,
  path : String,
) -> String? {
  let l = tree.layout(exp.node_id)
  let eps = 0.1
  if (l.location.x - exp.x).abs() >= eps ||
    (l.location.y - exp.y).abs() >= eps ||
    (l.size.width - exp.w).abs() >= eps ||
    (l.size.height - exp.h).abs() >= eps {
    return Some(
      "\{name} @ \{path}: expected (x=\{exp.x}, y=\{exp.y}, w=\{exp.w}, h=\{exp.h}), got (x=\{l.location.x}, y=\{l.location.y}, w=\{l.size.width}, h=\{l.size.height})",
    )
  }
  match (exp.scroll_w, exp.scroll_h) {
    (Some(esw), Some(esh)) => {
      let asw = l.scroll_width()
      let ash = l.scroll_height()
      if (asw - esw).abs() >= eps || (ash - esh).abs() >= eps {
        return Some(
          "\{name} @ \{path}: expected scroll=(\{esw}, \{esh}), got scroll=(\{asw}, \{ash})",
        )
      }
    }
    _ => ()
  }
  for i = 0; i < exp.children.length(); i = i + 1 {
    match check_expected_rec(tree, exp.children[i], name, "\{path}/\{i}") {
      Some(err) => return Some(err)
      None => ()
    }
  }
  None
}

///|
fn run_gentest_fixture(name : String, spec : String) -> String? {
  let mut p1 = 0
  while spec[p1] != '|' {
    p1 = p1 + 1
  }
  let mut p2 = p1 + 1
  while spec[p2] != '|' {
    p2 = p2 + 1
  }
  let use_rounding = sub_str(spec, 0, p1) == "1"
  let vp_parts = split_char(sub_str(spec, p1 + 1, p2), ',')
  let avail : @taffy.Size[@taffy.AvailableSpace] = {
    width: parse_avail(vp_parts[0]),
    height: parse_avail(vp_parts[1]),
  }

  let tree = @taffy.TaffyTree::new()
  if use_rounding {
    tree.enable_rounding()
  } else {
    tree.disable_rounding()
  }
  let texts : Array[AhemText?] = []
  let pos : Ref[Int32] = { val: p2 + 1, }
  let parse_err : Ref[String?] = { val: None, }
  let expected = parse_node_rec(spec, pos, tree, texts, parse_err)
  match parse_err.val {
    Some(e) => return Some("\{name}: parse error: \{e}")
    None => ()
  }
  if pos.val != spec.length() {
    return Some(
      "\{name}: trailing unparsed input at \{pos.val}/\{spec.length()}",
    )
  }

  tree.compute_layout_with_leaf_layout(expected.node_id, avail, fn(
    inputs,
    node_id,
    style,
  ) {
    let ahem = if node_id.id < texts.length() {
      texts[node_id.id]
    } else {
      None
    }
    let is_horizontal_text = match ahem {
      Some(a) => !a.is_vertical
      None => false
    }
    let output = @taffy.compute_leaf_layout(inputs, style, fn(known, av) {
      match (known.width, known.height) {
        (Some(w), Some(h)) => { width: w, height: h, }
        _ =>
          match ahem {
            None =>
              {
                width: known.width.unwrap_or(0.0),
                height: known.height.unwrap_or(0.0),
              }
            Some(a) => {
              let measured = measure_ahem(a, known, av)
              {
                width: known.width.unwrap_or(measured.width),
                height: known.height.unwrap_or(measured.height),
              }
            }
          }
      }
    })
    if is_horizontal_text {
      let pw = inputs.parent_size.width
      let pad_top = style.padding.top.resolve_or_zero(pw)
      let pad_bot = style.padding.bottom.resolve_or_zero(pw)
      let bdr_top = style.border.top.resolve_or_zero(pw)
      let bdr_bot = style.border.bottom.resolve_or_zero(pw)
      let first = pad_top + bdr_top + 8.0
      let last = output.size.height - pad_bot - bdr_bot - 2.0
      output.baselines = { first: Some(first), last: Some(t_max(last, first)), }
    }
    output
  })

  check_expected_rec(tree, expected, name, "root")
}

///|
fn run_gentest_suite(fixtures : Array[(String, String)]) -> Unit raise {
  let failures : Array[String] = []
  for i = 0; i < fixtures.length(); i = i + 1 {
    let (name, spec) = fixtures[i]
    match run_gentest_fixture(name, spec) {
      Some(err) => failures.push(err)
      None => ()
    }
  }
  if !failures.is_empty() {
    let buf = StringBuilder()
    buf.write_string(
      "\{failures.length()}/\{fixtures.length()} gentest fixtures failed:\n",
    )
    let limit = if failures.length() < 30 { failures.length() } else { 30 }
    for i = 0; i < limit; i = i + 1 {
      buf.write_string("  ")
      buf.write_string(failures[i])
      buf.write_string("\n")
    }
    fail(buf.to_string())
  }
}
