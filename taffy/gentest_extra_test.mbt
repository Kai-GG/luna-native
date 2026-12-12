// Generated from upstream Taffy XML Gentest fixtures (BlockFlex + Leaf + Contain, MIT License).

///|
test "gentest/blockflex/part_1" {
  run_gentest_suite([
    (
      "blockflex_baseline_overflow_hidden_clamp__border_box_ltr", "1|M,M|(pos=a;w=200;h=120;ai=b#0,0,200,120(d=b;pos=r;w=40;pb=20#0,50,40,50(d=b;ox=h;oy=h;sb=15;pos=r;w=30;h=30#0,0,30,30,0,10(pos=r;w=30#0,0,30,40(pos=r;w=10;h=40#0,0,10,40))))(d=b;pos=r;w=40;h=80#40,0,40,80))",
    ),
    (
      "blockflex_baseline_overflow_hidden_clamp__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=120;ai=b#0,0,200,120(d=b;dir=r;pos=r;w=40;pb=20#160,50,40,50(d=b;dir=r;ox=h;oy=h;sb=15;pos=r;w=30;h=30#10,0,30,30,0,10(dir=r;pos=r;w=30#0,0,30,40(dir=r;pos=r;w=10;h=40#20,0,10,40))))(d=b;dir=r;pos=r;w=40;h=80#120,0,40,80))",
    ),
    (
      "blockflex_baseline_overflow_hidden_clamp__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=120;ai=b#0,0,200,120(d=b;bs=c;pos=r;w=40;pb=20#0,50,40,50(d=b;bs=c;ox=h;oy=h;sb=15;pos=r;w=30;h=30#0,0,30,30,0,10(bs=c;pos=r;w=30#0,0,30,40(bs=c;pos=r;w=10;h=40#0,0,10,40))))(d=b;bs=c;pos=r;w=40;h=80#40,0,40,80))",
    ),
    (
      "blockflex_baseline_overflow_hidden_clamp__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=120;ai=b#0,0,200,120(d=b;dir=r;bs=c;pos=r;w=40;pb=20#160,50,40,50(d=b;dir=r;bs=c;ox=h;oy=h;sb=15;pos=r;w=30;h=30#10,0,30,30,0,10(dir=r;bs=c;pos=r;w=30#0,0,30,40(dir=r;bs=c;pos=r;w=10;h=40#20,0,10,40))))(d=b;dir=r;bs=c;pos=r;w=40;h=80#120,0,40,80))",
    ),
    (
      "blockflex_block_in_flex_column__border_box_ltr", "1|M,M|(pos=a;w=200;h=50;fd=c#0,0,200,50(d=b;pos=r#0,0,200,0)(d=b;pos=r;w=50#0,0,50,0))",
    ),
    (
      "blockflex_block_in_flex_column__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=50;fd=c#0,0,200,50(d=b;dir=r;pos=r#0,0,200,0)(d=b;dir=r;pos=r;w=50#150,0,50,0))",
    ),
    (
      "blockflex_block_in_flex_column__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=50;fd=c#0,0,200,50(d=b;bs=c;pos=r#0,0,200,0)(d=b;bs=c;pos=r;w=50#0,0,50,0))",
    ),
    (
      "blockflex_block_in_flex_column__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=50;fd=c#0,0,200,50(d=b;dir=r;bs=c;pos=r#0,0,200,0)(d=b;dir=r;bs=c;pos=r;w=50#150,0,50,0))",
    ),
    (
      "blockflex_block_in_flex_row__border_box_ltr", "1|M,M|(pos=a;w=200;h=50#0,0,200,50(d=b;pos=r#0,0,0,50)(d=b;pos=r;w=50#0,0,50,50))",
    ),
    (
      "blockflex_block_in_flex_row__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=50#0,0,200,50(d=b;dir=r;pos=r#200,0,0,50)(d=b;dir=r;pos=r;w=50#150,0,50,50))",
    ),
    (
      "blockflex_block_in_flex_row__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=50#0,0,200,50(d=b;bs=c;pos=r#0,0,0,50)(d=b;bs=c;pos=r;w=50#0,0,50,50))",
    ),
    (
      "blockflex_block_in_flex_row__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=50#0,0,200,50(d=b;dir=r;bs=c;pos=r#200,0,0,50)(d=b;dir=r;bs=c;pos=r;w=50#150,0,50,50))",
    ),
    (
      "blockflex_flex_in_block__border_box_ltr", "1|M,M|(d=b;pos=a;w=200#0,0,200,70(pos=r#0,0,200,50(pos=r;w=50;h=50#0,0,50,50))(d=b;pos=r;w=50;h=20#0,50,50,20))",
    ),
    (
      "blockflex_flex_in_block__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=200#0,0,200,70(dir=r;pos=r#0,0,200,50(dir=r;pos=r;w=50;h=50#150,0,50,50))(d=b;dir=r;pos=r;w=50;h=20#150,50,50,20))",
    ),
    (
      "blockflex_flex_in_block__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=200#0,0,200,70(bs=c;pos=r#0,0,200,50(bs=c;pos=r;w=50;h=50#0,0,50,50))(d=b;bs=c;pos=r;w=50;h=20#0,50,50,20))",
    ),
    (
      "blockflex_flex_in_block__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=200#0,0,200,70(dir=r;bs=c;pos=r#0,0,200,50(dir=r;bs=c;pos=r;w=50;h=50#150,0,50,50))(d=b;dir=r;bs=c;pos=r;w=50;h=20#150,50,50,20))",
    ),
    (
      "blockflex_indefinite_percentage_flex_basis__border_box_ltr", "1|M,M|(d=b;pos=a;w=100#0,0,100,500(pos=r;fd=c#0,0,100,100(d=b;pos=r;h=100;fb=0%;mh=0;fg=1#0,0,100,100(d=b;pos=r;h=100#0,0,100,100)(d=b;pos=r;h=100%#0,100,100,0)))(pos=r;fd=c#0,100,100,200(d=b;pos=r;h=200;mh=0;fg=1#0,0,100,200(d=b;pos=r;h=100#0,0,100,100)(d=b;pos=r;h=100%#0,100,100,200)))(pos=r;h=200;fd=c#0,300,100,200(d=b;pos=r;h=100;fb=0%;mh=0;fg=1#0,0,100,200(d=b;pos=r;h=100#0,0,100,100)(d=b;pos=r;h=100%#0,100,100,200))))",
    ),
    (
      "blockflex_indefinite_percentage_flex_basis__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=100#0,0,100,500(dir=r;pos=r;fd=c#0,0,100,100(d=b;dir=r;pos=r;h=100;fb=0%;mh=0;fg=1#0,0,100,100(d=b;dir=r;pos=r;h=100#0,0,100,100)(d=b;dir=r;pos=r;h=100%#0,100,100,0)))(dir=r;pos=r;fd=c#0,100,100,200(d=b;dir=r;pos=r;h=200;mh=0;fg=1#0,0,100,200(d=b;dir=r;pos=r;h=100#0,0,100,100)(d=b;dir=r;pos=r;h=100%#0,100,100,200)))(dir=r;pos=r;h=200;fd=c#0,300,100,200(d=b;dir=r;pos=r;h=100;fb=0%;mh=0;fg=1#0,0,100,200(d=b;dir=r;pos=r;h=100#0,0,100,100)(d=b;dir=r;pos=r;h=100%#0,100,100,200))))",
    ),
    (
      "blockflex_indefinite_percentage_flex_basis__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=100#0,0,100,500(bs=c;pos=r;fd=c#0,0,100,100(d=b;bs=c;pos=r;h=100;fb=0%;mh=0;fg=1#0,0,100,100(d=b;bs=c;pos=r;h=100#0,0,100,100)(d=b;bs=c;pos=r;h=100%#0,100,100,0)))(bs=c;pos=r;fd=c#0,100,100,200(d=b;bs=c;pos=r;h=200;mh=0;fg=1#0,0,100,200(d=b;bs=c;pos=r;h=100#0,0,100,100)(d=b;bs=c;pos=r;h=100%#0,100,100,200)))(bs=c;pos=r;h=200;fd=c#0,300,100,200(d=b;bs=c;pos=r;h=100;fb=0%;mh=0;fg=1#0,0,100,200(d=b;bs=c;pos=r;h=100#0,0,100,100)(d=b;bs=c;pos=r;h=100%#0,100,100,200))))",
    ),
    (
      "blockflex_indefinite_percentage_flex_basis__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=100#0,0,100,500(dir=r;bs=c;pos=r;fd=c#0,0,100,100(d=b;dir=r;bs=c;pos=r;h=100;fb=0%;mh=0;fg=1#0,0,100,100(d=b;dir=r;bs=c;pos=r;h=100#0,0,100,100)(d=b;dir=r;bs=c;pos=r;h=100%#0,100,100,0)))(dir=r;bs=c;pos=r;fd=c#0,100,100,200(d=b;dir=r;bs=c;pos=r;h=200;mh=0;fg=1#0,0,100,200(d=b;dir=r;bs=c;pos=r;h=100#0,0,100,100)(d=b;dir=r;bs=c;pos=r;h=100%#0,100,100,200)))(dir=r;bs=c;pos=r;h=200;fd=c#0,300,100,200(d=b;dir=r;bs=c;pos=r;h=100;fb=0%;mh=0;fg=1#0,0,100,200(d=b;dir=r;bs=c;pos=r;h=100#0,0,100,100)(d=b;dir=r;bs=c;pos=r;h=100%#0,100,100,200))))",
    ),
    (
      "blockflex_margin_y_collapse_through_blocked_by_flex__border_box_ltr", "1|M,M|(d=b;pos=a;w=50#0,0,50,40(d=b;pos=r;h=10;mb=10#0,0,50,10)(pos=r;mt=10;mb=10#0,20,50,0)(d=b;pos=r;h=10;mt=10#0,30,50,10))",
    ),
    (
      "blockflex_margin_y_collapse_through_blocked_by_flex__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,40(d=b;dir=r;pos=r;h=10;mb=10#0,0,50,10)(dir=r;pos=r;mt=10;mb=10#0,20,50,0)(d=b;dir=r;pos=r;h=10;mt=10#0,30,50,10))",
    ),
    (
      "blockflex_margin_y_collapse_through_blocked_by_flex__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,40(d=b;bs=c;pos=r;h=10;mb=10#0,0,50,10)(bs=c;pos=r;mt=10;mb=10#0,20,50,0)(d=b;bs=c;pos=r;h=10;mt=10#0,30,50,10))",
    ),
    (
      "blockflex_margin_y_collapse_through_blocked_by_flex__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,40(d=b;dir=r;bs=c;pos=r;h=10;mb=10#0,0,50,10)(dir=r;bs=c;pos=r;mt=10;mb=10#0,20,50,0)(d=b;dir=r;bs=c;pos=r;h=10;mt=10#0,30,50,10))",
    ),
    (
      "blockflex_margin_y_first_child_collapse_blocked_by_flex__border_box_ltr",
      "1|M,M|(d=b;pos=a;w=50#0,0,50,30(pos=r;mt=10#0,10,50,20(d=b;pos=r;mt=10#0,10,0,10(pos=r;h=10#0,0,0,10))))",
    ),
    (
      "blockflex_margin_y_first_child_collapse_blocked_by_flex__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,30(dir=r;pos=r;mt=10#0,10,50,20(d=b;dir=r;pos=r;mt=10#50,10,0,10(dir=r;pos=r;h=10#0,0,0,10))))",
    ),
    (
      "blockflex_margin_y_first_child_collapse_blocked_by_flex__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,30(bs=c;pos=r;mt=10#0,10,50,20(d=b;bs=c;pos=r;mt=10#0,10,0,10(bs=c;pos=r;h=10#0,0,0,10))))",
    ),
    (
      "blockflex_margin_y_first_child_collapse_blocked_by_flex__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,30(dir=r;bs=c;pos=r;mt=10#0,10,50,20(d=b;dir=r;bs=c;pos=r;mt=10#50,10,0,10(dir=r;bs=c;pos=r;h=10#0,0,0,10))))",
    ),
    (
      "blockflex_margin_y_last_child_collapse_blocked_by_flex__border_box_ltr", "1|M,M|(d=b;pos=a;w=50#0,0,50,30(pos=r;mb=10#0,0,50,20(d=b;pos=r;mb=10#0,0,0,10(pos=r;h=10#0,0,0,10))))",
    ),
    (
      "blockflex_margin_y_last_child_collapse_blocked_by_flex__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,30(dir=r;pos=r;mb=10#0,0,50,20(d=b;dir=r;pos=r;mb=10#50,0,0,10(dir=r;pos=r;h=10#0,0,0,10))))",
    ),
    (
      "blockflex_margin_y_last_child_collapse_blocked_by_flex__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,30(bs=c;pos=r;mb=10#0,0,50,20(d=b;bs=c;pos=r;mb=10#0,0,0,10(bs=c;pos=r;h=10#0,0,0,10))))",
    ),
    (
      "blockflex_margin_y_last_child_collapse_blocked_by_flex__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,30(dir=r;bs=c;pos=r;mb=10#0,0,50,20(d=b;dir=r;bs=c;pos=r;mb=10#50,0,0,10(dir=r;bs=c;pos=r;h=10#0,0,0,10))))",
    ),
    (
      "blockflex_min_content_ignores_own_height_as_percentage_basis__border_box_ltr",
      "1|M,M|(pos=a;w=100;fd=c#0,0,100,100(d=b;pos=r;h=200;fb=100#0,0,100,100(d=b;pos=r;h=100%#0,0,100,100)))",
    ),
    (
      "blockflex_min_content_ignores_own_height_as_percentage_basis__border_box_rtl",
      "1|M,M|(dir=r;pos=a;w=100;fd=c#0,0,100,100(d=b;dir=r;pos=r;h=200;fb=100#0,0,100,100(d=b;dir=r;pos=r;h=100%#0,0,100,100)))",
    ),
    (
      "blockflex_min_content_ignores_own_height_as_percentage_basis__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=100;fd=c#0,0,100,100(d=b;bs=c;pos=r;h=200;fb=100#0,0,100,100(d=b;bs=c;pos=r;h=100%#0,0,100,100)))",
    ),
    (
      "blockflex_min_content_ignores_own_height_as_percentage_basis__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=100;fd=c#0,0,100,100(d=b;dir=r;bs=c;pos=r;h=200;fb=100#0,0,100,100(d=b;dir=r;bs=c;pos=r;h=100%#0,0,100,100)))",
    ),
    (
      "blockflex_overflow_hidden__border_box_ltr", "1|M,M|(pos=a;w=20;h=50#0,0,20,50(d=b;ox=h;oy=h;sb=15;pos=r;fg=1;tx=4.2#0,0,0,50,40,0)(d=b;pos=r;fg=1;tx=4.2#0,0,40,50))",
    ),
    (
      "blockflex_overflow_hidden__border_box_rtl", "1|M,M|(dir=r;pos=a;w=20;h=50#0,0,20,50(d=b;dir=r;ox=h;oy=h;sb=15;pos=r;fg=1;tx=4.2#20,0,0,50,40,0)(d=b;dir=r;pos=r;fg=1;tx=4.2#-20,0,40,50))",
    ),
    (
      "blockflex_overflow_hidden__content_box_ltr", "1|M,M|(bs=c;pos=a;w=20;h=50#0,0,20,50(d=b;bs=c;ox=h;oy=h;sb=15;pos=r;fg=1;tx=4.2#0,0,0,50,40,0)(d=b;bs=c;pos=r;fg=1;tx=4.2#0,0,40,50))",
    ),
    (
      "blockflex_overflow_hidden__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=20;h=50#0,0,20,50(d=b;dir=r;bs=c;ox=h;oy=h;sb=15;pos=r;fg=1;tx=4.2#20,0,0,50,40,0)(d=b;dir=r;bs=c;pos=r;fg=1;tx=4.2#-20,0,40,50))",
    ),
    (
      "blockflex_percentage_height_in_auto_height_flex_item__border_box_ltr", "1|M,M|(pos=a;w=100#0,0,100,50(d=b;pos=r;w=50;mh=0#0,0,50,50(d=b;pos=r;h=50%#0,0,50,25(d=b;pos=r;w=50;h=50#0,0,50,50))))",
    ),
    (
      "blockflex_percentage_height_in_auto_height_flex_item__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100#0,0,100,50(d=b;dir=r;pos=r;w=50;mh=0#50,0,50,50(d=b;dir=r;pos=r;h=50%#0,0,50,25(d=b;dir=r;pos=r;w=50;h=50#0,0,50,50))))",
    ),
    (
      "blockflex_percentage_height_in_auto_height_flex_item__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100#0,0,100,50(d=b;bs=c;pos=r;w=50;mh=0#0,0,50,50(d=b;bs=c;pos=r;h=50%#0,0,50,25(d=b;bs=c;pos=r;w=50;h=50#0,0,50,50))))",
    ),
    (
      "blockflex_percentage_height_in_auto_height_flex_item__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100#0,0,100,50(d=b;dir=r;bs=c;pos=r;w=50;mh=0#50,0,50,50(d=b;dir=r;bs=c;pos=r;h=50%#0,0,50,25(d=b;dir=r;bs=c;pos=r;w=50;h=50#0,0,50,50))))",
    ),
    (
      "blockflex_percentage_height_in_stretched_flex_item__border_box_ltr", "1|M,M|(pos=a;w=100;h=100#0,0,100,100(d=b;pos=r;w=50#0,0,50,100(d=b;pos=r;h=50%#0,0,50,50)))",
    ),
    (
      "blockflex_percentage_height_in_stretched_flex_item__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100#0,0,100,100(d=b;dir=r;pos=r;w=50#50,0,50,100(d=b;dir=r;pos=r;h=50%#0,0,50,50)))",
    ),
    (
      "blockflex_percentage_height_in_stretched_flex_item__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100#0,0,100,100(d=b;bs=c;pos=r;w=50#0,0,50,100(d=b;bs=c;pos=r;h=50%#0,0,50,50)))",
    ),
    (
      "blockflex_percentage_height_in_stretched_flex_item__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(d=b;dir=r;bs=c;pos=r;w=50#50,0,50,100(d=b;dir=r;bs=c;pos=r;h=50%#0,0,50,50)))",
    ),
    (
      "blockflex_percentage_height_in_unstretched_flex_item__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;ai=fs#0,0,100,100(d=b;pos=r;w=50#0,0,50,20(d=b;pos=r;h=50%#0,0,50,20(d=b;pos=r;w=20;h=20#0,0,20,20))))",
    ),
    (
      "blockflex_percentage_height_in_unstretched_flex_item__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;ai=fs#0,0,100,100(d=b;dir=r;pos=r;w=50#50,0,50,20(d=b;dir=r;pos=r;h=50%#0,0,50,20(d=b;dir=r;pos=r;w=20;h=20#30,0,20,20))))",
    ),
    (
      "blockflex_percentage_height_in_unstretched_flex_item__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;ai=fs#0,0,100,100(d=b;bs=c;pos=r;w=50#0,0,50,20(d=b;bs=c;pos=r;h=50%#0,0,50,20(d=b;bs=c;pos=r;w=20;h=20#0,0,20,20))))",
    ),
    (
      "blockflex_percentage_height_in_unstretched_flex_item__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;ai=fs#0,0,100,100(d=b;dir=r;bs=c;pos=r;w=50#50,0,50,20(d=b;dir=r;bs=c;pos=r;h=50%#0,0,50,20(d=b;dir=r;bs=c;pos=r;w=20;h=20#30,0,20,20))))",
    ),
  ])
}

///|
test "gentest/leaf/part_1" {
  run_gentest_suite([
    (
      "leaf_overflow_scrollbars_affect_available_space_x_axis__border_box_ltr", "1|M,M|(ox=s;sb=15;pos=a;w=45;h=45;tx=21#0,0,45,45,165,0)",
    ),
    (
      "leaf_overflow_scrollbars_affect_available_space_x_axis__border_box_rtl", "1|M,M|(dir=r;ox=s;sb=15;pos=a;w=45;h=45;tx=21#0,0,45,45,165,0)",
    ),
    (
      "leaf_overflow_scrollbars_affect_available_space_x_axis__content_box_ltr",
      "1|M,M|(bs=c;ox=s;sb=15;pos=a;w=45;h=45;tx=21#0,0,45,45,165,0)",
    ),
    (
      "leaf_overflow_scrollbars_affect_available_space_x_axis__content_box_rtl",
      "1|M,M|(dir=r;bs=c;ox=s;sb=15;pos=a;w=45;h=45;tx=21#0,0,45,45,165,0)",
    ),
    (
      "leaf_overflow_scrollbars_affect_available_space_y_axis__border_box_ltr", "1|M,M|(oy=s;sb=15;pos=a;w=45;h=45;tx=21#0,0,45,45,180,0)",
    ),
    (
      "leaf_overflow_scrollbars_affect_available_space_y_axis__border_box_rtl", "1|M,M|(dir=r;oy=s;sb=15;pos=a;w=45;h=45;tx=21#0,0,45,45,180,0)",
    ),
    (
      "leaf_overflow_scrollbars_affect_available_space_y_axis__content_box_ltr",
      "1|M,M|(bs=c;oy=s;sb=15;pos=a;w=45;h=45;tx=21#0,0,45,45,180,0)",
    ),
    (
      "leaf_overflow_scrollbars_affect_available_space_y_axis__content_box_rtl",
      "1|M,M|(dir=r;bs=c;oy=s;sb=15;pos=a;w=45;h=45;tx=21#0,0,45,45,180,0)",
    ),
    (
      "leaf_overflow_scrollbars_overridden_by_available_space__border_box_ltr", "1|M,M|(pos=a;w=2;h=4#0,0,2,4(ox=s;oy=s;sb=15;pos=r;fg=1#0,0,2,4,0,0))",
    ),
    (
      "leaf_overflow_scrollbars_overridden_by_available_space__border_box_rtl", "1|M,M|(dir=r;pos=a;w=2;h=4#0,0,2,4(dir=r;ox=s;oy=s;sb=15;pos=r;fg=1#0,0,2,4,0,0))",
    ),
    (
      "leaf_overflow_scrollbars_overridden_by_available_space__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=2;h=4#0,0,2,4(bs=c;ox=s;oy=s;sb=15;pos=r;fg=1#0,0,2,4,0,0))",
    ),
    (
      "leaf_overflow_scrollbars_overridden_by_available_space__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=2;h=4#0,0,2,4(dir=r;bs=c;ox=s;oy=s;sb=15;pos=r;fg=1#0,0,2,4,0,0))",
    ),
    (
      "leaf_overflow_scrollbars_overridden_by_max_size__border_box_ltr", "1|M,M|(ox=s;oy=s;sb=15;pos=a;xw=2;xh=4#0,0,2,4,0,0)",
    ),
    (
      "leaf_overflow_scrollbars_overridden_by_max_size__border_box_rtl", "1|M,M|(dir=r;ox=s;oy=s;sb=15;pos=a;xw=2;xh=4#0,0,2,4,0,0)",
    ),
    (
      "leaf_overflow_scrollbars_overridden_by_max_size__content_box_ltr", "1|M,M|(bs=c;ox=s;oy=s;sb=15;pos=a;xw=2;xh=4#0,0,2,4,0,0)",
    ),
    (
      "leaf_overflow_scrollbars_overridden_by_max_size__content_box_rtl", "1|M,M|(dir=r;bs=c;ox=s;oy=s;sb=15;pos=a;xw=2;xh=4#0,0,2,4,0,0)",
    ),
    (
      "leaf_overflow_scrollbars_overridden_by_size__border_box_ltr", "1|M,M|(ox=s;oy=s;sb=15;pos=a;w=2;h=4#0,0,2,4,0,0)",
    ),
    (
      "leaf_overflow_scrollbars_overridden_by_size__border_box_rtl", "1|M,M|(dir=r;ox=s;oy=s;sb=15;pos=a;w=2;h=4#0,0,2,4,0,0)",
    ),
    (
      "leaf_overflow_scrollbars_overridden_by_size__content_box_ltr", "1|M,M|(bs=c;ox=s;oy=s;sb=15;pos=a;w=2;h=4#0,0,2,4,0,0)",
    ),
    (
      "leaf_overflow_scrollbars_overridden_by_size__content_box_rtl", "1|M,M|(dir=r;bs=c;ox=s;oy=s;sb=15;pos=a;w=2;h=4#0,0,2,4,0,0)",
    ),
    (
      "leaf_overflow_scrollbars_take_up_space_both_axis__border_box_ltr", "1|M,M|(ox=s;oy=s;sb=15;pos=a;tx=2#0,0,35,25,0,0)",
    ),
    (
      "leaf_overflow_scrollbars_take_up_space_both_axis__border_box_rtl", "1|M,M|(dir=r;ox=s;oy=s;sb=15;pos=a;tx=2#0,0,35,25,0,0)",
    ),
    (
      "leaf_overflow_scrollbars_take_up_space_both_axis__content_box_ltr", "1|M,M|(bs=c;ox=s;oy=s;sb=15;pos=a;tx=2#0,0,35,25,0,0)",
    ),
    (
      "leaf_overflow_scrollbars_take_up_space_both_axis__content_box_rtl", "1|M,M|(dir=r;bs=c;ox=s;oy=s;sb=15;pos=a;tx=2#0,0,35,25,0,0)",
    ),
    (
      "leaf_overflow_scrollbars_take_up_space_x_axis__border_box_ltr", "1|M,M|(ox=s;sb=15;pos=a;tx=2#0,0,20,25,0,0)",
    ),
    (
      "leaf_overflow_scrollbars_take_up_space_x_axis__border_box_rtl", "1|M,M|(dir=r;ox=s;sb=15;pos=a;tx=2#0,0,20,25,0,0)",
    ),
    (
      "leaf_overflow_scrollbars_take_up_space_x_axis__content_box_ltr", "1|M,M|(bs=c;ox=s;sb=15;pos=a;tx=2#0,0,20,25,0,0)",
    ),
    (
      "leaf_overflow_scrollbars_take_up_space_x_axis__content_box_rtl", "1|M,M|(dir=r;bs=c;ox=s;sb=15;pos=a;tx=2#0,0,20,25,0,0)",
    ),
    (
      "leaf_overflow_scrollbars_take_up_space_y_axis__border_box_ltr", "1|M,M|(oy=s;sb=15;pos=a;tx=2#0,0,35,10,0,0)",
    ),
    (
      "leaf_overflow_scrollbars_take_up_space_y_axis__border_box_rtl", "1|M,M|(dir=r;oy=s;sb=15;pos=a;tx=2#0,0,35,10,0,0)",
    ),
    (
      "leaf_overflow_scrollbars_take_up_space_y_axis__content_box_ltr", "1|M,M|(bs=c;oy=s;sb=15;pos=a;tx=2#0,0,35,10,0,0)",
    ),
    (
      "leaf_overflow_scrollbars_take_up_space_y_axis__content_box_rtl", "1|M,M|(dir=r;bs=c;oy=s;sb=15;pos=a;tx=2#0,0,35,10,0,0)",
    ),
    (
      "leaf_padding_border_overrides_max_size__border_box_ltr", "1|M,M|(pos=a;xw=12;xh=12;pt=2;pr=4;pb=6;pl=8;bt=1;br=3;bb=5;bl=7#0,0,22,14)",
    ),
    (
      "leaf_padding_border_overrides_max_size__border_box_rtl", "1|M,M|(dir=r;pos=a;xw=12;xh=12;pt=2;pr=4;pb=6;pl=8;bt=1;br=3;bb=5;bl=7#0,0,22,14)",
    ),
    (
      "leaf_padding_border_overrides_max_size__content_box_ltr", "1|M,M|(bs=c;pos=a;xw=12;xh=12;pt=2;pr=4;pb=6;pl=8;bt=1;br=3;bb=5;bl=7#0,0,22,14)",
    ),
    (
      "leaf_padding_border_overrides_max_size__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;xw=12;xh=12;pt=2;pr=4;pb=6;pl=8;bt=1;br=3;bb=5;bl=7#0,0,22,14)",
    ),
    (
      "leaf_padding_border_overrides_min_size__border_box_ltr", "1|M,M|(pos=a;mw=0;mh=0;pt=2;pr=4;pb=6;pl=8;bt=1;br=3;bb=5;bl=7#0,0,22,14)",
    ),
    (
      "leaf_padding_border_overrides_min_size__border_box_rtl", "1|M,M|(dir=r;pos=a;mw=0;mh=0;pt=2;pr=4;pb=6;pl=8;bt=1;br=3;bb=5;bl=7#0,0,22,14)",
    ),
    (
      "leaf_padding_border_overrides_min_size__content_box_ltr", "1|M,M|(bs=c;pos=a;mw=0;mh=0;pt=2;pr=4;pb=6;pl=8;bt=1;br=3;bb=5;bl=7#0,0,22,14)",
    ),
    (
      "leaf_padding_border_overrides_min_size__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;mw=0;mh=0;pt=2;pr=4;pb=6;pl=8;bt=1;br=3;bb=5;bl=7#0,0,22,14)",
    ),
    (
      "leaf_padding_border_overrides_size__border_box_ltr", "1|M,M|(pos=a;w=12;h=12;pt=2;pr=4;pb=6;pl=8;bt=1;br=3;bb=5;bl=7#0,0,22,14)",
    ),
    (
      "leaf_padding_border_overrides_size__border_box_rtl", "1|M,M|(dir=r;pos=a;w=12;h=12;pt=2;pr=4;pb=6;pl=8;bt=1;br=3;bb=5;bl=7#0,0,22,14)",
    ),
    (
      "leaf_padding_border_overrides_size__content_box_ltr", "1|M,M|(bs=c;pos=a;w=12;h=12;pt=2;pr=4;pb=6;pl=8;bt=1;br=3;bb=5;bl=7#0,0,34,26)",
    ),
    (
      "leaf_padding_border_overrides_size__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=12;h=12;pt=2;pr=4;pb=6;pl=8;bt=1;br=3;bb=5;bl=7#0,0,34,26)",
    ),
    (
      "leaf_root_shrink_to_fit_excludes_margin__border_box_ltr", "1|100,M|(pos=r;ml=20;tx=2.2.2.2.2.2.2.2.2.2#20,0,80,30)",
    ),
    (
      "leaf_root_shrink_to_fit_excludes_margin__border_box_rtl", "1|100,M|(dir=r;pos=r;ml=20;tx=2.2.2.2.2.2.2.2.2.2#20,0,80,30)",
    ),
    (
      "leaf_root_shrink_to_fit_excludes_margin__content_box_ltr", "1|100,M|(bs=c;pos=r;ml=20;tx=2.2.2.2.2.2.2.2.2.2#20,0,80,30)",
    ),
    (
      "leaf_root_shrink_to_fit_excludes_margin__content_box_rtl", "1|100,M|(dir=r;bs=c;pos=r;ml=20;tx=2.2.2.2.2.2.2.2.2.2#20,0,80,30)",
    ),
    (
      "leaf_with_content_and_border__border_box_ltr", "1|M,M|(pos=a;bt=2;br=4;bb=6;bl=8;tx=4#0,0,52,18)",
    ),
    (
      "leaf_with_content_and_border__border_box_rtl", "1|M,M|(dir=r;pos=a;bt=2;br=4;bb=6;bl=8;tx=4#0,0,52,18)",
    ),
    (
      "leaf_with_content_and_border__content_box_ltr", "1|M,M|(bs=c;pos=a;bt=2;br=4;bb=6;bl=8;tx=4#0,0,52,18)",
    ),
    (
      "leaf_with_content_and_border__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;bt=2;br=4;bb=6;bl=8;tx=4#0,0,52,18)",
    ),
    (
      "leaf_with_content_and_padding__border_box_ltr", "1|M,M|(pos=a;pt=2;pr=4;pb=6;pl=8;tx=4#0,0,52,18)",
    ),
    (
      "leaf_with_content_and_padding__border_box_rtl", "1|M,M|(dir=r;pos=a;pt=2;pr=4;pb=6;pl=8;tx=4#0,0,52,18)",
    ),
    (
      "leaf_with_content_and_padding__content_box_ltr", "1|M,M|(bs=c;pos=a;pt=2;pr=4;pb=6;pl=8;tx=4#0,0,52,18)",
    ),
    (
      "leaf_with_content_and_padding__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;pt=2;pr=4;pb=6;pl=8;tx=4#0,0,52,18)",
    ),
    (
      "leaf_with_content_and_padding_border__border_box_ltr", "1|M,M|(pos=a;pt=2;pr=4;pb=6;pl=8;bt=1;br=3;bb=5;bl=7;tx=4#0,0,62,24)",
    ),
    (
      "leaf_with_content_and_padding_border__border_box_rtl", "1|M,M|(dir=r;pos=a;pt=2;pr=4;pb=6;pl=8;bt=1;br=3;bb=5;bl=7;tx=4#0,0,62,24)",
    ),
    (
      "leaf_with_content_and_padding_border__content_box_ltr", "1|M,M|(bs=c;pos=a;pt=2;pr=4;pb=6;pl=8;bt=1;br=3;bb=5;bl=7;tx=4#0,0,62,24)",
    ),
    (
      "leaf_with_content_and_padding_border__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;pt=2;pr=4;pb=6;pl=8;bt=1;br=3;bb=5;bl=7;tx=4#0,0,62,24)",
    ),
  ])
}

///|
test "gentest/contain/part_1" {
  run_gentest_suite([
    (
      "contain_content_block__border_box_ltr", "1|M,M|(d=b;pos=a;w=100;bt=2;br=2;bb=2;bl=2#0,0,100,54(d=b;pos=r;h=10;mb=10#2,2,96,10)(d=b;ct=c;pos=r#2,22,96,30(d=b;pos=r;h=10;mt=20#0,20,96,10)))",
    ),
    (
      "contain_content_block__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=100;bt=2;br=2;bb=2;bl=2#0,0,100,54(d=b;dir=r;pos=r;h=10;mb=10#2,2,96,10)(d=b;dir=r;ct=c;pos=r#2,22,96,30(d=b;dir=r;pos=r;h=10;mt=20#0,20,96,10)))",
    ),
    (
      "contain_content_block__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=100;bt=2;br=2;bb=2;bl=2#0,0,104,54(d=b;bs=c;pos=r;h=10;mb=10#2,2,100,10)(d=b;bs=c;ct=c;pos=r#2,22,100,30(d=b;bs=c;pos=r;h=10;mt=20#0,20,100,10)))",
    ),
    (
      "contain_content_block__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=100;bt=2;br=2;bb=2;bl=2#0,0,104,54(d=b;dir=r;bs=c;pos=r;h=10;mb=10#2,2,100,10)(d=b;dir=r;bs=c;ct=c;pos=r#2,22,100,30(d=b;dir=r;bs=c;pos=r;h=10;mt=20#0,20,100,10)))",
    ),
    (
      "contain_layout_block_margin_collapse__border_box_ltr", "1|M,M|(d=b;pos=a;w=100;bt=2;br=2;bb=2;bl=2#0,0,100,94(d=b;pos=r;h=10;mb=10#2,2,96,10)(d=b;ct=l;pos=r#2,22,96,50(d=b;pos=r;h=10;mt=20;mb=20#0,20,96,10))(d=b;pos=r;h=10;mt=10#2,82,96,10))",
    ),
    (
      "contain_layout_block_margin_collapse__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=100;bt=2;br=2;bb=2;bl=2#0,0,100,94(d=b;dir=r;pos=r;h=10;mb=10#2,2,96,10)(d=b;dir=r;ct=l;pos=r#2,22,96,50(d=b;dir=r;pos=r;h=10;mt=20;mb=20#0,20,96,10))(d=b;dir=r;pos=r;h=10;mt=10#2,82,96,10))",
    ),
    (
      "contain_layout_block_margin_collapse__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=100;bt=2;br=2;bb=2;bl=2#0,0,104,94(d=b;bs=c;pos=r;h=10;mb=10#2,2,100,10)(d=b;bs=c;ct=l;pos=r#2,22,100,50(d=b;bs=c;pos=r;h=10;mt=20;mb=20#0,20,100,10))(d=b;bs=c;pos=r;h=10;mt=10#2,82,100,10))",
    ),
    (
      "contain_layout_block_margin_collapse__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=100;bt=2;br=2;bb=2;bl=2#0,0,104,94(d=b;dir=r;bs=c;pos=r;h=10;mb=10#2,2,100,10)(d=b;dir=r;bs=c;ct=l;pos=r#2,22,100,50(d=b;dir=r;bs=c;pos=r;h=10;mt=20;mb=20#0,20,100,10))(d=b;dir=r;bs=c;pos=r;h=10;mt=10#2,82,100,10))",
    ),
    (
      "contain_layout_flex_baseline__border_box_ltr", "1|M,M|(pos=a;w=200;ai=b#0,0,200,60(pos=r;w=50;h=60#0,0,50,60(pos=r;w=50;h=30#0,0,50,30))(ct=l;pos=r;w=50;h=20#50,10,50,20(pos=r;w=50;h=10#0,0,50,10)))",
    ),
    (
      "contain_layout_flex_baseline__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;ai=b#0,0,200,60(dir=r;pos=r;w=50;h=60#150,0,50,60(dir=r;pos=r;w=50;h=30#0,0,50,30))(dir=r;ct=l;pos=r;w=50;h=20#100,10,50,20(dir=r;pos=r;w=50;h=10#0,0,50,10)))",
    ),
    (
      "contain_layout_flex_baseline__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;ai=b#0,0,200,60(bs=c;pos=r;w=50;h=60#0,0,50,60(bs=c;pos=r;w=50;h=30#0,0,50,30))(bs=c;ct=l;pos=r;w=50;h=20#50,10,50,20(bs=c;pos=r;w=50;h=10#0,0,50,10)))",
    ),
    (
      "contain_layout_flex_baseline__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;ai=b#0,0,200,60(dir=r;bs=c;pos=r;w=50;h=60#150,0,50,60(dir=r;bs=c;pos=r;w=50;h=30#0,0,50,30))(dir=r;bs=c;ct=l;pos=r;w=50;h=20#100,10,50,20(dir=r;bs=c;pos=r;w=50;h=10#0,0,50,10)))",
    ),
    (
      "contain_paint_block_margin_collapse__border_box_ltr", "1|M,M|(d=b;pos=a;w=100;bt=2;br=2;bb=2;bl=2#0,0,100,94(d=b;pos=r;h=10;mb=10#2,2,96,10)(d=b;ct=p;pos=r#2,22,96,50(d=b;pos=r;h=10;mt=20;mb=20#0,20,96,10))(d=b;pos=r;h=10;mt=10#2,82,96,10))",
    ),
    (
      "contain_paint_block_margin_collapse__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=100;bt=2;br=2;bb=2;bl=2#0,0,100,94(d=b;dir=r;pos=r;h=10;mb=10#2,2,96,10)(d=b;dir=r;ct=p;pos=r#2,22,96,50(d=b;dir=r;pos=r;h=10;mt=20;mb=20#0,20,96,10))(d=b;dir=r;pos=r;h=10;mt=10#2,82,96,10))",
    ),
    (
      "contain_paint_block_margin_collapse__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=100;bt=2;br=2;bb=2;bl=2#0,0,104,94(d=b;bs=c;pos=r;h=10;mb=10#2,2,100,10)(d=b;bs=c;ct=p;pos=r#2,22,100,50(d=b;bs=c;pos=r;h=10;mt=20;mb=20#0,20,100,10))(d=b;bs=c;pos=r;h=10;mt=10#2,82,100,10))",
    ),
    (
      "contain_paint_block_margin_collapse__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=100;bt=2;br=2;bb=2;bl=2#0,0,104,94(d=b;dir=r;bs=c;pos=r;h=10;mb=10#2,2,100,10)(d=b;dir=r;bs=c;ct=p;pos=r#2,22,100,50(d=b;dir=r;bs=c;pos=r;h=10;mt=20;mb=20#0,20,100,10))(d=b;dir=r;bs=c;pos=r;h=10;mt=10#2,82,100,10))",
    ),
    (
      "contain_paint_flex_baseline__border_box_ltr", "1|M,M|(pos=a;w=200;ai=b#0,0,200,60(pos=r;w=50;h=60#0,0,50,60(pos=r;w=50;h=30#0,0,50,30))(ct=p;pos=r;w=50;h=20#50,20,50,20(pos=r;w=50;h=10#0,0,50,10)))",
    ),
    (
      "contain_paint_flex_baseline__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;ai=b#0,0,200,60(dir=r;pos=r;w=50;h=60#150,0,50,60(dir=r;pos=r;w=50;h=30#0,0,50,30))(dir=r;ct=p;pos=r;w=50;h=20#100,20,50,20(dir=r;pos=r;w=50;h=10#0,0,50,10)))",
    ),
    (
      "contain_paint_flex_baseline__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;ai=b#0,0,200,60(bs=c;pos=r;w=50;h=60#0,0,50,60(bs=c;pos=r;w=50;h=30#0,0,50,30))(bs=c;ct=p;pos=r;w=50;h=20#50,20,50,20(bs=c;pos=r;w=50;h=10#0,0,50,10)))",
    ),
    (
      "contain_paint_flex_baseline__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;ai=b#0,0,200,60(dir=r;bs=c;pos=r;w=50;h=60#150,0,50,60(dir=r;bs=c;pos=r;w=50;h=30#0,0,50,30))(dir=r;bs=c;ct=p;pos=r;w=50;h=20#100,20,50,20(dir=r;bs=c;pos=r;w=50;h=10#0,0,50,10)))",
    ),
  ])
}
