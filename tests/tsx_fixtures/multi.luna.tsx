// Multi-file fixture: the entry imports components from other .luna.tsx
// files (default, named, aliased, transitive) and uses `cond ? <A /> : <B />`
// and `cond && <A />` in JSX. Checked by multi_wbtest.mbt.
import Card, { StatCard } from "./multi_cards";
import { StatusBadge as Badge, badge_title } from "./multi_badges.luna.tsx";

export default function Multi() {
  const [n, setN] = createSignal(1);
  const label = () => badge_title(`n=${n()}`);

  return (
    <>
      <Window title="Multi-file" width={400} height={300}>
        <Column id="multi_root" style={{ padding: 8, gap: 4 }}>
          <Button id="multi_bump" onClick={() => setN(n() + 1)}>Bump</Button>
          <Card title="Totals">
            <StatCard label="count" value={`${n()}`} ok={n() > 1} />
          </Card>
          <Badge label={label()} ok={n() > 2} />
          <Column id="multi_ternary">
            {n() > 1 ? <Text>big</Text> : <Text>small</Text>}
          </Column>
          <Column id="multi_and">
            {n() > 2 && <Text>more than two</Text>}
          </Column>
          <Column id="multi_null">
            {n() > 1 ? <Text>greater than one</Text> : null}
          </Column>
          <Column id="multi_inverse">
            {n() > 1 ? null : <Text>one or less</Text>}
          </Column>
          <Column id="multi_chain">
            {n() == 1 ? <Text>one</Text> : n() == 2 ? <Text>two</Text> : <Text>many</Text>}
          </Column>
          <Column id="multi_fragment">
            {n() > 1 ? <><Text>a</Text><Text>b</Text></> : <Text>none</Text>}
          </Column>
          <Column id="multi_nested">
            {n() > 1 ? (
              <Column>
                {n() > 2 ? <Text>deep</Text> : <Text>shallow</Text>}
              </Column>
            ) : (
              <Text>flat</Text>
            )}
          </Column>
        </Column>
      </Window>
    </>
  );
}
