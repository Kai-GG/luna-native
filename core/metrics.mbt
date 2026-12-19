///|
/// Height of one line of the deterministic fallback metrics.
pub let estimate_line_height : Int32 = 16

///|
fn estimate_char_width(c : Char) -> Int32 {
  let code = c.to_int()
  if code < 0x80 {
    8
  } else if (code >= 0x1100 && code <= 0x115F) ||
    (code >= 0x2E80 && code <= 0xA4CF) ||
    (code >= 0xAC00 && code <= 0xD7A3) ||
    (code >= 0xF900 && code <= 0xFAFF) ||
    (code >= 0xFE30 && code <= 0xFE6F) ||
    (code >= 0xFF00 && code <= 0xFF60) ||
    (code >= 0x1F000 && code <= 0x1FAFF) ||
    (code >= 0x20000 && code <= 0x3FFFD) {
    16
  } else {
    9
  }
}

///|
/// The logical font size the fallback metrics are calibrated for (the 8
/// px/char, 16 px/line figures below are for this size).
pub let estimate_base_font_size : Double = 13.0

///|
fn scale_by_font(v : Int32, size : Double) -> Int32 {
  let scaled = v.to_double() * size / estimate_base_font_size
  let whole = scaled.to_int()
  if whole.to_double() < scaled {
    whole + 1
  } else {
    whole
  }
}

///|
/// Deterministic text metrics that need no platform: 8 logical pixels per
/// ASCII character, 16 per East Asian wide character or emoji, 9 otherwise,
/// and 16 per line, for the 13 px default font. `max_width > 0` wraps between
/// characters when a line would be wider; `\n` always starts a line. The
/// result is `(width of the widest line, height)`. `MemoryHost` and tests use
/// it; native hosts report what their own text engine measures instead.
pub fn estimate_text(text : String, max_width : Int32) -> (Int32, Int32) {
  estimate_text_styled(text, max_width, FontSpec::default())
}

///|
/// `estimate_text` for a font: glyph widths and the line height scale with
/// `font.size / 13`, and semibold/bold text is one pixel wider per character.
pub fn estimate_text_styled(
  text : String,
  max_width : Int32,
  font : FontSpec,
) -> (Int32, Int32) {
  let styled = !font.is_default()
  let size = if font.size > 0.0 { font.size } else { estimate_base_font_size }
  let extra = match font.weight {
    Semibold | Bold => 1
    _ => 0
  }
  let line_height = if styled {
    scale_by_font(estimate_line_height, size)
  } else {
    estimate_line_height
  }
  let mut widest = 0
  let mut line = 0
  let mut lines = 1
  for c in text {
    if c == '\n' {
      if line > widest {
        widest = line
      }
      line = 0
      lines = lines + 1
      continue
    }
    let base = estimate_char_width(c)
    let w = if styled { scale_by_font(base, size) + extra } else { base }
    if max_width > 0 && line > 0 && line + w > max_width {
      if line > widest {
        widest = line
      }
      line = 0
      lines = lines + 1
    }
    line = line + w
  }
  if line > widest {
    widest = line
  }
  (widest, lines * line_height)
}

///|
/// The size a control of `kind` prefers for `text` when at most `max_width`
/// logical pixels are available (0 = unconstrained), by the fallback metrics.
/// A host overrides `Host::measure` with its platform's real text engine.
pub fn estimate_metrics(
  kind : String,
  text : String,
  max_width : Int32,
) -> (Int32, Int32) {
  estimate_metrics_styled(kind, text, max_width, FontSpec::default())
}

///|
/// `estimate_metrics` for a font (see `estimate_text_styled`). Every control's
/// height follows the font's line height; an input's width does not.
pub fn estimate_metrics_styled(
  kind : String,
  text : String,
  max_width : Int32,
  font : FontSpec,
) -> (Int32, Int32) {
  let lh = if font.is_default() {
    estimate_line_height
  } else {
    scale_by_font(
      estimate_line_height,
      if font.size > 0.0 {
        font.size
      } else {
        estimate_base_font_size
      },
    )
  }
  if kind == kind_button {
    let (w, h) = estimate_text_styled(text, 0, font)
    (w + 24, if h + 12 > 28 { h + 12 } else { 28 })
  } else if kind == kind_input {
    (160, if lh + 12 > 28 { lh + 12 } else { 28 })
  } else if kind == kind_checkbox || kind == kind_toggle {
    let (w, h) = estimate_text_styled(text, 0, font)
    if kind == kind_checkbox {
      (w + 24, if h > 20 { h } else { 20 })
    } else {
      (w + 24, if h + 12 > 28 { h + 12 } else { 28 })
    }
  } else if kind == kind_textarea {
    (240, 4 * lh + 12)
  } else if kind == kind_select {
    let (w, h) = estimate_text_styled(text, 0, font)
    (
      if w + 48 > 96 {
        w + 48
      } else {
        96
      },
      if h + 12 > 28 {
        h + 12
      } else {
        28
      },
    )
  } else if kind == kind_progress {
    (160, 16)
  } else if kind == kind_slider {
    (160, 24)
  } else if kind == kind_image {
    (0, 0)
  } else {
    estimate_text_styled(text, max_width, font)
  }
}
