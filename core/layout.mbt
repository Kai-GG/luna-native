///|
/// A placed node, in integer logical pixels. `x`, `y` are relative to the
/// window content origin, except for descendants of a `scroll` container:
/// those are relative to that container's content origin (its scrolled
/// surface), and the container's own frame is relative to its parent's space.
/// `content_width` and `content_height` equal `width` and `height` except for
/// a `scroll` container, where they are the extent of the scrolled content.
#derive(Eq, Debug)
pub(all) struct Frame {
  id : Int32
  x : Int32
  y : Int32
  width : Int32
  height : Int32
  content_width : Int32
  content_height : Int32
}

///|
/// A frame whose content extent equals its size.
pub fn Frame::new(
  id : Int32,
  x : Int32,
  y : Int32,
  width : Int32,
  height : Int32,
) -> Frame {
  { id, x, y, width, height, content_width: width, content_height: height, }
}

///|
fn non_negative(v : Int32) -> Int32 {
  if v < 0 {
    0
  } else {
    v
  }
}

///|
priv struct LeafMeta {
  mut kind : String
  mut text : String
  mut font : FontSpec
  /// An image's natural size (`0, 0` for everything else).
  mut iw : Int32
  mut ih : Int32
}

///|
priv struct LayoutNodeEntry {
  taffy_id : @taffy.NodeId
  mut kind : String
  mut text : String
  mut font : FontSpec
  mut iw : Int32
  mut ih : Int32
  mut style : Style
  mut in_scroll : Bool
  mut root_vp : (Int32, Int32)?
  mut child_ids : Array[Int32]
  mut gen : Int32
}

///|
/// Persistent Taffy layout tree kept by `Placer` across commits/resizes so
/// unchanged subtrees hit Taffy's built-in layout cache without re-running
/// flexbox/grid sizing.
priv struct TaffySession {
  tree : @taffy.TaffyTree
  entries : @hashmap.HashMap[Int32, LayoutNodeEntry]
  leaf_meta : Array[LeafMeta]
  mut gen : Int32
  /// Taffy IDs of the mounted tree in preorder, as of the last full sync or
  /// the last targeted structure change; lets `compute_cached` skip the walk
  /// over the element tree that `compute` does.
  mut preorder : Array[@taffy.NodeId]
  mut preorder_valid : Bool
  /// Element nodes visited by `sync_node` (diagnostics and tests: a targeted
  /// binding update must not move this).
  mut synced_nodes : Int32
  /// Taffy layout passes run (a visual-only update must not move this).
  mut layout_runs : Int32
}

///|
fn TaffySession::new() -> TaffySession {
  {
    tree: @taffy.TaffyTree::new(),
    entries: @hashmap.HashMap([]),
    leaf_meta: [],
    gen: 0,
    preorder: [],
    preorder_valid: false,
    synced_nodes: 0,
    layout_runs: 0,
  }
}

///|
fn TaffySession::invalidate_all(self : TaffySession) -> Unit {
  self.tree.clear()
  self.entries.clear()
  self.leaf_meta.clear()
  self.gen = 0
  self.preorder = []
  self.preorder_valid = false
}

///|
fn TaffySession::set_meta(
  self : TaffySession,
  nid : @taffy.NodeId,
  kind : String,
  text : String,
  font : FontSpec,
  iw~ : Int32 = 0,
  ih~ : Int32 = 0,
) -> Unit {
  while self.leaf_meta.length() <= nid.id {
    self.leaf_meta.push({ kind: "", text: "", font: default_font, iw: 0, ih: 0, })
  }
  self.leaf_meta[nid.id].kind = kind
  self.leaf_meta[nid.id].text = text
  self.leaf_meta[nid.id].font = font
  self.leaf_meta[nid.id].iw = iw
  self.leaf_meta[nid.id].ih = ih
}

///|
/// The Taffy style of a node. An image without an explicit aspect ratio gets
/// its natural one, so a given width (or height) determines the other side.
fn node_taffy_style(
  style : Style,
  kind : String,
  in_scroll : Bool,
  root_vp : (Int32, Int32)?,
  iw : Int32,
  ih : Int32,
) -> @taffy.Style {
  let ts = style.to_taffy(kind, in_scroll, root_vp)
  if kind == kind_image && style.aspect_ratio is None && iw > 0 && ih > 0 {
    { ..ts, aspect_ratio: Some(iw.to_double() / ih.to_double()), }
  } else {
    ts
  }
}

///|
fn same_id_array(a : Array[Int32], b : Array[Int32]) -> Bool {
  if a.length() != b.length() {
    return false
  }
  for i = 0; i < a.length(); i = i + 1 {
    if a[i] != b[i] {
      return false
    }
  }
  true
}

///|
let empty_i32_ids : Array[Int32] = []

///|
let empty_taffy_nids : Array[@taffy.NodeId] = []

///|
fn TaffySession::sync_node(
  self : TaffySession,
  node : Element,
  in_scroll : Bool,
  root_vp : (Int32, Int32)?,
  preorder_nids : Array[@taffy.NodeId],
) -> @taffy.NodeId {
  self.synced_nodes = self.synced_nodes + 1
  let slot = preorder_nids.length()
  preorder_nids.push(@taffy.NodeId::new(0))
  let n_children = node.children.length()
  let child_nids : Array[@taffy.NodeId] = if n_children == 0 {
    empty_taffy_nids
  } else {
    Array(capacity=n_children)
  }
  let child_eids : Array[Int32] = if n_children == 0 {
    empty_i32_ids
  } else {
    Array(capacity=n_children)
  }
  if n_children > 0 {
    let child_in_scroll = node.kind == kind_scroll && node.style.display == Flex
    for child in node.children {
      child_nids.push(
        self.sync_node(child, child_in_scroll, None, preorder_nids),
      )
      child_eids.push(child.id)
    }
  }
  let nid = match self.entries.get(node.id) {
    Some(entry) => {
      entry.gen = self.gen
      let nid = entry.taffy_id
      let kind_changed = entry.kind != node.kind
      let text = measure_text_of(node)
      let text_changed = entry.text != text
      let (iw, ih) = intrinsic_of(node)
      let intrinsic_changed = entry.iw != iw || entry.ih != ih
      let font = FontSpec::of(node.style.visual)
      let font_changed = entry.font != font
      let layout_same = Style::layout_eq(entry.style, node.style)
      if kind_changed ||
        intrinsic_changed ||
        entry.in_scroll != in_scroll ||
        entry.root_vp != root_vp ||
        !layout_same {
        entry.kind = node.kind
        entry.in_scroll = in_scroll
        entry.root_vp = root_vp
        entry.iw = iw
        entry.ih = ih
        let ts = node_taffy_style(node.style, node.kind, in_scroll, root_vp, iw, ih)
        self.tree.set_style(nid, ts)
      }
      // A visual-only change updates what we remember but never reaches Taffy.
      entry.style = node.style
      if kind_changed || text_changed || font_changed || intrinsic_changed {
        entry.text = text
        entry.font = font
        self.set_meta(nid, node.kind, text, font, iw~, ih~)
        if !is_container(node.kind) {
          self.tree.mark_dirty(nid)
        }
      }
      if !(n_children == 0 && entry.child_ids.length() == 0) &&
        !same_id_array(entry.child_ids, child_eids) {
        entry.child_ids = child_eids
        self.tree.set_children(nid, child_nids)
      }
      nid
    }
    None => {
      let (iw, ih) = intrinsic_of(node)
      let ts = node_taffy_style(node.style, node.kind, in_scroll, root_vp, iw, ih)
      let nid = if n_children > 0 {
        self.tree.new_with_children(ts, child_nids)
      } else {
        self.tree.new_leaf(ts)
      }
      let font = FontSpec::of(node.style.visual)
      let text = measure_text_of(node)
      self.set_meta(nid, node.kind, text, font, iw~, ih~)
      self.entries[node.id] = {
        taffy_id: nid,
        kind: node.kind,
        text,
        font,
        iw,
        ih,
        style: node.style,
        in_scroll,
        root_vp,
        child_ids: child_eids,
        gen: self.gen,
      }
      nid
    }
  }
  preorder_nids[slot] = nid
  nid
}

///|
fn measure_leaf(
  meta : LeafMeta,
  known : @taffy.Size[Double?],
  avail : @taffy.Size[@taffy.AvailableSpace],
  m : (String, String, Int32, FontSpec) -> (Int32, Int32),
) -> @taffy.Size[Double] {
  if is_container(meta.kind) {
    return {
      width: known.width.unwrap_or(0.0),
      height: known.height.unwrap_or(0.0),
    }
  }
  match (known.width, known.height) {
    (Some(kw), Some(kh)) => return { width: kw, height: kh, }
    _ => ()
  }
  if meta.kind == kind_image {
    // The natural size, or the other side in proportion to a given one.
    let iw = meta.iw.to_double()
    let ih = meta.ih.to_double()
    return match (known.width, known.height) {
      (Some(kw), None) =>
        { width: kw, height: if iw > 0.0 { kw * ih / iw } else { 0.0 }, }
      (None, Some(kh)) =>
        { width: if ih > 0.0 { kh * iw / ih } else { 0.0 }, height: kh, }
      _ => { width: iw, height: ih, }
    }
  }
  let text = if meta.kind == kind_input ||
    meta.kind == kind_textarea ||
    meta.kind == kind_progress ||
    meta.kind == kind_slider {
    ""
  } else {
    meta.text
  }
  match avail.width {
    MinContent => {
      let (mw, mh) = m(meta.kind, text, 0, meta.font)
      let w = match known.width {
        Some(kw) => kw
        None =>
          if meta.kind == kind_label || meta.kind == kind_input {
            0.0
          } else {
            mw.to_double()
          }
      }
      { width: w, height: known.height.unwrap_or(mh.to_double()), }
    }
    MaxContent => {
      let (mw, mh) = m(meta.kind, text, 0, meta.font)
      {
        width: known.width.unwrap_or(mw.to_double()),
        height: known.height.unwrap_or(mh.to_double()),
      }
    }
    Definite(av_w) => {
      let max_w : Int32 = if av_w <= 0.0 { 1 } else { av_w.to_int() }
      let (mw, mh) = m(meta.kind, text, max_w, meta.font)
      {
        width: known.width.unwrap_or(mw.to_double()),
        height: known.height.unwrap_or(mh.to_double()),
      }
    }
  }
}

///|
fn collect_frames(
  tree : @taffy.TaffyTree,
  preorder_nids : Array[@taffy.NodeId],
  cursor : Ref[Int32],
  node : Element,
  parent_x : Int32,
  parent_y : Int32,
  abs_cb_x : Int32,
  abs_cb_y : Int32,
  fixed_cb_x : Int32,
  fixed_cb_y : Int32,
  out : Array[Frame],
) -> Unit {
  let nid = preorder_nids[cursor.val]
  cursor.val = cursor.val + 1
  let l = tree.layout(nid)
  let tstyle = tree.style(nid)
  let (ox, oy) = match tstyle.position {
    Absolute => (abs_cb_x, abs_cb_y)
    Fixed => (fixed_cb_x, fixed_cb_y)
    Static | Relative | Sticky => (parent_x, parent_y)
  }
  let x = ox + l.location.x.to_int()
  let y = oy + l.location.y.to_int()
  let w = non_negative(l.size.width.to_int())
  let h = non_negative(l.size.height.to_int())
  let is_scroll = node.kind == kind_scroll
  let (cw, ch) = if is_scroll {
    let cs = l.content_size()
    let cwi = cs.width.to_int()
    let chi = cs.height.to_int()
    (if cwi > w { cwi } else { w }, if chi > h { chi } else { h })
  } else {
    (w, h)
  }
  out.push({
    id: node.id,
    x,
    y,
    width: w,
    height: h,
    content_width: cw,
    content_height: ch,
  })
  // Children of a scroll container live in the container's own surface (0, 0).
  let child_px = if is_scroll { 0 } else { x }
  let child_py = if is_scroll { 0 } else { y }
  let claims = tstyle.is_containing_block()
  let next_abs_x = if claims.absolute {
    child_px
  } else if is_scroll {
    abs_cb_x - x
  } else {
    abs_cb_x
  }
  let next_abs_y = if claims.absolute {
    child_py
  } else if is_scroll {
    abs_cb_y - y
  } else {
    abs_cb_y
  }
  let next_fixed_x = if claims.fixed {
    child_px
  } else if is_scroll {
    fixed_cb_x - x
  } else {
    fixed_cb_x
  }
  let next_fixed_y = if claims.fixed {
    child_py
  } else if is_scroll {
    fixed_cb_y - y
  } else {
    fixed_cb_y
  }
  for child in node.children {
    collect_frames(
      tree, preorder_nids, cursor, child, child_px, child_py, next_abs_x, next_abs_y,
      next_fixed_x, next_fixed_y, out,
    )
  }
}

///|
fn TaffySession::compute(
  self : TaffySession,
  root : Element,
  width : Int32,
  height : Int32,
  measure : (String, String, Int32, FontSpec) -> (Int32, Int32),
) -> Array[Frame] {
  let w = non_negative(width)
  let h = non_negative(height)
  self.gen = self.gen + 1
  let preorder_nids : Array[@taffy.NodeId] = Array(
    capacity=if self.entries.length() > 0 { self.entries.length() } else { 16 },
  )
  let root_nid = self.sync_node(root, false, Some((w, h)), preorder_nids)
  let visited = preorder_nids.length()
  self.preorder = preorder_nids
  self.preorder_valid = true
  if visited != self.entries.length() {
    let stale : Array[(Int32, @taffy.NodeId)] = []
    for eid, entry in self.entries {
      if entry.gen != self.gen {
        stale.push((eid, entry.taffy_id))
      }
    }
    for pair in stale {
      let (eid, nid) = pair
      self.tree.remove(nid)
      self.entries.remove(eid)
    }
  }
  self.layout_frames(root, root_nid, w, h, visited, measure)
}

///|
fn TaffySession::layout_frames(
  self : TaffySession,
  root : Element,
  root_nid : @taffy.NodeId,
  w : Int32,
  h : Int32,
  visited : Int32,
  measure : (String, String, Int32, FontSpec) -> (Int32, Int32),
) -> Array[Frame] {
  self.layout_runs = self.layout_runs + 1
  let avail : @taffy.Size[@taffy.AvailableSpace] = {
    width: Definite(w.to_double()),
    height: Definite(h.to_double()),
  }
  self.tree.compute_layout_with_measure(root_nid, avail, fn(
    known,
    av,
    nid,
    _style,
  ) {
    measure_leaf(self.leaf_meta[nid.id], known, av, measure)
  })
  let out : Array[Frame] = Array(capacity=visited)
  let cursor : Ref[Int32] = { val: 0, }
  collect_frames(self.tree, self.preorder, cursor, root, 0, 0, 0, 0, 0, 0, out)
  out
}

///|
fn fill_preorder(
  session : TaffySession,
  node : Element,
  out : Array[@taffy.NodeId],
) -> Bool {
  match session.entries.get(node.id) {
    Some(e) => out.push(e.taffy_id)
    None => return false
  }
  for c in node.children {
    if !fill_preorder(session, c, out) {
      return false
    }
  }
  true
}

///|
/// The layout of a tree whose Taffy nodes were already updated in place
/// (`set_node_text`, `set_node_style`, `sync_children`) to match `root`: no
/// walk over the element tree to diff it, only Taffy's own dirty-path
/// relayout. Falls back to `compute` when the session does not know the tree.
fn TaffySession::compute_cached(
  self : TaffySession,
  root : Element,
  width : Int32,
  height : Int32,
  measure : (String, String, Int32, FontSpec) -> (Int32, Int32),
) -> Array[Frame] {
  if !self.preorder_valid {
    let order : Array[@taffy.NodeId] = Array(
      capacity=if self.entries.length() > 0 {
        self.entries.length()
      } else {
        16
      },
    )
    if self.entries.length() == 0 || !fill_preorder(self, root, order) {
      return self.compute(root, width, height, measure)
    }
    self.preorder = order
    self.preorder_valid = true
  }
  let w = non_negative(width)
  let h = non_negative(height)
  self.layout_frames(
    root,
    self.preorder[0],
    w,
    h,
    self.preorder.length(),
    measure,
  )
}

///|
/// Update the text of one node in place. Returns whether the node's size may
/// have changed (so a relayout is needed): a label, button, checkbox or toggle
/// is measured by its text, an input or textarea is not.
fn TaffySession::set_node_text(
  self : TaffySession,
  id : Int32,
  text : String,
) -> Bool {
  match self.entries.get(id) {
    None => true
    Some(e) =>
      if e.text == text {
        false
      } else {
        e.text = text
        self.set_meta(e.taffy_id, e.kind, text, e.font, iw=e.iw, ih=e.ih)
        if is_container(e.kind) ||
          e.kind == kind_input ||
          e.kind == kind_textarea {
          false
        } else {
          self.tree.mark_dirty(e.taffy_id)
          true
        }
      }
  }
}

///|
/// Update the style of one node in place; `true` if Taffy has to relayout.
/// A change that is only visual (colours, radius, opacity, alignment) is
/// remembered but neither marks the node dirty nor reaches Taffy; a font
/// change re-measures the node's text.
fn TaffySession::set_node_style(
  self : TaffySession,
  id : Int32,
  style : Style,
) -> Bool {
  match self.entries.get(id) {
    None => true
    Some(e) => {
      if physical_equal(e.style, style) {
        return false
      }
      let layout_same = Style::layout_eq(e.style, style)
      let font = FontSpec::of(style.visual)
      let font_changed = e.font != font
      e.style = style
      let mut relayout = false
      if !layout_same {
        self.tree.set_style(
          e.taffy_id,
          node_taffy_style(style, e.kind, e.in_scroll, e.root_vp, e.iw, e.ih),
        )
        relayout = true
      }
      if font_changed {
        e.font = font
        self.set_meta(e.taffy_id, e.kind, e.text, font, iw=e.iw, ih=e.ih)
        if !is_container(e.kind) {
          self.tree.mark_dirty(e.taffy_id)
          relayout = true
        }
      }
      relayout
    }
  }
}

///|
/// Update the natural size of an image in place; `true` if it changed (and
/// Taffy has to relayout).
fn TaffySession::set_node_intrinsic(
  self : TaffySession,
  id : Int32,
  iw : Int32,
  ih : Int32,
) -> Bool {
  match self.entries.get(id) {
    None => true
    Some(e) =>
      if e.iw == iw && e.ih == ih {
        false
      } else {
        e.iw = iw
        e.ih = ih
        self.set_meta(e.taffy_id, e.kind, e.text, e.font, iw~, ih~)
        self.tree.set_style(
          e.taffy_id,
          node_taffy_style(e.style, e.kind, e.in_scroll, e.root_vp, iw, ih),
        )
        self.tree.mark_dirty(e.taffy_id)
        true
      }
  }
}

///|
fn TaffySession::remove_subtree(self : TaffySession, node : Element) -> Unit {
  for c in node.children {
    self.remove_subtree(c)
  }
  match self.entries.get(node.id) {
    Some(e) => {
      self.tree.remove(e.taffy_id)
      self.entries.remove(node.id)
    }
    None => ()
  }
}

///|
fn contains_physical(
  ids : @hashmap.HashMap[Int32, Element],
  e : Element,
) -> Bool {
  match ids.get(e.id) {
    Some(o) => physical_equal(o, e)
    None => false
  }
}

///|
/// Re-sync the children of one mounted container: old children that are not
/// kept (the same element object) lose their Taffy nodes, new ones are synced
/// as subtrees, kept ones are not visited at all, and the container's child
/// list is replaced if it differs.
fn TaffySession::sync_children(
  self : TaffySession,
  parent : Element,
  new_kids : Array[Element],
) -> Unit {
  let new_by_id : @hashmap.HashMap[Int32, Element] = @hashmap.HashMap([])
  for c in new_kids {
    new_by_id[c.id] = c
  }
  let old_by_id : @hashmap.HashMap[Int32, Element] = @hashmap.HashMap([])
  for c in parent.children {
    old_by_id[c.id] = c
    if !contains_physical(new_by_id, c) {
      self.remove_subtree(c)
    }
  }
  let in_scroll = parent.kind == kind_scroll && parent.style.display == Flex
  let scratch : Array[@taffy.NodeId] = []
  let nids : Array[@taffy.NodeId] = Array(capacity=new_kids.length())
  let eids : Array[Int32] = Array(capacity=new_kids.length())
  for c in new_kids {
    let nid = if contains_physical(old_by_id, c) {
      match self.entries.get(c.id) {
        Some(e) => e.taffy_id
        None => self.sync_node(c, in_scroll, None, scratch)
      }
    } else {
      self.sync_node(c, in_scroll, None, scratch)
    }
    nids.push(nid)
    eids.push(c.id)
  }
  match self.entries.get(parent.id) {
    Some(pe) =>
      if !same_id_array(pe.child_ids, eids) {
        pe.child_ids = eids
        self.tree.set_children(pe.taffy_id, nids)
      }
    None => ()
  }
  self.preorder_valid = false
}

///|
/// Place `root` in a `width` x `height` viewport (negative sizes count as 0),
/// measuring text with the fallback metrics. See `layout_with`.
pub fn layout(root : Element, width : Int32, height : Int32) -> Array[Frame] {
  layout_styled(root, width, height, fn(kind, text, max_width, font) {
    estimate_metrics_styled(kind, text, max_width, font)
  })
}

///|
/// Place `root` in a `width` x `height` viewport using the pure MoonBit `taffy`
/// layout engine (Block, Flexbox, CSS Grid, out-of-flow positioning), asking
/// `measure` how big each leaf control wants to be. The root fills the
/// viewport.
///
/// `row` defaults to `FlexDirection::Row`, `column` and `scroll` default to
/// `FlexDirection::Column`, and `grid` / `block` set `Display::Grid` /
/// `Display::Block`. `scroll` containers lay children out without shrinking
/// them and report total scrollable extent in `Frame.content_width` /
/// `Frame.content_height`. Frames come out parents first, in tree order.
pub fn layout_with(
  root : Element,
  width : Int32,
  height : Int32,
  measure : (String, String, Int32) -> (Int32, Int32),
) -> Array[Frame] {
  layout_styled(root, width, height, fn(kind, text, max_width, _font) {
    measure(kind, text, max_width)
  })
}

///|
/// `layout_with` for measurers that know about fonts: `measure` also receives
/// the node's `FontSpec` (size, weight, family from its `VisualStyle`), so a
/// bigger font gives a bigger frame.
pub fn layout_styled(
  root : Element,
  width : Int32,
  height : Int32,
  measure : (String, String, Int32, FontSpec) -> (Int32, Int32),
) -> Array[Frame] {
  let session = TaffySession::new()
  session.compute(root, width, height, measure)
}
