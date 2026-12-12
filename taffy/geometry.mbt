// Geometric primitives ported from Taffy (MIT License).

///|
/// The horizontal or vertical physical axis.
#derive(Eq, Debug)
pub(all) enum AbsoluteAxis {
  Horizontal
  Vertical
}

///|
pub fn AbsoluteAxis::other_axis(self : AbsoluteAxis) -> AbsoluteAxis {
  match self {
    Horizontal => Vertical
    Vertical => Horizontal
  }
}

///|
/// The inline or block logical axis.
#derive(Eq, Debug)
pub(all) enum AbstractAxis {
  Inline
  Block
}

///|
pub fn AbstractAxis::other(self : AbstractAxis) -> AbstractAxis {
  match self {
    Inline => Block
    Block => Inline
  }
}

///|
pub fn AbstractAxis::to_abs(self : AbstractAxis) -> AbsoluteAxis {
  match self {
    Inline => Horizontal
    Block => Vertical
  }
}

///|
/// A 2D point or x/y pair.
#derive(Eq, Debug)
pub(all) struct Point[T] {
  mut x : T
  mut y : T
}

///|
pub fn[T] Point::new(x : T, y : T) -> Point[T] {
  { x, y, }
}

///|
pub fn Point::zero() -> Point[Double] {
  { x: 0.0, y: 0.0, }
}

///|
pub fn[T, U] Point::map(self : Point[T], f : (T) -> U) -> Point[U] {
  { x: f(self.x), y: f(self.y), }
}

///|
pub fn[T] Point::transpose(self : Point[T]) -> Point[T] {
  { x: self.y, y: self.x, }
}

///|
pub fn[T] Point::get_abs(self : Point[T], axis : AbsoluteAxis) -> T {
  match axis {
    Horizontal => self.x
    Vertical => self.y
  }
}

///|
pub fn[T] Point::set_abs(
  self : Point[T],
  axis : AbsoluteAxis,
  value : T,
) -> Unit {
  match axis {
    Horizontal => self.x = value
    Vertical => self.y = value
  }
}

///|
pub fn[T] Point::main(self : Point[T], direction : FlexDirection) -> T {
  if direction.is_row() {
    self.x
  } else {
    self.y
  }
}

///|
pub fn[T] Point::cross(self : Point[T], direction : FlexDirection) -> T {
  if direction.is_row() {
    self.y
  } else {
    self.x
  }
}

///|
pub fn Point::add(self : Point[Double], rhs : Point[Double]) -> Point[Double] {
  { x: self.x + rhs.x, y: self.y + rhs.y, }
}

///|
pub fn Point::sub(self : Point[Double], rhs : Point[Double]) -> Point[Double] {
  { x: self.x - rhs.x, y: self.y - rhs.y, }
}

///|
/// A 2D width/height size.
#derive(Eq, Debug)
pub(all) struct Size[T] {
  mut width : T
  mut height : T
}

///|
pub fn[T] Size::new(width : T, height : T) -> Size[T] {
  { width, height, }
}

///|
pub fn Size::zero() -> Size[Double] {
  { width: 0.0, height: 0.0, }
}

///|
pub fn[T] Size::none() -> Size[T?] {
  { width: None, height: None, }
}

///|
pub fn[T, U] Size::map(self : Size[T], f : (T) -> U) -> Size[U] {
  { width: f(self.width), height: f(self.height), }
}

///|
pub fn[T, U, V] Size::zip_map(
  self : Size[T],
  other : Size[U],
  f : (T, U) -> V,
) -> Size[V] {
  { width: f(self.width, other.width), height: f(self.height, other.height), }
}

///|
pub fn[T] Size::transpose(self : Size[T]) -> Size[T] {
  { width: self.height, height: self.width, }
}

///|
pub fn[T] Size::get_abs(self : Size[T], axis : AbsoluteAxis) -> T {
  match axis {
    Horizontal => self.width
    Vertical => self.height
  }
}

///|
pub fn[T] Size::set_abs(self : Size[T], axis : AbsoluteAxis, value : T) -> Unit {
  match axis {
    Horizontal => self.width = value
    Vertical => self.height = value
  }
}

///|
pub fn[T] Size::main(self : Size[T], direction : FlexDirection) -> T {
  if direction.is_row() {
    self.width
  } else {
    self.height
  }
}

///|
pub fn[T] Size::cross(self : Size[T], direction : FlexDirection) -> T {
  if direction.is_row() {
    self.height
  } else {
    self.width
  }
}

///|
pub fn[T] Size::set_main(
  self : Size[T],
  direction : FlexDirection,
  value : T,
) -> Unit {
  if direction.is_row() {
    self.width = value
  } else {
    self.height = value
  }
}

///|
pub fn[T] Size::set_cross(
  self : Size[T],
  direction : FlexDirection,
  value : T,
) -> Unit {
  if direction.is_row() {
    self.height = value
  } else {
    self.width = value
  }
}

///|
pub fn[T] Size::from_cross(direction : FlexDirection, value : T?) -> Size[T?] {
  if direction.is_row() {
    { width: None, height: value, }
  } else {
    { width: value, height: None, }
  }
}

///|
pub fn[T] Size::with_main(
  self : Size[T],
  direction : FlexDirection,
  value : T,
) -> Size[T] {
  if direction.is_row() {
    { width: value, height: self.height, }
  } else {
    { width: self.width, height: value, }
  }
}

///|
pub fn[T] Size::with_cross(
  self : Size[T],
  direction : FlexDirection,
  value : T,
) -> Size[T] {
  if direction.is_row() {
    { width: self.width, height: value, }
  } else {
    { width: value, height: self.height, }
  }
}

///|
pub fn Size::add(self : Size[Double], rhs : Size[Double]) -> Size[Double] {
  { width: self.width + rhs.width, height: self.height + rhs.height, }
}

///|
pub fn Size::sub(self : Size[Double], rhs : Size[Double]) -> Size[Double] {
  { width: self.width - rhs.width, height: self.height - rhs.height, }
}

///|
pub fn Size::fmax(self : Size[Double], rhs : Size[Double]) -> Size[Double] {
  { width: fmax(self.width, rhs.width), height: fmax(self.height, rhs.height), }
}

///|
pub fn Size::fmin(self : Size[Double], rhs : Size[Double]) -> Size[Double] {
  { width: fmin(self.width, rhs.width), height: fmin(self.height, rhs.height), }
}

///|
pub fn[T] Size::both_axis_defined(self : Size[T?]) -> Bool {
  match (self.width, self.height) {
    (Some(_), Some(_)) => true
    _ => false
  }
}

///|
pub fn[T] Size::either_axis_defined(self : Size[T?]) -> Bool {
  match (self.width, self.height) {
    (Some(_), _) | (_, Some(_)) => true
    _ => false
  }
}

///|
pub fn[T] Size::or(self : Size[T?], other : Size[T?]) -> Size[T?] {
  {
    width: match self.width {
      Some(_) => self.width
      None => other.width
    },
    height: match self.height {
      Some(_) => self.height
      None => other.height
    },
  }
}

///|
pub fn[T] Size::unwrap_or(self : Size[T?], other : Size[T]) -> Size[T] {
  {
    width: self.width.unwrap_or(other.width),
    height: self.height.unwrap_or(other.height),
  }
}

///|
pub fn Size::maybe_apply_aspect_ratio(
  self : Size[Double?],
  aspect_ratio : Double?,
) -> Size[Double?] {
  match aspect_ratio {
    None => self
    Some(ratio) =>
      match (self.width, self.height) {
        (Some(w), None) => { width: Some(w), height: Some(w / ratio), }
        (None, Some(h)) => { width: Some(h * ratio), height: Some(h), }
        _ => self
      }
  }
}

///|
/// A 4-sided rectangle (left, right, top, bottom).
#derive(Eq, Debug)
pub(all) struct Rect[T] {
  mut left : T
  mut right : T
  mut top : T
  mut bottom : T
}

///|
pub fn[T] Rect::new(left : T, right : T, top : T, bottom : T) -> Rect[T] {
  { left, right, top, bottom, }
}

///|
pub fn Rect::zero() -> Rect[Double] {
  { left: 0.0, right: 0.0, top: 0.0, bottom: 0.0, }
}

///|
pub fn[T, U] Rect::map(self : Rect[T], f : (T) -> U) -> Rect[U] {
  {
    left: f(self.left),
    right: f(self.right),
    top: f(self.top),
    bottom: f(self.bottom),
  }
}

///|
pub fn[T, U, V] Rect::zip_map(
  self : Rect[T],
  other : Rect[U],
  f : (T, U) -> V,
) -> Rect[V] {
  {
    left: f(self.left, other.left),
    right: f(self.right, other.right),
    top: f(self.top, other.top),
    bottom: f(self.bottom, other.bottom),
  }
}

///|
pub fn[T] Rect::transpose(self : Rect[T]) -> Rect[T] {
  { left: self.top, right: self.bottom, top: self.left, bottom: self.right, }
}

///|
pub fn Rect::add(self : Rect[Double], rhs : Rect[Double]) -> Rect[Double] {
  {
    left: self.left + rhs.left,
    right: self.right + rhs.right,
    top: self.top + rhs.top,
    bottom: self.bottom + rhs.bottom,
  }
}

///|
pub fn Rect::horizontal_axis_sum(self : Rect[Double]) -> Double {
  self.left + self.right
}

///|
pub fn Rect::vertical_axis_sum(self : Rect[Double]) -> Double {
  self.top + self.bottom
}

///|
pub fn Rect::sum_axes(self : Rect[Double]) -> Size[Double] {
  { width: self.left + self.right, height: self.top + self.bottom, }
}

///|
pub fn Rect::main_axis_sum(
  self : Rect[Double],
  direction : FlexDirection,
) -> Double {
  if direction.is_row() {
    self.left + self.right
  } else {
    self.top + self.bottom
  }
}

///|
pub fn Rect::cross_axis_sum(
  self : Rect[Double],
  direction : FlexDirection,
) -> Double {
  if direction.is_row() {
    self.top + self.bottom
  } else {
    self.left + self.right
  }
}

///|
pub fn[T] Rect::main_start(self : Rect[T], direction : FlexDirection) -> T {
  if direction.is_row() {
    self.left
  } else {
    self.top
  }
}

///|
pub fn[T] Rect::main_end(self : Rect[T], direction : FlexDirection) -> T {
  if direction.is_row() {
    self.right
  } else {
    self.bottom
  }
}

///|
pub fn[T] Rect::cross_start(self : Rect[T], direction : FlexDirection) -> T {
  if direction.is_row() {
    self.top
  } else {
    self.left
  }
}

///|
pub fn[T] Rect::cross_end(self : Rect[T], direction : FlexDirection) -> T {
  if direction.is_row() {
    self.bottom
  } else {
    self.right
  }
}

///|
pub fn[T] Rect::horizontal_components(self : Rect[T]) -> Line[T] {
  { start: self.left, end: self.right, }
}

///|
pub fn[T] Rect::vertical_components(self : Rect[T]) -> Line[T] {
  { start: self.top, end: self.bottom, }
}

///|
pub fn Rect::union(self : Rect[Double], other : Rect[Double]) -> Rect[Double] {
  {
    left: fmin(self.left, other.left),
    right: fmax(self.right, other.right),
    top: fmin(self.top, other.top),
    bottom: fmax(self.bottom, other.bottom),
  }
}

///|
/// A start/end pair along a single axis.
#derive(Eq, Debug)
pub(all) struct Line[T] {
  mut start : T
  mut end : T
}

///|
pub fn[T] Line::new(start : T, end : T) -> Line[T] {
  { start, end, }
}

///|
pub fn Line::false_line() -> Line[Bool] {
  { start: false, end: false, }
}

///|
pub fn[T, U] Line::map(self : Line[T], f : (T) -> U) -> Line[U] {
  { start: f(self.start), end: f(self.end), }
}

///|
pub fn Line::sum(self : Line[Double]) -> Double {
  self.start + self.end
}
