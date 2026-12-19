///|
/// RFC 6455 framing, portable and I/O free: frame encoding, an incremental
/// frame parser, message reassembly with the protocol's validity rules, the
/// `Sec-WebSocket-Accept` computation (SHA-1 + Base64) and close-code rules.
///
/// The native backends do their own framing in C (Linux) or get it from the
/// OS (macOS, Windows); this module is the executable specification they are
/// tested against (the loopback server in `net/testkit` speaks it) and what
/// `MockWebSocketClient` users can use to build wire-level fixtures.
/// The GUID of RFC 6455 section 1.3.
pub let ws_guid : String = "258EAFA5-E914-47DA-95CA-C5AB0DC85B11"

///|
/// Frame opcodes (RFC 6455 section 5.2).
#derive(Eq, Debug)
pub(all) enum WsOpcode {
  Continuation
  Text
  Binary
  Close
  Ping
  Pong
}

///|
pub fn WsOpcode::code(self : WsOpcode) -> Int32 {
  match self {
    Continuation => 0
    Text => 1
    Binary => 2
    Close => 8
    Ping => 9
    Pong => 10
  }
}

///|
pub fn WsOpcode::from_code(code : Int32) -> WsOpcode? {
  match code {
    0 => Some(Continuation)
    1 => Some(Text)
    2 => Some(Binary)
    8 => Some(Close)
    9 => Some(Ping)
    10 => Some(Pong)
    _ => None
  }
}

///|
pub fn WsOpcode::is_control(self : WsOpcode) -> Bool {
  self.code() >= 8
}

///|
/// One wire frame. `payload` is unmasked (the parser removes the mask).
#derive(Eq, Debug)
pub(all) struct WsFrame {
  fin : Bool
  opcode : WsOpcode
  masked : Bool
  payload : Bytes
}

///|
/// A violation of the protocol; `code` is the close code a peer should answer
/// with (1002 protocol error, 1007 invalid payload data, 1009 too big).
#derive(Eq, Debug)
pub(all) suberror WsProtocolError {
  WsProtocolError(code~ : Int32, message~ : String)
}

///|
fn proto_err(code : Int32, message : String) -> WsProtocolError {
  WsProtocolError(code~, message~)
}

///|
/// Encode one frame. A client MUST mask (`mask_key` of exactly 4 bytes), a
/// server MUST NOT (`None`). Payload lengths use the shortest form.
pub fn encode_frame(
  opcode : WsOpcode,
  payload : Bytes,
  fin~ : Bool = true,
  mask_key~ : Bytes? = None,
) -> Bytes {
  let n = payload.length()
  let buf : Array[Byte] = []
  let fin_bit = if fin { 0x80 } else { 0 }
  buf.push((fin_bit | opcode.code()).to_byte())
  let mask_bit = if mask_key is Some(_) { 0x80 } else { 0 }
  if n < 126 {
    buf.push((mask_bit | n).to_byte())
  } else if n < 65536 {
    buf.push((mask_bit | 126).to_byte())
    buf.push(((n >> 8) & 0xFF).to_byte())
    buf.push((n & 0xFF).to_byte())
  } else {
    buf.push((mask_bit | 127).to_byte())
    // payloads are below 2 GiB here, so the top four length bytes are zero
    for _ in 0..<4 {
      buf.push(0)
    }
    buf.push(((n >> 24) & 0xFF).to_byte())
    buf.push(((n >> 16) & 0xFF).to_byte())
    buf.push(((n >> 8) & 0xFF).to_byte())
    buf.push((n & 0xFF).to_byte())
  }
  match mask_key {
    Some(k) => {
      for i in 0..<4 {
        buf.push(k[i])
      }
      for i in 0..<n {
        buf.push((payload[i].to_int() ^ k[i % 4].to_int()).to_byte())
      }
    }
    None =>
      for i in 0..<n {
        buf.push(payload[i])
      }
  }
  Bytes::from_array(buf)
}

///|
/// The payload of a Close frame: big-endian status code followed by the UTF-8
/// reason. `code < 0` encodes an empty payload ("no status").
pub fn encode_close_payload(code : Int32, reason : String) -> Bytes {
  if code < 0 {
    return b""
  }
  let r = @utf8.encode(reason)
  let buf : Array[Byte] = [
    ((code >> 8) & 0xFF).to_byte(),
    (code & 0xFF).to_byte(),
  ]
  for b in r {
    buf.push(b)
  }
  Bytes::from_array(buf)
}

///|
/// Can an endpoint put this status code on the wire in a Close frame?
/// (1000-1003, 1007-1011, 3000-4999; never 1004, 1005, 1006, 1015.)
pub fn is_sendable_close_code(code : Int32) -> Bool {
  (code >= 1000 && code <= 1003) ||
  (code >= 1007 && code <= 1011) ||
  (code >= 3000 && code <= 4999)
}

///|
/// Is a status code received in a Close frame acceptable?
/// (Also allows 1012-1014, registered by IANA.)
pub fn is_valid_received_close_code(code : Int32) -> Bool {
  is_sendable_close_code(code) || (code >= 1012 && code <= 1014)
}

///|
/// Incremental frame parser: feed it bytes in any split, get complete frames.
///
/// `expect_masked = true` is the server side (every client frame must be
/// masked), `false` the client side (server frames must not be). Rejects
/// reserved bits, unknown opcodes, fragmented or oversized control frames,
/// non-minimal or too-large lengths and payloads above `max_payload`.
pub struct WsFrameParser {
  priv expect_masked : Bool
  priv max_payload : Int32
  priv mut buf : Bytes
  priv mut failed : Bool
}

///|
pub fn WsFrameParser::new(
  expect_masked~ : Bool,
  max_payload~ : Int32 = 16 * 1024 * 1024,
) -> WsFrameParser {
  { expect_masked, max_payload, buf: b"", failed: false, }
}

///|
/// Bytes buffered that do not yet form a complete frame.
pub fn WsFrameParser::pending(self : WsFrameParser) -> Int32 {
  self.buf.length()
}

///|
fn append_bytes(a : Bytes, b : Bytes) -> Bytes {
  if a.length() == 0 {
    return b
  }
  let out : Array[Byte] = Array(capacity=a.length() + b.length())
  for x in a {
    out.push(x)
  }
  for x in b {
    out.push(x)
  }
  Bytes::from_array(out)
}

///|
fn slice_bytes(b : Bytes, from : Int32, to : Int32) -> Bytes {
  Bytes::from_array(Array::makei(to - from, i => b[from + i]))
}

///|
pub fn WsFrameParser::feed(
  self : WsFrameParser,
  data : Bytes,
) -> Array[WsFrame] raise WsProtocolError {
  if self.failed {
    raise proto_err(1002, "parser already failed")
  }
  self.buf = append_bytes(self.buf, data)
  let out : Array[WsFrame] = []
  let mut pos = 0
  while true {
    let avail = self.buf.length() - pos
    if avail < 2 {
      break
    }
    let b0 = self.buf[pos].to_int()
    let b1 = self.buf[pos + 1].to_int()
    let fin = (b0 & 0x80) != 0
    if (b0 & 0x70) != 0 {
      self.failed = true
      raise proto_err(1002, "reserved bits set")
    }
    let opcode = match WsOpcode::from_code(b0 & 0x0F) {
      Some(o) => o
      None => {
        self.failed = true
        raise proto_err(1002, "unknown opcode \{b0 & 0x0F}")
      }
    }
    let masked = (b1 & 0x80) != 0
    if masked != self.expect_masked {
      self.failed = true
      raise proto_err(
        1002,
        if masked {
          "server frame must not be masked"
        } else {
          "client frame must be masked"
        },
      )
    }
    let len7 = b1 & 0x7F
    let mut hdr = 2
    let mut len = len7
    if len7 == 126 {
      if avail < 4 {
        break
      }
      len = (self.buf[pos + 2].to_int() << 8) | self.buf[pos + 3].to_int()
      if len < 126 {
        self.failed = true
        raise proto_err(1002, "non-minimal 16-bit length")
      }
      hdr = 4
    } else if len7 == 127 {
      if avail < 10 {
        break
      }
      if self.buf[pos + 2].to_int() != 0 ||
        self.buf[pos + 3].to_int() != 0 ||
        self.buf[pos + 4].to_int() != 0 ||
        self.buf[pos + 5].to_int() != 0 ||
        (self.buf[pos + 6].to_int() & 0x80) != 0 {
        self.failed = true
        raise proto_err(1009, "frame too large")
      }
      len = (self.buf[pos + 6].to_int() << 24) |
        (self.buf[pos + 7].to_int() << 16) |
        (self.buf[pos + 8].to_int() << 8) |
        self.buf[pos + 9].to_int()
      if len < 65536 {
        self.failed = true
        raise proto_err(1002, "non-minimal 64-bit length")
      }
      hdr = 10
    }
    if opcode.is_control() {
      if !fin {
        self.failed = true
        raise proto_err(1002, "fragmented control frame")
      }
      if len > 125 {
        self.failed = true
        raise proto_err(1002, "control frame payload too long")
      }
    }
    if len > self.max_payload {
      self.failed = true
      raise proto_err(1009, "frame payload exceeds \{self.max_payload} bytes")
    }
    let mask_len = if masked { 4 } else { 0 }
    if avail < hdr + mask_len + len {
      break
    }
    let body_at = pos + hdr + mask_len
    let payload : Bytes = if masked {
      let k0 = self.buf[pos + hdr].to_int()
      let k1 = self.buf[pos + hdr + 1].to_int()
      let k2 = self.buf[pos + hdr + 2].to_int()
      let k3 = self.buf[pos + hdr + 3].to_int()
      let key = [k0, k1, k2, k3]
      Bytes::from_array(
        Array::makei(len, i => {
          (self.buf[body_at + i].to_int() ^ key[i % 4]).to_byte()
        }),
      )
    } else {
      slice_bytes(self.buf, body_at, body_at + len)
    }
    out.push({ fin, opcode, masked, payload, })
    pos = body_at + len
  }
  if pos > 0 {
    self.buf = slice_bytes(self.buf, pos, self.buf.length())
  }
  out
}

///|
/// What reassembly produces: whole messages and control frames.
#derive(Eq, Debug)
pub(all) enum WsInbound {
  TextMsg(String)
  BinaryMsg(Bytes)
  PingFrame(Bytes)
  PongFrame(Bytes)
  /// `code < 0` when the Close frame had no status.
  CloseFrame(code~ : Int32, reason~ : String)
}

///|
/// Reassembles fragmented messages, validates UTF-8 of text messages and
/// close reasons, close codes and the continuation rules, and enforces
/// `max_message` across fragments.
pub struct WsAssembler {
  priv max_message : Int32
  priv mut kind : WsOpcode?
  priv parts : Array[Bytes]
  priv mut size : Int32
}

///|
pub fn WsAssembler::new(max_message~ : Int32 = 16 * 1024 * 1024) -> WsAssembler {
  { max_message, kind: None, parts: [], size: 0, }
}

///|
fn join_bytes(parts : Array[Bytes], size : Int32) -> Bytes {
  if parts.length() == 1 {
    return parts[0]
  }
  let out : Array[Byte] = Array(capacity=size)
  for p in parts {
    for b in p {
      out.push(b)
    }
  }
  Bytes::from_array(out)
}

///|
fn decode_strict(b : Bytes) -> String? {
  Some(@utf8.decode(b)) catch {
    _ => None
  }
}

///|
pub fn WsAssembler::push(
  self : WsAssembler,
  frame : WsFrame,
) -> WsInbound? raise WsProtocolError {
  match frame.opcode {
    Ping => Some(PingFrame(frame.payload))
    Pong => Some(PongFrame(frame.payload))
    Close => {
      let p = frame.payload
      if p.length() == 0 {
        return Some(CloseFrame(code=-1, reason=""))
      }
      if p.length() == 1 {
        raise proto_err(1002, "close payload of one byte")
      }
      let code = (p[0].to_int() << 8) | p[1].to_int()
      if !is_valid_received_close_code(code) {
        raise proto_err(1002, "invalid close code \{code}")
      }
      let reason = match decode_strict(slice_bytes(p, 2, p.length())) {
        Some(s) => s
        None => raise proto_err(1007, "close reason is not UTF-8")
      }
      Some(CloseFrame(code~, reason~))
    }
    Text | Binary => {
      if self.kind is Some(_) {
        raise proto_err(1002, "new data frame inside a fragmented message")
      }
      self.accept(frame)
    }
    Continuation => {
      if self.kind is None {
        raise proto_err(1002, "continuation without a message")
      }
      self.accept(frame)
    }
  }
}

///|
fn WsAssembler::accept(
  self : WsAssembler,
  frame : WsFrame,
) -> WsInbound? raise WsProtocolError {
  if frame.opcode != Continuation {
    self.kind = Some(frame.opcode)
  }
  self.size += frame.payload.length()
  if self.size > self.max_message {
    raise proto_err(1009, "message exceeds \{self.max_message} bytes")
  }
  self.parts.push(frame.payload)
  if !frame.fin {
    return None
  }
  let kind = self.kind.unwrap()
  let whole = join_bytes(self.parts, self.size)
  self.kind = None
  self.parts.clear()
  self.size = 0
  match kind {
    Text =>
      match decode_strict(whole) {
        Some(s) => Some(TextMsg(s))
        None => raise proto_err(1007, "text message is not valid UTF-8")
      }
    _ => Some(BinaryMsg(whole))
  }
}

///|
/// Base64 (RFC 4648, with padding).
pub fn base64_encode(data : Bytes) -> String {
  let alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
  let sb = StringBuilder()
  let n = data.length()
  let mut i = 0
  while i < n {
    let b0 = data[i].to_int()
    let b1 = if i + 1 < n { data[i + 1].to_int() } else { 0 }
    let b2 = if i + 2 < n { data[i + 2].to_int() } else { 0 }
    let v = (b0 << 16) | (b1 << 8) | b2
    sb.write_char(alphabet[(v >> 18) & 63].unsafe_to_char())
    sb.write_char(alphabet[(v >> 12) & 63].unsafe_to_char())
    sb.write_char(
      if i + 1 < n {
        alphabet[(v >> 6) & 63].unsafe_to_char()
      } else {
        '='
      },
    )
    sb.write_char(
      if i + 2 < n {
        alphabet[v & 63].unsafe_to_char()
      } else {
        '='
      },
    )
    i += 3
  }
  sb.to_string()
}

///|
fn rotl(x : UInt32, n : Int32) -> UInt32 {
  (x << n) | (x >> (32 - n))
}

///|
/// SHA-1 (FIPS 180-4). Only used for `Sec-WebSocket-Accept`; not for security.
pub fn sha1(data : Bytes) -> Bytes {
  let mut h0 : UInt32 = 0x67452301U
  let mut h1 : UInt32 = 0xEFCDAB89U
  let mut h2 : UInt32 = 0x98BADCFEU
  let mut h3 : UInt32 = 0x10325476U
  let mut h4 : UInt32 = 0xC3D2E1F0U
  let n = data.length()
  let padded : Array[Byte] = Array(capacity=n + 72)
  for b in data {
    padded.push(b)
  }
  padded.push(0x80)
  while padded.length() % 64 != 56 {
    padded.push(0)
  }
  let bits = n.to_int64() * 8L
  for i in 0..<8 {
    padded.push(((bits >> (56 - 8 * i)) & 0xFFL).to_int().to_byte())
  }
  let w : Array[UInt32] = Array::make(80, 0U)
  let mut off = 0
  while off < padded.length() {
    for i in 0..<16 {
      w[i] = (padded[off + 4 * i].to_uint() << 24) |
        (padded[off + 4 * i + 1].to_uint() << 16) |
        (padded[off + 4 * i + 2].to_uint() << 8) |
        padded[off + 4 * i + 3].to_uint()
    }
    for i in 16..<80 {
      w[i] = rotl(w[i - 3] ^ w[i - 8] ^ w[i - 14] ^ w[i - 16], 1)
    }
    let mut a = h0
    let mut b = h1
    let mut c = h2
    let mut d = h3
    let mut e = h4
    for i in 0..<80 {
      let (f, k) : (UInt32, UInt32) = if i < 20 {
        ((b & c) | ((b ^ 0xFFFFFFFFU) & d), 0x5A827999U)
      } else if i < 40 {
        (b ^ c ^ d, 0x6ED9EBA1U)
      } else if i < 60 {
        ((b & c) | (b & d) | (c & d), 0x8F1BBCDCU)
      } else {
        (b ^ c ^ d, 0xCA62C1D6U)
      }
      let t = rotl(a, 5) + f + e + k + w[i]
      e = d
      d = c
      c = rotl(b, 30)
      b = a
      a = t
    }
    h0 = h0 + a
    h1 = h1 + b
    h2 = h2 + c
    h3 = h3 + d
    h4 = h4 + e
    off += 64
  }
  let out : Array[Byte] = []
  for h in [h0, h1, h2, h3, h4] {
    out.push((h >> 24).to_byte())
    out.push(((h >> 16) & 0xFFU).to_byte())
    out.push(((h >> 8) & 0xFFU).to_byte())
    out.push((h & 0xFFU).to_byte())
  }
  Bytes::from_array(out)
}

///|
/// `Sec-WebSocket-Accept` for a `Sec-WebSocket-Key` value (RFC 6455 section 4.2.2).
pub fn ws_accept_key(key : String) -> String {
  base64_encode(sha1(@utf8.encode(key + ws_guid)))
}
