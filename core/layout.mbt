///|
/// Rectangles use integer logical pixels relative to the window content origin.
#derive(Eq, Debug)
pub(all) struct Frame {
  id : Int32
  x : Int32
  y : Int32
  width : Int32
  height : Int32
}

///|
/// Place `root` in a `width` x `height` viewport (negative sizes count as 0).
///
/// `row` and `column` containers split their main axis with an eight pixel
/// gap (smaller when space is scarce). A child with a positive `size` takes
/// that extent, limited to what is left; the remaining space is divided
/// equally between the other children, the remainder pixels going to the
/// earlier ones. Every child spans the container's full cross axis. There is
/// no text measurement, wrapping or alignment.
pub fn layout(root : Element, width : Int32, height : Int32) -> Array[Frame] {
  let result : Array[Frame] = []
  layout_node(
    root,
    0,
    0,
    if width < 0 {
      0
    } else {
      width
    },
    if height < 0 {
      0
    } else {
      height
    },
    result,
  )
  result
}

///|
fn layout_node(
  node : Element,
  x : Int32,
  y : Int32,
  width : Int32,
  height : Int32,
  out : Array[Frame],
) -> Unit {
  out.push({ id: node.id, x, y, width, height, })
  let count = node.children.length()
  if count == 0 || (node.kind != kind_row && node.kind != kind_column) {
    return
  }
  let horizontal = node.kind == kind_row
  let span = if horizontal { width } else { height }
  let n = count
  // Keep the gap bounded even in a very small container.
  let gap = if n <= 1 {
    0
  } else if span / (n - 1) < 8 {
    span / (n - 1)
  } else {
    8
  }
  let usable = span - gap * (n - 1)
  // Fixed children first, in order, limited to the space that is left.
  let sizes : Array[Int32] = []
  let mut left = usable
  let mut flex : Int32 = 0
  for child in node.children {
    if child.size > 0 {
      let s = if child.size < left { child.size } else { left }
      sizes.push(s)
      left = left - s
    } else {
      sizes.push(-1)
      flex = flex + 1
    }
  }
  let each = if flex > 0 { left / flex } else { 0 }
  let remainder = if flex > 0 { left % flex } else { 0 }
  let mut seen : Int32 = 0
  let mut offset : Int32 = 0
  for i = 0; i < count; i = i + 1 {
    let size = if sizes[i] >= 0 {
      sizes[i]
    } else {
      let s = each + (if seen < remainder { 1 } else { 0 })
      seen = seen + 1
      s
    }
    if horizontal {
      layout_node(node.children[i], x + offset, y, size, height, out)
    } else {
      layout_node(node.children[i], x, y + offset, width, size, out)
    }
    offset = offset + size + gap
  }
}
