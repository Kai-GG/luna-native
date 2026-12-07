///|
/// The element kinds protocol v1 knows. Hosts reject anything else.
pub let kind_column : String = "column"

///|
pub let kind_row : String = "row"

///|
pub let kind_label : String = "label"

///|
pub let kind_button : String = "button"

///|
pub let kind_input : String = "input"

///|
/// A node of the application's element tree. The `id` is chosen by the
/// application, is a positive integer and is unique in the whole tree; it is
/// how a host names a node in events and patches. `size` is an optional fixed
/// extent in logical pixels along the parent's main axis (0 shares the
/// remaining space equally).
#derive(Eq, Debug)
pub(all) struct Element {
  id : Int32
  kind : String
  text : String
  children : Array[Element]
  size : Int32
}

///|
/// A vertical container.
pub fn column(
  id : Int32,
  children : Array[Element],
  size~ : Int32 = 0,
) -> Element {
  { id, kind: kind_column, text: "", children, size, }
}

///|
/// A horizontal container.
pub fn row(id : Int32, children : Array[Element], size~ : Int32 = 0) -> Element {
  { id, kind: kind_row, text: "", children, size, }
}

///|
/// Static text.
pub fn label(id : Int32, text : String, size~ : Int32 = 0) -> Element {
  { id, kind: kind_label, text, children: [], size, }
}

///|
/// A push button; the host reports `Pressed(id)`.
pub fn button(id : Int32, text : String, size~ : Int32 = 0) -> Element {
  { id, kind: kind_button, text, children: [], size, }
}

///|
/// A single-line text input; the host reports `TextChanged(id, text)`.
pub fn input(id : Int32, text : String, size~ : Int32 = 0) -> Element {
  { id, kind: kind_input, text, children: [], size, }
}

///|
#derive(Eq, Debug)
pub(all) enum TreeError {
  InvalidId(Int32)
  DuplicateId(Int32)
  UnknownKind(Int32, String)
  LeafHasChildren(Int32)
  TextHasNul(Int32)
  NegativeSize(Int32)
}

///|
fn is_container(kind : String) -> Bool {
  kind == kind_column || kind == kind_row
}

///|
fn is_known_kind(kind : String) -> Bool {
  is_container(kind) ||
  kind == kind_label ||
  kind == kind_button ||
  kind == kind_input
}

///|
/// Check the invariants protocol v1 relies on: IDs are positive and unique,
/// kinds are known, only containers have children, text has no NUL character
/// (hosts pass text to C APIs) and sizes are not negative.
pub fn validate(root : Element) -> Result[Unit, TreeError] {
  let seen : @hashset.HashSet[Int32] = @hashset.HashSet([])
  validate_node(root, seen)
}

///|
fn validate_node(
  node : Element,
  seen : @hashset.HashSet[Int32],
) -> Result[Unit, TreeError] {
  if node.id <= 0 {
    return Err(InvalidId(node.id))
  }
  if seen.contains(node.id) {
    return Err(DuplicateId(node.id))
  }
  seen.insert(node.id)
  if !is_known_kind(node.kind) {
    return Err(UnknownKind(node.id, node.kind))
  }
  if node.size < 0 {
    return Err(NegativeSize(node.id))
  }
  if node.text.contains("\u{0}") {
    return Err(TextHasNul(node.id))
  }
  if node.children.length() > 0 && !is_container(node.kind) {
    return Err(LeafHasChildren(node.id))
  }
  for child in node.children {
    match validate_node(child, seen) {
      Err(e) => return Err(e)
      Ok(_) => ()
    }
  }
  Ok(())
}

///|
/// A copy of the tree in which element `id` carries `text`. The runner uses
/// this to record what the host already shows after `TextChanged`, so an
/// echoed edit does not send a redundant `SetText` back to the input.
pub fn with_text(root : Element, id : Int32, text : String) -> Element {
  if root.id == id {
    return { ..root, text, }
  }
  if root.children.length() == 0 {
    return root
  }
  { ..root, children: root.children.map(fn(c) { with_text(c, id, text) }), }
}

///|
pub fn describe_tree_error(error : TreeError) -> String {
  match error {
    InvalidId(id) => "id \{id} is not a positive integer"
    DuplicateId(id) => "id \{id} is used twice"
    UnknownKind(id, kind) => "element \{id} has unknown kind \{kind}"
    LeafHasChildren(id) => "element \{id} is not a container but has children"
    TextHasNul(id) => "element \{id} has NUL in its text"
    NegativeSize(id) => "element \{id} has a negative size"
  }
}
