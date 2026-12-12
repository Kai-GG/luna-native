// Generated from upstream Taffy XML Gentest fixtures (GridFlex + BlockGrid, MIT License).

///|
test "gentest/gridflex/part_1" {
  run_gentest_suite([
    (
      "gridflex_column_integration__border_box_ltr", "1|M,M|(pos=a;fd=c#0,0,40,20(d=g;pos=r;gtr=1fr 1fr;gtc=1fr 1fr#0,0,40,20(pos=r;tx=2#0,0,20,10)(pos=r;tx=2#20,0,20,10)(pos=r;tx=2#0,10,20,10)(pos=r;tx=2#20,10,20,10)))",
    ),
    (
      "gridflex_column_integration__border_box_rtl", "1|M,M|(dir=r;pos=a;fd=c#0,0,40,20(d=g;dir=r;pos=r;gtr=1fr 1fr;gtc=1fr 1fr#0,0,40,20(dir=r;pos=r;tx=2#20,0,20,10)(dir=r;pos=r;tx=2#0,0,20,10)(dir=r;pos=r;tx=2#20,10,20,10)(dir=r;pos=r;tx=2#0,10,20,10)))",
    ),
    (
      "gridflex_column_integration__content_box_ltr", "1|M,M|(bs=c;pos=a;fd=c#0,0,40,20(d=g;bs=c;pos=r;gtr=1fr 1fr;gtc=1fr 1fr#0,0,40,20(bs=c;pos=r;tx=2#0,0,20,10)(bs=c;pos=r;tx=2#20,0,20,10)(bs=c;pos=r;tx=2#0,10,20,10)(bs=c;pos=r;tx=2#20,10,20,10)))",
    ),
    (
      "gridflex_column_integration__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;fd=c#0,0,40,20(d=g;dir=r;bs=c;pos=r;gtr=1fr 1fr;gtc=1fr 1fr#0,0,40,20(dir=r;bs=c;pos=r;tx=2#20,0,20,10)(dir=r;bs=c;pos=r;tx=2#0,0,20,10)(dir=r;bs=c;pos=r;tx=2#20,10,20,10)(dir=r;bs=c;pos=r;tx=2#0,10,20,10)))",
    ),
    (
      "gridflex_container_baseline_from_baseline_item_with_margin_top__border_box_ltr",
      "1|M,M|(pos=a;w=200;h=100;ai=b#0,0,200,100(d=g;pos=r;ai=b;gtc=50 50#0,0,100,50(d=g;pos=r;h=30;mt=10#0,20,50,30(pos=r;w=20;h=20#0,0,20,20))(pos=r;h=40#50,0,50,40))(pos=r;w=10;h=10#100,30,10,10))",
    ),
    (
      "gridflex_container_baseline_from_baseline_item_with_margin_top__border_box_rtl",
      "1|M,M|(dir=r;pos=a;w=200;h=100;ai=b#0,0,200,100(d=g;dir=r;pos=r;ai=b;gtc=50 50#100,0,100,50(d=g;dir=r;pos=r;h=30;mt=10#50,20,50,30(dir=r;pos=r;w=20;h=20#30,0,20,20))(dir=r;pos=r;h=40#0,0,50,40))(dir=r;pos=r;w=10;h=10#90,30,10,10))",
    ),
    (
      "gridflex_container_baseline_from_baseline_item_with_margin_top__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=200;h=100;ai=b#0,0,200,100(d=g;bs=c;pos=r;ai=b;gtc=50 50#0,0,100,50(d=g;bs=c;pos=r;h=30;mt=10#0,20,50,30(bs=c;pos=r;w=20;h=20#0,0,20,20))(bs=c;pos=r;h=40#50,0,50,40))(bs=c;pos=r;w=10;h=10#100,30,10,10))",
    ),
    (
      "gridflex_container_baseline_from_baseline_item_with_margin_top__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=200;h=100;ai=b#0,0,200,100(d=g;dir=r;bs=c;pos=r;ai=b;gtc=50 50#100,0,100,50(d=g;dir=r;bs=c;pos=r;h=30;mt=10#50,20,50,30(dir=r;bs=c;pos=r;w=20;h=20#30,0,20,20))(dir=r;bs=c;pos=r;h=40#0,0,50,40))(dir=r;bs=c;pos=r;w=10;h=10#90,30,10,10))",
    ),
    (
      "gridflex_container_baseline_from_non_baseline_item_center__border_box_ltr",
      "1|M,M|(pos=a;w=120;h=100;ai=b#0,0,120,100(d=g;pos=r;w=100;h=50;ai=c#0,0,100,50(d=g;pos=r;w=26;h=30#0,10,26,30(pos=r;w=26;h=21#0,0,26,21)))(pos=r;w=10;h=10#100,21,10,10))",
    ),
    (
      "gridflex_container_baseline_from_non_baseline_item_center__border_box_rtl",
      "1|M,M|(dir=r;pos=a;w=120;h=100;ai=b#0,0,120,100(d=g;dir=r;pos=r;w=100;h=50;ai=c#20,0,100,50(d=g;dir=r;pos=r;w=26;h=30#74,10,26,30(dir=r;pos=r;w=26;h=21#0,0,26,21)))(dir=r;pos=r;w=10;h=10#10,21,10,10))",
    ),
    (
      "gridflex_container_baseline_from_non_baseline_item_center__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=120;h=100;ai=b#0,0,120,100(d=g;bs=c;pos=r;w=100;h=50;ai=c#0,0,100,50(d=g;bs=c;pos=r;w=26;h=30#0,10,26,30(bs=c;pos=r;w=26;h=21#0,0,26,21)))(bs=c;pos=r;w=10;h=10#100,21,10,10))",
    ),
    (
      "gridflex_container_baseline_from_non_baseline_item_center__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=120;h=100;ai=b#0,0,120,100(d=g;dir=r;bs=c;pos=r;w=100;h=50;ai=c#20,0,100,50(d=g;dir=r;bs=c;pos=r;w=26;h=30#74,10,26,30(dir=r;bs=c;pos=r;w=26;h=21#0,0,26,21)))(dir=r;bs=c;pos=r;w=10;h=10#10,21,10,10))",
    ),
    (
      "gridflex_container_baseline_from_non_baseline_item_end__border_box_ltr", "1|M,M|(pos=a;w=120;h=100;ai=b#0,0,120,100(d=g;pos=r;w=100;h=50;ai=e#0,0,100,50(d=g;pos=r;w=26;h=30#0,20,26,30(pos=r;w=26;h=21#0,0,26,21)))(pos=r;w=10;h=10#100,31,10,10))",
    ),
    (
      "gridflex_container_baseline_from_non_baseline_item_end__border_box_rtl", "1|M,M|(dir=r;pos=a;w=120;h=100;ai=b#0,0,120,100(d=g;dir=r;pos=r;w=100;h=50;ai=e#20,0,100,50(d=g;dir=r;pos=r;w=26;h=30#74,20,26,30(dir=r;pos=r;w=26;h=21#0,0,26,21)))(dir=r;pos=r;w=10;h=10#10,31,10,10))",
    ),
    (
      "gridflex_container_baseline_from_non_baseline_item_end__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=120;h=100;ai=b#0,0,120,100(d=g;bs=c;pos=r;w=100;h=50;ai=e#0,0,100,50(d=g;bs=c;pos=r;w=26;h=30#0,20,26,30(bs=c;pos=r;w=26;h=21#0,0,26,21)))(bs=c;pos=r;w=10;h=10#100,31,10,10))",
    ),
    (
      "gridflex_container_baseline_from_non_baseline_item_end__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=120;h=100;ai=b#0,0,120,100(d=g;dir=r;bs=c;pos=r;w=100;h=50;ai=e#20,0,100,50(d=g;dir=r;bs=c;pos=r;w=26;h=30#74,20,26,30(dir=r;bs=c;pos=r;w=26;h=21#0,0,26,21)))(dir=r;bs=c;pos=r;w=10;h=10#10,31,10,10))",
    ),
    (
      "gridflex_container_baseline_from_non_baseline_item_start__border_box_ltr",
      "1|M,M|(pos=a;w=120;h=100;ai=b#0,0,120,100(d=g;pos=r;w=100;h=50;ai=s#0,0,100,50(d=g;pos=r;w=26;h=30#0,0,26,30(pos=r;w=26;h=21#0,0,26,21)))(pos=r;w=10;h=10#100,11,10,10))",
    ),
    (
      "gridflex_container_baseline_from_non_baseline_item_start__border_box_rtl",
      "1|M,M|(dir=r;pos=a;w=120;h=100;ai=b#0,0,120,100(d=g;dir=r;pos=r;w=100;h=50;ai=s#20,0,100,50(d=g;dir=r;pos=r;w=26;h=30#74,0,26,30(dir=r;pos=r;w=26;h=21#0,0,26,21)))(dir=r;pos=r;w=10;h=10#10,11,10,10))",
    ),
    (
      "gridflex_container_baseline_from_non_baseline_item_start__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=120;h=100;ai=b#0,0,120,100(d=g;bs=c;pos=r;w=100;h=50;ai=s#0,0,100,50(d=g;bs=c;pos=r;w=26;h=30#0,0,26,30(bs=c;pos=r;w=26;h=21#0,0,26,21)))(bs=c;pos=r;w=10;h=10#100,11,10,10))",
    ),
    (
      "gridflex_container_baseline_from_non_baseline_item_start__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=120;h=100;ai=b#0,0,120,100(d=g;dir=r;bs=c;pos=r;w=100;h=50;ai=s#20,0,100,50(d=g;dir=r;bs=c;pos=r;w=26;h=30#74,0,26,30(dir=r;bs=c;pos=r;w=26;h=21#0,0,26,21)))(dir=r;bs=c;pos=r;w=10;h=10#10,11,10,10))",
    ),
    (
      "gridflex_kitchen_sink__border_box_ltr", "1|M,M|(pos=a#0,0,140,20(d=g;pos=r;gtr=1fr 1fr;gtc=1fr 1fr#0,0,140,20(pos=r#0,0,70,10(pos=r;w=20#0,0,20,10)(pos=r;w=50;fg=1#20,0,50,10(d=g;pos=r;gtr=30% 10%;gtc=a 10%#0,0,20,10(pos=r;w=20#0,0,20,3)(pos=r#20,0,2,3)(pos=r#0,3,20,1)(pos=r#20,3,2,1))))(pos=r;tx=2#70,0,70,10)(pos=r;tx=2#0,10,70,10)(pos=r;tx=2#70,10,70,10)))",
    ),
    (
      "gridflex_kitchen_sink__border_box_rtl", "1|M,M|(dir=r;pos=a#0,0,140,20(d=g;dir=r;pos=r;gtr=1fr 1fr;gtc=1fr 1fr#0,0,140,20(dir=r;pos=r#70,0,70,10(dir=r;pos=r;w=20#50,0,20,10)(dir=r;pos=r;w=50;fg=1#0,0,50,10(d=g;dir=r;pos=r;gtr=30% 10%;gtc=a 10%#30,0,20,10(dir=r;pos=r;w=20#0,0,20,3)(dir=r;pos=r#-2,0,2,3)(dir=r;pos=r#0,3,20,1)(dir=r;pos=r#-2,3,2,1))))(dir=r;pos=r;tx=2#0,0,70,10)(dir=r;pos=r;tx=2#70,10,70,10)(dir=r;pos=r;tx=2#0,10,70,10)))",
    ),
    (
      "gridflex_kitchen_sink__content_box_ltr", "1|M,M|(bs=c;pos=a#0,0,140,20(d=g;bs=c;pos=r;gtr=1fr 1fr;gtc=1fr 1fr#0,0,140,20(bs=c;pos=r#0,0,70,10(bs=c;pos=r;w=20#0,0,20,10)(bs=c;pos=r;w=50;fg=1#20,0,50,10(d=g;bs=c;pos=r;gtr=30% 10%;gtc=a 10%#0,0,20,10(bs=c;pos=r;w=20#0,0,20,3)(bs=c;pos=r#20,0,2,3)(bs=c;pos=r#0,3,20,1)(bs=c;pos=r#20,3,2,1))))(bs=c;pos=r;tx=2#70,0,70,10)(bs=c;pos=r;tx=2#0,10,70,10)(bs=c;pos=r;tx=2#70,10,70,10)))",
    ),
    (
      "gridflex_kitchen_sink__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a#0,0,140,20(d=g;dir=r;bs=c;pos=r;gtr=1fr 1fr;gtc=1fr 1fr#0,0,140,20(dir=r;bs=c;pos=r#70,0,70,10(dir=r;bs=c;pos=r;w=20#50,0,20,10)(dir=r;bs=c;pos=r;w=50;fg=1#0,0,50,10(d=g;dir=r;bs=c;pos=r;gtr=30% 10%;gtc=a 10%#30,0,20,10(dir=r;bs=c;pos=r;w=20#0,0,20,3)(dir=r;bs=c;pos=r#-2,0,2,3)(dir=r;bs=c;pos=r#0,3,20,1)(dir=r;bs=c;pos=r#-2,3,2,1))))(dir=r;bs=c;pos=r;tx=2#0,0,70,10)(dir=r;bs=c;pos=r;tx=2#70,10,70,10)(dir=r;bs=c;pos=r;tx=2#0,10,70,10)))",
    ),
    (
      "gridflex_kitchen_sink_minimise2__border_box_ltr", "1|M,M|(pos=a;w=50;fg=1#0,0,50,20(d=g;pos=r;gtr=a;gtc=a#0,0,20,20(pos=r;w=20;h=20#0,0,20,20)))",
    ),
    (
      "gridflex_kitchen_sink_minimise2__border_box_rtl", "1|M,M|(dir=r;pos=a;w=50;fg=1#0,0,50,20(d=g;dir=r;pos=r;gtr=a;gtc=a#30,0,20,20(dir=r;pos=r;w=20;h=20#0,0,20,20)))",
    ),
    (
      "gridflex_kitchen_sink_minimise2__content_box_ltr", "1|M,M|(bs=c;pos=a;w=50;fg=1#0,0,50,20(d=g;bs=c;pos=r;gtr=a;gtc=a#0,0,20,20(bs=c;pos=r;w=20;h=20#0,0,20,20)))",
    ),
    (
      "gridflex_kitchen_sink_minimise2__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=50;fg=1#0,0,50,20(d=g;dir=r;bs=c;pos=r;gtr=a;gtc=a#30,0,20,20(dir=r;bs=c;pos=r;w=20;h=20#0,0,20,20)))",
    ),
    (
      "gridflex_kitchen_sink_minimise3__border_box_ltr", "1|M,M|(pos=a;w=50#0,0,50,20(d=g;pos=r;gtr=30% 10%;gtc=a 10%#0,0,20,20(pos=r;w=20;h=20#0,0,20,20)(pos=r#20,0,2,6)(pos=r#0,6,20,2)(pos=r#20,6,2,2)))",
    ),
    (
      "gridflex_kitchen_sink_minimise3__border_box_rtl", "1|M,M|(dir=r;pos=a;w=50#0,0,50,20(d=g;dir=r;pos=r;gtr=30% 10%;gtc=a 10%#30,0,20,20(dir=r;pos=r;w=20;h=20#0,0,20,20)(dir=r;pos=r#-2,0,2,6)(dir=r;pos=r#0,6,20,2)(dir=r;pos=r#-2,6,2,2)))",
    ),
    (
      "gridflex_kitchen_sink_minimise3__content_box_ltr", "1|M,M|(bs=c;pos=a;w=50#0,0,50,20(d=g;bs=c;pos=r;gtr=30% 10%;gtc=a 10%#0,0,20,20(bs=c;pos=r;w=20;h=20#0,0,20,20)(bs=c;pos=r#20,0,2,6)(bs=c;pos=r#0,6,20,2)(bs=c;pos=r#20,6,2,2)))",
    ),
    (
      "gridflex_kitchen_sink_minimise3__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=50#0,0,50,20(d=g;dir=r;bs=c;pos=r;gtr=30% 10%;gtc=a 10%#30,0,20,20(dir=r;bs=c;pos=r;w=20;h=20#0,0,20,20)(dir=r;bs=c;pos=r#-2,0,2,6)(dir=r;bs=c;pos=r#0,6,20,2)(dir=r;bs=c;pos=r#-2,6,2,2)))",
    ),
    (
      "gridflex_kitchen_sink_minimise__border_box_ltr", "1|M,M|(pos=a#0,0,100,20(d=g;pos=r;gtr=20;gtc=1fr 1fr#0,0,100,20(pos=r;w=50#0,0,50,20)(pos=r#50,0,50,20)))",
    ),
    (
      "gridflex_kitchen_sink_minimise__border_box_rtl", "1|M,M|(dir=r;pos=a#0,0,100,20(d=g;dir=r;pos=r;gtr=20;gtc=1fr 1fr#0,0,100,20(dir=r;pos=r;w=50#50,0,50,20)(dir=r;pos=r#0,0,50,20)))",
    ),
    (
      "gridflex_kitchen_sink_minimise__content_box_ltr", "1|M,M|(bs=c;pos=a#0,0,100,20(d=g;bs=c;pos=r;gtr=20;gtc=1fr 1fr#0,0,100,20(bs=c;pos=r;w=50#0,0,50,20)(bs=c;pos=r#50,0,50,20)))",
    ),
    (
      "gridflex_kitchen_sink_minimise__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a#0,0,100,20(d=g;dir=r;bs=c;pos=r;gtr=20;gtc=1fr 1fr#0,0,100,20(dir=r;bs=c;pos=r;w=50#50,0,50,20)(dir=r;bs=c;pos=r#0,0,50,20)))",
    ),
    (
      "gridflex_negative_margin_hidden_grid_item_intrinsic_height__border_box_ltr",
      "1|M,M|(pos=a;w=400;fd=c#0,0,400,68(pos=r;fd=c#0,0,400,68(pos=r;mt=-32;fd=c#0,-32,400,100(d=g;pos=r;gtc=100#0,0,400,100(ox=h;oy=h;sb=15;pos=r;fd=c#0,0,100,100,0,0(pos=r;w=100;h=100#0,0,100,100))))))",
    ),
    (
      "gridflex_negative_margin_hidden_grid_item_intrinsic_height__border_box_rtl",
      "1|M,M|(dir=r;pos=a;w=400;fd=c#0,0,400,68(dir=r;pos=r;fd=c#0,0,400,68(dir=r;pos=r;mt=-32;fd=c#0,-32,400,100(d=g;dir=r;pos=r;gtc=100#0,0,400,100(dir=r;ox=h;oy=h;sb=15;pos=r;fd=c#300,0,100,100,0,0(dir=r;pos=r;w=100;h=100#0,0,100,100))))))",
    ),
    (
      "gridflex_negative_margin_hidden_grid_item_intrinsic_height__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=400;fd=c#0,0,400,68(bs=c;pos=r;fd=c#0,0,400,68(bs=c;pos=r;mt=-32;fd=c#0,-32,400,100(d=g;bs=c;pos=r;gtc=100#0,0,400,100(bs=c;ox=h;oy=h;sb=15;pos=r;fd=c#0,0,100,100,0,0(bs=c;pos=r;w=100;h=100#0,0,100,100))))))",
    ),
    (
      "gridflex_negative_margin_hidden_grid_item_intrinsic_height__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=400;fd=c#0,0,400,68(dir=r;bs=c;pos=r;fd=c#0,0,400,68(dir=r;bs=c;pos=r;mt=-32;fd=c#0,-32,400,100(d=g;dir=r;bs=c;pos=r;gtc=100#0,0,400,100(dir=r;bs=c;ox=h;oy=h;sb=15;pos=r;fd=c#300,0,100,100,0,0(dir=r;bs=c;pos=r;w=100;h=100#0,0,100,100))))))",
    ),
    (
      "gridflex_row_integration__border_box_ltr", "1|M,M|(pos=a#0,0,40,20(d=g;pos=r;gtr=1fr 1fr;gtc=1fr 1fr#0,0,40,20(pos=r;tx=2#0,0,20,10)(pos=r;tx=2#20,0,20,10)(pos=r;tx=2#0,10,20,10)(pos=r;tx=2#20,10,20,10)))",
    ),
    (
      "gridflex_row_integration__border_box_rtl", "1|M,M|(dir=r;pos=a#0,0,40,20(d=g;dir=r;pos=r;gtr=1fr 1fr;gtc=1fr 1fr#0,0,40,20(dir=r;pos=r;tx=2#20,0,20,10)(dir=r;pos=r;tx=2#0,0,20,10)(dir=r;pos=r;tx=2#20,10,20,10)(dir=r;pos=r;tx=2#0,10,20,10)))",
    ),
    (
      "gridflex_row_integration__content_box_ltr", "1|M,M|(bs=c;pos=a#0,0,40,20(d=g;bs=c;pos=r;gtr=1fr 1fr;gtc=1fr 1fr#0,0,40,20(bs=c;pos=r;tx=2#0,0,20,10)(bs=c;pos=r;tx=2#20,0,20,10)(bs=c;pos=r;tx=2#0,10,20,10)(bs=c;pos=r;tx=2#20,10,20,10)))",
    ),
    (
      "gridflex_row_integration__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a#0,0,40,20(d=g;dir=r;bs=c;pos=r;gtr=1fr 1fr;gtc=1fr 1fr#0,0,40,20(dir=r;bs=c;pos=r;tx=2#20,0,20,10)(dir=r;bs=c;pos=r;tx=2#0,0,20,10)(dir=r;bs=c;pos=r;tx=2#20,10,20,10)(dir=r;bs=c;pos=r;tx=2#0,10,20,10)))",
    ),
  ])
}

///|
test "gentest/blockgrid/part_1" {
  run_gentest_suite([
    (
      "blockgrid_block_in_grid_auto__border_box_ltr", "1|M,M|(d=g;pos=a;gtc=a#0,0,40,10(d=b;pos=r;tx=2.2#0,0,40,10)(d=b;pos=r#0,10,40,0))",
    ),
    (
      "blockgrid_block_in_grid_auto__border_box_rtl", "1|M,M|(d=g;dir=r;pos=a;gtc=a#0,0,40,10(d=b;dir=r;pos=r;tx=2.2#0,0,40,10)(d=b;dir=r;pos=r#0,10,40,0))",
    ),
    (
      "blockgrid_block_in_grid_auto__content_box_ltr", "1|M,M|(d=g;bs=c;pos=a;gtc=a#0,0,40,10(d=b;bs=c;pos=r;tx=2.2#0,0,40,10)(d=b;bs=c;pos=r#0,10,40,0))",
    ),
    (
      "blockgrid_block_in_grid_auto__content_box_rtl", "1|M,M|(d=g;dir=r;bs=c;pos=a;gtc=a#0,0,40,10(d=b;dir=r;bs=c;pos=r;tx=2.2#0,0,40,10)(d=b;dir=r;bs=c;pos=r#0,10,40,0))",
    ),
    (
      "blockgrid_block_in_grid_fixed_fit_content_larger__border_box_ltr", "1|M,M|(d=g;pos=a;gtc=fc:50#0,0,40,10(d=b;pos=r;tx=2.2#0,0,40,10)(d=b;pos=r#0,10,40,0))",
    ),
    (
      "blockgrid_block_in_grid_fixed_fit_content_larger__border_box_rtl", "1|M,M|(d=g;dir=r;pos=a;gtc=fc:50#0,0,40,10(d=b;dir=r;pos=r;tx=2.2#0,0,40,10)(d=b;dir=r;pos=r#0,10,40,0))",
    ),
    (
      "blockgrid_block_in_grid_fixed_fit_content_larger__content_box_ltr", "1|M,M|(d=g;bs=c;pos=a;gtc=fc:50#0,0,40,10(d=b;bs=c;pos=r;tx=2.2#0,0,40,10)(d=b;bs=c;pos=r#0,10,40,0))",
    ),
    (
      "blockgrid_block_in_grid_fixed_fit_content_larger__content_box_rtl", "1|M,M|(d=g;dir=r;bs=c;pos=a;gtc=fc:50#0,0,40,10(d=b;dir=r;bs=c;pos=r;tx=2.2#0,0,40,10)(d=b;dir=r;bs=c;pos=r#0,10,40,0))",
    ),
    (
      "blockgrid_block_in_grid_fixed_fit_content_middle__border_box_ltr", "1|M,M|(d=g;pos=a;gtc=fc:30#0,0,30,20(d=b;pos=r;tx=2.2#0,0,30,20)(d=b;pos=r#0,20,30,0))",
    ),
    (
      "blockgrid_block_in_grid_fixed_fit_content_middle__border_box_rtl", "1|M,M|(d=g;dir=r;pos=a;gtc=fc:30#0,0,30,20(d=b;dir=r;pos=r;tx=2.2#0,0,30,20)(d=b;dir=r;pos=r#0,20,30,0))",
    ),
    (
      "blockgrid_block_in_grid_fixed_fit_content_middle__content_box_ltr", "1|M,M|(d=g;bs=c;pos=a;gtc=fc:30#0,0,30,20(d=b;bs=c;pos=r;tx=2.2#0,0,30,20)(d=b;bs=c;pos=r#0,20,30,0))",
    ),
    (
      "blockgrid_block_in_grid_fixed_fit_content_middle__content_box_rtl", "1|M,M|(d=g;dir=r;bs=c;pos=a;gtc=fc:30#0,0,30,20(d=b;dir=r;bs=c;pos=r;tx=2.2#0,0,30,20)(d=b;dir=r;bs=c;pos=r#0,20,30,0))",
    ),
    (
      "blockgrid_block_in_grid_fixed_fit_content_smaller__border_box_ltr", "1|M,M|(d=g;pos=a;gtc=fc:10#0,0,20,20(d=b;pos=r;tx=2.2#0,0,20,20)(d=b;pos=r#0,20,20,0))",
    ),
    (
      "blockgrid_block_in_grid_fixed_fit_content_smaller__border_box_rtl", "1|M,M|(d=g;dir=r;pos=a;gtc=fc:10#0,0,20,20(d=b;dir=r;pos=r;tx=2.2#0,0,20,20)(d=b;dir=r;pos=r#0,20,20,0))",
    ),
    (
      "blockgrid_block_in_grid_fixed_fit_content_smaller__content_box_ltr", "1|M,M|(d=g;bs=c;pos=a;gtc=fc:10#0,0,20,20(d=b;bs=c;pos=r;tx=2.2#0,0,20,20)(d=b;bs=c;pos=r#0,20,20,0))",
    ),
    (
      "blockgrid_block_in_grid_fixed_fit_content_smaller__content_box_rtl", "1|M,M|(d=g;dir=r;bs=c;pos=a;gtc=fc:10#0,0,20,20(d=b;dir=r;bs=c;pos=r;tx=2.2#0,0,20,20)(d=b;dir=r;bs=c;pos=r#0,20,20,0))",
    ),
    (
      "blockgrid_block_in_grid_fixed_larger__border_box_ltr", "1|M,M|(d=g;pos=a;gtc=50#0,0,50,10(d=b;pos=r;tx=2.2#0,0,50,10)(d=b;pos=r#0,10,50,0))",
    ),
    (
      "blockgrid_block_in_grid_fixed_larger__border_box_rtl", "1|M,M|(d=g;dir=r;pos=a;gtc=50#0,0,50,10(d=b;dir=r;pos=r;tx=2.2#0,0,50,10)(d=b;dir=r;pos=r#0,10,50,0))",
    ),
    (
      "blockgrid_block_in_grid_fixed_larger__content_box_ltr", "1|M,M|(d=g;bs=c;pos=a;gtc=50#0,0,50,10(d=b;bs=c;pos=r;tx=2.2#0,0,50,10)(d=b;bs=c;pos=r#0,10,50,0))",
    ),
    (
      "blockgrid_block_in_grid_fixed_larger__content_box_rtl", "1|M,M|(d=g;dir=r;bs=c;pos=a;gtc=50#0,0,50,10(d=b;dir=r;bs=c;pos=r;tx=2.2#0,0,50,10)(d=b;dir=r;bs=c;pos=r#0,10,50,0))",
    ),
    (
      "blockgrid_block_in_grid_fixed_middle__border_box_ltr", "1|M,M|(d=g;pos=a;gtc=30#0,0,30,20(d=b;pos=r;tx=2.2#0,0,30,20)(d=b;pos=r#0,20,30,0))",
    ),
    (
      "blockgrid_block_in_grid_fixed_middle__border_box_rtl", "1|M,M|(d=g;dir=r;pos=a;gtc=30#0,0,30,20(d=b;dir=r;pos=r;tx=2.2#0,0,30,20)(d=b;dir=r;pos=r#0,20,30,0))",
    ),
    (
      "blockgrid_block_in_grid_fixed_middle__content_box_ltr", "1|M,M|(d=g;bs=c;pos=a;gtc=30#0,0,30,20(d=b;bs=c;pos=r;tx=2.2#0,0,30,20)(d=b;bs=c;pos=r#0,20,30,0))",
    ),
    (
      "blockgrid_block_in_grid_fixed_middle__content_box_rtl", "1|M,M|(d=g;dir=r;bs=c;pos=a;gtc=30#0,0,30,20(d=b;dir=r;bs=c;pos=r;tx=2.2#0,0,30,20)(d=b;dir=r;bs=c;pos=r#0,20,30,0))",
    ),
    (
      "blockgrid_block_in_grid_fixed_smaller__border_box_ltr", "1|M,M|(d=g;pos=a;gtc=10#0,0,10,20(d=b;pos=r;tx=2.2#0,0,10,20)(d=b;pos=r#0,20,10,0))",
    ),
    (
      "blockgrid_block_in_grid_fixed_smaller__border_box_rtl", "1|M,M|(d=g;dir=r;pos=a;gtc=10#0,0,10,20(d=b;dir=r;pos=r;tx=2.2#0,0,10,20)(d=b;dir=r;pos=r#0,20,10,0))",
    ),
    (
      "blockgrid_block_in_grid_fixed_smaller__content_box_ltr", "1|M,M|(d=g;bs=c;pos=a;gtc=10#0,0,10,20(d=b;bs=c;pos=r;tx=2.2#0,0,10,20)(d=b;bs=c;pos=r#0,20,10,0))",
    ),
    (
      "blockgrid_block_in_grid_fixed_smaller__content_box_rtl", "1|M,M|(d=g;dir=r;bs=c;pos=a;gtc=10#0,0,10,20(d=b;dir=r;bs=c;pos=r;tx=2.2#0,0,10,20)(d=b;dir=r;bs=c;pos=r#0,20,10,0))",
    ),
    (
      "blockgrid_block_in_grid_fr__border_box_ltr", "1|M,M|(d=g;pos=a;gtc=1fr#0,0,40,10(d=b;pos=r;tx=2.2#0,0,40,10)(d=b;pos=r#0,10,40,0))",
    ),
    (
      "blockgrid_block_in_grid_fr__border_box_rtl", "1|M,M|(d=g;dir=r;pos=a;gtc=1fr#0,0,40,10(d=b;dir=r;pos=r;tx=2.2#0,0,40,10)(d=b;dir=r;pos=r#0,10,40,0))",
    ),
    (
      "blockgrid_block_in_grid_fr__content_box_ltr", "1|M,M|(d=g;bs=c;pos=a;gtc=1fr#0,0,40,10(d=b;bs=c;pos=r;tx=2.2#0,0,40,10)(d=b;bs=c;pos=r#0,10,40,0))",
    ),
    (
      "blockgrid_block_in_grid_fr__content_box_rtl", "1|M,M|(d=g;dir=r;bs=c;pos=a;gtc=1fr#0,0,40,10(d=b;dir=r;bs=c;pos=r;tx=2.2#0,0,40,10)(d=b;dir=r;bs=c;pos=r#0,10,40,0))",
    ),
    (
      "blockgrid_block_in_grid_max_content__border_box_ltr", "1|M,M|(d=g;pos=a;gtc=mn#0,0,20,20(d=b;pos=r;tx=2.2#0,0,20,20)(d=b;pos=r#0,20,20,0))",
    ),
    (
      "blockgrid_block_in_grid_max_content__border_box_rtl", "1|M,M|(d=g;dir=r;pos=a;gtc=mn#0,0,20,20(d=b;dir=r;pos=r;tx=2.2#0,0,20,20)(d=b;dir=r;pos=r#0,20,20,0))",
    ),
    (
      "blockgrid_block_in_grid_max_content__content_box_ltr", "1|M,M|(d=g;bs=c;pos=a;gtc=mn#0,0,20,20(d=b;bs=c;pos=r;tx=2.2#0,0,20,20)(d=b;bs=c;pos=r#0,20,20,0))",
    ),
    (
      "blockgrid_block_in_grid_max_content__content_box_rtl", "1|M,M|(d=g;dir=r;bs=c;pos=a;gtc=mn#0,0,20,20(d=b;dir=r;bs=c;pos=r;tx=2.2#0,0,20,20)(d=b;dir=r;bs=c;pos=r#0,20,20,0))",
    ),
    (
      "blockgrid_block_in_grid_min_content__border_box_ltr", "1|M,M|(d=g;pos=a;gtc=mn#0,0,20,20(d=b;pos=r;tx=2.2#0,0,20,20)(d=b;pos=r#0,20,20,0))",
    ),
    (
      "blockgrid_block_in_grid_min_content__border_box_rtl", "1|M,M|(d=g;dir=r;pos=a;gtc=mn#0,0,20,20(d=b;dir=r;pos=r;tx=2.2#0,0,20,20)(d=b;dir=r;pos=r#0,20,20,0))",
    ),
    (
      "blockgrid_block_in_grid_min_content__content_box_ltr", "1|M,M|(d=g;bs=c;pos=a;gtc=mn#0,0,20,20(d=b;bs=c;pos=r;tx=2.2#0,0,20,20)(d=b;bs=c;pos=r#0,20,20,0))",
    ),
    (
      "blockgrid_block_in_grid_min_content__content_box_rtl", "1|M,M|(d=g;dir=r;bs=c;pos=a;gtc=mn#0,0,20,20(d=b;dir=r;bs=c;pos=r;tx=2.2#0,0,20,20)(d=b;dir=r;bs=c;pos=r#0,20,20,0))",
    ),
    (
      "blockgrid_grid_in_block__border_box_ltr", "1|M,M|(d=b;pos=a;w=200#0,0,200,70(d=g;pos=r#0,0,200,50(pos=r;w=50;h=50#0,0,50,50))(d=b;pos=r;w=50;h=20#0,50,50,20))",
    ),
    (
      "blockgrid_grid_in_block__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=200#0,0,200,70(d=g;dir=r;pos=r#0,0,200,50(dir=r;pos=r;w=50;h=50#150,0,50,50))(d=b;dir=r;pos=r;w=50;h=20#150,50,50,20))",
    ),
    (
      "blockgrid_grid_in_block__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=200#0,0,200,70(d=g;bs=c;pos=r#0,0,200,50(bs=c;pos=r;w=50;h=50#0,0,50,50))(d=b;bs=c;pos=r;w=50;h=20#0,50,50,20))",
    ),
    (
      "blockgrid_grid_in_block__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=200#0,0,200,70(d=g;dir=r;bs=c;pos=r#0,0,200,50(dir=r;bs=c;pos=r;w=50;h=50#150,0,50,50))(d=b;dir=r;bs=c;pos=r;w=50;h=20#150,50,50,20))",
    ),
    (
      "blockgrid_margin_y_collapse_through_blocked_by_grid__border_box_ltr", "1|M,M|(d=b;pos=a;w=50#0,0,50,40(d=b;pos=r;h=10;mb=10#0,0,50,10)(d=g;pos=r;mt=10;mb=10#0,20,50,0)(d=b;pos=r;h=10;mt=10#0,30,50,10))",
    ),
    (
      "blockgrid_margin_y_collapse_through_blocked_by_grid__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,40(d=b;dir=r;pos=r;h=10;mb=10#0,0,50,10)(d=g;dir=r;pos=r;mt=10;mb=10#0,20,50,0)(d=b;dir=r;pos=r;h=10;mt=10#0,30,50,10))",
    ),
    (
      "blockgrid_margin_y_collapse_through_blocked_by_grid__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,40(d=b;bs=c;pos=r;h=10;mb=10#0,0,50,10)(d=g;bs=c;pos=r;mt=10;mb=10#0,20,50,0)(d=b;bs=c;pos=r;h=10;mt=10#0,30,50,10))",
    ),
    (
      "blockgrid_margin_y_collapse_through_blocked_by_grid__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,40(d=b;dir=r;bs=c;pos=r;h=10;mb=10#0,0,50,10)(d=g;dir=r;bs=c;pos=r;mt=10;mb=10#0,20,50,0)(d=b;dir=r;bs=c;pos=r;h=10;mt=10#0,30,50,10))",
    ),
    (
      "blockgrid_margin_y_first_child_collapse_blocked_by_grid__border_box_ltr",
      "1|M,M|(d=b;pos=a;w=50#0,0,50,30(d=g;pos=r;mt=10#0,10,50,20(d=b;pos=r;mt=10#0,10,50,10(pos=r;h=10#0,0,50,10))))",
    ),
    (
      "blockgrid_margin_y_first_child_collapse_blocked_by_grid__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,30(d=g;dir=r;pos=r;mt=10#0,10,50,20(d=b;dir=r;pos=r;mt=10#0,10,50,10(dir=r;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "blockgrid_margin_y_first_child_collapse_blocked_by_grid__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,30(d=g;bs=c;pos=r;mt=10#0,10,50,20(d=b;bs=c;pos=r;mt=10#0,10,50,10(bs=c;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "blockgrid_margin_y_first_child_collapse_blocked_by_grid__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,30(d=g;dir=r;bs=c;pos=r;mt=10#0,10,50,20(d=b;dir=r;bs=c;pos=r;mt=10#0,10,50,10(dir=r;bs=c;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "blockgrid_margin_y_last_child_collapse_blocked_by_grid__border_box_ltr", "1|M,M|(d=b;pos=a;w=50#0,0,50,30(d=g;pos=r;mb=10#0,0,50,20(d=b;pos=r;mb=10#0,0,50,10(pos=r;h=10#0,0,50,10))))",
    ),
    (
      "blockgrid_margin_y_last_child_collapse_blocked_by_grid__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,30(d=g;dir=r;pos=r;mb=10#0,0,50,20(d=b;dir=r;pos=r;mb=10#0,0,50,10(dir=r;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "blockgrid_margin_y_last_child_collapse_blocked_by_grid__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,30(d=g;bs=c;pos=r;mb=10#0,0,50,20(d=b;bs=c;pos=r;mb=10#0,0,50,10(bs=c;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "blockgrid_margin_y_last_child_collapse_blocked_by_grid__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,30(d=g;dir=r;bs=c;pos=r;mb=10#0,0,50,20(d=b;dir=r;bs=c;pos=r;mb=10#0,0,50,10(dir=r;bs=c;pos=r;h=10#0,0,50,10))))",
    ),
  ])
}
