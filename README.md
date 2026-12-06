# Luna Native

An early MoonBit experiment for a shared desktop UI engine. It is not yet a
desktop framework: no native window, layout engine, platform backend, or public
application runner exists.

The design takes inspiration from [NSH](https://github.com/longbridge/nsh) and
[NSGo](https://github.com/nsgo-dev/nsgo/blob/main/ARCHITECTURE.md): application
state produces an element tree, and a host applies a batch of tree mutations.
The implementation here is independent and deliberately much smaller.

## Prototype

`core` contains elements, a counter state and event handler, and a typed patch
protocol. `initial` emits creates in parent-first order; `update` emits text
changes for an unchanged tree shape and otherwise replaces the entire root.
Hosts must interpret `Remove` as recursively removing the subtree. ID 0 denotes
the host root and application element IDs must be unique and nonzero. The current
prototype assumes valid trees and does not validate these invariants. Patches are
in-memory MoonBit values, not yet a serialized or stable FFI protocol.

Run `moon test` with the MoonBit toolchain. Tests exercise initial mounting,
state transitions, targeted events, and structural replacement.
The native and JavaScript targets passed four tests on Linux during initial
development; neither test run opens a window.

## Next steps

Define a stable host ABI and event queue, validate IDs, implement layout, and
connect native platform hosts (GTK on Linux, AppKit on macOS, and Win32 on
Windows). Each host needs its own build and interaction tests. None of the three
platforms currently has a native implementation or has been verified.
