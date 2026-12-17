///|
fn start() -> (@core.Session[@core.MemoryHost, Gallery], @core.MemoryHost) {
  let host = @core.MemoryHost::new(width=500, height=400)
  let session = match @core.Session::start(host, Gallery::new()) {
    Ok(s) => s
    Err(e) => abort("start failed: \{@core.describe_run_error(e)}")
  }
  (session, host)
}

///|
fn pump(session : @core.Session[@core.MemoryHost, Gallery]) -> Unit {
  match session.pump() {
    Ok(_) => ()
    Err(e) => abort("pump failed: \{@core.describe_run_error(e)}")
  }
}

///|
fn press(
  session : @core.Session[@core.MemoryHost, Gallery],
  host : @core.MemoryHost,
  id : Int32,
) -> Unit {
  host.push_event(Pressed(id))
  pump(session)
}

///|
/// Ids of every node of `kind` whose text is `text`, in dump order.
fn find_all(
  host : @core.MemoryHost,
  kind : String,
  text : String,
) -> Array[Int32] {
  let out : Array[Int32] = []
  for line in host.dump_window(0).split("\n") {
    let l = line.trim(chars=" ").to_owned()
    let prefix = "\{kind}#"
    if l.has_prefix(prefix) && l.contains(" \"\{text}\"") {
      let rest = l[prefix.length():].to_owned()
      let mut n = 0
      for c in rest {
        if c >= '0' && c <= '9' {
          n = n * 10 + (c.to_int() - '0'.to_int())
        } else {
          break
        }
      }
      out.push(n)
    }
  }
  out
}

///|
test "static parts are skeleton, reactive parts are bound" {
  let (session, host) = start()
  // A literal text has no binding at all: it is in the skeleton.
  assert_eq(host.text_of(id_plain), Some("Static text, no bindings"))
  // Interpolated text is bound and filled before the first frame.
  assert_eq(host.text_of(id_greeting), Some("Hello, hello! You have 3 items."))
  assert_eq(host.text_of(id_status), Some("ready 3"))
  assert_eq(host.text_of(id_lookup), Some("has data"))
  assert_eq(host.text_of(id_inspector), Some("count 3"))
  assert_eq(host.text_of(id_text), Some("hello"))
  assert_eq(host.enabled_of(id_pop), Some(true))
  assert_eq(session.stats().view_evals, 1)
}

///|
test "inputs, checkboxes and toggles are bound both ways" {
  let (session, host) = start()
  host.type_text(id_text, "Luna")
  host.toggle(id_agree)
  host.toggle(id_wide)
  pump(session)
  assert_eq(host.text_of(id_greeting), Some("Hello, Luna! You have 3 items."))
  assert_eq(host.checked_of(id_agree), Some(true))
  // The Toggle handler ignores its argument and flips the signal.
  assert_eq(host.checked_of(id_wide), Some(true))
  assert_eq(session.stats().full_commits, 0)
}

///|
test "children, component-local state and nested Show / For" {
  let (session, host) = start()
  // <Card tone=...> renders its children in place; each <Clicker> has state.
  assert_eq(find_all(host, "label", "Panel (narrow)").length(), 1)
  let plus = find_all(host, "button", "+1")
  assert_eq(plus.length(), 2)
  press(session, host, plus[0])
  press(session, host, plus[0])
  press(session, host, plus[1])
  assert_eq(find_all(host, "label", "First: 2").length(), 1)
  assert_eq(find_all(host, "label", "Second: 1").length(), 1)
  // The inner Show is open while there are more than two items.
  assert_eq(find_all(host, "label", "many: #3").length(), 1)
  // Rows: item 2 is even, so its own Show has a label.
  assert_eq(find_all(host, "label", "even").length(), 1)
  press(session, host, id_add) // 4 items: a second even row
  assert_eq(find_all(host, "label", "even").length(), 2)
  assert_eq(find_all(host, "label", "many: #4").length(), 1)
  // Component state survived the list change.
  assert_eq(find_all(host, "label", "First: 2").length(), 1)
  press(session, host, id_pop)
  press(session, host, id_pop)
  press(session, host, id_pop) // 1 item: the inner Show closes, one row left
  assert_eq(find_all(host, "label", "even").length(), 0)
  assert_eq(find_all(host, "label", "many: #1").length(), 0)
  assert_eq(find_all(host, "label", "item 1").length(), 1)
  press(session, host, id_pop)
  assert_eq(host.enabled_of(id_pop), Some(false))
  assert_eq(session.stats().view_evals, 1)
  assert_eq(session.stats().full_commits, 0)
  assert_eq(session.runtime().reactive_errors(), [])
}

///|
test "flipping a Show disposes the branch state and shows the fallback" {
  let (session, host) = start()
  let plus = find_all(host, "button", "+1")
  press(session, host, plus[0])
  assert_eq(find_all(host, "label", "First: 1").length(), 1)
  press(session, host, id_flip)
  assert_eq(find_all(host, "label", "closed").length(), 1)
  assert_eq(find_all(host, "button", "+1").length(), 0)
  press(session, host, id_flip)
  // A fresh branch: its signals start over.
  assert_eq(find_all(host, "label", "First: 0").length(), 1)
  assert_eq(find_all(host, "label", "closed").length(), 0)
  // Handlers of the old branch were removed with it (no stale table growth).
  assert_eq(session.runtime().reactive_errors(), [])
}

///|
test "reactive styles rebind only the styled node" {
  let (session, host) = start()
  let w0 = host.frame_of(id_bar).unwrap().width
  let n = host.batches.length()
  press(session, host, id_grow)
  let w1 = host.frame_of(id_bar).unwrap().width
  assert_true(w1 > w0)
  // A style change patches nothing in the host: only the placement moves.
  assert_eq(host.batches.length(), n)
  assert_eq(session.stats().full_commits, 0)
  // display: none removes the node from layout.
  press(session, host, id_flip)
  press(session, host, id_flip)
  assert_eq(session.stats().full_commits, 0)
}

///|
test "createResource tracks its source and Show reads its state" {
  let (session, host) = start()
  press(session, host, id_add)
  assert_eq(host.text_of(id_status), Some("ready 4"))
  assert_eq(host.text_of(id_lookup), Some("has data"))
  assert_eq(session.runtime().reactive_errors(), [])
}

///|
test "a fragment of windows opens the second window" {
  let (session, host) = start()
  assert_eq(host.window_count(), 2)
  assert_eq(host.title_of(0), Some("Gallery"))
  assert_eq(host.title_of(1), Some("Inspector"))
  press(session, host, id_add)
  assert_eq(host.text_of(id_inspector), Some("count 4"))
}

///|
test "the CSS grid places spanning cells" {
  let (_, host) = start()
  // repeat(2, 1fr) 40px with a 4px / 8px gap.
  let wide_cell = find_all(host, "label", "wide cell")[0]
  let tall = find_all(host, "label", "tall")[0]
  let wf = host.frame_of(wide_cell).unwrap()
  let tf = host.frame_of(tall).unwrap()
  // The tall cell is in the last (40px) column; the wide one spans the two
  // flexible columns.
  assert_true(tf.x > wf.x + wf.width - 1)
  assert_eq(tf.width, 40)
  assert_true(tf.height >= wf.height)
}

///|
test "static visual properties are part of the skeleton" {
  let (session, host) = start()
  // `tag` has only literal visual properties: no binding, mounted with the node.
  let tag = host.visual_of(id_tag).unwrap()
  assert_eq(tag.color, Some(@core.Color::rgb(37, 99, 235)))
  assert_eq(tag.font_weight, Some(@core.FontWeight::Semibold))
  assert_eq(session.stats().view_evals, 1)
  assert_eq(session.stats().full_commits, 0)
}

///|
test "reactive visual properties lower to bind_visual_style" {
  let (session, host) = start()
  let swatch = host.visual_of(id_swatch).unwrap()
  // static and reactive properties of one style object are merged
  assert_eq(swatch.color, Some(@core.Color::rgba(255, 0, 0, 128)))
  assert_eq(swatch.border_color, Some(@core.Color::rgb(170, 187, 204)))
  assert_eq(swatch.border_radius, 4.0)
  assert_eq(swatch.font_family, Some("monospace"))
  assert_eq(swatch.text_align, Some(@core.TextAlignment::Center))
  assert_eq(swatch.font_size, Some(12.0))
  assert_eq(swatch.font_weight, Some(@core.FontWeight::Normal))
  assert_eq(swatch.opacity, 1.0)
  assert_eq(swatch.background_color, Some(@core.ThemePalette::of(Light).card))
  // The layout border width is the one from `borderWidth: 2`.
  assert_eq(host.border_width_of(id_swatch), Some(2.0))
  let n = host.batches.length()
  press(session, host, id_flip)
  let flipped = host.visual_of(id_swatch).unwrap()
  assert_eq(flipped.opacity, 0.5)
  assert_true(host.batches.length() > n)
  press(session, host, id_flip)
  assert_eq(host.visual_of(id_swatch).unwrap().opacity, 1.0)
  assert_eq(session.stats().view_evals, 1)
  assert_eq(session.stats().full_commits, 0)
}

///|
test "a reactive font size relayouts, a reactive colour does not" {
  let (session, host) = start()
  let h0 = host.frame_of(id_swatch).unwrap().height
  let styled0 = host.styled_measure_calls
  host.toggle(id_wide)
  pump(session)
  let after = host.visual_of(id_swatch).unwrap()
  assert_eq(after.font_size, Some(18.0))
  assert_eq(after.font_weight, Some(@core.FontWeight::Bold))
  assert_eq(after.background_color, Some(@core.Color::rgb(34, 51, 68)))
  // the larger font was measured with the new font and made the label taller
  assert_true(host.styled_measure_calls > styled0)
  assert_true(host.frame_of(id_swatch).unwrap().height > h0)
  assert_eq(session.stats().full_commits, 0)
  assert_eq(session.stats().view_evals, 1)
}

///|
test "theme helpers follow the system theme" {
  let (session, host) = start()
  assert_eq(
    host.visual_of(id_chip).unwrap().background_color,
    Some(@core.Color::rgb(0, 0, 0)),
  )
  host.push_event(ThemeChanged(Dark))
  pump(session)
  assert_eq(
    host.visual_of(id_chip).unwrap().background_color,
    Some(@core.Color::rgb(255, 255, 255)),
  )
  assert_eq(
    host.visual_of(id_swatch).unwrap().background_color,
    Some(@core.ThemePalette::of(Dark).card),
  )
  assert_eq(session.stats().view_evals, 1)
  assert_eq(session.stats().full_commits, 0)
  assert_eq(session.runtime().reactive_errors(), [])
}
