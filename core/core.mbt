///|
/// A stable element identifier belongs to the application, not the host.
#derive(Eq, Debug)
pub(all) struct Element {
  id : Int32
  kind : String
  text : String
  children : Array[Element]
}

///|
#derive(Eq, Debug)
pub(all) enum Patch {
  Create(Int32, Int32, Int32, String, String)
  SetText(Int32, String)
  Remove(Int32)
}

///|
/// Construct a complete subtree in parent-before-child order.
fn mount(
  node : Element,
  parent : Int32,
  index : Int32,
  out : Array[Patch],
) -> Unit {
  out.push(Create(node.id, parent, index, node.kind, node.text))
  for i = 0; i < node.children.length(); i = i + 1 {
    mount(node.children[i], node.id, i, out)
  }
}

///|
fn reconcile(old : Element, next : Element, out : Array[Patch]) -> Unit {
  if old.text != next.text {
    out.push(SetText(next.id, next.text))
  }
  for i = 0; i < next.children.length(); i = i + 1 {
    reconcile(old.children[i], next.children[i], out)
  }
}

///|
pub fn initial(root : Element) -> Array[Patch] {
  let out = []
  mount(root, 0, 0, out)
  out
}

///|
fn same_shape(a : Element, b : Element) -> Bool {
  if a.id != b.id ||
    a.kind != b.kind ||
    a.children.length() != b.children.length() {
    return false
  }
  for i = 0; i < a.children.length(); i = i + 1 {
    if !same_shape(a.children[i], b.children[i]) {
      return false
    }
  }
  true
}

///|
pub fn update(old : Element, next : Element) -> Array[Patch] {
  let out = []
  if same_shape(old, next) {
    reconcile(old, next, out)
  } else {
    out.push(Remove(old.id))
    mount(next, 0, 0, out)
  }
  out
}

///|
#derive(Eq, Debug)
pub(all) struct Counter {
  count : Int32
}

///|
pub fn Counter::increment(self : Counter) -> Counter {
  { count: self.count + 1, }
}

///|
/// Host events are addressed by element ID; unknown events do nothing.
pub fn Counter::press(self : Counter, id : Int32) -> Counter {
  if id == 3 {
    self.increment()
  } else {
    self
  }
}

///|
pub fn Counter::view(self : Counter) -> Element {
  {
    id: 1,
    kind: "column",
    text: "",
    children: [
      { id: 2, kind: "label", text: "Count: \{self.count}", children: [], },
      { id: 3, kind: "button", text: "Increment", children: [], },
    ],
  }
}
