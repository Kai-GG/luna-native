// Incremental rounding must give exactly the layouts a full rounding pass gives
// (MIT License, part of the Luna Native taffy package).

///|
priv struct Lcg {
  mut state : Int32
}

///|
fn Lcg::next(self : Lcg, bound : Int32) -> Int32 {
  self.state = (self.state * 1103515245 + 12345) % 2147483647
  if self.state < 0 {
    self.state = -self.state
  }
  self.state % bound
}

///|
fn fractional(n : Int32) -> Double {
  10.0 + n.to_double() * 0.37
}

///|
fn leaf_style(w : Int32, absolute : Bool) -> @taffy.Style {
  if absolute {
    {
      ..@taffy.Style::default(),
      position: Absolute,
      size: { width: Length(fractional(w)), height: Length(7.3), },
      inset: {
        left: Length(fractional(w) / 3.0),
        right: Auto,
        top: Length(1.7),
        bottom: Auto,
      },
    }
  } else {
    {
      ..@taffy.Style::default(),
      size: { width: Length(fractional(w)), height: Length(9.1), },
    }
  }
}

///|
fn all_layouts(
  tree : @taffy.TaffyTree,
  nodes : Array[@taffy.NodeId],
) -> Array[@taffy.Layout] {
  nodes.map(fn(n) { tree.layout(n) })
}

///|
test "incremental rounding equals a full rounding pass after random edits" {
  let tree = @taffy.TaffyTree::new()
  let rng : Lcg = { state: 7, }
  let rows : Array[@taffy.NodeId] = []
  let leaves : Array[@taffy.NodeId] = []
  let nodes : Array[@taffy.NodeId] = []
  for r in 0..<12 {
    let row_leaves : Array[@taffy.NodeId] = []
    for c in 0..<6 {
      let n = tree.new_leaf(leaf_style(r * 6 + c, r % 4 == 3 && c == 5))
      row_leaves.push(n)
      leaves.push(n)
      nodes.push(n)
    }
    let row = tree.new_with_children(
      {
        ..@taffy.Style::default(),
        display: Flex,
        flex_direction: Row,
        gap: { width: Length(2.3), height: Length(0.0), },
        padding: {
          left: Length(1.1),
          right: Length(1.1),
          top: Length(0.7),
          bottom: Length(0.7),
        },
        size: { width: Auto, height: Length(14.4), },
      },
      row_leaves,
    )
    rows.push(row)
    nodes.push(row)
  }
  let root = tree.new_with_children(
    {
      ..@taffy.Style::default(),
      display: Flex,
      flex_direction: Column,
      gap: { width: Length(0.0), height: Length(3.3), },
      size: { width: Length(300.5), height: Length(400.5), },
    },
    rows,
  )
  nodes.push(root)
  let avail : @taffy.Size[@taffy.AvailableSpace] = {
    width: Definite(300.5),
    height: Definite(400.5),
  }
  tree.compute_layout(root, avail)
  for step in 0..<150 {
    match rng.next(5) {
      0 => {
        let leaf = leaves[rng.next(leaves.length())]
        tree.set_style(leaf, leaf_style(rng.next(40), false))
      }
      1 => {
        let row = rows[rng.next(rows.length())]
        tree.set_style(row, {
          ..tree.style(row),
          gap: {
            width: Length(rng.next(9).to_double() * 0.7),
            height: Length(0.0),
          },
        })
      }
      2 => {
        // Detach a leaf and attach it to another row.
        let leaf = leaves[rng.next(leaves.length())]
        match tree.parent(leaf) {
          Some(p) => tree.remove_child(p, leaf)
          None => ()
        }
        tree.add_child(rows[rng.next(rows.length())], leaf)
      }
      3 => {
        let leaf = leaves[rng.next(leaves.length())]
        tree.set_style(leaf, leaf_style(rng.next(40), rng.next(2) == 0))
      }
      _ =>
        tree.set_style(root, {
          ..tree.style(root),
          size: {
            width: Length(280.5 + rng.next(30).to_double() * 0.5),
            height: Length(400.5),
          },
        })
    }
    tree.compute_layout(root, avail)
    let incremental = all_layouts(tree, nodes)
    // Throw every rounded layout away and round again from the same
    // unrounded layouts.
    tree.enable_rounding()
    tree.compute_layout(root, avail)
    let full = all_layouts(tree, nodes)
    for i = 0; i < nodes.length(); i = i + 1 {
      if incremental[i] != full[i] {
        fail("step \{step}: node \{i} differs")
      }
    }
  }
}
