///|
/// `luna-tsx`: the command line front end of the Luna TSX compiler. All the
/// logic (parsing, code generation, argument handling) lives in the pure
/// `tsx` package; this file only does file I/O and sets the exit code.
async fn eprint(s : String) -> Unit {
  write_to(@stdio.stderr, s + "\n")
}

///|
async fn write_to(out : @stdio.Output, s : String) -> Unit {
  out.write(@utf8.encode(s)) catch {
    _ => ()
  }
}

///|
async fn print(s : String) -> Unit {
  write_to(@stdio.stdout, s)
}

///|
async fn read_input(path : String) -> String? {
  Some(@fs.read_text(path)) catch {
    e => {
      eprint("luna-tsx: cannot read \{path}: \{e}")
      None
    }
  }
}

///|
/// Expand directories to the sources inside them (sorted, not recursive).
async fn expand_inputs(inputs : Array[String]) -> Array[String]? {
  let files : Array[String] = []
  for input in inputs {
    let is_dir = try @fs.kind(input) == Directory catch {
      e => {
        eprint("luna-tsx: cannot access \{input}: \{e}")
        return None
      }
    }
    if is_dir {
      let names = @fs.readdir(input, sort=true) catch {
        e => {
          eprint("luna-tsx: cannot list \{input}: \{e}")
          return None
        }
      }
      let base = if input.has_suffix("/") || input.has_suffix("\\") {
        input
      } else {
        input + "/"
      }
      for n in names {
        if @tsx.is_tsx_source(n) {
          files.push(base + n)
        }
      }
    } else {
      files.push(input)
    }
  }
  Some(files)
}

///|
async fn run(args : Array[String]) -> Int32 {
  let opts = match @tsx.parse_args(args) {
    Ok(o) => o
    Err(msg) => {
      eprint("luna-tsx: \{msg}")
      return 2
    }
  }
  if opts.help {
    print(@tsx.help_text())
    return 0
  }
  if opts.show_version {
    print("luna-tsx \{@tsx.version}\n")
    return 0
  }
  let files = match expand_inputs(opts.inputs) {
    Some(f) => f
    None => return 2
  }
  if files.length() == 0 {
    eprint("luna-tsx: no .tsx files found")
    return 2
  }
  let out_is_dir = files.length() > 1 || opts.inputs.length() > 1
  if opts.out is Some(_) && out_is_dir && !opts.check {
    ()
  }
  let mut status = 0
  for file in files {
    let text = match read_input(file) {
      Some(t) => t
      None => return 2
    }
    match @tsx.compile(file, text, core_alias=opts.core_alias) {
      Err(diags) => {
        for d in diags {
          eprint(d.to_string())
        }
        status = 1
      }
      Ok(c) =>
        if opts.stdout {
          print(c.code)
        } else {
          let target = @tsx.output_path(file, opts.out, out_is_dir)
          if opts.check {
            let existing = Some(@fs.read_text(target)) catch { _ => None }
            match existing {
              Some(old) if old == c.code => ()
              Some(_) => {
                eprint(
                  "luna-tsx: \{target} is out of date; regenerate it with: luna-tsx \{file}",
                )
                status = 1
              }
              None => {
                eprint(
                  "luna-tsx: \{target} is missing; generate it with: luna-tsx \{file}",
                )
                status = 1
              }
            }
          } else {
            @fs.write_text(target, c.code) catch {
              e => {
                eprint("luna-tsx: cannot write \{target}: \{e}")
                return 2
              }
            }
          }
        }
    }
  }
  status
}

///|
async fn main {
  let args = @env.args()
  // args[0] is the executable
  let rest : Array[String] = []
  for i in 1..<args.length() {
    rest.push(args[i])
  }
  let code = run(rest)
  if code != 0 {
    @env.exit(code)
  }
}
