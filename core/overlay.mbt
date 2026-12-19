///|
/// Where a floating panel (popover, tooltip) sits relative to its anchor:
/// on the named side, centred (`Top`, `Bottom`, `Left`, `Right`) or aligned to
/// the anchor's start / end edge (`BottomStart` = below, left edges aligned).
#derive(Eq, Debug)
pub(all) enum Placement {
  Top
  Bottom
  Left
  Right
  TopStart
  TopEnd
  BottomStart
  BottomEnd
}

///|
fn Placement::opposite(self : Placement) -> Placement {
  match self {
    Top => Bottom
    Bottom => Top
    Left => Right
    Right => Left
    TopStart => BottomStart
    TopEnd => BottomEnd
    BottomStart => TopStart
    BottomEnd => TopEnd
  }
}

///|
/// The top-left corner of a panel of `size` placed on `anchor`
/// (`x, y, width, height`) with a gap of `offset`, with no viewport rules.
fn raw_float_position(
  anchor : (Int32, Int32, Int32, Int32),
  size : (Int32, Int32),
  placement : Placement,
  offset : Int32,
) -> (Int32, Int32) {
  let (ax, ay, aw, ah) = anchor
  let (pw, ph) = size
  match placement {
    Bottom => (ax + (aw - pw) / 2, ay + ah + offset)
    BottomStart => (ax, ay + ah + offset)
    BottomEnd => (ax + aw - pw, ay + ah + offset)
    Top => (ax + (aw - pw) / 2, ay - ph - offset)
    TopStart => (ax, ay - ph - offset)
    TopEnd => (ax + aw - pw, ay - ph - offset)
    Right => (ax + aw + offset, ay + (ah - ph) / 2)
    Left => (ax - pw - offset, ay + (ah - ph) / 2)
  }
}

///|
fn float_fits(
  placement : Placement,
  pos : (Int32, Int32),
  size : (Int32, Int32),
  viewport : (Int32, Int32),
  margin : Int32,
) -> Bool {
  let (x, y) = pos
  let (pw, ph) = size
  let (vw, vh) = viewport
  match placement {
    Bottom | BottomStart | BottomEnd => y + ph <= vh - margin
    Top | TopStart | TopEnd => y >= margin
    Right => x + pw <= vw - margin
    Left => x >= margin
  }
}

///|
/// Where to put a floating panel (popover, tooltip): the top-left corner of a
/// panel of `size` anchored to `anchor` (`x, y, width, height`, in the
/// window's space) inside a window content area `viewport`, and the placement
/// actually used. The preferred `placement` is kept when the panel fits on
/// that side; otherwise it flips to the opposite side when that fits; either
/// way the panel is then clamped so that it stays `margin` pixels inside the
/// viewport (a panel larger than the viewport sits at the top-left margin).
/// `offset` is the gap between anchor and panel. A viewport of `0` leaves
/// that axis unclamped.
pub fn place_floating(
  anchor : (Int32, Int32, Int32, Int32),
  size : (Int32, Int32),
  viewport : (Int32, Int32),
  placement : Placement,
  offset~ : Int32 = 6,
  margin~ : Int32 = 4,
) -> (Int32, Int32, Placement) {
  let known = viewport.0 > 0 && viewport.1 > 0
  let mut used = placement
  let mut pos = raw_float_position(anchor, size, placement, offset)
  if known && !float_fits(placement, pos, size, viewport, margin) {
    let flipped = placement.opposite()
    let alt = raw_float_position(anchor, size, flipped, offset)
    if float_fits(flipped, alt, size, viewport, margin) {
      used = flipped
      pos = alt
    }
  }
  let mut x = pos.0
  let mut y = pos.1
  if known {
    let max_x = viewport.0 - size.0 - margin
    let max_y = viewport.1 - size.1 - margin
    if x > max_x {
      x = max_x
    }
    if y > max_y {
      y = max_y
    }
    if x < margin {
      x = margin
    }
    if y < margin {
      y = margin
    }
  }
  (x, y, used)
}

///|
let overlay_modal : Int32 = 1

///|
let overlay_popover : Int32 = 2

///|
let overlay_tooltip : Int32 = 3

///|
/// A modal, popover or tooltip bound to the runtime (see `bind_modal`,
/// `bind_popover`, `bind_tooltip`) and what the session tracks of it.
priv struct OverlayReg {
  kind : Int32
  layer_id : Int32
  panel_id : Int32
  anchor_id : Int32
  is_open : () -> Bool
  on_close : () -> Unit
  close_on_escape : Bool
  autofocus : Bool
  placement : Placement
  offset : Int32
  /// Where the panel goes (in the layer's coordinates); the session computes
  /// it from the anchor's and the panel's frames.
  pos : Signal[(Int32, Int32)?]
  /// The open state the session last acted on.
  mut open : Bool
  /// When it last opened: the topmost overlay has the highest.
  mut seq : Int32
  /// The node that had keyboard focus when it opened.
  mut restore : Int32
}

///|
/// The style of an overlay layer that is not showing anything: it takes no
/// space and no pointer input.
fn overlay_layer_closed_style() -> Style {
  {
    ..Style::new(),
    position: Absolute,
    width: px(0.0),
    height: px(0.0),
    flex_shrink: 0.0,
  }
}

///|
fn full_inset() -> Rect[LengthPercentageAuto] {
  { left: Length(0.0), right: Length(0.0), top: Length(0.0), bottom: Length(0.0), }
}

///|
/// The style of an overlay layer that covers its parent (the window root).
fn overlay_layer_open_style(center : Bool) -> Style {
  let base = {
    ..Style::new(),
    position: Absolute,
    inset: full_inset(),
    flex_shrink: 0.0,
  }
  if center {
    {
      ..base,
      align_items: AlignItems::new(AlignItemsKeyword::Center),
      justify_content: AlignContent::new(AlignContentKeyword::Center),
    }
  } else {
    base
  }
}

///|
/// The closed layer of a modal, popover or tooltip for `view`: put it last in
/// the window's root container so it paints over everything else, and bind it
/// with `Runtime::bind_modal`, `bind_popover` or `bind_tooltip`. It is an
/// empty zero-size node until it opens, so a closed overlay costs nothing.
pub fn overlay_layer(layer_id : Int32) -> Element {
  column(layer_id, [], style=overlay_layer_closed_style())
}

///|
let modal_backdrop_color : Color = Color::rgba(0, 0, 0, 120)

///|
fn backdrop_style(color : Color) -> Style {
  {
    ..Style::new(),
    position: Absolute,
    inset: full_inset(),
    visual: { ..VisualStyle::new(), background_color: Some(color), },
  }
}

///|
/// The default look of the panel of a modal: a padded card.
pub fn modal_panel_style() -> Style {
  {
    ..Style::new(),
    padding: edges_xy(20.0, 16.0),
    flex_shrink: 0.0,
    gap: gap_all(10.0),
    visual: {
      ..VisualStyle::new(),
      background_color: Some(Color::rgb(250, 250, 252)),
      border_color: Some(Color::rgb(190, 190, 198)),
      border_radius: 8.0,
    },
    border: edges(top=1.0, right=1.0, bottom=1.0, left=1.0),
  }
}

///|
/// The default look of the panel of a popover.
pub fn popover_panel_style() -> Style {
  {
    ..Style::new(),
    padding: edges_xy(12.0, 10.0),
    flex_shrink: 0.0,
    gap: gap_all(6.0),
    visual: {
      ..VisualStyle::new(),
      background_color: Some(Color::rgb(252, 252, 254)),
      border_color: Some(Color::rgb(190, 190, 198)),
      border_radius: 6.0,
    },
    border: edges(top=1.0, right=1.0, bottom=1.0, left=1.0),
  }
}

///|
fn tooltip_panel_style() -> Style {
  {
    ..Style::new(),
    padding: edges_xy(8.0, 5.0),
    flex_shrink: 0.0,
    visual: {
      ..VisualStyle::new(),
      background_color: Some(Color::rgb(44, 44, 50)),
      color: Some(Color::rgb(245, 245, 248)),
      border_radius: 4.0,
    },
  }
}

///|
fn float_style(base : Style, pos : (Int32, Int32)?) -> Style {
  let (x, y) = match pos {
    Some(p) => p
    None => (0, 0)
  }
  {
    ..base,
    position: Absolute,
    inset: {
      left: Length(x.to_double()),
      top: Length(y.to_double()),
      right: Auto,
      bottom: Auto,
    },
  }
}

///|
fn Runtime::register_overlay(self : Runtime, reg : OverlayReg) -> Unit {
  self.reactive.overlays.push(reg)
  self.on_cleanup(fn() {
    match self.reactive.overlays.search_by(fn(r) { physical_equal(r, reg) }) {
      Some(i) => ignore(self.reactive.overlays.remove(i))
      None => ()
    }
  })
}

///|
/// Make the closed layer `layer_id` (`overlay_layer`) a modal dialog: while
/// `open()` is true the layer covers the window with a dimmed backdrop and a
/// centred panel holding `content()`. Opening and closing mount and unmount
/// just that subtree (the content is built in a scope of its own and disposed
/// on close), so the rest of the window is neither re-evaluated nor diffed.
///
/// A modal owns the keyboard and the pointer: the backdrop takes every click
/// (`on_close` runs on one when `close_on_backdrop`), Tab and Shift+Tab cycle
/// inside the panel, keyboard focus moves into it when it opens and returns to
/// where it was when it closes, window-scoped shortcuts are suspended, and
/// Escape calls `on_close` when `close_on_escape`. `on_close` should clear
/// the signal `open` reads. Returns the ID of the panel.
pub fn Runtime::bind_modal(
  self : Runtime,
  layer_id : Int32,
  open : () -> Bool,
  content : () -> Array[Element],
  on_close~ : () -> Unit = fn() { () },
  close_on_backdrop~ : Bool = true,
  close_on_escape~ : Bool = true,
  backdrop~ : Color = modal_backdrop_color,
  panel_style~ : Style = modal_panel_style(),
) -> Int32 {
  let cond = Memo::new(self, open)
  let backdrop_id = self.new_id()
  let panel_id = self.new_id()
  self.bind_style(layer_id, fn() {
    if cond.get() {
      overlay_layer_open_style(true)
    } else {
      overlay_layer_closed_style()
    }
  })
  self.bind_overlay_children(layer_id, cond, fn() {
    if close_on_backdrop {
      self.on_click(backdrop_id, on_close)
    }
    [
      column(
        backdrop_id,
        [],
        style=backdrop_style(backdrop),
        interactive=interact_click,
      ),
      column(panel_id, content(), style=panel_style),
    ]
  })
  self.register_overlay({
    kind: overlay_modal,
    layer_id,
    panel_id,
    anchor_id: 0,
    is_open: fn() { cond.peek() },
    on_close,
    close_on_escape,
    autofocus: true,
    placement: Bottom,
    offset: 0,
    pos: Signal::new(self, None),
    open: false,
    seq: 0,
    restore: 0,
  })
  panel_id
}

///|
/// Hold `build()` as the children of `layer_id` while `cond` is true, in a
/// scope of its own that is disposed when it turns false (the machinery of
/// `show`, shared by the overlays).
fn Runtime::bind_overlay_children(
  self : Runtime,
  layer_id : Int32,
  cond : Memo[Bool],
  build : () -> Array[Element],
) -> Unit {
  let branch : Ref[Owner?] = Ref(None)
  self.on_cleanup(fn() {
    match branch.val {
      Some(o) => o.dispose()
      None => ()
    }
    branch.val = None
  })
  self.bind_children(layer_id, fn() {
    let c = cond.get()
    match branch.val {
      Some(o) => o.dispose()
      None => ()
    }
    branch.val = None
    if c {
      let (els, owner) = self.detached(build)
      branch.val = Some(owner)
      els
    } else {
      []
    }
  })
}

///|
/// Make the closed layer `layer_id` a popover anchored to element `anchor_id`:
/// while `open()` is true it shows `content()` in a panel placed on the
/// anchor's `placement` side (see `place_floating`: it flips to the other side
/// and is clamped inside the window when it does not fit, and follows the
/// anchor when the layout moves it). It light-dismisses: a click outside the
/// panel (when `close_on_outside`; the click only dismisses, it does not
/// reach what lies below) and Escape (when `close_on_escape`) call
/// `on_close`, which should clear the signal `open` reads. With `autofocus`
/// the first focusable node of the panel takes keyboard focus when it opens.
/// Returns the ID of the panel.
pub fn Runtime::bind_popover(
  self : Runtime,
  layer_id : Int32,
  anchor_id : Int32,
  open : () -> Bool,
  content : () -> Array[Element],
  on_close~ : () -> Unit = fn() { () },
  placement~ : Placement = Bottom,
  offset~ : Int32 = 6,
  close_on_outside~ : Bool = true,
  close_on_escape~ : Bool = true,
  autofocus~ : Bool = false,
  panel_style~ : Style = popover_panel_style(),
) -> Int32 {
  let cond = Memo::new(self, open)
  let backdrop_id = self.new_id()
  let panel_id = self.new_id()
  let pos : Signal[(Int32, Int32)?] = Signal::new(self, None)
  self.bind_style(layer_id, fn() {
    if cond.get() {
      overlay_layer_open_style(false)
    } else {
      overlay_layer_closed_style()
    }
  })
  self.bind_style(panel_id, fn() { float_style(panel_style, pos.get()) })
  self.bind_overlay_children(layer_id, cond, fn() {
    let kids : Array[Element] = []
    if close_on_outside {
      self.on_click(backdrop_id, on_close)
      kids.push(
        column(
          backdrop_id,
          [],
          style={ ..Style::new(), position: Absolute, inset: full_inset(), },
          interactive=interact_click,
        ),
      )
    }
    kids.push(column(panel_id, content(), style=float_style(panel_style, None)))
    kids
  })
  self.register_overlay({
    kind: overlay_popover,
    layer_id,
    panel_id,
    anchor_id,
    is_open: fn() { cond.peek() },
    on_close,
    close_on_escape,
    autofocus,
    placement,
    offset,
    pos,
    open: false,
    seq: 0,
    restore: 0,
  })
  panel_id
}

///|
/// Give element `target_id` a tooltip: after the pointer rests on it for
/// `delay_ms` (a host timer, so no polling), or at once when it gets keyboard
/// focus, the closed layer `layer_id` shows a small bubble with `text()` on
/// the `placement` side of the target (flipped and clamped like a popover).
/// It is dismissed when the pointer leaves or presses the target, when the
/// target loses focus, on Escape and when the window is deactivated. An
/// empty text shows nothing. The target needs no handler of its own (an
/// existing `on_hover` stays); give a container `focusable` for the focus
/// case. Returns the ID of the bubble.
pub fn Runtime::bind_tooltip(
  self : Runtime,
  layer_id : Int32,
  target_id : Int32,
  text : () -> String,
  delay_ms~ : Int32 = 500,
  placement~ : Placement = Bottom,
  offset~ : Int32 = 6,
  bubble_style~ : Style = tooltip_panel_style(),
) -> Int32 {
  let visible : Signal[Bool] = Signal::new(self, false)
  let cond = Memo::new(self, fn() { visible.get() && text() != "" })
  let bubble_id = self.new_id()
  let label_id = self.new_id()
  let pos : Signal[(Int32, Int32)?] = Signal::new(self, None)
  self.bind_style(layer_id, fn() {
    if cond.get() {
      overlay_layer_open_style(false)
    } else {
      overlay_layer_closed_style()
    }
  })
  self.bind_style(bubble_id, fn() { float_style(bubble_style, pos.get()) })
  self.bind_overlay_children(layer_id, cond, fn() {
    let l = label(label_id, "")
    self.bind_text(label_id, text)
    [column(bubble_id, [l], style=float_style(bubble_style, None))]
  })
  // The pointer / focus triggers. `epoch` invalidates a pending timer.
  let epoch : Ref[Int32] = Ref(0)
  let hovered : Ref[Bool] = Ref(false)
  let hide = fn() {
    epoch.val = epoch.val + 1
    visible.set(false)
  }
  let show_after = fn(delay : Int32) {
    epoch.val = epoch.val + 1
    let mine = epoch.val
    if delay <= 0 {
      visible.set(true)
    } else {
      ignore(
        self.set_timeout(delay, fn() {
          if epoch.val == mine && hovered.val {
            visible.set(true)
          }
        }),
      )
    }
  }
  self.observe_node(
    target_id,
    hover=fn(entered) {
      hovered.val = entered
      if entered {
        show_after(delay_ms)
      } else {
        hide()
      }
    },
    press=fn(down) {
      if down {
        hide()
      }
    },
    focus=fn(gained) {
      if gained {
        hovered.val = true
        show_after(0)
      } else {
        hovered.val = false
        hide()
      }
    },
  )
  self.register_overlay({
    kind: overlay_tooltip,
    layer_id,
    panel_id: bubble_id,
    anchor_id: target_id,
    is_open: fn() { cond.peek() },
    on_close: hide,
    close_on_escape: true,
    autofocus: false,
    placement,
    offset,
    pos,
    open: false,
    seq: 0,
    restore: 0,
  })
  bubble_id
}

///|
/// The overlay that is on top: the open one that opened last and wants
/// `want` (a predicate on it).
fn Runtime::top_overlay(
  self : Runtime,
  want : (OverlayReg) -> Bool,
) -> OverlayReg? {
  let mut best : OverlayReg? = None
  for r in self.reactive.overlays {
    if r.open && want(r) {
      match best {
        Some(b) => if r.seq > b.seq { best = Some(r) }
        None => best = Some(r)
      }
    }
  }
  best
}

///|
/// The window-space rectangle `(x, y, width, height)` of element `id` as
/// placed, accounting for the scroll containers above it.
fn[H, A] Session::window_rect(
  self : Session[H, A],
  id : Int32,
) -> (Int32, MountedWindow, (Int32, Int32, Int32, Int32))? {
  let (win_id, mw, path) = match find_mounted(self.mounted, id) {
    Some(found) => found
    None => return None
  }
  let f = match mw.placer.frames.get(id) {
    Some(f) => f
    None => return None
  }
  let mut x = f.x
  let mut y = f.y
  // Walk up: a scroll container's descendants are in its content space.
  let mut node = mw.win.root
  let scrolls : Array[Int32] = []
  for i = 0; i < path.length() - 1; i = i + 1 {
    if i > 0 {
      match node.children.search_by(fn(c) { c.id == path[i] }) {
        Some(k) => node = node.children[k]
        None => break
      }
    }
    if node.kind == kind_scroll {
      scrolls.push(node.id)
    }
  }
  let mut j = scrolls.length() - 1
  while j >= 0 {
    let sid = scrolls[j]
    match mw.placer.frames.get(sid) {
      Some(sf) => {
        let (ox, oy) = match self.scroll_offsets.get(sid) {
          Some(o) => o
          None => (0, 0)
        }
        x = x + sf.x - ox
        y = y + sf.y - oy
      }
      None => ()
    }
    j = j - 1
  }
  Some((win_id, mw, (x, y, f.width, f.height)))
}

///|
/// Compute where the open popovers and tooltips go, from the anchor's and the
/// panel's placed frames, and move the ones that are elsewhere. True when a
/// position changed (a commit is pending then).
fn[H : Host, A] Session::place_floats(self : Session[H, A]) -> Bool {
  let mut changed = false
  for r in self.runtime.reactive.overlays.copy() {
    if !r.open || r.kind == overlay_modal {
      continue
    }
    let (_, _, panel) = match self.window_rect(r.panel_id) {
      Some(p) => p
      None => continue
    }
    let (win_id, _, anchor) = match self.window_rect(r.anchor_id) {
      Some(a) => a
      None => continue
    }
    let (_, _, layer) = match self.window_rect(r.layer_id) {
      Some(l) => l
      None => continue
    }
    let viewport = if win_id == 0 {
      self.host.viewport()
    } else {
      self.host.window_viewport(win_id)
    }
    let (x, y, _) = place_floating(
      anchor,
      (panel.2, panel.3),
      viewport,
      r.placement,
      offset=r.offset,
    )
    let rel = (x - layer.0, y - layer.1)
    if r.pos.peek() != Some(rel) {
      r.pos.set(Some(rel))
      changed = true
    }
  }
  changed
}

///|
/// Track which overlays opened or closed since the last call and manage
/// keyboard focus for them: a modal (or an `autofocus` popover) moves focus
/// to the first focusable node in its panel on open and gives it back on
/// close; a closed floating panel forgets its position.
fn[H : Host, A] Session::sync_overlays(
  self : Session[H, A],
) -> Result[Unit, RunError] {
  let rt = self.runtime
  if rt.reactive.overlays.length() == 0 {
    return Ok(())
  }
  let patches : Array[Patch] = []
  for r in rt.reactive.overlays.copy() {
    let now = (r.is_open)()
    if now == r.open {
      continue
    }
    r.open = now
    if now {
      rt.reactive.overlay_seq = rt.reactive.overlay_seq + 1
      r.seq = rt.reactive.overlay_seq
      if r.kind == overlay_modal || (r.kind == overlay_popover && r.autofocus) {
        r.restore = self.focused
        let target = match find_mounted(self.mounted, r.panel_id) {
          Some((_, mw, _)) => first_focus_within(mw.win.root, r.panel_id)
          None => 0
        }
        if target != 0 {
          patches.push(Focus(target))
        } else if r.kind == overlay_modal && self.focused != 0 {
          // Nothing to focus inside: keep the page behind from taking keys.
          patches.push(Blur)
        }
      }
    } else {
      if r.kind != overlay_modal {
        r.pos.set(None)
      }
      if r.kind == overlay_modal || (r.kind == overlay_popover && r.autofocus) {
        let back = r.restore
        r.restore = 0
        if self.can_take_focus(back) {
          patches.push(Focus(back))
        } else if self.focused != 0 &&
          find_mounted(self.mounted, self.focused) is None {
          // The focused node went with the panel.
          self.focused = 0
        }
      }
    }
  }
  if patches.length() > 0 && !self.host.apply(patches) {
    return self.fail(BatchRejected)
  }
  Ok(())
}

///|
/// Whether node `id` is mounted and takes keyboard focus.
fn[H, A] Session::can_take_focus(self : Session[H, A], id : Int32) -> Bool {
  if id == 0 {
    return false
  }
  match find_mounted(self.mounted, id) {
    Some((_, mw, path)) =>
      match find_in_path(mw.win.root, path) {
        Some(n) => is_tab_stop(n)
        None => false
      }
    None => false
  }
}

///|
/// The panel of the topmost open modal (the focus trap), or `0`.
fn[H, A] Session::trap_panel(self : Session[H, A]) -> Int32 {
  match self.runtime.top_overlay(fn(r) { r.kind == overlay_modal }) {
    Some(r) => r.panel_id
    None => 0
  }
}

///|
/// Whether node `id` is inside the subtree of `panel_id` in window `mw`.
fn node_inside(mw : MountedWindow, panel_id : Int32, id : Int32) -> Bool {
  match find_node(mw.win.root, panel_id) {
    Some(p) => tree_contains(p, id)
    None => false
  }
}
