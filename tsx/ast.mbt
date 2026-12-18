///|
/// A JSX child.
priv enum Node {
  Element(ElementNode)
  /// Condensed, entity-decoded text (JSX whitespace rules).
  Text(String, Int32)
  /// `{expression}`
  Expr(Array[Tok], Int32)
  /// `{(item) => <Row />}`: parameters and the JSX body of a render function.
  Render(Array[Tok], ElementNode, Int32)
}

///|
priv struct ElementNode {
  /// The tag name; `""` for a fragment `<>...</>`.
  tag : String
  tag_off : Int32
  attrs : Array[Attr]
  children : Array[Node]
}

///|
priv struct Attr {
  name : String
  off : Int32
  value : AttrValue
}

///|
priv enum AttrValue {
  /// `<Show keep>`: a bare attribute.
  Flag
  Str(String)
  Expr(Array[Tok])
  /// `fallback={<Text>...</Text>}`
  Jsx(ElementNode)
}

///|
priv struct Component {
  name : String
  off : Int32
  is_default : Bool
  /// `export function Name(...)` (or `export default`): importable.
  exported : Bool
  /// The source the component was written in: its offsets and the
  /// `file:line:col` of every diagnostic inside it refer to this file.
  src : Src
  /// The component names visible inside this component's file (its own and
  /// the imported ones, by local name). Filled in by the module loader.
  ns : Map[String, Component]
  params : Array[Tok]
  /// Statements before the `return`, as raw tokens.
  body : Array[Array[Tok]]
  root : ElementNode
}

///|
priv struct FuncDecl {
  name : String
  off : Int32
  exported : Bool
  params : Array[Tok]
  ret : Array[Tok]
  body : Array[Tok]
}

///|
priv enum TopItem {
  /// Verbatim MoonBit from an ``mbt`...` `` block.
  Raw(String)
  Component(Component)
  Func(FuncDecl)
  /// `const NAME = expr` / `const NAME: T = expr`
  Const(Array[Tok], Bool)
  /// `import ... from "./other.luna.tsx"` (relative specifiers only; the
  /// others, like `"luna"`, are accepted and ignored).
  Import(ImportDecl)
}

///|
/// One name of an import clause: `{ Imported as local }` or the default import.
priv struct ImportName {
  imported : String
  local_name : String
  off : Int32
  /// `import Name from "..."`: the module's `export default` component.
  is_default : Bool
}

///|
priv struct ImportDecl {
  /// The module specifier as written, e.g. `./components.luna.tsx`.
  spec : String
  spec_off : Int32
  names : Array[ImportName]
}
