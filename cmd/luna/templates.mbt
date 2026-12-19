///|
/// Project templates of `luna new`. They are plain text with `__NAME__`,
/// `__MODULE__` and `__LUNA_DEP__` placeholders; `scaffold_files` fills them in.

///|
let tpl_basic_app : String =
  #|// The entry: `luna dev` recompiles this file and everything it imports whenever
  #|// one of them changes.
  #|import { Card, GREETING, formatCount } from "./components.luna.tsx";
  #|
  #|export default function App() {
  #|  const [count, setCount] = createSignal(0);
  #|
  #|  return (
  #|    <Window title="__NAME__" width={420} height={260}>
  #|      <Column style={{ padding: 16, gap: 12 }}>
  #|        <Text>{GREETING}</Text>
  #|        <Card title="Counter">
  #|          <Text id="count_label">{formatCount(count())}</Text>
  #|          <Row style={{ gap: 8 }}>
  #|            <Button id="add" onClick={() => setCount(c => c + 1)}>Add</Button>
  #|            <Button id="reset" disabled={count() == 0} onClick={() => setCount(0)}>Reset</Button>
  #|          </Row>
  #|        </Card>
  #|      </Column>
  #|    </Window>
  #|  );
  #|}
  #|

///|
let tpl_basic_components : String =
  #|// Shared pieces of the app: a component, a helper function and a constant.
  #|// Anything not marked `export` stays private to this file, so another file may
  #|// use the same names (luna-tsx gives every file its own symbol table).
  #|export const GREETING = "Hello from Luna Native";
  #|
  #|function plural(n: number): string {
  #|  return n == 1 ? "" : "s";
  #|}
  #|
  #|export function formatCount(n: number): string {
  #|  return `Clicked ${n} time${plural(n)}`;
  #|}
  #|
  #|export function Card({ title, children }: { title: string; children: any }) {
  #|  return (
  #|    <Column style={{ padding: 12, gap: 8, borderWidth: 1, borderRadius: 8 }}>
  #|      <Text style={{ fontWeight: 600 }}>{title}</Text>
  #|      {children}
  #|    </Column>
  #|  );
  #|}
  #|

///|
let tpl_wb_app : String =
  #|// A small workbench: a SplitPane with a sidebar and a Tabs panel, a
  #|// VirtualList, a reactive context menu and helpers imported from other files.
  #|import { Stat, SizeStat, CountStat } from "./components.luna.tsx";
  #|import { formatBytes, EMPTY_LABEL } from "./format.luna.tsx";
  #|
  #|mbt`
  #|#derive(Eq)
  #|pub struct Item {
  #|  id : Int
  #|  name : String
  #|  size : Int
  #|}
  #|
  #|pub fn demo_items() -> Array[Item] {
  #|  let out : Array[Item] = []
  #|  for i in 0..<500 {
  #|    out.push({ id: i, name: "item-\{i}", size: 1024 * (i + 1) })
  #|  }
  #|  out
  #|}
  #|`;
  #|
  #|export default function App() {
  #|  const [items] = createSignal<Item[]>(mbt`demo_items()`);
  #|  const [selected, setSelected] = createSignal(-1);
  #|  const [pinned, setPinned] = createSignal(false);
  #|  const [tab, setTab] = createSignal("details");
  #|  const [status, setStatus] = createSignal("Ready");
  #|  const current = createMemo(() => selected() < 0 ? EMPTY_LABEL : items()[selected()].name);
  #|  const currentSize = createMemo(() => selected() < 0 ? 0 : items()[selected()].size);
  #|
  #|  return (
  #|    <Window title="__NAME__" width={760} height={480}>
  #|      <Column style={{ padding: 8, gap: 8 }}>
  #|        <SplitPane initialRatio={0.4} minFirst={160} minSecond={240} style={{ flexGrow: 1 }}>
  #|          <Column style={{ gap: 4 }}>
  #|            <Text style={{ fontWeight: 600 }}>Items</Text>
  #|            <VirtualList each={items()} key={it => it.id} itemHeight={24} style={{ flexGrow: 1 }}>
  #|              {(it, index) => (
  #|                <Text style={{ height: 24 }} onClick={() => setSelected(index())}
  #|                      hoverStyle={{ backgroundColor: "#eef2ff" }}>
  #|                  {it().name}
  #|                  <ContextMenu>
  #|                    <MenuItem onSelect={() => setSelected(index())}>Select</MenuItem>
  #|                  </ContextMenu>
  #|                </Text>
  #|              )}
  #|            </VirtualList>
  #|          </Column>
  #|          <Tabs active={tab()} onChange={k => setTab(k)}>
  #|            <Tab id="details" label="Details">
  #|              <Column style={{ padding: 8, gap: 8 }}>
  #|                <Stat label="Selected" value={current()} />
  #|                <SizeStat label="Size" bytes={currentSize()} />
  #|                <CountStat count={items().length()} />
  #|                <Text>
  #|                  Right-click for actions
  #|                  <ContextMenu>
  #|                    <MenuItem onSelect={() => setPinned(p => !p)}>
  #|                      {pinned() ? "Unpin" : "Pin"} {current()}
  #|                    </MenuItem>
  #|                    <MenuItem disabled={selected() < 0} onSelect={() => setSelected(-1)}>
  #|                      Clear selection
  #|                    </MenuItem>
  #|                    {pinned() && (
  #|                      <>
  #|                        <MenuSeparator />
  #|                        <MenuItem onSelect={() => setStatus("Exported " + formatBytes(currentSize()))}>
  #|                          Export ({formatBytes(currentSize())})
  #|                        </MenuItem>
  #|                      </>
  #|                    )}
  #|                  </ContextMenu>
  #|                </Text>
  #|              </Column>
  #|            </Tab>
  #|            <Tab id="about" label="About">
  #|              <Column style={{ padding: 8 }}>
  #|                <Text>Edit app/*.luna.tsx and `luna dev` rebuilds and restarts this window.</Text>
  #|              </Column>
  #|            </Tab>
  #|          </Tabs>
  #|        </SplitPane>
  #|        <Text id="status">{status()}{pinned() ? " (pinned)" : ""}</Text>
  #|      </Column>
  #|    </Window>
  #|  );
  #|}
  #|

///|
let tpl_wb_components : String =
  #|import { formatBytes } from "./format.luna.tsx";
  #|
  #|const UNIT = "rows";
  #|
  #|export function Stat({ label, value }: { label: string; value: string }) {
  #|  return (
  #|    <Column style={{ gap: 2 }}>
  #|      <Text style={{ fontSize: 11, color: "#6b7280" }}>{label}</Text>
  #|      <Text style={{ fontWeight: 600 }}>{value}</Text>
  #|    </Column>
  #|  );
  #|}
  #|
  #|export function SizeStat({ label, bytes }: { label: string; bytes: number }) {
  #|  return <Stat label={label} value={formatBytes(bytes)} />;
  #|}
  #|
  #|export function CountStat({ count }: { count: number }) {
  #|  return <Stat label="Entries" value={`${count} ${UNIT}`} />;
  #|}
  #|

///|
let tpl_wb_format : String =
  #|// Plain helpers shared by the other files. `export` makes a function or
  #|// constant importable; the private `UNIT` below does not clash with the one in
  #|// components.luna.tsx (every file has its own symbol table).
  #|const UNIT = 1024;
  #|
  #|export const EMPTY_LABEL = "(nothing selected)";
  #|
  #|export function formatBytes(n: number): string {
  #|  if (n < UNIT) {
  #|    return `${n} B`;
  #|  }
  #|  if (n < UNIT * UNIT) {
  #|    return `${n / UNIT} KB`;
  #|  }
  #|  return `${n / (UNIT * UNIT)} MB`;
  #|}
  #|
