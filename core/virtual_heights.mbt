///|
/// A prefix-sum index over the row heights of a variable-height list: a
/// Fenwick (binary indexed) tree of whole-pixel heights. Looking up the
/// offset of a row, the row at an offset and the total height, and changing
/// one row's height, all cost `O(log N)`, so a list of 10,000+ rows with rows
/// of different (and changing) heights is windowed as cheaply as a fixed one.
/// Heights are whole logical pixels (at least 1) so the scrolled extent adds
/// up exactly.
pub struct HeightIndex {
  priv mut n : Int32
  priv mut heights : Array[Int32]
  /// 1-based Fenwick tree: `tree[i]` is the sum of a power-of-two sized block
  /// of heights ending at row `i - 1`.
  priv mut tree : Array[Int32]
  priv mut total_px : Int32
  priv mut top_bit : Int32
}

///|
fn clamp_px(h : Double) -> Int32 {
  // NaN and anything below a pixel become one pixel; the cap keeps the sum of
  // 10,000+ rows inside 32 bits
  if h != h || h < 1.0 {
    1
  } else if h > 1.0e6 {
    1000000
  } else {
    h.round().to_int()
  }
}

///|
/// An index of `count` rows that are all `height` pixels tall.
pub fn HeightIndex::new(count : Int32, height : Double) -> HeightIndex {
  let idx : HeightIndex = {
    n: 0,
    heights: [],
    tree: [0],
    total_px: 0,
    top_bit: 0,
  }
  idx.reset(count, fn(_) { height })
  idx
}

///|
/// Rebuild the index for `count` rows whose heights `f(i)` gives (`O(N)`).
pub fn HeightIndex::reset(
  self : HeightIndex,
  count : Int32,
  f : (Int32) -> Double,
) -> Unit {
  let n = if count < 0 { 0 } else { count }
  let heights : Array[Int32] = Array::make(n, 1)
  let tree : Array[Int32] = Array::make(n + 1, 0)
  let mut total = 0
  for i in 0..<n {
    let h = clamp_px(f(i))
    heights[i] = h
    total += h
    tree[i + 1] = tree[i + 1] + h
    let parent = (i + 1) + ((i + 1) & (-(i + 1)))
    if parent <= n {
      tree[parent] = tree[parent] + tree[i + 1]
    }
  }
  self.n = n
  self.heights = heights
  self.tree = tree
  self.total_px = total
  let mut bit = 1
  while bit * 2 <= n {
    bit = bit * 2
  }
  self.top_bit = if n == 0 { 0 } else { bit }
}

///|
/// The number of rows.
pub fn HeightIndex::count(self : HeightIndex) -> Int32 {
  self.n
}

///|
/// The height of all the rows together.
pub fn HeightIndex::total(self : HeightIndex) -> Int32 {
  self.total_px
}

///|
/// The height of row `i` (`0` outside the list).
pub fn HeightIndex::height(self : HeightIndex, i : Int32) -> Int32 {
  if i < 0 || i >= self.n {
    0
  } else {
    self.heights[i]
  }
}

///|
/// Change the height of row `i` to `h` pixels (at least 1). True when the
/// height was different. `O(log N)`.
pub fn HeightIndex::set_height(
  self : HeightIndex,
  i : Int32,
  h : Double,
) -> Bool {
  if i < 0 || i >= self.n {
    return false
  }
  let px = clamp_px(h)
  let delta = px - self.heights[i]
  if delta == 0 {
    return false
  }
  self.heights[i] = px
  self.total_px += delta
  let mut j = i + 1
  while j <= self.n {
    self.tree[j] = self.tree[j] + delta
    j = j + (j & (-j))
  }
  true
}

///|
/// The y offset of the top of row `i`: the heights of the rows above it
/// (`i` past the end gives `total`). `O(log N)`.
pub fn HeightIndex::offset(self : HeightIndex, i : Int32) -> Int32 {
  if i <= 0 {
    return 0
  }
  if i >= self.n {
    return self.total_px
  }
  let mut sum = 0
  let mut j = i
  while j > 0 {
    sum += self.tree[j]
    j = j - (j & (-j))
  }
  sum
}

///|
/// How many whole rows fit above offset `y`: the number of rows whose bottom
/// is at or above `y` (`0` for `y <= 0`, the row count for `y >= total`).
/// `O(log N)` by descending the tree.
pub fn HeightIndex::rows_above(self : HeightIndex, y : Int32) -> Int32 {
  if y <= 0 || self.n == 0 {
    return 0
  }
  if y >= self.total_px {
    return self.n
  }
  let mut pos = 0
  let mut rest = y
  let mut bit = self.top_bit
  while bit > 0 {
    let next = pos + bit
    if next <= self.n && self.tree[next] <= rest {
      pos = next
      rest = rest - self.tree[next]
    }
    bit = bit / 2
  }
  pos
}

///|
/// The row that contains offset `y` (clamped to the first and the last row);
/// `-1` for an empty list.
pub fn HeightIndex::index_at(self : HeightIndex, y : Int32) -> Int32 {
  if self.n == 0 {
    return -1
  }
  let r = self.rows_above(y)
  if r >= self.n {
    self.n - 1
  } else {
    r
  }
}

///|
/// The first and one past the last row to mount for a variable-height list
/// scrolled to `scroll_y` in a viewport `viewport` pixels tall, with
/// `overscan` extra rows on each side. The variable-height counterpart of
/// `virtual_window`; `O(log N)`.
pub fn virtual_window_var(
  heights : HeightIndex,
  scroll_y : Int32,
  viewport : Int32,
  overscan : Int32,
) -> (Int32, Int32) {
  let total = heights.count()
  if total <= 0 {
    return (0, 0)
  }
  let vh = if viewport < 0 { 0 } else { viewport }
  let content = heights.total()
  let max_scroll = if content > vh { content - vh } else { 0 }
  let y = if scroll_y < 0 {
    0
  } else if scroll_y > max_scroll {
    max_scroll
  } else {
    scroll_y
  }
  let first = heights.index_at(y)
  // one past the last row that starts above the bottom edge
  let bottom = y + vh
  let mut last = heights.rows_above(bottom)
  if last < total && heights.offset(last) < bottom {
    last = last + 1
  }
  if last <= first {
    last = first + 1
  }
  let extra = if overscan < 0 { 0 } else { overscan }
  let start = if first - extra < 0 { 0 } else { first - extra }
  let end = if last + extra > total { total } else { last + extra }
  (start, end)
}
