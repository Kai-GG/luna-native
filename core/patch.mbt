///|
/// One instruction of the batch protocol. `Create(id, parent, index, kind,
/// text)` mounts a node (parent 0 is the window; parents are created before
/// their children), `SetText(id, text)` changes the text of a label, button,
/// input, checkbox, toggle or textarea, `Remove(id)` unmounts a node with its
/// whole subtree. `SetChecked` and `SetEnabled` set a control's state.
/// `Focus(id)`, `SetSelection(id, start, end)` (UTF-16 offsets into the text
/// of an input or textarea) and `ScrollTo(id, x, y)` (logical pixels of a
/// `scroll` container) are commands, not state: they come from
/// `Runtime::focus`/`select`/`scroll_to` and the Tab traversal.
#derive(Eq, Debug)
pub(all) enum Patch {
  Create(Int32, Int32, Int32, String, String)
  SetText(Int32, String)
  Remove(Int32)
  SetChecked(Int32, Bool)
  SetEnabled(Int32, Bool)
  Focus(Int32)
  SetSelection(Int32, Int32, Int32)
  ScrollTo(Int32, Int32, Int32)
}

///|
/// Construct a complete subtree in parent-before-child order.
fn mount(
  node : Element,
  parent : Int32,
  index : Int32,
  out : Array[Patch],
) -> Unit {
  out.push(Create(node.id, parent, index, node.kind, node.text))
  // State that is not part of Create follows it, before the children.
  if node.checked {
    out.push(SetChecked(node.id, true))
  }
  if !node.enabled {
    out.push(SetEnabled(node.id, false))
  }
  for i = 0; i < node.children.length(); i = i + 1 {
    mount(node.children[i], node.id, i, out)
  }
}

///|
/// The batch that mounts a whole tree into an empty window.
pub fn initial(root : Element) -> Array[Patch] {
  let out = []
  mount(root, 0, 0, out)
  out
}

///|
fn same_node(a : Element, b : Element) -> Bool {
  a.id == b.id && a.kind == b.kind
}

///|
fn diff_node(
  old : Element,
  next : Element,
  removes : Array[Patch],
  out : Array[Patch],
) -> Unit {
  if old.text != next.text {
    out.push(SetText(next.id, next.text))
  }
  if old.checked != next.checked {
    out.push(SetChecked(next.id, next.checked))
  }
  if old.enabled != next.enabled {
    out.push(SetEnabled(next.id, next.enabled))
  }
  let old_by_id : @hashmap.HashMap[Int32, Element] = @hashmap.HashMap([])
  for c in old.children {
    old_by_id[c.id] = c
  }
  let next_ids : @hashset.HashSet[Int32] = @hashset.HashSet([])
  for c in next.children {
    next_ids.insert(c.id)
  }
  // Children kept in place keep their relative order, or the parent's
  // children are remounted: protocol v1 has no move instruction.
  let kept_old : Array[Int32] = []
  for c in old.children {
    match next.children.search_by(fn(n) { same_node(n, c) }) {
      Some(_) => kept_old.push(c.id)
      None => ()
    }
  }
  let kept_next : Array[Int32] = []
  for c in next.children {
    match old_by_id.get(c.id) {
      Some(o) if same_node(o, c) => kept_next.push(c.id)
      _ => ()
    }
  }
  let reordered = kept_old != kept_next
  for c in old.children {
    if !next_ids.contains(c.id) {
      removes.push(Remove(c.id))
    }
  }
  for i = 0; i < next.children.length(); i = i + 1 {
    let c = next.children[i]
    match old_by_id.get(c.id) {
      Some(o) if same_node(o, c) && !reordered => diff_node(o, c, removes, out)
      Some(_) => {
        removes.push(Remove(c.id))
        mount(c, next.id, i, out)
      }
      None => mount(c, next.id, i, out)
    }
  }
}

///|
/// The batch that turns the mounted tree `old` into `next`. Elements are
/// matched by ID and kind. A changed text becomes `SetText`; new elements are
/// created, vanished ones removed, and a node whose kind changed, or whose
/// siblings were reordered, is removed and mounted again. All removals come
/// first, so an ID that moves to another parent is never mounted twice.
pub fn update(old : Element, next : Element) -> Array[Patch] {
  let removes = []
  let out = []
  if same_node(old, next) {
    diff_node(old, next, removes, out)
  } else {
    removes.push(Remove(old.id))
    mount(next, 0, 0, out)
  }
  removes.append(out)
  removes
}

///|
/// True if applying the batch changes the set or order of mounted nodes, so
/// frames must be recomputed.
pub fn changes_structure(patches : Array[Patch]) -> Bool {
  patches.any(fn(p) {
    match p {
      Create(_, _, _, _, _) | Remove(_) => true
      _ => false
    }
  })
}
