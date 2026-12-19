///|
/// One loaded `.luna.tsx` file: its top-level items and the component names
/// visible in it.
priv struct Module {
  file : String
  src : Src
  items : Array[TopItem]
  /// The components defined in this file, in order.
  comps : Array[Component]
  /// Component names visible in this file: its own and the imported ones, by
  /// local name. Shared with `Component::ns` of every component of the file.
  ns : Map[String, Component]
  /// The top-level helper functions and constants of this file (not the
  /// components), exported or not, by the name they are written with.
  helpers : Map[String, Helper]
  /// The helpers of other files that this file imports: local name, the
  /// module that defines it and the name it has there.
  imported : Array[ImportedHelper]
  mut default_comp : Component?
}

///|
/// A top-level `function` / `const` of a file. Every file has its own symbol
/// table: the entry file's helpers keep their names in the generated MoonBit,
/// those of an imported file get the file's prefix (`lib__shout`), so two files
/// may use the same names (see `Loader::assign_symbols`).
priv struct Helper {
  kind : String
  exported : Bool
  off : Int32
  /// The name in the generated MoonBit; set once all modules are loaded.
  mut mbt : String
}

///|
priv struct ImportedHelper {
  local_name : String
  imported : String
  dep : Module
}

///|
/// Loads the entry file and, depth first, the files it imports.
priv struct Loader {
  read_file : (String) -> String?
  mods : Map[String, Module]
  /// Loaded modules, dependencies before the modules that import them.
  order : Array[Module]
  /// The import path being followed: `(file, "file:line:col of the import
  /// that leads to the next entry")`.
  chain : Array[(String, String)]
  diags : Array[Diagnostic]
  /// Every imported file (not the entry), in the order first reached.
  deps : Array[String]
}

///|
fn Loader::new(read_file : (String) -> String?) -> Loader {
  { read_file, mods: Map([]), order: [], chain: [], diags: [], deps: [], }
}

///|
/// `a/./b/../c.tsx` -> `a/c.tsx`. Both `/` and `\` separate; the result uses
/// `sep`. A leading separator (absolute path) and a Windows drive are kept.
fn normalize_path(path : String, sep : String) -> String {
  let parts : Array[String] = []
  let cur = StringBuilder()
  let segs : Array[String] = []
  for c in path {
    if c == '/' || c == '\\' {
      segs.push(cur.to_string())
      cur.reset()
    } else {
      cur.write_char(c)
    }
  }
  segs.push(cur.to_string())
  for i in 0..<segs.length() {
    let s = segs[i]
    if i == 0 && s == "" && segs.length() > 1 {
      parts.push("") // absolute
    } else if s == "" || s == "." {
      ()
    } else if s == ".." {
      if parts.length() > 0 &&
        parts[parts.length() - 1] != ".." &&
        parts[parts.length() - 1] != "" &&
        !(parts.length() == 1 && parts[0].has_suffix(":")) {
        ignore(parts.pop())
      } else if parts.length() > 0 && parts[0] == "" && parts.length() == 1 {
        () // `/..` is `/`
      } else {
        parts.push("..")
      }
    } else {
      parts.push(s)
    }
  }
  if parts.length() == 1 && parts[0] == "" {
    return sep
  }
  parts.join(sep)
}

///|
/// The identity of a file: its normalized path.
fn mkey(path : String) -> String {
  normalize_path(path, "/")
}

///|
fn path_sep(file : String) -> String {
  if file.contains("\\") && !file.contains("/") {
    "\\"
  } else {
    "/"
  }
}

///|
/// The files a relative import `spec` of `from_file` can mean: the specifier
/// as written when it ends in `.luna.tsx` / `.tsx`, otherwise both extensions.
fn module_candidates(from_file : String, spec : String) -> Array[String] {
  let sep = path_sep(from_file)
  let i = last_separator(from_file)
  let dir = if i < 0 { "" } else { substr(from_file, 0, i) }
  let joined = if dir == "" && !from_file.has_prefix("/") && i < 0 {
    spec
  } else if i == 0 {
    "/" + spec
  } else {
    dir + "/" + spec
  }
  let base = normalize_path(joined, sep)
  if spec.has_suffix(".luna.tsx") || spec.has_suffix(".tsx") {
    [base]
  } else {
    [base + ".luna.tsx", base + ".tsx"]
  }
}

///|
fn has_unsupported_extension(spec : String) -> Bool {
  spec.has_suffix(".ts") ||
  spec.has_suffix(".js") ||
  spec.has_suffix(".jsx") ||
  spec.has_suffix(".mjs") ||
  spec.has_suffix(".json") ||
  spec.has_suffix(".mbt")
}

///|
fn Loader::err(self : Loader, src : Src, off : Int32, message : String) -> Unit {
  self.diags.push(src.diag(off, message))
}

///|
/// The name declared by a `const NAME ...` / `let NAME ...` item.
fn const_name(toks : Array[Tok]) -> (String, Int32) {
  if toks.length() >= 2 {
    (toks[1].text, toks[1].off)
  } else {
    ("", 0)
  }
}

///|
/// Parse `file` and everything it imports. `None` when the file itself does
/// not parse (the diagnostic is in `self.diags`).
fn Loader::load(self : Loader, file : String, text : String) -> Module? {
  let src = Src::new(file, text)
  let items = parse_source(src) catch {
    Fail(d) => {
      self.diags.push(d)
      return None
    }
  }
  let m : Module = {
    file,
    src,
    items,
    comps: [],
    ns: Map([]),
    helpers: Map([]),
    imported: [],
    default_comp: None,
  }
  for it in items {
    match it {
      Component(c) =>
        if m.ns.contains(c.name) {
          self.err(src, c.off, "component \{c.name} is defined twice")
        } else if known_tags.contains(c.name) {
          self.err(
            src,
            c.off,
            "component name \{c.name} clashes with the built-in <\{c.name}> tag",
          )
        } else {
          m.ns[c.name] = c
          m.comps.push(c)
          if c.is_default && m.default_comp is None {
            m.default_comp = Some(c)
          }
        }
      Func(f) => self.add_helper(m, "function", f.name, f.off, f.exported)
      Const(toks, exported) => {
        let (name, off) = const_name(toks)
        if name != "" {
          self.add_helper(m, "constant", name, off, exported)
        }
      }
      _ => ()
    }
  }
  // follow the imports
  self.chain.push((file, ""))
  let deps_of : Array[(ImportDecl, Module)] = []
  for it in items {
    match it {
      Import(d) =>
        match self.load_import(m, d) {
          Some(dep) => deps_of.push((d, dep))
          None => ()
        }
      _ => ()
    }
  }
  ignore(self.chain.pop())
  // bind the imported names
  for p in deps_of {
    let (d, dep) = p
    for n in d.names {
      self.bind_import(m, d, n, dep)
    }
  }
  // every component of the file sees the same names
  for c in m.comps {
    for e in m.ns {
      c.ns[e.0] = e.1
    }
  }
  self.mods[mkey(file)] = m
  self.order.push(m)
  Some(m)
}

///|
/// Register a helper of `m`; a second one of the same name in the same file
/// is an error (other files may use the name freely).
fn Loader::add_helper(
  self : Loader,
  m : Module,
  kind : String,
  name : String,
  off : Int32,
  exported : Bool,
) -> Unit {
  match m.helpers.get(name) {
    Some(prev) => {
      let (line, col) = m.src.line_col(prev.off)
      self.err(
        m.src,
        off,
        "\{kind} \{name} is already defined at \{m.file}:\{line}:\{col}",
      )
    }
    None => m.helpers[name] = { kind, exported, off, mbt: name, }
  }
}

///|
fn Loader::load_import(self : Loader, m : Module, d : ImportDecl) -> Module? {
  let (line, col) = m.src.line_col(d.spec_off)
  let site = "\{m.file}:\{line}:\{col}"
  self.chain[self.chain.length() - 1] = (m.file, site)
  if has_unsupported_extension(d.spec) {
    self.err(
      m.src,
      d.spec_off,
      "cannot import \"\{d.spec}\": luna-tsx only imports .luna.tsx / .tsx component files",
    )
    return None
  }
  let cands = module_candidates(m.file, d.spec)
  // the first candidate that is already loaded, being loaded, or readable
  let mut found : String? = None
  let mut text = ""
  for c in cands {
    if found is None {
      if self.mods.contains(mkey(c)) ||
        self.chain.any(fn(e) { mkey(e.0) == mkey(c) }) {
        found = Some(c)
      } else {
        match (self.read_file)(c) {
          Some(t) => {
            found = Some(c)
            text = t
          }
          None => ()
        }
      }
    }
  }
  let key = match found {
    Some(k) => k
    None => {
      self.err(
        m.src,
        d.spec_off,
        "cannot find module \"\{d.spec}\" (looked for \{cands.join(", ")})",
      )
      return None
    }
  }
  // an import cycle: the file is on the path being followed
  let nk = mkey(key)
  let mut start = -1
  for i in 0..<self.chain.length() {
    if start < 0 && mkey(self.chain[i].0) == nk {
      start = i
    }
  }
  if start >= 0 {
    let edges : Array[String] = []
    for i in start..<self.chain.length() {
      let next = if i + 1 < self.chain.length() {
        self.chain[i + 1].0
      } else {
        key
      }
      edges.push("\{self.chain[i].1} imports \{next}")
    }
    self.err(m.src, d.spec_off, "import cycle: \{edges.join(", ")}")
    return None
  }
  match self.mods.get(nk) {
    Some(dep) => Some(dep)
    None =>
      if self.deps.contains(key) {
        None // it failed to parse before; that was reported once
      } else {
        self.deps.push(key)
        self.load(key, text)
      }
  }
}

///|
fn Loader::bind_import(
  self : Loader,
  m : Module,
  d : ImportDecl,
  n : ImportName,
  dep : Module,
) -> Unit {
  let target : Component? = if n.is_default {
    match dep.default_comp {
      Some(c) => Some(c)
      None => {
        self.err(
          m.src,
          n.off,
          "\"\{d.spec}\" has no default export; write 'export default function Name()' in it, or import by name: import { Name } from \"\{d.spec}\"",
        )
        return
      }
    }
  } else {
    let mut own : Component? = None
    for c in dep.comps {
      if c.name == n.imported {
        own = Some(c)
      }
    }
    match own {
      Some(c) =>
        if c.exported {
          Some(c)
        } else {
          self.err(
            m.src,
            n.off,
            "component \{n.imported} is not exported by \"\{d.spec}\"; write 'export function \{n.imported}' there",
          )
          return
        }
      None => None
    }
  }
  match target {
    Some(c) =>
      if known_tags.contains(n.local_name) {
        self.err(
          m.src,
          n.off,
          "imported component name \{n.local_name} clashes with the built-in <\{n.local_name}> tag",
        )
      } else if m.ns.contains(n.local_name) {
        self.err(
          m.src,
          n.off,
          "'\{n.local_name}' is already defined or imported in this file",
        )
      } else {
        m.ns[n.local_name] = c
      }
    None =>
      match dep.helpers.get(n.imported) {
        Some(h) =>
          if !h.exported {
            self.err(
              m.src,
              n.off,
              "\{h.kind} \{n.imported} is not exported by \"\{d.spec}\"; write 'export \{if h.kind == "function" { "function" } else { "const" }} \{n.imported}' there",
            )
          } else if m.helpers.contains(n.local_name) ||
            m.imported.any(fn(i) { i.local_name == n.local_name }) {
            self.err(
              m.src,
              n.off,
              "'\{n.local_name}' is already defined or imported in this file",
            )
          } else {
            m.imported.push({
              local_name: n.local_name,
              imported: n.imported,
              dep,
            })
          }
        None => {
          let exported = dep.comps
            .filter(fn(c) { c.exported })
            .map(fn(c) { c.name })
          let hs = dep.helpers
            .iter()
            .filter(fn(e) { e.1.exported })
            .map(fn(e) { e.0 })
            .collect()
          let all = exported + hs
          let hint = if all.length() > 0 {
            "; it exports \{all.join(", ")}"
          } else {
            ""
          }
          self.err(
            m.src,
            n.off,
            "\"\{d.spec}\" has no export named \{n.imported}\{hint}",
          )
        }
      }
  }
}

///|
/// The path of `file` as name segments: `a/b/utils.luna.tsx` -> `a`, `b`,
/// `utils`. Each segment is reduced to identifier characters.
fn module_segments(file : String) -> Array[String] {
  let out : Array[String] = []
  let raw = mkey(file).split("/").map(fn(x) { x.to_owned() }).collect()
  for i in 0..<raw.length() {
    let mut seg = raw[i]
    if seg == "" || seg == "." || seg == ".." {
      continue
    }
    if i == raw.length() - 1 {
      if seg.has_suffix(".luna.tsx") {
        seg = substr(seg, 0, seg.length() - 9)
      } else if seg.has_suffix(".tsx") {
        seg = substr(seg, 0, seg.length() - 4)
      }
    }
    let sb = StringBuilder()
    for c in seg {
      sb.write_char(if is_ident_char(c) { c } else { '_' })
    }
    let t = sb.to_string()
    if t != "" {
      out.push(t)
    }
  }
  out
}

///|
/// The last `k` segments joined with `_` (all of them when there are fewer).
fn segments_tail(segs : Array[String], k : Int32) -> String {
  let from = if k >= segs.length() { 0 } else { segs.length() - k }
  segs[from:].iter().collect().join("_")
}

///|
/// A name fragment that is safe at the start of a MoonBit value name: it starts
/// with a lowercase letter.
fn lower_start(s : String) -> String {
  if s == "" {
    return "m"
  }
  let cs = s.to_array()
  let c = cs[0]
  if c >= 'A' && c <= 'Z' {
    cs[0] = (c.to_int() + 32).unsafe_to_char()
    String::from_array(cs[:])
  } else if c >= 'a' && c <= 'z' {
    s
  } else {
    "m_" + s
  }
}

///|
/// The prefix of every non-entry module: its file name without extension
/// (`utils.luna.tsx` -> `utils`), preceded by as many parent directories as it
/// takes to tell it from every other module (`a/utils` and `b/utils` ->
/// `a_utils`, `b_utils`). Deterministic for a given set of files.
fn module_prefixes(mods : Array[Module], entry : Module) -> Map[String, String] {
  let chosen : Map[String, String] = Map([])
  let used : Map[String, Bool] = Map([])
  let segs : Map[String, Array[String]] = Map([])
  let pending : Array[Module] = []
  for m in mods {
    if mkey(m.file) != mkey(entry.file) {
      segs[mkey(m.file)] = module_segments(m.file)
      pending.push(m)
    }
  }
  let mut k = 1
  let mut left = pending
  while left.length() > 0 && k <= 32 {
    let counts : Map[String, Int32] = Map([])
    for m in left {
      let c = lower_start(segments_tail(segs[mkey(m.file)], k))
      counts[c] = counts.get_or_default(c, 0) + 1
    }
    let rest : Array[Module] = []
    for m in left {
      let c = lower_start(segments_tail(segs[mkey(m.file)], k))
      if counts[c] == 1 && !used.contains(c) {
        chosen[mkey(m.file)] = c
        used[c] = true
      } else {
        rest.push(m)
      }
    }
    left = rest
    k = k + 1
  }
  // identical sanitized paths (`a-b.tsx` and `a_b.tsx`): number them
  let mut n = 2
  for m in left {
    let base = lower_start(segments_tail(segs[mkey(m.file)], 1))
    let mut c = "\{base}\{n}"
    while used.contains(c) {
      n = n + 1
      c = "\{base}\{n}"
    }
    chosen[mkey(m.file)] = c
    used[c] = true
    n = n + 1
  }
  chosen
}

///|
/// Give every top-level helper function and constant its name in the one
/// generated MoonBit package, and fill each file's symbol table.
///
/// The entry file keeps the names it was written with. A helper of an imported
/// file is `<file prefix>__<name>` (`lib__shout`), exported or not, so two
/// files can define the same `const TITLE` or `function format` without
/// clashing, and an import can rename a helper (`import { shout as yell }`).
fn Loader::assign_symbols(self : Loader, entry : Module) -> Unit {
  let prefixes = module_prefixes(self.order, entry)
  let taken : Map[String, String] = Map([])
  for m in self.order {
    let is_entry = mkey(m.file) == mkey(entry.file)
    for e in m.helpers {
      let (name, h) = e
      h.mbt = if is_entry {
        name
      } else {
        "\{prefixes.get_or_default(mkey(m.file), "m")}__\{name}"
      }
      let (line, col) = m.src.line_col(h.off)
      match taken.get(h.mbt) {
        Some(prev) =>
          self.err(
            m.src,
            h.off,
            "\{h.kind} \{name} would be generated as \{h.mbt}, which is already the name of the helper at \{prev}; rename one of them",
          )
        None => taken[h.mbt] = "\{m.file}:\{line}:\{col}"
      }
      if h.mbt != name {
        m.src.syms[name] = h.mbt
      }
    }
  }
  for m in self.order {
    for i in m.imported {
      match i.dep.helpers.get(i.imported) {
        Some(h) => if h.mbt != i.local_name { m.src.syms[i.local_name] = h.mbt }
        None => ()
      }
    }
  }
}
