// v0.6.0 Wave 2A syntax: variable-height <VirtualList>, <Markdown>, <Table>,
// <Tree>, the protocol v10 props (focusable, focusStyle, onFocus, onBlur,
// onKeyDown, shortcuts, tooltip), <Modal>, <Popover> and the window options.
// Compiled by luna-tsx and driven through MemoryHost in wave2a_wbtest.mbt.
mbt`
#derive(Eq)
pub struct Msg {
  id : Int
  text : String
  lines : Int
}

pub fn make_msgs(n : Int) -> Array[Msg] {
  let out : Array[Msg] = []
  for i in 0..<n {
    out.push({ id: i, text: "message \{i}", lines: 1 + i % 3 })
  }
  out
}

#derive(Eq)
pub struct Person {
  id : Int
  name : String
  age : Int
  city : String
}

pub fn make_people(n : Int) -> Array[Person] {
  let out : Array[Person] = []
  let cities = ["Oslo", "Rome", "Lima", "Kyiv"]
  for i in 0..<n {
    out.push({ id: i, name: "person \{(i * 7) % n}", age: 20 + (i * 13) % 50, city: cities[i % 4] })
  }
  out
}

pub fn make_tree() -> Array[@core.TreeNode] {
  [
    @core.tree_node("src", "src", [
      @core.tree_leaf("src/main", "main.mbt"),
      @core.tree_node("src/ui", "ui", [@core.tree_leaf("src/ui/a", "a.mbt"), @core.tree_leaf("src/ui/b", "b.mbt")]),
    ]),
    @core.tree_leaf("readme", "README.md"),
  ]
}
`;

export default function Wave2a() {
  const [msgs, setMsgs] = createSignal<Msg[]>(mbt`make_msgs(3000)`);
  const [follow, setFollow] = createSignal(false);
  const [md, setMd] = createSignal("# Title\n\nHello **bold** and [link](https://example.com)\n\n```mbt\nfn main { }\n```");
  const [link, setLink] = createSignal("");
  const [copied, setCopied] = createSignal("");
  const [people, setPeople] = createSignal<Person[]>(mbt`make_people(500)`);
  const [sel, setSel] = createSignal<number | null>(null);
  const [activated, setActivated] = createSignal(-1);
  const [sortBy, setSortBy] = createSignal("");
  const [sortDir, setSortDir] = createSignal("");
  const [widths, setWidths] = createSignal("");
  const [treeSel, setTreeSel] = createSignal<string | null>(null);
  const [toggles, setToggles] = createSignal("");
  const [showModal, setShowModal] = createSignal(false);
  const [showPop, setShowPop] = createSignal(false);
  const [focus, setFocus] = createSignal("none");
  const [keys, setKeys] = createSignal("");
  const [bounds, setBounds] = createSignal("");
  const [closeAsks, setCloseAsks] = createSignal(0);
  const [allowClose, setAllowClose] = createSignal(false);

  return (
    <>
      <Window
        id="main"
        title="Wave 2A"
        width={800}
        height={700}
        minWidth={400}
        minHeight={300}
        center
        onCloseRequest={() => { setCloseAsks(closeAsks() + 1); return allowClose(); }}
        onGeometry={(b) => setBounds(b.encode())}
      >
        <Column id="w_root" style={{ padding: 8, gap: 6, flexGrow: 1 }}>
          <Text id="w_state">focus {focus()} keys {keys()} link {link()} copied {copied()} act {activated()} sort {sortBy()}:{sortDir()} widths {widths()} tree {treeSel().unwrap_or("-")} toggles {toggles()} asks {closeAsks()} bounds {bounds()}</Text>
          <Row id="w_focus_row" focusable focusStyle={{ backgroundColor: "#ffe9a8" }} style={{ height: 28, padding: 4 }} onFocus={() => setFocus("row")} onBlur={() => setFocus("none")} onKeyDown={(key, mods) => setKeys(`${key}:${mods}`)} shortcuts={{ "Mod+K": () => setKeys("mod-k"), ArrowDown: () => setKeys("down") }} tooltip="A focusable row">
            <Text>focus me</Text>
          </Row>
          <Button id="w_open_modal" onClick={() => setShowModal(true)} tooltip={`messages: ${msgs().length()}`}>Open modal</Button>
          <Button id="w_open_pop" onClick={() => setShowPop(!showPop())}>Pop</Button>
          <Row id="w_jumps" style={{ gap: 4, height: 24 }}>
            <Button id="w_jump" onClick={() => scrollToIndex(id_w_log, 1500)}>jump</Button>
            <Button id="w_center" onClick={() => scrollToIndexAt(id_w_fixed, 100, "center")}>center</Button>
            <Button id="w_follow" onClick={() => setFollow(true)}>follow</Button>
            <Button id="w_grow" onClick={() => setMsgs(mbt`make_msgs(3010)`)}>grow</Button>
            <Button id="w_end" onClick={() => scrollToEnd(id_w_log)}>end</Button>
          </Row>
          <Markdown id="w_md" content={md()} onLinkClick={(url) => setLink(url)} onCopyCode={(code) => setCopied(code)} style={{ height: 160 }} />
          <VirtualList id="w_log" each={msgs()} key={(m) => m.id} estimateHeight={(i) => 20 + (i % 3) * 14} stickToBottom={follow()} overscan={3} style={{ height: 120 }}>
            {(m, i) => <Text style={{ height: i() % 3 == 0 ? 20 : (i() % 3 == 1 ? 34 : 48) }}>{m().text}</Text>}
          </VirtualList>
          <VirtualList id="w_fixed" each={msgs()} key={(m) => m.id} itemHeight={20} style={{ height: 60 }}>
            {(m) => <Text style={{ height: 20 }}>{m().text}</Text>}
          </VirtualList>
          <Table
            id="w_table"
            rows={people()}
            rowKey={(p) => p.id}
            selected={sel()}
            onSelect={(k) => setSel(Some(k))}
            onActivate={(k) => setActivated(k)}
            sortBy={sortBy()}
            sortDir={sortDir()}
            onSort={(col, dir) => { setSortBy(col); setSortDir(dir); }}
            onResize={(col, w) => setWidths(`${col}=${w}`)}
            compare={(a, b, col) => col == "age" ? a.age - b.age : (a.name < b.name ? -1 : (a.name == b.name ? 0 : 1))}
            rowHeight={24}
            style={{ height: 140 }}
          >
            <TableColumn id="name" title="Name" width={160} sortable value={(p) => p.name} />
            <TableColumn id="age" title="Age" width={60} align="right" sortable value={(p) => `${p.age}`} />
            <TableColumn id="city" title="City">{(p) => <Text>{p().city}</Text>}</TableColumn>
          </Table>
          <Tree id="w_tree" nodes={mbt`make_tree()`} selected={treeSel()} onSelect={(id) => setTreeSel(Some(id))} onToggle={(id, open) => setToggles(`${id}${open ? "+" : "-"}`)} style={{ height: 100 }} />
          <Spacer />
        </Column>
        <Modal open={showModal()} onClose={() => setShowModal(false)} style={{ padding: 24 }}>
          <Text>Hello modal</Text>
          <Button onClick={() => setShowModal(false)}>Close</Button>
        </Modal>
        <Popover open={showPop()} anchor={id_w_open_pop} onClose={() => setShowPop(false)} placement="bottom-start">
          <Text>popover body</Text>
        </Popover>
      </Window>
      <Window id="prefs" title="Prefs" width={300} height={200} x={50} y={60} maxWidth={500} alwaysOnTop>
        <Column id="p_root"><Text id="p_text">prefs</Text></Column>
      </Window>
    </>
  );
}
