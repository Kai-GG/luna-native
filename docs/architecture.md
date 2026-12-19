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
>
> Since Stage 2 the core also has a Solid-style fine-grained reactive graph
> (`Signal`, `Memo`, `Effect`, `Owner`, `batch`/`untrack`, `Show`/`for_each`,
> `Resource`) whose bindings patch single mounted nodes and relayout through the
> persistent Taffy tree without evaluating the view or diffing the tree; see
> section 5.3 for the design and the measured before/after numbers.
>
> Stage 3 adds `luna-tsx` (`tsx/` + `cmd/luna-tsx`), a pure MoonBit compile-time
> compiler from a TSX-shaped DSL to the contract of section 5.3 (static
> `view` skeleton + `setup` bindings, `Show`, keyed `For`). It sits beside the
> core, not on top of it: it imports no Luna package and emits ordinary MoonBit
> that imports `core`. See [`tsx-dsl.md`](tsx-dsl.md).

Luna Native **只面向桌面（Windows / macOS / Linux）**，不以移动端、Web、终端为目标。

## 1. 分层与依赖方向

```
 cmd/counter* cmd/async_io* cmd/tsx_todo*   每个平台一个几行的启动器：打开宿主 → launch(host) / run_app(app)
     │        │
     │        └──────────► desktop/gtk | desktop/macos | desktop/windows
     ▼                         （C 垫片 + MoonBit 适配器，实现 core.Host）
 examples/counter | async_io | tsx_todo   │
     │  （应用：只依赖 core）                ▼
     │                              desktop/common（Shim trait + NativeHost）
     │                                     │
     └──────────────► core ◄───────────────┘
                       元素树 · 信号/运行时 · 补丁与 diff · 布局接入 · 事件 · Host trait
                       · 运行循环 · MemoryHost · TracingHost
                        │
                        ▼
                      taffy（纯 MoonBit Block + Flexbox + CSS Grid 布局引擎，零平台/Luna 依赖）

 构建期（与上面的运行时分层正交）：
 app.luna.tsx ──► cmd/luna-tsx ──► tsx（纯 MoonBit 编译器，只依赖标准库）──► app.gen.mbt（普通 MoonBit，import core）
```

规则（`sh tests/layering.sh` 在 CI 中强制，相当于 NSGo 的 layering test）：

- `taffy` 不 import 任何 Luna 包，也不依赖任何平台或原生库（6,604/6,604 非 float 上游 Gentest 夹具在 native 与 JS 目标全部通过）。
- `core` 只 import `taffy`，不依赖任何平台或原生库，因此可以在 native 与 JS 目标上做无界面测试。
- `examples/*`（应用）只 import `core`（`core` 重新导出全部样式类型）。同一份应用代码在三个桌面上运行。
- `desktop/common` 只 import `core`；`desktop/<os>` 只 import `core` 与 `desktop/common`，互相不 import。每个后端自成目录：
  `xxx.c`（薄的原生垫片，导出统一的 `luna_<os>_*` ABI）、`xxx.mbt`（把垫片适配为 `core.Host`）。
- `desktop/common` 与 `desktop/<os>` 另依赖 `moonbitlang/core/async`（只在 native 目标；`core` 与 `taffy` 不依赖，仍可在 JS 目标无界面测试）。
- `cmd/*` 把一个应用和**恰好一个**后端接起来。MoonBit 没有按操作系统选择包的条件编译，
  所以每个平台有一个几行的启动器；不同之处只有“怎样打开宿主”。**例外是 `cmd/luna-tsx`**：它是编译器命令行，不是应用，只 import `tsx`，不 import 任何后端、`core` 或 `taffy`。
- `tsx`（TSX → MoonBit 编译器）只依赖 MoonBit 标准库，不 import 任何 Luna 包：编译器生成 `core` 的调用，但自己不链接 `core`，也就不会因为 `core` 改动而无法编译。
  `tests/tsx_fixtures`（被编译的夹具）与 `examples/tsx_todo` 一样只 import `core`。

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
| 细粒度响应式图 | Solid 风格：组件只运行一次，绑定追踪依赖，只重跑绑定 | **第 2 阶段已实现（见第 5.3 节）**：`Signal`/`Memo`/`Effect`/`Owner` 依赖图加上绑定 API（`bind_text`、`bind_style` 等），绑定变化只修补对应的已挂载节点并经持久 `TaffyTree` 局部重排，不求值视图、不做整树 diff。纯函数 `view` 仍然可用且行为不变（读了信号的视图仍整树提交）；两种方式可在同一应用里混用。 |
| 独立引擎线程 / 邮箱 | 应用逻辑在引擎线程，主线程“从不等待 JS”，动画和滚动不被忙碌的逻辑冻结 | 本仓库是单线程运行循环：处理器就在 UI 线程上执行。MoonBit native 的线程方案超出当前范围；代价是耗时处理器会卡界面，已在协议文档中写明。 |
| 引擎侧文本测量与排版 | 经平台 `TextEngine` 在引擎线程排版，主线程只绘制 | 部分借鉴：核心通过 `Host::measure` 向平台文本引擎询问偏好尺寸（GTK/Pango、AppKit 单元格度量、Win32 GDI），按内容与宽度缓存，布局在核心里完成。**不同**：文本仍由原生控件自己绘制，测量发生在 UI 线程，没有 CoreText/DirectWrite 的富文本排版。 |
| 自绘与渲染管线、动画时钟、Tailwind/完整主题系统、虚拟化列表与滚动 | NSH 的核心职责之一 | 不在范围内。我们只有一小组原生控件词汇；**基础视觉样式**（颜色、字体、边框、圆角、不透明度与浅色/深色令牌）是 0.4 加入的小子集，由原生控件自己绘制（第 5.4 节），不是自绘管线。 |
| 无障碍、i18n、系统托盘、通知、托管视图（WebView/Video）、音频等 | NSGo 的大量包 | 不在范围内；原生控件自带系统无障碍行为，但我们没有为它提供应用层 API，也没有验证。菜单、剪贴板、对话框、多窗口、光标、浅色/深色主题已在协议 v4 提供，基础视觉样式在协议 v5。 |
| 多平台矩阵（iOS/Android/Web/TUI/小程序/HarmonyOS） | 大量后端 | 明确只做桌面三平台。 |
| 三层组件结构（primitives / base / styled） | `nsh-core` / `nsh-base` / 组件库 | 只有核心原语和一个示例应用。 |
| 多引擎嵌入 | 一个引擎可嵌入第三方宿主的多窗口 | 协议 v4/v5 支持单个 `core.run` 宿主管理多个独立原生窗口（`App::windows()`），但不支持把引擎嵌入外部应用窗口。 |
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

**第 2 阶段（细粒度响应式与 `create_resource`）的接入点（已在第 5.3 节实现）。** 不需要再改 `desktop/` 垫片：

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
  里的应用如果发 HTTPS 请求，需要随包附带 `libssl`/`libcrypto` 并让动态加载器找得到（或改用系统 TLS 的原生 HTTP 桥接 `net/`，见 [`networking.md`](networking.md)）；
  纯 HTTP、本机回环、文件、定时器、子进程不受影响。CI 的异步用例只用 127.0.0.1 回环，不访问外网。这一点**没有**在没有 OpenSSL 的干净 macOS 上验证。
- 一个进程只能注册一个外部事件循环；`core/async` 的 `ExternalEventLoop` 目前只在 native 目标可用（不支持 wasm）。

### 5.3 细粒度响应式图与增量 UI 绑定（第 2 阶段）

第 5.1 节的测量显示整树提交本身并不慢，但它的开销与树的大小成正比：改一个标签也要重建、校验、diff 整棵树。第 2 阶段在 `core` 里加入 Solid 风格的细粒度依赖图，
并让它直接驱动已挂载的节点与持久 `TaffyTree`。图本身是纯 MoonBit、单线程、零依赖（`core/graph.mbt`，同样在 `native` 与 `js` 目标上无界面测试）；`taffy` 仍在 `core` 之下且零依赖，`desktop/*` 没有任何改动，`tests/layering.sh` 照常通过。

**依赖图（`core/graph.mbt`）。**

| 概念 | API | 语义 |
| --- | --- | --- |
| 信号 | `Signal::new` / `get` / `peek` / `set` / `update` / `notify` | `get` 订阅当前计算；`peek` 与 `Runtime::untrack` 不订阅；`set` 用 `Eq` 短路相等写入；`notify` 在 `==` 看不见变化（就地修改）时强制通知 |
| 记忆 | `Memo::new` / `get` / `peek`（`Memo::new_with` 自定义相等） | 惰性求值、缓存；自己也是数据源；值未变则不向下游传播 |
| 副作用 | `Effect::new` / `Effect::new_render` | 自动追踪；渲染副作用先于普通副作用执行（绑定属于渲染副作用） |
| 作用域 | `Runtime::create_root`（返回释放函数）、`create_scope`、`create_child_scope`、`Owner::run` / `dispose`、`on_cleanup` | 每个计算与 root 拥有其内部创建的计算、作用域与清理回调；重跑或释放时先释放它们，因此不会留下过期订阅 |
| 批处理 | `Runtime::batch` / `Runtime::flush` | 一批写入合并成一次无毛刺的刷新；批内读 `Memo` 永不过期 |
| 条件与列表 | `Runtime::show`、`Runtime::for_each`（按 key，每项一个 `Owner`） | 离开的分支或行连同其副作用、绑定、清理回调、异步任务一起释放；重排保留各行作用域 |
| 异步资源 | `Runtime::create_resource`（可移植状态机）、`create_async_resource`（仅 native，接 `core/async`） | 见下文 |

传播采用 clean / check / dirty 三色：写入把直接订阅者标为 dirty、更下游标为 check，副作用只入队一次；check 节点先把它的 memo 源更新到最新，只有某个源**真的变了**才重跑。
所以菱形依赖 `A -> B, C -> D` 中 `D` 每次更新至多求值一次，也不会看到 `B` 与 `C` 不同步的中间状态；条件分支里的依赖每次重跑后重新收集，没走的分支会被取消订阅。
环路不会死循环：一个副作用在同一次刷新里重跑超过 100 次会被停止并把错误记入 `Runtime::reactive_errors`（刷新继续）；互相依赖的 memo 报告环路并保留上一次的值。

**绑定与增量提交（`core/bindings.mbt`、`core/commit.mbt`）。** `Runtime::bind_text` / `bind_style` / `bind_checked` / `bind_enabled` / `bind_cursor` / `bind_children` 把某个已挂载元素 ID 的属性绑到一个读信号的函数上。
`App::setup`（新增，默认空实现）在第一次挂载后运行一次，应用在其中声明绑定；绑定属于调用时的 `Owner`，随它结束。每个事件、`Runtime::on_wake` 唤醒或异步任务完成后，`Session` 的一轮提交是：

1. `Runtime::flush`：运行排队的副作用，绑定把新值写进该节点的覆盖层并登记“脏节点”；
2. 如果视图读过变化的信号（或调用了 `request_commit`），走原来的整树路径（求值、校验、diff、同步 Taffy）——行为与之前完全一致；
3. 否则只走**增量路径** `Session::commit_bindings`：对每个脏节点只发一个 `SetText` / `SetChecked` / `SetEnabled` / `SetCursor` 补丁，样式变化只对该节点调用 `TaffyTree::set_style`，随后在持久 `TaffyTree` 里只重排被标脏的祖先路径，再只把几何真的变了的节点的帧交给宿主。视图不求值、不 diff、不遍历未变兄弟节点。

`Session::stats()` 返回 `SessionStats`（`view_evals`、`full_commits`、`binding_commits`、`binding_patches`、`taffy_nodes_synced`、`measure_calls`），测试用它证明一次绑定更新只出现在 `binding_*` 计数里。
受控输入的用户编辑照旧被记录而不回显；绑定值在其后发生的整树提交里依然保留，diff 仍是最小的；无效的绑定值与无效的树一样被拒绝。
为配合这条路径，`TaffyTree` 的取整阶段变为增量的：每个节点记录上次取整时的累计偏移，且其子树内没有任何节点的未取整布局、子节点或悬浮子节点列表变化时，整棵子树被跳过
（`taffy/rounding_incremental_test.mbt` 对随机编辑序列验证“增量取整 == 整树取整”）。

**异步资源与取消。** `Runtime::create_resource(source, fetcher)` 在某个 `Owner` 里创建 `Resource[T]`：`value()` / `loading()` / `error()` 是普通信号，所以绑定读它们就能细粒度更新界面。
`source` 变化（新值与旧值 `Eq` 不等）时，上一个请求的取消函数被调用，迟到的结果被丢弃（`Completer` 带代号，过期的 `resolve`/`reject` 什么也不做）；所属作用域被释放时（`Show` 分支或 `for_each` 行离开、会话结束）同样取消。
这个状态机是可移植的纯 MoonBit，在 `native` 与 `js` 上都有确定性测试。仅 native 的 `Runtime::create_async_resource(group, source, fetcher)` 把它接到 `moonbitlang/core/async`：
抓取函数作为 `TaskGroup` 里的任务运行，取消即 `Task::cancel`（`defer` 块会执行）。任务运行在 UI 线程上，结果直接写信号，信号写入经 `Runtime::on_wake` 唤醒运行器，整个过程没有锁，也不需要改动 `desktop/` 垫片。

**迁移。** 旧 API 全部保留：`Signal::new/get/set`、`view` 里读信号、`Runtime::request_commit` 的行为不变，旧测试无需改动。`Runtime::create_signal`、`create_memo`、`create_effect` 等是 `Runtime` 上的等价入口。
`examples/counter` 与 `examples/async_io` 已迁移：`view` 变成静态骨架（不读信号），状态通过 `setup` 里的绑定、`Memo` 与（`async_io` 里的）由定时器驱动、可被取消的 `Resource` 显示；三个平台的端到端脚本断言同一组轨迹行，无需改脚本。

**测量。** 与第 5.1 节同一台机器（Linux x86-64，Intel Core i5-13500H，MoonBit `0.1.20261126`），`moon bench core --target native --release`（以及 `--target js --release`），
更新一个标签的文本或宽度，对比“读信号的 `view`：整树重建 + 校验 + diff + 重排”与“`bind_text` / `bind_style`：只改一个节点”（`MemoryHost`，一次 `signal.set` + `Session::flush`）：

| 场景 | 节点数 | Native 整树 → 细粒度 | JS 整树 → 细粒度 |
| --- | ---: | ---: | ---: |
| 文本更新 | 103 | 45.42 µs → **8.48 µs**（5.4×） | 52.39 µs → **10.81 µs**（4.8×） |
| 文本更新 | 503 | 218.54 µs → **18.64 µs**（11.7×） | 254.99 µs → **29.79 µs**（8.6×） |
| 文本更新 | 1,003 | 456.68 µs → **32.59 µs**（14.0×） | 526.44 µs → **54.23 µs**（9.7×） |
| 样式（宽度）更新 | 103 | 38.97 µs → **9.14 µs**（4.3×） | 48.30 µs → **11.06 µs**（4.4×） |
| 样式（宽度）更新 | 503 | 191.85 µs → **18.87 µs**（10.2×） | 230.19 µs → **29.78 µs**（7.7×） |
| 样式（宽度）更新 | 1,003 | 396.25 µs → **33.25 µs**（11.9×） | 509.00 µs → **52.78 µs**（9.6×） |

图本身的开销：一次写入经一个 `Memo` 通知 100 个副作用 4.24 µs（JS 4.66 µs），1,000 个副作用 40.09 µs（JS 52.22 µs）。

**如实记录。** 细粒度路径**不是**常数时间：1,003 节点下仍比 103 节点慢约 4 倍，因为被标脏的祖先在重排时仍要访问它们（命中缓存的）子节点，宽而浅的树（本基准的 200 行）受影响最明显。
这些数字是单机 `MemoryHost` 微基准，不含宿主应用补丁的时间，也没有在 macOS / Windows 真机上复跑。`Show`/`for_each` 引起的结构变化仍同步被修改的子树（只发新增/删除的节点，`for_each` 重排会重新挂载行但保留它们的作用域，因为协议没有“移动节点”）。

**第 3 阶段（TSX → MoonBit DSL 编译器）的交接点。** 编译器只需要生成 `App::view`（静态元素骨架，每个元素一个稳定 ID）加 `App::setup`（`bind_*`、`show`、`for_each`、`create_resource` 调用）；
动态子树用 `bind_children` / `show` / `for_each`，它们要求区域根元素有稳定 ID，且区域内不能复用已挂载的 ID（违规会被拒绝并通过 `reactive_errors` 报告）。

**第 3 阶段已兑现这个交接点（`tsx/`、`cmd/luna-tsx`，参考 [`tsx-dsl.md`](tsx-dsl.md)）。** `luna-tsx` 把 `.luna.tsx` 编译成 `.gen.mbt`：静态元素进入 `App::view`，每个元素一个稳定整数 ID；
响应式文本/样式/启用/勾选/光标进入 `App::setup` 里的 `bind_*`；`<Show>` 成为 `Runtime::show`，`<For key>` 成为按 key 的 `Runtime::for_each`，行内元素用 `Runtime::new_id()`（`first_dynamic_id` 起）分配，因此与静态 ID 不相交；
组件在编译期内联，每个使用点有各自的 ID 与绑定。`style={{...}}` 降级为 Taffy `Style` 字面量（静态）或 `bind_style`（响应式）。生成的 `view` 不读信号，所以 `examples/tsx_todo` 的所有更新都走增量路径
（`app_wbtest.mbt` 断言 `view_evals == 1`、`full_commits == 0`）。编译器没有给 `core` 增加任何 API，`desktop/*` 也没有任何改动。

### 5.4 基础视觉样式与主题令牌（0.4 第 1 阶段，协议 v5）

`Style` 增加 `visual : VisualStyle`（`core/visual.mbt`）：`color`、`background_color`、`font_size`/`font_weight`/`font_family`、`text_align`
（`TextAlignment`）、`border_color`、`border_radius`、`opacity`（夹到 0..1）。设计要点：

- **布局与外观分离**。`Style::layout_eq` 只比较 Taffy 关心的字段；`diff_node`/`commit_bindings` 看到视觉部分变化时只发 `SetVisualStyle`，
  `set_node_style` 不会让 Taffy 节点失效（`SessionStats.layouts`、`measure_calls` 与摆放次数不动）。**文本度量属性**（字号/字重/字体族）是例外：
  `LeafMeta`/`LayoutNodeEntry` 记录 `FontSpec`，变化会 `mark_dirty`，测量走 `Host::measure_styled`，`Placer` 的测量缓存键包含字体。
- **边框不重复计算**。边框宽度仍是布局的 `Style::border`（Taffy 已预留空间）；`border_color` 只描述怎么画，宿主在 `SetVisualStyle` 里拿到布局宽度
  （四边取最大值）。有颜色无宽度不画，有宽度无颜色只是留白。
- **没有继承，没有选择器**。每个元素自己设置需要的值；颜色只作用于该元素自己的文本。
- **增量路径**：`Runtime::bind_visual_style`（只绑视觉部分）与 `bind_style`（整个 `Style`，其视觉部分同样生效）走 `NodeOverride`/`commit_bindings`，
  所以 `view_evals == 1`、`full_commits == 0`。`ThemePalette`（`surface`/`card`/`text`/`muted`/`border`/`accent`/`on_accent`/`danger`/`on_danger`/`input`）
  由 `Theme` 派生，`Runtime::palette()`/`is_dark()` 在绑定里读取会订阅系统主题；`ThemeChanged` 事件不再请求整树提交，只重新运行这些绑定，
  所以浅色/深色切换在 `MemoryHost` 上只产生 `set-visual` 补丁（`examples/tsx_todo/app_wbtest.mbt` 断言 `layouts` 与 `measure_calls` 不变）。
- **后端**：GTK 每个控件一个带作用域类名（`luna-s<id>`）的 `GtkCssProvider`，容器用内层装饰盒；AppKit 用层背板视图、`NSFont`、属性化标题；
  Win32 管理 `HFONT`/`HBRUSH`，`WM_CTLCOLOR*` + 按钮自绘 + 宿主窗口绘制容器背景/边框/圆角。限制与不透明度的近似见 [`platform-hosts.md`](platform-hosts.md)。
- **TSX**：`style={{ color, backgroundColor, fontSize, fontWeight, fontFamily, textAlign, borderColor, borderRadius, opacity }}` 静态进入 `view`，
  响应式的只有视觉部分时降级为 `bind_visual_style`（不重建布局样式），否则 `bind_style`（见 [`tsx-dsl.md`](tsx-dsl.md)）。

### 5.5 控件、右键菜单、快捷键与 `Move`（0.4 第 2 阶段，协议 v6）

- **`Element.ext`**：图片/选项/进度/滑块/右键菜单这些控件专属状态放在一个共享默认值的 `Ext` 里（经典元素零开销，`physical_equal` 快路径照旧）；
  补丁是小而专用的（`SetImage`/`SetOptions`/`SetSelected`/`SetProgress`/`SetRange`/`SetValue`/`SetContextMenu`），响应式绑定也各管一项（`bind_image`/`bind_options`/…），
  走增量路径：`view_evals == 1`、`full_commits == 0`。用户的选择/拖动被运行器记入影子树（同 `TextChanged`），所以不会产生回声补丁。
- **图片固有尺寸在核心里**：`image_dimensions` 读 PNG/JPEG 头（纯 MoonBit，native 与 JS 一样），布局把它当叶子的自然尺寸并设置 `aspect_ratio`；解码在原生宿主里，核心不依赖任何解码器，`tests/layering.sh` 保持。
- **`Move`**：keyed `<For>` 与整树 diff 共用 `diff_children`：先 `Remove` 消失的，保序最长子序列不动，其余按“紧跟前一个兄弟”发 `Move`，新节点直接 `Create` 在最终下标。
  所以重排是 O(n log n) 的比较加最少的 `Move`，原生控件（焦点、输入文字、滚动位置）保留；以前是“全部移除再重建其后兄弟”。`Create`/`Move` 在三个后端都只是兄弟顺序的记账（布局是绝对定位）。
- **快捷键在核心里匹配**：宿主早就把“修饰键 + 按键”报告为 `KeyPressed`（在控件处理之前），运行器只需对当前激活窗口的 `Window.shortcuts` 匹配一次，三个平台行为一致，也没有各平台原生加速表的差异。
- **滑块**在垫片里只有整数位置，值与位置的互换在 `desktop/common`（`slider_position`/`slider_value_at` 在核心里，`NativeHost` 记住每个滑块的范围），这样 C 垫片更小，三个后端不会各自舍入。

### 5.6 键盘焦点、覆盖层与窗口管理（0.6.0 Wave 1A，协议 v10）

设计取舍：**把复杂度放在核心，宿主只多几个命令。** 覆盖层（Modal / Tooltip / Popover）不是宿主概念：`overlay_layer(id)` 是窗口根节点末尾一个常驻的空容器，
`bind_modal` / `bind_popover` / `bind_tooltip` 用一个条件 `Memo` 只挂载/卸载这一层的子树（内容在独立的所有者作用域里构建，关闭即释放），
因此打开覆盖层是增量补丁（`full_commits == 0`），页面其余部分不被重新求值；三个后端靠“扁平绝对布局 + 创建顺序即 z 序”自然得到叠放。
焦点遍历与按键路由同样在核心：宿主只报告 `KeyPressed`（含 v10 的导航键）与 `FocusChanged`，运行器据此合成 `Focused` / `Blurred` / `KeyDown`，
把按键交给持有焦点的节点的作用域绑定（最内层命中者消耗它），再到窗口作用域绑定，`Escape` 关闭最上层覆盖层，Modal 打开时 Tab 在面板内循环、窗口快捷键暂停。
多窗口的位置、尺寸限制、居中与置顶是 `Window::options` 的声明式字段，由 diff 变成命令；几何由运行器合成 `WindowGeometry`，`WindowBounds` 负责（反）序列化与夹取，核心不碰文件系统。
代价与限制：Win32 的容器是画在原生子窗口之下的装饰，覆盖层只能**阻断输入**而不能视觉遮盖原生控件；原生按钮不报告悬停，tooltip 目标须是容器/label/image（见 [`platform-hosts.md`](platform-hosts.md)）。

### 5.7 变高虚拟列表、Markdown、Table 与 Tree（0.6.0 Wave 2A，纯核心，无协议变化）

这四个控件完全建立在已有的原语上（`Scroll`、`on_scroll` / `on_frame`、`scroll_to`、`for_each_core`、`interact_drag`、`observe_node`），不增加协议消息，也不增加任何平台代码——所以三个宿主不用改。

- **变高 `VirtualList`**（`core/virtual_heights.mbt`、`core/virtual_list_var.mbt`）：每行整数像素高度存进 Fenwick 树（`HeightIndex`），“偏移 → 行号”（二分下降）、“行号 → 偏移”和单行高度更新都是 `O(log N)`；挂载窗口由滚动偏移 + 视口 + `overscan` 算出，上下用内边距补齐，所以总可滚动高度 = 前缀和。
  行高度来源按优先级：`item_heights` 数组 → 按键的覆盖（`set_row_height_of`，重排不丢）→ `estimate_height(index)` → `default_height`；`measure` 打开时行挂载后读回真实高度并回写索引（只改被影响行的内边距，不重算整个列表）。
  `scroll_to_index` 按对齐（起点/居中/末尾/最近）算目标偏移后走 `scroll_to`，并向 `ReactiveState.list_scrollers` 注册，所以 `Runtime::scroll_to_index(id, …)` 对定高与变高列表都有效。`stick_to_bottom` 记录“正在跟随”，用户滚离末尾（容差 24px）即停止，并用一个回声引用吞掉宿主对程序化滚动的迟到 `Scrolled`，避免误判成用户滚动。
- **Markdown**（`core/markdown.mbt` 解析、`core/markdown_view.mbt` 渲染）：解析器是纯函数 `parse_markdown(text, options) -> Array[MdBlock]`（块级：标题、围栏、引用、嵌套列表、表格、段落；行内：强调、代码、链接、自动闭合的流式标记，带 fuel 上限防止病态嵌套的指数回溯）；`MdBlock` 派生 `Eq`/`Hash`，渲染按 `(序号, 明暗, 块)` 键控，流式追加时只重建变化的块。
- **Table**（`core/table.mbt`）：表头 + 一个定高虚拟列表；排序是对行键的稳定归并排序（可受控），列宽拖动用 `interact_drag`，选择与键盘在根节点（可聚焦）上处理。
- **Tree**（`core/tree.mbt`）：把展开的节点压平成 `(id, depth)` 的虚拟列表，展开集合按节点 `id` 记忆。
- TSX 面见 [`tsx-dsl.md`](tsx-dsl.md#14-变高-virtuallistmarkdowntabletree协议-v10-绑定与窗口选项060-wave-2a)；`Modal` / `Popover` / `tooltip` 的覆盖层是 Wave 1A 的 `overlay_layer`，由编译器提升到窗口根容器的末尾。

## 6. 已知缺口与未决问题

- 细粒度路径的开销仍随树的宽度增长（第 5.3 节“如实记录”）；`for_each` 重排与在中间插入现在是 `Move`/就地 `Create`（协议 v6），换父节点仍是移除后重建；绑定的行/分支内不能嵌套复用已挂载的 ID。
- 没有独立的引擎线程；CPU 密集的处理器会阻塞 UI（异步 I/O 不会，见第 5.2 节）。
- 布局由纯 MoonBit `taffy/` 提供完整 CSS Block、Flexbox（含多行换行）与 CSS Grid（含绝对/固定定位、百分比、margin/border/padding/aspect-ratio，6,604/6,604 非 float 上游 Gentest 夹具通过）；尚不支持 CSS `float` 与行内富文本流（基础字体/字号/颜色见第 5.4 节，但没有逐段富文本与样式继承）；
  文本测量仍发生在 UI 线程，用平台文本引擎而不是 CoreText/DirectWrite 排版。
- DPI：布局在逻辑像素；Win32 已是 per-monitor DPI v2，GTK/AppKit 报告系统缩放。
  macOS 真机 2x Retina 屏（`scale 200`）已验证；Linux（`GDK_SCALE=2`）与 Windows（`LUNA_FORCE_SCALE=150`）已走通缩放路径；
  但 Linux/Windows 真实高 DPI 显示器、分数缩放与跨显示器拖动（`WM_DPICHANGED` / `windowDidChangeBackingProperties:`）**未验证**。
- 输入法组字：GTK 用内置组合表（dead key）在 CI 中验证；AppKit 的 marked text 路径已实现但**未验证**；Win32 不报告组字。
  真实输入法（ibus/fcitx、拼音、微软拼音）、物理键盘均**未验证**。
- 滚动条在 Win32 上会盖住内容右侧约 17 像素（核心不知道滚动条宽度）。
- 桌面集成（协议 v4）已实现剪贴板、多窗口、菜单栏、对话框（打开/保存/消息）、光标、窗口标题/RGBA 图标、浅色/深色主题与可拦截的关闭/生命周期事件；但实时系统主题切换在 macOS/Windows CI 上未触发，文件对话框在 macOS/Windows CI 上未做交互式驱动，光标与 Dock 图标外观未做视觉截图比对（详见 `docs/platform-hosts.md` 与 `README.md`）。
- TSX 编译器的限制（见 [`tsx-dsl.md`](tsx-dsl.md#8-如实记录的限制)）：JSX 不能出现在表达式里、`<Show>`/`<For>` 体必须是单个元素、窗口标题静态、没有 source map（MoonBit 类型错误指向 `.gen.mbt`）。
- 视觉样式（协议 v5，见第 5.4 节）只有基础属性：没有渐变/阴影/逐边边框/逐角圆角/文本装饰/逐段富文本，也没有样式继承；不同平台的原生控件外观不同（GTK 自绘由 CSS 完成，AppKit 与 Win32 的原生按钮在有背景色时会换成无边框/自绘外观）。
  Win32 的不透明度是近似（只淡化 Luna 自己绘制的颜色，不淡化原生控件外观或子节点）。主题切换在 Linux（`GTK_THEME` 与 `GtkSettings` 白盒测试）与由脚本驱动的 macOS（System Events 切换外观）/Windows（注册表 + `WM_SETTINGCHANGE`）CI 上验证，真机未验证；
  macOS 与 Windows 的颜色/字体依赖读回日志（`LUNA_VISUAL_READBACK`）而非像素截图。
- 没有无障碍 API，没有系统托盘/通知，没有打包。
- 未决：是否把宿主协议序列化成跨语言格式？目前仍保持进程内 MoonBit trait。

## 7. 文档索引（改动前应先读）

| 文档 | 改动这些之前阅读 |
| --- | --- |
| [`host-protocol.md`](host-protocol.md) | `core.Host`、`Patch`、`Event`、`Frame`、任何 `desktop/*` 后端或其 C 垫片 |
| [`platform-hosts.md`](platform-hosts.md) | 某个平台后端的实现细节、已知限制、验证记录 |
| [`tsx-dsl.md`](tsx-dsl.md) | `tsx/` 编译器、`cmd/luna-tsx`、`.luna.tsx` 语法与样式降级、生成物与 `core` 契约的对应 |
| [`testing.md`](testing.md) | 测试、CI、端到端脚本、`MemoryHost`/`TracingHost` |
| 本文 | 包的依赖方向、响应式/diff/布局策略、取舍 |
| [`../CHANGELOG.md`](../CHANGELOG.md) | 版本间的破坏性变化 |
