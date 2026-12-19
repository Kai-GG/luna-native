///|
/// The values reactive bindings want for one element. The `Session` merges
/// them into the tree the view returned (`apply_overlay`) and, when only
/// bindings changed, applies them to the mounted node directly
/// (`Session::commit_bindings`) without evaluating the view or diffing.
priv struct NodeOverride {
  mut text : String?
  mut style : Style?
  mut visual : VisualStyle?
  mut checked : Bool?
  mut enabled : Bool?
  mut cursor : String?
  mut options : Array[String]?
  mut selected : Int32?
  mut value : Double?
  mut indeterminate : Bool?
  mut range : (Double, Double, Double)?
  mut image : ImageSource?
  mut fit : ImageFit?
  mut menu : Array[MenuItem]?
  /// `interact_*` bits added by `on_click` & co (OR-ed into the element's own).
  mut interactive : Int32
  /// The pointer bits `observe_node` listeners ask for (dropped on a kind that
  /// cannot report the pointer).
  mut observed : Int32
  mut hover : VisualStyle??
  mut pressed : VisualStyle??
  mut placeholder : String?
  mut password : Bool?
  mut focusable : Bool?
  mut focus : VisualStyle??
  /// What the pointer is doing on the node (`pointer_hover`, `pointer_down`);
  /// the session maintains it from `PointerEntered`/`PointerDown`/... events.
  mut pointer : Int32
  /// The node's style before the pointer looks were merged into it, while
  /// `pointer != 0`: what a binding update that touches no style starts from.
  mut base_style : Style?
  mut children : Array[Element]?
  /// The child list last merged into the mounted tree; a child that is
  /// still `physical_equal` to its entry here is kept as mounted.
  mut installed : Array[Element]?
}

///|
fn NodeOverride::new() -> NodeOverride {
  {
    text: None,
    style: None,
    visual: None,
    checked: None,
    enabled: None,
    cursor: None,
    options: None,
    selected: None,
    value: None,
    indeterminate: None,
    range: None,
    image: None,
    fit: None,
    menu: None,
    interactive: 0,
    observed: 0,
    hover: None,
    pressed: None,
    placeholder: None,
    password: None,
    focusable: None,
    focus: None,
    pointer: 0,
    base_style: None,
    children: None,
    installed: None,
  }
}

///|
fn Runtime::override_of(self : Runtime, id : Int32) -> NodeOverride {
  match self.reactive.ui.get(id) {
    Some(o) => o
    None => {
      let o = NodeOverride::new()
      self.reactive.ui[id] = o
      o
    }
  }
}

///|
fn Runtime::touch_ui(self : Runtime, id : Int32) -> Unit {
  let r = self.reactive
  if !r.ui_dirty_set.contains(id) {
    r.ui_dirty_set.insert(id)
    r.ui_dirty.push(id)
  }
  self.mark_dirty()
}

///|
/// The bound element IDs that changed since the last commit, in the order
/// they changed.
fn Runtime::take_ui_dirty(self : Runtime) -> Array[Int32] {
  let r = self.reactive
  let out = r.ui_dirty.copy()
  r.ui_dirty.clear()
  r.ui_dirty_set.clear()
  out
}

///|
fn Runtime::has_ui_dirty(self : Runtime) -> Bool {
  self.reactive.ui_dirty.length() > 0
}

///|
/// Bind the text of element `id` (a label, button, input, checkbox, toggle or
/// textarea; for an input it is the value) to `f`: whenever a signal read by
/// `f` changes only this node is updated, with one `SetText` and a targeted
/// relayout, and the view is not evaluated. The binding belongs to the
/// current owner and stops when it is disposed (the node keeps the last
/// text).
pub fn Runtime::bind_text(self : Runtime, id : Int32, f : () -> String) -> Unit {
  ignore(
    Effect::new_render(self, fn() {
      let text = f()
      let ov = self.override_of(id)
      if ov.text != Some(text) {
        ov.text = Some(text)
        self.touch_ui(id)
      }
    }),
  )
}

///|
/// Bind the layout style of element `id`: a change relayouts only that node's
/// ancestors in the persistent Taffy tree and sends no host patch unless the
/// frames moved.
pub fn Runtime::bind_style(self : Runtime, id : Int32, f : () -> Style) -> Unit {
  ignore(
    Effect::new_render(self, fn() {
      let style = f()
      let ov = self.override_of(id)
      if ov.style != Some(style) {
        ov.style = Some(style)
        self.touch_ui(id)
      }
    }),
  )
}

///|
/// Bind only the visual part (colours, font, radius, opacity) of element `id`;
/// the layout style stays whatever the view or `bind_style` says. A change
/// that touches no text metric (everything but `font_size`, `font_weight`,
/// `font_family`) sends one `SetVisualStyle` and nothing else: Taffy is not
/// told, nothing is remeasured or relaid out. A font change re-measures the
/// node's text and relayouts the dirty path only. Use it for theme colours.
pub fn Runtime::bind_visual_style(
  self : Runtime,
  id : Int32,
  f : () -> VisualStyle,
) -> Unit {
  ignore(
    Effect::new_render(self, fn() {
      let visual = f().normalize()
      let ov = self.override_of(id)
      if ov.visual != Some(visual) {
        ov.visual = Some(visual)
        self.touch_ui(id)
      }
    }),
  )
}

///|
/// Bind the `checked` state of a checkbox or toggle.
pub fn Runtime::bind_checked(
  self : Runtime,
  id : Int32,
  f : () -> Bool,
) -> Unit {
  ignore(
    Effect::new_render(self, fn() {
      let checked = f()
      let ov = self.override_of(id)
      if ov.checked != Some(checked) {
        ov.checked = Some(checked)
        self.touch_ui(id)
      }
    }),
  )
}

///|
/// Bind whether a control is enabled (`false` = disabled).
pub fn Runtime::bind_enabled(
  self : Runtime,
  id : Int32,
  f : () -> Bool,
) -> Unit {
  ignore(
    Effect::new_render(self, fn() {
      let enabled = f()
      let ov = self.override_of(id)
      if ov.enabled != Some(enabled) {
        ov.enabled = Some(enabled)
        self.touch_ui(id)
      }
    }),
  )
}

///|
/// Bind the mouse cursor of an element (`""` = default).
pub fn Runtime::bind_cursor(
  self : Runtime,
  id : Int32,
  f : () -> String,
) -> Unit {
  ignore(
    Effect::new_render(self, fn() {
      let cursor = f()
      let ov = self.override_of(id)
      if ov.cursor != Some(cursor) {
        ov.cursor = Some(cursor)
        self.touch_ui(id)
      }
    }),
  )
}

///|
/// Bind the options of a `select`. The chosen index is left alone unless it
/// no longer exists, so bind `bind_selected` too when the list can shrink.
pub fn Runtime::bind_options(
  self : Runtime,
  id : Int32,
  f : () -> Array[String],
) -> Unit {
  ignore(
    Effect::new_render(self, fn() {
      let options = f()
      let ov = self.override_of(id)
      if ov.options != Some(options) {
        ov.options = Some(options)
        self.touch_ui(id)
      }
    }),
  )
}

///|
/// Bind the chosen option of a `select` (`-1` = none). A user's choice is
/// recorded by the runner, so setting the signal to what the user picked
/// sends nothing back to the control.
pub fn Runtime::bind_selected(
  self : Runtime,
  id : Int32,
  f : () -> Int32,
) -> Unit {
  ignore(
    Effect::new_render(self, fn() {
      let selected = f()
      let ov = self.override_of(id)
      if ov.selected != Some(selected) {
        ov.selected = Some(selected)
        self.touch_ui(id)
      }
    }),
  )
}

///|
/// Bind the value of a `progress` (`0.0..=1.0`, clamped) or a `slider`
/// (clamped and snapped to its range and step).
pub fn Runtime::bind_value(
  self : Runtime,
  id : Int32,
  f : () -> Double,
) -> Unit {
  ignore(
    Effect::new_render(self, fn() {
      let value = f()
      let ov = self.override_of(id)
      if ov.value != Some(value) {
        ov.value = Some(value)
        self.touch_ui(id)
      }
    }),
  )
}

///|
/// Bind whether a `progress` shows activity instead of a fraction.
pub fn Runtime::bind_indeterminate(
  self : Runtime,
  id : Int32,
  f : () -> Bool,
) -> Unit {
  ignore(
    Effect::new_render(self, fn() {
      let v = f()
      let ov = self.override_of(id)
      if ov.indeterminate != Some(v) {
        ov.indeterminate = Some(v)
        self.touch_ui(id)
      }
    }),
  )
}

///|
/// Bind the `(min, max, step)` of a `slider`.
pub fn Runtime::bind_range(
  self : Runtime,
  id : Int32,
  f : () -> (Double, Double, Double),
) -> Unit {
  ignore(
    Effect::new_render(self, fn() {
      let r = f()
      let ov = self.override_of(id)
      if ov.range != Some(r) {
        ov.range = Some(r)
        self.touch_ui(id)
      }
    }),
  )
}

///|
/// Bind the pixels of an `image`: a change sends one `SetImage` and, when the
/// natural size changed, relayouts the image's ancestors only.
pub fn Runtime::bind_image(
  self : Runtime,
  id : Int32,
  f : () -> ImageSource,
) -> Unit {
  ignore(
    Effect::new_render(self, fn() {
      let src = f()
      let ov = self.override_of(id)
      if ov.image != Some(src) {
        ov.image = Some(src)
        self.touch_ui(id)
      }
    }),
  )
}

///|
/// Bind how an `image` fits its frame.
pub fn Runtime::bind_image_fit(
  self : Runtime,
  id : Int32,
  f : () -> ImageFit,
) -> Unit {
  ignore(
    Effect::new_render(self, fn() {
      let fit = f()
      let ov = self.override_of(id)
      if ov.fit != Some(fit) {
        ov.fit = Some(fit)
        self.touch_ui(id)
      }
    }),
  )
}

///|
/// Bind the context menu of any element (an empty list removes it).
pub fn Runtime::bind_context_menu(
  self : Runtime,
  id : Int32,
  f : () -> Array[MenuItem],
) -> Unit {
  ignore(
    Effect::new_render(self, fn() {
      let items = f()
      let ov = self.override_of(id)
      if ov.menu != Some(items) {
        ov.menu = Some(items)
        self.touch_ui(id)
      }
    }),
  )
}

///|
/// Bind the look of a container, label or image while the pointer is over it
/// (`None` = none). Merged over the normal visual style by the session; a
/// hover that changes no text metric sends one `SetVisualStyle` and relayouts
/// nothing.
pub fn Runtime::bind_hover_style(
  self : Runtime,
  id : Int32,
  f : () -> VisualStyle?,
) -> Unit {
  ignore(
    Effect::new_render(self, fn() {
      let v = f().map(fn(v) { v.normalize() })
      let ov = self.override_of(id)
      if ov.hover != Some(v) {
        ov.hover = Some(v)
        self.touch_ui(id)
      }
    }),
  )
}

///|
/// Bind the look of a container, label or image while the primary button is
/// held down on it (see `bind_hover_style`).
pub fn Runtime::bind_pressed_style(
  self : Runtime,
  id : Int32,
  f : () -> VisualStyle?,
) -> Unit {
  ignore(
    Effect::new_render(self, fn() {
      let v = f().map(fn(v) { v.normalize() })
      let ov = self.override_of(id)
      if ov.pressed != Some(v) {
        ov.pressed = Some(v)
        self.touch_ui(id)
      }
    }),
  )
}

///|
/// Bind the placeholder hint of an `input` (`""` = none).
pub fn Runtime::bind_placeholder(
  self : Runtime,
  id : Int32,
  f : () -> String,
) -> Unit {
  ignore(
    Effect::new_render(self, fn() {
      let v = f()
      let ov = self.override_of(id)
      if ov.placeholder != Some(v) {
        ov.placeholder = Some(v)
        self.touch_ui(id)
      }
    }),
  )
}

///|
/// Bind whether an `input` hides its characters (password mode).
pub fn Runtime::bind_password(
  self : Runtime,
  id : Int32,
  f : () -> Bool,
) -> Unit {
  ignore(
    Effect::new_render(self, fn() {
      let v = f()
      let ov = self.override_of(id)
      if ov.password != Some(v) {
        ov.password = Some(v)
        self.touch_ui(id)
      }
    }),
  )
}

///|
/// Make the child list of container `id` dynamic: `f` returns all of the
/// container's children and is re-run when a signal it reads changes. Only
/// this container's subtree is reconciled (creates and removes for the
/// children that changed, `set_children` on the persistent Taffy node); the
/// rest of the tree is neither rebuilt nor diffed. Wrap a dynamic region in a
/// container of its own, because it owns the whole child list.
pub fn Runtime::bind_children(
  self : Runtime,
  id : Int32,
  f : () -> Array[Element],
) -> Unit {
  ignore(
    Effect::new_render(self, fn() {
      let kids = f()
      let ov = self.override_of(id)
      ov.children = Some(kids)
      self.touch_ui(id)
    }),
  )
}

///|
/// Run `f` as a detached scope and return its result with the scope, so the
/// caller disposes it later (branches and list rows are such scopes).
fn[R] Runtime::detached(self : Runtime, f : () -> R) -> (R, Owner) {
  let root = Owner::make(self, Scope, None)
  let result = self.run_scoped(Some(root), f)
  (result, root)
}

///|
/// `Show`: container `id` holds the element `then_()` while `when()` is true
/// and `else_()` (when given) otherwise. The condition is a memo, so the
/// branch is only rebuilt when it flips, and the branch left behind is
/// disposed: its effects stop and its `on_cleanup` callbacks (and async
/// tasks cancelled by them) run.
pub fn Runtime::show(
  self : Runtime,
  id : Int32,
  when : () -> Bool,
  then_ : () -> Element,
  else_? : () -> Element,
) -> Unit {
  match else_ {
    Some(e) =>
      self.show_many(id, when, fn() { [then_()] }, else_=fn() { [e()] })
    None => self.show_many(id, when, fn() { [then_()] })
  }
}

///|
/// `Show` whose branches are lists of elements (a fragment): the container
/// holds all of them, in order. Everything `Runtime::show` says applies.
pub fn Runtime::show_many(
  self : Runtime,
  id : Int32,
  when : () -> Bool,
  then_ : () -> Array[Element],
  else_? : () -> Array[Element],
) -> Unit {
  let cond = Memo::new(self, when)
  let branch : Ref[Owner?] = Ref(None)
  self.on_cleanup(fn() {
    match branch.val {
      Some(o) => o.dispose()
      None => ()
    }
    branch.val = None
  })
  self.bind_children(id, fn() {
    let c = cond.get()
    match branch.val {
      Some(o) => o.dispose()
      None => ()
    }
    branch.val = None
    let build : (() -> Array[Element])? = if c { Some(then_) } else { else_ }
    match build {
      Some(b) => {
        let (els, owner) = self.detached(b)
        branch.val = Some(owner)
        els
      }
      None => []
    }
  })
}

///|
priv struct ForRow[T] {
  owner : Owner
  elements : Array[Element]
  item : Signal[T]
  index : Signal[Int32]
}

///|
/// `For`: container `id` holds one element per item of `items()`, matched by
/// `key`. A row is built once per key, in a scope of its own, by
/// `render(item)` where `item` is an accessor that follows later values of
/// the same key; rows whose key vanished are disposed (effects stop,
/// cleanups run). Reordering or inserting rows touches only the container.
/// Row element IDs are the caller's job (`Runtime::new_id`).
pub fn[T : Eq, K : Hash + Eq] Runtime::for_each(
  self : Runtime,
  id : Int32,
  items : () -> Array[T],
  key : (T) -> K,
  render : (() -> T) -> Element,
) -> Unit {
  self.for_each_many(id, items, key, fn(item, _) { [render(item)] })
}

///|
/// `For` whose render function also receives the row's position: `index` is
/// an accessor for the current zero-based index of the row's key in
/// `items()`. It is a signal of the row, so a reorder, insertion or removal
/// that shifts the row updates exactly the bindings that read it.
pub fn[T : Eq, K : Hash + Eq] Runtime::for_each_indexed(
  self : Runtime,
  id : Int32,
  items : () -> Array[T],
  key : (T) -> K,
  render : (() -> T, () -> Int32) -> Element,
) -> Unit {
  self.for_each_many(id, items, key, fn(item, index) { [render(item, index)] })
}

///|
/// `For` whose rows are lists of elements (a fragment per row) and whose
/// render function receives the item and index accessors. The most general
/// form; `for_each` and `for_each_indexed` are defined with it.
pub fn[T : Eq, K : Hash + Eq] Runtime::for_each_many(
  self : Runtime,
  id : Int32,
  items : () -> Array[T],
  key : (T) -> K,
  render : (() -> T, () -> Int32) -> Array[Element],
) -> Unit {
  self.for_each_core(id, items, key, render, fn() { 0 })
}

///|
/// `for_each_many` where the first item of `items()` sits at position
/// `first()` (read untracked, in the same run) instead of 0: the index
/// accessors of the rows are absolute. `virtual_list` renders a window of a
/// longer list this way.
fn[T : Eq, K : Hash + Eq] Runtime::for_each_core(
  self : Runtime,
  id : Int32,
  items : () -> Array[T],
  key : (T) -> K,
  render : (() -> T, () -> Int32) -> Array[Element],
  first : () -> Int32,
) -> Unit {
  let rows : Ref[@hashmap.HashMap[K, ForRow[T]]] = Ref(@hashmap.HashMap([]))
  self.on_cleanup(fn() {
    for _, row in rows.val {
      row.owner.dispose()
    }
    rows.val = @hashmap.HashMap([])
  })
  self.bind_children(id, fn() {
    let list = items()
    let next : @hashmap.HashMap[K, ForRow[T]] = @hashmap.HashMap([])
    let order : Array[Element] = Array(capacity=list.length())
    self.untrack(fn() {
      let mut position : Int32 = first()
      for it in list {
        let k = key(it)
        if next.contains(k) {
          self.record_error("For: duplicate key, the later item was skipped")
          continue
        }
        match rows.val.get(k) {
          Some(row) => {
            row.item.set(it)
            row.index.set(position)
            next[k] = row
            order.append(row.elements)
          }
          None => {
            let item = Signal::new(self, it)
            let index = Signal::new(self, position)
            let (els, owner) = self.detached(fn() {
              render(fn() { item.get() }, fn() { index.get() })
            })
            let row = { owner, elements: els, item, index, }
            next[k] = row
            order.append(els)
          }
        }
        position += 1
      }
      for k, row in rows.val {
        if !next.contains(k) {
          row.owner.dispose()
        }
      }
    })
    rows.val = next
    order
  })
}

///|
/// Keep the native window title of window `win_id` in step with `f()`: the
/// first run and every change of the string queue one `SetTitle` command, so
/// no view is evaluated and no tree is diffed. NUL characters are removed
/// (hosts reject them). The binding belongs to the current owner.
pub fn Runtime::bind_window_title(
  self : Runtime,
  win_id : Int32,
  f : () -> String,
) -> Unit {
  let last : Ref[String?] = Ref(None)
  ignore(
    Effect::new_render(self, fn() {
      let title = f().replace_all(old="\u{0}", new="")
      if last.val != Some(title) {
        last.val = Some(title)
        self.queue_command(SetTitle(win_id, title))
      }
    }),
  )
}

///|
/// Merge the bound values into a tree: every element with an override takes
/// its text, style, checked, enabled and cursor, and a dynamic container its
/// children. Unchanged subtrees are returned as they are (shared).
fn apply_overlay(
  ui : @hashmap.HashMap[Int32, NodeOverride],
  node : Element,
) -> Element {
  let ov = ui.get(node.id)
  let src_children = match ov {
    Some({ children: Some(c), .. } as o) => {
      o.installed = Some(c)
      c
    }
    _ => node.children
  }
  let mut kids = src_children
  let mut kids_changed = !physical_equal(src_children, node.children)
  if src_children.length() > 0 {
    let mapped : Array[Element] = Array(capacity=src_children.length())
    let mut any = false
    for c in src_children {
      let n = apply_overlay(ui, c)
      if !physical_equal(n, c) {
        any = true
      }
      mapped.push(n)
    }
    if any {
      kids = mapped
      kids_changed = true
    }
  }
  match ov {
    None => if kids_changed { { ..node, children: kids, } } else { node }
    Some(o) => {
      let ext = ext_with_override(node.kind, node.ext, o)
      {
        ..node,
        ext,
        text: o.text.unwrap_or(node.text),
        style: overlay_style(node.style, ext, o),
        checked: o.checked.unwrap_or(node.checked),
        enabled: o.enabled.unwrap_or(node.enabled),
        cursor: o.cursor.unwrap_or(node.cursor),
        children: kids,
      }
    }
  }
}

///|
/// The style a node is shown with: the view's (or bound) style, its bound
/// visual part, and while the pointer is on it the hover and pressed looks.
fn overlay_style(view_style : Style, ext : Ext, o : NodeOverride) -> Style {
  let base = match o.visual {
    Some(v) => { ..o.style.unwrap_or(view_style), visual: v, }
    None => o.style.unwrap_or(view_style)
  }
  if o.pointer == 0 {
    o.base_style = None
    return base
  }
  o.base_style = Some(base)
  with_pointer_look(base, ext, o.pointer)
}

///|
fn Runtime::overlay_windows(
  self : Runtime,
  windows : Array[Window],
) -> Array[Window] {
  if self.reactive.ui.length() == 0 {
    return windows
  }
  windows.map(fn(w) { { ..w, root: apply_overlay(self.reactive.ui, w.root), } })
}

///|
fn listen_bits(kind : String, o : NodeOverride) -> Int32 {
  if is_interactive_kind(kind) {
    o.interactive | o.observed
  } else {
    o.interactive
  }
}

///|
/// The widget state `ext` with a node's bound values applied (the very same
/// `ext` when none of them is set). Bound values are normalized the way the
/// constructors do: a progress fraction is clamped, a slider value clamped and
/// snapped, a selection outside the options means none.
fn ext_with_override(kind : String, ext : Ext, o : NodeOverride) -> Ext {
  if o.options is None &&
    o.selected is None &&
    o.value is None &&
    o.indeterminate is None &&
    o.range is None &&
    o.image is None &&
    o.fit is None &&
    o.menu is None &&
    listen_bits(kind, o) == ext.listen &&
    o.hover is None &&
    o.pressed is None &&
    o.placeholder is None &&
    o.password is None &&
    o.focusable is None &&
    o.focus is None {
    return ext
  }
  let options = o.options.unwrap_or(ext.options)
  let (min, max, step) = match o.range {
    Some(r) => r
    None => (ext.min, ext.max, ext.step)
  }
  let raw = match o.value {
    Some(v) => v
    None => ext.value
  }
  let value = if kind == kind_progress {
    clamp_double(raw, 0.0, 1.0)
  } else if kind == kind_slider {
    snap_slider_value(raw, min, max, step)
  } else {
    raw
  }
  {
    image: o.image.unwrap_or(ext.image),
    fit: o.fit.unwrap_or(ext.fit),
    options,
    selected: clamp_selected(options, o.selected.unwrap_or(ext.selected)),
    value,
    indeterminate: o.indeterminate.unwrap_or(ext.indeterminate),
    min,
    max,
    step,
    menu: o.menu.unwrap_or(ext.menu),
    interactive: ext.interactive,
    listen: listen_bits(kind, o),
    hover_style: match o.hover {
      Some(h) => h
      None => ext.hover_style
    },
    pressed_style: match o.pressed {
      Some(p) => p
      None => ext.pressed_style
    },
    placeholder: o.placeholder.unwrap_or(ext.placeholder),
    password: o.password.unwrap_or(ext.password),
    focusable: o.focusable.unwrap_or(ext.focusable),
    focus_style: match o.focus {
      Some(f) => f
      None => ext.focus_style
    },
  }
}
