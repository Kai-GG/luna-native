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
    if out.length() == 0 && stack.is_empty() && t.is_punct("(") {
      // `{(cond ? <A /> : <B />)}`: a parenthesized conditional
      match self.try_parenthesized_cond() {
        Some(el) => {
          self.expect('}', "'}' to end the conditional")
          return Some(Element(el))
        }
        None => ()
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
    if stack.is_empty() && (t.is_punct("?") || t.is_punct("&&")) {
      let jsx_ahead = if t.text == "?" {
        self.ternary_branch_ahead()
      } else {
        self.jsx_start_ahead()
      }
      if jsx_ahead {
        let el = self.parse_cond_rest(out, t)
        self.expect('}', "'}' to end the conditional")
        return Some(Element(el))
      }
    }
    out.push(t)
  }
  Some(Expr(out, open_off))
}

///|
/// After the `(` that opens a `{...}` child: the conditional it wraps, when the
/// parentheses hold one (`(a ? <A /> : <B />)`, `(a && <A />)`, nested
/// conditionals included) and nothing else. Anything else is an ordinary
/// expression: the position is restored and `None` is returned.
fn Parser::try_parenthesized_cond(self : Parser) -> ElementNode? {
  let lx = self.lx
  let save = lx.pos
  let save_operand = lx.prev_operand
  let r : ElementNode? = self.parenthesized_cond() catch { _ => None }
  if r is None {
    lx.pos = save
    lx.prev_operand = save_operand
  }
  r
}

///|
fn Parser::parenthesized_cond(self : Parser) -> ElementNode? raise SyntaxFail {
  let el = self.parse_nested_cond("conditional")
  let lx = self.lx
  lx.skip_ws()
  if lx.peek() == ')' {
    lx.pos = lx.pos + 1
    Some(el)
  } else {
    None
  }
}

///|
/// Whether JSX starts here: `<`, or `(` and then `<`. The position is kept.
fn Parser::jsx_start_ahead(self : Parser) -> Bool raise SyntaxFail {
  let lx = self.lx
  let save = lx.pos
  lx.skip_ws()
  let mut r = lx.peek() == '<'
  if lx.peek() == '(' {
    lx.pos = lx.pos + 1
    lx.skip_ws()
    r = lx.peek() == '<'
    if !r {
      // `(cond ? <A /> : <B />)`: a parenthesized nested conditional
      let operand = lx.prev_operand
      r = self.try_parenthesized_cond() is Some(_)
      lx.prev_operand = operand
    }
  }
  lx.pos = save
  r
}

///|
/// After a `?` of a `{...}` child: whether the then branch is JSX
/// (`<A />`, `(<A />)`) or `null` followed by a JSX else branch. Ordinary
/// ternaries of text, like `{a ? "x" : "y"}`, stay expressions. The position is
/// kept.
fn Parser::ternary_branch_ahead(self : Parser) -> Bool raise SyntaxFail {
  let lx = self.lx
  if self.jsx_start_ahead() {
    return true
  }
  let save = lx.pos
  lx.skip_ws()
  let w = lx.peek_word()
  let mut r = false
  if w == "null" || w == "undefined" || w == "false" {
    lx.pos = lx.pos + w.length()
    lx.skip_ws()
    if lx.peek() == ':' {
      lx.pos = lx.pos + 1
      r = self.jsx_start_ahead()
    }
  }
  lx.pos = save
  r
}

///|
/// Whether one of `ops` occurs outside any bracket in `toks`.
fn has_toplevel_op(toks : Array[Tok], ops : Array[String]) -> Bool {
  let mut depth = 0
  for t in toks {
    if t.kind == Punct {
      if t.text == "(" || t.text == "[" || t.text == "{" {
        depth = depth + 1
      } else if t.text == ")" || t.text == "]" || t.text == "}" {
        depth = depth - 1
      } else if depth == 0 && ops.contains(t.text) {
        return true
      }
    }
  }
  false
}

///|
/// `<Show when={cond} fallback={...}>then</Show>`: what a conditional
/// `cond ? <A /> : <B />` / `cond && <A />` in a `{...}` child lowers to, so it
/// takes exactly the `<Show>` code path (`Runtime::show`).
fn cond_show(
  cond : Array[Tok],
  then_el : ElementNode,
  else_el : ElementNode?,
) -> ElementNode {
  let off = cond[0].off
  let attrs : Array[Attr] = [{ name: "when", off, value: Expr(cond), }]
  match else_el {
    Some(e) => attrs.push({ name: "fallback", off, value: Jsx(e), })
    None => ()
  }
  { tag: "Show", tag_off: off, attrs, children: [Element(then_el)], }
}

///|
/// One branch of a conditional: JSX, `null` (`None`), a parenthesized
/// branch, or a nested conditional (`b ? <X /> : <Y />`).
fn Parser::parse_branch(
  self : Parser,
  what : String,
  allow_chain : Bool,
) -> ElementNode? raise SyntaxFail {
  let lx = self.lx
  lx.skip_ws()
  let off = lx.pos
  if lx.peek() == '<' {
    return Some(self.parse_element())
  }
  if lx.peek() == '(' {
    lx.pos = lx.pos + 1
    // the parentheses delimit a nested conditional, also after `&&`
    let inner = self.parse_branch(what, true)
    lx.skip_ws()
    self.expect(')', "')' to close the parenthesized \{what}")
    return inner
  }
  let w = lx.peek_word()
  if w == "null" || w == "undefined" || w == "false" {
    lx.pos = lx.pos + w.length()
    return None
  }
  if allow_chain {
    return Some(self.parse_nested_cond(what))
  }
  self.fail(
    off,
    "the \{what} must be JSX (an element or a <>fragment</>), e.g. cond && <Text>Yes</Text>",
  )
}

///|
/// A conditional inside a branch: the condition tokens up to a `?` / `&&`
/// that is followed by JSX.
fn Parser::parse_nested_cond(
  self : Parser,
  what : String,
) -> ElementNode raise SyntaxFail {
  let lx = self.lx
  lx.prev_operand = false
  let start = lx.pos
  let out : Array[Tok] = []
  let stack : Array[Char] = []
  while true {
    lx.skip_ws()
    if lx.at_end() {
      self.fail(start, "unclosed conditional")
    }
    let c = lx.peek()
    if stack.is_empty() && (c == '}' || c == ')' || c == ':') {
      self.fail(
        start,
        "the \{what} of a conditional must be JSX (an element or a <>fragment</>), null, or another conditional such as cond ? <A /> : <B />",
      )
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
    if stack.is_empty() && (t.is_punct("?") || t.is_punct("&&")) {
      let jsx_ahead = if t.text == "?" {
        self.ternary_branch_ahead()
      } else {
        self.jsx_start_ahead()
      }
      if jsx_ahead {
        return self.parse_cond_rest(out, t)
      }
    }
    out.push(t)
  }
  abort("unreachable")
}

///|
/// The branches of a conditional after its condition `cond` and the operator
/// `op` (`?` or `&&`) that was just read.
fn Parser::parse_cond_rest(
  self : Parser,
  cond : Array[Tok],
  op : Tok,
) -> ElementNode raise SyntaxFail {
  let lx = self.lx
  if cond.length() == 0 {
    self.fail(op.off, "'\{op.text}' needs a condition on its left")
  }
  if op.text == "&&" {
    if has_toplevel_op(cond, ["||", "??", "?"]) {
      self.fail(
        op.off,
        "wrap the condition in parentheses: (a || b) && <Text>...</Text>",
      )
    }
    match self.parse_branch("right side of '&&'", false) {
      Some(el) => return cond_show(cond, el, None)
      None =>
        self.fail(
          op.off,
          "'&&' needs JSX on its right: cond && <Text>...</Text>",
        )
    }
  }
  let then_el = self.parse_branch("then branch", true)
  lx.skip_ws()
  if lx.peek() != ':' {
    self.fail(
      lx.pos,
      "a conditional needs an else branch: cond ? <A /> : <B />, or cond ? <A /> : null",
    )
  }
  lx.pos = lx.pos + 1
  let else_el = self.parse_branch("else branch", true)
  match (then_el, else_el) {
    (Some(t), e) => cond_show(cond, t, e)
    (None, Some(e)) => {
      // `cond ? null : <B />` shows B while the condition is false
      let inv : Array[Tok] = [
        Tok::new(Punct, "!", cond[0].off),
        Tok::new(Punct, "(", cond[0].off),
      ]
      for t in cond {
        inv.push(t)
      }
      inv.push(Tok::new(Punct, ")", cond[0].off))
      cond_show(inv, e, None)
    }
    (None, None) =>
      self.fail(op.off, "both branches of the conditional are empty")
  }
}

///|
/// Whether a module specifier names another source file (as opposed to a
/// package like `"luna"`, which is accepted and ignored).
fn is_relative_spec(spec : String) -> Bool {
  spec.has_prefix("./") || spec.has_prefix("../")
}

///|
/// `import { A, B as C } from "./x.luna.tsx"` / `import D from "./x"`: the
/// tokens of one import statement. Imports of packages (`"luna"`), type-only
/// imports and bare `import "x"` are ignored (`None`).
fn Parser::parse_import(
  self : Parser,
  toks : Array[Tok],
) -> ImportDecl? raise SyntaxFail {
  let n = toks.length()
  // `import "x"` (side effects only) names nothing to bind
  if n <= 2 || toks[n - 1].kind != Str {
    return None
  }
  let spec_tok = toks[n - 1]
  if !is_relative_spec(spec_tok.text) {
    return None
  }
  if toks[1].is_ident("type") && !(n > 2 && toks[2].is_ident("from")) {
    return None
  }
  if n < 4 || !toks[n - 2].is_ident("from") {
    self.fail(
      toks[0].off,
      "an import of another file needs a clause: import { Name } from \"\{spec_tok.text}\"",
    )
  }
  let names : Array[ImportName] = []
  let end = n - 2
  let mut i = 1
  while i < end {
    let t = toks[i]
    if t.kind == Ident {
      names.push({
        imported: "default",
        local_name: t.text,
        off: t.off,
        is_default: true,
      })
      i = i + 1
    } else if t.is_punct("*") {
      self.fail(
        t.off,
        "namespace imports (import * as ns) are not supported; import the components by name: import { Name } from \"\{spec_tok.text}\"",
      )
    } else if t.is_punct("{") {
      i = i + 1
      while i < end && !toks[i].is_punct("}") {
        let a = toks[i]
        if a.kind != Ident {
          self.fail(a.off, "expected a name in the import list")
        }
        if i + 2 < end && toks[i + 1].is_ident("as") {
          let b = toks[i + 2]
          if b.kind != Ident {
            self.fail(b.off, "expected a local name after 'as'")
          }
          if a.text == "default" {
            names.push({
              imported: "default",
              local_name: b.text,
              off: a.off,
              is_default: true,
            })
          } else {
            names.push({
              imported: a.text,
              local_name: b.text,
              off: a.off,
              is_default: false,
            })
          }
          i = i + 3
        } else {
          if a.text == "default" {
            self.fail(
              a.off,
              "import the default export with a name: import { default as Name }",
            )
          }
          names.push({
            imported: a.text,
            local_name: a.text,
            off: a.off,
            is_default: false,
          })
          i = i + 1
        }
        if i < end && toks[i].is_punct(",") {
          i = i + 1
        } else if i < end && !toks[i].is_punct("}") {
          self.fail(toks[i].off, "expected ',' or '}' in the import list")
        }
      }
      if i >= end {
        self.fail(t.off, "unclosed '{' in the import")
      }
      i = i + 1
    } else if t.is_punct(",") {
      i = i + 1
    } else {
      self.fail(t.off, "unexpected '\{t.text}' in the import")
    }
  }
  if names.length() == 0 {
    return None
  }
  Some({ spec: spec_tok.text, spec_off: spec_tok.off, names, })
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
      match self.parse_import(lx.lex_stmt()) {
        Some(d) => items.push(Import(d))
        None => ()
      }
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
      name, name_off, is_default, exported, params, body_off,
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
  exported : Bool,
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
      return {
        name,
        off: name_off,
        is_default,
        exported: exported || is_default,
        src: self.src(),
        ns: Map([]),
        params,
        body: stmts,
        root,
      }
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
