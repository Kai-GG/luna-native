# 测试与 CI（Testing）

三层测试，由下到上：

1. **核心与示例单元测试（无界面，native 与 JS 两个目标）**
   `moon test core examples/counter examples/async_io --target native` 和 `--target js`（`examples/async_io` 的异步任务测试只在 native 编译）。
   注意 `moon test core examples` 只会测试 `core`：`examples` 不是包，必须写 `examples/<包名>`。覆盖：补丁与 diff
   （含重排、换父节点、kind 变化、`SetChecked`/`SetEnabled`）、树校验、布局（固定尺寸与夹逼、`scroll`）、信号与“一事件一提交”、
   Tab 焦点遍历（跳过禁用控件）、`Runtime` 的 `focus/select/scroll_to` 命令、
   受控输入不回显、被拒绝批次/摆放/协议版本/非法树的错误路径、`MemoryHost` 的协议规则、
   `TracingHost` 的输出格式，以及示例应用在 `MemoryHost` 上的完整交互（含 CJK 与非 BMP 文本）；
   **异步运行器的核心部分**：`Session`（`start`/`handle_event`/`flush`/`pump`/`finish`，含任务在事件之间改信号、命令、`quit`、
   主机拒绝、`Closed`）、`Runtime::on_wake` 的“干净→脏”触发次数、`MemoryHost::try_next_event`；`examples/async_io` 在 `MemoryHost` 上的完整异步流程。
1b. **异步 I/O 与事件循环（native）**
   - `desktop/common`：`LoopSignal`（先通知后等待不丢失、`clear`、`after_poll`）与 `run_async`（任务在无宿主事件时改信号 → 提交；
     宿主事件由 `LoopSignal` 通知；应用结束/出错时取消任务；启动即退出）。无需显示。
   - `examples/async_io`（native）：`@fs` 文件往返、127.0.0.1 上的 `@http` 服务端与客户端（CI 不访问外网）、定时器被取消后 `defer` 运行、
     `selftest` 任务驱动 `Session` 直到退出。
1c. **细粒度响应式（native 与 JS，无需显示）**
   - `core/graph_wbtest.mbt`：`Signal`/`Memo`/`Effect`/`batch`/`untrack`/`peek`、菱形依赖单次求值与相等短路、动态依赖切换、
     `Owner` 嵌套释放与 `on_cleanup` 顺序、环路与重入（有界、不死循环）、宽扇出/深链压力与干净拆除。
   - `core/bindings_wbtest.mbt` / `core/dynamic_wbtest.mbt`：在 `MemoryHost`/`TracingHost` 上证明 1,000 节点树里改一个绑定文本只产生一个 `SetText`
     （`Session::stats()` 里 `view_evals`/`full_commits`/`taffy_nodes_synced` 不动），样式绑定经 Taffy 局部重排，同一事件内多次写入合并，
     相互抵消的写入什么也不发，增量后的布局等于从零布局；`show`/`for_each` 的挂载、卸载、重排、重复 key、非法区域，以及会话结束时释放全部作用域。
   - `core/resource_wbtest.mbt`（可移植）与 `core/resource_async_wbtest.mbt`（native，真实 `core/async` 任务）：快速换源时取消过期请求，
     释放所有者时取消且迟到结果被丢弃。
   - `taffy/rounding_incremental_test.mbt`：随机编辑序列下增量取整与整树取整逐节点相同。
   - 迁移后的 `examples/counter`、`examples/async_io` 沿用原有端到端脚本和轨迹断言。
1c'. **视觉样式（native 与 JS，无需显示；`core/visual_wbtest.mbt`）**
   - 颜色（十六进制/格式化/夹取）、字重、`VisualStyle::normalize`、`FontSpec`、边框宽度规则（颜色与布局宽度不重复计算）、`layout_eq`、`ThemePalette`；
     `mount`/`diff_node` 产生的 `SetVisualStyle` 补丁；
   - **增量证明**（`bind_visual_style` 与带视觉部分的 `bind_style`）：`view_evals == 1`、`full_commits == 0`，**纯视觉变化**（颜色/背景/边框色/圆角/不透明度/对齐）
     只产生一个补丁，且 `SessionStats.layouts`、`measure_calls`、Taffy 摆放次数都不动；
   - **文本度量属性**（`font_size`/`font_weight`/`font_family`）使 Taffy 节点失效、用 `measure_styled` 以新字体重新测量并改变测得尺寸、换行高度随字号变化；
   - 浅色/深色切换（`Event::ThemeChanged` → `rt.theme()`/`palette()`）只重新运行读取主题的绑定；`MemoryHost` 对非法 `SetVisualStyle` 的拒绝、
     协议版本 5、`set-visual` 轨迹行、重新挂载。
1d. **TSX 编译器（native 与 JS，无需显示；`moon test tsx examples/tsx_todo tests/tsx_fixtures`，两个目标都跑）**
   - `tsx/*_wbtest.mbt`：lexer（字符串/模板/数字/ASI、行列以字符计）、parser（JSX 空白与实体、属性、片段、顶层项）、
     翻译器（TS → MoonBit 的表达式与类型）、样式降级表（flex/大小/间距/定位/Grid 轨道与放置、响应式拆分为静态骨架 + `bind_style`/`bind_visual_style`、**视觉属性**：颜色字面量的全部写法、`palette()`/`isDark()` 主题助手、与 `...base` 合并、错误信息）、
     **诊断的精确 `file:line:col`**（标签不匹配/未闭合、未知元素/prop/样式属性、非法值、`Show`/`For` 结构、缺少 `return`、未结束的字符串/模板、
     表达式里的 JSX、未调用的 setter、重复 `id`、缺少必需 prop、递归组件、根不是 `Window`、**视觉样式的非法颜色/`textAlign`/`fontWeight`/`opacity`/`fontSize`/`borderRadius`**）、codegen 黄金输出（静态 vs 响应式、`Show`/`For`、组件组合、ID 不相交、`--package` 别名）与 CLI（参数、退出路径、输出文件名）。
   - `examples/tsx_todo/app_wbtest.mbt`（含“行只追加”的批次回放、卡片/字体/按钮样式的挂载补丁、**浅色→深色切换只产生 `set-visual` 补丁且 `layouts`/`measure_calls` 不动**）与 `tests/tsx_fixtures/gallery_wbtest.mbt`（含静态与响应式视觉属性、字号变化重排、颜色变化不重排、主题助手）：编译器的输出被真实地 `moon check`/`moon test`，
     在 `MemoryHost` 上无界面运行；断言 `Session::stats`：`view_evals == 1`、`full_commits == 0`，更新只出现在 `binding_*` 里。
   - **模块符号隔离与响应式右键菜单**：`tsx/modules_wbtest.mbt`（私有与导入的助手函数/常量按文件改名、两个文件各有同名私有名、同名文件在不同目录时的前缀、`as` 改名、局部遮蔽、对象简写、
     未导出/不存在/重名/改名后冲突的 `file:line:col` 诊断、生成名稳定且与 `--check` 一致）；`tsx/ctxmenu_wbtest.mbt`（静态菜单仍是构造函数参数、响应式条目降为 `bind_context_menu`、括号与嵌套三元的解析与诊断）；
     `tests/tsx_fixtures/ctxmenu.luna.tsx` + `ctxmenu_wbtest.mbt`：编译后的菜单在 `MemoryHost` 上随信号变化只发一个 `SetContextMenu` 补丁，`view_evals == 1`、`full_commits == 0`，内容不变时什么也不发。
   - CI 另外运行 `luna-tsx --check` 证明提交的 `.gen.mbt` 与编译器输出逐字节相同，并以 `sh tests/tsx-warnings.sh` 保证 TSX 相关包在 native 与 JS 上零警告。
2. **后端白盒测试（需要显示）**
   `desktop/gtk` 的白盒测试在 Xvfb 中创建真实 GTK 窗口：挂载、原生点击、子树替换、事件丢弃、
   Unicode、输入框编辑事件、复选框/开关/多行输入/滚动容器的创建、状态与事件。`NO_AT_BRIDGE=1 xvfb-run -a moon test --target native`（含 `net/` 测试；JS 目标同样全部通过）。`desktop/gtk/visual_wbtest.mbt` 读回真实 GTK 控件（含多行输入、复选框、开关）：颜色/背景/边框/字号/字重/不透明度/对齐，容器装饰盒，300 次重新样式化与 50 次重挂载后 `GtkCssProvider` 不增长，样式化测量随字号变化。
   `desktop/gtk/loop_wbtest.mbt` 用真实的 GTK/GLib 循环验证 `ExternalEventLoop` 契约：`poll(Some(0))` 不阻塞、`Some(t)` 约等待 `t` ms、
   `wakeup` 先于 `poll(None)`（含 `loop_init` 之前）不丢失、外部线程（`luna_gtk_test_wake_later`）唤醒阻塞中的 `poll(None)`/`poll(Some(t))`、
   大量并发唤醒不卡死、原生队列事件让 `poll` 返回 1 且 `try_next` 不阻塞；以及真实的异步 I/O 与 GUI 并发：定时器在处理点击时触发、
   `@fs` 更新 UI、127.0.0.1 `@http` 完成后更新 UI 且窗口可点击、应用退出/关闭窗口/任务出错时取消后台任务（`defer` 运行）、
   200 个并发 1 ms 睡眠任务不饿死 GUI 事件。注意同一测试二进制里的所有 `async test` 共享一个异步事件循环，所以外部循环在 `fn init` 里注册一次。
3. **端到端：同一个示例应用 + 原生输入 + 轨迹断言**
   应用以 `--trace` 启动，向 stdout 输出 `luna: ...` 行（见 `host-protocol.md`），
   脚本驱动真实窗口并同时检查原生控件状态与轨迹：

   端到端脚本从轨迹里读取布局帧（因为文本由各平台自己测量，帧不再是写死的数字），
   用它们计算点击位置，并与原生控件的实际矩形比较。`gtk-app.sh` 会在末尾用 `GDK_SCALE=2` 再跑一遍
   （HiDPI），`windows-app.ps1` 会在末尾用 `LUNA_FORCE_SCALE=150` 再跑一遍（Win32 对缩放的覆盖，
   不是真实的高 DPI 显示器）。这两个“再跑一遍”写在脚本里，工作流不必改动。

   | 平台 | 脚本 | 驱动方式 | 检查 |
   | --- | --- | --- | --- |
   | Linux | `tests/gtk-app.sh` | xdotool（X11 XTEST 鼠标与键盘）、`windowsize`、`tests/x11-close.py`（发送 `WM_DELETE_WINDOW`） | 点击按钮、键入、复选框与开关（禁用按钮不再响应）、Ctrl+R/Escape/Tab 与焦点移动、多行键入与回车、dead key 输入法组字、滚轮滚动、视口变化；**桌面集成**：原生菜单栏点击、剪贴板读写往返、次级窗口打开/交互/跨窗口改主标题/关闭、原生消息框确认与保存文件对话框取消、图标/光标补丁、关闭拦截（`cancel_close`）后再次关闭；`GDK_SCALE=2 GTK_THEME=Adwaita:dark` 下再跑一遍验证缩放 200 与深色主题 |
   | macOS | `tests/macos-app.sh` | System Events（点击按钮/菜单栏项、设置焦点、调整窗口大小、关闭）+ CGEvent（OS 级鼠标点击、滚轮与 Unicode 键入） | 按钮原生尺寸与轨迹帧一致（≤2 点）、CGEvent 点击、ASCII/CJK/非 BMP 键入、复选框与开关、禁用状态、多行键入、Escape/Tab/Cmd+R、CGEvent 滚轮、缩放；**桌面集成**：原生 macOS 菜单栏点击、剪贴板读写、次级窗口打开/交互/改主窗口标题/关闭、`NSAlert` 弹窗确认、图标/光标/主题上报、关闭拦截后再次关闭 |
   | Windows | `tests/windows-app.ps1` | 窗口消息：`BM_CLICK`、`WM_SETTEXT`、`EM_REPLACESEL`、`WM_COMMAND`、`MoveWindow`、`WM_CLOSE` | 原生控件文本、原生控件矩形与轨迹帧逐像素一致（100% 与强制 150% 两遍）、复选框/开关/禁用/多行/Escape/Tab/`WM_VSCROLL`；**桌面集成**：`WM_GETICON` 图标与 `GetMenu` 菜单栏检查、菜单命令、剪贴板读写、次级窗口打开/交互/改主标题/关闭、`MessageBoxW` 弹窗确认、主题与光标上报、关闭拦截后再次关闭 |
   | Linux | `tests/gtk-tsx.sh` | xdotool：键入、点击、勾选、删除、菜单栏、Escape、`windowsize`、`tests/x11-close.py`、`tests/xwd_pixels.py`（`xwd` 取像素）；示例 `cmd/tsx_todo` | 由 TSX 编译出的待办应用：键入启用 Add、新增一行只创建一个带动态 ID 的行并更新统计、勾选/过滤/删除只产生局部补丁、菜单“Clear completed”、Escape 清空草稿，且每个静态元素恰好创建一次（没有整树重建）；应用自己的 `todos: ...` 副作用行也被断言。**视觉样式**：`set-visual` 轨迹行，以及从 X 服务器读回的**真实像素**（表面色、白色卡片、卡片边框、强调色按钮、圆角处露出表面色），并在 `GTK_THEME=Adwaita:dark` 下再启动一次验证深色调色板与像素（CI 设 `LUNA_REQUIRE_PIXELS=1`，缺少 `xwd` 即失败） |
   | macOS | `tests/macos-tsx.sh` | System Events + CGEvent；示例 `cmd/tsx_todo_macos` | 同上（AX 点击按钮/复选框/菜单项，设置焦点后键入）；**视觉样式**：`set-visual` 轨迹行与 `LUNA_VISUAL_READBACK=1` 的 AppKit 读回（`NSFont` 磅值、图层、`alphaValue`），并经 System Events 真正切换系统外观验证 `ThemeChanged` → 只有 `set-visual` 补丁（机器拒绝改外观时跳过并告警） |
   | Windows | `tests/windows-tsx.ps1` | 窗口消息：`BM_CLICK`、`WM_SETTEXT`、`WM_COMMAND`、`WM_CLOSE`；示例 `cmd/tsx_todo_windows` | 同上（原生控件状态 + 轨迹）；**视觉样式**：`set-visual` 轨迹行，`LUNA_VISUAL_READBACK=1` 读回 `HFONT` 像素高度/字重（按 DPI 缩放）、Add 按钮已切为自绘、卡片边框与圆角，改注册表 `AppsUseLightTheme` 并广播 `WM_SETTINGCHANGE` 做真实浅色/深色切换，重复切换后 GDI 对象数不增长 |
   | Linux | `tests/gtk-async.sh` | xdotool 按键（Tab + 空格）；示例 `cmd/async_io --selftest-click` | 定时器、`@fs` 文件、本机 `@http` 的结果在窗口活着时抵达 UI，并且一次真实的 X11 按键在这些任务运行期间被处理（点击计数 ≥ 1），应用随后自行退出 |
   | macOS | `tests/macos-async.sh` | System Events 点击按钮；`cmd/async_io_macos --selftest-click` | 同上，经 `nextEventMatchingMask` 单步泵与跨线程 `wakeup` |
   | Windows | `tests/windows-async.ps1` | `BM_CLICK`；`cmd/async_io_windows --selftest-click` | 同上，经 `PeekMessageW`/`MsgWaitForMultipleObjectsEx` 与隐藏消息窗口的 `wakeup` |
   | 三个平台 | `cmd/async_io* --selftest` | 无 UI 输入：应用自己等定时器 ≥ 3 次、文件与 HTTP 结果都到达后 `Runtime::quit()` | 打印 `luna-async: selftest passed`，失败退出码非 0；若 `wakeup` 丢失，进程会挂起并被 CI 超时杀死 |
   | Windows | `tests/windows-physical.ps1` | `SendInput`：真实鼠标点击与 Unicode 键击 | 点击按钮、向输入框键入 CJK 字符，核对原生控件与核心；CI 门禁 |

   旧的低层脚本（`gtk-input.sh`、`gtk-text.sh`、`windows-text.ps1`、`macos-text.sh`）
   仍然保留，直接验证后端而不经过示例应用。

另有 `tests/layering.sh`（包依赖方向，含 `tsx` 只依赖标准库、`cmd/luna-tsx` 与 `cmd/luna` 只依赖 `tsx` 且不受“恰好一个后端”规则约束）与 `tests/platform-stubs.sh`（在不匹配的系统上，
Windows/macOS 后端干净地失败而不是崩溃）。

## 在 CI 上运行

`.github/workflows/ci.yml`：ubuntu-latest、macos-latest（arm64）、windows-latest 各一个作业。
MoonBit 通过官方安装脚本安装（取当前最新版；每个作业打印 `moon version`）。
**macOS x86-64 不支持**：MoonBit 官方不提供该平台的工具链（安装脚本只面向 Darwin arm64、Linux x86_64/aarch64，Windows x64 另有 zip）。

`.github/workflows/release.yml`（`v*` 标签、`workflow_dispatch`，以及修改该工作流或 `scripts/` 的 PR 的干跑）在三个平台上构建 `--release` 版
Luna TSX Todo 与 Luna Native，并对**发布用的二进制**重跑端到端脚本（`gtk-tsx.sh`/`gtk-app.sh`、`macos-tsx.sh`/`macos-app.sh`
对 `.app` 内的可执行文件、`windows-tsx.ps1`/`windows-app.ps1`）；Windows 发布副本再把 PE 子系统改成 GUI 并检查它能开窗、不崩溃、可正常关闭。
随后打包各平台压缩包、生成 `SHA256SUMS.txt` 并创建 GitHub Release（公告模板见 `.github/release-notes.md`）；干跑不执行发布作业。

## 本地运行

```sh
moon test core examples/counter examples/async_io --target native
moon test core examples/counter examples/async_io --target js
moon test tsx examples/tsx_todo tests/tsx_fixtures --target native   # TSX 编译器 + 示例 + 编译夹具
moon test tsx examples/tsx_todo tests/tsx_fixtures --target js
moon run cmd/luna-tsx --target native -- --check examples/tsx_todo/app.luna.tsx tests/tsx_fixtures/gallery.luna.tsx tests/tsx_fixtures/ctxmenu.luna.tsx
moon test cmd/luna --target native                              # luna CLI 单元测试（参数、工程清单、脚手架）
moon build cmd/luna cmd/luna-tsx --target native && sh tests/luna-cli.sh   # luna new / dev / check / bundle 端到端（Windows：tests/luna-cli.ps1）
moon build cmd/tsx_todo --target native && xvfb-run -a sh tests/gtk-tsx.sh
moon bench core --target native --release                      # 视图更新开销与细粒度更新基准（见 docs/architecture.md 5.1、5.3）
moon bench core --target js --release
NO_AT_BRIDGE=1 xvfb-run -a moon test --target native           # 含 GTK 白盒测试
moon build cmd/counter --target native && xvfb-run -a sh tests/gtk-app.sh
sh tests/layering.sh
moon build cmd/async_io --target native && xvfb-run -a sh tests/gtk-async.sh   # 异步 I/O 与窗口并发（Linux）
```

Linux 的 dead key 输入法组字：脚本设置 `GTK_IM_MODULE=gtk-im-context-simple`，用 `xdotool key dead_acute` 再按 `a`。

macOS（需要交互式桌面会话，并允许自动化进程使用辅助功能）：

```sh
moon build cmd/counter_macos --target native
sh tests/macos-app.sh "$(pwd)/_build/native/debug/build/cmd/counter_macos/counter_macos.exe"
```

Windows（PowerShell，需要 MSVC 环境以便 MoonBit 编译 C）：

```powershell
moon build cmd/counter_windows --target native
./tests/windows-app.ps1 -Executable (Resolve-Path .\_build\native\debug\build\cmd\counter_windows\counter_windows.exe).Path
```

## 控件、右键菜单、快捷键与 `Move` 的测试

- **核心**（`core/widgets_ext_wbtest.mbt`，native 与 JS 都跑）：PNG/JPEG 头解析（含截断/损坏）、滑块吸附与位置换算、构造函数归一化、非法状态校验、
  `mount`/`update` 的补丁序列、`MemoryHost` 对每个新补丁的规则、`ImageDecoded` 事件、图片固有尺寸与纵横比布局、**用户选择/拖动不会回写**（影子树记录）、
  绑定的选项/图片/右键菜单只发小补丁、**keyed 重排 `creates == 0`、`removes == 0`、`serial_of` 不变、焦点保留**、200 轮随机子列表编辑后宿主顺序正确（`diff_children`）、
  快捷键解析/校验/匹配、`ShortcutActivated` 紧跟 `KeyPressed`、右键菜单条目事件。
- **TSX**（`tsx/widgets_wbtest.mbt`、`examples/widgets/app_wbtest.mbt`）：新标签的降级、`file:line:col` 诊断（未知 fit、缺 `src`/`options`、坏的快捷键、`<ContextMenu>` 放错位置…）、
  编译后的画廊在 `MemoryHost` 上的行为（选择、滑块、右键、快捷键、重排不重建）。
- **GTK**（`desktop/gtk/widgets_wbtest.mbt`，需要显示器：`xvfb-run`）：PNG/JPEG/RGBA 用 GdkPixbuf 解码、各 `fit` 的尺寸与像素、**损坏/截断/空数据不崩溃**、下拉框/滑块/进度条的程序性更新不产生事件而用户操作产生事件、右键菜单条目、
  `Move` 保持原生句柄（`luna_gtk_test_handle` 前后相同）。
- **端到端**：`tests/gtk-widgets.sh`（Linux，xdotool 真实鼠标/键盘 + `xwd` 读回屏幕像素，另跑一遍 `GDK_SCALE=2`）、`tests/macos-widgets.sh`、`tests/windows-widgets.ps1`。三者都断言：
  图片被系统解码（`image-decoded` 事件，损坏文件为 `0x0`）、选择/滑块/进度/右键菜单/快捷键都到达应用、重排只有 `patch move` 而没有新的 `kind=input` 或 `remove`，并且**输入框里已输入的文字在重排后仍在原生控件里**（原生控件身份）。
  macOS 另有 `verify-macos-binary.sh`（`minos == 13.0`、仅系统库）。

## Repo Explorer、Stream Workbench 与 `luna-tsx --watch`

- **`examples/repo_explorer`**（`moon test examples/repo_explorer`，native 与 JS 都跑）：`model_wbtest.mbt`（配置、仓库引用解析、排序（含 "A-Z" 回归）、模型状态机、错误映射、JSON 解码、数据文件往返与损坏）、
  `fetch_wbtest.mbt`（`MockHttpClient` 上的整条抓取、令牌只发给 API 同源、404/403/500/损坏响应、头像失败、取消）、`services_wbtest.mbt`（native：真实临时目录上的保存/加载/损坏文件改名/导出/不可写位置、
  过期抓取被丢弃、回环 fixture 服务器各路由）、`app_wbtest.mbt`（`MemoryHost` 里的完整 UI 流程：启动、排序 `Move`、过滤重取、笔记脏标记与 `Mod+S`、书签右键菜单、横幅与 Cancel、快捷键、主题与字体、响应式标题）。
- **端到端**：`tests/gtk-repo-explorer.sh`（xdotool + `xwd` 读回头像像素）、`tests/macos-repo-explorer.sh`（System Events）、`tests/windows-repo-explorer.ps1`（窗口消息 + `SendInput` + `PrintWindow`）。
- **`examples/stream_workbench`**（`moon test examples/stream_workbench`，native 与 JS 都跑，真实文件、夹具服务器与启动参数相关的只在 native）：`model_wbtest.mbt`（配置、端点解析、模型状态机、过滤、检查器、存储、托盘规格）、`stream_wbtest.mbt`（`MockHttpClient` 上的 SSE / 按行流、跨分块与 UTF-8 边界、进度、取消、错误）、`app_wbtest.mbt`（`MemoryHost` 里的完整 UI：连接 / 停止 / 横幅、1 万行 `VirtualList`、过滤、选中、`Tabs`、保存重载重启、`FilesDropped`、`Notify`、托盘、`SplitPane`），`services_wbtest.mbt`（仅 native：真实临时文件、夹具服务器、取消）。`core/tray_wbtest.mbt` 与 `desktop/gtk/tray_wbtest.mbt` 覆盖 v9 协议层。
- **Stream Workbench 端到端**：`tests/gtk-stream-workbench.sh`（xdotool：回环 SSE 夹具、1 万行列表滚动时挂载行数恒定、标签切换、保存重启、托盘 / 通知的协议行、Stop）、`tests/macos-stream-workbench.sh`（System Events + CGEvent；**不设** `LUNA_DISABLE_NOTIFY`，证明未打包二进制上 `Notify` 不崩溃；CI 另验证 `minos 13.0` 与只链接 `libSystem`）、`tests/windows-stream-workbench.ps1`（Win32 消息 + `SendInput`）；`tests/macos-hardening.sh` 与 `tests/windows-hardening.ps1` 的 `tray and notifications ok` 检查。macOS / Windows 只在 CI 上验证。
  都使用应用自带的回环 fixture（`--fixture`）与临时 `LUNA_DATA_DIR`，断言抓取、PNG 头像解码、控件交互、保存后重启恢复、取消与 404/403 横幅、干净退出。
- **`tests/tsx-watch.sh`**：`luna-tsx --watch` 的改动→重编译→错误保留旧输出→恢复，以及 `--check` 一致。

## `luna` 命令行（0.6.0；详见 [`cli.md`](cli.md)）

- **`cmd/luna` 单元测试**（`moon test cmd/luna`，native）：各子命令的参数解析与错误、工程名校验、`luna.json` / `moon.mod` 读取、脚手架文件清单与内容、
  两个模板的 `.luna.tsx` 能被 `luna-tsx` 编译、`--luna-path` 生成 `moon.work`。
- **`tests/luna-cli.sh`**（Linux/macOS）与 **`tests/luna-cli.ps1`**（Windows）：无需显示、无需网络，在临时目录里端到端运行——`luna new`（两个模板，对本地 checkout 的 `moon.work` 构建）→ `luna-tsx --check`、`luna check`、`moon check`、`moon test`；
  `luna dev` 以桩程序代替窗口，证明“改被导入的文件 → 重新生成 → 重建 → 重启”，出错时保留旧应用并打印 `file:line:col`、修复后恢复；`luna bundle --dry-run` 与真实打包（Linux tar.gz / Windows zip，含 `LICENSE`、`NOTICE`；
  macOS 经 `scripts/package-macos.sh` 的 `.app`）；错误用法的退出码。
- `tests/tsx-warnings.sh` 同样覆盖 `cmd/luna`：TSX 相关包在 native 与 JS 上零警告。

## 0.6.0 Wave 2A：变高列表、Markdown、Table、Tree、v10 绑定

- **核心**（`moon test core`，native + JS）：`core/virtual_list_var_wbtest.mbt`（Fenwick 索引、`virtual_window_var`、估计/高度数组/测量、`scroll_to_index` 的四种对齐、`stick_to_bottom` 与用户上滚、定高列表的 `scroll_to_index`、挂载节点数上限）、
  `core/markdown_wbtest.mbt`（解析器：标题、强调、链接、围栏、嵌套列表、引用、表格、**流式**不完整标记、嵌套闭合符的 fuel 上限）、`core/markdown_view_wbtest.mbt`（渲染：链接点击 → `OpenExternal` / `on_link_click`、Copy → 剪贴板 / `on_copy_code`、主题）、
  `core/table_wbtest.mbt`（排序循环与稳定性、受控排序、列宽拖动、点击与键盘选择、自定义单元格、虚拟化）、`core/tree_wbtest.mbt`（展开/折叠、键盘导航、选择/激活、缩进参考线、虚拟化）、`core/dsl_support_wbtest.mbt`（TSX 用的小助手与 `on_key_down`）。
- **TSX**（`moon test tsx tests/tsx_fixtures`，native + JS）：`tsx/wave2a_wbtest.mbt` 检查降级文本与诊断；`tests/tsx_fixtures/wave2a.luna.tsx` 是编译后的 `.gen.mbt`（`luna-tsx --check` 在 CI 里核对），
  `wave2a_wbtest.mbt` 在 `MemoryHost` 上驱动它：双窗口与窗口选项、`scrollToIndex` / `scrollToEnd` / `stickToBottom`、Markdown 链接与 Copy、Table 排序/选择/激活、Tree 展开、焦点/键盘/快捷键/tooltip、Modal 与 Popover、`onCloseRequest` 与 `onGeometry`；全程 `view_evals == 1`、`full_commits == 0`。
- **GTK 端到端**（Linux CI，`xvfb-run -a -s '-screen 0 1280x1024x24' sh tests/gtk-wave2a-v060.sh`，需要先 `moon build tests/gtk_wave2a --target native`）：xdotool 的真实输入驱动 `tests/gtk_wave2a` 的 TSX 应用：
  10,000 行变高列表只挂载一个窗口（内容高度 339986）、`scrollToIndex`（y=306000）、`scrollToEnd` 与 `stickToBottom` 在追加行后继续跟随、Markdown 链接与 Copy、表头升/降/无序排序与行选择、树的点击与 `→` 展开、可聚焦行的 `focusStyle` 与 `Mod+K` / `↓` 快捷键、Modal 的开关；根列从不被重新创建。
- macOS 与 Windows 上这些功能由 `MemoryHost` 测试（三平台 CI 都跑）覆盖；原生控件层没有新增的平台特定代码，所以没有新增的 macOS / Windows GUI 脚本（如实：这些平台上的真实输入未验证）。
