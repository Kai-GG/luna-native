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
/// `SetVisualStyle(id, visual, box)` (protocol v5, `box` since v7) tells the
/// host how to paint a node: the normalized `VisualStyle` and the `VisualBox`
/// (per-side border widths, leaf text padding and clip intent, in logical
/// pixels). It follows `Create` for any node that is not visually plain and is
/// re-sent, whole, whenever either part changes; it never changes layout.
///
/// Protocol v6 adds `Move(id, parent, index)`, which moves a mounted node to
/// position `index` among the children of `parent` (its current parent: nodes
/// never change parent, they are removed and created instead) without
/// recreating it, so a keyed reorder keeps every native widget with its
/// focus, caret and scroll position; and the state of the new widgets:
/// `SetImage`/`SetImageFit` (`image`), `SetOptions`/`SetSelected` (`select`),
/// `SetProgress` (`progress`), `SetRange`/`SetValue` (`slider`) and
/// `SetContextMenu` (any node). `Create` may now insert at any `index` up to
/// the parent's child count on every host.
///
/// Protocol v8 adds `SetInteractive(id, flags)` (the `interact_*` pointer
/// events a container, label or image wants reported; `0` = none, so a host
/// tracks nothing for plain nodes), `SetPlaceholder(id, text)` and
/// `SetPassword(id, on)` (`input`), and the command `OpenExternal(target)`
/// (open an `http(s)`/`mailto`/`file` URL or a local path with the system's
/// default handler).
///
/// Protocol v9 adds the system tray and notifications: `SetTray(spec)` shows
/// the tray icon (or updates it: title, tooltip, icon and menu are replaced
/// as a whole), `RemoveTray` removes it, and the command `Notify(title,
/// body)` shows a native desktop notification. A host without a tray or
/// notification service (a bare CI session, an unbundled macOS binary) accepts
/// both and shows nothing: neither is ever an error the app must handle.
///
/// Protocol v10 adds `SetFocusable(id, on)` (a container, label or image takes
/// keyboard focus: by click and by `Focus`; the host reports it with the usual
/// `FocusChanged`), the command `Blur` (no node keeps keyboard focus), the
/// one-shot timer `SetTimer(tag, delay_ms)` (reported as `TimerFired(tag)`), and
/// the window commands `FocusWindow(win)` (raise and activate),
/// `SetWindowConstraints(win, min_w, min_h, max_w, max_h)` (content size
/// limits in logical pixels, `0` = no limit), `SetWindowPosition(win, x, y)`
/// (top-left corner in logical screen pixels), `CenterWindow(win)` and
/// `SetAlwaysOnTop(win, on)`.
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
  SetVisualStyle(Int32, VisualStyle, VisualBox)
  Move(Int32, Int32, Int32)
  SetImage(Int32, ImageSource)
  SetImageFit(Int32, ImageFit)
  SetOptions(Int32, Array[String])
  SetSelected(Int32, Int32)
  SetProgress(Int32, Double, Bool)
  SetRange(Int32, Double, Double, Double)
  SetValue(Int32, Double)
  SetContextMenu(Int32, Array[MenuItem])
  SetInteractive(Int32, Int32)
  SetPlaceholder(Int32, String)
  SetPassword(Int32, Bool)
  OpenExternal(String)
  SetTray(TraySpec)
  RemoveTray
  Notify(String, String)
  SetFocusable(Int32, Bool)
  Blur
  SetTimer(Int32, Int32)
  FocusWindow(Int32)
  SetWindowConstraints(Int32, Int32, Int32, Int32, Int32)
  SetWindowPosition(Int32, Int32, Int32)
  CenterWindow(Int32)
  SetAlwaysOnTop(Int32, Bool)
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
  if !node.style.is_visually_plain(node.kind) {
    let (v, vb) = node.style.visual_state(node.kind)
    out.push(SetVisualStyle(node.id, v, vb))
  }
  if !physical_equal(node.ext, default_ext) {
    mount_ext(node, out)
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
    let (ov, ob) = old.style.visual_state(old.kind)
    let (nv, nb) = next.style.visual_state(next.kind)
    if ov != nv || ob != nb {
      out.push(SetVisualStyle(next.id, nv, nb))
    }
  }
  diff_ext(next.id, next.kind, old.ext, next.ext, out)
  diff_children(old, next, removes, out)
}

///|
/// The longest increasing subsequence of `seq` (strictly increasing values):
/// which of the kept children can stay where they are.
fn lis_flags(seq : Array[Int32]) -> Array[Bool] {
  let n = seq.length()
  let keep : Array[Bool] = Array::make(n, false)
  if n == 0 {
    return keep
  }
  // tails[k] = index into seq of the smallest tail of an increasing
  // subsequence of length k + 1; prev links rebuild the winner.
  let tails : Array[Int32] = []
  let prev : Array[Int32] = Array::make(n, -1)
  for i = 0; i < n; i = i + 1 {
    let mut lo = 0
    let mut hi = tails.length()
    while lo < hi {
      let mid = (lo + hi) / 2
      if seq[tails[mid]] < seq[i] {
        lo = mid + 1
      } else {
        hi = mid
      }
    }
    if lo > 0 {
      prev[i] = tails[lo - 1]
    }
    if lo == tails.length() {
      tails.push(i)
    } else {
      tails[lo] = i
    }
  }
  let mut k = tails[tails.length() - 1]
  while k >= 0 {
    keep[k] = true
    k = prev[k]
  }
  keep
}

///|
/// Reconcile the child lists of two versions of one mounted container.
/// Children are matched by ID and kind: those that vanished are removed (into
/// `removes`, which runs first so an ID may move between parents), the new
/// ones are created at their final index, and kept ones that changed order
/// are moved (`Move`), only as many as needed: the longest run of kept
/// children that is already in order stays untouched.
fn diff_children(
  old : Element,
  next : Element,
  removes : Array[Patch],
  out : Array[Patch],
) -> Unit {
  let old_by_id : @hashmap.HashMap[Int32, Element] = @hashmap.HashMap([])
  for c in old.children {
    old_by_id[c.id] = c
  }
  let kept_pos : @hashmap.HashMap[Int32, Int32] = @hashmap.HashMap([])
  let next_by_id : @hashmap.HashMap[Int32, Element] = @hashmap.HashMap([])
  for c in next.children {
    next_by_id[c.id] = c
  }
  // Position among the surviving old children of each kept child.
  let mut survivors = 0
  for c in old.children {
    let kept = match next_by_id.get(c.id) {
      Some(n) => same_node(c, n)
      None => false
    }
    if kept {
      kept_pos[c.id] = survivors
      survivors = survivors + 1
    } else {
      removes.push(Remove(c.id))
    }
  }
  // The kept children in their new order, as old positions.
  let seq : Array[Int32] = []
  let seq_ids : Array[Int32] = []
  for c in next.children {
    match kept_pos.get(c.id) {
      Some(p) => {
        seq.push(p)
        seq_ids.push(c.id)
      }
      None => ()
    }
  }
  let stay_flags = lis_flags(seq)
  let stays : @hashset.HashSet[Int32] = @hashset.HashSet([])
  for i = 0; i < seq_ids.length(); i = i + 1 {
    if stay_flags[i] {
      stays.insert(seq_ids[i])
    }
  }
  // The host's child list as it is after the removals; Create and Move keep
  // it in step so every index is the final position at the time it applies.
  let cur : Array[Int32] = []
  for c in old.children {
    if kept_pos.contains(c.id) {
      cur.push(c.id)
    }
  }
  for i = 0; i < next.children.length(); i = i + 1 {
    let c = next.children[i]
    match kept_pos.get(c.id) {
      Some(_) => {
        match old_by_id.get(c.id) {
          Some(o) => diff_node(o, c, removes, out)
          None => ()
        }
        if !stays.contains(c.id) {
          // Immediately after the child that precedes it in `next`.
          match cur.search(c.id) {
            Some(at) => ignore(cur.remove(at))
            None => ()
          }
          let index = if i == 0 {
            0
          } else {
            match cur.search(next.children[i - 1].id) {
              Some(p) => p + 1
              None => cur.length()
            }
          }
          cur.insert(index, c.id)
          out.push(Move(c.id, next.id, index))
        }
      }
      None => {
        let index = if i == 0 {
          0
        } else {
          match cur.search(next.children[i - 1].id) {
            Some(p) => p + 1
            None => cur.length()
          }
        }
        cur.insert(index, c.id)
        mount(c, next.id, index, out)
      }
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
/// created, vanished ones removed, reordered siblings moved in place
/// (`Move`), and a node whose kind changed is removed and mounted again. All
/// removals come first, so an ID that moves to another parent is never
/// mounted twice.
pub fn update(old : Element, next : Element) -> Array[Patch] {
  update_window(0, old, next)
}

///|
/// True if applying the batch changes the set or order of mounted nodes, so
/// frames must be recomputed.
pub fn changes_structure(patches : Array[Patch]) -> Bool {
  patches.any(fn(p) {
    match p {
      Create(_, _, _, _, _) | Remove(_) | Move(_, _, _) => true
      _ => false
    }
  })
}
