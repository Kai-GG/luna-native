// End-to-end app for Wave 2A on GTK (tests/gtk-wave2.sh): a clickable card, a
// resizable SplitPane, Tabs and a VirtualList of 1,500 rows, compiled from TSX.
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

export default function Wave2() {
  const [rows, setRows] = createSignal<Row[]>(mbt`make_rows(1500)`);
  const [clicks, setClicks] = createSignal(0);
  const [ratio, setRatio] = createSignal(0.5);
  const [tab, setTab] = createSignal("one");

  return (
    <Window title="Luna Wave2" width={640} height={520}>
      <Column id="root" style={{ padding: 8, gap: 6 }}>
        <Row
          id="card"
          style={{ padding: 6, height: 28 }}
          onClick={() => setClicks(clicks() + 1)}
          hoverStyle={{ backgroundColor: "#dde8ff" }}
          pressedStyle={{ backgroundColor: "#aabbee" }}
        >
          <Text id="card_label">clicks {clicks()} ratio {ratio()}</Text>
        </Row>
        <SplitPane id="split" ratio={ratio()} onResize={r => setRatio(r)} minFirst={80} minSecond={80} style={{ height: 70 }}>
          <Column style={{ flexGrow: 1 }}><Text>left pane</Text></Column>
          <Column style={{ flexGrow: 1 }}><Text>right pane</Text></Column>
        </SplitPane>
        <Tabs id="tabs" active={tab()} onChange={k => setTab(k)} style={{ height: 60 }}>
          <Tab id="one" label="One"><Text>one panel</Text></Tab>
          <Tab id="two" label="Two"><Text>two panel</Text></Tab>
        </Tabs>
        <Button id="jump" onClick={() => scrollTo(id_list, 0, 24 * 1200)}>Jump to row 1200</Button>
        <VirtualList id="list" each={rows()} key={r => r.id} itemHeight={24} style={{ flexGrow: 1 }}>
          {(r, i) => <Text style={{ height: 24 }}>{i()}: {r().name}</Text>}
        </VirtualList>
      </Column>
    </Window>
  );
}
