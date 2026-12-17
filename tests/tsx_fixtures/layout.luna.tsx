// Real-layout regression fixture for the TSX style lowering: every case is laid
// out by `@core.layout` in layout_wbtest.mbt, so percentages, insets, dynamic
// `<Grid>` / `<Block>` styles and `...spread` overrides are checked by the
// geometry they produce, not by the text of the generated code.
mbt`
pub fn lay_card() -> @core.Style {
  {
    ..@core.Style::new(),
    padding: @core.edges_all(8.0),
    gap: @core.gap_all(4.0),
    overflow: { x: @core.Overflow::Hidden, y: @core.Overflow::Visible },
  }
}

pub fn lay_grid_base() -> @core.Style {
  { ..@core.Style::new(), width: @core.px(200.0) }
}
`;

export default function Layout() {
  const [top, setTop] = createSignal(16.0);
  const [gap, setGap] = createSignal(10.0);

  return (
    <>
      <Window title="Layout" width={400} height={300}>
        <Scroll id="lay_root">
          <Button id="lay_bump" onClick={() => { setTop(30.0); setGap(20.0); }}>Bump</Button>

          <Column id="lay_pct_width" style={{ width: "50%", height: 20 }} />
          <Column id="lay_pct_pad" style={{ width: 200, padding: "10%" }}>
            <Block id="lay_pct_pad_child" style={{ width: 10, height: 10 }} />
          </Column>
          <Row id="lay_pct_gap" style={{ width: 200, gap: "10%" }}>
            <Block id="lay_pct_gap_a" style={{ width: 10, height: 10 }} />
            <Block id="lay_pct_gap_b" style={{ width: 10, height: 10 }} />
          </Row>
          <Grid id="lay_pct_grid" style={{ width: 200, gridTemplateColumns: "50% 25%" }}>
            <Block id="lay_pct_grid_a" style={{ height: 10 }} />
            <Block id="lay_pct_grid_b" style={{ height: 10 }} />
          </Grid>
          <Grid id="lay_minmax_grid" style={{ width: 200, gridTemplateColumns: "minmax(10%, 50%) 1fr" }}>
            <Block id="lay_minmax_grid_a" style={{ height: 10 }} />
            <Block id="lay_minmax_grid_b" style={{ height: 10 }} />
          </Grid>

          <Grid id="lay_dyn_grid" style={{ width: 200, gridTemplateColumns: "1fr 1fr", gap: gap() }}>
            <Block id="lay_dyn_grid_a" style={{ height: 10 }} />
            <Block id="lay_dyn_grid_b" style={{ height: 10 }} />
          </Grid>
          <Grid id="lay_spread_grid" style={{ ...lay_grid_base(), gridTemplateColumns: "1fr 1fr", gap: gap() }}>
            <Block id="lay_spread_grid_a" style={{ height: 10 }} />
            <Block id="lay_spread_grid_b" style={{ height: 10 }} />
          </Grid>
          <Block id="lay_dyn_block" style={{ width: 200, height: top() + 70.0 }}>
            <Block id="lay_dyn_block_child" style={{ height: 10, flexGrow: 1 }} />
          </Block>
          <Block id="lay_spread_block" style={{ ...lay_grid_base(), height: top() + 70.0 }}>
            <Block id="lay_spread_block_child" style={{ height: 10, flexGrow: 1 }} />
          </Block>
          <Show id="lay_show_grid" kind="grid" when={top() > 0.0} style={{ width: 200, gridTemplateColumns: "1fr 1fr", gap: gap() }}>
            <Block style={{ height: 10 }} />
          </Show>
          <For id="lay_for_grid" kind="grid" each={[1, 2]} key={i => i} style={{ width: 200, gridTemplateColumns: "1fr 1fr", gap: gap() }}>
            {item => <Text>{`${item()}`}</Text>}
          </For>

          <Column id="lay_abs_parent" style={{ position: "relative", width: 200, height: 100 }}>
            <Block id="lay_abs" style={{ position: "absolute", top: 10, left: 20 }}>
              <Block id="lay_abs_child" style={{ width: 30, height: 15 }} />
            </Block>
          </Column>
          <Column id="lay_rel_parent" style={{ padding: 20 }}>
            <Block id="lay_rel" style={{ position: "relative", right: 10, width: 50, height: 10 }} />
          </Column>

          <Column id="lay_spread_pad" style={{ ...lay_card(), paddingTop: 16 }}>
            <Block id="lay_spread_pad_child" style={{ width: 10, height: 10 }} />
          </Column>
          <Column id="lay_spread_pad_dyn" style={{ ...lay_card(), paddingTop: top() }}>
            <Block id="lay_spread_pad_dyn_child" style={{ width: 10, height: 10 }} />
          </Column>
          <Row id="lay_spread_gap" style={{ ...lay_card(), rowGap: 12 }}>
            <Block id="lay_spread_gap_a" style={{ width: 10, height: 10 }} />
            <Block id="lay_spread_gap_b" style={{ width: 10, height: 10 }} />
          </Row>
          <Column id="lay_inset_left_parent" style={{ position: "relative", width: 200, height: 100 }}>
            <Block id="lay_inset_left" style={{ position: "absolute", left: 20 }}>
              <Block id="lay_inset_left_child" style={{ width: 30, height: 15 }} />
            </Block>
          </Column>
        </Scroll>
      </Window>
      <Window title="Scrolls" width={200} height={100}>
        <Column id="lay_scroll_root">
          <Scroll id="lay_scroll_x" style={{ overflowX: "hidden" }}>
            <Block id="lay_scroll_x_child" style={{ height: 120 }} />
          </Scroll>
        </Column>
      </Window>
    </>
  );
}
