# 测试与 CI（Testing）

三层测试，由下到上：

1. **核心与示例单元测试（无界面，native 与 JS 两个目标）**
   `moon test core examples --target native` 和 `--target js`。覆盖：补丁与 diff
   （含重排、换父节点、kind 变化）、树校验、布局（固定尺寸与夹逼）、信号与“一事件一提交”、
   受控输入不回显、被拒绝批次/摆放/协议版本/非法树的错误路径、`MemoryHost` 的协议规则、
   `TracingHost` 的输出格式，以及示例应用在 `MemoryHost` 上的完整交互（含 CJK 与非 BMP 文本）。
2. **后端白盒测试（需要显示）**
   `desktop/gtk` 的白盒测试在 Xvfb 中创建真实 GTK 窗口：挂载、原生点击、子树替换、事件丢弃、
   Unicode、输入框编辑事件。`NO_AT_BRIDGE=1 xvfb-run -a moon test --target native`。
3. **端到端：同一个示例应用 + 原生输入 + 轨迹断言**
   应用以 `--trace` 启动，向 stdout 输出 `luna: ...` 行（见 `host-protocol.md`），
   脚本驱动真实窗口并同时检查原生控件状态与轨迹：

   | 平台 | 脚本 | 驱动方式 | 检查 |
   | --- | --- | --- | --- |
   | Linux | `tests/gtk-app.sh` | xdotool（X11 XTEST 鼠标与键盘）、`windowsize`、`windowclose` | 点击两个按钮、键入、视口变化、关闭；轨迹中无回显 |
   | macOS | `tests/macos-app.sh` | System Events（点击按钮、设置焦点、调整窗口大小、关闭）+ CGEvent（Unicode 键入） | 按钮、ASCII 键入、CJK 与非 BMP 键入、缩放、关闭；轨迹 |
   | Windows | `tests/windows-app.ps1` | 窗口消息：`BM_CLICK`、`WM_SETTEXT`、`MoveWindow`、`WM_CLOSE` | 原生控件文本、**原生控件矩形与共享布局逐像素一致**（缩放前后）、轨迹 |
   | Windows | `tests/windows-physical.ps1` | `SendInput`：真实鼠标点击与 Unicode 键击 | 点击按钮、向输入框键入 CJK 字符，核对原生控件与核心；CI 门禁 |

   旧的低层脚本（`gtk-input.sh`、`gtk-text.sh`、`windows-text.ps1`、`macos-text.sh`）
   仍然保留，直接验证后端而不经过示例应用。

另有 `tests/layering.sh`（包依赖方向）与 `tests/platform-stubs.sh`（在不匹配的系统上，
Windows/macOS 后端干净地失败而不是崩溃）。

## 在 CI 上运行

`.github/workflows/ci.yml`：ubuntu-latest、macos-latest（arm64）、windows-latest 各一个作业。
MoonBit 通过官方安装脚本安装（取当前最新版；每个作业打印 `moon version`）。
**macOS x86-64 不受支持**：MoonBit 官方不提供该平台的工具链（安装脚本只面向 Darwin arm64、
Linux x86_64/aarch64，Windows x64 另有 zip）。一个未经验证的想法：在 ARM Mac 上用
`clang -arch x86_64` 交叉编译生成的 C——**未测试**。

## 本地运行

```sh
moon test core examples --target native
moon test core examples --target js
NO_AT_BRIDGE=1 xvfb-run -a moon test --target native           # 含 GTK 白盒测试
moon build cmd/counter --target native && xvfb-run -a sh tests/gtk-app.sh
sh tests/layering.sh
```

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
