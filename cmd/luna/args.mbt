///|
pub let luna_version : String = "0.6.0"

///|
/// The version of the `luna-native/luna` module a project made by `luna new`
/// depends on when `--luna-path` does not name a checkout to read it from.
pub let default_luna_dep : String = "0.6.0"

///|
priv struct NewOpts {
  name : String
  template : String
  /// The directory the project directory is created in.
  dir : String
  luna_path : String?
  force : Bool
}

///|
priv struct DevOpts {
  entry : String?
  pkg : String?
  dir : String
  /// Compile and build once instead of watching.
  once : Bool
  /// Never start the application (build only: CI, no display).
  no_run : Bool
  /// Print what would happen; write, build and start nothing.
  dry_run : Bool
  interval_ms : Int32
  /// Stop watching after this many polls (0 = until interrupted).
  polls : Int32
  /// Start `<program> <built binary>` instead of the binary (`xvfb-run`, tests).
  run_with : String?
}

///|
priv struct CheckOpts {
  entry : String?
  pkg : String?
  dir : String
  /// Skip `moon check` (only verify that the generated files are current).
  tsx_only : Bool
}

///|
priv struct BundleOpts {
  pkg : String?
  entry : String?
  dir : String
  out : String
  dry_run : Bool
  /// `linux`, `macos` or `windows`; the running system when `None`.
  platform : String?
  /// Name of the bundle (default: the project name).
  name : String?
  version : String?
}

///|
priv enum Command {
  Help(String)
  Version
  New(NewOpts)
  Dev(DevOpts)
  Check(CheckOpts)
  Bundle(BundleOpts)
}

///|
fn usage_text() -> String {
  [
    "luna \{luna_version} - the Luna Native developer CLI",
    "",
    "Usage:",
    "  luna new <project-name> [--template basic|workbench] [--dir <path>] [--luna-path <path>]",
    "  luna dev [entry.luna.tsx] [options]",
    "  luna check [entry.luna.tsx] [options]",
    "  luna bundle [options]",
    "  luna --help | --version",
    "",
    "Commands:",
    "  new      Scaffold a ready-to-build multi-file Luna Native TSX desktop project",
    "  dev      Watch the .luna.tsx files, regenerate MoonBit, rebuild and restart the app",
    "  check    luna-tsx --check (generated files are current) and moon check, in one go",
    "  bundle   Build a release binary and package it for this platform",
    "",
    "Run 'luna <command> --help' for the options of a command. The luna-tsx compiler",
    "itself stays available as its own command (luna-tsx --help).",
    "",
    "Exit codes: 0 success; 1 the command failed (compile errors, build failure);",
    "2 usage or I/O error.",
    "",
  ].join("\n")
}

///|
fn new_help() -> String {
  [
    "luna new - scaffold a Luna Native TSX project",
    "",
    "Usage: luna new <project-name> [options]",
    "",
    "Creates <dir>/<project-name> with moon.mod, a multi-file TSX app (app/app.luna.tsx,",
    "app/components.luna.tsx, ...), the generated MoonBit, launchers for GTK 3, AppKit and",
    "Win32 (cmd/main, cmd/main_macos, cmd/main_windows), luna.json, .gitignore and a README.",
    "",
    "Options:",
    "  --template <name>   basic (default): a counter with a shared component and helpers",
    "                      workbench: SplitPane, Tabs, VirtualList and a reactive context menu",
    "  --dir <path>        The directory to create the project in (default: .)",
    "  --luna-path <path>  Depend on a local luna-native checkout (a moon.work workspace)",
    "                      instead of the published module; lets the project build offline",
    "  --force             Write into an existing, non-empty directory",
    "  -h, --help          Show this help",
    "",
  ].join("\n")
}

///|
fn dev_help() -> String {
  [
    "luna dev - the edit/rebuild/restart loop",
    "",
    "Usage: luna dev [entry.luna.tsx] [options]",
    "",
    "Compiles the entry and the .luna.tsx files it imports (transitively) to MoonBit,",
    "builds the launcher package with moon, starts the app, and then polls those files",
    "(mtime and size). When one changes, it regenerates the .gen.mbt, rebuilds, stops the",
    "running app (SIGTERM, then kill) and starts the new build. Compile errors are printed",
    "as file:line:col and the previous app keeps running; the next save tries again.",
    "",
    "Options:",
    "  --dir <path>        Project directory (default: .)",
    "  --package <pkg>     moon package to build and run (default: luna.json, else cmd/main",
    "                      with the _macos / _windows suffix on those systems)",
    "  --once              Compile and build once, run the app until it exits, do not watch",
    "  --no-run            Compile and build but never start the app (headless / CI)",
    "  --dry-run           Print the steps; write, build and start nothing",
    "  --run-with <prog>   Start '<prog> <built binary>' instead of the binary (for example",
    "                      xvfb-run on a machine without a display)",
    "  --interval <ms>     Poll period (default 300)",
    "  --polls <n>         Stop after n polls (0 = until Ctrl+C); used by tests and CI",
    "  -h, --help          Show this help",
    "",
  ].join("\n")
}

///|
fn check_help() -> String {
  [
    "luna check - luna-tsx --check and moon check",
    "",
    "Usage: luna check [entry.luna.tsx] [options]",
    "",
    "Fails (exit 1) when a .luna.tsx has errors, when its generated .gen.mbt is missing or",
    "out of date, or when moon check fails. Nothing is written.",
    "",
    "Options:",
    "  --dir <path>        Project directory (default: .)",
    "  --package <pkg>     moon package to check (default: the whole module)",
    "  --tsx-only          Only verify the generated files; skip moon check",
    "  -h, --help          Show this help",
    "",
  ].join("\n")
}

///|
fn bundle_help() -> String {
  [
    "luna bundle - package a release build for this platform",
    "",
    "Usage: luna bundle [options]",
    "",
    "Builds the launcher package with moon --release and packages it:",
    "  linux    <name>-<version>-linux-x64.tar.gz  (binary, README.txt, LICENSE, NOTICE, taffy/LICENSE-MIT)",
    "  macos    <name>-<version>-macos-arm64.zip   (a signed .app via scripts/package-macos.sh)",
    "  windows  <name>-<version>-windows-x64.zip   (name.exe, README.txt, LICENSE, NOTICE, taffy/LICENSE-MIT)",
    "LICENSE and NOTICE of Luna Native travel with every archive (Apache-2.0 section 4(d)).",
    "",
    "Options:",
    "  --dir <path>        Project directory (default: .)",
    "  --package <pkg>     moon package to build (default: luna.json / cmd/main...)",
    "  --out <dir>         Output directory (default: dist)",
    "  --name <name>       Bundle name (default: the project name)",
    "  --version <v>       Bundle version (default: version in moon.mod)",
    "  --platform <os>     linux, macos or windows (default: the running system)",
    "  --dry-run           Verify the inputs and print every step; build and write nothing",
    "  -h, --help          Show this help",
    "",
  ].join("\n")
}

///|
priv suberror UsageError {
  UsageError(String)
}

///|
/// A value option: `--name value` or `--name=value`.
fn take_value(
  args : Array[String],
  i : Int32,
  name : String,
) -> (String, Int32) raise UsageError {
  let a = args[i]
  if a == name {
    if i + 1 >= args.length() {
      raise UsageError("option \{name} needs a value")
    } else {
      (args[i + 1], i + 2)
    }
  } else {
    (substr_from(a, name.length() + 1), i + 1)
  }
}

///|
fn substr_from(s : String, from : Int32) -> String {
  let cs = s.to_array()
  String::from_array(cs[from:])
}

///|
fn is_option(a : String, name : String) -> Bool {
  a == name || a.has_prefix(name + "=")
}

///|
fn parse_number(opt : String, v : String) -> Int32 raise UsageError {
  let n = @string.parse_int(v) catch {
    _ => raise UsageError("\{opt} expects a whole number, got \"\{v}\"")
  }
  if n < 0 {
    raise UsageError("\{opt} must not be negative")
  }
  n
}

///|
fn parse_command(args : Array[String]) -> Command raise UsageError {
  if args.length() == 0 {
    return Help(usage_text())
  }
  let cmd = args[0]
  let rest : Array[String] = []
  for i in 1..<args.length() {
    rest.push(args[i])
  }
  match cmd {
    "-h" | "--help" | "help" => Help(usage_text())
    "-V" | "--version" | "version" => Version
    "new" => parse_new(rest)
    "dev" => parse_dev(rest)
    "check" => parse_check(rest)
    "bundle" => parse_bundle(rest)
    other => raise UsageError("unknown command '\{other}'; try luna --help")
  }
}

///|
fn parse_new(args : Array[String]) -> Command raise UsageError {
  let mut template = "basic"
  let mut dir = "."
  let mut luna_path : String? = None
  let mut force = false
  let names : Array[String] = []
  let mut i = 0
  while i < args.length() {
    let a = args[i]
    if a == "-h" || a == "--help" {
      return Help(new_help())
    } else if a == "--force" {
      force = true
      i = i + 1
    } else if is_option(a, "--template") {
      let (v, n) = take_value(args, i, "--template")
      template = v
      i = n
    } else if is_option(a, "--dir") {
      let (v, n) = take_value(args, i, "--dir")
      dir = v
      i = n
    } else if is_option(a, "--luna-path") {
      let (v, n) = take_value(args, i, "--luna-path")
      luna_path = Some(v)
      i = n
    } else if a.has_prefix("-") {
      raise UsageError("unknown option \{a} for luna new")
    } else {
      names.push(a)
      i = i + 1
    }
  }
  if names.length() != 1 {
    raise UsageError("luna new needs exactly one project name; try luna new --help")
  }
  if template != "basic" && template != "workbench" {
    raise UsageError("unknown template \"\{template}\"; use basic or workbench")
  }
  match check_project_name(names[0]) {
    Some(msg) => raise UsageError(msg)
    None => New({ name: names[0], template, dir, luna_path, force })
  }
}

///|
/// Why a project name cannot be used (`None` if it can): letters, digits, `-`,
/// `_` and `.`, starting with a letter or digit.
fn check_project_name(name : String) -> String? {
  if name == "" {
    return Some("the project name is empty")
  }
  let cs = name.to_array()
  let first = cs[0]
  if !(is_alnum(first)) {
    return Some(
      "project name \"\{name}\" must start with a letter or digit",
    )
  }
  for c in cs {
    if !(is_alnum(c) || c == '-' || c == '_' || c == '.') {
      return Some(
        "project name \"\{name}\" may only contain letters, digits, '-', '_' and '.'",
      )
    }
  }
  None
}

///|
fn is_alnum(c : Char) -> Bool {
  (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9')
}

///|
fn parse_dev(args : Array[String]) -> Command raise UsageError {
  let mut entry : String? = None
  let mut pkg : String? = None
  let mut dir = "."
  let mut once = false
  let mut no_run = false
  let mut dry_run = false
  let mut interval_ms = 300
  let mut polls = 0
  let mut run_with : String? = None
  let mut i = 0
  while i < args.length() {
    let a = args[i]
    if a == "-h" || a == "--help" {
      return Help(dev_help())
    } else if a == "--once" {
      once = true
      i = i + 1
    } else if a == "--no-run" {
      no_run = true
      i = i + 1
    } else if a == "--dry-run" {
      dry_run = true
      i = i + 1
    } else if is_option(a, "--package") {
      let (v, n) = take_value(args, i, "--package")
      pkg = Some(v)
      i = n
    } else if is_option(a, "--dir") {
      let (v, n) = take_value(args, i, "--dir")
      dir = v
      i = n
    } else if is_option(a, "--run-with") {
      let (v, n) = take_value(args, i, "--run-with")
      run_with = Some(v)
      i = n
    } else if is_option(a, "--interval") {
      let (v, n) = take_value(args, i, "--interval")
      interval_ms = parse_number("--interval", v)
      if interval_ms == 0 {
        raise UsageError("--interval must be positive")
      }
      i = n
    } else if is_option(a, "--polls") {
      let (v, n) = take_value(args, i, "--polls")
      polls = parse_number("--polls", v)
      i = n
    } else if a.has_prefix("-") {
      raise UsageError("unknown option \{a} for luna dev")
    } else if entry is None {
      entry = Some(a)
      i = i + 1
    } else {
      raise UsageError("luna dev takes at most one entry file")
    }
  }
  if once && polls > 0 {
    raise UsageError("--once and --polls cannot be combined")
  }
  Dev({
      entry,
      pkg,
      dir,
      once,
      no_run,
      dry_run,
      interval_ms,
      polls,
      run_with,
    })
}

///|
fn parse_check(args : Array[String]) -> Command raise UsageError {
  let mut entry : String? = None
  let mut pkg : String? = None
  let mut dir = "."
  let mut tsx_only = false
  let mut i = 0
  while i < args.length() {
    let a = args[i]
    if a == "-h" || a == "--help" {
      return Help(check_help())
    } else if a == "--tsx-only" {
      tsx_only = true
      i = i + 1
    } else if is_option(a, "--package") {
      let (v, n) = take_value(args, i, "--package")
      pkg = Some(v)
      i = n
    } else if is_option(a, "--dir") {
      let (v, n) = take_value(args, i, "--dir")
      dir = v
      i = n
    } else if a.has_prefix("-") {
      raise UsageError("unknown option \{a} for luna check")
    } else if entry is None {
      entry = Some(a)
      i = i + 1
    } else {
      raise UsageError("luna check takes at most one entry file")
    }
  }
  Check({ entry, pkg, dir, tsx_only })
}

///|
fn parse_bundle(args : Array[String]) -> Command raise UsageError {
  let mut pkg : String? = None
  let mut entry : String? = None
  let mut dir = "."
  let mut out = "dist"
  let mut dry_run = false
  let mut platform : String? = None
  let mut name : String? = None
  let mut version : String? = None
  let mut i = 0
  while i < args.length() {
    let a = args[i]
    if a == "-h" || a == "--help" {
      return Help(bundle_help())
    } else if a == "--dry-run" {
      dry_run = true
      i = i + 1
    } else if is_option(a, "--package") {
      let (v, n) = take_value(args, i, "--package")
      pkg = Some(v)
      i = n
    } else if is_option(a, "--entry") {
      let (v, n) = take_value(args, i, "--entry")
      entry = Some(v)
      i = n
    } else if is_option(a, "--dir") {
      let (v, n) = take_value(args, i, "--dir")
      dir = v
      i = n
    } else if is_option(a, "--out") {
      let (v, n) = take_value(args, i, "--out")
      out = v
      i = n
    } else if is_option(a, "--name") {
      let (v, n) = take_value(args, i, "--name")
      name = Some(v)
      i = n
    } else if is_option(a, "--version") {
      let (v, n) = take_value(args, i, "--version")
      version = Some(v)
      i = n
    } else if is_option(a, "--platform") {
      let (v, n) = take_value(args, i, "--platform")
      if v != "linux" && v != "macos" && v != "windows" {
        raise UsageError("--platform must be linux, macos or windows, got \"\{v}\"")
      }
      platform = Some(v)
      i = n
    } else if a.has_prefix("-") {
      raise UsageError("unknown option \{a} for luna bundle")
    } else {
      raise UsageError("luna bundle takes no positional arguments, got \"\{a}\"")
    }
  }
  Bundle({ pkg, entry, dir, out, dry_run, platform, name, version })
}
