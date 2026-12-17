///|
/// A parsed `http`/`https` URL, normalised the way every backend receives it:
/// lower-case scheme and host, an explicit port, a non-empty path, non-ASCII
/// path and query bytes percent-encoded, no fragment (it is never sent) and no
/// user-info (put credentials in an `Authorization` header instead).
pub struct Url {
  scheme : String
  /// Lower-case; IPv6 literals keep their brackets.
  host : String
  /// The explicit port, or 80 / 443 by default.
  port : Int32
  /// Always starts with `/`.
  path : String
  /// Without the leading `?`.
  query : String?
}

///|
fn default_port(scheme : String) -> Int32 {
  if scheme == "https" {
    443
  } else {
    80
  }
}

///|
/// The URL as it is sent: the port is omitted when it is the scheme default.
pub fn Url::to_string(self : Url) -> String {
  let port = if self.port == default_port(self.scheme) {
    ""
  } else {
    ":\{self.port}"
  }
  let query = match self.query {
    Some(q) => "?\{q}"
    None => ""
  }
  "\{self.scheme}://\{self.host}\{port}\{self.path}\{query}"
}

///|
pub impl Show for Url with fn output(self, logger) {
  logger.write_string(self.to_string())
}

///|
/// True when both URLs have the same scheme, host and port: the origin that
/// credentials must not leave.
pub fn Url::same_origin(self : Url, other : Url) -> Bool {
  self.scheme == other.scheme &&
  self.host == other.host &&
  self.port == other.port
}

///|
fn is_bad_char(c : Char) -> Bool {
  c.to_int() <= 0x20 || c.to_int() == 0x7f
}

///|
fn is_scheme_start(c : Char) -> Bool {
  (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z')
}

///|
fn is_scheme_char(c : Char) -> Bool {
  is_scheme_start(c) ||
  (c >= '0' && c <= '9') ||
  c == '+' ||
  c == '-' ||
  c == '.'
}

///|
/// The length of a leading `scheme:` (including the colon), or 0 if the text
/// does not start with a scheme.
fn scheme_prefix_len(s : String) -> Int32 {
  let mut i = 0
  for c in s {
    if i == 0 {
      if !is_scheme_start(c) {
        return 0
      }
    } else if c == ':' {
      return i + 1
    } else if !is_scheme_char(c) {
      return 0
    }
    i += 1
  }
  0
}

///|
fn hex_digit(n : Int32) -> Char {
  if n < 10 {
    (48 + n).unsafe_to_char()
  } else {
    (55 + n).unsafe_to_char()
  }
}

///|
/// Percent-encode every non-ASCII character (as UTF-8) and nothing else.
fn encode_non_ascii(s : String) -> String {
  let mut plain = true
  for c in s {
    if c.to_int() >= 0x80 {
      plain = false
    }
  }
  if plain {
    return s
  }
  let sb = StringBuilder()
  for c in s {
    if c.to_int() < 0x80 {
      sb.write_char(c)
    } else {
      for b in @utf8.encode(c.to_string()) {
        sb.write_char('%')
        sb.write_char(hex_digit(b.to_int() / 16))
        sb.write_char(hex_digit(b.to_int() % 16))
      }
    }
  }
  sb.to_string()
}

///|
fn is_host_char(c : Char) -> Bool {
  (c >= 'a' && c <= 'z') ||
  (c >= '0' && c <= '9') ||
  c == '-' ||
  c == '.' ||
  c == '_'
}

///|
fn valid_host(host : String) -> Bool {
  if host.length() == 0 {
    return false
  }
  if host.has_prefix("[") {
    if !host.has_suffix("]") || host.length() < 3 {
      return false
    }
    for c in host[1:host.length() - 1] {
      if !((c >= '0' && c <= '9') ||
        (c >= 'a' && c <= 'f') ||
        c == ':' ||
        c == '.') {
        return false
      }
    }
    return true
  }
  for c in host {
    if !is_host_char(c) {
      return false
    }
  }
  true
}

///|
fn parse_port(s : String) -> Int32? {
  if s.length() == 0 || s.length() > 5 {
    return None
  }
  let mut n = 0
  for c in s {
    if c < '0' || c > '9' {
      return None
    }
    n = n * 10 + (c.to_int() - 48)
  }
  if n < 1 || n > 65535 {
    None
  } else {
    Some(n)
  }
}

///|
/// Split `authority` into `(host, port_text)`; `None` if it is malformed
/// (user-info, a bad IPv6 literal, a stray colon).
fn split_authority(authority : String) -> (String, String?)? {
  if authority.contains("@") {
    return None
  }
  if authority.has_prefix("[") {
    match authority.find("]") {
      Some(end) => {
        let host = authority[:end + 1].to_owned()
        let rest = authority[end + 1:].to_owned()
        if rest.length() == 0 {
          Some((host, None))
        } else if rest.has_prefix(":") {
          Some((host, Some(rest[1:].to_owned())))
        } else {
          None
        }
      }
      None => None
    }
  } else {
    match authority.find(":") {
      Some(i) => {
        let host = authority[:i].to_owned()
        let port = authority[i + 1:].to_owned()
        if port.contains(":") {
          None
        } else {
          Some((host, Some(port)))
        }
      }
      None => Some((authority, None))
    }
  }
}

///|
/// Split `rest` (everything after the authority, fragment already removed)
/// into path and query.
fn split_path_query(rest : String) -> (String, String?) {
  match rest.find("?") {
    Some(i) =>
      (rest[:i].to_owned(), Some(encode_non_ascii(rest[i + 1:].to_owned())))
    None => (rest, None)
  }
}

///|
fn strip_fragment(s : String) -> String {
  match s.find("#") {
    Some(i) => s[:i].to_owned()
    None => s
  }
}

///|
/// Parse an absolute `http`/`https` URL.
///
/// Raises `InvalidUrl` for malformed text (whitespace or control characters,
/// no authority, empty host, user-info, a bad port) and `UnsupportedScheme`
/// for any scheme other than `http` and `https`.
pub fn Url::parse(text : String) -> Url raise HttpError {
  for c in text {
    if is_bad_char(c) {
      raise InvalidUrl
    }
  }
  let text = strip_fragment(text)
  let n = scheme_prefix_len(text)
  if n == 0 {
    raise InvalidUrl
  }
  let scheme = text[:n - 1].to_lower().to_owned()
  if scheme != "http" && scheme != "https" {
    raise UnsupportedScheme
  }
  let after = text[n:].to_owned()
  if !after.has_prefix("//") {
    raise InvalidUrl
  }
  let after = after[2:].to_owned()
  let mut end = after.length()
  for i, c in after {
    if c == '/' || c == '?' {
      end = i
      break
    }
  }
  let authority = after[:end].to_owned()
  let rest = after[end:].to_owned()
  guard split_authority(authority) is Some((host, port_text)) else {
    raise InvalidUrl
  }
  let host = host.to_lower()
  if !valid_host(host) {
    raise InvalidUrl
  }
  let port = match port_text {
    None | Some("") => default_port(scheme)
    Some(p) =>
      match parse_port(p) {
        Some(v) => v
        None => raise InvalidUrl
      }
  }
  let (path, query) = split_path_query(rest)
  let path = if path.length() == 0 { "/" } else { encode_non_ascii(path) }
  { scheme, host, port, path: remove_dot_segments(path), query, }
}

///|
/// RFC 3986 section 5.2.4 on an absolute path (one that starts with `/`).
fn remove_dot_segments(path : String) -> String {
  let segments : Array[String] = []
  let parts = path.split("/").map(s => s.to_owned()).collect()
  let last = parts.length() - 1
  for i, seg in parts {
    if i == 0 {
      continue
    }
    if seg == ".." {
      if segments.length() > 0 {
        ignore(segments.pop())
      }
      if i == last {
        segments.push("")
      }
    } else if seg == "." {
      if i == last {
        segments.push("")
      }
    } else {
      segments.push(seg)
    }
  }
  "/" + segments.join("/")
}

///|
/// Resolve a `Location`-style reference against `base` (RFC 3986 section 5):
/// an absolute URL, `//host/path`, `/path?query`, `?query`, `#fragment`, or a
/// relative path with `.` / `..` segments. The result is normalised like
/// `Url::parse` and never has a fragment.
///
/// Raises `InvalidUrl` / `UnsupportedScheme` exactly as `Url::parse` does, so
/// a redirect to `ftp://` or `javascript:` is refused.
pub fn Url::resolve(base : Url, reference : String) -> Url raise HttpError {
  let reference = reference.trim(chars=" \t").to_owned()
  for c in reference {
    if is_bad_char(c) {
      raise InvalidUrl
    }
  }
  let reference = strip_fragment(reference)
  if reference.length() == 0 {
    return base
  }
  if reference.has_prefix("//") {
    return Url::parse("\{base.scheme}:\{reference}")
  }
  if scheme_prefix_len(reference) > 0 {
    return Url::parse(reference)
  }
  if reference.has_prefix("?") {
    return { ..base, query: Some(encode_non_ascii(reference[1:].to_owned())), }
  }
  let (path, query) = split_path_query(reference)
  let path = encode_non_ascii(path)
  let merged = if path.has_prefix("/") {
    path
  } else {
    let dir = match base.path.rev_find("/") {
      Some(i) => base.path[:i + 1].to_owned()
      None => "/"
    }
    dir + path
  }
  { ..base, path: remove_dot_segments(merged), query, }
}
