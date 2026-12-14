///|
/// Token texts of `text` (strings are shown as "value", templates as `...`).
fn lex_all(text : String) -> String {
  let lx = Lexer::new(Src::new("t.tsx", text), 0)
  let out : Array[String] = []
  try {
    while true {
      lx.skip_ws()
      if lx.at_end() {
        break
      }
      let t = lx.next_tok()
      out.push(
        match t.kind {
          Str => "\"\{t.text}\""
          Template => "`\{t.parts.length()} parts`"
          _ => t.text
        },
      )
    }
    out.join(" ")
  } catch {
    Fail(d) => d.to_string()
  }
}

///|
test "identifiers, numbers and operators" {
  inspect(
    lex_all("a === b !== c => d ... e ?? f ?. g <= h >= i && j || k"),
    content="a === b !== c => d ... e ?? f ?. g <= h >= i && j || k",
  )
  inspect(
    lex_all("1_000 0.5 .5 1e3 2.5e-3 0xFF"),
    content="1_000 0.5 0.5 1e3 2.5e-3 0xFF",
  )
}

///|
test "comments are skipped" {
  inspect(lex_all("a // line\n b /* block\n spans */ c"), content="a b c")
  inspect(
    lex_all("a /* never closed"),
    content="t.tsx:1:3: error: unterminated block comment",
  )
}

///|
test "string escapes are decoded" {
  inspect(
    lex_all("\"a\\nb\" 'it\\'s' \"\\u{1F319}\" \"\\x41\\u0042\""),
    content="\"a\nb\" \"it's\" \"\u{1F319}\" \"AB\"",
  )
  // A surrogate pair is one character.
  inspect(lex_all("\"\\uD83C\\uDF19\""), content="\"\u{1F319}\"")
  inspect(
    lex_all("\"open"),
    content="t.tsx:1:1: error: unterminated string literal",
  )
  inspect(
    lex_all("\"bad \\xZZ\""),
    content="t.tsx:1:6: error: invalid \\x escape in string",
  )
}

///|
test "template literals keep their expressions" {
  inspect(lex_all("`a ${b} c ${d + `e ${f}`}`"), content="`5 parts`")
  inspect(
    lex_all("`never closed"),
    content="t.tsx:1:1: error: unterminated template literal",
  )
}

///|
test "JSX inside an expression is refused, comparisons are not" {
  inspect(lex_all("a < b"), content="a < b")
  inspect(lex_all("Array<Todo>"), content="Array < Todo >")
  inspect(
    lex_all("x = <Text/>"),
    content="t.tsx:1:5: error: JSX is not supported inside expressions; use <Show> / <For> for conditional and repeated UI",
  )
}

///|
test "statements end at semicolons and at newlines that cannot continue them" {
  let src = Src::new(
    "t.tsx", "const a = 1\nconst b =\n  2;\nfoo()\n  .bar()\nelse",
  )
  let lx = Lexer::new(src, 0)
  let stmts : Array[String] = []
  try {
    while !lx.at_end() {
      let toks = lx.lex_stmt()
      if toks.length() > 0 {
        stmts.push(toks.map(fn(t) { t.text }).join(" "))
      } else {
        break
      }
    }
  } catch {
    Fail(d) => stmts.push(d.to_string())
  }
  inspect(
    stmts.join("|"),
    content="const a = 1|const b = 2|foo ( ) . bar ( ) else",
  )
}

///|
test "line and column are 1-based and count characters" {
  let src = Src::new("f.tsx", "ab\ncd\r\nef")
  assert_eq(src.line_col(0), (1, 1))
  assert_eq(src.line_col(3), (2, 1))
  assert_eq(src.line_col(6), (3, 1))
  assert_eq(src.line_col(7), (3, 2))
}
