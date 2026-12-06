# Platform host notes

`core.Host` is the MoonBit backend boundary. Calls are serial and on the UI
thread: apply creates in order, recursively remove nodes, discard pending events
for removed nodes, report failed batches, deliver button IDs and close. ID zero
means window parent or close event. A failed batch is not rolled back; the runner
closes the host. Each backend currently owns a single process-global window.

The Linux GTK 3 host has been exercised under Xvfb, including real keyboard input
and an updated label. GTK manages box layout and requires the runtime library.

The experimental Win32 host uses a native window, `STATIC` and `BUTTON` child
controls, a message loop, UTF-8 to UTF-16 conversion, and a simple local layout
on resize. Its C code was compiled with Debian MinGW GCC 12 and linked into a
PE x86-64 harness on Linux. The harness is not the MoonBit executable and has
not been run. Verify the MoonBit build, window lifecycle, button keyboard and
mouse input, Unicode, resize, DPI and subtree replacement on Windows with a
native MoonBit toolchain and graphical session.

The experimental macOS host dynamically loads AppKit and the Objective-C
runtime, creates an NSWindow with native NSTextField and NSButton controls and
routes actions through an Objective-C delegate class. It uses a fixed 360x240
content area and disables resizing. The Apple branch was only syntax-checked as
C on Linux with `__APPLE__` defined; this does not check Apple's SDK, ABI or
runtime behavior. Build and test on macOS with Xcode command-line tools and a
graphical session, paying particular attention to arm64/x86-64 message ABI,
application activation, autorelease lifetime, close, input and Unicode.

`core.layout` is an independently tested integer geometry function, not yet
wired into host updates or resize events. GTK uses its own natural sizing and
Win32/AppKit currently duplicate a simple equal-split algorithm. No host supplies
text measurement, DPI-aware shared layout, a stable foreign ABI, rich controls,
multiple windows or cross-thread dispatch. Do not infer platform parity from
the shared trait or the non-native fallback builds.
