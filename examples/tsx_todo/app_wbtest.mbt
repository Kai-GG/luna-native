///|
/// The id of the first node of `kind` whose text is `text` in the dump.
fn find_node(host : @core.MemoryHost, kind : String, text : String) -> Int32? {
  for line in host.dump().split("\n") {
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
      return Some(n)
    }
  }
  None
}

///|
fn node_id(host : @core.MemoryHost, kind : String, text : String) -> Int32 {
  match find_node(host, kind, text) {
    Some(id) => id
    None => abort("no \{kind} \"\{text}\" in:\n\{host.dump()}")
  }
}

///|
fn start() -> (@core.Session[@core.MemoryHost, TodoApp], @core.MemoryHost) {
  let host = @core.MemoryHost::new(width=460, height=560)
  let session = match @core.Session::start(host, TodoApp::new()) {
    Ok(s) => s
    Err(e) => abort("start failed: \{@core.describe_run_error(e)}")
  }
  (session, host)
}

///|
fn step(
  session : @core.Session[@core.MemoryHost, TodoApp],
  host : @core.MemoryHost,
  event : @core.Event,
) -> Unit {
  host.push_event(event)
  match session.pump() {
    Ok(_) => ()
    Err(e) => abort("pump failed: \{@core.describe_run_error(e)}")
  }
}

///|
fn pump(session : @core.Session[@core.MemoryHost, TodoApp]) -> Unit {
  match session.pump() {
    Ok(_) => ()
    Err(e) => abort("pump failed: \{@core.describe_run_error(e)}")
  }
}

///|
fn patches_since(host : @core.MemoryHost, n : Int32) -> Array[String] {
  let out : Array[String] = []
  for i in n..<host.batches.length() {
    for p in host.batches[i] {
      out.push(@core.format_patch(p))
    }
  }
  out
}

///|
fn row_texts(host : @core.MemoryHost) -> Array[String] {
  // Titles of the list rows, in order (the checkboxes under the scroll area).
  let out : Array[String] = []
  let mut in_list = false
  for line in host.dump().split("\n") {
    let l = line.trim(chars=" ").to_owned()
    if l.has_prefix("scroll#") {
      in_list = true
    } else if l.has_prefix("row#") && !in_list {
      continue
    } else if l.has_prefix("checkbox#") && in_list {
      let a = l.find("\"")
      let b = l.rev_find("\"")
      match (a, b) {
        (Some(i), Some(j)) if j > i => out.push(l[i + 1:j].to_owned())
        _ => ()
      }
    } else if l.has_prefix("row#") && in_list && l.length() > 0 {
      continue
    } else if l.has_prefix("label#") && in_list {
      in_list = false
    }
  }
  out
}

///|
test "the skeleton and the first bindings mount the todo list" {
  let (session, host) = start()
  inspect(
    host.dump(),
    content=(
      #|column#3
      #|  label#4 "Todos"
      #|  column#5
      #|    column#6
      #|      label#7 "3"
      #|      label#8 "Total"
      #|    column#9
      #|      label#10 "2"
      #|      label#11 "Open"
      #|    column#12
      #|      label#13 "1"
      #|      label#14 "Done"
      #|  label#15 "[###-------]"
      #|  row#16
      #|    input#17
      #|    button#18 "Add" (disabled)
      #|  row#19
      #|    button#20 "* All" (disabled)
      #|    button#21 "Open"
      #|    button#22 "Done"
      #|  column#23
      #|  scroll#24
      #|    column#25
      #|      row#1073741824
      #|        checkbox#1073741825 "Write the TSX compiler" [x]
      #|        button#1073741826 "Delete"
      #|      row#1073741827
      #|        checkbox#1073741828 "Compile it to MoonBit"
      #|        button#1073741829 "Delete"
      #|      row#1073741830
      #|        checkbox#1073741831 "Ship fine-grained bindings"
      #|        button#1073741832 "Delete"
      #|  row#26
      #|    label#27 "Rows disposed: 0"
      #|    column#28
      #|      button#1073741833 "Clear 1 done"
      #|
    ),
  )
  // The window title and menu come from the TSX attributes.
  assert_eq(host.title_of(0), Some("Luna TSX Todos"))
  assert_eq(host.menus_of(0).unwrap().length(), 1)
  // One evaluation of the static skeleton, then bindings only.
  assert_eq(session.stats().view_evals, 1)
  assert_eq(session.stats().full_commits, 0)
}

///|
test "named ids, Taffy grid and flexbox layout come from the style objects" {
  let (_, host) = start()
  assert_eq(id_root, 3)
  assert_eq(id_stats, 5)
  assert_eq(id_add, 18)
  assert_eq(id_rows, 25)
  assert_eq(id_menu_clear, 1)
  // The stats grid has three equal 1fr columns inside the 12px padding.
  let f6 = host.frame_of(6).unwrap()
  let f9 = host.frame_of(9).unwrap()
  let f12 = host.frame_of(12).unwrap()
  assert_eq(f6.x, 12)
  assert_true(f9.x > f6.x && f12.x > f9.x)
  assert_eq(f6.width, f9.width)
  assert_eq(f9.width, f12.width)
  // The grid is 460 - 2 * 12 wide with two 8px gaps.
  assert_eq(f6.width * 3 + 16 >= 435 && f6.width * 3 + 16 <= 436, true)
  // flexGrow makes the draft input take the width the Add button leaves.
  let input = host.frame_of(id_draft).unwrap()
  let add = host.frame_of(id_add).unwrap()
  assert_eq(input.x + input.width + 8, add.x)
  assert_eq(add.x + add.width, 460 - 12)
  // The three filter buttons (flexGrow: 1, 6px gaps) fill their row.
  let fa = host.frame_of(20).unwrap()
  let fo = host.frame_of(21).unwrap()
  let fd = host.frame_of(22).unwrap()
  assert_eq(fa.x, 12)
  assert_eq(fa.x + fa.width + 6, fo.x)
  assert_eq(fo.x + fo.width + 6, fd.x)
  assert_eq(fd.x + fd.width, 460 - 12)
}

///|
test "adding a task patches the new row and the counters only" {
  let (session, host) = start()
  let n = host.batches.length()
  host.type_text(id_draft, "Buy milk")
  pump(session)
  // The Add button enables as soon as the draft is not blank.
  assert_eq(patches_since(host, n), ["set-enabled id=18 enabled=true"])
  let n = host.batches.length()
  step(session, host, Pressed(id_add))
  assert_eq(patches_since(host, n), [
    "set-text id=10 text=\"3\"", "set-text id=7 text=\"4\"", "set-text id=15 text=\"[##--------]\"",
    "create id=1073741834 parent=25 index=3 kind=row text=\"\"", "set-visual id=1073741834 color=- bg=#ffffff font=-/-/- align=- border=-/0 radius=6 opacity=1",
    "create id=1073741835 parent=1073741834 index=0 kind=checkbox text=\"Buy milk\"",
    "set-visual id=1073741835 color=#111827 bg=- font=-/-/- align=- border=-/0 radius=0 opacity=1",
    "create id=1073741836 parent=1073741834 index=1 kind=button text=\"Delete\"",
    "set-visual id=1073741836 color=#ffffff bg=#dc2626 font=-/-/- align=- border=-/0 radius=6 opacity=1",
    "set-text id=17 text=\"\"", "set-enabled id=18 enabled=false",
  ])
  assert_eq(row_texts(host).length(), 4)
  assert_eq(host.text_of(7), Some("4"))
  assert_eq(host.text_of(id_draft), Some(""))
  // The whole interaction never evaluated the view or diffed the tree.
  let st = session.stats()
  assert_eq(st.view_evals, 1)
  assert_eq(st.full_commits, 0)
}

///|
test "a blank draft cannot be added" {
  let (session, host) = start()
  host.type_text(id_draft, "   ")
  pump(session)
  assert_eq(host.enabled_of(id_add), Some(false))
  let before = host.dump()
  step(session, host, Pressed(id_add))
  assert_eq(host.dump(), before)
}

///|
test "toggling a task patches its checkbox, its indent and the stats" {
  let (session, host) = start()
  let cb = node_id(host, "checkbox", "Compile it to MoonBit")
  let x_before = host.frame_of(cb).unwrap().x
  let n = host.batches.length()
  host.toggle(cb)
  pump(session)
  let patches = patches_since(host, n)
  // Done count, open count and the progress bar change; the other rows and
  // the list container are untouched.
  assert_true(patches.contains("set-text id=13 text=\"2\""))
  assert_true(patches.contains("set-text id=10 text=\"1\""))
  assert_true(patches.contains("set-text id=15 text=\"[######----]\""))
  assert_true(
    !patches.any(fn(p) { p.contains("create") || p.contains("remove") }),
  )
  // The row's reactive padding (24px when done instead of 8) moved it.
  let x_after = host.frame_of(cb).unwrap().x
  assert_eq(x_after - x_before, 16)
  let st = session.stats()
  assert_eq(st.view_evals, 1)
  assert_eq(st.full_commits, 0)
}

///|
test "filters re-key the list without recreating surviving rows" {
  let (session, host) = start()
  let ship = node_id(host, "checkbox", "Ship fine-grained bindings")
  step(session, host, Pressed(21)) // Open
  assert_eq(row_texts(host), [
    "Compile it to MoonBit", "Ship fine-grained bindings",
  ])
  assert_eq(host.text_of(21), Some("* Open"))
  assert_eq(host.enabled_of(21), Some(false))
  assert_eq(host.text_of(20), Some("All"))
  assert_eq(host.enabled_of(20), Some(true))
  // The row that stayed visible is the same mounted node, not a copy.
  assert_eq(node_id(host, "checkbox", "Ship fine-grained bindings"), ship)
  step(session, host, Pressed(22)) // Done
  assert_eq(row_texts(host), ["Write the TSX compiler"])
  step(session, host, Pressed(20)) // All
  assert_eq(row_texts(host).length(), 3)
  assert_eq(session.stats().full_commits, 0)
  assert_eq(session.stats().view_evals, 1)
}

///|
/// Replay every batch against a model of the host's child list of the row
/// container (id 25): a `Create` goes in at an index up to the current child
/// count, a `Move` takes a mounted child to a new position, and a row that is
/// still shown is never removed and created again.
fn replay_rows(host : @core.MemoryHost, from : Int32) -> Array[Int32] raise {
  let rows : Array[Int32] = []
  for i in 0..<host.batches.length() {
    let removed_here : Array[Int32] = []
    for p in host.batches[i] {
      match p {
        Remove(id) =>
          match rows.search(id) {
            Some(at) => {
              ignore(rows.remove(at))
              removed_here.push(id)
            }
            None => ()
          }
        Create(id, 25, index, _, _) => {
          assert_true(index >= 0 && index <= rows.length())
          rows.insert(index, id)
          if i >= from {
            // a row seen before is not recreated, a new one has a new id
            assert_false(removed_here.contains(id))
          }
        }
        Move(id, 25, index) => {
          match rows.search(id) {
            Some(at) => ignore(rows.remove(at))
            None => fail("move of a row that is not mounted")
          }
          assert_true(index >= 0 && index <= rows.length())
          rows.insert(index, id)
        }
        _ => ()
      }
    }
  }
  rows
}

///|
test "re-adding rows after a filter creates them in place, without remounting the others" {
  let (session, host) = start()
  let n = host.batches.length()
  step(session, host, Pressed(21)) // Open: the done row leaves
  step(session, host, Pressed(20)) // All: it comes back in front of the others
  assert_eq(row_texts(host).length(), 3)
  let rows = replay_rows(host, n)
  assert_eq(rows, host.children_of(25).unwrap())
  // coming back to "All" removes nothing: the batch only creates the row
  let all_batch = host.batches[host.batches.length() - 1]
  assert_false(
    all_batch.any(fn(p) { p is (@core.Remove(_) | @core.Move(_, _, _)) }),
  )
  step(session, host, Pressed(22)) // Done
  step(session, host, Pressed(20)) // All
  assert_eq(replay_rows(host, n), host.children_of(25).unwrap())
  assert_eq(session.stats().full_commits, 0)
}

///|
test "deleting a row disposes its reactive scope" {
  let (session, host) = start()
  assert_eq(host.text_of(27), Some("Rows disposed: 0"))
  let delete = node_id(host, "button", "Delete")
  step(session, host, Pressed(delete))
  assert_eq(row_texts(host), [
    "Compile it to MoonBit", "Ship fine-grained bindings",
  ])
  // onCleanup in TodoRow ran for the removed row (and only that one).
  assert_eq(host.text_of(27), Some("Rows disposed: 1"))
  assert_eq(host.text_of(7), Some("2"))
  assert_eq(session.stats().full_commits, 0)
}

///|
test "Show swaps the empty state and the clear button" {
  let (session, host) = start()
  // doneCount > 0: the clear button is shown, the fallback hint is not.
  assert_true(find_node(host, "button", "Clear 1 done") is Some(_))
  assert_true(find_node(host, "label", "Tick a task to complete it.") is None)
  // Complete another task: the button's bound text follows.
  host.toggle(node_id(host, "checkbox", "Ship fine-grained bindings"))
  pump(session)
  assert_true(find_node(host, "button", "Clear 2 done") is Some(_))
  step(session, host, Pressed(node_id(host, "button", "Clear 2 done")))
  assert_eq(row_texts(host), ["Compile it to MoonBit"])
  assert_true(find_node(host, "button", "Clear 2 done") is None)
  assert_true(
    find_node(host, "label", "Tick a task to complete it.") is Some(_),
  )
  assert_eq(host.text_of(27), Some("Rows disposed: 2"))
  // Remove the last task: the empty-state label appears in its own region.
  step(session, host, Pressed(node_id(host, "button", "Delete")))
  assert_eq(row_texts(host).length(), 0)
  assert_true(
    find_node(host, "label", "Nothing to do yet. Add your first task above.")
    is Some(_),
  )
  assert_eq(host.text_of(7), Some("0"))
  assert_eq(host.text_of(15), Some("[----------]"))
  assert_eq(session.stats().view_evals, 1)
  assert_eq(session.stats().full_commits, 0)
}

///|
test "Escape clears the draft through the window key handler" {
  let (session, host) = start()
  host.type_text(id_draft, "half-typed")
  pump(session)
  assert_eq(host.enabled_of(id_add), Some(true))
  host.press_key("Escape", 0)
  pump(session)
  assert_eq(host.text_of(id_draft), Some(""))
  assert_eq(host.enabled_of(id_add), Some(false))
}

///|
test "menu items run their handlers" {
  let (session, host) = start()
  step(session, host, MenuSelected(id_menu_clear))
  assert_eq(row_texts(host), [
    "Compile it to MoonBit", "Ship fine-grained bindings",
  ])
  assert_true(!session.is_finished())
  step(session, host, MenuSelected(id_menu_quit))
  assert_true(session.is_finished())
}

///|
test "the generated app reports no reactive errors" {
  let (session, host) = start()
  host.type_text(id_draft, "x")
  step(session, host, Pressed(id_add))
  step(session, host, Pressed(node_id(host, "button", "Delete")))
  assert_eq(session.runtime().reactive_errors(), [])
}

///|
test "the card, typography and button styles are mounted as visual patches" {
  let (session, host) = start()
  let light = @core.ThemePalette::of(Light)
  // The title: 24px bold in the text colour (a bind_visual_style binding).
  let title = host.visual_of(4).unwrap()
  assert_eq(title.font_size, Some(24.0))
  assert_eq(title.font_weight, Some(@core.FontWeight::Bold))
  assert_eq(title.color, Some(light.text))
  // The root column paints the surface; the stat cards are bordered cards.
  assert_eq(
    host.visual_of(id_root).unwrap().background_color,
    Some(light.surface),
  )
  let card = host.visual_of(6).unwrap()
  assert_eq(card.background_color, Some(light.card))
  assert_eq(card.border_color, Some(light.border))
  assert_eq(card.border_radius, 8.0)
  // The border colour agrees with the layout border width (no double count).
  assert_eq(host.border_width_of(6), Some(1.0))
  // The primary and danger buttons.
  let add = host.visual_of(id_add).unwrap()
  assert_eq(add.background_color, Some(light.accent))
  assert_eq(add.color, Some(light.on_accent))
  let delete = node_id(host, "button", "Delete")
  assert_eq(
    host.visual_of(delete).unwrap().background_color,
    Some(light.danger),
  )
  // The progress bar is monospace and muted.
  let progress = host.visual_of(15).unwrap()
  assert_eq(progress.font_family, Some("monospace"))
  assert_eq(progress.color, Some(light.muted))
  // Completed rows are muted, open ones use the text colour.
  let done = node_id(host, "checkbox", "Write the TSX compiler")
  let open = node_id(host, "checkbox", "Compile it to MoonBit")
  assert_eq(host.visual_of(done).unwrap().color, Some(light.muted))
  assert_eq(host.visual_of(open).unwrap().color, Some(light.text))
  // The active filter button is the accent, the others are cards.
  assert_eq(host.visual_of(20).unwrap().background_color, Some(light.accent))
  assert_eq(host.visual_of(21).unwrap().background_color, Some(light.card))
  // Mounting evaluated the view once and diffed nothing.
  assert_eq(session.stats().view_evals, 1)
  assert_eq(session.stats().full_commits, 0)
}

///|
test "switching light to dark restyles in place without relayout" {
  let (session, host) = start()
  let layouts = session.stats().layouts
  let measures = session.stats().measure_calls
  let n = host.batches.length()
  step(session, host, ThemeChanged(Dark))
  let dark = @core.ThemePalette::of(Dark)
  let patches = patches_since(host, n)
  // Only set-visual patches: nothing is created, removed, measured or moved.
  assert_true(patches.length() > 10)
  assert_true(patches.all(fn(p) { p.has_prefix("set-visual ") }))
  assert_eq(
    host.visual_of(id_root).unwrap().background_color,
    Some(dark.surface),
  )
  assert_eq(host.visual_of(4).unwrap().color, Some(dark.text))
  assert_eq(host.visual_of(id_add).unwrap().background_color, Some(dark.accent))
  let done = node_id(host, "checkbox", "Write the TSX compiler")
  assert_eq(host.visual_of(done).unwrap().color, Some(dark.muted))
  // The proof: no view evaluation, no tree diff, no layout, no measurement.
  let st = session.stats()
  assert_eq(st.view_evals, 1)
  assert_eq(st.full_commits, 0)
  assert_eq(st.layouts, layouts)
  assert_eq(st.measure_calls, measures)
  // And back again.
  step(session, host, ThemeChanged(Light))
  assert_eq(
    host.visual_of(id_root).unwrap().background_color,
    Some(@core.ThemePalette::of(Light).surface),
  )
  assert_eq(session.stats().full_commits, 0)
  assert_eq(session.stats().layouts, layouts)
}

///|
test "a row added in dark mode is styled with the dark palette" {
  let (session, host) = start()
  step(session, host, ThemeChanged(Dark))
  host.type_text(id_draft, "Water plants")
  pump(session)
  step(session, host, Pressed(id_add))
  let cb = node_id(host, "checkbox", "Water plants")
  let dark = @core.ThemePalette::of(Dark)
  assert_eq(host.visual_of(cb).unwrap().color, Some(dark.text))
  assert_eq(session.stats().view_evals, 1)
  assert_eq(session.stats().full_commits, 0)
}

///|
test "toggling a task re-mutes its label with a visual patch only" {
  let (session, host) = start()
  let cb = node_id(host, "checkbox", "Compile it to MoonBit")
  let light = @core.ThemePalette::of(Light)
  assert_eq(host.visual_of(cb).unwrap().color, Some(light.text))
  host.toggle(cb)
  pump(session)
  assert_eq(host.visual_of(cb).unwrap().color, Some(light.muted))
  assert_eq(session.stats().full_commits, 0)
}
