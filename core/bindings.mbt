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
    let build : (() -> Element)? = if c { Some(then_) } else { else_ }
    match build {
      Some(b) => {
        let (el, owner) = self.detached(b)
        branch.val = Some(owner)
        [el]
      }
      None => []
    }
  })
}

///|
priv struct ForRow[T] {
  owner : Owner
  element : Element
  item : Signal[T]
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
      for it in list {
        let k = key(it)
        if next.contains(k) {
          self.record_error("For: duplicate key, the later item was skipped")
          continue
        }
        match rows.val.get(k) {
          Some(row) => {
            row.item.set(it)
            next[k] = row
            order.push(row.element)
          }
          None => {
            let item = Signal::new(self, it)
            let (el, owner) = self.detached(fn() { render(fn() { item.get() }) })
            let row = { owner, element: el, item, }
            next[k] = row
            order.push(el)
          }
        }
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
    Some(o) =>
      {
        ..node,
        text: o.text.unwrap_or(node.text),
        style: match o.visual {
          Some(v) => { ..o.style.unwrap_or(node.style), visual: v, }
          None => o.style.unwrap_or(node.style)
        },
        checked: o.checked.unwrap_or(node.checked),
        enabled: o.enabled.unwrap_or(node.enabled),
        cursor: o.cursor.unwrap_or(node.cursor),
        children: kids,
      }
  }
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
