///|
priv struct DevState {
  proj : Project
  opts : DevOpts
  pkg : String
  mode : String
  mut child : @process.Process?
  mut exe : String
  /// Imported files of the entry (relative to the project root).
  mut deps : Array[String]
  /// The last compile had errors.
  mut failing : Bool
  /// The last `moon build` failed (rebuild even if the generated file is unchanged).
  mut build_pending : Bool
}

///|
async fn DevState::stop_child(self : DevState) -> Unit {
  match self.child {
    Some(p) => {
      say("luna dev: stopping the running app (pid \{p.pid})")
      p.cancel()
      ignore(p.wait())
      self.child = None
    }
    None => ()
  }
}

///|
async fn DevState::start_child(
  self : DevState,
  group : @async.TaskGroup,
) -> Unit {
  let (prog, args) = match self.opts.run_with {
    Some(w) => (w, [self.exe])
    None => (self.exe, [])
  }
  let proc = @process.spawn(
    group,
    prog,
    args,
    cwd=self.proj.root,
    cancel_handler=@process.graceful_cancel(timeout=3000),
  ) catch {
    e => {
      warn("luna dev: cannot start \{prog}: \{e}")
      return
    }
  }
  self.child = Some(proc)
  say("luna dev: started \{self.exe} (pid \{proc.pid})")
}

///|
/// Notice an app that exited by itself (the user closed the window).
async fn DevState::reap(self : DevState) -> Unit {
  match self.child {
    Some(p) =>
      match (p.try_wait() catch { _ => None }) {
        Some(code) => {
          self.child = None
          say("luna dev: the app exited with code \{code}; waiting for changes")
        }
        None => ()
      }
    None => ()
  }
}

///|
/// One compile + build + restart. `first` always builds (moon is incremental);
/// later rounds build only when the generated file changed or the last build
/// failed. `false` when this round failed.
async fn dev_cycle(
  st : DevState,
  group : @async.TaskGroup,
  first : Bool,
) -> Bool {
  let c = compile_entry(st.proj.root, st.proj.entry, false, true)
  if c.status == 2 {
    st.failing = true
    return false
  }
  // a file that does not even parse has no known imports: keep watching the
  // ones it had
  if c.status == 0 || c.deps.length() > 0 {
    st.deps = c.deps
  }
  if c.status != 0 {
    st.failing = true
    say(
      "luna dev: \{st.proj.entry} has errors; keeping the previous build running",
    )
    return false
  }
  st.failing = false
  if c.library {
    warn(
      "luna dev: \{st.proj.entry} only exports components (no <Window> root); nothing to build",
    )
    return false
  }
  if c.changed {
    say("luna dev: generated \{c.target}")
  } else {
    say("luna dev: \{c.target} is unchanged")
  }
  if !first && !c.changed && !st.build_pending {
    return true
  }
  say("luna dev: building \{st.pkg}")
  let code = run_cmd(
    "moon",
    ["build", st.pkg, "--target", "native"],
    st.proj.root,
  )
  if code != 0 {
    st.build_pending = true
    st.failing = true
    say(
      "luna dev: build failed (exit \{code}); keeping the previous build running",
    )
    return false
  }
  st.build_pending = false
  match find_binary(st.proj.root, st.proj.module_name, st.pkg, st.mode) {
    Some(e) => st.exe = e
    None => {
      let build_dir = join(st.proj.root, "_build")
      warn(
        "luna dev: moon built \{st.pkg} but its binary was not found under \{build_dir}",
      )
      st.failing = true
      return false
    }
  }
  say("luna dev: build ok")
  if st.opts.no_run {
    say("luna dev: not starting the app (--no-run)")
    return true
  }
  st.stop_child()
  st.start_child(group)
  true
}

///|
async fn snapshot(st : DevState) -> Array[(String, String)] {
  let now : Array[(String, String)] = []
  for f in [st.proj.entry, ..st.deps] {
    match signature(join(st.proj.root, f)) {
      Some(sig) => now.push((f, sig))
      None => ()
    }
  }
  now
}

///|
async fn dev_plan(st : DevState, platform : String) -> Int32 {
  let c = compile_entry(st.proj.root, st.proj.entry, false, false)
  say("luna dev (dry run): nothing is written, built or started")
  say("  project:  \{st.proj.root} (\{st.proj.name})")
  say("  platform: \{platform}")
  say("  entry:    \{st.proj.entry}")
  let out_note = if c.changed {
    " (would be rewritten)"
  } else {
    " (up to date)"
  }
  say("  output:   \{c.target}\{out_note}")
  let imports = if c.deps.length() == 0 { "(none)" } else { c.deps.join(", ") }
  say("  imports:  \{imports}")
  let watched = [st.proj.entry, ..c.deps].join(", ")
  say("  watch:    \{watched} every \{st.opts.interval_ms} ms")
  say("  build:    moon build \{st.pkg} --target native")
  let exe = expected_binary(st.proj.root, st.pkg, st.mode)
  match st.opts.run_with {
    Some(w) => say("  run:      \{w} \{exe}")
    None => say("  run:      \{exe}")
  }
  if st.opts.no_run {
    say("  (--no-run: the app would not be started)")
  }
  if c.status != 0 {
    return 1
  }
  0
}

///|
async fn cmd_dev(o : DevOpts) -> Int32 {
  let proj = match load_project(o.dir, o.entry, o.pkg) {
    Ok(p) => p
    Err(msg) => {
      warn("luna dev: \{msg}")
      return 2
    }
  }
  let platform = detect_platform()
  let pkg = proj.package_for(platform)
  if !file_exists(join(proj.root, pkg + "/moon.pkg")) {
    warn(
      "luna dev: the package \{pkg} does not exist in \{proj.root}; pass --package <pkg> or set \"package\" in luna.json",
    )
    return 2
  }
  let st : DevState = {
    proj,
    opts: o,
    pkg,
    mode: "debug",
    child: None,
    exe: "",
    deps: [],
    failing: false,
    build_pending: false,
  }
  if o.dry_run {
    return dev_plan(st, platform)
  }
  let mut result = 0
  @async.with_task_group(async fn(group) {
    let ok = dev_cycle(st, group, true)
    if o.once {
      result = if ok { 0 } else { 1 }
      match st.child {
        Some(p) => {
          let code = p.wait()
          st.child = None
          if code != 0 {
            result = 1
          }
        }
        None => ()
      }
      return
    }
    let seen : Map[String, String] = Map([])
    let mut now = snapshot(st)
    for p in now {
      seen[p.0] = p.1
    }
    say("luna dev: watching \{now.length()} file(s); press Ctrl+C to stop")
    let mut polls = 0
    while true {
      @async.sleep(o.interval_ms)
      st.reap()
      now = snapshot(st)
      let changed = @tsx.changed_sources(seen, now)
      if changed.length() > 0 {
        for f in changed {
          say("luna dev: \{f} changed")
        }
        ignore(dev_cycle(st, group, false))
        // the files of the new build are the baseline for the next poll
        now = snapshot(st)
        for p in now {
          seen[p.0] = p.1
        }
      }
      polls = polls + 1
      if o.polls > 0 && polls >= o.polls {
        break
      }
    }
    st.stop_child()
    result = if st.failing { 1 } else { 0 }
  })
  result
}
