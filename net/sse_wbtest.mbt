///|
fn ev(data : String) -> SseEvent {
  { event: "message", data, id: None, retry: None, }
}

///|
fn feed_all(p : SseParser, parts : Array[Bytes]) -> Array[SseEvent] {
  let out = []
  for c in parts {
    for e in p.feed(c) {
      out.push(e)
    }
  }
  out
}

///|
test "basic events and line endings" {
  let p = SseParser::new()
  let got = feed_all(p, [b"data: one\n\ndata: two\r\n\r\ndata: three\r\r"])
  assert_eq(got, [ev("one"), ev("two"), ev("three")])
}

///|
test "multi-line data, event type, id, retry" {
  let p = SseParser::new()
  let got = feed_all(p, [
    b"event: tick\nid: 7\nretry: 1500\ndata: a\ndata: b\ndata\ndata: c\n\n",
  ])
  assert_eq(got, [
    { event: "tick", data: "a\nb\n\nc", id: Some("7"), retry: Some(1500), },
  ])
  assert_eq(p.last_event_id(), "7")
  assert_eq(p.retry_ms(), Some(1500))
  // the event type resets between events; the sticky id stays on the parser
  let got2 = feed_all(p, [b"data: x\n\n"])
  assert_eq(got2, [ev("x")])
  assert_eq(p.last_event_id(), "7")
}

///|
test "comments, unknown fields, empty events and the space rule" {
  let p = SseParser::new()
  let got = feed_all(p, [
    b": heartbeat\n\n", // comment only: nothing dispatched
     b"foo: bar\n\n", // unknown field: nothing dispatched
     b"event: ignored\n\n", // event type but no data: nothing dispatched
     b"data:  two spaces\n\n", // only ONE leading space is stripped
     b"data:\n\n", // empty data still dispatches
     b"data:nospace\n\n", b"retry: abc\ndata: bad retry\n\n", b"id: a\x00b\ndata: nul id\n\n",
  ])
  assert_eq(got, [
    ev(" two spaces"),
    ev(""),
    ev("nospace"),
    ev("bad retry"),
    ev("nul id"),
  ])
}

///|
test "every possible split of a stream yields the same events" {
  let text =
    #|: hi
    #|event: greet
    #|id: 1
    #|data: héllo 🌙 wörld
    #|data: line two
    #|
    #|data: second
    #|retry: 250
    #|
    #|
  let whole = text.replace_all(old="\n", new="\r\n") // CRLF stresses the CR/LF split
  let bytes = @utf8.encode(whole)
  let expected = feed_all(SseParser::new(), [bytes])
  assert_eq(expected.length(), 2)
  assert_eq(expected[0].data, "héllo 🌙 wörld\nline two")
  assert_eq(expected[0].event, "greet")
  assert_eq(expected[1].retry, Some(250))
  for cut in 0..<bytes.length() {
    let a = bytes[:cut].to_owned()
    let b = bytes[cut:].to_owned()
    assert_eq(feed_all(SseParser::new(), [a, b]), expected)
  }
  // and one byte at a time
  let singles = []
  for i in 0..<bytes.length() {
    singles.push(bytes[i:i + 1].to_owned())
  }
  assert_eq(feed_all(SseParser::new(), singles), expected)
}

///|
test "bom, bare CR and a CRLF split across chunks" {
  let p = SseParser::new()
  let got = feed_all(p, [
    b"\xEF\xBB\xBFdata: bom\r", b"\n\r", b"\ndata: next\r", b"\r",
  ])
  assert_eq(got, [ev("bom"), ev("next")])
}

///|
test "finish discards an incomplete event unless asked to flush" {
  let p = SseParser::new()
  assert_eq(feed_all(p, [b"data: done\n\ndata: part"]), [ev("done")])
  assert_eq(p.finish(), [])
  let q = SseParser::new()
  ignore(feed_all(q, [b"data: a\ndata: tail"]))
  assert_eq(q.finish(flush_incomplete=true), [ev("a\ntail")])
  let r = SseParser::new()
  ignore(feed_all(r, [b"data: a\n"]))
  assert_eq(r.finish(flush_incomplete=true), [ev("a")])
  assert_eq(SseParser::new().finish(flush_incomplete=true), [])
}
