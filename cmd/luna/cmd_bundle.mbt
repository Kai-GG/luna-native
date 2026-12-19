///|
/// The license files that travel with every bundle (Apache-2.0 section 4(d)):
/// where they live and where they go in the bundle.
priv struct LicenseFile {
  src : String
  /// Path inside the bundle.
  dest : String
}

///|
fn platform_tag(platform : String) -> String {
  match platform {
    "macos" => "macos-arm64"
    "windows" => "windows-x64"
    _ => "linux-x64"
  }
}

///|
fn archive_name(slug : String, version : String, platform : String) -> String {
  let ext = if platform == "linux" { "tar.gz" } else { "zip" }
  "\{slug}-\{version}-\{platform_tag(platform)}.\{ext}"
}

///|
/// Where Luna Native's own LICENSE / NOTICE / taffy/LICENSE-MIT are: the
/// checkout named in luna.json, the project itself (inside the checkout), or
/// the dependency downloaded by moon.
async fn find_luna_root(proj : Project) -> String? {
  let cands : Array[String] = []
  match proj.luna_path {
    Some(p) => cands.push(p)
    None => ()
  }
  cands.push(proj.root)
  cands.push(join(proj.root, ".mooncakes/luna-native/luna"))
  for c in cands {
    if file_exists(join(c, "NOTICE")) &&
      file_exists(join(c, "LICENSE")) &&
      file_exists(join(c, "taffy/LICENSE-MIT")) {
      return Some(c)
    }
  }
  None
}

///|
async fn same_dir(a : String, b : String) -> Bool {
  let ra = @fs.realpath(a) catch { _ => a }
  let rb = @fs.realpath(b) catch { _ => b }
  ra == rb
}

///|
/// The license files of a bundle and where they sit. Inside the Luna Native
/// checkout they are at the top level, like the release archives; in an
/// application project the application's own LICENSE / NOTICE stay at the top
/// and Luna Native's go to `licenses/luna-native/` (NOTICE names
/// `taffy/LICENSE-MIT` relative to itself, so the layout is kept below it).
async fn license_files(
  proj : Project,
  luna_root : String,
) -> Array[LicenseFile] {
  let out : Array[LicenseFile] = []
  let own = same_dir(luna_root, proj.root)
  let prefix = if own { "" } else { "licenses/luna-native/" }
  if !own {
    for f in ["LICENSE", "NOTICE"] {
      if file_exists(join(proj.root, f)) {
        out.push({ src: join(proj.root, f), dest: f, })
      }
    }
  }
  for f in ["LICENSE", "NOTICE", "taffy/LICENSE-MIT"] {
    out.push({ src: join(luna_root, f), dest: prefix + f, })
  }
  out
}

///|
fn bundle_readme(name : String, version : String, platform : String) -> String {
  let req = match platform {
    "linux" =>
      "Requirements: the GTK 3 runtime (libgtk-3-0) and an X11 or Wayland display.\n  Debian/Ubuntu:  sudo apt install libgtk-3-0"
    "windows" =>
      "Requirements: Windows 10 or later. Unzip the folder and run the .exe; no installer is needed."
    _ => "Requirements: macOS 13 or later on Apple Silicon."
  }
  "\{name} \{version} - \{platform_tag(platform)}\n\n\{req}\n\nBuilt with Luna Native, a MoonBit desktop UI framework.\nhttps://github.com/Kai-GG/luna-native  (Apache-2.0, see the license files in this archive)\n"
}

///|
async fn copy_file(src : String, dest : String) -> Unit {
  let data = @fs.read_binary(src)
  make_dirs(parent_of(dest))
  @fs.write_binary(dest, data)
}

///|
async fn cmd_bundle(o : BundleOpts) -> Int32 {
  let proj = match load_project(o.dir, o.entry, o.pkg, need_entry=false) {
    Ok(p) => p
    Err(msg) => {
      warn("luna bundle: \{msg}")
      return 2
    }
  }
  let platform = match o.platform {
    Some(p) => p
    None => detect_platform()
  }
  let pkg = proj.package_for(platform)
  if !file_exists(join(proj.root, pkg + "/moon.pkg")) {
    warn(
      "luna bundle: the package \{pkg} does not exist in \{proj.root}; pass --package <pkg> or set \"package\" in luna.json",
    )
    return 2
  }
  let name = match o.name {
    Some(n) => n
    None => proj.name
  }
  let slug = slugify(name)
  let version = match o.version {
    Some(v) => v
    None => proj.version
  }
  let archive = join(o.out, archive_name(slug, version, platform))
  let luna_root = match find_luna_root(proj) {
    Some(r) => r
    None => {
      warn(
        "luna bundle: cannot find Luna Native's LICENSE, NOTICE and taffy/LICENSE-MIT (looked next to the project, in the luna_path of luna.json and in .mooncakes); they must travel with every archive",
      )
      return 1
    }
  }
  let licenses = license_files(proj, luna_root)
  // the generated MoonBit must be current before it is shipped
  if proj.entry != "" {
    let c = compile_entry(proj.root, proj.entry, true, false)
    if c.status != 0 {
      warn(
        "luna bundle: \{proj.entry} does not compile or its generated file is out of date (run luna dev or luna-tsx)",
      )
      return 1
    }
  }
  let exe_in_bundle = if platform == "windows" { slug + ".exe" } else { slug }
  let contents : Array[String] = []
  if platform == "macos" {
    contents.push(
      "\{name}.app (Contents/MacOS/\{slug}, Info.plist, AppIcon.icns, Resources/LICENSE, NOTICE, taffy/LICENSE-MIT)",
    )
  } else {
    contents.push(exe_in_bundle)
    contents.push("README.txt")
    for l in licenses {
      contents.push(l.dest)
    }
  }
  let bin = expected_binary(proj.root, pkg, "release")
  if o.dry_run {
    say("luna bundle (dry run): nothing is built or written")
    say("  project:   \{proj.root} (\{name} \{version})")
    say("  platform:  \{platform}")
    say("  build:     moon build \{pkg} --target native --release")
    say("  binary:    \{bin}")
    match platform {
      "macos" => {
        let script = join(luna_root, "scripts/package-macos.sh")
        say("  package:   sh \{script} \{o.out} (LUNA_TARGET=\{pkg})")
        say(
          "  archive:   ditto -c -k --sequesterRsrc --keepParent \"\{name}.app\" \{archive}",
        )
      }
      "windows" => say("  archive:   \{archive} (Compress-Archive)")
      _ => say("  archive:   \{archive} (tar -czf)")
    }
    say("  contents:")
    for c in contents {
      say("    \{c}")
    }
    for l in licenses {
      say("  license:   \{l.src} ok")
    }
    return 0
  }
  // build
  say("luna bundle: moon build \{pkg} --target native --release")
  make_dirs(o.out)
  if platform == "macos" {
    return bundle_macos(
      proj,
      luna_root,
      pkg,
      name,
      slug,
      version,
      o.out,
      archive,
    )
  }
  let code = run_cmd(
    "moon",
    ["build", pkg, "--target", "native", "--release"],
    proj.root,
  )
  if code != 0 {
    warn("luna bundle: moon build failed (exit \{code})")
    return 1
  }
  let built = match find_binary(proj.root, proj.module_name, pkg, "release") {
    Some(b) => b
    None => {
      warn(
        "luna bundle: the release binary of \{pkg} was not found (expected \{bin})",
      )
      return 1
    }
  }
  let stage = join(o.out, "\{slug}-\{version}-\{platform_tag(platform)}.stage")
  @fs.remove(stage, recursive=true, allow_missing=true) catch {
    _ => ()
  }
  make_dirs(stage)
  copy_file(built, join(stage, exe_in_bundle)) catch {
    e => {
      warn("luna bundle: cannot stage the binary: \{e}")
      return 1
    }
  }
  if platform != "windows" {
    @fs.chmod(join(stage, exe_in_bundle), 0o755) catch {
      _ => ()
    }
  }
  write_file(join(stage, "README.txt"), bundle_readme(name, version, platform))
  for l in licenses {
    copy_file(l.src, join(stage, l.dest)) catch {
      e => {
        warn("luna bundle: cannot copy \{l.src}: \{e}")
        return 1
      }
    }
  }
  @fs.remove(archive, allow_missing=true) catch {
    _ => ()
  }
  let abs_archive = abs_path(o.out)
  let archive_path = join(abs_archive, archive_name(slug, version, platform))
  let pack = if platform == "windows" {
    run_cmd(
      "powershell",
      [
        "-NoProfile",
        "-NonInteractive",
        "-Command",
        "Compress-Archive -Path '\{stage}/*' -DestinationPath '\{archive_path}' -Force",
      ],
      ".",
    )
  } else {
    let members : Array[String] = []
    for c in contents {
      // top-level entries only: tar adds directories recursively
      let top = match c.split("/").next() {
        Some(t) => t.to_owned()
        None => c
      }
      if !members.contains(top) {
        members.push(top)
      }
    }
    run_cmd(
      "tar",
      [
        "--owner=0", "--group=0", "--numeric-owner", "-czf", archive_path, "-C",
        stage, ..members,
      ],
      ".",
    )
  }
  @fs.remove(stage, recursive=true, allow_missing=true) catch {
    _ => ()
  }
  if pack != 0 {
    warn("luna bundle: could not create \{archive} (exit \{pack})")
    return 1
  }
  say("luna bundle: wrote \{archive}")
  0
}

///|
/// macOS: `scripts/package-macos.sh` of the Luna Native checkout builds the
/// release binary, checks it, writes the `.app` (Info.plist, icon, license
/// files) and signs it ad hoc; the `.app` is then zipped with `ditto`.
async fn bundle_macos(
  proj : Project,
  luna_root : String,
  pkg : String,
  name : String,
  slug : String,
  version : String,
  out : String,
  archive : String,
) -> Int32 {
  let script = join(luna_root, "scripts/package-macos.sh")
  if !file_exists(script) {
    warn("luna bundle: \{script} not found (it ships with Luna Native)")
    return 1
  }
  let env : Map[String, String] = Map([])
  env["LUNA_TARGET"] = pkg
  env["LUNA_APP_NAME"] = name
  env["LUNA_EXEC_NAME"] = slug
  env["LUNA_BUNDLE_ID"] = "app.luna." + slug.replace_all(old="_", new="-")
  env["LUNA_APP_VERSION"] = version
  env["LUNA_PROJECT_DIR"] = abs_path(proj.root)
  let out_abs = abs_path(out)
  let r = @process.run("sh", [script, out_abs], extra_env=env, cwd=proj.root) catch {
    e => {
      warn("luna bundle: cannot run \{script}: \{e}")
      return 1
    }
  }
  if r.exit_code != 0 {
    warn("luna bundle: package-macos.sh failed (exit \{r.exit_code})")
    return 1
  }
  let app = join(out, "\{name}.app")
  @fs.remove(archive, allow_missing=true) catch {
    _ => ()
  }
  let code = run_cmd(
    "ditto",
    ["-c", "-k", "--sequesterRsrc", "--keepParent", app, archive],
    ".",
  )
  if code != 0 {
    warn("luna bundle: ditto failed (exit \{code})")
    return 1
  }
  say("luna bundle: wrote \{archive}")
  0
}
