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
}
