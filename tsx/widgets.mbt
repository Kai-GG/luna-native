///|
/// A `true` / `false` attribute: `flag`, `flag={true}` or `flag={false}`.
/// Reports and returns `None` for anything else (these props are fixed when
/// the widget is built).
fn Gen::bool_attr(self : Gen, el : ElementNode, name : String) -> Bool? {
  match find_attr(el, name) {
    None => None
    Some(a) =>
      match a.value {
        Flag => Some(true)
        Expr(toks) if toks.length() == 1 && toks[0].text == "true" => Some(true)
        Expr(toks) if toks.length() == 1 && toks[0].text == "false" =>
          Some(false)
        _ => {
          self.err(
            a.off,
            "'\{name}' of <\{el.tag}> must be true or false (a literal): \{name}={true}",
          )
          None
        }
      }
  }
}

///|
/// An arrow-function attribute split into its parameter names and the
/// translated body (a MoonBit expression or a `{ ... }` block), with the
/// parameters in scope as plain values. Reports and returns `None` when the
/// value is not an arrow function of `count` parameters at most.
fn Gen::arrow_attr(
  self : Gen,
  a : Attr,
  count : Int32,
) -> (Array[String], String)? {
  let toks = match a.value {
    Expr(t) => t
    _ => {
      self.err(a.off, "'\{a.name}' needs a function: \{a.name}={(row) => ...}")
      return None
    }
  }
  let tree = build_tree(toks)
  let arrow = find_leaf(tree[:], "=>")
  if arrow < 0 {
    self.err(a.off, "'\{a.name}' needs a function: \{a.name}={(row) => ...}")
    return None
  }
  let ps = self.arrow_params(tree[0:arrow])
  if ps.length() > count {
    self.err(
      a.off,
      "'\{a.name}' takes at most \{count} parameter(s), found \{ps.length()}",
    )
    return None
  }
  let inner = Scope::new(Some(self.scope))
  for p in ps {
    inner.bind_name(p.0, Shadow, p.0)
  }
  let body = tree[arrow + 1:]
  let text = self.with_scope(inner, fn() {
    if body.length() == 1 && body[0].is_group("{") {
      block_text(self.tr_block(body[0].items()))
    } else {
      "{ " + self.tr_item(body.to_owned()) + " }"
    }
  })
  Some((ps.map(fn(p) { p.0 }), text))
}

///|
/// `fn(<names>) -> text` with the user's parameters bound to the closure's own
/// arguments `args` (extra arguments are dropped, a missing one is an error of
/// the caller's).
fn bind_params(
  names : Array[String],
  args : Array[String],
  body : String,
) -> String {
  let sb = StringBuilder()
  sb.write_string("{\n")
  for i = 0; i < names.length() && i < args.length(); i = i + 1 {
    sb.write_string("let \{names[i]} = \{args[i]}\n")
  }
  sb.write_string(body)
  sb.write_string("\n}")
  sb.to_string()
}

///|
/// `<Markdown content={text} onLinkClick onCopyCode copyButton streaming breaks
/// baseSize />` (also `<RichText>`): a pure MoonBit Markdown view. The content
/// is re-parsed when it changes; `streaming` hides unfinished markers while
/// text is still arriving.
fn Gen::gen_markdown(
  self : Gen,
  el : ElementNode,
  sink : Array[String],
) -> String {
  self.check_attrs(el, [
    "content", "onLinkClick", "onCopyCode", "copyButton", "streaming", "breaks",
    "baseSize", "style", "cursor", "id",
  ])
  sink.push(self.mark(el.tag_off))
  self.no_children(el, el.children)
  let id = self.alloc_id(el, sink)
  let args : Array[String] = []
  self.style_arg(el, id, args, sink)
  self.cursor_arg(el, id, args, sink)
  let content = match find_attr(el, "content") {
    Some(a) => self.attr_out(a).text
    None => {
      self.err(el.tag_off, "<\{el.tag}> needs content={text}")
      "\"\""
    }
  }
  let opts = StringBuilder()
  match self.handler_expr(el, "onLinkClick", 1) {
    Some(h) => opts.write_string(", on_link_click=\{h}")
    None => ()
  }
  match self.handler_expr(el, "onCopyCode", 1) {
    Some(h) => opts.write_string(", on_copy_code=\{h}")
    None => ()
  }
  for
    p in [
      ("copyButton", "copy_button"),
      ("streaming", "streaming"),
      ("breaks", "breaks"),
    ] {
    match self.bool_attr(el, p.0) {
      Some(b) => opts.write_string(", \{p.1}=\{b}")
      None => ()
    }
  }
  match self.number_attr(el, "baseSize", as_double=true) {
    Some(v) => opts.write_string(", base_size=\{v}")
    None => ()
  }
  sink.push("rt.bind_markdown(\{id}, fn() { \{content} }\{opts.to_string()})")
  let skeleton_args = args.map(fn(a) { ", " + a }).join("")
  "@core.markdown_element(\{id}\{skeleton_args})"
}

///|
/// The `selected` / `onSelect` / `onActivate` options shared by `<Table>` and
/// `<Tree>`: `selected={key | null}` makes the selection controlled.
fn Gen::selection_opts(
  self : Gen,
  el : ElementNode,
  opts : StringBuilder,
) -> Unit {
  match find_attr(el, "selected") {
    Some(a) => {
      let out = self.attr_out(a)
      opts.write_string(", selected=fn() { \{out.text} }")
    }
    None => ()
  }
  match self.handler_expr(el, "onSelect", 1) {
    Some(h) => opts.write_string(", on_select=\{h}")
    None => ()
  }
  match self.handler_expr(el, "onActivate", 1) {
    Some(h) => opts.write_string(", on_activate=\{h}")
    None => ()
  }
}

///|
/// `<Table rows rowKey ...><TableColumn id title value /></Table>`: declarative
/// columns over a virtualized body. `value={(row) => text}` gives a cell's
/// text; a `{(row) => <Element />}` child of a column renders the cell instead.
fn Gen::gen_table(self : Gen, el : ElementNode, sink : Array[String]) -> String {
  self.check_attrs(el, [
    "rows", "rowKey", "selected", "onSelect", "onActivate", "sortBy", "sortDir",
    "onSort", "onResize", "compare", "rowHeight", "headerHeight", "overscan", "viewport",
    "style", "cursor", "id",
  ])
  sink.push(self.mark(el.tag_off))
  let id = self.alloc_id(el, sink)
  let header_id = self.alloc_aux_id(sink)
  let body_id = self.alloc_aux_id(sink)
  let inner_id = self.alloc_aux_id(sink)
  let args : Array[String] = []
  self.style_arg(el, id, args, sink)
  self.cursor_arg(el, id, args, sink)
  let rows = match find_attr(el, "rows") {
    Some(a) => self.attr_out(a).text
    None => {
      self.err(el.tag_off, "<Table> needs rows={list}")
      "[]"
    }
  }
  let row_key = match find_attr(el, "rowKey") {
    Some(a) => self.attr_out(a).text
    None => {
      self.err(
        el.tag_off,
        "<Table> needs rowKey={(row) => key} so rows keep their identity",
      )
      "fn(x) { x }"
    }
  }
  // the columns
  let cols : Array[String] = []
  let value_arms : Array[String] = []
  let render_arms : Array[String] = []
  let keys : Array[String] = []
  for n in el.children {
    match n {
      Element({ tag: "TableColumn", .. } as c) => {
        self.check_attrs(c, [
          "id", "title", "width", "minWidth", "sortable", "align", "value",
        ])
        let key = match find_attr(c, "id") {
          Some({ value: Str(k), .. }) => k
          Some({ off, .. }) => {
            self.err(off, "<TableColumn id=\"...\"> must be a string literal")
            ""
          }
          None => {
            self.err(c.tag_off, "<TableColumn> needs an id=\"key\"")
            ""
          }
        }
        if keys.contains(key) {
          self.err(c.tag_off, "duplicate <TableColumn id=\"\{key}\">")
        }
        keys.push(key)
        let title = match find_attr(c, "title") {
          Some({ value: Str(t), .. }) => t
          Some({ off, .. }) => {
            self.err(
              off, "<TableColumn title=\"...\"> must be a string literal",
            )
            ""
          }
          None => key
        }
        let col_args = StringBuilder()
        match self.number_attr(c, "width", as_double=true) {
          Some(v) => col_args.write_string(", width=\{v}")
          None => ()
        }
        match self.number_attr(c, "minWidth", as_double=true) {
          Some(v) => col_args.write_string(", min_width=\{v}")
          None => ()
        }
        match self.bool_attr(c, "sortable") {
          Some(b) => col_args.write_string(", sortable=\{b}")
          None => ()
        }
        match find_attr(c, "align") {
          Some({ value: Str("left"), .. })
          | Some({ value: Str("start"), .. }) => ()
          Some({ value: Str("center"), .. }) =>
            col_args.write_string(", align=@core.TextAlignment::Center")
          Some({ value: Str("right"), .. }) | Some({ value: Str("end"), .. }) =>
            col_args.write_string(", align=@core.TextAlignment::End")
          Some({ off, .. }) =>
            self.err(off, "align must be \"left\", \"center\" or \"right\"")
          None => ()
        }
        let h = self.alloc_aux_id(sink)
        let l = self.alloc_aux_id(sink)
        let g = self.alloc_aux_id(sink)
        cols.push(
          "@core.TableColumn::new(\{mbt_string(key)}, \{mbt_string(title)}, \{h}, \{l}, \{g}\{col_args.to_string()})",
        )
        // the cell: a text from `value`, or an element from the child render
        let kids = c.children.filter(fn(k) { !is_blank_text(k) })
        match (find_attr(c, "value"), kids) {
          (Some(a), []) =>
            match self.arrow_attr(a, 1) {
              Some((names, body)) =>
                value_arms.push(
                  "\{mbt_string(key)} => \{bind_params(names, ["_r"], body)}",
                )
              None => ()
            }
          (None, [Render(params, row, off)]) => {
            let ps = self.arrow_params(build_tree(params))
            if ps.length() != 1 {
              self.err(
                off, "a <TableColumn> render function takes the row accessor: {(row) => <Cell />}",
              )
            } else {
              let scope = Scope::new(Some(self.scope))
              scope.bind_name(ps[0].0, Accessor, ps[0].0)
              let r = self.with_scope(scope, fn() {
                self.gen_region(
                  [Element(row)],
                  "a <TableColumn> cell",
                  row.tag_off,
                )
              })
              if r.exprs.length() == 1 {
                render_arms.push(
                  "\{mbt_string(key)} => {\nlet \{ps[0].0} = _r\nSome({\n\{r.body(false)}\n})\n}",
                )
                // a rendered cell has no text of its own
                value_arms.push("\{mbt_string(key)} => \"\"")
              }
            }
          }
          (Some(_), _) =>
            self.err(
              c.tag_off,
              "a <TableColumn> takes either value={(row) => text} or a render function child, not both",
            )
          (None, _) =>
            self.err(
              c.tag_off,
              "<TableColumn> needs value={(row) => text} or a {(row) => <Cell />} child",
            )
        }
      }
      Text(s, off) =>
        if s != "" {
          self.err(
            off, "only <TableColumn> elements are allowed inside <Table>",
          )
        }
      Element(e) =>
        self.err(
          e.tag_off,
          "only <TableColumn> elements are allowed inside <Table>, found <\{e.tag}>",
        )
      Expr(_, off) | Render(_, _, off) =>
        self.err(off, "only <TableColumn> elements are allowed inside <Table>")
    }
  }
  if cols.length() == 0 {
    self.err(el.tag_off, "<Table> needs at least one <TableColumn>")
    return "@core.column(\{id}, [])"
  }
  let cols_text = "[\n" + cols.map(fn(c) { c + ",\n" }).join("") + "]"
  let cell = "fn(_r, _col) {\nmatch _col {\n\{value_arms.join("\n")}\n_ => \"\"\n}\n}"
  let cell_fn = cell
  let opts = StringBuilder()
  self.selection_opts(el, opts)
  if render_arms.length() > 0 {
    let arms = render_arms.join("\n")
    opts.write_string(
      ", render_cell=fn(_r, _col) {\nmatch _col {\n\{arms}\n_ => None\n}\n}",
    )
  }
  match find_attr(el, "compare") {
    Some(a) => opts.write_string(", compare=\{self.attr_out(a).text}")
    None => ()
  }
  let sort_by = find_attr(el, "sortBy")
  let sort_dir = find_attr(el, "sortDir")
  if sort_by is Some(_) || sort_dir is Some(_) {
    let by = match sort_by {
      Some(a) => self.attr_out(a).text
      None => "\"\""
    }
    let dir = match sort_dir {
      Some(a) => self.attr_out(a).text
      None => "\"\""
    }
    opts.write_string(", sort=fn() { (\{by}, @core.sort_dir_of(\{dir})) }")
    if self.handler_expr(el, "onSort", 2) is None {
      self.err(
        el.tag_off,
        "a controlled <Table sortBy sortDir> needs onSort={(column, dir) => ...} to learn which header was clicked",
      )
    }
  }
  match self.handler_expr(el, "onSort", 2) {
    Some(h) =>
      opts.write_string(
        ", on_sort=fn(c, d) { (\{h})(c, @core.sort_dir_name(d)) }",
      )
    None => ()
  }
  match self.handler_expr(el, "onResize", 2) {
    Some(h) =>
      opts.write_string(", on_resize=fn(c, w) { (\{h})(c, w.to_int()) }")
    None => ()
  }
  let skel = StringBuilder()
  match self.number_attr(el, "rowHeight", as_double=true) {
    Some(v) => opts.write_string(", row_height=\{v}")
    None => ()
  }
  match self.number_attr(el, "overscan") {
    Some(n) => opts.write_string(", overscan=\{n}")
    None => ()
  }
  match self.number_attr(el, "viewport") {
    Some(n) => opts.write_string(", viewport=\{n}")
    None => ()
  }
  match self.number_attr(el, "headerHeight", as_double=true) {
    Some(v) => skel.write_string(", header_height=\{v}")
    None => ()
  }
  sink.push(
    "ignore(rt.bind_table(\{id}, \{header_id}, \{body_id}, \{inner_id}, \{cols_text}, fn() { \{rows} }, \{row_key}, \{cell_fn}\{opts.to_string()}))",
  )
  let skeleton_args = args.map(fn(a) { ", " + a }).join("")
  "@core.table_element(\{id}, \{header_id}, \{body_id}, \{inner_id}, \{cols_text}\{skel.to_string()}\{skeleton_args})"
}

///|
/// `<Tree nodes={treeNodes} selected onSelect onActivate onToggle />`: an
/// expandable tree over a virtualized body. `nodes` is a list of `TreeNode`s
/// built with `treeNode(id, label, children)` / `treeLeaf(id, label)`.
fn Gen::gen_tree(self : Gen, el : ElementNode, sink : Array[String]) -> String {
  self.check_attrs(el, [
    "nodes", "selected", "onSelect", "onActivate", "onToggle", "rowHeight", "indent",
    "overscan", "viewport", "style", "cursor", "id",
  ])
  sink.push(self.mark(el.tag_off))
  self.no_children(el, el.children)
  let id = self.alloc_id(el, sink)
  let body_id = self.alloc_aux_id(sink)
  let inner_id = self.alloc_aux_id(sink)
  let args : Array[String] = []
  self.style_arg(el, id, args, sink)
  self.cursor_arg(el, id, args, sink)
  let nodes = match find_attr(el, "nodes") {
    Some(a) => self.attr_out(a).text
    None => {
      self.err(el.tag_off, "<Tree> needs nodes={list of treeNode(...)}")
      "[]"
    }
  }
  let opts = StringBuilder()
  self.selection_opts(el, opts)
  match self.handler_expr(el, "onToggle", 2) {
    Some(h) => opts.write_string(", on_toggle=\{h}")
    None => ()
  }
  for p in [("rowHeight", "row_height"), ("indent", "indent")] {
    match self.number_attr(el, p.0, as_double=true) {
      Some(v) => opts.write_string(", \{p.1}=\{v}")
      None => ()
    }
  }
  match self.number_attr(el, "overscan") {
    Some(n) => opts.write_string(", overscan=\{n}")
    None => ()
  }
  match self.number_attr(el, "viewport") {
    Some(n) => opts.write_string(", viewport=\{n}")
    None => ()
  }
  sink.push(
    "ignore(rt.bind_tree(\{id}, \{body_id}, \{inner_id}, fn() { \{nodes} }\{opts.to_string()}))",
  )
  let skeleton_args = args.map(fn(a) { ", " + a }).join("")
  "@core.tree_element(\{id}, \{body_id}, \{inner_id}\{skeleton_args})"
}

///|
/// The `style` of an overlay panel: the widget's default card with the
/// properties of the given object laid over it. `None` keeps the default.
fn Gen::panel_style(
  self : Gen,
  el : ElementNode,
  default_fn : String,
) -> String? {
  match find_attr(el, "style") {
    None => None
    Some(a) =>
      match a.value {
        Expr(toks) => {
          let out = self.lower_style(toks)
          if out.is_dynamic() {
            self.err(
              a.off,
              "the style of <\{el.tag}> must be static (it is the panel's look when it opens)",
            )
            return None
          }
          let text = out.render(true)
          Some(
            text.replace_all(
              old="..@core.Style::new()",
              new="..\{default_fn}()",
            ),
          )
        }
        _ => {
          self.err(a.off, "style must be an object: style={{ padding: 16 }}")
          None
        }
      }
  }
}

///|
/// A closed overlay layer for a window: a static ID, kept for the end of the
/// window's root container. Not available inside `<Show>` / `<For>`.
fn Gen::overlay_layer_id(self : Gen, el : ElementNode) -> Int32? {
  if self.in_dynamic {
    self.err(
      el.tag_off,
      "<\{el.tag}> cannot be inside <Show> / <For> / <VirtualList>; keep it at the top of the window and control it with open={...}",
    )
    return None
  }
  let layer = self.alloc_static_id()
  self.layers.push("@core.overlay_layer(\{layer})")
  Some(layer)
}

///|
/// `<Modal open onClose closeOnBackdrop closeOnEscape style>children</Modal>`:
/// a dialog over a dimmed backdrop. It owns the keyboard (Tab cycles inside,
/// Escape closes) and builds its children only while open.
fn Gen::gen_modal(self : Gen, el : ElementNode, sink : Array[String]) -> Unit {
  self.check_attrs(el, [
    "open", "onClose", "closeOnBackdrop", "closeOnEscape", "style",
  ])
  sink.push(self.mark(el.tag_off))
  let open = match find_attr(el, "open") {
    Some(a) => self.attr_out(a).text
    None => {
      self.err(el.tag_off, "<Modal> needs open={boolean}")
      "false"
    }
  }
  let layer = match self.overlay_layer_id(el) {
    Some(l) => l
    None => return
  }
  let opts = StringBuilder()
  match self.handler_expr(el, "onClose", 0) {
    Some(h) => opts.write_string(", on_close=\{h}")
    None => ()
  }
  for
    p in [
      ("closeOnBackdrop", "close_on_backdrop"),
      ("closeOnEscape", "close_on_escape"),
    ] {
    match self.bool_attr(el, p.0) {
      Some(b) => opts.write_string(", \{p.1}=\{b}")
      None => ()
    }
  }
  match self.panel_style(el, "@core.modal_panel_style") {
    Some(s) => opts.write_string(", panel_style=\{s}")
    None => ()
  }
  let kids = el.children.filter(fn(n) { !is_blank_text(n) })
  let body = if kids.length() == 0 {
    self.err(el.tag_off, "<Modal> needs at least one child element")
    "[]"
  } else {
    self.gen_region(kids, "<Modal>", el.tag_off).body(true)
  }
  sink.push(
    "ignore(rt.bind_modal(\{layer}, fn() { \{open} }, fn() {\n\{body}\n}\{opts.to_string()}))",
  )
}

///|
fn placement_of(name : String) -> String? {
  match name {
    "top" => Some("@core.Placement::Top")
    "bottom" => Some("@core.Placement::Bottom")
    "left" => Some("@core.Placement::Left")
    "right" => Some("@core.Placement::Right")
    "top-start" => Some("@core.Placement::TopStart")
    "top-end" => Some("@core.Placement::TopEnd")
    "bottom-start" => Some("@core.Placement::BottomStart")
    "bottom-end" => Some("@core.Placement::BottomEnd")
    _ => None
  }
}

///|
/// `<Popover open anchor={id_button} onClose placement ...>children</Popover>`:
/// a panel next to the element `anchor` that closes on a click outside or
/// Escape. `anchor` is the ID of a named element (`id="button"` gives
/// `id_button`).
fn Gen::gen_popover(self : Gen, el : ElementNode, sink : Array[String]) -> Unit {
  self.check_attrs(el, [
    "open", "anchor", "onClose", "placement", "offset", "closeOnOutside", "closeOnEscape",
    "autofocus", "style",
  ])
  sink.push(self.mark(el.tag_off))
  let open = match find_attr(el, "open") {
    Some(a) => self.attr_out(a).text
    None => {
      self.err(el.tag_off, "<Popover> needs open={boolean}")
      "false"
    }
  }
  let anchor = match find_attr(el, "anchor") {
    Some(a) => self.attr_out(a).text
    None => {
      self.err(
        el.tag_off,
        "<Popover> needs anchor={id_name}: the element it opens next to (give that element id=\"name\")",
      )
      "0"
    }
  }
  let layer = match self.overlay_layer_id(el) {
    Some(l) => l
    None => return
  }
  let opts = StringBuilder()
  match self.handler_expr(el, "onClose", 0) {
    Some(h) => opts.write_string(", on_close=\{h}")
    None => ()
  }
  match find_attr(el, "placement") {
    Some({ value: Str(p), off, .. }) =>
      match placement_of(p) {
        Some(t) => opts.write_string(", placement=\{t}")
        None =>
          self.err(
            off, "placement must be one of top, bottom, left, right, top-start, top-end, bottom-start, bottom-end",
          )
      }
    Some({ off, .. }) => self.err(off, "placement must be a string literal")
    None => ()
  }
  match self.number_attr(el, "offset") {
    Some(n) => opts.write_string(", offset=\{n}")
    None => ()
  }
  for
    p in [
      ("closeOnOutside", "close_on_outside"),
      ("closeOnEscape", "close_on_escape"),
      ("autofocus", "autofocus"),
    ] {
    match self.bool_attr(el, p.0) {
      Some(b) => opts.write_string(", \{p.1}=\{b}")
      None => ()
    }
  }
  match self.panel_style(el, "@core.popover_panel_style") {
    Some(s) => opts.write_string(", panel_style=\{s}")
    None => ()
  }
  let kids = el.children.filter(fn(n) { !is_blank_text(n) })
  let body = if kids.length() == 0 {
    self.err(el.tag_off, "<Popover> needs at least one child element")
    "[]"
  } else {
    self.gen_region(kids, "<Popover>", el.tag_off).body(true)
  }
  sink.push(
    "ignore(rt.bind_popover(\{layer}, \{anchor}, fn() { \{open} }, fn() {\n\{body}\n}\{opts.to_string()}))",
  )
}
