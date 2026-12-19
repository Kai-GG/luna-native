///|
/// A compile error with a `file:line:col` location (1-based line and column,
/// columns count Unicode scalar values).
#derive(Eq)
pub(all) struct Diagnostic {
  file : String
  line : Int32
  col : Int32
  message : String
}

///|
/// `file:line:col: error: message`, the format printed by `luna-tsx`.
pub fn Diagnostic::to_string(self : Diagnostic) -> String {
  "\{self.file}:\{self.line}:\{self.col}: error: \{self.message}"
}

///|
/// Internal control flow: the first syntax error aborts parsing.
priv suberror SyntaxFail {
  Fail(Diagnostic)
}

///|
/// Source text with a line table. `\r\n` is normalized to `\n` so offsets,
/// lines and columns do not depend on the platform line endings.
priv struct Src {
  file : String
  chars : Array[Char]
  line_starts : Array[Int32]
  /// The module's symbol table: the name a top-level helper function or
  /// constant has in this file -> the name it has in the generated MoonBit
  /// (`lib__shout`). Only names that are renamed are listed; the module
  /// loader fills it once every module is known, and it travels with the
  /// source when a component of another file is inlined.
  syms : Map[String, String]
}

///|
fn Src::new(file : String, text : String) -> Src {
  let chars : Array[Char] = []
  for c in text {
    if c != '\r' {
      chars.push(c)
    }
  }
  let line_starts = [0]
  for i in 0..<chars.length() {
    if chars[i] == '\n' {
      line_starts.push(i + 1)
    }
  }
  { file, chars, line_starts, syms: Map([]), }
}

///|
fn Src::line_col(self : Src, off : Int32) -> (Int32, Int32) {
  let mut lo = 0
  let mut hi = self.line_starts.length() - 1
  while lo < hi {
    let mid = (lo + hi + 1) / 2
    if self.line_starts[mid] <= off {
      lo = mid
    } else {
      hi = mid - 1
    }
  }
  (lo + 1, off - self.line_starts[lo] + 1)
}

///|
fn Src::diag(self : Src, off : Int32, message : String) -> Diagnostic {
  let (line, col) = self.line_col(off)
  { file: self.file, line, col, message, }
}

///|
fn[T] Src::fail(
  self : Src,
  off : Int32,
  message : String,
) -> T raise SyntaxFail {
  raise Fail(self.diag(off, message))
}

///|
/// `s[start:end]` as a new string (code unit offsets).
fn substr(s : String, start : Int32, end : Int32) -> String {
  s[start:end].to_owned()
}
