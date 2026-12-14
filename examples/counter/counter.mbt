///|
/// The sample application every backend runs: a counter with increment and
/// reset buttons, a text input that is greeted by name, a scrolling settings
/// area (checkbox, toggle, multi-line notes, desktop integration controls), a
/// native menu bar, a window icon, theme reporting, clipboard, dialogs, an
/// interceptable close guard, and a secondary Inspector window. It touches the
/// platform only through `@core`, so the same code runs on GTK 3, AppKit,
/// Win32 and the headless `MemoryHost`.
///
/// Element IDs (events refer to them):
/// Window 0 ("Luna Native"):
///   1 root column, 2 count label, 3 increment button, 4 name input,
///   5 greeting label, 6 button row, 7 reset button, 8 scroll area,
///   9 "Shout" checkbox, 10 "Lock counter" toggle, 11 notes textarea,
///   12 notes length label, 13 hint label, 14 "Confirm close" checkbox,
///   15 desktop status label, 16 desktop action grid (3-column CSS Grid),
///   17 Inspector button, 18 Clipboard button, 19 Alert button.
/// Window 1 ("Luna Inspector"):
///   20 root column, 21 inspector label, 22 increment button, 23 rename button.
/// Menu items:
///   101 Reset Counter, 102 Copy & Read Clipboard, 103 Toggle Inspector,
///   104 Show Alert, 105 Save Notes..., 106 Open File..., 107 Rename Window,
///   108 Quit.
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
pub let id_guard_close : Int32 = 14

///|
pub let id_status : Int32 = 15

///|
pub let id_inspector : Int32 = 17

///|
pub let id_clipboard : Int32 = 18

///|
pub let id_alert : Int32 = 19

///|
pub let id_sub_info : Int32 = 21

///|
pub let id_sub_increment : Int32 = 22

///|
pub let id_sub_rename : Int32 = 23

///|
pub let id_menu_reset : Int32 = 101

///|
pub let id_menu_clipboard : Int32 = 102

///|
pub let id_menu_inspector : Int32 = 103

///|
pub let id_menu_alert : Int32 = 104

///|
pub let id_menu_save : Int32 = 105

///|
pub let id_menu_open : Int32 = 106

///|
pub let id_menu_rename : Int32 = 107

///|
pub let id_menu_quit : Int32 = 108

///|
pub struct CounterApp {
  runtime : @core.Runtime
  count : @core.Signal[Int32]
  name : @core.Signal[String]
  shout : @core.Signal[Bool]
  lock : @core.Signal[Bool]
  notes : @core.Signal[String]
  title : @core.Signal[String]
  guard_close : @core.Signal[Bool]
  status : @core.Signal[String]
  show_inspector : @core.Signal[Bool]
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
    title: @core.Signal::new(runtime, "Luna Native"),
    guard_close: @core.Signal::new(runtime, false),
    status: @core.Signal::new(runtime, ""),
    show_inspector: @core.Signal::new(runtime, false),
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
fn theme_label(theme : @core.Theme) -> String {
  match theme {
    Light => "light"
    Dark => "dark"
  }
}

///|
/// A 16x16 RGBA crescent icon used by the sample window.
pub fn luna_icon() -> @core.Icon {
  let size : Int32 = 16
  let bytes : Array[Byte] = Array(capacity=size * size * 4)
  for y = 0; y < size; y = y + 1 {
    for x = 0; x < size; x = x + 1 {
      let dx = x - 8
      let dy = y - 8
      let d2 = dx * dx + dy * dy
      let cx = x - 10
      let c2 = cx * cx + dy * dy
      if d2 <= 42 && c2 >= 24 {
        // Warm moon gold
        bytes.push(b'\xF5')
        bytes.push(b'\xC8')
        bytes.push(b'\x4C')
        bytes.push(b'\xFF')
      } else if d2 <= 56 {
        // Deep night indigo
        bytes.push(b'\x26')
        bytes.push(b'\x2E')
        bytes.push(b'\x52')
        bytes.push(b'\xFF')
      } else {
        bytes.push(b'\x00')
        bytes.push(b'\x00')
        bytes.push(b'\x00')
        bytes.push(b'\x00')
      }
    }
  }
  @core.Icon::new(size, size, Bytes::from_array(bytes))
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
  guard_close~ : Bool = false,
  status~ : String = "Theme: light",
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
            cursor=@core.cursor_pointer,
          ),
          @core.button(
            id_reset,
            "Reset",
            style=@core.Style::flex(1),
            cursor=@core.cursor_pointer,
          ),
        ],
        style={ ..@core.Style::new(), gap: @core.gap_all(8.0), },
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
          @core.label(
            13,
            "Ctrl/Cmd+R resets, Esc jumps to the name field, Tab moves focus.",
          ),
          @core.checkbox(id_guard_close, "Confirm close", checked=guard_close),
          @core.label(id_status, status),
          @core.grid(
            16,
            [
              @core.button(
                id_inspector,
                "Inspector",
                cursor=@core.cursor_pointer,
              ),
              @core.button(id_clipboard, "Clipboard"),
              @core.button(id_alert, "Alert"),
            ],
            style={
              ..@core.Style::grid(
                [
                  @core.track_fr(1.0),
                  @core.track_fr(1.0),
                  @core.track_fr(1.0),
                ],
                gap=@core.gap_all(6.0),
              ),
              margin: @core.margin_sides(top=4.0),
            },
          ),
        ],
        style={ ..@core.Style::flex(1), gap: @core.gap_all(8.0), },
      ),
    ],
    style={
      ..@core.Style::new(),
      padding: @core.edges_all(12.0),
      gap: @core.gap_all(8.0),
    },
  )
}

///|
pub impl @core.App for CounterApp with fn runtime(self) {
  self.runtime
}

///|
/// The element skeleton: structure, IDs and the static properties. Everything
/// that changes with state (texts, checked and enabled states) is carried by
/// the bindings declared in `setup`, so this function reads no signal and a
/// state change never evaluates it again, diffs a tree or re-syncs Taffy: the
/// bindings patch exactly the nodes they are bound to.
pub impl @core.App for CounterApp with fn view(_) {
  view_of(0, "")
}

///|
/// Solid-style fine-grained wiring of the model to the mounted nodes.
pub impl @core.App for CounterApp with fn setup(self) {
  let rt = self.runtime
  let greeting = @core.Memo::new(rt, fn() {
    greeting_for(self.name.get(), self.shout.get())
  })
  let status = @core.Memo::new(rt, fn() {
    let st = self.status.get()
    if st == "" {
      "Theme: \{theme_label(rt.theme())}"
    } else {
      st
    }
  })
  rt.bind_text(id_count, fn() { "Count: \{self.count.get()}" })
  rt.bind_text(id_name, fn() { self.name.get() })
  rt.bind_text(id_greeting, fn() { greeting.get() })
  rt.bind_checked(id_shout, fn() { self.shout.get() })
  rt.bind_checked(id_lock, fn() { self.lock.get() })
  rt.bind_enabled(id_increment, fn() { !self.lock.get() })
  rt.bind_text(id_notes, fn() { self.notes.get() })
  rt.bind_text(id_notes_length, fn() {
    "Notes length: \{self.notes.get().length()}"
  })
  rt.bind_checked(id_guard_close, fn() { self.guard_close.get() })
  rt.bind_text(id_status, fn() { status.get() })
  // The Inspector window (when it is open) shows the same count.
  rt.bind_text(id_sub_info, fn() {
    "Inspector count: \{self.count.get()} (\{theme_label(rt.theme())})"
  })
}

///|
pub impl @core.App for CounterApp with fn windows(self) {
  let menus = [
    @core.menu("Actions", [
      @core.menu_item(id_menu_reset, "Reset Counter", shortcut="r"),
      @core.menu_item(id_menu_clipboard, "Copy & Read Clipboard"),
      @core.menu_separator(),
      @core.menu_item(id_menu_inspector, "Toggle Inspector"),
      @core.menu_item(id_menu_alert, "Show Alert"),
      @core.menu_item(id_menu_save, "Save Notes..."),
      @core.menu_item(id_menu_open, "Open File..."),
      @core.menu_item(id_menu_rename, "Rename Window"),
      @core.menu_separator(),
      @core.menu_item(id_menu_quit, "Quit", shortcut="q"),
    ]),
  ]
  let out = [
    @core.Window::new(
      0,
      self.title.get(),
      @core.App::view(self),
      icon=Some(luna_icon()),
      menus=menus,
    ),
  ]
  if self.show_inspector.get() {
    out.push(
      @core.Window::new(
        1,
        "Luna Inspector",
        @core.column(
          20,
          [
            @core.label(
              id_sub_info,
              "Inspector count: 0 (light)",
            ),
            @core.button(
              id_sub_increment,
              "Increment from Inspector",
              cursor=@core.cursor_pointer,
            ),
            @core.button(id_sub_rename, "Rename Main"),
          ],
          style={
            ..@core.Style::new(),
            padding: @core.edges_all(12.0),
            gap: @core.gap_all(8.0),
          },
        ),
        width=280,
        height=180,
      ),
    )
  }
  out
}

///|
fn CounterApp::trigger_clipboard(self : CounterApp) -> Unit {
  self.runtime.set_clipboard(greeting_for(self.name.get(), self.shout.get()))
  self.runtime.read_clipboard(1)
}

///|
pub impl @core.App for CounterApp with fn on_event(self, event) {
  match event {
    Pressed(id) =>
      if id == id_increment || id == id_sub_increment {
        self.count.update(fn(n) { n + 1 })
      } else if id == id_reset {
        self.count.set(0)
      } else if id == id_inspector {
        self.show_inspector.update(fn(v) { !v })
      } else if id == id_clipboard {
        self.trigger_clipboard()
      } else if id == id_alert {
        self.runtime.message_dialog(
          2,
          "Luna Alert",
          "Desktop integration is active.",
        )
      } else if id == id_sub_rename {
        self.title.set("Luna Native - Active")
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
      } else if id == id_guard_close {
        self.guard_close.set(checked)
      }
    KeyPressed("r", mods) =>
      if (mods & @core.mod_primary) != 0 {
        self.count.set(0)
      }
    KeyPressed("Escape", _) => self.runtime.focus(id_name)
    MenuSelected(id) =>
      if id == id_menu_reset {
        self.count.set(0)
      } else if id == id_menu_clipboard {
        self.trigger_clipboard()
      } else if id == id_menu_inspector {
        self.show_inspector.update(fn(v) { !v })
      } else if id == id_menu_alert {
        self.runtime.message_dialog(
          2,
          "Luna Alert",
          "Desktop integration is active.",
        )
      } else if id == id_menu_save {
        self.runtime.save_file_dialog(3, "Save Notes", "notes.txt")
      } else if id == id_menu_open {
        self.runtime.open_file_dialog(4, "Open File")
      } else if id == id_menu_rename {
        self.title.set("Luna Native - Active")
      } else if id == id_menu_quit {
        self.runtime.quit()
      }
    ClipboardRead(1, text) => self.status.set("Clipboard: \{text}")
    DialogResult(tag, ok, value) =>
      if value == "" {
        self.status.set("Dialog \{tag}: ok=\{ok}")
      } else {
        self.status.set("Dialog \{tag}: ok=\{ok} \{value}")
      }
    ThemeChanged(theme) => self.status.set("Theme: \{theme_label(theme)}")
    CloseRequested(0) =>
      if self.guard_close.get() {
        self.runtime.cancel_close()
        self.guard_close.set(false)
        self.status.set("Close cancelled")
      }
    CloseRequested(1) => self.show_inspector.set(false)
    WindowClosed(1) => self.show_inspector.set(false)
    _ => ()
  }
}
