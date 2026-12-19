///|
/// A node of the data a `Runtime::bind_tree` shows: `id` must be unique in the
/// whole tree; `icon` (a short text such as an emoji or a symbol) and `badge`
/// (text on the right, e.g. a count) are optional; a node with `children` can be
/// expanded, and starts expanded when `expanded` is true (the first time the
/// tree sees its `id`).
#derive(Eq, Debug)
pub(all) struct TreeNode {
  id : String
  label : String
  children : Array[TreeNode]
  icon : String
  badge : String
  expanded : Bool
}

///|
pub fn TreeNode::new(
  id : String,
  label : String,
  children~ : Array[TreeNode] = [],
  icon~ : String = "",
  badge~ : String = "",
  expanded~ : Bool = false,
) -> TreeNode {
  { id, label, children, icon, badge, expanded, }
}

///|
/// A node without children.
pub fn TreeNode::leaf(
  id : String,
  label : String,
  icon~ : String = "",
  badge~ : String = "",
) -> TreeNode {
  { id, label, children: [], icon, badge, expanded: false, }
}

///|
/// A visible row of the flattened tree.
#derive(Eq)
priv struct TreeRow {
  id : String
  label : String
  icon : String
  badge : String
  depth : Int32
  has_children : Bool
  expanded : Bool
  parent : String
}

///|
/// The skeleton of a tree view for `view`: container `id` (it takes keyboard
/// focus: click a row or Tab to it) over a virtualized body (the `scroll`
/// container `body_id` over the column `inner_id`, as `virtual_list_element`).
/// Bind it with `Runtime::bind_tree`.
pub fn tree_element(
  id : Int32,
  body_id : Int32,
  inner_id : Int32,
  style~ : Style = Style::new(),
  cursor~ : String = "",
) -> Element {
  column(
    id,
    [
      virtual_list_element(body_id, inner_id, style={
        ..Style::new(),
        flex_grow: 1.0,
        flex_shrink: 1.0,
        min_height: Length(0.0),
      }),
    ],
    style={
      ..style,
      border: edges_all(1.0),
      visual: {
        ..VisualStyle::new(),
        border_color: Some(ThemePalette::of(Light).border),
        border_radius: 4.0,
      },
    },
    cursor~,
    focusable=true,
    focus_style=Some({
      ..VisualStyle::new(),
      border_color: Some(ThemePalette::of(Light).accent),
    }),
  )
}

///|
/// The controls of a tree bound with `Runtime::bind_tree`.
pub struct TreeHandle {
  priv selected_now : () -> String?
  priv select_id : (String) -> Unit
  priv expanded_now : (String) -> Bool
  priv set_expanded : (String, Bool) -> Unit
  priv expand_all : (Bool) -> Unit
  priv reveal_id : (String) -> Unit
  priv visible_ids : () -> Array[String]
  priv list : VirtualListHandle[(String, Int32)]
}

///|
/// The id of the selected node.
pub fn TreeHandle::selected(self : TreeHandle) -> String? {
  (self.selected_now)()
}

///|
/// Select the node `id` (as a click does: `on_select` is called).
pub fn TreeHandle::select(self : TreeHandle, id : String) -> Unit {
  (self.select_id)(id)
}

///|
pub fn TreeHandle::is_expanded(self : TreeHandle, id : String) -> Bool {
  (self.expanded_now)(id)
}

///|
/// Expand or collapse node `id` (`on_toggle` is called when it changes).
pub fn TreeHandle::set_expanded(
  self : TreeHandle,
  id : String,
  on : Bool,
) -> Unit {
  (self.set_expanded)(id, on)
}

///|
pub fn TreeHandle::toggle(self : TreeHandle, id : String) -> Unit {
  (self.set_expanded)(id, !(self.expanded_now)(id))
}

///|
pub fn TreeHandle::expand_all(self : TreeHandle) -> Unit {
  (self.expand_all)(true)
}

///|
pub fn TreeHandle::collapse_all(self : TreeHandle) -> Unit {
  (self.expand_all)(false)
}

///|
/// Expand the ancestors of `id`, select it and scroll to it.
pub fn TreeHandle::reveal(self : TreeHandle, id : String) -> Unit {
  (self.reveal_id)(id)
}

///|
/// The ids of the rows that are visible (their ancestors all expanded), in
/// order.
pub fn TreeHandle::visible(self : TreeHandle) -> Array[String] {
  (self.visible_ids)()
}

///|
/// The handle of the virtualized body.
pub fn TreeHandle::list(
  self : TreeHandle,
) -> VirtualListHandle[(String, Int32)] {
  self.list
}

///|
fn tree_flatten(
  nodes : Array[TreeNode],
  expanded : @hashset.HashSet[String],
  depth : Int32,
  parent : String,
  out : Array[TreeRow],
) -> Unit {
  for n in nodes {
    let has = n.children.length() > 0
    let open = has && expanded.contains(n.id)
    out.push({
      id: n.id,
      label: n.label,
      icon: n.icon,
      badge: n.badge,
      depth,
      has_children: has,
      expanded: open,
      parent,
    })
    if open {
      tree_flatten(n.children, expanded, depth + 1, n.id, out)
    }
  }
}

///|
/// Walk the whole tree once: parents, nodes with children, new ids that start
/// expanded.
fn tree_index(
  nodes : Array[TreeNode],
  parents : @hashmap.HashMap[String, String],
  branches : Array[String],
  parent : String,
  fresh_open : Array[String],
  known : @hashset.HashSet[String],
) -> Unit {
  for n in nodes {
    parents[n.id] = parent
    let first = !known.contains(n.id)
    if first {
      known.insert(n.id)
    }
    if n.children.length() > 0 {
      branches.push(n.id)
      if first && n.expanded {
        fresh_open.push(n.id)
      }
      tree_index(n.children, parents, branches, n.id, fresh_open, known)
    }
  }
}

///|
/// Make a tree skeleton (`tree_element`) work: a hierarchical, virtualized,
/// keyboard-friendly tree view of `nodes()`.
///
/// - Rows: the nodes whose ancestors are all expanded are flattened into one
///   list and mounted through `bind_virtual_list_var`, so a tree of
///   thousands of nodes costs a viewport's worth of native nodes; expanding or
///   collapsing adds or removes just the rows concerned. Each row has an
///   indentation guide per level, a toggle triangle, the `icon`, the label and
///   the `badge`.
/// - Expansion: a click on the triangle toggles; a double click on a row
///   activates it and toggles a node that has children. The state is kept by
///   node `id` (it survives `nodes()` changing); `TreeNode::expanded` seeds it
///   the first time an id is seen. `on_toggle(id, expanded)` follows every
///   change.
/// - Selection: a click selects (`selected` makes it controlled, `on_select(id)`
///   reports it); the tree is focusable, and Up / Down move through the visible
///   rows, Right expands a collapsed node or steps into an expanded one, Left
///   collapses an expanded node or steps to its parent, Home / End jump to the
///   ends, Enter (and a double click) call `on_activate(id)`. The selection is
///   kept in view.
pub fn Runtime::bind_tree(
  self : Runtime,
  id : Int32,
  body_id : Int32,
  inner_id : Int32,
  nodes : () -> Array[TreeNode],
  selected? : () -> String?,
  on_select? : (String) -> Unit,
  on_activate? : (String) -> Unit,
  on_toggle? : (String, Bool) -> Unit,
  row_height~ : Double = 24.0,
  indent~ : Double = 16.0,
  overscan~ : Int32 = 4,
  viewport~ : Int32 = 600,
) -> TreeHandle {
  let expanded : @hashset.HashSet[String] = @hashset.HashSet([])
  let known : @hashset.HashSet[String] = @hashset.HashSet([])
  let parents : @hashmap.HashMap[String, String] = @hashmap.HashMap([])
  let branches : Ref[Array[String]] = Ref([])
  let exp_ver : Signal[Int32] = Signal::new(self, 0)
  let own_selected : Signal[String?] = Signal::new(self, None)
  let current_selected = fn() {
    match selected {
      Some(f) => f()
      None => own_selected.get()
    }
  }
  // the whole tree, indexed; new ids that start expanded are noted
  let indexed : Memo[Int32] = Memo::new(self, fn() {
    let all = nodes()
    parents.clear()
    let fresh : Array[String] = []
    let bs : Array[String] = []
    tree_index(all, parents, bs, "", fresh, known)
    branches.val = bs
    for f in fresh {
      expanded.insert(f)
    }
    fresh.length()
  })
  let rows : Memo[Array[TreeRow]] = Memo::new(self, fn() {
    ignore(indexed.get())
    ignore(exp_ver.get())
    let out : Array[TreeRow] = []
    tree_flatten(nodes(), expanded, 0, "", out)
    out
  })
  let bump = fn() { exp_ver.set(exp_ver.peek() + 1) }
  let set_expanded = fn(nid : String, on : Bool) {
    ignore(self.untrack(fn() { indexed.get() }))
    let has = branches.val.contains(nid)
    if has && expanded.contains(nid) != on {
      if on {
        expanded.insert(nid)
      } else {
        expanded.remove(nid)
      }
      bump()
      match on_toggle {
        Some(f) => f(nid, on)
        None => ()
      }
    }
  }
  let set_selected = fn(nid : String) {
    match selected {
      Some(_) => ()
      None => own_selected.set(Some(nid))
    }
    match on_select {
      Some(f) => f(nid)
      None => ()
    }
  }
  let index_of = fn(nid : String) -> Int32 {
    let all = rows.peek()
    for i in 0..<all.length() {
      if all[i].id == nid {
        return i
      }
    }
    -1
  }
  let list = self.bind_virtual_list_var(
    body_id,
    inner_id,
    fn() { rows.get() },
    fn(r) { (r.id, r.depth) },
    fn(item, _) {
      let r0 = item()
      let rid = self.new_id()
      let kids : Array[Element] = []
      for _ in 0..<r0.depth {
        kids.push(
          column(self.new_id(), [], style={
            ..Style::new(),
            width: Length(indent),
            height: pct(1.0),
            flex_shrink: 0.0,
            border: edges(left=1.0),
            visual: {
              ..VisualStyle::new(),
              border_color: Some(Color::rgba(128, 128, 128, 60)),
            },
          }),
        )
      }
      let toggle_id = self.new_id()
      self.bind_text(toggle_id, fn() {
        let r = item()
        if r.has_children {
          if r.expanded {
            "\u{25BE}"
          } else {
            "\u{25B8}"
          }
        } else {
          ""
        }
      })
      self.on_click(toggle_id, fn() {
        set_expanded(item().id, !item().expanded)
      })
      kids.push(
        label(
          toggle_id,
          if r0.has_children {
            if r0.expanded {
              "\u{25BE}"
            } else {
              "\u{25B8}"
            }
          } else {
            ""
          },
          style={
            ..Style::new(),
            width: Length(16.0),
            flex_shrink: 0.0,
            visual: {
              ..VisualStyle::new(),
              text_align: Some(TextAlignment::Center),
            },
          },
          cursor=cursor_pointer,
          interactive=interact_click,
        ),
      )
      if r0.icon != "" {
        let icon_id = self.new_id()
        self.bind_text(icon_id, fn() { item().icon })
        kids.push(
          label(icon_id, r0.icon, style={
            ..Style::new(),
            flex_shrink: 0.0,
            margin: {
              left: Length(0.0),
              right: Length(6.0),
              top: Length(0.0),
              bottom: Length(0.0),
            },
          }),
        )
      }
      let label_id = self.new_id()
      self.bind_text(label_id, fn() { item().label })
      kids.push(
        label(label_id, r0.label, style={
          ..Style::new(),
          flex_grow: 1.0,
          flex_shrink: 1.0,
          min_width: Length(0.0),
        }),
      )
      let badge_id = self.new_id()
      self.bind_text(badge_id, fn() { item().badge })
      kids.push(
        label(badge_id, r0.badge, style={
          ..Style::new(),
          flex_shrink: 0.0,
          padding: edges(right=8.0, left=8.0),
          visual: {
            ..VisualStyle::new(),
            color: Some(ThemePalette::of(Light).muted),
            font_size: Some(12.0),
          },
        }),
      )
      self.bind_visual_style(badge_id, fn() {
        {
          ..VisualStyle::new(),
          color: Some(self.palette().muted),
          font_size: Some(12.0),
        }
      })
      self.bind_visual_style(rid, fn() {
        let p = self.palette()
        if current_selected() == Some(item().id) {
          {
            ..VisualStyle::new(),
            background_color: Some(with_alpha(p.accent, 80)),
          }
        } else {
          VisualStyle::new()
        }
      })
      self.on_click(rid, fn() {
        set_selected(item().id)
        self.focus(id)
      })
      self.on_double_click(rid, fn() {
        let r = item()
        if r.has_children {
          set_expanded(r.id, !r.expanded)
        }
        match on_activate {
          Some(f) => f(r.id)
          None => ()
        }
      })
      row(
        rid,
        kids,
        style={ ..Style::new(), align_items: @taffy.AlignItems::center(), },
        hover_style=Some({
          ..VisualStyle::new(),
          background_color: Some(Color::rgba(128, 128, 128, 34)),
        }),
      )
    },
    default_height=row_height,
    overscan~,
    viewport~,
  )
  self.bind_visual_style(id, fn() {
    {
      ..VisualStyle::new(),
      border_color: Some(self.palette().border),
      border_radius: 4.0,
    }
  })
  self.bind_focus_style(id, fn() {
    Some({ ..VisualStyle::new(), border_color: Some(self.palette().accent), })
  })
  // keyboard
  let move_to = fn(i : Int32) {
    let all = rows.peek()
    if all.length() > 0 {
      let j = if i < 0 {
        0
      } else if i >= all.length() {
        all.length() - 1
      } else {
        i
      }
      set_selected(all[j].id)
      list.scroll_to_index(j, align=ScrollNearest)
    }
  }
  let current_index = fn() -> Int32 {
    match self.untrack(current_selected) {
      Some(s) => index_of(s)
      None => -1
    }
  }
  let step = fn(delta : Int32) {
    let cur = current_index()
    if cur < 0 {
      move_to(if delta > 0 { 0 } else { rows.peek().length() - 1 })
    } else {
      move_to(cur + delta)
    }
  }
  ignore(self.on_key(id, "ArrowDown", fn() { step(1) }))
  ignore(self.on_key(id, "ArrowUp", fn() { step(-1) }))
  ignore(self.on_key(id, "Home", fn() { move_to(0) }))
  ignore(self.on_key(id, "End", fn() { move_to(rows.peek().length() - 1) }))
  ignore(
    self.on_key(id, "ArrowRight", fn() {
      let cur = current_index()
      if cur >= 0 {
        let r = rows.peek()[cur]
        if r.has_children {
          if r.expanded {
            move_to(cur + 1)
          } else {
            set_expanded(r.id, true)
          }
        }
      }
    }),
  )
  ignore(
    self.on_key(id, "ArrowLeft", fn() {
      let cur = current_index()
      if cur >= 0 {
        let r = rows.peek()[cur]
        if r.has_children && r.expanded {
          set_expanded(r.id, false)
        } else if r.parent != "" {
          let p = index_of(r.parent)
          if p >= 0 {
            move_to(p)
          }
        }
      }
    }),
  )
  ignore(
    self.on_key(id, "Enter", fn() {
      match self.untrack(current_selected) {
        Some(s) =>
          match on_activate {
            Some(f) => f(s)
            None => ()
          }
        None => ()
      }
    }),
  )
  {
    selected_now: fn() { self.untrack(current_selected) },
    select_id: fn(nid) { set_selected(nid) },
    expanded_now: fn(nid) {
      ignore(self.untrack(fn() { indexed.get() }))
      expanded.contains(nid)
    },
    set_expanded,
    expand_all: fn(on) {
      ignore(self.untrack(fn() { indexed.get() }))
      let mut changed = false
      for b in branches.val {
        if expanded.contains(b) != on {
          changed = true
          if on {
            expanded.insert(b)
          } else {
            expanded.remove(b)
          }
          match on_toggle {
            Some(f) => f(b, on)
            None => ()
          }
        }
      }
      if changed {
        bump()
      }
    },
    reveal_id: fn(nid) {
      ignore(self.untrack(fn() { indexed.get() }))
      // expand every ancestor
      let mut p = match parents.get(nid) {
        Some(x) => x
        None => return
      }
      while p != "" {
        set_expanded(p, true)
        p = match parents.get(p) {
          Some(x) => x
          None => ""
        }
      }
      self.flush()
      set_selected(nid)
      let i = index_of(nid)
      if i >= 0 {
        list.scroll_to_index(i, align=ScrollNearest)
      }
    },
    visible_ids: fn() { rows.peek().map(fn(r) { r.id }) },
    list,
  }
}
