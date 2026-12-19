///|
/// End-to-end app for protocol v10 on GTK: keyboard focus on containers (Tab
/// order, focus look, arrow keys), a modal with a focus trap, a popover and a
/// tooltip (all overlay layers: no full commit), a keyboard-resizable
/// SplitPane, and a second window with size limits, a start position and an
/// intercepted close. `tests/gtk-wave1a.sh` drives it with real X11 input and
/// reads the trace; the app marks what its handlers saw with `mark: ...`.
extern "C" fn exit_process(code : Int32) -> Unit = "exit"

///|
extern "C" fn c_flush_all(stream : Int64) -> Int32 = "fflush"

///|
fn mark(s : String) -> Unit {
  println("mark: \{s}")
  ignore(c_flush_all(0L))
}

///|
struct App {
  runtime : @core.Runtime
  modal : @core.Signal[Bool]
  popover : @core.Signal[Bool]
  second : @core.Signal[Bool]
  close_attempts : Ref[Int32]
}

///|
let focus_look : @core.VisualStyle = {
  ..@core.VisualStyle::new(),
  background_color: Some(@core.Color::rgb(255, 200, 0)),
}

///|
fn card(id : Int32, text : String) -> @core.Element {
  @core.column(
    id,
    [@core.label(id + 1, text)],
    style={
      ..@core.Style::new(),
      width: @core.px(200.0),
      height: @core.px(32.0),
      padding: @core.edges_all(6.0),
      visual: {
        ..@core.VisualStyle::new(),
        background_color: Some(@core.Color::rgb(230, 230, 230)),
      },
    },
    focusable=true,
    focus_style=Some(focus_look),
  )
}

///|
impl @core.App for App with fn runtime(self) {
  self.runtime
}

///|
impl @core.App for App with fn view(self) {
  main_root()
}

///|
fn main_root() -> @core.Element {
  @core.column(
    1,
    [
      @core.input(3, "", placeholder="name"),
      card(10, "Card A"),
      card(12, "Card B"),
      @core.button(14, "Open modal", style=@core.Style::tall(28)),
      @core.button(15, "Menu", style=@core.Style::tall(28)),
      // a tooltip target is a container, label or image: a native button
      // reports no pointer crossings
      @core.column(
        16,
        [@core.label(18, "Hover me")],
        style={
          ..@core.Style::new(),
          width: @core.px(200.0),
          height: @core.px(28.0),
          padding: @core.edges_all(4.0),
        },
      ),
      @core.button(17, "Second window", style=@core.Style::tall(28)),
      @core.split_pane_element(
        20,
        21,
        22,
        23,
        [@core.label(24, "left")],
        [@core.label(25, "right")],
        style={
          ..@core.Style::new(),
          width: @core.px(300.0),
          height: @core.px(50.0),
        },
      ),
      @core.overlay_layer(90),
      @core.overlay_layer(91),
      @core.overlay_layer(92),
    ],
    style={
      ..@core.Style::new(),
      width: @core.pct(1.0),
      height: @core.pct(1.0),
      padding: @core.edges_all(8.0),
      gap: @core.gap_all(8.0),
    },
  )
}

///|
impl @core.App for App with fn windows(self) {
  let wins = [
    @core.Window::new(0, "Wave 1A", main_root(), width=460, height=420),
  ]
  if self.second.get() {
    wins.push(
      @core.Window::new(
        7,
        "Second",
        @core.column(
          30,
          [
            @core.label(31, "second window"),
            @core.button(32, "Close me", style=@core.Style::tall(28)),
          ],
          style={
            ..@core.Style::new(),
            width: @core.pct(1.0),
            height: @core.pct(1.0),
            padding: @core.edges_all(8.0),
            gap: @core.gap_all(8.0),
          },
        ),
        width=300,
        height=180,
        options=@core.WindowOptions::new(
          min_width=240,
          min_height=140,
          max_width=640,
          max_height=480,
          position=Some((50, 60)),
        ),
      ),
    )
  }
  wins
}

///|
impl @core.App for App with fn setup(self) {
  let rt = self.runtime
  ignore(
    rt.bind_modal(
      90,
      fn() { self.modal.get() },
      fn() {
        [
          @core.label(51, "Dialog"),
          @core.button(52, "OK"),
          @core.button(53, "Cancel"),
        ]
      },
      on_close=fn() {
        mark("modal-closed")
        self.modal.set(false)
      },
    ),
  )
  ignore(
    rt.bind_popover(
      92,
      15,
      fn() { self.popover.get() },
      fn() { [@core.button(61, "Item 1"), @core.button(62, "Item 2")] },
      on_close=fn() {
        mark("popover-closed")
        self.popover.set(false)
      },
      autofocus=true,
    ),
  )
  rt.bind_split_pane(20, 21, 22, 23)
  rt.on_click(16, fn() { mark("hover-clicked") })
  ignore(rt.bind_tooltip(91, 16, fn() { "A tooltip" }, delay_ms=300))
  ignore(rt.on_key(10, "ArrowDown", fn() { mark("card-a-down") }))
  ignore(rt.on_key(10, "Enter", fn() { mark("card-a-enter") }))
  ignore(rt.on_key(12, "ArrowDown", fn() { mark("card-b-down") }))
  ignore(rt.on_window_key(0, "Mod+K", fn() { mark("win-k") }))
}

///|
impl @core.App for App with fn on_event(self, event) {
  // What the runner synthesizes never crosses the host, so the trace cannot
  // show it: the app marks it.
  match event {
    Focused(id) => mark("focused id=\{id}")
    Blurred(id) => mark("blurred id=\{id}")
    KeyDown(id, key, mods) => mark("key-down id=\{id} key=\{key} mods=\{mods}")
    WindowGeometry(win, x, y, w, h) =>
      mark("window-geometry window=\{win} x=\{x} y=\{y} size=\{w}x\{h}")
    _ => ()
  }
  match event {
    Pressed(14) => self.modal.set(true)
    Pressed(15) => self.popover.set(!self.popover.get())
    Pressed(17) => self.second.set(true)
    Pressed(32) => self.second.set(false)
    Pressed(52) | Pressed(53) => self.modal.set(false)
    Pressed(61) | Pressed(62) => self.popover.set(false)
    CloseRequested(7) => {
      self.close_attempts.val = self.close_attempts.val + 1
      if self.close_attempts.val == 1 {
        mark("close-intercepted")
        self.runtime.cancel_close()
      } else {
        self.second.set(false)
      }
    }
    _ => ()
  }
}

///|
fn main {
  match @gtk.open_host() {
    Some(host) => {
      let runtime = @core.Runtime::new()
      let app : App = {
        runtime,
        modal: @core.Signal::new(runtime, false),
        popover: @core.Signal::new(runtime, false),
        second: @core.Signal::new(runtime, false),
        close_attempts: Ref(0),
      }
      let traced = @core.TracingHost::new(host, fn(line) {
        println(line)
        ignore(c_flush_all(0L))
      })
      match @core.run(traced, app) {
        Ok(_) => ()
        Err(e) => {
          println(@core.describe_run_error(e))
          exit_process(1)
        }
      }
    }
    None => {
      println("Cannot initialize GTK 3 or open a window")
      exit_process(1)
    }
  }
}
