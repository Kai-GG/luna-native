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
/// `SetWindowSize(win_id, w, h)` resizes an existing window's content area to
/// `w` x `h` logical pixels; the runner sends it once at startup for the
/// primary window (`win_id` 0) when the app declares a size for it, because
/// the host opens window 0 itself (at 360x240) before any patch arrives.
/// `SetVisualStyle(id, visual, border_width)` (protocol v5) tells the host how
/// to paint a node: the normalized `VisualStyle` and the uniform border width
/// in logical pixels (0 unless a border colour is set). It follows `Create` for
/// any node that is not visually plain and is re-sent, whole, whenever either
/// part changes; it never changes layout.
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
  SetCursor(Int32, String)
  OpenWindow(Int32, String, Int32, Int32)
  CloseWindow(Int32)
  SetTitle(Int32, String)
  SetIcon(Int32, Int32, Int32, Bytes)
  SetMenu(Int32, Array[Menu])
  SetClipboard(String)
  ReadClipboard(Int32)
  OpenFileDialog(Int32, String)
  SaveFileDialog(Int32, String, String)
  MessageDialog(Int32, String, String, Bool)
  SetWindowSize(Int32, Int32, Int32)
  SetVisualStyle(Int32, VisualStyle, Double)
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
  if node.cursor != "" {
    out.push(SetCursor(node.id, node.cursor))
  }
  if !node.style.is_visually_plain() {
    let (v, bw) = node.style.visual_state()
    out.push(SetVisualStyle(node.id, v, bw))
  }
  for i = 0; i < node.children.length(); i = i + 1 {
    mount(node.children[i], node.id, i, out)
  }
}

///|
/// The batch that mounts a whole tree into window `win_id` (`0` = primary).
pub fn initial_window(win_id : Int32, root : Element) -> Array[Patch] {
  let out = []
  mount(root, window_parent(win_id), 0, out)
  out
}

///|
/// The batch that mounts a whole tree into an empty primary window.
pub fn initial(root : Element) -> Array[Patch] {
  initial_window(0, root)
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
  if physical_equal(old, next) {
    // The same element object: nothing below it changed.
    return
  }
  if old.text != next.text {
    out.push(SetText(next.id, next.text))
  }
  if old.checked != next.checked {
    out.push(SetChecked(next.id, next.checked))
  }
  if old.enabled != next.enabled {
    out.push(SetEnabled(next.id, next.enabled))
  }
  if old.cursor != next.cursor {
    out.push(SetCursor(next.id, next.cursor))
  }
  if !physical_equal(old.style, next.style) {
    let (ov, ow) = old.style.visual_state()
    let (nv, nw) = next.style.visual_state()
    if ov != nv || ow != nw {
      out.push(SetVisualStyle(next.id, nv, nw))
    }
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
  // The native backends of Win32 and AppKit create children by appending
  // (`index` must equal the parent's current child count), so a new child
  // may only be created before nothing that stays mounted. When a new child
  // sits in front of a kept one (an insertion in the middle of a keyed list),
  // the kept children from that position on are remounted as well.
  let mut tail_from = if reordered { 0 } else { next.children.length() }
  if !reordered {
    let mut first_new = -1
    for i = 0; i < next.children.length(); i = i + 1 {
      let c = next.children[i]
      let kept = match old_by_id.get(c.id) {
        Some(o) => same_node(o, c)
        None => false
      }
      if !kept {
        if first_new < 0 {
          first_new = i
        }
      } else if first_new >= 0 {
        tail_from = first_new
        break
      }
    }
  }
  for c in old.children {
    if !next_ids.contains(c.id) {
      removes.push(Remove(c.id))
    }
  }
  for i = 0; i < next.children.length(); i = i + 1 {
    let c = next.children[i]
    match old_by_id.get(c.id) {
      Some(o) if same_node(o, c) && i < tail_from =>
        diff_node(o, c, removes, out)
      Some(_) => {
        removes.push(Remove(c.id))
        mount(c, next.id, i, out)
      }
      None => mount(c, next.id, i, out)
    }
  }
}

///|
/// The batch that turns the mounted tree `old` into `next` in window `win_id`.
pub fn update_window(
  win_id : Int32,
  old : Element,
  next : Element,
) -> Array[Patch] {
  let removes = []
  let out = []
  if same_node(old, next) {
    diff_node(old, next, removes, out)
  } else {
    removes.push(Remove(old.id))
    mount(next, window_parent(win_id), 0, out)
  }
  removes.append(out)
  removes
}

///|
/// The batch that turns the mounted tree `old` into `next`. Elements are
/// matched by ID and kind. A changed text becomes `SetText`; new elements are
/// created, vanished ones removed, and a node whose kind changed, or whose
/// siblings were reordered, is removed and mounted again. All removals come
/// first, so an ID that moves to another parent is never mounted twice.
pub fn update(old : Element, next : Element) -> Array[Patch] {
  update_window(0, old, next)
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
