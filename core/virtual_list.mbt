///|
/// The skeleton of a virtualized list for `view`: a `scroll` container `id`
/// holding one column `inner_id`, which `Runtime::bind_virtual_list` fills with
/// only the rows near the viewport. `style` is the scroll container's (give it
/// a size: `flex_grow`, a height, ...). The inner column is stretched across
/// the container and is never shrunk, so the scrolled extent is exactly
/// `items * item_height`.
pub fn virtual_list_element(
  id : Int32,
  inner_id : Int32,
  style~ : Style = Style::new(),
  cursor~ : String = "",
) -> Element {
  scroll(
    id,
    [column(inner_id, [], style=virtual_inner_style(0.0, 0.0))],
    style~,
    cursor~,
  )
}

///|
fn virtual_inner_style(top : Double, bottom : Double) -> Style {
  {
    ..Style::new(),
    flex_shrink: 0.0,
    padding: {
      top: Length(top),
      bottom: Length(bottom),
      left: Length(0.0),
      right: Length(0.0),
    },
  }
}

///|
/// The first and one past the last row to mount for a list of `total` rows of
/// `item_height` pixels, scrolled to `scroll_y` in a viewport `viewport`
/// pixels tall, with `overscan` extra rows on each side. Pure: this is the
/// whole windowing rule of `bind_virtual_list`.
pub fn virtual_window(
  total : Int32,
  item_height : Double,
  scroll_y : Int32,
  viewport : Int32,
  overscan : Int32,
) -> (Int32, Int32) {
  if total <= 0 {
    return (0, 0)
  }
  let h = if item_height < 1.0 { 1.0 } else { item_height }
  let vh = viewport.to_double()
  let content = total.to_double() * h
  let max_scroll = if content > vh { content - vh } else { 0.0 }
  let mut y = scroll_y.to_double()
  if y < 0.0 {
    y = 0.0
  }
  if y > max_scroll {
    y = max_scroll
  }
  let first = (y / h).floor().to_int()
  let last = ((y + vh) / h).ceil().to_int()
  let extra = if overscan < 0 { 0 } else { overscan }
  let start = if first - extra < 0 { 0 } else { first - extra }
  let end = if last + extra > total { total } else { last + extra }
  if start >= end {
    // a viewport of 0 px still shows the row at the offset
    let s = if first >= total { total - 1 } else { first }
    (s, s + 1)
  } else {
    (start, end)
  }
}

///|
/// A virtualized list: the `scroll` container `id` (made with
/// `virtual_list_element`) shows `items()` but only mounts the rows near the
/// viewport, so 10,000 items cost about as many native widgets as fit on the
/// screen (plus `overscan` rows on each side).
///
/// Rows are `item_height` logical pixels tall (the row's own height is
/// overridden with it, and it is never shrunk); the inner column `inner_id`
/// is padded above and below by the rows that are not mounted, so the native
/// scrollbar and the scrolled extent (`items().length() * item_height`) match
/// the whole list. The window follows the container's scroll offset
/// (`Event::Scrolled`) and its placed height (`on_frame`, `viewport` is the
/// guess before the first layout). Scrolling or changing `items` creates,
/// disposes and moves only the rows that enter, leave or change position, as
/// `for_each` does (rows are keyed, `render` gets the item and the absolute
/// index as accessors); no view is evaluated and no tree is diffed. Whole
/// pixel `item_height`s keep the extent exact. Row element IDs are the
/// caller's job (`Runtime::new_id`).
pub fn[T : Eq, K : Hash + Eq] Runtime::bind_virtual_list(
  self : Runtime,
  id : Int32,
  inner_id : Int32,
  items : () -> Array[T],
  key : (T) -> K,
  render : (() -> T, () -> Int32) -> Element,
  item_height~ : Double,
  overscan~ : Int32 = 3,
  viewport~ : Int32 = 600,
) -> Unit {
  let scroll_y : Signal[Int32] = Signal::new(self, 0)
  let view_h : Signal[Int32] = Signal::new(self, viewport)
  let total : Memo[Int32] = Memo::new(self, fn() { items().length() })
  let window : Memo[(Int32, Int32)] = Memo::new(self, fn() {
    virtual_window(
      total.get(),
      item_height,
      scroll_y.get(),
      view_h.get(),
      overscan,
    )
  })
  let row_h = if item_height < 1.0 { 1.0 } else { item_height }
  self.on_scroll(id, fn(_, y) { scroll_y.set(y) })
  self.on_frame(id, fn(_, h) { view_h.set(if h > 0 { h } else { viewport }) })
  // `Runtime::scroll_to_index(id, i)` finds this list
  let row_px = row_h.round().to_int()
  self.reactive.list_scrollers[id] = fn(i, align) {
    let n = total.peek()
    if n > 0 {
      let r = if i < 0 { 0 } else if i >= n { n - 1 } else { i }
      match
        scroll_target(align, r * row_px, row_px, scroll_y.peek(), view_h.peek()) {
        Some(y) => self.scroll_to(id, 0, y)
        None => ()
      }
    }
  }
  self.on_cleanup(fn() { self.reactive.list_scrollers.remove(id) })
  self.bind_style(inner_id, fn() {
    let (start, end) = window.get()
    let n = total.get()
    virtual_inner_style(
      start.to_double() * row_h,
      (n - end).to_double() * row_h,
    )
  })
  self.for_each_core(
    inner_id,
    fn() {
      let (start, end) = window.get()
      let all = items()
      let stop = if end > all.length() { all.length() } else { end }
      if start >= stop {
        []
      } else {
        all[start:stop].to_owned()
      }
    },
    key,
    fn(item, index) { [fixed_height(render(item, index), row_h)] },
    fn() { window.peek().0 },
  )
}

///|
/// `row` with a fixed height and no shrinking (the list's rows are exactly
/// `item_height` tall).
fn fixed_height(row : Element, height : Double) -> Element {
  { ..row, style: { ..row.style, height: Length(height), flex_shrink: 0.0, }, }
}

///|
/// Scroll the virtual list `id` so that row `index` is at the top of its
/// viewport (clamped by the host).
pub fn Runtime::scroll_to_row(
  self : Runtime,
  id : Int32,
  index : Int32,
  item_height : Double,
) -> Unit {
  let y = (index.to_double() * item_height).to_int()
  self.scroll_to(id, 0, if y < 0 { 0 } else { y })
}
