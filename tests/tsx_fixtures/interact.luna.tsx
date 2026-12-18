// Protocol v8 interaction syntax and the Wave 2A components (VirtualList,
// SplitPane, Tabs), compiled by luna-tsx and driven through MemoryHost in
// interact_wbtest.mbt.
mbt`
#derive(Eq)
pub struct Row {
  id : Int
  name : String
}

pub fn make_rows(n : Int) -> Array[Row] {
  let out : Array[Row] = []
  for i in 0..<n {
    out.push({ id: i, name: "row \{i}" })
  }
  out
}
`;

export default function Interact() {
  const [rows, setRows] = createSignal<Row[]>(mbt`make_rows(2000)`);
  const [clicks, setClicks] = createSignal(0);
  const [doubles, setDoubles] = createSignal(0);
  const [hot, setHot] = createSignal(false);
  const [tone, setTone] = createSignal(0);
  const [query, setQuery] = createSignal("");
  const [secret, setSecret] = createSignal(true);
  const [hint, setHint] = createSignal("search");
  const [submits, setSubmits] = createSignal(0);
  const [drops, setDrops] = createSignal(0);
  const [ratio, setRatio] = createSignal(0.4);
  const [tab, setTab] = createSignal("a");
  const [opened, setOpened] = createSignal(0);
  const [entered, setEntered] = createSignal(0);

  return (
    <Window title="Interact" width={640} height={560} onFileDrop={(paths) => setDrops(drops() + paths.length())}>
      <Column id="ix_root" style={{ padding: 8, gap: 6, flexGrow: 1 }}>
        <Row
          id="ix_card"
          style={{ padding: 6, height: 30 }}
          onClick={() => setClicks(clicks() + 1)}
          onDoubleClick={() => setDoubles(doubles() + 1)}
          onHover={hovered => setHot(hovered)}
          hoverStyle={{ backgroundColor: "#dde8ff" }}
          pressedStyle={{ backgroundColor: tone() == 0 ? "#aac" : "#caa" }}
        >
          <Text id="ix_card_label">clicks {clicks()} doubles {doubles()} hot {hot() ? "yes" : "no"}</Text>
        </Row>
        <Text id="ix_link" onClick={() => openExternal("https://example.com")} hoverStyle={{ color: "#06c" }}>Open</Text>
        <Text id="ix_pointer_pair" onPointerEnter={() => setEntered(entered() + 1)} onPointerLeave={() => setEntered(entered() + 10)}>pair</Text>
        <Text id="ix_state">submits {submits()} drops {drops()} opened {opened()} entered {entered()} q={query()}</Text>
        <Input id="ix_q" value={query()} placeholder={hint()} password={secret()} onInput={t => setQuery(t)} onSubmit={() => setSubmits(submits() + 1)} />
        <Input id="ix_plain" placeholder="Type here" password />
        <Button id="ix_reveal" onClick={() => { setSecret(false); setHint("visible"); setTone(1); }}>Reveal</Button>
        <SplitPane id="ix_split" direction="horizontal" ratio={ratio()} onResize={r => setRatio(r)} minFirst={120} minSecond={120} style={{ height: 80 }}>
          <Column id="ix_left"><Text>left</Text></Column>
          <Column id="ix_right"><Text>right</Text></Column>
        </SplitPane>
        <SplitPane id="ix_vsplit" direction="vertical" initialRatio={0.25} style={{ height: 80 }}>
          <Text>top</Text>
          <Text>bottom</Text>
        </SplitPane>
        <Tabs id="ix_tabs" active={tab()} onChange={k => setTab(k)} style={{ height: 60 }}>
          <Tab id="a" label="Alpha"><Text>alpha panel</Text></Tab>
          <Tab id="b" label="Beta"><Text>beta panel {clicks()}</Text></Tab>
        </Tabs>
        <Tabs id="ix_free">
          <Tab id="x" label="X"><Text>x panel</Text></Tab>
          <Tab id="y" label="Y"><Text>y panel</Text></Tab>
        </Tabs>
        <VirtualList id="ix_vlist" each={rows()} key={r => r.id} itemHeight={24} overscan={2} style={{ flexGrow: 1 }}>
          {(r, i) => <Text style={{ height: 24 }}>{i()}: {r().name}</Text>}
        </VirtualList>
      </Column>
    </Window>
  );
}
