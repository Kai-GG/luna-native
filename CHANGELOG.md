# Changelog

Versions are pre-1.0: minor versions may break the MoonBit API and the host
protocol. The host protocol has its own number (`core.protocol_version`).

## 0.2.0 — host protocol v1

Breaking (migration notes for custom hosts and tools):

- `Element` has a new required field `size : Int32` (0 = share the remaining
  space equally). Prefer the constructors `column`, `row`, `label`, `button`,
  `input`, which default it.
- `core.Counter`, `Counter::press` and `run_counter` are removed. Write an
  `App` (`runtime`, `view`, `on_event`) and call `core.run(host, app)`; the
  sample is `examples/counter`. `run` returns `Result[Unit, RunError]` instead
  of `Bool`.
- `core.update` no longer replaces the whole root when the shape changes: it
  matches by ID and kind, creates/removes only what differs (removals first)
  and remounts a parent's children only when their order changed.
- The runner no longer sends an empty batch for events that change nothing,
  and re-places frames only on resize or when a batch creates/removes nodes.
- The `tests/windows-ui.ps1` and `tests/macos-ui.sh` scripts (old counter
  prototype) are replaced by `tests/windows-app.ps1` and `tests/macos-app.sh`.

Added:

- `core.protocol_version` (1) and `Host::protocol_version` (defaulted);
  `run` rejects other versions with `ProtocolMismatch`.
- `Signal`, `Runtime` (one host event = one commit), `App`, `RunError`.
- `validate` / `TreeError` for the tree invariants the hosts rely on.
- `MemoryHost` (headless reference host) and `TracingHost` (stable `luna:`
  trace of batches, frames and events).
- `examples/counter`: counter + reset + text input, launched by all backends.
- `tests/layering.sh`, `tests/gtk-app.sh`, `tests/windows-app.ps1`,
  `tests/windows-physical.ps1`, `tests/macos-app.sh`; GitHub Actions CI on
  Linux, macOS and Windows.

## 0.1.0 — prototype

GTK 3, AppKit and Win32 hosts, shared row/column layout, single-line text
input, typed events (`Closed`, `Resized`, `Pressed`, `TextChanged`).
