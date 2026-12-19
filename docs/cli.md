# `luna` 命令行

`luna`（源码在 `cmd/luna`）把 TSX 应用从“新建”到“发布”的几步串成四个子命令：

| 命令 | 作用 |
| --- | --- |
| `luna new <name>` | 生成一个能直接构建、带无界面测试的多文件 TSX 桌面工程 |
| `luna dev` | 编译 → 构建 → 运行，并在 `.luna.tsx` 变化时重新生成、重建、重启 |
| `luna check` | `luna-tsx --check`（生成文件是最新的）加 `moon check` |
| `luna bundle` | release 构建并打成当前平台的发布包 |

编译器 `luna-tsx` 仍是独立命令，用法与行为完全不变（CI 与现有脚本继续直接调用它）；`luna` 只是复用它的编译、依赖发现与增量判断，不重复实现。

## 安装

```sh
moon build cmd/luna --target native
# Linux / macOS: _build/native/debug/build/cmd/luna/luna.exe
# Windows:       _build\native\debug\build\cmd\luna\luna.exe
```

把生成的可执行文件放进 `PATH` 即可。`luna` 要调用 `moon`（构建与检查）；`luna bundle` 在 macOS 上还会用到 `codesign` 与 `ditto`，Linux 上用 `tar`，Windows 上用 PowerShell 的 `Compress-Archive`。

退出码：`0` 成功；`1` 命令失败（编译错误、构建失败、检查不通过）；`2` 用法或 I/O 错误。

## `luna new`

```sh
luna new <project-name> [--template basic|workbench] [--dir <path>] [--luna-path <path>] [--force]
```

在 `<dir>/<project-name>` 里生成：

```text
moon.mod                  模块（依赖 luna-native/luna）
moon.work                 仅 --luna-path 时：把本地 luna-native 源码作为工作区成员
luna.json                 luna CLI 的工程清单：入口、各平台启动包
app/app.luna.tsx          入口
app/components.luna.tsx   共享组件、助手函数与常量（被入口导入）
app/format.luna.tsx       （workbench）纯助手模块：import { formatBytes, ACCENT } from "./format.luna.tsx"
app/app.gen.mbt           生成的 MoonBit（提交进仓库，和 .luna.tsx 一起评审）
app/launch.mbt            把生成的 View 交给窗口后端
app/app_wbtest.mbt        无界面 MemoryHost 测试：moon test app
cmd/main, cmd/main_macos, cmd/main_windows   GTK 3 / AppKit / Win32 启动包
README.md, .gitignore
```

- `basic`（默认）：一个计数器，演示跨文件组件、助手函数和常量。
- `workbench`：`SplitPane` + `Tabs` + `VirtualList` 和一个响应式 `<ContextMenu>`，并从独立文件导入助手。
- `--luna-path <checkout>`：生成 `moon.work`，让新工程直接对本地 Luna Native 源码构建，离线可用（`tests/luna-cli.sh` 就是这样验证的）。不给则依赖已发布的 `luna-native/luna` 模块。
- 目标目录已存在且非空时拒绝写入，除非 `--force`。

## `luna dev`

```sh
luna dev [entry.luna.tsx] [--dir <path>] [--package <pkg>] [--once] [--no-run] [--dry-run]
         [--run-with <prog>] [--interval <ms>] [--polls <n>]
```

1. 编译入口及其**传递导入**的全部 `.luna.tsx`（与 `luna-tsx --watch` 使用同一套依赖发现），写出 `.gen.mbt`；
2. `moon build <启动包> --target native`；
3. 启动应用，然后按 `--interval`（默认 300 ms）轮询这些文件的 mtime 与大小；
4. 有文件变化：重新生成，重建，先请求优雅退出（3 秒后强杀）旧进程，启动新构建。

编译或构建出错时，把 `file:line:col` 诊断打印出来，**旧的应用继续运行**；下次保存再试，修好后自动恢复。入口省略时读取 `luna.json`。

无显示环境与 CI：`--no-run` 只构建不启动；`--once` 编译、构建、运行到应用退出后结束；`--run-with xvfb-run` 之类让应用跑在包装程序下；`--polls <n>` 在 n 次轮询后退出；`--dry-run` 只打印步骤，不写、不构建、不启动。

默认启动包：`luna.json` 里的 `package`，否则 `cmd/main`（macOS 加 `_macos`，Windows 加 `_windows` 后缀）。

## `luna check`

```sh
luna check [entry.luna.tsx] [--dir <path>] [--package <pkg>] [--tsx-only]
```

任何 `.luna.tsx` 有错误、对应 `.gen.mbt` 缺失或过期，或 `moon check` 失败时返回 1；什么都不写。`--tsx-only` 只检查生成文件，跳过 `moon check`。适合放进 CI。

## `luna bundle`

```sh
luna bundle [--dir <path>] [--package <pkg>] [--out <dir>] [--name <name>] [--version <v>]
            [--platform linux|macos|windows] [--dry-run]
```

用 `moon build --release --target native` 构建启动包并打包到 `dist/`（`--out` 可改）：

| 平台 | 产物 | 内容 |
| --- | --- | --- |
| Linux | `<name>-<version>-linux-x64.tar.gz` | 可执行文件、`README.txt`、`LICENSE`、`NOTICE`、`taffy/LICENSE-MIT` |
| macOS | `<name>-<version>-macos-arm64.zip` | 经 `scripts/package-macos.sh` 生成并临时签名的 `.app` |
| Windows | `<name>-<version>-windows-x64.zip` | `<name>.exe`、`README.txt`、`LICENSE`、`NOTICE`、`taffy/LICENSE-MIT` |

Luna Native 自己的 `LICENSE` 与 `NOTICE` 随每个包一起分发（Apache-2.0 第 4(d) 条）。名称默认取工程名、版本取 `moon.mod` 里的 `version`。`--platform` 默认是当前系统；`--dry-run` 校验输入并打印每一步，不构建也不写文件。

macOS 的签名是**临时（ad-hoc）签名**，没有开发者证书与公证，别的机器首次打开仍会被 Gatekeeper 拦截（右键打开，或 `xattr -d com.apple.quarantine`）。

## `luna.json`

`luna new` 生成、CLI 读取（缺省时按约定回退）：

```json
{
  "name": "hello",
  "entry": "app/app.luna.tsx",
  "package": { "linux": "cmd/main", "macos": "cmd/main_macos", "windows": "cmd/main_windows" },
  "luna_path": "/path/to/luna-native"
}
```

`package` 也可以是一个字符串（所有平台共用一个启动包）。`luna_path` 仅在用本地源码构建时出现，`luna bundle` 用它（以及工程旁与 `.mooncakes` 里的同名位置）找到 Luna Native 的 `LICENSE`、`NOTICE`、`taffy/LICENSE-MIT` 与 macOS 的 `scripts/package-macos.sh`。

## 测试

- `moon test cmd/luna`：参数解析、工程清单、脚手架内容（含模板能被 luna-tsx 编译）的单元测试。
- `tests/luna-cli.sh`（Linux/macOS）与 `tests/luna-cli.ps1`（Windows）：端到端——`luna new` 两个模板过 `luna-tsx --check`、`moon check`、`moon test`；`luna dev` 在桩程序上验证“改文件 → 重新生成 → 重建 → 重启”、出错保留旧应用、修复后恢复；`luna bundle` 产物清单；错误用法的退出码。三个系统的 CI 都会运行。
