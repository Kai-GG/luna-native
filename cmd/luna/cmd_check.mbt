///|
async fn cmd_check(o : CheckOpts) -> Int32 {
  let proj = match load_project(o.dir, o.entry, o.pkg) {
    Ok(p) => p
    Err(msg) => {
      warn("luna check: \{msg}")
      return 2
    }
  }
  let c = compile_entry(proj.root, proj.entry, true, false)
  if c.status == 2 {
    return 2
  }
  if c.status != 0 {
    warn("luna check: luna-tsx --check failed for \{proj.entry}")
    return 1
  }
  if c.library {
    say(
      "luna check: \{proj.entry} only exports components (checked, no output)",
    )
  } else {
    say("luna check: \{proj.entry} compiles; \{c.target} is up to date")
  }
  if o.tsx_only {
    return 0
  }
  let args = ["check", "--target", "native"]
  match o.pkg {
    Some(p) => args.push(p)
    None => ()
  }
  let shown = args.join(" ")
  say("luna check: moon \{shown}")
  let code = run_cmd("moon", args, proj.root)
  if code != 0 {
    warn("luna check: moon check failed (exit \{code})")
    return 1
  }
  say("luna check: ok")
  0
}
