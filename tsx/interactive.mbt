///|
/// Props every container, `<Text>` and `<Image>` takes for pointer interaction
/// (protocol v8).
let pointer_attrs : Array[String] = [
  "onClick", "onDoubleClick", "onHover", "onPointerEnter", "onPointerLeave", "hoverStyle",
  "pressedStyle", "focusable", "focusStyle", ..focus_attrs,
]

///|
/// Props every focusable thing takes (protocol v10): containers, text and
/// images (when they opt in with `focusable`) and the controls.
let focus_attrs : Array[String] = [
  "onFocus", "onBlur", "onKeyDown", "shortcuts", "tooltip",
]

///|
/// `fn() {...}` -> `fn(_) {...}` for handlers of events that carry a value the
/// handler may ignore.
fn adapt_arity(text : String, arity : Int32) -> String {
  if arity == 1 && text.has_prefix("fn() ") {
    "fn(_) " + substr(text, 5, text.length())
  } else if arity == 2 && text.has_prefix("fn() ") {
    "fn(_, _) " + substr(text, 5, text.length())
  } else if arity == 2 && text.has_prefix("fn(") {
    // `(key) => ...` of a two-argument event: the handler ignores the rest
    let close = text.find(")")
    match close {
      Some(i) => {
        let params = substr(text, 3, i)
        if params.contains(",") || params.contains("(") || params == "" {
          text
        } else {
          "fn(" + params + ", _) " + substr(text, i + 1, text.length())
        }
      }
      None => text
    }
  } else {
    text
  }
}

///|
/// `rt.<method>(id, handler)` for the handler prop `name` (if present).
fn Gen::pointer_handler(
  self : Gen,
  el : ElementNode,
  name : String,
  meth : String,
  arity : Int32,
  id : String,
  sink : Array[String],
) -> Unit {
  match find_attr(el, name) {
    None => ()
    Some(a) =>
      match a.value {
        Expr(_) => {
          let out = self.attr_out(a)
          sink.push("rt.\{meth}(\{id}, \{adapt_arity(out.text, arity)})")
        }
        _ => self.err(a.off, "'\{name}' needs a function: \{name}={() => ...}")
      }
  }
}

///|
/// The handler of `name` as a MoonBit expression, or `None` when absent.
fn Gen::handler_expr(
  self : Gen,
  el : ElementNode,
  name : String,
  arity : Int32,
) -> String? {
  match find_attr(el, name) {
    None => None
    Some(a) =>
      match a.value {
        Expr(_) => Some(adapt_arity(self.attr_out(a).text, arity))
        _ => {
          self.err(a.off, "'\{name}' needs a function: \{name}={() => ...}")
          None
        }
      }
  }
}

///|
/// `hoverStyle` / `pressedStyle`: a visual-only object, a skeleton argument
/// when static and a `bind_hover_style` / `bind_pressed_style` binding when it
/// reads reactive state. Neither relayouts anything.
fn Gen::look_prop(
  self : Gen,
  el : ElementNode,
  name : String,
  bind : String,
  arg : String,
  id : String,
  args : Array[String],
  sink : Array[String],
) -> Unit {
  match find_attr(el, name) {
    None => ()
    Some(a) =>
      match a.value {
        Expr(toks) => {
          let out = self.lower_style(toks)
          if out.base is Some(_) &&
            out.fields.length() == 0 &&
            out.visual.length() == 0 {
            self.err(
              a.off,
              "\{name} must be an object literal: \{name}={{ backgroundColor: \"#eef\" }}",
            )
          } else if out.base is Some(_) || out.fields.length() > 0 {
            self.err(
              a.off,
              "\{name} takes visual properties only (color, backgroundColor, borderColor, borderRadius, opacity, fontSize, fontWeight, fontFamily, textAlign): a layout property would move the neighbours on every hover",
            )
          } else if out.visual.length() == 0 {
            self.err(
              a.off,
              "\{name} is empty; give it at least one visual property",
            )
          } else if out.is_dynamic() {
            sink.push(
              "rt.\{bind}(\{id}, fn() { Some(\{out.render_visual()}) })",
            )
          } else {
            args.push("\{arg}=Some(\{out.render_visual()})")
          }
        }
        _ =>
          self.err(
            a.off,
            "\{name} must be an object: \{name}={{ backgroundColor: \"#eef\" }}",
          )
      }
  }
}

///|
/// `onClick`, `onDoubleClick`, `onHover`, `hoverStyle` and `pressedStyle` of a
/// container, `<Text>` or `<Image>` (the element opts in to pointer events
/// only when one of them is present).
fn Gen::pointer_props(
  self : Gen,
  el : ElementNode,
  id : String,
  args : Array[String],
  sink : Array[String],
) -> Unit {
  self.pointer_handler(el, "onClick", "on_click", 0, id, sink)
  self.pointer_handler(el, "onDoubleClick", "on_double_click", 0, id, sink)
  // onHover(hovered), onPointerEnter() and onPointerLeave() share one hover
  // handler (the runtime keeps one per element)
  let hover = self.handler_expr(el, "onHover", 1)
  let enter = self.handler_expr(el, "onPointerEnter", 0)
  let leave = self.handler_expr(el, "onPointerLeave", 0)
  let body : Array[String] = []
  match hover {
    Some(h) => body.push("(\{h})(h)")
    None => ()
  }
  match (enter, leave) {
    (Some(e), Some(l)) => body.push("if h { (\{e})() } else { (\{l})() }")
    (Some(e), None) => body.push("if h { (\{e})() }")
    (None, Some(l)) => body.push("if !h { (\{l})() }")
    (None, None) => ()
  }
  if body.length() == 1 && hover is Some(_) && enter is None && leave is None {
    sink.push("rt.on_hover(\{id}, \{hover.unwrap()})")
  } else if body.length() > 0 {
    sink.push("rt.on_hover(\{id}, fn(h) { \{body.join("; ")} })")
  }
  self.look_prop(
    el, "hoverStyle", "bind_hover_style", "hover_style", id, args, sink,
  )
  self.look_prop(
    el, "pressedStyle", "bind_pressed_style", "pressed_style", id, args, sink,
  )
  self.bool_arg(
    el, "focusable", "bind_focusable", "focusable", false, id, args, sink,
  )
  self.look_prop(
    el, "focusStyle", "bind_focus_style", "focus_style", id, args, sink,
  )
  self.focus_props(el, id, sink)
}

///|
/// `onFocus`, `onBlur`, `onKeyDown`, `shortcuts` and `tooltip` of an element
/// (protocol v10). None of them takes the element's click / hover slot.
fn Gen::focus_props(
  self : Gen,
  el : ElementNode,
  id : String,
  sink : Array[String],
) -> Unit {
  let on_focus = self.handler_expr(el, "onFocus", 0)
  let on_blur = self.handler_expr(el, "onBlur", 0)
  match (on_focus, on_blur) {
    (Some(f), Some(b)) =>
      sink.push(
        "rt.observe_node(\{id}, focus=fn(g) { if g { (\{f})() } else { (\{b})() } })",
      )
    (Some(f), None) =>
      sink.push("rt.observe_node(\{id}, focus=fn(g) { if g { (\{f})() } })")
    (None, Some(b)) =>
      sink.push("rt.observe_node(\{id}, focus=fn(g) { if !g { (\{b})() } })")
    (None, None) => ()
  }
  match self.handler_expr(el, "onKeyDown", 2) {
    Some(h) => sink.push("rt.on_key_down(\{id}, \{h})")
    None => ()
  }
  match find_attr(el, "shortcuts") {
    Some(a) => self.key_shortcuts(a, id, sink)
    None => ()
  }
  match find_attr(el, "tooltip") {
    Some(a) => self.tooltip_prop(el, a, id, sink)
    None => ()
  }
}

///|
/// `shortcuts={{ "Mod+K": () => ..., Escape: () => ... }}`: key bindings that
/// fire while the element or something inside it has keyboard focus (the
/// innermost binding of a chord wins and consumes the key).
fn Gen::key_shortcuts(
  self : Gen,
  a : Attr,
  id : String,
  sink : Array[String],
) -> Unit {
  let toks = match a.value {
    Expr(t) => t
    _ => {
      self.err(
        a.off,
        "shortcuts must be an object: shortcuts={{ \"Mod+K\": () => ... }}",
      )
      return
    }
  }
  let tree = build_tree(toks)
  if !(tree.length() == 1 && tree[0].is_group("{")) {
    self.err(
      a.off,
      "shortcuts must be an object literal: shortcuts={{ \"Mod+K\": () => ... }}",
    )
    return
  }
  for ent in split_top(tree[0].items()[:], ",") {
    if ent.length() == 0 {
      continue
    }
    let off = ent[0].first().off
    let chord = match ent[0] {
      Leaf(t) if t.kind == Ident || t.kind == Str => t.text
      other => {
        self.err(
          other.first().off,
          "expected a key chord such as \"Mod+K\" or Escape",
        )
        continue
      }
    }
    if ent.length() < 3 || !ent[1].is_leaf_punct(":") {
      self.err(off, "expected ':' and a handler after the chord '\{chord}'")
      continue
    }
    match check_chord(chord) {
      Some(msg) => {
        self.err(off, msg)
        continue
      }
      None => ()
    }
    let h = self.tr_item(ent[2:])
    sink.push(
      "ignore(rt.on_key(\{id}, \{mbt_string(chord)}, \{adapt_arity(h, 0)}))",
    )
  }
}

///|
/// Why `spec` cannot be a key chord of `shortcuts` (`None` if it can). Like a
/// window shortcut, but navigation keys may stand alone.
fn check_chord(spec : String) -> String? {
  let parts = spec
    .split("+")
    .map(fn(p) { p.trim(chars=" ").to_owned() })
    .collect()
  if parts.length() == 0 {
    return Some("empty key chord")
  }
  let last = parts[parts.length() - 1].to_lower()
  let nav = [
    "arrowup", "arrowdown", "arrowleft", "arrowright", "home", "end", "pageup", "pagedown",
    "tab", "space", "backspace", "delete", "insert",
  ]
  if nav.contains(last) {
    parts[parts.length() - 1] = "Enter"
    return check_shortcut(parts.join("+"))
  }
  if last.length() == 1 && parts.length() == 1 {
    // a plain character: the focused node receives it as text input
    return Some(
      "key chord \"\{spec}\" needs Mod, Ctrl, Alt or Meta (or use onKeyDown for plain characters)",
    )
  }
  check_shortcut(spec)
}

///|
/// `tooltip="text"` or `tooltip={() => text}`: a bubble after the pointer rests
/// on the element (or at once on keyboard focus). The bubble lives in a layer
/// at the end of the window's root container.
fn Gen::tooltip_prop(
  self : Gen,
  el : ElementNode,
  a : Attr,
  id : String,
  sink : Array[String],
) -> Unit {
  if self.in_dynamic {
    self.err(
      a.off,
      "tooltip is not supported inside <Show> / <For> / <VirtualList> rows (the bubble layer is part of the window skeleton); put it on an element outside them",
    )
    return
  }
  ignore(el)
  let out = self.attr_out(a)
  let layer = self.alloc_static_id()
  self.layers.push("@core.overlay_layer(\{layer})")
  sink.push("ignore(rt.bind_tooltip(\{layer}, \{id}, fn() { \{out.text} }))")
}

///|
/// `<Input placeholder password onSubmit>`.
fn Gen::input_extras(
  self : Gen,
  el : ElementNode,
  id : String,
  args : Array[String],
  sink : Array[String],
) -> Unit {
  self.widget_prop(
    el, "placeholder", "bind_placeholder", "placeholder", id, args, sink,
  )
  self.bool_arg(
    el, "password", "bind_password", "password", false, id, args, sink,
  )
  self.pointer_handler(el, "onSubmit", "on_submit", 0, id, sink)
}

///|
/// A numeric literal attribute: `as_double` gives a `Double` literal, otherwise
/// the value must be a whole number. Reports and returns `None` for anything
/// else (these props size the layout at compile time).
fn Gen::number_attr(
  self : Gen,
  el : ElementNode,
  name : String,
  as_double~ : Bool = false,
) -> String? {
  match find_attr(el, name) {
    None => None
    Some(a) =>
      match a.value {
        Expr(toks) if toks.length() == 1 && toks[0].kind == Num => {
          let t = toks[0].text.replace_all(old="_", new="")
          if as_double {
            Some(double_text(t))
          } else if t.contains(".") || t.contains("e") || t.contains("E") {
            self.err(a.off, "'\{name}' of <\{el.tag}> must be a whole number")
            None
          } else {
            Some(t)
          }
        }
        _ => {
          self.err(
            a.off,
            "'\{name}' of <\{el.tag}> must be a number literal, e.g. \{name}={36}",
          )
          None
        }
      }
  }
}

///|
/// An element ID that belongs to the generated structure of a built-in
/// component (not the user's `id`): static, or `rt.new_id()` inside `<Show>` /
/// `<For>`.
fn Gen::alloc_aux_id(self : Gen, sink : Array[String]) -> String {
  if self.in_dynamic {
    self.next_dyn = self.next_dyn + 1
    let name = "_id\{self.next_dyn}"
    sink.push("let \{name} = rt.new_id()")
    name
  } else {
    self.alloc_static_id().to_string()
  }
}

///|
fn Gen::gen_virtual_list(
  self : Gen,
  el : ElementNode,
  sink : Array[String],
) -> String {
  self.check_attrs(el, [
    "each", "key", "itemHeight", "overscan", "viewport", "style", "cursor", "id",
    "estimateHeight", "itemHeights", "defaultHeight", "measure", "stickToBottom",
  ])
  sink.push(self.mark(el.tag_off))
  let id = self.alloc_id(el, sink)
  let inner = self.alloc_aux_id(sink)
  let args : Array[String] = []
  self.style_arg(el, id, args, sink, kind="scroll")
  self.cursor_arg(el, id, args, sink)
  let each_out : ExprOut = match find_attr(el, "each") {
    Some(a) => self.attr_out(a)
    None => {
      self.err(el.tag_off, "<VirtualList> needs an each={list} prop")
      { text: "[]", reactive: false, has_local: false, }
    }
  }
  let key_out : ExprOut = match find_attr(el, "key") {
    Some(a) => self.attr_out(a)
    None => {
      self.err(
        el.tag_off,
        "<VirtualList> needs a key={(item) => key} prop so rows keep their identity",
      )
      { text: "fn(x) { x }", reactive: false, has_local: false, }
    }
  }
  // variable-height mode: a per-row estimate, a height array, measured rows
  // or following the end (a fixed itemHeight alone keeps the fixed-height list)
  let variable = find_attr(el, "estimateHeight") is Some(_) ||
    find_attr(el, "itemHeights") is Some(_) ||
    find_attr(el, "measure") is Some(_) ||
    find_attr(el, "stickToBottom") is Some(_) ||
    find_attr(el, "defaultHeight") is Some(_)
  let height = match self.number_attr(el, "itemHeight", as_double=true) {
    Some(h) => h
    None => {
      if find_attr(el, "itemHeight") is None && !variable {
        self.err(
          el.tag_off,
          "<VirtualList> needs itemHeight={36} (every row the same height) or estimateHeight={(index) => 36} / itemHeights={[...]} / measure (rows of different heights)",
        )
      }
      "36.0"
    }
  }
  let extra = StringBuilder()
  match self.number_attr(el, "overscan") {
    Some(n) => extra.write_string(", overscan=\{n}")
    None => ()
  }
  match self.number_attr(el, "viewport") {
    Some(n) => extra.write_string(", viewport=\{n}")
    None => ()
  }
  let body = el.children.filter(fn(n) { !is_blank_text(n) })
  match body {
    [Render(params, row, off)] => {
      let ps = self.arrow_params(build_tree(params))
      if ps.length() < 1 || ps.length() > 2 {
        self.err(
          off, "the <VirtualList> render function takes the item accessor and optionally the index accessor, e.g. {(row, index) => <Row />}",
        )
      } else {
        let scope = Scope::new(Some(self.scope))
        scope.bind_name(ps[0].0, Accessor, ps[0].0)
        if ps.length() == 2 {
          if ps[1].0 == ps[0].0 {
            self.err(
              off, "the <VirtualList> item and index parameters need different names",
            )
          }
          scope.bind_name(ps[1].0, Accessor, ps[1].0)
        }
        let rows = self.with_scope(scope, fn() {
          self.gen_region([Element(row)], "a <VirtualList> row", row.tag_off)
        })
        if rows.exprs.length() != 1 {
          self.err(
            row.tag_off,
            "a <VirtualList> row must be exactly one element (it is mounted with a fixed height)",
          )
        } else {
          let idx = if ps.length() == 2 { ps[1].0 } else { "_" }
          if variable {
            let vopts = StringBuilder()
            match find_attr(el, "estimateHeight") {
              Some(a) =>
                match self.arrow_attr(a, 1) {
                  Some((names, body)) =>
                    vopts.write_string(
                      ", estimate_height=fn(_i) { @core.to_px(\{bind_params(names, ["_i"], body)}) }",
                    )
                  None => ()
                }
              None => ()
            }
            match find_attr(el, "itemHeights") {
              Some(a) => {
                let out = self.attr_out(a)
                vopts.write_string(
                  ", item_heights=fn() { (\{out.text}).map(@core.to_px) }",
                )
              }
              None => ()
            }
            match self.number_attr(el, "defaultHeight", as_double=true) {
              Some(h) => vopts.write_string(", default_height=\{h}")
              None =>
                if find_attr(el, "itemHeight") is Some(_) {
                  vopts.write_string(", default_height=\{height}")
                }
            }
            match self.bool_attr(el, "measure") {
              Some(b) => vopts.write_string(", measure=\{b}")
              None => ()
            }
            match find_attr(el, "stickToBottom") {
              Some(a) => {
                let out = self.attr_out(a)
                vopts.write_string(", stick_to_bottom=fn() { \{out.text} }")
              }
              None => ()
            }
            sink.push(
              "ignore(rt.bind_virtual_list_var(\{id}, \{inner}, fn() { \{each_out.text} }, \{key_out.text}, fn(\{ps[0].0}, \{idx}) {\n\{rows.body(false)}\n}\{vopts.to_string()}\{extra.to_string()}))",
            )
          } else {
            sink.push(
              "rt.bind_virtual_list(\{id}, \{inner}, fn() { \{each_out.text} }, \{key_out.text}, fn(\{ps[0].0}, \{idx}) {\n\{rows.body(false)}\n}, item_height=\{height}\{extra.to_string()})",
            )
          }
        }
      }
    }
    _ =>
      self.err(
        el.tag_off,
        "<VirtualList> needs exactly one child of the form {(row, index) => <Row ... />}",
      )
  }
  let skeleton_args = args.map(fn(a) { ", " + a }).join("")
  "@core.virtual_list_element(\{id}, \{inner}\{skeleton_args})"
}

///|
fn Gen::gen_split_pane(
  self : Gen,
  el : ElementNode,
  sink : Array[String],
) -> String {
  self.check_attrs(el, [
    "direction", "initialRatio", "ratio", "onResize", "minFirst", "minSecond", "dividerSize",
    "style", "cursor", "id",
  ])
  sink.push(self.mark(el.tag_off))
  let id = self.alloc_id(el, sink)
  let first_id = self.alloc_aux_id(sink)
  let divider_id = self.alloc_aux_id(sink)
  let second_id = self.alloc_aux_id(sink)
  let args : Array[String] = []
  self.style_arg(el, id, args, sink)
  self.cursor_arg(el, id, args, sink)
  let mut horizontal = "true"
  match find_attr(el, "direction") {
    Some({ value: Str("horizontal"), .. }) => ()
    Some({ value: Str("vertical"), .. }) => horizontal = "false"
    Some({ off, .. }) =>
      self.err(off, "direction must be \"horizontal\" or \"vertical\"")
    None => ()
  }
  let opts = StringBuilder()
  let skeleton_opts = StringBuilder()
  skeleton_opts.write_string(", horizontal=\{horizontal}")
  opts.write_string(", horizontal=\{horizontal}")
  let ratio0 = self.number_attr(el, "initialRatio", as_double=true)
  match ratio0 {
    Some(r) => {
      skeleton_opts.write_string(", initial_ratio=\{r}")
      opts.write_string(", initial_ratio=\{r}")
    }
    None => ()
  }
  for
    p in [
      ("minFirst", "min_first"),
      ("minSecond", "min_second"),
      ("dividerSize", "divider_size"),
    ] {
    match self.number_attr(el, p.0, as_double=true) {
      Some(v) => {
        skeleton_opts.write_string(", \{p.1}=\{v}")
        if p.1 != "divider_size" {
          opts.write_string(", \{p.1}=\{v}")
        }
      }
      None => ()
    }
  }
  match find_attr(el, "ratio") {
    Some(a) => {
      let out = self.attr_out(a)
      opts.write_string(", ratio=fn() { \{out.text} }")
    }
    None => ()
  }
  let on_resize = self.handler_expr(el, "onResize", 1)
  match on_resize {
    Some(h) => opts.write_string(", on_resize=\{h}")
    None => ()
  }
  if find_attr(el, "ratio") is Some(_) && on_resize is None {
    self.err(
      el.tag_off,
      "a controlled <SplitPane ratio={...}> needs onResize={(r) => ...} to receive the ratio the divider asks for",
    )
  }
  let panes = el.children.filter(fn(n) { !is_blank_text(n) })
  let pane_exprs : Array[Array[String]] = []
  for n in panes {
    match n {
      Element(_) | Expr(_, _) => pane_exprs.push(self.gen_nodes([n], sink))
      Text(_, off) =>
        self.err(
          off, "text is not allowed directly inside <SplitPane>; wrap it in <Text>",
        )
      Render(_, _, off) =>
        self.err(
          off, "a render function is only allowed as the child of <For> or <VirtualList>",
        )
    }
  }
  if pane_exprs.length() != 2 {
    self.err(
      el.tag_off,
      "<SplitPane> needs exactly two children (the first and the second pane), found \{pane_exprs.length()}",
    )
    return "@core.column(\{id}, [])"
  }
  let pane_text = fn(es : Array[String]) {
    "[\n" + es.map(fn(e) { e + ",\n" }).join("") + "]"
  }
  sink.push(
    "rt.bind_split_pane(\{id}, \{first_id}, \{divider_id}, \{second_id}\{opts.to_string()})",
  )
  let skeleton_args = args.map(fn(a) { ", " + a }).join("")
  "@core.split_pane_element(\{id}, \{first_id}, \{divider_id}, \{second_id}, \{pane_text(pane_exprs[0])}, \{pane_text(pane_exprs[1])}\{skeleton_opts.to_string()}\{skeleton_args})"
}

///|
fn Gen::gen_tabs(self : Gen, el : ElementNode, sink : Array[String]) -> String {
  self.check_attrs(el, ["active", "onChange", "style", "cursor", "id"])
  sink.push(self.mark(el.tag_off))
  let id = self.alloc_id(el, sink)
  let bar_id = self.alloc_aux_id(sink)
  let panel_id = self.alloc_aux_id(sink)
  let args : Array[String] = []
  self.style_arg(el, id, args, sink)
  self.cursor_arg(el, id, args, sink)
  // the tabs: a key, a label and the panel nodes of every <Tab>
  let keys : Array[String] = []
  let items : Array[String] = []
  let arms : Array[String] = []
  for n in el.children {
    match n {
      Element({ tag: "Tab", .. } as tab) => {
        self.check_attrs(tab, ["id", "label"])
        let key = match find_attr(tab, "id") {
          Some({ value: Str(k), .. }) => k
          Some({ off, .. }) => {
            self.err(off, "<Tab id=\"...\"> must be a string literal")
            ""
          }
          None => {
            self.err(
              tab.tag_off,
              "<Tab> needs an id=\"key\" that active / onChange use",
            )
            ""
          }
        }
        let label = match find_attr(tab, "label") {
          Some({ value: Str(l), .. }) => l
          Some({ off, .. }) => {
            self.err(off, "<Tab label=\"...\"> must be a string literal")
            ""
          }
          None => {
            self.err(tab.tag_off, "<Tab> needs a label=\"text\"")
            ""
          }
        }
        if keys.contains(key) {
          self.err(tab.tag_off, "duplicate <Tab id=\"\{key}\">")
        }
        keys.push(key)
        let tab_id = self.alloc_aux_id(sink)
        let label_id = self.alloc_aux_id(sink)
        items.push(
          "{ key: \{mbt_string(key)}, label: \{mbt_string(label)}, tab_id: \{tab_id}, label_id: \{label_id} }",
        )
        let kids = tab.children.filter(fn(c) { !is_blank_text(c) })
        if kids.length() == 0 {
          self.err(tab.tag_off, "<Tab> needs at least one child element")
          arms.push("\{mbt_string(key)} => []")
        } else {
          let r = self.gen_region(kids, "<Tab>", tab.tag_off)
          arms.push("\{mbt_string(key)} => {\n\{r.body(true)}\n}")
        }
      }
      Text(s, off) =>
        if s != "" {
          self.err(
            off, "only <Tab> elements are allowed directly inside <Tabs>",
          )
        }
      Element(e) =>
        self.err(
          e.tag_off,
          "only <Tab> elements are allowed directly inside <Tabs>, found <\{e.tag}>",
        )
      Expr(_, off) | Render(_, _, off) =>
        self.err(off, "only <Tab> elements are allowed directly inside <Tabs>")
    }
  }
  if keys.length() == 0 {
    self.err(
      el.tag_off,
      "<Tabs> needs at least one <Tab id=\"...\" label=\"...\">",
    )
    return "@core.column(\{id}, [])"
  }
  let items_text = "[\n" + items.map(fn(i) { i + ",\n" }).join("") + "]"
  let active_text : String = match find_attr(el, "active") {
    Some(a) => self.attr_out(a).text
    None => "()"
  }
  let on_change = self.handler_expr(el, "onChange", 1)
  let (active_fn, select_fn) = if find_attr(el, "active") is Some(_) {
    if on_change is None {
      self.err(
        el.tag_off,
        "a controlled <Tabs active={...}> needs onChange={(key) => ...} to learn which tab was clicked",
      )
    }
    (
      "fn() { \{active_text} }",
      match on_change {
        Some(h) => h
        None => "fn(_) { () }"
      },
    )
  } else {
    // uncontrolled: the first tab is open and a click switches
    self.next_dyn = self.next_dyn + 1
    let st = "_tabs\{self.next_dyn}"
    sink.push("let \{st} = @core.Signal::new(rt, \{mbt_string(keys[0])})")
    (
      "fn() { \{st}.get() }",
      match on_change {
        Some(h) => "fn(k) { \{st}.set(k); (\{h})(k) }"
        None => "fn(k) { \{st}.set(k) }"
      },
    )
  }
  sink.push(
    "rt.bind_tabs(\{items_text}, \{active_fn}, \{select_fn}, \{panel_id}, fn(k) {\nmatch k {\n\{arms.join("\n")}\n_ => []\n}\n})",
  )
  let skeleton_args = args.map(fn(a) { ", " + a }).join("")
  "@core.column(\{id}, [\n@core.tab_bar_element(\{bar_id}, \{items_text}),\n@core.column(\{panel_id}, [], style={ ..@core.Style::new(), flex_grow: 1.0 }),\n]\{skeleton_args})"
}
