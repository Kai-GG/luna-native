///|
/// Counters of what the commit path did, for tests, benchmarks and tooling.
/// A binding update must show up in `binding_commits` and `binding_patches`
/// and nowhere else: `view_evals`, `full_commits` and `taffy_nodes_synced`
/// stay put.
#derive(Eq, Debug)
pub(all) struct SessionStats {
  /// Times `App::windows()` (the view) was evaluated, including the first.
  view_evals : Int32
  /// Commits that diffed whole window trees.
  full_commits : Int32
  /// Commits that applied only bound values to mounted nodes.
  binding_commits : Int32
  /// Host patches those binding commits produced.
  binding_patches : Int32
  /// Element nodes the Taffy sync walked in total (mount and full commits).
  taffy_nodes_synced : Int32
  /// Calls to `Host::measure` (cache misses of the text measurement cache).
  measure_calls : Int32
  /// Taffy layout passes run in total (mount, resizes, full and incremental
  /// commits). A change that is only visual must not move it.
  layouts : Int32
}

///|
fn MountedWindow::ensure_index(self : MountedWindow) -> Unit {
  if self.index_valid {
    return
  }
  self.index.clear()
  self.index[self.win.root.id] = 0
  index_children(self.index, self.win.root)
  self.index_valid = true
}

///|
fn index_children(
  index : @hashmap.HashMap[Int32, Int32],
  node : Element,
) -> Unit {
  for c in node.children {
    index[c.id] = node.id
    index_children(index, c)
  }
}

///|
fn unindex_subtree(
  index : @hashmap.HashMap[Int32, Int32],
  node : Element,
) -> Unit {
  index.remove(node.id)
  for c in node.children {
    unindex_subtree(index, c)
  }
}

///|
/// The ancestor IDs from the root down to `id` (inclusive), or `None` if the
/// window does not contain it.
fn MountedWindow::path_to(self : MountedWindow, id : Int32) -> Array[Int32]? {
  self.ensure_index()
  if !self.index.contains(id) {
    return None
  }
  let rev : Array[Int32] = [id]
  let mut cur = id
  while true {
    match self.index.get(cur) {
      Some(parent) =>
        if parent == 0 {
          break
        } else {
          rev.push(parent)
          cur = parent
        }
      None => return None
    }
  }
  rev.rev_in_place()
  Some(rev)
}

///|
fn find_in_path(root : Element, path : Array[Int32]) -> Element? {
  let mut node = root
  for i = 1; i < path.length(); i = i + 1 {
    match node.children.search_by(fn(c) { c.id == path[i] }) {
      Some(k) => node = node.children[k]
      None => return None
    }
  }
  Some(node)
}

///|
/// A copy of the tree in which the node at the end of `path` is `replacement`;
/// only the spine is copied, siblings are shared.
fn replace_in_path(
  node : Element,
  path : Array[Int32],
  depth : Int32,
  replacement : Element,
) -> Element {
  if depth == path.length() - 1 {
    return replacement
  }
  let kids = node.children.copy()
  match kids.search_by(fn(c) { c.id == path[depth + 1] }) {
    Some(k) => kids[k] = replace_in_path(kids[k], path, depth + 1, replacement)
    None => ()
  }
  { ..node, children: kids, }
}

///|
fn collect_ids(node : Element, out : @hashset.HashSet[Int32]) -> Unit {
  out.insert(node.id)
  for c in node.children {
    collect_ids(c, out)
  }
}

///|
/// Which window of `mounted` shows element `id`.
fn find_mounted(
  mounted : @hashmap.HashMap[Int32, MountedWindow],
  id : Int32,
) -> (Int32, MountedWindow, Array[Int32])? {
  for win_id, mw in mounted {
    match mw.path_to(id) {
      Some(path) => return Some((win_id, mw, path))
      None => ()
    }
  }
  None
}

///|
/// What a commit asks the runner to do besides applying the patches: which
/// windows to relayout, and whether the Taffy tree was updated in place
/// (`targeted`) or the whole window must be synced.
priv struct Relayout {
  win_id : Int32
  targeted : Bool
}

///|
priv struct Committed {
  patches : Array[Patch]
  relayouts : Array[Relayout]
}

///|
fn Committed::new() -> Committed {
  { patches: [], relayouts: [], }
}

///|
fn Committed::want_layout(
  self : Committed,
  win_id : Int32,
  targeted : Bool,
) -> Unit {
  for i = 0; i < self.relayouts.length(); i = i + 1 {
    if self.relayouts[i].win_id == win_id {
      // A full sync includes whatever a targeted pass would do.
      if !targeted && self.relayouts[i].targeted {
        self.relayouts[i] = { win_id, targeted: false, }
      }
      return
    }
  }
  self.relayouts.push({ win_id, targeted, })
}

///|
/// Evaluate the view as the tracked computation of the runtime: the signals
/// it reads are what makes a later write ask for a new view.
fn[R] Runtime::track_view(self : Runtime, f : () -> R) -> R {
  let r = self.reactive
  let node = match r.view_node {
    Some(v) => v
    None => {
      let v = Owner::make(self, ViewNode, None)
      v.run = Some(fn() {
        r.view_stale = true
        true
      })
      r.view_node = Some(v)
      v
    }
  }
  node.clean()
  node.unsubscribe_all()
  node.state = state_clean
  let prev_owner = r.owner
  let prev_observer = r.observer
  r.owner = None
  r.observer = Some(node)
  let result = f()
  r.owner = prev_owner
  r.observer = prev_observer
  result
}

///|
/// Recompute whether the runtime still has work after a commit: effects
/// queued, bindings changed or a new view requested while committing.
fn Runtime::settle(self : Runtime) -> Unit {
  self.dirty = self.has_pending_effects() ||
    self.has_ui_dirty() ||
    self.reactive.view_stale
}

///|
/// Check what a binding wants to put into an element before it goes to the
/// host, with the same rules `validate` applies to a whole tree.
fn validate_override(
  id : Int32,
  node : Element,
  ov : NodeOverride,
) -> TreeError? {
  match ov.text {
    Some(t) => if t.contains("\u{0}") { return Some(TextHasNul(id)) }
    None => ()
  }
  match ov.style {
    Some(s) => if has_negative(s) { return Some(NegativeStyle(id)) }
    None => ()
  }
  match ov.visual {
    Some(v) => if v.border_radius < 0.0 { return Some(NegativeStyle(id)) }
    None => ()
  }
  match ov.cursor {
    Some(c) => if !is_known_cursor(c) { return Some(UnknownCursor(id, c)) }
    None => ()
  }
  match ov.children {
    Some(kids) =>
      if kids.length() > 0 && !is_container(node.kind) {
        return Some(LeafHasChildren(id))
      }
    None => ()
  }
  let ext = ext_with_override(node.kind, node.ext, ov)
  if !physical_equal(ext, node.ext) {
    match validate_ext({ ..node, ext, }) {
      Some(e) => return Some(e)
      None => ()
    }
  }
  None
}

///|
fn[H, A] Session::commit_bindings(
  self : Session[H, A],
  ids : Array[Int32],
  out : Committed,
) -> Result[Unit, RunError] {
  let rt = self.runtime
  for id in ids {
    let ov = match rt.reactive.ui.get(id) {
      Some(o) => o
      None => continue
    }
    let (win_id, mw, path) = match find_mounted(self.mounted, id) {
      Some(found) => found
      // Not mounted (yet, or any more): the next mount or full commit
      // picks the value up from the overlay.
      None => continue
    }
    let node = match find_in_path(mw.win.root, path) {
      Some(n) => n
      None => continue
    }
    match validate_override(id, node, ov) {
      Some(e) => return Err(InvalidTree(e))
      None => ()
    }
    let session = mw.placer.session
    let mut next = node
    let mut layout = false
    let mut full = false
    match ov.text {
      Some(t) if t != node.text => {
        out.patches.push(SetText(id, t))
        next = { ..next, text: t, }
        if session.set_node_text(id, t) {
          layout = true
        }
      }
      _ => ()
    }
    match ov.checked {
      Some(c) if c != node.checked => {
        out.patches.push(SetChecked(id, c))
        next = { ..next, checked: c, }
      }
      _ => ()
    }
    match ov.enabled {
      Some(e) if e != node.enabled => {
        out.patches.push(SetEnabled(id, e))
        next = { ..next, enabled: e, }
      }
      _ => ()
    }
    match ov.cursor {
      Some(c) if c != node.cursor => {
        out.patches.push(SetCursor(id, c))
        next = { ..next, cursor: c, }
      }
      _ => ()
    }
    let next_ext = ext_with_override(node.kind, node.ext, ov)
    // The style without the pointer looks: what a node that is not hovered
    // or pressed shows. While the pointer is on the node the mounted style
    // already carries the looks, so the recorded base is the way back.
    let base_style = match (ov.style, ov.visual) {
      (None, None) =>
        match ov.base_style {
          Some(b) => b
          None => node.style
        }
      (Some(s), None) => s
      (None, Some(v)) =>
        {
          ..(match ov.base_style {
            Some(b) => b
            None => node.style
          }),
          visual: v,
        }
      (Some(s), Some(v)) => { ..s, visual: v, }
    }
    let target_style = if ov.pointer != 0 {
      ov.base_style = Some(base_style)
      with_pointer_look(base_style, next_ext, ov.pointer)
    } else {
      ov.base_style = None
      base_style
    }
    if !physical_equal(target_style, node.style) && target_style != node.style {
      // The children of a flex `scroll` container are laid out differently
      // from those of any other container: sync the window in full then.
      if node.kind == kind_scroll &&
        (node.style.display == Flex) != (target_style.display == Flex) {
        full = true
      }
      // Only what changed is sent: the visual patch when the painted state
      // differs, and Taffy only hears about layout properties or text metrics.
      let (old_v, old_b) = node.style.visual_state(node.kind)
      let (new_v, new_b) = target_style.visual_state(node.kind)
      if old_v != new_v || old_b != new_b {
        out.patches.push(SetVisualStyle(id, new_v, new_b))
      }
      if session.set_node_style(id, target_style) {
        layout = true
      }
      next = { ..next, style: target_style, }
    }
    if !physical_equal(next_ext, node.ext) && next_ext != node.ext {
      diff_ext(id, node.kind, node.ext, next_ext, out.patches)
      let (ow, oh) = intrinsic_of(node)
      next = { ..next, ext: next_ext, }
      let (nw, nh) = intrinsic_of(next)
      if ow != nw || oh != nh {
        if session.set_node_intrinsic(id, nw, nh) {
          layout = true
        }
      }
      if node.kind == kind_select &&
        next_ext.options != node.ext.options &&
        session.set_node_text(id, measure_text_of(next)) {
        layout = true
      }
    }
    match ov.children {
      Some(raw) =>
        match self.reconcile_children(win_id, mw, next, raw, out) {
          Ok(n) => {
            next = n
            layout = true
          }
          Err(e) => return Err(e)
        }
      None => ()
    }
    if !physical_equal(next, node) {
      mw.win = { ..mw.win, root: replace_in_path(mw.win.root, path, 0, next), }
    }
    if full {
      out.want_layout(win_id, false)
    } else if layout {
      out.want_layout(win_id, true)
    }
  }
  Ok(())
}

///|
/// Replace the child list of the mounted container `parent` by `raw` (the
/// children a dynamic region produced), emitting patches for just that
/// container: children that are still the very element objects installed last
/// time stay as mounted (with whatever bindings changed in them), the rest are
/// created, removed or remounted. Returns the new container element.
fn[H, A] Session::reconcile_children(
  self : Session[H, A],
  win_id : Int32,
  mw : MountedWindow,
  parent : Element,
  raw : Array[Element],
  out : Committed,
) -> Result[Element, RunError] {
  let rt = self.runtime
  let ui = rt.reactive.ui
  let installed : Array[Element] = match rt.reactive.ui.get(parent.id) {
    Some({ installed: Some(prev), .. }) => prev
    _ => []
  }
  let prev_by_id : @hashmap.HashMap[Int32, Element] = @hashmap.HashMap([])
  for c in installed {
    prev_by_id[c.id] = c
  }
  let old_by_id : @hashmap.HashMap[Int32, Element] = @hashmap.HashMap([])
  for c in parent.children {
    old_by_id[c.id] = c
  }
  let next_kids : Array[Element] = Array(capacity=raw.length())
  let added : Array[Element] = []
  for c in raw {
    let kept = match prev_by_id.get(c.id) {
      Some(p) if physical_equal(p, c) => old_by_id.get(c.id)
      _ => None
    }
    match kept {
      Some(o) => next_kids.push(o)
      None => {
        let applied = apply_overlay(ui, c)
        next_kids.push(applied)
        added.push(applied)
      }
    }
  }
  // Validate what is new, with the whole-tree rules, and make sure no new ID
  // collides with a node that stays mounted.
  let removed_ids : @hashset.HashSet[Int32] = @hashset.HashSet([])
  let next_by_id : @hashmap.HashMap[Int32, Element] = @hashmap.HashMap([])
  for c in next_kids {
    next_by_id[c.id] = c
  }
  for c in parent.children {
    if !contains_physical(next_by_id, c) {
      collect_ids(c, removed_ids)
    }
  }
  let seen : @hashset.HashSet[Int32] = @hashset.HashSet([])
  for c in added {
    match validate_node(c, seen) {
      Err(e) => return Err(InvalidTree(e))
      Ok(_) => ()
    }
  }
  for id in seen {
    if mw.index.contains(id) && !removed_ids.contains(id) {
      return Err(InvalidTree(DuplicateId(id)))
    }
  }
  if next_kids.length() > 0 && !is_container(parent.kind) {
    return Err(InvalidTree(LeafHasChildren(parent.id)))
  }
  let next_parent = { ..parent, children: next_kids, }
  let removes : Array[Patch] = []
  let creates : Array[Patch] = []
  diff_node(parent, next_parent, removes, creates)
  for p in removes {
    out.patches.push(p)
  }
  for p in creates {
    out.patches.push(p)
  }
  // Taffy, index and overlay follow.
  mw.placer.session.sync_children(parent, next_kids)
  for c in parent.children {
    if !contains_physical(next_by_id, c) {
      unindex_subtree(mw.index, c)
    }
  }
  let added_ids : @hashset.HashSet[Int32] = @hashset.HashSet([])
  for c in added {
    collect_ids(c, added_ids)
    mw.index[c.id] = parent.id
    index_children(mw.index, c)
  }
  for id in removed_ids {
    if !added_ids.contains(id) {
      rt.reactive.ui.remove(id)
    }
  }
  match rt.reactive.ui.get(parent.id) {
    Some(o) => o.installed = Some(raw)
    None => ()
  }
  ignore(win_id)
  Ok(next_parent)
}
