///|
struct MemoryNode {
  id : Int32
  parent : Int32
  kind : String
  mut text : String
  children : Array[Int32]
  mut checked : Bool
  mut enabled : Bool
  mut sel_start : Int32
  mut sel_end : Int32
  mut scroll_x : Int32
  mut scroll_y : Int32
}

///|
enum Step {
  Deliver(Event)
  Resize(Int32, Int32)
  Rescale(Int32)
  Toggle(Int32)
  Key(String, Int32)
  UserSelect(Int32, Int32, Int32)
  UserFocus(Int32)
  UserScroll(Int32, Int32, Int32)
  Compose(Int32, String)
  Type(Int32, String)
}

///|
/// A headless in-memory host. It is the reference implementation of the
/// protocol v1 contract: it enforces the same rules as the native hosts
/// (positive unique IDs, known kinds, parent-first creation, container-only
/// parents, no NUL text, recursive removal) and records everything it is
/// given, so the same application can be tested on any machine and target,
/// including JavaScript.
///
/// Events are scripted with `push_event` and `push_resize`; when the script
/// runs out, `next_event` reports `Closed`.
pub struct MemoryHost {
  nodes : @hashmap.HashMap[Int32, MemoryNode]
  script : Array[Step]
  /// Every batch passed to `apply`, including a rejected one.
  batches : Array[Array[Patch]]
  /// Every frame list passed to `place`.
  placements : Array[Array[Frame]]
  mut width : Int32
  mut height : Int32
  mut closed : Bool
  mut reject_batch : Int32
  mut reject_placement : Int32
  mut version : Int32
  mut root : Int32
  mut scale : Int32
  mut focused : Int32
  /// How many times `measure` was called (to test measurement caching).
  mut measure_calls : Int32
}

///|
pub fn MemoryHost::new(
  width~ : Int32 = 360,
  height~ : Int32 = 240,
) -> MemoryHost {
  {
    nodes: @hashmap.HashMap([]),
    script: [],
    batches: [],
    placements: [],
    width,
    height,
    closed: false,
    reject_batch: 0,
    reject_placement: 0,
    version: protocol_version,
    root: 0,
    scale: 100,
    focused: 0,
    measure_calls: 0,
  }
}

///|
/// Queue an event for `next_event`.
pub fn MemoryHost::push_event(self : MemoryHost, event : Event) -> Unit {
  self.script.push(Deliver(event))
}

///|
/// Queue a `Resized` event; the viewport changes when it is delivered.
pub fn MemoryHost::push_resize(
  self : MemoryHost,
  width : Int32,
  height : Int32,
) -> Unit {
  self.script.push(Resize(width, height))
}

///|
/// Simulate the user clicking a checkbox or toggle: its state flips without a
/// patch and `Toggled` is delivered.
pub fn MemoryHost::toggle(self : MemoryHost, id : Int32) -> Unit {
  self.script.push(Toggle(id))
}

///|
/// Simulate a key press the host would report (see `Event::KeyPressed`).
pub fn MemoryHost::press_key(
  self : MemoryHost,
  key : String,
  mods : Int32,
) -> Unit {
  self.script.push(Key(key, mods))
}

///|
/// Simulate the user moving the caret or selection of an input.
pub fn MemoryHost::user_select(
  self : MemoryHost,
  id : Int32,
  start : Int32,
  end : Int32,
) -> Unit {
  self.script.push(UserSelect(id, start, end))
}

///|
/// Simulate the user clicking into a control.
pub fn MemoryHost::user_focus(self : MemoryHost, id : Int32) -> Unit {
  self.script.push(UserFocus(id))
}

///|
/// Simulate the user scrolling a `scroll` container.
pub fn MemoryHost::user_scroll(
  self : MemoryHost,
  id : Int32,
  x : Int32,
  y : Int32,
) -> Unit {
  self.script.push(UserScroll(id, x, y))
}

///|
/// Simulate an input method composing `preedit` in an input.
pub fn MemoryHost::compose(
  self : MemoryHost,
  id : Int32,
  preedit : String,
) -> Unit {
  self.script.push(Compose(id, preedit))
}

///|
pub fn MemoryHost::checked_of(self : MemoryHost, id : Int32) -> Bool? {
  self.nodes.get(id).map(fn(n) { n.checked })
}

///|
pub fn MemoryHost::enabled_of(self : MemoryHost, id : Int32) -> Bool? {
  self.nodes.get(id).map(fn(n) { n.enabled })
}

///|
/// The element that holds keyboard focus (0 = none).
pub fn MemoryHost::focused_id(self : MemoryHost) -> Int32 {
  self.focused
}

///|
pub fn MemoryHost::selection_of(
  self : MemoryHost,
  id : Int32,
) -> (Int32, Int32)? {
  self.nodes.get(id).map(fn(n) { (n.sel_start, n.sel_end) })
}

///|
pub fn MemoryHost::scroll_of(self : MemoryHost, id : Int32) -> (Int32, Int32)? {
  self.nodes.get(id).map(fn(n) { (n.scroll_x, n.scroll_y) })
}

///|
/// Queue a display-scale change (in percent); it takes effect, and `Resized`
/// is delivered, when the script reaches this step.
pub fn MemoryHost::push_scale(self : MemoryHost, percent : Int32) -> Unit {
  self.script.push(Rescale(percent))
}

///|
/// Make the n-th (1-based) `apply` call fail; 0 disables.
pub fn MemoryHost::reject_batch_at(self : MemoryHost, n : Int32) -> Unit {
  self.reject_batch = n
}

///|
/// Make the n-th (1-based) `place` call fail; 0 disables.
pub fn MemoryHost::reject_placement_at(self : MemoryHost, n : Int32) -> Unit {
  self.reject_placement = n
}

///|
/// Pretend to implement another protocol version.
pub fn MemoryHost::set_protocol_version(
  self : MemoryHost,
  version : Int32,
) -> Unit {
  self.version = version
}

///|
pub fn MemoryHost::is_closed(self : MemoryHost) -> Bool {
  self.closed
}

///|
pub fn MemoryHost::node_count(self : MemoryHost) -> Int32 {
  self.nodes.length()
}

///|
/// The text currently shown by a node, if it is mounted.
pub fn MemoryHost::text_of(self : MemoryHost, id : Int32) -> String? {
  self.nodes.get(id).map(fn(n) { n.text })
}

///|
/// The most recent frame passed to `place` for one node (placements are
/// incremental, so earlier calls are searched too).
pub fn MemoryHost::frame_of(self : MemoryHost, id : Int32) -> Frame? {
  for i = self.placements.length() - 1; i >= 0; i = i - 1 {
    let batch = self.placements[i]
    match batch.search_by(fn(f) { f.id == id }) {
      Some(at) => return Some(batch[at])
      None => ()
    }
  }
  None
}

///|
/// Simulate the user editing an input once the script reaches this step: the
/// node's text changes without a patch (as a native control's does) and
/// `TextChanged` is delivered.
pub fn MemoryHost::type_text(
  self : MemoryHost,
  id : Int32,
  text : String,
) -> Unit {
  self.script.push(Type(id, text))
}

///|
/// The mounted tree as indented text, one `kind#id "text"` line per node.
pub fn MemoryHost::dump(self : MemoryHost) -> String {
  let out = StringBuilder()
  if self.root != 0 {
    self.dump_node(self.root, 0, out)
  }
  out.to_string()
}

///|
fn MemoryHost::dump_node(
  self : MemoryHost,
  id : Int32,
  depth : Int32,
  out : StringBuilder,
) -> Unit {
  match self.nodes.get(id) {
    None => ()
    Some(n) => {
      out.write_string(String::make(depth * 2, ' '))
      out.write_string("\{n.kind}#\{n.id}")
      if n.text != "" {
        out.write_string(" \"\{n.text}\"")
      }
      if n.checked {
        out.write_string(" [x]")
      }
      if !n.enabled {
        out.write_string(" (disabled)")
      }
      out.write_char('\n')
      for c in n.children {
        self.dump_node(c, depth + 1, out)
      }
    }
  }
}

///|
fn MemoryHost::remove_subtree(self : MemoryHost, id : Int32) -> Unit {
  match self.nodes.get(id) {
    None => ()
    Some(n) => {
      for c in n.children {
        self.remove_subtree(c)
      }
      self.nodes.remove(id)
    }
  }
}

///|
fn MemoryHost::apply_one(self : MemoryHost, patch : Patch) -> Bool {
  match patch {
    Create(id, parent, index, kind, text) => {
      if id <= 0 ||
        index < 0 ||
        self.nodes.contains(id) ||
        !is_known_kind(kind) ||
        text.contains("\u{0}") {
        return false
      }
      if parent == 0 {
        if self.root != 0 {
          return false
        }
        self.root = id
      } else {
        match self.nodes.get(parent) {
          Some(p) if is_container(p.kind) => {
            let at = if index < p.children.length() {
              index
            } else {
              p.children.length()
            }
            p.children.insert(at, id)
          }
          _ => return false
        }
      }
      self.nodes[id] = {
        id,
        parent,
        kind,
        text,
        children: [],
        checked: false,
        enabled: true,
        sel_start: 0,
        sel_end: 0,
        scroll_x: 0,
        scroll_y: 0,
      }
      true
    }
    SetText(id, text) =>
      match self.nodes.get(id) {
        Some(n) if !is_container(n.kind) && !text.contains("\u{0}") => {
          n.text = text
          true
        }
        _ => false
      }
    SetChecked(id, checked) =>
      match self.nodes.get(id) {
        Some(n) if n.kind == kind_checkbox || n.kind == kind_toggle => {
          n.checked = checked
          true
        }
        _ => false
      }
    SetEnabled(id, enabled) =>
      match self.nodes.get(id) {
        Some(n) if !is_container(n.kind) => {
          n.enabled = enabled
          if !enabled && self.focused == id {
            self.focused = 0
          }
          true
        }
        _ => false
      }
    Focus(id) =>
      match self.nodes.get(id) {
        Some(n) if is_focusable(n.kind) => {
          if n.enabled && self.focused != id {
            let old = self.focused
            self.focused = id
            // Like a native host, report the change before later user input.
            self.script.insert(0, Deliver(FocusChanged(id, true)))
            if old != 0 {
              self.script.insert(0, Deliver(FocusChanged(old, false)))
            }
          }
          true
        }
        _ => false
      }
    SetSelection(id, start, end) =>
      match self.nodes.get(id) {
        Some(n) if n.kind == kind_input || n.kind == kind_textarea => {
          let len = n.text.length()
          let clamp_to = fn(v : Int32) {
            if v < 0 {
              0
            } else if v > len {
              len
            } else {
              v
            }
          }
          n.sel_start = clamp_to(start)
          n.sel_end = clamp_to(end)
          self.script.insert(
            0,
            Deliver(SelectionChanged(id, n.sel_start, n.sel_end)),
          )
          true
        }
        _ => false
      }
    ScrollTo(id, x, y) =>
      match self.nodes.get(id) {
        Some(n) if n.kind == kind_scroll => {
          n.scroll_x = if x < 0 { 0 } else { x }
          n.scroll_y = if y < 0 { 0 } else { y }
          self.script.insert(0, Deliver(Scrolled(id, n.scroll_x, n.scroll_y)))
          true
        }
        _ => false
      }
    Remove(id) =>
      match self.nodes.get(id) {
        None => false
        Some(n) => {
          if n.parent == 0 {
            self.root = 0
          } else {
            match self.nodes.get(n.parent) {
              Some(p) =>
                match p.children.search(id) {
                  Some(i) => ignore(p.children.remove(i))
                  None => ()
                }
              None => ()
            }
          }
          self.remove_subtree(id)
          true
        }
      }
  }
}

///|
pub impl Host for MemoryHost with fn apply(self, patches) {
  self.batches.push(patches)
  if self.batches.length() == self.reject_batch {
    return false
  }
  for p in patches {
    if !self.apply_one(p) {
      return false
    }
  }
  true
}

///|
pub impl Host for MemoryHost with fn next_event(self) {
  if self.script.length() == 0 {
    return Closed
  }
  match self.script.remove(0) {
    Deliver(event) => event
    Resize(w, h) => {
      self.width = w
      self.height = h
      Resized
    }
    Rescale(percent) => {
      self.scale = percent
      Resized
    }
    Type(id, text) => {
      match self.nodes.get(id) {
        Some(n) => n.text = text
        None => ()
      }
      TextChanged(id, text)
    }
    Toggle(id) => {
      let mut now = false
      match self.nodes.get(id) {
        Some(n) => {
          n.checked = !n.checked
          now = n.checked
        }
        None => ()
      }
      Toggled(id, now)
    }
    Key(key, mods) => KeyPressed(key, mods)
    UserSelect(id, start, end) => {
      match self.nodes.get(id) {
        Some(n) => {
          n.sel_start = start
          n.sel_end = end
        }
        None => ()
      }
      SelectionChanged(id, start, end)
    }
    UserFocus(id) => {
      let old = self.focused
      self.focused = id
      if old != 0 && old != id {
        self.script.insert(0, Deliver(FocusChanged(id, true)))
        FocusChanged(old, false)
      } else {
        FocusChanged(id, true)
      }
    }
    UserScroll(id, x, y) => {
      match self.nodes.get(id) {
        Some(n) => {
          n.scroll_x = x
          n.scroll_y = y
        }
        None => ()
      }
      Scrolled(id, x, y)
    }
    Compose(id, preedit) => Composition(id, preedit)
  }
}

///|
pub impl Host for MemoryHost with fn viewport(self) {
  (self.width, self.height)
}

///|
pub impl Host for MemoryHost with fn place(self, frames) {
  self.placements.push(frames)
  if self.placements.length() == self.reject_placement {
    return false
  }
  for f in frames {
    if !self.nodes.contains(f.id) ||
      f.width < 0 ||
      f.height < 0 ||
      f.content_width < f.width ||
      f.content_height < f.height {
      return false
    }
  }
  true
}

///|
pub impl Host for MemoryHost with fn close(self) {
  self.closed = true
}

///|
pub impl Host for MemoryHost with fn protocol_version(self) {
  self.version
}

///|
pub impl Host for MemoryHost with fn scale_percent(self) {
  self.scale
}

///|
pub impl Host for MemoryHost with fn measure(self, kind, text, max_width) {
  self.measure_calls = self.measure_calls + 1
  estimate_metrics(kind, text, max_width)
}
