// End-to-end app for v0.6.0 Wave 2A on GTK (tests/gtk-wave2a-v060.sh): a
// variable-height VirtualList of 10,000 rows, Markdown with a link and a code
// block, a sortable Table, a Tree, a focusable row with key shortcuts and a
// Modal, compiled from TSX.
mbt`
#derive(Eq)
pub struct Msg {
  id : Int
  text : String
}

pub fn make_msgs(n : Int) -> Array[Msg] {
  let out : Array[Msg] = []
  for i in 0..<n {
    out.push({ id: i, text: "msg \{i}" })
  }
  out
}

#derive(Eq)
pub struct Person {
  id : Int
  name : String
  age : Int
}

pub fn make_people(n : Int) -> Array[Person] {
  let out : Array[Person] = []
  for i in 0..<n {
    out.push({ id: i, name: "person \{i}", age: 20 + (i * 13) % 50 })
  }
  out
}

pub fn make_tree() -> Array[@core.TreeNode] {
  [
    @core.tree_node("src", "src", [@core.tree_leaf("src/a", "a.mbt"), @core.tree_leaf("src/b", "b.mbt")]),
    @core.tree_leaf("readme", "README.md"),
  ]
}
`;

export default function Wave2aV060() {
  const [msgs, setMsgs] = createSignal<Msg[]>(mbt`make_msgs(10000)`);
  const [follow, setFollow] = createSignal(false);
  const [link, setLink] = createSignal("-");
  const [copied, setCopied] = createSignal("-");
  const [people, setPeople] = createSignal<Person[]>(mbt`make_people(1000)`);
  const [sel, setSel] = createSignal<number | null>(null);
  const [sortBy, setSortBy] = createSignal("");
  const [sortDir, setSortDir] = createSignal("");
  const [treeSel, setTreeSel] = createSignal<string | null>(null);
  const [keys, setKeys] = createSignal("-");
  const [open, setOpen] = createSignal(false);

  return (
    <Window title="Luna Wave2A v060" width={640} height={760} minWidth={400} minHeight={300}>
      <Column id="root" style={{ padding: 8, gap: 4 }}>
        <Text id="status">link {link()} copied {copied()} sort {sortBy()}:{sortDir()} sel {sel().unwrap_or(-1)} tree {treeSel().unwrap_or("-")} keys {keys()} modal {open() ? "open" : "closed"}</Text>
        <Row id="bar" style={{ gap: 4, height: 28 }}>
          <Button id="jump" onClick={() => scrollToIndex(id_log, 9000)}>Jump</Button>
          <Button id="end" onClick={() => { setFollow(true); scrollToEnd(id_log) }}>End</Button>
          <Button id="grow" onClick={() => setMsgs(mbt`make_msgs(10040)`)}>Grow</Button>
          <Button id="modal_btn" onClick={() => setOpen(true)}>Modal</Button>
        </Row>
        <VirtualList id="log" each={msgs()} key={(m) => m.id} estimateHeight={(i) => 20 + (i % 3) * 14} stickToBottom={follow()} style={{ height: 130 }}>
          {(m, i) => <Text style={{ height: i() % 3 == 0 ? 20 : (i() % 3 == 1 ? 34 : 48) }}>{m().text}</Text>}
        </VirtualList>
        <Markdown id="md" content={"# Heading\n\nSee [the site](https://example.com) now.\n\n```mbt\nfn main { }\n```"} onLinkClick={(u) => setLink(u)} onCopyCode={(c) => setCopied(c)} style={{ height: 120 }} />
        <Table id="table" rows={people()} rowKey={(p) => p.id} selected={sel()} onSelect={(k) => setSel(Some(k))} sortBy={sortBy()} sortDir={sortDir()} onSort={(c, d) => { setSortBy(c); setSortDir(d) }} compare={(a, b, col) => col == "age" ? a.age - b.age : (a.name < b.name ? -1 : (a.name == b.name ? 0 : 1))} rowHeight={24} style={{ height: 120 }}>
          <TableColumn id="name" title="Name" width={200} sortable value={(p) => p.name} />
          <TableColumn id="age" title="Age" width={80} sortable value={(p) => `${p.age}`} />
        </Table>
        <Tree id="tree" nodes={mbt`make_tree()`} selected={treeSel()} onSelect={(id) => setTreeSel(Some(id))} style={{ height: 80 }} />
        <Row id="focus_row" focusable focusStyle={{ backgroundColor: "#ffe9a8" }} style={{ height: 28, padding: 4 }} shortcuts={{ "Mod+K": () => setKeys("mod-k"), ArrowDown: () => setKeys("down") }}>
          <Text>focus row</Text>
        </Row>
      </Column>
      <Modal open={open()} onClose={() => setOpen(false)}>
        <Text>Hello from the modal</Text>
        <Button onClick={() => setOpen(false)}>Done</Button>
      </Modal>
    </Window>
  );
}
