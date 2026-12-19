///|
fn out_text(o : String?) -> String {
  match o {
    Some(s) => s
    None => "-"
  }
}

///|
fn args(a : Array[String]) -> String {
  match parse_args(a) {
    Ok(o) =>
      "inputs=\{o.inputs.join(",")} out=\{out_text(o.out)} check=\{o.check} stdout=\{o.stdout} pkg=\{o.core_alias}"
    Err(e) => "error: " + e
  }
}

///|
test "parse_args: defaults and flags" {
  inspect(
    args(["a.luna.tsx"]),
    content="inputs=a.luna.tsx out=- check=false stdout=false pkg=core",
  )
  inspect(
    args(["--check", "a.tsx", "b.tsx"]),
    content="inputs=a.tsx,b.tsx out=- check=true stdout=false pkg=core",
  )
  inspect(
    args(["-o", "x.mbt", "a.tsx"]),
    content="inputs=a.tsx out=x.mbt check=false stdout=false pkg=core",
  )
  inspect(
    args(["--out=gen", "a.tsx"]),
    content="inputs=a.tsx out=gen check=false stdout=false pkg=core",
  )
  inspect(
    args(["--package", "luna", "a.tsx"]),
    content="inputs=a.tsx out=- check=false stdout=false pkg=luna",
  )
  inspect(
    args(["--package=ui", "--stdout", "a.tsx"]),
    content="inputs=a.tsx out=- check=false stdout=true pkg=ui",
  )
}

///|
test "parse_args: errors" {
  inspect(args([]), content="error: no input files; try luna-tsx --help")
  inspect(args(["--bogus", "a.tsx"]), content="error: unknown option --bogus")
  inspect(args(["--out"]), content="error: option --out needs a value")
  inspect(
    args(["--package", "not valid", "a.tsx"]),
    content="error: --package expects a package alias such as core, got \"not valid\"",
  )
  inspect(
    args(["--check", "--stdout", "a.tsx"]),
    content="error: --check and --stdout cannot be combined",
  )
  inspect(
    args(["--stdout", "a.tsx", "b.tsx"]),
    content="error: --stdout needs exactly one input file",
  )
}

///|
test "parse_args: help and version need no inputs" {
  match parse_args(["--help"]) {
    Ok(o) => assert_true(o.help)
    Err(e) => fail(e)
  }
  match parse_args(["-V"]) {
    Ok(o) => assert_true(o.show_version)
    Err(e) => fail(e)
  }
  assert_true(help_text().contains("--check"))
  assert_true(help_text().contains("--package"))
}

///|
test "generated and output names" {
  assert_eq(generated_name("dir/app.luna.tsx"), "app.gen.mbt")
  assert_eq(generated_name("x.tsx"), "x.gen.mbt")
  assert_eq(generated_name("C:\\w\\y.luna.tsx"), "y.gen.mbt")
  assert_eq(output_path("a/b/app.luna.tsx", None, false), "a/b/app.gen.mbt")
  assert_eq(output_path("app.luna.tsx", None, false), "app.gen.mbt")
  assert_eq(output_path("a/app.luna.tsx", Some("o.mbt"), false), "o.mbt")
  assert_eq(output_path("a/app.luna.tsx", Some("out"), true), "out/app.gen.mbt")
  assert_eq(
    output_path("a/app.luna.tsx", Some("out/"), true),
    "out/app.gen.mbt",
  )
  assert_true(is_tsx_source("a.luna.tsx"))
  assert_true(is_tsx_source("a.tsx"))
  assert_false(is_tsx_source("a.mbt"))
  assert_eq(base_name("a\\b/c.tsx"), "c.tsx")
}

///|
fn opts_of(args : Array[String]) -> CliOptions {
  match parse_args(args) {
    Ok(o) => o
    Err(e) => fail_test("unexpected error: \{e}")
  }
}

///|
fn fail_test(msg : String) -> CliOptions {
  abort(msg)
}

///|
test "--watch flags" {
  let o = opts_of(["--watch", "a.luna.tsx"])
  assert_true(o.watch)
  assert_eq(o.watch_interval_ms, 300)
  assert_eq(o.watch_polls, 0)
  let o2 = opts_of([
    "--watch", "--watch-interval", "50", "--watch-polls", "7", "a.luna.tsx",
  ])
  assert_eq(o2.watch_interval_ms, 50)
  assert_eq(o2.watch_polls, 7)
  assert_true(parse_args(["--watch", "--check", "a.tsx"]) is Err(_))
  assert_true(parse_args(["--watch", "--stdout", "a.tsx"]) is Err(_))
  assert_true(parse_args(["--watch-interval", "0", "a.tsx"]) is Err(_))
  assert_true(parse_args(["--watch-interval", "x", "a.tsx"]) is Err(_))
  assert_true(parse_args(["--watch-polls"]) is Err(_))
}

///|
test "changed_sources reports new and changed files only" {
  let prev : Map[String, String] = Map([])
  prev["a.tsx"] = "1:10"
  prev["b.tsx"] = "2:20"
  let now = [("a.tsx", "1:10"), ("b.tsx", "3:20"), ("c.tsx", "4:5")]
  assert_eq(changed_sources(prev, now), ["b.tsx", "c.tsx"])
  assert_eq(changed_sources(prev, []), [])
  // a size change alone is a change
  assert_eq(changed_sources(prev, [("a.tsx", "1:11")]), ["a.tsx"])
}

///|
let watch_src : String =
  #|export default function App() {
  #|  return (<Window title="w"><Column><Label>hi</Label></Column></Window>)
  #|}

///|
test "build_file: write, unchanged skip under --watch, diagnostics keep the old output" {
  let opts = opts_of(["--watch", "x/app.luna.tsx"])
  let r1 = build_file("x/app.luna.tsx", watch_src, None, opts, false)
  assert_eq(r1.status, 0)
  match r1.write {
    Some((path, code)) => {
      assert_eq(path, "x/app.gen.mbt")
      assert_true(code.contains("// @luna-tsx x/app.luna.tsx:"))
      // already up to date: nothing to write
      let r2 = build_file("x/app.luna.tsx", watch_src, Some(code), opts, false)
      assert_eq(r2.status, 0)
      assert_true(r2.write is None)
    }
    None => abort("expected a write")
  }
  let bad = watch_src.replace(old="</Label>", new="</Lable>")
  let r3 = build_file("x/app.luna.tsx", bad, Some("old"), opts, false)
  assert_eq(r3.status, 1)
  assert_true(r3.write is None)
  assert_eq(r3.messages, [
    "x/app.luna.tsx:2:46: error: closing tag </Lable> does not match <Label> opened at 2:37",
  ])
}

///|
test "build_file: --check is deterministic and reports stale or missing output" {
  let opts = opts_of(["--check", "x/app.luna.tsx"])
  let fresh = match build_file("x/app.luna.tsx", watch_src, None, opts, false) {
    { messages: [m], status: 1, .. } => m
    _ => abort("missing output must fail --check")
  }
  assert_true(fresh.contains("is missing"))
  let code = match
    build_file(
      "x/app.luna.tsx",
      watch_src,
      None,
      opts_of(["x/app.luna.tsx"]),
      false,
    ).write {
    Some((_, c)) => c
    None => abort("no code")
  }
  let ok = build_file("x/app.luna.tsx", watch_src, Some(code), opts, false)
  assert_eq(ok.status, 0)
  assert_true(ok.write is None)
  let stale = build_file(
    "x/app.luna.tsx",
    watch_src,
    Some(code + "\n// x"),
    opts,
    false,
  )
  assert_eq(stale.status, 1)
  assert_true(stale.messages[0].contains("is out of date"))
}
