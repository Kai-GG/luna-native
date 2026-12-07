///|
test "the memory host enforces the contract" {
  let h = MemoryHost::new()
  // The window takes one root; a child needs a container parent that exists.
  assert_false(Host::apply(h, [Create(1, 5, 0, "column", "")]))
  let h = MemoryHost::new()
  assert_false(Host::apply(h, [Create(0, 0, 0, "column", "")]))
  let h = MemoryHost::new()
  assert_false(Host::apply(h, [Create(1, 0, 0, "slider", "")]))
  let h = MemoryHost::new()
  assert_false(Host::apply(h, [Create(1, 0, 0, "label", "a\u{0}")]))
  let h = MemoryHost::new()
  assert_false(
    Host::apply(h, [
      Create(1, 0, 0, "label", "a"),
      Create(2, 1, 0, "label", "b"),
    ]),
  )
  let h = MemoryHost::new()
  assert_true(
    Host::apply(h, [
      Create(1, 0, 0, "column", ""),
      Create(2, 1, 0, "label", "b"),
    ]),
  )
  assert_false(Host::apply(h, [Create(2, 1, 0, "label", "dup")]))
  assert_false(Host::apply(h, [Create(3, 0, 0, "column", "")]))
  assert_false(Host::apply(h, [SetText(1, "containers have no text")]))
  assert_false(Host::apply(h, [SetText(9, "missing")]))
  assert_false(Host::apply(h, [Remove(9)]))
}

///|
test "remove deletes a whole subtree and frees the IDs" {
  let h = MemoryHost::new()
  assert_true(
    Host::apply(h, [
      Create(1, 0, 0, "column", ""),
      Create(2, 1, 0, "row", ""),
      Create(3, 2, 0, "button", "x"),
    ]),
  )
  assert_eq(h.node_count(), 3)
  assert_true(Host::apply(h, [Remove(2)]))
  assert_eq(h.node_count(), 1)
  assert_true(Host::apply(h, [Create(3, 1, 0, "label", "again")]))
  assert_eq(h.dump(), "column#1\n  label#3 \"again\"\n")
}

///|
test "events are delivered in order and the script ends with Closed" {
  let h = MemoryHost::new()
  h.push_event(Pressed(3))
  h.push_resize(10, 20)
  assert_eq(Host::next_event(h), Pressed(3))
  assert_eq(Host::viewport(h), (360, 240))
  assert_eq(Host::next_event(h), Resized)
  assert_eq(Host::viewport(h), (10, 20))
  assert_eq(Host::next_event(h), Closed)
}

///|
test "the trace host forwards and reports in a stable format" {
  let lines : Array[String] = []
  let mem = MemoryHost::new()
  mem.push_event(Pressed(3))
  let host = TracingHost::new(mem, fn(s) { lines.push(s) })
  assert_true(Host::apply(host, [Create(1, 0, 0, "label", "q\"x\n")]))
  assert_eq(Host::next_event(host), Pressed(3))
  assert_true(Host::place(host, [{ id: 1, x: 0, y: 1, width: 2, height: 3, }]))
  Host::close(host)
  assert_eq(lines, [
    "luna: patch create id=1 parent=0 index=0 kind=label text=\"q\\\"x\\n\"", "luna: event pressed id=3",
    "luna: frame id=1 x=0 y=1 w=2 h=3", "luna: close",
  ])
  assert_eq(Host::protocol_version(host), protocol_version)
  assert_eq(format_event(TextChanged(4, "hi")), "text-changed id=4 text=\"hi\"")
  assert_eq(format_patch(Remove(7)), "remove id=7")
}
