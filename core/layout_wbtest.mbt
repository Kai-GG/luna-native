///|
test "nested layout partitions and distributes remainders" {
  let root = column(1, [row(2, [label(3, ""), button(4, "")]), label(5, "")])
  assert_eq(layout(root, 101, 51), [
    { id: 1, x: 0, y: 0, width: 101, height: 51, },
    { id: 2, x: 0, y: 0, width: 101, height: 22, },
    { id: 3, x: 0, y: 0, width: 47, height: 22, },
    { id: 4, x: 55, y: 0, width: 46, height: 22, },
    { id: 5, x: 0, y: 30, width: 101, height: 21, },
  ])
}

///|
test "tiny and negative sizes stay bounded" {
  let root = row(1, [label(2, ""), label(3, "")])
  assert_eq(layout(root, 1, -3), [
    { id: 1, x: 0, y: 0, width: 1, height: 0, },
    { id: 2, x: 0, y: 0, width: 0, height: 0, },
    { id: 3, x: 1, y: 0, width: 0, height: 0, },
  ])
}

///|
test "fixed sizes are honoured and the rest is shared" {
  let root = column(1, [
    label(2, "", size=30),
    label(3, ""),
    label(4, ""),
    button(5, "", size=20),
  ])
  // usable height 200 - 3*8 = 176; fixed 50; the two flexible children get 63.
  assert_eq(layout(root, 100, 200), [
    { id: 1, x: 0, y: 0, width: 100, height: 200, },
    { id: 2, x: 0, y: 0, width: 100, height: 30, },
    { id: 3, x: 0, y: 38, width: 100, height: 63, },
    { id: 4, x: 0, y: 109, width: 100, height: 63, },
    { id: 5, x: 0, y: 180, width: 100, height: 20, },
  ])
}

///|
test "fixed sizes are clamped to the space left" {
  let root = column(1, [
    label(2, "", size=100),
    label(3, "", size=100),
    label(4, ""),
  ])
  let frames = layout(root, 50, 120)
  // usable 120 - 16 = 104: first takes 100, second only 4, third nothing.
  assert_eq(frames[1].height, 100)
  assert_eq(frames[2].height, 4)
  assert_eq(frames[3].height, 0)
}
