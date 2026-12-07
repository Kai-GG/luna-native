///|
/// The sample application every backend runs: a counter with increment and
/// reset buttons, and a text input that is greeted by name. It touches the
/// platform only through `@core`, so the same code runs on GTK 3, AppKit,
/// Win32 and the headless `MemoryHost`.
///
/// Element IDs (events refer to them):
/// 1 root column, 2 count label, 3 increment button, 4 name input,
/// 5 greeting label, 6 button row, 7 reset button.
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
pub struct CounterApp {
  runtime : @core.Runtime
  count : @core.Signal[Int32]
  name : @core.Signal[String]
}

///|
pub fn CounterApp::new() -> CounterApp {
  let runtime = @core.Runtime::new()
  {
    runtime,
    count: @core.Signal::new(runtime, 0),
    name: @core.Signal::new(runtime, ""),
  }
}

///|
/// The greeting shown for a name.
pub fn greeting_for(name : String) -> String {
  if name == "" {
    "Type your name"
  } else {
    "Hello, \{name}!"
  }
}

///|
/// The tree for a given state; `CounterApp::view` is this function applied to
/// the current signal values.
pub fn view_of(count : Int32, name : String) -> @core.Element {
  @core.column(
    1,
    [
      @core.label(id_count, "Count: \{count}"),
      @core.row(
        6,
        [
          @core.button(id_increment, "Increment", style=@core.Style::flex(1)),
          @core.button(id_reset, "Reset", style=@core.Style::flex(1)),
        ],
        style={ ..@core.Style::new(), gap: 8, },
      ),
      @core.input(id_name, name),
      @core.label(id_greeting, greeting_for(name)),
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
  view_of(self.count.get(), self.name.get())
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
    TextChanged(id, text) => if id == id_name { self.name.set(text) }
    _ => ()
  }
}
