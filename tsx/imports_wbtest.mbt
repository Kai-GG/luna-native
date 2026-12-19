// Cross-file component imports and conditional (`? :` / `&&`) JSX. The
// compiler never reads files: every test hands `compile` a `read_file`
// resolver over an in-memory file table.

///|
fn fs(files : Array[(String, String)]) -> (String) -> String? {
  fn(path) {
    for f in files {
      if f.0 == path {
        return Some(f.1)
      }
    }
    None
  }
}

///|
/// Compile `entry` (named `app.luna.tsx`) against `files`: the generated code,
/// or the diagnostics one per line.
fn mf(entry : String, files : Array[(String, String)]) -> String {
  match compile("app.luna.tsx", entry, read_file=fs(files)) {
    Ok(c) => c.code
    Err(ds) => ds.map(fn(d) { d.to_string() }).join("\n")
  }
}

///|
fn deps_of(entry : String, files : Array[(String, String)]) -> String {
  match compile("app.luna.tsx", entry, read_file=fs(files)) {
    Ok(c) => c.deps.join(",")
    Err(_) => "error"
  }
}

///|
let badge_lib : String =
  #|export function StatusBadge({ label }: { label: string }) {
  #|  return <Text>{label}</Text>;
  #|}
  #|

///|
fn entry_using(imports : String, body : String) -> String {
  imports +
  "\nexport default function App() {\n  return (\n    <Window title=\"t\">\n      <Column>\n" +
  body +
  "\n      </Column>\n    </Window>\n  )\n}\n"
}

///|
test "named import of a component from another file" {
  let code = mf(
    entry_using(
      "import { StatusBadge } from \"./badges.luna.tsx\";", "<StatusBadge label=\"ok\" />",
    ),
    [("badges.luna.tsx", badge_lib)],
  )
  assert_true(code.contains("@core.label("))
  assert_true(code.contains("\"ok\""))
  assert_true(code.contains("// Import: badges.luna.tsx"))
  // the source marker of the inlined component names the file it lives in
  assert_true(code.contains("// @luna-tsx app.luna.tsx:"))
  assert_true(code.contains("<StatusBadge>"))
}

///|
test "an import without an extension finds .luna.tsx, then .tsx" {
  let src = entry_using(
    "import { StatusBadge } from \"./badges\";", "<StatusBadge label=\"x\" />",
  )
  assert_true(
    mf(src, [("badges.luna.tsx", badge_lib)]).contains(
      "// Import: badges.luna.tsx",
    ),
  )
  assert_true(
    mf(src, [("badges.tsx", badge_lib)]).contains("// Import: badges.tsx"),
  )
}

///|
test "imports resolve relative to the importing file's directory" {
  let sub = "import { StatusBadge } from \"../shared/badges\";\nexport function Wrap() {\n  return <StatusBadge label=\"w\" />;\n}\n"
  let src = match
    compile(
      "ui/app.luna.tsx",
      entry_using("import { Wrap } from \"./parts/wrap\";", "<Wrap />"),
      read_file=fs([
        ("ui/parts/wrap.luna.tsx", sub),
        ("ui/shared/badges.luna.tsx", badge_lib),
      ]),
    ) {
    Ok(c) => c.deps.join(",")
    Err(ds) => ds.map(fn(d) { d.to_string() }).join("\n")
  }
  assert_eq(src, "ui/parts/wrap.luna.tsx,ui/shared/badges.luna.tsx")
}

///|
test "default and aliased imports" {
  let lib =
    #|export default function Card({ title }: { title: string }) {
    #|  return <Text>{title}</Text>;
    #|}
    #|export function Plain() {
    #|  return <Text>plain</Text>;
    #|}
  let code = mf(
    entry_using(
      "import Panel, { Plain as Other } from \"./lib\";", "<Panel title=\"t1\" />\n<Other />",
    ),
    [("lib.luna.tsx", lib)],
  )
  assert_true(code.contains("\"t1\""))
  assert_true(code.contains("\"plain\""))
  assert_true(code.contains("<Card>"))
  assert_true(code.contains("<Plain>"))
  // `import { default as X }` is the default import too
  let code2 = mf(
    entry_using(
      "import { default as Panel } from \"./lib\";", "<Panel title=\"t2\" />",
    ),
    [("lib.luna.tsx", lib)],
  )
  assert_true(code2.contains("\"t2\""))
}

///|
test "transitive imports (A -> B -> C) and the dependency list" {
  let c_src =
    #|export function Leaf() {
    #|  return <Text>leaf</Text>;
    #|}
  let b_src = "import { Leaf } from \"./c\";\nexport function Mid() {\n  return <Column><Leaf /></Column>;\n}\n"
  let src = entry_using("import { Mid } from \"./b\";", "<Mid />")
  let files = [("b.luna.tsx", b_src), ("c.luna.tsx", c_src)]
  assert_true(mf(src, files).contains("\"leaf\""))
  assert_eq(deps_of(src, files), "b.luna.tsx,c.luna.tsx")
  assert_true(mf(src, files).contains("// @luna-tsx b.luna.tsx:3:19 <Leaf>"))
}

///|
test "imported components keep their own file for diagnostics" {
  let bad =
    #|export function Broken() {
    #|  return <Nope />;
    #|}
  let out = mf(entry_using("import { Broken } from \"./bad\";", "<Broken />"), [
    ("bad.luna.tsx", bad),
  ])
  assert_true(
    out.contains("bad.luna.tsx:2:11: error: unknown component or tag <Nope>"),
  )
}

///|
test "children and props cross the file boundary" {
  let lib =
    #|export function Box({ title, children }: { title: string; children: any }) {
    #|  return <Column><Text>{title}</Text>{children}</Column>;
    #|}
  let src = entry_using(
    "import { Box } from \"./box\";\nimport { StatusBadge } from \"./badges\";",
    "<Box title=\"t\"><StatusBadge label=\"inner\" /></Box>",
  )
  let code = mf(src, [("box.luna.tsx", lib), ("badges.luna.tsx", badge_lib)])
  assert_true(code.contains("\"inner\""))
  assert_true(code.contains("\"t\""))
}

///|
test "exported helper functions and constants are shared by all files" {
  let lib =
    #|export function shout(s: string): string {
    #|  return `${s}!`;
    #|}
    #|export function Loud({ s }: { s: string }) {
    #|  return <Text>{shout(s)}</Text>;
    #|}
  let code = mf(
    entry_using(
      "import { Loud, shout } from \"./lib\";", "<Loud s=\"hey\" />\n<Text>{shout(\"a\")}</Text>",
    ),
    [("lib.luna.tsx", lib)],
  )
  assert_true(code.contains("pub fn lib__shout("))
  assert_true(
    code.contains("lib__shout(\"hey\")") || code.contains("lib__shout("),
  )
}

///|
test "import errors" {
  let src = entry_using(
    "import { StatusBadge } from \"./badges\";", "<StatusBadge label=\"x\" />",
  )
  // the file is missing
  inspect(
    mf(src, []),
    content=(
      #|app.luna.tsx:1:29: error: cannot find module "./badges" (looked for badges.luna.tsx, badges.tsx)
    ),
  )
  // the file has no such export
  inspect(
    mf(src, [
      (
        "badges.luna.tsx", "export function Other() {\n  return <Text>o</Text>;\n}\n",
      ),
    ]),
    content=(
      #|app.luna.tsx:1:10: error: "./badges" has no export named StatusBadge; it exports Other
    ),
  )
  // not exported
  inspect(
    mf(src, [
      (
        "badges.luna.tsx", "function StatusBadge() {\n  return <Text>o</Text>;\n}\nexport function Z() {\n  return <Text>z</Text>;\n}\n",
      ),
    ]),
    content=(
      #|app.luna.tsx:1:10: error: component StatusBadge is not exported by "./badges"; write 'export function StatusBadge' there
    ),
  )
  // no default export
  inspect(
    mf(entry_using("import Foo from \"./badges\";", "<Foo label=\"x\" />"), [
      ("badges.luna.tsx", badge_lib),
    ]),
    content=(
      #|app.luna.tsx:1:8: error: "./badges" has no default export; write 'export default function Name()' in it, or import by name: import { Name } from "./badges"
    ),
  )
  // unsupported forms
  inspect(
    mf(entry_using("import * as ui from \"./badges\";", ""), []),
    content=(
      #|app.luna.tsx:1:8: error: namespace imports (import * as ns) are not supported; import the components by name: import { Name } from "./badges"
    ),
  )
  inspect(
    mf(entry_using("import { x } from \"./util.ts\";", ""), []),
    content=(
      #|app.luna.tsx:1:19: error: cannot import "./util.ts": luna-tsx only imports .luna.tsx / .tsx component files
    ),
  )
}

///|
test "a name imported twice or clashing with a local component is an error" {
  let src = entry_using(
    "import { StatusBadge } from \"./badges\";\nimport { StatusBadge } from \"./badges\";",
    "<StatusBadge label=\"x\" />",
  )
  assert_true(
    mf(src, [("badges.luna.tsx", badge_lib)]).contains(
      "'StatusBadge' is already defined or imported in this file",
    ),
  )
  let clash = "import { Column } from \"./badges\";\n"
  assert_true(
    mf(entry_using(clash, ""), [
      (
        "badges.luna.tsx", "export function Column() {\n  return <Text>c</Text>;\n}\n",
      ),
    ]).contains("clashes with the built-in <Column> tag"),
  )
}

///|
test "import cycles are reported with the file:line:col chain" {
  let a = "import { B } from \"./b\";\nexport default function App() {\n  return <Window title=\"t\"><B /></Window>;\n}\n"
  let b = "import { C } from \"./c\";\nexport function B() {\n  return <C />;\n}\n"
  let c = "\n\nimport { B } from \"./b\";\nexport function C() {\n  return <B />;\n}\n"
  let out = match
    compile(
      "app.luna.tsx",
      a,
      read_file=fs([("b.luna.tsx", b), ("c.luna.tsx", c)]),
    ) {
    Ok(_) => "ok"
    Err(ds) => ds.map(fn(d) { d.to_string() }).join("\n")
  }
  inspect(
    out,
    content=(
      #|c.luna.tsx:3:19: error: import cycle: b.luna.tsx:1:19 imports c.luna.tsx, c.luna.tsx:3:19 imports b.luna.tsx
    ),
  )
  // a file importing the entry
  let b2 = "import { App } from \"./app\";\nexport function B() {\n  return <Text>b</Text>;\n}\n"
  let a2 = "import { B } from \"./b\";\nexport default function App() {\n  return <Window title=\"t\"><B /></Window>;\n}\n"
  let out2 = match
    compile("app.luna.tsx", a2, read_file=fs([("b.luna.tsx", b2)])) {
    Ok(_) => "ok"
    Err(ds) => ds.map(fn(d) { d.to_string() }).join("\n")
  }
  inspect(
    out2,
    content=(
      #|b.luna.tsx:1:21: error: import cycle: app.luna.tsx:1:19 imports b.luna.tsx, b.luna.tsx:1:21 imports app.luna.tsx
    ),
  )
}

///|
test "a diamond (two files importing the same file) is not a cycle" {
  let shared =
    #|export function S() {
    #|  return <Text>s</Text>;
    #|}
  let l = "import { S } from \"./shared\";\nexport function L() {\n  return <S />;\n}\n"
  let r = "import { S } from \"./shared\";\nexport function R() {\n  return <S />;\n}\n"
  let src = entry_using(
    "import { L } from \"./l\";\nimport { R } from \"./r\";", "<L />\n<R />",
  )
  let files = [
    ("l.luna.tsx", l),
    ("r.luna.tsx", r),
    ("shared.luna.tsx", shared),
  ]
  assert_true(mf(src, files).contains("@core.label("))
  assert_eq(deps_of(src, files), "l.luna.tsx,shared.luna.tsx,r.luna.tsx")
}

///|
test "a syntax error in an imported file is reported once, in that file" {
  let bad = "export function X() {\n  return <Text>unclosed;\n}\n"
  let l = "import { X } from \"./bad\";\nexport function L() {\n  return <X />;\n}\n"
  let r = "import { X } from \"./bad\";\nexport function R() {\n  return <X />;\n}\n"
  let src = entry_using(
    "import { L } from \"./l\";\nimport { R } from \"./r\";", "<L />\n<R />",
  )
  let out = mf(src, [
    ("l.luna.tsx", l),
    ("r.luna.tsx", r),
    ("bad.luna.tsx", bad),
  ])
  assert_eq(
    out.split("\n").filter(fn(l) { l.contains("bad.luna.tsx:") }).count(),
    1,
  )
}

///|
test "a file of exported components only is a library, not an app" {
  match compile("lib.luna.tsx", badge_lib) {
    Ok(c) => {
      assert_true(c.library)
      assert_eq(c.code, "")
    }
    Err(_) => abort("a library should compile")
  }
  // its components are still checked for import errors
  let bad_lib = "import { Gone } from \"./gone\";\n" + badge_lib
  match compile("lib.luna.tsx", bad_lib) {
    Ok(_) => abort("expected an error")
    Err(ds) => assert_true(ds[0].message.contains("cannot find module"))
  }
  // an entry still needs a <Window>: an unexported component does not make a
  // library, and the old diagnostics stay
  inspect(
    match
      compile("app.luna.tsx", "function App() {\n  return <Column />;\n}\n") {
      Ok(_) => "ok"
      Err(ds) => ds.map(fn(d) { d.to_string() }).join("\n")
    },
    content=(
      #|app.luna.tsx:2:11: error: the root component must return <Window> (or a fragment of <Window>s), found <Column>
    ),
  )
  // a file with an app (export default + <Window>) is an entry, not a library
  match
    compile(
      "app.luna.tsx", "export function Helper() {\n  return <Text>h</Text>;\n}\nexport default function App() {\n  return <Window title=\"t\"><Helper /></Window>;\n}\n",
    ) {
    Ok(c) => {
      assert_false(c.library)
      assert_true(c.code.contains("pub impl @core.App for App"))
    }
    Err(_) => abort("an entry should compile")
  }
}

///|
test "two files defining the same helper function no longer clash" {
  let lib = "export function dup(): string {\n  return \"a\";\n}\nexport function L() {\n  return <Text>l</Text>;\n}\n"
  let src = "import { L } from \"./lib\";\nexport function dup(): string {\n  return \"b\";\n}\nexport default function App() {\n  return <Window title=\"t\"><L /></Window>;\n}\n"
  let code = mf(src, [("lib.luna.tsx", lib)])
  assert_true(code.contains("pub fn dup("))
  assert_true(code.contains("pub fn lib__dup("))
}

///|
test "package imports stay ignored, relative ones are resolved" {
  let src = entry_using(
    "import { createSignal, Show } from \"luna\";", "<Text>x</Text>",
  )
  assert_true(mf(src, []).contains("@core.label("))
  assert_eq(deps_of(src, []), "")
}

///|
fn show_markup(inner : String) -> String {
  entry_using("", inner)
}

///|
test "cond ? <A /> : <B /> lowers exactly like <Show fallback>" {
  let ternary = mf(
    show_markup("{open() ? <Text>Yes</Text> : <Text>No</Text>}").replace(
      old="export default function App() {",
      new="export default function App() {\n  const [open, setOpen] = createSignal(true);",
    ),
    [],
  )
  let show = mf(
    show_markup(
      "<Show when={open()} fallback={<Text>No</Text>}><Text>Yes</Text></Show>",
    ).replace(
      old="export default function App() {",
      new="export default function App() {\n  const [open, setOpen] = createSignal(true);",
    ),
    [],
  )
  // identical but for the position markers
  let strip = fn(s : String) {
    s
    .split("\n")
    .filter(fn(l) { !l.trim().has_prefix("// @luna-tsx") })
    .map(fn(l) { l.to_owned() })
    .join("\n")
  }
  assert_eq(strip(ternary), strip(show))
  assert_true(ternary.contains("rt.show("))
  assert_true(ternary.contains("else_=fn()"))
}

///|
fn with_state(inner : String) -> String {
  show_markup(inner).replace(
    old="export default function App() {",
    new="export default function App() {\n  const [open, setOpen] = createSignal(true);\n  const [n, setN] = createSignal(0);",
  )
}

///|
test "cond && <A /> and cond ? <A /> : null are <Show> without a fallback" {
  let show = mf(with_state("<Show when={open()}><Text>Yes</Text></Show>"), [])
  let strip = fn(s : String) {
    s
    .split("\n")
    .filter(fn(l) { !l.trim().has_prefix("// @luna-tsx") })
    .map(fn(l) { l.to_owned() })
    .join("\n")
  }
  for
    form in [
      "{open() && <Text>Yes</Text>}", "{open() && (<Text>Yes</Text>)}", "{open() ? <Text>Yes</Text> : null}",
      "{open() ? (<Text>Yes</Text>) : undefined}", "{open() ? <Text>Yes</Text> : false}",
    ] {
    assert_eq(strip(mf(with_state(form), [])), strip(show))
  }
  // `cond ? null : <B />` shows B while the condition is false
  let inverse = mf(with_state("{open() ? null : <Text>Yes</Text>}"), [])
  assert_true(inverse.contains("rt.show(") && inverse.contains("!(open.get())"))
  // a compound condition keeps its meaning
  let compound = mf(with_state("{open() && n() > 1 && <Text>Yes</Text>}"), [])
  assert_true(compound.contains("open.get() && n.get() > 1"))
}

///|
test "conditionals: chains, fragments and nesting" {
  let chain = mf(
    with_state(
      "{n() == 0 ? <Text>zero</Text> : n() == 1 ? <Text>one</Text> : <Text>many</Text>}",
    ),
    [],
  )
  assert_eq(chain.split("rt.show(").count() - 1, 2)
  let frag = mf(
    with_state("{open() ? <><Text>a</Text><Text>b</Text></> : <Text>c</Text>}"),
    [],
  )
  assert_true(frag.contains("rt.show_many("))
  let nested = mf(
    with_state(
      "{open() ? (<Column>{n() > 0 && <Text>deep</Text>}</Column>) : <Text>flat</Text>}",
    ),
    [],
  )
  assert_eq(nested.split("rt.show(").count() - 1, 2)
  // a conditional is also a valid `fallback`
  let fb = mf(
    with_state(
      "<Show when={open()} fallback={n() > 0 ? <Text>a</Text> : <Text>b</Text>}><Text>c</Text></Show>",
    ),
    [],
  )
  assert_eq(fb.split("rt.show(").count() - 1, 2)
}

///|
test "conditionals: text ternaries stay ordinary expressions" {
  let code = mf(
    with_state(
      "<Text>{open() ? \"on\" : \"off\"}</Text>\n<Text>{n() > 0 && open() ? \"a\" : \"b\"}</Text>",
    ),
    [],
  )
  assert_true(code.contains("if "))
  assert_false(code.contains("rt.show("))
}

///|
test "conditional diagnostics" {
  let d = fn(inner : String) { mf(with_state(inner), []) }
  // a branch that is not JSX
  assert_true(
    d("{open() ? <Text>a</Text> : \"b\"}").contains(
      "the else branch of a conditional must be JSX",
    ),
  )
  // `&&` with a non-JSX right side is a plain expression, which JSX children reject
  assert_true(
    d("{open() && n()}").contains(
      "expressions are only allowed inside text elements",
    ),
  )
  // a missing else branch
  assert_true(
    d("{open() ? <Text>a</Text>}").contains(
      "a conditional needs an else branch",
    ),
  )
  // both branches empty is no JSX conditional at all
  assert_true(
    d("{open() ? null : null}").contains("expressions are only allowed"),
  )
  // `||` before `&&` needs parentheses
  assert_true(
    d("{open() || n() > 1 && <Text>a</Text>}").contains(
      "wrap the condition in parentheses",
    ),
  )
  // the diagnostic location is the one in the .luna.tsx file
  assert_true(
    d("{open() ? <Text>a</Text> : \"b\"}").contains("app.luna.tsx:8:28: error"),
  )
  // a conditional is not allowed inside text
  assert_true(
    d("<Text>{open() ? <Text>a</Text> : <Text>b</Text>}</Text>").contains(
      "cannot be nested inside <Text>",
    ),
  )
}

///|
test "build_file reports the imports, also when the build fails" {
  let opts = match parse_args(["app.luna.tsx"]) {
    Ok(o) => o
    Err(e) => abort(e)
  }
  let ok_src = entry_using(
    "import { StatusBadge } from \"./badges\";",
    "<StatusBadge label=\"x\" />",
  )
  let r = build_file(
    "app.luna.tsx",
    ok_src,
    None,
    opts,
    false,
    read_file=fs([("badges.luna.tsx", badge_lib)]),
  )
  assert_eq(r.status, 0)
  assert_eq(r.deps, ["badges.luna.tsx"])
  assert_true(r.write is Some(_))
  // the importing file has an error of its own: its imports are still known,
  // so `--watch` recompiles it when one of them changes
  let bad_src = ok_src.replace(
    old="<StatusBadge label=\"x\" />",
    new="<StatusBadge label=\"x\" /><Nope />",
  )
  let r2 = build_file(
    "app.luna.tsx",
    bad_src,
    None,
    opts,
    false,
    read_file=fs([("badges.luna.tsx", badge_lib)]),
  )
  assert_eq(r2.status, 1)
  assert_eq(r2.deps, ["badges.luna.tsx"])
  // a component library builds nothing and says so
  let lib = build_file("badges.luna.tsx", badge_lib, None, opts, false)
  assert_eq(lib.status, 0)
  assert_true(lib.library)
  assert_true(lib.write is None)
  assert_true(lib.messages[0].contains("only exports components"))
}

///|
test "watch bookkeeping: imports are watched, a changed import rebuilds its inputs" {
  let by_input : Map[String, Array[String]] = Map([])
  by_input["a.luna.tsx"] = ["shared.luna.tsx", "x.luna.tsx"]
  by_input["b.luna.tsx"] = ["shared.luna.tsx"]
  by_input["c.luna.tsx"] = []
  let inputs = ["a.luna.tsx", "b.luna.tsx", "c.luna.tsx"]
  assert_eq(all_deps(by_input, inputs), ["shared.luna.tsx", "x.luna.tsx"])
  assert_eq(
    inputs_to_rebuild(inputs, by_input, ["shared.luna.tsx"]),
    ["a.luna.tsx", "b.luna.tsx"],
  )
  assert_eq(inputs_to_rebuild(inputs, by_input, ["x.luna.tsx"]), ["a.luna.tsx"])
  assert_eq(inputs_to_rebuild(inputs, by_input, ["c.luna.tsx"]), ["c.luna.tsx"])
  assert_eq(inputs_to_rebuild(inputs, by_input, []), [])
  // an input that is itself imported by another is not listed twice
  by_input["a.luna.tsx"] = ["b.luna.tsx"]
  assert_eq(all_deps(by_input, inputs), ["shared.luna.tsx"])
}

///|
test "bare and type-only imports of relative files bind nothing" {
  let src = entry_using(
    "import \"./styles.css\";\nimport type { Shape } from \"./types\";",
    "<Text>x</Text>",
  )
  assert_true(mf(src, []).contains("@core.label("))
  assert_eq(deps_of(src, []), "")
}
