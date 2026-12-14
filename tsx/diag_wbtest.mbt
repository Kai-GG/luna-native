///|
/// Compile `text` and return the diagnostics (one per line), or "ok".
fn dg(text : String) -> String {
  match compile("t.tsx", text) {
    Ok(_) => "ok"
    Err(ds) => ds.map(fn(d) { d.to_string() }).join("\n")
  }
}

///|
fn app(body : String, ret : String) -> String {
  "export default function App() {\n" +
  body +
  "  return (\n" +
  ret +
  "\n  )\n}\n"
}

///|
/// Like `app`, but the markup is the single child of a `<Window>`.
fn win(body : String, inner : String) -> String {
  app(body, "<Window title=\"t\">\n" + inner + "\n</Window>")
}

///|
test "markup structure errors" {
  inspect(
    dg(win("", "    <Column><Label>hi</Button></Column>")),
    content=(
      #|t.tsx:4:22: error: closing tag </Button> does not match <Label> opened at 4:13
    ),
  )
  inspect(
    dg(win("", "    <Column><Label>hi</Label>")),
    content=(
      #|t.tsx:5:1: error: closing tag </Window> does not match <Column> opened at 4:5
    ),
  )
  inspect(
    dg(app("", "    <Window></Window>")),
    content=(
      #|t.tsx:3:6: error: <Window> must contain exactly one root element (found 0); wrap the content in a <Column>
    ),
  )
  inspect(
    dg(app("", "    <Frobnicate />")),
    content=(
      #|t.tsx:3:6: error: the root component must return <Window> (or a fragment of <Window>s), found <Frobnicate>
    ),
  )
  inspect(
    dg(win("", "    <Column wibble=\"1\" />")),
    content=(
      #|t.tsx:4:13: error: unknown prop 'wibble' on <Column>; valid props: id, style, cursor
    ),
  )
  inspect(
    dg(win("", "    <Column id=\"a\"><Label id=\"a\" /></Column>")),
    content=(
      #|t.tsx:4:27: error: duplicate id "a"
    ),
  )
}

///|
test "control flow errors" {
  inspect(
    dg(win("", "    <Show><Label>x</Label></Show>")),
    content=(
      #|t.tsx:4:6: error: <Show> needs a when={condition} prop
    ),
  )
  inspect(
    dg(win("", "    <Show when={true}><Label>a</Label><Label>b</Label></Show>")),
    content=(
      #|t.tsx:4:6: error: <Show> must contain exactly one element (found 2); wrap them in a <Column> or <Row>
    ),
  )
  inspect(
    dg(win("", "    <For each={[1]}><Label>a</Label></For>")),
    content=(
      #|t.tsx:4:6: error: <For> needs a key={(item) => key} prop so rows keep their identity
      #|t.tsx:4:6: error: <For> needs exactly one child of the form {(item) => <Row ... />}
    ),
  )
  inspect(
    dg(
      win(
        "", "    <Column><For each={[1]} key={x => x}>{x => <Label>a</Label>}</For></Column>",
      ),
    ),
    content=(
      #|ok
    ),
  )
}

///|
test "the root component must return a Window" {
  inspect(
    dg(app("", "    <Column />")),
    content=(
      #|t.tsx:3:6: error: the root component must return <Window> (or a fragment of <Window>s), found <Column>
    ),
  )
}

///|
test "script errors" {
  inspect(
    dg("export default function App() {\n  const a = 1\n}\n"),
    content=(
      #|t.tsx:1:25: error: component App has no 'return <...>' statement; a component must return JSX
    ),
  )
  inspect(
    dg(win("  const s = \"abc\n", "    <Column />")),
    content=(
      #|t.tsx:2:13: error: unterminated string literal
    ),
  )
  inspect(
    dg(win("  const s = `abc\n", "    <Column />")),
    content=(
      #|t.tsx:2:13: error: unterminated template literal
    ),
  )
  inspect(
    dg(win("  const x = <Label />\n", "    <Column />")),
    content=(
      #|t.tsx:2:13: error: JSX is not supported inside expressions; use <Show> / <For> for conditional and repeated UI
    ),
  )
  inspect(
    dg(
      win(
        "  const [n, setN] = createSignal(0)\n  setN\n", "    <Column><Label>{n()}</Label></Column>",
      ),
    ),
    content=(
      #|t.tsx:3:3: error: setter 'setN' must be called: setN(value) or setN(prev => next)
    ),
  )
  // Unknown identifiers are left to the MoonBit type checker.
  inspect(
    dg(win("", "    <Column><Label>{missing()}</Label></Column>")),
    content=(
      #|ok
    ),
  )
  inspect(
    dg(
      "function A() {\n  return (<B />)\n}\nfunction B() {\n  return (<A />)\n}\nexport default function App() { return (<Window title=\"t\"><Column><A /></Column></Window>) }\n",
    ),
    content=(
      #|t.tsx:5:12: error: component <A> uses itself; recursive components are not supported (use <For> for repeated structure)
    ),
  )
  inspect(
    dg(
      "function Card(props: { title: string }) {\n  return (<Label>{props.title}</Label>)\n}\nexport default function App() { return (<Window title=\"t\"><Column><Card /></Column></Window>) }\n",
    ),
    content=(
      #|t.tsx:2:25: error: prop 'title' was not passed to this component
    ),
  )
}
