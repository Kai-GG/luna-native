///|
fn must(s : String) -> Url {
  Url::parse(s) catch {
    e => abort("parse \{s}: \{e}")
  }
}

///|
fn resolved(base : String, r : String) -> String {
  must(base).resolve(r).to_string() catch {
    e => "error \{e}"
  }
}

///|
test "parse normalises scheme, host, port and path" {
  let u = must("HTTP://Example.COM/a/b?x=1&y=2#frag")
  assert_eq(u.scheme, "http")
  assert_eq(u.host, "example.com")
  assert_eq(u.port, 80)
  assert_eq(u.path, "/a/b")
  assert_eq(u.query, Some("x=1&y=2"))
  assert_eq(u.to_string(), "http://example.com/a/b?x=1&y=2")
  assert_eq(must("https://h").to_string(), "https://h/")
  assert_eq(must("https://h:8443/p").port, 8443)
  assert_eq(must("https://h:8443/p").to_string(), "https://h:8443/p")
  assert_eq(must("https://h:443/p").to_string(), "https://h/p")
  assert_eq(must("http://h:/p").port, 80)
  assert_eq(must("http://h?q").path, "/")
  assert_eq(must("http://h?q").query, Some("q"))
}

///|
test "parse IPv6 literals and IP hosts" {
  let u = must("http://[::1]:8080/x")
  assert_eq(u.host, "[::1]")
  assert_eq(u.port, 8080)
  assert_eq(u.to_string(), "http://[::1]:8080/x")
  assert_eq(must("http://127.0.0.1:9/").host, "127.0.0.1")
  assert_eq(must("https://[2001:DB8::1]/").host, "[2001:db8::1]")
}

///|
test "parse percent-encodes non-ASCII path and query only" {
  assert_eq(must("http://h/é").path, "/%C3%A9")
  assert_eq(must("http://h/p?q=é").query, Some("q=%C3%A9"))
  assert_eq(must("http://h/a%20b").path, "/a%20b")
}

///|
test "parse rejects malformed URLs" {
  let bad = [
    "", "example.com", "//example.com", "http:/x", "http:example.com", "http://",
    "http:///p", "http://h:0/", "http://h:65536/", "http://h:12a/", "http://h:1:2/",
    "http://u:p@h/", "http://h /x", "http://h/\n", "http://[::1/", "http://[zz]/",
    "http://exa mple.com/", "http://hé/", "http://[::1]x/", "1http://h/",
  ]
  for s in bad {
    match (Ok(Url::parse(s)) catch { e => Err(e) }) {
      Err(InvalidUrl) => ()
      Err(e) => abort("\{s}: expected InvalidUrl, got \{e}")
      Ok(u) => abort("\{s}: expected InvalidUrl, parsed \{u}")
    }
  }
}

///|
test "parse rejects non-http schemes" {
  for
    s in [
      "ftp://h/x", "file:///etc/passwd", "javascript:alert(1)", "data:text/plain,hi",
      "mailto:a@b.c", "ws://h/", "HTTPS+x://h/",
    ] {
    match (Ok(Url::parse(s)) catch { e => Err(e) }) {
      Err(UnsupportedScheme) => ()
      Err(e) => abort("\{s}: expected UnsupportedScheme, got \{e}")
      Ok(u) => abort("\{s}: expected UnsupportedScheme, parsed \{u}")
    }
  }
}

///|
test "same_origin compares scheme, host and port" {
  assert_true(must("http://a/x").same_origin(must("http://A:80/y?z")))
  assert_false(must("http://a/").same_origin(must("https://a/")))
  assert_false(must("http://a/").same_origin(must("http://b/")))
  assert_false(must("http://a/").same_origin(must("http://a:81/")))
  assert_false(must("https://a/").same_origin(must("https://a:8443/")))
}

///|
test "resolve: absolute, scheme-relative, absolute-path" {
  let base = "http://h/a/b/c?q=1"
  assert_eq(resolved(base, "https://o/x"), "https://o/x")
  assert_eq(resolved(base, "//o/x?y"), "http://o/x?y")
  assert_eq(resolved("https://h/a", "//o:9/x"), "https://o:9/x")
  assert_eq(resolved(base, "/root"), "http://h/root")
  assert_eq(resolved(base, "/root?z=2#f"), "http://h/root?z=2")
}

///|
test "resolve: relative paths, queries and dot segments" {
  let base = "http://h/a/b/c?q=1"
  assert_eq(resolved(base, "d"), "http://h/a/b/d")
  assert_eq(resolved(base, "./d"), "http://h/a/b/d")
  assert_eq(resolved(base, "../d"), "http://h/a/d")
  assert_eq(resolved(base, "../../d"), "http://h/d")
  assert_eq(resolved(base, "../../../../d"), "http://h/d")
  assert_eq(resolved(base, "d/e?x=y"), "http://h/a/b/d/e?x=y")
  assert_eq(resolved(base, "?n=2"), "http://h/a/b/c?n=2")
  assert_eq(resolved(base, "#only"), "http://h/a/b/c?q=1")
  assert_eq(resolved(base, ""), "http://h/a/b/c?q=1")
  assert_eq(resolved(base, "."), "http://h/a/b/")
  assert_eq(resolved(base, ".."), "http://h/a/")
  assert_eq(resolved(base, "/x/./y/../z"), "http://h/x/z")
  assert_eq(resolved("http://h", "x"), "http://h/x")
  assert_eq(resolved("http://h/dir/", "x"), "http://h/dir/x")
  assert_eq(resolved(base, "  spaced  "), "http://h/a/b/spaced")
}

///|
test "resolve refuses non-http targets and garbage" {
  assert_eq(resolved("http://h/", "ftp://o/x"), "error UnsupportedScheme")
  assert_eq(
    resolved("http://h/", "javascript:alert(1)"),
    "error UnsupportedScheme",
  )
  assert_eq(resolved("http://h/", "mailto:a@b.c"), "error UnsupportedScheme")
  assert_eq(resolved("http://h/", "http://u:p@o/"), "error InvalidUrl")
  assert_eq(resolved("http://h/", "a b"), "error InvalidUrl")
}
