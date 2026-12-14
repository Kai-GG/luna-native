///|
#derive(Eq)
priv enum TokKind {
  Ident
  Num
  Str
  Template
  Punct
  /// Already translated MoonBit text (produced by the expression translator).
  Atom
}

///|
priv enum TPart {
  Lit(String)
  Expr(Array[Tok])
}

///|
/// One token of embedded code. `Str` keeps the decoded string value in
/// `text`; `sp` / `nl` record whether whitespace / a newline preceded it.
priv struct Tok {
  kind : TokKind
  text : String
  off : Int32
  nl : Bool
  sp : Bool
  parts : Array[TPart]
}

///|
fn Tok::new(kind : TokKind, text : String, off : Int32) -> Tok {
  { kind, text, off, nl: false, sp: false, parts: [], }
}

///|
fn Tok::is_punct(self : Tok, p : String) -> Bool {
  self.kind == Punct && self.text == p
}

///|
fn Tok::is_ident(self : Tok, name : String) -> Bool {
  self.kind == Ident && self.text == name
}

///|
fn is_ident_start(c : Char) -> Bool {
  let n = c.to_int()
  (n >= 'a'.to_int() && n <= 'z'.to_int()) ||
  (n >= 'A'.to_int() && n <= 'Z'.to_int()) ||
  c == '_' ||
  c == '$' ||
  n > 127
}

///|
fn is_digit(c : Char) -> Bool {
  let n = c.to_int()
  n >= '0'.to_int() && n <= '9'.to_int()
}

///|
fn is_ident_char(c : Char) -> Bool {
  is_ident_start(c) || is_digit(c)
}

///|
fn is_upper(c : Char) -> Bool {
  let n = c.to_int()
  n >= 'A'.to_int() && n <= 'Z'.to_int()
}

///|
fn is_space(c : Char) -> Bool {
  c == ' ' || c == '\t' || c == '\n' || c == '\r'
}

///|
fn hex_value(c : Char) -> Int32 {
  let n = c.to_int()
  if n >= '0'.to_int() && n <= '9'.to_int() {
    n - '0'.to_int()
  } else if n >= 'a'.to_int() && n <= 'f'.to_int() {
    n - 'a'.to_int() + 10
  } else if n >= 'A'.to_int() && n <= 'F'.to_int() {
    n - 'A'.to_int() + 10
  } else {
    -1
  }
}

///|
let punct3 : Array[String] = ["===", "!==", "..."]

///|
let punct2 : Array[String] = [
  "=>", "==", "!=", "<=", ">=", "&&", "||", "??", "?.", "++", "--", "+=", "-=", "*=",
  "/=", "%=", "**", "<<",
]

///|
/// The lexer for embedded code (statements, expressions, type annotations).
/// JSX is parsed by `Parser` straight from the characters; the lexer only
/// refuses JSX where it is not allowed (inside an expression).
priv struct Lexer {
  src : Src
  mut pos : Int32
  /// Whether the previous token can end an operand (so `<` is a comparison
  /// or a generic, never a JSX start).
  mut prev_operand : Bool
  /// Whether whitespace / a newline was skipped by the last `skip_ws`.
  mut saw_space : Bool
  mut saw_newline : Bool
  /// Text of the previous token (to recognize mbt`...` raw templates).
  mut prev_text : String
}

///|
fn Lexer::new(src : Src, pos : Int32) -> Lexer {
  {
    src,
    pos,
    prev_operand: false,
    saw_space: false,
    saw_newline: false,
    prev_text: "",
  }
}

///|
fn Lexer::at_end(self : Lexer) -> Bool {
  self.pos >= self.src.chars.length()
}

///|
fn Lexer::peek(self : Lexer) -> Char {
  self.peek_at(0)
}

///|
fn Lexer::peek_at(self : Lexer, n : Int32) -> Char {
  let i = self.pos + n
  if i < self.src.chars.length() {
    self.src.chars[i]
  } else {
    '\u{0}'
  }
}

///|
fn Lexer::looking_at(self : Lexer, s : String) -> Bool {
  let mut i = 0
  for c in s {
    if self.peek_at(i) != c {
      return false
    }
    i = i + 1
  }
  true
}

///|
fn[T] Lexer::fail(
  self : Lexer,
  off : Int32,
  message : String,
) -> T raise SyntaxFail {
  self.src.fail(off, message)
}

///|
/// Skip whitespace and comments; records whether anything / a newline was
/// skipped in `saw_space` / `saw_newline`.
fn Lexer::skip_ws(self : Lexer) -> Unit raise SyntaxFail {
  self.saw_space = false
  self.saw_newline = false
  while !self.at_end() {
    let c = self.peek()
    if c == '\n' {
      self.saw_newline = true
      self.saw_space = true
      self.pos = self.pos + 1
    } else if is_space(c) {
      self.saw_space = true
      self.pos = self.pos + 1
    } else if c == '/' && self.peek_at(1) == '/' {
      self.saw_space = true
      while !self.at_end() && self.peek() != '\n' {
        self.pos = self.pos + 1
      }
    } else if c == '/' && self.peek_at(1) == '*' {
      let start = self.pos
      self.saw_space = true
      self.pos = self.pos + 2
      let mut closed = false
      while !self.at_end() {
        if self.peek() == '*' && self.peek_at(1) == '/' {
          self.pos = self.pos + 2
          closed = true
          break
        }
        if self.peek() == '\n' {
          self.saw_newline = true
        }
        self.pos = self.pos + 1
      }
      if !closed {
        self.fail(start, "unterminated block comment")
      }
    } else {
      break
    }
  }
}

///|
/// The identifier starting at the current position (without consuming it).
fn Lexer::peek_word(self : Lexer) -> String {
  let sb = StringBuilder()
  let mut i = 0
  if !is_ident_start(self.peek()) {
    return ""
  }
  while is_ident_char(self.peek_at(i)) {
    sb.write_char(self.peek_at(i))
    i = i + 1
  }
  sb.to_string()
}

///|
fn Lexer::lex_escape(self : Lexer, sb : StringBuilder) -> Unit raise SyntaxFail {
  // The backslash is already consumed.
  let start = self.pos - 1
  let c = self.peek()
  self.pos = self.pos + 1
  match c {
    'n' => sb.write_char('\n')
    't' => sb.write_char('\t')
    'r' => sb.write_char('\r')
    'b' => sb.write_char('\u{8}')
    'f' => sb.write_char('\u{c}')
    'v' => sb.write_char('\u{b}')
    '0' => sb.write_char('\u{0}')
    '\n' => ()
    'x' => {
      let h1 = hex_value(self.peek())
      let h2 = hex_value(self.peek_at(1))
      if h1 < 0 || h2 < 0 {
        self.fail(start, "invalid \\x escape in string")
      }
      self.pos = self.pos + 2
      sb.write_char((h1 * 16 + h2).unsafe_to_char())
    }
    'u' =>
      if self.peek() == '{' {
        self.pos = self.pos + 1
        let mut v = 0
        let mut n = 0
        while self.peek() != '}' {
          let h = hex_value(self.peek())
          if h < 0 || self.at_end() {
            self.fail(start, "invalid \\u{...} escape in string")
          }
          v = v * 16 + h
          n = n + 1
          self.pos = self.pos + 1
        }
        self.pos = self.pos + 1
        if n == 0 || v > 0x10FFFF {
          self.fail(start, "invalid \\u{...} escape in string")
        }
        sb.write_char(v.unsafe_to_char())
      } else {
        let mut v = 0
        for k in 0..<4 {
          let h = hex_value(self.peek_at(k))
          if h < 0 {
            self.fail(start, "invalid \\u escape in string")
          }
          v = v * 16 + h
        }
        self.pos = self.pos + 4
        // Surrogate pairs (😀) are combined.
        if v >= 0xD800 &&
          v <= 0xDBFF &&
          self.peek() == '\\' &&
          self.peek_at(1) == 'u' {
          let mut lo = 0
          let mut ok = true
          for k in 0..<4 {
            let h = hex_value(self.peek_at(2 + k))
            if h < 0 {
              ok = false
            }
            lo = lo * 16 + h
          }
          if ok && lo >= 0xDC00 && lo <= 0xDFFF {
            self.pos = self.pos + 6
            v = 0x10000 + (v - 0xD800) * 0x400 + (lo - 0xDC00)
          }
        }
        if v >= 0xD800 && v <= 0xDFFF {
          self.fail(start, "lone surrogate in string escape")
        }
        sb.write_char(v.unsafe_to_char())
      }
    _ => sb.write_char(c)
  }
}

///|
fn Lexer::lex_string(self : Lexer) -> Tok raise SyntaxFail {
  let start = self.pos
  let quote = self.peek()
  self.pos = self.pos + 1
  let sb = StringBuilder()
  while true {
    if self.at_end() || self.peek() == '\n' {
      self.fail(start, "unterminated string literal")
    }
    let c = self.peek()
    self.pos = self.pos + 1
    if c == quote {
      break
    }
    if c == '\\' {
      self.lex_escape(sb)
    } else {
      sb.write_char(c)
    }
  }
  Tok::new(Str, sb.to_string(), start)
}

///|
fn Lexer::lex_template(
  self : Lexer,
  raw~ : Bool = false,
) -> Tok raise SyntaxFail {
  let start = self.pos
  self.pos = self.pos + 1
  let parts : Array[TPart] = []
  let sb = StringBuilder()
  while true {
    if self.at_end() {
      self.fail(start, "unterminated template literal")
    }
    let c = self.peek()
    self.pos = self.pos + 1
    if c == '`' {
      break
    }
    if c == '\\' && raw {
      // Raw (MoonBit) templates keep every escape verbatim except \`.
      if self.peek() == '`' {
        sb.write_char('`')
      } else {
        sb.write_char('\\')
        sb.write_char(self.peek())
      }
      self.pos = self.pos + 1
    } else if c == '\\' {
      self.lex_escape(sb)
    } else if c == '$' && self.peek() == '{' {
      self.pos = self.pos + 1
      parts.push(Lit(sb.to_string()))
      sb.reset()
      let saved = self.prev_operand
      self.prev_operand = false
      let toks = self.lex_until('}', start)
      self.prev_operand = saved
      parts.push(Expr(toks))
    } else {
      sb.write_char(c)
    }
  }
  parts.push(Lit(sb.to_string()))
  { ..Tok::new(Template, "", start), parts, }
}

///|
fn Lexer::lex_number(self : Lexer) -> Tok {
  let start = self.pos
  let sb = StringBuilder()
  if self.peek() == '0' && (self.peek_at(1) == 'x' || self.peek_at(1) == 'X') {
    sb.write_char('0')
    sb.write_char('x')
    self.pos = self.pos + 2
    while hex_value(self.peek()) >= 0 || self.peek() == '_' {
      sb.write_char(self.peek())
      self.pos = self.pos + 1
    }
    return Tok::new(Num, sb.to_string(), start)
  }
  while is_digit(self.peek()) || self.peek() == '_' {
    sb.write_char(self.peek())
    self.pos = self.pos + 1
  }
  if self.peek() == '.' && is_digit(self.peek_at(1)) {
    sb.write_char('.')
    self.pos = self.pos + 1
    while is_digit(self.peek()) || self.peek() == '_' {
      sb.write_char(self.peek())
      self.pos = self.pos + 1
    }
  }
  if (self.peek() == 'e' || self.peek() == 'E') &&
    (
      is_digit(self.peek_at(1)) ||
      (
        (self.peek_at(1) == '-' || self.peek_at(1) == '+') &&
        is_digit(self.peek_at(2))
      )
    ) {
    sb.write_char('e')
    self.pos = self.pos + 1
    if self.peek() == '-' || self.peek() == '+' {
      sb.write_char(self.peek())
      self.pos = self.pos + 1
    }
    while is_digit(self.peek()) {
      sb.write_char(self.peek())
      self.pos = self.pos + 1
    }
  }
  Tok::new(Num, sb.to_string(), start)
}

///|
let non_operand_keywords : Array[String] = [
  "return", "typeof", "in", "of", "new", "else", "case", "void", "delete", "yield",
  "await",
]

///|
/// Lex one token at the current position (whitespace already skipped).
fn Lexer::next_tok(self : Lexer) -> Tok raise SyntaxFail {
  let start = self.pos
  let c = self.peek()
  let tok = if is_ident_start(c) {
    let w = self.peek_word()
    self.pos = self.pos + w.length()
    Tok::new(Ident, w, start)
  } else if is_digit(c) || (c == '.' && is_digit(self.peek_at(1))) {
    if c == '.' {
      // ".5" -> "0.5"
      self.pos = self.pos + 1
      let sb = StringBuilder()
      sb.write_string("0.")
      while is_digit(self.peek()) {
        sb.write_char(self.peek())
        self.pos = self.pos + 1
      }
      Tok::new(Num, sb.to_string(), start)
    } else {
      self.lex_number()
    }
  } else if c == '"' || c == '\'' {
    self.lex_string()
  } else if c == '`' {
    self.lex_template(raw=self.prev_text == "mbt")
  } else {
    if c == '<' && !self.prev_operand {
      let n = self.peek_at(1)
      if is_upper(n) || n == '>' {
        self.fail(
          start, "JSX is not supported inside expressions; use <Show> / <For> for conditional and repeated UI",
        )
      }
    }
    let mut found = ""
    for p in punct3 {
      if found == "" && self.looking_at(p) {
        found = p
      }
    }
    for p in punct2 {
      if found == "" && self.looking_at(p) {
        found = p
      }
    }
    if found == "" {
      found = c.to_string()
    }
    self.pos = self.pos + found.length()
    Tok::new(Punct, found, start)
  }
  self.prev_operand = match tok.kind {
    Ident => !non_operand_keywords.contains(tok.text)
    Num | Str | Template | Atom => true
    Punct => tok.text == ")" || tok.text == "]"
  }
  self.prev_text = tok.text
  { ..tok, nl: self.saw_newline, sp: self.saw_space, }
}

///|
fn closer_of(open : Char) -> Char {
  match open {
    '(' => ')'
    '[' => ']'
    '{' => '}'
    _ => '\u{0}'
  }
}

///|
/// Lex tokens up to the matching `closer` at depth 0 (consumed, not
/// returned). `open_off` locates the opening bracket for error messages.
fn Lexer::lex_until(
  self : Lexer,
  closer : Char,
  open_off : Int32,
) -> Array[Tok] raise SyntaxFail {
  let out : Array[Tok] = []
  let stack : Array[Char] = []
  while true {
    self.skip_ws()
    if self.at_end() {
      self.fail(open_off, "unclosed '\{closer_of_open(closer)}'")
    }
    let c = self.peek()
    if stack.is_empty() && c == closer {
      self.pos = self.pos + 1
      self.prev_operand = true
      break
    }
    let t = self.next_tok()
    if t.kind == Punct && t.text.length() == 1 {
      let ch = t.text[0].unsafe_to_char()
      if ch == '(' || ch == '[' || ch == '{' {
        stack.push(closer_of(ch))
      } else if ch == ')' || ch == ']' || ch == '}' {
        match stack.pop() {
          Some(expected) =>
            if expected != ch {
              self.fail(t.off, "mismatched '\{ch}', expected '\{expected}'")
            }
          None => self.fail(t.off, "unexpected '\{ch}'")
        }
      }
    }
    out.push(t)
  }
  out
}

///|
fn closer_of_open(closer : Char) -> Char {
  match closer {
    ')' => '('
    ']' => '['
    '}' => '{'
    _ => closer
  }
}

///|
let continuation_ops : Array[String] = [
  "=", "=>", ",", ".", "?", ":", "+", "-", "*", "/", "%", "&", "|", "&&", "||", "??",
  "?.", "<", ">", "<=", ">=", "==", "!=", "===", "!==", "(", "[", "{", "...", "**",
  "<<", "+=", "-=", "*=", "/=", "%=", "!",
]

///|
let continuation_starts : Array[String] = [
  ".", "?", ":", "+", "*", "/", "%", "&", "|", "&&", "||", "??", "?.", "=", "=>",
  "==", "!=", "===", "!==", "<", ">", "<=", ">=", ")", "]", "**", "<<", "+=", "-=",
  "*=", "/=", "%=",
]

///|
/// Lex the tokens of one statement. It ends at a `;` (consumed), at the `}`
/// that closes the enclosing block (not consumed), or at a newline when the
/// next token cannot continue the statement.
fn Lexer::lex_stmt(self : Lexer) -> Array[Tok] raise SyntaxFail {
  let out : Array[Tok] = []
  let stack : Array[Char] = []
  while true {
    self.skip_ws()
    if self.at_end() {
      break
    }
    let c = self.peek()
    if stack.is_empty() {
      if c == ';' {
        self.pos = self.pos + 1
        break
      }
      if c == '}' {
        break
      }
    }
    let save = self.pos
    let save_prev = self.prev_operand
    let nl = self.saw_newline
    let t = self.next_tok()
    if stack.is_empty() && nl && out.length() > 0 {
      let prev = out[out.length() - 1]
      let prev_continues = prev.kind == Punct &&
        continuation_ops.contains(prev.text)
      let next_continues = (
          t.kind == Punct && continuation_starts.contains(t.text)
        ) ||
        t.is_ident("else")
      if !prev_continues && !next_continues {
        self.pos = save
        self.prev_operand = save_prev
        break
      }
    }
    if t.kind == Punct && t.text.length() == 1 {
      let ch = t.text[0].unsafe_to_char()
      if ch == '(' || ch == '[' || ch == '{' {
        stack.push(closer_of(ch))
      } else if ch == ')' || ch == ']' || ch == '}' {
        match stack.pop() {
          Some(expected) =>
            if expected != ch {
              self.fail(t.off, "mismatched '\{ch}', expected '\{expected}'")
            }
          None => self.fail(t.off, "unexpected '\{ch}'")
        }
      }
    }
    out.push(t)
  }
  match stack.pop() {
    Some(expected) =>
      self.fail(
        self.pos,
        "unclosed '\{closer_of_open(expected)}' (expected '\{expected}')",
      )
    None => ()
  }
  out
}
