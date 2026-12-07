///|
struct Form {
  runtime : Runtime
  agree : Signal[Bool]
  fast : Signal[Bool]
  notes : Signal[String]
  allow : Signal[Bool]
  seen : Array[String]
}

///|
fn Form::new() -> Form {
  let runtime = Runtime::new()
  {
    runtime,
    agree: Signal::new(runtime, false),
    fast: Signal::new(runtime, true),
    notes: Signal::new(runtime, ""),
    allow: Signal::new(runtime, true),
    seen: [],
  }
}

///|
impl App for Form with fn runtime(self) {
  self.runtime
}

///|
impl App for Form with fn view(self) {
  column(1, [
    label(2, "form"),
    checkbox(3, "agree", checked=self.agree.get()),
    toggle(4, "fast", checked=self.fast.get(), enabled=self.allow.get()),
    textarea(5, self.notes.get()),
    input(6, ""),
    button(7, "go", enabled=true),
  ])
}

///|
impl App for Form with fn on_event(self, event) {
  self.seen.push(format_event(event))
  match event {
    Toggled(3, c) => self.agree.set(c)
    Toggled(4, c) => self.fast.set(c)
    TextChanged(5, t) => self.notes.set(t)
    Pressed(7) => self.allow.set(!self.allow.get())
    KeyPressed("s", m) if (m & mod_primary) != 0 => self.runtime.focus(5)
    _ => ()
  }
}

///|
test "checked and enabled are part of the mount and the diff" {
  let tree = column(1, [
    checkbox(2, "a", checked=true),
    toggle(3, "b", enabled=false),
  ])
  assert_eq(initial(tree), [
    Create(1, 0, 0, "column", ""),
    Create(2, 1, 0, "checkbox", "a"),
    SetChecked(2, true),
    Create(3, 1, 1, "toggle", "b"),
    SetEnabled(3, false),
  ])
  let next = column(1, [
    checkbox(2, "a", checked=false),
    toggle(3, "b", enabled=true),
  ])
  assert_eq(update(tree, next), [SetChecked(2, false), SetEnabled(3, true)])
  assert_false(changes_structure(update(tree, next)))
}

///|
test "a user toggle is recorded and not echoed back" {
  let host = MemoryHost::new()
  host.toggle(3)
  host.toggle(4)
  let app = Form::new()
  assert_eq(run(host, app), Ok(()))
  assert_eq(app.agree.get(), true)
  assert_eq(app.fast.get(), false)
  assert_eq(host.checked_of(3), Some(true))
  assert_eq(host.checked_of(4), Some(false))
  // mount (fast starts checked) + nothing: the host flipped its own state and
  // the app agreed, so no SetChecked batch follows.
  assert_eq(host.batches.length(), 1)
  assert_true(app.seen.contains("toggled id=3 checked=true"))
}

///|
test "if the app overrides a toggle, the host is corrected" {
  let host = MemoryHost::new()
  host.toggle(3)
  let app = Form::new()
  // the app refuses: force the signal back after the event
  let refusing = RefusingForm::{ inner: app, }
  assert_eq(run(host, refusing), Ok(()))
  assert_eq(host.checked_of(3), Some(false))
  assert_eq(host.batches[1], [SetChecked(3, false)])
}

///|
struct RefusingForm {
  inner : Form
}

///|
impl App for RefusingForm with fn runtime(self) {
  self.inner.runtime
}

///|
impl App for RefusingForm with fn view(_) {
  column(1, [checkbox(3, "agree", checked=false)])
}

///|
impl App for RefusingForm with fn on_event(self, _event) {
  // Mark dirty without changing anything the view shows.
  self.inner.agree.set(true)
  self.inner.agree.set(false)
  self.inner.runtime.dirty = true
}

///|
test "disabling a control takes effect" {
  let host = MemoryHost::new()
  host.push_event(Pressed(7))
  let app = Form::new()
  assert_eq(run(host, app), Ok(()))
  assert_eq(host.enabled_of(4), Some(false))
  assert_eq(host.batches[1], [SetEnabled(4, false)])
}

///|
test "tab traversal moves focus in tree order and wraps" {
  let host = MemoryHost::new()
  host.press_key("Tab", 0)
  host.press_key("Tab", 0)
  let app = Form::new()
  assert_eq(run(host, app), Ok(()))
  // focusable: 3 checkbox, 4 toggle, 5 textarea, 6 input, 7 button
  assert_eq(host.focused_id(), 4)
  let host = MemoryHost::new()
  host.press_key("Tab", mod_shift)
  assert_eq(run(host, Form::new()), Ok(()))
  assert_eq(host.focused_id(), 7)
  // Shift+Tab then Tab comes back around
  let host = MemoryHost::new()
  host.press_key("Tab", mod_shift)
  host.press_key("Tab", 0)
  assert_eq(run(host, Form::new()), Ok(()))
  assert_eq(host.focused_id(), 3)
}

///|
test "next_focus skips disabled controls and handles an empty tree" {
  let tree = column(1, [
    button(2, "a"),
    button(3, "b", enabled=false),
    input(4, ""),
  ])
  assert_eq(next_focus(tree, 0, false), 2)
  assert_eq(next_focus(tree, 2, false), 4)
  assert_eq(next_focus(tree, 4, false), 2)
  assert_eq(next_focus(tree, 2, true), 4)
  assert_eq(next_focus(tree, 99, true), 4)
  assert_eq(next_focus(column(1, [label(2, "x")]), 0, false), 0)
}

///|
test "runtime commands become patches and host events come back" {
  let host = MemoryHost::new()
  host.press_key("s", mod_primary)
  let app = Form::new()
  assert_eq(run(host, app), Ok(()))
  assert_eq(host.focused_id(), 5)
  assert_eq(host.batches[1], [Focus(5)])
  assert_true(app.seen.contains("focus-changed id=5 gained=true"))
}

///|
test "commands requested during construction run after the first mount" {
  let host = MemoryHost::new()
  let app = Form::new()
  app.runtime.focus(6)
  app.runtime.select(6, 0, 0)
  assert_eq(run(host, app), Ok(()))
  assert_eq(host.focused_id(), 6)
  assert_eq(host.batches.length(), 2)
  assert_eq(host.batches[1], [Focus(6), SetSelection(6, 0, 0)])
}

///|
test "selection is clamped to the text and reported" {
  let host = MemoryHost::new()
  host.type_text(6, "hello")
  host.push_event(Pressed(0))
  let app = Form::new()
  assert_eq(run(host, app), Ok(()))
  assert_eq(host.selection_of(6), Some((0, 0)))
  let host = MemoryHost::new()
  host.type_text(6, "abc")
  host.user_select(6, 1, 3)
  assert_eq(run(host, Form::new()), Ok(()))
  assert_eq(host.selection_of(6), Some((1, 3)))
}

///|
struct ScrollApp {
  rt : Runtime
}

///|
impl App for ScrollApp with fn runtime(self) {
  self.rt
}

///|
impl App for ScrollApp with fn view(_) {
  column(1, [
    scroll(9, [label(10, "x", style=Style::tall(300))], style=Style::flex(1)),
  ])
}

///|
impl App for ScrollApp with fn on_event(self, e) {
  match e {
    KeyPressed("j", _) => self.rt.scroll_to(9, 0, 40)
    _ => ()
  }
}

///|
test "scroll_to and user scrolling use scroll containers only" {
  let host = MemoryHost::new(width=100, height=100)
  host.press_key("j", 0)
  host.user_scroll(9, 0, 80)
  assert_eq(run(host, ScrollApp::{ rt: Runtime::new(), }), Ok(()))
  assert_eq(host.scroll_of(9), Some((0, 80)))
  assert_eq(
    host.frame_of(9),
    Some({
      id: 9,
      x: 0,
      y: 0,
      width: 100,
      height: 100,
      content_width: 100,
      content_height: 300,
    }),
  )
}

///|
test "the memory host rejects commands that make no sense" {
  let h = MemoryHost::new()
  assert_true(
    Host::apply(h, [
      Create(1, 0, 0, "column", ""),
      Create(2, 1, 0, "label", "x"),
      Create(3, 1, 1, "checkbox", "c"),
    ]),
  )
  assert_false(Host::apply(h, [SetChecked(2, true)]))
  assert_false(Host::apply(h, [Focus(2)]))
  assert_false(Host::apply(h, [ScrollTo(1, 0, 0)]))
  assert_false(Host::apply(h, [SetSelection(3, 0, 0)]))
  assert_false(Host::apply(h, [SetEnabled(1, false)]))
  assert_true(Host::apply(h, [SetChecked(3, true), Focus(3)]))
  assert_eq(h.dump(), "column#1\n  label#2 \"x\"\n  checkbox#3 \"c\" [x]\n")
}

///|
test "composition and key events reach the app untouched" {
  let host = MemoryHost::new()
  host.compose(6, "ni")
  host.press_key("Escape", 0)
  let app = Form::new()
  assert_eq(run(host, app), Ok(()))
  assert_true(app.seen.contains("composition id=6 text=\"ni\""))
  assert_true(app.seen.contains("key-pressed key=\"Escape\" mods=0"))
  assert_eq(host.batches.length(), 1)
}

///|
test "new control kinds have measurable preferred sizes" {
  assert_eq(estimate_metrics(kind_checkbox, "abc", 0), (48, 20))
  assert_eq(estimate_metrics(kind_toggle, "abc", 0), (48, 28))
  assert_eq(estimate_metrics(kind_textarea, "", 0), (240, 76))
}
