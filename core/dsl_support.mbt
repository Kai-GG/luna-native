///|
/// Small positional helpers the `luna-tsx` output calls: TSX has no labeled or
/// optional arguments, so the widgets' string/number conventions are bridged
/// here. They are ordinary public functions and can be used from MoonBit too.

///|
/// A whole-number pixel count as the `Double` the layout properties take.
pub fn to_px(n : Int32) -> Double {
  n.to_double()
}

///|
/// The sort direction named `"asc"`, `"desc"` (anything else: no sort).
pub fn sort_dir_of(name : String) -> SortDir {
  match name {
    "asc" => SortAsc
    "desc" => SortDesc
    _ => SortNone
  }
}

///|
/// `"asc"`, `"desc"` or `""` (no sort): the string form of a sort direction.
pub fn sort_dir_name(d : SortDir) -> String {
  match d {
    SortAsc => "asc"
    SortDesc => "desc"
    SortNone => ""
  }
}

///|
/// The alignment named `"start"`, `"center"`, `"end"` or `"nearest"`; an
/// unknown name is `"start"`.
pub fn scroll_align_of(name : String) -> ScrollAlign {
  match name {
    "center" => ScrollCenter
    "end" => ScrollEnd
    "nearest" => ScrollNearest
    _ => ScrollStart
  }
}

///|
/// `scroll_to_index` with the alignment given by name (see `scroll_align_of`).
pub fn Runtime::scroll_to_index_at(
  self : Runtime,
  id : Int32,
  index : Int32,
  align : String,
) -> Unit {
  self.scroll_to_index(id, index, align=scroll_align_of(align))
}

///|
/// Scroll the virtual list `id` to its last row.
pub fn Runtime::scroll_list_to_end(self : Runtime, id : Int32) -> Unit {
  self.scroll_to_index(id, 1073741823, align=ScrollEnd)
}

///|
/// A tree node with children (collapsed at first).
pub fn tree_node(
  id : String,
  label : String,
  children : Array[TreeNode],
) -> TreeNode {
  TreeNode::new(id, label, children~)
}

///|
/// A tree node without children.
pub fn tree_leaf(id : String, label : String) -> TreeNode {
  TreeNode::leaf(id, label)
}

///|
/// A tree node with every option: an `icon` and `badge` (empty for none) and
/// whether it starts `expanded`.
pub fn tree_node_with(
  id : String,
  label : String,
  children : Array[TreeNode],
  icon : String,
  badge : String,
  expanded : Bool,
) -> TreeNode {
  TreeNode::new(id, label, children~, icon~, badge~, expanded~)
}
