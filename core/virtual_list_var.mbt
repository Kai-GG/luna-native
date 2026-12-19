///|
/// How close to the end (pixels) a scroll offset counts as "at the end" for the
/// follow mode of `VirtualListHandle`.
let follow_slack : Int32 = 24

///|
/// Where `VirtualListHandle::scroll_to_index` puts the row: at the top of the
/// viewport (`ScrollStart`), in the middle (`ScrollCenter`), at the bottom (`ScrollEnd`), or
/// only as far as needed to make it fully visible (`Nearest`, which does
/// nothing for a row that already is).
#derive(Eq, Debug)
pub(all) enum ScrollAlign {
  ScrollStart
  ScrollCenter
  ScrollEnd
  ScrollNearest
}

///|
/// The scroll offset that puts a row of `row_h` pixels at `row_top` where
/// `align` says in a viewport of `view_h` pixels now scrolled to `scroll_y`
/// (`None`: leave the scroll alone).
fn scroll_target(
  align : ScrollAlign,
  row_top : Int32,
  row_h : Int32,
  scroll_y : Int32,
  view_h : Int32,
) -> Int32? {
  let y = match align {
    ScrollStart => Some(row_top)
    ScrollEnd => Some(row_top + row_h - view_h)
    ScrollCenter => Some(row_top + row_h / 2 - view_h / 2)
    ScrollNearest =>
      if row_top < scroll_y {
        Some(row_top)
      } else if row_top + row_h > scroll_y + view_h {
        Some(row_top + row_h - view_h)
      } else {
        None
      }
  }
  match y {
    Some(v) => Some(if v < 0 { 0 } else { v })
    None => None
  }
}

///|
/// The controls of a list bound with `Runtime::bind_virtual_list_var`: scroll
/// to a row, change a row's height, follow the end of the list.
pub struct VirtualListHandle[K] {
  priv rt : Runtime
  priv id : Int32
  priv heights : HeightIndex
  priv scroll_y : Signal[Int32]
  priv view_h : Signal[Int32]
  priv window : Memo[(Int32, Int32)]
  priv follow : Ref[Bool]
  /// The offset of the last programmatic scroll: the host's report of it is
  /// not the user scrolling away.
  priv echo : Ref[Int32?]
  priv stick : Signal[Bool]
  priv set_key : (K, Double) -> Unit
  priv clear_key : (K) -> Unit
  priv set_at : (Int32, Double) -> Unit
}

///|
/// The number of rows in the list.
pub fn[K] VirtualListHandle::row_count(self : VirtualListHandle[K]) -> Int32 {
  self.heights.count()
}

///|
/// The height of the whole list in pixels (the scrolled extent).
pub fn[K] VirtualListHandle::total_height(self : VirtualListHandle[K]) -> Int32 {
  self.heights.total()
}

///|
/// The y offset of the top of row `index` (`O(log N)`).
pub fn[K] VirtualListHandle::row_offset(
  self : VirtualListHandle[K],
  index : Int32,
) -> Int32 {
  self.heights.offset(index)
}

///|
/// The current height of row `index` (`0` outside the list).
pub fn[K] VirtualListHandle::row_height(
  self : VirtualListHandle[K],
  index : Int32,
) -> Int32 {
  self.heights.height(index)
}

///|
/// The row at scroll offset `y` (`O(log N)`; `-1` for an empty list).
pub fn[K] VirtualListHandle::row_at(
  self : VirtualListHandle[K],
  y : Int32,
) -> Int32 {
  self.heights.index_at(y)
}

///|
/// The rows that are mounted right now: `[start, end)`.
pub fn[K] VirtualListHandle::mounted_range(
  self : VirtualListHandle[K],
) -> (Int32, Int32) {
  self.window.peek()
}

///|
/// The scroll offset the list was last told about (the host's report, or the
/// offset the app asked for).
pub fn[K] VirtualListHandle::scroll_offset(
  self : VirtualListHandle[K],
) -> Int32 {
  self.scroll_y.peek()
}

///|
/// The placed height of the viewport (the guess until the first layout).
pub fn[K] VirtualListHandle::viewport_height(
  self : VirtualListHandle[K],
) -> Int32 {
  self.view_h.peek()
}

///|
/// Scroll so that row `index` is where `align` says (clamped by the host). The
/// offset comes from the height index, so it is exact however the rows
/// differ in height; no row between needs to exist natively.
pub fn[K] VirtualListHandle::scroll_to_index(
  self : VirtualListHandle[K],
  index : Int32,
  align~ : ScrollAlign = ScrollStart,
) -> Unit {
  let n = self.heights.count()
  if n == 0 {
    return
  }
  let i = if index < 0 { 0 } else if index >= n { n - 1 } else { index }
  match
    scroll_target(
      align,
      self.heights.offset(i),
      self.heights.height(i),
      self.scroll_y.peek(),
      self.view_h.peek(),
    ) {
    Some(y) => {
      self.echo.val = Some(y)
      self.rt.scroll_to(self.id, 0, y)
      self.follow.val = y + self.view_h.peek() >=
        self.heights.total() - follow_slack
    }
    None => ()
  }
}

///|
/// Scroll to the end of the list and follow it from now on: while the list
/// is in follow mode (and `stick_to_bottom` is on), content that is appended
/// or grows keeps the end in view; the user scrolling away stops following,
/// scrolling back to the end resumes it.
pub fn[K] VirtualListHandle::scroll_to_bottom(
  self : VirtualListHandle[K],
) -> Unit {
  self.follow.val = true
  let y = self.heights.total() - self.view_h.peek()
  let y = if y < 0 { 0 } else { y }
  self.echo.val = Some(y)
  self.rt.scroll_to(self.id, 0, y)
}

///|
/// Whether the list is following its end right now (it was scrolled to the end
/// and the user has not scrolled away since).
pub fn[K] VirtualListHandle::is_following(self : VirtualListHandle[K]) -> Bool {
  self.follow.val
}

///|
/// Turn the stick-to-bottom behaviour on or off (it can also be bound with
/// the `stick_to_bottom` reader of `bind_virtual_list_var`).
pub fn[K] VirtualListHandle::set_stick_to_bottom(
  self : VirtualListHandle[K],
  on : Bool,
) -> Unit {
  if on {
    self.follow.val = true
  }
  self.stick.set(on)
}

///|
/// Set the height of row `index` to `height` pixels, e.g. because the message
/// in it grew. Only this row's height binding and the list's padding change:
/// no view is evaluated and the other rows are not touched. The height sticks
/// to the row's key (it survives reordering) until `clear_row_height_of`.
pub fn[K] VirtualListHandle::set_row_height(
  self : VirtualListHandle[K],
  index : Int32,
  height : Double,
) -> Unit {
  (self.set_at)(index, height)
}

///|
/// `set_row_height` for the row with key `key` (does nothing for a key that is
/// not in the list).
pub fn[K] VirtualListHandle::set_row_height_of(
  self : VirtualListHandle[K],
  key : K,
  height : Double,
) -> Unit {
  (self.set_key)(key, height)
}

///|
/// Forget the height set for `key`: the row goes back to its estimate.
pub fn[K] VirtualListHandle::clear_row_height_of(
  self : VirtualListHandle[K],
  key : K,
) -> Unit {
  (self.clear_key)(key)
}

///|
/// A virtualized list whose rows have different heights, and heights that can
/// change: the `scroll` container `id` (made with `virtual_list_element`)
/// mounts only the rows near the viewport, like `bind_virtual_list`, but the
/// window, the padding above and below and every scroll offset come from a
/// `HeightIndex` (a Fenwick tree of row heights), so they cost `O(log N)` at
/// 10,000+ rows.
///
/// A row's height comes, first to last, from: a height set with
/// `VirtualListHandle::set_row_height`, `item_heights()` (one height per
/// row), `estimate_height(index)`, and `default_height`. In the default mode
/// the row is made exactly that tall (its own `height` is overridden and it
/// is never shrunk). With `measure`, a row is instead as tall as its content
/// and the placed height of every mounted row (`on_frame`) is fed back into
/// the index, so rows above the viewport that were never laid out are
/// estimated and become exact when they scroll into view. A row's height
/// change moves the neighbours and updates the list's extent with one
/// `SetStyle` of the padded column and, in the default mode, one of the row;
/// the list is never rebuilt (`full_commits` stays 0).
///
/// Heights of rows that are known by key (`set_row_height`, measured) follow
/// the key through reorders and insertions. A change of `items` or of
/// `item_heights` re-reads the heights of all rows (`O(N)`, no native work).
/// The row's root element may have reactive visual styles but not a reactive
/// layout `style` (that binding owns the height).
///
/// `stick_to_bottom` (a reader, tracked) keeps the end of the list in view as
/// rows are appended or grow, until the user scrolls away; see
/// `VirtualListHandle::scroll_to_bottom`.
pub fn[T : Eq, K : Hash + Eq] Runtime::bind_virtual_list_var(
  self : Runtime,
  id : Int32,
  inner_id : Int32,
  items : () -> Array[T],
  key : (T) -> K,
  render : (() -> T, () -> Int32) -> Element,
  estimate_height? : (Int32) -> Double,
  item_heights? : () -> Array[Double],
  default_height~ : Double = 36.0,
  measure~ : Bool = false,
  stick_to_bottom? : () -> Bool,
  overscan~ : Int32 = 3,
  viewport~ : Int32 = 600,
) -> VirtualListHandle[K] {
  let heights = HeightIndex::new(0, default_height)
  let key_h : @hashmap.HashMap[K, Int32] = @hashmap.HashMap([])
  let latest : Ref[Array[T]] = Ref([])
  let rev : Ref[Int32] = Ref(0)
  let ver : Signal[Int32] = Signal::new(self, 0)
  let scroll_y : Signal[Int32] = Signal::new(self, 0)
  let view_h : Signal[Int32] = Signal::new(self, viewport)
  let follow : Ref[Bool] = Ref(true)
  let echo : Ref[Int32?] = Ref(None)
  let stick : Signal[Bool] = Signal::new(self, false)
  let bump = fn() { ver.set(ver.peek() + 1) }
  // The index follows `items` / `item_heights`; reading this memo is what
  // makes a consumer follow a rebuild.
  let synced : Memo[Int32] = Memo::new(self, fn() {
    let all = items()
    let given : Array[Double]? = match item_heights {
      Some(f) => Some(f())
      None => None
    }
    latest.val = all
    heights.reset(all.length(), fn(i) {
      let own : Int32? = if key_h.is_empty() {
        None
      } else {
        key_h.get(key(all[i]))
      }
      match own {
        Some(h) => h.to_double()
        None =>
          match given {
            Some(a) => if i < a.length() { a[i] } else { default_height }
            None =>
              match estimate_height {
                Some(f) => f(i)
                None => default_height
              }
          }
      }
    })
    if key_h.length() > 2 * all.length() + 64 {
      let live : @hashset.HashSet[K] = @hashset.HashSet([])
      for it in all {
        live.insert(key(it))
      }
      let stale : Array[K] = []
      for k, _ in key_h {
        if !live.contains(k) {
          stale.push(k)
        }
      }
      for k in stale {
        key_h.remove(k)
      }
    }
    rev.val = rev.val + 1
    rev.val
  })
  let window : Memo[(Int32, Int32)] = Memo::new(self, fn() {
    ignore(synced.get())
    ignore(ver.get())
    virtual_window_var(heights, scroll_y.get(), view_h.get(), overscan)
  })
  self.on_scroll(id, fn(_, y) {
    scroll_y.set(y)
    // "at the end" with some slack: the host's report of an earlier
    // programmatic scroll can arrive after the viewport height changed
    if echo.val == Some(y) {
      // the app's own scroll, reported back: whoever asked set `follow`
      ()
    } else {
      echo.val = None
      follow.val = y + view_h.peek() >= heights.total() - follow_slack
    }
  })
  self.on_frame(id, fn(_, h) { view_h.set(if h > 0 { h } else { viewport }) })
  self.bind_style(inner_id, fn() {
    ignore(synced.get())
    ignore(ver.get())
    let (start, end) = window.get()
    virtual_inner_style(
      heights.offset(start).to_double(),
      (heights.total() - heights.offset(end)).to_double(),
    )
  })
  // Heights set by the app or measured: stored by key and applied by index.
  let apply = fn(i : Int32, h : Double) {
    if heights.set_height(i, h) {
      bump()
    }
  }
  let set_key = fn(k : K, h : Double) {
    key_h[k] = clamp_px(h)
    let all = latest.val
    for i in 0..<all.length() {
      if key(all[i]) == k {
        apply(i, h)
        break
      }
    }
  }
  let set_at = fn(i : Int32, h : Double) {
    let all = latest.val
    if i >= 0 && i < all.length() {
      key_h[key(all[i])] = clamp_px(h)
      apply(i, h)
    }
  }
  let clear_key = fn(k : K) {
    if key_h.contains(k) {
      key_h.remove(k)
      // re-read every estimate on the next sync
      let all = latest.val
      for i in 0..<all.length() {
        if key(all[i]) == k {
          let est = match estimate_height {
            Some(f) => f(i)
            None => default_height
          }
          apply(i, est)
          break
        }
      }
    }
  }
  let bottom_offset = fn() {
    let y = heights.total() - view_h.peek()
    if y < 0 {
      0
    } else {
      y
    }
  }
  let stick_on = fn() {
    let by_reader = match stick_to_bottom {
      Some(f) => f()
      None => false
    }
    by_reader || stick.get()
  }
  ignore(
    Effect::new_render(self, fn() {
      ignore(synced.get())
      ignore(ver.get())
      // the real viewport height replaces the first guess after the first layout
      ignore(view_h.get())
      let on = stick_on()
      if on && follow.val {
        self.untrack(fn() {
          let y = bottom_offset()
          echo.val = Some(y)
          self.scroll_to(id, 0, y)
        })
      }
    }),
  )
  self.for_each_core(
    inner_id,
    fn() {
      ignore(synced.get())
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
    fn(item, index) {
      let row = render(item, index)
      if measure {
        self.on_frame(row.id, fn(_, h) {
          if h > 0 {
            let i = self.untrack(index)
            let k = key(self.untrack(item))
            key_h[k] = h
            apply(i, h.to_double())
          }
        })
        [{ ..row, style: { ..row.style, flex_shrink: 0.0, }, }]
      } else {
        let h = Memo::new(self, fn() {
          ignore(synced.get())
          ignore(ver.get())
          heights.height(index())
        })
        self.bind_style(row.id, fn() {
          {
            ..row.style,
            height: Length(h.get().to_double()),
            flex_shrink: 0.0,
          }
        })
        [
          {
            ..row,
            style: {
              ..row.style,
              height: Length(h.peek().to_double()),
              flex_shrink: 0.0,
            },
          },
        ]
      }
    },
    fn() { window.peek().0 },
  )
  let handle : VirtualListHandle[K] = {
    rt: self,
    id,
    heights,
    scroll_y,
    view_h,
    window,
    follow,
    echo,
    stick,
    set_key,
    clear_key,
    set_at,
  }
  self.reactive.list_scrollers[id] = fn(i, align) {
    handle.scroll_to_index(i, align~)
  }
  self.on_cleanup(fn() { self.reactive.list_scrollers.remove(id) })
  handle
}

///|
/// Scroll the virtual list whose scroll container is `id` (bound with
/// `bind_virtual_list` or `bind_virtual_list_var`) so that row `index` is
/// where `align` says. Does nothing for an ID that is not a bound list. This
/// is what `scrollToIndex(id_list, index)` of the TSX DSL calls.
pub fn Runtime::scroll_to_index(
  self : Runtime,
  id : Int32,
  index : Int32,
  align~ : ScrollAlign = ScrollStart,
) -> Unit {
  match self.reactive.list_scrollers.get(id) {
    Some(f) => f(index, align)
    None => ()
  }
}
