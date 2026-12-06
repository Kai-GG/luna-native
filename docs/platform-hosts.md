# Platform host notes

`core.Host` is the MoonBit backend boundary. Calls are serial and on the UI
thread: apply creates in order, recursively remove nodes, discard pending events
for removed nodes, report failed batches, deliver typed close, button, resize and text-change events,
expose the viewport and apply frames. ID zero is reserved for the window parent. A failed batch is not rolled back; the runner
closes the host. Each backend currently owns a single process-global window.

The Linux GTK 3 host has been exercised under Xvfb, including real keyboard input,
an updated label, enlarged and reduced window sizes, and allocated frames. GTK
uses a layout surface and requires the runtime library.

The experimental Win32 host uses a native window, `STATIC`, `EDIT` and `BUTTON` child
controls, a message loop and UTF-8 to UTF-16 conversion. Native MoonBit build,
core tests, window creation, native button messages, resize geometry and close
passed on Windows 11 build 22631 x64. The new text input path has not yet been built or run natively; further tests are needed for physical
mouse and keyboard input, Unicode, high DPI and subtree replacement. The
Windows SDK and MoonBit runtime emitted compiler warnings during the build.

The experimental macOS host dynamically loads AppKit and the Objective-C
runtime, creates an NSWindow with native NSTextField and NSButton controls and
routes actions and resize notifications through an Objective-C delegate class.
Native MoonBit build, core tests, window creation, System Events button actions,
resize and close passed on macOS 15.7.1 ARM64. The new editable text path has not yet been built or run natively. Further tests are needed for
x86-64 message ABI, physical input, Unicode, high DPI, application activation
and longer-running autorelease behavior.

`core.layout` computes frames for all hosts on mount, updates and resize. No
host supplies text measurement, DPI-aware shared layout, a stable foreign ABI, rich controls,
multiple windows or cross-thread dispatch. Do not infer platform parity from
the shared trait or the non-native fallback builds.
