# Luna Native @TAG@

**简体中文** · [English below](#english)

Luna Native 是一个实验性的 MoonBit 桌面 UI 框架：一个与平台无关的共享核心 + 三个独立的原生后端（Linux GTK 3、macOS AppKit、Windows Win32）。**实验性项目，不是生产版本。**
这是首个公开发布版本，附带两个预编译（`--release`）的展示 Demo：

- **Luna TSX Todo** —— 由 `luna-tsx` 在编译期把 TSX 编译成 MoonBit 的待办应用；
- **Luna Native** —— 计数器、文本输入、3 列 CSS Grid 操作栏、原生菜单、多窗口、剪贴板与对话框的示例应用。

## 本版亮点（宿主协议 v4）

- 纯 MoonBit 实现的 **Taffy 布局引擎**：Block、Flexbox、完整 CSS Grid（6,604/6,604 个非 float 的上游 Gentest 夹具通过），已集成进核心。
- 通过 `moonbitlang/core/async` 的 **`ExternalEventLoop`** 在桌面主线程上做非阻塞异步 I/O（定时器、文件、HTTP、WebSocket、子进程），GTK / AppKit / Win32 三个后端都与窗口事件共用同一个循环。
- **Solid 风格的细粒度响应式**：`Signal` / `Memo` / `Effect` / `Owner`，节点上的增量绑定与可取消的 `Resource`，更新只产生最小补丁。
- 编译期 **`luna-tsx` TSX → MoonBit 编译器**（纯 MoonBit，运行时和构建时都不需要 JS / Node）。
- **主窗口初始尺寸修复**：主窗口（window 0）此前忽略 `Window` 声明的宽高，应用会以 360×240 打开；现在新增 `SetWindowSize` 补丁（协议仍是 v4），Luna TSX Todo 会以声明的 460×560 打开。
- 首次提供三平台预编译发布包。

## 下载

| 平台 | Luna TSX Todo | Luna Native |
| --- | --- | --- |
| macOS **arm64（Apple Silicon）** | `luna-tsx-todo-@TAG@-macos-arm64.zip` | `luna-native-@TAG@-macos-arm64.zip` |
| Windows x64 | `luna-tsx-todo-@TAG@-windows-x64.zip` | `luna-native-@TAG@-windows-x64.zip` |
| Linux x64 | `luna-tsx-todo-@TAG@-linux-x64.tar.gz` | `luna-native-@TAG@-linux-x64.tar.gz` |

校验文件：`SHA256SUMS.txt`（`sha256sum -c SHA256SUMS.txt`）。

> **不支持 macOS x86-64（Intel）。** MoonBit 没有该平台的工具链，macOS 包仅提供 Apple Silicon（arm64），最低系统版本 macOS 13.0。

## 运行说明

- **macOS（arm64）**：需要 **macOS 13.0 及以上的 Apple Silicon（arm64）**；不支持 Intel（x86-64）。解压后把 `.app` 拖进“应用程序”。应用只做了 ad-hoc 签名、没有公证：在 macOS 13/14 上首次打开会被 Gatekeeper 拦截，可在 Finder 里**右键 → 打开**；在 **macOS 15 及以上**，Gatekeeper 往往会直接拦截下载来的未公证应用，即使右键 → 打开也不行，请在终端移除隔离属性后再打开：
  ```sh
  xattr -dr com.apple.quarantine "/Applications/Luna TSX Todo.app"
  xattr -dr com.apple.quarantine "/Applications/Luna Native.app"
  ```
- **Windows（x64）**：解压后双击 `.exe`。可执行文件没有代码签名，SmartScreen 可能提示“Windows 已保护你的电脑”，点“更多信息 → 仍要运行”。
- **Linux（x64）**：需要 GTK 3 运行库（Debian/Ubuntu：`sudo apt install libgtk-3-0`）和 X11 / Wayland 显示。`tar -xzf <包名>.tar.gz` 后执行 `./luna-tsx-todo` 或 `./luna-native`。

这些是未签名、实验性质的演示程序；发布前已在 GitHub Actions 的 Linux（Xvfb）、macOS arm64 和 Windows 运行器上对这些 `--release` 二进制跑过端到端冒烟测试。完整变更见 [CHANGELOG](https://github.com/Kai-GG/luna-native/blob/@TAG@/CHANGELOG.md)。

---

## English

Luna Native is an experimental MoonBit desktop UI framework: a platform-independent shared core plus three independent native backends (Linux GTK 3, macOS AppKit, Windows Win32). **Experimental, not production software.**
This is the first public release, shipping two prebuilt (`--release`) showcase demos:

- **Luna TSX Todo** — a todo app compiled at build time from TSX to MoonBit by `luna-tsx`;
- **Luna Native** — the sample app: counter, text input, a 3-column CSS Grid action bar, native menu, multiple windows, clipboard and dialogs.

### Highlights (host protocol v4)

- **Pure MoonBit Taffy layout engine**: Block, Flexbox and full CSS Grid (6,604/6,604 non-float upstream Gentest fixtures pass), integrated into the core.
- **Non-blocking async I/O on the desktop main thread** through `moonbitlang/core/async`'s **`ExternalEventLoop`** (timers, files, HTTP, WebSocket, child processes), sharing one loop with window events on GTK, AppKit and Win32.
- **Solid-style fine-grained reactivity**: `Signal` / `Memo` / `Effect` / `Owner`, incremental node bindings and cancellable `Resource`s; updates produce minimal patches.
- Compile-time **`luna-tsx` TSX → MoonBit compiler** (pure MoonBit, no JS or Node at build or run time).
- **Primary window initial sizing fix**: window 0 used to ignore the width/height declared in `Window` and opened at 360×240; a new `SetWindowSize` patch (protocol stays v4) makes Luna TSX Todo open at its declared 460×560.
- First prebuilt releases for all three desktop platforms.

### Downloads

| Platform | Luna TSX Todo | Luna Native |
| --- | --- | --- |
| macOS **arm64 (Apple Silicon)** | `luna-tsx-todo-@TAG@-macos-arm64.zip` | `luna-native-@TAG@-macos-arm64.zip` |
| Windows x64 | `luna-tsx-todo-@TAG@-windows-x64.zip` | `luna-native-@TAG@-windows-x64.zip` |
| Linux x64 | `luna-tsx-todo-@TAG@-linux-x64.tar.gz` | `luna-native-@TAG@-linux-x64.tar.gz` |

Checksums: `SHA256SUMS.txt` (`sha256sum -c SHA256SUMS.txt`).

> **macOS x86-64 (Intel) is not supported.** MoonBit ships no toolchain for it; the macOS archives are Apple Silicon (arm64) only, and require macOS 13.0 or later.

### Running the demos

- **macOS (arm64)**: requires **macOS 13.0 or later on Apple Silicon (arm64)**; Intel (x86-64) is not supported. Unzip and drag the `.app` to Applications. It is only ad-hoc signed and not notarized. On macOS 13/14 Gatekeeper blocks the first launch: use **right-click → Open** in Finder. On **macOS 15 and later**, Gatekeeper often blocks downloaded unsigned apps outright, even via right-click → Open; remove the quarantine attribute in Terminal, then open the app:
  ```sh
  xattr -dr com.apple.quarantine "/Applications/Luna TSX Todo.app"
  xattr -dr com.apple.quarantine "/Applications/Luna Native.app"
  ```
- **Windows (x64)**: unzip and double-click the `.exe`. The executables are not code-signed, so SmartScreen may warn; choose "More info → Run anyway".
- **Linux (x64)**: needs the GTK 3 runtime (Debian/Ubuntu: `sudo apt install libgtk-3-0`) and an X11 or Wayland display. Run `tar -xzf <archive>.tar.gz`, then `./luna-tsx-todo` or `./luna-native`.

These are unsigned, experimental demos. Before publishing, the `--release` binaries were smoke-tested end to end on GitHub Actions runners (Linux under Xvfb, macOS arm64, Windows). Full changes: [CHANGELOG](https://github.com/Kai-GG/luna-native/blob/@TAG@/CHANGELOG.md).
