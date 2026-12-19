///|
/// Compile a whole file (components and all) and return the generated code or
/// the diagnostics.
fn full(text : String) -> String {
  match compile("t.tsx", text) {
    Ok(c) => c.code
    Err(ds) => "ERROR " + ds.map(fn(d) { d.to_string() }).join("; ")
  }
}

///|
let badge_src : String =
  #|function Badge({ label, tone = "ok" }: { label: string; tone?: string }) {
  #|  return (<Text style={{ color: tone == "warn" ? "#ff0000" : "#00ff00" }}>{label}</Text>);
  #|}
  #|function Card({ title, tone = "plain", children }: { title: string; tone?: string; children: any }) {
  #|  return (<Column><Text>{title}</Text><Badge label={tone} />{children}</Column>);
  #|}
  #|export default function App() {
  #|  const [n, setN] = createSignal(1);
  #|  return (
  #|    <Window title="t">
  #|      <Column>
  #|        <Badge label="open" />
  #|        <Badge label={`n=${n()}`} tone="warn" />
  #|        <Card title="x"><Text>inner</Text></Card>
  #|      </Column>
  #|    </Window>
  #|  );
  #|}

///|
test "components: props and children expand at compile time with reactive bindings kept" {
  let code = full(badge_src)
  assert_false(has(code, "ERROR"))
  // the reactive label is bound; the static ones are plain skeleton text
  assert_eq(code.split("bind_text").count(), 2)
  assert_true(has(code, "\"open\""))
  assert_true(has(code, "// @luna-tsx t.tsx:"))
  assert_true(has(code, "<Badge>"))
  assert_true(has(code, "<Card>"))
}

///|
test "components: diagnostics point at the use site or prop" {
  let base = "function B(props: { label: string }) {\n  return (<Text>{props.label}</Text>);\n}\n"
  let app = fn(use_ : String) {
    base +
    "export default function App() {\n  return (<Window title=\"t\"><Column>" +
    use_ +
    "</Column></Window>);\n}\n"
  }
  assert_eq(
    full(app("<B label=\"a\" wibble=\"1\" />")),
    "ERROR t.tsx:5:50: error: <B> has no prop 'wibble'; declared props: label",
  )
}

///|
test "components: missing required and unknown props on the props-object style" {
  let src = fn(use_ : String) {
    "function B(props: { label: string; tone?: string }) {\n  return (<Text>{props.label}</Text>);\n}\nexport default function App() {\n  return (<Window title=\"t\"><Column>" +
    use_ +
    "</Column></Window>);\n}\n"
  }
  assert_eq(
    full(src("<B />")),
    "ERROR t.tsx:5:38: error: missing required prop 'label' for <B>",
  )
  assert_eq(
    full(src("<B label=\"a\" color=\"x\" />")),
    "ERROR t.tsx:5:50: error: <B> has no prop 'color'; declared props: label, tone",
  )
  assert_false(has(full(src("<B label=\"a\" tone=\"b\" />")), "ERROR"))
  // an optional prop that is read but not passed gets a pointer to defaults
  let optional = "function B(props: { tone?: string }) {\n  return (<Text>{props.tone}</Text>);\n}\nexport default function App() {\n  return (<Window title=\"t\"><Column><B /></Column></Window>);\n}\n"
  assert_true(has(full(optional), "give it a default"))
}

///|
test "components: cycles and self use are diagnosed at the use site" {
  let cyc = "function A() {\n  return (<B />);\n}\nfunction B() {\n  return (<A />);\n}\nexport default function App() {\n  return (<Window title=\"t\"><Column><A /></Column></Window>);\n}\n"
  assert_true(has(full(cyc), "t.tsx:5:12: error: component <A> uses itself"))
}

///|
test "for: the render function takes (item, index) and the index is an accessor" {
  let code = gen(
    "  const [items, setItems] = createSignal<Array<Item>>([])\n",
    "<Column><For each={items()} key={i => i.id}>{(item, index) => <Text>{`${index() + 1}. ${item().name}`}</Text>}</For></Column>",
  )
  assert_false(has(code, "ERROR"))
  assert_true(has(code, "rt.for_each_indexed("))
  assert_true(has(code, "fn(item, index)"))
  assert_true(has(code, "index() + 1"))
  // a single parameter keeps the original runtime call
  let one = gen(
    "  const [items, setItems] = createSignal<Array<Item>>([])\n",
    "<Column><For each={items()} key={i => i.id}>{item => <Text>{item().name}</Text>}</For></Column>",
  )
  assert_true(has(one, "rt.for_each("))
  assert_false(has(one, "for_each_indexed"))
  assert_true(
    has(
      gen(
        "  const [items, setItems] = createSignal<Array<Item>>([])\n",
        "<Column><For each={items()} key={i => i.id}>{(a, a) => <Text>x</Text>}</For></Column>",
      ),
      "need different names",
    ),
  )
  assert_true(
    has(
      gen(
        "  const [items, setItems] = createSignal<Array<Item>>([])\n",
        "<Column><For each={items()} key={i => i.id}>{(a, b, c) => <Text>x</Text>}</For></Column>",
      ),
      "optionally the index accessor",
    ),
  )
}

///|
test "fragments: Show branches and For rows may hold several elements" {
  let src = "  const [on, setOn] = createSignal(true)\n  const [items, setItems] = createSignal<Array<Item>>([])\n"
  let code = gen(
    src,
    "<Column><Show when={on()} fallback={<><Text>a</Text><Text>b</Text></>}><Text>x</Text><Text>y</Text></Show><For each={items()} key={i => i.id}>{item => <><Text>{item().name}</Text><Text>-</Text></>}</For></Column>",
  )
  assert_false(has(code, "ERROR"))
  assert_true(has(code, "rt.show_many("))
  assert_true(has(code, "rt.for_each_many("))
  // a single-element Show with a multi-element fallback switches both branches
  let mixed = gen(
    src,
    "<Column><Show when={on()} fallback={<><Text>a</Text><Text>b</Text></>}><Text>x</Text></Show></Column>",
  )
  assert_true(has(mixed, "rt.show_many("))
  // the one-element branch is wrapped in an array like the fragment one
  assert_true(has(mixed, "rt.show_many(") && has(mixed, "else_=fn()"))
  assert_false(has(mixed, "rt.show("))
  // components can return fragments
  let comp = "function Pair() {\n  return (<><Text>1</Text><Text>2</Text></>);\n}\nexport default function App() {\n  return (<Window title=\"t\"><Column><Pair /></Column></Window>);\n}\n"
  assert_false(has(full(comp), "ERROR"))
}

///|
test "window title: a reactive title becomes rt.bind_window_title, a static one stays static" {
  let code = gen(
    "  const [name, setName] = createSignal(\"a\")\n",
    "<Column><Label>x</Label></Column>",
  )
  assert_true(has(code, "@core.Window::new(0, \"t\""))
  assert_false(has(code, "bind_window_title"))
  let text = "export default function App() {\n  const [name, setName] = createSignal(\"a\")\n  return (<Window title={`Repo: ${name()}`}><Column><Label>x</Label></Column></Window>);\n}\n"
  let dynamic = full(text)
  assert_false(has(dynamic, "ERROR"))
  assert_true(has(dynamic, "rt.bind_window_title(0, fn() { \"Repo: \\{name.get()}\" })"))
  assert_true(has(dynamic, "@core.Window::new(0, \"Luna Native\""))
}

///|
test "runtime commands: focus(id_name) maps to rt.focus" {
  let text = "export default function App() {\n  return (<Window title=\"t\"><Shortcut keys=\"Mod+L\" onTrigger={() => focus(id_box)} /><Column><Input id=\"box\" /></Column></Window>);\n}\n"
  assert_true(has(full(text), "rt.focus(id_box)"))
}

///|
test "source markers: location comments are stable and do not change what setup uses" {
  let text = "export default function App() {\n  return (<Window title=\"t\"><Column><Label>x</Label></Column></Window>);\n}\n"
  let a = full(text)
  assert_eq(a, full(text))
  assert_true(has(a, "// @luna-tsx t.tsx:2:"))
  // a file name with `rt.` or `self.` in it must not make setup use rt/self
  let report = match compile("sort.luna.tsx", text) {
    Ok(c) => c.code
    Err(_) => abort("compile failed")
  }
  assert_true(has(report, "// @luna-tsx sort.luna.tsx:"))
  assert_false(has(report, "let rt = self.runtime"))
}
