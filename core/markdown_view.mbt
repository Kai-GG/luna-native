///|
/// The look of a rendered Markdown document: colours, the base font size and
/// the heading scale. `MarkdownTheme::from_palette` takes them from the
/// system palette, so light and dark follow the theme.
pub(all) struct MarkdownTheme {
  base_size : Double
  text : Color
  muted : Color
  accent : Color
  code_background : Color
  code_text : Color
  border : Color
  quote_bar : Color
  /// Font size multipliers of `#` .. `######`.
  heading_scale : Array[Double]
  /// Show italic and strikethrough with Unicode letters (mathematical italic
  /// and a combining stroke): the protocol has no italic or strikethrough
  /// font style. Off: italic text is plain and struck text is dimmed.
  unicode_styles : Bool
}

///|
pub fn MarkdownTheme::from_palette(
  p : ThemePalette,
  base_size~ : Double = 14.0,
) -> MarkdownTheme {
  let dark = p.theme == Dark
  {
    base_size,
    text: p.text,
    muted: p.muted,
    accent: p.accent,
    code_background: if dark { Color::rgba(255, 255, 255, 22) } else { Color::rgba(0, 0, 0, 14) },
    code_text: p.text,
    border: p.border,
    quote_bar: p.border,
    heading_scale: [2.0, 1.6, 1.35, 1.15, 1.0, 0.9],
    unicode_styles: true,
  }
}

///|
/// The container of a rendered document (`Runtime::bind_markdown` fills it):
/// a column, blocks spaced 8 px apart. `style` is the container's.
pub fn markdown_element(
  id : Int32,
  style~ : Style = Style::new(),
  cursor~ : String = "",
) -> Element {
  column(id, [], style={ ..style, gap: gap_all(8.0), }, cursor~)
}

// ------------------------------------------------------------ inline runs

///|
priv struct MdRun {
  text : String
  bold : Bool
  italic : Bool
  strike : Bool
  code : Bool
  link : String?
  /// A hard line break (the text is empty).
  brk : Bool
}

///|
fn md_flatten(
  nodes : Array[MdInline],
  bold : Bool,
  italic : Bool,
  strike : Bool,
  link : String?,
  out : Array[MdRun],
) -> Unit {
  for n in nodes {
    match n {
      MdText(s) =>
        out.push({ text: s, bold, italic, strike, code: false, link, brk: false })
      MdCode(s) =>
        out.push({ text: s, bold, italic, strike, code: true, link, brk: false })
      MdBold(c) => md_flatten(c, true, italic, strike, link, out)
      MdItalic(c) => md_flatten(c, bold, true, strike, link, out)
      MdStrike(c) => md_flatten(c, bold, italic, true, link, out)
      MdLink(c, url) => md_flatten(c, bold, italic, strike, Some(url), out)
      MdBreak =>
        out.push({ text: "", bold, italic, strike, code: false, link, brk: true })
    }
  }
}

///|
fn md_same_style(a : MdRun, b : MdRun) -> Bool {
  !a.brk && !b.brk && a.bold == b.bold && a.italic == b.italic &&
  a.strike == b.strike && a.code == b.code && a.link == b.link
}

///|
/// The runs of `nodes`, neighbours of one style merged.
fn md_runs(nodes : Array[MdInline]) -> Array[MdRun] {
  let raw : Array[MdRun] = []
  md_flatten(nodes, false, false, false, None, raw)
  let out : Array[MdRun] = []
  for r in raw {
    let n = out.length()
    if n > 0 && md_same_style(out[n - 1], r) {
      out[n - 1] = { ..out[n - 1], text: out[n - 1].text + r.text, }
    } else {
      out.push(r)
    }
  }
  out
}

///|
/// Mathematical italic for the ASCII letters (`h` is the Planck constant
/// sign, the one hole of the block).
fn md_italicize(s : String) -> String {
  let sb = StringBuilder()
  for c in s {
    let v = c.to_int()
    if v >= 65 && v <= 90 {
      sb.write_char(Int::unsafe_to_char(0x1D434 + (v - 65)))
    } else if c == 'h' {
      sb.write_char('\u{210E}')
    } else if v >= 97 && v <= 122 {
      sb.write_char(Int::unsafe_to_char(0x1D44E + (v - 97)))
    } else {
      sb.write_char(c)
    }
  }
  sb.to_string()
}

///|
fn md_strike_through(s : String) -> String {
  let sb = StringBuilder()
  for c in s {
    sb.write_char(c)
    if !md_is_space(c) {
      sb.write_char('\u{0336}')
    }
  }
  sb.to_string()
}

///|
/// The plain text of inline nodes (what a code span or a cell would copy).
fn md_plain(nodes : Array[MdInline]) -> String {
  let sb = StringBuilder()
  for r in md_runs(nodes) {
    if r.brk {
      sb.write_char('\n')
    } else {
      sb.write_string(r.text)
    }
  }
  sb.to_string()
}

// ------------------------------------------------------------ rendering

///|
priv struct MdCtx {
  rt : Runtime
  theme : MarkdownTheme
  on_link : (String) -> Unit
  on_copy : (String) -> Unit
  copy_button : Bool
  /// The text colour of the block being built (muted inside quotes).
  tone : Color
}

///|
fn md_text_visual(
  ctx : MdCtx,
  size : Double,
  bold : Bool,
  family : String?,
  color : Color,
) -> VisualStyle {
  {
    ..VisualStyle::new(),
    color: Some(color),
    font_size: Some(size),
    font_weight: if bold { Some(Bold) } else { None },
    font_family: family,
  }
}

///|
/// Word-sized chunks of `text`: each ends with its trailing white space, and
/// chunks shorter than a dozen characters are joined to the next one, so a
/// paragraph with formatting is made of few labels that still wrap.
fn md_chunks(text : String) -> Array[(String, Bool)] {
  let cs = text.to_array()
  let out : Array[(String, Bool)] = []
  let mut start = 0
  let mut i = 0
  while i < cs.length() {
    // a word and the spaces after it
    while i < cs.length() && !md_is_space(cs[i]) {
      i += 1
    }
    let word_end = i
    while i < cs.length() && md_is_space(cs[i]) {
      i += 1
    }
    if i - start >= 12 || i >= cs.length() {
      out.push((md_string(cs, start, word_end), i > word_end))
      start = i
    }
  }
  // text that starts with spaces and has no word
  if out.length() == 0 && text != "" {
    out.push(("", true))
  }
  out
}

///|
/// An inline run of text as one or more labels in the wrapping row.
fn md_run_elements(
  ctx : MdCtx,
  run : MdRun,
  size : Double,
  heading_bold : Bool,
  color : Color,
  out : Array[Element],
) -> Unit {
  let rt = ctx.rt
  let th = ctx.theme
  let linked = run.link is Some(_)
  let mut col = if linked { th.accent } else { color }
  let mut text = run.text
  if run.italic && th.unicode_styles {
    text = md_italicize(text)
  }
  if run.strike {
    if th.unicode_styles {
      text = md_strike_through(text)
    } else {
      col = th.muted
    }
  }
  let bold = run.bold || heading_bold
  let visual = if run.code {
    {
      ..md_text_visual(ctx, size * 0.92, bold, Some("monospace"), th.code_text),
      background_color: Some(th.code_background),
      border_radius: 3.0,
    }
  } else {
    md_text_visual(ctx, size, bold, None, col)
  }
  let space = size * 0.3
  let parts : Array[(String, Bool)] = if run.code {
    // a code span is not split: it is one chip
    [(text, false)]
  } else {
    md_chunks(text)
  }
  // leading white space of the run: the first chunk gets a left margin
  let lead = !run.code && text.length() > 0 && md_is_space(text.to_array()[0])
  for pi in 0..<parts.length() {
    let (word, trail) = parts[pi]
    let id = rt.new_id()
    let style : Style = {
      ..Style::new(),
      flex_shrink: 1.0,
      visual,
      margin: {
        left: Length(if pi == 0 && lead { space } else { 0.0 }),
        right: Length(if trail || run.code { space } else { 0.0 }),
        top: Length(0.0),
        bottom: Length(0.0),
      },
      padding: if run.code { edges_xy(3.0, 0.0) } else { edges_zero() },
    }
    match run.link {
      Some(url) => {
        rt.on_click(id, fn() { (ctx.on_link)(url) })
        out.push(
          label(
            id,
            word,
            style~,
            cursor=cursor_pointer,
            interactive=interact_click,
            hover_style=Some({ ..VisualStyle::new(), opacity: 0.75, }),
          ),
        )
      }
      None => out.push(label(id, word, style~))
    }
  }
}

///|
/// A paragraph, heading, list-item or cell text: one label when it is plain
/// text, otherwise a wrapping row of labels, one per piece of one style.
fn md_inline_element(
  ctx : MdCtx,
  nodes : Array[MdInline],
  size : Double,
  bold : Bool,
  color : Color,
  align : MdAlign,
) -> Element {
  let rt = ctx.rt
  let runs = md_runs(nodes)
  let plain = runs.length() <= 1 &&
    runs.all(fn(r) {
      !r.brk && !r.bold && !r.italic && !r.strike && !r.code && r.link is None
    })
  let text_align = match align {
    MdAlignCenter => Some(TextAlignment::Center)
    MdAlignRight => Some(TextAlignment::End)
    _ => None
  }
  if plain {
    let text = if runs.length() == 0 { "" } else { runs[0].text }
    return label(
      rt.new_id(),
      text,
      style={
        ..Style::new(),
        visual: {
          ..md_text_visual(ctx, size, bold, None, color),
          text_align,
        },
      },
    )
  }
  let items : Array[Element] = []
  for r in runs {
    if r.brk {
      // a zero-height item as wide as the row ends the line
      items.push(
        column(
          rt.new_id(),
          [],
          style={
            ..Style::new(),
            flex_basis: pct(1.0),
            height: Length(0.0),
            flex_shrink: 0.0,
          },
        ),
      )
    } else {
      md_run_elements(ctx, r, size, bold, color, items)
    }
  }
  let justify = match align {
    MdAlignCenter => @taffy.AlignContent::center()
    MdAlignRight => @taffy.AlignContent::flex_end()
    _ => @taffy.AlignContent::normal()
  }
  row(
    rt.new_id(),
    items,
    style={
      ..Style::new(),
      flex_wrap: Wrap,
      justify_content: justify,
    },
  )
}

///|
fn md_blocks(
  ctx : MdCtx,
  blocks : Array[MdBlock],
  depth : Int32,
) -> Array[Element] {
  blocks.map(fn(b) { md_block(ctx, b, depth) })
}

///|
fn md_gap_column(ctx : MdCtx, kids : Array[Element], gap : Double) -> Element {
  column(
    ctx.rt.new_id(),
    kids,
    style={ ..Style::new(), gap: gap_all(gap), flex_shrink: 1.0, },
  )
}

///|
fn md_block(ctx : MdCtx, block : MdBlock, depth : Int32) -> Element {
  let rt = ctx.rt
  let th = ctx.theme
  match block {
    MdHeading(level, nodes) => {
      let i = if level < 1 { 0 } else if level > 6 { 5 } else { level - 1 }
      md_inline_element(ctx, nodes, th.base_size * th.heading_scale[i], true, ctx.tone, MdAlignDefault)
    }
    MdParagraph(nodes) =>
      md_inline_element(ctx, nodes, th.base_size, false, ctx.tone, MdAlignDefault)
    MdRule =>
      column(
        rt.new_id(),
        [],
        style={
          ..Style::new(),
          height: Length(1.0),
          flex_shrink: 0.0,
          margin: { top: Length(4.0), bottom: Length(4.0), left: Length(0.0), right: Length(0.0) },
          visual: { ..VisualStyle::new(), background_color: Some(th.border), },
        },
      )
    MdCodeBlock(lang, code, closed) => md_code_block(ctx, lang, code, closed)
    MdQuote(inner) => {
      let quote_ctx = { ..ctx, tone: th.muted, }
      row(
        rt.new_id(),
        [
          column(
            rt.new_id(),
            [],
            style={
              ..Style::new(),
              width: Length(3.0),
              flex_shrink: 0.0,
              visual: { ..VisualStyle::new(), background_color: Some(th.quote_bar), border_radius: 1.0, },
            },
          ),
          column(
            rt.new_id(),
            md_blocks(quote_ctx, inner, depth),
            style={
              ..Style::new(),
              flex_grow: 1.0,
              flex_shrink: 1.0,
              flex_basis: px(0.0),
              gap: gap_all(6.0),
              padding: edges(left=10.0),
            },
          ),
        ],
        style={ ..Style::new(), },
      )
    }
    MdList(ordered, start, items) => {
      let rows : Array[Element] = []
      for k in 0..<items.length() {
        let marker = if ordered {
          "\{start + k}."
        } else {
          match depth % 3 {
            0 => "\u{2022}"
            1 => "\u{25E6}"
            _ => "\u{25AA}"
          }
        }
        rows.push(
          row(
            rt.new_id(),
            [
              label(
                rt.new_id(),
                marker,
                style={
                  ..Style::new(),
                  width: Length(if ordered { th.base_size * 2.0 } else { th.base_size * 1.4 }),
                  flex_shrink: 0.0,
                  visual: {
                    ..md_text_visual(ctx, th.base_size, false, None, th.muted),
                    text_align: Some(TextAlignment::End),
                  },
                  padding: edges(right=6.0),
                },
              ),
              column(
                rt.new_id(),
                md_blocks(ctx, items[k], depth + 1),
                style={
                  ..Style::new(),
                  flex_grow: 1.0,
                  flex_shrink: 1.0,
                  flex_basis: px(0.0),
                  gap: gap_all(4.0),
                },
              ),
            ],
          ),
        )
      }
      md_gap_column(ctx, rows, 3.0)
    }
    MdTable(aligns, header, body) => md_table(ctx, aligns, header, body)
  }
}

///|
fn md_table(
  ctx : MdCtx,
  aligns : Array[MdAlign],
  header : Array[Array[MdInline]],
  body : Array[Array[Array[MdInline]]],
) -> Element {
  let rt = ctx.rt
  let th = ctx.theme
  let make_row = fn(cells : Array[Array[MdInline]], head : Bool) -> Element {
    let kids : Array[Element] = []
    for c in 0..<cells.length() {
      let al = if c < aligns.length() { aligns[c] } else { MdAlignDefault }
      kids.push(
        column(
          rt.new_id(),
          [md_inline_element(ctx, cells[c], th.base_size, head, ctx.tone, al)],
          style={
            ..Style::new(),
            flex_grow: 1.0,
            flex_shrink: 1.0,
            flex_basis: px(0.0),
            padding: edges_xy(8.0, 5.0),
          },
        ),
      )
    }
    row(
      rt.new_id(),
      kids,
      style={
        ..Style::new(),
        border: edges(bottom=1.0),
        visual: {
          ..VisualStyle::new(),
          border_color: Some(th.border),
          background_color: if head { Some(th.code_background) } else { None },
        },
      },
    )
  }
  let rows : Array[Element] = [make_row(header, true)]
  for r in body {
    rows.push(make_row(r, false))
  }
  column(
    rt.new_id(),
    rows,
    style={
      ..Style::new(),
      border: edges_all(1.0),
      overflow: { x: Hidden, y: Hidden, },
      visual: { ..VisualStyle::new(), border_color: Some(th.border), border_radius: 4.0, },
    },
  )
}

///|
fn md_code_block(ctx : MdCtx, lang : String, code : String, closed : Bool) -> Element {
  let rt = ctx.rt
  let th = ctx.theme
  let head : Array[Element] = [
    label(
      rt.new_id(),
      if lang == "" { "code" } else { lang },
      style={
        ..Style::new(),
        flex_grow: 1.0,
        visual: md_text_visual(ctx, th.base_size * 0.8, false, None, th.muted),
      },
    ),
  ]
  if ctx.copy_button {
    let button_id = rt.new_id()
    let copied : Signal[Bool] = Signal::new(rt, false)
    let timer : Ref[Int32] = Ref(0)
    rt.bind_text(button_id, fn() { if copied.get() { "Copied" } else { "Copy" } })
    rt.on_click(button_id, fn() {
      rt.set_clipboard(code)
      (ctx.on_copy)(code)
      copied.set(true)
      if timer.val != 0 {
        rt.clear_timeout(timer.val)
      }
      timer.val = rt.set_timeout(1500, fn() {
        timer.val = 0
        copied.set(false)
      })
    })
    rt.on_cleanup(fn() {
      if timer.val != 0 {
        rt.clear_timeout(timer.val)
      }
    })
    head.push(
      label(
        button_id,
        "Copy",
        style={
          ..Style::new(),
          padding: edges_xy(6.0, 1.0),
          flex_shrink: 0.0,
          visual: {
            ..md_text_visual(ctx, th.base_size * 0.8, false, None, th.accent),
            border_radius: 4.0,
          },
        },
        cursor=cursor_pointer,
        interactive=interact_click,
        hover_style=Some({ ..VisualStyle::new(), background_color: Some(th.code_background), }),
      ),
    )
  }
  ignore(closed)
  column(
    rt.new_id(),
    [
      row(rt.new_id(), head, style={ ..Style::new(), }),
      label(
        rt.new_id(),
        code,
        style={
          ..Style::new(),
          visual: md_text_visual(ctx, th.base_size * 0.92, false, Some("monospace"), th.code_text),
        },
      ),
    ],
    style={
      ..Style::new(),
      padding: edges_all(8.0),
      gap: gap_all(4.0),
      visual: {
        ..VisualStyle::new(),
        background_color: Some(th.code_background),
        border_radius: 6.0,
      },
    },
  )
}

///|
/// The elements of one Markdown block, built with the IDs of `rt.new_id()`,
/// for `Runtime::bind_markdown` and for apps that lay a document out
/// themselves. Link and copy handlers are registered with the current owner.
pub fn Runtime::markdown_block_element(
  self : Runtime,
  block : MdBlock,
  theme~ : MarkdownTheme,
  on_link_click? : (String) -> Unit,
  on_copy_code? : (String) -> Unit,
  copy_button~ : Bool = true,
) -> Element {
  let ctx : MdCtx = {
    rt: self,
    theme,
    on_link: match on_link_click {
      Some(f) => f
      None => fn(url) { ignore(self.open_external(url)) }
    },
    on_copy: match on_copy_code {
      Some(f) => f
      None => fn(_) { () }
    },
    copy_button,
    tone: theme.text,
  }
  md_block(ctx, block, 0)
}

///|
/// Show Markdown in the container `id` (made with `markdown_element`):
/// `content()` is parsed with `parse_markdown` and rendered with the system
/// theme (`MarkdownTheme::from_palette`, restyled on a theme change).
///
/// The document is a list of keyed blocks: when `content()` changes (a streamed
/// answer grows) only the blocks that differ are rebuilt, in place: the
/// finished paragraphs above the one being typed keep their native nodes, and
/// no view is evaluated. With `streaming`, text cut off in the middle of a
/// fence, emphasis, code span or link is shown as if it were complete.
///
/// A click on a link calls `on_link_click(url)`, or `Runtime::open_external`
/// without it (which only opens what the host's safety policy allows). Code
/// blocks have a Copy button (`copy_button`) that writes the code to the
/// clipboard and then calls `on_copy_code(code)`.
pub fn Runtime::bind_markdown(
  self : Runtime,
  id : Int32,
  content : () -> String,
  on_link_click? : (String) -> Unit,
  on_copy_code? : (String) -> Unit,
  copy_button~ : Bool = true,
  streaming~ : Bool = false,
  breaks~ : Bool = false,
  base_size~ : Double = 14.0,
) -> Unit {
  let opts = MdOptions::new(streaming~, breaks~)
  let blocks : Memo[Array[(Int32, Bool, MdBlock)]] = Memo::new(self, fn() {
    let dark = self.is_dark()
    let parsed = parse_markdown(content(), options=opts)
    let out : Array[(Int32, Bool, MdBlock)] = Array(capacity=parsed.length())
    for i in 0..<parsed.length() {
      out.push((i, dark, parsed[i]))
    }
    out
  })
  self.for_each_core(
    id,
    fn() { blocks.get() },
    fn(b) { b },
    fn(item, _) {
      let (_, dark, block) = item()
      let theme = MarkdownTheme::from_palette(
        ThemePalette::of(if dark { Dark } else { Light }),
        base_size~,
      )
      [
        self.markdown_block_element(
          block,
          theme~,
          on_link_click?,
          on_copy_code?,
          copy_button~,
        ),
      ]
    },
    fn() { 0 },
  )
}
