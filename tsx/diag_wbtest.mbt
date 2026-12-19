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
      #|t.tsx:4:13: error: unknown prop 'wibble' on <Column>; valid props: id, style, cursor, onClick, onDoubleClick, onHover, onPointerEnter, onPointerLeave, hoverStyle, pressedStyle, focusable, focusStyle, onFocus, onBlur, onKeyDown, shortcuts, tooltip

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
      #|ok
    ),
  )
  inspect(
    dg(win("", "    <Show when={true}><></></Show>")),
    content=(
      #|t.tsx:4:6: error: <Show> must contain at least one element; put an element or a fragment <>...</> in it
    ),
  )
  inspect(
    dg(win("", "    <For each={[1]}><Label>a</Label></For>")),
    content=(
      #|t.tsx:4:6: error: <For> needs a key={(item) => key} prop so rows keep their identity
      #|t.tsx:4:6: error: <For> needs exactly one child of the form {(item) => <Row ... />} or {(item, index) => <Row ... />}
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
      #|t.tsx:4:68: error: missing required prop 'title' for <Card>
    ),
  )
}

///|
test "visual style diagnostics point at the property (file:line:col)" {
  let styled = fn(style : String) {
    dg(
      win(
        "",
        "    <Column>\n      <Label style={{ " +
        style +
        " }}>hi</Label>\n    </Column>",
      ),
    )
  }
  inspect(
    styled("color: '#12'"),
    content=(
      #|t.tsx:5:23: error: invalid colour for style property 'color': "#12" has 2 hex digits; a hex colour has 3, 4, 6 or 8 (#rgb, #rgba, #rrggbb, #rrggbbaa)
    ),
  )
  inspect(
    styled("padding: 1, backgroundColor: 'rgb(0, 0, 999)'"),
    content=(
      #|t.tsx:5:35: error: invalid colour for style property 'backgroundColor': "rgb(0, 0, 999)": blue channel 999 is out of range (expected 0..255 or 0%..100%)
    ),
  )
  inspect(
    styled("textAlign: 'justify'"),
    content=(
      #|t.tsx:5:23: error: invalid value "justify" for style property 'textAlign'; expected one of "start", "left", "center", "end", "right"
    ),
  )
  inspect(
    styled("fontWeight: 'heavy'"),
    content=(
      #|t.tsx:5:23: error: invalid value "heavy" for style property 'fontWeight'; expected "normal", "medium", "semibold", "bold" or a number from 100 to 900
    ),
  )
  inspect(
    styled("opacity: 2"),
    content=(
      #|t.tsx:5:23: error: style property 'opacity' must be between 0 and 1 (got 2)
    ),
  )
  inspect(
    styled("fontSize: -3"),
    content=(
      #|t.tsx:5:23: error: style property 'fontSize' must be greater than 0 and at most 1000 (got -3)
    ),
  )
  inspect(
    styled("borderRadius: -1"),
    content=(
      #|t.tsx:5:23: error: style property 'borderRadius' must not be negative (got -1)
    ),
  )
  // several problems are all reported
  assert_eq(styled("color: 'nope', opacity: 5").split("\n").count(), 2)
}
