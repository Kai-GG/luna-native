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
  if opts.watch {
    return watch(files, opts, out_is_dir)
  }
  let mut status = 0
  for file in files {
    let text = match read_input(file) {
      Some(t) => t
      None => return 2
    }
    match build_one(file, text, opts, out_is_dir) {
      Some(st) => if st != 0 { status = st }
      None => return 2
    }
  }
  status
}

///|
/// Compile one source and act on the result. `None` is an I/O failure (exit
/// code 2); `Some(1)` means compile errors or stale output.
async fn build_one(
  file : String,
  text : String,
  opts : @tsx.CliOptions,
  out_is_dir : Bool,
) -> Int32? {
  let target = @tsx.output_path(file, opts.out, out_is_dir)
  let existing = if opts.check || opts.watch {
    Some(@fs.read_text(target)) catch { _ => None }
  } else {
    None
  }
  let r = @tsx.build_file(file, text, existing, opts, out_is_dir)
  for m in r.messages {
    eprint(m)
  }
  match r.stdout_text {
    Some(code) => print(code)
    None => ()
  }
  match r.write {
    Some((path, code)) =>
      @fs.write_text(path, code) catch {
        e => {
          eprint("luna-tsx: cannot write \{path}: \{e}")
          return None
        }
      }
    None => ()
  }
  Some(r.status)
}

///|
/// `mtime:size` of a file, or `None` when it cannot be read right now (it is
/// being saved, or deleted): the next poll looks again.
async fn signature(path : String) -> String? {
  Some("\{@fs.mtime(path).msec()}:\{@fs.file_size(path)}") catch {
    _ => None
  }
}

///|
/// `--watch`: compile every input once, then poll mtime and size and
/// recompile the files that changed. A failed compile prints its diagnostics
/// (`file:line:col`) and keeps the previous output; the next save tries again.
async fn watch(
  files : Array[String],
  opts : @tsx.CliOptions,
  out_is_dir : Bool,
) -> Int32 {
  let seen : Map[String, String] = Map([])
  let mut polls = 0
  let mut first = true
  let failing : Map[String, Bool] = Map([])
  while true {
    let now : Array[(String, String)] = []
    for f in files {
      match signature(f) {
        Some(sig) => now.push((f, sig))
        None => ()
      }
    }
    for f in @tsx.changed_sources(seen, now) {
      let mut sig = ""
      for p in now {
        if p.0 == f {
          sig = p.1
        }
      }
      seen[f] = sig
      match read_input(f) {
        Some(text) => {
          let r = build_one(f, text, opts, out_is_dir)
          match r {
            Some(0) => {
              failing[f] = false
              print("luna-tsx: compiled \{f}\n")
            }
            Some(_) => {
              failing[f] = true
              print("luna-tsx: \{f} has errors; keeping the previous output\n")
            }
            None => ()
          }
        }
        None => ()
      }
    }
    if first {
      print("luna-tsx: watching \{files.length()} file(s); press Ctrl+C to stop\n")
      first = false
    }
    polls += 1
    if opts.watch_polls > 0 && polls >= opts.watch_polls {
      // a bounded watch (tests, CI) reports whether the files compile now
      return if failing.values().any(fn(b) { b }) { 1 } else { 0 }
    }
    @async.sleep(opts.watch_interval_ms)
  }
  0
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
