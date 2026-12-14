# 架构（Architecture）

> English summary: Luna Native is a MoonBit shared core (element tree, signals,
> id-keyed diff, layout, batch protocol, event protocol) plus three independent
> desktop backends (GTK 3, AppKit, Win32) that talk to the core only through
> the versioned host protocol. The design is modelled on
> [NSH](https://nsh.dev/docs/architecture/) and
> [NSGo](https://github.com/nsgo-dev/nsgo/blob/main/ARCHITECTURE.md): a
> platform-independent core produces one batch of mutations per turn and a thin
> native backend applies it and sends events back. This document says what we
> took from them, what we deliberately did not, and why.

Luna Native **只面向桌面（Windows / macOS / Linux）**，不以移动端、Web、终端为目标。

## 1. 分层与依赖方向

```
 cmd/counter* cmd/async_io*   每个平台一个几行的启动器：打开宿主 → launch(host) / run_app(app)
     │        │
     │        └──────────► desktop/gtk | desktop/macos | desktop/windows
     ▼                         （C 垫片 + MoonBit 适配器，实现 core.Host）
 examples/counter                          │
     │  （应用：只依赖 core）                ▼
     │                              desktop/common（Shim trait + NativeHost）
     │                                     │
     └──────────────► core ◄───────────────┘
                       元素树 · 信号/运行时 · 补丁与 diff · 布局接入 · 事件 · Host trait
                       · 运行循环 · MemoryHost · TracingHost
                        │
                        ▼
                      taffy（纯 MoonBit Block + Flexbox + CSS Grid 布局引擎，零平台/Luna 依赖）
```

规则（`sh tests/layering.sh` 在 CI 中强制，相当于 NSGo 的 layering test）：

- `taffy` 不 import 任何 Luna 包，也不依赖任何平台或原生库（6,604/6,604 非 float 上游 Gentest 夹具在 native 与 JS 目标全部通过）。
- `core` 只 import `taffy`，不依赖任何平台或原生库，因此可以在 native 与 JS 目标上做无界面测试。
- `examples/*`（应用）只 import `core`（`core` 重新导出全部样式类型）。同一份应用代码在三个桌面上运行。
- `desktop/common` 只 import `core`；`desktop/<os>` 只 import `core` 与 `desktop/common`，互相不 import。每个后端自成目录：
  `xxx.c`（薄的原生垫片，导出统一的 `luna_<os>_*` ABI）、`xxx.mbt`（把垫片适配为 `core.Host`）。
- `desktop/common` 与 `desktop/<os>` 另依赖 `moonbitlang/core/async`（只在 native 目标；`core` 与 `taffy` 不依赖，仍可在 JS 目标无界面测试）。
- `cmd/*` 把一个应用和**恰好一个**后端接起来。MoonBit 没有按操作系统选择包的条件编译，
  所以每个平台有一个几行的启动器；不同之处只有“怎样打开宿主”。

## 2. 一次交互的数据流

```
原生控件被点击/编辑 ──► 垫片入队事件 ──► Host::next_event ──► App::on_event
                                                                  │ 设置 Signal
core.run：Runtime 变脏 ──► App::view ──► validate ──► update(旧树, 新树)
   ──► 一个 Array[Patch] ──► Host::apply ──► 原生控件更新；必要时 layout ──► Host::place
```

- **一个事件一次提交**：处理器里设置多少个信号，只会产生一次视图求值、一次 diff、一个批次。
- **只传变化**：文本变化只产生 `SetText`；增删节点才产生 `Create/Remove`。
- **受控输入**：宿主已显示的编辑先记入影子树，不会回写给输入框。
- 协议细节见 [`host-protocol.md`](host-protocol.md)。

## 3. 借鉴了什么（以及为什么）

下面的依据来自对两份文档的阅读：NSH 的 *Architecture* 页（引擎线程 / 主线程、
`MountBatch`、三层结构、crate 依赖方向）和 NSGo 的 `ARCHITECTURE.md`
（代码地图、`Boundaries`、`Core flows`、`Verification`、`Open questions`）。
NSGo 自己的立场是“NSH 是参考而非约束：移植设计而不是代码”，我们同样如此。

| 借鉴点 | NSH / NSGo 的做法 | Luna Native 中的对应 | 为什么 |
| --- | --- | --- | --- |
| 核心与平台解耦 | `nsh-core` 不依赖平台和 JS 引擎，所以能无界面跑真实运行时；依赖方向 `core ← engine ← platforms` | `core` 无平台依赖；`MemoryHost` 提供无界面宿主；core 测试同时跑 native 与 JS | 让“同一份应用逻辑在三个桌面一致”首先在没有桌面的 CI 里可验证 |
| 每轮一次提交、一个批次 | “One turn is one commit”；一次提交产生一个 `MountBatch` | `Runtime`/`Signal` + `run`：每个事件至多一次视图求值与一个 `Array[Patch]` | 避免逐属性往返，批次是宿主唯一的变更入口，易于测试与追踪 |
| 只发送变化 | “Only changes travel”：未变的样式和帧不发送 | `update` 只对变化的文本/结构产生指令；布局仅在结构或视口变化时重算 | 宿主调用昂贵（跨 FFI、改原生控件） |
| 影子树 + diff | 核心保留 shadow tree，提交时做差异 | `run` 保留已挂载的 `Element` 树，`update` 以 ID+kind 匹配，先删后建 | 应用 ID 稳定，匹配简单且可预测 |
| 薄后端，主线程一次应用批次 | 平台后端“单次跳转到主线程，按顺序应用条目”，事件排队回传 | `Host::apply` 顺序执行；垫片内有事件队列；`next_event` 阻塞取事件 | 后端只做原生控件的创建、更新与事件转发，没有应用逻辑 |
| 后端按目标独立成包 | `internal/platform/<target>`，各自对应 `nsh-platform-*` | `desktop/gtk`、`desktop/macos`、`desktop/windows` 各自一个目录，彼此不依赖，只共享 `desktop/common` 的 `Shim` trait 与 `NativeHost[S]`（把补丁/事件映射到类型化 C ABI 的唯一一份代码） | 清晰分层，可单独演进、单独构建与测试；协议映射不会在三个后端间漂移 |
| 强制分层 | NSGo 用 `layering_test.go` 在每个目标上检查包只向下 import | `tests/layering.sh` 读取 `moon.pkg` 检查依赖方向（`taffy ← core ← desktop/common ← desktop/<os>`），进 CI | 架构规则写成可执行检查，不靠自觉 |
| Taffy 布局引擎 | 布局移植 Taffy，并对上游 Gentest 夹具校验 | 纯 MoonBit `taffy/` 包完整实现 CSS Block、Flexbox（含多行换行）与 CSS Grid（含绝对/固定定位、百分比、margin/border/padding/aspect-ratio），**6,604/6,604** 非 float 上游 Gentest 夹具通过；`core` 的 `Placer` 为每个窗口维护持久 `TaffyTree` 并复用内置布局缓存 | 跨平台一致的完整现代 CSS 布局，同时零外部/FFI 依赖 |
| 版本化的原生接口 | `nativeext` 的 `nsgo_nativeext_entry_v1` 与清单校验 | `core.protocol_version`、带默认实现的 `Host::protocol_version`、统一的 C 垫片 ABI v1 | 宿主接口稳定化：允许后端独立演进，并能在运行时拒绝不匹配的宿主 |
| 测试分层 | 核心/引擎无界面测试；`nsgotest`/`nsh-testing` 在各后端用原生输入跑应用，并有 agent 驱动运行中的应用 | `MemoryHost` 单元测试；`TracingHost` 的稳定 `luna:` 轨迹；各平台端到端脚本用原生输入驱动真实应用并断言轨迹 | 同一份应用既在无界面环境里测逻辑，又在真实后端里测集成 |
| 文档即设计契约 | NSGo 有 “Subjects / Read before changing” 表，把每份文档对应到要改的代码 | 见本文第 7 节 | 让修改者知道改什么前该读什么 |
| 把未决问题写下来 | NSGo 的 *Open questions* 要求先确认再决定 | 本文第 6 节“已知缺口与未决问题” | 不假装完成 |

## 4. 没有借鉴什么（以及为什么）

| 没有借鉴 | 他们的做法 | 我们的取舍与理由 |
| --- | --- | --- |
| 细粒度响应式图 | Solid 风格：组件只运行一次，绑定追踪依赖，只重跑绑定 | 我们的视图是对信号的纯函数，每次提交整体求值再 diff。**已做基准测量（见第 5.1 节）**：集成完整 Taffy 后，1,003 个原生控件的整树提交仍仅需 **0.634 ms**（60 Hz 帧预算的 3.8%），因此当前保持纯函数视图，后续阶段再按需评估细粒度依赖图。 |
| 独立引擎线程 / 邮箱 | 应用逻辑在引擎线程，主线程“从不等待 JS”，动画和滚动不被忙碌的逻辑冻结 | 本仓库是单线程运行循环：处理器就在 UI 线程上执行。MoonBit native 的线程方案超出当前范围；代价是耗时处理器会卡界面，已在协议文档中写明。 |
| 引擎侧文本测量与排版 | 经平台 `TextEngine` 在引擎线程排版，主线程只绘制 | 部分借鉴：核心通过 `Host::measure` 向平台文本引擎询问偏好尺寸（GTK/Pango、AppKit 单元格度量、Win32 GDI），按内容与宽度缓存，布局在核心里完成。**不同**：文本仍由原生控件自己绘制，测量发生在 UI 线程，没有 CoreText/DirectWrite 的富文本排版。 |
| 自绘与渲染管线、动画时钟、样式/Tailwind/主题、虚拟化列表与滚动 | NSH 的核心职责之一 | 不在范围内。我们只有一小组原生控件词汇。 |
| 无障碍、i18n、系统托盘、通知、托管视图（WebView/Video）、音频等 | NSGo 的大量包 | 不在范围内；原生控件自带系统无障碍行为，但我们没有为它提供应用层 API，也没有验证。菜单、剪贴板、对话框、多窗口、光标、浅色/深色主题已在协议 v4 提供。 |
| 多平台矩阵（iOS/Android/Web/TUI/小程序/HarmonyOS） | 大量后端 | 明确只做桌面三平台。 |
| 三层组件结构（primitives / base / styled） | `nsh-core` / `nsh-base` / 组件库 | 只有核心原语和一个示例应用。 |
| 多引擎嵌入 | 一个引擎可嵌入第三方宿主的多窗口 | 协议 v4 支持单个 `core.run` 宿主管理多个独立原生窗口（`App::windows()`），但不支持把引擎嵌入外部应用窗口。 |
| 打包、签名、更新、沙箱与能力、MCP 自动化 | `nsh`/`nsgo` 命令行与相关包 | 不在范围内；构建用 `moon`，测试用脚本。 |
| 把 C/Rust ABI 做成可供第三方插件使用的稳定接口 | `nativeext` 的 C ABI 与句柄表 | 我们的 `Host` 是进程内 MoonBit trait，C 垫片 ABI 只是后端内部实现细节（虽然已统一并文档化）。 |

## 5. 关键设计决定

1. **应用 ID 稳定且由应用拥有。** 事件按 ID 寻址，diff 按 ID+kind 匹配，不需要 key 推断。
2. **App 是 trait，而不是内置计数器。** `App { runtime, view, on_event }` 让任意应用复用同一个 `run`；
   旧的 `Counter`/`run_counter` 已移除（见 CHANGELOG）。
3. **先删后建。** 一批补丁里所有 `Remove` 在前，保证 ID 换父节点不重复挂载；协议不提供“移动”。
4. **受控输入不回显。** 见第 2 节；避免对原生输入控件的多余写入（例如重新设置同样的文本，在某些平台上可能重置光标或选区；该副作用我们没有逐平台验证，只是不去触发它）。
5. **协议版本是 trait 的默认方法。** 既让现有宿主无需改动，又允许日后拒绝不匹配的宿主。
6. **轨迹是测试预言。** `TracingHost` 的 `luna:` 行有稳定格式，三个平台的端到端脚本断言同一组行，
   于是“同一份应用逻辑在三端行为一致”不依赖各平台的截图或辅助功能树。
7. **每个非空批次或纯样式变更后重新布局，但只发送变化的帧。** 文本或样式变化可能改变几何；`Placer` 为每个窗口维护持久 `TaffyTree`，
   仅对变化节点标脏并复用未变子树的 Taffy 缓存，对比上一次的帧只把不同的交给宿主（对应 NSH 的“只有变化才传输”）。显示缩放变化时丢弃测量缓存与 Taffy 缓存并重发全部帧。
8. **只做桌面。** 因此可以直接用原生控件而不自绘。
9. **焦点遍历在核心里。** 宿主吞掉 Tab 并上报 `KeyPressed`，运行器按树顺序发出 `Focus` 补丁（跳过禁用控件），
   三个平台顺序一致，不依赖各自的原生 Tab 链；Runtime 的 `focus/select/scroll_to` 命令与视图补丁合并成同一批。
10. **增长的 `scroll` 容器像 CSS `flex: 1` 一样基准为 0，并默认 `overflow-y: scroll`。** 否则它的内容高度会把兄弟节点挤小；`scroll` 的直接 flex 子项不缩小（`flex_shrink = 0`），由 Taffy 的 `scrollable_overflow_rect` 计算准确的内容范围。

### 5.1 视图更新开销测量与决定（含 Taffy 集成前后对比）

在考虑是否用细粒度依赖追踪取代纯函数 `view() -> Element` 以及将布局引擎从手写单行 flexbox 切换为纯 MoonBit `taffy/` 之际，我们在 `core/bench_wbtest.mbt` 中对不同规模的树测量了单叶子更新（仅修改顶部计数标签文本）的完整提交路径（`view` + `validate` + `update` + 带热缓存的 `Placer::relayout`）。

测试环境：Linux x86-64，Intel Core i5-13500H，MoonBit `0.1.20261126`，命令 `moon bench core --target native --release`（以及 `--target js`）：

| 场景 | 节点数 | Native `--release`（Taffy 前 → 后） | JS 目标（Taffy 前 → 后） | Taffy 后占 16.67 ms（60 Hz）预算 |
| --- | ---: | ---: | ---: | ---: |
| 示例应用完整提交 | 13 | 5.75 µs → **15.22 µs** ± 217 ns | 7.52 µs → 16.08 µs ± 527 ns | 0.091% |
| 20 行表单完整提交 | 103 | 48.10 µs → **54.47 µs** ± 1.59 µs | 60.31 µs → 62.24 µs ± 513 ns | 0.33% |
| 100 行表单完整提交 | 503 | 273.82 µs → **298.35 µs** ± 2.98 µs | 314.97 µs → 328.38 µs ± 7.52 µs | 1.79% |
| 200 行表单完整提交 | 1,003 | 589.19 µs → **634.46 µs** ± 13.27 µs | 695.17 µs → 769.77 µs ± 16.57 µs | 3.81% |
| CSS Grid（125×4）完整提交 | 504 | — → **322.69 µs** ± 2.53 µs | — → 459.05 µs ± 10.42 µs | 1.94% |

（注：Taffy 集成前的 0.3 版本曾在真机 macOS 15.7.1 arm64 / MoonBit `0.1.20261207` 上测得 13 节点 6.39 µs、103 节点 53.46 µs、503 节点 285.70 µs、1,003 节点 596.74 µs；Taffy 集成后尚未在真机复跑基准。）

503 节点各阶段拆分（Native `--release`，Taffy 集成后）：

| 阶段 | Taffy 前 | Taffy 后（mean ± σ） | 占四阶段之和比例 |
| --- | ---: | ---: | ---: |
| `view`（整树构造，共享默认 `Style`） | 28.42 µs | **29.64 µs** ± 148 ns | 12.1% |
| `validate`（树校验） | 15.39 µs | **16.34 µs** ± 45 ns | 6.7% |
| `update`（按 ID 差异） | 59.93 µs | **61.94 µs** ± 362 ns | 25.3% |
| `relayout`（持久 `TaffyTree` 热缓存重排与帧差异） | 121.53 µs | **136.86 µs** ± 903 ns | 55.9% |

（在 JS 目标下，503 节点热缓存 `relayout` 甚至从 159.48 µs 降到了 **156.48 µs**，得益于持久 `TaffyTree` 跳过未变子树的布局计算。）

**结论：**

1. **完整 CSS 布局几乎零额外成本**：引入完整 Block + Flexbox + CSS Grid 后，1,003 个真实原生控件的整树提交仅增加 7.7%（**0.634 ms**，60 Hz 预算的 3.8%），504 节点 CSS Grid 也仅需 **0.323 ms**。
2. **当前纯函数视图依然足够快**：503 节点下 `view + validate + update` 合计仅约 **108 µs**（占 60 Hz 帧预算 0.65%），仍小于单次 `relayout`（137 µs）；后续引入细粒度响应式依赖图时可与增量 Taffy 同步结合，进一步避免全树遍历。

### 5.2 异步 I/O 与事件循环（`moonbitlang/core/async` 的 `ExternalEventLoop`）

> English summary: UI state, Taffy layout and all MoonBit code stay on the OS main thread. A backend registers a
> `moonbitlang/core/async` `ExternalEventLoop` (`@async.set_external_event_loop`): the async scheduler, also on the main
> thread, calls the backend's single-step `poll(timeout)` whenever it would otherwise block, so timers, files, sockets,
> HTTP and processes progress while the window stays live, and a foreign-thread-safe `wakeup()` lets the async I/O
> thread interrupt a blocked `poll`. `core.Session` is the synchronous, stepwise form of `core.run` that the async
> runner (`desktop/common.run_async`) drives.

**线程模型。** 不引入第二个 UI 线程，也不把 UI 引擎搬到别的线程：UI 状态、Taffy 布局和所有 MoonBit 代码仍在 OS 主线程。
`core/async` 在启用外部事件循环时，把它自己的“等待 I/O”部分放进一个专用后台线程；这个线程**只**等待，
完成后通过后端的 `wakeup` 唤醒主线程；所有任务（`@async.sleep`、`@fs`、`@http`、`@socket`、子进程……）仍在主线程上协作式调度。

```
 主线程                                              core/async 的 I/O 等待线程
 ──────                                              ──────────────────────────
 async 调度器：就绪任务都跑完了
   └─ extloop.poll(timeout)  ◄── 本后端实现 ──────────  I/O 完成 ─► wakeup()（只碰 C 状态，不碰 MoonBit 内存）
        单步泵 GTK / AppKit / Win32 事件
        （GUI 事件入垫片队列；有事件则通知 LoopSignal）
   ├─ 处理 core/async 自己的事件与定时器
   └─ 唤醒 GUI 任务（run_async）：Session::pump → App::on_event → 提交一个补丁批
```

**`ExternalEventLoop` 契约在三个后端的实现**（C 垫片导出 `luna_<os>_poll` / `try_next` / `wakeup` / `loop_init` / `loop_terminate`）：

| | Linux（GTK 3，`desktop/gtk/gtk.c`） | macOS（AppKit，`desktop/macos/macos.c`） | Windows（Win32，`desktop/windows/windows.c`） |
| --- | --- | --- | --- |
| `poll(Some(0))` | `g_main_context_iteration(ctx, FALSE)`，最多 256 轮，立即返回 | `nextEventMatchingMask:` 截止 `distantPast`，取尽队列后返回 | `PeekMessageW` 取尽队列，不等待 |
| `poll(Some(t))` | 临时 `g_timeout_add` 源 + 一轮阻塞迭代，返回前移除（不泄漏） | 截止 `dateWithTimeIntervalSinceNow:` | `MsgWaitForMultipleObjectsEx(…, t, QS_ALLINPUT, MWMO_INPUTAVAILABLE)` |
| `poll(None)` | 一轮阻塞的 `g_main_context_iteration(ctx, TRUE)` | 截止 `distantFuture` | `INFINITE` |
| `wakeup()`（任意线程） | 互斥保护的待唤醒标志 + `g_main_context_wakeup(ctx)` | 标志 + 投递 `NSEventTypeApplicationDefined`（`postEvent:atStart:`，线程安全；调用线程自带 autorelease pool） | 互斥/`InterlockedExchange` 标志 + `PostMessageW` 到循环创建的隐藏 `HWND_MESSAGE` 窗口（先于任何应用窗口存在，最后一个窗口关闭后依然有效） |
| 不丢唤醒 | 标志在进入等待前检查；GLib 的唤醒 eventfd 在两次迭代之间保持置位 | 未取出的唤醒事件留在队列里；标志使下一次 `poll` 以 `distantPast` 立即返回 | 未取出的消息留在队列里，`MWMO_INPUTAVAILABLE` 使下一次等待立即返回 |
| `terminate()` | 清空唤醒状态 | 清空唤醒状态 | 销毁隐藏窗口 |

`get_wakeup_callback_for_foreign_thread` 返回的 `FuncRef` 是 `() => host_wakeup()`：直接调用一个纯 C 函数，
**不触碰 MoonBit 引用计数或运行时**（`core/async` 要求，因为它在 I/O 线程上被调用）。`terminate` 在 `async fn main` 返回、
`core/async` 做完自己的清理之后才被调用，所以后端不要在 `main` 内部拆掉循环状态（`run_async` 只关闭宿主，不碰循环）。

**同步入口保持兼容。** `luna_<os>_next()` 现在是 `while (!ready) poll(-1)` 再弹出一个事件，即同一个 `poll` 原语之上的薄层；
`core.run`、`launch`、`cmd/counter*` 和既有端到端脚本不变（它们因此也在三个平台上覆盖了 `poll`）。

**核心侧：`Session` 与唤醒钩子（`core`，无异步依赖，native 与 JS 均可无界面测试）。**

- `Session::start(host, app)` / `handle_event(event)` / `flush()` / `pump()` / `finish()` 是 `core.run` 的逐步形式；
  `run` 现在就是“`start`，循环 `handle_event(host.next_event())`，`finish`”。`pump()` 用 `Host::try_next_event`（永不阻塞）
  取尽宿主已有的事件，再 `flush()`，直到没有新事件，所以返回 `Ok(true)` 时调用者可以安全地阻塞。
- `Runtime::on_wake(hook)`：信号由干净变脏、命令入队、`quit()`、`request_commit()` 时同步调用（只在 UI 线程）。
  异步任务只需 `signal.set(...)`；钩子唤醒运行器，运行器下一轮提交，所以**任意异步任务**都能触发重渲染与增量 Taffy 重新布局
  （`Placer` 的持久 `TaffyTree` 只重算变化的子树）。`Runtime::request_commit()` 用于改了 `Signal` 之外的状态。
- `Host::try_next_event` 是新增的带默认实现（`None`）的 trait 方法；`NativeHost` 与 `MemoryHost` 实现了它。

**异步运行器（`desktop/common`、每个后端的 `run_app`）。**

```moonbit
async fn main {
  let app = MyApp::new()
  // 打开宿主，注册本后端的 ExternalEventLoop，然后把 app 当作一个异步任务运行：
  let result = @gtk.run_app(app, tasks=async fn(group) {
    group.spawn_bg(no_wait=true, async fn() {
      @async.sleep(1000)               // 或 @fs / @http / @socket / 子进程 ……
      app.status.set("done")           // 在主线程上；运行器被唤醒并提交
    })
  })
  ...
}
```

- `run_async(host, app, signal, tasks?)` 在 `with_task_group` 里跑 `Session::pump` 循环，睡在 `LoopSignal`（`Cond` + 标志）上；
  `tasks` 在同一个任务组里启动，可以继续向 `group` 里派生任务。
- **结构化并发取消**：应用结束（最后一个窗口关闭、`Runtime::quit()` 或出错）时运行器调用 `group.return_immediately()`，
  所有仍在运行的任务被取消并运行它们的 `defer`；任务里抛出的错误在其他任务被取消后向上传播。
- 必须在做任何异步工作**之前**注册外部循环（`run_app` 在 `async fn main` 里第一件事就做了）；一个进程只能注册一个外部循环。
- 示例：`examples/async_io`（模型/视图只依赖 `core`；`tasks.mbt` 只在 native 目标编译：定时器、`@fs` 文件往返、
  127.0.0.1 上的 `@http` 服务端 + 客户端）与 `cmd/async_io*`；`--selftest` 自动运行并断言，`--selftest-click` 还要求按钮被点过。

**第 2 阶段（细粒度响应式与 `create_resource`）的接入点。** 不需要再改 `desktop/` 垫片：

1. 反应式刷新调度：把 `Owner` 的 flush 排进 `Runtime::on_wake` 钩子（已有，UI 线程、同步）；`Session::flush()` 之前先跑 flush。
2. 异步资源：`create_resource` 的 fetcher 就是 `run_app(tasks=…)` 里的任务；用 `group.spawn(…)` 得到的 `Task` 或 `Owner` 的清理钩子取消；
   应用结束时已有的 `return_immediately` 会取消所有资源。
3. 设置信号、读取 `Runtime::is_dirty()`、`Session` 的任意步骤都只在主线程发生，所以 Stage 2 的信号图不需要锁。

**限制（如实记录）。**

- CPU 密集的处理器和同步阻塞调用仍会卡住界面，因为任务与 UI 共用主线程（协作式）；长循环里用 `@async.pause()`。
- 原生模态对话框（`gtk_dialog_run`、`NSAlert runModal`、`MessageBoxW`/文件对话框）在自己的嵌套循环里运行，期间 `poll` 不被调用，
  异步任务暂停到对话框返回；GUI 事件仍被系统处理。
- macOS 为了轮询键盘焦点保留了既有的 100 ms 周期性 `NSEvent`，所以空闲时 `poll(None)` 约每 100 ms 返回一次（返回后被 `core/async` 立即重新等待，没有行为影响）。
- **TLS/OpenSSL 打包注意：** `core/async/http`、`websocket` 的 HTTPS/WSS 在 Windows 用 Schannel（系统自带），
  在 Linux 与 macOS 通过 `core/async/tls` **动态加载 OpenSSL**（`libssl`/`libcrypto`）。因此独立分发的 macOS `.app`（`scripts/package-macos.sh`）
  里的应用如果发 HTTPS 请求，需要随包附带 `libssl`/`libcrypto` 并让动态加载器找得到（或日后提供可选的原生 HTTP 桥接）；
  纯 HTTP、本机回环、文件、定时器、子进程不受影响。CI 的异步用例只用 127.0.0.1 回环，不访问外网。这一点**没有**在没有 OpenSSL 的干净 macOS 上验证。
- 一个进程只能注册一个外部事件循环；`core/async` 的 `ExternalEventLoop` 目前只在 native 目标可用（不支持 wasm）。

## 6. 已知缺口与未决问题

- 没有细粒度依赖追踪；当前整树提交在 1,003 节点下为 0.634 ms（见第 5.1 节），计划在下一阶段评估与演进。
- 没有独立的引擎线程；CPU 密集的处理器会阻塞 UI（异步 I/O 不会，见第 5.2 节）。
- 布局由纯 MoonBit `taffy/` 提供完整 CSS Block、Flexbox（含多行换行）与 CSS Grid（含绝对/固定定位、百分比、margin/border/padding/aspect-ratio，6,604/6,604 非 float 上游 Gentest 夹具通过）；尚不支持 CSS `float`、行内富文本流与文本样式（字体、字号、颜色）；
  文本测量仍发生在 UI 线程，用平台文本引擎而不是 CoreText/DirectWrite 排版。
- DPI：布局在逻辑像素；Win32 已是 per-monitor DPI v2，GTK/AppKit 报告系统缩放。
  macOS 真机 2x Retina 屏（`scale 200`）已验证；Linux（`GDK_SCALE=2`）与 Windows（`LUNA_FORCE_SCALE=150`）已走通缩放路径；
  但 Linux/Windows 真实高 DPI 显示器、分数缩放与跨显示器拖动（`WM_DPICHANGED` / `windowDidChangeBackingProperties:`）**未验证**。
- 输入法组字：GTK 用内置组合表（dead key）在 CI 中验证；AppKit 的 marked text 路径已实现但**未验证**；Win32 不报告组字。
  真实输入法（ibus/fcitx、拼音、微软拼音）、物理键盘均**未验证**。
- 协议没有“移动节点”指令；滚动条在 Win32 上会盖住内容右侧约 17 像素（核心不知道滚动条宽度）。
- 桌面集成（协议 v4）已实现剪贴板、多窗口、菜单栏、对话框（打开/保存/消息）、光标、窗口标题/RGBA 图标、浅色/深色主题与可拦截的关闭/生命周期事件；但实时系统主题切换在 macOS/Windows CI 上未触发，文件对话框在 macOS/Windows CI 上未做交互式驱动，光标与 Dock 图标外观未做视觉截图比对（详见 `docs/platform-hosts.md` 与 `README.md`）。
- 没有无障碍 API，没有系统托盘/通知，没有打包。
- 未决：是否把宿主协议序列化成跨语言格式？目前仍保持进程内 MoonBit trait。

## 7. 文档索引（改动前应先读）

| 文档 | 改动这些之前阅读 |
| --- | --- |
| [`host-protocol.md`](host-protocol.md) | `core.Host`、`Patch`、`Event`、`Frame`、任何 `desktop/*` 后端或其 C 垫片 |
| [`platform-hosts.md`](platform-hosts.md) | 某个平台后端的实现细节、已知限制、验证记录 |
| [`testing.md`](testing.md) | 测试、CI、端到端脚本、`MemoryHost`/`TracingHost` |
| 本文 | 包的依赖方向、响应式/diff/布局策略、取舍 |
| [`../CHANGELOG.md`](../CHANGELOG.md) | 版本间的破坏性变化 |
