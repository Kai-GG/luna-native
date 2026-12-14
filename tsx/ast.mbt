///|
/// A JSX child.
priv enum Node {
  Element(ElementNode)
  /// Condensed, entity-decoded text (JSX whitespace rules).
  Text(String, Int)
  /// `{expression}`
  Expr(Array[Tok], Int)
  /// `{(item) => <Row />}`: parameters and the JSX body of a render function.
  Render(Array[Tok], ElementNode, Int)
}

///|
priv struct ElementNode {
  /// The tag name; `""` for a fragment `<>...</>`.
  tag : String
  tag_off : Int
  attrs : Array[Attr]
  children : Array[Node]
}

///|
priv struct Attr {
  name : String
  off : Int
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
  off : Int
  is_default : Bool
  params : Array[Tok]
  /// Statements before the `return`, as raw tokens.
  body : Array[Array[Tok]]
  root : ElementNode
}

///|
priv struct FuncDecl {
  name : String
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
