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
/// Evenly divides available space between children with an eight pixel gap.
/// Remainder pixels go to earlier children; dimensions are clamped to zero.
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
  if count == 0 || (node.kind != "row" && node.kind != "column") {
    return
  }
  let span = if node.kind == "row" { width } else { height }
  // Keep the gap bounded even in a very small container.
  let gap = if count <= 1 {
    0
  } else if span / (count - 1) < 8 {
    span / (count - 1)
  } else {
    8
  }
  let usable = span - gap * (count - 1)
  let each = usable / count
  let remainder = usable % count
  let mut offset = 0
  for i = 0; i < count; i = i + 1 {
    let size = each + (if i < remainder { 1 } else { 0 })
    if node.kind == "row" {
      layout_node(node.children[i], x + offset, y, size, height, out)
    } else {
      layout_node(node.children[i], x, y + offset, width, size, out)
    }
    offset = offset + size + gap
  }
}
