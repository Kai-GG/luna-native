///|
struct TreeApp {
  runtime : Runtime
  nodes : Signal[Array[TreeNode]]
  picks : Array[String]
  activations : Array[String]
  toggles : Array[(String, Bool)]
  sel : Signal[String?]
  controlled : Bool
  mut handle : TreeHandle?
}

///|
impl App for TreeApp with fn runtime(self) {
  self.runtime
}

///|
impl App for TreeApp with fn view(_) {
  column(1, [tree_element(2, 3, 4, style={ ..Style::new(), flex_grow: 1.0, })])
}

///|
impl App for TreeApp with fn setup(self) {
  let rt = self.runtime
  self.handle = Some(
    if self.controlled {
      rt.bind_tree(
        2,
        3,
        4,
        fn() { self.nodes.get() },
        selected=fn() { self.sel.get() },
        on_select=fn(i) {
          self.picks.push(i)
          self.sel.set(Some(i))
        },
        on_activate=fn(i) { self.activations.push(i) },
        on_toggle=fn(i, e) { self.toggles.push((i, e)) },
      )
    } else {
      rt.bind_tree(
        2,
        3,
        4,
        fn() { self.nodes.get() },
        on_select=fn(i) { self.picks.push(i) },
        on_activate=fn(i) { self.activations.push(i) },
        on_toggle=fn(i, e) { self.toggles.push((i, e)) },
      )
    },
  )
}

///|
fn small_tree() -> Array[TreeNode] {
  [
    TreeNode::new("src", "src", icon="D", badge="3", expanded=true, children=[
      TreeNode::new("src/core", "core", icon="D", children=[
        TreeNode::leaf("src/core/a.mbt", "a.mbt"),
        TreeNode::leaf("src/core/b.mbt", "b.mbt"),
      ]),
      TreeNode::leaf("src/main.mbt", "main.mbt", badge="M"),
    ]),
    TreeNode::new("docs", "docs", children=[TreeNode::leaf("docs/x.md", "x.md")]),
    TreeNode::leaf("README", "README"),
  ]
}

///|
fn big_tree() -> Array[TreeNode] {
  let top : Array[TreeNode] = []
  for i in 0..<10 {
    let mids : Array[TreeNode] = []
    for j in 0..<10 {
      let leaves : Array[TreeNode] = []
      for k in 0..<10 {
        leaves.push(TreeNode::leaf("n\{i}.\{j}.\{k}", "leaf \{i}.\{j}.\{k}"))
      }
      mids.push(TreeNode::new("n\{i}.\{j}", "mid \{i}.\{j}", children=leaves))
    }
    top.push(TreeNode::new("n\{i}", "top \{i}", children=mids))
  }
  top
}

///|
fn start_tree(
  nodes : Array[TreeNode],
  controlled~ : Bool = false,
) -> (Session[MemoryHost, TreeApp], TreeApp, MemoryHost) {
  let host = MemoryHost::new(width=400, height=400)
  let runtime = Runtime::new()
  let app : TreeApp = {
    runtime,
    nodes: Signal::new(runtime, nodes),
    picks: [],
    activations: [],
    toggles: [],
    sel: Signal::new(runtime, None),
    controlled,
    handle: None,
  }
  match Session::start(host, app) {
    Ok(s) => (s, app, host)
    Err(_) => panic()
  }
}

///|
fn tree_rows(host : MemoryHost) -> Array[Int32] {
  host.children_of(4).unwrap_or([])
}

///|
/// The label of a row: the text of its label cell (the 3rd label-ish child
/// after the guides and the toggle; found by walking the row's children).
fn tree_row_labels(host : MemoryHost) -> Array[String] {
  let out : Array[String] = []
  for r in tree_rows(host) {
    let cells = host.children_of(r).unwrap()
    // the label is the child before the badge, the badge is last
    let mut text = ""
    let mut i = 0
    while i < cells.length() - 1 {
      i += 1
    }
    if cells.length() >= 2 {
      text = host.text_of(cells[cells.length() - 2]).unwrap_or("")
    }
    out.push(text)
  }
  out
}

///|
test "tree: expanded nodes show their children, collapsed ones hide them" {
  let (session, app, host) = start_tree(small_tree())
  let h = app.handle.unwrap()
  // src starts expanded, core and docs collapsed
  assert_eq(h.visible(), ["src", "src/core", "src/main.mbt", "docs", "README"])
  assert_eq(tree_row_labels(host), ["src", "core", "main.mbt", "docs", "README"])
  assert_true(h.is_expanded("src"))
  assert_true(!h.is_expanded("docs"))
  // a toggle glyph per kind of row
  let cells = host.children_of(tree_rows(host)[0]).unwrap()
  assert_eq(host.text_of(cells[0]), Some("\u{25BE}"))
  let leaf_cells = host.children_of(tree_rows(host)[4]).unwrap()
  assert_eq(host.text_of(leaf_cells[0]), Some(""))
  // indentation guides: depth 1 rows have one more child than depth 0
  let d1 = host.children_of(tree_rows(host)[1]).unwrap()
  assert_eq(d1.length(), cells.length() + 1)
  let st = session.stats()
  assert_eq(st.view_evals, 1)
  assert_eq(st.full_commits, 0)
}

///|
test "tree: clicking the triangle toggles, a click on the row selects" {
  let (session, app, host) = start_tree(small_tree())
  let h = app.handle.unwrap()
  let docs_row = tree_rows(host)[3]
  let toggle = host.children_of(docs_row).unwrap()[0]
  host.click(toggle)
  assert_true(session.pump() is Ok(true))
  assert_eq(h.visible(), [
    "src", "src/core", "src/main.mbt", "docs", "docs/x.md", "README",
  ])
  assert_eq(app.toggles, [("docs", true)])
  // the glyph changed in place
  assert_eq(host.text_of(toggle), Some("\u{25BE}"))
  host.click(toggle)
  assert_true(session.pump() is Ok(true))
  assert_eq(h.visible().length(), 5)
  assert_eq(app.toggles, [("docs", true), ("docs", false)])
  // selecting
  host.click(tree_rows(host)[2])
  assert_true(session.pump() is Ok(true))
  assert_eq(h.selected(), Some("src/main.mbt"))
  assert_eq(app.picks, ["src/main.mbt"])
  assert_eq(host.focused_id(), 2)
  assert_true(
    host.visual_of(tree_rows(host)[2]).unwrap().background_color is Some(_),
  )
  assert_true(
    host.visual_of(tree_rows(host)[0]).unwrap().background_color is None,
  )
  // double click on a row with children activates and toggles it
  host.double_click(tree_rows(host)[3])
  assert_true(session.pump() is Ok(true))
  assert_eq(app.activations, ["docs"])
  assert_true(h.is_expanded("docs"))
  assert_eq(session.stats().full_commits, 0)
}

///|
test "tree: Up and Down walk the visible rows, Left and Right fold and unfold" {
  let (session, app, host) = start_tree(small_tree())
  let h = app.handle.unwrap()
  host.user_focus(2)
  assert_true(session.pump() is Ok(true))
  host.press_key("ArrowDown", 0)
  assert_true(session.pump() is Ok(true))
  assert_eq(h.selected(), Some("src"))
  host.press_key("ArrowDown", 0)
  assert_true(session.pump() is Ok(true))
  assert_eq(h.selected(), Some("src/core"))
  // Right on a collapsed node expands it, Right again steps into it
  host.press_key("ArrowRight", 0)
  assert_true(session.pump() is Ok(true))
  assert_true(h.is_expanded("src/core"))
  assert_eq(h.selected(), Some("src/core"))
  host.press_key("ArrowRight", 0)
  assert_true(session.pump() is Ok(true))
  assert_eq(h.selected(), Some("src/core/a.mbt"))
  // Right on a leaf does nothing; Left goes to the parent, then collapses it
  host.press_key("ArrowRight", 0)
  assert_true(session.pump() is Ok(true))
  assert_eq(h.selected(), Some("src/core/a.mbt"))
  host.press_key("ArrowLeft", 0)
  assert_true(session.pump() is Ok(true))
  assert_eq(h.selected(), Some("src/core"))
  host.press_key("ArrowLeft", 0)
  assert_true(session.pump() is Ok(true))
  assert_true(!h.is_expanded("src/core"))
  assert_eq(h.selected(), Some("src/core"))
  // Left on a collapsed node moves to its parent
  host.press_key("ArrowLeft", 0)
  assert_true(session.pump() is Ok(true))
  assert_eq(h.selected(), Some("src"))
  // Up at the first row stays; End and Home jump
  host.press_key("ArrowUp", 0)
  assert_true(session.pump() is Ok(true))
  assert_eq(h.selected(), Some("src"))
  host.press_key("End", 0)
  assert_true(session.pump() is Ok(true))
  assert_eq(h.selected(), Some("README"))
  host.press_key("ArrowDown", 0)
  assert_true(session.pump() is Ok(true))
  assert_eq(h.selected(), Some("README"))
  host.press_key("Home", 0)
  assert_true(session.pump() is Ok(true))
  assert_eq(h.selected(), Some("src"))
  host.press_key("Enter", 0)
  assert_true(session.pump() is Ok(true))
  assert_eq(app.activations, ["src"])
  assert_eq(app.toggles, [("src/core", true), ("src/core", false)])
  assert_eq(session.stats().view_evals, 1)
  assert_eq(session.stats().full_commits, 0)
}

///|
test "tree: 1,110 nodes expanded stay virtualized and navigable" {
  let (session, app, host) = start_tree(big_tree())
  let h = app.handle.unwrap()
  assert_eq(h.visible().length(), 10)
  h.expand_all()
  assert_true(session.pump() is Ok(true))
  assert_eq(h.visible().length(), 1110)
  assert_true(tree_rows(host).length() <= 40)
  assert_true(host.node_count() < 40 + tree_rows(host).length() * 8)
  assert_eq(host.frame_of(3).unwrap().content_height, 1110 * 24)
  // keyboard to the end
  host.user_focus(2)
  host.press_key("End", 0)
  assert_true(session.pump() is Ok(true))
  assert_eq(h.selected(), Some("n9.9.9"))
  assert_true(tree_rows(host).length() <= 40)
  assert_true(host.scroll_of(3).unwrap().1 > 20000)
  // collapse all
  h.collapse_all()
  assert_true(session.pump() is Ok(true))
  assert_eq(h.visible().length(), 10)
  assert_eq(tree_rows(host).length(), 10)
  assert_eq(session.stats().full_commits, 0)
}

///|
test "tree: expanding and collapsing touches only the rows concerned" {
  let (session, app, host) = start_tree(big_tree())
  let h = app.handle.unwrap()
  let top_rows = tree_rows(host)
  h.set_expanded("n3", true)
  assert_true(session.pump() is Ok(true))
  let after = tree_rows(host)
  // rows 0..3 keep their nodes, 10 new rows come in below top 3
  for i in 0..<4 {
    assert_eq(after[i], top_rows[i])
  }
  assert_eq(after.length(), 20)
  assert_eq(h.visible()[4], "n3.0")
  // the rows after it are the same nodes shifted
  assert_eq(after[14], top_rows[4])
  assert_eq(session.stats().full_commits, 0)
}

///|
test "tree: reveal expands the ancestors, selects and scrolls" {
  let (session, app, host) = start_tree(big_tree())
  let h = app.handle.unwrap()
  h.reveal("n7.4.8")
  assert_true(session.pump() is Ok(true))
  assert_true(h.is_expanded("n7") && h.is_expanded("n7.4"))
  assert_eq(h.selected(), Some("n7.4.8"))
  let idx = h.visible().search("n7.4.8").unwrap()
  assert_true(h.list().row_offset(idx) >= host.scroll_of(3).unwrap().1)
  assert_true(tree_rows(host).length() <= 40)
  // an unknown id is ignored
  h.reveal("nope")
  assert_true(session.pump() is Ok(true))
  assert_eq(h.selected(), Some("n7.4.8"))
}

///|
test "tree: data changes keep the expansion and selection by id" {
  let (session, app, host) = start_tree(small_tree())
  let h = app.handle.unwrap()
  h.set_expanded("docs", true)
  h.select("docs/x.md")
  assert_true(session.pump() is Ok(true))
  // a new tree value with the same ids (a label changed, a node was added)
  let next = small_tree()
  next.push(TreeNode::leaf("NEW", "new file"))
  next[1] = TreeNode::new("docs", "documentation", children=[
    TreeNode::leaf("docs/x.md", "x.md"),
  ])
  app.nodes.set(next)
  assert_true(session.pump() is Ok(true))
  assert_true(h.is_expanded("docs"))
  assert_eq(h.selected(), Some("docs/x.md"))
  assert_eq(h.visible().length(), 7)
  assert_true(tree_row_labels(host).contains("documentation"))
  assert_true(tree_row_labels(host).contains("new file"))
  // an id that starts expanded in later data is seeded only the first time
  let later = small_tree()
  later[1] = TreeNode::new("docs", "docs", expanded=true, children=[
    TreeNode::leaf("docs/x.md", "x.md"),
  ])
  h.set_expanded("docs", false)
  app.nodes.set(later)
  assert_true(session.pump() is Ok(true))
  assert_true(!h.is_expanded("docs"))
  // empty
  app.nodes.set([])
  assert_true(session.pump() is Ok(true))
  assert_eq(tree_rows(host).length(), 0)
  assert_eq(session.stats().full_commits, 0)
}

///|
test "tree: a controlled selection" {
  let (session, app, host) = start_tree(small_tree(), controlled=true)
  let h = app.handle.unwrap()
  host.click(tree_rows(host)[4])
  assert_true(session.pump() is Ok(true))
  assert_eq(app.sel.peek(), Some("README"))
  assert_eq(h.selected(), Some("README"))
  app.sel.set(Some("src"))
  assert_true(session.pump() is Ok(true))
  assert_eq(h.selected(), Some("src"))
  assert_true(
    host.visual_of(tree_rows(host)[0]).unwrap().background_color is Some(_),
  )
}
