# Luna Native

简体中文 | [English](README.en.md)

**MoonBit 共享核心 + 三个独立的桌面原生后端（Linux GTK 3、macOS AppKit、Windows Win32）。**
同一份 MoonBit 应用代码在三个桌面上运行，窗口、布局、文本、按钮、单行输入、缩放、键盘/鼠标事件走原生控件。
只做桌面，不以移动端、Web 或终端为目标。**实验性项目，不是生产版本。**

> **English summary.** Luna Native is an experimental MoonBit UI framework for
> desktops. A platform-independent core (element tree, signals with
> one-commit-per-event batching, id-keyed diff, pure MoonBit Taffy Block/Flexbox/Grid
> layout engine passing 6,604/6,604 non-float upstream Gentest fixtures, a versioned host
> protocol) is applied by three independent native backends — GTK 3, AppKit and
> Win32 — that talk to the core only through the `core.Host` trait. The same
> sample app (`examples/counter`: counter + text input + 3-column CSS Grid action bar)
> runs on all three. The design follows [NSH](https://nsh.dev/docs/architecture/) and
> [NSGo](https://github.com/nsgo-dev/nsgo/blob/main/ARCHITECTURE.md); see
> [`docs/architecture.md`](docs/architecture.md) for what was and was not
> borrowed. The status table below separates what is verified, only built, and
> not verified. License: Apache-2.0.

## 架构一览

```
cmd/counter*, cmd/async_io*  ──►  desktop/{gtk,macos,windows}   (C 垫片 + MoonBit 适配器，实现 core.Host)
      │                         │
      └──► examples/counter ───►├──► core  元素树 · Signal/Runtime · diff/补丁 · 布局接入 · 视觉样式 · 事件 · Host 协议 v10
            （应用，只依赖 core）        MemoryHost（无界面参考宿主）· TracingHost（稳定轨迹）
                                      │
                                      ▼
                                    taffy  纯 MoonBit Block + Flexbox + CSS Grid 布局引擎（零外部依赖）
```

- 应用写成 `App { runtime, view, on_event }`：状态放在 `Signal` 里，`view` 是纯函数；
  每个宿主事件至多触发一次视图求值、一次 diff、一个补丁批。
- Solid 风格的细粒度响应式（`Signal` / `Memo` / `Effect` / `Owner` / `batch` / `Show` / `for_each` / `Resource`）：在 `App::setup`
  里用 `bind_text`、`bind_style` 等把信号绑到已挂载的节点，更新只修补那一个节点并局部重排，不重建、不 diff 整棵树
  （1,003 节点：整树 457 µs → 细粒度 33 µs，native `--release`）。见下文“细粒度响应式”。
- 后端各自一个目录，只通过宿主协议与核心交互；包依赖方向由 `tests/layering.sh` 在 CI 中强制。
- 文档：[架构与取舍](docs/architecture.md) · [宿主协议 v10](docs/host-protocol.md) ·
  [TSX DSL 编译器](docs/tsx-dsl.md) · [`luna` 命令行](docs/cli.md) · [测试与 CI](docs/testing.md) · [平台后端笔记](docs/platform-hosts.md) · [原生 HTTP/HTTPS/WebSocket](docs/networking.md) · [CHANGELOG](CHANGELOG.md)

## 试用预编译 Demo（GitHub Releases）

不想自己编译？到 [GitHub Releases](https://github.com/Kai-GG/luna-native/releases) 下载已构建好的 `--release` 版本，直接运行五个应用：
**Luna AI Chat**（v0.6.0 旗舰应用：7 文件 TSX、SSE + WebSocket 协作房间、变高 `<VirtualList>`、纯 MoonBit `<Markdown>`、`<Table>` / `<Tree>`、`<Modal>` / `<Popover>` 与多窗口设置）、**Luna Stream Workbench**（v0.5.0 旗舰应用：多文件 TSX、SSE 流、1 万行列表、系统托盘与通知）、**Luna Repo Explorer**（v0.4 旗舰应用：全部用 TSX 写成的 GitHub 仓库浏览器与离线笔记工作台，真实 HTTPS + 本地文件）、**Luna TSX Todo**（由 TSX 编译出来的待办应用）与 **Luna Native**（计数器、输入、CSS Grid 操作栏、原生菜单、多窗口的示例应用）。

| 平台 | 压缩包 | 说明 |
| --- | --- | --- |
| macOS **arm64（Apple Silicon）** | `luna-ai-chat-<版本>-macos-arm64.zip`、`luna-stream-workbench-<版本>-macos-arm64.zip`、`luna-repo-explorer-<版本>-macos-arm64.zip`、`luna-tsx-todo-<版本>-macos-arm64.zip`、`luna-native-<版本>-macos-arm64.zip` | 解压得到 `.app`（`Luna AI Chat.app`、`Luna Stream Workbench.app` 等）；需要 macOS 13.0 及以上；ad-hoc 签名、未公证：macOS 15+ 上右键 → 打开常被 Gatekeeper 拦截，首次运行请先执行 `xattr -dr com.apple.quarantine "/Applications/Luna AI Chat.app"`（其余 `.app` 同理，详见发布页说明）。**不支持 macOS x86-64（Intel）**——MoonBit 没有该平台的工具链。 |
| Windows x64 | `luna-ai-chat-<版本>-windows-x64.zip`、`luna-stream-workbench-<版本>-windows-x64.zip`、`luna-repo-explorer-<版本>-windows-x64.zip`、`luna-tsx-todo-<版本>-windows-x64.zip`、`luna-native-<版本>-windows-x64.zip` | 解压后运行 `.exe`；未做代码签名，SmartScreen 可能提示“更多信息 → 仍要运行”。 |
| Linux x64 | `luna-ai-chat-<版本>-linux-x64.tar.gz`、`luna-stream-workbench-<版本>-linux-x64.tar.gz`、`luna-repo-explorer-<版本>-linux-x64.tar.gz`、`luna-tsx-todo-<版本>-linux-x64.tar.gz`、`luna-native-<版本>-linux-x64.tar.gz` | 需要 `libgtk-3-0`（GTK 3）与 X11/Wayland 显示；Luna AI Chat、Luna Stream Workbench 与 Luna Repo Explorer 联网还需要 `libcurl4`。 |

每个发布页还附有 `SHA256SUMS.txt` 用于校验。每个压缩包（以及 macOS `.app` 的 `Contents/Resources`）都附带 `LICENSE`、`NOTICE` 和 `taffy/LICENSE-MIT`。

## 快速开始

安装 [MoonBit](https://www.moonbitlang.com/download/)（开发验证用的版本是 0.1.20261126）。

```sh
moon test core examples/counter examples/async_io --target native   # 核心与示例测试（无界面；含真实的异步 I/O、取消、视觉样式与布局用例）
moon test core examples/counter examples/async_io --target js       # 同一批测试在 JS 目标上（异步任务部分只在 native 编译）
moon test taffy --target native                # 纯 MoonBit Taffy 布局测试（6,604/6,604 非 float Gentest 夹具）
moon test taffy --target js                    # 同一批 Taffy 夹具在 JS 目标上
moon run cmd/counter --target native           # Linux：需要 libgtk-3.so.0、C 编译器和 X11/Wayland 显示
moon run cmd/counter_macos --target native     # 在 macOS 上
sh scripts/package-macos.sh                    # 在 macOS arm64 上构建并打包 dist/Luna Native.app（ad-hoc 签名；LUNA_TARGET=cmd/tsx_todo_macos 等变量可打包其他 Demo）
moon run cmd/counter_windows --target native   # 在 Windows 上（需要 MSVC 环境）
moon run cmd/async_io --target native          # 异步 I/O 示例（Linux；macOS 用 cmd/async_io_macos，Windows 用 cmd/async_io_windows）
moon test tsx examples/tsx_todo examples/widgets examples/repo_explorer examples/stream_workbench examples/ai_chat tests/tsx_fixtures --target native   # TSX 编译器 + TSX 示例（含三个旗舰应用）+ 编译夹具（异步与本地文件部分只在 native 编译）
sh tests/tsx-watch.sh                          # luna-tsx --watch 端到端（先 moon build cmd/luna-tsx --target native）
moon run cmd/tsx_todo --target native          # 由 TSX 编译出的待办应用（Linux；cmd/tsx_todo_macos、cmd/tsx_todo_windows）
```

示例应用：计数器（加一、重置）、一个文本输入框（输入名字后显示问候语）、原生菜单栏（Actions）、16×16 RGBA 窗口图标、浅色/深色主题感知、剪贴板读写、原生弹窗（消息框与文件对话框）、可打开的次级 Inspector 窗口与可拦截的关闭确认，以及一个可滚动的设置区（“Shout”复选框、“Lock counter”开关、多行笔记、3 列 CSS Grid 操作按钮栏与 Ctrl/Cmd+R、Esc、Tab 快捷键）。加 `--trace`
参数会把核心与后端之间的每个批次、帧和事件打印成稳定的 `luna: ...` 行。

### 细粒度响应式（Solid 风格）

```moonbit
pub impl @core.App for CounterApp with fn view(_) {
  // 静态骨架：不读信号，稳定的元素 ID
  column(1, [label(2, "Count: 0"), button(3, "+1")])
}

pub impl @core.App for CounterApp with fn setup(self) {
  let rt = self.runtime
  let parity = @core.Memo::new(rt, fn() { if self.count.get() % 2 == 0 { "even" } else { "odd" } })
  rt.bind_text(2, fn() { "Count: \{self.count.get()} (\{parity.get()})" }) // 只修补节点 2
  rt.bind_enabled(3, fn() { !self.lock.get() })
}
```

- 图：`Signal`（`get`/`peek`/`set`/`update`）、惰性 `Memo`（菱形依赖只求值一次，值未变不向下游传播）、`Effect`、`Owner`
  （`create_root`、`on_cleanup`，重跑或释放时先释放内层计算）、`batch`、`untrack`；环路被检测并报告，不会死循环。
- 绑定：`bind_text`/`bind_style`/`bind_checked`/`bind_enabled`/`bind_cursor`/`bind_children`，`show`（条件）与 `for_each`（按 key 的列表，每项一个 `Owner`）。
  读了信号的 `view` 仍照旧整树提交，两种方式可混用。
- `Resource`：`create_resource`（可移植）与 `create_async_resource`（native，接 `core/async` 的 `TaskGroup`）：源信号变化或所属作用域释放时取消过期请求，
  `loading`/`value`/`error` 是信号；全部在 UI 线程，经 `Runtime::on_wake` 合并刷新，`desktop/` 无需改动。
- 设计、测量与取舍：[`docs/architecture.md` 第 5.3 节](docs/architecture.md#53-细粒度响应式图与增量-ui-绑定第-2-阶段)。

### TSX → MoonBit DSL 编译器（`luna-tsx`）

纯 MoonBit 的编译期编译器（没有 JS/Node/Python/Rust 参与）：把 `.luna.tsx` 编译成普通 MoonBit，对应第 2 阶段的契约——静态 `App::view` 骨架（稳定 ID）、`App::setup` 里的细粒度绑定、
`<Show>` → `Runtime::show`、`<For key>` → 按 key 的 `Runtime::for_each`（行内用 `new_id()` 分配的动态 ID），`style={{...}}` → Taffy `Style`（静态字面量或 `bind_style`）。

```tsx
export default function App() {
  const [n, setN] = createSignal(0);
  return (
    <Window title="Counter">
      <Column style={{ padding: 12, gap: 8 }}>
        <Label>Count: {n()}</Label>
        <Button onClick={() => setN(c => c + 1)}>Increment</Button>
      </Column>
    </Window>
  );
}
```

```sh
moon run cmd/luna-tsx --target native -- examples/tsx_todo/app.luna.tsx          # 生成 app.gen.mbt
moon run cmd/luna-tsx --target native -- --check examples/tsx_todo/app.luna.tsx  # 过期则退出码 1（CI 使用）
```

错误是 `file:line:col: error: ...`。`examples/tsx_todo` 是完整的 TSX 桌面应用（状态、Memo、Effect、`batch`、`<Show>`、键控 `<For>`、网格、菜单、快捷键），它的无界面测试用 `Session::stats` 证明所有更新是增量的
（`view_evals == 1`、`full_commits == 0`）。语法、样式属性表、CLI 与限制见 [`docs/tsx-dsl.md`](docs/tsx-dsl.md)。

开发体验（0.4 第 4 阶段）：可复用组件的 props 在使用点检查（缺少/未知/重复 prop 都是 `file:line:col` 错误）；`<For>` 渲染函数是 `(item, index) =>`（`index()` 在重排时保持响应式）；
`<Show>` 分支、`<For>` 行与组件可以返回片段 `<>...</>`；`<Window title={...}>` 响应式标题（三个宿主都应用）；`luna-tsx --watch` 轮询文件（mtime + 大小，可移植），改动即重编译，
出错时打印 `file:line:col` 并保留上一次输出；生成文件里的 `// @luna-tsx file:line:col` 标记把 MoonBit 错误映射回 TSX，`--check` 仍逐字节确定。

多文件组件与内联条件 JSX（0.5.0 新增；v0.4.2 没有）：

```tsx
// app.luna.tsx
import Card, { StatCard } from "./components.luna.tsx";      // 具名、默认；省略扩展名时依次找 .luna.tsx、.tsx
import { StatusBadge as Badge } from "./badges";             // `as` 别名；被导入文件还可以继续导入别的文件

export default function App() {
  const [n, setN] = createSignal(0);
  return (
    <Window title="Multi-file">
      <Column style={{ padding: 12, gap: 8 }}>
        <Card title="Totals">
          <StatCard label="count" value={`${n()}`} />
          {n() > 2 ? <Badge label="hot" /> : <Text>quiet</Text>}
          {n() > 5 && <Text>very hot</Text>}
        </Card>
        <Button onClick={() => setN(n() + 1)}>Bump</Button>
      </Column>
    </Window>
  );
}
```

- `import { X } from "./other.luna.tsx"` 只解析**相对路径**（`./`、`../`）；`"luna"` 之类的包导入仍被忽略。被导入文件里 `export function X` 的组件在编译期内联进入口文件，
  整个程序编译成**一份** `.gen.mbt`（文件头列出 `// Import:`，`// @luna-tsx` 标记指向被导入文件的真实位置）；导出的普通函数/常量也并入同一个 MoonBit 包，同名定义会报错。
  找不到的文件、没有的导出、未 `export` 的组件、重复导入名，以及**循环导入**（诊断列出整条 `file:line:col` 导入链）都是编译错误。
- 只导出组件、不渲染 `<Window>` 的文件是**组件库**：`luna-tsx` 检查它（语法与导入）但不生成文件；入口文件仍需要渲染 `<Window>` 的根组件。
- `luna-tsx --watch` 同时监视入口文件和它（传递）导入的全部 `.luna.tsx`，改任何一个都会重编译入口。编译器本身保持纯净（只靠一个 `read_file` 解析回调取文件内容，在 native 与 JS 上都能单测）。
- `{cond ? <A /> : <B />}` 与 `<Show when={cond} fallback={<B />}><A /></Show>` 生成同一条 `Runtime::show` 路径，`{cond && <A />}` 等价于没有 `fallback` 的 `<Show>`。
  `{cond ? <A /> : <B />}`、`{cond ? <A /> : null}`、`{cond ? null : <B />}`、`{cond && <A />}` 以及链式三元、片段分支都写在 JSX 子节点里；其它形式的 JSX 表达式
  （`list.map(x => <X />)`、分支不是 JSX）仍是 `file:line:col` 错误。条件和 `<Show>` 一样会生成一个容器元素。

#### 真实应用：GitHub Repo Explorer 与离线笔记工作台

[`examples/repo_explorer`](examples/repo_explorer/app.luna.tsx)（`cmd/repo_explorer`、`cmd/repo_explorer_macos`、`cmd/repo_explorer_windows`）全部用 `.luna.tsx` 写成：
**真实 HTTPS**（`net/` + `core/async`：仓库元数据、issues、所有者头像 PNG/JPEG 显示在 `<Image>`；切换仓库或 Cancel 用 `CancelToken` 取消在途请求；`<Progress indeterminate>`；网络错误/404/403 限流横幅；
默认 `https://api.github.com`，`GITHUB_TOKEN` 可选且只发给 API 同源请求，`LUNA_API_BASE_URL` 可改）加**本地文件 I/O**（书签、每个仓库一份笔记、字体缩放/issue 过滤/排序/上次仓库偏好，
存放在用户数据目录，`LUNA_DATA_DIR` 可改；`Mod+S` 原子保存、Reload、导出 Markdown、标题栏未保存标记，全部非阻塞），
并展示主题与样式、可复用组件、`Image`/`Select`/`Slider`/`Progress`、右键菜单、快捷键 `Mod+R`/`Mod+S`/`Mod+L`、带 index 的键控 `<For>`（换排序只产生 `Move`）、`<Show>` 状态与响应式窗口标题。

```sh
moon build cmd/repo_explorer --target native && _build/native/debug/build/cmd/repo_explorer/repo_explorer.exe             # Linux（GTK），联网访问 GitHub
LUNA_DATA_DIR=/tmp/luna-demo _build/native/debug/build/cmd/repo_explorer/repo_explorer.exe --fixture   # 离线：内置回环 GitHub API fixture
```

测试：`moon test examples/repo_explorer`（native 与 JS 各 30 个：模型、存储、配置、`MockHttpClient` 上的取消/403/404/损坏响应/头像失败、真实临时文件上的 native 服务、fixture 服务器、`MemoryHost` 里的完整 UI 流程）；
三平台端到端 `tests/gtk-repo-explorer.sh`、`tests/macos-repo-explorer.sh`、`tests/windows-repo-explorer.ps1`（回环 fixture + 临时数据目录：真实启动、抓取仓库+issues+PNG 头像、控件交互、保存后重启恢复、取消与错误横幅、干净退出）。
macOS 与 Windows 脚本只在 CI 上验证（开发机是 Linux）；CI 还检查 `repo_explorer_macos` 的 `minos 13.0` 与只链接 `libSystem`。

#### v0.5.0 旗舰应用：Luna Stream & Log Workbench（多文件 TSX、SSE 流、1 万行列表、托盘与通知）

[`examples/stream_workbench`](examples/stream_workbench/app.luna.tsx)（`cmd/stream_workbench`、`cmd/stream_workbench_macos`、`cmd/stream_workbench_windows`）把 0.5.0 的每个能力连在一起，全部用 `.luna.tsx` 写成：
**多文件组件**（`components.luna.tsx` 的 `StatusPill`/`MetricCard`/`StreamRow`/`EmptyState`，用 `? :` 与 `&&` 条件 JSX，被 `app.luna.tsx` 导入）；
**流式 SSE + 进度 + 取消**（`net/` 的 `fetch_stream` + `SseParser` + `HttpProgress` + `CancelToken`，经 `Services` 层可用 `MockHttpClient` 测试；Connect / Stop 按钮、实时事件与字节计数、错误横幅；
可选 Bearer token 用 `<Input password={true}>` 输入且只保存在内存，端点用 `<Input placeholder onSubmit>`）；
**1 万行 `<VirtualList>` + 可拖动的 `<SplitPane>` + `<Tabs>`**（左侧列表显示流式事件与载入的日志行，带过滤框、可点击/悬停/按下样式的行、响应式选中，“5,000 / 10,000 rows”按钮生成基准数据，原生节点数恒定；右侧 Inspector / Notes & Files / Settings & System 三个标签：
美化 JSON、`openExternal` 链接、复制与导出；会话笔记、保存/重载到 `LUNA_DATA_DIR`、把 `.txt`/`.log`/`.jsonl` 拖进窗口直接载入列表；端点摘要、测试通知、托盘开关）；
**系统托盘与原生通知**（协议 v9：`setTray` / `removeTray` / `notify` 与 `<Window onTrayActivate>`，托盘菜单复用窗口菜单的 `MenuSelected`）。

```sh
moon build cmd/stream_workbench --target native && _build/native/debug/build/cmd/stream_workbench/stream_workbench.exe            # Linux（GTK）：自己输入 SSE 端点
LUNA_DATA_DIR=/tmp/luna-demo _build/native/debug/build/cmd/stream_workbench/stream_workbench.exe --fixture --trace  # 离线：内置回环 SSE / 分块夹具服务器
```

测试：`moon test examples/stream_workbench`（native 43 个、JS 36 个：模型、配置、存储、`MockHttpClient` 上的 SSE / 按行流 / 进度 / 取消 / 错误、1 万行 `VirtualList`、`SplitPane`、`Tabs`、`FilesDropped`、`Notify`、托盘、本地文件保存重载；其中真实文件、夹具服务器与启动参数的 7 个只在 native）；
`core/tray_wbtest.mbt`、`desktop/gtk/tray_wbtest.mbt` 覆盖协议层；三平台端到端 `tests/gtk-stream-workbench.sh`、`tests/macos-stream-workbench.sh`、`tests/windows-stream-workbench.ps1`（回环夹具 + 临时数据目录）。
**诚实说明**：macOS 与 Windows 脚本只在 CI 上验证（开发机是 Linux）；CI 还检查 `stream_workbench_macos` 的 `minos 13.0` 与只链接 `libSystem`。
**macOS 未打包的二进制不会弹出通知**（`UNUserNotificationCenter` 在没有 bundle 的进程里会抛异常，所以只在带 bundle identifier 的 `.app` 里才投递；见 [平台后端笔记](docs/platform-hosts.md)）；GTK 的托盘依赖 `GtkStatusIcon`（GNOME 需要 AppIndicator 扩展），通知依赖 `notify-send`。

#### v0.6.0 旗舰应用：Luna AI Chat（7 文件 TSX、SSE + WebSocket、变高虚拟列表、Markdown/Table/Tree 与多窗口）

[`examples/ai_chat`](examples/ai_chat/README.md)（`cmd/ai_chat`、`cmd/ai_chat_macos`、`cmd/ai_chat_windows`）把 v0.6.0 的全部能力端到端串联起来：
- **多文件 TSX 与按文件符号隔离**：由 7 个 `.luna.tsx` 模块（`app`、`components`、`sidebar`、`chat_pane`、`inspector`、`modals`、`settings_window`）组成，各自持有隔离的私有辅助符号，由 `luna-tsx` 编译为单一 `app.gen.mbt`；领域状态、协议解析与存储为纯 MoonBit，可在 `--target native` 与 `--target js` 上无界面测试。
- **实时 SSE + 离线 Demo 模式 + 全双工 WebSocket 房间**：支持 OpenAI 兼容 `/v1/chat/completions` 流式 SSE（`fetch_sse` + `CancelToken`，密码 `<Input>` Bearer token 仅存内存）、开箱即用的离线 **Demo Mode**（逐块流式输出含标题、代码块、链接、表格的 Markdown），以及基于 `net/` 原生 WebSocket + `reconnecting` 辅助器的实时协作房间。
- **v0.6.0 核心组件与协议 v10**：聊天消息流使用变高 `<VirtualList measure stickToBottom>`（“2k Msgs”基准按钮载入 2,000 条变高消息，实测活跃挂载节点始终 `<= 50`）与纯 MoonBit `<Markdown streaming>`（代码块一键 Copy、外链 `OpenExternal`）；左侧 `<Tree>` 工作区折叠树带键盘导航与响应式 `<ContextMenu>`；右侧 `<Tabs>` 内含可排序/拖拉列宽的 `<Table>` 指标表与可聚焦模板卡（`focusable` + `focusStyle` + 作用域快捷键）；嵌套可键盘/鼠标缩放的 `<SplitPane>`；声明式次级 **Settings** `<Window>`（含 `WindowBounds` 持久化）、`Ctrl/Cmd+K` 命令面板 `<Modal>`、锚定模式切换 `<Popover>`、tooltip、拖拽文件附加、托盘与完成通知。

```sh
moon build cmd/ai_chat --target native && _build/native/debug/build/cmd/ai_chat/ai_chat.exe                       # Linux（GTK）：默认离线 Demo Mode，可切换 SSE / WS
LUNA_DATA_DIR=/tmp/luna-ai-demo _build/native/debug/build/cmd/ai_chat/ai_chat.exe --fixture --trace             # 离线：内置回环 SSE + WebSocket 夹具服务器
```

测试：`moon test examples/ai_chat`（native 21 个、JS 19 个：`MemoryHost`、`MockHttpClient`、`MockWebSocketClient`、2,000 条变高消息挂载节点 `<= 50`、`CancelToken`、`Tree`/`Table`/`Modal`/`Popover`/次级窗口与 `WindowBounds` 持久化）；三平台 CI 端到端运行 `tests/gtk-ai-chat.sh`（Xvfb）、`tests/macos-ai-chat.sh` 与 `tests/windows-ai-chat.ps1`，macOS arm64 CI 验证 `--release` 二进制为 `minos 13.0` 且仅链接 `/usr/lib/libSystem.B.dylib`（无 OpenSSL / `libcurl`）（**不支持 macOS x86-64**）。

### 异步 I/O（非阻塞定时器、文件、HTTP、WebSocket、子进程）

UI、Taffy 布局和全部 MoonBit 代码仍在 OS 主线程；每个后端实现 `moonbitlang/core/async` 的 `ExternalEventLoop`
（单步 `poll(timeout)`、线程安全的 `wakeup()`、`terminate()`），所以 `@async.sleep`、`@async/fs`、`@async/http`、`@async/socket`
等与窗口事件在同一个主线程上交错运行，界面不会冻结：

```moonbit
async fn main {
  let app = MyApp::new()
  let result = @gtk.run_app(app, tasks=async fn(group) { // macOS：@macos.run_app，Windows：@windows.run_app
    group.spawn_bg(no_wait=true, async fn() {
      let (_, body) = @http.get("http://127.0.0.1:8080/")
      app.reply.set(body.text()) // 设置信号 → 运行器被唤醒 → 下一轮提交并增量重新布局
    })
  })
  ...
}
```

应用结束（最后一个窗口关闭或 `Runtime::quit()`）时，任务组里仍在运行的任务会被结构化并发取消。
可运行示例见 `examples/async_io`，设计见 [`docs/architecture.md`](docs/architecture.md#52-异步-io-与事件循环moonbitlangcoreasync-的-externaleventloop)；`Runtime::create_async_resource` 在其上构建可取消的 `Resource`。
**HTTPS 打包注意：** Windows 用 Schannel；Linux 与 macOS 通过 `core/async/tls` 动态加载 OpenSSL，所以发 HTTPS 请求的独立 macOS `.app`
需要随包附带 `libssl`/`libcrypto`（或日后提供可选的原生 HTTP 桥接），详见该文档。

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

### 原生 HTTP / HTTPS（`net/`）

`net` 是可移植的 HTTP 客户端 API（`native` 与 `js` 目标），带三个使用系统 TLS 的后端：macOS `NSURLSession`、Windows `WinHTTP`
（都不依赖 OpenSSL）和 Linux `libcurl`（`libcurl4`，运行时加载）。请求在自己的原生线程里执行，并通过管道唤醒 `core/async` 任务，
所以等待请求不会卡住界面事件循环，取消任务会中止请求。重定向、跨源剥离凭据、响应大小上限与 `4xx`/`5xx` 处理是三个后端共用的
一份 MoonBit 实现，并提供测试用的 `MockHttpClient`。详见 [`docs/networking.md`](docs/networking.md)。

```moonbit
let resp = @net_macos.fetch(@net.HttpRequest::get("https://example.com/")) // @net_linux / @net_windows 同理
```

## 平台支持状态（如实记录）

“**已验证**”是我们实际观察到、并能在 CI 日志或真机记录中复现的内容；“**仅编译**”表示只确认能编译/链接；
“**未验证**”就是没有验证。

下表汇总了当前 **0.6.0 / 宿主协议 v10（纯 MoonBit Taffy 布局引擎）** 在 GitHub Actions CI（Ubuntu、macOS 26 arm64、Windows Server 2025）上的验证结果。
表中标注“真机”的内容来自 **2026-12-12 的真机验证**，那是 **Taffy 集成前的 0.3 / 协议 v4 版本**（macOS 15.7.1 arm64 Liquid Retina XDR 2x 显示屏与 Windows 11 build 22631 x64，MoonBit `0.1.20261207`），
此后**没有**在真机上复跑；0.4 起新增的控件、视觉样式、网络与后端硬化只有 CI 记录（见下表“0.4 起新增”一行）。

| | Linux（GTK 3） | macOS（AppKit，arm64） | Windows（Win32，x64） |
| --- | --- | --- | --- |
| 核心与示例测试（native / JS） | **已验证**：CI + 本地，native 与 JS 全部通过 | **已验证**：CI（macOS 26 arm64）native 全部通过（0.3 时真机 15.7.1 为 59/59） | **已验证**：CI（Windows Server 2025）native 全部通过（0.3 时真机 Win11 为 59/59） |
| Taffy 布局测试（Block/Flexbox/Grid） | **已验证**：CI + 本地，native 与 JS 全部通过（6,604/6,604 非 float 上游 Gentest 夹具） | **已验证**：CI（macOS 26 arm64）native 全部通过（6,604/6,604 夹具）；端到端断言 3 列 CSS Grid 按钮帧 | **已验证**：CI（Windows Server 2025）native 全部通过（6,604/6,604 夹具）；端到端断言 3 列 CSS Grid 按钮帧 |
| 后端构建 | **已验证**（CI + 本地） | **已验证**（CI + 真机 15.7.1 arm64） | **已验证**（CI + 真机 MSVC 2019） |
| 窗口、标签、按钮、点击更新 | **已验证**（Xvfb + xdotool 真实 X11 鼠标事件，CI + 本地） | **已验证**（CI + 真机 15.7.1：System Events + CGEvent 鼠标点击） | **已验证**（CI + 真机 Win11 22631：`BM_CLICK`） |
| 单行输入（ASCII） | **已验证**（xdotool 键盘） | **已验证**（CI + 真机 15.7.1：System Events 键入） | **已验证**（CI + 真机 Win11：`WM_SETTEXT`，不是键盘） |
| 单行输入（CJK、非 BMP） | 部分：白盒测试用 `GtkEntry` 编辑事件注入，**没有**用键盘键入 | **已验证**（CI + 真机 15.7.1：CGEvent Unicode，含 CJK + U+1F319，`macos-app.sh` 与 `macos-text.sh` 均通过） | **已验证**（CI + 真机 Win11：`WM_SETTEXT` 含非 BMP，`windows-app.ps1` 与 `windows-text.ps1` 均通过；`SendInput` 键击在 CI 通过，见“真实键盘/鼠标”行） |
| 文本测量（平台文本引擎喂给共享布局） | **已验证**：GTK/Pango 度量，CI 断言标签高度非空；布局帧由点击落点验证 | **已验证**（CI + 真机 15.7.1）：AppKit 单元格度量；按钮相对偏移与尺寸差与轨迹帧逐点一致（macOS 15 按钮 `AXFrame` 含约 12×10 点外观内边距，macOS 26 偏差 ≤2 点） | **已验证**（CI + 真机 Win11）：GDI `DrawText` 度量；原生控件矩形与轨迹帧逐像素一致 |
| 窗口大小变化 | **已验证**（xdotool `windowsize`，帧一致） | **已验证**（CI + 真机 15.7.1）：System Events 调整窗口并收到 `Resized`；按钮相对布局与轨迹帧一致，其余控件**未**逐一比较 | **已验证**（CI + 真机 Win11）：缩放前后原生控件矩形与轨迹帧逐像素一致 |
| 复选框、开关（toggle）、多行输入、滚动容器 | **已验证**（CI + 本地，Xvfb + xdotool：点击切换、`Toggled` 事件、禁用按钮不再响应点击、多行键入与回车、滚轮滚动并上报偏移，`GDK_SCALE=2` 下同样通过） | **已验证**（CI + 真机 15.7.1：System Events 点击 `AXCheckBox`、键入多行文本，CGEvent 滚轮；控件状态与轨迹一致） | **已验证**（CI + 真机 Win11：`BM_CLICK`/`BM_GETCHECK`、`EM_REPLACESEL`、`WM_VSCROLL`；`IsWindowEnabled` 与轨迹一致；100% 与强制 150% 缩放两遍）。开关在 Win32 上是“按下式”切换按钮（没有原生 switch）；**滚轮**消息路径只在代码中，自动化用 `WM_VSCROLL` 验证 |
| 焦点与 Tab 遍历、快捷键、选区事件 | **已验证**（CI + 本地：Escape/Ctrl+R/Tab 到达核心，核心发出的 `Focus` 补丁移动焦点并回报，跳过被禁用控件，多行选区事件） | **已验证**（CI + 真机 15.7.1：`key code` 与 `keystroke ... using command down`；Tab 被宿主吞掉并由核心遍历；程序性焦点变化靠 0.1 秒周期事件发现） | **已验证**（CI + 真机 Win11：向控件投递 `WM_KEYDOWN` 的 Escape/Tab；**Ctrl 等修饰键的快捷键只在代码中**，因为 `GetKeyState` 无法由投递的消息伪造；选区事件靠轮询 `EM_GETSEL`，自动化未单独断言） |
| 桌面集成：多窗口、标题/图标、菜单、剪贴板、关闭拦截 | **已验证**（CI + 本地，Xvfb + xdotool：原生 `GtkMenuBar` 点击、剪贴板读写往返、次级窗口打开/点击更新主窗口计数/改主窗口标题并经 `xdotool getwindowname` 校验/关闭、`gtk_window_get_icon` 图标白盒校验、`Confirm close` 首次关闭拦截后二次关闭） | **已验证**（CI + 真机 15.7.1，System Events：原生 macOS 菜单栏点击、剪贴板读写往返、次级窗口打开/交互/改主标题/关闭、`Confirm close` 关闭拦截后二次关闭；Dock 图标视觉外观**未验证**） | **已验证**（CI + 真机 Win11，窗口消息：`WM_GETICON` 图标与 `GetMenu` 菜单栏校验、菜单命令、剪贴板读写往返、次级窗口打开/交互/改主标题/关闭、`Confirm close` 关闭拦截后二次关闭） |
| 原生对话框（消息 / 打开 / 保存） | **已验证**（CI + 本地：`GtkMessageDialog` 弹窗确认 + `GtkFileChooserDialog` 保存对话框取消）；打开文件对话框已实现，CI 未单独触发 | **部分验证**（CI + 真机 15.7.1：`NSAlert` 弹窗确认通过）；`NSOpenPanel`/`NSSavePanel` 已实现并编译，**未做交互式自动化驱动** | **部分验证**（CI + 真机 Win11：`MessageBoxW` 弹窗确认通过）；`GetOpenFileNameW`/`GetSaveFileNameW` 已实现并编译，**未做交互式自动化驱动** |
| 浅色/深色主题与光标 | **已验证**（CI + 本地：`GTK_THEME=Adwaita:dark` 报告 `luna: theme dark`；白盒测试通过 `GtkSettings` 触发实时 `ThemeChanged(Dark)`；`SetCursor` 补丁通过，光标视觉形状**未验证**） | **部分验证**（CI + 真机 15.7.1：启动时报告系统主题 `luna: theme light`，`SetCursor` 补丁通过）；实时系统主题切换（KVO）、光标视觉外观与无 `wait` 光标**未验证** | **部分验证**（CI + 真机 Win11：启动时读取注册表报告 `luna: theme ...`，`SetCursor` 补丁通过）；实时系统主题切换（`WM_SETTINGCHANGE`）与光标视觉外观**未验证** |
| 真实键盘/鼠标 | 键盘与鼠标均为 XTEST（OS 级注入） | 按钮用辅助功能 `AXPress`，另有一次 CGEvent 鼠标点击；键盘是 CGEvent；都是合成输入，**没有**物理键盘/鼠标 | 窗口消息为主；`SendInput`（OS 级注入的鼠标点击与 Unicode 键击）测试在 **Windows CI** 通过；真机测试时因远程会话处于断开状态（无法置前窗口），`SendInput` 在真机上**未验证** |
| 输入法（IME）组合 | **部分验证**（CI + 本地：GTK 内置组合表，`dead_acute` + `a` 报告 `Composition("´")` → `Composition("")` → 提交 `á`）；ibus/fcitx 等真实输入法**未验证** | **已实现，未验证**：用 `hasMarkedText`/`markedRange` 报告组字，自动化未触发（测试切换到 ABC 布局） | **不支持**：`EDIT` 控件自行处理 IME 组字，宿主不报告 `Composition`（提交后的 `TextChanged` 照常）；**未验证** |
| 高 DPI / 缩放因子 | **已验证**（CI + 本地，Xvfb 下 `GDK_SCALE=2`：报告缩放 200，点击与逻辑帧一致）；真实高分屏、分数缩放、Wayland 缩放**未验证** | **已验证（真机 2x Retina）**：真机 macOS 15.7.1 Liquid Retina XDR 屏上主窗口与次级窗口均报告 `scale 200` 且全套端到端通过；跨显示器动态切缩放（`windowDidChangeBackingProperties:`）**未验证** | **部分验证**：per-monitor DPI v2；CI 与真机 Win11（100% 屏）上通过 `LUNA_FORCE_SCALE=150` 覆盖走通换算、字体与测量；**没有**在真实高 DPI 显示器上跑过，`WM_DPICHANGED`（跨显示器拖动）**未验证** |
| 0.4 起新增：控件、原生 HTTP、Repo Explorer、后端硬化 | **已验证**（仅 CI）：Widgets 画廊端到端（含 `GDK_SCALE=2`）、Repo Explorer 端到端（回环 fixture、PNG 头像、保存重载）、libcurl 原生 HTTP（回环 + 真实 HTTPS + 取消）、`luna-tsx --check` 与 `--watch` | **已验证**（仅 CI，无真机记录）：`tests/macos_hardening`（读回帧并渲染位图，检查标签内边距与输入框边框）、Widgets 与 Repo Explorer UI 测试、`NSURLSession` 原生 HTTP、Widgets/Repo Explorer 二进制只链接系统库且 `minos 13.0`、`.app` 打包校验 | **已验证**（仅 CI，无真机记录）：`tests/windows_hardening`、Widgets 与 Repo Explorer 端到端、WinHTTP 原生 HTTP（回环 + 真实 HTTPS + 取消） |
| 0.5.0 新增：协议 v8/v9、流式 HTTP/SSE、`VirtualList` / `SplitPane` / `Tabs`、托盘与通知、Stream Workbench | **已验证**（仅 CI）：`tests/gtk-wave2.sh`、Stream Workbench 端到端（本地 SSE fixture、libcurl 流式、1 万行 `VirtualList` 原生行数恒定、`SplitPane`、`Tabs`、`SetTray` / `RemoveTray` / `Notify`）、所有示例的 `luna-tsx --check` | **已验证**（仅 CI，无真机记录）：`tests/macos_hardening` 的 `check_tray` 与指针交互、Stream Workbench UI 测试（`NSURLSession` 流式、`NSStatusItem`；未打包二进制的 `Notify` 只记录、不显示）、二进制 `minos 13.0` 且只链接 libSystem | **已验证**（仅 CI，无真机记录）：`tests/windows_hardening` 的 `check_tray`、Stream Workbench 端到端（WinHTTP 流式、`Shell_NotifyIconW`；气泡通知或无显示，绝不崩溃） |
| 0.6.0 新增：协议 v10、原生 WebSocket、变高 `VirtualList` / `Markdown` / `Table` / `Tree`、`luna` CLI、Luna AI Chat | **已验证**（仅 CI）：`tests/gtk-wave1a.sh`、`tests/gtk-wave2a-v060.sh`、`tests/gtk-ai-chat.sh`、`net/linux` 回环 WebSocket 集成、`tests/luna-cli.sh`、全部示例的 `luna-tsx --check` | **已验证**（仅 CI，无真机记录）：`net/macos` `NSURLSessionWebSocketTask` 回环集成、`tests/macos_hardening` v10 校验、`tests/macos-ai-chat.sh`、`tests/luna-cli.sh`（含签名 `.app`）、二进制 `minos 13.0` 且只链接 `/usr/lib/libSystem.B.dylib` | **已验证**（仅 CI，无真机记录）：`net/windows` `WinHttpWebSocket*` 回环集成与泄漏测试隔离、`tests/windows_hardening` v10 校验、`tests/windows-ai-chat.ps1`、`tests/luna-cli.ps1` |
| 其他环境 | Wayland、真实窗口管理器**未验证** | macOS x86-64：**不支持**——MoonBit 官方不提供该平台工具链；其他 macOS 版本**未验证** | 其他 Windows 版本**未验证** |
| 打包、签名、安装器、无障碍 API | **部分**：Release 工作流发布预编译 `tar.gz`（不含安装器与签名） | **部分**：`scripts/package-macos.sh` 构建 arm64 发布版 `Luna Native.app`（含 `Info.plist`、`AppIcon.icns` 与 ad-hoc 签名），CI 校验包结构、架构与 `codesign --verify`，Release 工作流把它与 Windows/Linux 压缩包一起发布到 GitHub Releases；Developer ID 签名、公证、DMG 安装器与无障碍 API **没有** | **部分**：Release 工作流发布预编译 `zip`（不含安装器与签名） |

补充说明：

- **0.3 / 协议 v4 真机验证记录（2026-12-12，Taffy 集成前；此后未在真机复跑）**：
  - **macOS 15.7.1 arm64（Build 24G231，Built-in Liquid Retina XDR 2x 显示屏，MoonBit `0.1.20261207`）**：59/59 核心与示例测试通过；Apple Silicon 基准测试（Taffy 前）13 节点 6.39 µs、503 节点 285.70 µs、1,003 节点 596.74 µs；`tests/macos-app.sh`（主窗口与次级窗口均报告真实 2x `scale 200`，完整走通控件、菜单栏、剪贴板、多窗口、改标题、`NSAlert`、关闭拦截）与 `tests/macos-text.sh` 全部通过。真机上发现 macOS 15 的 `NSButton` `AXFrame` 带有约 12×10 点外观内边距（与 macOS 26 CI runner 的 ≤2 点不同），已修正测试断言以校验统一内边距与精确相对坐标。
  - **Windows 11 build 22631 x64（MSVC 2019 BuildTools，MoonBit `0.1.20261207`）**：59/59 核心与示例测试通过；`tests/windows-app.ps1`（原生 100% 与强制 150% 两遍，含图标、菜单、剪贴板、多窗口、改标题、`MessageBoxW`、关闭拦截）与 `tests/windows-text.ps1` 全部通过；`tests/windows-physical.ps1`（`SendInput`）因远程交互会话处于断开状态无法把窗口置前而跳过（该测试在 Windows CI 上门禁通过）。真机编译还暴露了 `windows.c` 中 `LoadCursorW` 的 8 处 `C4133` 指针类型警告，已改为 `LPCTSTR` + `LoadCursor` 并在真机复测通过。
  - **Taffy 集成时（0.3）的验证范围**：`taffy/`（6,604/6,604 非 float Gentest 夹具）、`core/` 与示例测试以及含 3 列 CSS Grid 操作栏的示例应用端到端脚本当时已在 Linux 本地和三平台 GitHub Actions CI 通过；macOS 15.7.1 / Win11 真机没有在 Taffy 集成后复跑。之后的每个版本只由 CI 验证。
- **Windows 真机早期发现**：同步 `WM_SIZE`/`WM_COMMAND` 可能不唤醒 `GetMessage` 循环，已改为投递 `WM_APP` 消息（`b17cc8d`），当前代码包含该修复。
- 三个后端各自使用进程级全局宿主状态：每进程一个宿主实例，但单个宿主支持打开多个原生窗口（自协议 v4 起）。

## 当前契约与限制

- 元素种类：`column`、`row`、`scroll`、`label`、`button`、`input`、`checkbox`、`toggle`、`textarea`、`image`、`select`、`progress`、`slider`（以及复用逻辑容器 `kind_column` 的 `grid`、`block` 构造器）；
  布局由纯 MoonBit `taffy/` 引擎驱动，支持 CSS Block、Flexbox（含多行换行 `flex-wrap`）、CSS Grid（轨道模板、`fr`/百分比/`minmax`/`repeat`/跨轨/自动流）、绝对/固定/相对定位、`margin`/`border`/`padding`/`gap`、`aspect-ratio` 与 `display: None`（6,604/6,604 非 float 上游 Gentest 夹具通过）；标签按平台文本引擎度量换行。
- 桌面集成与事件（协议 v4）：多窗口（`App::windows()`）、窗口标题与 RGBA 图标、原生菜单栏、8 种标准光标、剪贴板读写、打开/保存/消息对话框、浅色/深色主题感知与可拦截关闭（`CloseRequested` + `Runtime::cancel_close()`）；完整事件与补丁清单见 [`docs/host-protocol.md`](docs/host-protocol.md)，当前版本号 `core.protocol_version` 为 10（v5 视觉样式、v6 控件/右键菜单/快捷键/`Move`、v7 盒子度量、v8 指针交互/输入增强/文件拖放/OpenExternal/拖动、v9 系统托盘与通知、v10 键盘焦点系统/覆盖层（Modal、Tooltip、Popover）/窗口管理，后几项见 [`docs/host-protocol.md`](docs/host-protocol.md)）。
- 控件、右键菜单、快捷键与就地重排（协议 v6，0.4 第 2 阶段）：`image`（内存中的 PNG/JPEG/原始 RGBA，`Contain`/`Cover`/`Fill`/`Original`，固有尺寸由核心读文件头得到，**用系统自带解码器**：GdkPixbuf、ImageIO(`NSImage`)、GDI+，损坏数据安全地什么也不画）、`select`、`progress`（含不确定）、`slider`（`min`/`max`/`step`）；
  任意元素的右键菜单（`GtkMenu`/`NSMenu`/`TrackPopupMenu`，条目事件 `MenuSelected`）；窗口级键盘快捷键（`Mod`/`Ctrl`/`Alt`/`Shift`/`Meta` + 键，`ShortcutActivated`）；keyed `<For>` 重排发出 `Move`，原生控件（焦点、输入文字）原地保留。
  TSX：`<Image>`、`<Select>`、`<Progress>`、`<Slider>`、`<ContextMenu>`、`<Shortcut>`（带 `file:line:col` 诊断），见 [`examples/widgets`](examples/widgets/app.luna.tsx)、[`docs/tsx-dsl.md`](docs/tsx-dsl.md) 与 [`docs/host-protocol.md`](docs/host-protocol.md#控件菜单与快捷键v6)；验证范围与平台限制见 [`docs/platform-hosts.md`](docs/platform-hosts.md)。
- 视觉样式（协议 v5，0.4；v7 起带盒子度量）：`color`、`background_color`、`font_size`/`font_weight`/`font_family`、`text_align`、`border_color`、`border_radius`、`opacity`，由原生控件自己绘制：纯视觉变化只产生一个 `SetVisualStyle` 补丁，不触发布局；字号/字重/字体族会用该字体重新测量并局部重排；`ThemePalette`（`surface`/`card`/`text`/`muted`/`border`/`accent`/`danger`/`input`）与响应式的 `rt.palette()` 让浅色/深色切换只产生样式补丁。TSX 里写 `style={{ color: "#2563eb", backgroundColor: palette().card, borderRadius: 8 }}`（静态或响应式）。
  协议 v7（0.4.1）的 `VisualBox` 补充了**逐边边框宽度**（`borderBottomWidth: 1` 只画下边）、**叶子 `<Text>` 的内边距**（带 `padding` + `backgroundColor` + `borderRadius` 的徽章，文字缩进到胶囊内）、`overflow: hidden|clip` 的裁剪意图（宿主**不裁剪后代**，见 [`docs/platform-hosts.md`](docs/platform-hosts.md)）与 `<Scroll style={{ overflowX: "scroll" }}>` 横向滚动，三个后端都已实现；GTK 上圆角 `<Image>` 按圆角裁剪像素。
  没有样式继承，也没有渐变、阴影和逐角圆角；平台差异（如 Windows 的不透明度是近似、macOS 带背景的普通按钮变为无边框）见 [`docs/platform-hosts.md`](docs/platform-hosts.md)。
- 视图更新策略：经基准测试（集成 Taffy 后 503 节点全提交 298 µs、504 节点 CSS Grid 323 µs、1,003 节点 634 µs，见 [`docs/architecture.md`](docs/architecture.md#51-视图更新开销测量与决定含-taffy-集成前后对比)），当前保持纯函数 `view` + 影子树 diff + 持久 `TaffyTree` 缓存。
- 所有宿主调用都在平台 UI 线程上串行发生；应用处理器与异步任务也在该线程（协作式调度）：异步 I/O 不会卡界面，CPU 密集的处理仍会。
  原生模态对话框期间异步任务暂停。异步运行器与外部事件循环见 [`docs/architecture.md`](docs/architecture.md#52-异步-io-与事件循环moonbitlangcoreasync-的-externaleventloop)。
- TSX 编译器：JSX 只能出现在组件 `return`、`<For>` 渲染函数、`fallback` 和 JSX 子节点里的 `{cond ? <A /> : <B />}` / `{cond && <A />}` 中，不能出现在其它表达式里（如 `list.map(x => <X />)`）；
  `<Show>`/`<For>` 的分支与行可以是单个元素或片段 `<>...</>`；`<Window title={...}>` 可以是响应式的；组件可以拆到多个 `.luna.tsx` 文件并相互导入（只支持相对路径、循环导入报错、整个程序生成一份 `.gen.mbt`）；
  TSX 样式支持 [`docs/tsx-dsl.md`](docs/tsx-dsl.md) 第 5 节的布局属性与第 5.1 节的视觉属性（颜色、字体、边框色与逐边宽度、圆角、不透明度、对齐），不支持渐变/阴影/样式继承；没有 source map。详见 [`docs/tsx-dsl.md`](docs/tsx-dsl.md#8-如实记录的限制)。
- 没有无障碍 API、正式分发签名或安装器；完整的缺口清单见
  [`docs/architecture.md`](docs/architecture.md#6-已知缺口与未决问题)。

## 许可证

Apache License 2.0，见 [LICENSE](LICENSE)；版权与第三方归属声明见 [NOTICE](NOTICE)。

## 致谢与第三方声明

- **[Native Shell (NSH)](https://github.com/longbridge/nsh)**（Copyright 2026 Longbridge，Apache License 2.0）与 **[NSGo](https://github.com/nsgo-dev/nsgo)**（Copyright 2026 ONEO，Apache License 2.0）：本项目的架构设计参考了二者（核心与平台解耦、批量变更协议、分层与验证方式）。我们移植的是设计而不是代码；具体借鉴与未借鉴的内容见 [`docs/architecture.md`](docs/architecture.md)。本项目与 Longbridge、ONEO 无关联，也未获其认可。
- **[Taffy](https://github.com/DioxusLabs/taffy)**（Copyright (c) 2018 Visly Inc.、Copyright (c) 2026 Taffy Authors，MIT License）：`taffy/` 中的布局算法与 Gentest 测试夹具移植自 Taffy，许可证全文见 [`taffy/LICENSE-MIT`](taffy/LICENSE-MIT)。

完整声明见 [NOTICE](NOTICE)。
