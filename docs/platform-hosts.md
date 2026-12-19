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

## 0.3：桌面集成与多窗口（协议 v4）

- **GTK 3**：每个窗口由 `GtkWindow` + 纵向 `GtkBox`（顶部可选 `GtkMenuBar` + 底部 `GtkLayout` 画布）组成，支持多窗口；
  `"delete-event"` 返回 `TRUE` 并上报 `CloseRequested(win_id)`；`"notify::is-active"` 上报 `Activated`；
  图标用 `GdkPixbuf`（`libgdk_pixbuf-2.0.so.0`）写入 `gtk_window_set_icon`；光标用 `gdk_cursor_new_from_name`；
  剪贴板用 `GtkClipboard`（`CLIPBOARD` atom）；对话框用 `GtkMessageDialog` / `GtkFileChooserDialog`；
  深色主题读取 `GTK_THEME` 与 `GtkSettings`（`gtk-application-prefer-dark-theme` / `gtk-theme-name`），并监听 `notify` 报告 `ThemeChanged`。
- **AppKit**：多窗口维护 `Win` 链表；`windowShouldClose:` 返回 `NO` 并上报 `CloseRequested(win_id)`；
  `windowDidBecomeKey:`/`windowDidResignKey:` 上报 `Activated`；主窗口菜单栏经 `[NSApp setMainMenu:]` 设置（保留索引 0 为应用菜单）；
  图标经 `NSBitmapImageRep` + `NSImage` 设置为应用 Dock 图标（macOS 窗口标题栏无独立图标）；
  光标通过覆写 `LunaFlippedView` 的 `resetCursorRects` 注册 `NSCursor`（macOS 无公开的 `wait` 光标，退回默认箭头）；
  剪贴板用 `NSPasteboard.generalPasteboard`；对话框用 `NSAlert` / `NSOpenPanel` / `NSSavePanel`；
  深色主题读 `[NSApp effectiveAppearance].name` 并通过 KVO 观察 `effectiveAppearance` 变化。
- **Win32**：多窗口维护 `Win` 链表（各自记录客户区大小、DPI 缩放、`HMENU`、`HICON`）；`WM_CLOSE` 拦截并上报 `CloseRequested(win_id)`；
  `WM_ACTIVATE` 上报 `Activated`；菜单用 `CreateMenu`/`CreatePopupMenu`/`SetMenu`，`WM_COMMAND`（`lParam == 0`）上报 `MenuSelected`；
  图标用 32 位 BGRA `CreateDIBSection` + `CreateIconIndirect` 并通过 `WM_SETICON` 设置；光标在 `WM_SETCURSOR` 中调用 `SetCursor`；
  剪贴板用 `OpenClipboard`/`CF_UNICODETEXT`；对话框用 `MessageBoxW`、`GetOpenFileNameW`、`GetSaveFileNameW`；
  深色主题读注册表 `HKCU\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize\AppsUseLightTheme`，监听 `WM_SETTINGCHANGE`（`ImmersiveColorSet`），
  并动态加载 `dwmapi.dll` 设置 `DWMWA_USE_IMMERSIVE_DARK_MODE`（20）。
- **诚实限制**：
  - 实时系统深色/浅色切换在 Linux（GTK `GtkSettings` 白盒测试 + `GTK_THEME=Adwaita:dark` 端到端）已验证；macOS KVO 与 Win32 `WM_SETTINGCHANGE` 路径在代码中实现但未在 CI/真机上切换系统外观验证。
  - 原生文件对话框（`GtkFileChooserDialog` 保存取消）在 Linux CI 中端到端验证；macOS `NSOpenPanel`/`NSSavePanel` 与 Win32 `GetOpenFileNameW`/`GetSaveFileNameW` 已实现并编译，自动化主要对原生消息框（`NSAlert`/`MessageBoxW`）做端到端弹窗与确认验证。
  - 光标视觉形状与 macOS Dock 图标外观依赖人眼/桌面合成器观察，自动化只验证补丁接收与原生句柄/状态（Linux `gtk_window_get_icon`、Windows `WM_GETICON`）。

## 0.4：视觉样式（协议 v5）

C 垫片新增 `set` op 18（`SetVisualStyle`）与 19（测量字体），载荷格式见 [`host-protocol.md`](host-protocol.md#视觉样式v5)。三个后端都**不**读取应用层的主题：
它们只应用核心发来的颜色，系统外观变化仍通过 `ThemeChanged` 报告。

- **GTK 3**：每个节点一个 `GtkCssProvider`，只含该控件的类名选择器（`.luna-s<id>`，包含 `:hover`/`:active`/`:disabled`/`:checked` 状态选择器与 `transition: none`），
  样式表在原 provider 上原地重载，节点移除时 `free_node` 解除并释放，所以全局没有冲突，300 次重新样式化与 50 次重挂载后 provider 数量不增长（白盒测试断言）。
  应用的是文本色、背景、字号/字重/字体族、边框、圆角、`opacity`（控件整体）以及按 `GtkLabel`/`GtkEntry`/`GtkTextView` 区别的 `xalign`/`justify`；`textarea`
  还给内部 `text` 子节点写规则。容器是普通 `GtkBox`，没有背景，所以每个容器在创建时带一个内层装饰盒（随 `frame` 移动/缩放，`remove` 时销毁外层控件）；
  **限制**：容器的 `opacity` 只淡化装饰盒，不淡化子节点。测量用 Pango（`luna_gtk_measure` 为样式化测量设置字体描述）。
- **AppKit**：所有可能画背景的视图设置 `wantsLayer = YES`，背景/边框/圆角写入 `CALayer`，不透明度用 `alphaValue`；`NSTextField`/`NSTextView` 设置 `NSFont`、
  `textColor`、`alignment`，`NSButton` 经属性化标题（`SetText` 后重新应用，因为 `setTitle:` 会丢掉它）；容器各有一个空的、`hitTest:` 返回 nil 的 `LunaDecoView`。
  `luna_macos_measure` 用与样式相同的 `NSFont` 测量。**限制**：`NSButton` 的 bezel 画在图层背景之上，所以带背景色的普通按钮被设为无边框（图层即按钮表面），
  toggle 与 checkbox 保留 bezel，只加文本样式与图层装饰；部署目标仍是 `MACOSX_DEPLOYMENT_TARGET=13.0`。已在 Linux 上做了 C 语法检查，真机视觉未验证。
- **Win32**：节点保存样式状态与自己的 `HFONT`（`CreateFontIndirectW`，按窗口 DPI 缩放，重新样式化/移除/关闭时释放），画刷放在 32 项的有界缓存里（关闭时释放）。
  文本色与背景经 `WM_CTLCOLORSTATIC/EDIT/BTN`（输入框的禁用态也走 `STATIC`）；带颜色或背景的普通按钮改为 `BS_OWNERDRAW`（`WM_DRAWITEM`），因为主题化按钮忽略 `WM_CTLCOLORBTN`；
  容器的背景、边框与圆角由宿主窗口/滚动面板在 `WM_ERASEBKGND` 里按创建顺序绘制（`RoundRect`，两类窗口都带 `WS_CLIPCHILDREN`），带边框的控件缩进边框宽度并用 `SetWindowRgn` 裁成圆角；
  `SS_LEFT/CENTER/RIGHT` 与 `ES_*` 做对齐；`measure` 选入同一个字体。已用 mingw 在 Linux 上做了编译检查，并有 CI 端到端读回（字体像素高度/字重、自绘、GDI 计数），但没有真机视觉验证。
  **不透明度是近似**：进程清单没有声明支持分层子窗口，所以不能逐控件淡化；`opacity` 会把 Luna 自己绘制的颜色（文本、背景、边框）按透明度混合到节点后面的表面上，
  原生控件外观（主题化复选框的方框、toggle 的表面）不会被淡化，容器的不透明度也不淡化子节点。主题化复选框/开关忽略 `SetTextColor`，所以它们的文本色可能不生效。
  `ES_CENTER/ES_RIGHT` 在创建后修改对输入框是尽力而为。
- **共同限制**：没有逐角样式、没有样式继承；逐边边框宽度与叶子文本内边距自协议 v7 起支持，见下文“0.4.1”。

## 0.4：控件、右键菜单、快捷键与 `Move`（协议 v6）

C 垫片新增元素 kind 10–13、`set` op 20–28 与事件 kind 16–18（见 [`host-protocol.md`](host-protocol.md#控件菜单与快捷键v6)）；`Create` 在所有后端接受任意位置，`Move` 只改记账。
三个后端**不新增任何第三方库**：解码用系统自带的解码器，C 文件仍然只依赖系统库（macOS 二进制检查 `minos == 13.0` 与“仅系统库”，CI 的 `otool -L` 也拒绝 libpng/libjpeg/libssl/libcurl）。

| | GTK 3 | AppKit | Win32 |
| --- | --- | --- | --- |
| 图片解码 | `GdkPixbufLoader`（PNG/JPEG 内置加载器；写入 + `close` 才算完成，截断数据失败） | `NSImage initWithData:`（ImageIO），检查 `pixelsWide/High`；`NSBitmapImageRep` 装入预乘后的 RGBA | GDI+ 平面 API（运行时 `LoadLibrary("gdiplus.dll")`），`GdipImageForceValidation` 后克隆成独立 32bpp ARGB 位图 |
| 图片绘制 | `GtkImage`：每次 `frame` 变化按 `fit` 缩放/裁剪成像素图（HiDPI 用 cairo surface，按 `scale_factor` 取整，保持清晰） | 自定义 `LunaImageView` 的 `drawRect:`（翻转视图，`drawInRect:fromRect:…respectFlipped:`） | 自定义窗口类 `LunaNativeImage` 的 `WM_PAINT`/`WM_PRINTCLIENT`（`GdipDrawImageRectRectI`，双线性、边缘翻转平铺避免淡边） |
| 下拉框 | `GtkComboBoxText` | `NSPopUpButton`（`NSMenuItem` 逐项，允许重复标题） | `COMBOBOX` + `CBS_DROPDOWNLIST`（`CB_SETITEMHEIGHT` 设字段高，窗口高度含下拉列表） |
| 进度条 | `GtkProgressBar`；不确定用 80 ms `g_timeout` 调 `gtk_progress_bar_pulse` | `NSProgressIndicator`（bar 样式，`startAnimation:`） | `msctls_progress32`（`InitCommonControlsEx`）；不确定由线程定时器扫动（无 manifest，没有 marquee 样式） |
| 滑块 | `GtkScale`（整数位置，`round_digits = 0`，`draw_value = FALSE`） | `NSSlider`（target/action 汇报） | `msctls_trackbar32`（`WM_HSCROLL`，同一位置只报告一次） |
| 右键菜单 | 顶层窗口上捕获阶段 `GtkGestureMultiPress`（按钮 3）+ 命中最小带菜单节点；`GtkAccelLabel` 显示快捷键 | `NSView.menu`；容器用装饰视图，仅空白处响应右键 | `WM_CONTEXTMENU` + `TrackPopupMenu`；`EDIT` 子类化 |
| 事件过滤 | 节点被移除时丢弃它的待交付事件（含 16–18） | 同 | 同 |

- **诚实限制**：
  - 验证深度不同。Linux 有白盒测试（句柄恒等、像素、事件、无回声）、`tests/gtk-widgets.sh`（xdotool 真实输入 + `xwd` 读回屏幕像素，含 `GDK_SCALE=2`）。
    macOS 与 Windows 在 CI 里有端到端脚本（`tests/macos-widgets.sh`：System Events + CGEvent；`tests/windows-widgets.ps1`：窗口消息 + `SendInput` + `PrintWindow` 读回像素），
    但开发时没有这两种真机，只做了 C 语法检查（macOS 用 `gcc -D__APPLE__ -fsyntax-only`，Windows 用 mingw）；真机外观与 HiDPI 行为**未人工验证**。
  - Repo Explorer（`examples/repo_explorer`）：Linux 的 `tests/gtk-repo-explorer.sh` 在 Xvfb 下本地与 CI 都跑；`tests/macos-repo-explorer.sh`（System Events 按值选取弹出按钮、`AXTextArea` 输入）与 `tests/windows-repo-explorer.ps1`（`CB_SETCURSEL`/`WM_COMMAND`、`WM_SETTEXT`、`PrintWindow`）只在 CI 的真机上验证，
    开发机是 Linux。CI 里不访问真实的 api.github.com（匿名请求会被限流），而是用应用自带的回环 fixture（`--fixture`）；真实 HTTPS 由 `net/<os>` 的自检（loopback + 真实 HTTPS）覆盖。
  - Win32：`opacity` 不作用于图片；不确定进度条是扫动动画而不是系统的 marquee；没有 visual style，所以进度条/滑块/下拉框是经典外观。
  - AppKit：容器的右键菜单只在容器的空白处出现（子控件自己的菜单优先）；`NSTextField` 输入框在编辑状态下 AppKit 的字段编辑器会用自己的菜单盖过 `menu`。
  - GTK：窗口级捕获手势依赖 GTK ≥ 3.14；`select` 的焦点事件取决于 `GtkComboBox` 内部按钮。
  - `Move` 与重叠顺序（z-order）：AppKit（`sync_order` 按核心的子节点顺序重排子视图）与 Win32（按树先序同步 z-order）都跟随核心的顺序；GTK 仍是“`Move` 只是记账”，重叠控件按创建顺序叠放，兄弟不重叠时看不出区别。
  - 图片用逻辑像素对待（1 图像像素 = 1 逻辑像素）：GTK 在 HiDPI 下清晰，AppKit/Win32 由系统缩放。

## 0.3：异步 I/O 事件循环（`ExternalEventLoop`，协议版本仍为 4）

三个后端的原生事件泵都改成单步 `poll(timeout)`，供 `moonbitlang/core/async` 的调度器在主线程上调用；原来的阻塞 `next()` 现在是
`while (!ready) poll(-1)` 的薄层。契约、每个平台的实现与限制见 [`architecture.md` 第 5.2 节](architecture.md)，ABI 见 [`host-protocol.md`](host-protocol.md)。

- **GTK 3**：`g_main_context_default()` 上的 `g_main_context_iteration`（符号经 `dlsym` 取自 `libglib-2.0.so.0`，仍不需要 GTK 开发包）；
  超时用一个一次性的 `g_timeout_add` 源（没触发则 `g_source_remove`，不泄漏）；`wakeup` 是互斥保护的标志加 `g_main_context_wakeup`。
  白盒测试在 Xvfb 里验证了完整契约。
- **AppKit**：`nextEventMatchingMask:untilDate:inMode:dequeue:` + `sendEvent:` + `updateWindows`，每轮重建 `NSAutoreleasePool`；
  `wakeup` 在调用线程上建一个临时 autorelease pool，投递 `NSEventTypeApplicationDefined`（`postEvent:atStart:` 线程安全）。
  `finishLaunching` 仍在 `open()` 中只调用一次。既有的 100 ms 周期性 `NSEvent` 仍用于焦点轮询。
- **Win32**：`PeekMessageW` 取尽队列，需要等待时 `MsgWaitForMultipleObjectsEx(0, NULL, t, QS_ALLINPUT, MWMO_INPUTAVAILABLE)`；
  `wakeup` 用 `InterlockedExchange` 标志加 `PostMessageW` 到 `HWND_MESSAGE` 隐藏窗口（`loop_init` 创建，`loop_terminate` 销毁），
  因此在第一个应用窗口创建之前、最后一个窗口关闭之后都有效。
- 验证范围：Linux 在本地与 CI 全部验证；macOS（arm64 runner）与 Windows 的 `poll`/`wakeup` 由 CI 上的 `--selftest`（跨线程唤醒）
  与 UI 点击脚本（`tests/macos-async.sh`、`tests/windows-async.ps1`）以及原有端到端脚本（它们的 `next()` 现在经 `poll`）验证；
  **没有**在真机上做过长时间运行、睡眠/唤醒、多显示器、模态对话框期间的异步任务等验证。

## 0.3 真机验证记录（2026-12-12，协议 v4）

- **macOS 15.7.1 arm64（Build 24G231，Built-in Liquid Retina XDR 2x 显示屏，MoonBit `0.1.20261207`）**：
  - `moon test core examples --target native`：59/59 通过。
  - `moon bench core --target native --release`：13 节点 6.39 µs、103 节点 53.46 µs、503 节点 285.70 µs、1,003 节点 596.74 µs。
  - `tests/macos-app.sh` 与 `tests/macos-text.sh` 全部通过；主窗口与次级窗口均在真实 2x Retina 显示屏上报告 `scale 200`（`luna: scale 200`、`luna: window-scale window=1 200`）。
  - 发现 macOS 15 Sequoia 对 `NSBezelStylePush` 按钮报告的 `AXFrame` 带有约 12×10 点的视觉边框内边距（而 macOS 26 CI runner 偏差 ≤2 点），已调整 `tests/macos-app.sh` 校验统一内边距与精确相对偏移。
- **Windows 11 build 22631 x64（MSVC 2019 BuildTools，MoonBit `0.1.20261207`）**：
  - `moon test core examples --target native`：59/59 通过。
  - `tests/windows-app.ps1`（原生 100% 屏与 `LUNA_FORCE_SCALE=150` 两遍）与 `tests/windows-text.ps1` 全部通过，原生控件矩形与轨迹帧逐像素一致。
  - `tests/windows-physical.ps1`（`SendInput`）因远程桌面会话处于断开状态无法置前窗口，仅在 Windows CI 交互式 runner 上通过。
  - 发现并修复了 `desktop/windows/windows.c` 中 `load_cursor` 使用 `LPCWSTR` 接 `IDC_*` 导致的 8 处 MSVC `C4133` 警告（改为 `LPCTSTR` + `LoadCursor`），并在真机上复测通过。

## 0.4.1：盒子度量、逐边边框、叶子文本内边距、圆形图片与横向滚动（协议 v7）

`SetVisualStyle` 的第三个字段现在是 `VisualBox`（逐边边框宽度、叶子 `<Text>` 的内边距、`clip`、`scroll_x`），线格式见 [`host-protocol.md`](host-protocol.md#视觉样式v5)。
Taffy 早已把 `padding` 与 `border` 算进外框；这次告诉宿主，原生内容才不会贴在外框左上角或压在边框上。

| | GTK 3 | AppKit | Win32 |
| --- | --- | --- | --- |
| 叶子文本内边距 | CSS `padding: t r b l`：背景/边框/圆角铺满外框，文本缩进；`luna_gtk_measure` 的探针是无样式 `GtkLabel`，不含 CSS 内边距，所以与 Taffy 不重复计算 | 有背景/边框/圆角/内边距的标签是两个同级视图：`LunaDecoView` 占满外框，绘制背景、圆角与边框（含逐边边框），并作为外框的右键菜单与光标目标；透明、无自身图层装饰的 `NSTextField` 放在 `外框 − 内边距 − 边框` 的内缩帧里，紧挨在装饰视图之后。这不再依赖 `NSCell drawInteriorWithFrame:inView:`（图层化的 `NSTextField` 会绕过它，PR #27 的 `LunaLabelCell` 因此在真机上让文字贴在左上角） | 标签的 `STATIC` 窗口缩进到 `边框 + 内边距`，背景、圆角与边框由宿主窗口（`draw_deco`）按完整外框绘制（有内边距的标签不再用 `SetWindowRgn` 裁剪） |
| 逐边边框 | CSS `border-width: t r b l` | 四边相等：`layer.borderWidth`；不等：每个非零边一个 `CALayer` 子层（关闭隐式动画，随帧更新）。标签文本与图片缩进边框宽度 | 四边相等：`PS_INSIDEFRAME` 画笔沿圆角；不等：按边 `FillRect` 条带（**圆角只作用于背景，直边不随圆角**）。控件按每边缩进 |
| 圆形/圆角 `<Image>` | 把像素按外框裁成圆角矩形（透明角，抗锯齿；先放到外框大小的透明画布上，所以 `contain` 的留白也在圆角之内）；图片适配在边框之内 | `masksToBounds`（PR #23），图片画在边框之内 | `SetWindowRgn`（PR #26 之前已有） |
| `overflowX: scroll` | `GtkScrolledWindow` 横向策略 `AUTOMATIC`（否则 `NEVER`），内容宽于视口才出现；`ScrollTo` 不回声 | `setHasHorizontalScroller:`（自动隐藏）；`scrollToPoint:` 与 `Scrolled` 本就带 x | 面板在需要时加 `WS_HSCROLL`，`WM_HSCROLL` 里 `lParam == 0` 是面板自己的滚动条（`lParam != 0` 仍交给 `msctls_trackbar32` 滑块）；Shift+滚轮与 `WM_MOUSEHWHEEL` 横向滚动 |
| `overflow: hidden\|clip` | 不裁剪后代（见下） | 对节点自己的图层 `masksToBounds`（后代不裁剪） | 不裁剪后代（见下） |

- **诚实限制**：
  - **`overflow: hidden|clip` 不裁剪后代**：三个后端的容器没有可以挂子控件的原生视图（`column`/`row` 只有装饰盒，子控件是扁平的兄弟、帧是窗口绝对坐标），
    为了裁剪而把子控件改挂到容器上会改变 z-order、命中测试与滚动坐标，所以没有做。核心仍发送 `clip` 意图（自定义宿主可以使用），布局层面 `overflow` 仍然生效
    （例如 `hidden` 让 flex 项目可以收缩到 0），`scroll` 容器自己总是裁剪。想要被裁剪的内容请用 `<Scroll>`。
  - 内边距只对 `label` 发送；按钮、输入框等原生控件自己画内边距。没有 `border_color` 的布局边框不会发给宿主（仍只占布局空间）。
  - Win32：逐边边框不等时，圆角只作用于背景；只有一部分边有宽度的圆角边框不是 CSS 的斜接形状。
  - GTK：`Move` 不改变重叠顺序；圆形图片的透明角由像素给出，背景色要写在父容器上。
  - macOS 与 Windows 的新代码在 Linux 开发机上只做了编译检查（`gcc -fsyntax-only`；Windows 用 zig/mingw-w64 的 `-Wall -Wextra`，零警告），真机外观由 CI 的端到端脚本与读回覆盖，**未人工目视验证**。
- **验证**：核心单测（逐边边框、叶子内边距、clip、`scroll_x`、协议 7、跟踪行）；GTK 白盒测试（计算后的 CSS 边框/内边距、屏幕上的文字墨迹不落在内边距环里、圆形图片透明角与保留的中心像素、图片适配在边框内、横向策略/滚动范围/`ScrollTo` 不回声）；
  `tests/gtk-repo-explorer.sh` 读回徽章像素（文字在胶囊之内，顶/底内边距环无墨迹）；`examples/repo_explorer` 的长标题布局回归测试（序号、状态徽章、评论数从不被挤到单词宽度以下，徽章帧 = 文字 + 8 并带 `padding=4`）。

## 0.5.0：指针交互、输入增强、文件拖放与 OpenExternal（协议 v8）

协议语义（选择加入、最内层接收、无冒泡、几何悬停、安全策略）见 [`host-protocol.md`](host-protocol.md#指针交互输入增强文件拖放与-openexternal（v8）)。
三个后端各自把它落到原生机制上：

| | GTK 3 | AppKit | Win32 |
| --- | --- | --- | --- |
| 容器的点击 | 容器的装饰事件盒（`deco`，在子节点下方）接收按下/释放；label、image 另外叠一个只输入的透明事件盒（`ev`）。`button`/`entry` 有自己的 GDK 窗口，保留自己的点击 | `LunaDecoView` 在节点可交互时让 `hitTest:` 返回自己（空白的卡片区域），其余像素落在 label/image/按钮自己的视图上；`LunaLabel`、`LunaImageView`、`LunaDecoView`、`LunaFlippedView` 的 `mouseDown:`/`mouseUp:` 都走同一个按几何选择最内层节点的函数；`acceptsFirstMouse:` 为真（后台窗口的第一次点击也生效） | 列/行没有窗口，label 是 `STATIC`：消息泵 `pump_message` 在派发每条鼠标消息前按几何选择节点。只有“表面”（窗口、滚动面板、label、image）上的点击参与，按钮、输入框等控件上的点击不参与；按下后 `SetCapture`，释放在窗口外也能收到 |
| 悬停 | 所有带窗口的后代把 enter/leave 转给悬停节点，再按根坐标几何裁决 | 窗口内容视图上的一个 `NSTrackingArea`（`MouseMoved \| EnteredAndExited \| ActiveAlways \| InVisibleRect`），目标对象的 `mouseMoved:`/`mouseExited:` 按几何裁决 | `WM_MOUSEMOVE` 按几何裁决；`TrackMouseEvent(TME_LEAVE)` 的 `WM_MOUSELEAVE` 先用 `WindowFromPoint` 确认指针不是只移到了同一窗口的子控件上 |
| 双击 | `GDK_2BUTTON_PRESS` | `NSEvent.clickCount >= 2` | 三个窗口类带 `CS_DBLCLKS`，`WM_LBUTTONDBLCLK` |
| 拖动（`interact_drag`，事件 27） | 按下时记录根坐标，`motion-notify-event`（`button-1` 掩码）发出相对按下点的偏移 | `mouseDragged:`（窗口内容视图、deco、flipped、image、label 类）把窗口点与按下点之差（y 翻转为向下）发出 | `SetCapture` 后 `WM_MOUSEMOVE`（左键按下）以窗口缩放换算成逻辑像素的偏移 |
| `placeholder` | `gtk_entry_set_placeholder_text` | `NSTextFieldCell.placeholderString` | 在 `EDIT` 子类里于空文本时用系统灰色文字叠画（不依赖 `EM_SETCUEBANNER` 需要的可视样式清单；`WM_PAINT`/`WM_PRINTCLIENT`） |
| `password` | `gtk_entry_set_visibility(false)` | 换成 `NSSecureTextFieldCell`（保持文本、字体、对齐、边框、占位符；有焦点时重新取得焦点） | `EM_SETPASSWORDCHAR`（●） |
| `Submitted` | `activate` 信号 | 文本框代理 `control:textView:doCommandBySelector:` 收到 `insertNewline:`（返回已处理，焦点和文本保留） | 消息泵在 `WM_KEYDOWN VK_RETURN`（非自动重复）时，焦点在单行 `EDIT` 上 |
| `FilesDropped` | 窗口 `drag_dest_set("text/uri-list")`，`drag-data-received` | 窗口内容视图 `registerForDraggedTypes:` `public.file-url`，`performDragOperation:` | 顶层窗口 `DragAcceptFiles`，`WM_DROPFILES` + `DragQueryFileW` |
| `OpenExternal` | `gtk_show_uri_on_window`，失败时 `xdg-open` | `NSWorkspace openURL:` | `ShellExecuteW("open")` |

- 每个后端在 C 里独立再校验一次 OpenExternal 的目标（与 `core.is_safe_external_target` 同一规则）；`LUNA_DISABLE_EXTERNAL_OPEN=1` 时只校验并记录。
- **诚实限制**：
  - 没有冒泡：嵌套的可交互容器只有最内层的收到点击；节点之间**重叠**（绝对定位）时，同深度里更靠上（树序更后）的先收到。
  - 悬停是几何判断，不看谁在上面：被另一个控件（或弹出菜单）遮住的可交互节点只要矩形含有指针就仍被认为悬停。内容在没有鼠标移动的情况下滚动或重新布局，悬停要等下一次鼠标移动才更新（AppKit、Win32；GTK 在下一次 enter/leave 时）。
  - `FilesDropped` 的路径以换行分隔，**文件名里带换行的文件被丢弃**；拖放只接受本地文件，不处理拖出。
  - Win32 的占位符是叠画的：有焦点时也显示，直到输入第一个字符；带自定义 `WM_CTLCOLOREDIT` 颜色的输入框仍用系统灰色。
  - AppKit 换成安全单元格会丢失正在进行的输入法组字（有焦点时为避免这一点仅在状态切换时做一次）；密码输入框的 `Composition` 本来就没有意义。
  - macOS 与 Windows 的新代码在 Linux 开发机上只能做语法检查（macOS：`cc -fsyntax-only -D__APPLE__`；Windows 没有可用的交叉编译器，仅人工审阅），**其运行行为只由 CI 的硬化测试覆盖**：AppKit 用真实的 `NSEvent` 经 `NSWindow sendEvent:` 走命中测试与 `mouseDown:`/`mouseUp:`，悬停由 `luna_macos_debug_mouse` 直接喂给几何追踪（`NSTrackingArea` 的回调本身只在真实指针下触发）；
    Win32 把消息交给指针下的子窗口、经消息循环自己的 `pump_message` 处理（鼠标钩子、控件窗口过程、`SetCapture` 都会运行；不经过系统消息队列），悬停同样直接喂给几何追踪。**没有人工在真机上目视验证**，也没有用真实鼠标在 macOS/Windows 上拖放文件的测试（`FilesDropped` 走与真实拖放相同的解析函数，Win32 是真实的 `WM_DROPFILES`，AppKit 是私有 `NSPasteboard`）。
- **验证**：核心单测（`core/interaction_wbtest.mbt`：处理器选择加入与清理、点击/双击、悬停与按下外观的增量 `SetVisualStyle`、不破坏 `bind_visual_style` 与 `ThemeChanged`、占位符/密码/Enter、`FilesDropped`、OpenExternal 校验）；GTK 白盒（`desktop/gtk/interact_wbtest.mbt`）；
  `tests/gtk-interact.sh`（Xvfb + xdotool 真实指针与键盘：悬停、按下、双击、点击 label 穿到卡片、卡片里的按钮不触发卡片、输入占位符与 Enter、OpenExternal）；`tests/macos-hardening.sh`、`tests/windows-hardening.ps1` 的 v8 检查。

### Wave 2A：拖动、VirtualList、SplitPane 与 Tabs

- `interact_drag`（位 16）与事件 27 `PointerDragged(id, dx, dy)` 是三个后端上唯一的新宿主能力，协议版本仍是 8；`dx`/`dy` 是相对按下点的偏移，逻辑像素、y 向下。`VirtualList`、`Tabs` 与 `SplitPane` 的其余部分完全在核心里（只用已有补丁：创建/删除行、`SetStyle`、`SetVisualStyle`、`ScrollTo`），不需要任何宿主代码。
- **验证**：核心（`core/virtual_list_wbtest.mbt`、`core/split_tabs_wbtest.mbt`）；GTK 白盒（`desktop/gtk/interact_wbtest.mbt` 的拖动）；`tests/gtk-wave2.sh`（Xvfb + xdotool：1,500 行 `VirtualList` 的滚轮滚动与 `ScrollTo`，只有一个窗口的行是原生控件；分隔条拖动及两侧最小值夹取；标签切换；TSX v8 props）；
  `tests/macos-hardening.sh`、`tests/windows-hardening.ps1` 的拖动检查（`PointerDown, PointerDragged(10,-10), PointerDragged(-40,5), PointerUp, Clicked`）。
- **诚实限制**：macOS 与 Windows 的拖动代码在 Linux 开发机上只有语法检查，**运行行为只由 CI 的硬化测试覆盖**（AppKit 的 `NSEventTypeLeftMouseDragged` 经 `sendEvent:`，Win32 的 `WM_MOUSEMOVE` 经消息泵），没有在真机上用真实鼠标拖动验证。`VirtualList` 要求等高的行（`itemHeight` 建议为整数像素）。容器不能获得键盘焦点，所以分隔条没有键盘调整。

## 0.5.0 Wave 2B：系统托盘与原生通知（协议 v9）

协议语义（`SetTray` / `RemoveTray` / `Notify` / `TrayActivated`，托盘菜单复用 `MenuSelected`）见 [`host-protocol.md`](host-protocol.md#系统托盘与桌面通知（v9）)。
三个后端各自把它落到原生机制上，并且**在没有托盘或通知服务的环境里接受补丁、什么也不显示，不崩溃**：

| | GTK 3 | AppKit | Win32 |
| --- | --- | --- | --- |
| 托盘图标 | `GtkStatusIcon`（经 `dlopen` 取符号，没有这些符号或没有托盘的 GTK 上接受并忽略）；图标来自 RGBA → `GdkPixbuf`，没有图标时用 `application-x-executable` | 菜单栏的 `NSStatusItem`（`[[NSStatusBar systemStatusBar] statusItemWithLength:-1.0]`），按钮标题、提示和预乘 RGBA 的 `NSImage`（高度最多 18pt）；`RemoveTray` 与 `luna_macos_close` 调 `removeStatusItem:` | `Shell_NotifyIconW`（`NIM_ADD` / `NIM_MODIFY` / `NIM_DELETE`）挂在 0 号窗口上，回调消息 `WM_APP+2`；图标由 RGBA 经 `CreateIconIndirect` 生成；`RemoveTray` 与关闭窗口时 `NIM_DELETE` |
| 点击 | `activate` 信号 → `TrayActivated` | 左键 → `TrayActivated`；右键 / Control-click 临时挂上菜单并弹出（AppKit 对挂了菜单的状态项会吞掉左键点击，所以平时不挂） | `WM_LBUTTONUP` → `TrayActivated`；`WM_RBUTTONUP`/`WM_CONTEXTMENU` → `TrackPopupMenu` |
| 托盘菜单 | `popup-menu` 信号弹出 `GtkMenu`，条目复用窗口菜单的构造，选择 → `MenuSelected` | `NSMenu`，条目复用 `lunaMenu:` 的 target/action → `MenuSelected` | `CreatePopupMenu`，条目是 `WM_COMMAND` → `MenuSelected` |
| 通知 | 若 `PATH` 上有 `notify-send` 就 双 `fork` + `execlp` 启动（孙进程被 init 收养，不留僵尸，也不等待它，不阻塞 GTK 循环）；没有它（最小的 Xvfb CI）则什么也不做 | 只有**带 bundle identifier 的 `.app`** 才投递到通知中心（`NSUserNotificationCenter`，macOS 13+ 上仍可用但已被标记为过时）；**未打包的命令行二进制（`[NSBundle mainBundle].bundleIdentifier == nil`，CI 与 `moon run` 就是这种）只记录、不显示、不调用任何会抛异常的 API** | 托盘存在时在它上面用 `NIF_INFO` 气泡（Win10/11 显示为 toast）；没有托盘时临时加一个 uID 2 的图标，发气泡，10 秒后由定时器移除 |
| 测试开关 | `LUNA_DISABLE_NOTIFY=1`：只记录，不启动 `notify-send` | 同左（也不进通知中心） | 同左（不调用 `Shell_NotifyIconW`） |

- **诚实限制**：
  - **macOS 未打包二进制不会弹出通知。** 这是有意的：`UNUserNotificationCenter` 在没有 bundle 的进程里会直接抛 `NSInternalInconsistencyException`，所以没有使用它；`NSUserNotificationCenter` 同样要求 bundle identifier。发布的 `.app`（`scripts/package-macos.sh`）有 identifier，会真正投递，但**这条路径只在 CI 里用未打包的二进制验证过“不崩溃”，没有在真机上目视验证过通知横幅**；也没有为通知申请授权或实现点击通知的回调。
  - **GTK 的 `GtkStatusIcon` 已过时**，GNOME Shell 等桌面不显示它（需要 AppIndicator 扩展）；在这些环境里托盘“成功但不可见”，应用的窗口菜单仍然是完整的入口。没有 `notify-send` 时通知被丢弃。Xvfb 里没有托盘宿主，所以 CI 只验证协议行与不崩溃，不验证像素。
  - Windows 的气泡取决于系统的“专注助手/通知”设置；Shell 不存在（`Shell_NotifyIconW` 失败）时什么也不显示。托盘右键菜单在被选中后经 `WM_COMMAND` 抵达，和窗口菜单同一条路径。
  - macOS 与 Windows 的新代码在 Linux 开发机上只能做语法检查，**运行行为只由 CI 覆盖**：`tests/macos_hardening`、`tests/windows_hardening` 的 `check_tray`（状态项/通知区图标出现与消失、图标、菜单项数、选择菜单项 → `MenuSelected`、点击 → `TrayActivated`、更新替换、重复 `RemoveTray`、未打包的 `Notify`），以及三平台的 `stream_workbench` 端到端脚本。托盘图标的实际像素与点击没有在真机上验证。
- **验证**：核心（`core/tray_wbtest.mbt`：`SetTray`/`RemoveTray`/`Notify`/`TrayActivated` 在 `MemoryHost` 上，非法规格不排队）；GTK 白盒（`desktop/gtk/tray_wbtest.mbt`）；TSX（`tsx/interactive_wbtest.mbt`：`notify`、`setTray`、`removeTray`、`onTrayActivate`）；
  `tests/gtk-stream-workbench.sh`、`tests/macos-stream-workbench.sh`、`tests/windows-stream-workbench.ps1`（托盘勾选框 → `set-tray`、测试通知按钮 → `notify`、取消勾选 → `remove-tray`）。

## 0.6.0 Wave 1A：键盘焦点、覆盖层与窗口管理（协议 v10）

协议语义（`SetFocusable` / `Blur` / `SetTimer` / 窗口命令、`WindowMoved` / `TimerFired`、导航键、覆盖层）见 [`host-protocol.md`](host-protocol.md#键盘焦点覆盖层与窗口管理（v10）)。
覆盖层由核心合成，三个后端**没有**覆盖层专用代码；后端要做的是：可聚焦容器、导航键、定时器与窗口命令。

| | GTK 3 | AppKit | Win32 |
| --- | --- | --- | --- |
| 可聚焦容器（op 37） | 容器装饰控件设 `can-focus`，点击 `grab_focus`；`focus-in/out-event` → `FocusChanged` | 装饰/图片/label 类重写 `acceptsFirstResponder`，点击 `makeFirstResponder:`；`focus_target` 解析到节点 | 没有原生焦点可给装饰：后端维护**虚拟焦点**（`vfocus`），按下时设置，`poll_state` 把它与原生焦点合并后报告 `FocusChanged` |
| 导航键 | `on_key` 对方向键/Home/End/PageUp/PageDown 仅在持有焦点的节点是容器/label/image/按钮类时吞掉并报告 `KeyPressed`，输入类控件照旧自己处理 | `keyCode` 123–126、115、119、116、121，同样的吞键规则 | `key_event` 预分发，同样的吞键规则 |
| 点击穿透 | 无事件的装饰设 `gdk_window_set_pass_through`，所以覆盖层之外的装饰不抢点击 | `pick_target` 按绘制顺序取最上层，`covered_by` 让被覆盖的悬停失效 | `pick_target` 按绘制顺序；落在原生控件上、但被更晚的“吃点击”覆盖层盖住的按下被**消费**（`mouse_msg` 返回 2，`pump_message` 不再分发，对应的释放也被消费） |
| 定时器（op 39） | `g_timeout_add`，到期入队事件 30 | `NSTimer` + `luna_macos_wakeup` | 线程消息窗口上的 `SetTimer`/`WM_TIMER`，到期即 `KillTimer` 并入队事件 30；同时最多 256 个，关闭时 `kill_timers` |
| 尺寸限制（41/42） | `gtk_window_set_geometry_hints`（加上菜单栏高度） | `setContentMinSize:` / `setContentMaxSize:`（无限制为 `FLT_MAX`） | `WM_GETMINMAXINFO`（换算窗口边框）；`clamp_to_limits` 立即夹住 |
| 位置/居中/置顶（43–45） | `gtk_window_move`、按工作区手动居中、`keep_above` | `setFrameTopLeftPoint:`、按 `visibleFrame` 居中、窗口层级 3/0 | `SetWindowPos`（`HWND_TOPMOST`/`NOTOPMOST`）、按工作区居中 |
| 窗口移动（事件 29） | `configure-event`（第一次只建立基线，不报告） | `windowDidMove:` | `WM_MOVE`（最小化时忽略） |
| 指标 4–7 | 窗口位置 + 工作区（`GdkMonitor` 工作区） | `frame` 与 `visibleFrame` | `GetWindowRect` 与 `SPI_GETWORKAREA` |

- **诚实限制**：
  - **Win32 的覆盖层是“输入阻断”而非“视觉遮盖”。** 容器是画在原生子窗口**之下**的装饰，所以遮罩与面板不会盖住页面上的原生按钮/输入框，也不会把它们压暗；点击由后端消费以保证模态语义，但原生控件仍然可见。GTK 与 AppKit 按创建顺序真实遮盖。
  - **悬停只对容器、label 与 image 有效**（`SetInteractive` 的 hover 位）。原生按钮不报告悬停，所以 tooltip 的目标应该是这三类节点；tooltip 对键盘焦点同样有效。
  - 没有窗口管理器的 Xvfb 不一定尊重位置请求与几何提示：`tests/gtk-wave1a.sh` 用 `xprop`/`xwininfo` 验证了这里的行为，但在带窗口管理器的桌面上，具体位置可被管理器调整（核心只把窗口位置当作“请求”）。`FocusWindow` 同样是尽力而为（Win32 前台锁、Wayland 下的 XWayland）。
  - **macOS 与 Windows 的新代码在 Linux 开发机上只能做语法检查，运行行为只由 CI 覆盖**：`tests/macos_hardening`、`tests/windows_hardening` 的 `check_v10`（焦点与点击获得焦点、`Blur`、导航键、窗口命令、定时器；Windows 另有“覆盖层点击阻断”）。没有真机记录。
- **验证**：核心（`core/focus_wbtest.mbt`、`core/overlay_wbtest.mbt`、`core/windows_wbtest.mbt`、`core/split_keyboard_wbtest.mbt`、`core/v10_*_wbtest.mbt`，native 与 JS 两个目标）；GTK 白盒（`desktop/gtk/v10_wbtest.mbt`）；
  `tests/gtk-wave1a.sh`（Xvfb + xdotool 的真实输入：点击获得焦点、方向键、Tab / Shift+Tab、tooltip 穿透、popover、modal 陷阱与遮罩、`SplitPane` 键盘、次级窗口的限制/位置/移动与缩放事件、被拦截的关闭，并断言根节点从不重建）。
