# Platform host notes

> 协议本身见 [`host-protocol.md`](host-protocol.md)；本文记录各平台后端的实现与验证细节，
> 内容主要是 0.1 原型阶段的真机记录（由项目所有者提供）。v0.2 的自动化证据在
> [`testing.md`](testing.md) 与 CI 日志中。下面的记录**不要**被读成对 v0.2 示例应用的真机验证。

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
(core tests 10/10). The first System Events text run failed at the ASCII step.
Diagnosis showed the host was not at fault: AXPress `click` does not focus an
NSTextField (AXFocused stayed false), the owner's active pinyin input method
swallowed spaces and shortcuts, System Events `keystroke` sends the "a" key for
non-ASCII text, and the host has no Edit menu so Command-A does nothing. Setting
AXFocused, switching the keyboard to ABC for the run (restored afterwards) and
posting Unicode as CGEvent strings (`tests/macos-input.swift`) made
`tests/macos-text.sh` pass twice on an interactive session: "Hello world", then
CJK plus U+1F319 (non-BMP) updated the field and label correctly. Setting the
field value through accessibility does not emit `controlTextDidChange`, so it
is not a valid input test. This is synthetic input, not physical typing or
IME composition; a pinyin IME was observed mangling simulated keys, and
IME composition through the host (marked text) remains untested. The syntax
check does not replace an Apple SDK build.
Physical typing, IME composition, the x86-64 message ABI, high DPI, application
activation behavior and longer-running autorelease behavior remain unverified.

`core.layout` computes frames for all hosts on mount, updates and resize. No
host supplies text measurement, DPI-aware shared layout, a stable foreign ABI, rich controls,
multiple windows or cross-thread dispatch. Do not infer platform parity from
the shared trait or the non-native fallback builds.

## 0.3：布局度量与显示缩放（协议 v2）

- **GTK**：`luna_gtk_measure` 对隐藏的探针控件（`GtkLabel`/`GtkButton`/`GtkEntry`，必须 `show`，否则 GTK 返回 0）
  调用 `gtk_widget_get_preferred_width`/`..._height_for_width`；标签启用换行（`PANGO_WRAP_WORD_CHAR`）并左对齐。
  缩放取 `gtk_widget_get_scale_factor`，并监听 `notify::scale-factor`。
- **AppKit**：`luna_macos_measure` 用 `NSCell` 的 `cellSize`/`cellSizeForBounds:`（标签是
  `wrappingLabelWithString:`，不可选择）。缩放取窗口的 `backingScaleFactor`，`windowDidChangeBackingProperties:`
  触发 `Resized`。输入框的偏好宽度固定为 160。
- **Win32**：启动时请求 `PER_MONITOR_AWARE_V2`（回退到 `SetProcessDPIAware`），窗口初始尺寸、字体
  （`lfMessageFont` 的字体族，9pt 按缩放换算）和所有帧都由逻辑像素换算为物理像素；`WM_DPICHANGED` 重建字体并
  采用系统建议的窗口矩形；`GetDC`+`DrawText(DT_CALCRECT)` 测量文本。环境变量 `LUNA_FORCE_SCALE`
  （50–500）是测试覆盖：假装显示器有该缩放，用于在 96 dpi 的 CI 虚拟机上走通换算路径。
  它不能替代真实高 DPI 显示器。

## 0.3：控件、焦点、选择、滚动（协议 v3）

三个后端现在都只导出类型化 C 垫片 ABI，MoonBit 侧的映射在 `desktop/common`（`Shim` trait + `NativeHost[S]`）。

- **GTK**：`GtkCheckButton`/`GtkToggleButton`、`GtkTextView`（放进 `GtkScrolledWindow`）、`scroll` 为带 `GtkLayout` 的
  `GtkScrolledWindow`；Tab 在 `key-press-event` 中被吞掉（返回 TRUE）。选区用 `notify::cursor-position`/
  `mark-set`，GTK 的码点偏移在垫片里换算成 UTF-16；组字用 `preedit-changed`。
- **AppKit**：复选框是 `checkboxWithTitle:`，开关是 `NSButtonTypePushOnPushOff`，多行输入是 `NSScrollView` + `NSTextView`，
  `scroll` 是带翻转文档视图的 `NSScrollView`（滚动用 `NSViewBoundsDidChangeNotification`）。键盘在 `nextEvent` 循环里先看
  `NSEventTypeKeyDown`，Tab 不再分发；焦点用 `firstResponder` 轮询，并用 0.1 秒的周期事件唤醒循环（AX 设置焦点不产生
  输入事件）；组字用 `hasMarkedText`/`markedRange`（**未验证**）。
- **Win32**：复选框 `BS_AUTOCHECKBOX`，开关 `BS_AUTOCHECKBOX|BS_PUSHLIKE`（没有原生 switch），多行输入是
  `ES_MULTILINE` 的 `EDIT`（内部 CRLF，垫片与核心的 LF 互转，选区偏移同样换算）；`scroll` 是自定义窗口类
  `LunaNativeScroll`（`WS_VSCROLL`，子控件按滚动偏移重新定位）。Win32 的 `EDIT` 没有选区通知，垫片在消息循环里轮询
  `EM_GETSEL`；焦点轮询 `GetFocus`；不报告 `Composition`。多行 `EDIT` 对 `WM_SETTEXT` **不发** `EN_CHANGE`（程序设置
  文本本来就不应产生事件，测试里用 `EM_REPLACESEL` 模拟用户编辑）。带修饰键的快捷键靠 `GetKeyState`，CI 不能用投递
  的消息伪造，所以 Ctrl+R 在 Windows 上**只在代码中**。
- 滚动条会盖住滚动区右侧（Win32 约 17 像素）。
- **没有验证**：真实输入法、物理键盘/鼠标、Wayland、真实高 DPI 屏上的滚动与控件尺寸。
