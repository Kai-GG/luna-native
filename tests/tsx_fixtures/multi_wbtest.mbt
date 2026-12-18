// Multi-file TSX (multi.luna.tsx imports components from multi_cards,
// multi_badges and, through them, multi_icons) and the conditional JSX
// `cond ? <A /> : <B />` / `cond && <A />`, on a real MemoryHost session.

///|
fn multi_start() -> (@core.Session[@core.MemoryHost, Multi], @core.MemoryHost) {
  let host = @core.MemoryHost::new(width=400, height=300)
  let session = match @core.Session::start(host, Multi::new()) {
    Ok(s) => s
    Err(e) => abort("start failed: \{@core.describe_run_error(e)}")
  }
  (session, host)
}

///|
fn multi_bump(
  session : @core.Session[@core.MemoryHost, Multi],
  host : @core.MemoryHost,
) -> Unit {
  host.push_event(Pressed(id_multi_bump))
  match session.pump() {
    Ok(_) => ()
    Err(e) => abort("pump failed: \{@core.describe_run_error(e)}")
  }
}

///|
/// The texts of the leaves below `id`, in tree order.
fn leaf_texts(host : @core.MemoryHost, id : Int32, out : Array[String]) -> Unit {
  match host.children_of(id) {
    Some(kids) if kids.length() > 0 =>
      for k in kids {
        leaf_texts(host, k, out)
      }
    _ =>
      match host.text_of(id) {
        Some(t) if t != "" => out.push(t)
        _ => ()
      }
  }
}

///|
/// The texts shown by the conditional inside the named `<Column>`: the
/// column holds the `<Show>` container, the container holds the branch.
fn shown(host : @core.MemoryHost, column : Int32) -> Array[String] {
  let out : Array[String] = []
  leaf_texts(host, column, out)
  out
}

///|
test "imported components render with their props, children and aliases" {
  let (_, host) = multi_start()
  let dump = host.dump_window(0)
  // Card (default import) shows its title and the StatCard child; StatCard
  // (named import) builds its label from props; Badge is StatusBadge (alias)
  assert_true(dump.contains("\"Totals\""))
  assert_true(dump.contains("\"count: 1\""))
  assert_true(dump.contains("\"[count]\""))
  assert_true(dump.contains("\"[[n=1]]\""))
  // StatusBadge -> Dot (a transitive import): ok={n() > 1} is false at n=1
  assert_true(dump.contains("\"off\""))
}

///|
test "imported components stay fine-grained: one bump patches text only" {
  let (session, host) = multi_start()
  let before = session.stats()
  multi_bump(session, host)
  let after = session.stats()
  let dump = host.dump_window(0)
  assert_true(dump.contains("\"count: 2\""))
  assert_true(dump.contains("\"[[n=2]]\""))
  assert_true(dump.contains("\"on\""))
  assert_eq(after.view_evals, 1)
  assert_eq(before.view_evals, 1)
  assert_eq(after.full_commits, 0)
}

///|
test "cond ? <A /> : <B /> toggles the branches without a re-render" {
  let (session, host) = multi_start()
  assert_eq(shown(host, id_multi_ternary), ["small"])
  multi_bump(session, host)
  assert_eq(shown(host, id_multi_ternary), ["big"])
  assert_eq(session.stats().view_evals, 1)
  assert_eq(session.stats().full_commits, 0)
}

///|
test "cond && <A /> shows and hides, cond ? <A /> : null has no fallback" {
  let (session, host) = multi_start()
  assert_eq(shown(host, id_multi_and), [])
  assert_eq(shown(host, id_multi_null), [])
  multi_bump(session, host) // n = 2
  assert_eq(shown(host, id_multi_and), [])
  assert_eq(shown(host, id_multi_null), ["greater than one"])
  multi_bump(session, host) // n = 3
  assert_eq(shown(host, id_multi_and), ["more than two"])
  assert_eq(session.stats().view_evals, 1)
  assert_eq(session.stats().full_commits, 0)
}

///|
test "cond ? null : <B /> shows B while the condition is false" {
  let (session, host) = multi_start()
  assert_eq(shown(host, id_multi_inverse), ["one or less"])
  multi_bump(session, host)
  assert_eq(shown(host, id_multi_inverse), [])
  assert_eq(session.stats().full_commits, 0)
}

///|
test "chained ternaries pick the matching branch" {
  let (session, host) = multi_start()
  assert_eq(shown(host, id_multi_chain), ["one"])
  multi_bump(session, host)
  assert_eq(shown(host, id_multi_chain), ["two"])
  multi_bump(session, host)
  assert_eq(shown(host, id_multi_chain), ["many"])
  assert_eq(session.stats().view_evals, 1)
  assert_eq(session.stats().full_commits, 0)
}

///|
test "fragments and nested conditionals work inside branches" {
  let (session, host) = multi_start()
  assert_eq(shown(host, id_multi_fragment), ["none"])
  multi_bump(session, host)
  assert_eq(shown(host, id_multi_fragment), ["a", "b"])
  assert_eq(session.stats().full_commits, 0)
  // nested: flat -> shallow -> deep
  let nested = host.dump_window(0)
  assert_true(nested.contains("\"shallow\""))
  assert_false(nested.contains("\"flat\""))
  multi_bump(session, host)
  assert_true(host.dump_window(0).contains("\"deep\""))
  assert_eq(session.stats().view_evals, 1)
  assert_eq(session.stats().full_commits, 0)
}
