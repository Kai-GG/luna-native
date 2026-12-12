# Luna Native

简体中文 | [English](README.en.md)

**MoonBit 共享核心 + 三个独立的桌面原生后端（Linux GTK 3、macOS AppKit、Windows Win32）。**
同一份 MoonBit 应用代码在三个桌面上运行，窗口、布局、文本、按钮、单行输入、缩放、键盘/鼠标事件走原生控件。
只做桌面，不以移动端、Web 或终端为目标。**实验性项目，不是生产版本。**

> **English summary.** Luna Native is an experimental MoonBit UI framework for
> desktops. A platform-independent core (element tree, signals with
> one-commit-per-event batching, id-keyed diff, box layout, a versioned host
> protocol) is applied by three independent native backends — GTK 3, AppKit and
> Win32 — that talk to the core only through the `core.Host` trait. The same
> sample app (`examples/counter`: counter + text input) runs on all three. The
> design follows [NSH](https://nsh.dev/docs/architecture/) and
> [NSGo](https://github.com/nsgo-dev/nsgo/blob/main/ARCHITECTURE.md); see
> [`docs/architecture.md`](docs/architecture.md) for what was and was not
> borrowed. The status table below separates what is verified, only built, and
> not verified. License: Apache-2.0.

## 架构一览

```
cmd/counter*  ──►  desktop/{gtk,macos,windows}   (C 垫片 + MoonBit 适配器，实现 core.Host)
      │                         │
      └──► examples/counter ───►├──► core  元素树 · Signal/Runtime · diff/补丁 · 弹性布局 · 事件 · Host 协议 v4
            （应用，只依赖 core）        MemoryHost（无界面参考宿主）· TracingHost（稳定轨迹）
```

- 应用写成 `App { runtime, view, on_event }`：状态放在 `Signal` 里，`view` 是纯函数；
  每个宿主事件至多触发一次视图求值、一次 diff、一个补丁批。
- 后端各自一个目录，只通过宿主协议与核心交互；包依赖方向由 `tests/layering.sh` 在 CI 中强制。
- 文档：[架构与取舍](docs/architecture.md) · [宿主协议 v4](docs/host-protocol.md) ·
  [测试与 CI](docs/testing.md) · [平台后端笔记](docs/platform-hosts.md) · [CHANGELOG](CHANGELOG.md)

## 快速开始

安装 [MoonBit](https://www.moonbitlang.com/download/)（开发验证用的版本是 0.1.20261126）。

```sh
moon test core examples --target native        # 核心与示例测试（无界面）
moon test core examples --target js            # 同一批测试在 JS 目标上
moon run cmd/counter --target native           # Linux：需要 libgtk-3.so.0、C 编译器和 X11/Wayland 显示
moon run cmd/counter_macos --target native     # 在 macOS 上
moon run cmd/counter_windows --target native   # 在 Windows 上（需要 MSVC 环境）
```

示例应用：计数器（加一、重置）、一个文本输入框（输入名字后显示问候语）、原生菜单栏（Actions）、16×16 RGBA 窗口图标、浅色/深色主题感知、剪贴板读写、原生弹窗（消息框与文件对话框）、可打开的次级 Inspector 窗口与可拦截的关闭确认，以及一个可滚动的设置区（“Shout”复选框、“Lock counter”开关、多行笔记与 Ctrl/Cmd+R、Esc、Tab 快捷键）。加 `--trace`
参数会把核心与后端之间的每个批次、帧和事件打印成稳定的 `luna: ...` 行。

```moonbit
pub impl @core.App for CounterApp with on_event(self, event) {
  match event {
    Pressed(id) => if id == id_increment { self.count.update(fn(n) { n + 1 }) } ...
    TextChanged(id, text) => if id == id_name { self.name.set(text) }
    _ => ()
  }
}
// 每个平台的启动器只有：打开宿主 → @sample.launch(host)
```

## 平台支持状态（如实记录）

“**已验证**”是我们实际观察到、并能在 CI 日志或下列记录中复现的内容；“**仅编译**”表示只确认能编译/链接；
“**未验证**”就是没有验证。

阶段一目标是“同一套应用逻辑在三个桌面上完成基本交互”。**阶段一由项目所有者在真机上验证**
（下表“真机”列是所有者此前提交的验证记录，本仓库作者没有亲自在这些真机上观察）。
v0.2 的示例应用（计数器 + 重置 + 输入）以及下面的 CI 端到端测试，则是本仓库自己的自动化证据。

| | Linux（GTK 3） | macOS（AppKit，arm64） | Windows（Win32，x64） |
| --- | --- | --- | --- |
| 核心测试（native / JS） | **已验证**：CI + 本地，native 与 JS 全部通过 | **已验证**：CI（macOS 26 arm64 runner）native 通过；真机 15.7.1 arm64 上早期记录 10/10 | **已验证**：CI（Windows Server 2025 runner）native 通过；真机 Windows 11 build 22631 上早期记录通过 |
| 后端构建 | **已验证**（CI） | **已验证**（CI） | **已验证**（CI，MSVC） |
| 窗口、标签、按钮、点击更新 | **已验证**（Xvfb + xdotool 真实 X11 鼠标事件，CI + 本地） | **已验证**：CI 经 System Events 点击；真机早期原型记录通过 | **已验证**：CI 经 `BM_CLICK`；真机早期原型记录通过 |
| 单行输入（ASCII） | **已验证**（xdotool 键盘） | **已验证**：CI（System Events 键入）；真机早期记录通过 | **已验证**：CI 经 `WM_SETTEXT`（不是键盘）；真机早期记录通过 |
| 单行输入（CJK、非 BMP） | 部分：白盒测试用 `GtkEntry` 编辑事件注入，**没有**用键盘键入 | **已验证**：CI（CGEvent Unicode）；真机早期记录通过（CJK + U+1F319） | **已验证**：CI 经 `WM_SETTEXT`；真机早期记录通过（含非 BMP）；SendInput 键击也通过（见“真实键盘/鼠标”行） |
| 文本测量（平台文本引擎喂给共享布局） | **已验证**：GTK/Pango 度量，CI 断言标签高度非空；布局帧由点击落点验证 | **已验证**：CI 中按钮原生尺寸等于轨迹帧（辅助功能框架允许 ≤2 点偏差）；真机未跑 | **已验证**：GDI `DrawText` 度量；CI 中原生控件矩形与轨迹帧逐像素一致 |
| 窗口大小变化 | **已验证**（xdotool `windowsize`，帧一致） | 已验证：CI 通过 System Events 调整窗口并收到 `Resized`；按钮尺寸与轨迹帧一致，其余控件**未**逐一比较 | **已验证**：CI 缩放前后原生控件矩形与轨迹帧逐像素一致 |
| 复选框、开关（toggle）、多行输入、滚动容器 | **已验证**（CI，Xvfb + xdotool：点击切换、`Toggled` 事件、禁用按钮不再响应点击、多行键入与回车、滚轮滚动并上报偏移，`GDK_SCALE=2` 下同样通过） | **已验证**（CI：System Events 点击 `AXCheckBox`、键入多行文本，CGEvent 滚轮；控件状态与轨迹一致） | **已验证**（CI：`BM_CLICK`/`BM_GETCHECK`、`EM_REPLACESEL`、`WM_VSCROLL`；`IsWindowEnabled` 与轨迹一致；100% 与强制 150% 缩放两遍）。开关在 Win32 上是“按下式”切换按钮（没有原生 switch）；**滚轮**消息路径只在代码中，CI 用 `WM_VSCROLL` 验证 |
| 焦点与 Tab 遍历、快捷键、选区事件 | **已验证**（CI：Escape/Ctrl+R/Tab 到达核心，核心发出的 `Focus` 补丁移动焦点并回报，跳过被禁用控件，多行选区事件） | **已验证**（CI：`key code` 与 `keystroke ... using command down`；Tab 被宿主吞掉并由核心遍历；程序性焦点变化靠 0.1 秒周期事件发现） | **已验证**（CI：向控件投递 `WM_KEYDOWN` 的 Escape/Tab；**Ctrl 等修饰键的快捷键只在代码中**，因为 `GetKeyState` 无法由投递的消息伪造；选区事件靠轮询 `EM_GETSEL`，CI 未单独断言） |
| 桌面集成：多窗口、标题/图标、菜单、剪贴板、关闭拦截 | **已验证**（CI，Xvfb + xdotool：原生 `GtkMenuBar` 点击、剪贴板读写往返、次级窗口打开/点击更新主窗口计数/改主窗口标题并经 `xdotool getwindowname` 校验/关闭、`gtk_window_get_icon` 图标白盒校验、`Confirm close` 首次关闭拦截后二次关闭） | **已验证**（CI，System Events：原生 macOS 菜单栏点击、剪贴板读写往返、次级窗口打开/交互/改主标题/关闭、`Confirm close` 关闭拦截后二次关闭；Dock 图标视觉外观**未验证**） | **已验证**（CI，窗口消息：`WM_GETICON` 图标与 `GetMenu` 菜单栏校验、菜单命令、剪贴板读写往返、次级窗口打开/交互/改主标题/关闭、`Confirm close` 关闭拦截后二次关闭） |
| 原生对话框（消息 / 打开 / 保存） | **已验证**（CI：`GtkMessageDialog` 弹窗确认 + `GtkFileChooserDialog` 保存对话框取消）；打开文件对话框已实现，CI 未单独触发 | **部分验证**（CI：`NSAlert` 弹窗确认通过）；`NSOpenPanel`/`NSSavePanel` 已实现并编译，**CI 未驱动** | **部分验证**（CI：`MessageBoxW` 弹窗确认通过）；`GetOpenFileNameW`/`GetSaveFileNameW` 已实现并编译，**CI 未驱动** |
| 浅色/深色主题与光标 | **已验证**（CI：`GTK_THEME=Adwaita:dark` 报告 `luna: theme dark`；白盒测试通过 `GtkSettings` 触发实时 `ThemeChanged(Dark)`；`SetCursor` 补丁通过，光标视觉形状**未验证**） | **部分验证**（CI：启动时报告系统主题 `luna: theme ...`，`SetCursor` 补丁通过）；实时系统主题切换（KVO）、光标视觉外观与无 `wait` 光标**未验证** | **部分验证**（CI：启动时读取注册表报告 `luna: theme ...`，`SetCursor` 补丁通过）；实时系统主题切换（`WM_SETTINGCHANGE`）与光标视觉外观**未验证** |
| 真实键盘/鼠标 | 键盘与鼠标均为 XTEST（OS 级注入） | 按钮用辅助功能 `AXPress`，另有一次 CGEvent 鼠标点击；键盘是 CGEvent；都是合成输入，**没有**物理键盘/鼠标 | 窗口消息为主；`SendInput`（OS 级注入的鼠标点击与 Unicode 键击）测试在 CI 中通过 |
| 输入法（IME）组合 | **部分验证**（CI：GTK 内置组合表，`dead_acute` + `a` 报告 `Composition("´")` → `Composition("")` → 提交 `á`）；ibus/fcitx 等真实输入法**未验证** | **已实现，未验证**：用 `hasMarkedText`/`markedRange` 报告组字，CI 没有触发过（曾观察到拼音输入法干扰模拟按键，故测试切换到 ABC） | **不支持**：`EDIT` 控件自行处理 IME 组字，宿主不报告 `Composition`（提交后的 `TextChanged` 照常）；**未验证** |
| 高 DPI / 缩放因子 | **已验证**（CI，Xvfb 下 `GDK_SCALE=2`：报告缩放 200，点击与逻辑帧一致）；真实高分屏、分数缩放、Wayland 缩放**未验证** | **仅编译 + CI 在 100% 下运行**：宿主读取 `backingScaleFactor` 并响应缩放变化，但 CI 没有 2x 屏幕，2x/Retina **未验证** | **部分验证**：per-monitor DPI v2；CI 用 `LUNA_FORCE_SCALE=150` 覆盖走通了换算、字体与测量；**没有**在真实高 DPI 显示器上跑过，`WM_DPICHANGED`（跨显示器拖动）**未验证** |
| 其他环境 | Wayland、真实窗口管理器**未验证** | macOS x86-64：**不支持**——MoonBit 官方不提供该平台工具链；其他 macOS 版本**未验证** | 其他 Windows 版本**未验证** |
| 打包、签名、安装器、无障碍 API | **没有** | **没有** | **没有** |

补充说明：

- **真机验证记录（所有者提交，日期 2026-12-06 前后）**：macOS 15.7.1 ARM64 与 Windows 11 build 22631 x64 上
  各通过 9 项早期核心测试（后续文本输入后为 10 项）；原生计数器的窗口、缩放、按钮动作与关闭各自被驱动过；
  文本输入：Windows 用 `WM_SETTEXT` 注入（含非 BMP），macOS 用 System Events 键入 ASCII、CGEvent 键入 CJK 与
  U+1F319，均为合成输入，不是物理键盘或 IME。这些真机记录针对的是 0.1 原型（单标签 + 单按钮应用与独立的文本测试应用）。
- **最新 0.3 示例应用目前仅在 CI runner 上自动验证**（Ubuntu、Windows Server 2025、macOS 26 arm64 虚拟机），
  尚未在最新代码上做真机验证；runner 是否等价于用户桌面（多显示器、IME、辅助功能设置）没有保证。
- **Windows 真机曾发现**：同步 `WM_SIZE`/`WM_COMMAND` 可能不唤醒 `GetMessage` 循环，已改为投递 `WM_APP`
  消息（`b17cc8d`），当前代码包含该修复。
- 三个后端各自使用进程级全局宿主状态：每进程一个宿主实例，但单个宿主支持打开多个原生窗口（协议 v4）。

## 当前契约与限制

- 元素种类：`column`、`row`、`scroll`、`label`、`button`、`input`、`checkbox`、`toggle`、`textarea`；
  布局是单行 flexbox 子集（`grow`/`shrink`/`min`/`max`、对齐、`justify`、内边距、`gap`），
  标签会按平台文本引擎的度量换行；没有字体/颜色等文本样式、没有 grid 或绝对定位。
- 桌面集成与事件（协议 v4）：多窗口（`App::windows()`）、窗口标题与 RGBA 图标、原生菜单栏、8 种标准光标、剪贴板读写、打开/保存/消息对话框、浅色/深色主题感知与可拦截关闭（`CloseRequested` + `Runtime::cancel_close()`）；完整事件与补丁清单见 [`docs/host-protocol.md`](docs/host-protocol.md)，版本号 `core.protocol_version` 现为 4。
- 视图更新策略：经基准测试（503 节点全提交 275 µs、1,003 节点 585 µs，见 [`docs/architecture.md`](docs/architecture.md#51-视图更新开销测量与决定为何暂不引入细粒度响应式)），明确保持纯函数 `view` + 影子树 diff，暂不引入细粒度响应式图。
- 所有宿主调用都在平台 UI 线程上串行发生；应用处理器也在该线程，长处理会卡界面。
- 没有无障碍 API、系统托盘/通知、打包签名；完整的缺口清单见
  [`docs/architecture.md`](docs/architecture.md#6-已知缺口与未决问题)。

## 许可证

Apache License 2.0，见 [LICENSE](LICENSE)。
