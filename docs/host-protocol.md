# 宿主协议 v10（Host protocol v10）

> English summary: the contract between the shared MoonBit core and a native
> desktop backend. Version `core.protocol_version = 10` (v10 adds the keyboard
> focus system and window management: the patches `SetFocusable(id, on)`,
> `Blur`, `SetTimer(tag, delay_ms)`, `FocusWindow`, `SetWindowConstraints`,
> `SetWindowPosition`, `CenterWindow` and `SetAlwaysOnTop`, the host events
> `WindowMoved` and `TimerFired`, the runner-synthesized events `Focused`,
> `Blurred`, `KeyDown` and `WindowGeometry`, navigation keys in `KeyPressed`,
> core-composed overlays (modal, tooltip, popover), shim ops 37..45, event
> kinds 29/30 and metrics 4..7; see "键盘焦点、覆盖层与窗口管理（v10）" below;
> v9 adds the system tray
> and native notifications: the patches `SetTray(TraySpec)`, `RemoveTray` and the
> command `Notify(title, body)`, the `TrayActivated` event (a click on a tray
> menu item is an ordinary `MenuSelected(id)`), shim ops 33..36 and event kind
> 28; a host without a tray or notification service accepts both and shows
> nothing, see "系统托盘与桌面通知（v9）" below; v8 adds pointer
> interaction on containers, labels and images (`SetInteractive` and the
> `Clicked`/`DoubleClicked`/`PointerEntered`/`PointerExited`/`PointerDown`/
> `PointerUp` events), the `<Input>` placeholder / password / `Submitted`,
> `FilesDropped` and the `OpenExternal` command with a safety policy; shim ops
> 29..32 and event kinds 19..26; Wave 2A adds, still within v8, the drag bit
> `interact_drag = 16` and `PointerDragged(id, dx, dy)` (event kind 27), see "指针交互、输入增强、文件拖放与 OpenExternal（v8）"
> below; v7 changes the third
> field of `SetVisualStyle` from a uniform border width to a `VisualBox`:
> per-side border widths, leaf `<Text>` padding, clip and horizontal-scroll
> intent, and the shim line format becomes `v2`; see "视觉样式" below; v6 adds the `image`,
> `select`, `progress` and `slider` elements, per-node context menus, window
> keyboard shortcuts and the `Move` patch that reorders mounted children in
> place; see "控件、菜单与快捷键（v6）" below; v5 adds visual styling:
> the `SetVisualStyle` patch, `Host::measure_styled` and shim ops 18/19; v2 added layout
> styles, text measurement, display scale, incremental placement and the
> `scroll` kind; v3 added checkbox, toggle and textarea elements, focus,
> selection, scroll and enabled state, and key/focus/selection/scroll/
> composition events; v4 adds multiple windows, window title and RGBA icon,
> native menus, cursors, clipboard, open/save/message dialogs, light/dark
> theme and interceptable close/lifecycle events; see CHANGELOG). A backend
> implements the `core.Host` trait; below it, the three backends share one
> typed C shim ABI (`luna_<os>_*`) and one MoonBit adapter (`desktop/common`).
> The reference implementation of the contract is `core.MemoryHost`.

本文是共享核心 `core` 与平台后端之间唯一的接口。后端目录 `desktop/gtk`、
`desktop/macos`、`desktop/windows` 只通过本协议与核心交互，互相不引用。

## 版本与兼容性

- 常量 `core.protocol_version`（当前 **10**；迁移见 CHANGELOG）。`Host::protocol_version` 有默认实现，
  返回当前版本；只有为别的版本构建的宿主才需要覆盖它。`core.run` 在挂载前检查，
  不一致返回 `Err(ProtocolMismatch(v))` 并关闭宿主。
- 兼容规则（0.x 阶段的约定）：
  - 不改变既有指令/事件语义、仅新增带默认实现的 trait 方法或新增事件种类，
    不递增版本号，记入 `CHANGELOG.md`；
  - 改变既有语义、删除或重命名指令/事件、改变 C 垫片 ABI，递增版本号。
- 这是进程内的 MoonBit 值协议，**不是**稳定的 C ABI，也不是序列化格式。

## 元素与 ID

`Element { id, kind, text, children, style, checked, enabled, cursor, ext }`（构造函数 `column/row/scroll/label/button/input/checkbox/toggle/textarea/image/select/progress/slider`）；`ext : Ext` 是 v6 的控件专属状态（图片、选项、进度/滑块值、右键菜单）。

| kind | 角色 | 可有子节点 | `text` 含义 |
| --- | --- | --- | --- |
| `column` / `row` | 纵向/横向容器 | 是 | 无 |
| `scroll` | 可纵向滚动的容器（子项保持内容尺寸，由宿主提供滚动条与滚轮） | 是 | 无 |
| `label` | 静态文本 | 否 | 显示内容 |
| `button` | 按钮 | 否 | 按钮标题 |
| `input` | 单行输入 | 否 | 当前内容 |
| `checkbox` | 复选框（`checked`） | 否 | 标签 |
| `toggle` | 开关：各平台都是“可按下/弹起的切换按钮”（Win32 没有原生 switch；GTK 为 ToggleButton，AppKit 为 `NSButton` 的 on/off 类型） | 否 | 标签 |
| `textarea` | 多行输入（换行为 `\n`，含滚动条） | 否 | 当前内容 |

- `checked`（checkbox/toggle）、`enabled`（除 `scroll` 与容器外的控件，默认 true）和 `cursor`（默认空串，支持 `pointer`/`text`/`wait`/`crosshair`/`not-allowed`/`ew-resize`/`ns-resize`）是元素字段，
  由 `Create` 之后的 `SetChecked`/`SetEnabled`/`SetCursor` 补丁交付；`label` 的 `enabled` 无视觉效果。
- `id` 由应用选择，为正整数，**跨所有打开的窗口**全局唯一；`parent <= 0` 保留给窗口根（`0` 为主窗口，`window_parent(win_id) = -win_id` 为次级窗口 `win_id`）。
- 应用可通过 `App::windows() -> Array[Window]` 声明多个窗口（`Window { id, title, width, height, root, icon, menus }`）；默认实现把 `App::view()` 包装为主窗口 `0`。`core.validate_windows` 检查窗口、跨窗口元素 ID、RGBA 图标长度与菜单不变量。
- 文本为 UTF-8/UTF-16 的 Unicode 文本，不得含 NUL（`\u{0}`）。
- `style`：只给 `core.layout` 用，宿主看不到（宿主只收到帧）。见下节“视口、缩放、文本测量与布局”。
- `core.validate` 检查以上不变量；`core.run` 每次提交前都会调用，
  失败返回 `Err(InvalidTree(..))`，不会把非法树交给宿主。

## 补丁批（Patch）

宿主通过 `Host::apply(Array[Patch]) -> Bool` 顺序执行一批指令，遇首个失败返回 `false`。

| 指令 | 语义 |
| --- | --- |
| `Create(id, parent, index, kind, text)` | 挂载节点。`parent <= 0` 表示窗口 `-parent` 的根节点（每个窗口只有一个根）；否则父节点必须已存在且是容器；先父后子；`index` 为在父节点子列表中的位置；`id` 不得已存在。**v6 起所有宿主都接受 `0 ≤ index ≤` 父节点当前子节点数**（此前 Win32/AppKit 只接受追加）；核心的 diff 因此把新节点直接创建在最终位置，不再为在中间插入而重建后面的兄弟。 |
| `Move(id, parent, index)` | （v6）把已挂载的 `id` 在其父节点 `parent`（节点从不换父，换父等于 `Remove` + `Create`）的子列表中移到位置 `index`（移动后的最终下标，`0 ≤ index <` 子节点数）。原生控件**原地保留**：焦点、输入框文本、光标、滚动位置都不丢，也不产生任何事件。窗口根节点只允许 `index = 0`（空操作）。核心的 keyed `<For>` 重排只发出必需的最少 `Move`（保持顺序的最长子序列不动）。 |
| `SetImage(id, source)` / `SetImageFit(id, fit)` | （v6，`image`）设置像素：`Empty` 清空、`Encoded(bytes)` 为完整的 PNG/JPEG 文件（宿主按魔数识别）、`Rgba(w, h, bytes)` 为非预乘 RGBA8（恰好 `w*h*4` 字节）；`fit` 为 `Contain`（默认）、`Cover`、`Fill`、`Original`（1 图像像素 = 1 逻辑像素，居中、裁剪）。宿主随后报告 `ImageDecoded(id, w, h)`；空/截断/损坏的数据报告 `0, 0` 并且什么也不画，**不会崩溃**。 |
| `SetOptions(id, options)` / `SetSelected(id, index)` | （v6，`select`）替换全部选项（选项不含 NUL 与换行；替换后选中项重置为无，核心随后总会发 `SetSelected`），选中第 `index` 项（`-1` = 无）。程序性设置**不产生** `OptionSelected`。 |
| `SetProgress(id, value, indeterminate)` | （v6，`progress`）`value` 在 `0.0..=1.0`；`indeterminate` 为真时显示持续的活动动画。 |
| `SetRange(id, min, max, step)` / `SetValue(id, value)` | （v6，`slider`）范围（`max > min`，`step ≥ 0`，`0` = 连续）与当前值。核心总是先发范围再发值。程序性设置**不产生** `ValueChanged`。 |
| `SetContextMenu(id, items)` | （v6，任意节点）设置该节点的右键菜单（空数组移除）。条目同菜单栏条目：`id = 0` 为分隔线，`label`/`shortcut`/`enabled`；用户选中报告 `MenuSelected(item.id)`。 |
| `SetText(id, text)` | 修改 `label`/`button`/`input`/`checkbox`/`toggle`/`textarea` 的文本。对输入类控件调用**不产生**事件。容器不可用。 |
| `SetChecked(id, checked)` | 设置 checkbox/toggle 状态；**不产生** `Toggled`。 |
| `SetEnabled(id, enabled)` | 启用/禁用控件；被禁用的控件不再产生事件。 |
| `Focus(id)` | 把键盘焦点移到该控件（label 与容器不可聚焦）；宿主随后照常报告 `FocusChanged`。由 `Runtime::focus` 与 Tab 遍历产生。 |
| `SetSelection(id, start, end)` | 选中 input/textarea 中 `start..end`（UTF-16 偏移，`start == end` 为光标）。由 `Runtime::select` 产生。 |
| `ScrollTo(id, x, y)` | 把 `scroll` 容器滚动到逻辑像素偏移。由 `Runtime::scroll_to` 产生，不产生 `Scrolled`。 |
| `SetCursor(id, cursor)` | 设置控件的光标形状（空串恢复默认）。 |
| `OpenWindow(win_id, title, w, h)` | 打开次级窗口（`win_id > 0`；`w`/`h` 为逻辑像素，0 表示默认 360×240）。 |
| `CloseWindow(win_id)` | 关闭次级窗口（`win_id > 0`），移除其全部节点并丢弃待交付事件。 |
| `SetVisualStyle(id, visual, box)` | （v5，`box` 自 v7）设置元素的视觉样式：颜色、背景、字体、对齐、边框颜色、圆角、不透明度；**整体重发**（不是增量字段）。`box : VisualBox` 是逐边边框宽度、叶子文本的内边距、裁剪与横向滚动意图（逻辑像素），宿主据此画边框并把内容缩进，**不再自己占位**（Taffy 已经预留）。见下节“视觉样式”。 |
| `SetWindowSize(win_id, w, h)` | 把已存在窗口的内容区调整为 `w`×`h` 逻辑像素（`w`/`h` > 0）。宿主自己打开主窗口 0（默认 360×240），所以运行器在启动批次里为主窗口发一次它，使 `Window::new(0, …, width=, height=)` 的声明尺寸生效（只在 `width` 与 `height` 都 > 0 时发出）；之后的视口变化仍通过 `Resized` 事件报告。 |
| `SetTitle(win_id, title)` | 更新窗口标题。 |
| `SetIcon(win_id, w, h, rgba)` | 设置窗口 RGBA8888 图标（macOS 上为主窗口设置应用 Dock 图标）。 |
| `SetMenu(win_id, menus)` | 设置原生菜单栏（macOS 上为主窗口设置应用主菜单栏）。 |
| `SetClipboard(text)` | 写入 UTF-8 文本到系统剪贴板。由 `Runtime::set_clipboard` 产生。 |
| `ReadClipboard(tag)` | 请求读取系统剪贴板；宿主随后以 `ClipboardRead(tag, text)` 回复。由 `Runtime::read_clipboard` 产生。 |
| `OpenFileDialog(tag, title)` | 显示原生打开文件对话框；宿主以 `DialogResult(tag, ok, path)` 回复。 |
| `SaveFileDialog(tag, title, default_name)` | 显示原生保存文件对话框；宿主以 `DialogResult(tag, ok, path)` 回复。 |
| `MessageDialog(tag, title, message, confirm)` | 显示原生消息框（`confirm=false` 仅 OK，`true` 为 OK/Cancel）；宿主以 `DialogResult(tag, ok, "")` 回复。 |
| `SetInteractive(id, flags)` | （v8，`column`/`row`/`scroll`/`label`/`image`）选择该节点要报告哪些指针事件：`flags` 是 `interact_click=1`、`interact_double_click=2`、`interact_hover=4`、`interact_press=8`、`interact_drag=16` 的位集合，`0` = 什么也不报告（普通节点从不产生指针事件，宿主也不必为它跟踪指针）。其他 kind（按钮、输入等有自己的鼠标处理）、未知位、负数返回失败。关掉 `hover` 位时宿主若仍处于悬停会补发 `PointerExited`。见下节。 |
| `SetPlaceholder(id, text)` / `SetPassword(id, on)` | （v8，`input`）占位提示（输入为空时以灰色显示）与密码模式（以圆点显示、不可复制出明文由系统控件负责）。对 `input` 之外返回失败；不产生事件，也不改变 `TextChanged` 的全文快照。 |
| `SetTray(TraySpec)` / `RemoveTray` | （v9）显示或更新系统托盘图标（`title` 短标题、`tooltip` 悬停文字、可选 RGBA `icon`、`menu` 菜单项）；再次 `SetTray` 整体替换四项，`RemoveTray` 移除（没有托盘时是空操作）。托盘菜单项被选中是普通的 `MenuSelected(id)`，点击图标是 `TrayActivated`。见下节。 |
| `Notify(title, body)` | （v9，**命令**）显示一条系统桌面通知。`title` 不能为空（核心与后端都拒绝）；没有通知服务（无头 CI、未打包的 macOS 二进制、没有 shell 的 Windows 会话）时**接受并什么都不显示**，从不是应用需要处理的错误。 |
| `OpenExternal(target)` | （v8，**命令**）用系统默认程序打开 `http(s)://`、`mailto:`、`file://` 链接或本地路径。`target` 必须通过 `core.is_safe_external_target`；不安全的目标返回失败（宿主不执行任何动作）。系统找不到处理程序不算失败（尽力而为，不会关闭应用）。见下节“安全策略”。 |
| `SetFocusable(id, on)` | （v10，`column`/`row`/`scroll`/`label`/`image`）让该节点可以接收键盘焦点：点击获得焦点、`Focus(id)` 与 Tab 遍历都会选中它；宿主照常报告 `FocusChanged`。其他 kind（按钮、输入等本来就可聚焦）、未知节点返回失败。`on = false` 时若它正持有焦点，焦点被释放（`MemoryHost` 静默释放；原生宿主随各自的失焦通知报告 `FocusChanged(id, false)`）。 |
| `Blur` | （v10，**命令**）没有节点保持键盘焦点；之前持有焦点的节点报告 `FocusChanged(id, false)`。没有焦点时是空操作。由 `Runtime::blur` 产生。 |
| `SetTimer(tag, delay_ms)` | （v10，**命令**）一次性定时器：`delay_ms` 毫秒后宿主报告 `TimerFired(tag)`，每个 `SetTimer` 恰好触发一次。`tag` 必须为正且由发送方保证唯一（`Runtime::set_timeout` 递增分配，原生后端按 `tag` 最多同时保持 256 个未到期定时器）；对同一个未到期的 `tag` 重复发送，行为由宿主决定（不应依赖）。`delay_ms = 0` 在下一轮事件循环触发。宿主关闭时丢弃未到期的定时器。由 `Runtime::set_timeout` 产生，那里的回调被取消（所有者清理）后到期的事件只是被忽略。 |
| `FocusWindow(win)` | （v10，**命令**）把窗口 `win` 提到前面并激活（成功后宿主报告 `Activated(win, true)`）。窗口管理器可以拒绝抢占焦点（尤其 Win32 的前台锁），这是尽力而为。 |
| `SetWindowConstraints(win, min_w, min_h, max_w, max_h)` | （v10）窗口**内容区**的尺寸限制，逻辑像素，`0` = 该方向不限制。宿主之后不让用户把窗口拖出这个范围；`MemoryHost` 立即把已在范围之外的窗口夹进范围；原生宿主把限制交给窗口系统（GTK 几何提示、AppKit `setContentMin/MaxSize:`、Win32 `WM_GETMINMAXINFO`），之后的缩放像用户缩放一样报告 `Resized`/`WindowResized`。负数或（两者都 > 0 时）`min > max` 返回失败。 |
| `SetWindowPosition(win, x, y)` | （v10）把窗口左上角移到逻辑屏幕坐标 `(x, y)`（原点为主屏工作区左上角，y 向下；三个后端都把本机坐标换算成这个约定）。宿主随后报告一次 `WindowMoved`。窗口管理器（或没有窗口管理器的 xvfb）可以忽略精确位置。 |
| `CenterWindow(win)` | （v10，**命令**）把窗口居中到主屏工作区。 |
| `SetAlwaysOnTop(win, on)` | （v10）窗口是否置顶（GTK `keep_above`、AppKit 浮动窗口层级、Win32 `HWND_TOPMOST`）。 |
| `Remove(id)` | 递归卸载子树，并丢弃该子树尚未交付的事件；ID 之后可复用。 |

- 批次**不是事务**：失败后宿主状态未定义，运行器关闭宿主并返回 `BatchRejected`。
- `core.update` 产生的批次先放全部 `Remove`，再放 `Create`/`Move`/`SetText`，
  所以一个 ID 换父节点时不会出现重复挂载。v6 起同级顺序变化是 `Move`：
  只重建 kind 变了或父节点变了的节点。
- 只传变化：未改变的节点不产生指令。

## 事件（Event）

`Host::next_event() -> Event` 阻塞直到有事件：

| 事件 | 含义 |
| --- | --- |
| `Closed` | 窗口关闭；运行器结束。 |
| `Resized` | 视口变化，可被合并；运行器重新布局。 |
| `Pressed(id)` | 按钮被激活。 |
| `TextChanged(id, text)` | 用户编辑后输入框/文本区**全文快照**，按编辑顺序交付。程序性 `SetText` 不会产生它。 |
| `Toggled(id, checked)` | 用户切换了 checkbox/toggle。运行器把它记入影子树，所以应用把同一状态写回不会产生 `SetChecked`。 |
| `FocusChanged(id, gained)` | 控件获得/失去键盘焦点（包括 `Focus` 补丁之后）。 |
| `SelectionChanged(id, start, end)` | input/textarea 的光标或选区变化，UTF-16 偏移（GTK 的码点偏移、Win32 多行控件的 CRLF 偏移由后端换算）。`SetSelection` 之后宿主也会报告一次。 |
| `Scrolled(id, x, y)` | 用户滚动了 `scroll`，逻辑像素偏移；会被夹到合法范围。 |
| `KeyPressed(key, mods)` | 供快捷键使用：`Tab`、`Escape`、`Enter`、`F1`..`F12`，以及带 Ctrl/Alt/Cmd(Super) 的任意按键（`key` 为小写字符）。**v10 起还有导航键** `ArrowUp`、`ArrowDown`、`ArrowLeft`、`ArrowRight`、`Home`、`End`、`PageUp`、`PageDown`：当持有焦点的是容器/label/image（或其他自己不使用方向键的控件）时宿主吞掉它们并报告 `KeyPressed`；`input`、`textarea`、`select`、`slider`、`scroll` 与带选项的控件仍自己处理，不被吞掉。`mods` 是 `mod_shift=1`、`mod_ctrl=2`、`mod_alt=4`、`mod_meta=8`、`mod_primary=16`（macOS 的 Cmd、其他系统的 Ctrl）的位集合。 |
| `Composition(id, preedit)` | 输入法正在组字的文本（结束时为空串）；提交后才有 `TextChanged`。**仅 GTK、AppKit 报告；Win32 不报告。** |
| `WindowResized(win_id)` | 次级窗口（`win_id > 0`）的视口或缩放变化；运行器重新布局该窗口。 |
| `CloseRequested(win_id)` | 用户请求关闭窗口 `win_id`（点击关闭按钮 / `WM_DELETE_WINDOW` / `windowShouldClose:` / `WM_CLOSE`）。应用可在 `on_event` 中调用 `Runtime::cancel_close()` 拦截；否则运行器关闭该窗口（主窗口 0 结束运行，次级窗口发出 `CloseWindow`）。 |
| `WindowClosed(win_id)` | 次级窗口 `win_id` 在未被拦截的情况下被运行器关闭后发给应用。 |
| `Activated(win_id, active)` | 窗口 `win_id` 获得或失去系统激活状态；运行器据此决定 Tab 焦点遍历作用于哪个窗口。 |
| `ThemeChanged(theme)` | 系统浅色/深色主题（`Light`/`Dark`）发生变化；运行器同步更新 `Runtime::theme()`。 |
| `MenuSelected(item_id)` | 用户点击了原生菜单项 `item_id`。 |
| `ClipboardRead(tag, text)` | 宿主对 `ReadClipboard(tag)` 的回复。 |
| `DialogResult(tag, ok, value)` | 宿主对打开/保存/消息对话框的回复（取消时 `ok=false`，文件对话框确认时 `value` 为路径）。 |
| `OptionSelected(id, index)` | （v6）用户在 `select` 里选了第 `index` 项。运行器把它记入影子树，所以应用把同一选择写回信号不会产生 `SetSelected`。 |
| `ValueChanged(id, value)` | （v6）用户拖动/按键改变了 `slider`；`value` 已夹到范围并吸附到 `step`。同样被记入影子树，不会回写 `SetValue`。 |
| `ImageDecoded(id, w, h)` | （v6）宿主解码了 `SetImage` 给的图片；`0, 0` 表示解码失败（此时不绘制）。 |
| `ShortcutActivated(id)` | （v6）**由运行器合成**：紧跟在匹配窗口快捷键的 `KeyPressed` 之后交给应用；宿主不产生它。 |
| `Clicked(id)` | （v8）主键在带 `interact_click` 的节点上按下并在其内释放。**只有容器、label、image**；`button` 仍报告 `Pressed`。 |
| `DoubleClicked(id)` | （v8）带 `interact_double_click` 的节点上的双击：第一次按下照常得到 `Clicked`，第二次得到 `DoubleClicked`（**取代**第二个 `Clicked`）。 |
| `PointerEntered(id)` / `PointerExited(id)` | （v8）指针进入 / 离开带 `interact_hover` 的节点。移到它里面的子控件上**不算离开**（按几何判断，不看原生的 enter/leave 细节）。 |
| `PointerDragged(id, dx, dy)` | （v8，Wave 2A）主键在带 `interact_drag` 的节点上按住并移动：`dx`/`dy` 是**相对按下点**的偏移（逻辑像素，窗口坐标，y 向下），每次移动一条，按下点之后至释放之间；节点之外与窗口之外也继续报告（鼠标已被捕获）。`interact_drag` 隐含 `interact_press`（`PointerDown`/`PointerUp` 成对），释放后仍按几何判断 `Clicked`。 |
| `PointerDown(id)` / `PointerUp(id)` | （v8）主键在带 `interact_press` 的节点上按下 / 释放（释放可以发生在节点之外，保证成对）。 |
| `Submitted(id)` | （v8）在单行 `input` 中按 Enter。`textarea` 里 Enter 是换行，**从不**报告它。同一次按键仍会产生 `KeyPressed("Enter")`。 |
| `TrayActivated` | （v9）用户点击（激活）了 `SetTray` 设置的托盘图标；没有托盘时不会产生。托盘菜单里的选择走 `MenuSelected(id)`。 |
| `WindowMoved(win_id, x, y)` | （v10）窗口 `win_id` 的左上角移到了逻辑屏幕坐标 `(x, y)`；拖动时被合并。第一次配置（窗口刚映射）只建立基线，**不**报告。程序性 `SetWindowPosition` 之后也会报告。 |
| `TimerFired(tag)` | （v10）`SetTimer(tag, …)` 的一次性定时器到期。 |
| `Focused(id)` / `Blurred(id)` | （v10，**由运行器合成**）紧跟在对应的 `FocusChanged(id, gained)` 之后交给应用；宿主不产生它们，也不经过 `TracingHost`。 |
| `KeyDown(id, key, mods)` | （v10，**由运行器合成**）持有键盘焦点的节点 `id` 收到按键：紧跟在 `KeyPressed(key, mods)` 之后。宿主不产生它。 |
| `WindowGeometry(win, x, y, w, h)` | （v10，**由运行器合成**）移动或缩放之后的窗口几何：位置为逻辑屏幕坐标，`w`×`h` 为内容区逻辑像素。这是应用持久化 `WindowBounds` 用的事件。 |
| `FilesDropped(win_id, paths)` | （v8）从文件管理器把本地文件拖到窗口 `win_id` 上，`paths` 是绝对路径数组。 |

**Tab 与焦点遍历**：`Tab` 在核心里处理——宿主吞掉 Tab 键并只报告 `KeyPressed("Tab", mods)`，运行器按树顺序
（`next_focus`，跳过禁用、`label` 与容器；Shift+Tab 反向）选出下一个可聚焦控件并发出 `Focus` 补丁，
因此三个平台的顺序一致，也不依赖各自的原生 Tab 链。应用事件处理器照常能看到该按键。

**一次提交一个批次**：处理一个事件后，视图补丁与 `Runtime` 命令（`focus/select/scroll_to`）与 Tab 产生的 `Focus`
被合并为同一批交给宿主，然后再布局。

受控输入：运行器在把 `TextChanged` 交给应用之前，先把影子树里该输入的文本记为
`text`（宿主已显示），所以应用把同一文本写回信号不会向宿主回写 `SetText`
（避免对原生输入控件的多余写入，例如重设同样文本可能重置光标或选区——该副作用未逐平台验证）；若应用改成了别的文本，则正常发送 `SetText`。

## 指针交互、输入增强、文件拖放与 OpenExternal（v8）

**选择加入。** 节点默认不产生任何指针事件。应用用 `Runtime::on_click / on_double_click / on_hover / on_press`
（或元素构造函数的 `interactive=`、`hover_style=`、`pressed_style=`）声明；核心把所需的位合并成 `SetInteractive(id, flags)`
发给宿主，处理器被清理（作用域结束）时位随之收回。无人监听的节点对宿主零成本。

**事件的路由（三个后端一致）。**

- **最内层的可交互节点接收点击，没有冒泡**：卡片里的按钮、输入框、滑块等自己处理鼠标的控件**不会**同时点击卡片；
  卡片里的 label 或 image 若本身不可交互，点击它等于点击卡片。嵌套的可交互容器里只有最内层那个收到 `Clicked`。
  （应用想要冒泡可在外层再注册处理器，或在内层处理器里自行转发。）
- **悬停按几何判断**：节点矩形（被外层 `scroll` 裁剪后）里含有指针即悬停。因此指针移到卡片里的按钮上，卡片仍处于悬停。
  指针离开窗口时所有悬停节点收到 `PointerExited`。
- **按下 / 释放成对**：按下后宿主捕获鼠标，释放发生在节点外（甚至窗口外）时仍报告 `PointerUp`，且不报告 `Clicked`；
  此时悬停重新按几何计算。
- **双击**：第二次按下（原生的双击判定：GTK `GDK_2BUTTON_PRESS`、AppKit `clickCount >= 2`、Win32 `WM_LBUTTONDBLCLK`）
  在释放时报告 `DoubleClicked`（若节点有 `interact_double_click`），否则按普通 `Clicked`。
- 只有主键（左键）；右键仍只用于上下文菜单。

**拖动（Wave 2A，仍属 v8）。** `interact_drag`（位 16，`Runtime::on_drag(id, (dx, dy) => …)` 登记）让节点在主键按下期间报告 `PointerDragged(id, dx, dy)`，
偏移相对按下点、逻辑像素、窗口坐标、y 向下；三个后端都靠按下时的鼠标捕获（GTK 的 `button-1` 运动掩码、AppKit 的 `mouseDragged:`、Win32 的 `SetCapture` + `WM_MOUSEMOVE`），移出节点甚至窗口仍继续。
`SplitPane` 的分隔条用它实时改变比例。旧宿主若不认识位 16，`SetInteractive` 返回失败（未知位），应用按“不可拖动”降级。**`Runtime::on_scroll`**：`scroll_to` 不产生 `Scrolled`（宿主不回声），
所以核心在 `Runtime::scroll_to` 时直接把请求的偏移告诉该节点的 `on_scroll` 处理器，`VirtualList` 才能跟随程序化滚动。**`Runtime::on_frame(id, f)`**：节点布局后（并在尺寸改变后）回报尺寸，核心在放置后再做一次有界（≤8 轮）的重新提交，不需要宿主参与。

**悬停 / 按下外观。** `hover_style` / `pressed_style` 是叠加在元素 `style.visual` 之上的 `VisualStyle` 覆盖（只写出给定的字段）。
核心据宿主报告的 `PointerEntered`/`PointerDown` 等状态，用**增量的 `SetVisualStyle`** 切换外观：不触发重新布局（除非覆盖改了字体，此时才重新测量），
不影响 `bind_visual_style` 与 `ThemeChanged`（它们改的是基础样式，指针外观始终叠在其上）。宿主**不需要**自己实现任何悬停绘制。

**`<Input>` 增强。** `SetPlaceholder`、`SetPassword` 见上表；`Runtime::bind_placeholder` / `bind_password` 让信号驱动它们。
`Submitted(id)` 只在单行输入里按 Enter 产生；`TextChanged` 的语义不变（程序性设置不产生事件）。

**文件拖放。** `FilesDropped(win_id, paths)`：宿主把从系统文件管理器拖入的**本地文件**（`file:` URI 或原生路径）转成绝对路径。
路径含换行（垫片事件文本按 `\n` 分隔，见下，所以无法无歧义地传递）的文件被跳过；非文件项被忽略（GTK 还拒绝带远程主机的 `file:` URI）；没有任何有效路径时不产生事件。
应用用 `Runtime::on_file_drop(win_id, f)` 订阅，也可在 `on_event` 里匹配。

**OpenExternal 的安全策略。** `core.is_safe_external_target(target)`（`Runtime::open_external` 先用它校验，不安全返回 `false` 且不排队任何命令；
`NativeHost` 与每个后端的 C 垫片**再校验一次**，所以绕过 `Runtime` 直接发补丁也无法执行不安全目标）接受：

- `http://` / `https://`，必须有主机（`http:///x`、`https://?a` 不行）；
- `mailto:`（后面非空）；
- `file://` URL，且不是程序或脚本；
- 本地路径（含 Windows 盘符路径 `C:\…`），不以 `-` 开头（不能被当成命令行选项），且不是程序或脚本。

一律拒绝：空串、超过 8192 字符、含控制字符（含 NUL 与换行）、首尾有空格、任何其他 scheme（`javascript:`、`data:`、`ms-*:`、`shell:`、`ftp:` ……），
以及会被系统**执行**而不是展示的扩展名：`exe bat cmd com scr msi ps1 vbs vbe wsf jar lnk pif app command sh desktop reg hta cpl dll`
（忽略大小写、尾部的点/空格、`?`查询与`#`片段）。这是**拒绝列表**，不是沙箱：它不能判断一个 `.pdf`、`.docx` 或网页里有什么，
默认处理程序仍可能执行其中的内容；应用不应把不可信输入直接交给它。三个后端：GTK 用 `gtk_show_uri_on_window`（失败时 `xdg-open`），
AppKit 用 `NSWorkspace openURL:`，Win32 用 `ShellExecuteW("open")`。**测试开关**：环境变量 `LUNA_DISABLE_EXTERNAL_OPEN=1` 时，宿主校验并记录目标，但不启动任何程序。

**无响应的事件。** 节点被删除时，它尚未交付的 v8 事件与其它节点事件一样被丢弃。

## 键盘焦点、覆盖层与窗口管理（v10）

v10 把“键盘优先的桌面应用”所需的三件事放进协议：可聚焦的容器与焦点事件、核心合成的覆盖层（Modal / Tooltip / Popover）、
以及多窗口的生命周期与几何。所有语义在 `MemoryHost`（native 与 JS）里都有确定的参考实现。

### 焦点系统

- **可聚焦容器。** `column`/`row`/`scroll`/`label`/`image` 默认不可聚焦；元素构造函数的 `focusable~ = true`（或 `Runtime::bind_focusable(id, f)` 的响应式版本）
  让核心发出 `SetFocusable(id, true)`。可聚焦节点参与 Tab 遍历（树顺序，`Shift+Tab` 反向），点击获得焦点，`Runtime::focus(id)` 可以直接指定。
  `Runtime::blur()` 发出 `Blur`，之后没有节点持有焦点。
- **焦点事件。** 宿主照常报告 `FocusChanged(id, gained)`；运行器紧接着合成 `Focused(id)` / `Blurred(id)` 交给应用（它们**不经过宿主的跟踪输出**）。
  `Runtime::observe_node(id, hover~, press~, focus~)` 是不占用 `on_hover` / `on_press` 槽位的监听方式。
- **焦点样式。** `Element` 的 `focus_style : VisualStyle?`（`Runtime::bind_focus_style(id, f)` 为响应式版本）在节点持有焦点时覆盖视觉样式；
  它与 hover / pressed 样式一样走 `SetVisualStyle`，**增量**更新，不重建节点。
- **按键。** 宿主对 `KeyPressed` 的约定见上（含 v10 的导航键）。运行器把按键交给：① 持有焦点的节点（合成 `KeyDown(id, key, mods)`），
  再按 `Runtime::on_key(scope_id, chord, f)` 注册的节点作用域绑定**由内向外**查找，最内层命中者消耗该键；② 没有命中时，窗口作用域绑定
  `Runtime::on_window_key(win_id, chord, f)` 与声明式窗口快捷键；③ `Escape` 关闭最上层的覆盖层。chord 语法同窗口快捷键（`"Mod+K"`、`"Escape"`、`"ArrowDown"`、`"Shift+ArrowRight"`），
  非法 chord 返回 `false` 且不注册。`SplitPane`（`bind_split_pane`）因此自带键盘调整：持有焦点的分隔条上方向键按 `key_step` 像素调整（Shift 加方向键按 `key_step_large`），Home / End 把它送到两端（`split_pane_element(keyboard=false)` 可关闭）。
- **Modal 陷阱。** 模态框打开期间 Tab / Shift+Tab 只在它的面板内循环，打开时焦点进入面板、关闭时回到打开前的节点，窗口级快捷键被暂停。
- 容器之外的控件（按钮、输入等）本来就可聚焦，`SetFocusable` 对它们返回失败；它们的方向键由控件自己处理，宿主不吞。

### 覆盖层

覆盖层完全由核心合成，**宿主没有“覆盖层”概念**：它们只是窗口根节点上最后创建的绝对定位子树（创建顺序即 z 序），所以三个后端不需要新增任何绘制代码。

- `overlay_layer(layer_id)` 返回一个**始终存在**的空层，放在窗口根节点的最后一个孩子。打开/关闭只挂载/卸载这一层的子树，
  页面其余部分既不重新求值也不比对，因此**增量更新**（`full_commits == 0`）。
- `Runtime::bind_modal(layer_id, open, content, on_close~, close_on_backdrop~, close_on_escape~, backdrop~, panel_style~)`：带遮罩与居中面板；遮罩吃掉所有点击，
  点击遮罩与 Escape 调用 `on_close`（应清除 `open` 读取的信号）。
- `Runtime::bind_popover(layer_id, anchor_id, open, content, on_close~, placement~, offset~, close_on_outside~, close_on_escape~, autofocus~, panel_style~)`：锚定在 `anchor_id` 的 `placement` 一侧
  （`Top/Bottom/Left/Right/TopStart/TopEnd/BottomStart/BottomEnd`，放不下时翻到另一侧并夹进窗口，布局移动时跟随锚点）；点击面板之外只关闭、不穿透到下层。
- `Runtime::bind_tooltip(layer_id, target_id, text, delay_ms~ = 500, placement~, offset~, bubble_style~)`：指针停留 `delay_ms`（宿主定时器，不轮询）或目标获得键盘焦点时显示；
  指针离开或按下、失焦、Escape、窗口失活时消失。`place_floating(anchor, size, viewport, placement)` 是纯函数，可单独测试。
- **平台限制。** 悬停只对 `column`/`row`/`scroll`/`label`/`image` 有效（`SetInteractive` 的 `hover` 位），**原生按钮不报告悬停**，所以 tooltip 的目标应是容器、label 或 image。
  Win32 上面板与遮罩是画在原生子窗口**之下**的“装饰”：页面上的原生控件不会被视觉遮住或压暗；输入则由后端吞掉落在遮罩/面板之外的点击来阻断
  （见 `desktop/windows` 的 `mouse_msg`）。GTK 与 AppKit 按创建顺序真实遮盖。

### 多窗口与窗口选项

- `Window::options : WindowOptions { min_width, min_height, max_width, max_height, position, center, always_on_top }`（`WindowOptions::new(...)`，全部可选，`0` = 不限制）是**声明式**的：
  某个字段变化就变成对应命令（`SetWindowConstraints` / `SetWindowPosition` / `CenterWindow` / `SetAlwaysOnTop`），没有变化不发任何东西；用户拖动过的窗口保持用户放的位置，直到应用改变声明的 `position`。
  `center` 在窗口打开时居中，并在由 `false` 变 `true` 时再居中一次，打开时优先于 `position`。
- 命令式入口：`Runtime::focus_window`、`close_window`、`set_window_size`、`move_window`、`center_window`。`close_window` 与用户关闭等价（宿主关闭、应用收到 `WindowClosed`，应用须停止在 `App::windows` 中列出它）；
  拦截关闭的流程不变：在 `CloseRequested` 处理器里调 `cancel_close()`，用户确认后再 `close_window`。
- **几何与持久化。** 移动或缩放之后运行器合成 `WindowGeometry(win, x, y, w, h)`；`Runtime::on_window_geometry(win, f)` 以 `WindowBounds` 回调。
  `WindowBounds::encode()` / `decode(text)` 把几何序列化为一行文本，`WindowBounds::restore(text, screen_w, screen_h)` 解码并夹进屏幕（`clamp` 保证至少 `margin` 像素可见、最小尺寸），
  `Window::with_bounds(bounds)` 把它套回窗口声明。核心**不碰文件系统**，应用自己决定存哪里。`Host::window_position(win)` / `Host::screen_size()`（工作区，未知为 `0, 0`）供恢复时使用。
- `SetTimer`/`TimerFired` 是通用的一次性定时器（`Runtime::set_timeout(ms, f) -> tag`、`clear_timeout(tag)`），tooltip 的延迟也用它。

### 测试宿主与跟踪

`MemoryHost` 新增 `user_move_window(win, x, y)`、`advance_time(ms)`（虚拟时钟，到期的 `SetTimer` 按序触发）、`pending_timers()`、`timer_requests()`、`set_screen_size(w, h)`、
`window_constraints_of`、`always_on_top_of`、`raise_count_of`、`active_window_id`、`focusable_of`；`TracingHost` 打印 `set-focusable`、`blur`、`set-timer`、`focus-window`、`set-window-constraints`、`set-window-position`、`center-window`、`set-always-on-top`
以及 `window-moved`、`timer-fired`（合成事件 `Focused`/`Blurred`/`KeyDown`/`WindowGeometry` 不经过宿主，因而不出现在跟踪里）。

## 系统托盘与桌面通知（v9）

**托盘。** `Runtime::set_tray(TraySpec)`（`TraySpec::new(title, tooltip~, icon~, menu~)`）排队 `SetTray` 并返回 `Bool`：规格非法（标题或提示含控制字符、图标宽高非正或大于 512、RGBA 字节数不是 宽×高×4、菜单项 id 重复或文字非法）时返回 `false` 且**不排队任何补丁**；`Runtime::remove_tray()` 排队 `RemoveTray`（没有托盘时是空操作）。菜单项用与窗口菜单相同的 `MenuItem`（`id == 0` 是分隔线，`enabled` 控制可选），菜单 id 与窗口菜单**共用 `MenuSelected(id)`**，因此一个 `<MenuItem id="menu_quit" onSelect>` 的处理器同时服务窗口菜单与托盘菜单。点击图标（左键 / 激活）是 `TrayActivated`，用 `Runtime::on_tray_activate(f)`（TSX：`<Window onTrayActivate={…}>`）订阅（每个运行时一个处理器，后设置的替换先设置的），也可以在 `on_event` 里匹配；右键（或 macOS 的 Control-click）打开菜单。

**通知。** `Runtime::notify(title, body)` 排队 `Notify`，同样返回 `Bool`（空标题或含控制字符的文字返回 `false`，不排队）。通知是**命令**，不是状态：不进入快照，不可撤销，没有回执，也没有“用户点了通知”的事件（各平台对此没有统一语义）。

**尽力而为。** 托盘与通知依赖桌面环境：没有状态栏/通知区域、没有通知守护进程、未打包的 macOS 二进制时，宿主**接受补丁并且什么也不显示**（返回成功），应用不需要探测。环境变量 `LUNA_DISABLE_NOTIFY=1` 让宿主只记录通知而不显示（测试与 CI 用）。

**C 垫片。** `set` 的 op 33 set-tray（`id` = 菜单文本长度，`a` = 标题长度，`b` = 提示长度，载荷依次是标题、提示、菜单文本，菜单文本与 `set-menu` 同一行格式）、34 set-tray-icon（`a`/`b` = 宽/高，载荷为非预乘 RGBA8；`a == 0` 清除图标）、35 remove-tray、36 notify（`id` = 标题字节数，载荷为标题接正文）；事件 kind 28 = `TrayActivated`。失败返回 -1。

**测试宿主。** `MemoryHost` 记录 `tray()`（当前 `TraySpec`）、`notifications()`、`tray_set_count()`、`tray_remove_count()`，并提供 `click_tray()`、`choose_tray_item(id)` 来模拟，使应用的托盘逻辑在 native 与 JS 上都是确定的单元测试；`TracingHost` 打印 `set-tray`、`remove-tray`、`notify`、`tray-activated`。

## 视觉样式（v5）

`Style` 新增 `visual : VisualStyle` 字段，宿主通过 `SetVisualStyle` 收到它。`VisualStyle` 的每个字段都是可选/中性值，
全部未设置的元素保持平台外观（并自动跟随系统浅色/深色）。**没有样式继承**：容器的 `color` 不会传给子节点。

| 字段 | 含义 |
| --- | --- |
| `color` | 文本前景色（label、button、input、checkbox、toggle、textarea） |
| `background_color` | 元素盒子的填充色 |
| `font_size` / `font_weight` / `font_family` | 逻辑像素字号；`Normal 400`/`Medium 500`/`Semibold 600`/`Bold 700`；`"system"`、`"monospace"`、`"sans-serif"` 或具体字体名。**文本度量属性**，见下 |
| `text_align` | `Start`/`Center`/`End`（`TextAlignment`，不是 Taffy 的 `TextAlign` 块布局关键字） |
| `border_color` | 边框颜色；宽度来自布局 `Style::border`（**逐边**，见 `VisualBox`），只有颜色与宽度都有才会画 |
| `border_radius` | 统一圆角，逻辑像素 |
| `opacity` | `0..1`（越界会被夹住） |

- **何时发送**：节点首次挂载时若不是“视觉上平凡”（所有字段中性）就在 `Create`（及 `SetCursor`）之后发一次；之后只要
  `(visual, box)` 变了就重发整个值（回到全部中性时也发一次，让宿主复位）。`Remove` 后宿主必须释放该节点的样式资源。
- **视觉属性不触发布局**：`color`/`background_color`/`border_color`/`border_radius`/`opacity`/`text_align` 变化只产生一个
  `SetVisualStyle`，不通知 Taffy、不重新测量、不重新布局。**文本度量属性** `font_size`/`font_weight`/`font_family`
  变化会使该节点在 Taffy 中失效，用该字体重新测量并只重排脏路径。
- **`Host::measure_styled(kind, text, max_width, FontSpec) -> (w, h)`**：字体非默认时代替 `measure`（默认实现：默认字体转发给 `measure`，
  否则用确定性的 `estimate_metrics_styled`，字号按 13px 基准缩放，粗体略宽）。测量缓存的键包含字体。
- **`VisualBox`（v7）**：Taffy 已经把边框与内边距算进节点的外框，宿主只需要知道怎么画、内容缩进多少：
  - `border : BoxInsets`（`top/right/bottom/left`，逻辑像素）：逐边边框宽度，**只有设置了 `border_color` 才非零**。`borderBottomWidth: 1` 只画并只缩进底边，
    不再把四边都画满（v5/v6 取四边最大值，会盖住另外三边的内容）。百分比无法脱离布局解析，按 0 计。
  - `padding : BoxInsets`：**叶子文本（`label`）的布局内边距**。`<Text style={{ padding: 4, backgroundColor, borderRadius: 10 }}>` 的外框是
    文本尺寸 + 8，背景/边框/圆角画满外框，文本必须缩进 `border + padding`，否则贴在左上角、右/下留出空隙。其他 kind 恒为 0（容器的子节点由帧定位，原生控件自己画外观）。
  - `clip : Bool`：`overflow` 在任一轴为 `hidden`/`clip`（`scroll` 容器自己总是裁剪，所以为 false）。
  - `scroll_x : Bool`：`scroll` 容器的横向 `overflow` 是 `scroll`/`auto`：宿主打开横向滚动条；只有帧的 `content_width > width` 时才可滚动，
    `ScrollTo(id, x, y)` 与 `Scrolled(id, x, y)` 的 `x` 生效，程序化 `ScrollTo` 不回声。
  `MemoryHost::box_of(id)` 读回它，`border_width_of` 返回最宽的一边。
- **布线（C 垫片）**：`set` op `18`，`a` = 最宽边框 × 100（取整，仅为兼容），载荷为一行以 TAB 分隔的 UTF-8（行格式 `v2`，19 个字段加 family）：
  `v2 \t color \t background \t border \t size100 \t weight \t align \t radius100 \t opacity1000 \t bt100 \t br100 \t bb100 \t bl100 \t pt100 \t pr100 \t pb100 \t pl100 \t clip \t scroll_x \t family`。
  颜色字段为 8 位小写十六进制 `rrggbbaa` 或 `-`（未设置）；`size100` 为 `font_size × 100`（0 = 默认），`weight` 为 400..700（0 = 默认），
  `align` 为 `-1` 未设置 / `0` start / `1` center / `2` end，`radius100`、`opacity1000`、`bt100..bl100`（边框上右下左）、`pt100..pl100`（内边距上右下左）为定点整数，
  `clip`/`scroll_x` 为 0/1，`family` 为字体名（可为空，放在最后）。
  op `19`（设置测量字体）：`a` = `size × 100`（0 = 默认）、`b` = weight，载荷为 family；之后的 `measure` 用该字体，
  `desktop/common` 在每次样式化测量后用 `a = 0, b = 0` 复位。解析失败/未知节点返回 -1。
- 主题令牌：`ThemePalette`（`surface`、`card`、`text`、`muted`、`border`、`accent`、`on_accent`、`danger`、`on_danger`、`input`）由
  `ThemePalette::of(Theme)` 给出，`Runtime::palette()`/`Runtime::theme()`/`Runtime::is_dark()` 在绑定内读取时订阅系统主题；`ThemeChanged` 事件
  只重新运行这些绑定（`bind_visual_style`），不再请求整树提交，所以切换浅色/深色只产生 `SetVisualStyle` 补丁。
- 各后端的映射与已知限制见 `docs/platform-hosts.md`（GTK：每个控件一个带作用域的 `GtkCssProvider`；AppKit：层背板视图、`NSFont`、
  属性化按钮标题；Win32：`HFONT`/`HBRUSH` 管理、`WM_CTLCOLOR*`、按钮自绘、容器背景/边框/圆角由宿主窗口绘制，不透明度为近似）。

## 控件、菜单与快捷键（v6）

**Image**。`image(id, source, fit~)`；没有 `style.width/height` 时尺寸是图片自身的像素尺寸（保持纵横比：只给一边时另一边按比例）。
核心**不解码**，只读 PNG/JPEG 头（`image_dimensions`）得到固有尺寸，所以布局在所有目标（含 JavaScript）上一致；
读不出头的数据固有尺寸为 0×0。解码用各平台自带的解码器，**不引入第三方 C 依赖**：GTK 用 GdkPixbuf
（`GdkPixbufLoader`；有 HiDPI 时用 cairo surface 保持清晰）、AppKit 用 ImageIO（`NSImage initWithData:`，
`NSView` 的 `drawRect:` 按 `fit` 绘制）、Win32 用 GDI+ 平面 API（运行时 `LoadLibrary("gdiplus.dll")`，无导入库）。
视觉样式：背景、边框、圆角（GTK CSS；Win32 圆角裁剪）对图片有效；Win32 不对图片应用 `opacity`。

**Select / Progress / Slider**。`select(id, options, selected~)`、`progress(id, value~, indeterminate~)`、
`slider(id, value~, min~, max~, step~)`；构造函数会夹/吸附数值（进度夹到 `0..1`；滑块吸附到 `step`，不超过 `max`）。
原生控件：GTK `GtkComboBoxText`/`GtkProgressBar`/`GtkScale`；AppKit `NSPopUpButton`/`NSProgressIndicator`/`NSSlider`；
Win32 `COMBOBOX`（`CBS_DROPDOWNLIST`）/`msctls_progress32`/`msctls_trackbar32`。
Win32 没有 visual style manifest，所以 `indeterminate` 的进度条由线程定时器来回扫动，外观是经典风格。
滑块在垫片层只有整数位置 `0..=ticks`（`slider_ticks`：有 `step` 时为 `(max-min)/step`，否则 10000），
`desktop/common` 的 `NativeHost` 负责值与位置的互换，所以三个垫片完全一样。`select` 与 `slider` 可聚焦。
这些控件的核心侧 API：`Runtime::bind_options/bind_selected/bind_value/bind_indeterminate/bind_range/bind_image/bind_image_fit/bind_context_menu`。

**右键菜单**。`Element::with_menu(items)` 或构造函数的 `menu~`；条目 ID 在窗口内唯一（与菜单栏条目一起检查）。
GTK：顶层窗口上一个捕获阶段的 `GtkGestureMultiPress`（按钮 3）按命中的最小带菜单节点弹出常驻 `GtkMenu`（也抢在按钮/输入框之前）；
AppKit：`NSView.menu`（容器用其装饰视图，仅在空白处接收右键）；Win32：`WM_CONTEXTMENU` + `TrackPopupMenu`（`EDIT` 被子类化以覆盖自带菜单）。
`shortcut` 字段只是**显示**（GTK `GtkAccelLabel`、AppKit 键等价、Win32 `\tCtrl+X`）。

**键盘快捷键**。`Window.shortcuts : Array[Shortcut]`（`Shortcut::new(id, key, mods~)` 或 `shortcut(id, "Mod+Shift+S")`）。
各宿主本来就把“带 Ctrl/Alt/Cmd 的按键 + Escape/Enter/F1..F12”报告为 `KeyPressed(key, mods)`（GTK `key-press-event`、
AppKit `NSEvent` 键盘事件、Win32 `WM_KEYDOWN`，都在控件处理之前，因此焦点在输入框里也有效）。运行器拿这个事件匹配**当前激活窗口**
的快捷键并交付 `ShortcutActivated(id)`，所以匹配规则只在核心里写一次：`Primary` 匹配 Ctrl 或（宿主把 Cmd 报告为 primary 时）Cmd，
其他修饰键必须精确相同。快捷键必须带 Ctrl/Alt/Meta/Mod（或是 `Escape`/`Enter`/`F1..F12`），`Tab` 不允许；非法声明由
`validate_windows` 以 `InvalidShortcut` 拒绝。窗口菜单项的 `shortcut` 由宿主菜单自己处理，不要和声明的快捷键用同一组合。

## 视口、缩放、文本测量与布局

- `viewport() -> (w, h)` / `window_viewport(win_id) -> (w, h)`：内容区**逻辑**像素。布局始终在逻辑像素中进行。
- `scale_percent() -> Int32` / `window_scale_percent(win_id) -> Int32`：窗口当前的显示缩放百分比（100、125、150、200…，默认 100）。
  GTK 与 AppKit 的工具包自己按比例绘制，宿主只需报告；Win32 不会，宿主自己把逻辑像素乘以该值。
  缩放变化通过 `Resized`/`WindowResized` 通知；运行器此时丢弃该窗口的测量缓存并**重新发送该窗口全部帧**。
- `theme() -> Theme`：系统当前的浅色/深色外观（默认 `Light`），启动时同步到 `Runtime::theme()`。
- `measure(kind, text, max_width) -> (w, h)`：返回某类控件在至多 `max_width` 逻辑像素宽
  （0 = 不限）下对 `text` 的偏好尺寸，用平台自己的文本引擎（GTK 用 GTK/Pango，AppKit 用单元格度量，
  Win32 用 GDI `DrawText`；不是 DirectWrite）。只有 `label` 会换行；`input` 的文本不影响尺寸
  （核心总是传空文本）。默认实现是确定性的 `estimate_metrics`（`MemoryHost` 使用它）。带非默认字体的控件改用 `measure_styled`（见“视觉样式”）。
  运行器按 (kind, text, 宽度) 缓存，能放进一行的文本在更宽的宽度下复用无约束的测量结果。
- 布局由 `core.layout_with`（以及运行器 `Placer` 维护的持久 `TaffyTree`）委托纯 MoonBit `taffy/` 引擎完成：
  完整支持 CSS Block、Flexbox（含多行 `flex-wrap`）、CSS Grid（轨道模板、`fr`/百分比/`minmax`/`repeat`/跨轨/自动流）、
  绝对/固定/相对定位（`position` + `inset`）、`margin`/`padding`/`border`/`gap`、`box-sizing`、`aspect-ratio` 与 `display: None`。
  `core.grid` 与 `core.block` 构造器向宿主发送 `kind_column`（逻辑容器，无需新的原生控件种类，宿主协议保持 v4 兼容）。
  `row` 默认 `FlexDirection::Row`，`column`/`scroll` 默认 `FlexDirection::Column`。叶子控件（按钮、复选框、开关、多行输入）的最小宽度为其测量宽度，标签与单行输入可在主轴收缩至 0 并按可用宽度换行。
- `scroll`：默认 `overflow-y: scroll`，其直接 flex 子项不缩小（`flex_shrink = 0`）；它的帧通过 Taffy 的 `scrollable_overflow_rect` 报告完整 `content_width`/`content_height`，其后代的坐标相对该容器的内容原点。
- `place(Array[Frame]) -> Bool`：摆放**发生变化**的帧（挂载与缩放变化时为全部）。宿主不做自己的布局；
  Win32 把两条边分别换算成物理像素，使相邻帧在非整数缩放下仍然相接。
- 运行器在挂载、视口/缩放变化以及每个非空批次或样式变更之后重新布局，只把与上次不同的帧交给 `place`。

## 线程与生命周期

- 所有 `Host` 方法只在 UI 线程上被串行调用；应用事件处理器也跑在这个线程上。
  耗时的 CPU 处理会阻塞界面（核心没有独立引擎线程，见 `docs/architecture.md`）。
- **唯一的例外是 `luna_<os>_wakeup()`**：它可以从任意线程调用（`core/async` 的 I/O 等待线程），只操作垫片内部的
  线程安全状态，不触碰 MoonBit 内存。其余每个垫片函数仍然只能在 UI 线程调用。
- 异步模式：`core.Session` 不阻塞地驱动同一个 `Host`（`try_next_event` 取尽已有事件）；谁来等待由外部事件循环决定
  （`docs/architecture.md` 第 5.2 节）。同步的 `core.run` 与 `next_event` 保持不变。
- 每个进程目前只能打开一个宿主实例，但一个宿主可通过 `OpenWindow`/`CloseWindow` 管理多个窗口。
- `close()` 释放原生资源，可重复调用。`core.run` 在任何返回路径上都会先关闭宿主。

## 原生垫片 ABI（三个后端共用）

每个后端的 C 文件导出同名同签名的一组函数，仅前缀不同（`luna_gtk_*`、
`luna_macos_*`、`luna_windows_*`）。MoonBit 侧的 `*.mbt` 把它们适配为 `Host`。

| 函数 | 说明 |
| --- | --- |
| `open() -> 0 或 -1` | 打开宿主与主窗口（window 0）；缺少运行库/显示/不在对应系统上返回 -1。 |
| `create(id, parent, index, kind, utf8, len)` | kind 编码：1 column，2 label，3 button，4 row，5 input，6 scroll，7 checkbox，8 toggle，9 textarea。`parent <= 0` 为窗口 `-parent` 的根。失败 -1。 |
| `text(id, utf8, len)` / `remove(id)` | 对应 `SetText` / `Remove`。失败 -1。 |
| `set(op, id, a, b, utf8, len)` | `op` 1 checked、2 enabled、3 focus、4 selection、5 scroll-to、6 cursor（0..7）、7 open-window、8 close-window、9 set-title、10 set-icon（RGBA 字节）、11 set-menu（行序列化）、12 set-clipboard、13 read-clipboard、14 open-file-dialog、15 save-file-dialog、16 message-dialog、17 set-window-size（`a`/`b` 为宽/高，逻辑像素）、18 set-visual-style（`a` = 边框宽 ×100，载荷见“视觉样式”）、19 set-measure-font（`a` = 字号 ×100，`b` = 字重，载荷为字体族）。**v8 新增**：29 set-interactive（`a` = 位集合 1 click、2 double-click、4 hover、8 press、16 drag，`0` 关闭；仅 column/row/scroll/label/image，其余、未知位、负数返回 -1）、30 set-placeholder（载荷为文本，仅 input）、31 set-password（`a` = 1 显示圆点，仅 input）、32 open-external（载荷为目标，`id`/`a`/`b` 不用；后端校验失败返回 -1，不执行任何动作）。**v9 新增**：33 set-tray、34 set-tray-icon、35 remove-tray、36 notify（载荷见“系统托盘与桌面通知（v9）”）。**v10 新增**：37 set-focusable（`a` = 1/0，仅 column/row/scroll/label/image）、38 blur、39 set-timer（`id` = tag，`a` = 延迟毫秒，一次性，到期报告事件 kind 30）、40 focus-window、41 set-window-min-size / 42 set-window-max-size（`id` = 窗口，`a`×`b` = 内容区逻辑像素，`0` = 不限制）、43 set-window-position（`a`,`b` = 左上角逻辑屏幕坐标）、44 center-window、45 set-always-on-top（`a` = 1/0）。失败 -1。 |
| `next() -> int` | 阻塞取事件，返回事件种类：0 关闭，1 缩放（`event_id` 为窗口 ID），2 按下，3 文本，4 Toggled，5 焦点，6 选区，7 滚动，8 按键，9 组字，10 关闭请求，11 激活，12 主题变化，13 菜单项，14 剪贴板读取，15 对话框结果，16 选项，17 值，18 图片已解码；**v8**：19 Clicked、20 DoubleClicked、21 PointerEntered、22 PointerExited、23 PointerDown、24 PointerUp、25 Submitted（均以 `event_id` 为节点），26 FilesDropped（`event_id` 为窗口，`event_text` 是以 `\n` 分隔的绝对路径），27 PointerDragged（`event_id` 为节点，`a`/`b` 为 dx/dy，逻辑像素）；**v9**：28 TrayActivated（无节点）；**v10**：29 WindowMoved（`event_id` 为窗口，`a`/`b` 为 x/y）、30 TimerFired（`event_id` 为 tag）。 |
| `event_id()` / `event_a()` / `event_b()` / `event_text_len()` / `event_text_byte(i)` | 配合 `next()` 读取上一事件载荷与文本字节。 |
| `width()` / `height()` / `scale()` / `metric(win_id, kind)` | 窗口逻辑视口、缩放百分比与系统主题（`metric` kind：0 宽，1 高，2 缩放，3 深色 0/1；**v10**：4 窗口 x，5 窗口 y，6 主屏工作区宽，7 主屏工作区高，逻辑像素）。 |
| `set(op, id, a, b, bytes, len)`（v6 新增 op） | 20 set-image（`a=-1` 清空；`a,b>0` 为 RGBA8 宽高；否则载荷是编码文件）、21 set-image-fit（0 contain、1 cover、2 fill、3 original）、22 set-options（载荷为用 `\n` 连接的选项，`a` = 个数）、23 set-selected、24 set-progress（`a` = 值×10000，`b` = 不确定）、25 set-slider-ticks（`a` = 最大位置）、26 set-slider-position、27 set-context-menu（载荷同菜单栏条目行，无 `M` 行；空 = 清除）、28 move（`a` = 父节点，`b` = 新下标）。元素 kind 10 image、11 select、12 progress、13 slider；事件 kind 16 option-selected（`a` = 下标）、17 value-changed（`a` = 位置）、18 image-decoded（`a`,`b` = 宽高，`0,0` 失败）。 |
| `frame(id,x,y,w,h,cw,ch)` | 摆放（逻辑像素；Win32 在内部按窗口缩放换算）；`cw/ch` 是 `scroll` 的内容尺寸，其他控件传宽高。 |
| `measure(kind,utf8,len,max_width)` / `measure_height()` | 偏好宽度（逻辑像素，失败 -1）；随后读取高度。 |
| `close()` | 释放。 |
| `poll(timeout_ms) -> int` | **异步轮询扩展（加性，协议版本与既有 ABI 不变）。** 单步泵本地事件循环：`0` 绝不阻塞，负数一直等到有事件或 `wakeup`，正数最多等这么多毫秒；返回 1 表示 `try_next` 有事件可取，0 表示没有，负数表示失败。唤醒（`wakeup`）发生在 `poll` 之前也会使下一次 `poll` 立即返回。 |
| `try_next() -> int` | 不阻塞地取下一个事件（返回种类，载荷用 `event_*` 读取），没有则 -1。`next()` 就是 `while (!ready) poll(-1)` 再 `try_next()`。 |
| `wakeup()` | **可从任意线程调用**，不触碰 MoonBit 内存。使阻塞中的 `poll` 返回；未在 `poll` 中时让下一次 `poll` 立即返回（不丢唤醒）。 |
| `loop_init() -> 0 或 -1` / `loop_terminate()` | 建立 / 释放唤醒原语（Linux：GLib 主上下文；macOS：唤醒状态；Windows：`HWND_MESSAGE` 隐藏窗口）。在 UI 线程上调用；`loop_init` 可早于 `open()`。 |

C 垫片负责：UTF-8 ↔ 平台字符串、事件排队、本地控件的创建与销毁、绝对定位。
它不含任何应用或布局逻辑。

MoonBit 侧：`Shim` trait 新增带默认实现的 `poll`/`try_next`；`Host` 新增带默认实现（`None`）的 `try_next_event`；
每个后端提供 `ExternalEventLoop` 实现（`GtkLoop`、`MacLoop`、`WinLoop`）与 `run_app`。

## 参考宿主与测试用宿主

- `core.MemoryHost`：无界面的参考实现，强制与原生宿主相同的规则（含新补丁的校验），记录每个批次和摆放，
  支持脚本化事件（`push_event`、`push_resize`、`push_scale`、`type_text`、`toggle`、`press_key`、`user_select`、
  `user_focus`、`user_scroll`、`compose`）以及状态查询（`checked_of`、`enabled_of`、`focused_id`、`selection_of`、`scroll_of`）。同一份应用在任何机器、
  包括 JavaScript 目标上都可以用它测试。
- `core.TracingHost[H]`：包装任意宿主，把批次、帧、事件、视口、关闭按稳定格式打印成
  `luna: ...` 行（`launch` 在带 `--trace` 参数时启用）。端到端脚本用这些行断言核心与后端的交互。

## 自定义宿主迁移

0.6.0（协议 v10，键盘焦点、覆盖层与窗口管理）：`Patch` 新增 `SetFocusable`、`Blur`、`SetTimer`、`FocusWindow`、`SetWindowConstraints`、`SetWindowPosition`、`CenterWindow`、`SetAlwaysOnTop`，
`Event` 新增 `WindowMoved`、`TimerFired`、`WindowGeometry`、`Focused`、`Blurred`、`KeyDown`（宿主与应用的 `match` 需要补全；后四个由运行器合成，宿主从不产生）；`Host` 新增带默认实现的
`window_position`（默认 `(0, 0)`）与 `screen_size`（默认 `(0, 0)`）；`Window` 新增 `options`、`Element` 新增 `focusable`/`focus_style`（构造函数与 `{ ..e, … }` 不受影响，手写完整字面量需要补默认值）；
`KeyPressed` 现在还会带导航键名；`core.protocol_version` 为 10，旧宿主得到 `ProtocolMismatch`。C 垫片 `set` 新增 op 37–45，事件新增 kind 29/30，`metric` 新增 kind 4–7（不改变既有函数）；
`desktop/common` 的 `NativeHost` 已映射。不支持窗口管理的宿主可以对窗口命令直接返回成功并忽略，`SetTimer` 则必须实现（tooltip 依赖它）。
覆盖层不需要任何宿主代码。

0.5.0（协议 v9，系统托盘与通知）：`Patch` 新增 `SetTray(TraySpec)`、`RemoveTray`、`Notify(String, String)`，`Event` 新增 `TrayActivated`（宿主与应用的 `match` 需要补全）；`core.protocol_version` 为 9，旧宿主得到 `ProtocolMismatch`。
C 垫片 `set` 新增 op 33–36，事件新增 kind 28；`desktop/common` 的 `NativeHost` 已映射。没有托盘的宿主可以对 `SetTray`/`RemoveTray`/`Notify` 直接返回成功并忽略。

0.5.0（协议 v8，指针交互）：`Patch` 新增 `SetInteractive`、`SetPlaceholder`、`SetPassword`、`OpenExternal`；`Event` 新增 `Clicked`、`DoubleClicked`、`PointerEntered`、`PointerExited`、`PointerDown`、`PointerUp`、`PointerDragged`、`Submitted`、`FilesDropped`
（宿主与应用的 `match` 需要补全）；`Ext` 新增交互与输入字段（用构造函数或 `{ ..e, … }` 的代码不受影响，手写完整字面量需要补 `default_ext` 的新字段）；`core.protocol_version` 为 8，旧宿主得到 `ProtocolMismatch`。
C 垫片 `set` 新增 op 29–32，事件新增 kind 19–26（Wave 2A：再加 kind 27 `PointerDragged` 与 `set-interactive` 的位 16；不改变既有函数）；`desktop/common` 的 `NativeHost` 已映射并在 `OpenExternal` 上再做一次安全校验。
`MemoryHost` 新增 `hover`/`press`/`click`/`double_click`/`submit`/`drop_files` 等模拟助手与 `interactive_of`、`placeholder_of`、`password_of`、`external_opens` 等查询；`TracingHost` 打印新补丁与事件。

0.4（协议 v6，控件与 `Move`）：`Patch` 新增 `Move`、`SetImage`、`SetImageFit`、`SetOptions`、`SetSelected`、`SetProgress`、`SetRange`、`SetValue`、`SetContextMenu`
（宿主的 `match` 需要补全）；`Event` 新增 `OptionSelected`、`ValueChanged`、`ImageDecoded`、`ShortcutActivated`；`Element` 新增 `ext` 字段
（用 `{ ..e, … }` 或构造函数的代码不受影响，手写完整字面量需要补 `ext: default_ext`）；`Window` 新增 `shortcuts`；`TreeError` 新增 `InvalidWidget`、`InvalidShortcut`；
`Create` 现在在所有宿主上接受 `0 ≤ index ≤ 子节点数`；keyed 重排不再重建节点而是 `Move`。C 垫片 `create` 的 kind 扩到 13，`set` 增加 op 20–28，
事件增加 kind 16–18（不改变既有函数）；`MemoryHost` 新增 `pick_option`、`slide_to`、`choose_context_item` 与 `serial_of`/`children_of`/`image_of`/`options_of`/`selected_of`/`progress_of`/`slider_of`/`context_menu_of`。

0.4.1（协议 v7，盒子度量）：`Patch::SetVisualStyle` 的第三个字段由 `Double`（统一边框宽度）改为 `VisualBox`（逐边边框、叶子文本内边距、`clip`、`scroll_x`），
宿主的 `match` 需要改写（旧宽度是 `box.border.max_side()`）；`Style::visual_state` 与 `Style::is_visually_plain` 现在要传元素 kind；`core.protocol_version` 为 7，旧宿主会得到 `ProtocolMismatch`；
C 垫片 op 18 的载荷行从 `v1` 升到 `v2`（见上，`desktop/common` 的 `encode_visual(visual, box)` 已映射，使用它的后端只需解析新字段）；
`MemoryHost` 新增 `box_of`，`TracingHost` 的 `set-visual` 行在逐边边框不等、有内边距、`clip`、`scroll_x` 时追加 ` border-sides=t,r,b,l`、` padding=…`、` clip`、` scroll-x`（普通统一边框的行不变）。

0.4（协议 v5，视觉样式）：`Patch` 新增 `SetVisualStyle(id, VisualStyle, border_width)`（宿主的 `match` 需要补全）；`Style` 新增 `visual` 字段（用
`{ ..Style::new(), … }` 构造的代码不受影响）；`Host` 新增带默认实现的 `measure_styled`；C 垫片 `set` 新增 op 18/19（不改变既有函数）；
`desktop/common` 的 `NativeHost` 已映射，使用它的后端只需在 C 里实现这两个 op；`TracingHost` 打印 `set-visual` 行。`MemoryHost::apply` 会拒绝不合法的
`SetVisualStyle`（未规范化的值、负宽度、未知节点）。应用侧：`TextAlign` 仍是 Taffy 的块布局关键字，视觉文本对齐是新的 `TextAlignment`。
0.3（异步 I/O，协议版本仍为 4）：`Host::try_next_event`、`Shim::poll`/`try_next` 带默认实现，现有自定义宿主与垫片无需改动即可编译；
需要异步模式的宿主实现 `try_next_event`（`MemoryHost` 已实现）。C 垫片新增 `poll`/`try_next`/`wakeup`/`loop_init`/`loop_terminate`
（不改变既有函数）。`core.run` 的行为不变，但其实现现在是 `core.Session` 之上的薄层。
破坏性变化见 `CHANGELOG.md`。0.3（协议 v4）：`Element` 新增 `cursor` 字段；`Patch`、`Event` 与 `TreeError` 增加桌面集成变体；
`Host` 新增带默认实现的 `window_viewport`/`window_scale_percent`/`theme`；`App` 新增带默认实现的 `windows()`；
C 垫片 ABI 新增 `luna_<os>_metric(win_id, kind)` 并扩展 `set` opcode（6–16）与事件种类（10–15）；窗口关闭改为先发 `CloseRequested(win_id)`。
0.3（协议 v3）：`Patch` 与 `Event` 各增加变体（宿主的 `match` 需要补全），
C 垫片 ABI 改为类型化（`next()` 返回事件种类，`frame` 多两个内容尺寸参数，新增 `set`/`event_*`）；
三个后端现在只实现 `desktop/common` 的 `Shim` trait，`Host` 由 `NativeHost[S]` 提供，入口是 `open_host()`。
0.3（协议 v2）：`Element.size` 变为 `style`，`Frame` 增加内容尺寸，
`place` 只收到变化的帧，宿主新增 `scale_percent`/`measure`（均有默认实现）。
0.2：`Element` 新增 `size`；`run_counter`/`Counter` 被 `App` + `run` 取代；`next_event` 返回 `Event`。
