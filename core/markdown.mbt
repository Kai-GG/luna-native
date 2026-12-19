///|
/// A piece of inline Markdown (see `parse_markdown`).
#derive(Eq, Debug, Hash)
pub(all) enum MdInline {
  MdText(String)
  /// `` `code` ``
  MdCode(String)
  /// `**bold**`
  MdBold(Array[MdInline])
  /// `*italic*` / `_italic_`
  MdItalic(Array[MdInline])
  /// `~~strikethrough~~`
  MdStrike(Array[MdInline])
  /// `[label](url)` (and a bare `https://...` address)
  MdLink(Array[MdInline], String)
  /// A hard line break (two trailing spaces or a backslash before a newline).
  MdBreak
}

///|
/// The alignment of a Markdown table column (`:---`, `:---:`, `---:`).
#derive(Eq, Debug, Hash)
pub(all) enum MdAlign {
  MdAlignDefault
  MdAlignLeft
  MdAlignCenter
  MdAlignRight
}

///|
/// A block of Markdown (see `parse_markdown`).
#derive(Eq, Debug, Hash)
pub(all) enum MdBlock {
  /// `# ...` to `###### ...`: the level (1..6) and the text.
  MdHeading(Int32, Array[MdInline])
  MdParagraph(Array[MdInline])
  /// A fenced code block: the language (may be empty), the code and whether
  /// the closing fence was seen (a block that is still streaming is not
  /// closed).
  MdCodeBlock(String, String, Bool)
  MdQuote(Array[MdBlock])
  /// A list: ordered or not, the number of the first item and the items (each
  /// a list of blocks, so items can hold paragraphs and nested lists).
  MdList(Bool, Int32, Array[Array[MdBlock]])
  MdRule
  /// A table: the alignment of each column, the header cells and the rows.
  MdTable(Array[MdAlign], Array[Array[MdInline]], Array[Array[Array[MdInline]]])
}

///|
/// How `parse_markdown` reads its input.
///
/// - `streaming`: the text is still arriving. An emphasis, code span or link
///   that is not closed yet at the end of the text is shown as if it were
///   (`**bol` is bold `bol`, `[label](ur` is the plain `label`) instead of
///   flashing its markers, and nothing is dropped.
/// - `breaks`: a single newline inside a paragraph is a line break
///   (otherwise it is a space; two trailing spaces or a backslash always
///   break).
pub(all) struct MdOptions {
  streaming : Bool
  breaks : Bool
}

///|
pub fn MdOptions::new(
  streaming~ : Bool = false,
  breaks~ : Bool = false,
) -> MdOptions {
  { streaming, breaks, }
}

// ---------------------------------------------------------------- chars

///|
fn md_is_digit(c : Char) -> Bool {
  let v = c.to_int()
  v >= 48 && v <= 57
}

///|
fn md_is_alnum(c : Char) -> Bool {
  let v = c.to_int()
  (v >= 48 && v <= 57) ||
  (v >= 65 && v <= 90) ||
  (v >= 97 && v <= 122) ||
  v > 127
}

///|
fn md_is_space(c : Char) -> Bool {
  c == ' ' || c == '\t' || c == '\n' || c == '\r' || c == '\u{a0}'
}

///|
fn md_is_punct(c : Char) -> Bool {
  let v = c.to_int()
  (v >= 33 && v <= 47) ||
  (v >= 58 && v <= 64) ||
  (v >= 91 && v <= 96) ||
  (v >= 123 && v <= 126)
}

///|
fn md_string(cs : Array[Char], from : Int32, to : Int32) -> String {
  let sb = StringBuilder()
  let mut i = if from < 0 { 0 } else { from }
  let stop = if to > cs.length() { cs.length() } else { to }
  while i < stop {
    sb.write_char(cs[i])
    i += 1
  }
  sb.to_string()
}

///|
fn md_trim(s : String) -> String {
  let cs = s.to_array()
  let mut a = 0
  let mut b = cs.length()
  while a < b && md_is_space(cs[a]) {
    a += 1
  }
  while b > a && md_is_space(cs[b - 1]) {
    b -= 1
  }
  md_string(cs, a, b)
}

///|
fn md_indent(line : String) -> Int32 {
  let mut n = 0
  for c in line {
    if c == ' ' {
      n += 1
    } else {
      break
    }
  }
  n
}

///|
fn md_blank(line : String) -> Bool {
  for c in line {
    if !md_is_space(c) {
      return false
    }
  }
  true
}

///|
/// `line` without its first `n` characters.
fn md_drop(line : String, n : Int32) -> String {
  let cs = line.to_array()
  md_string(cs, n, cs.length())
}

///|
/// Split into lines (CR LF and CR end a line) with leading tabs expanded to
/// four spaces.
fn md_split_lines(text : String) -> Array[String] {
  let lines : Array[String] = []
  let sb = StringBuilder()
  let mut lead = true
  let cs = text.to_array()
  let mut i = 0
  while i < cs.length() {
    let c = cs[i]
    if c == '\r' {
      lines.push(sb.to_string())
      sb.reset()
      lead = true
      if i + 1 < cs.length() && cs[i + 1] == '\n' {
        i += 1
      }
    } else if c == '\n' {
      lines.push(sb.to_string())
      sb.reset()
      lead = true
    } else if c == '\t' && lead {
      sb.write_string("    ")
    } else {
      if c != ' ' {
        lead = false
      }
      sb.write_char(c)
    }
    i += 1
  }
  lines.push(sb.to_string())
  lines
}

// ---------------------------------------------------------------- inline

///|
priv struct InlineCtx {
  cs : Array[Char]
  auto_close : Bool
  breaks : Bool
  /// Work left for matching emphasis (a bound so that pathological input
  /// degrades to literal markers instead of taking quadratic time).
  fuel : Ref[Int32]
}

///|
/// The end of the code span that opens with `run` backticks at `at`, or `-1`.
fn md_code_end(cs : Array[Char], at : Int32, run : Int32, to : Int32) -> Int32 {
  let mut j = at + run
  while j < to {
    if cs[j] == '`' {
      let mut r = 0
      while j + r < to && cs[j + r] == '`' {
        r += 1
      }
      if r == run {
        return j
      }
      j += r
    } else {
      j += 1
    }
  }
  -1
}

///|
fn md_run_len(cs : Array[Char], at : Int32, to : Int32, ch : Char) -> Int32 {
  let mut r = 0
  while at + r < to && cs[at + r] == ch {
    r += 1
  }
  r
}

///|
/// Whether the run of `ch` at `at` (of `len` characters, inside `[lo, to)`)
/// can open emphasis: followed by something that is not a space, and for `_`
/// not in the middle of a word.
fn md_can_open(
  cs : Array[Char],
  lo : Int32,
  at : Int32,
  len : Int32,
  to : Int32,
  ch : Char,
) -> Bool {
  if at + len >= to || md_is_space(cs[at + len]) {
    return false
  }
  if ch == '_' && at > lo && md_is_alnum(cs[at - 1]) {
    return false
  }
  true
}

///|
fn md_can_close(
  cs : Array[Char],
  lo : Int32,
  at : Int32,
  len : Int32,
  to : Int32,
  ch : Char,
) -> Bool {
  if at <= lo || md_is_space(cs[at - 1]) {
    return false
  }
  if ch == '_' && at + len < to && md_is_alnum(cs[at + len]) {
    return false
  }
  true
}

///|
/// The index of the run of `ch` that closes the `d`-character emphasis whose
/// content starts at `from` (the first `d` characters of the closing run), or
/// `-1`. Nested emphasis, code spans and escapes are skipped.
fn md_find_closer(
  fuel : Ref[Int32],
  cs : Array[Char],
  lo : Int32,
  from : Int32,
  to : Int32,
  ch : Char,
  d : Int32,
  depth : Int32,
) -> Int32 {
  let mut k = from
  while k < to {
    fuel.val = fuel.val - 1
    if fuel.val <= 0 {
      return -1
    }
    let c = cs[k]
    if c == '\\' && k + 1 < to {
      k += 2
    } else if c == '`' {
      let r = md_run_len(cs, k, to, '`')
      let e = md_code_end(cs, k, r, to)
      k = if e < 0 { k + r } else { e + r }
    } else if c == ch {
      let r = md_run_len(cs, k, to, ch)
      if r >= d && k > from && md_can_close(cs, lo, k, r, to, ch) {
        return k
      }
      if md_can_open(cs, lo, k, r, to, ch) && depth < 6 {
        // a nested emphasis: skip over it (r = 1, 2; longer runs count as 2)
        let inner = if r >= 2 { 2 } else { 1 }
        let e = md_find_closer(fuel, cs, lo, k + r, to, ch, inner, depth + 1)
        if e >= 0 {
          k = e + inner
          continue
        }
      }
      k += r
    } else {
      k += 1
    }
  }
  -1
}

///|
/// The `]` that closes the `[` at `at`, or `-1`.
fn md_find_bracket(cs : Array[Char], at : Int32, to : Int32) -> Int32 {
  let mut depth = 0
  let mut k = at
  while k < to {
    let c = cs[k]
    if c == '\\' {
      k += 2
      continue
    }
    if c == '`' {
      let r = md_run_len(cs, k, to, '`')
      let e = md_code_end(cs, k, r, to)
      k = if e < 0 { k + r } else { e + r }
      continue
    }
    if c == '[' {
      depth += 1
    } else if c == ']' {
      depth -= 1
      if depth == 0 {
        return k
      }
    }
    k += 1
  }
  -1
}

///|
/// The `)` that closes the `(` at `at`, or `-1`.
fn md_find_paren(cs : Array[Char], at : Int32, to : Int32) -> Int32 {
  let mut depth = 0
  let mut k = at
  while k < to {
    let c = cs[k]
    if c == '\\' {
      k += 2
      continue
    }
    if c == '(' {
      depth += 1
    } else if c == ')' {
      depth -= 1
      if depth == 0 {
        return k
      }
    } else if c == '\n' {
      return -1
    }
    k += 1
  }
  -1
}

///|
fn md_starts_with_at(
  cs : Array[Char],
  at : Int32,
  to : Int32,
  word : String,
) -> Bool {
  let w = word.to_array()
  if at + w.length() > to {
    return false
  }
  for j in 0..<w.length() {
    if cs[at + j] != w[j] {
      return false
    }
  }
  true
}

///|
fn md_flush(out : Array[MdInline], buf : StringBuilder) -> Unit {
  let t = buf.to_string()
  if t != "" {
    out.push(MdText(t))
    buf.reset()
  }
}

///|
fn md_inline_range(
  ctx : InlineCtx,
  lo : Int32,
  to : Int32,
  allow_link : Bool,
  depth : Int32,
) -> Array[MdInline] {
  let cs = ctx.cs
  let out : Array[MdInline] = []
  let buf = StringBuilder()
  let mut i = lo
  while i < to {
    let c = cs[i]
    if c == '\\' && i + 1 < to && md_is_punct(cs[i + 1]) {
      buf.write_char(cs[i + 1])
      i += 2
      continue
    }
    if c == '\\' && i + 1 < to && cs[i + 1] == '\n' {
      md_flush(out, buf)
      out.push(MdBreak)
      i += 2
      continue
    }
    if c == '\n' {
      // trailing spaces before the newline: two or more make a hard break
      let text = buf.to_string()
      let cs2 = text.to_array()
      let mut sp = 0
      while sp < cs2.length() && cs2[cs2.length() - 1 - sp] == ' ' {
        sp += 1
      }
      buf.reset()
      buf.write_string(md_string(cs2, 0, cs2.length() - sp))
      if sp >= 2 || ctx.breaks {
        md_flush(out, buf)
        out.push(MdBreak)
      } else {
        buf.write_char(' ')
      }
      i += 1
      // leading spaces of the next line are not part of the text
      while i < to && cs[i] == ' ' {
        i += 1
      }
      continue
    }
    if c == '`' {
      let r = md_run_len(cs, i, to, '`')
      let e = md_code_end(cs, i, r, to)
      if e >= 0 {
        md_flush(out, buf)
        let mut code = md_string(cs, i + r, e).replace_all(old="\n", new=" ")
        let cc = code.to_array()
        if cc.length() >= 2 &&
          cc[0] == ' ' &&
          cc[cc.length() - 1] == ' ' &&
          !md_blank(code) {
          code = md_string(cc, 1, cc.length() - 1)
        }
        out.push(MdCode(code))
        i = e + r
      } else if ctx.auto_close && i + r < to {
        // a code span that is still being typed
        md_flush(out, buf)
        out.push(
          MdCode(md_string(cs, i + r, to).replace_all(old="\n", new=" ")),
        )
        i = to
      } else {
        for _ in 0..<r {
          buf.write_char('`')
        }
        i += r
      }
      continue
    }
    if (c == '[' || (c == '!' && i + 1 < to && cs[i + 1] == '[')) &&
      allow_link &&
      depth < 6 {
      let image = c == '!'
      let open = if image { i + 1 } else { i }
      let close = md_find_bracket(cs, open, to)
      if close >= 0 && close + 1 < to && cs[close + 1] == '(' {
        let pe = md_find_paren(cs, close + 1, to)
        if pe >= 0 {
          md_flush(out, buf)
          // the url is the first word of the parentheses (a title follows it)
          let raw = md_trim(md_string(cs, close + 2, pe))
          let rc = raw.to_array()
          let mut u = 0
          while u < rc.length() && !md_is_space(rc[u]) {
            u += 1
          }
          let mut url = md_string(rc, 0, u)
          if url.has_prefix("<") && url.has_suffix(">") && url.length() >= 2 {
            let uc = url.to_array()
            url = md_string(uc, 1, uc.length() - 1)
          }
          let label = md_inline_range(ctx, open + 1, close, false, depth + 1)
          if image {
            match label.get(0) {
              Some(MdText(first)) => label[0] = MdText("\u{1f5bc} " + first)
              _ => label.insert(0, MdText("\u{1f5bc} "))
            }
          }
          out.push(MdLink(label, url))
          i = pe + 1
          continue
        } else if ctx.auto_close {
          // `[label](ur`: the url is still arriving; show the label only
          md_flush(out, buf)
          for n in md_inline_range(ctx, open + 1, close, false, depth + 1) {
            out.push(n)
          }
          i = to
          continue
        }
      }
      buf.write_char(c)
      i += 1
      continue
    }
    if allow_link &&
      c == 'h' &&
      (i == lo || !md_is_alnum(cs[i - 1])) &&
      (
        md_starts_with_at(cs, i, to, "https://") ||
        md_starts_with_at(cs, i, to, "http://")
      ) {
      let mut e = i
      while e < to && !md_is_space(cs[e]) && cs[e] != '<' && cs[e] != '>' {
        e += 1
      }
      // trailing punctuation belongs to the sentence
      while e > i + 8 &&
            (
              cs[e - 1] == '.' ||
              cs[e - 1] == ',' ||
              cs[e - 1] == ';' ||
              cs[e - 1] == ':' ||
              cs[e - 1] == '!' ||
              cs[e - 1] == '?' ||
              cs[e - 1] == ')' ||
              cs[e - 1] == '"' ||
              cs[e - 1] == '\'' ||
              cs[e - 1] == '*' ||
              cs[e - 1] == '_' ||
              cs[e - 1] == '~'
            ) {
        e -= 1
      }
      if e > i + 8 {
        md_flush(out, buf)
        let url = md_string(cs, i, e)
        out.push(MdLink([MdText(url)], url))
        i = e
        continue
      }
    }
    if (c == '*' || c == '_' || c == '~') && depth < 6 {
      let r = md_run_len(cs, i, to, c)
      if ctx.auto_close && i + r >= to && (c != '~' || r >= 2) && r <= 3 {
        // a marker that ends the text while it is still arriving: wait for
        // what it applies to instead of showing it
        i = to
        continue
      }
      let usable = if c == '~' { r >= 2 } else { true }
      if usable && md_can_open(cs, lo, i, r, to, c) {
        // the widest delimiter we can match here: *** (bold italic), ** or *
        let want = if c == '~' { 2 } else if r >= 3 { 3 } else { r }
        let mut d = want
        let mut matched = false
        while d >= 1 && !matched {
          if c == '~' && d != 2 {
            break
          }
          let k = if d == 3 {
            // `***x***`: the closing run must hold all three
            let mut found = -1
            let mut probe = i + 3
            while found < 0 {
              let e = md_find_closer(
                ctx.fuel,
                cs,
                lo,
                probe,
                to,
                c,
                1,
                depth + 1,
              )
              if e < 0 {
                break
              }
              if md_run_len(cs, e, to, c) >= 3 {
                found = e
              } else {
                probe = e + 1
              }
            }
            found
          } else {
            md_find_closer(ctx.fuel, cs, lo, i + d, to, c, d, depth + 1)
          }
          if k >= 0 && k > i + d {
            md_flush(out, buf)
            let inner = md_inline_range(ctx, i + d, k, allow_link, depth + 1)
            let node = match (c, d) {
              ('~', _) => MdStrike(inner)
              (_, 1) => MdItalic(inner)
              (_, 2) => MdBold(inner)
              _ => MdBold([MdItalic(inner)])
            }
            out.push(node)
            i = k + d
            matched = true
          } else {
            d -= 1
          }
        }
        if matched {
          continue
        }
        if ctx.auto_close && i + r < to && !md_blank(md_string(cs, i + r, to)) {
          // emphasis that is still being typed: show it closed
          let d = if c == '~' { 2 } else if r >= 2 { 2 } else { 1 }
          md_flush(out, buf)
          let inner = md_inline_range(ctx, i + d, to, allow_link, depth + 1)
          out.push(
            match (c, d) {
              ('~', _) => MdStrike(inner)
              (_, 1) => MdItalic(inner)
              _ => MdBold(inner)
            },
          )
          i = to
          continue
        }
        if ctx.auto_close && i + r >= to {
          // a dangling marker at the very end: wait for what it applies to
          i = to
          continue
        }
      }
      for _ in 0..<r {
        buf.write_char(c)
      }
      i += r
      continue
    }
    buf.write_char(c)
    i += 1
  }
  md_flush(out, buf)
  out
}

///|
/// Parse the inline Markdown of `text` (the content of a paragraph, heading,
/// list item or table cell).
pub fn parse_markdown_inline(
  text : String,
  options~ : MdOptions = MdOptions::new(),
) -> Array[MdInline] {
  let cs = text.to_array()
  md_inline_range(
    {
      cs,
      auto_close: options.streaming,
      breaks: options.breaks,
      fuel: Ref(64 * cs.length() + 1000),
    },
    0,
    cs.length(),
    true,
    0,
  )
}

///|
fn md_inline_of(
  text : String,
  opts : MdOptions,
  at_end : Bool,
) -> Array[MdInline] {
  let cs = text.to_array()
  md_inline_range(
    {
      cs,
      auto_close: opts.streaming && at_end,
      breaks: opts.breaks,
      fuel: Ref(64 * cs.length() + 1000),
    },
    0,
    cs.length(),
    true,
    0,
  )
}

// ---------------------------------------------------------------- blocks

///|
/// A code fence opener: the fence character, its length and the info string.
fn md_fence(line : String) -> (Char, Int32, String)? {
  let ind = md_indent(line)
  if ind > 3 {
    return None
  }
  let cs = line.to_array()
  if ind >= cs.length() {
    return None
  }
  let ch = cs[ind]
  if ch != '`' && ch != '~' {
    return None
  }
  let r = md_run_len(cs, ind, cs.length(), ch)
  if r < 3 {
    return None
  }
  let info = md_trim(md_string(cs, ind + r, cs.length()))
  if ch == '`' && info.contains("`") {
    return None
  }
  Some((ch, r, info))
}

///|
fn md_closes_fence(line : String, ch : Char, len : Int32) -> Bool {
  let ind = md_indent(line)
  if ind > 3 {
    return false
  }
  let cs = line.to_array()
  let r = md_run_len(cs, ind, cs.length(), ch)
  r >= len && md_blank(md_string(cs, ind + r, cs.length()))
}

///|
fn md_heading(line : String) -> (Int32, String)? {
  let ind = md_indent(line)
  if ind > 3 {
    return None
  }
  let cs = line.to_array()
  let r = md_run_len(cs, ind, cs.length(), '#')
  if r < 1 || r > 6 {
    return None
  }
  if ind + r < cs.length() && !md_is_space(cs[ind + r]) {
    return None
  }
  let mut body = md_trim(md_string(cs, ind + r, cs.length()))
  // an optional closing run of #
  let bc = body.to_array()
  let mut e = bc.length()
  while e > 0 && bc[e - 1] == '#' {
    e -= 1
  }
  if e < bc.length() && (e == 0 || md_is_space(bc[e - 1])) {
    body = md_trim(md_string(bc, 0, e))
  }
  Some((r, body))
}

///|
fn md_is_rule(line : String) -> Bool {
  if md_indent(line) > 3 {
    return false
  }
  let mut mark = ' '
  let mut n = 0
  for c in line {
    if c == ' ' {
      continue
    }
    if c != '-' && c != '*' && c != '_' {
      return false
    }
    if mark == ' ' {
      mark = c
    } else if mark != c {
      return false
    }
    n += 1
  }
  n >= 3
}

///|
fn md_quote_rest(line : String) -> String? {
  let ind = md_indent(line)
  if ind > 3 {
    return None
  }
  let cs = line.to_array()
  if ind < cs.length() && cs[ind] == '>' {
    let from = if ind + 1 < cs.length() && cs[ind + 1] == ' ' {
      ind + 2
    } else {
      ind + 1
    }
    Some(md_string(cs, from, cs.length()))
  } else {
    None
  }
}

///|
priv struct ListMarker {
  indent : Int32
  ordered : Bool
  number : Int32
  /// The column where the item's content starts.
  content : Int32
  /// Whether the marker is followed by text on its line.
  has_text : Bool
}

///|
fn md_list_marker(line : String) -> ListMarker? {
  if md_is_rule(line) {
    return None
  }
  let cs = line.to_array()
  let ind = md_indent(line)
  if ind >= cs.length() {
    return None
  }
  let mut p = ind
  let mut ordered = false
  let mut number = 0
  let c = cs[p]
  if c == '-' || c == '*' || c == '+' {
    p += 1
  } else if md_is_digit(c) {
    let mut d = 0
    while p < cs.length() && md_is_digit(cs[p]) && d < 9 {
      number = number * 10 + (cs[p].to_int() - 48)
      p += 1
      d += 1
    }
    if p < cs.length() && (cs[p] == '.' || cs[p] == ')') {
      ordered = true
      p += 1
    } else {
      return None
    }
  } else {
    return None
  }
  // the marker must be followed by a space (or end the line)
  if p < cs.length() && cs[p] != ' ' {
    return None
  }
  let mut sp = 0
  while p + sp < cs.length() && cs[p + sp] == ' ' {
    sp += 1
  }
  let has_text = p + sp < cs.length()
  let gap = if !has_text || sp > 4 { 1 } else { sp }
  Some({ indent: ind, ordered, number, content: p + gap, has_text, })
}

///|
fn md_table_cells(line : String) -> Array[String] {
  let cs = line.to_array()
  let cells : Array[String] = []
  let sb = StringBuilder()
  let mut i = 0
  // a leading pipe starts no cell
  while i < cs.length() && cs[i] == ' ' {
    i += 1
  }
  if i < cs.length() && cs[i] == '|' {
    i += 1
  }
  let mut any = false
  while i < cs.length() {
    let c = cs[i]
    if c == '\\' && i + 1 < cs.length() && cs[i + 1] == '|' {
      sb.write_char('|')
      i += 2
      continue
    }
    if c == '|' {
      cells.push(md_trim(sb.to_string()))
      sb.reset()
      any = false
    } else {
      sb.write_char(c)
      if !md_is_space(c) {
        any = true
      }
    }
    i += 1
  }
  // text after the last pipe is a cell; nothing (or spaces) is not
  if any {
    cells.push(md_trim(sb.to_string()))
  }
  cells
}

///|
fn md_delimiter_row(line : String) -> Array[MdAlign]? {
  if !line.contains("-") {
    return None
  }
  let cells = md_table_cells(line)
  if cells.length() == 0 {
    return None
  }
  let aligns : Array[MdAlign] = []
  for cell in cells {
    let cs = cell.to_array()
    let mut a = 0
    let mut b = cs.length()
    let left = a < b && cs[a] == ':'
    if left {
      a += 1
    }
    let right = b > a && cs[b - 1] == ':'
    if right {
      b -= 1
    }
    if b <= a {
      return None
    }
    for j in a..<b {
      if cs[j] != '-' {
        return None
      }
    }
    aligns.push(
      if left && right {
        MdAlignCenter
      } else if left {
        MdAlignLeft
      } else if right {
        MdAlignRight
      } else {
        MdAlignDefault
      },
    )
  }
  Some(aligns)
}

///|
/// Whether `line` starts a block that ends a paragraph.
fn md_interrupts(line : String) -> Bool {
  if md_blank(line) {
    return true
  }
  if md_fence(line) is Some(_) ||
    md_heading(line) is Some(_) ||
    md_is_rule(line) {
    return true
  }
  if md_quote_rest(line) is Some(_) {
    return true
  }
  match md_list_marker(line) {
    Some(m) => m.has_text && (!m.ordered || m.number == 1)
    None => false
  }
}

///|
fn md_parse_blocks(
  lines : Array[String],
  opts : MdOptions,
  at_end : Bool,
) -> Array[MdBlock] {
  let blocks : Array[MdBlock] = []
  let n = lines.length()
  let mut i = 0
  while i < n {
    let line = lines[i]
    if md_blank(line) {
      i += 1
      continue
    }
    // fenced code
    match md_fence(line) {
      Some((ch, len, info)) => {
        let ind = md_indent(line)
        let code : Array[String] = []
        let mut j = i + 1
        let mut closed = false
        while j < n {
          if md_closes_fence(lines[j], ch, len) {
            closed = true
            j += 1
            break
          }
          // the content loses up to the fence's own indentation
          let l = lines[j]
          let strip = if md_indent(l) < ind { md_indent(l) } else { ind }
          code.push(md_drop(l, strip))
          j += 1
        }
        let lang_cs = info.to_array()
        let mut e = 0
        while e < lang_cs.length() &&
              !md_is_space(lang_cs[e]) &&
              lang_cs[e] != '{' {
          e += 1
        }
        blocks.push(
          MdCodeBlock(md_string(lang_cs, 0, e), code.join("\n"), closed),
        )
        i = j
        continue
      }
      None => ()
    }
    match md_heading(line) {
      Some((level, body)) => {
        blocks.push(
          MdHeading(level, md_inline_of(body, opts, at_end && i == n - 1)),
        )
        i += 1
        continue
      }
      None => ()
    }
    if md_is_rule(line) {
      blocks.push(MdRule)
      i += 1
      continue
    }
    // blockquote: consecutive `>` lines (and lazy continuation lines)
    match md_quote_rest(line) {
      Some(_) => {
        let inner : Array[String] = []
        let mut j = i
        while j < n {
          match md_quote_rest(lines[j]) {
            Some(rest) => {
              inner.push(rest)
              j += 1
            }
            None =>
              if !md_blank(lines[j]) &&
                !md_interrupts(lines[j]) &&
                inner.length() > 0 &&
                !md_blank(inner[inner.length() - 1]) {
                inner.push(lines[j])
                j += 1
              } else {
                break
              }
          }
        }
        blocks.push(MdQuote(md_parse_blocks(inner, opts, at_end && j >= n)))
        i = j
        continue
      }
      None => ()
    }
    // list
    match md_list_marker(line) {
      Some(first) => {
        let items : Array[Array[MdBlock]] = []
        let mut cur = first
        let mut j = i
        let mut go = true
        while go {
          // the item: its first line and what is indented under it
          let body : Array[String] = [md_drop(lines[j], cur.content)]
          let mut k = j + 1
          while k < n {
            let l = lines[k]
            if md_blank(l) {
              // blank lines belong to the item if indented text follows
              let mut m = k
              while m < n && md_blank(lines[m]) {
                m += 1
              }
              if m < n && md_indent(lines[m]) >= cur.content {
                while k < m {
                  body.push("")
                  k += 1
                }
              } else {
                break
              }
            } else if md_indent(l) >= cur.content {
              body.push(md_drop(l, cur.content))
              k += 1
            } else if body.length() > 0 &&
              !md_blank(body[body.length() - 1]) &&
              !md_interrupts(l) &&
              md_list_marker(l) is None {
              // lazy continuation of the item's paragraph
              body.push(md_trim(l))
              k += 1
            } else {
              break
            }
          }
          let item = md_parse_blocks(body, opts, at_end && k >= n)
          md_task_marker(item)
          items.push(item)
          // another item of this list?
          let mut m = k
          while m < n && md_blank(lines[m]) {
            m += 1
          }
          go = false
          if m < n {
            match md_list_marker(lines[m]) {
              Some(next) =>
                if next.ordered == first.ordered &&
                  next.indent < cur.content &&
                  next.indent >= first.indent - 1 {
                  cur = next
                  j = m
                  go = true
                } else {
                  j = k
                }
              None => j = k
            }
          } else {
            j = k
          }
        }
        blocks.push(MdList(first.ordered, first.number, items))
        i = j
        continue
      }
      None => ()
    }
    // table: a header row followed by a delimiter row
    if line.contains("|") && i + 1 < n {
      match md_delimiter_row(lines[i + 1]) {
        Some(aligns) => {
          let head = md_table_cells(line)
          if head.length() == aligns.length() {
            let ncols = aligns.length()
            let header = head.map(fn(c) { md_inline_of(c, opts, false) })
            let rows : Array[Array[Array[MdInline]]] = []
            let mut j = i + 2
            while j < n &&
                  !md_blank(lines[j]) &&
                  lines[j].contains("|") &&
                  md_fence(lines[j]) is None &&
                  md_heading(lines[j]) is None {
              let cells = md_table_cells(lines[j])
              let last = at_end && j == n - 1
              let row : Array[Array[MdInline]] = []
              for c in 0..<ncols {
                row.push(
                  if c < cells.length() {
                    md_inline_of(
                      cells[c],
                      opts,
                      last && c == cells.length() - 1,
                    )
                  } else {
                    []
                  },
                )
              }
              rows.push(row)
              j += 1
            }
            blocks.push(MdTable(aligns, header, rows))
            i = j
            continue
          }
        }
        None => ()
      }
    }
    // paragraph
    let para : Array[String] = [md_para_line(line)]
    let mut j = i + 1
    while j < n && !md_interrupts(lines[j]) {
      // a trailing double space is kept: it is a hard break
      para.push(md_para_line(lines[j]))
      j += 1
    }
    // a trailing double space of the line before is a hard break
    let text = para.join("\n")
    blocks.push(MdParagraph(md_inline_of(text, opts, at_end && j >= n)))
    i = j
  }
  blocks
}

///|
/// A paragraph line without its indentation; two trailing spaces (a hard
/// break) are kept.
fn md_para_line(line : String) -> String {
  if line.has_suffix("  ") {
    md_trim(line) + "  "
  } else {
    md_trim(line)
  }
}

///|
/// `- [ ] todo` and `- [x] done`: the box becomes a character.
fn md_task_marker(item : Array[MdBlock]) -> Unit {
  if item.length() == 0 {
    return
  }
  match item[0] {
    MdParagraph(inl) =>
      if inl.length() > 0 {
        match inl[0] {
          MdText(t) =>
            if t.has_prefix("[ ] ") {
              inl[0] = MdText("\u{2610} " + md_drop(t, 4))
            } else if t.has_prefix("[x] ") || t.has_prefix("[X] ") {
              inl[0] = MdText("\u{2611} " + md_drop(t, 4))
            }
          _ => ()
        }
      }
    _ => ()
  }
}

///|
/// Parse Markdown into blocks, in pure MoonBit with no dependencies (the same
/// result on every target).
///
/// Supported: ATX headings (`#`..`######`); paragraphs and line breaks;
/// `**bold**`, `*italic*` / `_italic_`, `~~strikethrough~~`, `` `code` `` and
/// `[links](url)` (also bare `https://` addresses and `![images](url)`, which
/// are shown as links); fenced code blocks (```` ``` ```` or `~~~`, with a
/// language); ordered and unordered lists with nesting by indentation (and
/// `[ ]` / `[x]` task markers); `>` blockquotes (nestable); `---` / `***` /
/// `___` rules; and pipe tables with `:---:` alignment.
///
/// Parsing never fails: markers that do not make sense stay literal text, and
/// with `options.streaming` text that is cut off in the middle of a fence, an
/// emphasis, a code span or a link is shown as if it were complete. The
/// result of a prefix of a document is, apart from its last block, the result
/// of the whole.
pub fn parse_markdown(
  text : String,
  options~ : MdOptions = MdOptions::new(),
) -> Array[MdBlock] {
  md_parse_blocks(md_split_lines(text), options, true)
}
