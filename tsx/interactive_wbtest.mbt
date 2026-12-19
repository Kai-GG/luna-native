///|
test "pointer props on containers, text and images lower to rt handlers and looks" {
  let code = gen(
    "  const [n, setN] = createSignal(0)\n", "<Column><Row onClick={() => setN(n() + 1)} onDoubleClick={() => setN(0)} onHover={h => println(h)} hoverStyle={{ backgroundColor: \"#eef\" }} pressedStyle={{ opacity: 0.5 }} /><Text onClick={() => setN(1)} onHover={() => println(\"x\")}>t</Text><Image src={encodedImage(a)} onClick={() => setN(2)} /></Column>",
  )
  assert_false(has(code, "ERROR"))
  assert_true(has(code, "rt.on_click(2, fn() { n.set(n.get() + 1) })"))
  assert_true(has(code, "rt.on_double_click(2, fn() { n.set(0) })"))
  assert_true(has(code, "rt.on_hover(2, fn(h) { println(h) })"))
  // a static look is a skeleton argument: no binding, no layout
  assert_true(
    has(
      code, "hover_style=Some({ ..@core.VisualStyle::new(), background_color: Some(@core.Color::rgb(238, 238, 255)) })",
    ),
  )
  assert_true(
    has(
      code, "pressed_style=Some({ ..@core.VisualStyle::new(), opacity: 0.5 })",
    ),
  )
  assert_false(has(code, "bind_hover_style"))
  // a handler that ignores the hover flag is adapted
  assert_true(has(code, "rt.on_hover(3, fn(_) { println(\"x\") })"))
  assert_true(has(code, "rt.on_click(3, fn() { n.set(1) })"))
  assert_true(has(code, "rt.on_click(4, fn() { n.set(2) })"))
}

///|
test "a reactive hoverStyle is a binding and Button onClick is unchanged" {
  let code = gen(
    "  const [on, setOn] = createSignal(false)\n", "<Column><Row hoverStyle={{ backgroundColor: on() ? \"#fff\" : \"#000\" }} onClick={() => setOn(!on())} /><Button onClick={() => setOn(true)}>b</Button></Column>",
  )
  assert_false(has(code, "ERROR"))
  assert_true(
    has(
      code, "rt.bind_hover_style(2, fn() { Some({ ..@core.VisualStyle::new(), background_color: if on.get() {",
    ),
  )
  assert_true(has(code, "self.press[3] = fn() { on.set(true) }"))
  assert_false(has(code, "rt.on_click(3"))
}

///|
test "onPointerEnter and onPointerLeave share one hover registration" {
  let code = gen(
    "  const [n, setN] = createSignal(0)\n", "<Row onPointerEnter={() => setN(1)} onPointerLeave={() => setN(2)} />",
  )
  assert_true(
    has(
      code, "rt.on_hover(1, fn(h) { if h { (fn() { n.set(1) })() } else { (fn() { n.set(2) })() } })",
    ),
  )
  let code = gen(
    "  const [n, setN] = createSignal(0)\n", "<Row onHover={h => setN(1)} onPointerLeave={() => setN(2)} />",
  )
  assert_true(
    has(code, "rt.on_hover(1, fn(h) { (fn(h) { n.set(1) })(h); if !h {"),
  )
}

///|
test "pointer props: diagnostics carry file:line:col" {
  let bad = gen("", "<Row hoverStyle={{ padding: 4 }} />")
  assert_true(has(bad, "ERROR t.tsx:"))
  assert_true(has(bad, "hoverStyle takes visual properties only"))
  let bad = gen("", "<Row pressedStyle={mystyle} />")
  assert_true(has(bad, "pressedStyle must be an object literal"))
  let bad = gen("", "<Row pressedStyle={{}} />")
  assert_true(has(bad, "pressedStyle is empty"))
  let bad = gen("", "<Row onClick=\"go\" />")
  assert_true(has(bad, "'onClick' needs a function: onClick={() => ...}"))
  let bad = gen("", "<Row onHoverz={() => 1} />")
  assert_true(has(bad, "unknown prop 'onHoverz' on <Row>"))
  // Spacer and Show have no pointer props
  let bad = gen("", "<Spacer onClick={() => 1} />")
  assert_true(has(bad, "unknown prop 'onClick' on <Spacer>"))
}

///|
test "Input placeholder, password and onSubmit" {
  let code = gen(
    "  const [h, setH] = createSignal(\"a\")\n  const [p, setP] = createSignal(true)\n  const [n, setN] = createSignal(0)\n",
    "<Column><Input placeholder=\"Name\" password onSubmit={() => setN(n() + 1)} /><Input placeholder={h()} password={p()} /></Column>",
  )
  assert_false(has(code, "ERROR"))
  assert_true(
    has(code, "@core.input(2, \"\", placeholder=\"Name\", password=true)"),
  )
  assert_true(has(code, "rt.on_submit(2, fn() { n.set(n.get() + 1) })"))
  assert_true(has(code, "rt.bind_placeholder(3, fn() { h.get() })"))
  assert_true(has(code, "rt.bind_password(3, fn() { p.get() })"))
  // only a single-line Input has them
  let bad = gen("", "<Textarea placeholder=\"x\" />")
  assert_true(has(bad, "unknown prop 'placeholder' on <Textarea>"))
}

///|
test "Window onFileDrop is a per-window handler" {
  let text = "export default function App() {\n  const [n, setN] = createSignal(0)\n  return (<>\n<Window title=\"a\" onFileDrop={(paths) => setN(paths.length())}><Column /></Window>\n<Window title=\"b\" onFileDrop={() => setN(0)}><Column /></Window>\n</>)\n}\n"
  match compile("t.tsx", text) {
    Ok(c) => {
      assert_true(
        has(
          c.code,
          "rt.on_window_file_drop(0, fn(paths) { n.set(paths.length()) })",
        ),
      )
      assert_true(has(c.code, "rt.on_window_file_drop(1, fn(_) { n.set(0) })"))
    }
    Err(ds) => abort(ds.map(fn(d) { d.to_string() }).join("; "))
  }
}

///|
test "openExternal is a Bool call that statements and handlers ignore" {
  let code = gen(
    "  const [ok, setOk] = createSignal(false)\n", "<Column><Text onClick={() => openExternal(\"https://x.dev\")}>a</Text><Text onClick={() => { openExternal(\"b\"); setOk(true) }}>b</Text><Text onClick={() => setOk(openExternal(\"c\"))}>c</Text></Column>",
  )
  assert_false(has(code, "ERROR"))
  assert_true(
    has(
      code, "rt.on_click(2, fn() { ignore(rt.open_external(\"https://x.dev\")) })",
    ),
  )
  assert_true(has(code, "ignore(rt.open_external(\"b\"))"))
  // used as a value it stays a Bool
  assert_true(has(code, "ok.set(rt.open_external(\"c\"))"))
}

///|
test "VirtualList lowers to a scroll skeleton and rt.bind_virtual_list" {
  let code = gen(
    "  const [rows, setRows] = createSignal<Array[Int]>([1, 2])\n", "<VirtualList each={rows()} key={r => r} itemHeight={36} overscan={4} viewport={500} style={{ flexGrow: 1 }}>{(r, i) => <Text>{i()} {r()}</Text>}</VirtualList>",
  )
  assert_false(has(code, "ERROR"))
  assert_true(
    has(
      code, "@core.virtual_list_element(1, 2, style={ ..@core.Style::new(), flex_grow: 1.0 })",
    ),
  )
  assert_true(
    has(
      code, "rt.bind_virtual_list(1, 2, fn() { rows.get() }, fn(r) { r }, fn(r, i) {",
    ),
  )
  assert_true(has(code, "item_height=36.0, overscan=4, viewport=500)"))
  // inside the row, bindings use the runtime ID of the row
  assert_true(has(code, "let _id1 = rt.new_id()"))
}

///|
test "VirtualList diagnostics" {
  let bad = gen("", "<VirtualList each={[1]} key={r => r} itemHeight={20} />")
  assert_true(has(bad, "<VirtualList> needs exactly one child of the form"))
  let bad = gen(
    "", "<VirtualList key={r => r} itemHeight={20}>{r => <Text />}</VirtualList>",
  )
  assert_true(has(bad, "<VirtualList> needs an each={list} prop"))
  let bad = gen(
    "", "<VirtualList each={[1]} itemHeight={20}>{r => <Text />}</VirtualList>",
  )
  assert_true(has(bad, "<VirtualList> needs a key={(item) => key} prop"))
  let bad = gen(
    "", "<VirtualList each={[1]} key={r => r}>{r => <Text />}</VirtualList>",
  )
  assert_true(has(bad, "<VirtualList> needs itemHeight={36}"))
  let bad = gen(
    "", "<VirtualList each={[1]} key={r => r} itemHeight=\"20\">{r => <Text />}</VirtualList>",
  )
  assert_true(
    has(bad, "'itemHeight' of <VirtualList> must be a number literal"),
  )
  let bad = gen(
    "", "<VirtualList each={[1]} key={r => r} itemHeight={20} overscan={1.5}>{r => <Text />}</VirtualList>",
  )
  assert_true(has(bad, "'overscan' of <VirtualList> must be a whole number"))
  let bad = gen(
    "", "<VirtualList each={[1]} key={r => r} itemHeight={20}>{r => <><Text /><Text /></>}</VirtualList>",
  )
  assert_true(has(bad, "a <VirtualList> row must be exactly one element"))
  assert_true(has(bad, "ERROR t.tsx:"))
}

///|
test "SplitPane lowers to its skeleton and a bind_split_pane" {
  let code = gen(
    "  const [r, setR] = createSignal(0.3)\n", "<SplitPane direction=\"vertical\" ratio={r()} onResize={x => setR(x)} initialRatio={0.3} minFirst={100} minSecond={80} dividerSize={8}><Column /><Column /></SplitPane>",
  )
  assert_false(has(code, "ERROR"))
  assert_true(has(code, "@core.split_pane_element(1, 2, 3, 4, ["))
  assert_true(
    has(
      code, "horizontal=false, initial_ratio=0.3, min_first=100.0, min_second=80.0, divider_size=8.0)",
    ),
  )
  assert_true(
    has(
      code, "rt.bind_split_pane(1, 2, 3, 4, horizontal=false, initial_ratio=0.3, min_first=100.0, min_second=80.0, ratio=fn() { r.get() }, on_resize=fn(x) { r.set(x) })",
    ),
  )
}

///|
test "SplitPane diagnostics" {
  let bad = gen("", "<SplitPane><Column /></SplitPane>")
  assert_true(has(bad, "<SplitPane> needs exactly two children"))
  let bad = gen(
    "", "<SplitPane direction=\"diagonal\"><Column /><Column /></SplitPane>",
  )
  assert_true(has(bad, "direction must be \"horizontal\" or \"vertical\""))
  let bad = gen(
    "  const [r, setR] = createSignal(0.3)\n", "<SplitPane ratio={r()}><Column /><Column /></SplitPane>",
  )
  assert_true(has(bad, "needs onResize"))
  let bad = gen("", "<SplitPane minFirst={a}><Column /><Column /></SplitPane>")
  assert_true(has(bad, "'minFirst' of <SplitPane> must be a number literal"))
  let bad = gen("", "<SplitPane><Column />text<Column /></SplitPane>")
  assert_true(has(bad, "text is not allowed directly inside <SplitPane>"))
}

///|
test "Tabs lower to a tab bar, a panel container and rt.bind_tabs" {
  let code = gen(
    "  const [t, setT] = createSignal(\"a\")\n", "<Tabs active={t()} onChange={k => setT(k)}><Tab id=\"a\" label=\"A\"><Text>one</Text></Tab><Tab id=\"b\" label=\"B\"><Text>two</Text></Tab></Tabs>",
  )
  assert_false(has(code, "ERROR"))
  assert_true(has(code, "@core.tab_bar_element(2, ["))
  assert_true(has(code, "{ key: \"a\", label: \"A\", tab_id: 4, label_id: 5 }"))
  assert_true(has(code, "fn() { t.get() }, fn(k) { t.set(k) }, 3, fn(k) {"))
  assert_true(has(code, "\"a\" => {"))
  assert_true(has(code, "\"b\" => {"))
  assert_true(has(code, "_ => []"))
  // without `active` the tabs keep their own state
  let code = gen(
    "", "<Tabs><Tab id=\"a\" label=\"A\"><Text>one</Text></Tab></Tabs>",
  )
  assert_true(has(code, "= @core.Signal::new(rt, \"a\")"))
}

///|
test "Tabs diagnostics" {
  let bad = gen("", "<Tabs></Tabs>")
  assert_true(has(bad, "<Tabs> needs at least one <Tab"))
  let bad = gen("", "<Tabs><Text>x</Text></Tabs>")
  assert_true(
    has(bad, "only <Tab> elements are allowed directly inside <Tabs>"),
  )
  let bad = gen("", "<Tabs><Tab label=\"A\"><Text>x</Text></Tab></Tabs>")
  assert_true(has(bad, "<Tab> needs an id=\"key\""))
  let bad = gen("", "<Tabs><Tab id=\"a\"><Text>x</Text></Tab></Tabs>")
  assert_true(has(bad, "<Tab> needs a label=\"text\""))
  let bad = gen("", "<Tabs><Tab id=\"a\" label=\"A\" /></Tabs>")
  assert_true(has(bad, "<Tab> needs at least one child element"))
  let bad = gen(
    "", "<Tabs><Tab id=\"a\" label=\"A\"><Text>x</Text></Tab><Tab id=\"a\" label=\"B\"><Text>y</Text></Tab></Tabs>",
  )
  assert_true(has(bad, "duplicate <Tab id=\"a\">"))
  let bad = gen(
    "  const [t, setT] = createSignal(\"a\")\n", "<Tabs active={t()}><Tab id=\"a\" label=\"A\"><Text>x</Text></Tab></Tabs>",
  )
  assert_true(has(bad, "needs onChange"))
  let bad = gen("", "<Tab id=\"a\" label=\"A\"><Text>x</Text></Tab>")
  assert_true(has(bad, "<Tab> belongs directly inside <Tabs>"))
}

///|
test "built-in components inside <For> take runtime IDs" {
  let code = gen(
    "  const [xs, setXs] = createSignal<Array[Int]>([1])\n", "<Column><For each={xs()} key={x => x}>{x => <Tabs><Tab id=\"a\" label=\"A\"><Text>x</Text></Tab></Tabs>}</For></Column>",
  )
  assert_false(has(code, "ERROR"))
  assert_true(has(code, "let _id2 = rt.new_id()"))
  assert_true(has(code, "@core.tab_bar_element(_id"))
}

///|
test "notify, setTray, removeTray and Window onTrayActivate lower to rt methods (protocol v9)" {
  let text = "export default function App() {\n  const [n, setN] = createSignal(0)\n  return (<Window title=\"a\" onTrayActivate={() => setN(n() + 1)}><Column><Button onClick={() => notify(\"Done\", \"All good\")}>n</Button><Button onClick={() => { setTray(tray_spec(\"Luna\")); setN(1) }}>t</Button><Button onClick={() => removeTray()}>r</Button><Button onClick={() => setN(setTray(tray_spec(\"x\")) ? 1 : 0)}>v</Button></Column></Window>)\n}\n"
  match compile("t.tsx", text) {
    Ok(c) => {
      assert_false(has(c.code, "ERROR"))
      assert_true(
        has(c.code, "rt.on_tray_activate(fn() { n.set(n.get() + 1) })"),
      )
      assert_true(has(c.code, "ignore(rt.notify(\"Done\", \"All good\"))"))
      assert_true(has(c.code, "ignore(rt.set_tray(tray_spec(\"Luna\")))"))
      assert_true(has(c.code, "rt.remove_tray()"))
      assert_true(has(c.code, "rt.set_tray(tray_spec(\"x\"))"))
    }
    Err(ds) => abort(ds.map(fn(d) { d.to_string() }).join("; "))
  }
}
