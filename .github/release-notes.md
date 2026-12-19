# Luna Native @TAG@

**简体中文** · [English below](#english)

Luna Native 是一个实验性的 MoonBit 桌面 UI 框架：一个与平台无关的共享核心 + 三个独立的原生后端（Linux GTK 3、macOS AppKit、Windows Win32）。**实验性项目，不是生产版本。**
本版附带四个预编译（`--release`）应用：

- **Luna Stream Workbench**（0.5.0 新增旗舰应用）—— *流式日志与事件工作台*，多文件 TSX（`app.luna.tsx` 导入 `components.luna.tsx`）：SSE / ndjson 流式接收并显示进度，Connect / Stop（`CancelToken`）可随时取消，可选的 Bearer token 只保存在内存；1 万行 `<VirtualList>` 加筛选框与可点击行，放在可拖动的 `<SplitPane>` 中，右侧是 Inspector / Notes & Files / Settings & System 三个 `<Tabs>`；笔记保存到 `LUNA_DATA_DIR`，拖放 `.txt` / `.log` / `.jsonl` 文件即可载入列表，支持 `openExternal`、测试通知与系统托盘。加 `--fixture` 使用内置的本地 SSE 模拟服务，可离线、确定性地运行；
- **Luna Repo Explorer** —— 全部用 `.luna.tsx` 写成的 *GitHub 仓库浏览器与离线笔记工作台*（0.4.0 引入），原生 HTTPS 读取仓库、Issue 与头像，本地文件保存书签、笔记与偏好；
- **Luna TSX Todo** —— 由 `luna-tsx` 在编译期把 TSX 编译成 MoonBit 的待办应用；
- **Luna Native** —— 计数器、文本输入、3 列 CSS Grid 操作栏、原生菜单、多窗口、剪贴板与对话框的示例应用。

## 本版亮点（v0.5.0，宿主协议 v7 → v9）

0.5.0 是**交互与流式**版本，由五个 PR 组成（#31–#35）。自定义宿主需要处理新增的 `Patch` / `Event` 变体（见 `docs/host-protocol.md` 的“自定义宿主迁移”）。

- **宿主协议 v8（#33）：指针交互、输入增强、文件拖放与 OpenExternal。** 容器、标签与图片可选启用 `SetInteractive`：`Clicked`、`DoubleClicked`、`PointerEntered` / `PointerExited`、`PointerDown` / `PointerUp`，并支持 `hoverStyle` / `pressedStyle`（以增量 `SetVisualStyle` 应用）；`<Input>` 支持 `placeholder`、`password`（密码模式）与 Enter 触发的 `onSubmit`（`Submitted`）；窗口级文件拖放 `FilesDropped`；`OpenExternal` 命令带拒绝列表安全策略（核心、`NativeHost` 与每个 C 层都会检查）。
- **宿主协议 v9（#35）：系统托盘与原生通知。** `SetTray` / `RemoveTray` / `TrayActivated`（托盘菜单项复用普通的 `MenuSelected`）与桌面通知 `Notify`；GTK `GtkStatusIcon` + `notify-send`、AppKit `NSStatusItem`、Win32 `Shell_NotifyIconW`。无托盘或无通知服务时只接受命令、不显示，绝不崩溃。
- **`net/`：三平台原生非阻塞流式 HTTP/HTTPS（#31）。** `fetch_stream`（先收到响应头，再按到达顺序收到 body 分块）、可移植的 `SseParser` / `fetch_sse`、`HttpProgress` 进度回调与带有界队列背压的 `CancelToken` 即时取消；Linux 用 libcurl、macOS 用带 delegate 的 `NSURLSession`、Windows 用 WinHTTP；`MockHttpClient` 可脚本化流与中途失败。
- **`tsx/` 与 `cmd/luna-tsx`（#32、#34）：** 跨文件组件 `import`（命名、default、`as` 别名、传递导入；缺失文件 / 导出、重名与循环导入都会给出带导入链的 `file:line:col` 错误）；三元 `cond ? <A /> : <B />`、`cond && <A />` 条件 JSX；`luna-tsx --watch` 同时跟踪被导入的文件；v8 / v9 绑定（`onClick`、`onHover`、`hoverStyle`、`pressedStyle`、`placeholder`、`password`、`onSubmit`、`onFileDrop`、`openExternal`、`notify`、`setTray`、`removeTray`、`<Window onTrayActivate>`）以及布局与控件绑定。
- **控件（#34）：** 常数节点的 `<VirtualList>`（1 万行只挂载不超过 40 个原生节点）、三平台可拖动的 `<SplitPane>` 与按需挂载面板的 `<Tabs>`。
- **仍然只发布 Apple Silicon：** macOS 包**仅支持 macOS 13.0 及以上的 arm64**，**不支持 x86-64（Intel）**。每个 macOS 二进制的 `Info.plist` 版本为 0.5.0、`LSMinimumSystemVersion` 与 Mach-O `LC_BUILD_VERSION minos` 均为 13.0，且只链接 `/usr/lib/libSystem.B.dylib`（零 OpenSSL / libcurl）。

## 下载

| 平台 | Luna Stream Workbench | Luna Repo Explorer | Luna TSX Todo | Luna Native |
| --- | --- | --- | --- | --- |
| macOS **arm64（Apple Silicon）** | `luna-stream-workbench-@TAG@-macos-arm64.zip` | `luna-repo-explorer-@TAG@-macos-arm64.zip` | `luna-tsx-todo-@TAG@-macos-arm64.zip` | `luna-native-@TAG@-macos-arm64.zip` |
| Windows x64 | `luna-stream-workbench-@TAG@-windows-x64.zip` | `luna-repo-explorer-@TAG@-windows-x64.zip` | `luna-tsx-todo-@TAG@-windows-x64.zip` | `luna-native-@TAG@-windows-x64.zip` |
| Linux x64 | `luna-stream-workbench-@TAG@-linux-x64.tar.gz` | `luna-repo-explorer-@TAG@-linux-x64.tar.gz` | `luna-tsx-todo-@TAG@-linux-x64.tar.gz` | `luna-native-@TAG@-linux-x64.tar.gz` |

校验文件：`SHA256SUMS.txt`（`sha256sum -c SHA256SUMS.txt`）。每个压缩包以及每个 macOS `.app` 的 `Contents/Resources` 都附带 `LICENSE`、`NOTICE` 和 `taffy/LICENSE-MIT`。

> **不支持 macOS x86-64（Intel）。** MoonBit 没有该平台的工具链，macOS 包仅提供 Apple Silicon（arm64），最低系统版本 macOS 13.0。

## 运行说明

- **macOS（arm64）**：需要 **macOS 13.0 及以上的 Apple Silicon（arm64）**；不支持 Intel（x86-64）。解压后把 `.app` 拖进“应用程序”。应用只做了 ad-hoc 签名、没有公证：在 macOS 13/14 上首次打开会被 Gatekeeper 拦截，可在 Finder 里**右键 → 打开**；在 **macOS 15 及以上**，Gatekeeper 往往会直接拦截下载来的未公证应用，即使右键 → 打开也不行，请在终端移除隔离属性后再打开：
  ```sh
  xattr -dr com.apple.quarantine "/Applications/Luna Stream Workbench.app"
  xattr -dr com.apple.quarantine "/Applications/Luna Repo Explorer.app"
  xattr -dr com.apple.quarantine "/Applications/Luna TSX Todo.app"
  xattr -dr com.apple.quarantine "/Applications/Luna Native.app"
  ```
- **Windows（x64）**：解压后双击 `.exe`。可执行文件没有代码签名，SmartScreen 可能提示“Windows 已保护你的电脑”，点“更多信息 → 仍要运行”。
- **Linux（x64）**：需要 GTK 3 运行库（Debian/Ubuntu：`sudo apt install libgtk-3-0`）和 X11 / Wayland 显示；Luna Stream Workbench 与 Luna Repo Explorer 联网还需要 `libcurl4`（`sudo apt install libcurl4`）。系统托盘使用 `GtkStatusIcon`（GNOME 需要 AppIndicator 扩展才会显示），桌面通知需要 `notify-send`。`tar -xzf <包名>.tar.gz` 后执行 `./luna-stream-workbench`、`./luna-repo-explorer`、`./luna-tsx-todo` 或 `./luna-native`。
- **Luna Stream Workbench**：输入任意 SSE / ndjson 地址后点 Connect；加 `--fixture` 参数可使用内置的本地 SSE / 分块模拟服务（无需联网），`--trace` 打印协议行；`LUNA_DATA_DIR` 可改变数据目录。**未打包的 macOS 二进制不会显示通知**，只有带 Bundle Identifier 的 `.app` 才会通过通知中心送达。
- **Luna Repo Explorer**：默认访问 `api.github.com`（匿名请求有速率限制；可设置可选的 `GITHUB_TOKEN`，它只会发给 API 源站）。加 `--fixture` 参数可在不联网的情况下使用内置的本地 GitHub API 模拟服务；`LUNA_DATA_DIR` 可改变数据目录。

这些是未签名、实验性质的演示程序；发布前已在 GitHub Actions 的 Linux（Xvfb）、macOS arm64 和 Windows 运行器上对这些 `--release` 二进制跑过端到端冒烟测试（Luna Stream Workbench 与 Luna Repo Explorer 使用各自的本地 fixture，不依赖外网），**没有**在物理桌面上人工试用；macOS 与 Windows 的托盘 / 通知代码只有 CI 记录。完整变更见 [CHANGELOG](https://github.com/Kai-GG/luna-native/blob/@TAG@/CHANGELOG.md)。

---

## English

Luna Native is an experimental MoonBit desktop UI framework: a platform-independent shared core plus three independent native backends (Linux GTK 3, macOS AppKit, Windows Win32). **Experimental, not production software.**
This release ships four prebuilt (`--release`) apps:

- **Luna Stream Workbench** (new in 0.5.0, the flagship) — a *stream & log workbench* in multi-file TSX (`app.luna.tsx` imports `components.luna.tsx`): SSE / ndjson streaming with live progress, Connect / Stop (`CancelToken`) cancellation and an optional in-memory Bearer token; a 10,000-row `<VirtualList>` with a filter box and clickable rows inside a draggable `<SplitPane>`, with Inspector / Notes & Files / Settings & System `<Tabs>` on the right; notes are saved under `LUNA_DATA_DIR`, dropped `.txt` / `.log` / `.jsonl` files load into the list, plus `openExternal`, a test notification and the system tray. `--fixture` starts a built-in loopback SSE server so it runs offline and deterministically;
- **Luna Repo Explorer** — a *GitHub Repo Explorer & Offline Notes Workbench* written entirely in `.luna.tsx` (introduced in 0.4.0): repository metadata, issues and the owner's avatar over native HTTPS, with bookmarks, notes and preferences in local files;
- **Luna TSX Todo** — a todo app compiled at build time from TSX to MoonBit by `luna-tsx`;
- **Luna Native** — the sample app: counter, text input, a 3-column CSS Grid action bar, native menu, multiple windows, clipboard and dialogs.

### Highlights (v0.5.0, host protocol v7 → v9)

0.5.0 is the **interaction-and-streaming** release, built from five pull requests (#31–#35). Custom hosts must handle the new `Patch` / `Event` variants (see "自定义宿主迁移" in `docs/host-protocol.md`).

- **Host protocol v8 (#33): pointer interaction, input enhancements, file drop and OpenExternal.** Opt-in `SetInteractive` on containers, labels and images: `Clicked`, `DoubleClicked`, `PointerEntered` / `PointerExited`, `PointerDown` / `PointerUp`, with `hoverStyle` / `pressedStyle` applied as incremental `SetVisualStyle`; `<Input>` gains `placeholder`, `password` mode and Enter-driven `onSubmit` (`Submitted`); window-level file drop `FilesDropped`; the `OpenExternal` command with a deny-list safety policy checked in the core, `NativeHost` and every C shim.
- **Host protocol v9 (#35): system tray and native notifications.** `SetTray` / `RemoveTray` / `TrayActivated` (a tray menu item is an ordinary `MenuSelected`) and the desktop notification `Notify`; GTK `GtkStatusIcon` + `notify-send`, AppKit `NSStatusItem`, Win32 `Shell_NotifyIconW`. Without a tray or notification service the commands are accepted and nothing is shown; they never crash.
- **`net/`: native non-blocking streaming HTTP/HTTPS on all three platforms (#31).** `fetch_stream` (response head first, then body chunks as they arrive), the portable `SseParser` / `fetch_sse`, `HttpProgress` callbacks and prompt `CancelToken` cancellation with bounded-queue backpressure; libcurl on Linux, `NSURLSession` with a delegate on macOS, WinHTTP on Windows; `MockHttpClient` scripts streams and mid-stream failures.
- **`tsx/` and `cmd/luna-tsx` (#32, #34):** cross-file component `import` (named, default, `as` aliases, transitive; a missing file / export, duplicates and cycles are `file:line:col` errors carrying the import chain); ternary `cond ? <A /> : <B />` and `cond && <A />` conditional JSX; `luna-tsx --watch` tracks imported files; v8 / v9 bindings (`onClick`, `onHover`, `hoverStyle`, `pressedStyle`, `placeholder`, `password`, `onSubmit`, `onFileDrop`, `openExternal`, `notify`, `setTray`, `removeTray`, `<Window onTrayActivate>`) plus layout and widget bindings.
- **Widgets (#34):** a constant-node `<VirtualList>` (10,000 rows mount at most 40 native nodes), a draggable `<SplitPane>` on all three platforms and `<Tabs>` whose panels mount on demand.
- **Still Apple Silicon only:** the macOS archives are **arm64 on macOS 13.0 or later only**; **x86-64 (Intel) is not supported**. Every macOS binary has `Info.plist` version 0.5.0, `LSMinimumSystemVersion` and Mach-O `LC_BUILD_VERSION minos` of 13.0, and links only `/usr/lib/libSystem.B.dylib` (zero OpenSSL / libcurl).

### Downloads

| Platform | Luna Stream Workbench | Luna Repo Explorer | Luna TSX Todo | Luna Native |
| --- | --- | --- | --- | --- |
| macOS **arm64 (Apple Silicon)** | `luna-stream-workbench-@TAG@-macos-arm64.zip` | `luna-repo-explorer-@TAG@-macos-arm64.zip` | `luna-tsx-todo-@TAG@-macos-arm64.zip` | `luna-native-@TAG@-macos-arm64.zip` |
| Windows x64 | `luna-stream-workbench-@TAG@-windows-x64.zip` | `luna-repo-explorer-@TAG@-windows-x64.zip` | `luna-tsx-todo-@TAG@-windows-x64.zip` | `luna-native-@TAG@-windows-x64.zip` |
| Linux x64 | `luna-stream-workbench-@TAG@-linux-x64.tar.gz` | `luna-repo-explorer-@TAG@-linux-x64.tar.gz` | `luna-tsx-todo-@TAG@-linux-x64.tar.gz` | `luna-native-@TAG@-linux-x64.tar.gz` |

Checksums: `SHA256SUMS.txt` (`sha256sum -c SHA256SUMS.txt`). Every archive and every macOS `.app`'s `Contents/Resources` ships `LICENSE`, `NOTICE` and `taffy/LICENSE-MIT`.

> **macOS x86-64 (Intel) is not supported.** MoonBit ships no toolchain for it; the macOS archives are Apple Silicon (arm64) only, and require macOS 13.0 or later.

### Running the apps

- **macOS (arm64)**: requires **macOS 13.0 or later on Apple Silicon (arm64)**; Intel (x86-64) is not supported. Unzip and drag the `.app` to Applications. It is only ad-hoc signed and not notarized. On macOS 13/14 Gatekeeper blocks the first launch: use **right-click → Open** in Finder. On **macOS 15 and later**, Gatekeeper often blocks downloaded unsigned apps outright, even via right-click → Open; remove the quarantine attribute in Terminal, then open the app:
  ```sh
  xattr -dr com.apple.quarantine "/Applications/Luna Stream Workbench.app"
  xattr -dr com.apple.quarantine "/Applications/Luna Repo Explorer.app"
  xattr -dr com.apple.quarantine "/Applications/Luna TSX Todo.app"
  xattr -dr com.apple.quarantine "/Applications/Luna Native.app"
  ```
- **Windows (x64)**: unzip and double-click the `.exe`. The executables are not code-signed, so SmartScreen may warn; choose "More info → Run anyway".
- **Linux (x64)**: needs the GTK 3 runtime (Debian/Ubuntu: `sudo apt install libgtk-3-0`) and an X11 or Wayland display; Luna Stream Workbench and Luna Repo Explorer also need `libcurl4` for HTTP/HTTPS (`sudo apt install libcurl4`). The tray uses `GtkStatusIcon` (GNOME needs an AppIndicator extension to show it) and notifications need `notify-send`. Run `tar -xzf <archive>.tar.gz`, then `./luna-stream-workbench`, `./luna-repo-explorer`, `./luna-tsx-todo` or `./luna-native`.
- **Luna Stream Workbench**: type any SSE / ndjson endpoint and press Connect; pass `--fixture` for the built-in loopback SSE / chunked server (no internet) and `--trace` to print the protocol lines; `LUNA_DATA_DIR` moves the data directory. **An unbundled macOS binary shows no notification**; only an `.app` with a bundle identifier delivers through the notification centre.
- **Luna Repo Explorer** talks to `api.github.com` by default (anonymous requests are rate limited; an optional `GITHUB_TOKEN` is only sent to the API origin). Pass `--fixture` to use the built-in loopback GitHub API fixture with no internet; `LUNA_DATA_DIR` moves the data directory.

These are unsigned, experimental apps. Before publishing, the `--release` binaries were smoke-tested end to end on GitHub Actions runners (Linux under Xvfb, macOS arm64, Windows; Luna Stream Workbench and Luna Repo Explorer against their loopback fixtures, no external network); they were **not** tried by hand on a physical desktop, and the macOS and Windows tray / notification code has CI records only. Full changes: [CHANGELOG](https://github.com/Kai-GG/luna-native/blob/@TAG@/CHANGELOG.md).
