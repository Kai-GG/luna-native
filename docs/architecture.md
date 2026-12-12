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
 cmd/counter*            每个平台一个几行的启动器：打开宿主 → launch(host)
     │        │
     │        └──────────► desktop/gtk | desktop/macos | desktop/windows
     ▼                         （C 垫片 + MoonBit 适配器，实现 core.Host）
 examples/counter                          │
     │  （应用：只依赖 core）                │
     └──────────────► core ◄───────────────┘
                       元素树 · 信号/运行时 · 补丁与 diff · 布局 · 事件 · Host trait
                       · 运行循环 · MemoryHost · TracingHost
```

规则（`sh tests/layering.sh` 在 CI 中强制，相当于 NSGo 的 layering test）：

- `core` 不 import 任何 Luna 包，也不依赖任何平台或原生库，因此可以在 native 与 JS 目标上
  做无界面测试。
- `examples/*`（应用）只 import `core`。同一份应用代码在三个桌面上运行。
- `desktop/<os>` 只 import `core`，互相不 import。每个后端自成目录：
  `xxx.c`（薄的原生垫片，导出统一的 `luna_<os>_*` ABI）、`xxx.mbt`（把垫片适配为 `core.Host`）。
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
| 强制分层 | NSGo 用 `layering_test.go` 在每个目标上检查包只向下 import | `tests/layering.sh` 读取 `moon.pkg` 检查依赖方向（`core ← desktop/common ← desktop/<os>`），进 CI | 架构规则写成可执行检查，不靠自觉 |
| 版本化的原生接口 | `nativeext` 的 `nsgo_nativeext_entry_v1` 与清单校验 | `core.protocol_version`、带默认实现的 `Host::protocol_version`、统一的 C 垫片 ABI v1 | 宿主接口稳定化：允许后端独立演进，并能在运行时拒绝不匹配的宿主 |
| 测试分层 | 核心/引擎无界面测试；`nsgotest`/`nsh-testing` 在各后端用原生输入跑应用，并有 agent 驱动运行中的应用 | `MemoryHost` 单元测试；`TracingHost` 的稳定 `luna:` 轨迹；各平台端到端脚本用原生输入驱动真实应用并断言轨迹 | 同一份应用既在无界面环境里测逻辑，又在真实后端里测集成 |
| 文档即设计契约 | NSGo 有 “Subjects / Read before changing” 表，把每份文档对应到要改的代码 | 见本文第 7 节 | 让修改者知道改什么前该读什么 |
| 把未决问题写下来 | NSGo 的 *Open questions* 要求先确认再决定 | 本文第 6 节“已知缺口与未决问题” | 不假装完成 |

## 4. 没有借鉴什么（以及为什么）

| 没有借鉴 | 他们的做法 | 我们的取舍与理由 |
| --- | --- | --- |
| 细粒度响应式图 | Solid 风格：组件只运行一次，绑定追踪依赖，只重跑绑定 | 我们的视图是对信号的纯函数，每次提交整体求值再 diff。**已做基准测量（见第 5.1 节）**：1,003 个原生控件的整树提交仅需 **0.585 ms**（60 Hz 帧预算的 3.5%），且其中一半以上是 `relayout` 而非视图求值；引入细粒度响应式图的复杂度不被收益证明，因此**明确暂不引入**。 |
| 独立引擎线程 / 邮箱 | 应用逻辑在引擎线程，主线程“从不等待 JS”，动画和滚动不被忙碌的逻辑冻结 | 本仓库是单线程运行循环：处理器就在 UI 线程上执行。MoonBit native 的线程方案超出当前范围；代价是耗时处理器会卡界面，已在协议文档中写明。 |
| Taffy 的 flexbox/grid | 布局逐步移植 Taffy，并对其夹具测试 | 核心里有自己的**单行 flexbox 子集**（`grow`/`shrink`/`min`/`max`、对齐、`justify`、内边距、`gap`、`scroll` 容器），有单元测试，但**没有**移植 Taffy、没有 grid、没有换行容器，也没有对 Taffy 夹具做校验。 |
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
7. **每个非空批次后重新布局，但只发送变化的帧。** 文本变化可能改变测量尺寸；运行器对比上一次的帧，
   只把不同的交给宿主（对应 NSH 的“只有变化才传输”）。显示缩放变化时丢弃测量缓存并重发全部帧。
8. **只做桌面。** 因此可以直接用原生控件而不自绘。
9. **焦点遍历在核心里。** 宿主吞掉 Tab 并上报 `KeyPressed`，运行器按树顺序发出 `Focus` 补丁（跳过禁用控件），
   三个平台顺序一致，不依赖各自的原生 Tab 链；Runtime 的 `focus/select/scroll_to` 命令与视图补丁合并成同一批。
10. **增长的 `scroll` 容器像 CSS `flex: 1` 一样基准为 0。** 否则它的内容高度会把兄弟节点挤小。

### 5.1 视图更新开销测量与决定（为何暂不引入细粒度响应式）

在考虑是否用细粒度依赖追踪取代纯函数 `view() -> Element` 之前，我们在 `core/bench_wbtest.mbt` 中对不同规模的树测量了单叶子更新（仅修改顶部计数标签文本）的完整提交路径（`view` + `validate` + `update` + 带热缓存的 `Placer::relayout`）。

测试环境：Linux x86-64，Intel Core i5-13500H，MoonBit `0.1.20261126`，命令 `moon bench core --target native --release`（以及 `--target js`）：

| 场景 | 节点数 | Native `--release`（mean ± σ） | JS 目标（mean ± σ） | 占 16.67 ms（60 Hz）帧预算 |
| --- | ---: | ---: | ---: | ---: |
| 示例应用完整提交 | 13 | **5.86 µs** ± 39.7 ns | 7.83 µs ± 164 ns | 0.035% |
| 20 行表单完整提交 | 103 | **49.34 µs** ± 295 ns | 59.83 µs ± 928 ns | 0.30% |
| 100 行表单完整提交 | 503 | **274.71 µs** ± 1.24 µs | 323.00 µs ± 9.29 µs | 1.65% |
| 200 行表单完整提交 | 1,003 | **585.00 µs** ± 4.63 µs | 696.47 µs ± 10.95 µs | 3.51% |

（在真机 macOS 15.7.1 arm64 / MoonBit `0.1.20261207` 上同批基准测得：13 节点 **6.39 µs**、103 节点 **53.46 µs**、503 节点 **285.70 µs**、1,003 节点 **596.74 µs**，结论完全一致。）

503 节点各阶段拆分（Native `--release`）：

| 阶段 | 耗时（mean ± σ） | 占四阶段之和比例 |
| --- | ---: | ---: |
| `view`（整树构造） | 26.76 µs ± 152 ns | 11.6% |
| `validate`（树校验） | 15.43 µs ± 77 ns | 6.7% |
| `update`（按 ID 差异） | 64.42 µs ± 393 ns | 28.0% |
| `relayout`（热缓存重排与帧差异） | 123.17 µs ± 1.20 µs | 53.6% |

**结论：当前不引入细粒度响应式图。**

1. **总量远低于预算**：即便挂载 1,003 个真实原生控件（已接近不虚拟化时 OS 原生控件树的实用上限），整树提交仍只需 **0.585 ms**（60 Hz 预算的 3.5%，120 Hz 的 7%）。
2. **细粒度响应式省下的不是主要瓶颈**：细粒度绑定最多只能省去 `view + validate + update`（503 节点下合计约 **107 µs**，占 60 Hz 帧预算 0.64%），比单次 `relayout`（123 µs）还小；而在真实桌面上，原生文本测量与系统控件重绘通常远高于此。
3. **工程代价不划算**：引入细粒度图需要依赖订阅表、卸载清理、闭包生命周期管理，并会破坏“视图是纯函数、可直接用 `MemoryHost` 做确定性快照测试”的简单模型。
4. **重新评估门槛**：仅当真实应用测得核心提交超过约 **2 ms**（例如数千节点或昂贵派生计算）时再重新考虑；且届时优先优化占比最大的增量 `relayout`（53.6%）与 `diff_node` 的哈希表分配（28.0%），而不是直接引入细粒度依赖图。

## 6. 已知缺口与未决问题

- 没有细粒度依赖追踪；已测量整树提交开销并决定暂不引入（见第 5.1 节）。
- 没有独立的引擎线程；长处理器会阻塞 UI。
- 布局是单行 flexbox 子集，没有换行容器、grid、绝对定位、文本样式（字体、字号、颜色）；
  文本测量发生在 UI 线程，用平台文本引擎而不是 CoreText/DirectWrite 排版。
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
