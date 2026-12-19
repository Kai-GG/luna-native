///|
/// Number of distinct lines among the open brackets: one indent level per
/// line that opened something, however many brackets that line opened.
fn distinct_open_lines(stack : Array[Int32]) -> Int32 {
  let mut n = 0
  for i in 0..<stack.length() {
    if i == 0 || stack[i] != stack[i - 1] {
      n = n + 1
    }
  }
  n
}

///|
/// Re-indent generated MoonBit by bracket nesting (strings, character
/// literals and `//` comments are skipped when counting). A line ending in
/// `=>` indents the following line once more.
fn format_mbt(code : String) -> String {
  let out : Array[String] = []
  let stack : Array[Int32] = []
  let mut arrow_pending = false
  let mut line_no = 0
  for raw_line in code.split("\n") {
    line_no = line_no + 1
    let line = trim_text(raw_line.to_owned())
    if line == "" {
      out.push("")
      continue
    }
    let cs = line.to_array()
    // closers at the start of the line dedent that line
    let mut lead = 0
    let mut popped_line = -1
    while lead < cs.length() &&
          (cs[lead] == '}' || cs[lead] == ')' || cs[lead] == ']') {
      match stack.pop() {
        Some(l) => popped_line = l
        None => ()
      }
      lead = lead + 1
    }
    // `], style=...)`: brackets opened on the same line as the one this line
    // closes do not indent it either.
    let shown = if popped_line >= 0 {
      stack.filter(fn(l) { l != popped_line })
    } else {
      stack
    }
    let level = distinct_open_lines(shown) + (if arrow_pending { 1 } else { 0 })
    out.push(String::make(level * 2, ' ') + line)
    arrow_pending = line.has_suffix("=>")
    let mut i = lead
    let mut in_str = false
    let interp : Array[Int32] = [] // brace depth of open `\{...}` interpolations
    while i < cs.length() {
      let c = cs[i]
      if in_str {
        if c == '\\' && i + 1 < cs.length() {
          if cs[i + 1] == '{' {
            interp.push(0)
            in_str = false
          }
          i = i + 2
          continue
        }
        if c == '"' {
          in_str = false
        }
        i = i + 1
        continue
      }
      if c == '"' {
        in_str = true
        i = i + 1
        continue
      }
      if c == '\'' {
        // character literal
        let mut j = i + 1
        if j < cs.length() && cs[j] == '\\' {
          j = j + 2
        } else {
          j = j + 1
        }
        if j < cs.length() && cs[j] == '\'' {
          i = j + 1
          continue
        }
      }
      if c == '/' && i + 1 < cs.length() && cs[i + 1] == '/' {
        break
      }
      if interp.length() > 0 && c == '}' && interp[interp.length() - 1] == 0 {
        ignore(interp.pop())
        in_str = true
      } else if interp.length() > 0 && (c == '{' || c == '}') {
        let top = interp[interp.length() - 1]
        interp[interp.length() - 1] = if c == '{' { top + 1 } else { top - 1 }
      } else if interp.length() == 0 {
        if c == '{' || c == '(' || c == '[' {
          stack.push(line_no)
        } else if c == '}' || c == ')' || c == ']' {
          ignore(stack.pop())
        }
      }
      i = i + 1
    }
  }
  out.join("\n")
}

///|
priv struct WindowOut {
  id : Int32
  title : String
  root : String
  width : String?
  height : String?
  icon : String?
  menus : Array[String]
  shortcuts : Array[String]
  /// `WindowOptions::new(...)` when a size limit / position / flag is set.
  options : String?
  /// A `WindowBounds?` expression to restore.
  bounds : String?
}

///|
fn Gen::static_attr(self : Gen, el : ElementNode, name : String) -> String? {
  match find_attr(el, name) {
    None => None
    Some(a) => {
      let out = self.attr_out(a)
      if out.reactive || out.has_local {
        self.err(
          a.off,
          "'\{name}' of <\{el.tag}> must be static (no signals or local values)",
        )
      }
      Some(out.text)
    }
  }
}

///|
/// One entry of a menu under construction: an item expression, or a condition
/// that picks entries (a `<Show>` / `cond && <MenuItem>` / `cond ? ... : ...` in
/// a `<ContextMenu>`).
priv enum MenuEntry {
  Item(String)
  Cond(String, Array[MenuEntry], Array[MenuEntry])
}

///|
/// The text of a menu item label. With `dyn_ok` it may read signals or local
/// values (`dynamic` is then set); otherwise it must be static.
fn Gen::menu_label(
  self : Gen,
  nodes : Array[Node],
  off : Int32,
  dyn_ok : Bool,
  dynamic : Array[Bool],
) -> String {
  if !dyn_ok {
    return self.static_text(nodes, "a menu item label", off)
  }
  let parts : Array[TextPart] = []
  self.text_parts(nodes, parts, "MenuItem")
  let sb = StringBuilder()
  sb.write_char('"')
  for p in parts {
    match p {
      Lit(s) => sb.write_string(escape_mbt_string(s))
      Ex(out) => {
        if out.reactive || out.has_local {
          dynamic.push(true)
        }
        write_interpolated(sb, out.text)
      }
    }
  }
  sb.write_char('"')
  sb.to_string()
}

///|
/// An attribute of a menu item: static, or (with `dyn_ok`) any expression.
fn Gen::menu_attr(
  self : Gen,
  it : ElementNode,
  name : String,
  dyn_ok : Bool,
  dynamic : Array[Bool],
) -> String? {
  if !dyn_ok {
    return self.static_attr(it, name)
  }
  match find_attr(it, name) {
    None => None
    Some(a) => {
      let out = self.attr_out(a)
      if out.reactive || out.has_local {
        dynamic.push(true)
      }
      Some(out.text)
    }
  }
}

///|
/// The entries of the `<MenuItem>` and `<MenuSeparator>` children of a `<Menu>`
/// or `<ContextMenu>`; `what` names the parent in diagnostics. A
/// `<ContextMenu>` (`dyn_ok`) may also hold conditions and reactive labels and
/// states; `dynamic` is set when it does.
fn Gen::menu_entries(
  self : Gen,
  nodes : Array[Node],
  what : String,
  sink : Array[String],
  dyn_ok : Bool,
  dynamic : Array[Bool],
) -> Array[MenuEntry] {
  let items : Array[MenuEntry] = []
  for n in nodes {
    match n {
      Element({ tag: "MenuItem", .. } as it) => {
        self.check_attrs(it, [
          "id", "shortcut", "enabled", "disabled", "onSelect", "onMenu",
        ])
        let id = self.alloc_id(it, sink)
        let args : Array[String] = []
        match self.menu_attr(it, "shortcut", dyn_ok, dynamic) {
          Some(s) => args.push("shortcut=\{s}")
          None => ()
        }
        match self.menu_attr(it, "enabled", dyn_ok, dynamic) {
          Some(s) => args.push("enabled=\{s}")
          None => ()
        }
        match self.menu_attr(it, "disabled", dyn_ok, dynamic) {
          Some(s) => args.push("enabled=!(\{s})")
          None => ()
        }
        self.handler(it, ["onSelect", "onMenu"], "menu", id, sink)
        let label = self.menu_label(it.children, it.tag_off, dyn_ok, dynamic)
        let a = if args.length() > 0 { ", " + args.join(", ") } else { "" }
        items.push(Item("@core.menu_item(\{id}, \{label}\{a})"))
      }
      Element({ tag: "MenuSeparator", .. }) =>
        items.push(Item("@core.menu_separator()"))
      Element({ tag: "Show", .. } as sh) if dyn_ok => {
        self.check_attrs(sh, ["when", "fallback"])
        dynamic.push(true)
        let cond = match find_attr(sh, "when") {
          Some(a) => self.attr_out(a).text
          None => {
            self.err(sh.tag_off, "<Show> needs a when={condition} prop")
            "false"
          }
        }
        let then_ = self.menu_entries(sh.children, what, sink, dyn_ok, dynamic)
        let else_ = match find_attr(sh, "fallback") {
          Some({ value: Jsx(fb), .. }) =>
            self.menu_entries([Element(fb)], what, sink, dyn_ok, dynamic)
          Some({ off, .. }) => {
            self.err(
              off, "fallback must be an element: fallback={<MenuItem>...</MenuItem>}",
            )
            []
          }
          None => []
        }
        items.push(Cond(cond, then_, else_))
      }
      Element({ tag: "" | "Fragment", .. } as fr) =>
        for e in self.menu_entries(fr.children, what, sink, dyn_ok, dynamic) {
          items.push(e)
        }
      Element({ tag: "For", .. } as e) if dyn_ok =>
        self.err(
          e.tag_off,
          "<For> is not supported inside <ContextMenu>: write the entries out with conditions (cond && <MenuItem>), or build the list in MoonBit with Runtime::bind_context_menu",
        )
      Element(e) =>
        self.err(
          e.tag_off,
          "only <MenuItem> and <MenuSeparator> may appear inside <\{what}>",
        )
      Text(s, off) =>
        if s != "" {
          self.err(off, "text is not allowed inside <\{what}>")
        }
      Expr(_, off) | Render(_, _, off) =>
        self.err(off, "unexpected expression inside <\{what}>")
    }
  }
  items
}

///|
/// The `@core.menu_item(...)` expressions of the `<MenuItem>` and
/// `<MenuSeparator>` children of a `<Menu>` (static).
fn Gen::menu_items(
  self : Gen,
  nodes : Array[Node],
  what : String,
  sink : Array[String],
) -> Array[String] {
  let out : Array[String] = []
  for e in self.menu_entries(nodes, what, sink, false, []) {
    match e {
      Item(x) => out.push(x)
      Cond(_, _, _) => ()
    }
  }
  out
}

///|
/// `items.push(...)` statements (and `if` statements for conditions) that build
/// the entries of a dynamic menu.
fn menu_entry_stmts(entries : Array[MenuEntry]) -> String {
  let lines : Array[String] = []
  for e in entries {
    match e {
      Item(x) => lines.push("items.push(\{x})")
      Cond(c, t, f) =>
        if f.length() == 0 {
          lines.push("if \{c} {\n\{menu_entry_stmts(t)}\n}")
        } else {
          lines.push(
            "if \{c} {\n\{menu_entry_stmts(t)}\n} else {\n\{menu_entry_stmts(f)}\n}",
          )
        }
    }
  }
  lines.join("\n")
}

///|
fn Gen::gen_menu(self : Gen, el : ElementNode, sink : Array[String]) -> String {
  self.check_attrs(el, ["title"])
  let title = match self.static_attr(el, "title") {
    Some(t) => t
    None => {
      self.err(el.tag_off, "<Menu> needs a title")
      "\"\""
    }
  }
  let items = self.menu_items(el.children, "Menu", sink)
  "@core.menu(\{title}, [\n\{items.join(",\n")},\n])"
}

///|
/// `<Shortcut keys="Mod+S" onTrigger={...} />` of a window: the chord is
/// checked here, so a typo is a `file:line:col` error and not a run-time one.
fn Gen::gen_shortcut(
  self : Gen,
  el : ElementNode,
  sink : Array[String],
) -> String? {
  self.check_attrs(el, ["keys", "onTrigger", "onPress"])
  if el.children.any(fn(n) { !is_blank_text(n) }) {
    self.err(el.tag_off, "<Shortcut> takes no children")
  }
  let keys = match find_attr(el, "keys") {
    Some({ value: Str(k), off, .. }) =>
      match check_shortcut(k) {
        Some(msg) => {
          self.err(off, msg)
          return None
        }
        None => k
      }
    Some({ off, .. }) => {
      self.err(off, "keys must be a string literal such as keys=\"Mod+S\"")
      return None
    }
    None => {
      self.err(el.tag_off, "<Shortcut> needs keys=\"Mod+S\"")
      return None
    }
  }
  let id = self.alloc_static_id()
  if find_attr(el, "onTrigger") is None && find_attr(el, "onPress") is None {
    self.err(el.tag_off, "<Shortcut> needs an onTrigger={() => ...} handler")
  }
  self.handler(el, ["onTrigger", "onPress"], "shortcut", id.to_string(), sink)
  Some("@core.shortcut(\{id}, \{mbt_string(keys)})")
}

///|
/// Why a chord text cannot be a shortcut (`None` if it can): the same rules
/// as `core.validate_windows` applies to the parsed shortcut.
fn check_shortcut(spec : String) -> String? {
  let parts : Array[String] = []
  for p in spec.split("+") {
    parts.push(p.trim(chars=" ").to_owned().to_lower())
  }
  if parts.length() == 0 || parts[parts.length() - 1] == "" {
    return Some("shortcut \"\{spec}\" has no key; write e.g. \"Mod+S\"")
  }
  let mut has_modifier = false
  for i = 0; i < parts.length() - 1; i = i + 1 {
    match parts[i] {
      "mod"
      | "primary"
      | "cmdorctrl"
      | "commandorcontrol"
      | "ctrl"
      | "control"
      | "alt"
      | "option"
      | "meta"
      | "cmd"
      | "command"
      | "super"
      | "win" => has_modifier = true
      "shift" => ()
      other =>
        return Some(
          "unknown modifier '\{other}' in shortcut \"\{spec}\"; use Mod, Ctrl, Alt, Shift or Meta",
        )
    }
  }
  let key = parts[parts.length() - 1]
  let named = key == "escape" ||
    key == "esc" ||
    key == "enter" ||
    key == "return" ||
    ["f1", "f2", "f3", "f4", "f5", "f6", "f7", "f8", "f9", "f10", "f11", "f12"].contains(
      key,
    )
  if !named && key.to_array().length() != 1 {
    return Some(
      "unsupported key '\{key}' in shortcut \"\{spec}\"; use one character, Escape, Enter or F1..F12",
    )
  }
  if !named && !has_modifier {
    return Some(
      "shortcut \"\{spec}\" needs Mod, Ctrl, Alt or Meta: a plain character key is not reported by the window",
    )
  }
  None
}

///|
fn Gen::gen_window(
  self : Gen,
  el : ElementNode,
  index : Int32,
  sink : Array[String],
) -> WindowOut? {
  self.check_attrs(el, [
    "title", "width", "height", "icon", "onKeyDown", "onFileDrop", "onTrayActivate",
    "id", "minWidth", "minHeight", "maxWidth", "maxHeight", "x", "y", "center", "alwaysOnTop",
    "onCloseRequest", "onGeometry", "bounds",
  ])
  sink.push(self.mark(el.tag_off))
  match find_attr(el, "id") {
    Some({ value: Str(n), off, .. }) =>
      if !is_ident_name(n) {
        self.err(
          off,
          "window id \"\{n}\" must be a lowercase identifier (letters, digits, underscores)",
        )
      } else if self.wnamed.any(fn(p) { p.0 == n }) {
        self.err(off, "duplicate window id \"\{n}\"")
      } else {
        self.wnamed.push((n, index))
      }
    Some({ off, .. }) =>
      self.err(
        off, "window 'id' must be a string literal, e.g. id=\"settings\"",
      )
    None => ()
  }
  match find_attr(el, "onCloseRequest") {
    Some(_) =>
      match self.handler_expr(el, "onCloseRequest", 0) {
        Some(h) => {
          self.uses["closereq"] = true
          sink.push("self.closereq.push((\{index}, \{h}))")
        }
        None => ()
      }
    None => ()
  }
  match self.handler_expr(el, "onGeometry", 1) {
    Some(h) => sink.push("rt.on_window_geometry(\{index}, \{h})")
    None => ()
  }
  let opts : Array[String] = []
  for
    p in [
      ("minWidth", "min_width"),
      ("minHeight", "min_height"),
      ("maxWidth", "max_width"),
      ("maxHeight", "max_height"),
    ] {
    match self.number_attr(el, p.0) {
      Some(v) => opts.push("\{p.1}=\{v}")
      None => ()
    }
  }
  match (self.number_attr(el, "x"), self.number_attr(el, "y")) {
    (Some(x), Some(y)) => opts.push("position=Some((\{x}, \{y}))")
    (None, None) => ()
    _ => self.err(el.tag_off, "<Window> needs both x and y to place the window")
  }
  match self.bool_attr(el, "center") {
    Some(b) => opts.push("center=\{b}")
    None => ()
  }
  match self.bool_attr(el, "alwaysOnTop") {
    Some(b) => opts.push("always_on_top=\{b}")
    None => ()
  }
  let bounds = match find_attr(el, "bounds") {
    Some(a) => {
      let out = self.attr_out(a)
      if out.reactive || out.has_local {
        self.err(
          a.off,
          "'bounds' of <Window> must be static (no signals or local values)",
        )
      }
      Some(out.text)
    }
    None => None
  }
  match self.handler_expr(el, "onFileDrop", 1) {
    Some(h) => sink.push("rt.on_window_file_drop(\{index}, \{h})")
    None => ()
  }
  match self.handler_expr(el, "onTrayActivate", 0) {
    Some(h) => sink.push("rt.on_tray_activate(\{h})")
    None => ()
  }
  match find_attr(el, "onKeyDown") {
    Some(a) => {
      let out = self.attr_out(a)
      self.uses["keys"] = true
      sink.push("self.keys.push(\{out.text})")
    }
    None => ()
  }
  self.layers.clear()
  let menus : Array[String] = []
  let shortcuts : Array[String] = []
  let body : Array[Node] = []
  for n in el.children {
    match n {
      Element({ tag: "Menu", .. } as m) => menus.push(self.gen_menu(m, sink))
      Element({ tag: "Modal", .. } as m) => self.gen_modal(m, sink)
      Element({ tag: "Popover", .. } as pp) => self.gen_popover(pp, sink)
      Element({ tag: "Shortcut", .. } as sc) =>
        match self.gen_shortcut(sc, sink) {
          Some(e) => shortcuts.push(e)
          None => ()
        }
      Text(s, off) =>
        if s != "" {
          self.err(off, "text is not allowed directly inside <Window>")
        }
      _ => body.push(n)
    }
  }
  self.overlay_root = -1
  match body.filter(fn(n) { !is_blank_text(n) }) {
    [Element(r)] => self.overlay_root = r.tag_off
    _ => ()
  }
  let exprs = self.gen_nodes(body, sink)
  self.overlay_root = -1
  if self.layers.length() > 0 {
    self.err(
      el.tag_off,
      "<Modal>, <Popover> and tooltips need the root element of the <Window> to be a <Column>, <Row>, <Block> or <Grid> (the overlay layers go at its end)",
    )
    self.layers.clear()
  }
  if exprs.length() != 1 {
    self.err(
      el.tag_off,
      "<Window> must contain exactly one root element (found \{exprs.length()}); wrap the content in a <Column>",
    )
    return None
  }
  // A `title` that reads reactive state (or a local value of the component)
  // is a binding that queues `SetTitle` commands; the window itself starts
  // with the host default and the first run of the binding names it.
  let mut title = "\"Luna Native\""
  match find_attr(el, "title") {
    Some({ value: Expr(_), .. } as a) => {
      let out = self.attr_out(a)
      if self.needs_binding(out) {
        sink.push("rt.bind_window_title(\{index}, fn() { \{out.text} })")
      } else {
        title = out.text
      }
    }
    _ =>
      match self.static_attr(el, "title") {
        Some(t) => title = t
        None => ()
      }
  }
  Some({
    id: index,
    title,
    root: exprs[0],
    width: self.static_attr(el, "width"),
    height: self.static_attr(el, "height"),
    icon: self.static_attr(el, "icon"),
    menus,
    shortcuts,
    options: if opts.length() > 0 {
      Some("@core.WindowOptions::new(\{opts.join(", ")})")
    } else {
      None
    },
    bounds,
  })
}

///|
fn Gen::collect_windows(
  self : Gen,
  el : ElementNode,
  wins : Array[WindowOut],
  sink : Array[String],
) -> Unit {
  if el.tag == "Window" {
    match self.gen_window(el, wins.length(), sink) {
      Some(w) => wins.push(w)
      None => ()
    }
  } else if el.tag == "" || el.tag == "Fragment" {
    for n in el.children {
      match n {
        Element(e) => self.collect_windows(e, wins, sink)
        Text(s, off) =>
          if s != "" {
            self.err(off, "text is not allowed between windows")
          }
        Expr(_, off) | Render(_, _, off) =>
          self.err(off, "unexpected expression between windows")
      }
    }
  } else {
    self.err(
      el.tag_off,
      "the root component must return <Window> (or a fragment of <Window>s), found <\{el.tag}>",
    )
  }
}

///|
/// What `compile` produces.
pub(all) struct Compiled {
  /// The generated MoonBit source; empty for a component library.
  code : String
  /// Names of the element IDs exported as `id_<name>` constants.
  ids : Array[String]
  /// The other `.luna.tsx` files the source imports, directly or through
  /// another import, in the order they were reached (what `--watch` also
  /// watches). Paths are written like the importing file's own path.
  deps : Array[String]
  /// The file only exports components (no `export default` / `App` / `<Window>`):
  /// it is checked but has no generated file of its own.
  library : Bool
}

///|
/// Whether a JSX root is (or is a fragment holding) a `<Window>`.
fn returns_window(el : ElementNode) -> Bool {
  if el.tag == "Window" {
    true
  } else if el.tag == "" || el.tag == "Fragment" {
    el.children.any(fn(n) {
      match n {
        Element(e) => returns_window(e)
        _ => false
      }
    })
  } else {
    false
  }
}

///|
/// Compile Luna TSX source. `file` is used in diagnostics and the header.
/// Returns the generated MoonBit or the list of diagnostics.
///
/// `read_file` resolves `import { X } from "./other.luna.tsx"`: it gets the
/// path (relative to the importing file's directory) and returns the text, or
/// `None` when the file does not exist. The compiler itself does no I/O.
pub fn compile(
  file : String,
  text : String,
  core_alias~ : String = "core",
  read_file~ : (String) -> String? = fn(_) { None },
) -> Result[Compiled, Array[Diagnostic]] {
  compile_with_deps(file, text, core_alias~, read_file~).0
}

///|
/// Like `compile`, and the imported files whether or not it succeeded (a
/// failing build still has to be re-run when one of them changes).
pub fn compile_with_deps(
  file : String,
  text : String,
  core_alias~ : String = "core",
  read_file~ : (String) -> String? = fn(_) { None },
) -> (Result[Compiled, Array[Diagnostic]], Array[String]) {
  let ld = Loader::new(read_file)
  let entry = match ld.load(file, text) {
    Some(m) => m
    None => return (Err(ld.diags), ld.deps)
  }
  if ld.diags.length() > 0 {
    return (Err(ld.diags), ld.deps)
  }
  let r = compile_modules(ld, entry, file, core_alias)
  (r, ld.deps)
}

///|
fn compile_modules(
  ld : Loader,
  entry : Module,
  file : String,
  core_alias : String,
) -> Result[Compiled, Array[Diagnostic]] {
  ld.assign_symbols(entry)
  if ld.diags.length() > 0 {
    return Err(ld.diags)
  }
  let g = Gen::new(entry.src, entry.ns)
  let order = entry.comps
  // the root component of the entry file
  let mut root : Component? = None
  for c in order {
    if c.is_default && root is None {
      root = Some(c)
    }
  }
  if root is None {
    match entry.ns.get("App") {
      Some(c) if order.any(fn(o) { o.name == "App" }) => root = Some(c)
      _ => ()
    }
  }
  if root is None {
    let windowed = order.filter(fn(c) { returns_window(c.root) })
    if windowed.length() == 1 {
      root = Some(windowed[0])
    } else if order.length() == 1 && !order[0].exported {
      root = Some(order[0])
    }
  }
  // A file whose components are all exported and none of which renders a
  // <Window> is a library (an `export default` other than `App` does not make
  // it an entry; `App` without a <Window> is still the mistake it always was).
  let library = order.length() > 0 &&
    !order.any(fn(c) { c.name == "App" }) &&
    order.all(fn(c) { c.exported }) &&
    !order.any(fn(c) { returns_window(c.root) })
  // top-level helpers and raw MoonBit of every file, dependencies first
  let top : Array[String] = []
  for m in ld.order {
    g.src = m.src
    g.components = m.ns
    for it in m.items {
      match it {
        Raw(r) => top.push("///|\n" + r.trim(chars=" \t\n").to_owned())
        Func(f) => top.push(g.gen_function(f))
        Const(toks, exported) => top.push(g.gen_const(toks, exported))
        Component(_) | Import(_) => ()
      }
    }
  }
  g.src = entry.src
  g.components = entry.ns
  if library {
    if g.diags.length() > 0 {
      return Err(g.diags)
    }
    return Ok({ code: "", ids: [], deps: ld.deps, library: true, })
  }
  let root_comp = match root {
    Some(r) => r
    None => {
      g.err(
        0, "no root component: export default function App() { ... return <Window>...</Window> }",
      )
      return Err(g.diags)
    }
  }
  if root_comp.params.length() > 0 {
    g.err(root_comp.off, "the root component \{root_comp.name} takes no props")
  }
  // the app
  let setup : Array[String] = []
  let wins : Array[WindowOut] = []
  g.stack.push(comp_key(root_comp))
  for st in root_comp.body {
    g.decl_stmt(st, setup)
  }
  g.collect_windows(root_comp.root, wins, setup)
  if wins.length() == 0 && g.diags.length() == 0 {
    g.err(root_comp.off, "the root component returned no <Window>")
  }
  if g.diags.length() > 0 {
    return Err(g.diags)
  }
  let mut code = g.emit(file, root_comp.name, ld.deps, top, wins, setup)
  if core_alias != "core" {
    code = code.replace_all(old="@core.", new="@\{core_alias}.")
  }
  Ok({ code, ids: g.named.map(fn(p) { p.0 }), deps: ld.deps, library: false, })
}

///|
/// The name a top-level helper of the file being generated has in the output.
fn Gen::sym(self : Gen, name : String) -> String {
  self.src.syms.get(name).unwrap_or(name)
}

///|
fn Gen::gen_function(self : Gen, f : FuncDecl) -> String {
  let tree = build_tree(f.params)
  let ps : Array[String] = []
  let inner = Scope::new(None)
  for seg in split_top(tree[:], ",") {
    if seg.length() == 0 {
      continue
    }
    match seg[0] {
      Leaf(n) if n.kind == Ident => {
        inner.bind_name(n.text, Shadow, n.text)
        let c = find_leaf(seg[:], ":")
        if c == 1 {
          ps.push("\{n.text} : \{self.tr_type(seg[2:])}")
        } else if seg.length() == 1 {
          self.err(
            n.off,
            "parameter '\{n.text}' of function \{f.name} needs a type annotation, e.g. \{n.text}: number",
          )
        } else {
          self.err(n.off, "unsupported parameter syntax in function \{f.name}")
        }
      }
      other =>
        self.err(
          other.first().off,
          "unsupported parameter in function \{f.name}",
        )
    }
  }
  let ret = if f.ret.length() > 0 {
    " -> " + self.tr_type(build_tree(f.ret)[:])
  } else {
    ""
  }
  let body = self.with_scope(inner, fn() { self.tr_block(build_tree(f.body)) })
  "///|\n\{self.mark(f.off)}\n\{if f.exported { "pub " } else { "" }}fn \{self.sym(f.name)}(\{ps.join(", ")})\{ret} {\n\{body}\n}"
}

///|
fn Gen::gen_const(self : Gen, toks : Array[Tok], exported : Bool) -> String {
  let tree = build_tree(toks)
  let eq = find_leaf(tree[:], "=")
  if tree.length() < 4 || eq < 0 {
    self.err(toks[0].off, "expected const NAME = value")
    return ""
  }
  let name = tree[1].first().text
  let c = find_leaf(tree[:], ":")
  let ty = if c == 2 && c < eq { " : " + self.tr_type(tree[3:eq]) } else { "" }
  let value = self.tr_item(tree[eq + 1:])
  "///|\n\{if exported { "pub " } else { "" }}let \{self.sym(name)}\{ty} = \{value}"
}

///|
fn Gen::emit(
  self : Gen,
  file : String,
  app_name : String,
  deps : Array[String],
  top : Array[String],
  wins : Array[WindowOut],
  setup : Array[String],
) -> String {
  let out : Array[String] = []
  out.push("// Generated by luna-tsx \u{2014} DO NOT EDIT")
  out.push("// Source: \{file}")
  for d in deps {
    out.push("// Import: \{d}")
  }
  out.push("")
  for t in top {
    out.push(t)
    out.push("")
  }
  for p in self.named {
    out.push("///|\npub let id_\{p.0} : Int32 = \{p.1}")
    out.push("")
  }
  for p in self.wnamed {
    out.push("///|\npub let win_\{p.0} : Int32 = \{p.1}")
    out.push("")
  }
  // handler tables
  let tables : Array[(String, String)] = []
  for
    t in [
      ("press", "() -> Unit"),
      ("text", "(String) -> Unit"),
      ("toggle", "(Bool) -> Unit"),
      ("focus", "(Bool) -> Unit"),
      ("menu", "() -> Unit"),
      ("option", "(Int) -> Unit"),
      ("slide", "(Double) -> Unit"),
      ("imgload", "(Int, Int) -> Unit"),
      ("imgerr", "() -> Unit"),
      ("shortcut", "() -> Unit"),
      ("keys", ""),
      ("closereq", ""),
    ] {
    if self.uses.get(t.0) == Some(true) {
      tables.push(t)
    }
  }
  let fields = StringBuilder()
  let inits = StringBuilder()
  for t in tables {
    if t.0 == "keys" {
      fields.write_string("  priv keys : Array[(String, Int32) -> Unit]\n")
      inits.write_string(", keys: []")
    } else if t.0 == "closereq" {
      fields.write_string("  priv closereq : Array[(Int32, () -> Bool)]\n")
      inits.write_string(", closereq: []")
    } else {
      fields.write_string("  priv \{t.0} : Map[Int32, \{t.1}]\n")
      inits.write_string(", \{t.0}: Map([])")
    }
  }
  out.push(
    "///|\npub struct \{app_name} {\n  priv runtime : @core.Runtime\n\{fields.to_string()}}",
  )
  out.push("")
  out.push(
    "///|\npub fn \{app_name}::new() -> \{app_name} {\n  { runtime: @core.Runtime::new()\{inits.to_string()} }\n}",
  )
  out.push("")
  out.push(
    "///|\npub impl @core.App for \{app_name} with fn runtime(self) {\n  self.runtime\n}",
  )
  out.push("")
  // view: the first window's root
  out.push(
    "///|\n/// The static element skeleton of the main window.\npub impl @core.App for \{app_name} with fn view(_) {\n\{wins[0].root}\n}",
  )
  out.push("")
  let wexprs : Array[String] = []
  for w in wins {
    let args : Array[String] = []
    match w.width {
      Some(x) => args.push("width=\{x}")
      None => ()
    }
    match w.height {
      Some(x) => args.push("height=\{x}")
      None => ()
    }
    match w.icon {
      Some(x) => args.push("icon=Some(\{x})")
      None => ()
    }
    if w.menus.length() > 0 {
      args.push("menus=[\n\{w.menus.join(",\n")},\n]")
    }
    if w.shortcuts.length() > 0 {
      args.push("shortcuts=[\n\{w.shortcuts.join(",\n")},\n]")
    }
    match w.options {
      Some(o) => args.push("options=\{o}")
      None => ()
    }
    let root = if w.id == 0 { "@core.App::view(self)" } else { w.root }
    let a = if args.length() > 0 { ", " + args.join(", ") } else { "" }
    let win = "@core.Window::new(\{w.id}, \{w.title}, \{root}\{a})"
    match w.bounds {
      Some(b) =>
        wexprs.push(
          "match \{b} {\nSome(b) => \{win}.with_bounds(b)\nNone => \{win}\n}",
        )
      None => wexprs.push(win)
    }
  }
  out.push(
    "///|\npub impl @core.App for \{app_name} with fn windows(self) {\n[\n\{wexprs.join(",\n")},\n]\n}",
  )
  out.push("")
  let body = setup
  if body.length() > 0 {
    let joined = body.join("\n")
    // source-location comments never decide what the code uses
    let code_only = joined
      .split("\n")
      .filter(fn(l) { !trim_text(l.to_owned()).has_prefix("//") })
      .map(fn(l) { l.to_owned() })
      .join("\n")
    let uses_rt = code_only.contains("rt.") || code_only.contains("rt)")
    let uses_self = code_only.contains("self.")
    let params = if uses_self || uses_rt { "self" } else { "_" }
    let rt_line = if uses_rt { "let rt = self.runtime\n" } else { "" }
    out.push(
      "///|\n/// Solid-style fine-grained wiring: signals, memos and the bindings that patch\n/// single mounted nodes.\npub impl @core.App for \{app_name} with fn setup(\{params}) {\n\{rt_line}\{joined}\n}",
    )
    out.push("")
  }
  // event dispatch
  if tables.length() > 0 {
    let arms = StringBuilder()
    for t in tables {
      match t.0 {
        "press" =>
          arms.write_string(
            "Pressed(id) => match self.press.get(id) {\nSome(f) => f()\nNone => ()\n}\n",
          )
        "text" =>
          arms.write_string(
            "TextChanged(id, text) => match self.text.get(id) {\nSome(f) => f(text)\nNone => ()\n}\n",
          )
        "toggle" =>
          arms.write_string(
            "Toggled(id, checked) => match self.toggle.get(id) {\nSome(f) => f(checked)\nNone => ()\n}\n",
          )
        "focus" =>
          arms.write_string(
            "FocusChanged(id, focused) => match self.focus.get(id) {\nSome(f) => f(focused)\nNone => ()\n}\n",
          )
        "menu" =>
          arms.write_string(
            "MenuSelected(id) => match self.menu.get(id) {\nSome(f) => f()\nNone => ()\n}\n",
          )
        "option" =>
          arms.write_string(
            "OptionSelected(id, index) => match self.option.get(id) {\nSome(f) => f(index)\nNone => ()\n}\n",
          )
        "slide" =>
          arms.write_string(
            "ValueChanged(id, value) => match self.slide.get(id) {\nSome(f) => f(value)\nNone => ()\n}\n",
          )
        "imgload" =>
          arms.write_string(
            "ImageDecoded(id, w, h) => if w > 0 {\nmatch self.imgload.get(id) {\nSome(f) => f(w, h)\nNone => ()\n}\n} else {\nmatch self.imgerr.get(id) {\nSome(f) => f()\nNone => ()\n}\n}\n",
          )
        "imgerr" => ()
        "shortcut" =>
          arms.write_string(
            "ShortcutActivated(id) => match self.shortcut.get(id) {\nSome(f) => f()\nNone => ()\n}\n",
          )
        "closereq" =>
          arms.write_string(
            "CloseRequested(win) => for p in self.closereq {\nif p.0 == win && !(p.1)() {\nself.runtime.cancel_close()\n}\n}\n",
          )
        _ =>
          arms.write_string(
            "KeyPressed(key, mods) => for f in self.keys {\nf(key, mods)\n}\n",
          )
      }
    }
    out.push(
      "///|\npub impl @core.App for \{app_name} with fn on_event(self, event) {\nmatch event {\n\{arms.to_string()}_ => ()\n}\n}",
    )
    out.push("")
  }
  let joined = out.join("\n")
  // raw top-level blocks are kept as written; only generated code is re-indented
  format_generated(joined, top)
}

///|
fn format_generated(code : String, top : Array[String]) -> String {
  // Re-indent everything; raw user blocks go through the same formatter,
  // which only normalizes indentation by bracket depth.
  ignore(top)
  format_mbt(code) + "\n"
}
