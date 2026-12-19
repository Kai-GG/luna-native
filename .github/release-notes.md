# Luna Native @TAG@

**简体中文** · [English below](#english)

Luna Native 是一个实验性的 MoonBit 桌面 UI 框架：一个与平台无关的共享核心 + 三个独立的原生后端（Linux GTK 3、macOS AppKit、Windows Win32）。**实验性项目，不是生产版本。**
本版附带五个预编译（`--release`）应用：

- **Luna AI Chat**（0.6.0 新增旗舰应用）—— 7 文件 TSX 原生桌面 AI 流式对话与 WebSocket 实时协作客户端（`examples/ai_chat`：`app`、`components`、`sidebar`、`chat_pane`、`inspector`、`modals`、`settings_window`）：支持 OpenAI 兼容 `/v1/chat/completions` 流式 SSE（`fetch_sse` + `CancelToken`，密码 `<Input>` Bearer token 仅存内存）、开箱即用的离线 **Demo Mode** 流式 Markdown，以及基于 `net/` 原生 WebSocket + `reconnecting` 的实时协作房间；综合演示变高 `<VirtualList measure stickToBottom>`（“2k Msgs” 载入 2,000 条变高消息，实测挂载节点始终 `<= 50`）、纯 MoonBit `<Markdown streaming>`（代码块一键 Copy 与 `OpenExternal` 外链）、`<Tree>` 工作区侧栏 + 响应式 `<ContextMenu>`、可排序/拖拉列宽的 `<Table>`、嵌套 `<SplitPane>`、次级 **Settings** `<Window>`（含 `WindowBounds` 持久化）、`Ctrl/Cmd+K` 命令面板 `<Modal>`、锚定 `<Popover>`、tooltip、拖拽文件附加、原子 JSON 持久化、系统托盘与完成通知。加 `--fixture` 启动内置回环 SSE + WebSocket 模拟服务，可离线确定性运行；
- **Luna Stream Workbench**（0.5.0 旗舰应用）—— 多文件 TSX 流式日志与事件工作台：SSE / ndjson 流式接收与进度、1 万行 `<VirtualList>`、`<SplitPane>`、`<Tabs>`、文件拖放、系统托盘与通知，加 `--fixture` 可离线运行；
- **Luna Repo Explorer** —— 全部用 `.luna.tsx` 写成的 GitHub 仓库浏览器与离线笔记工作台，原生 HTTPS 读取仓库、Issue 与头像，本地文件保存书签、笔记与偏好；
- **Luna TSX Todo** —— 由 `luna-tsx` 在编译期把 TSX 编译成 MoonBit 的待办应用；
- **Luna Native** —— 计数器、文本输入、3 列 CSS Grid 操作栏、原生菜单、多窗口、剪贴板与对话框的示例应用。

## 本版亮点（v0.6.0，宿主协议 v9 → v10）

0.6.0 是**丰富桌面交互、实时通信与开发者工具**版本，由五个 PR 组成（#37–#41）。宿主协议升级至 **v10**（`core.protocol_version == 10`），自定义宿主需要处理新增的 `Patch` / `Event` 变体（见 `docs/host-protocol.md` 的“自定义宿主迁移”）。

- **宿主协议 v10（#39）：多窗口生命周期、声明式覆盖层、键盘焦点系统与一次性定时器。**
  - **多窗口生命周期与几何持久化：** `WindowOptions`（最小/最大尺寸约束、起始位置、`center`、`always_on_top`）、`CloseRequested` / `cancel_close` / `close_window`、以及 `WindowMoved` / `on_window_geometry` + `WindowBounds` 编解码、屏幕裁剪与恢复，覆盖 GTK 3、AppKit 与 Win32。
  - **声明式覆盖层（全增量补丁，不整树重建）：** `<Modal>`（`bind_modal`，含焦点陷阱、背板、Escape 关闭与暂停窗口快捷键）、锚定 `<Popover>`（`bind_popover`，支持方位与外部点击关闭）与悬停延迟 `<Tooltip>`（`bind_tooltip`）。
  - **键盘焦点系统：** 容器级 `focusable` / `focus_style`、`Focused` / `Blurred` / `KeyDown`、文档顺序 `Tab` / `Shift+Tab` 遍历与模态焦点陷阱、节点级与窗口级快捷键，以及 `<SplitPane>` 分隔条的键盘调整（方向键 / `Shift+方向键`）。
  - **一次性定时器：** `SetTimer` / `TimerFired`（`Runtime::set_timeout` / `clear_timeout`），三平台原生定时器与 `MemoryHost` 虚拟时钟全支持。
- **`net/`：三平台原生全双工 WebSocket 与 Windows 清理（#38）。**
  - 可移植的 `WebSocket` / `WebSocketClient` / `WsOptions` API、RFC 6455 帧编解码与 UTF-8 重组（`net/ws_frame.mbt`）、确定性 `MockWebSocketClient` + `MockWsPeer`，以及带指数退避、抖动与 `CancelToken` 的 `reconnecting` 重连辅助器。
  - 三个独立原生后端：macOS 通过 Objective-C 运行时调用 `NSURLSessionWebSocketTask`（仅链接 `/usr/lib/libSystem.B.dylib`，零 OpenSSL / `libcurl`）；Windows 使用 `WinHttpWebSocket*`；Linux 使用 `libcurl` `CURLOPT_CONNECT_ONLY` + RFC 6455 帧层。同步完成 Windows 泄漏测试隔离并清理了 v0.5.0 的临时 Windows 调试脚手架。
- **变高 `<VirtualList>`、纯 MoonBit `<Markdown>`、虚拟化 `<Table>` / `<Tree>` 与 TSX v10 绑定（#40）。**
  - 变高 `<VirtualList>`（`O(log N)` Fenwick 树 `HeightIndex`、`measure`、`estimateHeight`、`itemHeights`、`scrollToIndex` / `scrollToIndexAt` / `scrollToEnd`、`stickToBottom`）。
  - 纯 MoonBit `<Markdown>`（标题、粗体/斜体/删除线/行内代码、可点击链接 `onLinkClick`、带可用 **Copy** 按钮的代码块 `onCopyCode`、列表、引用块、表格，以及面向半截流式文本的 `streaming` 模式）。
  - 虚拟化 `<Table>`（可点击列排序、可拖拉列宽、行选中/激活、自定义单元格渲染）与 `<Tree>`（折叠层级、徽章/图标、方向键导航），以及完整的 TSX v10 编译器绑定。
- **多文件 TSX 符号隔离、响应式 `<ContextMenu>` 与 `luna` CLI（#37）。**
  - 按文件作用域的 TSX 符号表与确定性名称修饰（`<module>__<symbol>`），允许相邻 `.luna.tsx` 模块拥有同名私有辅助函数与常量而互不冲突，并支持导入/重命名非组件辅助符号与常量。
  - 响应式 `<ContextMenu>`（动态标签、`disabled` 与条件菜单项）以及括号/嵌套三元条件 JSX。
  - 统一开发者命令行 `luna`（`cmd/luna`，见 `docs/cli.md`）：提供 `luna new`（脚手架 `basic` / `workbench` 模板）、`luna dev`（编译/构建/热重启）、`luna check`（`luna-tsx --check` + `moon check`）与 `luna bundle`（三平台发布打包，含 macOS 签名 `.app`）。
- **旗舰应用 Luna AI Chat（#41）：** 7 文件 TSX 桌面端，将上述全部 v0.6.0 特性串联运行并经三平台端到端验证。
- **平台与二进制保证（仍然只发布 Apple Silicon）：** macOS 包**仅支持 macOS 13.0 及以上的 arm64**，**不支持 x86-64（Intel）**。每个 macOS `.app` 的 `Info.plist` 版本为 `0.6.0`、`LSMinimumSystemVersion` 与 Mach-O `LC_BUILD_VERSION minos` 均为 `13.0`，且只链接 `/usr/lib/libSystem.B.dylib`（零 OpenSSL / `libcurl`）。

## 下载

| 平台 | Luna AI Chat | Luna Stream Workbench | Luna Repo Explorer | Luna TSX Todo | Luna Native |
| --- | --- | --- | --- | --- | --- |
| macOS **arm64（Apple Silicon）** | `luna-ai-chat-@TAG@-macos-arm64.zip` | `luna-stream-workbench-@TAG@-macos-arm64.zip` | `luna-repo-explorer-@TAG@-macos-arm64.zip` | `luna-tsx-todo-@TAG@-macos-arm64.zip` | `luna-native-@TAG@-macos-arm64.zip` |
| Windows x64 | `luna-ai-chat-@TAG@-windows-x64.zip` | `luna-stream-workbench-@TAG@-windows-x64.zip` | `luna-repo-explorer-@TAG@-windows-x64.zip` | `luna-tsx-todo-@TAG@-windows-x64.zip` | `luna-native-@TAG@-windows-x64.zip` |
| Linux x64 | `luna-ai-chat-@TAG@-linux-x64.tar.gz` | `luna-stream-workbench-@TAG@-linux-x64.tar.gz` | `luna-repo-explorer-@TAG@-linux-x64.tar.gz` | `luna-tsx-todo-@TAG@-linux-x64.tar.gz` | `luna-native-@TAG@-linux-x64.tar.gz` |

校验文件：`SHA256SUMS.txt`（`sha256sum -c SHA256SUMS.txt`）。全部 15 个压缩包以及每个 macOS `.app` 的 `Contents/Resources` 均附带 `LICENSE`、`NOTICE` 和 `taffy/LICENSE-MIT`。

> **不支持 macOS x86-64（Intel）。** MoonBit 没有该平台的工具链，macOS 包仅提供 Apple Silicon（arm64），最低系统版本 macOS 13.0。

## 运行说明

- **macOS（arm64）**：需要 **macOS 13.0 及以上的 Apple Silicon（arm64）**；不支持 Intel（x86-64）。解压后把 `.app` 拖进“应用程序”。应用只做了 ad-hoc 签名、没有公证：在 macOS 13/14 上首次打开可在 Finder 里**右键 → 打开**；在 **macOS 15 及以上**，Gatekeeper 往往会直接拦截下载来的未公证应用，请在终端移除隔离属性后再打开：
  ```sh
  xattr -dr com.apple.quarantine "/Applications/Luna AI Chat.app"
  xattr -dr com.apple.quarantine "/Applications/Luna Stream Workbench.app"
  xattr -dr com.apple.quarantine "/Applications/Luna Repo Explorer.app"
  xattr -dr com.apple.quarantine "/Applications/Luna TSX Todo.app"
  xattr -dr com.apple.quarantine "/Applications/Luna Native.app"
  ```
- **Windows（x64）**：解压后双击 `.exe`。可执行文件没有代码签名，SmartScreen 可能提示“Windows 已保护你的电脑”，点“更多信息 → 仍要运行”。
- **Linux（x64）**：需要 GTK 3 运行库（Debian/Ubuntu：`sudo apt install libgtk-3-0`）和 X11 / Wayland 显示；Luna AI Chat、Luna Stream Workbench 与 Luna Repo Explorer 联网还需要 `libcurl4`（`sudo apt install libcurl4`）。系统托盘使用 `GtkStatusIcon`（GNOME 需要 AppIndicator 扩展才会显示），桌面通知需要 `notify-send`。`tar -xzf <包名>.tar.gz` 后执行对应可执行文件。
- **Luna AI Chat**：默认处于离线 **Demo Mode**（点击 Demo 即可体验流式 Markdown，无需 API key）；点模式按钮或打开次级 **Settings** 窗口可切换到 OpenAI 兼容 SSE 端点或 WebSocket 协作房间（Bearer token 仅保存在内存）；加 `--fixture` 启动内置回环 SSE + WebSocket 模拟服务，`--trace` 打印协议行，`LUNA_DATA_DIR` 可指定数据目录。**未打包的 macOS 二进制不会弹出通知**，只有带 Bundle Identifier 的 `.app` 才会通过通知中心送达。
- **Luna Stream Workbench / Luna Repo Explorer**：均支持 `--fixture` 离线回环模式与 `LUNA_DATA_DIR` 覆盖数据目录。

### 如实说明与限制

这些是未签名、实验性质的演示程序。发布前已在 GitHub Actions 的 Linux（Xvfb）、macOS arm64 和 Windows 运行器上对全部 `--release` 二进制跑过端到端冒烟测试（Luna AI Chat、Luna Stream Workbench 与 Luna Repo Explorer 使用内置本地回环 fixture，不依赖外网；macOS 打包 `.app` 冒烟测试设置了 `LUNA_DISABLE_NOTIFY=1` 以免在无交互 CI 运行器上触发系统通知中心弹窗，未打包二进制的通知路径由主 CI 覆盖），**没有**在物理真机桌面上人工试用。完整变更见 [CHANGELOG](https://github.com/Kai-GG/luna-native/blob/@TAG@/CHANGELOG.md)。

---

## English

Luna Native is an experimental MoonBit desktop UI framework: a platform-independent shared core plus three independent native backends (Linux GTK 3, macOS AppKit, Windows Win32). **Experimental, not production software.**
This release ships five prebuilt (`--release`) apps:

- **Luna AI Chat** (new in 0.6.0, the flagship) — a 7-file TSX native AI streaming & WebSocket live-collaboration desktop client (`examples/ai_chat`: `app`, `components`, `sidebar`, `chat_pane`, `inspector`, `modals`, `settings_window`): OpenAI-compatible `/v1/chat/completions` SSE streaming (`fetch_sse` + `CancelToken`, password `<Input>` Bearer token kept in memory only), an out-of-the-box offline **Demo Mode** streaming Markdown, and native `net/` WebSocket live rooms (`reconnecting` + `CancelToken`); exercises variable-height `<VirtualList measure stickToBottom>` ("2k Msgs" loads 2,000 variable-height messages while keeping mounted nodes `<= 50`), pure MoonBit `<Markdown streaming>` (code Copy button + `OpenExternal` links), collapsible `<Tree>` sidebar + reactive `<ContextMenu>`, sortable/column-resizable `<Table>` in `<Tabs>`, nested `<SplitPane>`, declarative secondary **Settings** `<Window>` with `WindowBounds` persistence, `Ctrl/Cmd+K` Command Palette `<Modal>`, anchored `<Popover>`, tooltips, file drop attachment, atomic JSON persistence, system tray, and notifications. Pass `--fixture` to run offline against built-in loopback SSE + WebSocket servers;
- **Luna Stream Workbench** (the 0.5.0 flagship) — multi-file TSX stream & log workbench with SSE/ndjson streaming, a 10,000-row `<VirtualList>`, `<SplitPane>`, `<Tabs>`, file drop, system tray and notifications (`--fixture` for offline loopback mode);
- **Luna Repo Explorer** — a GitHub repository browser & offline notes workbench written entirely in `.luna.tsx`, using native HTTPS and local files;
- **Luna TSX Todo** — a todo app compiled at build time from TSX to MoonBit by `luna-tsx`;
- **Luna Native** — the sample app: counter, text input, a 3-column CSS Grid action bar, native menu, multiple windows, clipboard and dialogs.

### Highlights (v0.6.0, host protocol v9 → v10)

0.6.0 is the **rich-widgets, real-time WebSocket and developer-tooling** release, built from five feature pull requests (#37–#41). The host protocol advances to **v10** (`core.protocol_version == 10`); custom hosts must handle the new `Patch` / `Event` variants (see "自定义宿主迁移" in `docs/host-protocol.md`).

- **Host protocol v10 (#39): multi-window lifecycle, overlays, keyboard focus system and one-shot timers.**
  - **Multi-window lifecycle & geometry persistence:** `WindowOptions` (min/max size constraints, initial position, `center`, `always_on_top`), `CloseRequested` / `cancel_close` / `close_window`, and `WindowMoved` / `on_window_geometry` + `WindowBounds` encode/decode/clamp/restore across GTK 3, AppKit, and Win32.
  - **Declarative overlays (incremental patches, zero whole-tree rebuilds):** `<Modal>` (`bind_modal` with focus trap, backdrop, Escape dismissal and suspended window shortcuts), anchored `<Popover>` (`bind_popover` with placement and outside-click close), and hover-delayed `<Tooltip>` (`bind_tooltip`).
  - **Keyboard focus system:** container `focusable` / `focus_style`, `Focused` / `Blurred` / `KeyDown`, document-order `Tab` / `Shift+Tab` traversal and modal focus trap, node-scoped and window shortcuts, and keyboard-resizable `<SplitPane>` dividers (Arrow / `Shift+Arrow`).
  - **One-shot timers:** `SetTimer` / `TimerFired` (`Runtime::set_timeout` / `clear_timeout`) on GTK 3, AppKit, Win32, and `MemoryHost`'s virtual clock.
- **`net/`: native 3-OS full-duplex WebSocket and Windows cleanup (#38).**
  - Portable `WebSocket` / `WebSocketClient` / `WsOptions` API, RFC 6455 frame codec & UTF-8 reassembler (`net/ws_frame.mbt`), deterministic `MockWebSocketClient` + `MockWsPeer`, and `reconnecting` helper with exponential backoff, jitter, and `CancelToken`.
  - Three independent native backends: macOS `NSURLSessionWebSocketTask` via Objective-C runtime (links only `/usr/lib/libSystem.B.dylib`, zero OpenSSL / `libcurl`), Windows `WinHttpWebSocket*`, and Linux `libcurl` `CURLOPT_CONNECT_ONLY` + RFC 6455 framing. Also isolates Windows leak tests and removes temporary v0.5.0 Windows debug scaffolding.
- **Variable-height `<VirtualList>`, pure MoonBit `<Markdown>`, virtualized `<Table>` & `<Tree>`, and TSX v10 bindings (#40).**
  - Variable-height `<VirtualList>` (`O(log N)` Fenwick `HeightIndex`, `measure`, `estimateHeight`, `itemHeights`, `scrollToIndex` / `scrollToIndexAt` / `scrollToEnd`, `stickToBottom`).
  - Pure MoonBit `<Markdown>` renderer (headings, bold/italic/strikethrough/inline code, clickable links via `onLinkClick`, fenced code blocks with working **Copy** button via `onCopyCode`, lists, blockquotes, tables, and `streaming` mode for partial mid-stream text).
  - Virtualized `<Table>` (sortable headers, draggable column resizing, row selection/activation, custom cell renderers) and `<Tree>` (expand/collapse hierarchy, badges/icons, keyboard navigation), plus full TSX v10 compiler bindings.
- **Multi-file TSX symbol isolation, reactive `<ContextMenu>`, and the `luna` CLI (#37).**
  - Per-file TSX symbol tables with deterministic name mangling (`<module>__<symbol>`), allowing sibling `.luna.tsx` modules to define private helpers and constants with identical names without collision and to import/rename non-component helpers and constants.
  - Reactive `<ContextMenu>` (dynamic labels, `disabled` states, conditional items) plus parenthesized and nested ternary JSX conditionals.
  - Unified `luna` developer CLI (`cmd/luna`, see `docs/cli.md`) with `luna new` (`basic` / `workbench` templates), `luna dev` (compile / build / hot-restart), `luna check` (`luna-tsx --check` + `moon check`), and `luna bundle` (3-OS release packaging, including signed macOS `.app`).
- **Flagship app Luna AI Chat (#41):** 7-file TSX desktop app tying every v0.6.0 capability together and verified end-to-end across all three operating systems.
- **Platform & binary guarantees (still Apple Silicon only):** the macOS archives are **arm64 on macOS 13.0 or later only**; **x86-64 (Intel) is not supported**. Every macOS `.app` has `Info.plist` version `0.6.0`, `LSMinimumSystemVersion` and Mach-O `LC_BUILD_VERSION minos` of `13.0`, and links only `/usr/lib/libSystem.B.dylib` (zero OpenSSL / `libcurl`).

### Downloads

| Platform | Luna AI Chat | Luna Stream Workbench | Luna Repo Explorer | Luna TSX Todo | Luna Native |
| --- | --- | --- | --- | --- | --- |
| macOS **arm64 (Apple Silicon)** | `luna-ai-chat-@TAG@-macos-arm64.zip` | `luna-stream-workbench-@TAG@-macos-arm64.zip` | `luna-repo-explorer-@TAG@-macos-arm64.zip` | `luna-tsx-todo-@TAG@-macos-arm64.zip` | `luna-native-@TAG@-macos-arm64.zip` |
| Windows x64 | `luna-ai-chat-@TAG@-windows-x64.zip` | `luna-stream-workbench-@TAG@-windows-x64.zip` | `luna-repo-explorer-@TAG@-windows-x64.zip` | `luna-tsx-todo-@TAG@-windows-x64.zip` | `luna-native-@TAG@-windows-x64.zip` |
| Linux x64 | `luna-ai-chat-@TAG@-linux-x64.tar.gz` | `luna-stream-workbench-@TAG@-linux-x64.tar.gz` | `luna-repo-explorer-@TAG@-linux-x64.tar.gz` | `luna-tsx-todo-@TAG@-linux-x64.tar.gz` | `luna-native-@TAG@-linux-x64.tar.gz` |

Checksums: `SHA256SUMS.txt` (`sha256sum -c SHA256SUMS.txt`). All 15 archives and every macOS `.app`'s `Contents/Resources` ship `LICENSE`, `NOTICE` and `taffy/LICENSE-MIT`.

> **macOS x86-64 (Intel) is not supported.** MoonBit ships no toolchain for it; the macOS archives are Apple Silicon (arm64) only, and require macOS 13.0 or later.

### Running the apps

- **macOS (arm64)**: requires **macOS 13.0 or later on Apple Silicon (arm64)**; Intel (x86-64) is not supported. Unzip and drag the `.app` to Applications. Apps are ad-hoc signed and not notarized. On macOS 13/14 use **right-click → Open** in Finder; on **macOS 15 and later**, Gatekeeper often blocks downloaded unsigned apps outright, so remove the quarantine attribute in Terminal first:
  ```sh
  xattr -dr com.apple.quarantine "/Applications/Luna AI Chat.app"
  xattr -dr com.apple.quarantine "/Applications/Luna Stream Workbench.app"
  xattr -dr com.apple.quarantine "/Applications/Luna Repo Explorer.app"
  xattr -dr com.apple.quarantine "/Applications/Luna TSX Todo.app"
  xattr -dr com.apple.quarantine "/Applications/Luna Native.app"
  ```
- **Windows (x64)**: unzip and double-click the `.exe`. Executables are not code-signed, so SmartScreen may warn; choose "More info → Run anyway".
- **Linux (x64)**: needs the GTK 3 runtime (Debian/Ubuntu: `sudo apt install libgtk-3-0`) and an X11 or Wayland display; Luna AI Chat, Luna Stream Workbench and Luna Repo Explorer also need `libcurl4` for HTTP/HTTPS/WebSocket (`sudo apt install libcurl4`). The tray uses `GtkStatusIcon` (GNOME needs an AppIndicator extension) and notifications need `notify-send`. Extract with `tar -xzf <archive>.tar.gz` and run the executable.
- **Luna AI Chat**: starts in offline **Demo Mode** (click Demo for scripted streaming Markdown with no API key); use the mode button or secondary **Settings** window to connect an OpenAI-compatible SSE endpoint or WebSocket room (Bearer token is kept in memory only); pass `--fixture` for built-in loopback SSE + WebSocket servers, `--trace` for protocol traces, and `LUNA_DATA_DIR` to move the data directory. **An unbundled macOS binary shows no notification**; only an `.app` with a bundle identifier delivers through Notification Center.
- **Luna Stream Workbench / Luna Repo Explorer**: both support `--fixture` for offline loopback mode and `LUNA_DATA_DIR` to move the data directory.

### Honest caveats

These are unsigned, experimental apps. Before publishing, all `--release` binaries were smoke-tested end to end on GitHub Actions runners (Linux under Xvfb, macOS arm64, and Windows; Luna AI Chat, Luna Stream Workbench and Luna Repo Explorer against their built-in loopback fixtures with no external network; bundled macOS `.app` smoke tests set `LUNA_DISABLE_NOTIFY=1` so notifications do not trigger Notification Center on the headless runner, while the unbundled-binary path is covered by main CI); they were **not** tried by hand on a physical desktop. Full changes: [CHANGELOG](https://github.com/Kai-GG/luna-native/blob/@TAG@/CHANGELOG.md).
