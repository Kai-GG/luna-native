///|
let container_tags : Array[(String, String)] = [
  ("Column", "column"),
  ("Row", "row"),
  ("Scroll", "scroll"),
  ("Block", "block"),
  ("Grid", "grid"),
]

///|
let known_tags : Array[String] = [
  "Window", "Menu", "MenuItem", "MenuSeparator", "Column", "Row", "Scroll", "Block",
  "Grid", "Text", "Label", "Button", "Input", "Textarea", "Checkbox", "Toggle", "Switch",
  "Image", "Select", "Progress", "Slider", "ContextMenu", "Shortcut", "Spacer", "Show",
  "For", "Fragment", "VirtualList", "SplitPane", "Tabs", "Tab", "Markdown", "RichText",
  "Table", "TableColumn", "Tree", "Modal", "Popover",
]

///|
let fit_names : Array[(String, String)] = [
  ("contain", "@core.Contain"),
  ("cover", "@core.Cover"),
  ("fill", "@core.Fill"),
  ("none", "@core.Original"),
]

///|
let cursor_names : Array[(String, String)] = [
  ("default", "@core.cursor_default"),
  ("pointer", "@core.cursor_pointer"),
  ("text", "@core.cursor_text"),
  ("wait", "@core.cursor_wait"),
  ("not-allowed", "@core.cursor_not_allowed"),
  ("crosshair", "@core.cursor_crosshair"),
  ("ew-resize", "@core.cursor_ew_resize"),
  ("ns-resize", "@core.cursor_ns_resize"),
]

///|
fn html_hint(tag : String) -> String? {
  match tag {
    "div" | "section" | "main" | "article" | "ul" | "ol" | "nav" =>
      Some("Column")
    "span" | "p" | "label" | "h1" | "h2" | "h3" | "li" => Some("Text")
    "button" => Some("Button")
    "input" => Some("Input")
    "textarea" => Some("Textarea")
    "img" => Some("Image")
    "select" => Some("Select")
    "progress" => Some("Progress")
    _ => None
  }
}

///|
fn Gen::alloc_static_id(self : Gen) -> Int32 {
  let id = self.next_id
  self.next_id = id + 1
  id
}

///|
fn find_attr(el : ElementNode, name : String) -> Attr? {
  for a in el.attrs {
    if a.name == name {
      return Some(a)
    }
  }
  None
}

///|
/// Report unknown and duplicate attributes of `<tag>`.
fn Gen::check_attrs(
  self : Gen,
  el : ElementNode,
  allowed : Array[String],
) -> Unit {
  let seen : Array[String] = []
  for a in el.attrs {
    if !allowed.contains(a.name) {
      self.err(
        a.off,
        "unknown prop '\{a.name}' on <\{el.tag}>; valid props: \{allowed.join(", ")}",
      )
    } else if seen.contains(a.name) {
      self.err(a.off, "duplicate prop '\{a.name}' on <\{el.tag}>")
    }
    seen.push(a.name)
  }
}

///|
/// An attribute value as an expression.
fn Gen::attr_out(self : Gen, a : Attr) -> ExprOut {
  match a.value {
    Str(s) => { text: mbt_string(s), reactive: false, has_local: false, }
    Flag => { text: "true", reactive: false, has_local: false, }
    Expr(toks) => self.collect(fn() { self.tr_item(build_tree(toks)) })
    Jsx(_) => {
      self.err(a.off, "prop '\{a.name}' cannot be JSX here")
      { text: "()", reactive: false, has_local: false, }
    }
  }
}

///|
/// The element ID expression; dynamic elements get `rt.new_id()`.
fn Gen::alloc_id(self : Gen, el : ElementNode, sink : Array[String]) -> String {
  let named = find_attr(el, "id")
  if self.in_dynamic {
    self.next_dyn = self.next_dyn + 1
    let name = "_id\{self.next_dyn}"
    sink.push("let \{name} = rt.new_id()")
    match named {
      Some(a) =>
        self.err(
          a.off,
          "'id' names a static element; elements inside <Show> / <For> get their IDs at runtime",
        )
      None => ()
    }
    return name
  }
  let id = self.alloc_static_id()
  match named {
    Some({ value: Str(n), off, .. }) =>
      if !is_ident_name(n) {
        self.err(
          off,
          "id \"\{n}\" must be a lowercase identifier (letters, digits, underscores)",
        )
      } else if self.named.any(fn(p) { p.0 == n }) {
        self.err(off, "duplicate id \"\{n}\"")
      } else {
        self.named.push((n, id))
      }
    Some({ off, .. }) =>
      self.err(off, "'id' must be a string literal, e.g. id=\"add_button\"")
    None => ()
  }
  id.to_string()
}

///|
fn is_ident_name(s : String) -> Bool {
  if s == "" {
    return false
  }
  let cs = s.to_array()
  let n0 = cs[0].to_int()
  if !(n0 >= 'a'.to_int() && n0 <= 'z'.to_int()) && cs[0] != '_' {
    return false
  }
  for c in cs {
    let n = c.to_int()
    if !((n >= 'a'.to_int() && n <= 'z'.to_int()) || is_digit(c) || c == '_') {
      return false
    }
  }
  true
}

///|
fn Gen::register(
  self : Gen,
  table : String,
  id : String,
  handler : String,
  sink : Array[String],
) -> Unit {
  self.uses[table] = true
  sink.push("self.\{table}[\{id}] = \{handler}")
  if self.in_dynamic {
    sink.push("rt.on_cleanup(fn() { self.\{table}.remove(\{id}) })")
  }
}

///|
/// Register the handler attribute `name` (if present) in `table`.
fn Gen::handler(
  self : Gen,
  el : ElementNode,
  names : Array[String],
  table : String,
  id : String,
  sink : Array[String],
) -> Unit {
  for n in names {
    match find_attr(el, n) {
      Some(a) =>
        match a.value {
          Expr(_) => {
            let out = self.attr_out(a)
            // Handlers of one-argument events may ignore the argument.
            let text = if (
                table == "text" ||
                table == "toggle" ||
                table == "focus" ||
                table == "option" ||
                table == "slide"
              ) &&
              out.text.has_prefix("fn() ") {
              "fn(_) " + substr(out.text, 5, out.text.length())
            } else if table == "imgload" && out.text.has_prefix("fn() ") {
              "fn(_, _) " + substr(out.text, 5, out.text.length())
            } else {
              out.text
            }
            self.register(table, id, text, sink)
          }
          _ => self.err(a.off, "'\{n}' needs a function: \{n}={() => ...}")
        }
      None => ()
    }
  }
}

///|
fn Gen::style_arg(
  self : Gen,
  el : ElementNode,
  id : String,
  args : Array[String],
  sink : Array[String],
  extra_grow~ : Bool = false,
  kind~ : String = "column",
) -> Unit {
  let out : StyleOut = match find_attr(el, "style") {
    Some(a) =>
      match a.value {
        Expr(toks) => self.lower_style(toks, scroll=kind == "scroll")
        _ => {
          self.err(
            a.off,
            "style must be an object: style={{ width: 100, padding: 8 }}",
          )
          { base: None, base_dynamic: false, fields: [], visual: [], }
        }
      }
    None => { base: None, base_dynamic: false, fields: [], visual: [], }
  }
  if extra_grow && !out.fields.any(fn(f) { f.name == "flex_grow" }) {
    out.fields.push({ name: "flex_grow", expr: "1.0", dynamic: false, })
  }
  if out.base is None && out.fields.length() == 0 && out.visual.length() == 0 {
    return
  }
  if out.is_dynamic() {
    // `grid()` / `block()` only turn a default `Flex` display into Grid / Block
    // at construction; a rebuilt dynamic style must keep that display.
    let display = match kind {
      "grid" => Some("@core.Display::Grid")
      "block" => Some("@core.Display::Block")
      _ => None
    }
    match display {
      Some(d) if !out.fields.any(fn(f) { f.name == "display" }) =>
        out.fields.push({ name: "display", expr: d, dynamic: false, })
      _ => ()
    }
    let skeleton = out.render(false)
    if skeleton != "@core.Style::new()" {
      args.push("style=\{skeleton}")
    }
    if out.visual_only_dynamic() {
      // only colours / fonts / opacity change: the layout style is not rebuilt
      sink.push("rt.bind_visual_style(\{id}, fn() { \{out.render_visual()} })")
    } else {
      sink.push("rt.bind_style(\{id}, fn() { \{out.render(true)} })")
    }
  } else {
    args.push("style=\{out.render(true)}")
  }
}

///|
fn Gen::cursor_arg(
  self : Gen,
  el : ElementNode,
  id : String,
  args : Array[String],
  sink : Array[String],
) -> Unit {
  match find_attr(el, "cursor") {
    None => ()
    Some(a) =>
      match a.value {
        Str(s) =>
          match table_lookup(cursor_names, s) {
            Some(c) => args.push("cursor=\{c}")
            None =>
              self.err(
                a.off,
                "unknown cursor \"\{s}\"; expected one of \{table_names(cursor_names)}",
              )
          }
        _ => {
          let out = self.attr_out(a)
          if self.needs_binding(out) {
            sink.push("rt.bind_cursor(\{id}, fn() { \{out.text} })")
          } else {
            args.push("cursor=\{out.text}")
          }
        }
      }
  }
}

///|
fn Gen::bool_arg(
  self : Gen,
  el : ElementNode,
  name : String,
  bind : String,
  arg : String,
  negate : Bool,
  id : String,
  args : Array[String],
  sink : Array[String],
) -> Unit {
  match find_attr(el, name) {
    None => ()
    Some(a) => {
      let out = self.attr_out(a)
      let text = if negate { "!(\{out.text})" } else { out.text }
      if self.needs_binding(out) {
        sink.push("rt.\{bind}(\{id}, fn() { \{text} })")
      } else {
        args.push("\{arg}=\{text}")
      }
    }
  }
}

///|
priv enum TextPart {
  Lit(String)
  Ex(ExprOut)
}

///|
fn Gen::children_ref(self : Gen, toks : Array[Tok]) -> ChildrenVal? {
  let tree = build_tree(toks)
  if tree.length() == 1 {
    match tree[0] {
      Leaf(t) if t.kind == Ident =>
        match self.lookup(t.text) {
          Some({ kind: Children(ch), .. }) => return Some(ch)
          _ => ()
        }
      _ => ()
    }
  }
  if tree.length() == 3 && tree[1].is_leaf_punct(".") {
    match (tree[0], tree[2]) {
      (Leaf(a), Leaf(b)) if a.kind == Ident && b.is_ident("children") =>
        match self.lookup(a.text) {
          Some({ kind: Props(_, Some(ch)), .. }) => return Some(ch)
          _ => ()
        }
      _ => ()
    }
  }
  None
}

///|
fn Gen::text_parts(
  self : Gen,
  nodes : Array[Node],
  parts : Array[TextPart],
  tag : String,
) -> Unit {
  for n in nodes {
    match n {
      Text(s, _) => parts.push(Lit(s))
      Expr(toks, _) =>
        match self.children_ref(toks) {
          Some(ch) =>
            self.in_file(ch.src, ch.ns, fn() {
              self.with_scope(ch.scope, fn() {
                self.text_parts(ch.nodes, parts, tag)
              })
            })
          None =>
            parts.push(
              Ex(self.collect(fn() { self.tr_item(build_tree(toks)) })),
            )
        }
      Element(e) =>
        self.err(
          e.tag_off,
          "<\{e.tag}> cannot be nested inside <\{tag}>, which only holds text",
        )
      Render(_, _, off) =>
        self.err(off, "a render function is only allowed as the child of <For>")
    }
  }
}

///|
/// Text content: the skeleton string and, when it depends on reactive state,
/// the binding that keeps it up to date.
fn Gen::text_content(
  self : Gen,
  el : ElementNode,
  id : String,
  sink : Array[String],
) -> String {
  let parts : Array[TextPart] = []
  self.text_parts(el.children, parts, el.tag)
  let mut dynamic = false
  let sb = StringBuilder()
  sb.write_char('"')
  for p in parts {
    match p {
      Lit(s) => sb.write_string(escape_mbt_string(s))
      Ex(out) => {
        if self.needs_binding(out) {
          dynamic = true
        }
        write_interpolated(sb, out.text)
      }
    }
  }
  sb.write_char('"')
  let text = sb.to_string()
  if dynamic {
    sink.push("rt.bind_text(\{id}, fn() { \{text} })")
    "\"\""
  } else {
    text
  }
}

///|
/// Splice an expression into a string literal under construction. A plain
/// string literal is inlined instead of being interpolated.
fn write_interpolated(sb : StringBuilder, text : String) -> Unit {
  if text.length() >= 2 &&
    text.has_prefix("\"") &&
    text.has_suffix("\"") &&
    is_simple_atom(text) {
    sb.write_string(substr(text, 1, text.length() - 1))
  } else {
    sb.write_string("\\{")
    sb.write_string(text)
    sb.write_string("}")
  }
}

///|
fn Gen::static_text(
  self : Gen,
  nodes : Array[Node],
  what : String,
  off : Int32,
) -> String {
  let parts : Array[TextPart] = []
  self.text_parts(nodes, parts, what)
  let sb = StringBuilder()
  sb.write_char('"')
  for p in parts {
    match p {
      Lit(s) => sb.write_string(escape_mbt_string(s))
      Ex(out) => {
        if out.reactive || out.has_local {
          self.err(
            off,
            "\{what} must not depend on reactive state or local values",
          )
        }
        write_interpolated(sb, out.text)
      }
    }
  }
  sb.write_char('"')
  sb.to_string()
}

///|
fn is_blank_text(n : Node) -> Bool {
  match n {
    Text(s, _) => s == ""
    _ => false
  }
}

///|
/// Split the `<ContextMenu>` children off a list of JSX children: the menu
/// belongs to the parent element, it is not one of its children.
fn split_context_menus(
  nodes : Array[Node],
) -> (Array[Node], Array[ElementNode]) {
  let kids : Array[Node] = []
  let menus : Array[ElementNode] = []
  for n in nodes {
    match n {
      Element({ tag: "ContextMenu", .. } as m) => menus.push(m)
      _ => kids.push(n)
    }
  }
  (kids, menus)
}

///|
/// The `menu=[...]` constructor argument for the `<ContextMenu>`s of an
/// element (more than one is an error).
fn Gen::context_menu_arg(
  self : Gen,
  menus : Array[ElementNode],
  id : String,
  args : Array[String],
  sink : Array[String],
) -> Unit {
  if menus.length() == 0 {
    return
  }
  if menus.length() > 1 {
    self.err(menus[1].tag_off, "an element can have only one <ContextMenu>")
  }
  let m = menus[0]
  self.check_attrs(m, [])
  let dynamic : Array[Bool] = []
  let entries = self.menu_entries(
    m.children,
    "ContextMenu",
    sink,
    true,
    dynamic,
  )
  if dynamic.length() == 0 {
    // static: part of the element's constructor
    let items : Array[String] = []
    for e in entries {
      match e {
        Item(x) => items.push(x)
        Cond(_, _, _) => ()
      }
    }
    if items.length() > 0 {
      args.push("menu=[\n\{items.join(",\n")},\n]")
    }
  } else {
    // reactive labels / states or conditional entries: one binding rebuilds
    // the entry list, the runtime sends a patch only when it changed
    sink.push(
      "rt.bind_context_menu(\{id}, fn() {\nlet items : Array[@core.MenuItem] = []\n\{menu_entry_stmts(entries)}\nitems\n})",
    )
  }
}

///|
fn widget_expr(
  ctor : String,
  id : String,
  first : String?,
  args : Array[String],
) -> String {
  let sb = StringBuilder()
  sb.write_string("@core.\{ctor}(\{id}")
  match first {
    Some(f) => {
      sb.write_string(", ")
      sb.write_string(f)
    }
    None => ()
  }
  for a in args {
    sb.write_string(", ")
    sb.write_string(a)
  }
  sb.write_string(")")
  sb.to_string()
}

///|
fn Gen::no_children(self : Gen, el : ElementNode, kids : Array[Node]) -> Unit {
  if kids.any(fn(n) { !is_blank_text(n) }) {
    self.err(el.tag_off, "<\{el.tag}> takes no children")
  }
}

///|
/// A prop that is either a static skeleton argument or, when it reads
/// reactive state, a binding: returns the argument text for the skeleton
/// (`None` when only the binding sets it).
fn Gen::widget_prop(
  self : Gen,
  el : ElementNode,
  name : String,
  bind : String,
  arg : String,
  id : String,
  args : Array[String],
  sink : Array[String],
  wrap~ : String = "",
) -> Unit {
  match find_attr(el, name) {
    None => ()
    Some(a) => {
      let out = self.attr_out(a)
      let text = if wrap == "" { out.text } else { wrap + "(" + out.text + ")" }
      if self.needs_binding(out) {
        sink.push("rt.\{bind}(\{id}, fn() { \{text} })")
      } else {
        args.push("\{arg}=\{text}")
      }
    }
  }
}

///|
/// Generate child nodes into element expressions.
fn Gen::gen_nodes(
  self : Gen,
  nodes : Array[Node],
  sink : Array[String],
) -> Array[String] {
  let out : Array[String] = []
  for n in nodes {
    match n {
      Text(s, off) =>
        if s != "" {
          self.err(
            off, "text is only allowed inside <Text>, <Button>, <Checkbox> and <Toggle>; wrap it in <Text>",
          )
        }
      Expr(toks, off) =>
        match self.children_ref(toks) {
          Some(ch) =>
            self.in_file(ch.src, ch.ns, fn() {
              self.with_scope(ch.scope, fn() {
                for e in self.gen_nodes(ch.nodes, sink) {
                  out.push(e)
                }
              })
            })
          None =>
            self.err(
              off, "expressions are only allowed inside text elements, or as {props.children}; use <Show> / <For> or {cond ? <A /> : <B />} / {cond && <A />} for conditional and repeated UI",
            )
        }
      Render(_, _, off) =>
        self.err(off, "a render function is only allowed as the child of <For>")
      Element(el) =>
        for e in self.gen_element(el, sink) {
          out.push(e)
        }
    }
  }
  out
}

///|
/// The generated pieces of a `<Show>` branch, a `<For>` row or a fallback:
/// the statements that allocate IDs and declare bindings, then the one or
/// more element expressions (a fragment `<>..</>` or several siblings).
priv struct Region {
  stmts : Array[String]
  exprs : Array[String]
}

///|
fn Gen::gen_region(
  self : Gen,
  nodes : Array[Node],
  what : String,
  off : Int32,
) -> Region {
  let saved = self.in_dynamic
  self.in_dynamic = true
  let inner : Array[String] = []
  let exprs = self.gen_nodes(nodes, inner)
  self.in_dynamic = saved
  if exprs.length() == 0 {
    self.err(
      off,
      "\{what} must contain at least one element; put an element or a fragment <>...</> in it",
    )
    return { stmts: [], exprs: ["()"], }
  }
  { stmts: inner, exprs, }
}

///|
/// The closure body of a region: the statements, then either the single
/// element (`many` is false) or an array literal of all of them.
fn Region::body(self : Region, many : Bool) -> String {
  let lines = self.stmts.copy()
  if many {
    lines.push("[\n" + self.exprs.join(",\n") + ",\n]")
  } else {
    lines.push(self.exprs[0])
  }
  lines.join("\n")
}

///|
fn Gen::container_kind(self : Gen, el : ElementNode) -> String {
  match find_attr(el, "kind") {
    Some({ value: Str(k), off, .. }) =>
      match table_lookup(container_tags.map(fn(p) { (p.1, p.1) }), k) {
        Some(c) => c
        None => {
          self.err(
            off, "kind must be one of \"column\", \"row\", \"scroll\", \"block\", \"grid\"",
          )
          "column"
        }
      }
    Some({ off, .. }) => {
      self.err(off, "kind must be a string literal")
      "column"
    }
    None => "column"
  }
}

///|
fn Gen::gen_show(self : Gen, el : ElementNode, sink : Array[String]) -> String {
  self.check_attrs(el, ["when", "fallback", "style", "cursor", "kind", "id"])
  sink.push(self.mark(el.tag_off))
  let id = self.alloc_id(el, sink)
  let kind = self.container_kind(el)
  let args : Array[String] = []
  self.style_arg(el, id, args, sink, kind~)
  self.cursor_arg(el, id, args, sink)
  let body = el.children.filter(fn(n) { !is_blank_text(n) })
  let when_out : ExprOut = match find_attr(el, "when") {
    Some(a) => self.attr_out(a)
    None => {
      self.err(el.tag_off, "<Show> needs a when={condition} prop")
      { text: "false", reactive: false, has_local: false, }
    }
  }
  if body.length() == 0 {
    self.err(el.tag_off, "<Show> needs a child element")
  } else {
    let then_r = self.gen_region(body, "<Show>", el.tag_off)
    let mut else_r : Region? = None
    match find_attr(el, "fallback") {
      Some({ value: Jsx(fb), .. }) =>
        else_r = Some(self.gen_region([Element(fb)], "fallback", fb.tag_off))
      Some({ off, .. }) =>
        self.err(
          off, "fallback must be an element: fallback={<Text>Nothing here</Text>}",
        )
      None => ()
    }
    // The single-element form keeps the plain `rt.show` call; a fragment in
    // either branch switches both to `rt.show_many`.
    let many = then_r.exprs.length() != 1 ||
      (match else_r {
        Some(r) => r.exprs.length() != 1
        None => false
      })
    let mut call = "rt.\{if many { "show_many" } else { "show" }}(\{id}, fn() { \{when_out.text} }, fn() {\n\{then_r.body(many)}\n}"
    match else_r {
      Some(r) => call = call + ", else_=fn() {\n\{r.body(many)}\n}"
      None => ()
    }
    sink.push(call + ")")
  }
  container_expr(kind, id, [], args)
}

///|
fn container_expr(
  kind : String,
  id : String,
  children : Array[String],
  args : Array[String],
) -> String {
  let sb = StringBuilder()
  sb.write_string("@core.\{kind}(\{id}, [")
  if children.length() > 0 {
    sb.write_string("\n")
    for c in children {
      sb.write_string(c)
      sb.write_string(",\n")
    }
  }
  sb.write_string("]")
  for a in args {
    sb.write_string(", ")
    sb.write_string(a)
  }
  sb.write_string(")")
  sb.to_string()
}

///|
fn Gen::gen_for(self : Gen, el : ElementNode, sink : Array[String]) -> String {
  self.check_attrs(el, ["each", "key", "style", "cursor", "kind", "id"])
  sink.push(self.mark(el.tag_off))
  let id = self.alloc_id(el, sink)
  let kind = self.container_kind(el)
  let args : Array[String] = []
  self.style_arg(el, id, args, sink, kind~)
  self.cursor_arg(el, id, args, sink)
  let each_out : ExprOut = match find_attr(el, "each") {
    Some(a) => self.attr_out(a)
    None => {
      self.err(el.tag_off, "<For> needs an each={list} prop")
      { text: "[]", reactive: false, has_local: false, }
    }
  }
  let key_out : ExprOut = match find_attr(el, "key") {
    Some(a) => self.attr_out(a)
    None => {
      self.err(
        el.tag_off,
        "<For> needs a key={(item) => key} prop so rows keep their identity",
      )
      { text: "fn(x) { x }", reactive: false, has_local: false, }
    }
  }
  let body = el.children.filter(fn(n) { !is_blank_text(n) })
  match body {
    [Render(params, row, off)] => {
      let ps = self.arrow_params(build_tree(params))
      if ps.length() < 1 || ps.length() > 2 {
        self.err(
          off, "the <For> render function takes the item accessor and optionally the index accessor, e.g. {(item, index) => <Row />}",
        )
      } else {
        let inner = Scope::new(Some(self.scope))
        inner.bind_name(ps[0].0, Accessor, ps[0].0)
        if ps.length() == 2 {
          if ps[1].0 == ps[0].0 {
            self.err(
              off, "the <For> item and index parameters need different names",
            )
          }
          inner.bind_name(ps[1].0, Accessor, ps[1].0)
        }
        let rows = self.with_scope(inner, fn() {
          // a fragment row (<>...</>) holds several elements per item
          let nodes = match row.tag {
            "" => row.children
            _ => [Element(row)]
          }
          self.gen_region(nodes, "a <For> row", row.tag_off)
        })
        let many = rows.exprs.length() != 1
        let call = if many {
          "for_each_many"
        } else if ps.length() == 2 {
          "for_each_indexed"
        } else {
          "for_each"
        }
        let params_text = if ps.length() == 2 || many {
          let idx = if ps.length() == 2 { ps[1].0 } else { "_" }
          "\{ps[0].0}, \{idx}"
        } else {
          ps[0].0
        }
        sink.push(
          "rt.\{call}(\{id}, fn() { \{each_out.text} }, \{key_out.text}, fn(\{params_text}) {\n\{rows.body(many)}\n})",
        )
      }
    }
    _ =>
      self.err(
        el.tag_off,
        "<For> needs exactly one child of the form {(item) => <Row ... />} or {(item, index) => <Row ... />}",
      )
  }
  container_expr(kind, id, [], args)
}

///|
fn Gen::gen_element(
  self : Gen,
  el : ElementNode,
  sink : Array[String],
) -> Array[String] {
  let tag = el.tag
  if tag == "" || tag == "Fragment" {
    if tag == "Fragment" {
      self.check_attrs(el, [])
    }
    return self.gen_nodes(el.children, sink)
  }
  match self.components.get(tag) {
    Some(comp) => return self.gen_component(comp, el, sink)
    None => ()
  }
  match tag {
    "Window" | "Menu" | "MenuItem" | "MenuSeparator" => {
      self.err(
        el.tag_off,
        "<\{tag}> is only allowed at the top of the root component (<Window> > <Menu> > <MenuItem>)",
      )
      []
    }
    "Show" => [self.gen_show(el, sink)]
    "For" => [self.gen_for(el, sink)]
    "VirtualList" => [self.gen_virtual_list(el, sink)]
    "SplitPane" => [self.gen_split_pane(el, sink)]
    "Tabs" => [self.gen_tabs(el, sink)]
    "Markdown" | "RichText" => [self.gen_markdown(el, sink)]
    "Table" => [self.gen_table(el, sink)]
    "TableColumn" => {
      self.err(el.tag_off, "<TableColumn> belongs directly inside <Table>")
      []
    }
    "Tree" => [self.gen_tree(el, sink)]
    "Modal" => {
      self.gen_modal(el, sink)
      []
    }
    "Popover" => {
      self.gen_popover(el, sink)
      []
    }
    "Tab" => {
      self.err(el.tag_off, "<Tab> belongs directly inside <Tabs>")
      []
    }
    "Column" | "Row" | "Scroll" | "Block" | "Grid" => {
      self.check_attrs(el, ["id", "style", "cursor", ..pointer_attrs])
      let id = self.alloc_id(el, sink)
      let args : Array[String] = []
      let ctor = match table_lookup(container_tags, tag) {
        Some(c) => c
        None => "column"
      }
      self.style_arg(el, id, args, sink, kind=ctor)
      self.cursor_arg(el, id, args, sink)
      self.pointer_props(el, id, args, sink)
      let (body, menus) = split_context_menus(el.children)
      self.context_menu_arg(menus, id, args, sink)
      let kids = self.gen_nodes(body, sink)
      if el.tag_off == self.overlay_root {
        // the overlay layers go last in the window's root container so they
        // paint over everything else
        for l in self.layers {
          kids.push(l)
        }
        self.layers.clear()
      }
      [container_expr(ctor, id, kids, args)]
    }
    "Spacer" => {
      self.check_attrs(el, ["id", "style"])
      if el.children.any(fn(n) { !is_blank_text(n) }) {
        self.err(el.tag_off, "<Spacer> takes no children")
      }
      let id = self.alloc_id(el, sink)
      let args : Array[String] = []
      self.style_arg(el, id, args, sink, extra_grow=true)
      [container_expr("column", id, [], args)]
    }
    "Text" | "Label" => {
      self.check_attrs(el, ["id", "style", "cursor", ..pointer_attrs])
      let id = self.alloc_id(el, sink)
      let args : Array[String] = []
      self.style_arg(el, id, args, sink)
      self.cursor_arg(el, id, args, sink)
      self.pointer_props(el, id, args, sink)
      let (body, menus) = split_context_menus(el.children)
      self.context_menu_arg(menus, id, args, sink)
      let text = self.text_content({ ..el, children: body, }, id, sink)
      [leaf_expr("label", id, text, args)]
    }
    "Button" => {
      self.check_attrs(
        el,
        [
          "id", "style", "cursor", "enabled", "disabled", "onClick", ..focus_attrs,
        ],
      )
      let id = self.alloc_id(el, sink)
      self.focus_props(el, id, sink)
      let args : Array[String] = []
      self.style_arg(el, id, args, sink)
      self.cursor_arg(el, id, args, sink)
      self.bool_arg(
        el, "enabled", "bind_enabled", "enabled", false, id, args, sink,
      )
      self.bool_arg(
        el, "disabled", "bind_enabled", "enabled", true, id, args, sink,
      )
      self.handler(el, ["onClick"], "press", id, sink)
      let (body, menus) = split_context_menus(el.children)
      self.context_menu_arg(menus, id, args, sink)
      let text = self.text_content({ ..el, children: body, }, id, sink)
      [leaf_expr("button", id, text, args)]
    }
    "Input" | "Textarea" => {
      let extra_props = if tag == "Input" {
        ["placeholder", "password", "onSubmit"]
      } else {
        []
      }
      self.check_attrs(
        el,
        [
          "id", "style", "cursor", "enabled", "disabled", "value", "onInput", "onChange",
          "onFocusChange", ..extra_props, ..focus_attrs,
        ],
      )
      let (body, menus) = split_context_menus(el.children)
      if body.any(fn(n) { !is_blank_text(n) }) {
        self.err(el.tag_off, "<\{tag}> takes no children; use value={...}")
      }
      let id = self.alloc_id(el, sink)
      self.focus_props(el, id, sink)
      let args : Array[String] = []
      self.style_arg(el, id, args, sink)
      self.cursor_arg(el, id, args, sink)
      self.bool_arg(
        el, "enabled", "bind_enabled", "enabled", false, id, args, sink,
      )
      self.bool_arg(
        el, "disabled", "bind_enabled", "enabled", true, id, args, sink,
      )
      self.handler(el, ["onInput", "onChange"], "text", id, sink)
      self.handler(el, ["onFocusChange"], "focus", id, sink)
      if tag == "Input" {
        self.input_extras(el, id, args, sink)
      }
      self.context_menu_arg(menus, id, args, sink)
      let mut text = "\"\""
      match find_attr(el, "value") {
        Some(a) => {
          let out = self.attr_out(a)
          if self.needs_binding(out) {
            sink.push("rt.bind_text(\{id}, fn() { \{out.text} })")
          } else {
            text = out.text
          }
        }
        None => ()
      }
      [
        leaf_expr(
          if tag == "Input" {
            "input"
          } else {
            "textarea"
          },
          id,
          text,
          args,
        ),
      ]
    }
    "Checkbox" | "Toggle" | "Switch" => {
      self.check_attrs(
        el,
        [
          "id", "style", "cursor", "enabled", "disabled", "checked", "onToggle",
          "onChange", "onFocusChange", ..focus_attrs,
        ],
      )
      let id = self.alloc_id(el, sink)
      self.focus_props(el, id, sink)
      let args : Array[String] = []
      self.style_arg(el, id, args, sink)
      self.cursor_arg(el, id, args, sink)
      self.bool_arg(
        el, "enabled", "bind_enabled", "enabled", false, id, args, sink,
      )
      self.bool_arg(
        el, "disabled", "bind_enabled", "enabled", true, id, args, sink,
      )
      self.bool_arg(
        el, "checked", "bind_checked", "checked", false, id, args, sink,
      )
      self.handler(el, ["onToggle", "onChange"], "toggle", id, sink)
      self.handler(el, ["onFocusChange"], "focus", id, sink)
      let (body, menus) = split_context_menus(el.children)
      self.context_menu_arg(menus, id, args, sink)
      let text = self.text_content({ ..el, children: body, }, id, sink)
      [
        leaf_expr(
          if tag == "Checkbox" {
            "checkbox"
          } else {
            "toggle"
          },
          id,
          text,
          args,
        ),
      ]
    }
    "Image" => {
      self.check_attrs(
        el,
        [
          "id", "style", "cursor", "src", "fit", "onLoad", "onError", ..pointer_attrs,
        ],
      )
      let (body, menus) = split_context_menus(el.children)
      self.no_children(el, body)
      let id = self.alloc_id(el, sink)
      let args : Array[String] = []
      self.style_arg(el, id, args, sink)
      self.cursor_arg(el, id, args, sink)
      self.pointer_props(el, id, args, sink)
      self.context_menu_arg(menus, id, args, sink)
      let mut src = "@core.Empty"
      match find_attr(el, "src") {
        Some(a) => {
          let out = self.attr_out(a)
          if self.needs_binding(out) {
            sink.push("rt.bind_image(\{id}, fn() { \{out.text} })")
          } else {
            src = out.text
          }
        }
        None => self.err(el.tag_off, "<Image> needs src={encodedImage(bytes)}")
      }
      match find_attr(el, "fit") {
        Some({ value: Str(f), off, .. }) =>
          match table_lookup(fit_names, f) {
            Some(c) => args.push("fit=\{c}")
            None =>
              self.err(
                off,
                "unknown fit \"\{f}\"; expected one of \{table_names(fit_names)}",
              )
          }
        Some(_) =>
          self.widget_prop(
            el,
            "fit",
            "bind_image_fit",
            "fit",
            id,
            args,
            sink,
            wrap="@core.image_fit_of",
          )
        None => ()
      }
      if find_attr(el, "onLoad") is Some(_) ||
        find_attr(el, "onError") is Some(_) {
        self.uses["imgload"] = true
        self.uses["imgerr"] = true
      }
      self.handler(el, ["onLoad"], "imgload", id, sink)
      self.handler(el, ["onError"], "imgerr", id, sink)
      [widget_expr("image", id, Some(src), args)]
    }
    "Select" => {
      self.check_attrs(
        el,
        [
          "id", "style", "cursor", "enabled", "disabled", "options", "selected",
          "onChange", "onFocusChange", ..focus_attrs,
        ],
      )
      let (body, menus) = split_context_menus(el.children)
      self.no_children(el, body)
      let id = self.alloc_id(el, sink)
      self.focus_props(el, id, sink)
      let args : Array[String] = []
      self.style_arg(el, id, args, sink)
      self.cursor_arg(el, id, args, sink)
      self.context_menu_arg(menus, id, args, sink)
      self.bool_arg(
        el, "enabled", "bind_enabled", "enabled", false, id, args, sink,
      )
      self.bool_arg(
        el, "disabled", "bind_enabled", "enabled", true, id, args, sink,
      )
      let mut options = "[]"
      match find_attr(el, "options") {
        Some(a) => {
          let out = self.attr_out(a)
          if self.needs_binding(out) {
            sink.push("rt.bind_options(\{id}, fn() { \{out.text} })")
          } else {
            options = out.text
          }
        }
        None => self.err(el.tag_off, "<Select> needs options={[\"a\", \"b\"]}")
      }
      self.widget_prop(
        el, "selected", "bind_selected", "selected", id, args, sink,
      )
      self.handler(el, ["onChange"], "option", id, sink)
      self.handler(el, ["onFocusChange"], "focus", id, sink)
      [widget_expr("select", id, Some(options), args)]
    }
    "Progress" => {
      self.check_attrs(el, ["id", "style", "cursor", "value", "indeterminate"])
      let (body, menus) = split_context_menus(el.children)
      self.no_children(el, body)
      let id = self.alloc_id(el, sink)
      let args : Array[String] = []
      self.style_arg(el, id, args, sink)
      self.cursor_arg(el, id, args, sink)
      self.context_menu_arg(menus, id, args, sink)
      self.widget_prop(el, "value", "bind_value", "value", id, args, sink)
      self.widget_prop(
        el, "indeterminate", "bind_indeterminate", "indeterminate", id, args, sink,
      )
      [widget_expr("progress", id, None, args)]
    }
    "Slider" => {
      self.check_attrs(
        el,
        [
          "id", "style", "cursor", "enabled", "disabled", "value", "min", "max",
          "step", "onChange", "onFocusChange", ..focus_attrs,
        ],
      )
      let (body, menus) = split_context_menus(el.children)
      self.no_children(el, body)
      let id = self.alloc_id(el, sink)
      self.focus_props(el, id, sink)
      let args : Array[String] = []
      self.style_arg(el, id, args, sink)
      self.cursor_arg(el, id, args, sink)
      self.context_menu_arg(menus, id, args, sink)
      self.bool_arg(
        el, "enabled", "bind_enabled", "enabled", false, id, args, sink,
      )
      self.bool_arg(
        el, "disabled", "bind_enabled", "enabled", true, id, args, sink,
      )
      // min, max and step are one binding when any of them is reactive
      let range : Array[(String, String, Bool)] = []
      let mut range_dynamic = false
      for p in [("min", "0.0"), ("max", "1.0"), ("step", "0.0")] {
        match find_attr(el, p.0) {
          Some(a) => {
            let out = self.attr_out(a)
            if self.needs_binding(out) {
              range_dynamic = true
            }
            range.push((p.0, out.text, self.needs_binding(out)))
          }
          None => range.push((p.0, p.1, false))
        }
      }
      if range_dynamic {
        sink.push(
          "rt.bind_range(\{id}, fn() { (\{range[0].1}, \{range[1].1}, \{range[2].1}) })",
        )
      } else {
        for r in range {
          if find_attr(el, r.0) is Some(_) {
            args.push("\{r.0}=\{r.1}")
          }
        }
      }
      self.widget_prop(el, "value", "bind_value", "value", id, args, sink)
      self.handler(el, ["onChange"], "slide", id, sink)
      self.handler(el, ["onFocusChange"], "focus", id, sink)
      [widget_expr("slider", id, None, args)]
    }
    "ContextMenu" | "Shortcut" => {
      self.err(
        el.tag_off,
        if tag == "ContextMenu" {
          "<ContextMenu> belongs inside the element it opens on right click, e.g. <Text>...<ContextMenu>...</ContextMenu></Text>"
        } else {
          "<Shortcut> is only allowed directly inside <Window>"
        },
      )
      []
    }
    _ => {
      let hint = match html_hint(tag) {
        Some(h) => "; did you mean <\{h}>?"
        None => ""
      }
      let comps = self.components.keys().collect()
      let kind = if is_upper(tag[0].unsafe_to_char()) {
        "component or tag"
      } else {
        "tag"
      }
      ignore(comps)
      self.err(
        el.tag_off,
        "unknown \{kind} <\{tag}>\{hint} (known tags: \{known_tags.join(", ")})",
      )
      []
    }
  }
}

///|
fn leaf_expr(
  ctor : String,
  id : String,
  text : String,
  args : Array[String],
) -> String {
  let sb = StringBuilder()
  sb.write_string("@core.\{ctor}(\{id}, \{text}")
  for a in args {
    sb.write_string(", ")
    sb.write_string(a)
  }
  sb.write_string(")")
  sb.to_string()
}

///|
fn is_simple_atom(s : String) -> Bool {
  if s == "" {
    return false
  }
  let cs = s.to_array()
  if cs[0] == '"' && cs[cs.length() - 1] == '"' && cs.length() >= 2 {
    let mut i = 1
    while i < cs.length() - 1 {
      if cs[i] == '\\' {
        i = i + 2
        continue
      }
      if cs[i] == '"' {
        return false
      }
      i = i + 1
    }
    return i == cs.length() - 1
  }
  for c in cs {
    if !(is_ident_char(c) || c == '.') {
      return false
    }
  }
  true
}

///|
/// Identifies a component across files (two files may both define a
/// component of the same name).
fn comp_key(c : Component) -> String {
  c.src.file + "#" + c.name
}

///|
/// Inline a user component: props become substitutions, its body statements
/// and element tree are generated in place with unique local names.
fn Gen::gen_component(
  self : Gen,
  comp : Component,
  el : ElementNode,
  sink : Array[String],
) -> Array[String] {
  let key = comp_key(comp)
  if self.stack.contains(key) {
    self.err(
      el.tag_off,
      "component <\{comp.name}> uses itself; recursive components are not supported (use <For> for repeated structure)",
    )
    return []
  }
  self.inst = self.inst + 1
  let suffix = "_\{self.inst}"
  sink.push("\{self.mark(el.tag_off)} <\{comp.name}>")
  // props, translated in the caller's scope
  let props : Map[String, PropVal] = Map([])
  for a in el.attrs {
    match a.value {
      Jsx(_) =>
        self.err(
          a.off,
          "JSX values are not supported as component props; use children",
        )
      _ => {
        let out = self.attr_out(a)
        let text = if is_simple_atom(out.text) {
          out.text
        } else {
          "(" + out.text + ")"
        }
        if props.contains(a.name) {
          self.err(a.off, "duplicate prop '\{a.name}' on <\{comp.name}>")
        }
        props[a.name] = {
          text,
          reactive: out.reactive,
          has_local: out.has_local,
        }
      }
    }
  }
  let kids = el.children.filter(fn(n) { !is_blank_text(n) })
  let children : ChildrenVal? = if kids.length() > 0 {
    Some({
      nodes: el.children,
      scope: self.scope,
      src: self.src,
      ns: self.components,
    })
  } else {
    None
  }
  let caller = self.src
  self.in_file(comp.src, comp.ns, fn() {
    let inner = Scope::new(None)
    // parameters
    let ptree = build_tree(comp.params)
    let destructured : Array[String] = []
    if ptree.length() > 0 {
      match ptree[0] {
        Group(o, items, _) if o.text == "{" => {
          for seg in split_top(items[:], ",") {
            if seg.length() == 0 {
              continue
            }
            match seg[0] {
              Leaf(n) if n.kind == Ident => {
                destructured.push(n.text)
                if n.text == "children" {
                  match children {
                    Some(ch) =>
                      inner.bind_name("children", Children(ch), "children")
                    None =>
                      inner.bind_name(
                        "children",
                        Children({
                          nodes: [],
                          scope: self.scope,
                          src: self.src,
                          ns: self.components,
                        }),
                        "children",
                      )
                  }
                } else if props.contains(n.text) {
                  inner.bind_name(n.text, Prop(props[n.text]), n.text)
                } else if seg.length() >= 3 && seg[1].is_leaf_punct("=") {
                  // default value, translated outside any scope
                  let saved = self.scope
                  self.scope = Scope::new(None)
                  let d = self.collect(fn() { self.tr_item(seg[2:]) })
                  self.scope = saved
                  let text = if is_simple_atom(d.text) {
                    d.text
                  } else {
                    "(" + d.text + ")"
                  }
                  inner.bind_name(
                    n.text,
                    Prop({ text, reactive: false, has_local: false, }),
                    n.text,
                  )
                } else {
                  self.err_in(
                    caller,
                    el.tag_off,
                    "missing required prop '\{n.text}' for <\{comp.name}>",
                  )
                  inner.bind_name(
                    n.text,
                    Prop({ text: "()", reactive: false, has_local: false, }),
                    n.text,
                  )
                }
              }
              other =>
                self.err(other.first().off, "unsupported component parameter")
            }
          }
          for a in el.attrs {
            if !destructured.contains(a.name) {
              self.err_in(
                caller,
                a.off,
                "<\{comp.name}> has no prop '\{a.name}'",
              )
            }
          }
        }
        Leaf(n) if n.kind == Ident => {
          inner.bind_name(n.text, Props(props, children), n.text)
          // `props: { a: A; b?: B }` declares the props: check the use site
          match declared_props(ptree) {
            Some(decl) => {
              for a in el.attrs {
                if !decl.any(fn(d) { d.0 == a.name }) {
                  self.err_in(
                    caller,
                    a.off,
                    "<\{comp.name}> has no prop '\{a.name}'; declared props: \{decl.map(fn(d) { d.0 }).join(", ")}",
                  )
                }
              }
              for d in decl {
                if d.1 && d.0 != "children" && !props.contains(d.0) {
                  self.err_in(
                    caller,
                    el.tag_off,
                    "missing required prop '\{d.0}' for <\{comp.name}>",
                  )
                  // one diagnostic is enough: reading it inside is not an error
                  props[d.0] = {
                    text: "()",
                    reactive: false,
                    has_local: false,
                  }
                }
              }
            }
            None => ()
          }
        }
        other => self.err(other.first().off, "unsupported component parameter")
      }
    }
    self.stack.push(key)
    let saved_suffix = self.suffix
    self.suffix = suffix
    let result = self.with_scope(inner, fn() {
      for st in comp.body {
        self.decl_stmt(st, sink)
      }
      self.gen_element(comp.root, sink)
    })
    self.suffix = saved_suffix
    ignore(self.stack.pop())
    result
  })
}

///|
/// The props a component declares in `props: { a: A; b?: B }` as
/// `(name, required)`; `None` when the parameter has no object type.
fn declared_props(ptree : Array[TT]) -> Array[(String, Bool)]? {
  if ptree.length() < 3 ||
    !ptree[1].is_leaf_punct(":") ||
    !ptree[2].is_group("{") {
    return None
  }
  let items = ptree[2].items()
  let out : Array[(String, Bool)] = []
  let mut i = 0
  let mut expect_name = true
  while i < items.length() {
    let t = items[i]
    if t.is_leaf_punct(";") || t.is_leaf_punct(",") {
      expect_name = true
      i = i + 1
      continue
    }
    // a newline followed by `name:` / `name?:` also starts a member
    let starts_line = t.first().nl &&
      i + 1 < items.length() &&
      (items[i + 1].is_leaf_punct(":") || items[i + 1].is_leaf_punct("?"))
    if expect_name || starts_line {
      match t {
        Leaf(n) if n.kind == Ident => {
          let optional = i + 1 < items.length() &&
            items[i + 1].is_leaf_punct("?")
          out.push((n.text, !optional))
        }
        _ => ()
      }
      expect_name = false
    }
    i = i + 1
  }
  Some(out)
}

///|
fn find_generic_args(tts : ArrayView[TT], start : Int32) -> (Int32, Int32) {
  // tts[start] is the `<` leaf; returns (index of matching `>`, start)
  let mut depth = 0
  let mut j = start
  while j < tts.length() {
    if tts[j].is_leaf_punct("<") {
      depth = depth + 1
    } else if tts[j].is_leaf_punct(">") {
      depth = depth - 1
      if depth == 0 {
        return (j, start)
      }
    }
    j = j + 1
  }
  (-1, start)
}

///|
/// A statement of a component body: reactive declarations are recognized by
/// their shape, anything else is an ordinary statement.
fn Gen::decl_stmt(self : Gen, toks : Array[Tok], sink : Array[String]) -> Unit {
  let tree = build_tree(toks)
  if tree.length() == 0 {
    return
  }
  sink.push(self.mark(tree[0].first().off))
  let head = match tree[0] {
    Leaf(t) if t.kind == Ident => t.text
    _ => ""
  }
  if head == "const" || head == "let" {
    let eq = find_leaf(tree[:], "=")
    if eq > 0 && tree.length() > eq + 1 {
      let lhs = tree[1:eq]
      let rhs = tree[eq + 1:]
      // callee and generics of the right-hand side
      let callee = match rhs[0] {
        Leaf(t) if t.kind == Ident => t.text
        _ => ""
      }
      let mut targs : String? = None
      let mut args_idx = 1
      if (
          callee == "createSignal" ||
          callee == "createMemo" ||
          callee == "createResource"
        ) &&
        rhs.length() > 1 &&
        rhs[1].is_leaf_punct("<") {
        let (end, _) = find_generic_args(rhs[:], 1)
        if end < 0 {
          self.err(rhs[1].first().off, "unclosed '<' in type arguments")
          return
        }
        targs = Some(self.tr_type(rhs[2:end]))
        args_idx = end + 1
      }
      let call_args : Array[TT] = if rhs.length() > args_idx &&
        rhs[args_idx].is_group("(") {
        rhs[args_idx].items()
      } else {
        []
      }
      let is_call = rhs.length() == args_idx + 1 && rhs[args_idx].is_group("(")
      let scope = self.scope
      if callee == "createSignal" &&
        is_call &&
        lhs.length() == 1 &&
        lhs[0].is_group("[") {
        let names = split_top(lhs[0].items()[:], ",").map(fn(s) {
          if s.length() == 1 {
            s[0].first().text
          } else {
            ""
          }
        })
        if names.length() < 1 ||
          names.length() > 2 ||
          names.any(fn(n) { n == "" }) {
          self.err(
            lhs[0].first().off,
            "expected const [value, setValue] = createSignal(...)",
          )
          return
        }
        let mbt = names[0] + self.suffix
        let init = self.tr_seq(call_args[:])
        match targs {
          Some(t) =>
            sink.push(
              "let \{mbt} : @core.Signal[\{t}] = rt.create_signal(\{init})",
            )
          None => sink.push("let \{mbt} = rt.create_signal(\{init})")
        }
        scope.bind_name(names[0], Signal, mbt)
        if names.length() == 2 {
          scope.bind_name(names[1], Setter(mbt), names[1] + self.suffix)
        }
        return
      }
      if lhs.length() == 1 {
        match lhs[0] {
          Leaf(n) if n.kind == Ident => {
            let mbt = n.text + self.suffix
            if callee == "createMemo" && is_call {
              let f = self.tr_seq(call_args[:])
              match targs {
                Some(t) =>
                  sink.push(
                    "let \{mbt} : @core.Memo[\{t}] = rt.create_memo(\{f})",
                  )
                None => sink.push("let \{mbt} = rt.create_memo(\{f})")
              }
              scope.bind_name(n.text, Memo, mbt)
              return
            }
            if callee == "createResource" && is_call {
              let f = self.tr_seq(call_args[:])
              match targs {
                Some(t) =>
                  sink.push(
                    "let \{mbt} : @core.Resource[\{t}] = rt.create_resource(\{f})",
                  )
                None => sink.push("let \{mbt} = rt.create_resource(\{f})")
              }
              scope.bind_name(n.text, Resource, mbt)
              return
            }
            if callee == "createAsyncResource" &&
              rhs.length() == 2 &&
              rhs[1].is_group("(") {
              let f = self.tr_seq(rhs[1].items()[:])
              sink.push("let \{mbt} = rt.create_async_resource(\{f})")
              scope.bind_name(n.text, Resource, mbt)
              return
            }
            // const f = () => ...  : a derived accessor if it reads reactive state
            let out = self.collect(fn() { self.tr_stmt(tree, scope) })
            sink.push(out.text)
            if has_top_arrow(rhs[:]) && out.reactive {
              scope.bind_name(n.text, Accessor, mbt)
            }
            return
          }
          _ => ()
        }
      }
    }
  }
  if head == "function" {
    let out = self.collect(fn() { self.tr_stmt(tree, self.scope) })
    sink.push(out.text)
    if out.reactive {
      match tree[1] {
        Leaf(n) => self.scope.bind_name(n.text, Accessor, n.text + self.suffix)
        _ => ()
      }
    }
    return
  }
  let out = self.collect(fn() { self.tr_stmt(tree, self.scope) })
  sink.push(out.text)
}
