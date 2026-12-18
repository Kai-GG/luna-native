# Luna Native @TAG@

**简体中文** · [English below](#english)

Luna Native 是一个实验性的 MoonBit 桌面 UI 框架：一个与平台无关的共享核心 + 三个独立的原生后端（Linux GTK 3、macOS AppKit、Windows Win32）。**实验性项目，不是生产版本。**
本版附带三个预编译（`--release`）应用：

- **Luna Repo Explorer** —— 全部用 `.luna.tsx` 写成的 *GitHub 仓库浏览器与离线笔记工作台*（0.4.0 引入）。通过原生 HTTPS 读取仓库信息、Issue 和头像，并用本地文件保存书签、笔记与偏好；本版修复了 Issue 行里徽章 / 药丸错位与被拉伸的问题，并打磨布局（`flexShrink: 0`、`flexWrap: wrap`）；
- **Luna TSX Todo** —— 由 `luna-tsx` 在编译期把 TSX 编译成 MoonBit 的待办应用，套用主题配色；
- **Luna Native** —— 计数器、文本输入、3 列 CSS Grid 操作栏、原生菜单、多窗口、剪贴板与对话框的示例应用。

## 本版亮点（v0.4.2，宿主协议 v7）

0.4.2 是 0.4.1 之上的 **macOS 修复版本**（PR #29），宿主协议不变（仍为 v7）。

- **macOS 带装饰的 `<Text>`**（`padding` 加 `backgroundColor` / `borderRadius` / `border`，例如 Repo Explorer 的 `StatusBadge` 药丸）：不再使用绕过图层的 `LunaLabelCell`（层支持的 `NSTextField` 从不调用它的 `drawInteriorWithFrame:inView:`，导致文字贴在药丸左上角），改为 `LunaDecoView` 背板（背景、圆角、分边边框、右键菜单、光标）加缩进的透明 `NSTextField`，徽章文字现在居中，并与同一行的其他文字干净对齐。
- **macOS `<Input>`**：只设置 `backgroundColor` 时保留原生边框（bezel）与垂直居中，由控件自己绘制背景色；使用自定义边框时去掉原生 bezel，文字在边框内以 4pt 边距居中。
- **真实像素级验证**：macOS CI 现在把窗口渲染成位图，检查药丸内边距带中没有文字像素、药丸内部有文字（并确认带背景的输入框仍保留 bezel）；Windows CI 同样验证了 Win32 药丸的内边距（文本框缩进、内边距环已绘制）。
- 沿用 0.4.1 的全部特性。仍**仅支持 macOS 13.0 及以上的 Apple Silicon（arm64）**，不支持 x86-64（Intel）；macOS 15 及以上请用下方 `xattr -dr com.apple.quarantine` 命令移除三个 `.app` 的隔离属性。

## 0.4.1 回顾（宿主协议 v7）

0.4.1 是 0.4.0 之后的**框架加固版本**（PR #22–#27）：对照真实的 Repo Explorer 审查并修复了每一层。

- **宿主协议 v7（#27）**：叶子 `<Text>` 的 padding 在三个平台上都会向内缩进（修复徽章 / 药丸文字贴在左上角、药丸被拉伸）；分边的边框宽度（如 `borderBottomWidth: 1` 只画底边）；`overflow: hidden|clip`；GTK 上圆角 `<Image>` 按圆角裁剪（`borderRadius: 999` 的圆形头像）；水平滚动（`<Scroll>` 的 `overflowX: scroll`，GTK / AppKit / Win32 均已实现）。自定义宿主需要迁移：`SetVisualStyle(id, visual, box)`。
- **核心与 Taffy 布局（#25）**：标签 `MinContent` 取最宽的不可断单词，并修复 `known.width` 换行（不再出现 `4 / .`、`ope / n` 这样的单词中间被压断）；`<Image>` 尺寸（不再重复计入 padding / border，也不会超出可用宽度）；`sync_children` 与重新挂接（reparenting）修复；受控输入的对账（被拒绝的编辑会回填）；已关闭的次级窗口的标题更新被丢弃；`ScrollTo` 在同一轮重排之后再执行；Tab 焦点跳过 `display: none`。
- **TSX 编译器（#22）**：`%` 按 100 换算（原先错了 100 倍）；`inset` 默认为 `auto`；`<Grid>` / `<Block>` 在动态或展开样式下保持其 display；部分 `...spread`（padding / margin / border / inset / gap / overflow）保留基础样式的其余边与轴；`<Scroll overflowX>` 保留纵向滚动。
- **三平台原生后端**：
  - **macOS（#23）**：修复 `SetEnabled` / `SetSelected` / `SetSelection` 导致的崩溃；`<TextArea>` 高度与点击区域；原生 `Select` / `Progress` / `Slider` 度量；`masksToBounds` 圆角裁剪。
  - **Linux GTK（#24）**：修复 `GdkPixbuf` 泄漏；`<Input>` 最小宽度；`0x0` 控件隐藏；滚动区域内的右键菜单裁剪。
  - **Windows Win32（#26）**：次级窗口关闭顺序；带颜色容器的子控件背景；原生 `Select` / `Progress` / `Slider` 度量；多显示器 DPI 改进。
- **`Luna Repo Explorer` 布局打磨**：序号 / 状态徽章 / 评论数不收缩（`flexShrink: 0`），侧栏信息行换行（`flexWrap: wrap`）。
- 沿用 0.4.0 的特性：视觉样式与明暗主题、`Image` / `Select` / `Progress` / `Slider`、右键菜单与快捷键、跨平台原生 HTTP/HTTPS（零 OpenSSL，macOS 二进制只链接 `libSystem`）、Apache-2.0 `NOTICE`（每个压缩包和 `.app` 都附带 `LICENSE`、`NOTICE`、`taffy/LICENSE-MIT`）。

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

- **Luna Repo Explorer** — a *GitHub Repo Explorer & Offline Notes Workbench* written entirely in `.luna.tsx` (introduced in 0.4.0). It reads repository metadata, issues and the owner's avatar over native HTTPS and keeps bookmarks, notes and preferences in local files; this release fixes the misaligned / stretched badges and pills in issue rows and polishes the layout (`flexShrink: 0`, `flexWrap: wrap`);
- **Luna TSX Todo** — a todo app compiled at build time from TSX to MoonBit by `luna-tsx`, styled with the theme palette;
- **Luna Native** — the sample app: counter, text input, a 3-column CSS Grid action bar, native menu, multiple windows, clipboard and dialogs.

### Highlights (v0.4.2, host protocol v7)

0.4.2 is a **macOS fix release** on top of 0.4.1 (PR #29); the host protocol is unchanged (still v7).

- **macOS decorated `<Text>`** (`padding` plus `backgroundColor` / `borderRadius` / `border`, e.g. Repo Explorer's `StatusBadge` pills): the layer-bypassed `LunaLabelCell` (its `drawInteriorWithFrame:inView:` is never called on a layer-backed `NSTextField`, which pinned the text to the pill's top-left corner) is replaced by a `LunaDecoView` backdrop (background, radius, per-side borders, context menu, cursor) with an inset transparent `NSTextField`. Badge text is now centred and aligns cleanly with the sibling text in the same row.
- **macOS `<Input>`**: with only a `backgroundColor` it keeps the native bezel and vertical centring and draws the colour itself; with a custom border the bezel is dropped and the text is centred inside the border with a 4pt margin.
- **Real pixel-level verification**: macOS CI now renders the window into a bitmap and checks that the padding bands of a pill hold no text pixels while the pill interior has ink (and that an input with a background stays bezeled); Windows CI verifies the Win32 pill inset the same way (text box inset, padding ring painted).
- Everything from 0.4.1 carries over. Still **macOS 13.0+ on Apple Silicon (arm64) only**; x86-64 (Intel) is not supported. On macOS 15 and later, use the `xattr -dr com.apple.quarantine` commands below for all three `.app` bundles.

### 0.4.1 recap (host protocol v7)

0.4.1 is the **framework-hardening release** after 0.4.0 (PRs #22–#27): every layer was audited against the real Repo Explorer and fixed.

- **Host protocol v7 (#27)**: leaf `<Text>` padding now insets the text on all three platforms (fixes badge / pill text stuck in the top-left corner and stretched pills); per-side border widths (`borderBottomWidth: 1` paints only the bottom edge); `overflow: hidden|clip`; GTK `<Image>` clipped to its corner radius (circular avatars with `borderRadius: 999`); horizontal scrolling (`overflowX: scroll` on `<Scroll>`, on GTK, AppKit and Win32). Custom hosts must migrate to `SetVisualStyle(id, visual, box)`.
- **Core and Taffy layout (#25)**: a label's `MinContent` is its widest unbreakable word and `known.width` wrapping is fixed (no more crushing mid-word such as `4 / .` or `ope / n`); `<Image>` sizing (padding and border no longer counted twice, never wider than offered); `sync_children` and reparenting fixes; controlled-input reconciliation (refused edits are sent back); a queued title for a closed secondary window is dropped; `ScrollTo` is applied after the same turn's relayout; Tab skips `display: none`.
- **TSX compiler (#22)**: `%` is divided by 100 (it was 100x too large); `inset` defaults to `auto`; `<Grid>` / `<Block>` keep their display under dynamic or spread styles; partial `...spread` (padding / margin / border / inset / gap / overflow) keeps the base's other sides and axes; `<Scroll overflowX>` keeps vertical scrolling.
- **Three native backends**:
  - **macOS (#23)**: fixes crashes in `SetEnabled` / `SetSelected` / `SetSelection`; `<TextArea>` height and click area; native `Select` / `Progress` / `Slider` measurement; `masksToBounds` clipping.
  - **Linux GTK (#24)**: `GdkPixbuf` leak fix; `<Input>` min-width; `0x0` widgets are hidden; context-menu clipping inside scroll areas.
  - **Windows Win32 (#26)**: secondary-window close order; background of children of coloured containers; native `Select` / `Progress` / `Slider` measurement; multi-monitor DPI improvements.
- **Luna Repo Explorer layout polish**: the rank, state badge and comment count never shrink (`flexShrink: 0`) and the sidebar facts row wraps (`flexWrap: wrap`).
- Carried over from 0.4.0: visual styling and light/dark theme, `Image` / `Select` / `Progress` / `Slider`, context menus and shortcuts, cross-platform native HTTP/HTTPS with zero OpenSSL (the macOS binaries link `libSystem` only), and the Apache-2.0 `NOTICE` (every archive and `.app` ships `LICENSE`, `NOTICE` and `taffy/LICENSE-MIT`).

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
