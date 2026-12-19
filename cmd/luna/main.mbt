///|
/// `luna`: the developer CLI of Luna Native. The compiler stays in the pure
/// `tsx` package; this binary adds the project scaffolding, the watch loop and
/// the packaging around it (file and process I/O only).
async fn run(args : Array[String]) -> Int32 {
  let cmd = parse_command(args) catch {
    UsageError(msg) => {
      warn("luna: \{msg}")
      return 2
    }
  }
  match cmd {
    Help(text) => {
      say(text.trim_end(chars="\n").to_owned())
      0
    }
    Version => {
      say("luna \{luna_version}")
      0
    }
    New(o) => cmd_new(o)
    Dev(o) => cmd_dev(o)
    Check(o) => cmd_check(o)
    Bundle(o) => cmd_bundle(o)
  }
}

///|
async fn main {
  let args = @env.args()
  let rest : Array[String] = []
  for i in 1..<args.length() {
    rest.push(args[i])
  }
  let code = run(rest)
  if code != 0 {
    @env.exit(code)
  }
}
