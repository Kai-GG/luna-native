///|
/// A key chord bound to a callback in a scope (`Runtime::on_key`,
/// `Runtime::on_window_key`).
priv struct KeyBinding {
  chord : Shortcut
  f : () -> Unit
  active : Ref[Bool]
}

///|
fn Runtime::add_key_binding(
  self : Runtime,
  table : @hashmap.HashMap[Int32, Array[KeyBinding]],
  scope : Int32,
  chord : String,
  f : () -> Unit,
) -> Bool {
  let (key, mods) = match parse_shortcut(chord) {
    Some(p) => p
    None => return false
  }
  let sc : Shortcut = { id: 1, key, mods, }
  match validate_shortcuts(0, [sc]) {
    Some(_) => return false
    None => ()
  }
  let binding : KeyBinding = { chord: sc, f, active: Ref(true), }
  match table.get(scope) {
    Some(list) => list.push(binding)
    None => table[scope] = [binding]
  }
  self.on_cleanup(fn() {
    binding.active.val = false
    match table.get(scope) {
      Some(list) =>
        match list.search_by(fn(b) { physical_equal(b, binding) }) {
          Some(i) => ignore(list.remove(i))
          None => ()
        }
      None => ()
    }
  })
  true
}

///|
fn find_key_binding(
  table : @hashmap.HashMap[Int32, Array[KeyBinding]],
  scope : Int32,
  key : String,
  mods : Int32,
) -> (() -> Unit)? {
  match table.get(scope) {
    Some(list) => {
      // The most recently registered binding of a chord wins.
      let mut i = list.length() - 1
      while i >= 0 {
        let b = list[i]
        if b.active.val && b.chord.matches(key, mods) {
          return Some(b.f)
        }
        i = i - 1
      }
      None
    }
    None => None
  }
}

///|
/// Run `f` when the chord `chord` (see `parse_shortcut`, e.g. `"Mod+K"`,
/// `"Escape"`, `"ArrowDown"`, `"Shift+ArrowRight"`) is pressed while keyboard
/// focus is on element `scope_id` or inside it (a node-scoped shortcut).
/// Scopes are searched from the focused node outwards: the innermost binding
/// of a chord wins and consumes the key, so the same chord can mean different
/// things in different panes without a global conflict. Returns `false`,
/// and registers nothing, when the chord is not valid. The binding belongs to
/// the current owner.
pub fn Runtime::on_key(
  self : Runtime,
  scope_id : Int32,
  chord : String,
  f : () -> Unit,
) -> Bool {
  self.add_key_binding(self.reactive.key_scopes, scope_id, chord, f)
}

///|
/// Run `f` when `chord` is pressed in window `win_id` and no node-scoped
/// binding took it (a window-scoped shortcut). While a modal is open these
/// are suspended: the modal owns the keyboard. Same chord syntax and
/// ownership as `on_key`; `Window::shortcuts` stay available for the
/// declarative form (`ShortcutActivated`).
pub fn Runtime::on_window_key(
  self : Runtime,
  win_id : Int32,
  chord : String,
  f : () -> Unit,
) -> Bool {
  self.add_key_binding(self.reactive.window_keys, win_id, chord, f)
}

///|
/// Listen to what happens to node `id` without taking its `on_hover` /
/// `on_press` slot: `hover(entered)`, `press(down)` and `focus(gained)`. The
/// node asks the host for the pointer events it needs. The listener belongs
/// to the current owner.
pub fn Runtime::observe_node(
  self : Runtime,
  id : Int32,
  hover? : (Bool) -> Unit,
  press? : (Bool) -> Unit,
  focus? : (Bool) -> Unit,
) -> Unit {
  let h = self.handlers_of(id)
  let o : NodeObserver = { hover, press, focus, active: Ref(true), }
  h.observers.push(o)
  self.sync_handler_bits(id)
  self.on_cleanup(fn() {
    o.active.val = false
    match h.observers.search_by(fn(x) { physical_equal(x, o) }) {
      Some(i) => ignore(h.observers.remove(i))
      None => ()
    }
    self.sync_handler_bits(id)
  })
}

///|
/// Bind whether a container, label or image takes keyboard focus.
pub fn Runtime::bind_focusable(
  self : Runtime,
  id : Int32,
  f : () -> Bool,
) -> Unit {
  ignore(
    Effect::new_render(self, fn() {
      let v = f()
      let ov = self.override_of(id)
      if ov.focusable != Some(v) {
        ov.focusable = Some(v)
        self.touch_ui(id)
      }
    }),
  )
}

///|
/// Bind the look of a container, label or image while it has keyboard focus
/// (`None` = none); merged over the base visual style by the session like the
/// hover look, so focusing changes one `SetVisualStyle` and relayouts nothing.
pub fn Runtime::bind_focus_style(
  self : Runtime,
  id : Int32,
  f : () -> VisualStyle?,
) -> Unit {
  ignore(
    Effect::new_render(self, fn() {
      let v = f().map(fn(v) { v.normalize() })
      let ov = self.override_of(id)
      if ov.focus != Some(v) {
        ov.focus = Some(v)
        self.touch_ui(id)
      }
    }),
  )
}

///|
/// Take keyboard focus away from whatever has it (protocol v10 `Blur`).
pub fn Runtime::blur(self : Runtime) -> Unit {
  self.queue_command(Blur)
}

///|
/// Run `f` once, `delay_ms` milliseconds from now, on the UI thread (protocol
/// v10 `SetTimer`: the host owns the clock and reports `TimerFired`). Returns
/// the timer's tag; `clear_timeout` cancels it. A timer started in a scope is
/// cancelled when the scope is disposed.
pub fn Runtime::set_timeout(
  self : Runtime,
  delay_ms : Int32,
  f : () -> Unit,
) -> Int32 {
  let tag = self.reactive.next_timer
  self.reactive.next_timer = tag + 1
  self.reactive.timers[tag] = f
  self.queue_command(SetTimer(tag, if delay_ms < 0 { 0 } else { delay_ms }))
  self.on_cleanup(fn() { self.reactive.timers.remove(tag) })
  tag
}

///|
/// Cancel a timer started with `set_timeout` (a no-op once it fired).
pub fn Runtime::clear_timeout(self : Runtime, tag : Int32) -> Unit {
  self.reactive.timers.remove(tag)
}

///|
/// Raise window `win_id` and make it the active one (protocol v10).
pub fn Runtime::focus_window(self : Runtime, win_id : Int32) -> Unit {
  self.queue_command(FocusWindow(win_id))
}

///|
/// Close window `win_id` now, as if the user closed it and the app agreed:
/// the host closes it, `WindowClosed(win_id)` reaches the app, and the app
/// must stop listing it in `App::windows`. Closing window `0` quits. To ask
/// the user first, call `cancel_close()` from the handler of `CloseRequested`
/// and `close_window` once they agree.
pub fn Runtime::close_window(self : Runtime, win_id : Int32) -> Unit {
  self.queue_command(CloseWindow(win_id))
}

///|
/// Resize the content area of window `win_id` to `w` x `h` logical pixels.
pub fn Runtime::set_window_size(
  self : Runtime,
  win_id : Int32,
  w : Int32,
  h : Int32,
) -> Unit {
  self.queue_command(SetWindowSize(win_id, w, h))
}

///|
/// Move window `win_id` so its top-left corner is at `(x, y)` in screen pixels.
pub fn Runtime::move_window(
  self : Runtime,
  win_id : Int32,
  x : Int32,
  y : Int32,
) -> Unit {
  self.queue_command(SetWindowPosition(win_id, x, y))
}

///|
/// Centre window `win_id` on the screen.
pub fn Runtime::center_window(self : Runtime, win_id : Int32) -> Unit {
  self.queue_command(CenterWindow(win_id))
}

///|
/// Run `f` with the new geometry whenever window `win_id` moves or resizes
/// (the `WindowGeometry` event), e.g. to save `bounds.encode()`. One handler
/// per window; it belongs to the current owner.
pub fn Runtime::on_window_geometry(
  self : Runtime,
  win_id : Int32,
  f : (WindowBounds) -> Unit,
) -> Unit {
  self.reactive.geometry[win_id] = f
  self.on_cleanup(fn() { self.reactive.geometry.remove(win_id) })
}

///|
/// Whether a node takes keyboard focus on Tab: a focusable control, or a
/// container, label or image that opted in with `focusable`.
fn is_tab_stop(node : Element) -> Bool {
  node.enabled &&
  (
    is_focusable(node.kind) ||
    (node.ext.focusable && is_interactive_kind(node.kind))
  )
}

///|
fn find_node(node : Element, id : Int32) -> Element? {
  if node.id == id {
    return Some(node)
  }
  for c in node.children {
    match find_node(c, id) {
      Some(n) => return Some(n)
      None => ()
    }
  }
  None
}

///|
/// `next_focus` limited to the subtree of element `scope_id` (the focus trap
/// of an open modal): Tab wraps inside it, and a `current` outside it starts
/// at its first (last) node. `0` when the scope is missing or has no
/// focusable node.
pub fn next_focus_within(
  root : Element,
  scope_id : Int32,
  current : Int32,
  backwards : Bool,
) -> Int32 {
  match find_node(root, scope_id) {
    Some(scope) => next_focus(scope, current, backwards)
    None => 0
  }
}

///|
/// The first focusable node (Tab order) of the subtree of `scope_id`, or `0`.
pub fn first_focus_within(root : Element, scope_id : Int32) -> Int32 {
  match find_node(root, scope_id) {
    Some(scope) => next_focus(scope, 0, false)
    None => 0
  }
}
