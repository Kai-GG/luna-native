///|
/// Cross-axis placement of a child inside its container.
#derive(Eq, Debug)
pub(all) enum Align {
  /// Fill the container's cross axis (unless the child has a fixed size).
  Stretch
  Start
  Center
  End
}

///|
/// Placement of the children along the container's main axis when no child
/// grows to take the free space.
#derive(Eq, Debug)
pub(all) enum Justify {
  JustifyStart
  JustifyCenter
  JustifyEnd
  /// First child at the start, last at the end, equal gaps between.
  SpaceBetween
}

///|
/// Space inside a container, in logical pixels.
#derive(Eq, Debug)
pub(all) struct Insets {
  top : Int32
  right : Int32
  bottom : Int32
  left : Int32
}

///|
pub fn Insets::zero() -> Insets {
  { top: 0, right: 0, bottom: 0, left: 0, }
}

///|
pub fn Insets::all(n : Int32) -> Insets {
  { top: n, right: n, bottom: n, left: n, }
}

///|
/// `x` on the left and right, `y` on the top and bottom.
pub fn Insets::xy(x : Int32, y : Int32) -> Insets {
  { top: y, right: x, bottom: y, left: x, }
}

///|
/// Layout properties of an element, in logical pixels. They are used by
/// `core.layout` only: a host never sees them, it receives frames. The model
/// is a small subset of single-line CSS flexbox: a `row`/`column`/`scroll`
/// container lays out its children along its main axis; a child's size is its
/// `width`/`height` if set, else its content size (measured text, or the sum
/// and maximum of its children), then free space is shared by `grow` and a
/// deficit taken by `shrink` (weighted by size), within `min_*`/`max_*`.
/// Zero means "not set" for every size.
#derive(Eq, Debug)
pub(all) struct Style {
  width : Int32
  height : Int32
  min_width : Int32
  min_height : Int32
  max_width : Int32
  max_height : Int32
  /// Share of the free main-axis space this child takes (0 = none).
  grow : Int32
  /// Share of a main-axis deficit this child gives up, weighted by its size.
  shrink : Int32
  padding : Insets
  /// Space between consecutive children.
  gap : Int32
  /// Cross-axis placement of this container's children.
  align : Align
  /// Main-axis placement of this container's children.
  justify : Justify
  /// Overrides the parent's `align` for this child.
  align_self : Align?
}

///|
pub fn Style::new() -> Style {
  {
    width: 0,
    height: 0,
    min_width: 0,
    min_height: 0,
    max_width: 0,
    max_height: 0,
    grow: 0,
    shrink: 1,
    padding: Insets::zero(),
    gap: 0,
    align: Stretch,
    justify: JustifyStart,
    align_self: None,
  }
}

///|
/// A fixed height (the usual main-axis size in a column).
pub fn Style::tall(height : Int32) -> Style {
  { ..Style::new(), height, }
}

///|
/// A fixed width.
pub fn Style::wide(width : Int32) -> Style {
  { ..Style::new(), width, }
}

///|
/// Take a share of the free space, like CSS `flex-grow`.
pub fn Style::flex(grow : Int32) -> Style {
  { ..Style::new(), grow, }
}
