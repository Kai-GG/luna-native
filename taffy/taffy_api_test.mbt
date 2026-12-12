// Unit tests for TaffyTree public API, caching, Display::Grid placeholder,
// and Gentest harness negative verification (MIT License).

///|
test "gentest harness catches mismatches" {
  let err = run_gentest_fixture(
    "intentional_mismatch", "1|M,M|(w=100;h=50#0,0,999,50)",
  )
  assert_true(err is Some(_))
}

///|
test "tree lifecycle, mutation, and dirty tracking" {
  let tree = @taffy.TaffyTree::new()
  let c1 = tree.new_leaf({
    ..@taffy.Style::default(),
    size: { width: Length(40.0), height: Length(20.0), },
  })
  let c2 = tree.new_leaf({
    ..@taffy.Style::default(),
    size: { width: Length(60.0), height: Length(30.0), },
  })
  let root = tree.new_with_children(
    {
      ..@taffy.Style::default(),
      display: Flex,
      flex_direction: Row,
      gap: { width: Length(10.0), height: Length(0.0), },
    },
    [c1, c2],
  )
  assert_eq(tree.child_count(root), 2)
  assert_eq(tree.parent(c1), Some(root))
  assert_eq(tree.children(root).length(), 2)
  assert_true(tree.dirty(root))

  tree.compute_layout(root, { width: MaxContent, height: MaxContent, })
  assert_false(tree.dirty(root))
  assert_eq(tree.layout(root).size.width, 110.0)
  assert_eq(tree.layout(root).size.height, 30.0)
  assert_eq(tree.layout(c2).location.x, 50.0)

  // Setting an identical style keeps cache intact
  tree.set_style(c1, tree.style(c1))
  assert_false(tree.dirty(root))

  // Changing child style marks ancestors dirty and recomputes accurately
  tree.set_style(c1, {
    ..tree.style(c1),
    size: { width: Length(80.0), height: Length(20.0), },
  })
  assert_true(tree.dirty(root))
  tree.compute_layout(root, { width: MaxContent, height: MaxContent, })
  assert_eq(tree.layout(root).size.width, 150.0)
  assert_eq(tree.layout(c2).location.x, 90.0)

  // Remove child and reuse slot
  tree.remove_child(root, c1)
  assert_eq(tree.child_count(root), 1)
  assert_eq(tree.parent(c1), None)
  tree.remove(c1)
  let c3 = tree.new_leaf({
    ..@taffy.Style::default(),
    size: { width: Length(25.0), height: Length(25.0), },
  })
  tree.set_children(root, [c3, c2])
  tree.compute_layout(root, { width: MaxContent, height: MaxContent, })
  assert_eq(tree.layout(root).size.width, 95.0)

  tree.clear()
  let fresh = tree.new_leaf(@taffy.Style::default())
  assert_eq(fresh.id, 0)
}

///|
test "custom leaf measure callback and cache hit on repeated layout" {
  let tree = @taffy.TaffyTree::new()
  let leaf = tree.new_leaf(@taffy.Style::default())
  let root = tree.new_with_children(
    {
      ..@taffy.Style::default(),
      padding: {
        left: Length(8.0),
        right: Length(8.0),
        top: Length(4.0),
        bottom: Length(4.0),
      },
    },
    [leaf],
  )
  let calls : Ref[Int32] = { val: 0, }
  let measure = fn(
    known : @taffy.Size[Double?],
    _avail : @taffy.Size[@taffy.AvailableSpace],
    _id : @taffy.NodeId,
    _style : @taffy.Style,
  ) -> @taffy.Size[Double] {
    calls.val = calls.val + 1
    {
      width: known.width.unwrap_or(50.0),
      height: known.height.unwrap_or(20.0),
    }
  }
  tree.compute_layout_with_measure(
    root,
    { width: MaxContent, height: MaxContent, },
    measure,
  )
  let first_calls = calls.val
  assert_true(first_calls > 0)
  assert_eq(tree.layout(root).size.width, 66.0)
  assert_eq(tree.layout(root).size.height, 28.0)
  assert_eq(tree.layout(root).content_box_width(), 50.0)
  assert_eq(tree.layout(root).content_box_height(), 20.0)
  assert_eq(tree.layout(root).content_size().width, 66.0)

  // Second layout with identical inputs should hit cache (0 additional measure calls)
  tree.compute_layout_with_measure(
    root,
    { width: MaxContent, height: MaxContent, },
    measure,
  )
  assert_eq(calls.val, first_calls)
}

///|
test "rounding toggle and unrounded layout" {
  let tree = @taffy.TaffyTree::new()
  let c1 = tree.new_leaf({ ..@taffy.Style::default(), flex_grow: 1.0, })
  let c2 = tree.new_leaf({ ..@taffy.Style::default(), flex_grow: 1.0, })
  let c3 = tree.new_leaf({ ..@taffy.Style::default(), flex_grow: 1.0, })
  let root = tree.new_with_children(
    {
      ..@taffy.Style::default(),
      size: { width: Length(100.0), height: Length(20.0), },
    },
    [c1, c2, c3],
  )
  tree.enable_rounding()
  tree.compute_layout(root, { width: MaxContent, height: MaxContent, })
  assert_eq(
    tree.layout(c1).size.width +
    tree.layout(c2).size.width +
    tree.layout(c3).size.width,
    100.0,
  )
  assert_true((tree.unrounded_layout(c1).size.width - 100.0 / 3.0).abs() < 0.01)

  tree.disable_rounding()
  assert_true((tree.layout(c1).size.width - 100.0 / 3.0).abs() < 0.01)
}

///|
test "display none hides subtree and grid placeholder returns cleanly" {
  let tree = @taffy.TaffyTree::new()
  let hidden_child = tree.new_leaf({
    ..@taffy.Style::default(),
    size: { width: Length(50.0), height: Length(50.0), },
  })
  let hidden = tree.new_with_children(
    { ..@taffy.Style::default(), display: None, },
    [hidden_child],
  )
  let grid_item = tree.new_leaf({
    ..@taffy.Style::default(),
    size: { width: Length(30.0), height: Length(20.0), },
  })
  let grid_box = tree.new_with_children(
    { ..@taffy.Style::default(), display: Grid, },
    [grid_item],
  )
  let root = tree.new_with_children(@taffy.Style::default(), [hidden, grid_box])
  tree.compute_layout(root, { width: MaxContent, height: MaxContent, })
  assert_eq(tree.layout(hidden).size.width, 0.0)
  assert_eq(tree.layout(hidden_child).size.width, 0.0)
  assert_eq(tree.layout(grid_box).size.width, 30.0)
  assert_eq(tree.layout(grid_box).size.height, 20.0)
}
