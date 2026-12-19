///|
/// Protocol v8 on the GTK backend: pointer interaction on containers, labels
/// and images, the `<Input>` placeholder / password / Enter, dropped files and
/// OpenExternal. The pointer handlers are run with the same event structures
/// GDK delivers (`luna_gtk_test_pointer`); the shell tests in
/// `tests/gtk-interact.sh` drive the real X11 pointer.
extern "C" fn ia_interactive(id : Int32, what : Int32) -> Int32 = "luna_gtk_test_interactive"

///|
extern "C" fn ia_pointer(
  id : Int32,
  kind : Int32,
  x : Int32,
  y : Int32,
) -> Int32 = "luna_gtk_test_pointer"

///|
extern "C" fn ia_entry(id : Int32, what : Int32) -> Int32 = "luna_gtk_test_entry"

///|
#borrow(text)
extern "C" fn ia_placeholder_is(id : Int32, text : Bytes, len : Int32) -> Int32 = "luna_gtk_test_placeholder_is"

///|
extern "C" fn ia_activate(id : Int32) -> Int32 = "luna_gtk_test_activate"

///|
#borrow(text)
extern "C" fn ia_drop(win : Int32, text : Bytes, len : Int32) -> Int32 = "luna_gtk_test_drop"

///|
extern "C" fn ia_drop_registered(win : Int32) -> Int32 = "luna_gtk_test_drop_registered"

///|
#borrow(text)
extern "C" fn ia_external_ok(text : Bytes, len : Int32) -> Int32 = "luna_gtk_test_external_ok"

///|
#borrow(text)
extern "C" fn ia_open_external(text : Bytes, len : Int32) -> Int32 = "luna_gtk_test_open_external"

///|
#borrow(text)
extern "C" fn ia_last_external_is(text : Bytes, len : Int32) -> Int32 = "luna_gtk_test_last_external_is"

///|
extern "C" fn ia_screen_pixel(win : Int32, x : Int32, y : Int32) -> Int64 = "luna_gtk_test_screen_pixel"

///|
#borrow(name, value)
extern "C" fn ia_setenv(
  name : Bytes,
  value : Bytes,
  overwrite : Int32,
) -> Int32 = "setenv"

///|
fn ia_settle() -> Unit {
  for _ in 0..<12 {
    ignore(host_poll(5))
    while host_try_next() >= 0 {

    }
  }
}

///|
fn ia_drain(host : @common.NativeHost[GtkShim]) -> Array[@core.Event] {
  let out = []
  while true {
    match host.try_next_typed_event() {
      Some(e) => out.push(e)
      None => break
    }
  }
  out
}

///|
fn ia_text(s : String) -> (Bytes, Int32) {
  let b = @utf8.encode(s)
  (b, b.length())
}

///|
fn ia_frames(host : @common.NativeHost[GtkShim]) -> Unit raise {
  assert_true(
    @core.Host::place(host, [
      @core.Frame::new(1, 0, 0, 300, 200),
      @core.Frame::new(2, 10, 10, 200, 80),
      @core.Frame::new(3, 4, 4, 60, 20),
      @core.Frame::new(4, 100, 30, 80, 30),
      @core.Frame::new(5, 10, 100, 120, 24),
      @core.Frame::new(6, 10, 140, 50, 30),
    ]),
  )
  ia_settle()
}

///|
test "GTK interactive containers, labels and images report pointer events; plain nodes track nothing" {
  let host = open_host().unwrap()
  defer {
    host.close()
    ia_settle()
  }
  assert_true(
    host.apply([
      Create(1, 0, 0, "column", ""),
      Create(2, 1, 0, "column", ""),
      Create(3, 2, 0, "label", "card"),
      Create(4, 2, 1, "button", "inner"),
      Create(5, 1, 1, "label", "link"),
      Create(6, 1, 2, "image", ""),
    ]),
  )
  ia_frames(host)
  // Nothing was asked for: no overlay, no mask, no events.
  assert_eq(ia_interactive(2, 0), 0)
  assert_eq(ia_interactive(5, 3), 0)
  assert_eq(ia_pointer(2, 1, 5, 5), 0)
  // The kinds that cannot be interactive are refused.
  assert_false(host.apply([SetInteractive(4, 1)]))
  assert_false(host.apply([SetInteractive(2, 32)]))
  assert_false(host.apply([SetInteractive(2, -1)]))
  assert_false(host.apply([SetInteractive(99, 1)]))
  ignore(ia_drain(host))
  assert_true(
    host.apply([
      SetInteractive(2, 15),
      SetInteractive(5, 3),
      SetInteractive(6, 4),
    ]),
  )
  ia_settle()
  assert_eq(ia_interactive(2, 0), 15)
  assert_eq(ia_interactive(2, 4), 1)
  // A label and an image get an event window laid over them.
  assert_eq(ia_interactive(5, 3), 1)
  assert_eq(ia_interactive(6, 3), 1)
  // A click: the pointer is on the card, the button goes down, up, clicked.
  ia_pointer(2, 4, 5, 5) |> ignore
  ia_pointer(2, 1, 5, 5) |> ignore
  ia_pointer(2, 3, 5, 5) |> ignore
  assert_eq(ia_drain(host), [
    PointerEntered(2),
    PointerDown(2),
    PointerUp(2),
    Clicked(2),
  ])
  // Released outside the node: no click, but the button did go up, and the
  // pointer is found to have left.
  ia_pointer(2, 1, 5, 5) |> ignore
  ia_pointer(2, 3, 500, 500) |> ignore
  assert_eq(ia_drain(host), [PointerDown(2), PointerUp(2), PointerExited(2)])
  ia_pointer(2, 4, 5, 5) |> ignore
  ignore(ia_drain(host))
  // A double click is a click, then DoubleClicked in place of the second one.
  ia_pointer(2, 1, 5, 5) |> ignore
  ia_pointer(2, 3, 5, 5) |> ignore
  ia_pointer(2, 2, 5, 5) |> ignore
  ia_pointer(2, 3, 5, 5) |> ignore
  assert_eq(ia_drain(host), [
    PointerDown(2),
    PointerUp(2),
    Clicked(2),
    PointerDown(2),
    PointerUp(2),
    DoubleClicked(2),
  ])
  // Without the double-click bit the second click is a plain click.
  assert_eq(ia_interactive(5, 0), 3)
  ia_pointer(5, 1, 3, 3) |> ignore
  ia_pointer(5, 3, 3, 3) |> ignore
  ia_pointer(5, 2, 3, 3) |> ignore
  ia_pointer(5, 3, 3, 3) |> ignore
  assert_eq(ia_drain(host), [Clicked(5), DoubleClicked(5)])
  assert_true(host.apply([SetInteractive(5, 1)]))
  ia_pointer(5, 1, 3, 3) |> ignore
  ia_pointer(5, 3, 3, 3) |> ignore
  ia_pointer(5, 2, 3, 3) |> ignore
  ia_pointer(5, 3, 3, 3) |> ignore
  assert_eq(ia_drain(host), [Clicked(5), Clicked(5)])
  // The right button is not a click (it opens the context menu).
  ia_pointer(2, 6, 5, 5) |> ignore
  assert_eq(ia_drain(host), [])
  // A node that asked only for hover reports no clicks.
  ia_pointer(6, 1, 3, 3) |> ignore
  ia_pointer(6, 3, 3, 3) |> ignore
  assert_eq(ia_drain(host), [])
  // Dropping the mask stops everything.
  assert_true(host.apply([SetInteractive(2, 0)]))
  assert_eq(ia_drain(host), [PointerExited(2)])
  ia_pointer(2, 1, 5, 5) |> ignore
  ia_pointer(2, 3, 5, 5) |> ignore
  assert_eq(ia_drain(host), [])
}

///|
test "GTK hover follows the geometry: moving onto a child control does not leave the card" {
  let host = open_host().unwrap()
  defer {
    host.close()
    ia_settle()
  }
  assert_true(
    host.apply([
      Create(1, 0, 0, "column", ""),
      Create(2, 1, 0, "column", ""),
      Create(3, 2, 0, "label", "card"),
      Create(4, 2, 1, "button", "inner"),
    ]),
  )
  assert_true(host.apply([SetInteractive(2, 4)]))
  assert_true(
    @core.Host::place(host, [
      @core.Frame::new(1, 0, 0, 300, 200),
      @core.Frame::new(2, 10, 10, 200, 80),
      @core.Frame::new(3, 4, 4, 60, 20),
      @core.Frame::new(4, 100, 30, 80, 30),
    ]),
  )
  ia_settle()
  // Enter the card, then slide onto the button: the card's own window is left
  // (the button's window is a sibling) but the pointer is still inside the card.
  ia_pointer(2, 4, 5, 5) |> ignore
  assert_eq(ia_drain(host), [PointerEntered(2)])
  assert_eq(ia_interactive(2, 1), 1)
  ia_pointer(2, 5, 100, 35) |> ignore
  assert_eq(ia_drain(host), [])
  assert_eq(ia_interactive(2, 1), 1)
  // The button itself reports its crossings to the card (it is below a hover node).
  assert_eq(ia_interactive(4, 0), 0)
  // Leaving the card for real.
  ia_pointer(2, 5, 300, 300) |> ignore
  assert_eq(ia_drain(host), [PointerExited(2)])
  assert_eq(ia_interactive(2, 1), 0)
  // Entering again reports again; the event is not repeated while it stays.
  ia_pointer(2, 4, 5, 5) |> ignore
  ia_pointer(2, 4, 6, 6) |> ignore
  assert_eq(ia_drain(host), [PointerEntered(2)])
  // Taking the hover bit away while hovered ends the hover first.
  assert_true(host.apply([SetInteractive(2, 1)]))
  assert_eq(ia_drain(host), [PointerExited(2)])
}

///|
struct HoverApp {
  runtime : @core.Runtime
  log : Array[String]
}

///|
impl @core.App for HoverApp with fn runtime(self) {
  self.runtime
}

///|
impl @core.App for HoverApp with fn on_event(self, event) {
  self.log.push(@core.format_event(event))
}

///|
impl @core.App for HoverApp with fn view(_) {
  let white = @core.Color::rgb(255, 255, 255)
  let card = @core.Style::new()
  @core.column(1, [
    @core.row(
      2,
      [@core.label(3, "x", style=@core.Style::wide(30))],
      style={
        ..card,
        width: @core.px(200.0),
        height: @core.px(80.0),
        visual: { ..@core.VisualStyle::new(), background_color: Some(white), },
      },
      interactive=@core.interact_click,
      hover_style=Some({
        ..@core.VisualStyle::new(),
        background_color: Some(@core.Color::rgb(255, 0, 0)),
      }),
      pressed_style=Some({
        ..@core.VisualStyle::new(),
        background_color: Some(@core.Color::rgb(0, 0, 255)),
      }),
    ),
  ])
}

///|
test "GTK paints the hover and pressed looks and returns to the base look" {
  let host = open_host().unwrap()
  defer {
    host.close()
    ia_settle()
  }
  let app : HoverApp = { runtime: @core.Runtime::new(), log: [], }
  let session = match @core.Session::start(host, app) {
    Ok(s) => s
    Err(_) => panic()
  }
  ia_settle()
  let s = host_scale()
  let at = fn() { ia_screen_pixel(0, 150 * s / 100, 60 * s / 100) }
  assert_eq(at(), 0xffffffL)
  // The pointer enters the card (the same event GDK delivers).
  ignore(ia_pointer(2, 4, 150, 50))
  assert_eq(session.pump(), Ok(true))
  ia_settle()
  assert_eq(at(), 0xff0000L)
  ignore(ia_pointer(2, 1, 150, 50))
  assert_eq(session.pump(), Ok(true))
  ia_settle()
  assert_eq(at(), 0x0000ffL)
  ignore(ia_pointer(2, 3, 150, 50))
  assert_eq(session.pump(), Ok(true))
  ia_settle()
  assert_eq(at(), 0xff0000L)
  ignore(ia_pointer(2, 5, 900, 900))
  assert_eq(session.pump(), Ok(true))
  ia_settle()
  assert_eq(at(), 0xffffffL)
  assert_true(app.log.contains("clicked id=2"))
  // Hovering and pressing never evaluated the view again nor relaid out.
  let st = session.stats()
  assert_eq(st.view_evals, 1)
  assert_eq(st.full_commits, 0)
  assert_eq(st.layouts, 1)
}

///|
test "GTK input: placeholder, password and Enter" {
  let host = open_host().unwrap()
  defer {
    host.close()
    ia_settle()
  }
  assert_true(
    host.apply([
      Create(1, 0, 0, "column", ""),
      Create(2, 1, 0, "input", "hunter2"),
      Create(3, 1, 1, "textarea", ""),
      SetPlaceholder(2, "Password"),
      SetPassword(2, true),
    ]),
  )
  ia_settle()
  let (b, n) = ia_text("Password")
  assert_eq(ia_placeholder_is(2, b, n), 1)
  assert_eq(ia_entry(2, 0), 0) // not visible
  // The text itself is untouched.
  assert_eq(ia_entry(2, 2), 7)
  assert_true(host.apply([SetPassword(2, false)]))
  assert_eq(ia_entry(2, 0), 1)
  assert_true(host.apply([SetPlaceholder(2, "")]))
  assert_eq(ia_entry(2, 1), 0)
  // Wrong kinds are refused.
  assert_false(host.apply([SetPlaceholder(3, "x")]))
  assert_false(host.apply([SetPassword(1, true)]))
  assert_false(host.apply([SetPassword(2, true), SetPlaceholder(404, "x")]))
  ignore(ia_drain(host))
  // Enter in the entry is the entry's own "activate" signal.
  assert_eq(ia_activate(2), 0)
  assert_eq(ia_drain(host), [Submitted(2)])
  assert_eq(ia_activate(3), -1)
  // A password entry still reports what the user types.
  assert_true(host.apply([SetPassword(2, true)]))
  assert_eq(ia_entry(2, 0), 0)
}

///|
test "GTK decodes dropped file URIs into local paths" {
  let host = open_host().unwrap()
  defer {
    host.close()
    ia_settle()
  }
  assert_true(host.apply([Create(1, 0, 0, "column", "")]))
  assert_eq(ia_drop_registered(0), 1)
  let list = "# a comment\r\nfile:///home/kai/My%20Notes/%E4%BD%A0%E5%A5%BD.txt\r\nfile://localhost/tmp/a%2Bb.png\r\nfile://otherhost/etc/passwd\r\nhttp://example.com/x\r\nfile:///bad%zz\r\nfile:///with%0Anewline\r\n\r\nfile:///tmp/%25done\r\n"
  let (b, n) = ia_text(list)
  assert_eq(ia_drop(0, b, n), 3)
  assert_eq(ia_drain(host), [
    FilesDropped(0, [
      "/home/kai/My Notes/你好.txt", "/tmp/a+b.png", "/tmp/%done",
    ]),
  ])
  // Nothing usable: no event.
  let (b2, n2) = ia_text("http://example.com/x\r\n")
  assert_eq(ia_drop(0, b2, n2), 0)
  assert_eq(ia_drain(host), [])
  // A secondary window is a destination too and names itself.
  assert_true(host.apply([OpenWindow(7, "two", 100, 100)]))
  assert_eq(ia_drop_registered(7), 1)
  let (b3, n3) = ia_text("file:///tmp/x.txt\n")
  assert_eq(ia_drop(7, b3, n3), 1)
  assert_eq(ia_drain(host), [FilesDropped(7, ["/tmp/x.txt"])])
}

///|
test "GTK OpenExternal validates twice and never launches under LUNA_DISABLE_EXTERNAL_OPEN" {
  ignore(
    ia_setenv(
      @utf8.encode("LUNA_DISABLE_EXTERNAL_OPEN\u{0}"),
      @utf8.encode("1\u{0}"),
      1,
    ),
  )
  let host = open_host().unwrap()
  defer {
    host.close()
    ia_settle()
  }
  assert_true(host.apply([OpenExternal("https://example.com/a?b=c")]))
  let (b, n) = ia_text("https://example.com/a?b=c")
  assert_eq(ia_last_external_is(b, n), 1)
  assert_true(host.apply([OpenExternal("/tmp/some file.pdf")]))
  assert_true(host.apply([OpenExternal("mailto:kai@example.com")]))
  // The shim refuses what the core would not have sent.
  for
    t in [
      "javascript:alert(1)", "data:text/html,x", "-n", "/tmp/run.sh", "x.exe", "http:///x",
      "ftp://a.b", "file:/etc/passwd", "a\nb", "",
    ] {
    let (tb, tn) = ia_text(t)
    assert_eq(ia_external_ok(tb, tn), 0)
    assert_eq(ia_open_external(tb, tn), -1)
  }
  for
    t in [
      "https://a.b", "HTTP://A.B/x", "mailto:a@b.c", "file:///tmp/a.txt", "/tmp/a b.txt",
      "C:\\x\\y.pdf",
    ] {
    let (tb, tn) = ia_text(t)
    assert_eq(ia_external_ok(tb, tn), 1)
  }
  // And through the protocol: the adapter refuses before the shim is asked.
  assert_false(host.apply([OpenExternal("javascript:alert(1)")]))
}

///|
test "GTK interact_drag reports the offset from the press while the button is held" {
  let host = open_host().unwrap()
  defer {
    host.close()
    ia_settle()
  }
  assert_true(
    host.apply([
      Create(1, 0, 0, "column", ""),
      Create(2, 1, 0, "column", ""),
      Create(3, 1, 1, "column", ""),
    ]),
  )
  assert_true(
    @core.Host::place(host, [
      @core.Frame::new(1, 0, 0, 300, 200),
      @core.Frame::new(2, 10, 10, 200, 80),
      @core.Frame::new(3, 10, 100, 200, 60),
    ]),
  )
  ia_settle()
  // 16 alone is accepted; a node without it reports no drag
  assert_true(host.apply([SetInteractive(2, 16)]))
  assert_true(host.apply([SetInteractive(3, 8)]))
  assert_eq(ia_interactive(2, 0), 16)
  ignore(ia_drain(host))
  // a move with no button down is not a drag
  assert_eq(ia_pointer(2, 7, 4, 0), 0)
  assert_eq(ia_drain(host), [])
  // press, move, move, release: the offsets are relative to the press
  ia_pointer(2, 1, 5, 5) |> ignore
  assert_eq(ia_pointer(2, 7, 30, 0), 1)
  assert_eq(ia_pointer(2, 7, 30, 0), 1)
  assert_eq(ia_pointer(2, 7, -12, 7), 1)
  ia_pointer(2, 3, 5, 5) |> ignore
  assert_eq(ia_drain(host), [
    PointerDragged(2, 30, 0),
    PointerDragged(2, -12, 7),
  ])
  // after the release moves report nothing
  assert_eq(ia_pointer(2, 7, 40, 0), 0)
  assert_eq(ia_drain(host), [])
  // node 3 asked for press only: no drag events
  ia_pointer(3, 1, 5, 5) |> ignore
  assert_eq(ia_pointer(3, 7, 30, 0), 0)
  ia_pointer(3, 3, 5, 5) |> ignore
  assert_eq(ia_drain(host), [PointerDown(3), PointerUp(3)])
}
