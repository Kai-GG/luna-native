///|
/// The sample application every backend runs: a counter with increment and
/// reset buttons, a text input that is greeted by name, and a scrolling
/// settings area with a checkbox, a toggle, a multi-line notes field and a
/// keyboard shortcut. It touches the platform only through `@core`, so the same
/// code runs on GTK 3, AppKit, Win32 and the headless `MemoryHost`.
///
/// Element IDs (events refer to them):
/// 1 root column, 2 count label, 3 increment button, 4 name input,
/// 5 greeting label, 6 button row, 7 reset button, 8 scroll area,
/// 9 "Shout" checkbox, 10 "Lock counter" toggle, 11 notes textarea,
/// 12 notes length label, 13 hint label.
/// Ctrl/Cmd+R resets the counter; Escape focuses the name input.
pub let id_count : Int32 = 2

///|
pub let id_increment : Int32 = 3

///|
pub let id_name : Int32 = 4

///|
pub let id_greeting : Int32 = 5

///|
pub let id_reset : Int32 = 7

///|
pub let id_shout : Int32 = 9

///|
pub let id_lock : Int32 = 10

///|
pub let id_notes : Int32 = 11

///|
pub let id_notes_length : Int32 = 12

///|
pub struct CounterApp {
  runtime : @core.Runtime
  count : @core.Signal[Int32]
  name : @core.Signal[String]
  shout : @core.Signal[Bool]
  lock : @core.Signal[Bool]
  notes : @core.Signal[String]
}

///|
pub fn CounterApp::new() -> CounterApp {
  let runtime = @core.Runtime::new()
  {
    runtime,
    count: @core.Signal::new(runtime, 0),
    name: @core.Signal::new(runtime, ""),
    shout: @core.Signal::new(runtime, false),
    lock: @core.Signal::new(runtime, false),
    notes: @core.Signal::new(runtime, ""),
  }
}

///|
/// The greeting shown for a name.
pub fn greeting_for(name : String, shout : Bool) -> String {
  if name == "" {
    "Type your name"
  } else if shout {
    "Hello, \{name}!".to_upper()
  } else {
    "Hello, \{name}!"
  }
}

///|
/// The tree for a given state; `CounterApp::view` is this function applied to
/// the current signal values.
pub fn view_of(
  count : Int32,
  name : String,
  shout~ : Bool = false,
  lock~ : Bool = false,
  notes~ : String = "",
) -> @core.Element {
  @core.column(
    1,
    [
      @core.label(id_count, "Count: \{count}"),
      @core.row(
        6,
        [
          @core.button(
            id_increment,
            "Increment",
            style=@core.Style::flex(1),
            enabled=!lock,
          ),
          @core.button(id_reset, "Reset", style=@core.Style::flex(1)),
        ],
        style={ ..@core.Style::new(), gap: 8, },
      ),
      @core.input(id_name, name),
      @core.label(id_greeting, greeting_for(name, shout)),
      @core.scroll(
        8,
        [
          @core.checkbox(id_shout, "Shout", checked=shout),
          @core.toggle(id_lock, "Lock counter", checked=lock),
          @core.textarea(id_notes, notes),
          @core.label(id_notes_length, "Notes length: \{notes.length()}"),
          @core.label(13, "Ctrl/Cmd+R resets, Esc jumps to the name field, Tab moves focus."),
        ],
        style={ ..@core.Style::flex(1), gap: 8, },
      ),
    ],
    style={ ..@core.Style::new(), padding: @core.Insets::all(12), gap: 8, },
  )
}

///|
pub impl @core.App for CounterApp with fn runtime(self) {
  self.runtime
}

///|
pub impl @core.App for CounterApp with fn view(self) {
  view_of(
    self.count.get(),
    self.name.get(),
    shout=self.shout.get(),
    lock=self.lock.get(),
    notes=self.notes.get(),
  )
}

///|
pub impl @core.App for CounterApp with fn on_event(self, event) {
  match event {
    Pressed(id) =>
      if id == id_increment {
        self.count.update(fn(n) { n + 1 })
      } else if id == id_reset {
        self.count.set(0)
      }
    TextChanged(id, text) =>
      if id == id_name {
        self.name.set(text)
      } else if id == id_notes {
        self.notes.set(text)
      }
    Toggled(id, checked) =>
      if id == id_shout {
        self.shout.set(checked)
      } else if id == id_lock {
        self.lock.set(checked)
      }
    KeyPressed("r", mods) =>
      if (mods & @core.mod_primary) != 0 {
        self.count.set(0)
      }
    KeyPressed("Escape", _) => self.runtime.focus(id_name)
    _ => ()
  }
}
