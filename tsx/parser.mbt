///|
priv struct Parser {
  lx : Lexer
}

///|
fn Parser::new(src : Src) -> Parser {
  { lx: Lexer::new(src, 0), }
}

///|
fn Parser::src(self : Parser) -> Src {
  self.lx.src
}

///|
fn[T] Parser::fail(
  self : Parser,
  off : Int32,
  message : String,
) -> T raise SyntaxFail {
  self.lx.src.fail(off, message)
}

///|
fn Parser::expect(
  self : Parser,
  c : Char,
  what : String,
) -> Unit raise SyntaxFail {
  self.lx.skip_ws()
  if self.lx.peek() != c {
    let found = if self.lx.at_end() {
      "end of file"
    } else {
      "'\{self.lx.peek()}'"
    }
    self.fail(self.lx.pos, "expected \{what}, found \{found}")
  }
  self.lx.pos = self.lx.pos + 1
}

///|
fn Parser::read_name(self : Parser, allow_dash : Bool) -> String {
  let sb = StringBuilder()
  while !self.lx.at_end() {
    let c = self.lx.peek()
    if is_ident_char(c) || c == '.' || (allow_dash && (c == '-' || c == ':')) {
      sb.write_char(c)
      self.lx.pos = self.lx.pos + 1
    } else {
      break
    }
  }
  sb.to_string()
}

///|
fn decode_entity(name : String) -> String? {
  match name {
    "amp" => Some("&")
    "lt" => Some("<")
    "gt" => Some(">")
    "quot" => Some("\"")
    "apos" => Some("'")
    "nbsp" => Some("\u{a0}")
    "copy" => Some("\u{a9}")
    "reg" => Some("\u{ae}")
    "hellip" => Some("\u{2026}")
    "mdash" => Some("\u{2014}")
    "ndash" => Some("\u{2013}")
    "middot" => Some("\u{b7}")
    "times" => Some("\u{d7}")
    "bull" => Some("\u{2022}")
    "larr" => Some("\u{2190}")
    "rarr" => Some("\u{2192}")
    _ => {
      let cs = name.to_array()
      if cs.length() >= 2 && cs[0] == '#' {
        let mut v = 0
        let mut ok = true
        if cs[1] == 'x' || cs[1] == 'X' {
          if cs.length() == 2 {
            ok = false
          }
          for i in 2..<cs.length() {
            let h = hex_value(cs[i])
            if h < 0 {
              ok = false
            } else {
              v = v * 16 + h
            }
          }
        } else {
          for i in 1..<cs.length() {
            if is_digit(cs[i]) {
              v = v * 10 + (cs[i].to_int() - '0'.to_int())
            } else {
              ok = false
            }
          }
        }
        if ok && v > 0 && v <= 0x10FFFF && !(v >= 0xD800 && v <= 0xDFFF) {
          Some(v.unsafe_to_char().to_string())
        } else {
          None
        }
      } else {
        None
      }
    }
  }
}

///|
/// Replace `&name;` entities; unknown entities stay as written.
fn decode_entities(s : String) -> String {
  let cs = s.to_array()
  let sb = StringBuilder()
  let mut i = 0
  while i < cs.length() {
    if cs[i] == '&' {
      let mut j = i + 1
      while j < cs.length() &&
            j - i <= 10 &&
            cs[j] != ';' &&
            cs[j] != '&' &&
            !is_space(cs[j]) {
        j = j + 1
      }
      if j < cs.length() && cs[j] == ';' {
        let name = StringBuilder()
        for k in (i + 1)..<j {
          name.write_char(cs[k])
        }
        match decode_entity(name.to_string()) {
          Some(r) => {
            sb.write_string(r)
            i = j + 1
            continue
          }
          None => ()
        }
      }
    }
    sb.write_char(cs[i])
    i = i + 1
  }
  sb.to_string()
}

///|
/// JSX whitespace: lines are trimmed (leading space except on the first line,
/// trailing space except on the last), empty lines dropped, the rest joined
/// by a single space.
fn condense_jsx_text(raw : String) -> String {
  let lines : Array[Array[Char]] = [[]]
  for c in raw {
    if c == '\n' {
      lines.push([])
    } else if c == '\t' {
      lines[lines.length() - 1].push(' ')
    } else {
      lines[lines.length() - 1].push(c)
    }
  }
  let kept : Array[String] = []
  let n = lines.length()
  for i in 0..<n {
    let line = lines[i]
    let mut a = 0
    let mut b = line.length()
    if i > 0 {
      while a < b && line[a] == ' ' {
        a = a + 1
      }
    }
    if i < n - 1 {
      while b > a && line[b - 1] == ' ' {
        b = b - 1
      }
    }
    if b > a {
      let sb = StringBuilder()
      for k in a..<b {
        sb.write_char(line[k])
      }
      kept.push(sb.to_string())
    }
  }
  decode_entities(kept.join(" "))
}

///|
fn Parser::parse_element(self : Parser) -> ElementNode raise SyntaxFail {
  let lx = self.lx
  let open_off = lx.pos
  lx.pos = lx.pos + 1 // '<'
  lx.skip_ws()
  if lx.peek() == '>' {
    lx.pos = lx.pos + 1
    let children = self.parse_children("", open_off)
    return { tag: "", tag_off: open_off, attrs: [], children, }
  }
  let tag_off = lx.pos
  let tag = self.read_name(false)
  if tag == "" {
    self.fail(tag_off, "expected a tag name after '<'")
  }
  let attrs : Array[Attr] = []
  while true {
    lx.skip_ws()
    if lx.at_end() {
      self.fail(open_off, "unclosed tag <\{tag}>")
    }
    let c = lx.peek()
    if c == '/' {
      lx.pos = lx.pos + 1
      self.expect('>', "'>' after '/'")
      return { tag, tag_off, attrs, children: [], }
    }
    if c == '>' {
      lx.pos = lx.pos + 1
      break
    }
    if c == '{' {
      self.fail(
        lx.pos,
        "spread attributes ({...props}) are not supported; pass each prop explicitly",
      )
    }
    let aoff = lx.pos
    let name = self.read_name(true)
    if name == "" {
      self.fail(aoff, "unexpected '\{c}' in tag <\{tag}>")
    }
    lx.skip_ws()
    if lx.peek() == '=' {
      lx.pos = lx.pos + 1
      lx.skip_ws()
      let vc = lx.peek()
      if vc == '"' || vc == '\'' {
        let start = lx.pos
        lx.pos = lx.pos + 1
        let sb = StringBuilder()
        while true {
          if lx.at_end() {
            self.fail(start, "unterminated attribute string")
          }
          let ch = lx.peek()
          lx.pos = lx.pos + 1
          if ch == vc {
            break
          }
          sb.write_char(ch)
        }
        attrs.push({
          name,
          off: aoff,
          value: Str(decode_entities(sb.to_string())),
        })
      } else if vc == '{' {
        match self.parse_container() {
          Some(Expr(toks, _)) =>
            attrs.push({ name, off: aoff, value: Expr(toks), })
          Some(Element(el)) => attrs.push({ name, off: aoff, value: Jsx(el), })
          Some(Render(_, _, off)) =>
            self.fail(
              off, "a function returning JSX is only allowed as the child of <For>",
            )
          Some(Text(_, off)) => self.fail(off, "unexpected text")
          None => self.fail(aoff, "attribute '\{name}' has an empty expression")
        }
      } else {
        self.fail(
          lx.pos,
          "expected a string or {expression} for attribute '\{name}'",
        )
      }
    } else {
      attrs.push({ name, off: aoff, value: Flag, })
    }
  }
  let children = self.parse_children(tag, open_off)
  { tag, tag_off, attrs, children, }
}

///|
fn Parser::parse_children(
  self : Parser,
  tag : String,
  open_off : Int32,
) -> Array[Node] raise SyntaxFail {
  let lx = self.lx
  let children : Array[Node] = []
  let text = StringBuilder()
  let mut text_off = -1
  let flush = fn() {
    if text.to_string() != "" {
      let t = condense_jsx_text(text.to_string())
      if t != "" {
        children.push(Text(t, text_off))
      }
      text.reset()
    }
  }
  while true {
    if lx.at_end() {
      let shown = if tag == "" { "fragment <>" } else { "<\{tag}>" }
      self.fail(open_off, "unclosed \{shown}: missing its closing tag")
    }
    let c = lx.peek()
    if c == '<' {
      flush()
      if lx.peek_at(1) == '/' {
        let close_off = lx.pos
        lx.pos = lx.pos + 2
        lx.skip_ws()
        let name = self.read_name(false)
        self.expect('>', "'>' to end the closing tag")
        if name != tag {
          let (l, col) = self.src().line_col(open_off)
          let want = if tag == "" { "fragment <>" } else { "<\{tag}>" }
          let got = if name == "" { "</>" } else { "</\{name}>" }
          self.fail(
            close_off,
            "closing tag \{got} does not match \{want} opened at \{l}:\{col}",
          )
        }
        return children
      }
      children.push(Element(self.parse_element()))
    } else if c == '{' {
      flush()
      match self.parse_container() {
        Some(n) => children.push(n)
        None => ()
      }
    } else {
      if text_off < 0 {
        text_off = lx.pos
      }
      text.write_char(c)
      lx.pos = lx.pos + 1
    }
  }
  children
}

///|
/// `{ ... }` in JSX: an expression, a render function (`(x) => <Row />`), a
/// nested element, or nothing (an empty expression / comment).
fn Parser::parse_container(self : Parser) -> Node? raise SyntaxFail {
  let lx = self.lx
  let open_off = lx.pos
  lx.pos = lx.pos + 1
  lx.skip_ws()
  if lx.peek() == '}' {
    lx.pos = lx.pos + 1
    return None
  }
  if lx.peek() == '<' {
    let el = self.parse_element()
    self.expect('}', "'}' after the element")
    return Some(Element(el))
  }
  lx.prev_operand = false
  let out : Array[Tok] = []
  let stack : Array[Char] = []
  while true {
    lx.skip_ws()
    if lx.at_end() {
      self.fail(open_off, "unclosed '{'")
    }
    if stack.is_empty() && lx.peek() == '}' {
      lx.pos = lx.pos + 1
      break
    }
    let t = lx.next_tok()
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
    if stack.is_empty() && t.is_punct("=>") {
      let save = lx.pos
      lx.skip_ws()
      let mut jsx_next = lx.peek() == '<'
      if lx.peek() == '(' {
        let save2 = lx.pos
        lx.pos = lx.pos + 1
        lx.skip_ws()
        jsx_next = lx.peek() == '<'
        lx.pos = save2
      }
      if jsx_next {
        let mut paren = false
        if lx.peek() == '(' {
          paren = true
          lx.pos = lx.pos + 1
          lx.skip_ws()
        }
        let el = self.parse_element()
        if paren {
          self.expect(')', "')' after the element")
        }
        self.expect('}', "'}' to end the render function")
        return Some(Render(out, el, open_off))
      }
      lx.pos = save
    }
    out.push(t)
  }
  Some(Expr(out, open_off))
}

///|
/// Parse a whole source file.
fn Parser::parse_program(self : Parser) -> Array[TopItem] raise SyntaxFail {
  let lx = self.lx
  let items : Array[TopItem] = []
  while true {
    lx.skip_ws()
    if lx.at_end() {
      break
    }
    if lx.peek() == ';' {
      lx.pos = lx.pos + 1
      continue
    }
    let start = lx.pos
    let word = lx.peek_word()
    if word == "import" {
      ignore(lx.lex_stmt())
      continue
    }
    let mut exported = false
    let mut is_default = false
    if word == "export" {
      exported = true
      lx.pos = lx.pos + 6
      lx.skip_ws()
      if lx.peek_word() == "default" {
        is_default = true
        lx.pos = lx.pos + 7
        lx.skip_ws()
      }
    }
    let kw = lx.peek_word()
    let koff = lx.pos
    if kw == "function" {
      lx.pos = lx.pos + 8
      items.push(self.parse_function(exported, is_default, koff))
    } else if kw == "const" || kw == "let" {
      let toks = lx.lex_stmt()
      items.push(Const(toks, exported))
    } else if kw == "mbt" && lx.peek_at(3) == '`' {
      lx.pos = lx.pos + 3
      let tok = lx.lex_template(raw=true)
      let sb = StringBuilder()
      for p in tok.parts {
        match p {
          Lit(s) => sb.write_string(s)
          Expr(_) =>
            self.fail(
              tok.off,
              "${...} is not allowed in a top-level mbt`...` block",
            )
        }
      }
      items.push(Raw(sb.to_string()))
    } else if kw == "interface" || kw == "type" || kw == "class" || kw == "enum" {
      self.fail(
        koff,
        "TypeScript '\{kw}' declarations are not supported; declare MoonBit types in a top-level mbt`...` block",
      )
    } else {
      self.fail(
        start, "unexpected top-level code; expected 'function', 'const', 'import' or mbt`...`",
      )
    }
  }
  items
}

///|
fn Parser::parse_function(
  self : Parser,
  exported : Bool,
  is_default : Bool,
  kw_off : Int32,
) -> TopItem raise SyntaxFail {
  let lx = self.lx
  lx.skip_ws()
  let name_off = lx.pos
  let name = lx.peek_word()
  if name == "" {
    self.fail(kw_off, "expected a function name after 'function'")
  }
  lx.pos = lx.pos + name.length()
  lx.skip_ws()
  if lx.peek() == '<' {
    self.fail(lx.pos, "generic functions are not supported")
  }
  let open_off = lx.pos
  self.expect('(', "'(' after the function name")
  let params = lx.lex_until(')', open_off)
  lx.skip_ws()
  let ret : Array[Tok] = []
  if lx.peek() == ':' {
    lx.pos = lx.pos + 1
    lx.prev_operand = false
    while true {
      lx.skip_ws()
      if lx.at_end() || lx.peek() == '{' {
        break
      }
      ret.push(lx.next_tok())
    }
  }
  let body_off = lx.pos
  self.expect('{', "'{' to start the function body")
  if is_upper(name[0].unsafe_to_char()) {
    let comp = self.parse_component_body(
      name, name_off, is_default, params, body_off,
    )
    TopItem::Component(comp)
  } else {
    let body = lx.lex_until('}', body_off)
    TopItem::Func({ name, off: name_off, exported, params, ret, body, })
  }
}

///|
fn Parser::parse_component_body(
  self : Parser,
  name : String,
  name_off : Int32,
  is_default : Bool,
  params : Array[Tok],
  body_off : Int32,
) -> Component raise SyntaxFail {
  let lx = self.lx
  let stmts : Array[Array[Tok]] = []
  while true {
    lx.skip_ws()
    if lx.at_end() {
      self.fail(body_off, "unclosed '{' in component \{name}")
    }
    if lx.peek() == '}' {
      self.fail(
        name_off,
        "component \{name} has no 'return <...>' statement; a component must return JSX",
      )
    }
    if lx.peek() == ';' {
      lx.pos = lx.pos + 1
      continue
    }
    if lx.peek_word() == "return" {
      lx.pos = lx.pos + 6
      lx.skip_ws()
      let mut paren = false
      if lx.peek() == '(' {
        paren = true
        lx.pos = lx.pos + 1
        lx.skip_ws()
      }
      if lx.peek() != '<' {
        self.fail(lx.pos, "component \{name} must return a JSX element")
      }
      let root = self.parse_element()
      if paren {
        self.expect(')', "')' after the returned element")
      }
      lx.skip_ws()
      if lx.peek() == ';' {
        lx.pos = lx.pos + 1
      }
      lx.skip_ws()
      if lx.peek() != '}' {
        self.fail(
          lx.pos,
          "unexpected code after the 'return' of component \{name}",
        )
      }
      lx.pos = lx.pos + 1
      return { name, off: name_off, is_default, params, body: stmts, root, }
    }
    let toks = lx.lex_stmt()
    if toks.length() > 0 {
      stmts.push(toks)
    }
  }
  abort("unreachable")
}

///|
fn parse_source(src : Src) -> Array[TopItem] raise SyntaxFail {
  Parser::new(src).parse_program()
}
