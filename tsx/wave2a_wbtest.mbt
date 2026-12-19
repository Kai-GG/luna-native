// Wave 2A (v0.6.0): lowering and diagnostics of the new TSX components and
// protocol v10 props.

///|
test "VirtualList with estimateHeight / stickToBottom lowers to bind_virtual_list_var" {
  let code = gen(
    "  const [rows, setRows] = createSignal<number[]>([1, 2])\n  const [f, setF] = createSignal(true)\n",
    "<Column><VirtualList each={rows()} key={r => r} estimateHeight={(i) => 20 + i} stickToBottom={f()} measure><Text>x</Text></VirtualList></Column>".replace_all(
      old="<Text>x</Text>",
      new="{(r) => <Text>{r()}</Text>}",
    ),
  )
  assert_false(has(code, "ERROR"))
  assert_true(has(code, "rt.bind_virtual_list_var(2, 3"))
  assert_true(has(code, "estimate_height=fn(_i) { @core.to_px("))
  assert_true(has(code, "stick_to_bottom=fn() { f.get() }"))
  assert_true(has(code, "measure=true"))
  assert_false(has(code, "bind_virtual_list(2"))
}

///|
test "VirtualList with itemHeight only stays the fixed-height list" {
  let code = gen(
    "  const [rows, setRows] = createSignal<number[]>([1])\n", "<VirtualList each={rows()} key={r => r} itemHeight={30}>{(r) => <Text>{r()}</Text>}</VirtualList>",
  )
  assert_true(has(code, "rt.bind_virtual_list(1, 2"))
  assert_true(has(code, "item_height=30.0"))
  assert_false(has(code, "_var"))
}

///|
test "VirtualList needs itemHeight or a variable-height prop" {
  let code = gen(
    "  const [rows, setRows] = createSignal<number[]>([1])\n", "<VirtualList each={rows()} key={r => r}>{(r) => <Text>{r()}</Text>}</VirtualList>",
  )
  assert_true(has(code, "ERROR"))
  assert_true(has(code, "estimateHeight"))
}

///|
test "scrollToIndex, scrollToIndexAt, scrollToEnd and window builtins" {
  let code = gen(
    "", "<Column><Button id=\"b\" onClick={() => { scrollToIndex(id_b, 3); scrollToIndexAt(id_b, 4, \"end\"); scrollToEnd(id_b); closeWindow(0); centerWindow(0); moveWindow(0, 5, 6); setWindowSize(0, 300, 200); focusWindow(0) }}>b</Button></Column>",
  )
  assert_false(has(code, "ERROR"))
  assert_true(has(code, "rt.scroll_to_index(id_b, 3)"))
  assert_true(has(code, "rt.scroll_to_index_at(id_b, 4, \"end\")"))
  assert_true(has(code, "rt.scroll_list_to_end(id_b)"))
  assert_true(has(code, "rt.close_window(0)"))
  assert_true(has(code, "rt.center_window(0)"))
  assert_true(has(code, "rt.move_window(0, 5, 6)"))
  assert_true(has(code, "rt.set_window_size(0, 300, 200)"))
  assert_true(has(code, "rt.focus_window(0)"))
}

///|
test "Markdown lowers to bind_markdown with its handlers and options" {
  let code = gen(
    "  const [t, setT] = createSignal(\"# hi\")\n", "<Column><Markdown content={t()} onLinkClick={(u) => openExternal(u)} onCopyCode={(c) => setClipboard(c)} copyButton={false} streaming breaks baseSize={16} /></Column>",
  )
  assert_false(has(code, "ERROR"))
  assert_true(has(code, "rt.bind_markdown(2, fn() { t.get() }"))
  assert_true(has(code, "on_link_click=fn(u)"))
  assert_true(has(code, "on_copy_code=fn(c)"))
  assert_true(has(code, "copy_button=false"))
  assert_true(has(code, "streaming=true"))
  assert_true(has(code, "breaks=true"))
  assert_true(has(code, "base_size=16.0"))
  assert_true(has(code, "@core.markdown_element(2)"))
  // RichText is the same component
  let code = gen("", "<Column><RichText content=\"**x**\" /></Column>")
  assert_true(has(code, "rt.bind_markdown("))
}

///|
test "Markdown needs content" {
  assert_true(has(gen("", "<Column><Markdown /></Column>"), "needs content"))
}

///|
test "Table lowers to bind_table with columns, sort and selection options" {
  let code = gen(
    "  const [rows, setRows] = createSignal<number[]>([1])\n  const [s, setS] = createSignal<number | null>(null)\n",
    "<Table rows={rows()} rowKey={(r) => r} selected={s()} onSelect={(k) => setS(Some(k))} sortBy=\"a\" sortDir=\"asc\" onSort={(c, d) => println(c)} onResize={(c, w) => println(w)}><TableColumn id=\"a\" title=\"A\" width={100} minWidth={50} sortable align=\"right\" value={(r) => `${r}`} /></Table>",
  )
  assert_false(has(code, "ERROR"))
  assert_true(has(code, "rt.bind_table("))
  assert_true(has(code, "@core.TableColumn::new(\"a\", \"A\""))
  assert_true(
    has(
      code, "width=100.0, min_width=50.0, sortable=true, align=@core.TextAlignment::End",
    ),
  )
  assert_true(has(code, "sort=fn() { (\"a\", @core.sort_dir_of(\"asc\")) }"))
  assert_true(has(code, "@core.sort_dir_name(d)"))
  assert_true(has(code, "w.to_int()"))
  assert_true(has(code, "@core.table_element("))
}

///|
test "Table diagnostics" {
  let base = "  const [rows, setRows] = createSignal<number[]>([1])\n"
  // a column needs value or a render child
  let c1 = gen(
    base, "<Table rows={rows()} rowKey={(r) => r}><TableColumn id=\"a\" /></Table>",
  )
  assert_true(has(c1, "needs value="))
  // a controlled sort needs onSort
  let c2 = gen(
    base, "<Table rows={rows()} rowKey={(r) => r} sortBy=\"a\"><TableColumn id=\"a\" value={(r) => `${r}`} /></Table>",
  )
  assert_true(has(c2, "needs onSort"))
  // duplicate column ids
  let c3 = gen(
    base, "<Table rows={rows()} rowKey={(r) => r}><TableColumn id=\"a\" value={(r) => `${r}`} /><TableColumn id=\"a\" value={(r) => `${r}`} /></Table>",
  )
  assert_true(has(c3, "duplicate <TableColumn"))
  // only columns inside a table; a column outside is wrong
  assert_true(
    has(
      gen(base, "<Table rows={rows()} rowKey={(r) => r}><Text>x</Text></Table>"),
      "only <TableColumn>",
    ),
  )
  assert_true(
    has(
      gen(base, "<Column><TableColumn id=\"a\" /></Column>"),
      "belongs directly inside <Table>",
    ),
  )
  // rowKey is required
  assert_true(
    has(
      gen(
        base, "<Table rows={rows()}><TableColumn id=\"a\" value={(r) => `${r}`} /></Table>",
      ),
      "rowKey",
    ),
  )
}

///|
test "Tree lowers to bind_tree" {
  let code = gen(
    "  const [s, setS] = createSignal<string | null>(null)\n", "<Tree nodes={[treeNode(\"a\", \"A\", [treeLeaf(\"b\", \"B\")])]} selected={s()} onSelect={(id) => setS(Some(id))} onActivate={(id) => println(id)} onToggle={(id, open) => println(id)} rowHeight={22} indent={12} />",
  )
  assert_false(has(code, "ERROR"))
  assert_true(has(code, "rt.bind_tree("))
  assert_true(
    has(code, "@core.tree_node(\"a\", \"A\", [@core.tree_leaf(\"b\", \"B\")])"),
  )
  assert_true(has(code, "row_height=22.0"))
  assert_true(has(code, "indent=12.0"))
  assert_true(has(code, "on_toggle=fn(id, open)"))
  assert_true(has(code, "@core.tree_element("))
}

///|
test "v10 element props lower to focus, key and tooltip registrations" {
  let code = gen(
    "  const [n, setN] = createSignal(0)\n", "<Column><Row focusable focusStyle={{ backgroundColor: \"#fed\" }} onFocus={() => setN(1)} onBlur={() => setN(2)} onKeyDown={(k, m) => println(k)} shortcuts={{ \"Mod+K\": () => setN(3), Escape: () => setN(4) }} tooltip=\"tip\" /></Column>",
  )
  assert_false(has(code, "ERROR"))
  assert_true(has(code, "focusable=true"))
  assert_true(has(code, "focus_style=Some("))
  assert_true(has(code, "rt.observe_node(2, focus=fn(g) {"))
  assert_true(has(code, "rt.on_key_down(2, fn(k, m)"))
  assert_true(has(code, "ignore(rt.on_key(2, \"Mod+K\", fn() { n.set(3) }))"))
  assert_true(has(code, "ignore(rt.on_key(2, \"Escape\", fn() { n.set(4) }))"))
  assert_true(has(code, "rt.bind_tooltip("))
  // the bubble layer is the last child of the window's root column
  assert_true(has(code, "@core.overlay_layer("))
}

///|
test "onKeyDown with fewer parameters is adapted to (key, mods)" {
  let c1 = gen(
    "", "<Column><Button onKeyDown={() => println(\"x\")}>b</Button></Column>",
  )
  assert_true(has(c1, "rt.on_key_down(2, fn(_, _) {"))
  let c2 = gen(
    "", "<Column><Button onKeyDown={(k) => println(k)}>b</Button></Column>",
  )
  assert_true(has(c2, "rt.on_key_down(2, fn(k, _) {"))
}

///|
test "shortcuts diagnostics" {
  assert_true(
    has(
      gen("", "<Row focusable shortcuts={{ \"Bogus+K\": () => println(1) }} />"),
      "unknown modifier",
    ),
  )
  assert_true(
    has(
      gen("", "<Row focusable shortcuts={{ k: () => println(1) }} />"),
      "needs Mod",
    ),
  )
  assert_true(has(gen("", "<Row focusable shortcuts={5} />"), "object literal"))
  // navigation keys may stand alone
  assert_false(
    has(
      gen("", "<Row focusable shortcuts={{ ArrowDown: () => println(1) }} />"),
      "ERROR",
    ),
  )
}

///|
test "Modal and Popover are hoisted into the window root and built on open" {
  let code = gen(
    "  const [o, setO] = createSignal(false)\n", "<Column><Button id=\"b\" onClick={() => setO(true)}>b</Button><Modal open={o()} onClose={() => setO(false)} closeOnBackdrop={false}><Text>hi</Text></Modal><Popover open={o()} anchor={id_b} placement=\"top-end\"><Text>p</Text></Popover></Column>",
  )
  assert_false(has(code, "ERROR"))
  assert_true(has(code, "ignore(rt.bind_modal("))
  assert_true(has(code, "close_on_backdrop=false"))
  assert_true(has(code, "ignore(rt.bind_popover("))
  assert_true(has(code, "placement=@core.Placement::TopEnd"))
  assert_true(has(code, "@core.overlay_layer("))
  // the content is built in the closure, with runtime IDs
  assert_true(has(code, "rt.new_id()"))
}

///|
test "Modal diagnostics" {
  let nested = gen(
    "  const [o, setO] = createSignal(false)\n", "<Column><Show when={o()}><Modal open={o()}><Text>x</Text></Modal></Show></Column>",
  )
  assert_true(has(nested, "cannot be inside <Show>"))
  assert_true(
    has(
      gen("", "<Column><Modal><Text>x</Text></Modal></Column>"),
      "needs open=",
    ),
  )
  assert_true(
    has(
      gen("", "<Column><Popover open={true}><Text>x</Text></Popover></Column>"),
      "needs anchor=",
    ),
  )
  // a window whose root is not a container cannot hold the layer
  assert_true(
    has(gen("", "<Text tooltip=\"t\">x</Text>"), "root element of the <Window>"),
  )
}

///|
test "Window options, handlers and names" {
  let text = "export default function App() {\n  return (\n<>\n<Window id=\"main\" title=\"t\" minWidth={200} minHeight={100} maxWidth={900} x={10} y={20} center alwaysOnTop onCloseRequest={() => false} onGeometry={(b) => println(b.encode())} bounds={restoreBounds(\"1,2,3,4\", 800, 600)}><Column /></Window>\n<Window id=\"aux\" title=\"u\"><Column /></Window>\n</>\n  )\n}\n"
  match compile("t.tsx", text) {
    Ok(c) => {
      let code = c.code
      assert_true(
        has(
          code, "options=@core.WindowOptions::new(min_width=200, min_height=100, max_width=900, position=Some((10, 20)), center=true, always_on_top=true)",
        ),
      )
      assert_true(has(code, "pub let win_main : Int32 = 0"))
      assert_true(has(code, "pub let win_aux : Int32 = 1"))
      assert_true(has(code, "self.closereq.push((0, fn() { false }))"))
      assert_true(has(code, "CloseRequested(win) =>"))
      assert_true(has(code, "rt.on_window_geometry(0, fn(b) {"))
      assert_true(has(code, ".with_bounds(b)"))
      assert_true(
        has(code, "@core.WindowBounds::restore(\"1,2,3,4\", 800, 600)"),
      )
    }
    Err(ds) => abort(ds.map(fn(d) { d.to_string() }).join("; "))
  }
  // x without y
  let bad = "export default function App() {\n  return (\n<Window title=\"t\" x={1}><Column /></Window>\n  )\n}\n"
  match compile("t.tsx", bad) {
    Ok(_) => abort("expected an error")
    Err(ds) =>
      assert_true(
        ds.map(fn(d) { d.to_string() }).join(";").contains("both x and y"),
      )
  }
}
