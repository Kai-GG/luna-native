///|
async fn cmd_new(o : NewOpts) -> Int32 {
  let target = join(o.dir, o.name)
  if file_exists(target) {
    let names = @fs.readdir(target) catch { _ => [] }
    if names.length() > 0 && !o.force {
      warn(
        "luna new: \{target} already exists and is not empty (use --force to write into it)",
      )
      return 2
    }
  }
  // the Luna Native checkout, when the project builds against one
  let mut luna_path : String? = None
  let mut luna_dep = default_luna_dep
  match o.luna_path {
    Some(p) => {
      if !file_exists(p) {
        warn("luna new: --luna-path \{p} does not exist")
        return 2
      }
      let abs = abs_path(p)
      let text = read_opt(join(abs, "moon.mod")).unwrap_or("")
      match mod_field(text, "name") {
        Some("luna-native/luna") => ()
        _ => {
          warn(
            "luna new: --luna-path \{p} is not a luna-native checkout (no moon.mod named luna-native/luna)",
          )
          return 2
        }
      }
      luna_path = Some(abs)
      match mod_field(text, "version") {
        Some(v) => luna_dep = v
        None => ()
      }
    }
    None => ()
  }
  let files = scaffold_files(o.name, o.template, luna_dep, luna_path)
  for f in files {
    write_file(join(target, f.0), f.1) catch {
      e => {
        warn("luna new: cannot write \{join(target, f.0)}: \{e}")
        return 2
      }
    }
  }
  // generate the MoonBit now, so the project builds right away
  let c = compile_entry(target, "app/app.luna.tsx", false, true)
  if c.status != 0 {
    warn("luna new: the template does not compile (this is a bug in luna)")
    return 1
  }
  say(
    "luna new: created \{target} (\{o.template} template, \{files.length() + 1} files)",
  )
  for f in files {
    say("  \{f.0}")
  }
  say("  \{c.target}")
  say("")
  say("Next steps:")
  say("  cd \{target}")
  say("  luna dev            # build, run, and restart on every change")
  say("  luna check          # generated files are current + moon check")
  say("  luna bundle         # release build and packaging")
  0
}
