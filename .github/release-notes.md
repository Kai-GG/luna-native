# Luna Native @TAG@

**简体中文** · [English below](#english)

Luna Native 是一个实验性的 MoonBit 桌面 UI 框架：一个与平台无关的共享核心 + 三个独立的原生后端（Linux GTK 3、macOS AppKit、Windows Win32）。**实验性项目，不是生产版本。**
本版附带三个预编译（`--release`）应用：

- **Luna Repo Explorer** —— 本版旗舰：全部用 `.luna.tsx` 写成的 *GitHub 仓库浏览器与离线笔记工作台*。通过原生 HTTPS 读取仓库信息、Issue 和头像，并用本地文件保存书签、笔记与偏好；支持取消请求、网络错误 / 404 / 403 限流提示、`Mod+S` 保存、Markdown 导出；
- **Luna TSX Todo** —— 由 `luna-tsx` 在编译期把 TSX 编译成 MoonBit 的待办应用，现已套用主题配色；
- **Luna Native** —— 计数器、文本输入、3 列 CSS Grid 操作栏、原生菜单、多窗口、剪贴板与对话框的示例应用。

## 本版亮点（宿主协议 v6）

- **视觉样式与明暗主题**：颜色、背景、字体（大小 / 字重 / 字体族）、边框颜色、圆角、透明度、文字对齐，三个后端都用原生方式绘制；`ThemePalette` 主题色板随系统亮 / 暗模式响应式切换；TSX 支持 `style={{ ... }}`。
- **新控件与交互**：`Image`（PNG / JPEG，用系统解码器：GdkPixbuf / ImageIO / GDI+）、`Select`、`Progress`、`Slider`，上下文菜单 `ContextMenu`、快捷键 `Shortcut`（如 `Mod+S`），以及原地键控重排 `Move`——键控列表重排不再重建原生控件，焦点、已输入文字和滚动位置都保留。
- **跨平台原生 HTTP/HTTPS，零 OpenSSL**：macOS `NSURLSession`、Windows `WinHTTP`（Schannel）、Linux `libcurl`（运行时加载），使用系统 TLS 与代理，非阻塞、可取消。macOS 二进制只链接 `libSystem`，没有 libssl / libcrypto / libcurl。
- **TSX 开发体验**：组件 props 的编译期诊断（缺失 / 未知 / 重复，带 `file:line:col`）、Fragment、带索引的 `<For>`、响应式窗口标题，以及 `luna-tsx --watch` 增量重编译。
- **Apache-2.0 `NOTICE`**：新增 `NOTICE`，列出 NSH、NSGo 与 Taffy 的署名；每个压缩包和每个 macOS `.app` 都附带 `LICENSE`、`NOTICE` 和 `taffy/LICENSE-MIT`。
- 沿用 0.3 的纯 MoonBit **Taffy 布局引擎**、基于 `ExternalEventLoop` 的非阻塞异步 I/O 与 Solid 风格细粒度响应式。

## 下载

| 平台 | Luna Repo Explorer | Luna TSX Todo | Luna Native |
| --- | --- | --- | --- |
| macOS **arm64（Apple Silicon）** | `luna-repo-explorer-@TAG@-macos-arm64.zip` | `luna-tsx-todo-@TAG@-macos-arm64.zip` | `luna-native-@TAG@-macos-arm64.zip` |
| Windows x64 | `luna-repo-explorer-@TAG@-windows-x64.zip` | `luna-tsx-todo-@TAG@-windows-x64.zip` | `luna-native-@TAG@-windows-x64.zip` |
| Linux x64 | `luna-repo-explorer-@TAG@-linux-x64.tar.gz` | `luna-tsx-todo-@TAG@-linux-x64.tar.gz` | `luna-native-@TAG@-linux-x64.tar.gz` |

校验文件：`SHA256SUMS.txt`（`sha256sum -c SHA256SUMS.txt`）。

> **不支持 macOS x86-64（Intel）。** MoonBit 没有该平台的工具链，macOS 包仅提供 Apple Silicon（arm64），最低系统版本 macOS 13.0。

## 运行说明

- **macOS（arm64）**：需要 **macOS 13.0 及以上的 Apple Silicon（arm64）**；不支持 Intel（x86-64）。解压后把 `.app` 拖进“应用程序”。应用只做了 ad-hoc 签名、没有公证：在 macOS 13/14 上首次打开会被 Gatekeeper 拦截，可在 Finder 里**右键 → 打开**；在 **macOS 15 及以上**，Gatekeeper 往往会直接拦截下载来的未公证应用，即使右键 → 打开也不行，请在终端移除隔离属性后再打开：
  ```sh
  xattr -dr com.apple.quarantine "/Applications/Luna Repo Explorer.app"
  xattr -dr com.apple.quarantine "/Applications/Luna TSX Todo.app"
  xattr -dr com.apple.quarantine "/Applications/Luna Native.app"
  ```
- **Windows（x64）**：解压后双击 `.exe`。可执行文件没有代码签名，SmartScreen 可能提示“Windows 已保护你的电脑”，点“更多信息 → 仍要运行”。
- **Linux（x64）**：需要 GTK 3 运行库（Debian/Ubuntu：`sudo apt install libgtk-3-0`）和 X11 / Wayland 显示；Luna Repo Explorer 联网还需要 `libcurl4`（`sudo apt install libcurl4`）。`tar -xzf <包名>.tar.gz` 后执行 `./luna-repo-explorer`、`./luna-tsx-todo` 或 `./luna-native`。
- **Luna Repo Explorer**：默认访问 `api.github.com`（匿名请求有速率限制；可设置可选的 `GITHUB_TOKEN`，它只会发给 API 源站）。加 `--fixture` 参数可在不联网的情况下使用内置的本地 GitHub API 模拟服务；`LUNA_DATA_DIR` 可改变数据目录。

这些是未签名、实验性质的演示程序；发布前已在 GitHub Actions 的 Linux（Xvfb）、macOS arm64 和 Windows 运行器上对这些 `--release` 二进制跑过端到端冒烟测试（Luna Repo Explorer 使用本地 fixture，不依赖外网），**没有**在物理桌面上人工试用。完整变更见 [CHANGELOG](https://github.com/Kai-GG/luna-native/blob/@TAG@/CHANGELOG.md)。

---

## English

Luna Native is an experimental MoonBit desktop UI framework: a platform-independent shared core plus three independent native backends (Linux GTK 3, macOS AppKit, Windows Win32). **Experimental, not production software.**
This release ships three prebuilt (`--release`) apps:

- **Luna Repo Explorer** — the flagship of this release: a *GitHub Repo Explorer & Offline Notes Workbench* written entirely in `.luna.tsx`. It reads repository metadata, issues and the owner's avatar over native HTTPS and keeps bookmarks, notes and preferences in local files; it supports cancelling requests, network error / 404 / 403 rate-limit banners, `Mod+S` save and Markdown export;
- **Luna TSX Todo** — a todo app compiled at build time from TSX to MoonBit by `luna-tsx`, now styled with the theme palette;
- **Luna Native** — the sample app: counter, text input, a 3-column CSS Grid action bar, native menu, multiple windows, clipboard and dialogs.

### Highlights (host protocol v6)

- **Visual styling and light/dark theme**: colours, background, font (size / weight / family), border colour, corner radius, opacity and text alignment, painted natively on all three backends; a `ThemePalette` that follows the system light/dark mode reactively; TSX `style={{ ... }}`.
- **New widgets and interactions**: `Image` (PNG / JPEG, decoded by the OS: GdkPixbuf / ImageIO / GDI+), `Select`, `Progress`, `Slider`, `ContextMenu`, `Shortcut` (e.g. `Mod+S`), and in-place keyed reordering with `Move` — reordering a keyed list no longer recreates native controls, so focus, typed text and scroll position survive.
- **Cross-platform native HTTP/HTTPS with zero OpenSSL**: macOS `NSURLSession`, Windows `WinHTTP` (Schannel), Linux `libcurl` (loaded at run time), using system TLS and proxy settings, non-blocking and cancellable. The macOS binaries link `libSystem` only: no libssl, libcrypto or libcurl.
- **TSX developer experience**: compile-time diagnostics for component props (missing / unknown / duplicate, with `file:line:col`), fragments, `<For>` with an index, a reactive window title, and `luna-tsx --watch` incremental recompiling.
- **Apache-2.0 `NOTICE`**: a new `NOTICE` credits NSH, NSGo and Taffy; every archive and every macOS `.app` ships `LICENSE`, `NOTICE` and `taffy/LICENSE-MIT`.
- Carried over from 0.3: the pure MoonBit **Taffy layout engine**, non-blocking async I/O on the `ExternalEventLoop`, and Solid-style fine-grained reactivity.

### Downloads

| Platform | Luna Repo Explorer | Luna TSX Todo | Luna Native |
| --- | --- | --- | --- |
| macOS **arm64 (Apple Silicon)** | `luna-repo-explorer-@TAG@-macos-arm64.zip` | `luna-tsx-todo-@TAG@-macos-arm64.zip` | `luna-native-@TAG@-macos-arm64.zip` |
| Windows x64 | `luna-repo-explorer-@TAG@-windows-x64.zip` | `luna-tsx-todo-@TAG@-windows-x64.zip` | `luna-native-@TAG@-windows-x64.zip` |
| Linux x64 | `luna-repo-explorer-@TAG@-linux-x64.tar.gz` | `luna-tsx-todo-@TAG@-linux-x64.tar.gz` | `luna-native-@TAG@-linux-x64.tar.gz` |

Checksums: `SHA256SUMS.txt` (`sha256sum -c SHA256SUMS.txt`).

> **macOS x86-64 (Intel) is not supported.** MoonBit ships no toolchain for it; the macOS archives are Apple Silicon (arm64) only, and require macOS 13.0 or later.

### Running the apps

- **macOS (arm64)**: requires **macOS 13.0 or later on Apple Silicon (arm64)**; Intel (x86-64) is not supported. Unzip and drag the `.app` to Applications. It is only ad-hoc signed and not notarized. On macOS 13/14 Gatekeeper blocks the first launch: use **right-click → Open** in Finder. On **macOS 15 and later**, Gatekeeper often blocks downloaded unsigned apps outright, even via right-click → Open; remove the quarantine attribute in Terminal, then open the app:
  ```sh
  xattr -dr com.apple.quarantine "/Applications/Luna Repo Explorer.app"
  xattr -dr com.apple.quarantine "/Applications/Luna TSX Todo.app"
  xattr -dr com.apple.quarantine "/Applications/Luna Native.app"
  ```
- **Windows (x64)**: unzip and double-click the `.exe`. The executables are not code-signed, so SmartScreen may warn; choose "More info → Run anyway".
- **Linux (x64)**: needs the GTK 3 runtime (Debian/Ubuntu: `sudo apt install libgtk-3-0`) and an X11 or Wayland display; Luna Repo Explorer also needs `libcurl4` for HTTPS (`sudo apt install libcurl4`). Run `tar -xzf <archive>.tar.gz`, then `./luna-repo-explorer`, `./luna-tsx-todo` or `./luna-native`.
- **Luna Repo Explorer** talks to `api.github.com` by default (anonymous requests are rate limited; an optional `GITHUB_TOKEN` is only sent to the API origin). Pass `--fixture` to use the built-in loopback GitHub API fixture with no internet; `LUNA_DATA_DIR` moves the data directory.

These are unsigned, experimental apps. Before publishing, the `--release` binaries were smoke-tested end to end on GitHub Actions runners (Linux under Xvfb, macOS arm64, Windows; Luna Repo Explorer against its loopback fixture, no external network); they were **not** tried by hand on a physical desktop. Full changes: [CHANGELOG](https://github.com/Kai-GG/luna-native/blob/@TAG@/CHANGELOG.md).
