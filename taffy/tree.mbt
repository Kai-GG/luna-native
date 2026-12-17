// TaffyTree container, caching dispatcher, root layout, and rounding ported from Taffy (MIT License).

///|
/// A standalone pure MoonBit layout tree owning styles, hierarchy, caches, and
/// computed layouts.
pub struct TaffyTree {
  priv styles : Array[Style]
  priv children : Array[Array[NodeId]]
  priv parents : Array[NodeId?]
  priv caches : Array[Cache]
  priv unrounded_layouts : Array[Layout]
  priv final_layouts : Array[Layout]
  priv hoisted_children : Array[Array[NodeId]]
  priv detailed_grid_info : Array[DetailedGridInfo?]
  priv alive : Array[Bool]
  priv free_list : Array[Int32]
  priv mut use_rounding : Bool
  /// Incremental rounding: `final_layouts[n]` is valid for the cumulative
  /// parent offset `(round_px[n], round_py[n])` if `round_valid[n]`, and a
  /// subtree whose root is valid and not `sub_dirty` (no node in it had its
  /// unrounded layout, children or hoisted list change since) is skipped by
  /// `round_layout_inner`, so a relayout costs the changed paths, not the tree.
  priv round_valid : Array[Bool]
  priv sub_dirty : Array[Bool]
  priv round_px : Array[Double]
  priv round_py : Array[Double]
}

///|
pub fn TaffyTree::new() -> TaffyTree {
  {
    styles: [],
    children: [],
    parents: [],
    caches: [],
    unrounded_layouts: [],
    final_layouts: [],
    hoisted_children: [],
    detailed_grid_info: [],
    alive: [],
    free_list: [],
    use_rounding: true,
    round_valid: [],
    sub_dirty: [],
    round_px: [],
    round_py: [],
  }
}

///|
/// Forget every rounded layout so the next `compute_layout` rounds the whole
/// tree again.
fn TaffyTree::invalidate_rounding(self : TaffyTree) -> Unit {
  for i = 0; i < self.round_valid.length(); i = i + 1 {
    self.round_valid[i] = false
    self.sub_dirty[i] = true
  }
}

///|
/// `node`'s own rounded layout, or a descendant's, may differ now: mark the
/// path to the root so the next rounding pass revisits it.
fn TaffyTree::mark_layout_changed(self : TaffyTree, node : NodeId) -> Unit {
  self.round_valid[node.id] = false
  let mut cur : NodeId? = Some(node)
  while cur is Some(n) {
    self.sub_dirty[n.id] = true
    cur = self.parents[n.id]
  }
}

///|
pub fn TaffyTree::enable_rounding(self : TaffyTree) -> Unit {
  self.use_rounding = true
  self.invalidate_rounding()
}

///|
pub fn TaffyTree::disable_rounding(self : TaffyTree) -> Unit {
  self.use_rounding = false
  self.invalidate_rounding()
}

///|
pub fn TaffyTree::new_leaf(self : TaffyTree, style : Style) -> NodeId {
  match self.free_list.pop() {
    Some(idx) => {
      self.styles[idx] = style
      self.children[idx] = []
      self.parents[idx] = None
      let _ = self.caches[idx].clear()
      self.unrounded_layouts[idx] = Layout::new()
      self.final_layouts[idx] = Layout::new()
      self.hoisted_children[idx] = []
      self.detailed_grid_info[idx] = None
      self.alive[idx] = true
      self.round_valid[idx] = false
      self.sub_dirty[idx] = true
      self.round_px[idx] = 0.0
      self.round_py[idx] = 0.0
      { id: idx, }
    }
    None => {
      let idx = self.styles.length()
      self.styles.push(style)
      self.children.push([])
      self.parents.push(None)
      self.caches.push(Cache::new())
      self.unrounded_layouts.push(Layout::new())
      self.final_layouts.push(Layout::new())
      self.hoisted_children.push([])
      self.detailed_grid_info.push(None)
      self.alive.push(true)
      self.round_valid.push(false)
      self.sub_dirty.push(true)
      self.round_px.push(0.0)
      self.round_py.push(0.0)
      { id: idx, }
    }
  }
}

///|
pub fn TaffyTree::new_with_children(
  self : TaffyTree,
  style : Style,
  children : Array[NodeId],
) -> NodeId {
  let id = self.new_leaf(style)
  for c in children {
    self.parents[c.id] = Some(id)
    self.children[id.id].push(c)
  }
  id
}

///|
pub fn TaffyTree::add_child(
  self : TaffyTree,
  parent : NodeId,
  child : NodeId,
) -> Unit {
  self.parents[child.id] = Some(parent)
  self.children[parent.id].push(child)
  self.mark_dirty(parent)
  self.mark_layout_changed(parent)
}

///|
pub fn TaffyTree::set_children(
  self : TaffyTree,
  parent : NodeId,
  children : Array[NodeId],
) -> Unit {
  for old in self.children[parent.id] {
    // A child that was meanwhile given to another container keeps that parent.
    if self.parents[old.id] == Some(parent) {
      self.parents[old.id] = None
    }
  }
  let next : Array[NodeId] = []
  for c in children {
    self.parents[c.id] = Some(parent)
    next.push(c)
  }
  self.children[parent.id] = next
  self.mark_dirty(parent)
  self.mark_layout_changed(parent)
}

///|
pub fn TaffyTree::remove_child(
  self : TaffyTree,
  parent : NodeId,
  child : NodeId,
) -> Unit {
  let list = self.children[parent.id]
  let mut idx = -1
  for i = 0; i < list.length(); i = i + 1 {
    if list[i] == child {
      idx = i
      break
    }
  }
  if idx >= 0 {
    let _ = list.remove(idx)
    if self.parents[child.id] == Some(parent) {
      self.parents[child.id] = None
    }
    self.mark_dirty(parent)
    self.mark_layout_changed(parent)
  }
}

///|
pub fn TaffyTree::remove(self : TaffyTree, node : NodeId) -> Unit {
  match self.parents[node.id] {
    Some(p) => self.remove_child(p, node)
    None => ()
  }
  self.round_valid[node.id] = false
  self.sub_dirty[node.id] = true
  for c in self.children[node.id] {
    if self.parents[c.id] == Some(node) {
      self.parents[c.id] = None
    }
  }
  self.children[node.id] = []
  self.hoisted_children[node.id] = []
  self.detailed_grid_info[node.id] = None
  let _ = self.caches[node.id].clear()
  self.alive[node.id] = false
  self.free_list.push(node.id)
}

///|
pub fn TaffyTree::clear(self : TaffyTree) -> Unit {
  self.styles.clear()
  self.children.clear()
  self.parents.clear()
  self.caches.clear()
  self.unrounded_layouts.clear()
  self.final_layouts.clear()
  self.hoisted_children.clear()
  self.detailed_grid_info.clear()
  self.alive.clear()
  self.free_list.clear()
  self.round_valid.clear()
  self.sub_dirty.clear()
  self.round_px.clear()
  self.round_py.clear()
}

///|
pub fn TaffyTree::style(self : TaffyTree, node : NodeId) -> Style {
  self.styles[node.id]
}

///|
pub fn TaffyTree::set_style(
  self : TaffyTree,
  node : NodeId,
  style : Style,
) -> Unit {
  if self.styles[node.id] != style {
    self.styles[node.id] = style
    self.mark_dirty(node)
    self.mark_layout_changed(node)
  }
}

///|
pub fn TaffyTree::children(self : TaffyTree, node : NodeId) -> Array[NodeId] {
  self.children[node.id]
}

///|
pub fn TaffyTree::child_count(self : TaffyTree, node : NodeId) -> Int32 {
  self.children[node.id].length()
}

///|
pub fn TaffyTree::parent(self : TaffyTree, node : NodeId) -> NodeId? {
  self.parents[node.id]
}

///|
pub fn TaffyTree::mark_dirty(self : TaffyTree, node : NodeId) -> Unit {
  let mut cur : NodeId? = Some(node)
  while cur is Some(n) {
    match self.caches[n.id].clear() {
      AlreadyEmpty => break
      Cleared => cur = self.parents[n.id]
    }
  }
}

///|
pub fn TaffyTree::dirty(self : TaffyTree, node : NodeId) -> Bool {
  self.caches[node.id].is_empty()
}

///|
pub fn TaffyTree::layout(self : TaffyTree, node : NodeId) -> Layout {
  if self.use_rounding {
    self.final_layouts[node.id]
  } else {
    self.unrounded_layouts[node.id]
  }
}

///|
pub fn TaffyTree::unrounded_layout(self : TaffyTree, node : NodeId) -> Layout {
  self.unrounded_layouts[node.id]
}

///|
fn TaffyTree::get_style(self : TaffyTree, node : NodeId) -> Style {
  self.styles[node.id]
}

///|
fn TaffyTree::get_child_id(
  self : TaffyTree,
  node : NodeId,
  index : Int32,
) -> NodeId {
  self.children[node.id][index]
}

///|
fn TaffyTree::set_unrounded_layout(
  self : TaffyTree,
  node : NodeId,
  layout : Layout,
) -> Unit {
  if self.unrounded_layouts[node.id] != layout {
    self.unrounded_layouts[node.id] = layout
    self.mark_layout_changed(node)
  }
}

///|
fn TaffyTree::clear_hoisted_children(self : TaffyTree, node : NodeId) -> Unit {
  if !self.hoisted_children[node.id].is_empty() {
    self.hoisted_children[node.id] = []
    self.mark_layout_changed(node)
  }
}

///|
fn TaffyTree::add_hoisted_children(
  self : TaffyTree,
  node : NodeId,
  hoisted : Array[NodeId],
) -> Unit {
  for h in hoisted {
    self.hoisted_children[node.id].push(h)
  }
  if !hoisted.is_empty() {
    self.mark_layout_changed(node)
  }
}

///|
fn TaffyTree::set_detailed_grid_info(
  self : TaffyTree,
  node : NodeId,
  info : DetailedGridInfo?,
) -> Unit {
  self.detailed_grid_info[node.id] = info
}

///|
fn TaffyTree::get_detailed_grid_info(
  self : TaffyTree,
  node : NodeId,
) -> DetailedGridInfo? {
  self.detailed_grid_info[node.id]
}

///|
fn TaffyTree::compute_child_layout(
  self : TaffyTree,
  leaf_fn : (LayoutInput, NodeId, Style) -> LayoutOutput,
  node : NodeId,
  inputs : LayoutInput,
) -> LayoutOutput {
  self.compute_child_layout_with_bfc(leaf_fn, node, inputs, true)
}

///|
fn TaffyTree::compute_block_child_layout(
  self : TaffyTree,
  leaf_fn : (LayoutInput, NodeId, Style) -> LayoutOutput,
  node : NodeId,
  inputs : LayoutInput,
  is_bfc_root : Bool,
) -> LayoutOutput {
  self.compute_child_layout_with_bfc(leaf_fn, node, inputs, is_bfc_root)
}

///|
fn TaffyTree::compute_child_layout_with_bfc(
  self : TaffyTree,
  leaf_fn : (LayoutInput, NodeId, Style) -> LayoutOutput,
  node : NodeId,
  inputs : LayoutInput,
  is_bfc_root : Bool,
) -> LayoutOutput {
  if inputs.run_mode == PerformHiddenLayout {
    return self.compute_hidden_layout(leaf_fn, node)
  }
  match self.caches[node.id].get(inputs) {
    Some(cached) => return cached
    None => ()
  }
  let style = self.styles[node.id]
  let has_children = !self.children[node.id].is_empty()
  let output = match (style.display, has_children) {
    (None, _) => self.compute_hidden_layout(leaf_fn, node)
    (Block, true) => {
      self.detailed_grid_info[node.id] = None
      compute_block_layout(self, leaf_fn, node, inputs, is_bfc_root)
    }
    (FlowRoot, true) => {
      self.detailed_grid_info[node.id] = None
      compute_block_layout(self, leaf_fn, node, inputs, true)
    }
    (Flex, true) => {
      self.detailed_grid_info[node.id] = None
      compute_flexbox_layout(self, leaf_fn, node, inputs)
    }
    (Grid, true) => compute_grid_layout(self, leaf_fn, node, inputs)
    (_, false) => {
      self.detailed_grid_info[node.id] = None
      leaf_fn(inputs, node, style)
    }
  }
  if inputs.run_mode == PerformLayout {
    compute_oof_layout(self, leaf_fn, node, output)
  }
  self.caches[node.id].store(inputs, output)
  output
}

///|
fn TaffyTree::compute_hidden_layout(
  self : TaffyTree,
  leaf_fn : (LayoutInput, NodeId, Style) -> LayoutOutput,
  node : NodeId,
) -> LayoutOutput {
  let _ = self.caches[node.id].clear()
  let hidden = Layout::with_order(0)
  if self.unrounded_layouts[node.id] != hidden {
    self.mark_layout_changed(node)
  }
  self.unrounded_layouts[node.id] = hidden
  self.final_layouts[node.id] = Layout::with_order(0)
  if !self.hoisted_children[node.id].is_empty() {
    self.mark_layout_changed(node)
  }
  self.hoisted_children[node.id] = []
  self.detailed_grid_info[node.id] = None
  let kids = self.children[node.id]
  for i = 0; i < kids.length(); i = i + 1 {
    let _ = self.compute_child_layout(leaf_fn, kids[i], LayoutInput::hidden())
  }
  LayoutOutput::hidden()
}

///|
fn TaffyTree::measure_child_size(
  self : TaffyTree,
  leaf_fn : (LayoutInput, NodeId, Style) -> LayoutOutput,
  node : NodeId,
  known_dimensions : Size[Double?],
  parent_size : Size[Double?],
  available_space : Size[AvailableSpace],
  sizing_mode : SizingMode,
  axis : AbsoluteAxis,
  vertical_margins_are_collapsible : Line[Bool],
) -> Double {
  let out = self.compute_child_layout(leaf_fn, node, {
    known_dimensions,
    known_dimensions_are_definite: { width: true, height: true, },
    parent_size,
    available_space,
    sizing_mode,
    axis: RequestedAxis::from_abs(axis),
    run_mode: ComputeSize,
    vertical_margins_are_collapsible,
  })
  out.size.get_abs(axis)
}

///|
fn TaffyTree::measure_child_size_both(
  self : TaffyTree,
  leaf_fn : (LayoutInput, NodeId, Style) -> LayoutOutput,
  node : NodeId,
  known_dimensions : Size[Double?],
  parent_size : Size[Double?],
  available_space : Size[AvailableSpace],
  sizing_mode : SizingMode,
  vertical_margins_are_collapsible : Line[Bool],
) -> Size[Double] {
  let out = self.compute_child_layout(leaf_fn, node, {
    known_dimensions,
    known_dimensions_are_definite: { width: true, height: true, },
    parent_size,
    available_space,
    sizing_mode,
    axis: Both,
    run_mode: ComputeSize,
    vertical_margins_are_collapsible,
  })
  out.size
}

///|
/// Compute layout for `root` with zero-sized leaves.
pub fn TaffyTree::compute_layout(
  self : TaffyTree,
  root : NodeId,
  available_space : Size[AvailableSpace],
) -> Unit {
  self.compute_layout_with_measure(root, available_space, fn(known, _, _, _) {
    { width: known.width.unwrap_or(0.0), height: known.height.unwrap_or(0.0), }
  })
}

///|
/// Compute layout for `root`, calling `measure` to size leaf nodes.
pub fn TaffyTree::compute_layout_with_measure(
  self : TaffyTree,
  root : NodeId,
  available_space : Size[AvailableSpace],
  measure : (Size[Double?], Size[AvailableSpace], NodeId, Style) -> Size[Double],
) -> Unit {
  self.compute_layout_with_leaf_layout(root, available_space, fn(
    inputs,
    node_id,
    style,
  ) {
    compute_leaf_layout(inputs, style, fn(known, avail) {
      measure(known, avail, node_id, style)
    })
  })
}

///|
/// Compute layout for `root` with full control over leaf `LayoutOutput` (including baselines).
pub fn TaffyTree::compute_layout_with_leaf_layout(
  self : TaffyTree,
  root : NodeId,
  available_space : Size[AvailableSpace],
  leaf_fn : (LayoutInput, NodeId, Style) -> LayoutOutput,
) -> Unit {
  let style = self.styles[root.id]
  let position = style.position
  let direction = style.direction
  let icb_size = available_space.into_options()
  let oof_root_area : Size[Double]? = match
    (position.is_out_of_flow(), icb_size.width, icb_size.height) {
    (true, Some(w), Some(h)) => Some({ width: w, height: h, })
    _ => None
  }

  let mut root_is_cached = false
  let (layout, candidates) : (Layout, Array[OofCandidate]) = match
    oof_root_area {
    Some(area_size) => {
      let (s, e) = if direction.is_rtl() {
        (area_size.width, area_size.width)
      } else {
        (0.0, 0.0)
      }
      let edge : AxisStaticEdge = if direction.is_rtl() { End } else { Start }
      let candidate : OofCandidate = {
        node: root,
        order: 0,
        position,
        static_position: {
          x: {
            area: { start: s, end: e, },
            align: AxisStaticAlign::from_keyword(edge),
          },
          y: AxisStaticPosition::from_edge(0.0, Start),
        },
      }
      let oof_res = layout_oof_box(
        self,
        leaf_fn,
        candidate,
        area_size,
        Point::zero(),
        direction,
        { x: Visible, y: Visible, },
        None,
        fn(t, inp) { root_is_cached = t.caches[root.id].get(inp) is Some(_) },
      )
      (oof_res.layout, oof_res.surfaced)
    }
    None => {
      let (l, c, cached) = self.compute_in_flow_root_layout(
        leaf_fn, root, available_space,
      )
      root_is_cached = cached
      (l, c)
    }
  }

  if !candidates.is_empty() {
    let overflow = self.styles[root.id].overflow
    let area_inset = layout.border.add({
      left: 0.0,
      right: layout.scrollbar_size.width,
      top: 0.0,
      bottom: layout.scrollbar_size.height,
    })
    let root_padding_box_size = layout.size.sub(area_inset.sum_axes())
    let (area_w, area_x) = match icb_size.width {
      Some(w) =>
        (fmax(w - layout.scrollbar_size.width, 0.0), -layout.location.x)
      None => (root_padding_box_size.width, area_inset.left)
    }
    let (area_h, area_y) = match icb_size.height {
      Some(h) =>
        (fmax(h - layout.scrollbar_size.height, 0.0), -layout.location.y)
      None => (root_padding_box_size.height, area_inset.top)
    }
    let hoisted : Array[NodeId] = []
    let unclaimed : Array[OofCandidate] = []
    let _ = perform_oof_layout(
      self,
      leaf_fn,
      root,
      candidates,
      { width: area_w, height: area_h, },
      { x: area_x, y: area_y, },
      direction,
      ContainingBlockClaims::all(),
      overflow,
      { x: direction.is_rtl(), y: false, },
      hoisted,
      unclaimed,
    )
    if !root_is_cached {
      self.add_hoisted_children(root, hoisted)
    }
  }

  if self.use_rounding {
    self.round_layout_inner(root, 0.0, 0.0)
  }
}

///|
fn TaffyTree::compute_in_flow_root_layout(
  self : TaffyTree,
  leaf_fn : (LayoutInput, NodeId, Style) -> LayoutOutput,
  root : NodeId,
  available_space : Size[AvailableSpace],
) -> (Layout, Array[OofCandidate], Bool) {
  let mut known_dimensions : Size[Double?] = Size::none()
  let style = self.styles[root.id]
  let margin_root = resolve_rect_lpa_or_zero(
    style.margin,
    available_space.width.into_option(),
  )
  let root_available_space = size_avs_max_f(
    size_avs_sub_f(available_space, margin_root.sum_axes()),
    Size::zero(),
  )

  if style.is_block() {
    let parent_size = available_space.into_options()
    let aspect_ratio = style.aspect_ratio
    let padding = resolve_rect_lp_or_zero(style.padding, parent_size.width)
    let border = resolve_rect_lp_or_zero(style.border, parent_size.width)
    let pb_sum = padding.add(border).sum_axes()
    let box_sizing_adj = if style.box_sizing == ContentBox {
      pb_sum
    } else {
      Size::zero()
    }
    let min_size = size_opt_add_f(
      resolve_size_lpa(style.min_size, parent_size).maybe_apply_aspect_ratio(
        aspect_ratio,
      ),
      box_sizing_adj,
    )
    let max_size = size_opt_add_f(
      resolve_size_lpa(style.max_size, parent_size).maybe_apply_aspect_ratio(
        aspect_ratio,
      ),
      box_sizing_adj,
    )
    let clamped_style_size = size_opt_clamp_opt(
      size_opt_add_f(
        resolve_size_dim(style.size, parent_size).maybe_apply_aspect_ratio(
          aspect_ratio,
        ),
        box_sizing_adj,
      ),
      min_size,
      max_size,
    )
    let min_max_def = min_size.zip_map(max_size, fn(mn, mx) {
      match (mn, mx) {
        (Some(lo), Some(hi)) if hi <= lo => Some(lo)
        _ => None
      }
    })
    let avail_based : Size[Double?] = {
      width: root_available_space.width.into_option(),
      height: None,
    }
    known_dimensions = size_opt_max_f(
      known_dimensions.or(min_max_def).or(clamped_style_size).or(avail_based),
      pb_sum,
    )
  }

  let inputs : LayoutInput = {
    known_dimensions,
    known_dimensions_are_definite: { width: true, height: true, },
    parent_size: available_space.into_options(),
    available_space: root_available_space,
    sizing_mode: InherentSize,
    axis: Both,
    run_mode: PerformLayout,
    vertical_margins_are_collapsible: Line::false_line(),
  }
  let root_is_cached = self.caches[root.id].get(inputs) is Some(_)
  let output = self.compute_child_layout(leaf_fn, root, inputs)

  let padding = resolve_rect_lp_or_zero(
    style.padding,
    available_space.width.into_option(),
  )
  let border = resolve_rect_lp_or_zero(
    style.border,
    available_space.width.into_option(),
  )
  let margin = resolve_rect_lpa_or_zero(
    style.margin,
    available_space.width.into_option(),
  )
  let scrollbar_size : Size[Double] = {
    width: if style.overflow.y == Scroll {
      style.scrollbar_width
    } else {
      0.0
    },
    height: if style.overflow.x == Scroll {
      style.scrollbar_width
    } else {
      0.0
    },
  }
  let is_rtl = style.direction.is_rtl()
  let loc_x = match (is_rtl, available_space.width.into_option()) {
    (true, Some(aw)) => aw - output.size.width - margin.right
    _ => margin.left
  }
  let location : Point[Double] = { x: loc_x, y: margin.top, }
  if style.position == Relative {
    let icb = available_space.into_options()
    let left = style.inset.left.maybe_resolve(icb.width)
    let right = style.inset.right.maybe_resolve(icb.width)
    let top = style.inset.top.maybe_resolve(icb.height)
    let bottom = style.inset.bottom.maybe_resolve(icb.height)
    location.x = location.x +
      (if is_rtl {
        match right {
          Some(r) => -r
          None => left.unwrap_or(0.0)
        }
      } else {
        match left {
          Some(l) => l
          None =>
            match right {
              Some(r) => -r
              None => 0.0
            }
        }
      })
    location.y = location.y +
      (match top {
        Some(t) => t
        None =>
          match bottom {
            Some(b) => -b
            None => 0.0
          }
      })
  }
  let layout : Layout = {
    order: 0,
    location,
    size: output.size,
    scrollable_overflow_rect: output.scrollable_overflow_rect,
    scrollbar_size,
    padding,
    border,
    margin,
  }
  if self.unrounded_layouts[root.id] != layout {
    self.mark_layout_changed(root)
  }
  self.unrounded_layouts[root.id] = layout
  let cands = output.oof_candidates
  output.oof_candidates = []
  (layout, cands, root_is_cached)
}

///|
fn round_edge(offset : Double, edge : Double) -> Double {
  let rounded = taffy_round(offset + edge) - taffy_round(offset)
  if rounded == 0.0 {
    copysign(rounded, edge)
  } else {
    rounded
  }
}

///|
fn TaffyTree::round_layout_inner(
  self : TaffyTree,
  node_id : NodeId,
  cumulative_x : Double,
  cumulative_y : Double,
) -> Unit {
  let nid = node_id.id
  if self.round_valid[nid] &&
    !self.sub_dirty[nid] &&
    self.round_px[nid] == cumulative_x &&
    self.round_py[nid] == cumulative_y {
    // Nothing under this node changed and it sits where it sat last time:
    // its subtree's rounded layouts are still right.
    return
  }
  let u = self.unrounded_layouts[node_id.id]
  let parent_x = cumulative_x
  let parent_y = cumulative_y
  let cx = cumulative_x + u.location.x
  let cy = cumulative_y + u.location.y

  let urect = u.scrollable_overflow_rect.rect
  let rounded_overflow = ScrollableOverflow::new(
    {
      left: round_edge(cx, urect.left),
      right: round_edge(cx, urect.right),
      top: round_edge(cy, urect.top),
      bottom: round_edge(cy, urect.bottom),
    },
    u.scrollable_overflow_rect.reversed,
  )

  let final_layout : Layout = {
    order: u.order,
    location: {
      x: taffy_round(cx) - taffy_round(parent_x),
      y: taffy_round(cy) - taffy_round(parent_y),
    },
    size: {
      width: taffy_round(cx + u.size.width) - taffy_round(cx),
      height: taffy_round(cy + u.size.height) - taffy_round(cy),
    },
    scrollable_overflow_rect: rounded_overflow,
    scrollbar_size: {
      width: taffy_round(u.scrollbar_size.width),
      height: taffy_round(u.scrollbar_size.height),
    },
    border: {
      left: taffy_round(cx + u.border.left) - taffy_round(cx),
      right: taffy_round(cx + u.size.width) -
      taffy_round(cx + u.size.width - u.border.right),
      top: taffy_round(cy + u.border.top) - taffy_round(cy),
      bottom: taffy_round(cy + u.size.height) -
      taffy_round(cy + u.size.height - u.border.bottom),
    },
    padding: {
      left: taffy_round(cx + u.padding.left) - taffy_round(cx),
      right: taffy_round(cx + u.size.width) -
      taffy_round(cx + u.size.width - u.padding.right),
      top: taffy_round(cy + u.padding.top) - taffy_round(cy),
      bottom: taffy_round(cy + u.size.height) -
      taffy_round(cy + u.size.height - u.padding.bottom),
    },
    margin: u.margin,
  }
  self.final_layouts[node_id.id] = final_layout

  let kids = self.children[node_id.id]
  for i = 0; i < kids.length(); i = i + 1 {
    let child = kids[i]
    if !self.styles[child.id].position.is_out_of_flow() {
      self.round_layout_inner(child, cx, cy)
    }
  }
  let hoisted = self.hoisted_children[node_id.id]
  for i = 0; i < hoisted.length(); i = i + 1 {
    self.round_layout_inner(hoisted[i], cx, cy)
  }
  self.round_valid[nid] = true
  self.sub_dirty[nid] = false
  self.round_px[nid] = cumulative_x
  self.round_py[nid] = cumulative_y
}
