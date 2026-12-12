// Balanced flex line breaking for `flex-wrap: balance` ported from Taffy (MIT License).

///|
let balance_f32_max : Double = 3.4028234663852886e+38

///|
fn balance_to_size(value : Double) -> Double {
  fmin(fmax(value, 0.0), balance_f32_max)
}

///|
priv struct BalanceLineSizes {
  sums : Array[(Double, Bool)]
  gap_between_items : Double
  limit : Double
}

///|
fn BalanceLineSizes::item_count(self : BalanceLineSizes) -> Int32 {
  self.sums.length()
}

///|
fn BalanceLineSizes::is_zero_item(
  self : BalanceLineSizes,
  index : Int32,
) -> Bool {
  self.sums[index].1
}

///|
fn BalanceLineSizes::line_size(
  self : BalanceLineSizes,
  start : Int32,
  end : Int32,
) -> Double {
  let start_sum = if start == 0 { 0.0 } else { self.sums[start - 1].0 }
  self.sums[end].0 - start_sum - self.gap_between_items
}

///|
fn BalanceLineSizes::line_cost(
  self : BalanceLineSizes,
  start : Int32,
  end : Int32,
) -> Double {
  let size = self.line_size(start, end)
  if end > start && size > self.limit {
    return pos_inf
  }
  size * size
}

///|
fn BalanceLineSizes::suffix_greedy_line_counts(
  self : BalanceLineSizes,
) -> Array[Int32] {
  let item_count = self.item_count()
  let counts = Array::make(item_count + 1, 0)
  let mut line_end = item_count
  let mut start = item_count - 1
  while start >= 0 {
    while line_end > start + 1 &&
          self.line_size(start, line_end - 1) > self.limit {
      line_end = line_end - 1
    }
    counts[start] = 1 + counts[line_end]
    start = start - 1
  }
  counts
}

///|
fn BalanceLineSizes::fit_ends(self : BalanceLineSizes) -> Array[Int32] {
  let item_count = self.item_count()
  let fit_ends : Array[Int32] = []
  let mut fit_end = 0
  for start = 0; start < item_count; start = start + 1 {
    if fit_end < start {
      fit_end = start
    }
    while fit_end + 1 < item_count &&
          self.line_size(start, fit_end + 1) <= self.limit {
      fit_end = fit_end + 1
    }
    fit_ends.push(fit_end)
  }
  fit_ends
}

///|
priv struct BalanceRow {
  sizes : BalanceLineSizes
  fit_ends : Array[Int32]
  prev : Array[Double]
  nonzero_ends : Array[Int32]
  max_end : Int32
}

///|
fn partition_point_lt(
  arr : Array[Int32],
  lo : Int32,
  hi : Int32,
  target : Int32,
) -> Int32 {
  let mut l = lo
  let mut r = hi
  while l < r {
    let mid = l + (r - l) / 2
    if arr[mid] < target {
      l = mid + 1
    } else {
      r = mid
    }
  }
  l
}

///|
fn partition_point_le(
  arr : Array[Int32],
  lo : Int32,
  hi : Int32,
  target : Int32,
) -> Int32 {
  let mut l = lo
  let mut r = hi
  while l < r {
    let mid = l + (r - l) / 2
    if arr[mid] <= target {
      l = mid + 1
    } else {
      r = mid
    }
  }
  l
}

///|
fn balance_fill_row(
  row : BalanceRow,
  cur : Array[Double],
  opts : Array[Int32],
  opts_offset : Int32,
  start_lo : Int32,
  start_hi : Int32,
  col_lo : Int32,
  col_hi : Int32,
) -> Unit {
  if start_lo > start_hi {
    return
  }
  let start = start_lo + (start_hi - start_lo) / 2
  let first_col = partition_point_lt(row.nonzero_ends, col_lo, col_hi, start)
  let mut min_cost = pos_inf
  let mut min_col : Int32? = None
  for col = first_col; col < col_hi; col = col + 1 {
    let end = row.nonzero_ends[col]
    let line_cost = row.sizes.line_cost(start, end)
    if line_cost == pos_inf {
      break
    }
    let cost = line_cost + row.prev[end + 1]
    if cost <= min_cost {
      min_cost = cost
      min_col = Some(col)
    }
  }

  let mut min_end : Int32? = match min_col {
    Some(col) => Some(row.nonzero_ends[col])
    None => None
  }
  let zero_end = if row.fit_ends[start] < row.max_end {
    row.fit_ends[start]
  } else {
    row.max_end
  }
  if row.sizes.is_zero_item(zero_end + 1) {
    let cost = row.sizes.line_cost(start, zero_end) + row.prev[zero_end + 1]
    let better_tie = match min_end {
      None => true
      Some(end) => end < zero_end
    }
    if cost < min_cost || (cost == min_cost && better_tie) {
      min_cost = cost
      min_end = Some(zero_end)
    }
  }

  cur[start] = min_cost
  opts[opts_offset + start] = min_end.unwrap_or(start)

  if start > start_lo {
    let next_col_hi = match min_col {
      Some(col) => col + 1
      None => col_hi
    }
    balance_fill_row(
      row,
      cur,
      opts,
      opts_offset,
      start_lo,
      start - 1,
      col_lo,
      next_col_hi,
    )
  }
  if start < start_hi {
    let next_col_lo = min_col.unwrap_or(first_col)
    balance_fill_row(
      row,
      cur,
      opts,
      opts_offset,
      start + 1,
      start_hi,
      next_col_lo,
      col_hi,
    )
  }
}

///|
fn balanced_line_item_counts(
  item_sizes : Array[Double],
  line_limit : Double,
  gap_between_items_in : Double,
  min_line_count : Int32,
) -> Array[Int32] {
  let item_count = item_sizes.length()
  let gap_between_items = balance_to_size(gap_between_items_in)
  let limit = line_limit

  let sums : Array[(Double, Bool)] = []
  let mut sum = 0.0
  for i = 0; i < item_count; i = i + 1 {
    let sz = balance_to_size(item_sizes[i])
    sum = sum + sz + gap_between_items
    sums.push((sum, sz == 0.0))
  }
  let sizes : BalanceLineSizes = { sums, gap_between_items, limit, }

  let suffix_greedy = sizes.suffix_greedy_line_counts()
  let clamped_min = if min_line_count < 1 {
    1
  } else if min_line_count > item_count {
    item_count
  } else {
    min_line_count
  }
  let line_count = if suffix_greedy[0] > clamped_min {
    suffix_greedy[0]
  } else {
    clamped_min
  }

  if line_count == item_count {
    return Array::make(item_count, 1)
  }

  let fit_ends = sizes.fit_ends()
  let nonzero_ends : Array[Int32] = []
  for end = 0; end < item_count - 1; end = end + 1 {
    if !sizes.is_zero_item(end + 1) {
      nonzero_ends.push(end)
    }
  }

  let mut prev : Array[Double] = []
  for start = 0; start < item_count; start = start + 1 {
    prev.push(sizes.line_cost(start, item_count - 1))
  }
  let mut cur = Array::make(item_count, pos_inf)
  let opts = Array::make((line_count - 1) * item_count, 0)

  for lines = 2; lines <= line_count; lines = lines + 1 {
    let max_end = item_count - lines
    let mut first_start = 0
    while first_start < max_end && suffix_greedy[first_start] > lines {
      cur[first_start] = pos_inf
      first_start = first_start + 1
    }
    let col_hi = partition_point_le(
      nonzero_ends,
      0,
      nonzero_ends.length(),
      max_end,
    )
    let row : BalanceRow = { sizes, fit_ends, prev, nonzero_ends, max_end, }
    balance_fill_row(
      row,
      cur,
      opts,
      (lines - 2) * item_count,
      first_start,
      max_end,
      0,
      col_hi,
    )
    let tmp = prev
    prev = cur
    cur = tmp
  }

  let item_counts : Array[Int32] = []
  let mut start = 0
  let mut lines = line_count
  while lines >= 2 {
    let end = opts[(lines - 2) * item_count + start]
    item_counts.push(end - start + 1)
    start = end + 1
    lines = lines - 1
  }
  item_counts.push(item_count - start)
  item_counts
}
