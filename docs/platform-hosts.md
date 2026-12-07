# Platform host notes

`core.Host` is the MoonBit backend boundary. Calls are serial and on the UI
thread: apply creates nodes in parent-first order, recursively removes subtrees,
discards their pending events, reports failed batches, delivers typed close,
button, resize and text-change events, exposes the viewport and applies frames.
Element ID zero is reserved for the window parent. A failed batch is not rolled
back; the runner closes the host. Each backend currently owns a single
process-global window.

`Host::next_event` changed from `Int32` to `Event`, which breaks custom host
implementations. Map the former `0` close sentinel to `Closed`, `-1` resize
sentinel to `Resized`, and positive button IDs to `Pressed(id)`. An editable
host should return `TextChanged(id, current_text)` snapshots; the convenience
integer-returning functions in each platform module remain for compatibility,
but they discard text payloads. Resize notifications can be coalesced.

The Linux GTK 3 host has been exercised under Xvfb, including real keyboard input,
an updated label, enlarged and reduced window sizes, and allocated frames. GTK
uses a layout surface and requires the runtime library.

The experimental Win32 host uses a native window, `STATIC`, `EDIT` and `BUTTON`
child controls, a message loop and UTF-8 to UTF-16 conversion. Before adding
text input, a native MoonBit build, core tests, window creation, native button
messages, resize geometry and close passed on Windows 11 build 22631 x64. In
this change, the text-enabled app and core tests also built natively there.
The Win32 C host compiled and linked with MinGW x86-64 on Linux, and the
MoonBit fallback target builds. The text smoke script first failed because it
used cross-process `SetWindowText`, which updates the control's cached caption
without sending `WM_SETTEXT`; a host trace showed no `EN_CHANGE` for it, while
`WM_CHAR` and `EM_REPLACESEL` did produce events. The script now sends
`WM_SETTEXT` with a Unicode string and passed with the unchanged host, with
core tests (10) and the button smoke test, on Windows 11 build 22631 x64. The
interactive session was disconnected but its desktop was usable. This is
automation, not physical typing or an IME test. High DPI, subtree replacement
and real keyboard/IME input remain untested. Earlier Windows SDK and MoonBit builds
emitted compiler warnings.

The experimental macOS host dynamically loads AppKit and the Objective-C
runtime, creates an NSWindow with native NSTextField and NSButton controls and
routes actions, input changes and resize notifications through an
Objective-C delegate class. Before adding text input, a native MoonBit build,
core tests, window creation, System Events button actions, resize and close
passed on macOS 15.7.1 ARM64. In this change, the AppKit C branch passed a
Linux syntax check with `__APPLE__` defined; the text-enabled app and core
tests also built natively on macOS 15.7.1 ARM64 with MoonBit 0.1.20261126
(core tests 10/10; `text_macos` built). The System Events text script
(`tests/macos-text.sh`) was run once, when the console was idle, and failed at
its first step: typing ASCII text did not update the label. The cause is
undiagnosed (the host, or System Events not focusing the field when the app is
launched over SSH); a rerun was blocked because the owner kept the console
active. macOS text input is therefore unvalidated, including Unicode and
non-BMP text. The syntax check does not replace an Apple SDK build.
Physical typing and IME, the x86-64 message ABI, high DPI, application
activation behavior and longer-running autorelease behavior remain unverified.

`core.layout` computes frames for all hosts on mount, updates and resize. No
host supplies text measurement, DPI-aware shared layout, a stable foreign ABI, rich controls,
multiple windows or cross-thread dispatch. Do not infer platform parity from
the shared trait or the non-native fallback builds.
