///|
test "initial tree mounts parent first" {
  assert_eq(initial(column(1, [label(2, "a"), button(3, "b")])), [
    Create(1, 0, 0, "column", ""),
    Create(2, 1, 0, "label", "a"),
    Create(3, 1, 1, "button", "b"),
  ])
}

///|
test "equal trees need no patch" {
  let t = column(1, [label(2, "a"), button(3, "b")])
  assert_eq(update(t, t), [])
}

///|
test "a changed text becomes SetText only" {
  let a = column(1, [label(2, "a"), button(3, "b")])
  let b = column(1, [label(2, "z"), button(3, "b")])
  assert_eq(update(a, b), [SetText(2, "z")])
  assert_false(changes_structure(update(a, b)))
}

///|
test "added and removed children are patched in place" {
  let a = column(1, [label(2, "a"), label(3, "b")])
  let b = column(1, [label(3, "b"), label(4, "c")])
  // 3 moves to the front relative to nothing else kept: only 2 vanishes.
  assert_eq(update(a, b), [Remove(2), Create(4, 1, 1, "label", "c")])
  assert_true(changes_structure(update(a, b)))
}

///|
test "a subtree is created below an existing parent" {
  let a = column(1, [label(2, "a")])
  let b = column(1, [label(2, "a"), row(3, [button(4, "x"), button(5, "y")])])
  assert_eq(update(a, b), [
    Create(3, 1, 1, "row", ""),
    Create(4, 3, 0, "button", "x"),
    Create(5, 3, 1, "button", "y"),
  ])
}

///|
test "reordered siblings are removed then remounted" {
  let a = column(1, [label(2, "a"), label(3, "b")])
  let b = column(1, [label(3, "b"), label(2, "a")])
  assert_eq(update(a, b), [
    Remove(3),
    Remove(2),
    Create(3, 1, 0, "label", "b"),
    Create(2, 1, 1, "label", "a"),
  ])
}

///|
test "a changed kind replaces the node" {
  let a = column(1, [label(2, "a")])
  let b = column(1, [button(2, "a")])
  assert_eq(update(a, b), [Remove(2), Create(2, 1, 0, "button", "a")])
}

///|
test "a changed root remounts the whole window" {
  assert_eq(update(label(1, "a"), button(1, "a")), [
    Remove(1),
    Create(1, 0, 0, "button", "a"),
  ])
  assert_eq(update(label(1, "a"), label(7, "a")), [
    Remove(1),
    Create(7, 0, 0, "label", "a"),
  ])
}

///|
test "an ID that moves to another parent is removed before it is created" {
  let a = column(1, [row(2, [label(4, "x")]), row(3, [])])
  let b = column(1, [row(2, []), row(3, [label(4, "x")])])
  assert_eq(update(a, b), [Remove(4), Create(4, 3, 0, "label", "x")])
}
