# Luna Native

An experimental MoonBit desktop UI core with GTK 3, AppKit and Win32 counter
prototypes.
The architecture is inspired by [NSH](https://github.com/longbridge/nsh) and
[NSGo](https://github.com/nsgo-dev/nsgo/blob/main/ARCHITECTURE.md): application
state produces a tree, and a native host applies batches of mutations and sends
events back. This is an independent, deliberately small implementation.

## Run on Linux

Install the MoonBit toolchain and GTK 3 runtime (`libgtk-3.so.0`), then run:

```sh
moon run cmd/counter --target native
```

On the corresponding native OS, the experimental commands are
`moon run cmd/counter_macos --target native` and
`moon run cmd/counter_windows --target native`. These are prototypes and are
not production releases.

The GTK backend dynamically loads the runtime and does not require GTK headers.
It needs an X11 or Wayland display and a C compiler. A missing runtime or display
produces a message and a nonzero exit. The window contains a label and button.
Install the [MoonBit CLI](https://www.moonbitlang.com/download/) and make `moon`
available on `PATH`; the initial validation used MoonBit 0.1.20261126.

## Test

```sh
moon test core --target native
moon test core --target js
NO_AT_BRIDGE=1 xvfb-run -a moon test --target native
moon build tests/gtk_input --target native
moon build tests/gtk_text --target native
timeout 15s xvfb-run -a sh tests/gtk-text.sh
timeout 15s xvfb-run -a sh tests/gtk-input.sh
LUNA_TEST_MOUSE=1 timeout 15s xvfb-run -a sh tests/gtk-input.sh
```

The graphical commands also require Xvfb, xdotool and xprop. They enlarge and
shrink the X11 window, check the control frames and minimum-size hint, send real
keyboard and mouse input and check that the label reflects the MoonBit state.
The text test types into a GTK entry and checks its typed change events.
Core tests need no display. GTK's white-box test opens one window per process,
exercises nested boxes, errors, UTF-8, queued events and subtree replacement.
On Linux, `moon build cmd/counter_windows cmd/counter_macos --target native`
and `sh tests/platform-stubs.sh` verify the non-native fallback only.

On 2026-12-06, Linux native tests passed 11/11 and JavaScript core tests passed
10/10; the Xvfb keyboard, mouse and text input integration runs passed. Before
the text input change, macOS 15.7.1 ARM64 and Windows 11 build 22631 x64 each
passed 9/9 native core tests, and each native counter's window, resize, button
action and close were exercised.
These checks did not validate a Wayland session, packaged apps, other OS versions,
macOS x86-64, high-DPI behavior, or the complete framework API.

With an active desktop session, the platform smoke tests can be run as follows:

```sh
moon build cmd/counter_macos --target native
sh tests/macos-ui.sh "$(pwd)/_build/native/debug/build/cmd/counter_macos/counter_macos.exe"
```

The macOS test uses System Events and requires Accessibility permission for its
automation process. On Windows, in PowerShell:

```powershell
moon build cmd/counter_windows --target native
& .\tests\windows-ui.ps1 -Executable (Resolve-Path .\_build\native\debug\build\cmd\counter_windows\counter_windows.exe).Path
```

The Windows test sends native button messages and checks native control frames;
it does not simulate physical mouse or keyboard input. Text input smoke tests
are provided separately and require the corresponding native OS and desktop:

```sh
moon build tests/text_macos --target native
sh tests/macos-text.sh "$(pwd)/_build/native/debug/build/tests/text_macos/text_macos.exe"
```

```powershell
moon build tests/text_windows --target native
& .\tests\windows-text.ps1 -Executable (Resolve-Path .\_build\native\debug\build\tests\text_windows\text_windows.exe).Path
```

The macOS script uses Accessibility automation, brings its window to the
front, switches the keyboard to ABC for the run (restoring it afterwards) and
needs `swiftc`, so it needs an available user session. It types ASCII through
System Events and Unicode, including a non-BMP character, as CGEvent Unicode
strings. A native MoonBit build, core tests (10/10) and this script passed on
macOS 15.7.1 ARM64. This is synthetic input, not physical typing or IME
composition.

The Windows script does not focus the edit control; it sends `WM_SETTEXT` with
Unicode text, including a non-BMP character, and checks the label update and
close path. It passed on Windows 11 build 22631 x64 in a disconnected
interactive session, with the text-enabled app, core tests and the button
smoke test. A previous failure was a script defect: cross-process
`SetWindowText` does not send `WM_SETTEXT` to a control, so no `EN_CHANGE`
reached the host. This simulation does not cover physical typing or an input
method.

## Current contract and limits

`core.Host` is a MoonBit interface: the UI thread serially applies batches,
waits for a typed `Event` (`Closed`, `Resized`, `Pressed(id)` or
`TextChanged(id, text)`), provides the viewport, places computed frames and
closes the host. `run_counter` is a shared application loop. `Create` is
parent-first, `Remove` recursively removes a subtree, and `SetText` changes a
label, button or input. Element IDs are unique positive integers; parent ID 0
denotes the window. Trees are not validated by the
core; the GTK host rejects invalid IDs, kinds, parents and embedded NUL text.
The patch batch is not transactional: after an error, close and discard the host.
The protocol is in-process MoonBit values, not a stable C ABI or serialization.
`Host::next_event` now returns `Event`, which is a breaking change for custom
hosts. Update each custom host implementation from `next_event(...) -> Int32`
to `next_event(...) -> Event`; map its former close and resize sentinels to
`Closed` and `Resized`, and its button ID to `Pressed(id)`. Custom hosts that
support editing should return `TextChanged(id, current_text)` snapshots. Each
platform module's legacy integer `next_event` still discards text payloads; use
the host interface or `next_typed_event` when handling input. Resize
notifications may be coalesced.

All three hosts support vertical `column` and horizontal `row` containers,
labels and buttons. All three hosts also implement single-line `input`;
`TextChanged(id, text)` events contain snapshots in edit order. Programmatic
`SetText` does not emit an input event, and removing a subtree discards its
queued events. The macOS and Windows text-enabled apps and core tests have
native builds; see [platform notes](docs/platform-hosts.md) for the incomplete
interaction validation. The runner computes equal-sized
row/column frames with
eight-pixel gaps in `core.layout` after mounting, updates and resize events.
This is a basic geometry algorithm, not flexbox or text measurement; native
controls may enforce their own minimum sizes, especially in tiny windows.
Structural changes replace the entire root, losing focus and control-local state.
Only one window/host can be opened per process, all calls must occur on the
platform UI thread, and text on containers
is unsupported. There is no styling, accessibility API, packaging,
or production lifecycle handling.

The AppKit and Win32 hosts cover the same small control vocabulary and use the
shared Host loop. Their native smoke tests are narrow; see
[platform notes](docs/platform-hosts.md) for platform-specific limitations.
