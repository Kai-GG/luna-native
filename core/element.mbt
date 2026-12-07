///|
/// The element kinds protocol v1 knows. Hosts reject anything else.
pub let kind_column : String = "column"

///|
pub let kind_row : String = "row"

///|
/// A column whose children keep their content size; the host scrolls it.
pub let kind_scroll : String = "scroll"

///|
pub let kind_label : String = "label"

///|
pub let kind_button : String = "button"

///|
pub let kind_input : String = "input"

///|
/// A node of the application's element tree. The `id` is chosen by the
/// application, is a positive integer and is unique in the whole tree; it is
/// how a host names a node in events and patches. `style` only matters to
/// `core.layout`; hosts never receive it.
#derive(Eq, Debug)
pub(all) struct Element {
  id : Int32
  kind : String
  text : String
  children : Array[Element]
  style : Style
}

///|
/// A vertical container.
pub fn column(
  id : Int32,
  children : Array[Element],
  style~ : Style = Style::new(),
) -> Element {
  { id, kind: kind_column, text: "", children, style, }
}

///|
/// A horizontal container.
pub fn row(
  id : Int32,
  children : Array[Element],
  style~ : Style = Style::new(),
) -> Element {
  { id, kind: kind_row, text: "", children, style, }
}

///|
/// A column that scrolls vertically when its children do not fit: they keep
/// their content size and the host provides the scrolling.
pub fn scroll(
  id : Int32,
  children : Array[Element],
  style~ : Style = Style::new(),
) -> Element {
  { id, kind: kind_scroll, text: "", children, style, }
}

///|
/// Static text.
pub fn label(
  id : Int32,
  text : String,
  style~ : Style = Style::new(),
) -> Element {
  { id, kind: kind_label, text, children: [], style, }
}

///|
/// A push button; the host reports `Pressed(id)`.
pub fn button(
  id : Int32,
  text : String,
  style~ : Style = Style::new(),
) -> Element {
  { id, kind: kind_button, text, children: [], style, }
}

///|
/// A single-line text input; the host reports `TextChanged(id, text)`.
pub fn input(
  id : Int32,
  text : String,
  style~ : Style = Style::new(),
) -> Element {
  { id, kind: kind_input, text, children: [], style, }
}

///|
#derive(Eq, Debug)
pub(all) enum TreeError {
  InvalidId(Int32)
  DuplicateId(Int32)
  UnknownKind(Int32, String)
  LeafHasChildren(Int32)
  TextHasNul(Int32)
  NegativeStyle(Int32)
}

///|
fn is_container(kind : String) -> Bool {
  kind == kind_column || kind == kind_row || kind == kind_scroll
}

///|
fn is_known_kind(kind : String) -> Bool {
  is_container(kind) ||
  kind == kind_label ||
  kind == kind_button ||
  kind == kind_input
}

///|
fn has_negative(s : Style) -> Bool {
  s.width < 0 ||
  s.height < 0 ||
  s.min_width < 0 ||
  s.min_height < 0 ||
  s.max_width < 0 ||
  s.max_height < 0 ||
  s.grow < 0 ||
  s.shrink < 0 ||
  s.gap < 0 ||
  s.padding.top < 0 ||
  s.padding.right < 0 ||
  s.padding.bottom < 0 ||
  s.padding.left < 0
}

///|
/// Check the invariants the protocol relies on: IDs are positive and unique,
/// kinds are known, only containers have children, text has no NUL character
/// (hosts pass text to C APIs) and sizes, padding and gaps are not negative.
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
  if has_negative(node.style) {
    return Err(NegativeStyle(node.id))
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
    NegativeStyle(id) => "element \{id} has a negative size, padding or gap"
  }
}
