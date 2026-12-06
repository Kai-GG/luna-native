///|
test "nested layout partitions and distributes remainders" {
  let root : Element = {
    id: 1,
    kind: "column",
    text: "",
    children: [
      {
        id: 2,
        kind: "row",
        text: "",
        children: [
          { id: 3, kind: "label", text: "", children: [], },
          { id: 4, kind: "button", text: "", children: [], },
        ],
      },
      { id: 5, kind: "label", text: "", children: [], },
    ],
  }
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
  let root : Element = {
    id: 1,
    kind: "row",
    text: "",
    children: [
      { id: 2, kind: "label", text: "", children: [], },
      { id: 3, kind: "label", text: "", children: [], },
    ],
  }
  assert_eq(layout(root, 1, -3), [
    { id: 1, x: 0, y: 0, width: 1, height: 0, },
    { id: 2, x: 0, y: 0, width: 0, height: 0, },
    { id: 3, x: 1, y: 0, width: 0, height: 0, },
  ])
}
