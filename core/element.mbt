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
/// A labelled check box; the host reports `Toggled(id, checked)`.
pub let kind_checkbox : String = "checkbox"

///|
/// A push-style toggle button that stays pressed while on (a native toggle
/// button, not a sliding switch: Win32 has none); reports `Toggled`.
pub let kind_toggle : String = "toggle"

///|
/// A multi-line text input; reports `TextChanged(id, text)` with `\n` line
/// breaks on every platform.
pub let kind_textarea : String = "textarea"

///|
/// A node of the application's element tree. The `id` is chosen by the
/// application, is a positive integer and is unique in the whole tree; it is
/// how a host names a node in events and patches. `style` only matters to
/// `core.layout`; hosts never receive it. `checked` is the state of a
/// `checkbox` or `toggle`; a disabled (`enabled == false`) control ignores
/// the user and is skipped by focus traversal.
#derive(Eq, Debug)
pub(all) struct Element {
  id : Int32
  kind : String
  text : String
  children : Array[Element]
  style : Style
  checked : Bool
  enabled : Bool
  cursor : String
  /// Widget-specific state (image, select, progress, slider, context menu).
  ext : Ext
}

///|
/// A vertical container.
pub fn column(
  id : Int32,
  children : Array[Element],
  style~ : Style = Style::new(),
  cursor~ : String = "",
  menu~ : Array[MenuItem] = [],
  interactive~ : Int32 = 0,
  hover_style~ : VisualStyle? = None,
  pressed_style~ : VisualStyle? = None,
  focusable~ : Bool = false,
  focus_style~ : VisualStyle? = None,
) -> Element {
  {
    id,
    kind: kind_column,
    text: "",
    children,
    style,
    checked: false,
    enabled: true,
    cursor,
    ext: ext_of_pointer(
      menu, interactive, hover_style, pressed_style, focusable, focus_style,
    ),
  }
}

///|
/// A horizontal container.
pub fn row(
  id : Int32,
  children : Array[Element],
  style~ : Style = Style::new(),
  cursor~ : String = "",
  menu~ : Array[MenuItem] = [],
  interactive~ : Int32 = 0,
  hover_style~ : VisualStyle? = None,
  pressed_style~ : VisualStyle? = None,
  focusable~ : Bool = false,
  focus_style~ : VisualStyle? = None,
) -> Element {
  {
    id,
    kind: kind_row,
    text: "",
    children,
    style,
    checked: false,
    enabled: true,
    cursor,
    ext: ext_of_pointer(
      menu, interactive, hover_style, pressed_style, focusable, focus_style,
    ),
  }
}

///|
/// A column that scrolls vertically when its children do not fit: they keep
/// their content size and the host provides the scrolling.
pub fn scroll(
  id : Int32,
  children : Array[Element],
  style~ : Style = Style::new(),
  cursor~ : String = "",
  menu~ : Array[MenuItem] = [],
  interactive~ : Int32 = 0,
  hover_style~ : VisualStyle? = None,
  pressed_style~ : VisualStyle? = None,
  focusable~ : Bool = false,
  focus_style~ : VisualStyle? = None,
) -> Element {
  {
    id,
    kind: kind_scroll,
    text: "",
    children,
    style,
    checked: false,
    enabled: true,
    cursor,
    ext: ext_of_pointer(
      menu, interactive, hover_style, pressed_style, focusable, focus_style,
    ),
  }
}

///|
/// A CSS Grid container (`display: Grid` unless `style.display` is overridden).
/// Emits `kind_column` to the host so protocol v4 backends need no grid widget.
pub fn grid(
  id : Int32,
  children : Array[Element],
  style~ : Style = Style::new(),
  cursor~ : String = "",
  menu~ : Array[MenuItem] = [],
  interactive~ : Int32 = 0,
  hover_style~ : VisualStyle? = None,
  pressed_style~ : VisualStyle? = None,
  focusable~ : Bool = false,
  focus_style~ : VisualStyle? = None,
) -> Element {
  let effective_style = if style.display == Flex {
    { ..style, display: Grid, }
  } else {
    style
  }
  {
    id,
    kind: kind_column,
    text: "",
    children,
    style: effective_style,
    checked: false,
    enabled: true,
    cursor,
    ext: ext_of_pointer(
      menu, interactive, hover_style, pressed_style, focusable, focus_style,
    ),
  }
}

///|
/// A CSS Block container (`display: Block` unless `style.display` is
/// overridden). Emits `kind_column` to the host.
pub fn block(
  id : Int32,
  children : Array[Element],
  style~ : Style = Style::new(),
  cursor~ : String = "",
  menu~ : Array[MenuItem] = [],
  interactive~ : Int32 = 0,
  hover_style~ : VisualStyle? = None,
  pressed_style~ : VisualStyle? = None,
  focusable~ : Bool = false,
  focus_style~ : VisualStyle? = None,
) -> Element {
  let effective_style = if style.display == Flex {
    { ..style, display: Block, }
  } else {
    style
  }
  {
    id,
    kind: kind_column,
    text: "",
    children,
    style: effective_style,
    checked: false,
    enabled: true,
    cursor,
    ext: ext_of_pointer(
      menu, interactive, hover_style, pressed_style, focusable, focus_style,
    ),
  }
}

///|
/// Static text.
pub fn label(
  id : Int32,
  text : String,
  style~ : Style = Style::new(),
  enabled~ : Bool = true,
  cursor~ : String = "",
  menu~ : Array[MenuItem] = [],
  interactive~ : Int32 = 0,
  hover_style~ : VisualStyle? = None,
  pressed_style~ : VisualStyle? = None,
  focusable~ : Bool = false,
  focus_style~ : VisualStyle? = None,
) -> Element {
  {
    id,
    kind: kind_label,
    text,
    children: [],
    style,
    checked: false,
    enabled,
    cursor,
    ext: ext_of_pointer(
      menu, interactive, hover_style, pressed_style, focusable, focus_style,
    ),
  }
}

///|
/// A push button; the host reports `Pressed(id)`.
pub fn button(
  id : Int32,
  text : String,
  style~ : Style = Style::new(),
  enabled~ : Bool = true,
  cursor~ : String = "",
  menu~ : Array[MenuItem] = [],
) -> Element {
  {
    id,
    kind: kind_button,
    text,
    children: [],
    style,
    checked: false,
    enabled,
    cursor,
    ext: ext_of_menu(menu),
  }
}

///|
/// A single-line text input; the host reports `TextChanged(id, text)`.
pub fn input(
  id : Int32,
  text : String,
  style~ : Style = Style::new(),
  enabled~ : Bool = true,
  cursor~ : String = "",
  menu~ : Array[MenuItem] = [],
  placeholder~ : String = "",
  password~ : Bool = false,
) -> Element {
  {
    id,
    kind: kind_input,
    text,
    children: [],
    style,
    checked: false,
    enabled,
    cursor,
    ext: ext_of_input(menu, placeholder, password),
  }
}

///|
/// A multi-line text input.
pub fn textarea(
  id : Int32,
  text : String,
  style~ : Style = Style::new(),
  enabled~ : Bool = true,
  cursor~ : String = "",
  menu~ : Array[MenuItem] = [],
) -> Element {
  {
    id,
    kind: kind_textarea,
    text,
    children: [],
    style,
    checked: false,
    enabled,
    cursor,
    ext: ext_of_menu(menu),
  }
}

///|
/// A check box with a label.
pub fn checkbox(
  id : Int32,
  text : String,
  checked~ : Bool = false,
  style~ : Style = Style::new(),
  enabled~ : Bool = true,
  cursor~ : String = "",
  menu~ : Array[MenuItem] = [],
) -> Element {
  {
    id,
    kind: kind_checkbox,
    text,
    children: [],
    style,
    checked,
    enabled,
    cursor,
    ext: ext_of_menu(menu),
  }
}

///|
/// A toggle button (pressed while `checked`).
pub fn toggle(
  id : Int32,
  text : String,
  checked~ : Bool = false,
  style~ : Style = Style::new(),
  enabled~ : Bool = true,
  cursor~ : String = "",
  menu~ : Array[MenuItem] = [],
) -> Element {
  {
    id,
    kind: kind_toggle,
    text,
    children: [],
    style,
    checked,
    enabled,
    cursor,
    ext: ext_of_menu(menu),
  }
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
  UnknownCursor(Int32, String)
  InvalidWindow(Int32, String)
  DuplicateWindow(Int32)
  InvalidIcon(Int32)
  InvalidMenu(Int32, String)
  /// A widget's own state is invalid (image data, options, range, context menu).
  InvalidWidget(Int32, String)
  /// A keyboard shortcut of window `win` is invalid.
  InvalidShortcut(Int32, String)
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
  kind == kind_input ||
  kind == kind_checkbox ||
  kind == kind_toggle ||
  kind == kind_textarea ||
  kind == kind_image ||
  kind == kind_select ||
  kind == kind_progress ||
  kind == kind_slider
}

///|
/// Kinds that can hold keyboard focus (and take part in Tab traversal).
fn is_focusable(kind : String) -> Bool {
  kind == kind_button ||
  kind == kind_input ||
  kind == kind_checkbox ||
  kind == kind_toggle ||
  kind == kind_textarea ||
  kind == kind_select ||
  kind == kind_slider
}

///|
fn neg_dim(d : Dimension) -> Bool {
  match d {
    Length(v) | Percent(v) | FitContentPx(v) | FitContentPercent(v) => v < 0.0
    Auto | Content | MinContent | MaxContent | FitContentKeyword | Stretch =>
      false
  }
}

///|
fn neg_lp(lp : LengthPercentage) -> Bool {
  match lp {
    Length(v) | Percent(v) => v < 0.0
  }
}

///|
fn neg_lpa(lpa : LengthPercentageAuto) -> Bool {
  match lpa {
    Length(v) | Percent(v) => v < 0.0
    Auto => false
  }
}

///|
fn neg_rect_lp(r : Rect[LengthPercentage]) -> Bool {
  neg_lp(r.top) || neg_lp(r.right) || neg_lp(r.bottom) || neg_lp(r.left)
}

///|
fn has_negative(s : Style) -> Bool {
  if physical_equal(s, default_style) || physical_equal(s, flex_one_style) {
    return false
  }
  neg_dim(s.width) ||
  neg_dim(s.height) ||
  neg_lpa(s.min_width) ||
  neg_lpa(s.min_height) ||
  neg_lpa(s.max_width) ||
  neg_lpa(s.max_height) ||
  neg_dim(s.flex_basis) ||
  s.flex_grow < 0.0 ||
  s.flex_shrink < 0.0 ||
  s.scrollbar_width < 0.0 ||
  neg_lp(s.gap.width) ||
  neg_lp(s.gap.height) ||
  neg_rect_lp(s.padding) ||
  neg_rect_lp(s.border) ||
  (match s.aspect_ratio {
    Some(r) => r <= 0.0
    None => false
  })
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
  if !is_known_cursor(node.cursor) {
    return Err(UnknownCursor(node.id, node.cursor))
  }
  if node.text.contains("\u{0}") {
    return Err(TextHasNul(node.id))
  }
  if node.children.length() > 0 && !is_container(node.kind) {
    return Err(LeafHasChildren(node.id))
  }
  if !physical_equal(node.ext, default_ext) {
    match validate_ext(node) {
      Some(e) => return Err(e)
      None => ()
    }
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
/// A copy of the tree in which element `id` has the given checked state; the
/// runner records a user toggle this way, like `with_text` for edits.
pub fn with_checked(root : Element, id : Int32, checked : Bool) -> Element {
  if root.id == id {
    return { ..root, checked, }
  }
  if root.children.length() == 0 {
    return root
  }
  {
    ..root,
    children: root.children.map(fn(c) { with_checked(c, id, checked) }),
  }
}

///|
/// The focusable element after (or, `backwards`, before) `current` in tree
/// order, wrapping around; 0 if nothing can take focus. A `current` that is
/// not focusable or not in the tree starts at the first (last) element.
pub fn next_focus(root : Element, current : Int32, backwards : Bool) -> Int32 {
  let order : Array[Int32] = []
  collect_focusable(root, order)
  let n = order.length()
  if n == 0 {
    return 0
  }
  match order.search(current) {
    Some(i) =>
      if backwards {
        order[(i + n - 1) % n]
      } else {
        order[(i + 1) % n]
      }
    None => if backwards { order[n - 1] } else { order[0] }
  }
}

///|
fn collect_focusable(node : Element, out : Array[Int32]) -> Unit {
  // A `display: none` node and everything under it is not laid out, so Tab
  // must not land in it.
  if node.style.display == None {
    return
  }
  if is_tab_stop(node) {
    out.push(node.id)
  }
  for c in node.children {
    collect_focusable(c, out)
  }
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
    UnknownCursor(id, cursor) => "element \{id} has unknown cursor \{cursor}"
    InvalidWindow(id, reason) => "window \{id} is invalid: \{reason}"
    DuplicateWindow(id) => "window \{id} is declared twice"
    InvalidIcon(id) => "window \{id} has an invalid RGBA icon"
    InvalidMenu(id, reason) => "window \{id} has an invalid menu: \{reason}"
    InvalidWidget(id, reason) => "element \{id} is invalid: \{reason}"
    InvalidShortcut(id, reason) =>
      "window \{id} has an invalid shortcut: \{reason}"
  }
}
