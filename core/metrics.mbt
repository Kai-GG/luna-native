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
/// Deterministic text metrics that need no platform: 8 logical pixels per
/// ASCII character, 16 per East Asian wide character or emoji, 9 otherwise,
/// and 16 per line. `max_width > 0` wraps between characters when a line
/// would be wider; `\n` always starts a line. The result is `(width of the
/// widest line, height)`. `MemoryHost` and tests use it; native hosts report
/// what their own text engine measures instead.
pub fn estimate_text(text : String, max_width : Int32) -> (Int32, Int32) {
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
    let w = estimate_char_width(c)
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
  (widest, lines * estimate_line_height)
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
  if kind == kind_button {
    let (w, h) = estimate_text(text, 0)
    (w + 24, if h + 12 > 28 { h + 12 } else { 28 })
  } else if kind == kind_input {
    (160, 28)
  } else if kind == kind_checkbox || kind == kind_toggle {
    let (w, h) = estimate_text(text, 0)
    if kind == kind_checkbox {
      (w + 24, if h > 20 { h } else { 20 })
    } else {
      (w + 24, if h + 12 > 28 { h + 12 } else { 28 })
    }
  } else if kind == kind_textarea {
    (240, 4 * estimate_line_height + 12)
  } else {
    estimate_text(text, max_width)
  }
}
