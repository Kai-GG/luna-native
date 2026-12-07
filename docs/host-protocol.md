# 宿主协议 v2（Host protocol v2）

> English summary: the contract between the shared MoonBit core and a native
> desktop backend. Version `core.protocol_version = 2` (v2 adds layout
> styles, text measurement, display scale, incremental placement and the
> `scroll` kind; see CHANGELOG). A backend implements
> the `core.Host` trait; below it, the three backends share one C shim ABI
> (`luna_<os>_*`). The reference implementation of the contract is
> `core.MemoryHost`.

本文是共享核心 `core` 与平台后端之间唯一的接口。后端目录 `desktop/gtk`、
`desktop/macos`、`desktop/windows` 只通过本协议与核心交互，互相不引用。

## 版本与兼容性

- 常量 `core.protocol_version`（当前 **2**；v1→v2 的迁移见 CHANGELOG）。`Host::protocol_version` 有默认实现，
  返回当前版本；只有为别的版本构建的宿主才需要覆盖它。`core.run` 在挂载前检查，
  不一致返回 `Err(ProtocolMismatch(v))` 并关闭宿主。
- 兼容规则（0.x 阶段的约定）：
  - 不改变既有指令/事件语义、仅新增带默认实现的 trait 方法或新增事件种类，
    不递增版本号，记入 `CHANGELOG.md`；
  - 改变既有语义、删除或重命名指令/事件、改变 C 垫片 ABI，递增版本号。
- 这是进程内的 MoonBit 值协议，**不是**稳定的 C ABI，也不是序列化格式。

## 元素与 ID

`Element { id, kind, text, children, style }`（构造函数 `column/row/scroll/label/button/input`）。

| kind | 角色 | 可有子节点 | `text` 含义 |
| --- | --- | --- | --- |
| `column` / `row` | 纵向/横向容器 | 是 | 无 |
| `scroll` | 可纵向滚动的容器（子项保持内容尺寸，由宿主提供滚动；宿主实现见路线图，当前后端尚未实现，会拒绝该 kind） | 是 | 无 |
| `label` | 静态文本 | 否 | 显示内容 |
| `button` | 按钮 | 否 | 按钮标题 |
| `input` | 单行输入 | 否 | 当前内容 |

- `id` 由应用选择，为正整数，整棵树内唯一；`0` 保留给窗口（根的父节点）。
- 文本为 UTF-8/UTF-16 的 Unicode 文本，不得含 NUL（`\u{0}`）。
- `style`：只给 `core.layout` 用，宿主看不到（宿主只收到帧）。见下节“视口、缩放、文本测量与布局”。
- `core.validate` 检查以上不变量；`core.run` 每次提交前都会调用，
  失败返回 `Err(InvalidTree(..))`，不会把非法树交给宿主。

## 补丁批（Patch）

宿主通过 `Host::apply(Array[Patch]) -> Bool` 顺序执行一批指令，遇首个失败返回 `false`。

| 指令 | 语义 |
| --- | --- |
| `Create(id, parent, index, kind, text)` | 挂载节点。父节点必须已存在且是容器（`parent = 0` 表示窗口，窗口只有一个根）；先父后子；`index` 为在父节点子列表中的位置；`id` 不得已存在。 |
| `SetText(id, text)` | 修改 `label`/`button`/`input` 的文本。对 `input` 调用**不产生**事件。容器不可用。 |
| `Remove(id)` | 递归卸载子树，并丢弃该子树尚未交付的事件；ID 之后可复用。 |

- 批次**不是事务**：失败后宿主状态未定义，运行器关闭宿主并返回 `BatchRejected`。
- `core.update` 产生的批次先放全部 `Remove`，再放 `Create`/`SetText`，
  所以一个 ID 换父节点时不会出现重复挂载。协议 v1 没有“移动”指令；
  同级顺序变化被编码为“移除后按新顺序重建”。
- 只传变化：未改变的节点不产生指令。

## 事件（Event）

`Host::next_event() -> Event` 阻塞直到有事件：

| 事件 | 含义 |
| --- | --- |
| `Closed` | 窗口关闭；运行器结束。 |
| `Resized` | 视口变化，可被合并；运行器重新布局。 |
| `Pressed(id)` | 按钮被激活。 |
| `TextChanged(id, text)` | 用户编辑后输入框**全文快照**，按编辑顺序交付。程序性 `SetText` 不会产生它。 |

受控输入：运行器在把 `TextChanged` 交给应用之前，先把影子树里该输入的文本记为
`text`（宿主已显示），所以应用把同一文本写回信号不会向宿主回写 `SetText`
（避免对原生输入控件的多余写入，例如重设同样文本可能重置光标或选区——该副作用未逐平台验证）；若应用改成了别的文本，则正常发送 `SetText`。

## 视口、缩放、文本测量与布局

- `viewport() -> (w, h)`：内容区**逻辑**像素。布局始终在逻辑像素中进行。
- `scale_percent() -> Int32`：窗口当前的显示缩放百分比（100、125、150、200…，默认 100）。
  GTK 与 AppKit 的工具包自己按比例绘制，宿主只需报告；Win32 不会，宿主自己把逻辑像素乘以该值。
  缩放变化通过 `Resized` 通知；运行器此时丢弃测量缓存并**重新发送全部帧**。
- `measure(kind, text, max_width) -> (w, h)`：返回某类控件在至多 `max_width` 逻辑像素宽
  （0 = 不限）下对 `text` 的偏好尺寸，用平台自己的文本引擎（GTK 用 GTK/Pango，AppKit 用单元格度量，
  Win32 用 GDI `DrawText`；不是 DirectWrite）。只有 `label` 会换行；`input` 的文本不影响尺寸
  （核心总是传空文本）。默认实现是确定性的 `estimate_metrics`（`MemoryHost` 使用它）。
  运行器按 (kind, text, 宽度) 缓存，能放进一行的文本在更宽的宽度下复用无约束的测量结果。
- 布局由 `core.layout_with` 完成，是单行 flexbox 的子集（`Style`，零表示“未设置”）：
  容器沿主轴排列子项；子项主轴尺寸取 `width`/`height`，否则取内容尺寸（文本测量，或子项的总和/最大值），
  剩余空间按 `grow` 分配，不足时按 `shrink × 尺寸` 缩减，受 `min_*`/`max_*` 约束（越界的子项被冻结后其余重新分配），
  余数像素给靠前者。`align`（`Stretch` 默认/`Start`/`Center`/`End`，子项可用 `align_self` 覆盖）决定交叉轴，
  `justify`（`JustifyStart`/`JustifyCenter`/`JustifyEnd`/`SpaceBetween`）决定没有 `grow` 时的主轴位置，
  `padding` 与 `gap` 为内边距与子项间隔。叶子（按钮、列中的标签与输入）和 `row` 中的按钮不会缩到小于自身尺寸；
  容器、`scroll` 与 `row` 中的标签/输入可以缩到 0（标签随之换行）。没有换行容器、网格、绝对定位。
- `scroll`：像列一样排列但子项不缩小；它的帧带有 `content_width`/`content_height`，其后代的坐标相对该容器的内容原点。
- `place(Array[Frame]) -> Bool`：摆放**发生变化**的帧（挂载与缩放变化时为全部）。宿主不做自己的布局；
  Win32 把两条边分别换算成物理像素，使相邻帧在非整数缩放下仍然相接。
- 运行器在挂载、视口/缩放变化以及每个非空批次之后重新布局，只把与上次不同的帧交给 `place`。

## 线程与生命周期

- 所有 `Host` 方法只在 UI 线程上被串行调用；应用事件处理器也跑在这个线程上。
  耗时处理会阻塞界面（核心没有独立引擎线程，见 `docs/architecture.md`）。
- 每个进程目前只能打开一个宿主/窗口（后端用进程级全局状态）。
- `close()` 释放原生资源，可重复调用。`core.run` 在任何返回路径上都会先关闭宿主。

## 原生垫片 ABI（三个后端共用）

每个后端的 C 文件导出同名同签名的一组函数，仅前缀不同（`luna_gtk_*`、
`luna_macos_*`、`luna_windows_*`）。MoonBit 侧的 `*.mbt` 把它们适配为 `Host`。

| 函数 | 说明 |
| --- | --- |
| `open() -> 0 或 -1` | 打开唯一窗口；缺少运行库/显示/不在对应系统上返回 -1。 |
| `create(id, parent, index, kind, utf8, len)` | kind 编码：1 column，2 label，3 button，4 row，5 input。失败 -1。 |
| `text(id, utf8, len)` / `remove(id)` | 对应 `SetText` / `Remove`。失败 -1。 |
| `next() -> int` | 阻塞取事件：0 关闭，-1 缩放，>0 为元素 ID。 |
| `event_kind()` / `event_text_len()` / `event_text_byte(i)` | 配合 `next()` 读取上一事件：kind 1 按钮，2 文本（其后读取文本字节）。 |
| `width()` / `height()` / `frame(id,x,y,w,h)` | 视口（逻辑像素）与摆放（逻辑像素；Win32 在内部换算）。 |
| `scale()` | 显示缩放百分比。 |
| `measure(kind,utf8,len,max_width)` / `measure_height()` | 偏好宽度（逻辑像素，失败 -1）；随后读取高度。 |
| `close()` | 释放。 |

C 垫片负责：UTF-8 ↔ 平台字符串、事件排队、本地控件的创建与销毁、绝对定位。
它不含任何应用或布局逻辑。

## 参考宿主与测试用宿主

- `core.MemoryHost`：无界面的参考实现，强制与原生宿主相同的规则，记录每个批次和摆放，
  支持脚本化事件（`push_event`、`push_resize`、`push_scale`、`type_text`）。同一份应用在任何机器、
  包括 JavaScript 目标上都可以用它测试。
- `core.TracingHost[H]`：包装任意宿主，把批次、帧、事件、视口、关闭按稳定格式打印成
  `luna: ...` 行（`launch` 在带 `--trace` 参数时启用）。端到端脚本用这些行断言核心与后端的交互。

## 自定义宿主迁移

破坏性变化见 `CHANGELOG.md`。0.3（协议 v2）：`Element.size` 变为 `style`，`Frame` 增加内容尺寸，
`place` 只收到变化的帧，宿主新增 `scale_percent`/`measure`（均有默认实现）。
0.2：`Element` 新增 `size`；`run_counter`/`Counter` 被 `App` + `run` 取代；`next_event` 返回 `Event`。
