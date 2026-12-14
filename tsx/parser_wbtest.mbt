///|
fn parse_ok(text : String) -> Array[TopItem] {
  try parse_source(Src::new("t.tsx", text)) catch {
    Fail(d) => abort(d.to_string())
  }
}

///|
fn parse_err(text : String) -> String {
  try {
    ignore(parse_source(Src::new("t.tsx", text)))
    "no error"
  } catch {
    Fail(d) => d.to_string()
  }
}

///|
test "parse smoke" {
  let src =
    #|import { createSignal } from "luna";
    #|// comment
    #|function App() {
    #|  const [n, setN] = createSignal(0)
    #|  return (
    #|    <Window title="x">
    #|      <Text>Don't {n()} &amp; more</Text>
    #|      <Button onClick={() => setN(n() + 1)} />
    #|    </Window>
    #|  )
    #|}
  let items = parse_ok(src)
  inspect(items.length(), content="1")
  match items[0] {
    Component(c) => {
      inspect(c.name, content="App")
      inspect(c.body.length(), content="1")
      inspect(c.root.tag, content="Window")
      inspect(c.root.children.length(), content="2")
      match c.root.children[0] {
        Element(e) =>
          match e.children[0] {
            Text(t, _) => inspect(t, content="Don't ")
            _ => abort("x")
          }
        _ => abort("x")
      }
    }
    _ => abort("not component")
  }
}

///|
test "parse errors" {
  let src =
    #|function App() {
    #|  return <Column>
    #|    <Text>hi</Button>
    #|  </Column>
    #|}
  inspect(
    parse_err(src),
    content="t.tsx:3:13: error: closing tag </Button> does not match <Text> opened at 3:5",
  )
}

///|
test "compile smoke" {
  let src =
    #|export default function App() {
    #|  const [count, setCount] = createSignal(0)
    #|  const label = createMemo(() => `Count: ${count()}`)
    #|  return (
    #|    <Window title="Counter" width={400} height={300}>
    #|      <Column style={{ padding: 12, gap: 8, flexDirection: "column" }}>
    #|        <Text id="label">{label()}</Text>
    #|        <Text>Static &amp; text</Text>
    #|        <Button id="inc" onClick={() => setCount(c => c + 1)}>Increment</Button>
    #|      </Column>
    #|    </Window>
    #|  )
    #|}
  match compile("app.luna.tsx", src) {
    Ok(c) => println(c.code)
    Err(ds) => for d in ds { println(d.to_string()) }
  }
}
