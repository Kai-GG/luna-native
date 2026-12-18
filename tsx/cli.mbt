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
  /// `--watch`: keep running and recompile a source when its mtime or size
  /// changes.
  watch : Bool
  /// `--watch-interval <ms>`: poll period of `--watch` (default 300).
  watch_interval_ms : Int32
  /// `--watch-polls <n>`: stop `--watch` after `n` polls (0 = run until
  /// interrupted); used by tests and CI.
  watch_polls : Int32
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
    "A file may import components of other files: import { Badge } from",
    "\"./components.luna.tsx\". The imported files are compiled into the importing",
    "file's output; a file that only exports components is checked and has no",
    "output of its own.",
    "",
    "Options:",
    "  -o, --out <path>     Output file (one input) or directory (several inputs)",
    "      --check          Write nothing; exit 1 if any generated file is missing or",
    "                       differs from a fresh compilation (use in CI)",
    "      --stdout         Print the generated MoonBit instead of writing a file",
    "      --watch          Compile, then keep polling the inputs and the .luna.tsx files",
    "                       they import (mtime and size) and recompile a file whenever it",
    "                       or one of its imports changes; errors are printed as",
    "                       file:line:col and the previous output is kept. Stop with Ctrl+C",
    "      --watch-interval <ms>  Poll period of --watch (default 300)",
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
  let mut watch = false
  let mut watch_interval_ms = 300
  let mut watch_polls = 0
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
    } else if a == "--watch" {
      watch = true
    } else if a == "--watch-interval" || a == "--watch-polls" {
      if i + 1 >= args.length() {
        return Err("option \{a} needs a value")
      }
      i = i + 1
      let n = @string.parse_int(args[i]) catch {
        _ => return Err("\{a} expects a whole number, got \"\{args[i]}\"")
      }
      if n < 0 || (a == "--watch-interval" && n == 0) {
        return Err("\{a} must be positive")
      }
      if a == "--watch-interval" {
        watch_interval_ms = n
      } else {
        watch_polls = n
      }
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
    if watch && (check || stdout) {
      return Err("--watch cannot be combined with --check or --stdout")
    }
  }
  Ok({
    inputs,
    out,
    check,
    stdout,
    core_alias: pkg_alias,
    watch,
    watch_interval_ms,
    watch_polls,
    help,
    show_version,
  })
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

///|
/// What compiling one input produced, for the plain run, `--check` and
/// `--watch` alike: the `luna-tsx` binary only reads files, calls
/// `build_file` and acts on the answer.
pub(all) struct BuildResult {
  /// `0` ok; `1` compile errors or a stale/missing file under `--check`.
  status : Int32
  /// Lines for standard error (diagnostics as `file:line:col: error: msg`).
  messages : Array[String]
  /// The generated MoonBit to print for `--stdout`.
  stdout_text : String?
  /// The file to write and what to put in it; `None` when nothing has to be
  /// written (errors, `--check`, `--stdout`, or the file is already up to date).
  write : (String, String)?
  /// The `.luna.tsx` files this input imports (also when it has errors): what
  /// `--watch` watches besides the input itself.
  deps : Array[String]
  /// The input only exports components: it was checked and has no output.
  library : Bool
}

///|
/// Compile one source `text` for the options. `existing` is the current
/// content of the target file (`None` when missing); it decides `--check`
/// and lets a rebuild skip an unchanged write. `read_file` reads the files the
/// source imports.
pub fn build_file(
  file : String,
  text : String,
  existing : String?,
  opts : CliOptions,
  out_is_dir : Bool,
  read_file~ : (String) -> String? = fn(_) { None },
) -> BuildResult {
  let (result, deps) = compile_with_deps(
    file,
    text,
    core_alias=opts.core_alias,
    read_file~,
  )
  match result {
    Err(diags) =>
      {
        status: 1,
        messages: diags.map(fn(d) { d.to_string() }),
        stdout_text: None,
        write: None,
        deps,
        library: false,
      }
    Ok(c) =>
      if c.library {
        // a component library has no generated file; it was checked
        {
          status: 0,
          messages: [
            "luna-tsx: \{file} only exports components (no <Window> root): checked, no output",
          ],
          stdout_text: None,
          write: None,
          deps,
          library: true,
        }
      } else if opts.stdout {
        {
          status: 0,
          messages: [],
          stdout_text: Some(c.code),
          write: None,
          deps,
          library: false,
        }
      } else {
        let target = output_path(file, opts.out, out_is_dir)
        let none = {
          status: 0,
          messages: [],
          stdout_text: None,
          write: None,
          deps,
          library: false,
        }
        if opts.check {
          match existing {
            Some(old) if old == c.code => none
            Some(_) =>
              {
                ..none,
                status: 1,
                messages: [
                  "luna-tsx: \{target} is out of date; regenerate it with: luna-tsx \{file}",
                ],
              }
            None =>
              {
                ..none,
                status: 1,
                messages: [
                  "luna-tsx: \{target} is missing; generate it with: luna-tsx \{file}",
                ],
              }
          }
        } else {
          match existing {
            Some(old) if old == c.code && opts.watch => none
            _ => { ..none, write: Some((target, c.code)), }
          }
        }
      }
  }
}

///|
/// `deps` of every input, flattened and without repeats: the files `--watch`
/// polls besides the inputs.
pub fn all_deps(
  by_input : Map[String, Array[String]],
  inputs : Array[String],
) -> Array[String] {
  let out : Array[String] = []
  for i in inputs {
    match by_input.get(i) {
      Some(ds) =>
        for d in ds {
          if !out.contains(d) && !inputs.contains(d) {
            out.push(d)
          }
        }
      None => ()
    }
  }
  out
}

///|
/// The inputs to recompile after a poll: the ones that changed themselves and
/// those with a changed import, in input order.
pub fn inputs_to_rebuild(
  inputs : Array[String],
  by_input : Map[String, Array[String]],
  changed : Array[String],
) -> Array[String] {
  inputs.filter(fn(i) {
    changed.contains(i) ||
    (match by_input.get(i) {
      Some(ds) => ds.any(fn(d) { changed.contains(d) })
      None => false
    })
  })
}

///|
/// The files whose change signature (`"<mtime>:<size>"`) differs between two
/// polls, in `now`'s order: new files, changed files, and files that
/// disappeared are not reported (a deleted source has nothing to compile).
pub fn changed_sources(
  prev : Map[String, String],
  now : Array[(String, String)],
) -> Array[String] {
  let out : Array[String] = []
  for p in now {
    match prev.get(p.0) {
      Some(sig) if sig == p.1 => ()
      _ => out.push(p.0)
    }
  }
  out
}
