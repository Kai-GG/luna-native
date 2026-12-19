// Reactive <ContextMenu> entries and parenthesized / nested JSX conditionals.

///|
fn cm_app(menu : String) -> String {
  with_state(
    "<Text>hello\n<ContextMenu>\n" + menu + "\n</ContextMenu>\n</Text>",
  )
}

///|
test "a static context menu stays a constructor argument" {
  let code = mf(
    cm_app(
      "<MenuItem onSelect={() => setN(1)} shortcut=\"Mod+K\">Copy</MenuItem><MenuSeparator /><MenuItem disabled>Paste</MenuItem>",
    ),
    [],
  )
  assert_true(code.contains("menu=["))
  assert_true(code.contains("@core.menu_item(3, \"Copy\", shortcut=\"Mod+K\")"))
  assert_true(code.contains("@core.menu_separator()"))
  assert_false(code.contains("bind_context_menu"))
}

///|
test "reactive labels and states bind the context menu" {
  let code = mf(
    cm_app(
      "<MenuItem disabled={n() > 3} onSelect={() => setN(0)}>Reset ({n()})</MenuItem><MenuItem enabled={open()}>Open</MenuItem>",
    ),
    [],
  )
  assert_true(code.contains("rt.bind_context_menu(2, fn() {"))
  assert_true(code.contains("let items : Array[@core.MenuItem] = []"))
  assert_true(
    code.contains(
      "items.push(@core.menu_item(3, \"Reset (\\{n.get()})\", enabled=!(n.get() > 3)))",
    ),
  )
  assert_true(
    code.contains(
      "items.push(@core.menu_item(4, \"Open\", enabled=open.get()))",
    ),
  )
  // not in the constructor
  assert_false(code.contains("menu=["))
}

///|
test "conditional items lower to if statements in the binding" {
  let code = mf(
    cm_app(
      "<MenuItem>A</MenuItem>{open() && (<><MenuSeparator /><MenuItem>B</MenuItem></>)}{n() > 1 ? <MenuItem>C</MenuItem> : n() > 0 ? <MenuItem>D</MenuItem> : null}",
    ),
    [],
  )
  assert_true(code.contains("rt.bind_context_menu("))
  assert_true(code.contains("if open.get() {"))
  assert_true(code.contains("items.push(@core.menu_separator())"))
  assert_true(code.contains("if n.get() > 1 {"))
  assert_true(code.contains("} else {"))
  assert_true(code.contains("if n.get() > 0 {"))
}

///|
test "context menu diagnostics" {
  let d = fn(menu : String) { mf(cm_app(menu), []) }
  assert_true(
    d("<For each={[1]}>{(x) => <MenuItem>x</MenuItem>}</For>").contains(
      "<For> is not supported inside <ContextMenu>",
    ),
  )
  assert_true(
    d("{open() && <Text>no</Text>}").contains(
      "only <MenuItem> and <MenuSeparator> may appear inside <ContextMenu>",
    ),
  )
  assert_true(
    d("<MenuItem>{open() ? <Text>x</Text> : <Text>y</Text>}</MenuItem>").contains(
      "cannot be nested inside <MenuItem>",
    ),
  )
}

///|
test "a window menu must stay static" {
  let src =
    #|export default function App() {
    #|  const [n, setN] = createSignal(0);
    #|  return <Window title="t"><Menu title="File"><MenuItem>Item {n()}</MenuItem></Menu><Text>x</Text></Window>;
    #|}
  assert_true(
    mf(src, []).contains("must not depend on reactive state or local values"),
  )
}

///|
test "parenthesized and nested JSX conditionals" {
  let show = fn(s : String) {
    mf(with_state(s), []).split("rt.show(").count() - 1
  }
  // a whole parenthesized conditional
  assert_eq(show("{(open() ? <Text>a</Text> : <Text>b</Text>)}"), 1)
  assert_eq(show("{(open() && <Text>a</Text>)}"), 1)
  // nested, on every side
  assert_eq(
    show(
      "{(open() ? (n() > 0 ? <Text>a</Text> : <Text>b</Text>) : <Text>c</Text>)}",
    ),
    2,
  )
  assert_eq(show("{open() && (n() > 0 ? <Text>a</Text> : <Text>b</Text>)}"), 2)
  assert_eq(
    show(
      "{open() ? <Text>a</Text> : (n() > 0 ? <Text>b</Text> : <Text>c</Text>)}",
    ),
    2,
  )
  assert_eq(
    show(
      "{open() ? (n() > 0 ? <Text>a</Text> : null) : (n() > 1 && <Text>b</Text>)}",
    ),
    3,
  )
  // the parenthesized form lowers like the bare one
  let strip = fn(s : String) {
    s
    .split("\n")
    .filter(fn(l) { !l.trim().has_prefix("// @luna-tsx") })
    .map(fn(l) { l.to_owned() })
    .join("\n")
  }
  assert_eq(
    strip(mf(with_state("{(open() ? <Text>a</Text> : <Text>b</Text>)}"), [])),
    strip(mf(with_state("{open() ? <Text>a</Text> : <Text>b</Text>}"), [])),
  )
}

///|
test "parenthesized expressions that are not conditionals are unchanged" {
  let code = mf(
    with_state(
      "<Text>{(n() + 1) * 2}</Text>\n<Text>{(open() ? \"on\" : \"off\")}</Text>\n<Text>{(n())}</Text>",
    ),
    [],
  )
  assert_false(code.contains("rt.show("))
  assert_true(code.contains("(n.get() + 1) * 2"))
  assert_true(code.contains("\"on\""))
}
