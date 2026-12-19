///|
/// The sort state of a table column: not sorted, ascending, descending.
#derive(Eq, Debug)
pub(all) enum SortDir {
  SortNone
  SortAsc
  SortDesc
}

///|
/// The next state when a column header is clicked: none, ascending,
/// descending, none again.
pub fn SortDir::next(self : SortDir) -> SortDir {
  match self {
    SortNone => SortAsc
    SortAsc => SortDesc
    SortDesc => SortNone
  }
}

///|
/// A column of a `table_element`: `key` names it for sorting, `cell` and
/// `on_resize`; `head_id` is its clickable header cell, `label_id` the title
/// in it and `grip_id` the handle on its right edge that drags the width.
pub(all) struct TableColumn {
  key : String
  title : String
  width : Double
  min_width : Double
  sortable : Bool
  align : TextAlignment
  head_id : Int32
  label_id : Int32
  grip_id : Int32
}

///|
pub fn TableColumn::new(
  key : String,
  title : String,
  head_id : Int32,
  label_id : Int32,
  grip_id : Int32,
  width~ : Double = 120.0,
  min_width~ : Double = 40.0,
  sortable~ : Bool = false,
  align~ : TextAlignment = TextAlignment::Start,
) -> TableColumn {
  { key, title, width, min_width, sortable, align, head_id, label_id, grip_id, }
}

///|
fn with_alpha(c : Color, a : Int32) -> Color {
  { ..c, a, }
}

///|
fn table_cell_style(col : TableColumn, width : Double, last : Bool) -> Style {
  {
    ..Style::new(),
    width: px(width),
    flex_shrink: 0.0,
    flex_grow: if last {
      1.0
    } else {
      0.0
    },
    align_items: @taffy.AlignItems::center(),
    overflow: { x: Hidden, y: Hidden, },
    visual: { ..VisualStyle::new(), text_align: Some(col.align), },
  }
}

///|
fn table_head_style(col : TableColumn, width : Double, last : Bool) -> Style {
  { ..table_cell_style(col, width, last), padding: edges(left=8.0), }
}

///|
fn table_header_row_style(header_height : Double, gutter : Double) -> Style {
  {
    ..Style::new(),
    height: Length(header_height),
    flex_shrink: 0.0,
    border: edges(bottom=1.0),
    padding: edges(right=gutter),
    visual: {
      ..VisualStyle::new(),
      border_color: Some(ThemePalette::of(Light).border),
    },
  }
}

///|
/// The skeleton of a data table for `view`: container `id` (it takes keyboard
/// focus: click a row or Tab to it, then Up / Down / PageUp / PageDown /
/// Home / End move the selection and Enter activates it), a header row
/// `header_id` with one cell per column, and a virtualized body (the `scroll`
/// container `body_id` over the column `inner_id`, as `virtual_list_element`).
/// `style` is the container's (give it a size). Bind it with
/// `Runtime::bind_table`.
pub fn table_element(
  id : Int32,
  header_id : Int32,
  body_id : Int32,
  inner_id : Int32,
  columns : Array[TableColumn],
  header_height~ : Double = 30.0,
  style~ : Style = Style::new(),
  cursor~ : String = "",
) -> Element {
  let heads : Array[Element] = []
  for i in 0..<columns.length() {
    let c = columns[i]
    heads.push(
      row(
        c.head_id,
        [
          label(c.label_id, c.title, style={
            ..Style::new(),
            flex_grow: 1.0,
            flex_shrink: 1.0,
            min_width: Length(0.0),
            visual: {
              ..VisualStyle::new(),
              font_weight: Some(Bold),
              text_align: Some(c.align),
            },
          }),
          column(
            c.grip_id,
            [],
            style={
              ..Style::new(),
              width: Length(7.0),
              height: pct(1.0),
              flex_shrink: 0.0,
            },
            cursor=cursor_ew_resize,
          ),
        ],
        style=table_head_style(c, c.width, i == columns.length() - 1),
        cursor=if c.sortable { cursor_pointer } else { "" },
        hover_style=if c.sortable {
          Some({
            ..VisualStyle::new(),
            background_color: Some(Color::rgba(128, 128, 128, 36)),
          })
        } else {
          None
        },
      ),
    )
  }
  column(
    id,
    [
      row(header_id, heads, style=table_header_row_style(header_height, 0.0)),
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
/// A stable merge sort: equal elements keep their order (sorting by a column
/// and then by another keeps the first order among ties).
fn[T] stable_sort(items : Array[T], cmp : (T, T) -> Int32) -> Array[T] {
  let n = items.length()
  let mut src = items.copy()
  let mut dst = items.copy()
  let mut width = 1
  while width < n {
    let mut lo = 0
    while lo < n {
      let mid = if lo + width < n { lo + width } else { n }
      let hi = if lo + 2 * width < n { lo + 2 * width } else { n }
      let mut a = lo
      let mut b = mid
      let mut k = lo
      while a < mid && b < hi {
        if cmp(src[b], src[a]) < 0 {
          dst[k] = src[b]
          b += 1
        } else {
          dst[k] = src[a]
          a += 1
        }
        k += 1
      }
      while a < mid {
        dst[k] = src[a]
        a += 1
        k += 1
      }
      while b < hi {
        dst[k] = src[b]
        b += 1
        k += 1
      }
      lo = hi
    }
    let tmp = src
    src = dst
    dst = tmp
    width = width * 2
  }
  src
}

///|
/// The state and controls of a table bound with `Runtime::bind_table`.
pub struct TableHandle[K] {
  priv columns : Array[TableColumn]
  priv widths : Array[Signal[Double]]
  priv list : VirtualListHandle[K]
  priv count : () -> Int32
  priv selected_now : () -> K?
  priv select_key : (K) -> Unit
  priv index_of : (K) -> Int32
  priv key_at : (Int32) -> K?
  priv sort_now : () -> (String, SortDir)
  priv sort_set : (String, SortDir) -> Unit
}

///|
/// The number of rows shown (after sorting).
pub fn[K] TableHandle::row_count(self : TableHandle[K]) -> Int32 {
  (self.count)()
}

///|
/// The key of the selected row, if any.
pub fn[K] TableHandle::selected(self : TableHandle[K]) -> K? {
  (self.selected_now)()
}

///|
/// Select the row with `key` (the same as a click: `on_select` is called).
pub fn[K] TableHandle::select(self : TableHandle[K], key : K) -> Unit {
  (self.select_key)(key)
}

///|
/// The position of the row with `key` in the table as shown (`-1` if absent).
pub fn[K] TableHandle::index_of(self : TableHandle[K], key : K) -> Int32 {
  (self.index_of)(key)
}

///|
/// The key of the row shown at position `index`.
pub fn[K] TableHandle::key_at(self : TableHandle[K], index : Int32) -> K? {
  (self.key_at)(index)
}

///|
/// The sorted column key (`""` when none) and its direction.
pub fn[K] TableHandle::sort_state(self : TableHandle[K]) -> (String, SortDir) {
  (self.sort_now)()
}

///|
/// Sort by the column `key` in direction `dir` (`SortNone` clears it).
pub fn[K] TableHandle::set_sort(
  self : TableHandle[K],
  key : String,
  dir : SortDir,
) -> Unit {
  (self.sort_set)(key, dir)
}

///|
/// The width of column `key` in pixels (`0.0` for an unknown column).
pub fn[K] TableHandle::column_width(
  self : TableHandle[K],
  key : String,
) -> Double {
  for i in 0..<self.columns.length() {
    if self.columns[i].key == key {
      return self.widths[i].peek()
    }
  }
  0.0
}

///|
/// Set the width of column `key` (clamped to its `min_width`).
pub fn[K] TableHandle::set_column_width(
  self : TableHandle[K],
  key : String,
  width : Double,
) -> Unit {
  for i in 0..<self.columns.length() {
    if self.columns[i].key == key {
      let m = self.columns[i].min_width
      self.widths[i].set(if width < m { m } else { width })
    }
  }
}

///|
/// Scroll the table so that the row at `index` is visible.
pub fn[K] TableHandle::scroll_to_row(
  self : TableHandle[K],
  index : Int32,
  align~ : ScrollAlign = ScrollNearest,
) -> Unit {
  self.list.scroll_to_index(index, align~)
}

///|
/// The handle of the virtualized body (mounted rows, extent).
pub fn[K] TableHandle::list(self : TableHandle[K]) -> VirtualListHandle[K] {
  self.list
}

///|
/// Make a table skeleton (`table_element`) work: a sortable, resizable,
/// virtualized data grid.
///
/// - Rows: `rows()` are shown through `row_key` (the identity of a row, kept
///   across updates and sorting). Only the rows near the viewport are mounted,
///   so 10,000+ rows cost a viewport's worth of native nodes, like
///   `bind_virtual_list`; `row_height` pixels each.
/// - Cells: `cell(row, column_key)` is the text of a cell (bound: a changed
///   row updates its labels in place). `render_cell(row, column_key)` may
///   return a custom element for a cell (`None`: the text cell); the element is
///   given the width of the column.
/// - Sorting: clicking a sortable column's header cycles none, ascending,
///   descending (`SortDir::next`) and calls `on_sort(column_key, dir)`. With
///   `compare(a, b, column_key)` the table also sorts the rows itself (stable;
///   `SortDesc` reverses the comparison); without it only the indicator
///   (a triangle after the title) and `on_sort` change and the app orders
///   `rows()`. `sort` (a reader) makes the state controlled.
/// - Resizing: the grip on the right edge of a header cell drags the column's
///   width (`PointerDragged`), never below its `min_width`; `on_resize(key,
///   width)` follows. The last column also fills any space left.
/// - Selection: a click selects a row (`selected` makes it controlled and
///   `on_select(key)` reports it), a double click or Enter calls
///   `on_activate(key)`. The table is focusable; Up / Down move the selection
///   by a row, PageUp / PageDown by a page, Home / End to the ends, scrolling
///   to keep it in view. The selected row is painted with the theme's accent,
///   a hovered one lighter; none of this relayouts anything.
pub fn[T : Eq, K : Hash + Eq] Runtime::bind_table(
  self : Runtime,
  id : Int32,
  header_id : Int32,
  body_id : Int32,
  inner_id : Int32,
  columns : Array[TableColumn],
  rows : () -> Array[T],
  row_key : (T) -> K,
  cell : (T, String) -> String,
  render_cell? : (() -> T, String) -> Element?,
  compare? : (T, T, String) -> Int32,
  sort? : () -> (String, SortDir),
  on_sort? : (String, SortDir) -> Unit,
  selected? : () -> K?,
  on_select? : (K) -> Unit,
  on_activate? : (K) -> Unit,
  on_resize? : (String, Double) -> Unit,
  row_height~ : Double = 28.0,
  overscan~ : Int32 = 4,
  viewport~ : Int32 = 600,
) -> TableHandle[K] {
  let ncols = columns.length()
  let widths : Array[Signal[Double]] = columns.map(fn(c) {
    Signal::new(self, c.width)
  })
  let own_sort : Signal[(String, SortDir)] = Signal::new(self, ("", SortNone))
  let own_selected : Signal[K?] = Signal::new(self, None)
  let current_sort = fn() {
    match sort {
      Some(f) => f()
      None => own_sort.get()
    }
  }
  let current_selected = fn() {
    match selected {
      Some(f) => f()
      None => own_selected.get()
    }
  }
  // the rows as shown: sorted by the active column when a comparer is given
  let shown : Memo[Array[T]] = Memo::new_with(
    self,
    fn() {
      let all = rows()
      let (key, dir) = current_sort()
      match compare {
        Some(cmp) if dir != SortNone && key != "" =>
          stable_sort(all, fn(a, b) {
            let c = cmp(a, b, key)
            if dir == SortDesc {
              -c
            } else {
              c
            }
          })
        _ => all
      }
    },
    fn(_, _) { false },
  )
  let index_of = fn(k : K) -> Int32 {
    let all = shown.peek()
    for i in 0..<all.length() {
      if row_key(all[i]) == k {
        return i
      }
    }
    -1
  }
  let key_at = fn(i : Int32) -> K? {
    let all = shown.peek()
    if i >= 0 && i < all.length() {
      Some(row_key(all[i]))
    } else {
      None
    }
  }
  let set_selected = fn(k : K) {
    match selected {
      Some(_) => ()
      None => own_selected.set(Some(k))
    }
    match on_select {
      Some(f) => f(k)
      None => ()
    }
  }
  // header: widths, titles with the sort indicator, clicks, resize grips
  let head_w : Signal[Int32] = Signal::new(self, 0)
  let inner_w : Signal[Int32] = Signal::new(self, 0)
  self.on_frame(header_id, fn(w, _) { head_w.set(w) })
  self.on_frame(inner_id, fn(w, _) { inner_w.set(w) })
  for i in 0..<ncols {
    let c = columns[i]
    let last = i == ncols - 1
    self.bind_style(c.head_id, fn() {
      table_head_style(c, widths[i].get(), last)
    })
    self.bind_text(c.label_id, fn() {
      let (k, d) = current_sort()
      if k == c.key {
        match d {
          SortAsc => c.title + " \u{25B2}"
          SortDesc => c.title + " \u{25BC}"
          SortNone => c.title
        }
      } else {
        c.title
      }
    })
    if c.sortable {
      self.on_click(c.head_id, fn() {
        let (k, d) = current_sort()
        let next = if k == c.key { d.next() } else { SortAsc }
        match sort {
          Some(_) => ()
          None =>
            own_sort.set((if next == SortNone { "" } else { c.key }, next))
        }
        match on_sort {
          Some(f) => f(c.key, next)
          None => ()
        }
      })
    }
    let start_w : Ref[Double] = Ref(c.width)
    self.on_press(c.grip_id, fn(down) {
      if down {
        start_w.val = widths[i].peek()
      }
    })
    self.on_drag(c.grip_id, fn(dx, _) {
      let want = start_w.val + dx.to_double()
      let w = if want < c.min_width { c.min_width } else { want }
      widths[i].set(w)
      match on_resize {
        Some(f) => f(c.key, w)
        None => ()
      }
    })
  }
  // the header is as wide as the scrolled body: the body's scrollbar eats
  // some of the body's width, which the header gives back as padding
  self.bind_style(header_id, fn() {
    let gutter = head_w.get() - inner_w.get()
    table_header_row_style(
      30.0,
      if inner_w.get() > 0 && gutter > 0 {
        gutter.to_double()
      } else {
        0.0
      },
    )
  })
  self.bind_visual_style(header_id, fn() {
    let p = self.palette()
    {
      ..VisualStyle::new(),
      background_color: Some(with_alpha(p.text, 14)),
      border_color: Some(p.border),
    }
  })
  self.bind_visual_style(id, fn() {
    let p = self.palette()
    { ..VisualStyle::new(), border_color: Some(p.border), border_radius: 4.0, }
  })
  self.bind_focus_style(id, fn() {
    Some({ ..VisualStyle::new(), border_color: Some(self.palette().accent), })
  })
  // the body
  let list = self.bind_virtual_list_var(
    body_id,
    inner_id,
    fn() { shown.get() },
    row_key,
    fn(item, _) {
      let rid = self.new_id()
      let cells : Array[Element] = []
      for i in 0..<ncols {
        let c = columns[i]
        let last = i == ncols - 1
        let custom : Element? = match render_cell {
          Some(f) => f(item, c.key)
          None => None
        }
        let cid = match custom {
          Some(el) => {
            // a custom cell sits in a box of the column's width
            let wid = self.new_id()
            self.bind_style(wid, fn() {
              table_cell_style(c, widths[i].get(), last)
            })
            cells.push(
              row(wid, [el], style=table_cell_style(c, widths[i].peek(), last)),
            )
            wid
          }
          None => {
            let lid = self.new_id()
            self.bind_text(lid, fn() { cell(item(), c.key) })
            self.bind_style(lid, fn() {
              {
                ..table_cell_style(c, widths[i].get(), last),
                padding: edges_xy(8.0, 0.0),
              }
            })
            cells.push(
              label(lid, cell(item(), c.key), style={
                ..table_cell_style(c, widths[i].peek(), last),
                padding: edges_xy(8.0, 0.0),
              }),
            )
            lid
          }
        }
        ignore(cid)
      }
      self.bind_visual_style(rid, fn() {
        let p = self.palette()
        let k = row_key(item())
        if current_selected() == Some(k) {
          {
            ..VisualStyle::new(),
            background_color: Some(with_alpha(p.accent, 80)),
          }
        } else {
          VisualStyle::new()
        }
      })
      self.on_click(rid, fn() {
        set_selected(row_key(item()))
        self.focus(id)
      })
      self.on_double_click(rid, fn() {
        match on_activate {
          Some(f) => f(row_key(item()))
          None => ()
        }
      })
      row(
        rid,
        cells,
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
  // keyboard
  let move_to = fn(i : Int32) {
    let n = shown.peek().length()
    if n > 0 {
      let j = if i < 0 { 0 } else if i >= n { n - 1 } else { i }
      match key_at(j) {
        Some(k) => {
          set_selected(k)
          list.scroll_to_index(j, align=ScrollNearest)
        }
        None => ()
      }
    }
  }
  let current_index = fn() -> Int32 {
    match self.untrack(current_selected) {
      Some(k) => index_of(k)
      None => -1
    }
  }
  let page = fn() -> Int32 {
    let p = list.viewport_height() /
      (if row_height < 1.0 { 1 } else { row_height.to_int() })
    if p < 1 {
      1
    } else {
      p
    }
  }
  let step = fn(delta : Int32) {
    let cur = current_index()
    if cur < 0 {
      move_to(if delta > 0 { 0 } else { shown.peek().length() - 1 })
    } else {
      move_to(cur + delta)
    }
  }
  ignore(self.on_key(id, "ArrowDown", fn() { step(1) }))
  ignore(self.on_key(id, "ArrowUp", fn() { step(-1) }))
  ignore(self.on_key(id, "PageDown", fn() { step(page()) }))
  ignore(self.on_key(id, "PageUp", fn() { step(-page()) }))
  ignore(self.on_key(id, "Home", fn() { move_to(0) }))
  ignore(self.on_key(id, "End", fn() { move_to(shown.peek().length() - 1) }))
  ignore(
    self.on_key(id, "Enter", fn() {
      match self.untrack(current_selected) {
        Some(k) =>
          match on_activate {
            Some(f) => f(k)
            None => ()
          }
        None => ()
      }
    }),
  )
  {
    columns,
    widths,
    list,
    count: fn() { shown.peek().length() },
    selected_now: fn() { self.untrack(current_selected) },
    select_key: fn(k) { set_selected(k) },
    index_of,
    key_at,
    sort_now: fn() { self.untrack(current_sort) },
    sort_set: fn(k, d) {
      match sort {
        Some(_) => ()
        None => own_sort.set((if d == SortNone { "" } else { k }, d))
      }
      match on_sort {
        Some(f) => f(k, d)
        None => ()
      }
    },
  }
}
