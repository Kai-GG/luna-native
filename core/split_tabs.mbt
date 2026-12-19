///|
/// The divider of a split pane at rest, hovered and dragged.
let divider_rest : Color = Color::rgb(200, 200, 204)

///|
let divider_hover : Color = Color::rgb(150, 150, 158)

///|
let divider_drag : Color = Color::rgb(90, 130, 220)

///|
/// The divider while it has keyboard focus (protocol v10).
let divider_focus : Color = Color::rgb(60, 110, 220)

///|
fn divider_visual(c : Color) -> VisualStyle {
  { ..VisualStyle::new(), background_color: Some(c), }
}

///|
/// The skeleton of a resizable split pane for `view`: container `id` (a row
/// when `horizontal`, a column otherwise) with `first`, a draggable divider
/// and `second`. Each pane sits in a wrapper column (`first_id`,
/// `second_id`) whose share of the space `Runtime::bind_split_pane` keeps in
/// step with the divider; `style` is the container's (give it a size).
/// Children that should fill their pane need `flex_grow: 1`.
pub fn split_pane_element(
  id : Int32,
  first_id : Int32,
  divider_id : Int32,
  second_id : Int32,
  first : Array[Element],
  second : Array[Element],
  horizontal~ : Bool = true,
  divider_size~ : Double = 6.0,
  initial_ratio~ : Double = 0.5,
  min_first~ : Double = 0.0,
  min_second~ : Double = 0.0,
  style~ : Style = Style::new(),
  cursor~ : String = "",
  keyboard~ : Bool = true,
) -> Element {
  let dir = if horizontal { FlexDirection::Row } else { FlexDirection::Column }
  let (a, b) = split_grow(initial_ratio)
  let divider_style : Style = if horizontal {
    { ..Style::new(), width: px(divider_size), flex_shrink: 0.0, }
  } else {
    { ..Style::new(), height: px(divider_size), flex_shrink: 0.0, }
  }
  let container = { ..style, flex_direction: Some(dir), }
  let make = fn(wid, kids, grow, min) -> Element {
    column(wid, kids, style=pane_style(horizontal, grow, min))
  }
  row(
    id,
    [
      make(first_id, first, a, min_first),
      column(
        divider_id,
        [],
        style={ ..divider_style, visual: divider_visual(divider_rest), },
        cursor=if horizontal { cursor_ew_resize } else { cursor_ns_resize },
        hover_style=Some(divider_visual(divider_hover)),
        pressed_style=Some(divider_visual(divider_drag)),
        focusable=keyboard,
        focus_style=if keyboard {
          Some(divider_visual(divider_focus))
        } else {
          None
        },
      ),
      make(second_id, second, b, min_second),
    ],
    style=container,
    cursor~,
  )
}

///|
fn split_grow(ratio : Double) -> (Double, Double) {
  let r = if ratio != ratio || ratio < 0.0001 {
    0.0001
  } else if ratio > 0.9999 {
    0.9999
  } else {
    ratio
  }
  (r * 1000.0, (1.0 - r) * 1000.0)
}

///|
fn pane_style(horizontal : Bool, grow : Double, min : Double) -> Style {
  let base : Style = {
    ..Style::new(),
    flex_grow: grow,
    flex_shrink: 1.0,
    flex_basis: px(0.0),
    overflow: { x: Hidden, y: Hidden, },
  }
  if horizontal {
    { ..base, min_width: Length(min), min_height: Length(0.0), }
  } else {
    { ..base, min_height: Length(min), min_width: Length(0.0), }
  }
}

///|
/// The pixel size the first pane gets when `avail` pixels are shared: `want`
/// clamped so that the first pane keeps `min_first` and the second keeps
/// `min_second` (the minimum of the first wins when both cannot be kept).
pub fn split_clamp(
  want : Double,
  avail : Double,
  min_first : Double,
  min_second : Double,
) -> Double {
  let hi = avail - min_second
  let mut v = want
  if v > hi {
    v = hi
  }
  if v < min_first {
    v = min_first
  }
  if v < 0.0 {
    v = 0.0
  }
  v
}

///|
/// Make a split pane (built by `split_pane_element`) work: the panes share the
/// space in `ratio : first / (first + second)`, the divider drags the ratio
/// (`PointerDragged`, kept inside `min_first` / `min_second`, in pixels), a
/// double click on it restores `initial_ratio`.
///
/// Uncontrolled by default: the pane keeps its own ratio, starting at
/// `initial_ratio`. Pass `ratio` (a reader of your own signal) to control it:
/// the divider then only calls `on_resize` with the ratio the user asks for
/// and you decide what to do with it. `on_resize` is also called for an
/// uncontrolled pane. The ratio is applied as flex weights, so dragging
/// relayouts the two panes only and sends no patch; sizes are read back with
/// `on_frame`.
///
/// Keyboard (protocol v10): the divider takes keyboard focus (click it or Tab
/// to it; `split_pane_element(keyboard=false)` opts out) and then ArrowLeft /
/// ArrowRight (ArrowUp / ArrowDown for a vertical pane) move it by `key_step`
/// pixels, Shift plus an arrow by `key_step_large`, Home / End send it to the
/// smallest / largest first pane the minimums allow. All of them go through
/// the same clamping and `on_resize` as a drag.
pub fn Runtime::bind_split_pane(
  self : Runtime,
  id : Int32,
  first_id : Int32,
  divider_id : Int32,
  second_id : Int32,
  horizontal~ : Bool = true,
  initial_ratio~ : Double = 0.5,
  ratio? : () -> Double,
  on_resize? : (Double) -> Unit,
  min_first~ : Double = 0.0,
  min_second~ : Double = 0.0,
  key_step~ : Int32 = 16,
  key_step_large~ : Int32 = 64,
) -> Unit {
  ignore(id)
  let own : Signal[Double] = Signal::new(self, initial_ratio)
  let current : () -> Double = match ratio {
    Some(f) => f
    None => fn() { own.get() }
  }
  let first_px : Ref[Int32] = Ref(0)
  let second_px : Ref[Int32] = Ref(0)
  let start_px : Ref[Int32] = Ref(0)
  let pick = fn(w : Int32, h : Int32) { if horizontal { w } else { h } }
  self.on_frame(first_id, fn(w, h) { first_px.val = pick(w, h) })
  self.on_frame(second_id, fn(w, h) { second_px.val = pick(w, h) })
  self.bind_style(first_id, fn() {
    pane_style(horizontal, split_grow(current()).0, min_first)
  })
  self.bind_style(second_id, fn() {
    pane_style(horizontal, split_grow(current()).1, min_second)
  })
  let apply = fn(r : Double) {
    let r = if r < 0.0 { 0.0 } else if r > 1.0 { 1.0 } else { r }
    match ratio {
      Some(_) => ()
      None => own.set(r)
    }
    match on_resize {
      Some(f) => f(r)
      None => ()
    }
  }
  self.on_press(divider_id, fn(down) { if down { start_px.val = first_px.val } })
  self.on_drag(divider_id, fn(dx, dy) {
    let avail = (first_px.val + second_px.val).to_double()
    if avail > 0.0 {
      let d = pick(dx, dy).to_double()
      let want = start_px.val.to_double() + d
      let first = split_clamp(want, avail, min_first, min_second)
      apply(first / avail)
    }
  })
  self.on_double_click(divider_id, fn() { apply(initial_ratio) })
  // Keyboard: the divider is a focus target (see `split_pane_element`).
  let nudge = fn(delta : Int32) {
    let avail = (first_px.val + second_px.val).to_double()
    if avail > 0.0 {
      let want = first_px.val.to_double() + delta.to_double()
      apply(split_clamp(want, avail, min_first, min_second) / avail)
    }
  }
  let (less, more) = if horizontal {
    ("ArrowLeft", "ArrowRight")
  } else {
    ("ArrowUp", "ArrowDown")
  }
  ignore(self.on_key(divider_id, less, fn() { nudge(-key_step) }))
  ignore(self.on_key(divider_id, more, fn() { nudge(key_step) }))
  ignore(
    self.on_key(divider_id, "Shift+\{less}", fn() { nudge(-key_step_large) }),
  )
  ignore(
    self.on_key(divider_id, "Shift+\{more}", fn() { nudge(key_step_large) }),
  )
  ignore(
    self.on_key(divider_id, "Home", fn() {
      let avail = (first_px.val + second_px.val).to_double()
      if avail > 0.0 {
        apply(split_clamp(0.0, avail, min_first, min_second) / avail)
      }
    }),
  )
  ignore(
    self.on_key(divider_id, "End", fn() {
      let avail = (first_px.val + second_px.val).to_double()
      if avail > 0.0 {
        apply(split_clamp(avail, avail, min_first, min_second) / avail)
      }
    }),
  )
}

///|
/// One tab of a tab bar: `key` names it in `active` / `on_select`; `tab_id` is
/// the clickable tab and `label_id` its text.
pub(all) struct TabItem {
  key : String
  label : String
  tab_id : Int32
  label_id : Int32
}

///|
let tab_accent : Color = Color::rgb(60, 110, 220)

///|
let tab_hover : Color = Color::rgba(128, 128, 128, 40)

///|
fn tab_style() -> Style {
  {
    ..Style::new(),
    padding: edges_xy(14.0, 8.0),
    border: edges(bottom=2.0),
    flex_shrink: 0.0,
  }
}

///|
/// The skeleton of a tab bar for `view`: a row `bar_id` of one clickable
/// tab (`row`, with a hover look and a reserved 2 px bottom border that
/// `Runtime::bind_tabs` paints for the active tab) per item.
pub fn tab_bar_element(
  bar_id : Int32,
  tabs : Array[TabItem],
  style~ : Style = Style::new(),
) -> Element {
  row(
    bar_id,
    tabs.map(fn(t) {
      row(
        t.tab_id,
        [label(t.label_id, t.label)],
        style=tab_style(),
        cursor=cursor_pointer,
        hover_style=Some({
          ..VisualStyle::new(),
          background_color: Some(tab_hover),
        }),
      )
    }),
    style~,
  )
}

///|
/// Make a tab bar (`tab_bar_element`) switch panels: clicking a tab calls
/// `on_select(key)`; the active tab (`active()`) gets the accent underline and
/// bold label, one incremental `SetVisualStyle` each, no layout; the
/// container `panel_id` holds `panel(active())` and rebuilds it (disposing the
/// panel left behind, like `Show`) only when the active key changes. A key
/// without a tab shows nothing.
pub fn Runtime::bind_tabs(
  self : Runtime,
  tabs : Array[TabItem],
  active : () -> String,
  on_select : (String) -> Unit,
  panel_id : Int32,
  panel : (String) -> Array[Element],
) -> Unit {
  let cur = Memo::new(self, active)
  for t in tabs {
    let key = t.key
    self.on_click(t.tab_id, fn() { on_select(key) })
    self.bind_visual_style(t.tab_id, fn() {
      if cur.get() == key {
        { ..VisualStyle::new(), border_color: Some(tab_accent), }
      } else {
        VisualStyle::new()
      }
    })
    self.bind_visual_style(t.label_id, fn() {
      if cur.get() == key {
        { ..VisualStyle::new(), font_weight: Some(Bold), }
      } else {
        VisualStyle::new()
      }
    })
  }
  let branch : Ref[Owner?] = Ref(None)
  self.on_cleanup(fn() {
    match branch.val {
      Some(o) => o.dispose()
      None => ()
    }
    branch.val = None
  })
  self.bind_children(panel_id, fn() {
    let k = cur.get()
    match branch.val {
      Some(o) => o.dispose()
      None => ()
    }
    branch.val = None
    if tabs.any(fn(t) { t.key == k }) {
      let (els, owner) = self.detached(fn() { panel(k) })
      branch.val = Some(owner)
      els
    } else {
      []
    }
  })
}
