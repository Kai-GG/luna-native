///|
fn sample() -> Element {
  column(1, [label(2, "a"), row(3, [button(4, "b"), input(5, "c")])])
}

///|
test "a valid tree passes validation" {
  assert_eq(validate(sample()), Ok(()))
}

///|
test "validation rejects each broken invariant" {
  assert_eq(validate(label(0, "x")), Err(InvalidId(0)))
  assert_eq(validate(label(-4, "x")), Err(InvalidId(-4)))
  assert_eq(
    validate(column(1, [label(2, "a"), label(2, "b")])),
    Err(DuplicateId(2)),
  )
  assert_eq(
    validate(column(1, [label(2, "a"), row(3, [label(2, "b")])])),
    Err(DuplicateId(2)),
  )
  assert_eq(
    validate({
      id: 1,
      kind: "slider",
      text: "",
      children: [],
      style: Style::new(),
      checked: false,
      enabled: true,
      cursor: "",
    }),
    Err(UnknownKind(1, "slider")),
  )
  assert_eq(
    validate({
      id: 1,
      kind: "label",
      text: "",
      children: [label(2, "x")],
      style: Style::new(),
      checked: false,
      enabled: true,
      cursor: "",
    }),
    Err(LeafHasChildren(1)),
  )
  assert_eq(validate(label(1, "a\u{0}b")), Err(TextHasNul(1)))
  assert_eq(
    validate(label(1, "a", style=Style::tall(-1))),
    Err(NegativeStyle(1)),
  )
}

///|
test "with_text changes one node and shares the rest" {
  let t = with_text(sample(), 5, "typed")
  assert_eq(t.children[1].children[1].text, "typed")
  assert_eq(t.children[0].text, "a")
  assert_eq(with_text(sample(), 99, "nothing"), sample())
}
