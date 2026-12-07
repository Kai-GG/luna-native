///|
/// A placed node, in integer logical pixels. `x`, `y` are relative to the
/// window content origin, except for descendants of a `scroll` container:
/// those are relative to that container's content origin (its scrolled
/// surface), and the container's own frame is relative to its parent's space.
/// `content_width` and `content_height` equal `width` and `height` except for
/// a `scroll` container, where they are the extent of the scrolled content.
#derive(Eq, Debug)
pub(all) struct Frame {
  id : Int32
  x : Int32
  y : Int32
  width : Int32
  height : Int32
  content_width : Int32
  content_height : Int32
}

///|
/// A frame whose content extent equals its size.
pub fn Frame::new(
  id : Int32,
  x : Int32,
  y : Int32,
  width : Int32,
  height : Int32,
) -> Frame {
  { id, x, y, width, height, content_width: width, content_height: height, }
}

///|
fn clamp(v : Int32, lo : Int32, hi : Int32) -> Int32 {
  // `hi == 0` means "no maximum"; a minimum wins over a maximum.
  let v = if hi > 0 && v > hi { hi } else { v }
  if v < lo {
    lo
  } else {
    v
  }
}

///|
/// The smallest main-axis size flex may shrink `node` to: its `min_*` if set;
/// otherwise nothing for containers (a scroll container may shrink to
/// nothing) and labels and inputs in a row (they wrap or clip), and its own
/// size for everything else (a button, or a leaf in a column), so a squeezed
/// layout never cuts a control or a line of text in half.
fn auto_min(
  node : Element,
  explicit : Int32,
  basis : Int32,
  horizontal : Bool,
) -> Int32 {
  if explicit > 0 {
    explicit
  } else if is_container(node.kind) {
    0
  } else if horizontal && (node.kind == kind_label || node.kind == kind_input) {
    0
  } else {
    basis
  }
}

///|
fn non_negative(v : Int32) -> Int32 {
  if v < 0 {
    0
  } else {
    v
  }
}

///|
fn clamp_w(node : Element, v : Int32) -> Int32 {
  clamp(v, node.style.min_width, node.style.max_width)
}

///|
fn clamp_h(node : Element, v : Int32) -> Int32 {
  clamp(v, node.style.min_height, node.style.max_height)
}

///|
fn pad_h(node : Element) -> Int32 {
  node.style.padding.left + node.style.padding.right
}

///|
fn pad_v(node : Element) -> Int32 {
  node.style.padding.top + node.style.padding.bottom
}

///|
/// The size `node` prefers when at most `max_width` is available (0 =
/// unconstrained): its fixed width/height where set, else the measured text,
/// or the children's combined size. Always within the node's min/max.
fn preferred(
  node : Element,
  max_width : Int32,
  m : (String, String, Int32) -> (Int32, Int32),
) -> (Int32, Int32) {
  let st = node.style
  let avail = if st.width > 0 {
    st.width
  } else if max_width > 0 {
    max_width
  } else {
    0
  }
  let mut w = 0
  let mut h = 0
  if !is_container(node.kind) {
    let text = if node.kind == kind_input { "" } else { node.text }
    let (mw, mh) = m(node.kind, text, avail)
    w = mw
    h = mh
  } else {
    let inner = if avail > 0 { non_negative(avail - pad_h(node)) } else { 0 }
    let count = node.children.length()
    let gaps = if count > 1 { st.gap * (count - 1) } else { 0 }
    if node.kind == kind_row {
      let mut sum = 0
      let mut tallest = 0
      for child in node.children {
        let (cw, ch) = preferred(child, 0, m)
        sum = sum + cw
        if ch > tallest {
          tallest = ch
        }
      }
      w = sum + gaps + pad_h(node)
      h = tallest + pad_v(node)
    } else {
      let mut widest = 0
      let mut sum = 0
      for child in node.children {
        let (cw, ch) = preferred(child, inner, m)
        sum = sum + ch
        if cw > widest {
          widest = cw
        }
      }
      w = widest + pad_h(node)
      h = sum + gaps + pad_v(node)
    }
  }
  if st.width > 0 {
    w = st.width
  }
  if st.height > 0 {
    h = st.height
  }
  (clamp_w(node, w), clamp_h(node, h))
}

///|
/// Resolve main-axis sizes like CSS flexbox (flex-basis `basis`, items frozen
/// when they hit a min/max, remainder pixels going to earlier items). `maxv`
/// 0 means unbounded.
fn flex_sizes(
  basis : Array[Int32],
  grow : Array[Int32],
  shrink : Array[Int32],
  minv : Array[Int32],
  maxv : Array[Int32],
  avail : Int32,
) -> Array[Int32] {
  let n = basis.length()
  let size : Array[Int32] = []
  let frozen : Array[Bool] = []
  let mut hypothetical = 0
  for i = 0; i < n; i = i + 1 {
    let s = clamp(basis[i], minv[i], maxv[i])
    size.push(s)
    hypothetical = hypothetical + s
  }
  let growing = hypothetical <= avail
  for i = 0; i < n; i = i + 1 {
    frozen.push(
      if growing {
        grow[i] == 0
      } else {
        shrink[i] == 0 || basis[i] == 0
      },
    )
  }
  let mut round = 0
  while round <= n {
    round = round + 1
    let mut used = 0
    let mut weight_sum = 0
    let mut any = false
    for i = 0; i < n; i = i + 1 {
      if frozen[i] {
        used = used + size[i]
      } else {
        any = true
        used = used + basis[i]
        weight_sum = weight_sum +
          (if growing { grow[i] } else { shrink[i] * basis[i] })
      }
    }
    if !any || weight_sum == 0 {
      break
    }
    let free = avail - used
    let amount = if growing {
      if free > 0 {
        free
      } else {
        0
      }
    } else if free < 0 {
      -free
    } else {
      0
    }
    // Targets by weight; the remainder goes to the earliest unfrozen items.
    let target : Array[Int32] = Array::make(n, 0)
    let mut given = 0
    for i = 0; i < n; i = i + 1 {
      if !frozen[i] {
        let w = if growing { grow[i] } else { shrink[i] * basis[i] }
        let share = amount * w / weight_sum
        given = given + share
        target[i] = share
      }
    }
    let mut rest = amount - given
    for i = 0; i < n && rest > 0; i = i + 1 {
      let w = if growing { grow[i] } else { shrink[i] * basis[i] }
      if !frozen[i] && w > 0 {
        target[i] = target[i] + 1
        rest = rest - 1
      }
    }
    let mut violation = 0
    let clamped : Array[Int32] = Array::make(n, 0)
    for i = 0; i < n; i = i + 1 {
      if !frozen[i] {
        let raw = if growing {
          basis[i] + target[i]
        } else {
          basis[i] - target[i]
        }
        let c = clamp(non_negative(raw), minv[i], maxv[i])
        clamped[i] = c
        violation = violation + (c - raw)
      }
    }
    if violation == 0 {
      for i = 0; i < n; i = i + 1 {
        if !frozen[i] {
          size[i] = clamped[i]
          frozen[i] = true
        }
      }
      break
    }
    // Freeze the items that hit a bound (minimums if the total violation is
    // positive, maximums if negative) and resolve the rest again.
    for i = 0; i < n; i = i + 1 {
      if !frozen[i] {
        let raw = if growing {
          basis[i] + target[i]
        } else {
          basis[i] - target[i]
        }
        let c = clamped[i]
        if (violation > 0 && c > raw) || (violation < 0 && c < raw) {
          size[i] = c
          frozen[i] = true
        }
      }
    }
  }
  for i = 0; i < n; i = i + 1 {
    if !frozen[i] {
      size[i] = clamp(non_negative(basis[i]), minv[i], maxv[i])
    }
  }
  size
}

///|
/// Place `root` in a `width` x `height` viewport (negative sizes count as 0),
/// measuring text with the fallback metrics. See `layout_with`.
pub fn layout(root : Element, width : Int32, height : Int32) -> Array[Frame] {
  layout_with(root, width, height, fn(kind, text, max_width) {
    estimate_metrics(kind, text, max_width)
  })
}

///|
/// Place `root` in a `width` x `height` viewport, asking `measure` how big
/// each label, button or input wants to be. The root fills the viewport.
///
/// Containers are single-line flexboxes (see `Style`): `row` lays children
/// out horizontally, `column` vertically, `scroll` like a column whose
/// children keep their content size (nothing shrinks) and whose frame carries
/// the content extent for the host to scroll. Frames come out parents first,
/// in tree order.
pub fn layout_with(
  root : Element,
  width : Int32,
  height : Int32,
  measure : (String, String, Int32) -> (Int32, Int32),
) -> Array[Frame] {
  let out : Array[Frame] = []
  let w = non_negative(width)
  let h = non_negative(height)
  place_node(root, 0, 0, w, h, measure, out)
  out
}

///|
fn place_node(
  node : Element,
  x : Int32,
  y : Int32,
  width : Int32,
  height : Int32,
  m : (String, String, Int32) -> (Int32, Int32),
  out : Array[Frame],
) -> Unit {
  let frame_index = out.length()
  out.push({
    id: node.id,
    x,
    y,
    width,
    height,
    content_width: width,
    content_height: height,
  })
  let count = node.children.length()
  if count == 0 || !is_container(node.kind) {
    return
  }
  let st = node.style
  let scroll = node.kind == kind_scroll
  let horizontal = node.kind == kind_row
  let pl = st.padding.left
  let pt = st.padding.top
  let inner_w = non_negative(width - pad_h(node))
  let inner_h = non_negative(height - pad_v(node))
  // Children of a scroll container live in the container's own surface.
  let ox = if scroll { pl } else { x + pl }
  let oy = if scroll { pt } else { y + pt }
  let cross_inner = if horizontal { inner_h } else { inner_w }
  let gaps = if count > 1 { st.gap * (count - 1) } else { 0 }
  // Cross sizes that do not depend on the final main size (columns), and
  // main-axis bases.
  let basis : Array[Int32] = []
  let grow : Array[Int32] = []
  let shrink : Array[Int32] = []
  let minv : Array[Int32] = []
  let maxv : Array[Int32] = []
  let cross : Array[Int32] = []
  let mut sum_basis = 0
  for child in node.children {
    let cs = child.style
    let align = match cs.align_self {
      Some(a) => a
      None => st.align
    }
    if horizontal {
      let b = if cs.width > 0 {
        clamp_w(child, cs.width)
      } else {
        let (pw, _) = preferred(child, 0, m)
        pw
      }
      basis.push(b)
      minv.push(auto_min(child, cs.min_width, b, true))
      maxv.push(cs.max_width)
      cross.push(-1)
      sum_basis = sum_basis + b
    } else {
      let cw = if cs.width > 0 {
        clamp_w(child, cs.width)
      } else if align == Stretch {
        clamp_w(child, cross_inner)
      } else {
        let (pw, _) = preferred(child, cross_inner, m)
        if pw > cross_inner && cross_inner > 0 {
          cross_inner
        } else {
          pw
        }
      }
      let b = if cs.height > 0 {
        clamp_h(child, cs.height)
      } else if child.kind == kind_scroll && cs.grow > 0 {
        // Like CSS `flex: 1`: a growing scroll container starts empty and
        // takes what the siblings leave, instead of squeezing them.
        0
      } else {
        let (_, ph) = preferred(child, cw, m)
        ph
      }
      basis.push(b)
      minv.push(auto_min(child, cs.min_height, b, false))
      maxv.push(cs.max_height)
      cross.push(cw)
      sum_basis = sum_basis + b
    }
    grow.push(cs.grow)
    shrink.push(cs.shrink)
  }
  let main_inner = if horizontal { inner_w } else { inner_h }
  // A scroll container never squeezes its content: it grows to fit it.
  let main_avail = if scroll && sum_basis + gaps > main_inner {
    sum_basis + gaps
  } else {
    main_inner
  }
  let sizes = flex_sizes(
    basis,
    grow,
    shrink,
    minv,
    maxv,
    non_negative(main_avail - gaps),
  )
  let mut total = gaps
  for s in sizes {
    total = total + s
  }
  let leftover = non_negative(main_avail - total)
  let mut offset = 0
  let mut between = 0
  match st.justify {
    JustifyStart => ()
    JustifyCenter => offset = leftover / 2
    JustifyEnd => offset = leftover
    SpaceBetween => if count > 1 { between = leftover / (count - 1) }
  }
  let mut cursor = offset
  for i = 0; i < count; i = i + 1 {
    let child = node.children[i]
    let cs = child.style
    let align = match cs.align_self {
      Some(a) => a
      None => st.align
    }
    let main = sizes[i]
    let mut cross_size = cross[i]
    if cross_size < 0 {
      // Row child: its height may depend on the width it ended up with.
      cross_size = if cs.height > 0 {
        clamp_h(child, cs.height)
      } else if align == Stretch {
        clamp_h(child, cross_inner)
      } else {
        let (_, ph) = preferred(child, main, m)
        if ph > cross_inner && cross_inner > 0 {
          cross_inner
        } else {
          ph
        }
      }
    }
    let cross_offset = match align {
      Stretch | Start => 0
      Center => non_negative(cross_inner - cross_size) / 2
      End => non_negative(cross_inner - cross_size)
    }
    if horizontal {
      place_node(
        child,
        ox + cursor,
        oy + cross_offset,
        main,
        cross_size,
        m,
        out,
      )
    } else {
      place_node(
        child,
        ox + cross_offset,
        oy + cursor,
        cross_size,
        main,
        m,
        out,
      )
    }
    cursor = cursor + main + st.gap + between
  }
  if scroll {
    let content_h = pt + main_avail + st.padding.bottom
    let frame = out[frame_index]
    out[frame_index] = {
      ..frame,
      content_width: if width > pad_h(node) {
        width
      } else {
        pad_h(node)
      },
      content_height: if content_h > height {
        content_h
      } else {
        height
      },
    }
  }
}
