# Luna Native

An experimental MoonBit desktop UI core with a Linux GTK 3 counter prototype.
The architecture is inspired by [NSH](https://github.com/longbridge/nsh) and
[NSGo](https://github.com/nsgo-dev/nsgo/blob/main/ARCHITECTURE.md): application
state produces a tree, and a native host applies batches of mutations and sends
events back. This is an independent, deliberately small implementation.

## Run on Linux

Install the MoonBit toolchain and GTK 3 runtime (`libgtk-3.so.0`), then run:

```sh
moon run cmd/counter --target native
```

The GTK backend dynamically loads the runtime and does not require GTK headers.
It needs an X11 or Wayland display and a C compiler. A missing runtime or display
produces a message and a nonzero exit. The window contains a label and button.

## Test

```sh
moon test core --target native
moon test core --target js
NO_AT_BRIDGE=1 xvfb-run -a moon test --target native
moon build tests/gtk_input --target native
timeout 15s xvfb-run -a sh tests/gtk-input.sh
```

The last two commands also require Xvfb and xdotool. They send real keyboard
input through X11 and check that the GTK label reflects the MoonBit state.
Core tests need no display. GTK's white-box test opens one window per process,
exercises nested boxes, errors, UTF-8, queued events and subtree replacement.

## Current contract and limits

`core.Host` is a MoonBit interface: the UI thread serially applies batches,
waits for a button ID (0 means close), and closes the host. `run_counter` is a
shared application loop. `Create` is parent-first, `Remove` recursively removes
a subtree, and `SetText` changes a label or button. IDs are unique positive
integers; 0 is the window parent and close event. Trees are not validated by the
core; the GTK host rejects invalid IDs, kinds, parents and embedded NUL text.
The patch batch is not transactional: after an error, close and discard the host.
The protocol is in-process MoonBit values, not a stable C ABI or serialization.

GTK supports vertical `column` and horizontal `row` containers, labels and
buttons. GTK boxes determine natural sizes with a fixed 8-pixel spacing; this is
not yet a shared flexbox/layout engine. Structural changes replace the entire
root, losing focus and control-local state. Only one window/host can be opened
per process, all calls must occur on the GTK main thread, and text on containers
is unsupported. There is no text input, styling, accessibility API, packaging,
or production lifecycle handling.

The shared Host interface and core tests give AppKit and Win32 backends a common
starting point, but **neither backend is implemented or tested**. Native macOS
and Windows SDKs, toolchains, and machines are still needed for their builds and
interaction tests. See [platform notes](docs/platform-hosts.md).
