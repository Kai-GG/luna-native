///|
test "counter emits only a text update" {
  let a : Counter = { count: 0, }
  let b = a.increment()
  assert_eq(update(a.view(), b.view()), [SetText(2, "Count: 1")])
}

///|
test "initial tree mounts parent first" {
  let a : Counter = { count: 0, }
  assert_eq(initial(a.view()), [
    Create(1, 0, 0, "column", ""),
    Create(2, 1, 0, "label", "Count: 0"),
    Create(3, 1, 1, "button", "Increment"),
  ])
}

///|
test "events target the button only" {
  let a : Counter = { count: 0, }
  assert_eq(a.press(2), a)
  assert_eq(a.press(3).press(3).count, 2)
}

///|
test "reordered children are removed before remounting" {
  let a : Element = {
    id: 1,
    kind: "column",
    text: "",
    children: [
      { id: 2, kind: "label", text: "a", children: [], },
      { id: 3, kind: "label", text: "b", children: [], },
    ],
  }
  let b : Element = {
    id: 1,
    kind: "column",
    text: "",
    children: [a.children[1], a.children[0]],
  }
  assert_eq(update(a, b), [
    Remove(1),
    Create(1, 0, 0, "column", ""),
    Create(3, 1, 0, "label", "b"),
    Create(2, 1, 1, "label", "a"),
  ])
}
