// Pure parts of the luna CLI: argument parsing, scaffolding text, names and
// paths. The commands themselves (files, moon, processes) are covered end to
// end by tests/luna-cli.sh and tests/luna-cli.ps1.

///|
fn opt(s : String?) -> String {
  match s {
    Some(x) => x
    None => "-"
  }
}

///|
fn parse(args : Array[String]) -> String {
  match (parse_command(args) catch { UsageError(m) => return "usage: \{m}" }) {
    Help(t) => "help:" + t.split("\n").next().unwrap().to_owned()
    Version => "version"
    New(o) =>
      "new \{o.name} template=\{o.template} dir=\{o.dir} luna=\{opt(o.luna_path)} force=\{o.force}"
    Dev(o) =>
      "dev entry=\{opt(o.entry)} pkg=\{opt(o.pkg)} dir=\{o.dir} once=\{o.once} no_run=\{o.no_run} dry=\{o.dry_run} interval=\{o.interval_ms} polls=\{o.polls} with=\{opt(o.run_with)}"
    Check(o) =>
      "check entry=\{opt(o.entry)} pkg=\{opt(o.pkg)} dir=\{o.dir} tsx_only=\{o.tsx_only}"
    Bundle(o) =>
      "bundle pkg=\{opt(o.pkg)} dir=\{o.dir} out=\{o.out} dry=\{o.dry_run} platform=\{opt(o.platform)} name=\{opt(o.name)} version=\{opt(o.version)}"
  }
}

///|
test "luna: top level" {
  assert_true(parse([]).has_prefix("help:luna "))
  assert_true(parse(["--help"]).has_prefix("help:luna "))
  assert_eq(parse(["--version"]), "version")
  assert_eq(
    parse(["frobnicate"]),
    "usage: unknown command 'frobnicate'; try luna --help",
  )
}

///|
test "luna new arguments" {
  assert_eq(
    parse(["new", "demo"]),
    "new demo template=basic dir=. luna=- force=false",
  )
  assert_eq(
    parse([
      "new", "demo", "--template", "workbench", "--dir=out", "--luna-path", "../luna",
      "--force",
    ]),
    "new demo template=workbench dir=out luna=../luna force=true",
  )
  assert_eq(
    parse(["new"]),
    "usage: luna new needs exactly one project name; try luna new --help",
  )
  assert_eq(
    parse(["new", "a", "b"]),
    "usage: luna new needs exactly one project name; try luna new --help",
  )
  assert_eq(
    parse(["new", "demo", "--template", "fancy"]),
    "usage: unknown template \"fancy\"; use basic or workbench",
  )
  assert_eq(
    parse(["new", "demo", "--template"]),
    "usage: option --template needs a value",
  )
  assert_eq(
    parse(["new", "demo", "--bogus"]),
    "usage: unknown option --bogus for luna new",
  )
  assert_true(parse(["new", "--help"]).has_prefix("help:luna new"))
}

///|
test "project names" {
  assert_eq(check_project_name("my-app_2.0"), None)
  assert_true(check_project_name("").unwrap().contains("empty"))
  assert_true(check_project_name("-x").unwrap().contains("must start"))
  assert_true(check_project_name("a b").unwrap().contains("may only contain"))
  assert_true(check_project_name("a/b").unwrap().contains("may only contain"))
  assert_eq(slugify("My App.2"), "my-app-2")
  assert_eq(slugify("demo_x"), "demo_x")
  assert_eq(slugify("***"), "app")
}

///|
test "luna dev arguments" {
  assert_eq(
    parse(["dev"]),
    "dev entry=- pkg=- dir=. once=false no_run=false dry=false interval=300 polls=0 with=-",
  )
  assert_eq(
    parse([
      "dev", "app/app.luna.tsx", "--no-run", "--dry-run", "--interval=50", "--polls",
      "7", "--run-with", "xvfb-run", "--package", "cmd/x", "--dir", "p",
    ]),
    "dev entry=app/app.luna.tsx pkg=cmd/x dir=p once=false no_run=true dry=true interval=50 polls=7 with=xvfb-run",
  )
  assert_eq(
    parse(["dev", "a", "b"]),
    "usage: luna dev takes at most one entry file",
  )
  assert_eq(
    parse(["dev", "--interval", "0"]),
    "usage: --interval must be positive",
  )
  assert_eq(
    parse(["dev", "--polls", "x"]),
    "usage: --polls expects a whole number, got \"x\"",
  )
  assert_eq(
    parse(["dev", "--once", "--polls", "3"]),
    "usage: --once and --polls cannot be combined",
  )
}

///|
test "luna check and bundle arguments" {
  assert_eq(
    parse(["check", "--tsx-only"]),
    "check entry=- pkg=- dir=. tsx_only=true",
  )
  assert_eq(
    parse(["bundle"]),
    "bundle pkg=- dir=. out=dist dry=false platform=- name=- version=-",
  )
  assert_eq(
    parse([
      "bundle", "--dry-run", "--platform", "windows", "--out", "o", "--name", "N",
      "--version=2.0",
    ]),
    "bundle pkg=- dir=. out=o dry=true platform=windows name=N version=2.0",
  )
  assert_eq(
    parse(["bundle", "--platform", "beos"]),
    "usage: --platform must be linux, macos or windows, got \"beos\"",
  )
  assert_eq(
    parse(["bundle", "x"]),
    "usage: luna bundle takes no positional arguments, got \"x\"",
  )
}

///|
test "paths and manifests" {
  assert_eq(join(".", "a/b"), "a/b")
  assert_eq(join("p", "a"), "p/a")
  assert_eq(join("p/", "a"), "p/a")
  assert_eq(join("p", "/abs"), "/abs")
  assert_eq(join("p", "."), "p")
  assert_eq(parent_of("a/b/c.txt"), "a/b")
  assert_eq(parent_of("c.txt"), ".")
  assert_eq(parent_of("/c.txt"), "/")
  assert_eq(slashes("C:\\x\\y"), "C:/x/y")
  assert_true(is_absolute("C:\\x"))
  assert_false(is_absolute("x/y"))
  let m = "name = \"luna-app/demo\"\n\nversion = \"0.1.2\"\n"
  assert_eq(mod_field(m, "name"), Some("luna-app/demo"))
  assert_eq(mod_field(m, "version"), Some("0.1.2"))
  assert_eq(mod_field(m, "readme"), None)
  assert_eq(
    archive_name("demo", "0.1.0", "linux"),
    "demo-0.1.0-linux-x64.tar.gz",
  )
  assert_eq(
    archive_name("demo", "0.1.0", "macos"),
    "demo-0.1.0-macos-arm64.zip",
  )
  assert_eq(
    archive_name("demo", "0.1.0", "windows"),
    "demo-0.1.0-windows-x64.zip",
  )
  assert_eq(default_package("macos"), "cmd/main_macos")
  assert_eq(default_package("linux"), "cmd/main")
}

///|
fn file_of(files : Array[(String, String)], path : String) -> String {
  for f in files {
    if f.0 == path {
      return f.1
    }
  }
  abort("no file \{path}")
}

///|
test "scaffold: a basic project" {
  let files = scaffold_files("My App", "basic", "0.5.0", None)
  let paths = files.map(fn(f) { f.0 })
  for
    p in [
      "moon.mod", "luna.json", ".gitignore", "README.md", "app/moon.pkg", "app/launch.mbt",
      "app/app.luna.tsx", "app/components.luna.tsx", "app/app_wbtest.mbt", "cmd/main/moon.pkg",
      "cmd/main/main.mbt", "cmd/main_macos/moon.pkg", "cmd/main_macos/main.mbt",
      "cmd/main_windows/moon.pkg", "cmd/main_windows/main.mbt",
    ] {
    assert_true(paths.contains(p))
  }
  assert_false(paths.contains("moon.work"))
  assert_eq(
    file_of(files, "moon.mod"),
    "name = \"luna-app/my-app\"\n\nversion = \"0.1.0\"\n\nimport {\n  \"luna-native/luna@0.5.0\",\n}\n",
  )
  assert_true(
    file_of(files, "app/app.luna.tsx").contains("<Window title=\"My App\""),
  )
  assert_false(file_of(files, "app/app.luna.tsx").contains("__NAME__"))
  // a launcher per platform, each on its own backend
  assert_true(
    file_of(files, "cmd/main/moon.pkg").contains("\"luna-app/my-app/app\" @app"),
  )
  assert_true(file_of(files, "cmd/main/moon.pkg").contains("desktop/gtk"))
  assert_true(file_of(files, "cmd/main/moon.pkg").contains("-ldl"))
  assert_true(
    file_of(files, "cmd/main_macos/moon.pkg").contains("desktop/macos"),
  )
  assert_true(
    file_of(files, "cmd/main_windows/moon.pkg").contains("desktop/windows"),
  )
  assert_true(
    file_of(files, "cmd/main_windows/main.mbt").contains("@windows.open_host()"),
  )
  assert_false(file_of(files, "cmd/main_windows/main.mbt").contains("__"))
  assert_true(file_of(files, ".gitignore").contains("_build/"))
  assert_false(file_of(files, ".gitignore").contains("moon.work"))
}

///|
test "scaffold: a local checkout adds a workspace" {
  let files = scaffold_files(
    "demo",
    "workbench",
    "0.5.0",
    Some("C:\\src\\luna"),
  )
  assert_eq(
    file_of(files, "moon.work"),
    "members = [\n  \".\",\n  \"C:/src/luna\",\n]\n",
  )
  assert_true(
    file_of(files, "luna.json").contains("\"luna_path\": \"C:/src/luna\""),
  )
  assert_true(file_of(files, ".gitignore").contains("moon.work"))
  // the workbench template has the extra module
  assert_true(files.map(fn(f) { f.0 }).contains("app/format.luna.tsx"))
  assert_true(file_of(files, "app/app.luna.tsx").contains("<SplitPane"))
  assert_true(
    file_of(files, "app/app.luna.tsx").contains(
      "import { formatBytes, EMPTY_LABEL }",
    ),
  )
}

///|
test "scaffold: the templates compile with luna-tsx" {
  for t in ["basic", "workbench"] {
    let files = scaffold_files("demo", t, "0.5.0", None)
    let table : Map[String, String] = Map([])
    for f in files {
      table[f.0] = f.1
    }
    let r = @tsx.compile("app/app.luna.tsx", table["app/app.luna.tsx"], read_file=fn(
      p,
    ) {
      table.get(p)
    })
    match r {
      Ok(c) => {
        assert_true(c.code.contains("pub struct App"))
        assert_eq(c.library, false)
      }
      Err(ds) => abort(ds.map(fn(d) { d.to_string() }).join("\n"))
    }
  }
}
