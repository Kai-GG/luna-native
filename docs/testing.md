# 测试与 CI（Testing）

三层测试，由下到上：

1. **核心与示例单元测试（无界面，native 与 JS 两个目标）**
   `moon test core examples --target native` 和 `--target js`。覆盖：补丁与 diff
   （含重排、换父节点、kind 变化、`SetChecked`/`SetEnabled`）、树校验、布局（固定尺寸与夹逼、`scroll`）、信号与“一事件一提交”、
   Tab 焦点遍历（跳过禁用控件）、`Runtime` 的 `focus/select/scroll_to` 命令、
   受控输入不回显、被拒绝批次/摆放/协议版本/非法树的错误路径、`MemoryHost` 的协议规则、
   `TracingHost` 的输出格式，以及示例应用在 `MemoryHost` 上的完整交互（含 CJK 与非 BMP 文本）。
2. **后端白盒测试（需要显示）**
   `desktop/gtk` 的白盒测试在 Xvfb 中创建真实 GTK 窗口：挂载、原生点击、子树替换、事件丢弃、
   Unicode、输入框编辑事件、复选框/开关/多行输入/滚动容器的创建、状态与事件。`NO_AT_BRIDGE=1 xvfb-run -a moon test --target native`。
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
   | Windows | `tests/windows-physical.ps1` | `SendInput`：真实鼠标点击与 Unicode 键击 | 点击按钮、向输入框键入 CJK 字符，核对原生控件与核心；CI 门禁 |

   旧的低层脚本（`gtk-input.sh`、`gtk-text.sh`、`windows-text.ps1`、`macos-text.sh`）
   仍然保留，直接验证后端而不经过示例应用。

另有 `tests/layering.sh`（包依赖方向）与 `tests/platform-stubs.sh`（在不匹配的系统上，
Windows/macOS 后端干净地失败而不是崩溃）。

## 在 CI 上运行

`.github/workflows/ci.yml`：ubuntu-latest、macos-latest（arm64）、windows-latest 各一个作业。
MoonBit 通过官方安装脚本安装（取当前最新版；每个作业打印 `moon version`）。
**macOS x86-64 不支持**：MoonBit 官方不提供该平台的工具链（安装脚本只面向 Darwin arm64、Linux x86_64/aarch64，Windows x64 另有 zip）。

## 本地运行

```sh
moon test core examples --target native
moon test core examples --target js
moon bench core --target native --release                      # 视图更新开销基准（见 docs/architecture.md 5.1）
NO_AT_BRIDGE=1 xvfb-run -a moon test --target native           # 含 GTK 白盒测试
moon build cmd/counter --target native && xvfb-run -a sh tests/gtk-app.sh
sh tests/layering.sh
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
