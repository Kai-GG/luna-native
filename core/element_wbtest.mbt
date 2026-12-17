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
      kind: "bogus",
      text: "",
      children: [],
      style: Style::new(),
      checked: false,
      enabled: true,
      cursor: "",
      ext: default_ext,
    }),
    Err(UnknownKind(1, "bogus")),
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
      ext: default_ext,
    }),
    Err(LeafHasChildren(1)),
  )
  assert_eq(validate(label(1, "a\u{0}b")), Err(TextHasNul(1)))
  assert_eq(
    validate(label(1, "a", style=Style::tall(-1))),
    Err(NegativeStyle(1)),
  )
  assert_eq(
    validate(label(1, "a", style={ ..Style::new(), padding: edges_all(-2.0), })),
    Err(NegativeStyle(1)),
  )
  assert_eq(
    validate(label(1, "a", style={ ..Style::new(), border: edges_all(-1.0), })),
    Err(NegativeStyle(1)),
  )
  assert_eq(
    validate(label(1, "a", style={ ..Style::new(), gap: gap_all(-4.0), })),
    Err(NegativeStyle(1)),
  )
  assert_eq(
    validate(label(1, "a", style={ ..Style::new(), aspect_ratio: Some(0.0), })),
    Err(NegativeStyle(1)),
  )
  // Negative margins and insets are valid CSS.
  assert_eq(
    validate(
      label(1, "a", style={
        ..Style::new(),
        margin: margin_all(-4.0),
        inset: { left: lpa_px(-2.0), right: Auto, top: Auto, bottom: Auto, },
      }),
    ),
    Ok(()),
  )
}

///|
test "with_text changes one node and shares the rest" {
  let t = with_text(sample(), 5, "typed")
  assert_eq(t.children[1].children[1].text, "typed")
  assert_eq(t.children[0].text, "a")
  assert_eq(with_text(sample(), 99, "nothing"), sample())
}
