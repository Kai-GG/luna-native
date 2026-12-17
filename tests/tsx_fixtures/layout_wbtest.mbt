// Real `@core.layout` checks for the TSX style lowering (layout.luna.tsx):
// every assertion is on the geometry the generated code produces.

///|
fn lay_start() -> (@core.Session[@core.MemoryHost, Layout], @core.MemoryHost) {
  let host = @core.MemoryHost::new(width=400, height=300)
  let session = match @core.Session::start(host, Layout::new()) {
    Ok(s) => s
    Err(e) => abort("start failed: \{@core.describe_run_error(e)}")
  }
  (session, host)
}

///|
fn fr(host : @core.MemoryHost, id : Int32) -> @core.Frame {
  match host.frame_of(id) {
    Some(f) => f
    None => abort("no frame for node \{id}")
  }
}

///|
test "CSS percentages are fractions of the containing block, not 100x" {
  let (_, host) = lay_start()
  // width: "50%" of the 400px root, not 5000%
  let w = fr(host, id_lay_pct_width)
  assert_eq(w.width, 200)
  // padding: "10%" resolves against the containing block width (400)
  let pad = fr(host, id_lay_pct_pad)
  let pad_child = fr(host, id_lay_pct_pad_child)
  assert_eq(pad.width, 200)
  assert_eq(pad_child.x - pad.x, 40)
  assert_eq(pad_child.y - pad.y, 40)
  // gap: "10%" of the 200px row = 20px between the two 10px boxes
  let a = fr(host, id_lay_pct_gap_a)
  let b = fr(host, id_lay_pct_gap_b)
  assert_eq(b.x - a.x, 10 + 20)
  // gridTemplateColumns: "50% 25%" of the 200px grid
  let ga = fr(host, id_lay_pct_grid_a)
  let gb = fr(host, id_lay_pct_grid_b)
  assert_eq(ga.width, 100)
  assert_eq(gb.width, 50)
  assert_eq(gb.x - ga.x, 100)
  // minmax(10%, 50%) 1fr
  let ma = fr(host, id_lay_minmax_grid_a)
  let mb = fr(host, id_lay_minmax_grid_b)
  assert_eq(ma.width, 100)
  assert_eq(mb.width, 100)
}

///|
test "dynamic and spread styles keep <Grid> / <Block> display" {
  let (session, host) = lay_start()
  let check = fn(gap : Int32, block_h : Int32) raise {
    let col_w = (200 - gap) / 2
    for
      pair in [
        (id_lay_dyn_grid_a, id_lay_dyn_grid_b),
        (id_lay_spread_grid_a, id_lay_spread_grid_b),
      ] {
      let a = fr(host, pair.0)
      let b = fr(host, pair.1)
      // side by side in two columns: Display::Grid, not a Flex column
      assert_eq(a.y, b.y)
      assert_eq(b.x - a.x, col_w + gap)
      assert_eq(a.width, col_w)
    }
    // <Show> / <For> with kind="grid": the container is still a Grid. Two
    // one-line texts sit side by side in "1fr 1fr", so it is one row high
    // (a Flex column would stack them with the gap in between).
    assert_eq(fr(host, id_lay_show_grid).width, 200)
    let for_grid = fr(host, id_lay_for_grid)
    assert_eq(for_grid.width, 200)
    assert_true(for_grid.height > 0 && for_grid.height <= 20)
    // Display::Block ignores flex-grow: the child keeps its own height
    for
      pair in [
        (id_lay_dyn_block, id_lay_dyn_block_child),
        (id_lay_spread_block, id_lay_spread_block_child),
      ] {
      let blk = fr(host, pair.0)
      let child = fr(host, pair.1)
      assert_eq(blk.height, block_h)
      assert_eq(child.height, 10)
    }
  }
  check(10, 86)
  // changing the signals rebuilds the bound style: it must still be Grid / Block
  host.push_event(Pressed(id_lay_bump))
  match session.pump() {
    Ok(_) => ()
    Err(e) => abort("pump failed: \{@core.describe_run_error(e)}")
  }
  check(20, 100)
}

///|
test "omitted top / right / bottom / left are auto, not 0px" {
  let (_, host) = lay_start()
  // position: absolute; top: 10; left: 20 keeps the intrinsic 30x15 box
  let parent = fr(host, id_lay_abs_parent)
  let abs = fr(host, id_lay_abs)
  assert_eq(abs.x - parent.x, 20)
  assert_eq(abs.y - parent.y, 10)
  assert_eq(abs.width, 30)
  assert_eq(abs.height, 15)
  // left: 20 only: no stretching to right / bottom 0px either
  let p2 = fr(host, id_lay_inset_left_parent)
  let a2 = fr(host, id_lay_inset_left)
  assert_eq(a2.x - p2.x, 20)
  assert_eq(a2.width, 30)
  assert_eq(a2.height, 15)
  // position: relative; right: 10 shifts the box 10px to the left
  let rp = fr(host, id_lay_rel_parent)
  let rel = fr(host, id_lay_rel)
  assert_eq(rel.x - rp.x, 20 - 10)
  assert_eq(rel.width, 50)
}

///|
test "...spread keeps the base's other sides under partial overrides" {
  let (session, host) = lay_start()
  // lay_card(): padding 8 on every side, gap 4; paddingTop: 16 only
  let p = fr(host, id_lay_spread_pad)
  let c = fr(host, id_lay_spread_pad_child)
  assert_eq(c.x - p.x, 8)
  assert_eq(c.y - p.y, 16)
  assert_eq(p.height, 16 + 10 + 8)
  // the same with a reactive paddingTop, before and after the signal changes
  let pd = fr(host, id_lay_spread_pad_dyn)
  let cd = fr(host, id_lay_spread_pad_dyn_child)
  assert_eq(cd.x - pd.x, 8)
  assert_eq(cd.y - pd.y, 16)
  // rowGap: 12 only keeps the base's 4px column gap in a Row
  let a = fr(host, id_lay_spread_gap_a)
  let b = fr(host, id_lay_spread_gap_b)
  assert_eq(a.x, 8)
  assert_eq(b.x - a.x, 10 + 4)
  host.push_event(Pressed(id_lay_bump))
  match session.pump() {
    Ok(_) => ()
    Err(e) => abort("pump failed: \{@core.describe_run_error(e)}")
  }
  let pd2 = fr(host, id_lay_spread_pad_dyn)
  let cd2 = fr(host, id_lay_spread_pad_dyn_child)
  assert_eq(cd2.x - pd2.x, 8)
  assert_eq(cd2.y - pd2.y, 30)
}

///|
test "<Scroll style={{ overflowX }}> keeps its vertical scrolling" {
  let host = @core.MemoryHost::new(width=400, height=300)
  let _ = match @core.Session::start(host, Layout::new()) {
    Ok(s) => s
    Err(e) => abort("start failed: \{@core.describe_run_error(e)}")
  }
  let sc = fr(host, id_lay_scroll_x)
  // the 120px child overflows the 100px window: a scroll container shrinks to
  // the window and reports the rest as scrollable content (with a Visible
  // vertical axis it would grow to its content instead)
  assert_eq(sc.height, 100)
  assert_eq(sc.content_height, 120)
  assert_eq(fr(host, id_lay_scroll_x_child).height, 120)
}
