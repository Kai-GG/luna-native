///|
/// Parse a component body and describe the markup as a compact string.
fn describe(n : Node) -> String {
  match n {
    Element(e) => describe_el(e)
    Text(s, _) => "\"" + s + "\""
    Expr(toks, _) => "{" + toks.map(fn(t) { t.text }).join(" ") + "}"
    Render(ps, e, _) =>
      "render(" +
      ps.map(fn(t) { t.text }).join(" ") +
      " => " +
      describe_el(e) +
      ")"
  }
}

///|
fn describe_el(e : ElementNode) -> String {
  let attrs = e.attrs
    .map(fn(a) {
      let v = match a.value {
        Flag => ""
        Str(s) => "=\"" + s + "\""
        Expr(toks) => "={" + toks.map(fn(t) { t.text }).join(" ") + "}"
        Jsx(j) => "=<" + describe_el(j) + ">"
      }
      " " + a.name + v
    })
    .join("")
  let kids = e.children.map(describe).join(",")
  "<" + e.tag + attrs + ">[" + kids + "]"
}

///|
fn parse_markup(markup : String) -> String {
  let text = "export default function App() {\n  return (\n" +
    markup +
    "\n  )\n}\n"
  let src = Src::new("t.tsx", text)
  try {
    let items = parse_source(src)
    let out : Array[String] = []
    for it in items {
      match it {
        Component(c) => out.push(c.name + ": " + describe_el(c.root))
        Func(f) => out.push("fn " + f.name)
        Raw(r) => out.push("raw " + r.trim().to_owned())
        Const(_, _) => out.push("const")
        Import(d) => out.push("import " + d.spec)
      }
    }
    out.join("\n")
  } catch {
    Fail(d) => d.to_string()
  }
}

///|
test "attributes: flags, strings, expressions and jsx" {
  inspect(
    parse_markup(
      "<Show when={a()} keep fallback={<Label>none</Label>} name=\"x\"><Label>y</Label></Show>",
    ),
    content=(
      #|App: <Show when={a ( )} keep fallback=<<Label>["none"]> name="x">[<Label>["y"]]
    ),
  )
}

///|
test "JSX text whitespace and entities" {
  inspect(
    parse_markup(
      "<Label>\n    Hello,\n    world &amp; &lt;you&gt; &#65;\n  </Label>",
    ),
    content=(
      #|App: <Label>["Hello, world & <you> A"]
    ),
  )
  inspect(
    parse_markup("<Row><Label>a</Label> <Label>b</Label></Row>"),
    content=(
      #|App: <Row>[<Label>["a"]," ",<Label>["b"]]
    ),
  )
}

///|
test "expressions and render functions" {
  inspect(
    parse_markup(
      "<For each={xs()} key={x => x.id}>{x => <Row><Label>{x().n}</Label></Row>}</For>",
    ),
    content=(
      #|App: <For each={xs ( )} key={x => x . id}>[render(x => <Row>[<Label>[{x ( ) . n}]])]
    ),
  )
}

///|
test "fragments" {
  inspect(
    parse_markup(
      "<><Window title=\"a\"><Column /></Window><Window title=\"b\"><Column /></Window></>",
    ),
    content=(
      #|App: <>[<Window title="a">[<Column>[]],<Window title="b">[<Column>[]]]
    ),
  )
}

///|
test "top level items: mbt blocks and helper functions" {
  let text = "mbt`\nfn helper() -> Int { 1 }\n`\nfunction util(a: number) { return a }\nexport default function App() { return (<Window title=\"t\"><Column /></Window>) }\n"
  try {
    let items = parse_source(Src::new("t.tsx", text))
    assert_eq(items.length(), 3)
    match items[0] {
      Raw(r) => assert_true(r.contains("fn helper"))
      _ => fail("expected a raw block")
    }
    match items[1] {
      Func(f) => assert_eq(f.name, "util")
      _ => fail("expected a function")
    }
    match items[2] {
      Component(c) => {
        assert_eq(c.name, "App")
        assert_true(c.is_default)
      }
      _ => fail("expected a component")
    }
  } catch {
    Fail(d) => fail(d.to_string())
    e => fail(e.to_string())
  }
}

///|
test "parse errors carry exact positions" {
  inspect(
    parse_markup("<Column><Label>hi</Button></Column>"),
    content=(
      #|t.tsx:3:18: error: closing tag </Button> does not match <Label> opened at 3:9
    ),
  )
  inspect(
    parse_markup("<Column>"),
    content=(
      #|t.tsx:3:1: error: unclosed <Column>: missing its closing tag
    ),
  )
  inspect(
    parse_markup("<Column wibble=>x</Column>"),
    content=(
      #|t.tsx:3:16: error: expected a string or {expression} for attribute 'wibble'
    ),
  )
  inspect(
    parse_markup("<Label>a &bogus; b</Label>"),
    content=(
      #|App: <Label>["a &bogus; b"]
    ),
  )
}
