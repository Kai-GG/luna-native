///|
/// A style property value as written in `style={{ ... }}`.
priv enum SV {
  /// Numeric literal (source text); lengths are logical pixels.
  Num(String)
  Text(String)
  /// Runtime expression (MoonBit text) and whether it needs a binding.
  Dyn(String, Bool)
  /// `pct(expr)` / `px(expr)`: runtime percent / pixel length.
  Pct(String, Bool)
  Px(String, Bool)
  /// `cond ? a : b`
  Cond(String, Bool, SV, SV)
}

///|
priv struct StyleField {
  name : String
  expr : String
  dynamic : Bool
}

///|
priv struct StyleOut {
  /// `...base` spread (a MoonBit `Style` expression).
  base : String?
  base_dynamic : Bool
  fields : Array[StyleField]
  /// Visual properties (`color`, `backgroundColor`, ...): `name` is the
  /// `@core.VisualStyle` field, `expr` its MoonBit value. They are rendered
  /// into the style's `visual` part.
  visual : Array[StyleField]
}

///|
fn StyleOut::is_dynamic(self : StyleOut) -> Bool {
  self.base_dynamic ||
  self.fields.any(fn(f) { f.dynamic }) ||
  self.visual.any(fn(f) { f.dynamic })
}

///|
/// A `VisualStyle` literal updating `base` with `fields`. The `..base` spread is
/// dropped when every field is given (the compiler warns about a spread that
/// overwrites everything).
fn visual_literal(base : String, fields : Array[StyleField]) -> String {
  let parts = fields.map(fn(f) { "\{f.name}: \{f.expr}" })
  if parts.length() == 0 {
    base
  } else if fields.length() >= 9 {
    "{ \{parts.join(", ")} }"
  } else {
    "{ ..\{base}, \{parts.join(", ")} }"
  }
}

///|
/// Only visual properties depend on runtime state (and there is no `...base`):
/// the binding can be a `bind_visual_style`, which never re-evaluates the
/// layout part of the style.
fn StyleOut::visual_only_dynamic(self : StyleOut) -> Bool {
  self.base is None &&
  !self.fields.any(fn(f) { f.dynamic }) &&
  self.visual.any(fn(f) { f.dynamic })
}

///|
/// The `@core.VisualStyle` literal with every visual property (static and
/// dynamic), the value of a `bind_visual_style` binding.
fn StyleOut::render_visual(self : StyleOut) -> String {
  visual_literal("@core.VisualStyle::new()", self.visual)
}

///|
/// The MoonBit `Style` literal; `dynamic_too` includes runtime-dependent
/// fields (for the binding), otherwise only static ones (for the skeleton).
fn StyleOut::render(self : StyleOut, dynamic_too : Bool) -> String {
  let parts : Array[String] = []
  let base = if dynamic_too || !self.base_dynamic {
    match self.base {
      Some(b) => b
      None => "@core.Style::new()"
    }
  } else {
    "@core.Style::new()"
  }
  for f in self.fields {
    if dynamic_too || !f.dynamic {
      parts.push("\{f.name}: \{f.expr}")
    }
  }
  let vfields = self.visual.filter(fn(f) { dynamic_too || !f.dynamic })
  let has_base = base != "@core.Style::new()"
  if vfields.length() > 0 && !has_base {
    parts.push("visual: \{visual_literal("@core.VisualStyle::new()", vfields)}")
  }
  let layout = if parts.length() == 0 {
    base
  } else if parts.any(fn(p) { p.contains(base_var) }) {
    // partial box / axis overrides read the base's other sides: bind it once
    "(fn(\{base_var} : @core.Style) { { ..\{base_var}, \{parts.join(", ")} } })(\{base})"
  } else {
    "{ ..\{base}, \{parts.join(", ")} }"
  }
  if vfields.length() > 0 && has_base {
    // merge into the visual part of the spread style
    "@core.Style::update_visual(\{layout}, fn(v) { \{visual_literal("v", vfields)} })"
  } else {
    layout
  }
}

///|
/// A number literal as a MoonBit `Double`.
fn double_text(s : String) -> String {
  let t = s.replace_all(old="_", new="")
  if t.contains(".") || t.contains("e") || t.contains("E") {
    t
  } else {
    t + ".0"
  }
}

///|
/// A CSS percentage number (`"50"`, `"12.5"`, `"-3"`) as the fraction literal
/// the core length helpers expect (`"0.5"`, `"0.125"`, `"-0.03"`), by shifting
/// the decimal point so the generated source stays exact and readable.
fn pct_text(s : String) -> String {
  let t = s.replace_all(old="_", new="")
  if t.contains("e") || t.contains("E") {
    return "(" + double_text(t) + " / 100.0)"
  }
  let (neg, body) = if t.has_prefix("-") {
    (true, substr(t, 1, t.length()))
  } else if t.has_prefix("+") {
    (false, substr(t, 1, t.length()))
  } else {
    (false, t)
  }
  let (ip, fp) = match body.find(".") {
    Some(i) => (substr(body, 0, i), substr(body, i + 1, body.length()))
    None => (body, "")
  }
  let digits = (ip + fp).to_array()
  // decimal point position within `digits` after dividing by 100
  let mut point = ip.length() - 2
  let sb = StringBuilder()
  while point < 0 {
    digits.insert(0, '0')
    point = point + 1
  }
  while point > digits.length() {
    digits.push('0')
  }
  let int_part : Array[Char] = digits[0:point].to_owned()
  let frac_part : Array[Char] = digits[point:].to_owned()
  while frac_part.length() > 0 && frac_part[frac_part.length() - 1] == '0' {
    ignore(frac_part.pop())
  }
  let mut lead = 0
  while lead < int_part.length() - 1 && int_part[lead] == '0' {
    lead = lead + 1
  }
  let int_trim : Array[Char] = int_part[lead:].to_owned()
  if int_trim.length() == 0 {
    sb.write_char('0')
  } else {
    for c in int_trim {
      sb.write_char(c)
    }
  }
  sb.write_char('.')
  if frac_part.length() == 0 {
    sb.write_char('0')
  } else {
    for c in frac_part {
      sb.write_char(c)
    }
  }
  let r = sb.to_string()
  if neg && r != "0.0" {
    "-" + r
  } else {
    r
  }
}

///|
fn is_number_text(s : String) -> Bool {
  let cs = s.to_array()
  if cs.length() == 0 {
    return false
  }
  let mut i = 0
  if cs[0] == '-' || cs[0] == '+' {
    i = 1
  }
  let mut digits = 0
  let mut dots = 0
  while i < cs.length() {
    if is_digit(cs[i]) {
      digits = digits + 1
    } else if cs[i] == '.' {
      dots = dots + 1
    } else {
      return false
    }
    i = i + 1
  }
  digits > 0 && dots <= 1
}

///|
fn trim_text(s : String) -> String {
  s.trim(chars=" \t\n").to_owned()
}

///|
fn split_words(s : String) -> Array[String] {
  let out : Array[String] = []
  let mut depth = 0
  let sb = StringBuilder()
  for c in s {
    if c == '(' {
      depth = depth + 1
    } else if c == ')' {
      depth = depth - 1
    }
    if (c == ' ' || c == '\t' || c == '\n') && depth == 0 {
      let w = sb.to_string()
      if w != "" {
        out.push(w)
      }
      sb.reset()
    } else {
      sb.write_char(c)
    }
  }
  let w = sb.to_string()
  if w != "" {
    out.push(w)
  }
  out
}

///|
/// Length kinds: `Dimension` (width...), `LengthPercentageAuto` (margin...),
/// `LengthPercentage` (padding...).
priv enum DimKind {
  Dim
  Lpa
  Lp
}

///|
fn dim_fn(kind : DimKind, which : String) -> String? {
  match (kind, which) {
    (Dim, "px") => Some("@core.px")
    (Dim, "pct") => Some("@core.pct")
    (Dim, "auto") => Some("@core.dim_auto()")
    (Lpa, "px") => Some("@core.lpa_px")
    (Lpa, "pct") => Some("@core.lpa_pct")
    (Lpa, "auto") => Some("@core.lpa_auto()")
    (Lp, "px") => Some("@core.lp_px")
    (Lp, "pct") => Some("@core.lp_pct")
    _ => None
  }
}

///|
/// Lower a CSS length string ("12px", "50%", "auto", "8").
fn lower_dim_text(kind : DimKind, s : String) -> String? {
  let t = trim_text(s)
  if t == "auto" {
    return dim_fn(kind, "auto")
  }
  if t == "none" {
    return match kind {
      Lpa => dim_fn(kind, "auto")
      _ => None
    }
  }
  if t.has_suffix("%") {
    let n = substr(t, 0, t.length() - 1)
    if is_number_text(n) {
      return Some(dim_fn(kind, "pct").unwrap() + "(" + pct_text(n) + ")")
    }
    return None
  }
  let n = if t.has_suffix("px") { substr(t, 0, t.length() - 2) } else { t }
  if is_number_text(n) {
    Some(dim_fn(kind, "px").unwrap() + "(" + double_text(n) + ")")
  } else {
    None
  }
}

///|
/// A single value as a length expression (`None` after reporting nothing:
/// the caller reports the error).
fn lower_dim(kind : DimKind, v : SV) -> String? {
  match v {
    Num(n) => Some(dim_fn(kind, "px").unwrap() + "(" + double_text(n) + ")")
    Text(s) => lower_dim_text(kind, s)
    Dyn(e, _) => Some(dim_fn(kind, "px").unwrap() + "(" + e + ")")
    Px(e, _) => Some(dim_fn(kind, "px").unwrap() + "(" + e + ")")
    Pct(e, _) => Some(dim_fn(kind, "pct").unwrap() + "(" + e + ")")
    Cond(c, _, a, b) =>
      match (lower_dim(kind, a), lower_dim(kind, b)) {
        (Some(x), Some(y)) => Some("if \{c} { \{x} } else { \{y} }")
        _ => None
      }
  }
}

///|
fn sv_dynamic(v : SV) -> Bool {
  match v {
    Num(_) | Text(_) => false
    Dyn(_, d) | Pct(_, d) | Px(_, d) => d
    Cond(_, d, a, b) => d || sv_dynamic(a) || sv_dynamic(b)
  }
}

///|
fn sv_literal_px(v : SV) -> String? {
  match v {
    Num(n) => Some(double_text(n))
    Text(s) => {
      let t = trim_text(s)
      let n = if t.has_suffix("px") { substr(t, 0, t.length() - 2) } else { t }
      if is_number_text(n) {
        Some(double_text(n))
      } else {
        None
      }
    }
    _ => None
  }
}

///|
/// Per-side accumulator for padding / margin / inset / border / gap.
priv struct Sides {
  kind : DimKind
  /// Omitted sides are `auto` (insets) instead of zero.
  auto_default : Bool
  exprs : Array[String]
  ranks : Array[Int32]
  px : Array[String]
  dynamic : Array[Bool]
}

///|
fn Sides::new(kind : DimKind, n : Int32, auto_default~ : Bool = false) -> Sides {
  {
    kind,
    auto_default,
    exprs: Array::make(n, ""),
    ranks: Array::make(n, -1),
    px: Array::make(n, ""),
    dynamic: Array::make(n, false),
  }
}

///|
fn Sides::set(
  self : Sides,
  i : Int32,
  rank : Int32,
  expr : String,
  px : String,
  dynamic : Bool,
) -> Unit {
  if rank >= self.ranks[i] {
    self.exprs[i] = expr
    self.ranks[i] = rank
    self.px[i] = px
    self.dynamic[i] = dynamic
  }
}

///|
fn Sides::any(self : Sides) -> Bool {
  self.ranks.any(fn(r) { r >= 0 })
}

///|
fn Sides::any_dynamic(self : Sides) -> Bool {
  self.dynamic.any(fn(d) { d })
}

///|
fn Sides::zero(self : Sides) -> String {
  if self.auto_default {
    return "@core.lpa_auto()"
  }
  match self.kind {
    Dim => "@core.px(0.0)"
    Lpa => "@core.lpa_px(0.0)"
    Lp => "@core.lp_px(0.0)"
  }
}

///|
fn Sides::get(self : Sides, i : Int32) -> String {
  if self.ranks[i] >= 0 {
    self.exprs[i]
  } else {
    self.zero()
  }
}

///|
/// The name the `...spread` style is bound to inside a generated closure, so
/// partial side / axis overrides can keep the base's other sides.
let base_var : String = "__base"

///|
/// A `Rect` (top, right, bottom, left) expression. With a `...spread` base
/// (`has_base`) the sides that were not given keep the base's values.
fn Sides::rect(
  self : Sides,
  uniform_helper : String,
  field : String,
  has_base : Bool,
) -> String {
  let all_px = self.px[0] != "" &&
    self.px[0] == self.px[1] &&
    self.px[1] == self.px[2] &&
    self.px[2] == self.px[3] &&
    !self.any_dynamic()
  if all_px && uniform_helper != "" {
    return "\{uniform_helper}(\{self.px[0]})"
  }
  if has_base && !self.ranks.all(fn(r) { r >= 0 }) {
    let parts : Array[String] = []
    for p in [("top", 0), ("right", 1), ("bottom", 2), ("left", 3)] {
      if self.ranks[p.1] >= 0 {
        parts.push("\{p.0}: \{self.exprs[p.1]}")
      }
    }
    return "{ ..(\{base_var}.\{field}), \{parts.join(", ")} }"
  }
  "{ left: \{self.get(3)}, right: \{self.get(1)}, top: \{self.get(0)}, bottom: \{self.get(2)} }"
}

///|
fn Sides::gap(self : Sides, has_base : Bool) -> String {
  // 0 = row gap (height), 1 = column gap (width)
  if self.px[0] != "" && self.px[0] == self.px[1] && !self.any_dynamic() {
    return "@core.gap_all(\{self.px[0]})"
  }
  if has_base && !self.ranks.all(fn(r) { r >= 0 }) {
    let parts : Array[String] = []
    if self.ranks[0] >= 0 {
      parts.push("height: \{self.exprs[0]}")
    }
    if self.ranks[1] >= 0 {
      parts.push("width: \{self.exprs[1]}")
    }
    return "{ ..(\{base_var}.gap), \{parts.join(", ")} }"
  }
  "{ width: \{self.get(1)}, height: \{self.get(0)} }"
}

///|
let display_kw : Array[(String, String)] = [
  ("flex", "@core.Display::Flex"),
  ("grid", "@core.Display::Grid"),
  ("block", "@core.Display::Block"),
  ("none", "@core.Display::None"),
  ("flow-root", "@core.Display::FlowRoot"),
]

///|
let flex_direction_kw : Array[(String, String)] = [
  ("row", "Some(@core.FlexDirection::Row)"),
  ("column", "Some(@core.FlexDirection::Column)"),
  ("row-reverse", "Some(@core.FlexDirection::RowReverse)"),
  ("column-reverse", "Some(@core.FlexDirection::ColumnReverse)"),
]

///|
let flex_wrap_kw : Array[(String, String)] = [
  ("nowrap", "@core.FlexWrap::NoWrap"),
  ("wrap", "@core.FlexWrap::Wrap"),
  ("wrap-reverse", "@core.FlexWrap::WrapReverse"),
]

///|
let position_kw : Array[(String, String)] = [
  ("static", "@core.Position::Static"),
  ("relative", "@core.Position::Relative"),
  ("absolute", "@core.Position::Absolute"),
  ("fixed", "@core.Position::Fixed"),
  ("sticky", "@core.Position::Sticky"),
]

///|
let box_sizing_kw : Array[(String, String)] = [
  ("border-box", "@core.BoxSizing::BorderBox"),
  ("content-box", "@core.BoxSizing::ContentBox"),
]

///|
let direction_kw : Array[(String, String)] = [
  ("ltr", "@core.Direction::Ltr"),
  ("rtl", "@core.Direction::Rtl"),
]

///|
let overflow_kw : Array[(String, String)] = [
  ("visible", "@core.Overflow::Visible"),
  ("hidden", "@core.Overflow::Hidden"),
  ("scroll", "@core.Overflow::Scroll"),
  ("auto", "@core.Overflow::Scroll"),
  ("clip", "@core.Overflow::Clip"),
]

///|
let grid_auto_flow_kw : Array[(String, String)] = [
  ("row", "@core.GridAutoFlow::Row"),
  ("column", "@core.GridAutoFlow::Column"),
  ("row dense", "@core.GridAutoFlow::RowDense"),
  ("column dense", "@core.GridAutoFlow::ColumnDense"),
  ("dense", "@core.GridAutoFlow::RowDense"),
]

///|
let content_kws : Array[(String, String)] = [
  ("flex-start", "FlexStart"),
  ("flex-end", "FlexEnd"),
  ("start", "Start"),
  ("end", "End"),
  ("center", "Center"),
  ("stretch", "Stretch"),
  ("space-between", "SpaceBetween"),
  ("space-around", "SpaceAround"),
  ("space-evenly", "SpaceEvenly"),
  ("normal", "Normal"),
]

///|
let items_kws : Array[(String, String)] = [
  ("flex-start", "FlexStart"),
  ("flex-end", "FlexEnd"),
  ("start", "Start"),
  ("end", "End"),
  ("self-start", "SelfStart"),
  ("self-end", "SelfEnd"),
  ("center", "Center"),
  ("baseline", "Baseline"),
  ("stretch", "Stretch"),
  ("normal", "Normal"),
]

///|
fn table_lookup(table : Array[(String, String)], key : String) -> String? {
  for p in table {
    if p.0 == key {
      return Some(p.1)
    }
  }
  None
}

///|
fn table_names(table : Array[(String, String)]) -> String {
  table.map(fn(p) { "\"" + p.0 + "\"" }).join(", ")
}

///|
fn content_expr(kw : String) -> String? {
  match table_lookup(content_kws, kw) {
    Some(k) => Some("@core.AlignContent::new(@core.AlignContentKeyword::\{k})")
    None => None
  }
}

///|
fn items_expr(kw : String) -> String? {
  match table_lookup(items_kws, kw) {
    Some(k) => Some("@core.AlignItems::new(@core.AlignItemsKeyword::\{k})")
    None => None
  }
}

///|
/// Parse a grid track size to a `TrackSizingFunction` expression.
fn Gen::parse_tsf(self : Gen, t : String, off : Int32) -> String? {
  if t == "auto" {
    return Some("@core.TrackSizingFunction::auto()")
  }
  if t == "min-content" {
    return Some("@core.TrackSizingFunction::min_content()")
  }
  if t == "max-content" {
    return Some("@core.TrackSizingFunction::max_content()")
  }
  if t.has_suffix("fr") {
    let n = substr(t, 0, t.length() - 2)
    if is_number_text(n) {
      return Some("@core.TrackSizingFunction::fr(\{double_text(n)})")
    }
  }
  if t.has_suffix("%") {
    let n = substr(t, 0, t.length() - 1)
    if is_number_text(n) {
      let p = "@core.MinTrackSizingFunction::Percent(\{pct_text(n)})"
      let q = "@core.MaxTrackSizingFunction::Percent(\{pct_text(n)})"
      return Some("@core.TrackSizingFunction::new(\{p}, \{q})")
    }
  }
  let n = if t.has_suffix("px") { substr(t, 0, t.length() - 2) } else { t }
  if is_number_text(n) {
    return Some("@core.TrackSizingFunction::length(\{double_text(n)})")
  }
  if t.has_prefix("minmax(") && t.has_suffix(")") {
    let inner = substr(t, 7, t.length() - 1)
    let args = split_commas(inner)
    if args.length() == 2 {
      match
        (
          self.parse_track_min(trim_text(args[0])),
          self.parse_track_max(trim_text(args[1])),
        ) {
        (Some(a), Some(b)) =>
          return Some("@core.TrackSizingFunction::new(\{a}, \{b})")
        _ => ()
      }
    }
  }
  if t.has_prefix("fit-content(") && t.has_suffix(")") {
    let inner = trim_text(substr(t, 12, t.length() - 1))
    match lower_dim_text(Lp, inner) {
      Some(e) => return Some("@core.TrackSizingFunction::fit_content(\{e})")
      None => ()
    }
  }
  ignore(off)
  None
}

///|
fn split_commas(s : String) -> Array[String] {
  let out : Array[String] = []
  let mut depth = 0
  let sb = StringBuilder()
  for c in s {
    if c == '(' {
      depth = depth + 1
    } else if c == ')' {
      depth = depth - 1
    }
    if c == ',' && depth == 0 {
      out.push(sb.to_string())
      sb.reset()
    } else {
      sb.write_char(c)
    }
  }
  out.push(sb.to_string())
  out
}

///|
fn Gen::parse_track_min(self : Gen, t : String) -> String? {
  ignore(self)
  if t == "auto" {
    return Some("@core.MinTrackSizingFunction::Auto")
  }
  if t == "min-content" {
    return Some("@core.MinTrackSizingFunction::MinContent")
  }
  if t == "max-content" {
    return Some("@core.MinTrackSizingFunction::MaxContent")
  }
  if t.has_suffix("%") {
    let n = substr(t, 0, t.length() - 1)
    if is_number_text(n) {
      return Some("@core.MinTrackSizingFunction::Percent(\{pct_text(n)})")
    }
  }
  let n = if t.has_suffix("px") { substr(t, 0, t.length() - 2) } else { t }
  if is_number_text(n) {
    return Some("@core.MinTrackSizingFunction::Length(\{double_text(n)})")
  }
  None
}

///|
fn Gen::parse_track_max(self : Gen, t : String) -> String? {
  ignore(self)
  if t == "auto" {
    return Some("@core.MaxTrackSizingFunction::Auto")
  }
  if t == "min-content" {
    return Some("@core.MaxTrackSizingFunction::MinContent")
  }
  if t == "max-content" {
    return Some("@core.MaxTrackSizingFunction::MaxContent")
  }
  if t.has_suffix("fr") {
    let n = substr(t, 0, t.length() - 2)
    if is_number_text(n) {
      return Some("@core.MaxTrackSizingFunction::Fr(\{double_text(n)})")
    }
  }
  if t.has_suffix("%") {
    let n = substr(t, 0, t.length() - 1)
    if is_number_text(n) {
      return Some("@core.MaxTrackSizingFunction::Percent(\{pct_text(n)})")
    }
  }
  let n = if t.has_suffix("px") { substr(t, 0, t.length() - 2) } else { t }
  if is_number_text(n) {
    return Some("@core.MaxTrackSizingFunction::Length(\{double_text(n)})")
  }
  None
}

///|
/// Parse a `grid-template-*` string into an `Array[GridTemplateComponent]`.
fn Gen::parse_template(self : Gen, s : String, off : Int32) -> String? {
  let comps : Array[String] = []
  for w in split_words(s) {
    if w.has_prefix("repeat(") && w.has_suffix(")") {
      let inner = substr(w, 7, w.length() - 1)
      let comma = match inner.find(",") {
        Some(i) => i
        None => -1
      }
      if comma < 0 {
        self.err(off, "invalid repeat(): expected repeat(count, tracks)")
        return None
      }
      let count = trim_text(substr(inner, 0, comma))
      let rest = substr(inner, comma + 1, inner.length())
      let count_expr = if count == "auto-fill" {
        "@core.RepetitionCount::AutoFill"
      } else if count == "auto-fit" {
        "@core.RepetitionCount::AutoFit"
      } else if is_number_text(count) {
        "@core.RepetitionCount::Count(\{count})"
      } else {
        self.err(off, "invalid repeat() count '\{count}'")
        return None
      }
      let tracks : Array[String] = []
      for tw in split_words(rest) {
        match self.parse_tsf(tw, off) {
          Some(e) => tracks.push(e)
          None => {
            self.err(off, "invalid grid track '\{tw}'")
            return None
          }
        }
      }
      comps.push("@core.track_repeat(\{count_expr}, [\{tracks.join(", ")}])")
    } else if w.has_suffix("fr") && is_number_text(substr(w, 0, w.length() - 2)) {
      comps.push("@core.track_fr(\{double_text(substr(w, 0, w.length() - 2))})")
    } else if w == "auto" {
      comps.push("@core.track_auto()")
    } else {
      let n = if w.has_suffix("px") { substr(w, 0, w.length() - 2) } else { w }
      if is_number_text(n) {
        comps.push("@core.track_px(\{double_text(n)})")
      } else if w.has_suffix("%") &&
        is_number_text(substr(w, 0, w.length() - 1)) {
        comps.push(
          "@core.track_pct(\{pct_text(substr(w, 0, w.length() - 1))})",
        )
      } else {
        match self.parse_tsf(w, off) {
          Some(e) => comps.push("@core.GridTemplateComponent::Single(\{e})")
          None => {
            self.err(off, "invalid grid track '\{w}'")
            return None
          }
        }
      }
    }
  }
  Some("[\{comps.join(", ")}]")
}

///|
fn Gen::parse_auto_tracks(self : Gen, s : String, off : Int32) -> String? {
  let tracks : Array[String] = []
  for w in split_words(s) {
    match self.parse_tsf(w, off) {
      Some(e) => tracks.push(e)
      None => {
        self.err(off, "invalid grid track '\{w}'")
        return None
      }
    }
  }
  Some("[\{tracks.join(", ")}]")
}

///|
fn Gen::parse_placement(self : Gen, s : String, off : Int32) -> String? {
  let t = trim_text(s)
  if t == "auto" {
    return Some("@core.GridPlacement::Auto")
  }
  if t.has_prefix("span ") {
    let n = trim_text(substr(t, 5, t.length()))
    if is_number_text(n) {
      return Some("@core.GridPlacement::Span(\{n})")
    }
  }
  if is_number_text(t) {
    return Some("@core.GridPlacement::Line(\{t})")
  }
  self.err(
    off,
    "invalid grid line '\{t}': expected a number, 'span N' or 'auto'",
  )
  None
}

///|
fn Gen::lower_line(self : Gen, v : SV, off : Int32) -> String? {
  match v {
    Num(n) =>
      Some(
        "{ start: @core.GridPlacement::Line(\{n}), end: @core.GridPlacement::Auto }",
      )
    Text(s) => {
      let parts = split_top_slash(s)
      if parts.length() == 1 {
        match self.parse_placement(parts[0], off) {
          Some(a) => Some("{ start: \{a}, end: @core.GridPlacement::Auto }")
          None => None
        }
      } else if parts.length() == 2 {
        match
          (
            self.parse_placement(parts[0], off),
            self.parse_placement(parts[1], off),
          ) {
          (Some(a), Some(b)) => Some("{ start: \{a}, end: \{b} }")
          _ => None
        }
      } else {
        self.err(off, "invalid grid line '\{s}': expected 'start / end'")
        None
      }
    }
    Cond(c, _, a, b) =>
      match (self.lower_line(a, off), self.lower_line(b, off)) {
        (Some(x), Some(y)) => Some("if \{c} { \{x} } else { \{y} }")
        _ => None
      }
    _ => {
      self.err(
        off, "grid placement must be a number or a string such as \"1 / 3\" or \"span 2\"",
      )
      None
    }
  }
}

///|
fn split_top_slash(s : String) -> Array[String] {
  s.split("/").map(fn(p) { trim_text(p.to_owned()) }).collect()
}

///|
/// Parse `{ ... }` style entries into values.
fn Gen::sv_of(self : Gen, seg : ArrayView[TT], off : Int32) -> SV {
  if seg.length() == 0 {
    self.err(off, "missing value")
    return Text("")
  }
  if seg.length() == 1 && seg[0].is_group("{") {
    self.err(
      off, "style values cannot be objects; use padding: 8 or padding: \"4px 8px\", or paddingTop / paddingLeft ...",
    )
    return Num("0")
  }
  // -12
  if seg.length() == 2 && seg[0].is_leaf_punct("-") {
    match seg[1] {
      Leaf(t) if t.kind == Num => return Num("-" + t.text)
      _ => ()
    }
  }
  if seg.length() == 1 {
    match seg[0] {
      Leaf(t) if t.kind == Num => return Num(t.text)
      Leaf(t) if t.kind == Str => return Text(t.text)
      Leaf(t) if t.kind == Template && t.parts.length() == 1 =>
        match t.parts[0] {
          Lit(s) => return Text(s)
          _ => ()
        }
      Leaf(t) if t.is_ident("auto") && self.lookup("auto") is None =>
        return Text("auto")
      _ => ()
    }
  }
  // pct(expr) / px(expr)
  if seg.length() == 2 && seg[1].is_group("(") {
    match seg[0] {
      Leaf(t) if t.kind == Ident &&
        (t.text == "pct" || t.text == "px") &&
        self.lookup(t.text) is None => {
        let out = self.collect(fn() { self.tr_seq(seg[1].items()[:]) })
        let d = self.needs_binding(out)
        return if t.text == "pct" { Pct(out.text, d) } else { Px(out.text, d) }
      }
      _ => ()
    }
  }
  match find_ternary(seg) {
    Some((q, c)) => {
      let cond = self.collect(fn() { self.tr_item(seg[0:q]) })
      let a = self.sv_of(seg[q + 1:c], off)
      let b = self.sv_of(seg[c + 1:], off)
      Cond(cond.text, self.needs_binding(cond), a, b)
    }
    None => {
      let out = self.collect(fn() { self.tr_item(seg) })
      Dyn(out.text, self.needs_binding(out))
    }
  }
}

///|
/// Apply `f` to the leaves of a (possibly conditional) value.
fn Gen::map_sv(self : Gen, v : SV, f : (SV) -> String?) -> String? {
  match v {
    Cond(c, _, a, b) =>
      match (self.map_sv(a, f), self.map_sv(b, f)) {
        (Some(x), Some(y)) => Some("if \{c} { \{x} } else { \{y} }")
        _ => None
      }
    _ => f(v)
  }
}

///|
fn Gen::keyword(
  self : Gen,
  v : SV,
  key : String,
  off : Int32,
  table : Array[(String, String)],
) -> String? {
  self.map_sv(v, fn(leaf) {
    match leaf {
      Text(s) =>
        match table_lookup(table, trim_text(s)) {
          Some(e) => Some(e)
          None => {
            self.err(
              off,
              "invalid value \"\{s}\" for style property '\{key}'; expected one of \{table_names(table)}",
            )
            None
          }
        }
      _ => {
        self.err(
          off,
          "style property '\{key}' needs a string literal value (or a condition between literals)",
        )
        None
      }
    }
  })
}

///|
fn Gen::keyword_fn(
  self : Gen,
  v : SV,
  key : String,
  off : Int32,
  lookup : (String) -> String?,
  expected : String,
) -> String? {
  self.map_sv(v, fn(leaf) {
    match leaf {
      Text(s) =>
        match lookup(trim_text(s)) {
          Some(e) => Some(e)
          None => {
            self.err(
              off,
              "invalid value \"\{s}\" for style property '\{key}'; expected one of \{expected}",
            )
            None
          }
        }
      _ => {
        self.err(
          off,
          "style property '\{key}' needs a string literal value (or a condition between literals)",
        )
        None
      }
    }
  })
}

///|
/// Split a CSS box shorthand string ("8", "8px 16px", ...) into the values
/// for top, right, bottom, left.
fn box_values(parts : Array[String]) -> Array[String]? {
  match parts.length() {
    1 => Some([parts[0], parts[0], parts[0], parts[0]])
    2 => Some([parts[0], parts[1], parts[0], parts[1]])
    3 => Some([parts[0], parts[1], parts[2], parts[1]])
    4 => Some([parts[0], parts[1], parts[2], parts[3]])
    _ => None
  }
}

///|
fn Gen::side_value(
  self : Gen,
  sides : Sides,
  idx : Array[Int32],
  rank : Int32,
  v : SV,
  key : String,
  off : Int32,
) -> Unit {
  // `idx` lists the sides this value applies to; strings may carry up to 4
  // CSS values when the property is a shorthand for all four sides.
  match v {
    Text(s) if idx.length() == 4 => {
      let words = split_words(s)
      match box_values(words) {
        Some(vals) =>
          for k in 0..<4 {
            match lower_dim_text(sides.kind, vals[k]) {
              Some(e) =>
                sides.set(
                  k,
                  rank,
                  e,
                  match sv_literal_px(Text(vals[k])) {
                    Some(p) => p
                    None => ""
                  },
                  false,
                )
              None =>
                self.err(
                  off,
                  "invalid length \"\{vals[k]}\" for style property '\{key}'",
                )
            }
          }
        None => self.err(off, "style property '\{key}' takes 1 to 4 values")
      }
    }
    _ =>
      match lower_dim(sides.kind, v) {
        Some(e) => {
          let px = match sv_literal_px(v) {
            Some(p) => p
            None => ""
          }
          for k in idx {
            sides.set(k, rank, e, px, sv_dynamic(v))
          }
        }
        None =>
          self.err(
            off,
            "invalid value for style property '\{key}': expected a number, \"12px\", \"50%\" or \"auto\"",
          )
      }
  }
}

///|
/// A decimal number text (`"0.5"`, `"14"`) as thousandths, truncated; `None`
/// for anything else (exponents, other characters).
fn milli_of(s : String) -> Int32? {
  let cs = s.replace_all(old="_", new="").to_array()
  if cs.length() == 0 {
    return None
  }
  let mut i = 0
  let mut neg = false
  if cs[0] == '-' {
    neg = true
    i = 1
  } else if cs[0] == '+' {
    i = 1
  }
  let mut whole = 0
  let mut frac = 0
  let mut frac_digits = 0
  let mut seen_dot = false
  let mut any = false
  while i < cs.length() {
    let c = cs[i]
    if is_digit(c) {
      any = true
      let d = c.to_int() - 48
      if seen_dot {
        if frac_digits < 3 {
          frac = frac * 10 + d
          frac_digits = frac_digits + 1
        }
      } else if whole < 100000000 {
        whole = whole * 10 + d
      }
    } else if c == '.' && !seen_dot {
      seen_dot = true
    } else {
      return None
    }
    i = i + 1
  }
  if !any {
    return None
  }
  while frac_digits < 3 {
    frac = frac * 10
    frac_digits = frac_digits + 1
  }
  let v = whole * 1000 + frac
  Some(if neg { -v } else { v })
}

///|
fn color_expr(c : (Int32, Int32, Int32, Int32)) -> String {
  if c.3 == 255 {
    "@core.Color::rgb(\{c.0}, \{c.1}, \{c.2})"
  } else {
    "@core.Color::rgba(\{c.0}, \{c.1}, \{c.2}, \{c.3})"
  }
}

///|
let color_forms : String = "\"#rgb\", \"#rrggbb\", \"#rrggbbaa\", \"rgb(r, g, b)\", \"rgba(r, g, b, a)\" or \"transparent\""

///|
/// One `rgb()` / `rgba()` channel: `0..255` or `0%..100%`.
fn parse_channel(t : String, what : String) -> Result[Int32, String] {
  let (num, scale) = if t.has_suffix("%") {
    (substr(t, 0, t.length() - 1), 2550)
  } else {
    (t, 1000)
  }
  match milli_of(num) {
    None => Err("\{what} \"\{t}\" is not a number")
    Some(m) => {
      let top = if scale == 1000 { 255000 } else { 100000 }
      if m < 0 || m > top {
        Err("\{what} \{t} is out of range (expected 0..255 or 0%..100%)")
      } else if scale == 1000 {
        Ok((m + 500) / 1000)
      } else {
        Ok((m * 255 / 100 + 500) / 1000)
      }
    }
  }
}

///|
/// The alpha of `rgba()`: `0..1` or `0%..100%`, as `0..255`.
fn parse_alpha(t : String) -> Result[Int32, String] {
  let (num, top, mul) = if t.has_suffix("%") {
    (substr(t, 0, t.length() - 1), 100000, 255)
  } else {
    (t, 1000, 255000 / 1000)
  }
  match milli_of(num) {
    None => Err("alpha \"\{t}\" is not a number")
    Some(m) =>
      if m < 0 || m > top {
        Err("alpha \{t} is out of range (expected 0..1 or 0%..100%)")
      } else if top == 1000 {
        Ok((m * 255 + 500) / 1000)
      } else {
        Ok((m * mul / 100 + 500) / 1000)
      }
  }
}

///|
/// A CSS colour literal as `(r, g, b, a)` with channels `0..255`.
fn parse_css_color(
  text : String,
) -> Result[(Int32, Int32, Int32, Int32), String] {
  let t = trim_text(text)
  let lower = t.to_lower()
  if t.has_prefix("#") {
    let digits : Array[Int32] = []
    for c in substr(t, 1, t.length()) {
      let d = hex_value(c)
      if d < 0 {
        return Err("\"\{t}\" has the non-hex digit '\{c}'")
      }
      digits.push(d)
    }
    return match digits.length() {
      3 => Ok((digits[0] * 17, digits[1] * 17, digits[2] * 17, 255))
      4 => Ok((digits[0] * 17, digits[1] * 17, digits[2] * 17, digits[3] * 17))
      6 =>
        Ok(
          (
            digits[0] * 16 + digits[1],
            digits[2] * 16 + digits[3],
            digits[4] * 16 + digits[5],
            255,
          ),
        )
      8 =>
        Ok(
          (
            digits[0] * 16 + digits[1],
            digits[2] * 16 + digits[3],
            digits[4] * 16 + digits[5],
            digits[6] * 16 + digits[7],
          ),
        )
      n =>
        Err(
          "\"\{t}\" has \{n} hex digits; a hex colour has 3, 4, 6 or 8 (#rgb, #rgba, #rrggbb, #rrggbbaa)",
        )
    }
  }
  if lower == "transparent" {
    return Ok((0, 0, 0, 0))
  }
  if lower == "black" {
    return Ok((0, 0, 0, 255))
  }
  if lower == "white" {
    return Ok((255, 255, 255, 255))
  }
  let fname = if lower.has_prefix("rgba(") {
    "rgba"
  } else if lower.has_prefix("rgb(") {
    "rgb"
  } else {
    ""
  }
  if fname != "" {
    if !lower.has_suffix(")") {
      return Err("\"\{t}\" is missing the closing ')'")
    }
    let inner = substr(lower, fname.length() + 1, lower.length() - 1)
    let args : Array[String] = []
    let sb = StringBuilder()
    for c in inner {
      if c == ',' || c == '/' || c == ' ' || c == '\t' {
        if sb.to_string() != "" {
          args.push(sb.to_string())
        }
        sb.reset()
      } else {
        sb.write_char(c)
      }
    }
    if sb.to_string() != "" {
      args.push(sb.to_string())
    }
    if args.length() != 3 && args.length() != 4 {
      return Err(
        "\"\{t}\" takes 3 channels and an optional alpha, found \{args.length()} values",
      )
    }
    let r = match parse_channel(args[0], "red channel") {
      Ok(v) => v
      Err(e) => return Err("\"\{t}\": \{e}")
    }
    let g = match parse_channel(args[1], "green channel") {
      Ok(v) => v
      Err(e) => return Err("\"\{t}\": \{e}")
    }
    let b = match parse_channel(args[2], "blue channel") {
      Ok(v) => v
      Err(e) => return Err("\"\{t}\": \{e}")
    }
    let a = if args.length() == 4 {
      match parse_alpha(args[3]) {
        Ok(v) => v
        Err(e) => return Err("\"\{t}\": \{e}")
      }
    } else {
      255
    }
    return Ok((r, g, b, a))
  }
  Err("\"\{t}\" is not a colour; expected \{color_forms}")
}

///|
let visual_text_align_kw : Array[(String, String)] = [
  ("start", "Some(@core.TextAlignment::Start)"),
  ("left", "Some(@core.TextAlignment::Start)"),
  ("center", "Some(@core.TextAlignment::Center)"),
  ("end", "Some(@core.TextAlignment::End)"),
  ("right", "Some(@core.TextAlignment::End)"),
]

///|
/// A colour property (`color`, `backgroundColor`, `borderColor`) as a
/// `Color?` expression: a literal string, `null`, a `Color` expression (for
/// example `palette().card`, `rgb(1, 2, 3)`) or a condition between those.
fn Gen::color_value(self : Gen, v : SV, key : String, off : Int32) -> String? {
  self.map_sv(v, fn(leaf) {
    match leaf {
      Text(s) =>
        match parse_css_color(s) {
          Ok(c) => Some("Some(\{color_expr(c)})")
          Err(msg) => {
            self.err(off, "invalid colour for style property '\{key}': \{msg}")
            None
          }
        }
      Dyn(e, _) => if e == "None" { Some("None") } else { Some("Some(\{e})") }
      _ => {
        self.err(
          off,
          "style property '\{key}' needs a colour string such as \"#2563eb\" or \"rgb(37, 99, 235)\", or a Color expression such as palette().card",
        )
        None
      }
    }
  })
}

///|
/// A numeric visual property with a literal range check. `percent` allows
/// `"12px"` / `"12"` text, `unit` is only used in messages.
fn Gen::number_value(
  self : Gen,
  v : SV,
  key : String,
  off : Int32,
  lo : Int32,
  hi : Int32,
  lo_open : Bool,
  range : String,
  optional : Bool,
) -> String? {
  let check = fn(n : String) -> String? {
    match milli_of(n) {
      None => Some(double_text(n))
      Some(m) =>
        if m < lo || m > hi || (lo_open && m == lo) {
          self.err(off, "style property '\{key}' \{range} (got \{n})")
          None
        } else {
          Some(double_text(n))
        }
    }
  }
  self.map_sv(v, fn(leaf) {
    let r = match leaf {
      Num(n) => check(n)
      Text(s) => {
        let t = trim_text(s)
        let n = if t.has_suffix("px") {
          substr(t, 0, t.length() - 2)
        } else {
          t
        }
        if is_number_text(n) {
          check(n)
        } else {
          self.err(
            off,
            "invalid value \"\{s}\" for style property '\{key}'; expected a number or \"12px\"",
          )
          None
        }
      }
      Dyn(e, _) => Some(e)
      _ => {
        self.err(off, "style property '\{key}' needs a number")
        None
      }
    }
    match r {
      Some(x) => if optional { Some("Some(\{x})") } else { Some(x) }
      None => None
    }
  })
}

///|
fn weight_expr(m : Int32) -> String {
  if m <= 450000 {
    "@core.FontWeight::Normal"
  } else if m <= 550000 {
    "@core.FontWeight::Medium"
  } else if m <= 650000 {
    "@core.FontWeight::Semibold"
  } else {
    "@core.FontWeight::Bold"
  }
}

///|
fn Gen::weight_value(self : Gen, v : SV, off : Int32) -> String? {
  let bad = fn(shown : String) -> String? {
    self.err(
      off,
      "invalid value \"\{shown}\" for style property 'fontWeight'; expected \"normal\", \"medium\", \"semibold\", \"bold\" or a number from 100 to 900",
    )
    None
  }
  let by_number = fn(n : String) -> String? {
    match milli_of(n) {
      Some(m) if m >= 100000 && m <= 900000 => Some("Some(\{weight_expr(m)})")
      _ => bad(n)
    }
  }
  self.map_sv(v, fn(leaf) {
    match leaf {
      Num(n) => by_number(n)
      Text(s) =>
        match trim_text(s).to_lower() {
          "normal" | "regular" => Some("Some(@core.FontWeight::Normal)")
          "medium" => Some("Some(@core.FontWeight::Medium)")
          "semibold" | "semi-bold" => Some("Some(@core.FontWeight::Semibold)")
          "bold" => Some("Some(@core.FontWeight::Bold)")
          other => if is_number_text(other) { by_number(other) } else { bad(s) }
        }
      Dyn(e, _) => Some("Some(@core.FontWeight::from_int(\{e}))")
      _ => bad("?")
    }
  })
}

///|
fn Gen::family_value(self : Gen, v : SV, off : Int32) -> String? {
  self.map_sv(v, fn(leaf) {
    match leaf {
      Text(s) => {
        // a CSS family list: the first family decides
        let first = match s.split(",").next() {
          Some(f) => trim_text(f.to_owned())
          None => ""
        }
        let name = first.trim(chars="'\"").to_owned()
        if name == "" {
          self.err(off, "style property 'fontFamily' must not be empty")
          None
        } else {
          let mapped = match name.to_lower() {
            "system-ui" | "ui-sans-serif" | "system" => "system"
            "ui-monospace" | "monospace" => "monospace"
            "sans-serif" => "sans-serif"
            _ => name
          }
          Some("Some(\{mbt_string(mapped)})")
        }
      }
      Dyn(e, _) => Some("Some(\{e})")
      _ => {
        self.err(
          off, "style property 'fontFamily' needs a string such as \"monospace\" or \"Inter\"",
        )
        None
      }
    }
  })
}

///|
/// Lower the `style` attribute value to a `Style` description.
fn Gen::lower_style(
  self : Gen,
  toks : Array[Tok],
  scroll~ : Bool = false,
) -> StyleOut {
  let tree = build_tree(toks)
  let fields : Array[StyleField] = []
  let visual : Array[StyleField] = []
  let set_visual = fn(name : String, expr : String, dynamic : Bool) {
    for i in 0..<visual.length() {
      if visual[i].name == name {
        visual[i] = { name, expr, dynamic, }
        return
      }
    }
    visual.push({ name, expr, dynamic, })
  }
  let out : StyleOut = { base: None, base_dynamic: false, fields, visual, }
  let set = fn(name : String, expr : String, dynamic : Bool) {
    for i in 0..<fields.length() {
      if fields[i].name == name {
        fields[i] = { name, expr, dynamic, }
        return
      }
    }
    fields.push({ name, expr, dynamic, })
  }
  if !(tree.length() == 1 && tree[0].is_group("{")) {
    // style={someStyleExpression}
    let e = self.collect(fn() { self.tr_item(tree[:]) })
    return {
      base: Some(e.text),
      base_dynamic: self.needs_binding(e),
      fields,
      visual,
    }
  }
  let entries = split_top(tree[0].items()[:], ",")
  let props : Array[(String, SV, Int32)] = []
  let mut base : String? = None
  let mut base_dynamic = false
  for ent in entries {
    if ent.length() == 0 {
      continue
    }
    let eoff = ent[0].first().off
    if ent[0].is_leaf_punct("...") {
      let e = self.collect(fn() { self.tr_item(ent[1:]) })
      base = Some(e.text)
      base_dynamic = self.needs_binding(e)
      continue
    }
    let key = match ent[0] {
      Leaf(t) if t.kind == Ident || t.kind == Str => t.text
      other => {
        self.err(other.first().off, "expected a style property name")
        continue
      }
    }
    if ent.length() == 1 {
      // shorthand { width }
      props.push((key, self.sv_of(ent[:], eoff), eoff))
    } else if ent[1].is_leaf_punct(":") {
      props.push((key, self.sv_of(ent[2:], eoff), eoff))
    } else {
      self.err(eoff, "expected ':' after style property '\{key}'")
    }
  }
  let padding = Sides::new(Lp, 4)
  let margin = Sides::new(Lpa, 4)
  let inset = Sides::new(Lpa, 4, auto_default=true)
  let border = Sides::new(Lp, 4)
  let gap = Sides::new(Lp, 2)
  let overflow = ["", ""]
  let overflow_dyn = [false, false]
  let flex_set : Array[String] = []
  // `flex` first so that explicit flexGrow / flexShrink / flexBasis win
  for p in props {
    if p.0 == "flex" {
      let off = p.2
      match p.1 {
        Num(n) => {
          set("flex_grow", double_text(n), false)
          set("flex_shrink", "1.0", false)
          set("flex_basis", "@core.pct(0.0)", false)
        }
        Text(s) => {
          let t = trim_text(s)
          if t == "none" {
            set("flex_grow", "0.0", false)
            set("flex_shrink", "0.0", false)
            set("flex_basis", "@core.dim_auto()", false)
          } else if t == "auto" {
            set("flex_grow", "1.0", false)
            set("flex_shrink", "1.0", false)
            set("flex_basis", "@core.dim_auto()", false)
          } else {
            let w = split_words(t)
            if w.length() >= 1 && w.length() <= 3 && is_number_text(w[0]) {
              set("flex_grow", double_text(w[0]), false)
              set(
                "flex_shrink",
                if w.length() >= 2 && is_number_text(w[1]) {
                  double_text(w[1])
                } else {
                  "1.0"
                },
                false,
              )
              let basis = if w.length() == 3 {
                lower_dim_text(Dim, w[2])
              } else if w.length() == 2 && !is_number_text(w[1]) {
                lower_dim_text(Dim, w[1])
              } else {
                Some("@core.pct(0.0)")
              }
              match basis {
                Some(b) => set("flex_basis", b, false)
                None => self.err(off, "invalid flex basis in \"\{s}\"")
              }
            } else {
              self.err(
                off,
                "invalid value \"\{s}\" for style property 'flex'; expected a number, \"none\", \"auto\" or \"grow shrink basis\"",
              )
            }
          }
        }
        Dyn(e, d) => {
          set("flex_grow", e, d)
          set("flex_shrink", "1.0", false)
          set("flex_basis", "@core.pct(0.0)", false)
        }
        _ => self.err(off, "invalid value for style property 'flex'")
      }
      flex_set.push("flex")
    }
  }
  for p in props {
    let key = p.0
    let v = p.1
    let off = p.2
    let dynamic = sv_dynamic(v)
    match key {
      "flex" => ()
      "display" =>
        match self.keyword(v, key, off, display_kw) {
          Some(e) => set("display", e, dynamic)
          None => ()
        }
      "flexDirection" =>
        match self.keyword(v, key, off, flex_direction_kw) {
          Some(e) => set("flex_direction", e, dynamic)
          None => ()
        }
      "flexWrap" =>
        match self.keyword(v, key, off, flex_wrap_kw) {
          Some(e) => set("flex_wrap", e, dynamic)
          None => ()
        }
      "position" =>
        match self.keyword(v, key, off, position_kw) {
          Some(e) => set("position", e, dynamic)
          None => ()
        }
      "boxSizing" =>
        match self.keyword(v, key, off, box_sizing_kw) {
          Some(e) => set("box_sizing", e, dynamic)
          None => ()
        }
      "direction" =>
        match self.keyword(v, key, off, direction_kw) {
          Some(e) => set("direction", e, dynamic)
          None => ()
        }
      "textAlign" =>
        match self.keyword(v, key, off, visual_text_align_kw) {
          Some(e) => set_visual("text_align", e, dynamic)
          None => ()
        }
      "color" | "backgroundColor" | "borderColor" =>
        match self.color_value(v, key, off) {
          Some(e) =>
            set_visual(
              match key {
                "color" => "color"
                "backgroundColor" => "background_color"
                _ => "border_color"
              },
              e,
              dynamic,
            )
          None => ()
        }
      "fontSize" =>
        match
          self.number_value(
            v, key, off, 0, 1000000, true, "must be greater than 0 and at most 1000",
            true,
          ) {
          Some(e) => set_visual("font_size", e, dynamic)
          None => ()
        }
      "fontWeight" =>
        match self.weight_value(v, off) {
          Some(e) => set_visual("font_weight", e, dynamic)
          None => ()
        }
      "fontFamily" =>
        match self.family_value(v, off) {
          Some(e) => set_visual("font_family", e, dynamic)
          None => ()
        }
      "borderRadius" =>
        match
          self.number_value(
            v, key, off, 0, 100000000, false, "must not be negative", false,
          ) {
          Some(e) => set_visual("border_radius", e, dynamic)
          None => ()
        }
      "opacity" =>
        match
          self.number_value(
            v, key, off, 0, 1000, false, "must be between 0 and 1", false,
          ) {
          Some(e) => set_visual("opacity", e, dynamic)
          None => ()
        }
      "gridAutoFlow" =>
        match self.keyword(v, key, off, grid_auto_flow_kw) {
          Some(e) => set("grid_auto_flow", e, dynamic)
          None => ()
        }
      "justifyContent" | "alignContent" =>
        match
          self.keyword_fn(v, key, off, content_expr, table_names(content_kws)) {
          Some(e) =>
            set(
              if key == "justifyContent" {
                "justify_content"
              } else {
                "align_content"
              },
              e,
              dynamic,
            )
          None => ()
        }
      "alignItems" | "justifyItems" =>
        match self.keyword_fn(v, key, off, items_expr, table_names(items_kws)) {
          Some(e) =>
            set(
              if key == "alignItems" {
                "align_items"
              } else {
                "justify_items"
              },
              e,
              dynamic,
            )
          None => ()
        }
      "alignSelf" | "justifySelf" =>
        match
          self.keyword_fn(
            v,
            key,
            off,
            fn(s) {
              if s == "auto" {
                Some("None")
              } else {
                match items_expr(s) {
                  Some(e) => Some("Some(\{e})")
                  None => None
                }
              }
            },
            "\"auto\", " + table_names(items_kws),
          ) {
          Some(e) =>
            set(
              if key == "alignSelf" {
                "align_self"
              } else {
                "justify_self"
              },
              e,
              dynamic,
            )
          None => ()
        }
      "overflow" | "overflowX" | "overflowY" =>
        match self.keyword(v, key, off, overflow_kw) {
          Some(e) => {
            if key != "overflowY" {
              overflow[0] = e
              overflow_dyn[0] = dynamic
            }
            if key != "overflowX" {
              overflow[1] = e
              overflow_dyn[1] = dynamic
            }
          }
          None => ()
        }
      "flexGrow" | "flexShrink" | "scrollbarWidth" =>
        match v {
          Num(n) =>
            set(
              if key == "flexGrow" {
                "flex_grow"
              } else if key == "flexShrink" {
                "flex_shrink"
              } else {
                "scrollbar_width"
              },
              double_text(n),
              false,
            )
          Dyn(e, d) =>
            set(
              if key == "flexGrow" {
                "flex_grow"
              } else if key == "flexShrink" {
                "flex_shrink"
              } else {
                "scrollbar_width"
              },
              e,
              d,
            )
          _ => self.err(off, "style property '\{key}' needs a number")
        }
      "aspectRatio" =>
        match v {
          Num(n) => set("aspect_ratio", "Some(\{double_text(n)})", false)
          Dyn(e, d) => set("aspect_ratio", "Some(\{e})", d)
          Text(s) => {
            let parts = split_top_slash(s)
            if parts.length() == 2 &&
              is_number_text(parts[0]) &&
              is_number_text(parts[1]) {
              set(
                "aspect_ratio",
                "Some(\{double_text(parts[0])} / \{double_text(parts[1])})",
                false,
              )
            } else if parts.length() == 1 && is_number_text(parts[0]) {
              set("aspect_ratio", "Some(\{double_text(parts[0])})", false)
            } else if trim_text(s) == "auto" {
              set("aspect_ratio", "None", false)
            } else {
              self.err(
                off,
                "invalid aspectRatio \"\{s}\"; expected a number or \"16 / 9\"",
              )
            }
          }
          _ => self.err(off, "invalid value for style property 'aspectRatio'")
        }
      "width" | "height" | "flexBasis" =>
        match lower_dim(Dim, v) {
          Some(e) =>
            set(
              if key == "width" {
                "width"
              } else if key == "height" {
                "height"
              } else {
                "flex_basis"
              },
              e,
              dynamic,
            )
          None =>
            self.err(
              off,
              "invalid value for style property '\{key}': expected a number, \"12px\", \"50%\" or \"auto\"",
            )
        }
      "minWidth" | "minHeight" | "maxWidth" | "maxHeight" =>
        match lower_dim(Lpa, v) {
          Some(e) =>
            set(
              match key {
                "minWidth" => "min_width"
                "minHeight" => "min_height"
                "maxWidth" => "max_width"
                _ => "max_height"
              },
              e,
              dynamic,
            )
          None =>
            self.err(
              off,
              "invalid value for style property '\{key}': expected a number, \"12px\", \"50%\", \"none\" or \"auto\"",
            )
        }
      "padding" => self.side_value(padding, [0, 1, 2, 3], 0, v, key, off)
      "paddingX" | "paddingHorizontal" =>
        self.side_value(padding, [1, 3], 1, v, key, off)
      "paddingY" | "paddingVertical" =>
        self.side_value(padding, [0, 2], 1, v, key, off)
      "paddingTop" => self.side_value(padding, [0], 2, v, key, off)
      "paddingRight" => self.side_value(padding, [1], 2, v, key, off)
      "paddingBottom" => self.side_value(padding, [2], 2, v, key, off)
      "paddingLeft" => self.side_value(padding, [3], 2, v, key, off)
      "margin" => self.side_value(margin, [0, 1, 2, 3], 0, v, key, off)
      "marginX" | "marginHorizontal" =>
        self.side_value(margin, [1, 3], 1, v, key, off)
      "marginY" | "marginVertical" =>
        self.side_value(margin, [0, 2], 1, v, key, off)
      "marginTop" => self.side_value(margin, [0], 2, v, key, off)
      "marginRight" => self.side_value(margin, [1], 2, v, key, off)
      "marginBottom" => self.side_value(margin, [2], 2, v, key, off)
      "marginLeft" => self.side_value(margin, [3], 2, v, key, off)
      "inset" => self.side_value(inset, [0, 1, 2, 3], 0, v, key, off)
      "top" => self.side_value(inset, [0], 2, v, key, off)
      "right" => self.side_value(inset, [1], 2, v, key, off)
      "bottom" => self.side_value(inset, [2], 2, v, key, off)
      "left" => self.side_value(inset, [3], 2, v, key, off)
      "borderWidth" => self.side_value(border, [0, 1, 2, 3], 0, v, key, off)
      "borderTopWidth" => self.side_value(border, [0], 2, v, key, off)
      "borderRightWidth" => self.side_value(border, [1], 2, v, key, off)
      "borderBottomWidth" => self.side_value(border, [2], 2, v, key, off)
      "borderLeftWidth" => self.side_value(border, [3], 2, v, key, off)
      "gap" =>
        match v {
          Text(s) => {
            let w = split_words(s)
            if w.length() == 1 || w.length() == 2 {
              // CSS: row-gap column-gap
              let row = w[0]
              let col = if w.length() == 2 { w[1] } else { w[0] }
              match (lower_dim_text(Lp, row), lower_dim_text(Lp, col)) {
                (Some(r), Some(c)) => {
                  gap.set(
                    0,
                    0,
                    r,
                    match sv_literal_px(Text(row)) {
                      Some(p) => p
                      None => ""
                    },
                    false,
                  )
                  gap.set(
                    1,
                    0,
                    c,
                    match sv_literal_px(Text(col)) {
                      Some(p) => p
                      None => ""
                    },
                    false,
                  )
                }
                _ =>
                  self.err(
                    off,
                    "invalid value \"\{s}\" for style property 'gap'",
                  )
              }
            } else {
              self.err(off, "style property 'gap' takes 1 or 2 values")
            }
          }
          _ => self.side_value(gap, [0, 1], 0, v, key, off)
        }
      "rowGap" => self.side_value(gap, [0], 1, v, key, off)
      "columnGap" => self.side_value(gap, [1], 1, v, key, off)
      "gridTemplateColumns" | "gridTemplateRows" =>
        match
          self.map_sv(v, fn(leaf) {
            match leaf {
              Text(s) => self.parse_template(s, off)
              _ => {
                self.err(
                  off,
                  "style property '\{key}' needs a string literal such as \"1fr 2fr 100px\"",
                )
                None
              }
            }
          }) {
          Some(e) =>
            set(
              if key == "gridTemplateColumns" {
                "grid_template_columns"
              } else {
                "grid_template_rows"
              },
              e,
              dynamic,
            )
          None => ()
        }
      "gridAutoColumns" | "gridAutoRows" =>
        match
          self.map_sv(v, fn(leaf) {
            match leaf {
              Text(s) => self.parse_auto_tracks(s, off)
              _ => {
                self.err(
                  off,
                  "style property '\{key}' needs a string literal such as \"minmax(40px, auto)\"",
                )
                None
              }
            }
          }) {
          Some(e) =>
            set(
              if key == "gridAutoColumns" {
                "grid_auto_columns"
              } else {
                "grid_auto_rows"
              },
              e,
              dynamic,
            )
          None => ()
        }
      "gridColumn" | "gridRow" =>
        match self.lower_line(v, off) {
          Some(e) =>
            set(
              if key == "gridColumn" {
                "grid_column"
              } else {
                "grid_row"
              },
              e,
              dynamic,
            )
          None => ()
        }
      _ => self.err(off, "unknown style property '\{key}'")
    }
  }
  if padding.any() {
    set(
      "padding",
      padding.rect("@core.edges_all", "padding", base is Some(_)),
      padding.any_dynamic(),
    )
  }
  if margin.any() {
    set(
      "margin",
      margin.rect("@core.margin_all", "margin", base is Some(_)),
      margin.any_dynamic(),
    )
  }
  if inset.any() {
    set(
      "inset",
      inset.rect("", "inset", base is Some(_)),
      inset.any_dynamic(),
    )
  }
  if border.any() {
    set(
      "border",
      border.rect("", "border", base is Some(_)),
      border.any_dynamic(),
    )
  }
  if gap.any() {
    set("gap", gap.gap(base is Some(_)), gap.any_dynamic())
  }
  if overflow[0] != "" || overflow[1] != "" {
    // A scroll container's vertical axis defaults to `Scroll` (the core only
    // does that when both axes are `Visible`), so a lone `overflowX` keeps it.
    let y_default = if scroll {
      match base {
        Some(_) =>
          "if \{base_var}.overflow.y == @core.Overflow::Visible { @core.Overflow::Scroll } else { \{base_var}.overflow.y }"
        None => "@core.Overflow::Scroll"
      }
    } else {
      match base {
        Some(_) => "\{base_var}.overflow.y"
        None => "@core.Overflow::Visible"
      }
    }
    let x_default = match base {
      Some(_) => "\{base_var}.overflow.x"
      None => "@core.Overflow::Visible"
    }
    let x = if overflow[0] != "" { overflow[0] } else { x_default }
    let y = if overflow[1] != "" { overflow[1] } else { y_default }
    set("overflow", "{ x: \{x}, y: \{y} }", overflow_dyn[0] || overflow_dyn[1])
  }
  { base, base_dynamic, fields: out.fields, visual, }
}
