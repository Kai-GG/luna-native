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
