///|
async fn write_to(out : @stdio.Output, s : String) -> Unit {
  out.write(@utf8.encode(s)) catch {
    _ => ()
  }
}

///|
async fn say(s : String) -> Unit {
  write_to(@stdio.stdout, s + "\n")
}

///|
async fn warn(s : String) -> Unit {
  write_to(@stdio.stderr, s + "\n")
}

///|
fn is_absolute(p : String) -> Bool {
  p.has_prefix("/") ||
  p.has_prefix("\\") ||
  (p.length() >= 2 && p.get_char(1) == Some(':'))
}

///|
/// `join("proj", "app/x.tsx")`; `.` and absolute parts are not prefixed.
fn join(a : String, b : String) -> String {
  if a == "" || a == "." || is_absolute(b) {
    b
  } else if b == "" || b == "." {
    a
  } else if a.has_suffix("/") || a.has_suffix("\\") {
    a + b
  } else {
    a + "/" + b
  }
}

///|
/// The directory part of a path (`.` when there is none).
fn parent_of(p : String) -> String {
  let cs = p.to_array()
  let mut idx = -1
  for i in 0..<cs.length() {
    if cs[i] == '/' || cs[i] == '\\' {
      idx = i
    }
  }
  if idx < 0 {
    "."
  } else if idx == 0 {
    "/"
  } else {
    String::from_array(cs[0:idx])
  }
}

///|
fn base_of(p : String) -> String {
  @tsx.base_name(p)
}

///|
/// A path with `\` turned into `/` (Windows accepts both; manifests read better).
fn slashes(p : String) -> String {
  p.replace_all(old="\\", new="/")
}

///|
/// Lowercase letters, digits and `-`/`_`; everything else becomes `-`.
fn slugify(name : String) -> String {
  let sb = StringBuilder()
  for c in name {
    if c >= 'A' && c <= 'Z' {
      sb.write_char((c.to_int() + 32).unsafe_to_char())
    } else if (c >= 'a' && c <= 'z') || (c >= '0' && c <= '9') || c == '_' {
      sb.write_char(c)
    } else if c == '-' || c == '.' || c == ' ' {
      sb.write_char('-')
    }
  }
  let s = sb.to_string()
  if s == "" {
    "app"
  } else {
    s
  }
}

///|
async fn make_dirs(path : String) -> Unit {
  @fs.mkdir(path, recursive=true, allow_existing=true)
}

///|
async fn write_file(path : String, content : String) -> Unit {
  make_dirs(parent_of(path))
  @fs.write_text(path, content)
}

///|
async fn read_opt(path : String) -> String? {
  Some(@fs.read_text(path)) catch {
    _ => None
  }
}

///|
async fn file_exists(path : String) -> Bool {
  @fs.exists(path) catch {
    _ => false
  }
}

///|
/// `mtime:size` of a file, `None` while it cannot be read (being saved).
async fn signature(path : String) -> String? {
  Some("\{@fs.mtime(path).msec()}:\{@fs.file_size(path)}") catch {
    _ => None
  }
}

///|
/// The running system: `linux`, `macos` or `windows`.
async fn detect_platform() -> String {
  match @env.get_env_var("OS") {
    Some("Windows_NT") => return "windows"
    _ => ()
  }
  let r = @process.run("uname", ["-s"], stdout=Collect, stderr=Discard) catch {
    _ => return "linux"
  }
  let out = r.stdout_text() catch { _ => "" }
  if out.has_prefix("Darwin") {
    "macos"
  } else {
    "linux"
  }
}

///|
/// Run `program args` in `cwd` with output passed through; the exit code, or
/// `-1` when the program cannot be started.
async fn run_cmd(program : String, args : Array[String], cwd : String) -> Int32 {
  let r = @process.run(program, args, cwd=cwd) catch {
    e => {
      warn("luna: cannot run \{program}: \{e}")
      return -1
    }
  }
  r.exit_code
}

///|
/// The first `version = "x"` / `name = "x"` line of a moon.mod.
fn mod_field(text : String, key : String) -> String? {
  for line in text.split("\n") {
    let l = line.to_owned().trim(chars=" \t\r").to_owned()
    if l.has_prefix(key + " ") || l.has_prefix(key + "=") {
      let parts = l.split("\"").collect()
      if parts.length() >= 2 {
        return Some(parts[1].to_owned())
      }
    }
  }
  None
}

///|
/// An absolute form of `p`: joined to the current directory when relative,
/// without resolving symbolic links (and without Windows `\\?\` prefixes).
fn abs_path(p : String) -> String {
  if is_absolute(p) {
    slashes(p)
  } else {
    match @env.current_dir() {
      Some(cwd) => join(slashes(cwd), slashes(p))
      None => slashes(p)
    }
  }
}
