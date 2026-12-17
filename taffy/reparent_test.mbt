// Regression tests: reparenting a node, and the measure contract of leaves.

///|
fn plain_leaf(tree : @taffy.TaffyTree, w : Double, h : Double) -> @taffy.NodeId {
  tree.new_leaf({
    ..@taffy.Style::default(),
    size: { width: Length(w), height: Length(h), },
  })
}

///|
test "set_children keeps the parent of a child that moved to another container" {
  let tree = @taffy.TaffyTree::new()
  let c = plain_leaf(tree, 10.0, 10.0)
  let p1 = tree.new_with_children(@taffy.Style::default(), [c])
  let p2 = tree.new_with_children(@taffy.Style::default(), [])
  // The new owner takes the child first, the old one lets go afterwards.
  tree.set_children(p2, [c])
  assert_eq(tree.parent(c), Some(p2))
  tree.set_children(p1, [])
  assert_eq(tree.parent(c), Some(p2))
  assert_eq(tree.children(p1).length(), 0)
  assert_eq(tree.children(p2), [c])
}

///|
test "remove_child and remove keep the parent of a child that moved" {
  let tree = @taffy.TaffyTree::new()
  let c = plain_leaf(tree, 10.0, 10.0)
  let p1 = tree.new_with_children(@taffy.Style::default(), [c])
  let p2 = tree.new_with_children(@taffy.Style::default(), [])
  tree.set_children(p2, [c])
  // `c` is still listed by p1, but p2 owns it now.
  tree.remove_child(p1, c)
  assert_eq(tree.parent(c), Some(p2))
  let d = plain_leaf(tree, 10.0, 10.0)
  let q1 = tree.new_with_children(@taffy.Style::default(), [d])
  let q2 = tree.new_with_children(@taffy.Style::default(), [])
  tree.set_children(q2, [d])
  tree.remove(q1)
  assert_eq(tree.parent(d), Some(q2))
}

///|
test "dirtiness still reaches the new parent after the old one let go" {
  let tree = @taffy.TaffyTree::new()
  let c = plain_leaf(tree, 10.0, 10.0)
  let p1 = tree.new_with_children(@taffy.Style::default(), [c])
  let p2 = tree.new_with_children(@taffy.Style::default(), [])
  let root = tree.new_with_children(@taffy.Style::default(), [p1, p2])
  tree.set_children(p2, [c])
  tree.set_children(p1, [])
  let avail : @taffy.Size[@taffy.AvailableSpace] = {
    width: Definite(100.0),
    height: Definite(100.0),
  }
  tree.compute_layout(root, avail)
  assert_false(tree.dirty(root))
  // An incremental update of the moved child must dirty its new ancestors.
  tree.set_style(c, {
    ..tree.style(c),
    size: { width: Length(30.0), height: Length(10.0), },
  })
  assert_true(tree.dirty(p2))
  assert_true(tree.dirty(root))
  tree.compute_layout(root, avail)
  assert_eq(tree.layout(c).size.width, 30.0)
}

///|
test "a leaf measure gets content-box known sizes, padding and border excluded" {
  let tree = @taffy.TaffyTree::new()
  let leaf = tree.new_leaf({
    ..@taffy.Style::default(),
    padding: {
      left: Length(5.0),
      right: Length(5.0),
      top: Length(3.0),
      bottom: Length(3.0),
    },
    border: {
      left: Length(2.0),
      right: Length(2.0),
      top: Length(1.0),
      bottom: Length(1.0),
    },
    size: { width: Auto, height: Auto, },
  })
  let seen : Array[@taffy.Size[Double?]] = []
  // A stretched flex item in a row of height 100: the height is known.
  let root = tree.new_with_children(
    {
      ..@taffy.Style::default(),
      display: Flex,
      flex_direction: Row,
      align_items: @taffy.AlignItems::stretch(),
    },
    [leaf],
  )
  tree.compute_layout_with_measure(
    root,
    { width: Definite(200.0), height: Definite(100.0), },
    fn(known, _avail, _id, _style) {
      seen.push(known)
      // An image-like leaf: twice as wide as tall.
      match (known.width, known.height) {
        (None, Some(h)) => { width: h * 2.0, height: h, }
        (Some(w), None) => { width: w, height: w / 2.0, }
        _ => { width: 40.0, height: 20.0, }
      }
    },
  )
  // Border-box height 100 = content 92 plus 2 * 3 padding and 2 * 1 border.
  assert_true(seen.any(fn(k) { k.height == Some(92.0) }))
  assert_false(seen.any(fn(k) { k.height == Some(100.0) }))
  // The width follows from the content height, then padding and border are
  // added once: 92 * 2 + 14 = 198.
  assert_eq(tree.layout(leaf).size.height, 100.0)
  assert_eq(tree.layout(leaf).size.width, 198.0)
}
