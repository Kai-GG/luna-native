///|
/// End-to-end app for protocol v8 on GTK: a clickable, hoverable card (with a
/// real button inside it), a clickable link label that opens a URL, a search
/// input with a placeholder and Enter, and a password input. `tests/gtk-interact.sh`
/// drives it with real X11 pointer and keyboard input and reads the trace.
extern "C" fn exit_process(code : Int32) -> Unit = "exit"

///|
extern "C" fn c_flush_all(stream : Int64) -> Int32 = "fflush"

///|
struct App {
  runtime : @core.Runtime
  clicks : @core.Signal[Int32]
  query : @core.Signal[String]
}

///|
impl @core.App for App with fn runtime(self) {
  self.runtime
}

///|
impl @core.App for App with fn view(self) {
  let white = @core.Color::rgb(255, 255, 255)
  let card_style = {
    ..@core.Style::new(),
    width: @core.px(240.0),
    height: @core.px(110.0),
    padding: @core.edges_all(8.0),
    gap: @core.gap_all(6.0),
    visual: { ..@core.VisualStyle::new(), background_color: Some(white), },
  }
  @core.column(
    1,
    [
      @core.column(
        2,
        [
          @core.label(3, "clicks: \{self.clicks.get()}"),
          @core.button(4, "Inner", style=@core.Style::tall(30)),
        ],
        style=card_style,
        interactive=@core.interact_click | @core.interact_double_click,
        hover_style=Some({
          ..@core.VisualStyle::new(),
          background_color: Some(@core.Color::rgb(255, 0, 0)),
        }),
        pressed_style=Some({
          ..@core.VisualStyle::new(),
          background_color: Some(@core.Color::rgb(0, 0, 255)),
        }),
      ),
      @core.label(5, "open the docs", style=@core.Style::tall(24)),
      @core.input(6, self.query.get(), placeholder="Search..."),
      @core.input(7, "", placeholder="Password", password=true),
    ],
    style={ ..@core.Style::new(), gap: @core.gap_all(8.0), },
  )
}

///|
impl @core.App for App with fn setup(self) {
  let rt = self.runtime
  rt.on_click(5, fn() {
    ignore(rt.open_external("https://example.com/docs?a=1"))
  })
}

///|
impl @core.App for App with fn on_event(self, event) {
  match event {
    Clicked(2) => self.clicks.set(self.clicks.get() + 1)
    Submitted(6) => ignore(self.runtime.open_external("/tmp/luna-interact.txt"))
    TextChanged(6, t) => self.query.set(t)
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
        clicks: @core.Signal::new(runtime, 0),
        query: @core.Signal::new(runtime, ""),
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
