///|
/// Bracket-matched token tree.
priv enum TT {
  Leaf(Tok)
  Group(Tok, Array[TT], Tok)
}

///|
fn is_open(t : Tok) -> Bool {
  t.kind == Punct && (t.text == "(" || t.text == "[" || t.text == "{")
}

///|
fn is_close(t : Tok) -> Bool {
  t.kind == Punct && (t.text == ")" || t.text == "]" || t.text == "}")
}

///|
fn build_tree(toks : Array[Tok]) -> Array[TT] {
  let stack : Array[(Tok, Array[TT])] = []
  let mut cur : Array[TT] = []
  for t in toks {
    if is_open(t) {
      stack.push((t, cur))
      cur = []
    } else if is_close(t) {
      match stack.pop() {
        Some((open, outer)) => {
          outer.push(Group(open, cur, t))
          cur = outer
        }
        None => cur.push(Leaf(t))
      }
    } else {
      cur.push(Leaf(t))
    }
  }
  while true {
    match stack.pop() {
      Some((open, outer)) => {
        outer.push(Leaf(open))
        for x in cur {
          outer.push(x)
        }
        cur = outer
      }
      None => break
    }
  }
  cur
}

///|
fn TT::first(self : TT) -> Tok {
  match self {
    Leaf(t) => t
    Group(o, _, _) => o
  }
}

///|
fn TT::last(self : TT) -> Tok {
  match self {
    Leaf(t) => t
    Group(_, _, c) => c
  }
}

///|
fn TT::is_leaf_punct(self : TT, p : String) -> Bool {
  match self {
    Leaf(t) => t.is_punct(p)
    _ => false
  }
}

///|
fn TT::is_leaf_ident(self : TT, name : String) -> Bool {
  match self {
    Leaf(t) => t.is_ident(name)
    _ => false
  }
}

///|
fn TT::is_group(self : TT, open : String) -> Bool {
  match self {
    Group(o, _, _) => o.text == open
    _ => false
  }
}

///|
fn TT::items(self : TT) -> Array[TT] {
  match self {
    Group(_, items, _) => items
    Leaf(_) => []
  }
}

///|
/// Split at top-level `sep` leaves.
fn split_top(tts : ArrayView[TT], sep : String) -> Array[Array[TT]] {
  let out : Array[Array[TT]] = []
  let mut cur : Array[TT] = []
  for t in tts {
    if t.is_leaf_punct(sep) {
      out.push(cur)
      cur = []
    } else {
      cur.push(t)
    }
  }
  if cur.length() > 0 || out.length() > 0 {
    out.push(cur)
  }
  out
}

///|
fn find_leaf(tts : ArrayView[TT], p : String) -> Int32 {
  for i in 0..<tts.length() {
    if tts[i].is_leaf_punct(p) {
      return i
    }
  }
  -1
}

///|
/// `a ? b : c` at the top level of `seg`: the indexes of `?` and its `:`.
fn find_ternary(seg : ArrayView[TT]) -> (Int32, Int32)? {
  let q = find_leaf(seg, "?")
  if q < 0 {
    return None
  }
  let mut depth = 0
  for i in (q + 1)..<seg.length() {
    if seg[i].is_leaf_punct("?") {
      depth = depth + 1
    } else if seg[i].is_leaf_punct(":") {
      if depth == 0 {
        return Some((q, i))
      }
      depth = depth - 1
    }
  }
  None
}

///|
fn escape_mbt_string(s : String) -> String {
  let sb = StringBuilder()
  for c in s {
    match c {
      '\\' => sb.write_string("\\\\")
      '"' => sb.write_string("\\\"")
      '\n' => sb.write_string("\\n")
      '\r' => sb.write_string("\\r")
      '\t' => sb.write_string("\\t")
      _ =>
        if c.to_int() < 32 || c.to_int() == 127 {
          sb.write_string("\\u{")
          sb.write_string(c.to_int().to_string(radix=16))
          sb.write_string("}")
        } else {
          sb.write_char(c)
        }
    }
  }
  sb.to_string()
}

///|
fn mbt_string(s : String) -> String {
  "\"" + escape_mbt_string(s) + "\""
}

///|
/// JSX-free runtime helpers of the DSL, as `rt` methods.
fn dsl_call_target(name : String) -> String? {
  match name {
    "batch" => Some("rt.batch")
    "untrack" => Some("rt.untrack")
    "onCleanup" => Some("rt.on_cleanup")
    // runtime commands: `focus(id_name)` moves keyboard focus after the commit
    "focus" => Some("rt.focus")
    "quit" => Some("rt.quit")
    "setClipboard" => Some("rt.set_clipboard")
    // `scrollTo(id_list, 0, y)` scrolls the `<Scroll>` / `<VirtualList>` with that id
    "scrollTo" => Some("rt.scroll_to")
    // `scrollToIndex(id_list, 40)` brings a row of a `<VirtualList>` / `<Table>`
    // / `<Tree>` into view; `scrollToIndexAt(id, 40, "center")` also picks the
    // alignment ("start", "center", "end", "nearest"); `scrollToEnd(id)` goes
    // to the last row
    "scrollToIndex" => Some("rt.scroll_to_index")
    "scrollToIndexAt" => Some("rt.scroll_to_index_at")
    "scrollToEnd" => Some("rt.scroll_list_to_end")
    // whole pixels as the Double of layout (`estimateHeight`, `itemHeights`)
    "px" => Some("@core.to_px")
    // `treeNode(id, label, children)`, `treeLeaf(id, label)` and
    // `treeNodeWith(id, label, children, icon, badge, expanded)` build the
    // `nodes` of a <Tree>
    "treeNode" => Some("@core.tree_node")
    "treeLeaf" => Some("@core.tree_leaf")
    "treeNodeWith" => Some("@core.tree_node_with")
    // windows (protocol v10), addressed by the index of the `<Window>` (or
    // `win_<name>` of one with id="name")
    "closeWindow" => Some("rt.close_window")
    "focusWindow" => Some("rt.focus_window")
    "centerWindow" => Some("rt.center_window")
    "moveWindow" => Some("rt.move_window")
    "setWindowSize" => Some("rt.set_window_size")
    // window geometry to persist: `windowBounds(x, y, w, h)`,
    // `decodeBounds(text)` and `restoreBounds(text, screenW, screenH)` (a
    // saved position kept on screen) return a WindowBounds or null
    "windowBounds" => Some("@core.WindowBounds::new")
    "decodeBounds" => Some("@core.WindowBounds::decode")
    "restoreBounds" => Some("@core.WindowBounds::restore")
    // `openExternal(target)` hands a URL or a local path to the system
    // (returns whether the request was accepted)
    "openExternal" => Some("rt.open_external")
    // protocol v9: `notify(title, body)` shows a desktop notification,
    // `setTray(spec)` shows / updates the tray icon (`spec` is a `TraySpec`
    // value from a MoonBit helper, `new` is not TSX), `removeTray()` hides it
    // (`notify` and `setTray` return whether the request was valid)
    "notify" => Some("rt.notify")
    "setTray" => Some("rt.set_tray")
    "removeTray" => Some("rt.remove_tray")
    "createEffect" => Some("rt.create_effect")
    "createRenderEffect" => Some("rt.create_render_effect")
    "createMemo" => Some("rt.create_memo")
    // theme tokens: reading them inside a binding subscribes to the system theme
    "theme" => Some("rt.theme")
    "palette" => Some("rt.palette")
    "isDark" => Some("rt.is_dark")
    // colour constructors for dynamic style values
    // image sources for <Image src={...}>
    "encodedImage" => Some("@core.Encoded")
    "rgbaImage" => Some("@core.Rgba")
    "rgb" => Some("@core.Color::rgb")
    "rgba" => Some("@core.Color::rgba")
    _ => None
  }
}

///|
let unsupported_words : Array[String] = [
  "this", "new", "typeof", "void", "delete", "await", "async", "yield", "class",
  "switch", "try", "catch", "throw", "var", "instanceof", "undefined",
]

///|
fn is_stmt_continuation(prev : TT, next : TT) -> Bool {
  let p = prev.last()
  let n = next.first()
  (p.kind == Punct && continuation_ops.contains(p.text) && !is_close(p)) ||
  (
    n.kind == Punct &&
    continuation_starts.contains(n.text) &&
    !is_open(n) &&
    n.text != ")"
  ) ||
  n.is_ident("else")
}

///|
/// Split a token tree into statements (`;` or newline-terminated).
fn split_stmts(tts : Array[TT]) -> Array[Array[TT]] {
  let out : Array[Array[TT]] = []
  let mut cur : Array[TT] = []
  for t in tts {
    if t.is_leaf_punct(";") {
      if cur.length() > 0 {
        out.push(cur)
      }
      cur = []
      continue
    }
    if cur.length() > 0 &&
      t.first().nl &&
      !is_stmt_continuation(cur[cur.length() - 1], t) {
      out.push(cur)
      cur = []
    }
    cur.push(t)
  }
  if cur.length() > 0 {
    out.push(cur)
  }
  out
}

///|
/// Translate a TypeScript-flavoured type annotation to a MoonBit type.
fn Gen::tr_type(self : Gen, seg : ArrayView[TT]) -> String {
  if seg.length() == 0 {
    return "Unit"
  }
  // union with null / undefined -> Option
  let bar = find_leaf(seg, "|")
  if bar >= 0 {
    let parts = split_top(seg, "|")
    let kept : Array[Array[TT]] = []
    let mut optional = false
    for p in parts {
      if p.length() == 1 &&
        (p[0].is_leaf_ident("null") || p[0].is_leaf_ident("undefined")) {
        optional = true
      } else {
        kept.push(p)
      }
    }
    if kept.length() == 1 && optional {
      return self.tr_type(kept[0][:]) + "?"
    }
    if kept.length() >= 1 {
      self.err(
        seg[0].first().off,
        "union types are not supported; only 'T | null' maps to MoonBit 'T?'",
      )
    }
  }
  // function type: (a: A) => R
  let arrow = find_leaf(seg, "=>")
  if arrow >= 0 {
    let params : Array[String] = []
    if arrow >= 1 && seg[0].is_group("(") {
      for item in split_top(seg[0].items()[:], ",") {
        let c = find_leaf(item[:], ":")
        if c >= 0 {
          params.push(self.tr_type(item[c + 1:]))
        } else if item.length() > 0 {
          params.push(self.tr_type(item[:]))
        }
      }
    }
    return "(" + params.join(", ") + ") -> " + self.tr_type(seg[arrow + 1:])
  }
  let sb = StringBuilder()
  let mut i = 0
  while i < seg.length() {
    match seg[i] {
      Leaf(t) if t.kind == Ident => {
        let mut name = match t.text {
          "string" => "String"
          "boolean" => "Bool"
          "number" | "int" => "Int"
          "float" | "double" => "Double"
          "bigint" | "int64" => "Int64"
          "void" => "Unit"
          "Signal"
          | "Memo"
          | "Resource"
          | "Owner"
          | "Style"
          | "Element"
          | "Event" => "@core." + t.text
          n => n
        }
        // dotted names: Foo.Bar
        while i + 2 < seg.length() &&
              seg[i + 1].is_leaf_punct(".") &&
              (match seg[i + 2] {
                Leaf(n) => n.kind == Ident
                _ => false
              }) {
          name = name + "." + seg[i + 2].first().text
          i = i + 2
        }
        sb.write_string(name)
        // generic arguments: Name<A, B>
        if i + 1 < seg.length() && seg[i + 1].is_leaf_punct("<") {
          let mut depth = 0
          let mut j = i + 1
          let mut end = -1
          while j < seg.length() {
            if seg[j].is_leaf_punct("<") {
              depth = depth + 1
            } else if seg[j].is_leaf_punct(">") {
              depth = depth - 1
              if depth == 0 {
                end = j
                break
              }
            }
            j = j + 1
          }
          if end < 0 {
            self.err(seg[i].first().off, "unclosed '<' in type")
            return sb.to_string()
          }
          let args = split_top(seg[i + 2:end], ",").map(fn(a) {
            self.tr_type(a[:])
          })
          sb.write_string("[" + args.join(", ") + "]")
          i = end
        }
        // array suffix: T[]
        while i + 1 < seg.length() &&
              seg[i + 1].is_group("[") &&
              seg[i + 1].items().length() == 0 {
          let inner = sb.to_string()
          sb.reset()
          sb.write_string("Array[" + inner + "]")
          i = i + 1
        }
      }
      Group(o, items, _) if o.text == "[" =>
        if items.length() == 0 {
          self.err(o.off, "unexpected '[]' in type")
        } else {
          // tuple type
          let parts = split_top(items[:], ",").map(fn(a) { self.tr_type(a[:]) })
          sb.write_string("(" + parts.join(", ") + ")")
        }
      Group(o, items, _) if o.text == "(" =>
        sb.write_string("(" + self.tr_type(items[:]) + ")")
      Leaf(t) if t.kind == Punct && t.text == "@" => sb.write_string("@")
      Leaf(t) if t.kind == Punct && t.text == "?" => sb.write_string("?")
      Leaf(t) => {
        self.err(t.off, "unsupported token '\{t.text}' in type annotation")
        sb.write_string(t.text)
      }
      Group(o, _, _) => self.err(o.off, "unsupported type syntax")
    }
    i = i + 1
  }
  sb.to_string()
}

///|
fn Gen::tr_seq(self : Gen, tts : ArrayView[TT], raw~ : Bool = false) -> String {
  if tts.length() == 0 {
    return ""
  }
  let parts : Array[String] = []
  for seg in split_top(tts, ",") {
    parts.push(self.tr_item(seg, raw~))
  }
  parts.join(", ")
}

///|
/// Parameters of an arrow function: names with optional MoonBit types.
fn Gen::arrow_params(
  self : Gen,
  params : ArrayView[TT],
) -> Array[(String, String?)] {
  let out : Array[(String, String?)] = []
  let mut ps = params
  if ps.length() > 0 && ps[0].is_leaf_ident("async") {
    ps = ps[1:]
  }
  if ps.length() == 1 && ps[0].is_group("(") {
    for item in split_top(ps[0].items()[:], ",") {
      if item.length() == 0 {
        continue
      }
      match item[0] {
        Leaf(t) if t.kind == Ident => {
          let c = find_leaf(item[:], ":")
          if c == 1 {
            out.push((t.text, Some(self.tr_type(item[2:]))))
          } else if item.length() == 1 {
            out.push((t.text, None))
          } else {
            self.err(t.off, "unsupported function parameter")
          }
        }
        other =>
          self.err(
            other.first().off,
            "destructured parameters are not supported",
          )
      }
    }
  } else if ps.length() == 1 {
    match ps[0] {
      Leaf(t) if t.kind == Ident => out.push((t.text, None))
      other => self.err(other.first().off, "unsupported function parameter")
    }
  } else if ps.length() > 1 {
    self.err(ps[0].first().off, "unsupported function parameters")
  }
  out
}

///|
fn Gen::tr_arrow(
  self : Gen,
  params : ArrayView[TT],
  body : ArrayView[TT],
  raw~ : Bool = false,
) -> String {
  let is_async = params.length() > 0 && params[0].is_leaf_ident("async")
  let ps = self.arrow_params(params)
  let inner = Scope::new(Some(self.scope))
  for p in ps {
    inner.bind_name(p.0, Shadow, p.0)
  }
  let plist = ps
    .map(fn(p) {
      match p.1 {
        Some(ty) => p.0 + " : " + ty
        None => p.0
      }
    })
    .join(", ")
  let text = self.with_scope(inner, fn() {
    if body.length() == 1 && body[0].is_group("{") {
      block_text(self.tr_block(body[0].items()))
    } else {
      let item = self.tr_item(body.to_owned(), raw~)
      // `() => openExternal(url)`: the handler returns Unit, the call a Bool
      if is_bool_statement_call(body) {
        "{ ignore(\{item}) }"
      } else {
        "{ " + item + " }"
      }
    }
  })
  (if is_async { "async fn(" } else { "fn(" }) + plist + ") " + text
}

///|
/// A lone `openExternal(...)`, `notify(...)` or `setTray(...)` call: it returns
/// whether the request was accepted, which a statement or a handler body ignores.
fn is_bool_statement_call(seg : ArrayView[TT]) -> Bool {
  seg.length() == 2 &&
  (
    seg[0].is_leaf_ident("openExternal") ||
    seg[0].is_leaf_ident("notify") ||
    seg[0].is_leaf_ident("setTray")
  ) &&
  seg[1].is_group("(")
}

///|
/// `{ stmt }` for one line, a multi-line block otherwise.
fn block_text(body : String) -> String {
  if body.contains("\n") || body == "" {
    "{\n" + body + "\n}"
  } else {
    "{ " + body + " }"
  }
}

///|
fn has_top_arrow(seg : ArrayView[TT]) -> Bool {
  find_leaf(seg, "=>") >= 0
}

///|
/// One expression (no top-level commas): arrow function, ternary or a flat
/// token run.
fn Gen::tr_item(self : Gen, seg : ArrayView[TT], raw~ : Bool = false) -> String {
  if seg.length() == 0 {
    return ""
  }
  if raw {
    return self.tr_flat(seg, raw=true)
  }
  let arrow = find_leaf(seg, "=>")
  let tern = find_ternary(seg)
  match tern {
    Some((q, c)) if arrow < 0 || q < arrow => {
      let cond = self.tr_item(seg[0:q])
      let a = self.tr_item(seg[q + 1:c])
      let b = self.tr_item(seg[c + 1:])
      return "if \{cond} { \{a} } else { \{b} }"
    }
    _ => ()
  }
  if arrow >= 0 {
    return self.tr_arrow(seg[0:arrow], seg[arrow + 1:])
  }
  self.tr_flat(seg)
}

///|
fn Gen::tr_template(self : Gen, tok : Tok) -> String {
  let sb = StringBuilder()
  sb.write_char('"')
  for p in tok.parts {
    match p {
      Lit(s) => sb.write_string(escape_mbt_string(s))
      Expr(toks) => {
        sb.write_string("\\{")
        sb.write_string(self.tr_item(build_tree(toks)))
        sb.write_string("}")
      }
    }
  }
  sb.write_char('"')
  sb.to_string()
}

///|
/// A raw MoonBit template (mbt`...`): the text is kept verbatim, `${expr}`
/// parts are translated and spliced in.
fn Gen::tr_raw_template(self : Gen, tok : Tok) -> String {
  let sb = StringBuilder()
  for p in tok.parts {
    match p {
      Lit(s) => sb.write_string(s)
      Expr(toks) => sb.write_string(self.tr_item(build_tree(toks)))
    }
  }
  sb.to_string()
}

///|
/// Whether a `{` group after `prev` is a block (as opposed to an object
/// literal): after an identifier, a closing bracket or `else`.
fn brace_is_block(prev : TT?) -> Bool {
  match prev {
    None => false
    Some(Group(_, _, c)) => c.text == ")" || c.text == "]"
    Some(Leaf(t)) =>
      (t.kind == Ident && t.text != "return" && t.text != "in") ||
      t.kind == Atom
  }
}

///|
/// A flat run of tokens: identifiers are resolved against the scope (signal
/// reads, setters, props), operators and literals are mapped to MoonBit.
fn Gen::tr_flat(self : Gen, seg : ArrayView[TT], raw~ : Bool = false) -> String {
  let sb = StringBuilder()
  let mut first = true
  let mut in_match = false
  let add = fn(first_tok : Tok, s : String) {
    if !first {
      if raw && first_tok.nl {
        sb.write_char('\n')
      } else if first_tok.sp {
        sb.write_char(' ')
      }
    }
    sb.write_string(s)
    first = false
  }
  let mut i = 0
  while i < seg.length() {
    let item = seg[i]
    let prev : TT? = if i > 0 { Some(seg[i - 1]) } else { None }
    let prev_dot = match prev {
      Some(p) => p.is_leaf_punct(".") || p.is_leaf_punct("?.")
      None => false
    }
    match item {
      Leaf(t) =>
        match t.kind {
          Ident =>
            if prev_dot {
              add(t, t.text)
            } else if t.text == "match" {
              in_match = true
              add(t, t.text)
            } else {
              let (text, used) = self.tr_ident(t, seg, i)
              add(t, text)
              i = i + used
            }
          Num => add(t, t.text)
          Str => add(t, mbt_string(t.text))
          Template =>
            if i > 0 && seg[i - 1].is_leaf_ident("mbt") {
              // handled together with the `mbt` identifier
              ()
            } else {
              add(t, self.tr_template(t))
            }
          Atom => add(t, t.text)
          Punct =>
            add(
              t,
              match t.text {
                "===" => "=="
                "!==" => "!="
                "..." => ".."
                "++" => "+= 1"
                "--" => "-= 1"
                "?." => {
                  self.err(t.off, "optional chaining '?.' is not supported")
                  "."
                }
                "??" => {
                  self.err(
                    t.off,
                    "'??' is not supported; use Option methods such as .unwrap_or(...)",
                  )
                  "||"
                }
                p => p
              },
            )
        }
      Group(o, items, c) => {
        let text = if o.text == "{" {
          if in_match && !raw {
            in_match = false
            "{\n" + self.tr_seq_raw_block(items) + "\n}"
          } else if raw || brace_is_block(prev) {
            if raw {
              "{" + self.tr_flat(items[:], raw=true) + "\n}"
            } else {
              block_text(self.tr_block(items))
            }
          } else {
            self.tr_object(items)
          }
        } else if o.text == "(" {
          "(" + self.tr_seq(items[:], raw~) + ")"
        } else {
          "[" + self.tr_seq(items[:], raw~) + "]"
        }
        ignore(c)
        add(o, text)
      }
    }
    i = i + 1
  }
  sb.to_string()
}

///|
fn Gen::tr_seq_raw_block(self : Gen, items : Array[TT]) -> String {
  self.tr_flat(items[:], raw=true)
}

///|
/// An object literal `{ a: 1, b, ...rest }` (MoonBit struct literal).
fn Gen::tr_object(self : Gen, items : Array[TT]) -> String {
  if items.length() == 0 {
    return "{}"
  }
  let parts : Array[String] = []
  for seg in split_top(items[:], ",") {
    if seg.length() == 0 {
      continue
    }
    if seg.length() >= 2 && seg[1].is_leaf_punct(":") {
      let key = match seg[0] {
        Leaf(t) if t.kind == Str => t.text
        other => other.first().text
      }
      parts.push(key + ": " + self.tr_item(seg[2:]))
    } else if seg.length() == 1 &&
      seg[0].first().kind == Ident &&
      self.lookup(seg[0].first().text) is None &&
      self.src.syms.contains(seg[0].first().text) {
      // `{ TITLE }` with a renamed helper: the field keeps the written name
      let n = seg[0].first().text
      parts.push(n + ": " + self.src.syms[n])
    } else {
      parts.push(self.tr_item(seg[:]))
    }
  }
  "{ " + parts.join(", ") + " }"
}

///|
/// Translate the identifier at `seg[i]`; returns the text and how many
/// further elements were consumed.
fn Gen::tr_ident(
  self : Gen,
  t : Tok,
  seg : ArrayView[TT],
  i : Int32,
) -> (String, Int32) {
  let name = t.text
  let next : TT? = if i + 1 < seg.length() { Some(seg[i + 1]) } else { None }
  let empty_call = match next {
    Some(Group(o, items, _)) => o.text == "(" && items.length() == 0
    _ => false
  }
  match self.lookup(name) {
    Some({ kind: Signal, mbt, }) | Some({ kind: Memo, mbt, }) => {
      self.reactive = true
      self.has_local = true
      if empty_call {
        (mbt + ".get()", 1)
      } else {
        (mbt, 0)
      }
    }
    Some({ kind: Resource, mbt, }) => {
      self.reactive = true
      self.has_local = true
      if empty_call {
        (mbt + ".value()", 1)
      } else {
        (mbt, 0)
      }
    }
    Some({ kind: Setter(sig), .. }) => {
      self.has_local = true
      match next {
        Some(Group(o, items, _)) if o.text == "(" => {
          let is_fn = has_top_arrow(items[:]) ||
            (items.length() > 0 && items[0].is_leaf_ident("fn"))
          let args = self.tr_seq(items[:])
          (
            (if is_fn { sig + ".update(" } else { sig + ".set(" }) + args + ")",
            1,
          )
        }
        _ => {
          self.err(
            t.off,
            "setter '\{name}' must be called: \{name}(value) or \{name}(prev => next)",
          )
          (sig, 0)
        }
      }
    }
    Some({ kind: Accessor, mbt, }) => {
      self.reactive = true
      self.has_local = true
      (mbt, 0)
    }
    Some({ kind: Plain, mbt, }) => {
      self.has_local = true
      (mbt, 0)
    }
    Some({ kind: Shadow, mbt, }) => (mbt, 0)
    Some({ kind: Prop(pv), .. }) => {
      if pv.reactive {
        self.reactive = true
      }
      if pv.has_local {
        self.has_local = true
      }
      (pv.text, 0)
    }
    Some({ kind: Props(map, _), .. }) =>
      match (next, if i + 2 < seg.length() { Some(seg[i + 2]) } else { None }) {
        (Some(dot), Some(Leaf(pn))) if dot.is_leaf_punct(".") &&
          pn.kind == Ident =>
          if pn.text == "children" {
            self.err(
              pn.off,
              "'children' can only be used as the JSX child {props.children}",
            )
            ("()", 2)
          } else {
            match map.get(pn.text) {
              Some(pv) => {
                if pv.reactive {
                  self.reactive = true
                }
                if pv.has_local {
                  self.has_local = true
                }
                (pv.text, 2)
              }
              None => {
                self.err(
                  pn.off,
                  "prop '\{pn.text}' was not passed to this component; give it a default with function Name({ \{pn.text} = ... }: ...)",
                )
                ("()", 2)
              }
            }
          }
        _ => {
          self.err(
            t.off,
            "'\{name}' (the props object) must be used as \{name}.<prop>",
          )
          ("()", 0)
        }
      }
    Some({ kind: Children(_), .. }) => {
      self.err(t.off, "'children' can only be used as the JSX child {children}")
      ("()", 0)
    }
    None =>
      if name == "mbt" &&
        i + 1 < seg.length() &&
        (match seg[i + 1] {
          Leaf(n) => n.kind == Template
          _ => false
        }) {
        (self.tr_raw_template(seg[i + 1].first()), 1)
      } else if name == "null" {
        ("None", 0)
      } else if name == "createSignal" || name == "createResource" {
        self.err(
          t.off,
          "\{name} can only be used as a declaration in a component: const [x, setX] = createSignal(...)",
        )
        (name, 0)
      } else if unsupported_words.contains(name) {
        self.err(t.off, "'\{name}' is not supported in Luna TSX expressions")
        (name, 0)
      } else if self.src.syms.contains(name) {
        // a top-level helper of this file that is renamed in the output
        (self.src.syms[name], 0)
      } else {
        match (dsl_call_target(name), next) {
          (Some(target), Some(Group(o, _, _))) if o.text == "(" => {
            if name == "theme" || name == "palette" || name == "isDark" {
              self.reactive = true
            }
            (target, 0)
          }
          _ => (name, 0)
        }
      }
  }
}

///|
/// A block of statements (the inside of `{ ... }`).
fn Gen::tr_block(self : Gen, items : Array[TT]) -> String {
  let inner = Scope::new(Some(self.scope))
  let out : Array[String] = []
  self.with_scope(inner, fn() {
    for seg in split_stmts(items) {
      out.push(self.tr_stmt(seg, inner))
    }
  })
  out.join("\n")
}

///|
/// The body of `if` / `for` / `while`: a block or a single statement.
fn Gen::tr_body(self : Gen, seg : ArrayView[TT]) -> String {
  if seg.length() == 1 && seg[0].is_group("{") {
    "{\n" + self.tr_block(seg[0].items()) + "\n}"
  } else {
    "{\n" + self.tr_stmt(seg.to_owned(), self.scope) + "\n}"
  }
}

///|
fn Gen::tr_stmt(self : Gen, seg : Array[TT], scope : Scope) -> String {
  if seg.length() == 0 {
    return ""
  }
  let head = match seg[0] {
    Leaf(t) if t.kind == Ident => t.text
    _ => ""
  }
  match head {
    "const" | "let" | "var" => {
      let mutable = head != "const"
      // let [mut] name [: Type] = expr
      let eq = find_leaf(seg[:], "=")
      if seg.length() < 2 {
        self.err(seg[0].first().off, "incomplete declaration")
        return ""
      }
      match seg[1] {
        Leaf(n) if n.kind == Ident => {
          let colon = find_leaf(seg[:], ":")
          let ty = if colon == 2 && (eq < 0 || colon < eq) {
            " : " + self.tr_type(seg[3:if eq < 0 { seg.length() } else { eq }])
          } else {
            ""
          }
          let mbt = n.text + self.suffix
          if eq < 0 {
            self.err(n.off, "declaration of '\{n.text}' needs an initial value")
            return ""
          }
          let value = self.tr_item(seg[eq + 1:])
          scope.bind_name(n.text, Plain, mbt)
          "let \{if mutable { "mut " } else { "" }}\{mbt}\{ty} = \{value}"
        }
        other => {
          self.err(
            other.first().off,
            "destructuring declarations are not supported here",
          )
          ""
        }
      }
    }
    "if" =>
      if seg.length() >= 3 && seg[1].is_group("(") {
        let cond = self.tr_seq(seg[1].items()[:])
        let mut k = 2
        let body_start = 2
        // find the end of the then-branch: a block, or tokens up to `else`
        let mut then_end = 3
        if seg[2].is_group("{") {
          then_end = 3
        } else {
          let mut j = 2
          while j < seg.length() && !seg[j].is_leaf_ident("else") {
            j = j + 1
          }
          then_end = j
        }
        k = then_end
        let then_text = self.tr_body(seg[body_start:then_end])
        let sb = StringBuilder()
        sb.write_string("if \{cond} \{then_text}")
        if k < seg.length() && seg[k].is_leaf_ident("else") {
          let rest = seg[k + 1:]
          if rest.length() > 0 && rest[0].is_leaf_ident("if") {
            sb.write_string(" else " + self.tr_stmt(rest.to_owned(), scope))
          } else {
            sb.write_string(" else " + self.tr_body(rest))
          }
        }
        sb.to_string()
      } else {
        self.err(seg[0].first().off, "expected 'if (condition) ...'")
        ""
      }
    "while" =>
      if seg.length() >= 3 && seg[1].is_group("(") {
        "while \{self.tr_seq(seg[1].items()[:])} \{self.tr_body(seg[2:])}"
      } else {
        self.err(seg[0].first().off, "expected 'while (condition) ...'")
        ""
      }
    "for" =>
      if seg.length() >= 3 && seg[1].is_group("(") {
        let items = seg[1].items()
        let parts = split_top(items[:], ";")
        let inner = Scope::new(Some(self.scope))
        self.with_scope(inner, fn() {
          if parts.length() == 3 {
            // for (let i = 0; i < n; i++) -> for i = 0; i < n; i = i + 1
            let init = parts[0]
            let mut init_text = ""
            if init.length() >= 4 &&
              (init[0].is_leaf_ident("let") || init[0].is_leaf_ident("const")) {
              let eq = find_leaf(init[:], "=")
              match init[1] {
                Leaf(n) if eq >= 0 => {
                  inner.bind_name(n.text, Shadow, n.text)
                  init_text = n.text + " = " + self.tr_item(init[eq + 1:])
                }
                _ =>
                  self.err(init[0].first().off, "unsupported 'for' initializer")
              }
            } else if init.length() > 0 {
              init_text = self.tr_item(init[:])
            }
            let cond = self.tr_item(parts[1][:])
            let upd = parts[2]
            let upd_text = if upd.length() == 2 && upd[1].is_leaf_punct("++") {
              "\{upd[0].first().text} = \{upd[0].first().text} + 1"
            } else if upd.length() == 2 && upd[1].is_leaf_punct("--") {
              "\{upd[0].first().text} = \{upd[0].first().text} - 1"
            } else {
              self.tr_item(upd[:])
            }
            "for \{init_text}; \{cond}; \{upd_text} \{self.tr_body(seg[2:])}"
          } else if items.length() >= 4 &&
            (items[0].is_leaf_ident("const") || items[0].is_leaf_ident("let")) &&
            items[2].is_leaf_ident("of") {
            let v = items[1].first().text
            inner.bind_name(v, Shadow, v)
            "for \{v} in \{self.tr_item(items[3:])} \{self.tr_body(seg[2:])}"
          } else {
            self.err(
              seg[0].first().off,
              "unsupported 'for' loop; use 'for (const x of xs)' or a counting loop",
            )
            ""
          }
        })
      } else {
        self.err(seg[0].first().off, "expected 'for (...)'")
        ""
      }
    "return" =>
      if seg.length() == 1 {
        "return"
      } else {
        "return " + self.tr_item(seg[1:])
      }
    "function" =>
      if seg.length() >= 4 {
        match (seg[1], seg[2], seg[seg.length() - 1]) {
          (Leaf(n), p, body) if n.kind == Ident &&
            p.is_group("(") &&
            body.is_group("{") => {
            let fname = n.text + self.suffix
            scope.bind_name(n.text, Plain, fname)
            let ps = self.arrow_params(seg[2:3])
            let inner = Scope::new(Some(self.scope))
            for p in ps {
              inner.bind_name(p.0, Shadow, p.0)
            }
            let plist = ps
              .map(fn(p) {
                match p.1 {
                  Some(ty) => p.0 + " : " + ty
                  None => p.0
                }
              })
              .join(", ")
            let b = self.with_scope(inner, fn() { self.tr_block(body.items()) })
            "fn \{fname}(\{plist}) {\n\{b}\n}"
          }
          _ => {
            self.err(seg[0].first().off, "unsupported function declaration")
            ""
          }
        }
      } else {
        self.err(seg[0].first().off, "unsupported function declaration")
        ""
      }
    "createEffect" | "createRenderEffect" | "createMemo" =>
      "ignore(\{self.tr_item(seg[:])})"
    _ =>
      if is_bool_statement_call(seg[:]) {
        "ignore(\{self.tr_item(seg[:])})"
      } else {
        self.tr_item(seg[:])
      }
  }
}
