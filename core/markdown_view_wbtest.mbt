///|
struct MdApp {
  runtime : Runtime
  text : Signal[String]
  links : Array[String]
  copies : Array[String]
  streaming : Bool
  copy_button : Bool
  custom_link : Bool
}

///|
impl App for MdApp with fn runtime(self) {
  self.runtime
}

///|
impl App for MdApp with fn view(_) {
  scroll(1, [markdown_element(2)], style={ ..Style::new(), flex_grow: 1.0, })
}

///|
impl App for MdApp with fn setup(self) {
  let rt = self.runtime
  if self.custom_link {
    rt.bind_markdown(
      2,
      fn() { self.text.get() },
      on_link_click=fn(u) { self.links.push(u) },
      on_copy_code=fn(c) { self.copies.push(c) },
      streaming=self.streaming,
      copy_button=self.copy_button,
    )
  } else {
    rt.bind_markdown(
      2,
      fn() { self.text.get() },
      on_copy_code=fn(c) { self.copies.push(c) },
      streaming=self.streaming,
      copy_button=self.copy_button,
    )
  }
}

///|
fn start_md(
  text : String,
  streaming~ : Bool = false,
  copy_button~ : Bool = true,
  custom_link~ : Bool = true,
) -> (Session[MemoryHost, MdApp], MdApp, MemoryHost) {
  let host = MemoryHost::new(width=500, height=700)
  let runtime = Runtime::new()
  let app : MdApp = {
    runtime,
    text: Signal::new(runtime, text),
    links: [],
    copies: [],
    streaming,
    copy_button,
    custom_link,
  }
  match Session::start(host, app) {
    Ok(s) => (s, app, host)
    Err(_) => panic()
  }
}

///|
/// All the label texts under node `id`, in order.
fn md_collect_texts_into(
  host : MemoryHost,
  id : Int32,
  out : Array[String],
) -> Unit {
  match host.text_of(id) {
    Some(t) => if t != "" { out.push(t) }
    None => ()
  }
  match host.children_of(id) {
    Some(kids) =>
      for k in kids {
        md_collect_texts_into(host, k, out)
      }
    None => ()
  }
}

///|
fn md_texts(host : MemoryHost) -> Array[String] {
  let out : Array[String] = []
  md_collect_texts_into(host, 2, out)
  out
}

///|
/// The first node under `id` with exactly this text.
fn find_text(host : MemoryHost, id : Int32, text : String) -> Int32? {
  if host.text_of(id) == Some(text) {
    return Some(id)
  }
  match host.children_of(id) {
    Some(kids) =>
      for k in kids {
        match find_text(host, k, text) {
          Some(f) => return Some(f)
          None => ()
        }
      }
    None => ()
  }
  None
}

///|
test "markdown view: headings, paragraphs and the theme scale" {
  let (session, _, host) = start_md(
    "# Big\n\n## Medium\n\nplain text here\n\n###### tiny",
  )
  let texts = md_texts(host)
  assert_eq(texts, ["Big", "Medium", "plain text here", "tiny"])
  let big = find_text(host, 2, "Big").unwrap()
  let med = find_text(host, 2, "Medium").unwrap()
  let body = find_text(host, 2, "plain text here").unwrap()
  let tiny = find_text(host, 2, "tiny").unwrap()
  let size = fn(id) { host.visual_of(id).unwrap().font_size.unwrap() }
  assert_true(
    size(big) > size(med) && size(med) > size(body) && size(body) > size(tiny),
  )
  assert_eq(size(body), 14.0)
  assert_eq(host.visual_of(big).unwrap().font_weight, Some(Bold))
  assert_eq(host.visual_of(body).unwrap().font_weight, None)
  assert_eq(session.stats().view_evals, 1)
  assert_eq(session.stats().full_commits, 0)
}

///|
test "markdown view: inline styles become labels with the right look" {
  let (_, _, host) = start_md(
    "a **bold** and *italic* and ~~gone~~ and `code` end",
  )
  let texts = md_texts(host)
  let joined = texts.join("")
  assert_true(joined.contains("bold"))
  assert_true(joined.contains("code"))
  // bold is bold, code is monospace on a background
  let bold = find_text(host, 2, "bold").unwrap()
  assert_eq(host.visual_of(bold).unwrap().font_weight, Some(Bold))
  let code = find_text(host, 2, "code").unwrap()
  let v = host.visual_of(code).unwrap()
  assert_eq(v.font_family, Some("monospace"))
  assert_true(v.background_color is Some(_))
  // italic and strikethrough use Unicode letters, so no marker is shown
  assert_true(!joined.contains("*"))
  assert_true(!joined.contains("~~"))
  assert_true(!joined.contains("`"))
  assert_true(joined.contains(md_italicize("italic")))
  assert_true(joined.contains(md_strike_through("gone")))
}

///|
test "markdown view: a link click goes to on_link_click, not anywhere else" {
  let (session, app, host) = start_md(
    "see [the docs](https://example.com/docs) now",
  )
  let link = find_text(host, 2, "the docs").unwrap()
  assert_eq(host.cursor_of(link), Some(cursor_pointer))
  host.click(link)
  assert_true(session.pump() is Ok(true))
  assert_eq(app.links, ["https://example.com/docs"])
  assert_eq(host.external_opens.length(), 0)
}

///|
test "markdown view: without on_link_click a link is opened by the system" {
  let (session, _, host) = start_md(
    "[x](https://example.com/a)",
    custom_link=false,
  )
  let link = find_text(host, 2, "x").unwrap()
  host.click(link)
  assert_true(session.pump() is Ok(true))
  assert_eq(host.external_opens, ["https://example.com/a"])
}

///|
test "markdown view: code block has a language badge, monospace text and a working Copy button" {
  let (session, app, host) = start_md(
    "before\n\n```moonbit\nfn main {\n  println(1)\n}\n```\n\nafter",
  )
  assert_eq(md_texts(host), [
    "before", "moonbit", "Copy", "fn main {\n  println(1)\n}", "after",
  ])
  let code = find_text(host, 2, "fn main {\n  println(1)\n}").unwrap()
  assert_eq(host.visual_of(code).unwrap().font_family, Some("monospace"))
  let copy_label = find_text(host, 2, "Copy").unwrap()
  host.click(copy_label)
  assert_true(session.pump() is Ok(true))
  // the click hit the chip or its label: either way the code is copied
  assert_eq(host.clipboard_text(), "fn main {\n  println(1)\n}")
  assert_eq(app.copies, ["fn main {\n  println(1)\n}"])
  assert_true(find_text(host, 2, "Copied") is Some(_))
  // the label returns to "Copy" by itself
  host.advance_time(1600)
  assert_true(session.pump() is Ok(true))
  assert_true(find_text(host, 2, "Copy") is Some(_))
}

///|
test "markdown view: the copy button can be turned off" {
  let (_, _, host) = start_md("```\nx\n```", copy_button=false)
  assert_eq(md_texts(host), ["code", "x"])
}

///|
test "markdown view: lists, quotes, rules and tables render their structure" {
  let (_, _, host) = start_md(
    "- one\n  - nested\n- two\n\n1. first\n2. second\n\n> quoted words\n\n---\n\n| Name | Qty |\n|:--|--:|\n| apple | 3 |\n| pear | 12 |",
  )
  let texts = md_texts(host)
  // bullets differ by depth, numbers count
  assert_true(texts.contains("\u{2022}"))
  assert_true(texts.contains("\u{25E6}"))
  assert_true(texts.contains("1."))
  assert_true(texts.contains("2."))
  assert_true(
    texts.contains("one") && texts.contains("nested") && texts.contains("two"),
  )
  assert_true(texts.contains("quoted words"))
  for cell in ["Name", "Qty", "apple", "3", "pear", "12"] {
    assert_true(texts.contains(cell))
  }
  // a table header is bold, the right-aligned column has right-aligned text
  let name = find_text(host, 2, "Name").unwrap()
  assert_eq(host.visual_of(name).unwrap().font_weight, Some(Bold))
  let qty = find_text(host, 2, "3").unwrap()
  assert_eq(host.visual_of(qty).unwrap().text_align, Some(TextAlignment::End))
  // the quote text is dimmed
  let quote = find_text(host, 2, "quoted words").unwrap()
  assert_eq(
    host.visual_of(quote).unwrap().color,
    Some(ThemePalette::of(Light).muted),
  )
}

///|
test "markdown view: a streamed answer updates only the changed blocks" {
  let (session, app, host) = start_md(
    "# Title\n\nfirst paragraph done.\n\nsecond",
    streaming=true,
  )
  let first = find_text(host, 2, "first paragraph done.").unwrap()
  let title = find_text(host, 2, "Title").unwrap()
  let st0 = session.stats()
  // chunk after chunk arrives in the last paragraph
  let mut text = "# Title\n\nfirst paragraph done.\n\nsecond"
  for
    chunk in [
      " para", "graph is **gro", "wing** and `cod", "e`, with a [lin", "k](https://x.dev",
    ] {
    text = text + chunk
    app.text.set(text)
    assert_true(session.pump() is Ok(true))
    // the finished blocks keep their native nodes
    assert_eq(find_text(host, 2, "first paragraph done."), Some(first))
    assert_eq(find_text(host, 2, "Title"), Some(title))
  }
  // the half-typed markers are never shown
  let all = md_texts(host).join("|")
  assert_true(!all.contains("**") && !all.contains("`") && !all.contains("]("))
  let st1 = session.stats()
  assert_eq(st1.view_evals, 1)
  assert_eq(st1.full_commits, 0)
  assert_true(st1.binding_commits > st0.binding_commits)
  // an open fence is a code block while it streams, then closes
  app.text.set("```py\nprint(1)\nprint(")
  assert_true(session.pump() is Ok(true))
  assert_true(md_texts(host).contains("print(1)\nprint("))
  app.text.set("```py\nprint(1)\nprint(2)\n```\n\ndone")
  assert_true(session.pump() is Ok(true))
  assert_true(md_texts(host).contains("print(1)\nprint(2)"))
  assert_true(md_texts(host).contains("done"))
  assert_eq(session.stats().full_commits, 0)
}

///|
test "markdown view: empty text and replacing everything" {
  let (session, app, host) = start_md("")
  assert_eq(md_texts(host), [])
  app.text.set("hello")
  assert_true(session.pump() is Ok(true))
  assert_eq(md_texts(host), ["hello"])
  app.text.set("")
  assert_true(session.pump() is Ok(true))
  assert_eq(md_texts(host), [])
}

///|
test "markdown view: every prefix of a document renders (streaming fuzz)" {
  let doc = "# Title\n\nSome **bold**, *italic*, ~~gone~~ and `code` with a [link](https://example.com/a_b).\n\n> quote **here**\n\n- one\n  - nested *two*\n- three\n\n```moonbit\nfn main {\n  println(\"hi\")\n}\n```\n\n| a | b |\n|:--|--:|\n| 1 | **2** |\n\n---\n\nend"
  let (session, app, host) = start_md("", streaming=true)
  let cs = doc.to_array()
  let mut n = 0
  while n <= cs.length() {
    app.text.set(md_string(cs, 0, n))
    assert_true(session.pump() is Ok(_))
    n += 7
  }
  app.text.set(doc)
  assert_true(session.pump() is Ok(true))
  assert_true(md_texts(host).contains("Title"))
  assert_true(md_texts(host).contains("end"))
  assert_eq(session.stats().view_evals, 1)
  assert_eq(session.stats().full_commits, 0)
}

///|
test "markdown view: the theme change restyles the document" {
  let (session, _, host) = start_md("plain words")
  let id = find_text(host, 2, "plain words").unwrap()
  assert_eq(
    host.visual_of(id).unwrap().color,
    Some(ThemePalette::of(Light).text),
  )
  host.push_theme(Dark)
  assert_true(session.pump() is Ok(true))
  let id2 = find_text(host, 2, "plain words").unwrap()
  assert_eq(
    host.visual_of(id2).unwrap().color,
    Some(ThemePalette::of(Dark).text),
  )
  assert_eq(session.stats().full_commits, 0)
}
