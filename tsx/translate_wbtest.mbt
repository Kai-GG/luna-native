///|
/// Translate one expression or statement list with a fixed scope:
/// count/setCount (signal), m (memo), r (resource), f (derived function),
/// props.a / props.b (props), plain (local value).
fn tr(text : String, stmts~ : Bool = false) -> String {
  let src = Src::new("t.tsx", text)
  let g = Gen::new(src, Map([]))
  let scope = Scope::new(None)
  scope.bind_name("count", Signal, "count")
  scope.bind_name("setCount", Setter("count"), "setCount")
  scope.bind_name("m", Memo, "m")
  scope.bind_name("r", Resource, "r")
  scope.bind_name("f", Accessor, "f")
  scope.bind_name("plain", Plain, "plain")
  let props : Map[String, PropVal] = Map([])
  props["a"] = { text: "\"A\"", reactive: false, has_local: false, }
  props["b"] = { text: "(count.get() + 1)", reactive: true, has_local: true, }
  scope.bind_name("props", Props(props, None), "props")
  g.scope = scope
  let lx = Lexer::new(src, 0)
  let toks : Array[Tok] = []
  try {
    while true {
      let part = lx.lex_stmt()
      if part.length() == 0 {
        break
      }
      if toks.length() > 0 {
        toks.push(Tok::new(Punct, ";", 0))
      }
      for t in part {
        toks.push(t)
      }
    }
  } catch {
    Fail(d) => return d.to_string()
  }
  let tree = build_tree(toks)
  let r = g.collect(fn() {
    if stmts {
      g.tr_block(tree)
    } else {
      g.tr_item(tree[:])
    }
  })
  let diags = g.diags.map(fn(d) { d.to_string() }).join("; ")
  let flags = "\{if r.reactive { "R" } else { "-" }}\{if r.has_local { "L" } else { "-" }}"
  "\{r.text} [\{flags}]" + (if diags == "" { "" } else { " !! " + diags })
}

///|
test "signal reads and writes" {
  inspect(tr("count()"), content="count.get() [RL]")
  inspect(tr("count() + 1"), content="count.get() + 1 [RL]")
  inspect(tr("m() * 2"), content="m.get() * 2 [RL]")
  inspect(tr("r()"), content="r.value() [RL]")
  inspect(tr("r.loading()"), content="r.loading() [RL]")
  inspect(tr("setCount(5)"), content="count.set(5) [-L]")
  inspect(
    tr("setCount(n => n + 1)"),
    content="count.update(fn(n) { n + 1 }) [-L]",
  )
  inspect(
    tr("setCount(fn(n) { n + 1 })"),
    content="count.update(fn(n) { n + 1 }) [-L]",
  )
  inspect(tr("plain"), content="plain [-L]")
  inspect(tr("g(1)"), content="g(1) [--]")
}

///|
test "props are substituted" {
  inspect(tr("props.a"), content="\"A\" [--]")
  inspect(tr("props.b * 2"), content="(count.get() + 1) * 2 [RL]")
}

///|
test "operators and literals map to MoonBit" {
  inspect(tr("a === b && c !== d"), content="a == b && c != d [--]")
  inspect(tr("[...xs, 1]"), content="[..xs, 1] [--]")
  inspect(tr("{ ...t, done: true }"), content="{ ..t, done: true } [--]")
  inspect(tr("null"), content="None [--]")
  inspect(tr("'it\\'s'"), content="\"it's\" [--]")
  inspect(tr("`n=${count()}!`"), content="\"n=\\{count.get()}!\" [RL]")
  inspect(tr("`a\\nb \"q\" \\\\`"), content="\"a\\nb \\\"q\\\" \\\\\" [--]")
}

///|
test "ternaries become if expressions" {
  inspect(tr("a ? b : c"), content="if a { b } else { c } [--]")
  inspect(
    tr("a ? b : c ? d : e"),
    content="if a { b } else { if c { d } else { e } } [--]",
  )
  inspect(tr("g(a ? 1 : 2, 3)"), content="g(if a { 1 } else { 2 }, 3) [--]")
  inspect(tr("x + (a ? 1 : 2)"), content="x + (if a { 1 } else { 2 }) [--]")
  inspect(tr("{ k: a ? 1 : 2 }"), content="{ k: if a { 1 } else { 2 } } [--]")
}

///|
test "arrow functions become fn" {
  inspect(tr("() => 1"), content="fn() { 1 } [--]")
  inspect(tr("x => x + 1"), content="fn(x) { x + 1 } [--]")
  inspect(tr("(a, b) => a + b"), content="fn(a, b) { a + b } [--]")
  inspect(
    tr("(a: number, b: string) => a"),
    content="fn(a : Int, b : String) { a } [--]",
  )
  inspect(
    tr("xs.map(x => x * 2).filter(y => y > 1)"),
    content="xs.map(fn(x) { x * 2 }).filter(fn(y) { y > 1 }) [--]",
  )
  inspect(tr("async (s) => s"), content="async fn(s) { s } [--]")
  // an arrow parameter shadows a signal of the same name
  inspect(tr("count => count() + 1"), content="fn(count) { count() + 1 } [--]")
}

///|
test "block bodies are statements" {
  inspect(
    tr(
      "() => { const x = count(); if (x > 1) { setCount(0) } else if (x > 0) { setCount(1) } else { setCount(2) } }",
    ),
    content=(
      #|fn() {
      #|let x = count.get()
      #|if x > 1 {
      #|count.set(0)
      #|} else if x > 0 {
      #|count.set(1)
      #|} else {
      #|count.set(2)
      #|}
      #|} [RL]
    ),
  )
}

///|
test "statements: declarations, loops, returns" {
  inspect(
    tr("const a = 1; let b = 2; return a + b", stmts=true),
    content=(
      #|let a = 1
      #|let mut b = 2
      #|return a + b [-L]
    ),
  )
  inspect(tr("const n: number = 3", stmts=true), content="let n : Int = 3 [--]")
  inspect(
    tr("for (const x of xs) { g(x) }", stmts=true),
    content=(
      #|for x in xs {
      #|g(x)
      #|} [--]
    ),
  )
  inspect(
    tr("for (let i = 0; i < 3; i++) { g(i) }", stmts=true),
    content=(
      #|for i = 0; i < 3; i = i + 1 {
      #|g(i)
      #|} [--]
    ),
  )
  inspect(
    tr("while (i < 3) { i += 1 }", stmts=true),
    content=(
      #|while i < 3 {
      #|i += 1
      #|} [--]
    ),
  )
}

///|
test "DSL calls map to runtime methods" {
  inspect(
    tr("batch(() => { setCount(1) })"),
    content="rt.batch(fn() { count.set(1) }) [-L]",
  )
  inspect(
    tr("onCleanup(() => f())"),
    content="rt.on_cleanup(fn() { f() }) [RL]",
  )
  inspect(
    tr("createEffect(() => { f() })", stmts=true),
    content=(
      #|ignore(rt.create_effect(fn() { f() })) [RL]
    ),
  )
}

///|
test "mbt templates are raw MoonBit" {
  inspect(tr("mbt`Some(1).unwrap()`"), content="Some(1).unwrap() [--]")
  inspect(tr("mbt`x \\n y`"), content="x \\n y [--]")
}

///|
test "MoonBit match blocks pass through" {
  inspect(
    tr("match count() {\n Some(v) => v\n None => 0\n}"),
    content=(
      #|match count.get() {
      #|Some(v) => v
      #|None => 0
      #|} [RL]
    ),
  )
}

///|
test "types map to MoonBit" {
  let t = fn(s : String) {
    let g = Gen::new(Src::new("t.tsx", s), Map([]))
    let toks = Lexer::new(g.src, 0).lex_stmt() catch { _ => [] }
    g.tr_type(build_tree(toks)[:])
  }
  inspect(t("number"), content="Int")
  inspect(t("string"), content="String")
  inspect(t("boolean"), content="Bool")
  inspect(t("Array<Todo>"), content="Array[Todo]")
  inspect(t("Todo[]"), content="Array[Todo]")
  inspect(t("Array<Array<number>>"), content="Array[Array[Int]]")
  inspect(t("string | null"), content="String?")
  inspect(t("[number, string]"), content="(Int, String)")
  inspect(t("(a: number) => void"), content="(Int) -> Unit")
  inspect(t("Signal<number>"), content="@core.Signal[Int]")
}

///|
test "unsupported syntax is reported with positions" {
  inspect(
    tr("setCount"),
    content="count [-L] !! t.tsx:1:1: error: setter 'setCount' must be called: setCount(value) or setCount(prev => next)",
  )
  inspect(
    tr("this.x"),
    content="this.x [--] !! t.tsx:1:1: error: 'this' is not supported in Luna TSX expressions",
  )
  inspect(
    tr("a?.b"),
    content="a.b [--] !! t.tsx:1:2: error: optional chaining '?.' is not supported",
  )
  inspect(
    tr("props.zzz"),
    content="() [--] !! t.tsx:1:7: error: prop 'zzz' was not passed to this component; give it a default with function Name({ zzz = ... }: ...)",
  )
  inspect(
    tr("createSignal(1)"),
    content="createSignal(1) [--] !! t.tsx:1:1: error: createSignal can only be used as a declaration in a component: const [x, setX] = createSignal(...)",
  )
}
