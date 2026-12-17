///|
/// An sRGB colour with 8-bit channels (`a` = 255 is opaque). Build one with
/// `Color::rgb`, `Color::rgba` or `Color::hex`; channel values are clamped to
/// `0..=255` by those constructors.
#derive(Eq, Debug)
pub(all) struct Color {
  r : Int32
  g : Int32
  b : Int32
  a : Int32
}

///|
fn clamp_channel(v : Int32) -> Int32 {
  if v < 0 {
    0
  } else if v > 255 {
    255
  } else {
    v
  }
}

///|
/// An opaque colour from 0..=255 channels (clamped).
pub fn Color::rgb(r : Int32, g : Int32, b : Int32) -> Color {
  { r: clamp_channel(r), g: clamp_channel(g), b: clamp_channel(b), a: 255, }
}

///|
/// A colour with an alpha channel (`a`: 0 transparent .. 255 opaque; clamped).
pub fn Color::rgba(r : Int32, g : Int32, b : Int32, a : Int32) -> Color {
  {
    r: clamp_channel(r),
    g: clamp_channel(g),
    b: clamp_channel(b),
    a: clamp_channel(a),
  }
}

///|
fn hex_digit(c : Char) -> Int32 {
  let code = c.to_int()
  if code >= 48 && code <= 57 {
    code - 48
  } else if code >= 97 && code <= 102 {
    code - 97 + 10
  } else if code >= 65 && code <= 70 {
    code - 65 + 10
  } else {
    -1
  }
}

///|
/// Parse a CSS-style hex colour: `#rgb`, `#rgba`, `#rrggbb` or `#rrggbbaa`
/// (the leading `#` is optional). `None` for anything else.
pub fn Color::hex(text : String) -> Color? {
  let digits : Array[Int32] = []
  let mut first = true
  for c in text {
    if first && c == '#' {
      first = false
      continue
    }
    first = false
    let d = hex_digit(c)
    if d < 0 {
      return None
    }
    digits.push(d)
  }
  match digits.length() {
    3 => Some(Color::rgb(digits[0] * 17, digits[1] * 17, digits[2] * 17))
    4 =>
      Some(
        Color::rgba(
          digits[0] * 17,
          digits[1] * 17,
          digits[2] * 17,
          digits[3] * 17,
        ),
      )
    6 =>
      Some(
        Color::rgb(
          digits[0] * 16 + digits[1],
          digits[2] * 16 + digits[3],
          digits[4] * 16 + digits[5],
        ),
      )
    8 =>
      Some(
        Color::rgba(
          digits[0] * 16 + digits[1],
          digits[2] * 16 + digits[3],
          digits[4] * 16 + digits[5],
          digits[6] * 16 + digits[7],
        ),
      )
    _ => None
  }
}

///|
let hex_chars : Array[String] = [
  "0", "1", "2", "3", "4", "5", "6", "7", "8", "9", "a", "b", "c", "d", "e", "f",
]

///|
fn hex2(v : Int32) -> String {
  hex_chars[v / 16] + hex_chars[v % 16]
}

///|
/// The colour as lower-case `#rrggbb` (opaque) or `#rrggbbaa`.
pub fn Color::to_hex(self : Color) -> String {
  if self.a == 255 {
    "#\{hex2(self.r)}\{hex2(self.g)}\{hex2(self.b)}"
  } else {
    "#\{hex2(self.r)}\{hex2(self.g)}\{hex2(self.b)}\{hex2(self.a)}"
  }
}

///|
/// The colour as eight lower-case hex digits `rrggbbaa` with no `#`; the form
/// the native shim ABI uses.
pub fn Color::to_rgba_hex(self : Color) -> String {
  "\{hex2(self.r)}\{hex2(self.g)}\{hex2(self.b)}\{hex2(self.a)}"
}

///|
pub impl Show for Color with fn output(self, logger) {
  logger.write_string(self.to_hex())
}

///|
/// A fully transparent colour.
pub fn Color::transparent() -> Color {
  { r: 0, g: 0, b: 0, a: 0, }
}

///|
/// Font weights every platform can map: Normal 400, Medium 500, Semibold 600,
/// Bold 700.
#derive(Eq, Debug)
pub(all) enum FontWeight {
  Normal
  Medium
  Semibold
  Bold
}

///|
/// The CSS numeric weight (400, 500, 600 or 700).
pub fn FontWeight::to_int(self : FontWeight) -> Int32 {
  match self {
    Normal => 400
    Medium => 500
    Semibold => 600
    Bold => 700
  }
}

///|
/// The nearest supported weight for a CSS numeric weight (`100..=900`).
pub fn FontWeight::from_int(weight : Int32) -> FontWeight {
  if weight <= 450 {
    Normal
  } else if weight <= 550 {
    Medium
  } else if weight <= 650 {
    Semibold
  } else {
    Bold
  }
}

///|
/// Horizontal alignment of a control's text. (`@taffy.TextAlign`, still the
/// type of `Style::text_align`, is the legacy CSS block-layout keyword; this
/// one is purely visual and travels in `SetVisualStyle`.)
#derive(Eq, Debug)
pub(all) enum TextAlignment {
  Start
  Center
  End
}

///|
/// Non-layout appearance of one element. Every field is optional/neutral so
/// an element that sets nothing keeps the platform look (and follows the
/// system light/dark theme by itself). There is no inheritance: a container's
/// `color` does not reach its children, each element sets what it needs.
///
/// - `color`: text foreground colour (labels, buttons, inputs, checkboxes,
///   toggles, textareas).
/// - `background_color`: fill of the element's box.
/// - `font_size`: logical pixels; `font_weight`; `font_family`: `"system"`,
///   `"monospace"`, `"sans-serif"` or a concrete family name. These three are
///   *text metrics*: changing them re-measures text and relayouts.
/// - `text_align`: horizontal alignment of the text.
/// - `border_color`: colour of the border. The border *width* is the layout
///   `Style::border` (so layout and drawing agree and nothing is counted
///   twice); a border is drawn only when `border_color` is set.
/// - `border_radius`: uniform corner radius, logical pixels (0 = square).
/// - `opacity`: `0.0..=1.0` (clamped).
///
/// Changing any field other than the three text-metric ones never touches the
/// layout.
#derive(Eq, Debug)
pub(all) struct VisualStyle {
  color : Color?
  background_color : Color?
  font_size : Double?
  font_weight : FontWeight?
  font_family : String?
  text_align : TextAlignment?
  border_color : Color?
  border_radius : Double
  opacity : Double
}

///|
let default_visual : VisualStyle = {
  color: None,
  background_color: None,
  font_size: None,
  font_weight: None,
  font_family: None,
  text_align: None,
  border_color: None,
  border_radius: 0.0,
  opacity: 1.0,
}

///|
/// The neutral visual style: platform defaults everywhere.
pub fn VisualStyle::new() -> VisualStyle {
  default_visual
}

///|
/// Clamp what has a range (`opacity` to `0..=1`, a negative radius to 0, a
/// non-positive or NaN font size to "default", an empty family to "default").
pub fn VisualStyle::normalize(self : VisualStyle) -> VisualStyle {
  let opacity = if self.opacity != self.opacity {
    1.0
  } else if self.opacity < 0.0 {
    0.0
  } else if self.opacity > 1.0 {
    1.0
  } else {
    self.opacity
  }
  let radius = if self.border_radius != self.border_radius ||
    self.border_radius < 0.0 {
    0.0
  } else {
    self.border_radius
  }
  let size = match self.font_size {
    Some(s) if s != s || s <= 0.0 => None
    other => other
  }
  let family = match self.font_family {
    Some("") => None
    other => other
  }
  if opacity == self.opacity &&
    radius == self.border_radius &&
    size == self.font_size &&
    family == self.font_family {
    self
  } else {
    {
      ..self,
      opacity,
      border_radius: radius,
      font_size: size,
      font_family: family,
    }
  }
}

///|
/// Whether every field is neutral (nothing for a host to apply).
pub fn VisualStyle::is_plain(self : VisualStyle) -> Bool {
  self.normalize() == default_visual
}

///|
/// The text metrics a native text engine needs to measure a control: font
/// size in logical pixels (0 = the platform default), weight and family
/// (`""` = the platform default).
#derive(Eq, Debug)
pub(all) struct FontSpec {
  size : Double
  weight : FontWeight
  family : String
}

///|
let default_font : FontSpec = { size: 0.0, weight: Normal, family: "", }

///|
/// The platform's default font (what an unstyled control uses).
pub fn FontSpec::default() -> FontSpec {
  default_font
}

///|
/// Whether this is the platform default font.
pub fn FontSpec::is_default(self : FontSpec) -> Bool {
  self.size == 0.0 && self.weight == Normal && self.family == ""
}

///|
/// The text metrics of a visual style.
pub fn FontSpec::of(visual : VisualStyle) -> FontSpec {
  let v = visual.normalize()
  if v.font_size is None && v.font_weight is None && v.font_family is None {
    return default_font
  }
  {
    size: v.font_size.unwrap_or(0.0),
    weight: v.font_weight.unwrap_or(Normal),
    family: v.font_family.unwrap_or(""),
  }
}

///|
/// A stable key for caches: equal specs have equal keys.
pub fn FontSpec::key(self : FontSpec) -> String {
  if self.is_default() {
    ""
  } else {
    "\{self.size}/\{self.weight.to_int()}/\{self.family}"
  }
}

///|
/// Uniform border width, in logical pixels, that hosts draw for `style`: the
/// widest of the four layout border edges given in pixels, but only when a
/// `border_color` is set (so a layout-only border draws nothing and nothing is
/// ever counted twice: Taffy already insets the content by `style.border`).
pub fn Style::visual_border_width(self : Style) -> Double {
  if self.visual.border_color is None {
    return 0.0
  }
  let mut w = 0.0
  for
    e in [
      self.border.left,
      self.border.right,
      self.border.top,
      self.border.bottom,
    ] {
    match e {
      Length(v) => if v > w { w = v }
      Percent(_) => ()
    }
  }
  w
}

///|
/// What a host is told about an element's appearance (`SetVisualStyle`): the
/// normalized visual style and the border width to draw.
pub fn Style::visual_state(self : Style) -> (VisualStyle, Double) {
  (self.visual.normalize(), self.visual_border_width())
}

///|
/// Whether nothing visual needs to reach a host for `style`.
pub fn Style::is_visually_plain(self : Style) -> Bool {
  let (v, w) = self.visual_state()
  w == 0.0 && v == default_visual
}

///|
/// Whether two styles lay out identically (everything but the visual part,
/// which only matters to the host's painting).
pub fn Style::layout_eq(a : Style, b : Style) -> Bool {
  physical_equal(a, b) || { ..a, visual: b.visual, } == b
}

///|
/// Whether a change from `a` to `b` can move or resize anything: a layout
/// property or a text metric (font size, weight, family) changed.
pub fn Style::layout_changed(a : Style, b : Style) -> Bool {
  !Style::layout_eq(a, b) || FontSpec::of(a.visual) != FontSpec::of(b.visual)
}

///|
/// This style with its visual part rewritten by `f` (how generated code merges
/// `style={{ ...base, color: ... }}` into a spread style).
pub fn Style::update_visual(
  self : Style,
  f : (VisualStyle) -> VisualStyle,
) -> Style {
  { ..self, visual: f(self.visual), }
}

///|
/// This style with another visual part.
pub fn Style::with_visual(self : Style, visual : VisualStyle) -> Style {
  { ..self, visual, }
}

///|
/// Semantic colour tokens for one system theme, so an app (or a reactive
/// binding that reads `Runtime::palette`) restyles itself when the OS switches
/// between light and dark.
#derive(Eq, Debug)
pub(all) struct ThemePalette {
  theme : Theme
  /// The page / window background.
  surface : Color
  /// A raised card or panel on the surface.
  card : Color
  /// Primary text.
  text : Color
  /// Secondary / disabled-looking text.
  muted : Color
  /// Hairline borders and dividers.
  border : Color
  /// The accent (primary button fill).
  accent : Color
  /// Text drawn on `accent`.
  on_accent : Color
  /// The destructive colour (delete buttons).
  danger : Color
  /// Text drawn on `danger`.
  on_danger : Color
  /// Text-input background.
  input : Color
}

///|
let light_palette : ThemePalette = {
  theme: Light,
  surface: Color::rgb(243, 244, 246),
  card: Color::rgb(255, 255, 255),
  text: Color::rgb(17, 24, 39),
  muted: Color::rgb(107, 114, 128),
  border: Color::rgb(209, 213, 219),
  accent: Color::rgb(37, 99, 235),
  on_accent: Color::rgb(255, 255, 255),
  danger: Color::rgb(220, 38, 38),
  on_danger: Color::rgb(255, 255, 255),
  input: Color::rgb(255, 255, 255),
}

///|
let dark_palette : ThemePalette = {
  theme: Dark,
  surface: Color::rgb(17, 24, 39),
  card: Color::rgb(31, 41, 55),
  text: Color::rgb(243, 244, 246),
  muted: Color::rgb(156, 163, 175),
  border: Color::rgb(75, 85, 99),
  accent: Color::rgb(96, 165, 250),
  on_accent: Color::rgb(17, 24, 39),
  danger: Color::rgb(248, 113, 113),
  on_danger: Color::rgb(17, 24, 39),
  input: Color::rgb(55, 65, 81),
}

///|
/// The palette of a theme (`ThemePalette::of(Dark)`).
pub fn ThemePalette::of(theme : Theme) -> ThemePalette {
  match theme {
    Light => light_palette
    Dark => dark_palette
  }
}

///|
/// The palette of the current system theme. Reading it inside a binding, memo
/// or effect subscribes to `Runtime::theme`, so a `ThemeChanged` event re-runs
/// exactly those and restyles incrementally (no view evaluation).
pub fn Runtime::palette(self : Runtime) -> ThemePalette {
  ThemePalette::of(self.theme())
}

///|
/// Whether the current system theme is dark. Like `Runtime::theme`, reading it
/// inside a binding subscribes to theme changes.
pub fn Runtime::is_dark(self : Runtime) -> Bool {
  self.theme() == Dark
}
