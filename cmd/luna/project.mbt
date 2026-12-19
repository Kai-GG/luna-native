///|
/// A Luna project: where its entry, its launcher packages and its manifest are.
priv struct Project {
  root : String
  name : String
  /// The moon module name (from moon.mod), e.g. `luna-app/demo`.
  module_name : String
  version : String
  /// The entry `.luna.tsx`, relative to `root`.
  entry : String
  /// `luna.json` `package`: a package for every platform...
  package_all : String?
  /// ...or one per platform.
  package_by_os : Map[String, String]
  /// `luna.json` `luna_path`: the Luna Native checkout the project builds against.
  luna_path : String?
}

///|
fn default_package(platform : String) -> String {
  match platform {
    "macos" => "cmd/main_macos"
    "windows" => "cmd/main_windows"
    _ => "cmd/main"
  }
}

///|
fn Project::package_for(self : Project, platform : String) -> String {
  match self.package_by_os.get(platform) {
    Some(p) => p
    None =>
      match self.package_all {
        Some(p) => p
        None => default_package(platform)
      }
  }
}

///|
async fn load_project(
  dir : String,
  entry_arg : String?,
  package_arg : String?,
  need_entry~ : Bool = true,
) -> Result[Project, String] {
  if !file_exists(dir) {
    return Err("the project directory \{dir} does not exist")
  }
  let mut name : String? = None
  let mut entry : String? = entry_arg
  let mut package_all : String? = package_arg
  let package_by_os : Map[String, String] = Map([])
  let mut luna_path : String? = None
  match read_opt(join(dir, "luna.json")) {
    Some(text) =>
      match (@json.parse(text) catch { e => return Err("luna.json: \{e}") }) {
        Object(m) => {
          match m.get("name") {
            Some(String(s)) => name = Some(s)
            _ => ()
          }
          if entry is None {
            match m.get("entry") {
              Some(String(s)) => entry = Some(s)
              _ => ()
            }
          }
          if package_all is None {
            match m.get("package") {
              Some(String(s)) => package_all = Some(s)
              Some(Object(per)) =>
                for e in per {
                  match e.1 {
                    String(s) => package_by_os[e.0] = s
                    _ => ()
                  }
                }
              _ => ()
            }
          }
          match m.get("luna_path") {
            Some(String(s)) => luna_path = Some(s)
            _ => ()
          }
        }
        _ => return Err("luna.json must hold a JSON object")
      }
    None => ()
  }
  let mod_text = read_opt(join(dir, "moon.mod")).unwrap_or("")
  let module_name = mod_field(mod_text, "name").unwrap_or("")
  let version = mod_field(mod_text, "version").unwrap_or("0.1.0")
  let shown_name = match name {
    Some(n) => n
    None => {
      let tail = match module_name.split("/").last() {
        Some(t) => t.to_owned()
        None => ""
      }
      if tail != "" {
        tail
      } else {
        let abs = @fs.realpath(dir) catch { _ => dir }
        base_of(abs)
      }
    }
  }
  let entry_path = match entry {
    Some(e) => e
    None =>
      if file_exists(join(dir, "app/app.luna.tsx")) {
        "app/app.luna.tsx"
      } else if file_exists(join(dir, "app.luna.tsx")) {
        "app.luna.tsx"
      } else if !need_entry {
        ""
      } else {
        return Err(
          "no entry file: pass one (luna dev path/to/app.luna.tsx), set \"entry\" in luna.json, or create app/app.luna.tsx",
        )
      }
  }
  if entry_path != "" && !file_exists(join(dir, entry_path)) {
    return Err("the entry file \{join(dir, entry_path)} does not exist")
  }
  Ok({
    root: dir,
    name: shown_name,
    module_name,
    version,
    entry: entry_path,
    package_all,
    package_by_os,
    luna_path,
  })
}

///|
/// Where `moon build` puts the executable of `pkg` (the module-name directory
/// appears when the project is built inside a moon.work workspace).
async fn find_binary(
  root : String,
  module_name : String,
  pkg : String,
  mode : String,
) -> String? {
  let base = base_of(pkg)
  let rel = "_build/native/\{mode}/build"
  let cands = [
    join(root, "\{rel}/\{pkg}/\{base}.exe"),
    join(root, "\{rel}/\{module_name}/\{pkg}/\{base}.exe"),
  ]
  for c in cands {
    if file_exists(c) {
      return Some(c)
    }
  }
  None
}

///|
/// The path `moon build` is expected to produce (for plans and messages).
fn expected_binary(root : String, pkg : String, mode : String) -> String {
  join(root, "_build/native/\{mode}/build/\{pkg}/\{base_of(pkg)}.exe")
}

///|
/// What compiling the entry produced.
priv struct Compiled {
  /// `0` ok; `1` compile errors or stale output; `2` I/O failure.
  status : Int32
  /// The `.gen.mbt` the entry compiles to.
  target : String
  /// Imported `.luna.tsx` files.
  deps : Array[String]
  /// The generated file was (re)written, or would be.
  changed : Bool
  /// The entry has no `<Window>` root.
  library : Bool
}

///|
/// Compile one entry the way `luna-tsx` does, reading imports on demand. With
/// `check` nothing is written and a missing/stale output is an error; with
/// `write == false` the output is compiled but left alone (dry runs).
///
/// `file` is relative to the project `root`: that is the path the compiler
/// writes in diagnostics and in the header of the generated file, so the output
/// is the same wherever the project lives and whichever directory `luna` runs in.
async fn compile_entry(
  root : String,
  file : String,
  check : Bool,
  write : Bool,
) -> Compiled {
  let opts = match @tsx.parse_args([file]) {
    Ok(o) => { ..o, check, watch: !check, }
    Err(msg) => {
      warn("luna: \{msg}")
      return {
        status: 2,
        target: "",
        deps: [],
        changed: false,
        library: false,
      }
    }
  }
  let target = @tsx.output_path(file, None, false)
  let text = match read_opt(join(root, file)) {
    Some(t) => t
    None => {
      warn("luna: cannot read \{join(root, file)}")
      return { status: 2, target, deps: [], changed: false, library: false, }
    }
  }
  let existing = read_opt(join(root, target))
  let cache : Map[String, String?] = Map([])
  let mut result : @tsx.BuildResult? = None
  while result is None {
    let misses : Array[String] = []
    let r = @tsx.build_file(file, text, existing, opts, false, read_file=fn(p) {
      match cache.get(p) {
        Some(v) => v
        None => {
          if !misses.contains(p) {
            misses.push(p)
          }
          None
        }
      }
    })
    if misses.length() == 0 {
      result = Some(r)
    } else {
      for p in misses {
        cache[p] = read_opt(join(root, p))
      }
    }
  }
  let r = result.unwrap()
  for m in r.messages {
    warn(m)
  }
  let mut changed = false
  match r.write {
    Some((path, code)) => {
      changed = true
      if write {
        write_file(join(root, path), code) catch {
          e => {
            warn("luna: cannot write \{join(root, path)}: \{e}")
            return { status: 2, target, deps: r.deps, changed, library: false, }
          }
        }
      }
    }
    None => ()
  }
  { status: r.status, target, deps: r.deps, changed, library: r.library, }
}
