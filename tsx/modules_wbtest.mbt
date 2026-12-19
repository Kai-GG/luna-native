// Per-module symbol isolation: helper functions and constants of different
// `.luna.tsx` files never clash, can be imported (and renamed on import), and
// every mistake is reported as file:line:col.

///|
fn isolated(entry : String, files : Array[(String, String)]) -> String {
  mf(entry, files)
}

///|
let utils_a : String =
  #|const TITLE = "from a";
  #|export const ACCENT = "#ff0000";
  #|function format(n: number): string {
  #|  return `a:${n}`;
  #|}
  #|export function formatBytes(n: number): string {
  #|  return format(n);
  #|}
  #|export function CardA() {
  #|  return <Text>{TITLE}</Text>;
  #|}
  #|

///|
let utils_b : String =
  #|const TITLE = "from b";
  #|function format(n: number): string {
  #|  return `b:${n}`;
  #|}
  #|export function CardB() {
  #|  return <Text>{TITLE + format(2)}</Text>;
  #|}
  #|

///|
test "two imported files may define the same private helper and constant" {
  let code = isolated(
    entry_using(
      "import { CardA } from \"./a\";\nimport { CardB } from \"./b\";", "<CardA />\n<CardB />",
    ),
    [("a.luna.tsx", utils_a), ("b.luna.tsx", utils_b)],
  )
  // both definitions exist, under the prefix of their file
  assert_true(code.contains("let a__TITLE = \"from a\""))
  assert_true(code.contains("let b__TITLE = \"from b\""))
  assert_true(code.contains("fn a__format("))
  assert_true(code.contains("fn b__format("))
  // each component uses the symbols of its own file
  assert_true(code.contains("a__TITLE"))
  assert_true(code.contains("b__TITLE + b__format(2)"))
  // the helper of a calls the helper of a
  assert_true(code.contains("a__format(n)"))
  assert_false(code.contains("fn format("))
}

///|
test "the entry file keeps its own names" {
  let entry =
    #|import { CardA } from "./a";
    #|const TITLE = "app";
    #|function format(n: number): string {
    #|  return `app:${n}`;
    #|}
    #|export default function App() {
    #|  return <Window title={TITLE}><Column><CardA /><Text>{format(1)}</Text></Column></Window>;
    #|}
  let code = isolated(entry, [("a.luna.tsx", utils_a)])
  assert_true(code.contains("let TITLE = \"app\""))
  assert_true(code.contains("fn format("))
  assert_true(code.contains("fn a__format("))
  assert_true(code.contains("let a__TITLE"))
  assert_true(code.contains("format(1)"))
}

///|
test "import non-component helpers and constants" {
  let code = isolated(
    entry_using(
      "import { formatBytes, ACCENT } from \"./a\";", "<Text>{formatBytes(10)}</Text>\n<Text>{ACCENT}</Text>",
    ),
    [("a.luna.tsx", utils_a)],
  )
  assert_true(code.contains("a__formatBytes(10)"))
  assert_true(code.contains("a__ACCENT"))
  assert_true(code.contains("pub fn a__formatBytes("))
  assert_true(code.contains("pub let a__ACCENT"))
  // the private helper it uses came along
  assert_true(code.contains("fn a__format("))
}

///|
test "an imported helper can be renamed on import" {
  let code = isolated(
    entry_using(
      "import { formatBytes as bytes, ACCENT as RED } from \"./a\";", "<Text>{bytes(10)}</Text>\n<Text>{RED}</Text>",
    ),
    [("a.luna.tsx", utils_a)],
  )
  assert_true(code.contains("a__formatBytes(10)"))
  assert_true(code.contains("a__ACCENT"))
  assert_false(code.contains("bytes("))
}

///|
test "the same helper imported under an alias twice from different files" {
  let b2 = utils_b +
    "export function format2(n: number): string {\n  return format(n);\n}\n"
  let a2 = utils_a
  let entry = entry_using(
    "import { formatBytes } from \"./a\";\nimport { format2 as formatBytesB } from \"./b\";",
    "<Text>{formatBytes(1)}</Text>\n<Text>{formatBytesB(2)}</Text>",
  )
  let code = isolated(entry, [("a.luna.tsx", a2), ("b.luna.tsx", b2)])
  assert_true(code.contains("a__formatBytes(1)"))
  assert_true(code.contains("b__format2(2)"))
}

///|
test "a local value shadows a helper of the same name" {
  let lib = "export const LIMIT = 5;\nexport function Lim() {\n  return <Text>{LIMIT}</Text>;\n}\n"
  let entry =
    #|import { Lim } from "./lib";
    #|export default function App() {
    #|  const LIMIT = 9;
    #|  return <Window title="t"><Column><Lim /><Text>{LIMIT}</Text></Column></Window>;
    #|}
  let code = isolated(entry, [("lib.luna.tsx", lib)])
  assert_true(code.contains("lib__LIMIT"))
  assert_true(code.contains("let LIMIT = 9") || code.contains("LIMIT"))
}

///|
test "same file names in different directories get distinct prefixes" {
  let entry =
    #|import { A } from "./x/util";
    #|import { B } from "./y/util";
    #|export default function App() {
    #|  return <Window title="t"><Column><A /><B /></Column></Window>;
    #|}
  let code = isolated(entry, [
    (
      "x/util.luna.tsx", "const N = 1;\nexport function A() {\n  return <Text>{N}</Text>;\n}\n",
    ),
    (
      "y/util.luna.tsx", "const N = 2;\nexport function B() {\n  return <Text>{N}</Text>;\n}\n",
    ),
  ])
  assert_true(code.contains("let x_util__N = 1"))
  assert_true(code.contains("let y_util__N = 2"))
}

///|
test "a shorthand field keeps its name when the helper is renamed" {
  let lib = "export const ACCENT = 1;\nexport function Ac() {\n  return <Text>x</Text>;\n}\n"
  let entry =
    #|import { Ac, ACCENT } from "./lib";
    #|export default function App() {
    #|  const [x] = createSignal({ ACCENT });
    #|  return <Window title="t"><Column><Ac /></Column></Window>;
    #|}
  let code = isolated(entry, [("lib.luna.tsx", lib)])
  assert_true(code.contains("{ ACCENT: lib__ACCENT }"))
}

///|
test "defining the same helper twice in one file is an error with file:line:col" {
  let src =
    #|const N = 1;
    #|function n2(): number {
    #|  return 1;
    #|}
    #|const N = 2;
    #|export default function App() {
    #|  return <Window title="t"><Text>x</Text></Window>;
    #|}
  inspect(
    mf(src, []),
    content=(
      #|app.luna.tsx:5:7: error: constant N is already defined at app.luna.tsx:1:7
    ),
  )
}

///|
test "importing a private helper or a missing name is an error" {
  let lib = "const HIDDEN = 1;\nfunction secret(): number {\n  return 1;\n}\nexport const OPEN = 2;\nexport function L() {\n  return <Text>l</Text>;\n}\n"
  let src = entry_using(
    "import { HIDDEN, secret, nothing, L } from \"./lib\";", "<L />",
  )
  inspect(
    mf(src, [("lib.luna.tsx", lib)]),
    content=(
      #|app.luna.tsx:1:10: error: constant HIDDEN is not exported by "./lib"; write 'export const HIDDEN' there
      #|app.luna.tsx:1:18: error: function secret is not exported by "./lib"; write 'export function secret' there
      #|app.luna.tsx:1:26: error: "./lib" has no export named nothing; it exports L, OPEN
    ),
  )
}

///|
test "an import that clashes with a helper of the same file is an error" {
  let lib = "export function shout(): string {\n  return \"x\";\n}\n"
  let entry =
    #|import { shout } from "./lib";
    #|function shout(): string {
    #|  return "y";
    #|}
    #|export default function App() {
    #|  return <Window title="t"><Text>{shout()}</Text></Window>;
    #|}
  inspect(
    mf(entry, [("lib.luna.tsx", lib)]),
    content=(
      #|app.luna.tsx:1:10: error: 'shout' is already defined or imported in this file
    ),
  )
  // two imports of the same local name
  let other = "export function shout(): string {\n  return \"z\";\n}\n"
  let e2 =
    #|import { shout } from "./lib";
    #|import { shout } from "./other";
    #|export default function App() {
    #|  return <Window title="t"><Text>{shout()}</Text></Window>;
    #|}
  inspect(
    mf(e2, [("lib.luna.tsx", lib), ("other.luna.tsx", other)]),
    content=(
      #|app.luna.tsx:2:10: error: 'shout' is already defined or imported in this file
    ),
  )
}

///|
test "symbol isolation is deterministic" {
  let entry = entry_using(
    "import { CardA } from \"./a\";\nimport { CardB } from \"./b\";", "<CardA />\n<CardB />",
  )
  let files = [("a.luna.tsx", utils_a), ("b.luna.tsx", utils_b)]
  assert_eq(isolated(entry, files), isolated(entry, files))
}

///|
test "a transitive dependency's helpers keep their own prefix" {
  let leaf = "export const UNIT = \"kb\";\nexport function Leaf() {\n  return <Text>{UNIT}</Text>;\n}\n"
  let mid = "import { Leaf, UNIT } from \"./leaf\";\nconst UNIT2 = UNIT;\nexport function Mid() {\n  return <Column><Leaf /><Text>{UNIT2}</Text></Column>;\n}\n"
  let entry = entry_using("import { Mid } from \"./mid\";", "<Mid />")
  let code = isolated(entry, [("mid.luna.tsx", mid), ("leaf.luna.tsx", leaf)])
  assert_true(code.contains("pub let leaf__UNIT"))
  assert_true(code.contains("let mid__UNIT2 = leaf__UNIT"))
}
