# Luna Native

[简体中文](README.md) | English

**A MoonBit shared core plus three independent native desktop backends (Linux GTK 3, macOS AppKit, Windows Win32).**
The same MoonBit application code runs on all three desktops: window, layout, text, buttons, single-line input,
resizing and keyboard/mouse events use native controls. Desktop only — mobile, web and terminal are not goals.
**Experimental; not a production release.**

The design follows [NSH](https://nsh.dev/docs/architecture/) and
[NSGo](https://github.com/nsgo-dev/nsgo/blob/main/ARCHITECTURE.md): a platform-independent core produces one batch
of mutations per turn, and a thin native backend applies it and sends events back.
[`docs/architecture.md`](docs/architecture.md) (Chinese, with an English summary at the top) says what was and was
not borrowed, and why.

## Architecture at a glance

```
cmd/counter*  ──►  desktop/{gtk,macos,windows}   (C shim + MoonBit adapter implementing core.Host)
      │                         │
      └──► examples/counter ───►├──► core  element tree · Signal/Runtime · diff/patches · flexbox layout · events · host protocol v4
            (app, depends on core only)       MemoryHost (headless reference host) · TracingHost (stable trace)
```

- An app is `App { runtime, view, on_event }`: state lives in `Signal`s and `view` is a pure function;
  every host event causes at most one view evaluation, one diff and one patch batch.
- Each backend has its own directory and talks to the core only through the host protocol; the package dependency
  direction is enforced in CI by `tests/layering.sh`.
- Docs: [architecture and trade-offs](docs/architecture.md) · [host protocol v4](docs/host-protocol.md) ·
  [testing and CI](docs/testing.md) · [platform backend notes](docs/platform-hosts.md) · [CHANGELOG](CHANGELOG.md)
  (the docs under `docs/` are in Chinese; identifiers and code are in English).

## Quick start

Install [MoonBit](https://www.moonbitlang.com/download/) (development was validated with 0.1.20261126).

```sh
moon test core examples --target native        # core and example tests (no display)
moon test core examples --target js            # the same tests on the JS target
moon run cmd/counter --target native           # Linux: needs libgtk-3.so.0, a C compiler and an X11/Wayland display
moon run cmd/counter_macos --target native     # on macOS
moon run cmd/counter_windows --target native   # on Windows (MSVC environment required)
```

The sample app has a counter (increment, reset), a text input (typing a name shows a greeting), a native menu bar ("Actions"), a 16×16 RGBA window icon, light/dark theme reporting, clipboard copy/read, native alert/file dialogs, a secondary Inspector window, an interceptable close guard, and a scrolling settings area ("Shout" checkbox, "Lock counter" toggle, multi-line notes, and Ctrl/Cmd+R, Esc, Tab shortcuts).
The `--trace` argument prints every batch, frame and event exchanged between the core and the backend as stable
`luna: ...` lines.

## Platform support status (honest record)

"**Verified**" means we observed it and it can be reproduced from the CI logs or the records below; "**build only**"
means it was only confirmed to compile/link; "**not verified**" means exactly that.

Phase 1 is "the same application logic completes basic interaction on all three desktops". **Phase 1 was verified by
the project owner on real machines** (the "real machine" entries below are the owner's earlier reports; the author of
this repository did not observe those machines). The v0.2 sample app (counter + reset + input) and the CI end-to-end
tests below are this repository's own automated evidence.

| | Linux (GTK 3) | macOS (AppKit, arm64) | Windows (Win32, x64) |
| --- | --- | --- | --- |
| Core tests (native / JS) | **Verified**: CI + local, native and JS all pass | **Verified**: CI (macOS 26 arm64 runner) native passes; an earlier real-machine record on 15.7.1 arm64 shows 10/10 | **Verified**: CI (Windows Server 2025 runner) native passes; an earlier real-machine record on Windows 11 build 22631 shows a pass |
| Backend build | **Verified** (CI) | **Verified** (CI) | **Verified** (CI, MSVC) |
| Window, label, button, click updates | **Verified** (Xvfb + xdotool real X11 mouse events, CI + local) | **Verified**: CI clicks through System Events; earlier real-machine prototype record passed | **Verified**: CI through `BM_CLICK`; earlier real-machine prototype record passed |
| Single-line input (ASCII) | **Verified** (xdotool keyboard) | **Verified**: CI (System Events typing); earlier real-machine record passed | **Verified**: CI through `WM_SETTEXT` (not the keyboard); earlier real-machine record passed |
| Single-line input (CJK, non-BMP) | Partial: the white-box test injects `GtkEntry` edit events; **no** keyboard typing of these characters | **Verified**: CI (CGEvent Unicode); earlier real-machine record passed (CJK + U+1F319) | **Verified**: CI through `WM_SETTEXT`; earlier real-machine record passed (incl. non-BMP); `SendInput` keystrokes also pass (see the "real keyboard/mouse" row) |
| Text measurement (platform text engine feeding the shared layout) | **Verified**: GTK/Pango metrics; CI asserts the label height is not empty and clicks land on the laid-out frames | **Verified**: in CI the native button size equals the traced frame (accessibility frames may differ by up to 2 points); not run on the real machine | **Verified**: GDI `DrawText` metrics; in CI native control rectangles equal the traced frames pixel for pixel |
| Resizing | **Verified** (xdotool `windowsize`, frames match) | Verified: CI resizes the window through System Events and receives `Resized`; button sizes equal the traced frames, other controls are **not** compared one by one | **Verified**: CI native control rectangles equal the traced frames pixel for pixel before and after resizing |
| Checkbox, toggle, multi-line input, scroll container | **Verified** (CI, Xvfb + xdotool: click toggling, `Toggled` events, a disabled button ignores clicks, multi-line typing and Enter, wheel scrolling with offset reports; also passes under `GDK_SCALE=2`) | **Verified** (CI: System Events clicks an `AXCheckBox`, types multi-line text, CGEvent scroll wheel; control state matches the trace) | **Verified** (CI: `BM_CLICK`/`BM_GETCHECK`, `EM_REPLACESEL`, `WM_VSCROLL`; `IsWindowEnabled` matches the trace; at 100% and at forced 150% scale). The toggle is a push-like toggle button on Win32 (there is no native switch); the **mouse-wheel** message path exists in code only — CI verifies `WM_VSCROLL` |
| Focus and Tab traversal, shortcuts, selection events | **Verified** (CI: Escape/Ctrl+R/Tab reach the core, the core's `Focus` patch moves and reports focus, skipping disabled controls, multi-line selection events) | **Verified** (CI: `key code` and `keystroke ... using command down`; Tab is swallowed by the host and traversed by the core; programmatic focus changes are noticed through a 0.1 s periodic event) | **Verified** (CI: `WM_KEYDOWN` for Escape/Tab posted to a control; **Ctrl-modified shortcuts exist in code only** because `GetKeyState` cannot be faked with posted messages; selection events poll `EM_GETSEL` and CI does not assert them separately) |
| Desktop integration: multi-window, title/icon, menus, clipboard, close veto | **Verified** (CI, Xvfb + xdotool: native `GtkMenuBar` click, clipboard write/read round-trip, secondary window open/interact/rename primary title verified via `xdotool getwindowname`/close, `gtk_window_get_icon` white-box check, `Confirm close` first-close veto then clean second close) | **Verified** (CI, System Events: native macOS menu bar click, clipboard write/read round-trip, secondary window open/interact/rename primary title/close, `Confirm close` veto then clean second close; Dock icon appearance **not verified**) | **Verified** (CI, window messages: `WM_GETICON` icon and `GetMenu` menu bar checks, menu command, clipboard write/read round-trip, secondary window open/interact/rename primary title/close, `Confirm close` veto then clean second close) |
| Native dialogs (message / open / save) | **Verified** (CI: `GtkMessageDialog` accepted + `GtkFileChooserDialog` save dialog cancelled); open-file dialog is implemented, not triggered separately in CI | **Partly verified** (CI: `NSAlert` accepted); `NSOpenPanel`/`NSSavePanel` are implemented and built, **not driven in CI** | **Partly verified** (CI: `MessageBoxW` accepted); `GetOpenFileNameW`/`GetSaveFileNameW` are implemented and built, **not driven in CI** |
| Light/dark theme and cursors | **Verified** (CI: `GTK_THEME=Adwaita:dark` reports `luna: theme dark`; white-box test triggers live `ThemeChanged(Dark)` via `GtkSettings`; `SetCursor` patch passes, visual cursor shape **not verified**) | **Partly verified** (CI: startup theme reported via `luna: theme ...`, `SetCursor` patch passes); live OS theme switch (KVO), visual cursor shape, and `wait` cursor (falls back to arrow) **not verified** | **Partly verified** (CI: startup theme read from registry as `luna: theme ...`, `SetCursor` patch passes); live OS theme switch (`WM_SETTINGCHANGE`) and visual cursor shape **not verified** |
| Real keyboard/mouse | Keyboard and mouse are XTEST (OS-level injection) | Buttons use accessibility `AXPress`, plus one CGEvent mouse click; the keyboard is CGEvent; all synthetic, **no** physical keyboard/mouse | Window messages mainly; a `SendInput` test (OS-level injected mouse click and Unicode keystrokes) passes in CI |
| IME composition | **Partly verified** (CI: GTK's built-in compose table; `dead_acute` + `a` reports `Composition("´")` → `Composition("")` → commits `á`); real input methods such as ibus/fcitx **not verified** | **Implemented, not verified**: composition is reported through `hasMarkedText`/`markedRange` but CI never triggers it (a pinyin IME was once seen mangling simulated keys, so the tests switch to ABC) | **Not supported**: the `EDIT` control handles IME composition itself and the host does not report `Composition` (the committed `TextChanged` still arrives); **not verified** |
| High DPI / scale factor | **Verified** (CI, `GDK_SCALE=2` under Xvfb: scale 200 is reported and clicks land on the logical frames); real HiDPI monitors, fractional scaling and Wayland scaling **not verified** | **Build + CI at 100% only**: the host reads `backingScaleFactor` and reacts to scale changes, but CI has no 2x display, so 2x/Retina is **not verified** | **Partly verified**: per-monitor DPI v2; CI exercises conversion, font and measurement through the `LUNA_FORCE_SCALE=150` override; **never run on a real high-DPI monitor**, and `WM_DPICHANGED` (dragging between monitors) is **not verified** |
| Other environments | Wayland and a real window manager **not verified** | macOS x86-64: **not supported** — MoonBit ships no toolchain for it; other macOS versions **not verified** | Other Windows versions **not verified** |
| Packaging, signing, installers, accessibility API | **None** | **None** | **None** |

Notes:

- **Real-machine records (provided by the owner, around 2026-12-06)**: on macOS 15.7.1 ARM64 and Windows 11
  build 22631 x64, 9 early core tests passed on each (10 after text input was added); the native counter's window,
  resize, button action and close were each driven; for text input, Windows used `WM_SETTEXT` injection (incl.
  non-BMP) and macOS used System Events typing for ASCII and CGEvent for CJK and U+1F319 — synthetic input, not a
  physical keyboard or an IME. These real-machine records concern the 0.1 prototype (a one-label, one-button app and
  separate text test apps).
- **The current 0.3 sample app is verified automatically on CI runners only** (Ubuntu, Windows Server 2025, macOS 26 arm64
  virtual machines); it has not yet been re-run on real machines, and a runner is not guaranteed to be equivalent to a
  user's desktop (multiple displays, IME, accessibility settings).
- **Found on a real Windows machine**: a synchronous `WM_SIZE`/`WM_COMMAND` may not wake the `GetMessage` loop, so the
  backend posts a `WM_APP` message instead (`b17cc8d`); the current code includes that fix.
- Each backend uses process-global host state: one host instance per process, which may own multiple native windows (protocol v4).

## Current contract and limits

- Element kinds: `column`, `row`, `scroll`, `label`, `button`, `input`, `checkbox`, `toggle`, `textarea`. Layout is a
  single-line flexbox subset (`grow`/`shrink`/`min`/`max`, alignment, `justify`, padding, `gap`); labels wrap using
  the platform text engine's metrics. No font/colour styling, grid or absolute positioning.
- Desktop integration & events (protocol v4): multiple windows (`App::windows()`), window title and RGBA icon, native
  menu bars, 8 standard cursors, clipboard write/read, open/save/message dialogs, light/dark theme detection, and
  interceptable close (`CloseRequested` + `Runtime::cancel_close()`); full patch and event lists are in
  [`docs/host-protocol.md`](docs/host-protocol.md) (`core.protocol_version` is now 4).
- View-update strategy: based on benchmark measurements (`275 µs` at 503 nodes, `585 µs` at 1,003 nodes; see
  [`docs/architecture.md`](docs/architecture.md#51-视图更新开销测量与决定为何暂不引入细粒度响应式)), the core keeps pure
  `view` evaluation plus id-keyed diffing and intentionally omits a fine-grained reactive dependency graph.
- All host calls happen serially on the platform UI thread, and so do application handlers; a long handler freezes
  the UI.
- No accessibility API, system tray/notifications, or packaging. The full list of gaps is in
  [`docs/architecture.md`](docs/architecture.md#6-已知缺口与未决问题).

## License

Apache License 2.0, see [LICENSE](LICENSE).
