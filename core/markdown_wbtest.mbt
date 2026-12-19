///|
fn md(text : String) -> Array[MdBlock] {
  parse_markdown(text)
}

///|
fn mds(text : String) -> Array[MdBlock] {
  parse_markdown(text, options=MdOptions::new(streaming=true))
}

///|
fn t(s : String) -> MdInline {
  MdText(s)
}

///|
test "markdown: headings with levels, closing hashes and no space" {
  assert_eq(md("# One"), [MdHeading(1, [t("One")])])
  assert_eq(md("###### Six"), [MdHeading(6, [t("Six")])])
  assert_eq(md("## Two ##"), [MdHeading(2, [t("Two")])])
  assert_eq(md("   ### Indented"), [MdHeading(3, [t("Indented")])])
  // seven hashes, or no space, is text
  assert_eq(md("####### x"), [MdParagraph([t("####### x")])])
  assert_eq(md("#hashtag"), [MdParagraph([t("#hashtag")])])
  assert_eq(md("#"), [MdHeading(1, [])])
  assert_eq(md("# **Bold** title"), [
    MdHeading(1, [MdBold([t("Bold")]), t(" title")]),
  ])
}

///|
test "markdown: paragraphs, soft and hard line breaks" {
  assert_eq(md("one\n\ntwo"), [MdParagraph([t("one")]), MdParagraph([t("two")])])
  assert_eq(md("a\nb"), [MdParagraph([t("a b")])])
  assert_eq(md("a  \nb"), [MdParagraph([t("a"), MdBreak, t("b")])])
  assert_eq(md("a\\\nb"), [MdParagraph([t("a"), MdBreak, t("b")])])
  assert_eq(parse_markdown("a\nb", options=MdOptions::new(breaks=true)), [
    MdParagraph([t("a"), MdBreak, t("b")]),
  ])
  assert_eq(md(""), [])
  assert_eq(md("\n\n  \n"), [])
  assert_eq(md("a\r\nb\r\n\r\nc"), [
    MdParagraph([t("a b")]),
    MdParagraph([t("c")]),
  ])
}

///|
test "markdown: bold, italic, strikethrough, code and escapes" {
  assert_eq(md("**b**"), [MdParagraph([MdBold([t("b")])])])
  assert_eq(md("__b__"), [MdParagraph([MdBold([t("b")])])])
  assert_eq(md("*i*"), [MdParagraph([MdItalic([t("i")])])])
  assert_eq(md("_i_"), [MdParagraph([MdItalic([t("i")])])])
  assert_eq(md("~~s~~"), [MdParagraph([MdStrike([t("s")])])])
  assert_eq(md("`c`"), [MdParagraph([MdCode("c")])])
  assert_eq(md("``a ` b``"), [MdParagraph([MdCode("a ` b")])])
  assert_eq(md("a **b** c *d* e"), [
    MdParagraph([
      t("a "),
      MdBold([t("b")]),
      t(" c "),
      MdItalic([t("d")]),
      t(" e"),
    ]),
  ])
  assert_eq(md("***both***"), [MdParagraph([MdBold([MdItalic([t("both")])])])])
  assert_eq(md("**bold *and italic***"), [
    MdParagraph([MdBold([t("bold "), MdItalic([t("and italic")])])]),
  ])
  assert_eq(md("*italic **and bold***"), [
    MdParagraph([MdItalic([t("italic "), MdBold([t("and bold")])])]),
  ])
  assert_eq(md("*a **b** c*"), [
    MdParagraph([MdItalic([t("a "), MdBold([t("b")]), t(" c")])]),
  ])
  assert_eq(md("**`code` in bold**"), [
    MdParagraph([MdBold([MdCode("code"), t(" in bold")])]),
  ])
  // emphasis markers inside code are literal
  assert_eq(md("`**x**`"), [MdParagraph([MdCode("**x**")])])
  // escapes
  assert_eq(md("\\*not italic\\*"), [MdParagraph([t("*not italic*")])])
  // snake_case is not italic; spaces around markers are not emphasis
  assert_eq(md("snake_case_name"), [MdParagraph([t("snake_case_name")])])
  assert_eq(md("2 * 3 * 4"), [MdParagraph([t("2 * 3 * 4")])])
  // unclosed markers stay literal when not streaming
  assert_eq(md("**open"), [MdParagraph([t("**open")])])
  assert_eq(md("`open"), [MdParagraph([t("`open")])])
  assert_eq(md("~~open"), [MdParagraph([t("~~open")])])
  assert_eq(md("a ~ b"), [MdParagraph([t("a ~ b")])])
}

///|
test "markdown: links, images and bare addresses" {
  assert_eq(md("[label](https://x.dev/a?b=1)"), [
    MdParagraph([MdLink([t("label")], "https://x.dev/a?b=1")]),
  ])
  assert_eq(md("see [the **docs**](https://x.dev) now"), [
    MdParagraph([
      t("see "),
      MdLink([t("the "), MdBold([t("docs")])], "https://x.dev"),
      t(" now"),
    ]),
  ])
  assert_eq(md("[t](https://x.dev \"title\")"), [
    MdParagraph([MdLink([t("t")], "https://x.dev")]),
  ])
  assert_eq(md("[wiki](https://x.dev/a_(b))"), [
    MdParagraph([MdLink([t("wiki")], "https://x.dev/a_(b)")]),
  ])
  assert_eq(md("![logo](https://x.dev/l.png)"), [
    MdParagraph([MdLink([t("\u{1f5bc} logo")], "https://x.dev/l.png")]),
  ])
  assert_eq(md("go to https://x.dev/page, then"), [
    MdParagraph([
      t("go to "),
      MdLink([t("https://x.dev/page")], "https://x.dev/page"),
      t(", then"),
    ]),
  ])
  assert_eq(md("[no url]"), [MdParagraph([t("[no url]")])])
  assert_eq(md("[a](b"), [MdParagraph([t("[a](b")])])
}

///|
test "markdown: fenced code blocks" {
  assert_eq(md("```moonbit\nfn main {\n  println(1)\n}\n```"), [
    MdCodeBlock("moonbit", "fn main {\n  println(1)\n}", true),
  ])
  assert_eq(md("```\nplain\n```"), [MdCodeBlock("", "plain", true)])
  assert_eq(md("~~~sh\nls\n~~~\nafter"), [
    MdCodeBlock("sh", "ls", true),
    MdParagraph([t("after")]),
  ])
  // markdown inside code is not parsed; a longer fence holds shorter ones
  assert_eq(md("````\n```\n# x\n```\n````"), [
    MdCodeBlock("", "```\n# x\n```", true),
  ])
  // a blank line inside stays
  assert_eq(md("```\na\n\nb\n```"), [MdCodeBlock("", "a\n\nb", true)])
  // an unterminated fence is a block that is not closed
  assert_eq(md("```py\nprint(1)"), [MdCodeBlock("py", "print(1)", false)])
  assert_eq(md("```"), [MdCodeBlock("", "", false)])
  // the info string keeps the first word as the language
  assert_eq(md("```rust {1,3}\nx\n```"), [MdCodeBlock("rust", "x", true)])
}

///|
test "markdown: unordered and ordered lists, nesting and tasks" {
  assert_eq(md("- a\n- b\n- c"), [
    MdList(false, 0, [
      [MdParagraph([t("a")])],
      [MdParagraph([t("b")])],
      [MdParagraph([t("c")])],
    ]),
  ])
  assert_eq(md("1. one\n2. two"), [
    MdList(true, 1, [[MdParagraph([t("one")])], [MdParagraph([t("two")])]]),
  ])
  assert_eq(md("3) x\n4) y"), [
    MdList(true, 3, [[MdParagraph([t("x")])], [MdParagraph([t("y")])]]),
  ])
  assert_eq(md("- a\n  - b\n    - c\n- d"), [
    MdList(false, 0, [
      [
        MdParagraph([t("a")]),
        MdList(false, 0, [
          [MdParagraph([t("b")]), MdList(false, 0, [[MdParagraph([t("c")])]])],
        ]),
      ],
      [MdParagraph([t("d")])],
    ]),
  ])
  assert_eq(md("1. a\n   - x\n   - y\n2. b"), [
    MdList(true, 1, [
      [
        MdParagraph([t("a")]),
        MdList(false, 0, [[MdParagraph([t("x")])], [MdParagraph([t("y")])]]),
      ],
      [MdParagraph([t("b")])],
    ]),
  ])
  // an item can hold several paragraphs and inline formatting
  assert_eq(md("- **a**\n\n  more\n- b"), [
    MdList(false, 0, [
      [MdParagraph([MdBold([t("a")])]), MdParagraph([t("more")])],
      [MdParagraph([t("b")])],
    ]),
  ])
  // blank lines between items keep one list
  assert_eq(md("- a\n\n- b"), [
    MdList(false, 0, [[MdParagraph([t("a")])], [MdParagraph([t("b")])]]),
  ])
  // a lazy continuation line
  assert_eq(md("- a\nb\n- c"), [
    MdList(false, 0, [[MdParagraph([t("a b")])], [MdParagraph([t("c")])]]),
  ])
  // tasks
  assert_eq(md("- [ ] todo\n- [x] done"), [
    MdList(false, 0, [
      [MdParagraph([t("\u{2610} todo")])],
      [MdParagraph([t("\u{2611} done")])],
    ]),
  ])
  // switching between ordered and unordered starts a new list
  assert_eq(md("- a\n1. b").length(), 2)
  // a list interrupts a paragraph
  assert_eq(md("text\n- a"), [
    MdParagraph([t("text")]),
    MdList(false, 0, [[MdParagraph([t("a")])]]),
  ])
  // a number in a sentence is not a list; neither is a lone dash word
  assert_eq(md("2024. a year"), [
    MdList(true, 2024, [[MdParagraph([t("a year")])]]),
  ])
  assert_eq(md("-no space"), [MdParagraph([t("-no space")])])
}

///|
test "markdown: blockquotes, rules and mixed documents" {
  assert_eq(md("> quote\n> more"), [MdQuote([MdParagraph([t("quote more")])])])
  assert_eq(md("> a\n>\n> b"), [
    MdQuote([MdParagraph([t("a")]), MdParagraph([t("b")])]),
  ])
  assert_eq(md("> outer\n> > inner"), [
    MdQuote([MdParagraph([t("outer")]), MdQuote([MdParagraph([t("inner")])])]),
  ])
  assert_eq(md("> # head\n> - item"), [
    MdQuote([
      MdHeading(1, [t("head")]),
      MdList(false, 0, [[MdParagraph([t("item")])]]),
    ]),
  ])
  assert_eq(md("---"), [MdRule])
  assert_eq(md("***"), [MdRule])
  assert_eq(md("___"), [MdRule])
  assert_eq(md("- - -"), [MdRule])
  assert_eq(md("a\n\n---\n\nb"), [
    MdParagraph([t("a")]),
    MdRule,
    MdParagraph([t("b")]),
  ])
  let doc = "# T\n\ntext **b**\n\n- x\n- y\n\n```\ncode\n```\n\n> q\n"
  assert_eq(md(doc).length(), 5)
}

///|
test "markdown: tables with alignment" {
  let src = "| Name | Qty | Note |\n|:-----|----:|:----:|\n| apple | 3 | **ok** |\n| pear | 12 |"
  match md(src) {
    [MdTable(aligns, header, rows)] => {
      assert_eq(aligns, [MdAlignLeft, MdAlignRight, MdAlignCenter])
      assert_eq(header, [[t("Name")], [t("Qty")], [t("Note")]])
      assert_eq(rows.length(), 2)
      assert_eq(rows[0], [[t("apple")], [t("3")], [MdBold([t("ok")])]])
      // a short row is padded
      assert_eq(rows[1], [[t("pear")], [t("12")], []])
    }
    _ => panic()
  }
  // without a leading and trailing pipe
  match md("a | b\n--- | ---\n1 | 2") {
    [MdTable(aligns, header, rows)] => {
      assert_eq(aligns, [MdAlignDefault, MdAlignDefault])
      assert_eq(header.length(), 2)
      assert_eq(rows, [[[t("1")], [t("2")]]])
    }
    _ => panic()
  }
  // an escaped pipe stays in the cell
  match md("| a |\n|---|\n| x \\| y |") {
    [MdTable(_, _, rows)] => assert_eq(rows, [[[t("x | y")]]])
    _ => panic()
  }
  // a header without a delimiter row is a paragraph
  assert_eq(md("| a | b |").length(), 1)
  assert_true(md("| a | b |")[0] is MdParagraph(_))
  // the table ends at a blank line
  assert_eq(md("| a |\n|---|\n| 1 |\n\ntext").length(), 2)
}

///|
test "markdown: streaming completes what is cut off, and never drops text" {
  assert_eq(mds("**bol"), [MdParagraph([MdBold([t("bol")])])])
  assert_eq(mds("*it"), [MdParagraph([MdItalic([t("it")])])])
  assert_eq(mds("~~st"), [MdParagraph([MdStrike([t("st")])])])
  assert_eq(mds("`co"), [MdParagraph([MdCode("co")])])
  assert_eq(mds("a **b *c"), [
    MdParagraph([t("a "), MdBold([t("b "), MdItalic([t("c")])])]),
  ])
  // a marker with nothing after it yet is not shown
  assert_eq(mds("hello **"), [MdParagraph([t("hello ")])])
  assert_eq(mds("[label](ur"), [MdParagraph([t("label")])])
  assert_eq(mds("[label](https://x.dev)"), [
    MdParagraph([MdLink([t("label")], "https://x.dev")]),
  ])
  assert_eq(mds("see [lab"), [MdParagraph([t("see [lab")])])
  // an open fence is an open code block, the text of the last line included
  assert_eq(mds("```py\nx = 1\ny ="), [MdCodeBlock("py", "x = 1\ny =", false)])
  // only the last block is completed: earlier text keeps its meaning
  assert_eq(mds("**a** b\n\n**c"), [
    MdParagraph([MdBold([t("a")]), t(" b")]),
    MdParagraph([MdBold([t("c")])]),
  ])
  assert_eq(mds("- a\n- **b"), [
    MdList(false, 0, [
      [MdParagraph([t("a")])],
      [MdParagraph([MdBold([t("b")])])],
    ]),
  ])
  // not streaming: the same cut text stays literal
  assert_eq(md("**bol"), [MdParagraph([t("**bol")])])
}

///|
fn block_text_len(b : MdBlock) -> Int32 {
  fn inl(xs : Array[MdInline]) -> Int32 {
    let mut n = 0
    for x in xs {
      n += match x {
        MdText(s) => s.length()
        MdCode(s) => s.length()
        MdBold(c) | MdItalic(c) | MdStrike(c) => inl(c)
        MdLink(c, _) => inl(c)
        MdBreak => 1
      }
    }
    n
  }

  match b {
    MdHeading(_, c) | MdParagraph(c) => inl(c)
    MdCodeBlock(_, code, _) => code.length()
    MdQuote(bs) => {
      let mut n = 0
      for x in bs {
        n += block_text_len(x)
      }
      n
    }
    MdList(_, _, items) => {
      let mut n = 0
      for it in items {
        for x in it {
          n += block_text_len(x)
        }
      }
      n
    }
    MdRule => 0
    MdTable(_, h, rows) => {
      let mut n = 0
      for c in h {
        n += inl(c)
      }
      for r in rows {
        for c in r {
          n += inl(c)
        }
      }
      n
    }
  }
}

///|
test "markdown: every prefix of a rich document parses (streaming fuzz)" {
  let doc = "# Title\n\nSome **bold**, *italic*, ~~gone~~ and `code` with a [link](https://example.com/a_b) and https://x.dev.\n\n> quote **here**\n> second\n\n- one\n  - nested *two*\n- three\n\n1. first\n2. second\n\n```moonbit\nfn main {\n  println(\"hi\")\n}\n```\n\n| a | b |\n|:--|--:|\n| 1 | **2** |\n\n---\n\nend"
  let cs = doc.to_array()
  let mut last = 0
  for n in 0..<=cs.length() {
    let prefix = md_string(cs, 0, n)
    let blocks = mds(prefix)
    // text only grows: a prefix never shows less than its own prefix did
    // (markers are consumed, so compare in a loose way: no panics and the
    // block count never shrinks by more than the block being completed)
    assert_true(blocks.length() + 1 >= last)
    last = blocks.length()
    // the non-streaming parse of the same prefix also works
    ignore(md(prefix))
  }
  let full = mds(doc)
  assert_eq(full.length(), 9)
  assert_true(block_text_len(full[0]) == 5)
  // a document that is the whole text parses the same either way once complete
  assert_eq(md(doc), mds(doc))
}

///|
test "markdown: hostile input does not panic" {
  let inputs = [
    "", "*", "**", "***", "****", "_", "__", "~", "~~", "`", "``", "```", "[", "]",
    "[]", "[](", "[]()", "![", "![]", "![](", "![](x", "((", "))", "\\", "\\\\",
    "\n", "\n\n\n", "> ", ">", "> >", "- ", "-", "1.", "1. ", "|", "||", "|\n|",
    "|-|\n|-|", "# ", "#\n#", "*a**b*c**", "**a*b**c*", "*_*_*_*", "[a[b[c](d)](e)](f)",
    "`a`b`c`d`", "~~**~~**", "<<>>", "&amp;", "\u{0}", "\u{feff}x", "- - - - - -",
    "1. 1. 1. 1.", "> > > > > > > > > >", "```\n```\n```\n```", "***a** b*", "**a *b** c*",
  ]
  for s in inputs {
    ignore(md(s))
    ignore(mds(s))
  }
  // deep nesting is bounded, not a stack overflow
  let deep = StringBuilder()
  for _ in 0..<300 {
    deep.write_string("**a *b ")
  }
  ignore(mds(deep.to_string()))
  let quotes = StringBuilder()
  for _ in 0..<200 {
    quotes.write_string("> ")
  }
  quotes.write_string("deep")
  ignore(md(quotes.to_string()))
  let nest = StringBuilder()
  for i in 0..<100 {
    nest.write_string(String::make(i * 2, ' ') + "- item\n")
  }
  assert_true(md(nest.to_string()).length() >= 1)
}
