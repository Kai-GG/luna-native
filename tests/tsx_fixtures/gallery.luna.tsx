// Exercises most of the Luna TSX surface; compiled by `luna-tsx` and checked
// by `moon check` / `moon test` (see gallery_wbtest.mbt).
mbt`
pub fn fmt(n : Int) -> String {
  "#\{n}"
}
`;

// Component with children and a prop with a default value.
function Card({ title, tone = "plain", children }: { title: string; tone?: string; children: any }) {
  return (
    <Column style={{ padding: "4 8", gap: 4 }}>
      <Text>{`${title} (${tone})`}</Text>
      {children}
    </Column>
  );
}

// Component-local state: every instance gets its own signal.
function Clicker({ label }: { label: string }) {
  const [n, setN] = createSignal(0);
  return (
    <Row style={{ gap: 4 }}>
      <Button onClick={() => setN(n() + 1)}>+1</Button>
      <Text>{`${label}: ${n()}`}</Text>
    </Row>
  );
}

export default function Gallery() {
  const [open, setOpen] = createSignal(true);
  const [items, setItems] = createSignal<Array<Int>>([1, 2, 3]);
  const [wide, setWide] = createSignal(false);
  const [ratio, setRatio] = createSignal(50.0);
  const [text, setText] = createSignal("hello");
  const [agreed, setAgreed] = createSignal(false);
  const [notes, setNotes] = createSignal("");
  const count = createMemo(() => items().length());
  const lookup = createResource<String>(
    () => count(),
    (n, completer) => {
      completer.resolve(`${n} items`);
      return () => {};
    },
  );
  const status = () => (lookup.loading() ? "loading" : "ready");

  return (
    <>
      <Window title="Gallery" width={500} height={400}>
        <Scroll id="root" style={{ padding: 8, gap: 6 }}>
          <Text id="status">{`${status()} ${count()}`}</Text>
          <Text id="lookup">{lookup() == None ? "no data" : "has data"}</Text>
          <Text id="plain">Static text, no bindings</Text>
          <Text id="greeting">Hello, {text()}! You have {count()} items.</Text>
          <Input id="text" value={text()} onInput={t => setText(t)} />
          <Textarea id="notes" value={notes()} onInput={t => setNotes(t)} />
          <Checkbox id="agree" checked={agreed()} onToggle={v => setAgreed(v)}>I agree</Checkbox>
          <Toggle id="wide" checked={wide()} onToggle={() => setWide(!wide())}>Wide</Toggle>
          <Button id="add" onClick={() => setItems(l => [...l, l.length() + 1])}>Add item</Button>
          <Button id="pop" disabled={count() == 0} onClick={() => setItems(l => l.filter(i => i != l.length()))}>Pop</Button>
          <Button id="flip" cursor="pointer" onClick={() => setOpen(!open())}>Flip</Button>
          <Button id="grow" onClick={() => setRatio(ratio() + 10.0)}>Grow</Button>
          <Block
            id="bar"
            style={{
              width: pct(ratio()),
              height: 4,
              display: open() ? "flex" : "none",
              minWidth: wide() ? 120 : "50%",
              margin: "auto",
            }}
          />
          <Text
            id="swatch"
            style={{
              color: "rgba(255, 0, 0, 0.5)",
              backgroundColor: wide() ? "#223344" : palette().card,
              borderColor: "#abc",
              borderWidth: 2,
              borderRadius: 4,
              fontSize: wide() ? 18 : 12,
              fontWeight: wide() ? "bold" : 400,
              fontFamily: "monospace",
              textAlign: "center",
              opacity: open() ? 1 : 0.5,
            }}
          >
            Swatch
          </Text>
          <Block id="chip" style={{ height: 4, width: pct(ratio()), backgroundColor: isDark() ? "#ffffff" : rgb(0, 0, 0) }} />
          <Text id="tag" style={{ color: "#2563eb", fontWeight: "semibold" }}>Static visual</Text>
          <Show id="panel" when={open()} fallback={<Text>closed</Text>}>
            <Card title="Panel" tone={wide() ? "wide" : "narrow"}>
              <Clicker label="First" />
              <Clicker label="Second" />
              <Show when={count() > 2}>
                <Text>{`many: ${fmt(count())}`}</Text>
              </Show>
            </Card>
          </Show>
          <For id="list" each={items()} key={i => i}>
            {item => (
              <Row>
                <Text>{`item ${item()}`}</Text>
                <Show when={item() % 2 == 0}>
                  <Text>even</Text>
                </Show>
              </Row>
            )}
          </For>
          <Grid id="grid" style={{ gridTemplateColumns: "repeat(2, 1fr) 40px", gridTemplateRows: "auto minmax(10px, 1fr)", gap: "4px 8px" }}>
            <Text style={{ gridColumn: "1 / span 2" }}>wide cell</Text>
            <Text style={{ gridColumn: 3, gridRow: "span 2" }}>tall</Text>
            <Spacer />
          </Grid>
        </Scroll>
      </Window>
      <Window title="Inspector" width={200} height={120}>
        <Column style={{ padding: 4 }}>
          <Text id="inspector">{`count ${count()}`}</Text>
        </Column>
      </Window>
    </>
  );
}
