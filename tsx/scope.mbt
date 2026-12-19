///|
/// An inlined component prop: the already translated MoonBit text of the
/// argument and what it depends on.
priv struct PropVal {
  text : String
  reactive : Bool
  has_local : Bool
}

///|
/// The JSX children passed to a component, to be generated in the scope of
/// the caller where they were written.
priv struct ChildrenVal {
  nodes : Array[Node]
  scope : Scope
  /// The file the children were written in (their offsets, and the component
  /// names they use, belong to it).
  src : Src
  ns : Map[String, Component]
}

///|
priv enum BKind {
  /// `createSignal`: `x()` reads, `setX(v)` writes.
  Signal
  /// The setter half of a signal; carries the MoonBit name of the signal.
  Setter(String)
  Memo
  Resource
  /// A derived function or a `<For>` item: calling it is a reactive read.
  Accessor
  /// An ordinary has_local value or function (evaluated once in `setup`).
  Plain
  /// A name local to one expression (arrow parameter); changes nothing.
  Shadow
  /// A destructured component prop.
  Prop(PropVal)
  /// The `props` object of a component.
  Props(Map[String, PropVal], ChildrenVal?)
  /// `children` destructured from the props.
  Children(ChildrenVal)
}

///|
priv struct Binding {
  kind : BKind
  /// MoonBit name (after instance renaming).
  mbt : String
}

///|
priv struct Scope {
  vars : Map[String, Binding]
  parent : Scope?
}

///|
fn Scope::new(parent : Scope?) -> Scope {
  { vars: Map([]), parent, }
}

///|
fn Scope::lookup(self : Scope, name : String) -> Binding? {
  match self.vars.get(name) {
    Some(b) => Some(b)
    None =>
      match self.parent {
        Some(p) => p.lookup(name)
        None => None
      }
  }
}

///|
fn Scope::bind_name(
  self : Scope,
  name : String,
  kind : BKind,
  mbt : String,
) -> Unit {
  self.vars[name] = { kind, mbt, }
}

///|
/// Whether the expression result depends on `setup`-local state.
priv struct ExprOut {
  text : String
  reactive : Bool
  has_local : Bool
}

///|
/// Generation state shared by the translator and the element generator.
priv struct Gen {
  /// The file being generated: diagnostics and `@luna-tsx` markers locate in
  /// it. Switches while a component of another file is inlined.
  mut src : Src
  diags : Array[Diagnostic]
  /// The component names visible in `src` (own and imported).
  mut components : Map[String, Component]
  mut scope : Scope
  mut reactive : Bool
  mut has_local : Bool
  /// Component instance counter (local names get `_N` suffixes).
  mut inst : Int32
  /// Next static element ID.
  mut next_id : Int32
  /// Counter for the names of dynamic element IDs.
  mut next_dyn : Int32
  /// Named static IDs (`id="..."`), in order.
  named : Array[(String, Int32)]
  /// Named windows (`<Window id="...">`): `win_<name>` constants.
  wnamed : Array[(String, Int32)]
  /// Components being inlined (recursion guard), with their use sites.
  stack : Array[String]
  /// Handler tables that the generated app needs.
  uses : Map[String, Bool]
  /// Inside a `<Show>` / `<For>` body (elements get IDs from `rt.new_id()`).
  mut in_dynamic : Bool
  /// Suffix for the local names of the component instance being generated.
  mut suffix : String
  /// Source offset of the root element of the window being generated: the
  /// container that receives the overlay layers (-1: none).
  mut overlay_root : Int32
  /// The closed overlay layers (`<Modal>`, `<Popover>`, tooltips) found so far
  /// in the window being generated, in order.
  layers : Array[String]
}

///|
fn Gen::new(src : Src, components : Map[String, Component]) -> Gen {
  {
    src,
    diags: [],
    components,
    scope: Scope::new(None),
    reactive: false,
    has_local: false,
    inst: 0,
    next_id: 1,
    next_dyn: 0,
    named: [],
    wnamed: [],
    stack: [],
    uses: Map([]),
    in_dynamic: false,
    suffix: "",
    overlay_root: -1,
    layers: [],
  }
}

///|
fn Gen::err(self : Gen, off : Int32, message : String) -> Unit {
  self.diags.push(self.src.diag(off, message))
}

///|
/// A diagnostic located in another file than the one being generated (the
/// caller of an inlined component).
fn Gen::err_in(self : Gen, src : Src, off : Int32, message : String) -> Unit {
  self.diags.push(src.diag(off, message))
}

///|
/// A source-location marker for the generated code: `// @luna-tsx file:line:col`
/// points the reader of a `.gen.mbt` (and a MoonBit type error near it) back
/// to the `.luna.tsx` construct the code was generated from.
fn Gen::mark(self : Gen, off : Int32) -> String {
  let (line, col) = self.src.line_col(off)
  "// @luna-tsx \{self.src.file}:\{line}:\{col}"
}

///|
/// Run `f` as code of the file `src` whose component names are `ns`.
fn[T] Gen::in_file(
  self : Gen,
  src : Src,
  ns : Map[String, Component],
  f : () -> T,
) -> T {
  let saved_src = self.src
  let saved_ns = self.components
  self.src = src
  self.components = ns
  let r = f()
  self.src = saved_src
  self.components = saved_ns
  r
}

///|
fn Gen::lookup(self : Gen, name : String) -> Binding? {
  self.scope.lookup(name)
}

///|
/// Run `f` in a child scope.
fn[T] Gen::with_scope(self : Gen, scope : Scope, f : () -> T) -> T {
  let saved = self.scope
  self.scope = scope
  let r = f()
  self.scope = saved
  r
}

///|
/// Translate with fresh dependency flags and report them with the text.
fn Gen::collect(self : Gen, f : () -> String) -> ExprOut {
  let sr = self.reactive
  let sl = self.has_local
  self.reactive = false
  self.has_local = false
  let text = f()
  let out : ExprOut = {
    text,
    reactive: self.reactive,
    has_local: self.has_local,
  }
  self.reactive = sr
  self.has_local = sl
  out
}

///|
/// Whether an expression has to be wired with a binding (rather than being
/// evaluated once in the skeleton): it reads reactive state, or - in the
/// static skeleton - it uses something that only exists in `setup`.
fn Gen::needs_binding(self : Gen, out : ExprOut) -> Bool {
  out.reactive || (!self.in_dynamic && out.has_local)
}
