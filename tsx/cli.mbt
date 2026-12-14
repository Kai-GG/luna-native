///|
pub let version : String = "0.1.0"

///|
/// Parsed `luna-tsx` command line.
pub(all) struct CliOptions {
  /// Input `.tsx` files or directories.
  inputs : Array[String]
  /// `--out`: a file (single input) or a directory (several inputs / a directory).
  out : String?
  /// `--check`: fail if a generated file would change.
  check : Bool
  /// `--stdout`: print the generated code instead of writing a file.
  stdout : Bool
  /// `--package`: alias of the `core` package in the target MoonBit package.
  core_alias : String
  help : Bool
  show_version : Bool
}

///|
pub fn help_text() -> String {
  [
    "luna-tsx \{version} - compile Luna TSX to MoonBit",
    "",
    "Usage:",
    "  luna-tsx [options] <input.tsx | directory>...",
    "",
    "Compiles .luna.tsx / .tsx files to MoonBit. A directory is searched (not",
    "recursively) for *.luna.tsx and *.tsx files. By default each output is",
    "written next to its input as <name>.gen.mbt.",
    "",
    "Options:",
    "  -o, --out <path>     Output file (one input) or directory (several inputs)",
    "      --check          Write nothing; exit 1 if any generated file is missing or",
    "                       differs from a fresh compilation (use in CI)",
    "      --stdout         Print the generated MoonBit instead of writing a file",
    "      --package <name> Alias of the luna core package in the MoonBit package that",
    "                       contains the output (default: core, i.e. @core)",
    "  -h, --help           Show this help",
    "  -V, --version        Show the version",
    "",
    "Exit codes: 0 success; 1 compile errors or --check found stale output;",
    "2 usage or I/O error. Diagnostics are printed to stderr as file:line:col.",
    "",
  ].join("\n")
}

///|
pub fn parse_args(args : Array[String]) -> Result[CliOptions, String] {
  let mut out : String? = None
  let mut check = false
  let mut stdout = false
  let mut pkg_alias = "core"
  let mut help = false
  let mut show_version = false
  let inputs : Array[String] = []
  let mut i = 0
  while i < args.length() {
    let a = args[i]
    if a == "-h" || a == "--help" {
      help = true
    } else if a == "-V" || a == "--version" {
      show_version = true
    } else if a == "--check" {
      check = true
    } else if a == "--stdout" {
      stdout = true
    } else if a == "-o" || a == "--out" || a == "--package" {
      if i + 1 >= args.length() {
        return Err("option \{a} needs a value")
      }
      i = i + 1
      if a == "--package" {
        pkg_alias = args[i]
        if !is_ident_name(pkg_alias) {
          return Err(
            "--package expects a package alias such as core, got \"\{pkg_alias}\"",
          )
        }
      } else {
        out = Some(args[i])
      }
    } else if a.has_prefix("--out=") {
      out = Some(substr(a, 6, a.length()))
    } else if a.has_prefix("--package=") {
      pkg_alias = substr(a, 10, a.length())
      if !is_ident_name(pkg_alias) {
        return Err(
          "--package expects a package alias such as core, got \"\{pkg_alias}\"",
        )
      }
    } else if a.has_prefix("-") && a != "-" {
      return Err("unknown option \{a}")
    } else {
      inputs.push(a)
    }
    i = i + 1
  }
  if !help && !show_version {
    if inputs.length() == 0 {
      return Err("no input files; try luna-tsx --help")
    }
    if check && stdout {
      return Err("--check and --stdout cannot be combined")
    }
    if stdout && inputs.length() > 1 {
      return Err("--stdout needs exactly one input file")
    }
  }
  Ok({ inputs, out, check, stdout, core_alias: pkg_alias, help, show_version, })
}

///|
fn last_separator(path : String) -> Int32 {
  let mut idx = -1
  let mut i = 0
  for c in path {
    if c == '/' || c == '\\' {
      idx = i
    }
    i = i + 1
  }
  idx
}

///|
/// The file name part of a path.
pub fn base_name(path : String) -> String {
  let i = last_separator(path)
  if i < 0 {
    path
  } else {
    substr(path, i + 1, path.length())
  }
}

///|
/// `dir/app.luna.tsx` -> `app.gen.mbt`; `x.tsx` -> `x.gen.mbt`.
pub fn generated_name(input : String) -> String {
  let name = base_name(input)
  let stem = if name.has_suffix(".luna.tsx") {
    substr(name, 0, name.length() - 9)
  } else if name.has_suffix(".tsx") {
    substr(name, 0, name.length() - 4)
  } else {
    name
  }
  stem + ".gen.mbt"
}

///|
/// Whether a file name is a Luna TSX source.
pub fn is_tsx_source(name : String) -> Bool {
  name.has_suffix(".luna.tsx") || name.has_suffix(".tsx")
}

///|
/// Where the output of `input` goes. `out_is_dir` tells whether `--out`
/// names a directory (several inputs).
pub fn output_path(input : String, out : String?, out_is_dir : Bool) -> String {
  match out {
    None => {
      let i = last_separator(input)
      let dir = if i < 0 { "" } else { substr(input, 0, i + 1) }
      dir + generated_name(input)
    }
    Some(o) =>
      if out_is_dir {
        if o.has_suffix("/") || o.has_suffix("\\") {
          o + generated_name(input)
        } else {
          o + "/" + generated_name(input)
        }
      } else {
        o
      }
  }
}
