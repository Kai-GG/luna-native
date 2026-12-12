// Numerical and dimension resolution helpers ported from Taffy (MIT License).

///|
let pos_inf : Double = 1.0 / 0.0

///|
let neg_inf : Double = -1.0 / 0.0

///|
fn fmax(a : Double, b : Double) -> Double {
  if a.is_nan() {
    b
  } else if b.is_nan() {
    a
  } else if a >= b {
    a
  } else {
    b
  }
}

///|
fn fmin(a : Double, b : Double) -> Double {
  if a.is_nan() {
    b
  } else if b.is_nan() {
    a
  } else if a <= b {
    a
  } else {
    b
  }
}

///|
/// Taffy rounding: `(value + 0.5).floor()` (matches Rust Taffy std `round`).
fn taffy_round(value : Double) -> Double {
  (value + 0.5).floor()
}

///|
fn is_sign_negative(v : Double) -> Bool {
  (v.reinterpret_as_uint64() & (1UL << 63)) != 0UL
}

///|
fn copysign(mag : Double, sign : Double) -> Double {
  let abs_val = mag.abs()
  if is_sign_negative(sign) {
    -abs_val
  } else {
    abs_val
  }
}

///|
fn opt_min_opt(lhs : Double?, rhs : Double?) -> Double? {
  match (lhs, rhs) {
    (Some(l), Some(r)) => Some(fmin(l, r))
    (Some(_), None) => lhs
    (None, _) => None
  }
}

///|
fn opt_max_opt(lhs : Double?, rhs : Double?) -> Double? {
  match (lhs, rhs) {
    (Some(l), Some(r)) => Some(fmax(l, r))
    (Some(_), None) => lhs
    (None, _) => None
  }
}

///|
fn opt_clamp_opt(val : Double?, min : Double?, max : Double?) -> Double? {
  match (val, min, max) {
    (Some(v), Some(lo), Some(hi)) => Some(fmax(fmin(v, hi), lo))
    (Some(v), None, Some(hi)) => Some(fmin(v, hi))
    (Some(v), Some(lo), None) => Some(fmax(v, lo))
    (Some(_), None, None) => val
    (None, _, _) => None
  }
}

///|
fn opt_add_f(lhs : Double?, rhs : Double) -> Double? {
  match lhs {
    Some(l) => Some(l + rhs)
    None => None
  }
}

///|
fn opt_sub_f(lhs : Double?, rhs : Double) -> Double? {
  match lhs {
    Some(l) => Some(l - rhs)
    None => None
  }
}

///|
fn opt_max_f(lhs : Double?, rhs : Double) -> Double? {
  match lhs {
    Some(l) => Some(fmax(l, rhs))
    None => None
  }
}

///|
fn f_min_opt(lhs : Double, rhs : Double?) -> Double {
  match rhs {
    Some(r) => fmin(lhs, r)
    None => lhs
  }
}

///|
fn f_max_opt(lhs : Double, rhs : Double?) -> Double {
  match rhs {
    Some(r) => fmax(lhs, r)
    None => lhs
  }
}

///|
fn f_clamp_opt(val : Double, min : Double?, max : Double?) -> Double {
  match (min, max) {
    (Some(lo), Some(hi)) => fmax(fmin(val, hi), lo)
    (None, Some(hi)) => fmin(val, hi)
    (Some(lo), None) => fmax(val, lo)
    (None, None) => val
  }
}

///|
fn avs_sub_f(lhs : AvailableSpace, rhs : Double) -> AvailableSpace {
  match lhs {
    Definite(v) => Definite(v - rhs)
    MinContent => MinContent
    MaxContent => MaxContent
  }
}

///|
fn avs_max_f(lhs : AvailableSpace, rhs : Double) -> AvailableSpace {
  match lhs {
    Definite(v) => Definite(fmax(v, rhs))
    MinContent => MinContent
    MaxContent => MaxContent
  }
}

///|
fn avs_clamp_opt(
  lhs : AvailableSpace,
  min : Double?,
  max : Double?,
) -> AvailableSpace {
  match lhs {
    Definite(v) => Definite(f_clamp_opt(v, min, max))
    MinContent => MinContent
    MaxContent => MaxContent
  }
}

///|
fn size_opt_max_f(lhs : Size[Double?], rhs : Size[Double]) -> Size[Double?] {
  {
    width: opt_max_f(lhs.width, rhs.width),
    height: opt_max_f(lhs.height, rhs.height),
  }
}

///|
fn size_opt_clamp_opt(
  lhs : Size[Double?],
  min : Size[Double?],
  max : Size[Double?],
) -> Size[Double?] {
  {
    width: opt_clamp_opt(lhs.width, min.width, max.width),
    height: opt_clamp_opt(lhs.height, min.height, max.height),
  }
}

///|
fn size_opt_add_f(lhs : Size[Double?], rhs : Size[Double]) -> Size[Double?] {
  {
    width: opt_add_f(lhs.width, rhs.width),
    height: opt_add_f(lhs.height, rhs.height),
  }
}

///|
fn size_opt_sub_f(lhs : Size[Double?], rhs : Size[Double]) -> Size[Double?] {
  {
    width: opt_sub_f(lhs.width, rhs.width),
    height: opt_sub_f(lhs.height, rhs.height),
  }
}

///|
fn size_f_clamp_opt(
  lhs : Size[Double],
  min : Size[Double?],
  max : Size[Double?],
) -> Size[Double] {
  {
    width: f_clamp_opt(lhs.width, min.width, max.width),
    height: f_clamp_opt(lhs.height, min.height, max.height),
  }
}

///|
fn size_avs_sub_f(
  lhs : Size[AvailableSpace],
  rhs : Size[Double],
) -> Size[AvailableSpace] {
  {
    width: avs_sub_f(lhs.width, rhs.width),
    height: avs_sub_f(lhs.height, rhs.height),
  }
}

///|
fn size_avs_max_f(
  lhs : Size[AvailableSpace],
  rhs : Size[Double],
) -> Size[AvailableSpace] {
  {
    width: avs_max_f(lhs.width, rhs.width),
    height: avs_max_f(lhs.height, rhs.height),
  }
}

///|
pub fn LengthPercentage::maybe_resolve(
  self : LengthPercentage,
  context : Double?,
) -> Double? {
  match self {
    Length(v) => Some(v)
    Percent(p) =>
      match context {
        Some(dim) => Some(dim * p)
        None => None
      }
  }
}

///|
pub fn LengthPercentage::resolve_or_zero(
  self : LengthPercentage,
  context : Double?,
) -> Double {
  match self {
    Length(v) => v
    Percent(p) => context.unwrap_or(0.0) * p
  }
}

///|
pub fn LengthPercentageAuto::maybe_resolve(
  self : LengthPercentageAuto,
  context : Double?,
) -> Double? {
  match self {
    Auto => None
    Length(v) => Some(v)
    Percent(p) =>
      match context {
        Some(dim) => Some(dim * p)
        None => None
      }
  }
}

///|
pub fn LengthPercentageAuto::resolve_or_zero(
  self : LengthPercentageAuto,
  context : Double?,
) -> Double {
  match self {
    Auto => 0.0
    Length(v) => v
    Percent(p) => context.unwrap_or(0.0) * p
  }
}

///|
pub fn LengthPercentageAuto::resolve_to_option(
  self : LengthPercentageAuto,
  context : Double,
) -> Double? {
  match self {
    Length(v) => Some(v)
    Percent(p) => Some(context * p)
    Auto => None
  }
}

///|
pub fn Dimension::maybe_resolve(self : Dimension, context : Double?) -> Double? {
  match self {
    Length(v) => Some(v)
    Percent(p) =>
      match context {
        Some(dim) => Some(dim * p)
        None => None
      }
    Auto
    | Content
    | MinContent
    | MaxContent
    | FitContentPx(_)
    | FitContentPercent(_)
    | FitContentKeyword
    | Stretch => None
  }
}

///|
pub fn Dimension::resolve_or_zero(
  self : Dimension,
  context : Double?,
) -> Double {
  self.maybe_resolve(context).unwrap_or(0.0)
}

///|
fn resolve_size_dim(
  size : Size[Dimension],
  context : Size[Double?],
) -> Size[Double?] {
  {
    width: size.width.maybe_resolve(context.width),
    height: size.height.maybe_resolve(context.height),
  }
}

///|
fn resolve_size_lpa(
  size : Size[LengthPercentageAuto],
  context : Size[Double?],
) -> Size[Double?] {
  {
    width: size.width.maybe_resolve(context.width),
    height: size.height.maybe_resolve(context.height),
  }
}

///|
fn resolve_size_lp_or_zero(
  size : Size[LengthPercentage],
  context : Size[Double?],
) -> Size[Double] {
  {
    width: size.width.resolve_or_zero(context.width),
    height: size.height.resolve_or_zero(context.height),
  }
}

///|
fn resolve_rect_lp_or_zero(
  rect : Rect[LengthPercentage],
  context : Double?,
) -> Rect[Double] {
  {
    left: rect.left.resolve_or_zero(context),
    right: rect.right.resolve_or_zero(context),
    top: rect.top.resolve_or_zero(context),
    bottom: rect.bottom.resolve_or_zero(context),
  }
}

///|
fn resolve_rect_lpa_or_zero(
  rect : Rect[LengthPercentageAuto],
  context : Double?,
) -> Rect[Double] {
  {
    left: rect.left.resolve_or_zero(context),
    right: rect.right.resolve_or_zero(context),
    top: rect.top.resolve_or_zero(context),
    bottom: rect.bottom.resolve_or_zero(context),
  }
}
