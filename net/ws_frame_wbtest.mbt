///|
fn hex(b : Bytes) -> String {
  let digits = "0123456789abcdef"
  let sb = StringBuilder()
  for x in b {
    sb.write_char(digits[x.to_int() >> 4].unsafe_to_char())
    sb.write_char(digits[x.to_int() & 15].unsafe_to_char())
  }
  sb.to_string()
}

///|
fn from_hex(s : String) -> Bytes {
  let out : Array[Byte] = []
  let val = (c : Int32) => if c >= 97 { c - 87 } else { c - 48 }
  let mut i = 0
  while i + 1 < s.length() {
    out.push((val(s[i].to_int()) * 16 + val(s[i + 1].to_int())).to_byte())
    i += 2
  }
  Bytes::from_array(out)
}

///|
test "sha1 and accept key match the published vectors" {
  assert_eq(hex(sha1(b"abc")), "a9993e364706816aba3e25717850c26c9cd0d89d")
  assert_eq(hex(sha1(b"")), "da39a3ee5e6b4b0d3255bfef95601890afd80709")
  assert_eq(
    hex(sha1(@utf8.encode("The quick brown fox jumps over the lazy dog"))),
    "2fd4e1c67a2d28fced849ee1bb76e7391b93eb12",
  )
  // 56 bytes: the padding spills into a second block
  assert_eq(
    hex(
      sha1(
        @utf8.encode("abcdbcdecdefdefgefghfghighijhijkijkljklmklmnlmnomnopnopq"),
      ),
    ),
    "84983e441c3bd26ebaae4aa1f95129e5e54670f1",
  )
  // RFC 6455 section 1.3
  assert_eq(
    ws_accept_key("dGhlIHNhbXBsZSBub25jZQ=="),
    "s3pPLMBiTxaQ9kYGzzhZRbK+xOo=",
  )
}

///|
test "base64" {
  assert_eq(base64_encode(b""), "")
  assert_eq(base64_encode(b"f"), "Zg==")
  assert_eq(base64_encode(b"fo"), "Zm8=")
  assert_eq(base64_encode(b"foo"), "Zm9v")
  assert_eq(base64_encode(b"foobar"), "Zm9vYmFy")
}

///|
test "encode: the RFC 6455 section 5.7 examples" {
  // unmasked text "Hello"
  assert_eq(hex(encode_frame(Text, b"Hello")), "810548656c6c6f")
  // masked text "Hello"
  assert_eq(
    hex(encode_frame(Text, b"Hello", mask_key=Some(from_hex("37fa213d")))),
    "818537fa213d7f9f4d5158",
  )
  // fragmented "Hel" + "lo"
  assert_eq(hex(encode_frame(Text, b"Hel", fin=false)), "010348656c")
  assert_eq(hex(encode_frame(Continuation, b"lo")), "80026c6f")
  // ping and masked pong
  assert_eq(hex(encode_frame(Ping, b"Hello")), "890548656c6c6f")
  assert_eq(
    hex(encode_frame(Pong, b"Hello", mask_key=Some(from_hex("37fa213d")))),
    "8a8537fa213d7f9f4d5158",
  )
}

///|
test "encode: 16-bit and 64-bit lengths" {
  let b256 = encode_frame(Binary, Bytes::make(256, b'x'))
  assert_eq(hex(slice_bytes(b256, 0, 4)), "827e0100")
  assert_eq(b256.length(), 4 + 256)
  let b64k = encode_frame(Binary, Bytes::make(65536, b'x'))
  assert_eq(hex(slice_bytes(b64k, 0, 10)), "827f0000000000010000")
  let b125 = encode_frame(Binary, Bytes::make(125, b'x'))
  assert_eq(hex(slice_bytes(b125, 0, 2)), "827d")
  let b126 = encode_frame(Binary, Bytes::make(126, b'x'))
  assert_eq(hex(slice_bytes(b126, 0, 4)), "827e007e")
}

///|
test "parse: examples round-trip, in any split" {
  let wire = from_hex("818537fa213d7f9f4d5158")
  // server side (expects masked), one byte at a time
  let p = WsFrameParser::new(expect_masked=true)
  let frames = []
  for i in 0..<wire.length() {
    for f in p.feed(slice_bytes(wire, i, i + 1)) {
      frames.push(f)
    }
  }
  assert_eq(frames.length(), 1)
  assert_eq(frames[0].opcode, Text)
  assert_true(frames[0].fin)
  assert_true(frames[0].masked)
  assert_eq(frames[0].payload, b"Hello")
  assert_eq(p.pending(), 0)
}

///|
test "parse: several frames in one chunk, large lengths" {
  let big = Bytes::make(70000, b'z')
  let wire = [
    encode_frame(Text, b"a"),
    encode_frame(Binary, big),
    encode_frame(Ping, b"p"),
  ]
  let all : Array[Byte] = []
  for w in wire {
    for x in w {
      all.push(x)
    }
  }
  let p = WsFrameParser::new(expect_masked=false)
  let frames = p.feed(Bytes::from_array(all))
  assert_eq(frames.length(), 3)
  assert_eq(frames[1].payload.length(), 70000)
  assert_eq(frames[2].opcode, Ping)
}

///|
test "parse: protocol violations" {
  let bad = (wire : String, server : Bool) => {
    let p = WsFrameParser::new(expect_masked=server)
    try {
      ignore(p.feed(from_hex(wire)))
      -1
    } catch {
      WsProtocolError(code~, ..) => code
    }
  }
  // reserved bit (RSV1)
  assert_eq(bad("c10161", false), 1002)
  // unknown opcode 3
  assert_eq(bad("830161", false), 1002)
  // server frame masked / client frame unmasked
  assert_eq(bad("818161000000" + "00", false), 1002)
  assert_eq(bad("810161", true), 1002)
  // fragmented ping
  assert_eq(bad("090161", false), 1002)
  // control frame with a 126-byte payload
  assert_eq(bad("897e007e", false), 1002)
  // non-minimal 16-bit length (5 sent as 126)
  assert_eq(bad("817e0005", false), 1002)
  // 64-bit length with the high bit set
  assert_eq(bad("817f8000000000000000", false), 1009)
  // non-minimal 64-bit length
  assert_eq(bad("817f0000000000000100", false), 1002)
}

///|
test "parse: max payload" {
  let p = WsFrameParser::new(expect_masked=false, max_payload=10)
  let r = try {
    ignore(p.feed(encode_frame(Binary, Bytes::make(11, b'x'))))
    -1
  } catch {
    WsProtocolError(code~, ..) => code
  }
  assert_eq(r, 1009)
  // a parser that failed stays failed
  let again = try {
    ignore(p.feed(b""))
    -1
  } catch {
    WsProtocolError(code~, ..) => code
  }
  assert_eq(again, 1002)
}

///|
fn assemble(
  frames : Array[WsFrame],
  max~ : Int32 = 1000000,
) -> Array[WsInbound] raise WsProtocolError {
  let a = WsAssembler::new(max_message=max)
  let out = []
  for f in frames {
    if a.push(f) is Some(m) {
      out.push(m)
    }
  }
  out
}

///|
fn fr(op : WsOpcode, payload : Bytes, fin~ : Bool = true) -> WsFrame {
  { fin, opcode: op, masked: false, payload, }
}

///|
fn perr(f : () -> Unit raise WsProtocolError) -> Int32 {
  try {
    f()
    -1
  } catch {
    WsProtocolError(code~, ..) => code
  }
}

///|
test "assemble: fragments, interleaved control frames" {
  let out = assemble([
    fr(Text, b"Hel", fin=false),
    fr(Ping, b"p"),
    fr(Continuation, b"l", fin=false),
    fr(Continuation, b"o"),
    fr(Binary, b"\x01\x02"),
    fr(Pong, b"q"),
  ])
  assert_eq(out, [
    PingFrame(b"p"),
    TextMsg("Hello"),
    BinaryMsg(b"\x01\x02"),
    PongFrame(b"q"),
  ])
}

///|
test "assemble: UTF-8 split across fragments is fine, bad UTF-8 is 1007" {
  // "é" = C3 A9, split between fragments
  let ok = assemble([fr(Text, b"h\xC3", fin=false), fr(Continuation, b"\xA9!")])
  assert_eq(ok, [TextMsg("h\u{e9}!")])
  assert_eq(perr(() => ignore(assemble([fr(Text, b"\xFF\xFE")]))), 1007)
  // a truncated sequence at the end of the message
  assert_eq(perr(() => ignore(assemble([fr(Text, b"ab\xC3")]))), 1007)
  // binary is never validated
  assert_eq(assemble([fr(Binary, b"\xFF\xFE")]), [BinaryMsg(b"\xFF\xFE")])
}

///|
test "assemble: continuation rules and message cap" {
  assert_eq(perr(() => ignore(assemble([fr(Continuation, b"x")]))), 1002)
  assert_eq(
    perr(() => ignore(assemble([fr(Text, b"a", fin=false), fr(Text, b"b")]))),
    1002,
  )
  assert_eq(
    perr(() => {
      ignore(
        assemble(
          [
            fr(Binary, Bytes::make(6, b'x'), fin=false),
            fr(Continuation, Bytes::make(6, b'x')),
          ],
          max=10,
        ),
      )
    }),
    1009,
  )
  assert_eq(assemble([fr(Binary, Bytes::make(10, b'x'))], max=10).length(), 1)
}

///|
test "assemble: close frames" {
  assert_eq(assemble([fr(Close, b"")]), [CloseFrame(code=-1, reason="")])
  assert_eq(assemble([fr(Close, encode_close_payload(1000, "bye"))]), [
    CloseFrame(code=1000, reason="bye"),
  ])
  // one-byte payload, reserved codes, bad reason
  assert_eq(perr(() => ignore(assemble([fr(Close, b"\x03")]))), 1002)
  assert_eq(
    perr(() => ignore(assemble([fr(Close, encode_close_payload(1005, ""))]))),
    1002,
  )
  assert_eq(
    perr(() => ignore(assemble([fr(Close, encode_close_payload(999, ""))]))),
    1002,
  )
  assert_eq(perr(() => ignore(assemble([fr(Close, b"\x03\xe8\xFF")]))), 1007)
  assert_eq(assemble([fr(Close, encode_close_payload(4000, "app"))]), [
    CloseFrame(code=4000, reason="app"),
  ])
}

///|
test "close code rules" {
  for c in [1000, 1001, 1002, 1003, 1007, 1008, 1009, 1010, 1011, 3000, 4999] {
    assert_true(is_sendable_close_code(c))
  }
  for c in [0, 999, 1004, 1005, 1006, 1012, 1015, 2999, 5000] {
    assert_false(is_sendable_close_code(c))
  }
  assert_true(is_valid_received_close_code(1012))
  assert_false(is_valid_received_close_code(1006))
}

///|
test "close payload encoding" {
  assert_eq(hex(encode_close_payload(1000, "ok")), "03e86f6b")
  assert_eq(encode_close_payload(-1, "ignored"), b"")
}
