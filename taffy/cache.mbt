// Per-node layout cache ported from Taffy (MIT License).

///|
let cache_size : Int32 = 9

///|
#derive(Eq)
priv struct CacheKey {
  kd_w : Double?
  kd_h : Double?
  avs_w : AvailableSpace
  avs_h : AvailableSpace
  parent_w : Double?
  parent_h : Double?
  axis : RequestedAxis
  kd_def_w : Bool
  kd_def_h : Bool
}

///|
fn CacheKey::from_input(input : LayoutInput) -> CacheKey {
  let avs_w = match input.known_dimensions.width {
    Some(_) => AvailableSpace::MaxContent
    None => input.available_space.width
  }
  let avs_h = match input.known_dimensions.height {
    Some(_) => AvailableSpace::MaxContent
    None => input.available_space.height
  }
  {
    kd_w: input.known_dimensions.width,
    kd_h: input.known_dimensions.height,
    avs_w,
    avs_h,
    parent_w: input.parent_size.width,
    parent_h: input.parent_size.height,
    axis: input.axis,
    kd_def_w: input.known_dimensions_are_definite.width ||
    input.known_dimensions.width is None,
    kd_def_h: input.known_dimensions_are_definite.height ||
    input.known_dimensions.height is None,
  }
}

///|
fn CacheKey::size_is_valid_for(self : CacheKey, other : CacheKey) -> Bool {
  self.axis == Both || self.axis == other.axis
}

///|
fn CacheKey::matches_measure(self : CacheKey, other : CacheKey) -> Bool {
  self.kd_w == other.kd_w &&
  self.kd_h == other.kd_h &&
  self.avs_w == other.avs_w &&
  self.avs_h == other.avs_h &&
  self.kd_def_w == other.kd_def_w &&
  self.kd_def_h == other.kd_def_h &&
  self.parent_w == other.parent_w &&
  self.size_is_valid_for(other)
}

///|
#derive(Eq)
priv struct CacheMode {
  inherent_size : Bool
  collapsible_start : Bool
  collapsible_end : Bool
}

///|
fn CacheMode::initial() -> CacheMode {
  { inherent_size: false, collapsible_start: false, collapsible_end: false, }
}

///|
fn CacheMode::from_input(input : LayoutInput) -> CacheMode {
  {
    inherent_size: input.sizing_mode == InherentSize,
    collapsible_start: input.vertical_margins_are_collapsible.start,
    collapsible_end: input.vertical_margins_are_collapsible.end,
  }
}

///|
priv struct CacheEntry[T] {
  key : CacheKey
  mut content : T
}

///|
/// Clear operation outcome.
#derive(Eq, Debug)
pub(all) enum ClearState {
  Cleared
  AlreadyEmpty
}

///|
/// Per-node layout cache storing one final layout result and up to 9
/// preliminary measure results with clock-based second-chance eviction.
pub struct Cache {
  priv mut final_layout_entry : CacheEntry[LayoutOutput]?
  priv measure_entries : Array[CacheEntry[Size[Double]]?]
  priv mut recently_used_entries : Int32
  priv mut next_measure_entry : Int32
  priv mut is_empty_flag : Bool
  priv mut mode : CacheMode
}

///|
pub fn Cache::new() -> Cache {
  {
    final_layout_entry: None,
    measure_entries: Array::make(cache_size, None),
    recently_used_entries: 0,
    next_measure_entry: 0,
    is_empty_flag: true,
    mode: CacheMode::initial(),
  }
}

///|
pub fn Cache::get(self : Cache, input : LayoutInput) -> LayoutOutput? {
  if self.mode != CacheMode::from_input(input) {
    return None
  }
  let key = CacheKey::from_input(input)
  match input.run_mode {
    PerformLayout =>
      match self.final_layout_entry {
        Some(entry) if entry.key == key =>
          Some({
            ..entry.content,
            oof_candidates: entry.content.oof_candidates.copy(),
          })
        _ => None
      }
    ComputeSize => {
      for i = 0; i < cache_size; i = i + 1 {
        match self.measure_entries[i] {
          Some(entry) if entry.key.matches_measure(key) => {
            self.recently_used_entries = self.recently_used_entries | (1 << i)
            return Some(LayoutOutput::from_outer_size(entry.content))
          }
          _ => ()
        }
      }
      None
    }
    PerformHiddenLayout => None
  }
}

///|
pub fn Cache::store(
  self : Cache,
  input : LayoutInput,
  layout_output : LayoutOutput,
) -> Unit {
  if input.run_mode == PerformHiddenLayout {
    return
  }
  let mode = CacheMode::from_input(input)
  if self.mode != mode {
    let _ = self.clear()
    self.mode = mode
  }
  let key = CacheKey::from_input(input)
  match input.run_mode {
    PerformLayout => {
      self.is_empty_flag = false
      self.final_layout_entry = Some({ key, content: layout_output, })
    }
    ComputeSize => {
      if layout_output.margins_can_collapse_through ||
        layout_output.top_margin != CollapsibleMarginSet::zero() ||
        layout_output.bottom_margin != CollapsibleMarginSet::zero() {
        return
      }
      self.is_empty_flag = false
      for i = 0; i < cache_size; i = i + 1 {
        match self.measure_entries[i] {
          Some(entry) if entry.key == key => {
            entry.content = layout_output.size
            self.recently_used_entries = self.recently_used_entries | (1 << i)
            return
          }
          _ => ()
        }
      }
      while (self.recently_used_entries & (1 << self.next_measure_entry)) != 0 {
        self.recently_used_entries = self.recently_used_entries &
          (1 << self.next_measure_entry).lnot()
        self.next_measure_entry = self.next_measure_entry + 1
        if self.next_measure_entry == cache_size {
          self.next_measure_entry = 0
        }
      }
      let idx = self.next_measure_entry
      self.measure_entries[idx] = Some({ key, content: layout_output.size, })
      self.recently_used_entries = self.recently_used_entries | (1 << idx)
      self.next_measure_entry = self.next_measure_entry + 1
      if self.next_measure_entry == cache_size {
        self.next_measure_entry = 0
      }
    }
    PerformHiddenLayout => ()
  }
}

///|
pub fn Cache::clear(self : Cache) -> ClearState {
  if self.is_empty_flag {
    return AlreadyEmpty
  }
  self.is_empty_flag = true
  self.final_layout_entry = None
  for i = 0; i < cache_size; i = i + 1 {
    self.measure_entries[i] = None
  }
  self.recently_used_entries = 0
  self.next_measure_entry = 0
  Cleared
}

///|
pub fn Cache::is_empty(self : Cache) -> Bool {
  if self.final_layout_entry is Some(_) {
    return false
  }
  for i = 0; i < cache_size; i = i + 1 {
    if self.measure_entries[i] is Some(_) {
      return false
    }
  }
  true
}
