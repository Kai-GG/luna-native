// Generated from upstream Taffy XML Gentest fixtures (Block, MIT License).

///|
test "gentest/block/part_1" {
  run_gentest_suite([
    (
      "absolute_correct_cross_child_size_with_percentage__border_box_ltr", "1|M,M|(d=b;pos=r;w=300;h=110#0,0,300,110(pos=a;it=40;il=50;fd=c#50,40,200,30(pos=r;w=200;h=10#0,0,200,10)(pos=r;w=100%;h=10#0,10,200,10)(pos=r;w=100%;h=10#0,20,200,10(pos=r;w=10;h=10#0,0,10,10))))",
    ),
    (
      "absolute_correct_cross_child_size_with_percentage__border_box_rtl", "1|M,M|(d=b;dir=r;pos=r;w=300;h=110#0,0,300,110(dir=r;pos=a;it=40;il=50;fd=c#50,40,200,30(dir=r;pos=r;w=200;h=10#0,0,200,10)(dir=r;pos=r;w=100%;h=10#0,10,200,10)(dir=r;pos=r;w=100%;h=10#0,20,200,10(dir=r;pos=r;w=10;h=10#190,0,10,10))))",
    ),
    (
      "absolute_correct_cross_child_size_with_percentage__content_box_ltr", "1|M,M|(d=b;bs=c;pos=r;w=300;h=110#0,0,300,110(bs=c;pos=a;it=40;il=50;fd=c#50,40,200,30(bs=c;pos=r;w=200;h=10#0,0,200,10)(bs=c;pos=r;w=100%;h=10#0,10,200,10)(bs=c;pos=r;w=100%;h=10#0,20,200,10(bs=c;pos=r;w=10;h=10#0,0,10,10))))",
    ),
    (
      "absolute_correct_cross_child_size_with_percentage__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=r;w=300;h=110#0,0,300,110(dir=r;bs=c;pos=a;it=40;il=50;fd=c#50,40,200,30(dir=r;bs=c;pos=r;w=200;h=10#0,0,200,10)(dir=r;bs=c;pos=r;w=100%;h=10#0,10,200,10)(dir=r;bs=c;pos=r;w=100%;h=10#0,20,200,10(dir=r;bs=c;pos=r;w=10;h=10#190,0,10,10))))",
    ),
    (
      "block_absolute_aspect_ratio_aspect_ratio_overrides_height_of_full_inset__border_box_ltr",
      "1|M,M|(d=b;pos=a;w=400;h=300#0,0,400,300(pos=a;it=5%;ir=5%;ib=5%;il=5%;ar=3#20,15,360,120))",
    ),
    (
      "block_absolute_aspect_ratio_aspect_ratio_overrides_height_of_full_inset__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=a;w=400;h=300#0,0,400,300(dir=r;pos=a;it=5%;ir=5%;ib=5%;il=5%;ar=3#20,15,360,120))",
    ),
    (
      "block_absolute_aspect_ratio_aspect_ratio_overrides_height_of_full_inset__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a;w=400;h=300#0,0,400,300(bs=c;pos=a;it=5%;ir=5%;ib=5%;il=5%;ar=3#20,15,360,120))",
    ),
    (
      "block_absolute_aspect_ratio_aspect_ratio_overrides_height_of_full_inset__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a;w=400;h=300#0,0,400,300(dir=r;bs=c;pos=a;it=5%;ir=5%;ib=5%;il=5%;ar=3#20,15,360,120))",
    ),
    (
      "block_absolute_aspect_ratio_fill_height__border_box_ltr", "1|M,M|(d=b;pos=a;w=400;h=300#0,0,400,300(pos=a;w=50%;it=5%;il=5%;ar=3#20,15,200,67))",
    ),
    (
      "block_absolute_aspect_ratio_fill_height__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=400;h=300#0,0,400,300(dir=r;pos=a;w=50%;it=5%;il=5%;ar=3#20,15,200,67))",
    ),
    (
      "block_absolute_aspect_ratio_fill_height__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=400;h=300#0,0,400,300(bs=c;pos=a;w=50%;it=5%;il=5%;ar=3#20,15,200,67))",
    ),
    (
      "block_absolute_aspect_ratio_fill_height__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=400;h=300#0,0,400,300(dir=r;bs=c;pos=a;w=50%;it=5%;il=5%;ar=3#20,15,200,67))",
    ),
    (
      "block_absolute_aspect_ratio_fill_height_from_inset__border_box_ltr", "1|M,M|(d=b;pos=a;w=400;h=300#0,0,400,300(pos=a;it=5%;ir=10%;il=10%;ar=3#40,15,320,107))",
    ),
    (
      "block_absolute_aspect_ratio_fill_height_from_inset__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=400;h=300#0,0,400,300(dir=r;pos=a;it=5%;ir=10%;il=10%;ar=3#40,15,320,107))",
    ),
    (
      "block_absolute_aspect_ratio_fill_height_from_inset__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=400;h=300#0,0,400,300(bs=c;pos=a;it=5%;ir=10%;il=10%;ar=3#40,15,320,107))",
    ),
    (
      "block_absolute_aspect_ratio_fill_height_from_inset__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=400;h=300#0,0,400,300(dir=r;bs=c;pos=a;it=5%;ir=10%;il=10%;ar=3#40,15,320,107))",
    ),
    (
      "block_absolute_aspect_ratio_fill_max_height__border_box_ltr", "1|M,M|(d=b;pos=a;w=400;h=300#0,0,400,300(pos=a;xw=50;ar=3;tx=4.4.4.4.4.4.4.4.4#0,0,50,17))",
    ),
    (
      "block_absolute_aspect_ratio_fill_max_height__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=400;h=300#0,0,400,300(dir=r;pos=a;xw=50;ar=3;tx=4.4.4.4.4.4.4.4.4#350,0,50,17))",
    ),
    (
      "block_absolute_aspect_ratio_fill_max_height__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=400;h=300#0,0,400,300(bs=c;pos=a;xw=50;ar=3;tx=4.4.4.4.4.4.4.4.4#0,0,50,17))",
    ),
    (
      "block_absolute_aspect_ratio_fill_max_height__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=400;h=300#0,0,400,300(dir=r;bs=c;pos=a;xw=50;ar=3;tx=4.4.4.4.4.4.4.4.4#350,0,50,17))",
    ),
    (
      "block_absolute_aspect_ratio_fill_max_width__border_box_ltr", "1|M,M|(d=b;pos=a;w=400;h=300#0,0,400,300(pos=a;xh=50;ar=0.5;tx=4.4.4.4.4.4.4.4.4#0,0,25,50))",
    ),
    (
      "block_absolute_aspect_ratio_fill_max_width__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=400;h=300#0,0,400,300(dir=r;pos=a;xh=50;ar=0.5;tx=4.4.4.4.4.4.4.4.4#375,0,25,50))",
    ),
    (
      "block_absolute_aspect_ratio_fill_max_width__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=400;h=300#0,0,400,300(bs=c;pos=a;xh=50;ar=0.5;tx=4.4.4.4.4.4.4.4.4#0,0,25,50))",
    ),
    (
      "block_absolute_aspect_ratio_fill_max_width__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=400;h=300#0,0,400,300(dir=r;bs=c;pos=a;xh=50;ar=0.5;tx=4.4.4.4.4.4.4.4.4#375,0,25,50))",
    ),
    (
      "block_absolute_aspect_ratio_fill_min_height__border_box_ltr", "1|M,M|(d=b;pos=a;w=400;h=300#0,0,400,300(pos=a;mw=50;ar=3#0,0,50,17))",
    ),
    (
      "block_absolute_aspect_ratio_fill_min_height__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=400;h=300#0,0,400,300(dir=r;pos=a;mw=50;ar=3#350,0,50,17))",
    ),
    (
      "block_absolute_aspect_ratio_fill_min_height__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=400;h=300#0,0,400,300(bs=c;pos=a;mw=50;ar=3#0,0,50,17))",
    ),
    (
      "block_absolute_aspect_ratio_fill_min_height__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=400;h=300#0,0,400,300(dir=r;bs=c;pos=a;mw=50;ar=3#350,0,50,17))",
    ),
    (
      "block_absolute_aspect_ratio_fill_min_width__border_box_ltr", "1|M,M|(d=b;pos=a;w=400;h=300#0,0,400,300(pos=a;mh=50;ar=0.5#0,0,25,50))",
    ),
    (
      "block_absolute_aspect_ratio_fill_min_width__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=400;h=300#0,0,400,300(dir=r;pos=a;mh=50;ar=0.5#375,0,25,50))",
    ),
    (
      "block_absolute_aspect_ratio_fill_min_width__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=400;h=300#0,0,400,300(bs=c;pos=a;mh=50;ar=0.5#0,0,25,50))",
    ),
    (
      "block_absolute_aspect_ratio_fill_min_width__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=400;h=300#0,0,400,300(dir=r;bs=c;pos=a;mh=50;ar=0.5#375,0,25,50))",
    ),
    (
      "block_absolute_aspect_ratio_fill_width__border_box_ltr", "1|M,M|(d=b;pos=a;w=400;h=300#0,0,400,300(pos=a;h=20%;it=5%;il=5%;ar=3#20,15,180,60))",
    ),
    (
      "block_absolute_aspect_ratio_fill_width__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=400;h=300#0,0,400,300(dir=r;pos=a;h=20%;it=5%;il=5%;ar=3#20,15,180,60))",
    ),
    (
      "block_absolute_aspect_ratio_fill_width__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=400;h=300#0,0,400,300(bs=c;pos=a;h=20%;it=5%;il=5%;ar=3#20,15,180,60))",
    ),
    (
      "block_absolute_aspect_ratio_fill_width__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=400;h=300#0,0,400,300(dir=r;bs=c;pos=a;h=20%;it=5%;il=5%;ar=3#20,15,180,60))",
    ),
    (
      "block_absolute_aspect_ratio_fill_width_from_inset__border_box_ltr", "1|M,M|(d=b;pos=a;w=400;h=300#0,0,400,300(pos=a;it=30%;ib=50%;ar=3#0,90,180,60))",
    ),
    (
      "block_absolute_aspect_ratio_fill_width_from_inset__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=400;h=300#0,0,400,300(dir=r;pos=a;it=30%;ib=50%;ar=3#220,90,180,60))",
    ),
    (
      "block_absolute_aspect_ratio_fill_width_from_inset__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=400;h=300#0,0,400,300(bs=c;pos=a;it=30%;ib=50%;ar=3#0,90,180,60))",
    ),
    (
      "block_absolute_aspect_ratio_fill_width_from_inset__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=400;h=300#0,0,400,300(dir=r;bs=c;pos=a;it=30%;ib=50%;ar=3#220,90,180,60))",
    ),
    (
      "block_absolute_aspect_ratio_height_overrides_inset__border_box_ltr", "1|M,M|(d=b;pos=a;w=400;h=300#0,0,400,300(pos=a;h=10%;it=30%;ib=50%;ar=3#0,90,90,30))",
    ),
    (
      "block_absolute_aspect_ratio_height_overrides_inset__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=400;h=300#0,0,400,300(dir=r;pos=a;h=10%;it=30%;ib=50%;ar=3#310,90,90,30))",
    ),
    (
      "block_absolute_aspect_ratio_height_overrides_inset__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=400;h=300#0,0,400,300(bs=c;pos=a;h=10%;it=30%;ib=50%;ar=3#0,90,90,30))",
    ),
    (
      "block_absolute_aspect_ratio_height_overrides_inset__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=400;h=300#0,0,400,300(dir=r;bs=c;pos=a;h=10%;it=30%;ib=50%;ar=3#310,90,90,30))",
    ),
    (
      "block_absolute_aspect_ratio_width_overrides_inset__border_box_ltr", "1|M,M|(d=b;pos=a;w=400;h=300#0,0,400,300(pos=a;w=40%;it=5%;ir=10%;il=10%;ar=3#40,15,160,53))",
    ),
    (
      "block_absolute_aspect_ratio_width_overrides_inset__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=400;h=300#0,0,400,300(dir=r;pos=a;w=40%;it=5%;ir=10%;il=10%;ar=3#200,15,160,53))",
    ),
    (
      "block_absolute_aspect_ratio_width_overrides_inset__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=400;h=300#0,0,400,300(bs=c;pos=a;w=40%;it=5%;ir=10%;il=10%;ar=3#40,15,160,53))",
    ),
    (
      "block_absolute_aspect_ratio_width_overrides_inset__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=400;h=300#0,0,400,300(dir=r;bs=c;pos=a;w=40%;it=5%;ir=10%;il=10%;ar=3#200,15,160,53))",
    ),
    (
      "block_absolute_auto_height_column_flex_with_flex_1_children__border_box_ltr",
      "1|M,M|(d=b;pos=r;w=200;h=400#0,0,200,400(pos=a;w=100;it=0;fd=c#0,0,100,80(d=b;pos=r;fb=0%;fg=1#0,0,100,30(d=b;pos=r;h=30#0,0,100,30))(d=b;pos=r;fb=0%;fg=1#0,30,100,50(d=b;pos=r;h=50#0,0,100,50))))",
    ),
    (
      "block_absolute_auto_height_column_flex_with_flex_1_children__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=r;w=200;h=400#0,0,200,400(dir=r;pos=a;w=100;it=0;fd=c#100,0,100,80(d=b;dir=r;pos=r;fb=0%;fg=1#0,0,100,30(d=b;dir=r;pos=r;h=30#0,0,100,30))(d=b;dir=r;pos=r;fb=0%;fg=1#0,30,100,50(d=b;dir=r;pos=r;h=50#0,0,100,50))))",
    ),
    (
      "block_absolute_auto_height_column_flex_with_flex_1_children__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=r;w=200;h=400#0,0,200,400(bs=c;pos=a;w=100;it=0;fd=c#0,0,100,80(d=b;bs=c;pos=r;fb=0%;fg=1#0,0,100,30(d=b;bs=c;pos=r;h=30#0,0,100,30))(d=b;bs=c;pos=r;fb=0%;fg=1#0,30,100,50(d=b;bs=c;pos=r;h=50#0,0,100,50))))",
    ),
    (
      "block_absolute_auto_height_column_flex_with_flex_1_children__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=r;w=200;h=400#0,0,200,400(dir=r;bs=c;pos=a;w=100;it=0;fd=c#100,0,100,80(d=b;dir=r;bs=c;pos=r;fb=0%;fg=1#0,0,100,30(d=b;dir=r;bs=c;pos=r;h=30#0,0,100,30))(d=b;dir=r;bs=c;pos=r;fb=0%;fg=1#0,30,100,50(d=b;dir=r;bs=c;pos=r;h=50#0,0,100,50))))",
    ),
    (
      "block_absolute_child_with_margin_x__border_box_ltr", "1|M,M|(d=b;pos=a;w=20;h=37#0,0,20,37(pos=a;w=9;h=9;ml=7#7,0,9,9)(pos=a;w=9;h=9;mr=7#0,0,9,9)(pos=a;w=9;h=9;mr=5;ml=10#10,0,9,9))",
    ),
    (
      "block_absolute_child_with_margin_x__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=20;h=37#0,0,20,37(dir=r;pos=a;w=9;h=9;ml=7#11,0,9,9)(dir=r;pos=a;w=9;h=9;mr=7#4,0,9,9)(dir=r;pos=a;w=9;h=9;mr=5;ml=10#6,0,9,9))",
    ),
    (
      "block_absolute_child_with_margin_x__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=20;h=37#0,0,20,37(bs=c;pos=a;w=9;h=9;ml=7#7,0,9,9)(bs=c;pos=a;w=9;h=9;mr=7#0,0,9,9)(bs=c;pos=a;w=9;h=9;mr=5;ml=10#10,0,9,9))",
    ),
    (
      "block_absolute_child_with_margin_x__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=20;h=37#0,0,20,37(dir=r;bs=c;pos=a;w=9;h=9;ml=7#11,0,9,9)(dir=r;bs=c;pos=a;w=9;h=9;mr=7#4,0,9,9)(dir=r;bs=c;pos=a;w=9;h=9;mr=5;ml=10#6,0,9,9))",
    ),
    (
      "block_absolute_child_with_margin_y__border_box_ltr", "1|M,M|(d=b;pos=a;w=20;h=37#0,0,20,37(pos=a;w=9;h=9;mt=7#0,7,9,9)(pos=a;w=9;h=9;mb=7#0,0,9,9)(pos=a;w=9;h=9;mt=10;mb=5#0,10,9,9))",
    ),
    (
      "block_absolute_child_with_margin_y__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=20;h=37#0,0,20,37(dir=r;pos=a;w=9;h=9;mt=7#11,7,9,9)(dir=r;pos=a;w=9;h=9;mb=7#11,0,9,9)(dir=r;pos=a;w=9;h=9;mt=10;mb=5#11,10,9,9))",
    ),
    (
      "block_absolute_child_with_margin_y__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=20;h=37#0,0,20,37(bs=c;pos=a;w=9;h=9;mt=7#0,7,9,9)(bs=c;pos=a;w=9;h=9;mb=7#0,0,9,9)(bs=c;pos=a;w=9;h=9;mt=10;mb=5#0,10,9,9))",
    ),
    (
      "block_absolute_child_with_margin_y__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=20;h=37#0,0,20,37(dir=r;bs=c;pos=a;w=9;h=9;mt=7#11,7,9,9)(dir=r;bs=c;pos=a;w=9;h=9;mb=7#11,0,9,9)(dir=r;bs=c;pos=a;w=9;h=9;mt=10;mb=5#11,10,9,9))",
    ),
    (
      "block_absolute_child_with_max_height__border_box_ltr", "1|M,M|(d=b;pos=a;w=100;h=200#0,0,100,200(d=b;pos=a;xh=100;ib=20#0,80,100,100(d=b;pos=r;w=100;h=150#0,0,100,150)))",
    ),
    (
      "block_absolute_child_with_max_height__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=100;h=200#0,0,100,200(d=b;dir=r;pos=a;xh=100;ib=20#0,80,100,100(d=b;dir=r;pos=r;w=100;h=150#0,0,100,150)))",
    ),
    (
      "block_absolute_child_with_max_height__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=100;h=200#0,0,100,200(d=b;bs=c;pos=a;xh=100;ib=20#0,80,100,100(d=b;bs=c;pos=r;w=100;h=150#0,0,100,150)))",
    ),
    (
      "block_absolute_child_with_max_height__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=100;h=200#0,0,100,200(d=b;dir=r;bs=c;pos=a;xh=100;ib=20#0,80,100,100(d=b;dir=r;bs=c;pos=r;w=100;h=150#0,0,100,150)))",
    ),
    (
      "block_absolute_layout_child_order__border_box_ltr", "1|M,M|(d=b;pos=a;w=110;h=100;ai=c;jc=c#0,0,110,100(d=b;pos=r;w=60;h=40#0,0,60,40)(d=b;pos=a;w=60;h=40#0,40,60,40)(d=b;pos=r;w=60;h=40#0,40,60,40))",
    ),
    (
      "block_absolute_layout_child_order__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=110;h=100;ai=c;jc=c#0,0,110,100(d=b;dir=r;pos=r;w=60;h=40#50,0,60,40)(d=b;dir=r;pos=a;w=60;h=40#50,40,60,40)(d=b;dir=r;pos=r;w=60;h=40#50,40,60,40))",
    ),
    (
      "block_absolute_layout_child_order__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=110;h=100;ai=c;jc=c#0,0,110,100(d=b;bs=c;pos=r;w=60;h=40#0,0,60,40)(d=b;bs=c;pos=a;w=60;h=40#0,40,60,40)(d=b;bs=c;pos=r;w=60;h=40#0,40,60,40))",
    ),
    (
      "block_absolute_layout_child_order__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=110;h=100;ai=c;jc=c#0,0,110,100(d=b;dir=r;bs=c;pos=r;w=60;h=40#50,0,60,40)(d=b;dir=r;bs=c;pos=a;w=60;h=40#50,40,60,40)(d=b;dir=r;bs=c;pos=r;w=60;h=40#50,40,60,40))",
    ),
    (
      "block_absolute_layout_no_size__border_box_ltr", "1|M,M|(d=b;pos=a;w=100;h=100#0,0,100,100(pos=a#0,0,0,0))",
    ),
    (
      "block_absolute_layout_no_size__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=a#100,0,0,0))",
    ),
    (
      "block_absolute_layout_no_size__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=a#0,0,0,0))",
    ),
    (
      "block_absolute_layout_no_size__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=a#100,0,0,0))",
    ),
    (
      "block_absolute_layout_percentage_bottom_based_on_parent_height__border_box_ltr",
      "1|M,M|(d=b;pos=a;w=100;h=200#0,0,100,200(d=b;pos=a;w=10;h=10;it=50%#0,100,10,10)(d=b;pos=a;w=10;h=10;ib=50%#0,90,10,10)(d=b;pos=a;w=10;it=10%;ib=10%#0,20,10,160))",
    ),
    (
      "block_absolute_layout_percentage_bottom_based_on_parent_height__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=a;w=100;h=200#0,0,100,200(d=b;dir=r;pos=a;w=10;h=10;it=50%#90,100,10,10)(d=b;dir=r;pos=a;w=10;h=10;ib=50%#90,90,10,10)(d=b;dir=r;pos=a;w=10;it=10%;ib=10%#90,20,10,160))",
    ),
    (
      "block_absolute_layout_percentage_bottom_based_on_parent_height__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a;w=100;h=200#0,0,100,200(d=b;bs=c;pos=a;w=10;h=10;it=50%#0,100,10,10)(d=b;bs=c;pos=a;w=10;h=10;ib=50%#0,90,10,10)(d=b;bs=c;pos=a;w=10;it=10%;ib=10%#0,20,10,160))",
    ),
    (
      "block_absolute_layout_percentage_bottom_based_on_parent_height__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a;w=100;h=200#0,0,100,200(d=b;dir=r;bs=c;pos=a;w=10;h=10;it=50%#90,100,10,10)(d=b;dir=r;bs=c;pos=a;w=10;h=10;ib=50%#90,90,10,10)(d=b;dir=r;bs=c;pos=a;w=10;it=10%;ib=10%#90,20,10,160))",
    ),
    (
      "block_absolute_layout_percentage_height__border_box_ltr", "1|M,M|(d=b;pos=a;w=200;h=100#0,0,200,100(pos=a;w=10;h=50%;it=10;il=10#10,10,10,50))",
    ),
    (
      "block_absolute_layout_percentage_height__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=200;h=100#0,0,200,100(dir=r;pos=a;w=10;h=50%;it=10;il=10#10,10,10,50))",
    ),
    (
      "block_absolute_layout_percentage_height__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=200;h=100#0,0,200,100(bs=c;pos=a;w=10;h=50%;it=10;il=10#10,10,10,50))",
    ),
    (
      "block_absolute_layout_percentage_height__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=200;h=100#0,0,200,100(dir=r;bs=c;pos=a;w=10;h=50%;it=10;il=10#10,10,10,50))",
    ),
    (
      "block_absolute_layout_row_width_height_end_bottom__border_box_ltr", "1|M,M|(d=b;pos=a;w=100;h=100#0,0,100,100(pos=a;w=10;h=10;ir=10;ib=10#80,80,10,10))",
    ),
    (
      "block_absolute_layout_row_width_height_end_bottom__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=a;w=10;h=10;ir=10;ib=10#80,80,10,10))",
    ),
    (
      "block_absolute_layout_row_width_height_end_bottom__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=a;w=10;h=10;ir=10;ib=10#80,80,10,10))",
    ),
    (
      "block_absolute_layout_row_width_height_end_bottom__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=a;w=10;h=10;ir=10;ib=10#80,80,10,10))",
    ),
    (
      "block_absolute_layout_start_top_end_bottom__border_box_ltr", "1|M,M|(d=b;pos=a;w=100;h=100#0,0,100,100(d=b;pos=a;it=10;ir=10;ib=10;il=10#10,10,80,80))",
    ),
    (
      "block_absolute_layout_start_top_end_bottom__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=100;h=100#0,0,100,100(d=b;dir=r;pos=a;it=10;ir=10;ib=10;il=10#10,10,80,80))",
    ),
    (
      "block_absolute_layout_start_top_end_bottom__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=100;h=100#0,0,100,100(d=b;bs=c;pos=a;it=10;ir=10;ib=10;il=10#10,10,80,80))",
    ),
    (
      "block_absolute_layout_start_top_end_bottom__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(d=b;dir=r;bs=c;pos=a;it=10;ir=10;ib=10;il=10#10,10,80,80))",
    ),
    (
      "block_absolute_layout_width_height_end_bottom__border_box_ltr", "1|M,M|(d=b;pos=a;w=100;h=100#0,0,100,100(d=b;pos=a;w=10;h=10;ir=10;ib=10#80,80,10,10))",
    ),
    (
      "block_absolute_layout_width_height_end_bottom__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=100;h=100#0,0,100,100(d=b;dir=r;pos=a;w=10;h=10;ir=10;ib=10#80,80,10,10))",
    ),
    (
      "block_absolute_layout_width_height_end_bottom__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=100;h=100#0,0,100,100(d=b;bs=c;pos=a;w=10;h=10;ir=10;ib=10#80,80,10,10))",
    ),
    (
      "block_absolute_layout_width_height_end_bottom__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(d=b;dir=r;bs=c;pos=a;w=10;h=10;ir=10;ib=10#80,80,10,10))",
    ),
    (
      "block_absolute_layout_width_height_start_top__border_box_ltr", "1|M,M|(d=b;pos=a;w=100;h=100#0,0,100,100(d=b;pos=a;w=10;h=10;it=10;il=10#10,10,10,10))",
    ),
    (
      "block_absolute_layout_width_height_start_top__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=100;h=100#0,0,100,100(d=b;dir=r;pos=a;w=10;h=10;it=10;il=10#10,10,10,10))",
    ),
    (
      "block_absolute_layout_width_height_start_top__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=100;h=100#0,0,100,100(d=b;bs=c;pos=a;w=10;h=10;it=10;il=10#10,10,10,10))",
    ),
    (
      "block_absolute_layout_width_height_start_top__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(d=b;dir=r;bs=c;pos=a;w=10;h=10;it=10;il=10#10,10,10,10))",
    ),
    (
      "block_absolute_layout_width_height_start_top_end_bottom__border_box_ltr",
      "1|M,M|(d=b;pos=a;w=100;h=100#0,0,100,100(d=b;pos=a;w=10;h=10;it=10;ir=10;ib=10;il=10#10,10,10,10))",
    ),
    (
      "block_absolute_layout_width_height_start_top_end_bottom__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=a;w=100;h=100#0,0,100,100(d=b;dir=r;pos=a;w=10;h=10;it=10;ir=10;ib=10;il=10#80,10,10,10))",
    ),
    (
      "block_absolute_layout_width_height_start_top_end_bottom__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a;w=100;h=100#0,0,100,100(d=b;bs=c;pos=a;w=10;h=10;it=10;ir=10;ib=10;il=10#10,10,10,10))",
    ),
    (
      "block_absolute_layout_width_height_start_top_end_bottom__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(d=b;dir=r;bs=c;pos=a;w=10;h=10;it=10;ir=10;ib=10;il=10#80,10,10,10))",
    ),
    (
      "block_absolute_layout_within_border__border_box_ltr", "1|M,M|(d=b;pos=a;w=100;h=100;pt=10;pr=10;pb=10;pl=10;bt=10;br=10;bb=10;bl=10#0,0,100,100(d=b;pos=a;w=50;h=50;it=0;il=0#10,10,50,50)(d=b;pos=a;w=50;h=50;ir=0;ib=0#40,40,50,50)(d=b;pos=a;w=50;h=50;it=0;il=0;mt=10;mr=10;mb=10;ml=10#20,20,50,50)(d=b;pos=a;w=50;h=50;ir=0;ib=0;mt=10;mr=10;mb=10;ml=10#30,30,50,50))",
    ),
    (
      "block_absolute_layout_within_border__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=100;h=100;pt=10;pr=10;pb=10;pl=10;bt=10;br=10;bb=10;bl=10#0,0,100,100(d=b;dir=r;pos=a;w=50;h=50;it=0;il=0#10,10,50,50)(d=b;dir=r;pos=a;w=50;h=50;ir=0;ib=0#40,40,50,50)(d=b;dir=r;pos=a;w=50;h=50;it=0;il=0;mt=10;mr=10;mb=10;ml=10#20,20,50,50)(d=b;dir=r;pos=a;w=50;h=50;ir=0;ib=0;mt=10;mr=10;mb=10;ml=10#30,30,50,50))",
    ),
    (
      "block_absolute_layout_within_border__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=100;h=100;pt=10;pr=10;pb=10;pl=10;bt=10;br=10;bb=10;bl=10#0,0,140,140(d=b;bs=c;pos=a;w=50;h=50;it=0;il=0#10,10,50,50)(d=b;bs=c;pos=a;w=50;h=50;ir=0;ib=0#80,80,50,50)(d=b;bs=c;pos=a;w=50;h=50;it=0;il=0;mt=10;mr=10;mb=10;ml=10#20,20,50,50)(d=b;bs=c;pos=a;w=50;h=50;ir=0;ib=0;mt=10;mr=10;mb=10;ml=10#70,70,50,50))",
    ),
    (
      "block_absolute_layout_within_border__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=100;h=100;pt=10;pr=10;pb=10;pl=10;bt=10;br=10;bb=10;bl=10#0,0,140,140(d=b;dir=r;bs=c;pos=a;w=50;h=50;it=0;il=0#10,10,50,50)(d=b;dir=r;bs=c;pos=a;w=50;h=50;ir=0;ib=0#80,80,50,50)(d=b;dir=r;bs=c;pos=a;w=50;h=50;it=0;il=0;mt=10;mr=10;mb=10;ml=10#20,20,50,50)(d=b;dir=r;bs=c;pos=a;w=50;h=50;ir=0;ib=0;mt=10;mr=10;mb=10;ml=10#70,70,50,50))",
    ),
    (
      "block_absolute_margin_auto_bottom_and_top_with_inset__border_box_ltr", "1|M,M|(d=b;pos=a;w=200;h=200#0,0,200,200(pos=a;w=50;h=50;it=10;ib=20;mt=a;mb=a#0,70,50,50))",
    ),
    (
      "block_absolute_margin_auto_bottom_and_top_with_inset__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=200;h=200#0,0,200,200(dir=r;pos=a;w=50;h=50;it=10;ib=20;mt=a;mb=a#150,70,50,50))",
    ),
    (
      "block_absolute_margin_auto_bottom_and_top_with_inset__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=200;h=200#0,0,200,200(bs=c;pos=a;w=50;h=50;it=10;ib=20;mt=a;mb=a#0,70,50,50))",
    ),
    (
      "block_absolute_margin_auto_bottom_and_top_with_inset__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=200;h=200#0,0,200,200(dir=r;bs=c;pos=a;w=50;h=50;it=10;ib=20;mt=a;mb=a#150,70,50,50))",
    ),
    (
      "block_absolute_margin_auto_bottom_and_top_without_inset__border_box_ltr",
      "1|M,M|(d=b;pos=a;w=200;h=200#0,0,200,200(pos=a;w=50;h=50;mt=a;mb=a#0,0,50,50))",
    ),
    (
      "block_absolute_margin_auto_bottom_and_top_without_inset__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=a;w=200;h=200#0,0,200,200(dir=r;pos=a;w=50;h=50;mt=a;mb=a#150,0,50,50))",
    ),
    (
      "block_absolute_margin_auto_bottom_and_top_without_inset__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a;w=200;h=200#0,0,200,200(bs=c;pos=a;w=50;h=50;mt=a;mb=a#0,0,50,50))",
    ),
    (
      "block_absolute_margin_auto_bottom_and_top_without_inset__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a;w=200;h=200#0,0,200,200(dir=r;bs=c;pos=a;w=50;h=50;mt=a;mb=a#150,0,50,50))",
    ),
    (
      "block_absolute_margin_auto_bottom_only_inset__border_box_ltr", "1|M,M|(d=b;pos=a;w=200;h=200#0,0,200,200(pos=a;w=50;h=50;ib=20;mt=a;mb=a#0,130,50,50))",
    ),
    (
      "block_absolute_margin_auto_bottom_only_inset__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=200;h=200#0,0,200,200(dir=r;pos=a;w=50;h=50;ib=20;mt=a;mb=a#150,130,50,50))",
    ),
    (
      "block_absolute_margin_auto_bottom_only_inset__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=200;h=200#0,0,200,200(bs=c;pos=a;w=50;h=50;ib=20;mt=a;mb=a#0,130,50,50))",
    ),
    (
      "block_absolute_margin_auto_bottom_only_inset__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=200;h=200#0,0,200,200(dir=r;bs=c;pos=a;w=50;h=50;ib=20;mt=a;mb=a#150,130,50,50))",
    ),
    (
      "block_absolute_margin_auto_bottom_with_inset__border_box_ltr", "1|M,M|(d=b;pos=a;w=200;h=200;ai=c#0,0,200,200(pos=a;w=50;h=50;it=10;ib=20;mb=a#0,10,50,50))",
    ),
    (
      "block_absolute_margin_auto_bottom_with_inset__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=200;h=200;ai=c#0,0,200,200(dir=r;pos=a;w=50;h=50;it=10;ib=20;mb=a#150,10,50,50))",
    ),
    (
      "block_absolute_margin_auto_bottom_with_inset__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=200;h=200;ai=c#0,0,200,200(bs=c;pos=a;w=50;h=50;it=10;ib=20;mb=a#0,10,50,50))",
    ),
    (
      "block_absolute_margin_auto_bottom_with_inset__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=200;h=200;ai=c#0,0,200,200(dir=r;bs=c;pos=a;w=50;h=50;it=10;ib=20;mb=a#150,10,50,50))",
    ),
    (
      "block_absolute_margin_auto_bottom_without_inset__border_box_ltr", "1|M,M|(d=b;pos=a;w=200;h=200;ai=c#0,0,200,200(pos=a;w=50;h=50;mb=a#0,0,50,50))",
    ),
    (
      "block_absolute_margin_auto_bottom_without_inset__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=200;h=200;ai=c#0,0,200,200(dir=r;pos=a;w=50;h=50;mb=a#150,0,50,50))",
    ),
    (
      "block_absolute_margin_auto_bottom_without_inset__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=200;h=200;ai=c#0,0,200,200(bs=c;pos=a;w=50;h=50;mb=a#0,0,50,50))",
    ),
    (
      "block_absolute_margin_auto_bottom_without_inset__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=200;h=200;ai=c#0,0,200,200(dir=r;bs=c;pos=a;w=50;h=50;mb=a#150,0,50,50))",
    ),
    (
      "block_absolute_margin_auto_left_and_right_max_width__border_box_ltr", "1|M,M|(d=b;pos=r;w=200;h=100#0,0,200,100(pos=a;w=180;h=40;xw=100;it=20;ir=0;il=0;mt=a;mr=a;mb=a;ml=a#50,20,100,40))",
    ),
    (
      "block_absolute_margin_auto_left_and_right_max_width__border_box_rtl", "1|M,M|(d=b;dir=r;pos=r;w=200;h=100#0,0,200,100(dir=r;pos=a;w=180;h=40;xw=100;it=20;ir=0;il=0;mt=a;mr=a;mb=a;ml=a#50,20,100,40))",
    ),
    (
      "block_absolute_margin_auto_left_and_right_max_width__content_box_ltr", "1|M,M|(d=b;bs=c;pos=r;w=200;h=100#0,0,200,100(bs=c;pos=a;w=180;h=40;xw=100;it=20;ir=0;il=0;mt=a;mr=a;mb=a;ml=a#50,20,100,40))",
    ),
    (
      "block_absolute_margin_auto_left_and_right_max_width__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=r;w=200;h=100#0,0,200,100(dir=r;bs=c;pos=a;w=180;h=40;xw=100;it=20;ir=0;il=0;mt=a;mr=a;mb=a;ml=a#50,20,100,40))",
    ),
    (
      "block_absolute_margin_auto_left_and_right_with_inset__border_box_ltr", "1|M,M|(d=b;pos=a;w=200;h=200#0,0,200,200(pos=a;w=50;h=50;ir=20;il=10;mr=a;ml=a#70,0,50,50))",
    ),
    (
      "block_absolute_margin_auto_left_and_right_with_inset__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=200;h=200#0,0,200,200(dir=r;pos=a;w=50;h=50;ir=20;il=10;mr=a;ml=a#70,0,50,50))",
    ),
    (
      "block_absolute_margin_auto_left_and_right_with_inset__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=200;h=200#0,0,200,200(bs=c;pos=a;w=50;h=50;ir=20;il=10;mr=a;ml=a#70,0,50,50))",
    ),
    (
      "block_absolute_margin_auto_left_and_right_with_inset__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=200;h=200#0,0,200,200(dir=r;bs=c;pos=a;w=50;h=50;ir=20;il=10;mr=a;ml=a#70,0,50,50))",
    ),
    (
      "block_absolute_margin_auto_left_and_right_without_inset__border_box_ltr",
      "1|M,M|(d=b;pos=a;w=200;h=200#0,0,200,200(pos=a;w=50;h=50;mr=a;ml=a#0,0,50,50))",
    ),
    (
      "block_absolute_margin_auto_left_and_right_without_inset__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=a;w=200;h=200#0,0,200,200(dir=r;pos=a;w=50;h=50;mr=a;ml=a#150,0,50,50))",
    ),
    (
      "block_absolute_margin_auto_left_and_right_without_inset__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a;w=200;h=200#0,0,200,200(bs=c;pos=a;w=50;h=50;mr=a;ml=a#0,0,50,50))",
    ),
    (
      "block_absolute_margin_auto_left_and_right_without_inset__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a;w=200;h=200#0,0,200,200(dir=r;bs=c;pos=a;w=50;h=50;mr=a;ml=a#150,0,50,50))",
    ),
    (
      "block_absolute_margin_auto_left_child_bigger_than_parent_with_inset__border_box_ltr",
      "1|M,M|(d=b;pos=a;w=52;h=52#0,0,52,52(pos=a;w=72;h=72;ir=20;il=10;ml=a#-40,0,72,72))",
    ),
    (
      "block_absolute_margin_auto_left_child_bigger_than_parent_with_inset__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=a;w=52;h=52#0,0,52,52(dir=r;pos=a;w=72;h=72;ir=20;il=10;ml=a#-40,0,72,72))",
    ),
    (
      "block_absolute_margin_auto_left_child_bigger_than_parent_with_inset__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a;w=52;h=52#0,0,52,52(bs=c;pos=a;w=72;h=72;ir=20;il=10;ml=a#-40,0,72,72))",
    ),
    (
      "block_absolute_margin_auto_left_child_bigger_than_parent_with_inset__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a;w=52;h=52#0,0,52,52(dir=r;bs=c;pos=a;w=72;h=72;ir=20;il=10;ml=a#-40,0,72,72))",
    ),
    (
      "block_absolute_margin_auto_left_child_bigger_than_parent_without_inset__border_box_ltr",
      "1|M,M|(d=b;pos=a;w=52;h=52#0,0,52,52(pos=a;w=72;h=72;ml=a#0,0,72,72))",
    ),
    (
      "block_absolute_margin_auto_left_child_bigger_than_parent_without_inset__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=a;w=52;h=52#0,0,52,52(dir=r;pos=a;w=72;h=72;ml=a#-20,0,72,72))",
    ),
    (
      "block_absolute_margin_auto_left_child_bigger_than_parent_without_inset__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a;w=52;h=52#0,0,52,52(bs=c;pos=a;w=72;h=72;ml=a#0,0,72,72))",
    ),
    (
      "block_absolute_margin_auto_left_child_bigger_than_parent_without_inset__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a;w=52;h=52#0,0,52,52(dir=r;bs=c;pos=a;w=72;h=72;ml=a#-20,0,72,72))",
    ),
    (
      "block_absolute_margin_auto_left_fix_right_child_bigger_than_parent_with_inset__border_box_ltr",
      "1|M,M|(d=b;pos=a;w=52;h=52#0,0,52,52(pos=a;w=72;h=72;ir=20;il=10;mr=10;ml=a#-50,0,72,72))",
    ),
    (
      "block_absolute_margin_auto_left_fix_right_child_bigger_than_parent_with_inset__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=a;w=52;h=52#0,0,52,52(dir=r;pos=a;w=72;h=72;ir=20;il=10;mr=10;ml=a#-50,0,72,72))",
    ),
    (
      "block_absolute_margin_auto_left_fix_right_child_bigger_than_parent_with_inset__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a;w=52;h=52#0,0,52,52(bs=c;pos=a;w=72;h=72;ir=20;il=10;mr=10;ml=a#-50,0,72,72))",
    ),
    (
      "block_absolute_margin_auto_left_fix_right_child_bigger_than_parent_with_inset__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a;w=52;h=52#0,0,52,52(dir=r;bs=c;pos=a;w=72;h=72;ir=20;il=10;mr=10;ml=a#-50,0,72,72))",
    ),
    (
      "block_absolute_margin_auto_left_fix_right_child_bigger_than_parent_without_inset__border_box_ltr",
      "1|M,M|(d=b;pos=a;w=52;h=52#0,0,52,52(pos=a;w=72;h=72;mr=10;ml=a#0,0,72,72))",
    ),
    (
      "block_absolute_margin_auto_left_fix_right_child_bigger_than_parent_without_inset__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=a;w=52;h=52#0,0,52,52(dir=r;pos=a;w=72;h=72;mr=10;ml=a#-30,0,72,72))",
    ),
    (
      "block_absolute_margin_auto_left_fix_right_child_bigger_than_parent_without_inset__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a;w=52;h=52#0,0,52,52(bs=c;pos=a;w=72;h=72;mr=10;ml=a#0,0,72,72))",
    ),
    (
      "block_absolute_margin_auto_left_fix_right_child_bigger_than_parent_without_inset__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a;w=52;h=52#0,0,52,52(dir=r;bs=c;pos=a;w=72;h=72;mr=10;ml=a#-30,0,72,72))",
    ),
    (
      "block_absolute_margin_auto_left_only_inset__border_box_ltr", "1|M,M|(d=b;pos=a;w=200;h=200#0,0,200,200(pos=a;w=50;h=50;il=20;mr=a;ml=a#20,0,50,50))",
    ),
    (
      "block_absolute_margin_auto_left_only_inset__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=200;h=200#0,0,200,200(dir=r;pos=a;w=50;h=50;il=20;mr=a;ml=a#20,0,50,50))",
    ),
    (
      "block_absolute_margin_auto_left_only_inset__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=200;h=200#0,0,200,200(bs=c;pos=a;w=50;h=50;il=20;mr=a;ml=a#20,0,50,50))",
    ),
    (
      "block_absolute_margin_auto_left_only_inset__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=200;h=200#0,0,200,200(dir=r;bs=c;pos=a;w=50;h=50;il=20;mr=a;ml=a#20,0,50,50))",
    ),
    (
      "block_absolute_margin_auto_left_right_child_bigger_than_parent_with_inset__border_box_ltr",
      "1|M,M|(d=b;pos=a;w=52;h=52#0,0,52,52(pos=a;w=72;h=72;ir=20;il=10;mr=a;ml=a#10,0,72,72))",
    ),
    (
      "block_absolute_margin_auto_left_right_child_bigger_than_parent_with_inset__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=a;w=52;h=52#0,0,52,52(dir=r;pos=a;w=72;h=72;ir=20;il=10;mr=a;ml=a#-40,0,72,72))",
    ),
    (
      "block_absolute_margin_auto_left_right_child_bigger_than_parent_with_inset__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a;w=52;h=52#0,0,52,52(bs=c;pos=a;w=72;h=72;ir=20;il=10;mr=a;ml=a#10,0,72,72))",
    ),
    (
      "block_absolute_margin_auto_left_right_child_bigger_than_parent_with_inset__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a;w=52;h=52#0,0,52,52(dir=r;bs=c;pos=a;w=72;h=72;ir=20;il=10;mr=a;ml=a#-40,0,72,72))",
    ),
    (
      "block_absolute_margin_auto_left_right_child_bigger_than_parent_without_inset__border_box_ltr",
      "1|M,M|(d=b;pos=a;w=52;h=52#0,0,52,52(pos=a;w=72;h=72;mr=a;ml=a#0,0,72,72))",
    ),
    (
      "block_absolute_margin_auto_left_right_child_bigger_than_parent_without_inset__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=a;w=52;h=52#0,0,52,52(dir=r;pos=a;w=72;h=72;mr=a;ml=a#-20,0,72,72))",
    ),
    (
      "block_absolute_margin_auto_left_right_child_bigger_than_parent_without_inset__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a;w=52;h=52#0,0,52,52(bs=c;pos=a;w=72;h=72;mr=a;ml=a#0,0,72,72))",
    ),
    (
      "block_absolute_margin_auto_left_right_child_bigger_than_parent_without_inset__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a;w=52;h=52#0,0,52,52(dir=r;bs=c;pos=a;w=72;h=72;mr=a;ml=a#-20,0,72,72))",
    ),
    (
      "block_absolute_margin_auto_left_with_inset__border_box_ltr", "1|M,M|(d=b;pos=a;w=200;h=200#0,0,200,200(pos=a;w=50;h=50;ir=20;il=10;ml=a#130,0,50,50))",
    ),
    (
      "block_absolute_margin_auto_left_with_inset__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=200;h=200#0,0,200,200(dir=r;pos=a;w=50;h=50;ir=20;il=10;ml=a#130,0,50,50))",
    ),
    (
      "block_absolute_margin_auto_left_with_inset__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=200;h=200#0,0,200,200(bs=c;pos=a;w=50;h=50;ir=20;il=10;ml=a#130,0,50,50))",
    ),
    (
      "block_absolute_margin_auto_left_with_inset__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=200;h=200#0,0,200,200(dir=r;bs=c;pos=a;w=50;h=50;ir=20;il=10;ml=a#130,0,50,50))",
    ),
    (
      "block_absolute_margin_auto_left_without_inset__border_box_ltr", "1|M,M|(d=b;pos=a;w=200;h=200#0,0,200,200(pos=a;w=50;h=50;ml=a#0,0,50,50))",
    ),
    (
      "block_absolute_margin_auto_left_without_inset__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=200;h=200#0,0,200,200(dir=r;pos=a;w=50;h=50;ml=a#150,0,50,50))",
    ),
    (
      "block_absolute_margin_auto_left_without_inset__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=200;h=200#0,0,200,200(bs=c;pos=a;w=50;h=50;ml=a#0,0,50,50))",
    ),
    (
      "block_absolute_margin_auto_left_without_inset__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=200;h=200#0,0,200,200(dir=r;bs=c;pos=a;w=50;h=50;ml=a#150,0,50,50))",
    ),
    (
      "block_absolute_margin_auto_multiple_children_with_inset__border_box_ltr",
      "1|M,M|(d=b;pos=a;w=200;h=200;ai=c#0,0,200,200(pos=a;w=100;h=50;ir=20;il=10;mr=a#10,0,100,50)(pos=a;w=50;h=50;ir=10;il=20;mr=a#20,0,50,50))",
    ),
    (
      "block_absolute_margin_auto_multiple_children_with_inset__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=a;w=200;h=200;ai=c#0,0,200,200(dir=r;pos=a;w=100;h=50;ir=20;il=10;mr=a#10,0,100,50)(dir=r;pos=a;w=50;h=50;ir=10;il=20;mr=a#20,0,50,50))",
    ),
    (
      "block_absolute_margin_auto_multiple_children_with_inset__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a;w=200;h=200;ai=c#0,0,200,200(bs=c;pos=a;w=100;h=50;ir=20;il=10;mr=a#10,0,100,50)(bs=c;pos=a;w=50;h=50;ir=10;il=20;mr=a#20,0,50,50))",
    ),
    (
      "block_absolute_margin_auto_multiple_children_with_inset__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a;w=200;h=200;ai=c#0,0,200,200(dir=r;bs=c;pos=a;w=100;h=50;ir=20;il=10;mr=a#10,0,100,50)(dir=r;bs=c;pos=a;w=50;h=50;ir=10;il=20;mr=a#20,0,50,50))",
    ),
    (
      "block_absolute_margin_auto_multiple_children_without_inset__border_box_ltr",
      "1|M,M|(d=b;pos=a;w=200;h=200;ai=c#0,0,200,200(pos=a;w=100;h=50;mr=a#0,0,100,50)(pos=a;w=50;h=50;mr=a#0,0,50,50))",
    ),
    (
      "block_absolute_margin_auto_multiple_children_without_inset__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=a;w=200;h=200;ai=c#0,0,200,200(dir=r;pos=a;w=100;h=50;mr=a#100,0,100,50)(dir=r;pos=a;w=50;h=50;mr=a#150,0,50,50))",
    ),
    (
      "block_absolute_margin_auto_multiple_children_without_inset__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a;w=200;h=200;ai=c#0,0,200,200(bs=c;pos=a;w=100;h=50;mr=a#0,0,100,50)(bs=c;pos=a;w=50;h=50;mr=a#0,0,50,50))",
    ),
    (
      "block_absolute_margin_auto_multiple_children_without_inset__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a;w=200;h=200;ai=c#0,0,200,200(dir=r;bs=c;pos=a;w=100;h=50;mr=a#100,0,100,50)(dir=r;bs=c;pos=a;w=50;h=50;mr=a#150,0,50,50))",
    ),
    (
      "block_absolute_margin_auto_right_only_inset__border_box_ltr", "1|M,M|(d=b;pos=a;w=200;h=200#0,0,200,200(pos=a;w=50;h=50;ir=20;mr=a;ml=a#130,0,50,50))",
    ),
    (
      "block_absolute_margin_auto_right_only_inset__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=200;h=200#0,0,200,200(dir=r;pos=a;w=50;h=50;ir=20;mr=a;ml=a#130,0,50,50))",
    ),
    (
      "block_absolute_margin_auto_right_only_inset__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=200;h=200#0,0,200,200(bs=c;pos=a;w=50;h=50;ir=20;mr=a;ml=a#130,0,50,50))",
    ),
    (
      "block_absolute_margin_auto_right_only_inset__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=200;h=200#0,0,200,200(dir=r;bs=c;pos=a;w=50;h=50;ir=20;mr=a;ml=a#130,0,50,50))",
    ),
    (
      "block_absolute_margin_auto_right_with_inset__border_box_ltr", "1|M,M|(d=b;pos=a;w=200;h=200;ai=c#0,0,200,200(pos=a;w=50;h=50;ir=20;il=10;mr=a#10,0,50,50))",
    ),
    (
      "block_absolute_margin_auto_right_with_inset__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=200;h=200;ai=c#0,0,200,200(dir=r;pos=a;w=50;h=50;ir=20;il=10;mr=a#10,0,50,50))",
    ),
    (
      "block_absolute_margin_auto_right_with_inset__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=200;h=200;ai=c#0,0,200,200(bs=c;pos=a;w=50;h=50;ir=20;il=10;mr=a#10,0,50,50))",
    ),
    (
      "block_absolute_margin_auto_right_with_inset__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=200;h=200;ai=c#0,0,200,200(dir=r;bs=c;pos=a;w=50;h=50;ir=20;il=10;mr=a#10,0,50,50))",
    ),
    (
      "block_absolute_margin_auto_right_without_inset__border_box_ltr", "1|M,M|(d=b;pos=a;w=200;h=200;ai=c#0,0,200,200(pos=a;w=50;h=50;mr=a#0,0,50,50))",
    ),
    (
      "block_absolute_margin_auto_right_without_inset__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=200;h=200;ai=c#0,0,200,200(dir=r;pos=a;w=50;h=50;mr=a#150,0,50,50))",
    ),
    (
      "block_absolute_margin_auto_right_without_inset__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=200;h=200;ai=c#0,0,200,200(bs=c;pos=a;w=50;h=50;mr=a#0,0,50,50))",
    ),
    (
      "block_absolute_margin_auto_right_without_inset__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=200;h=200;ai=c#0,0,200,200(dir=r;bs=c;pos=a;w=50;h=50;mr=a#150,0,50,50))",
    ),
    (
      "block_absolute_margin_auto_top_and_bottom_max_height__border_box_ltr", "1|M,M|(d=b;pos=r;w=200;h=100#0,0,200,100(pos=a;w=100;h=90;xh=40;it=0;ib=0;il=20;mt=a;mr=a;mb=a;ml=a#20,30,100,40))",
    ),
    (
      "block_absolute_margin_auto_top_and_bottom_max_height__border_box_rtl", "1|M,M|(d=b;dir=r;pos=r;w=200;h=100#0,0,200,100(dir=r;pos=a;w=100;h=90;xh=40;it=0;ib=0;il=20;mt=a;mr=a;mb=a;ml=a#20,30,100,40))",
    ),
    (
      "block_absolute_margin_auto_top_and_bottom_max_height__content_box_ltr", "1|M,M|(d=b;bs=c;pos=r;w=200;h=100#0,0,200,100(bs=c;pos=a;w=100;h=90;xh=40;it=0;ib=0;il=20;mt=a;mr=a;mb=a;ml=a#20,30,100,40))",
    ),
    (
      "block_absolute_margin_auto_top_and_bottom_max_height__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=r;w=200;h=100#0,0,200,100(dir=r;bs=c;pos=a;w=100;h=90;xh=40;it=0;ib=0;il=20;mt=a;mr=a;mb=a;ml=a#20,30,100,40))",
    ),
    (
      "block_absolute_margin_auto_top_only_inset__border_box_ltr", "1|M,M|(d=b;pos=a;w=200;h=200#0,0,200,200(pos=a;w=50;h=50;it=20;mt=a;mb=a#0,20,50,50))",
    ),
    (
      "block_absolute_margin_auto_top_only_inset__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=200;h=200#0,0,200,200(dir=r;pos=a;w=50;h=50;it=20;mt=a;mb=a#150,20,50,50))",
    ),
    (
      "block_absolute_margin_auto_top_only_inset__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=200;h=200#0,0,200,200(bs=c;pos=a;w=50;h=50;it=20;mt=a;mb=a#0,20,50,50))",
    ),
    (
      "block_absolute_margin_auto_top_only_inset__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=200;h=200#0,0,200,200(dir=r;bs=c;pos=a;w=50;h=50;it=20;mt=a;mb=a#150,20,50,50))",
    ),
    (
      "block_absolute_margin_auto_top_with_inset__border_box_ltr", "1|M,M|(d=b;pos=a;w=200;h=200;ai=c#0,0,200,200(pos=a;w=50;h=50;it=20;ib=10;mt=a#0,140,50,50))",
    ),
    (
      "block_absolute_margin_auto_top_with_inset__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=200;h=200;ai=c#0,0,200,200(dir=r;pos=a;w=50;h=50;it=20;ib=10;mt=a#150,140,50,50))",
    ),
    (
      "block_absolute_margin_auto_top_with_inset__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=200;h=200;ai=c#0,0,200,200(bs=c;pos=a;w=50;h=50;it=20;ib=10;mt=a#0,140,50,50))",
    ),
    (
      "block_absolute_margin_auto_top_with_inset__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=200;h=200;ai=c#0,0,200,200(dir=r;bs=c;pos=a;w=50;h=50;it=20;ib=10;mt=a#150,140,50,50))",
    ),
    (
      "block_absolute_margin_auto_top_without_inset__border_box_ltr", "1|M,M|(d=b;pos=a;w=200;h=200;ai=c#0,0,200,200(pos=a;w=50;h=50;mt=a#0,0,50,50))",
    ),
    (
      "block_absolute_margin_auto_top_without_inset__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=200;h=200;ai=c#0,0,200,200(dir=r;pos=a;w=50;h=50;mt=a#150,0,50,50))",
    ),
    (
      "block_absolute_margin_auto_top_without_inset__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=200;h=200;ai=c#0,0,200,200(bs=c;pos=a;w=50;h=50;mt=a#0,0,50,50))",
    ),
    (
      "block_absolute_margin_auto_top_without_inset__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=200;h=200;ai=c#0,0,200,200(dir=r;bs=c;pos=a;w=50;h=50;mt=a#150,0,50,50))",
    ),
    (
      "block_absolute_margin_bottom_left_with_inset__border_box_ltr", "1|M,M|(d=b;pos=a;w=100;h=100#0,0,100,100(d=b;pos=a;w=10;h=10;it=10;ir=10;ib=20;il=20;mb=10;ml=10#30,10,10,10))",
    ),
    (
      "block_absolute_margin_bottom_left_with_inset__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=100;h=100#0,0,100,100(d=b;dir=r;pos=a;w=10;h=10;it=10;ir=10;ib=20;il=20;mb=10;ml=10#80,10,10,10))",
    ),
    (
      "block_absolute_margin_bottom_left_with_inset__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=100;h=100#0,0,100,100(d=b;bs=c;pos=a;w=10;h=10;it=10;ir=10;ib=20;il=20;mb=10;ml=10#30,10,10,10))",
    ),
    (
      "block_absolute_margin_bottom_left_with_inset__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(d=b;dir=r;bs=c;pos=a;w=10;h=10;it=10;ir=10;ib=20;il=20;mb=10;ml=10#80,10,10,10))",
    ),
    (
      "block_absolute_margin_bottom_left_without_inset__border_box_ltr", "1|M,M|(d=b;pos=a;w=100;h=100#0,0,100,100(d=b;pos=a;w=10;h=10;mb=10;ml=10#10,0,10,10))",
    ),
    (
      "block_absolute_margin_bottom_left_without_inset__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=100;h=100#0,0,100,100(d=b;dir=r;pos=a;w=10;h=10;mb=10;ml=10#90,0,10,10))",
    ),
    (
      "block_absolute_margin_bottom_left_without_inset__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=100;h=100#0,0,100,100(d=b;bs=c;pos=a;w=10;h=10;mb=10;ml=10#10,0,10,10))",
    ),
    (
      "block_absolute_margin_bottom_left_without_inset__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(d=b;dir=r;bs=c;pos=a;w=10;h=10;mb=10;ml=10#90,0,10,10))",
    ),
    (
      "block_absolute_minmax_bottom_right_max__border_box_ltr", "1|M,M|(d=b;pos=a;w=100;h=100#0,0,100,100(d=b;pos=a;w=100;h=100;xw=40;xh=30;ir=10;ib=10#50,60,40,30))",
    ),
    (
      "block_absolute_minmax_bottom_right_max__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=100;h=100#0,0,100,100(d=b;dir=r;pos=a;w=100;h=100;xw=40;xh=30;ir=10;ib=10#50,60,40,30))",
    ),
    (
      "block_absolute_minmax_bottom_right_max__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=100;h=100#0,0,100,100(d=b;bs=c;pos=a;w=100;h=100;xw=40;xh=30;ir=10;ib=10#50,60,40,30))",
    ),
    (
      "block_absolute_minmax_bottom_right_max__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(d=b;dir=r;bs=c;pos=a;w=100;h=100;xw=40;xh=30;ir=10;ib=10#50,60,40,30))",
    ),
    (
      "block_absolute_minmax_bottom_right_min_max__border_box_ltr", "1|M,M|(d=b;pos=a;w=100;h=100#0,0,100,100(d=b;pos=a;mw=50;mh=60;xw=40;xh=30;ir=10;ib=10#40,30,50,60))",
    ),
    (
      "block_absolute_minmax_bottom_right_min_max__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=100;h=100#0,0,100,100(d=b;dir=r;pos=a;mw=50;mh=60;xw=40;xh=30;ir=10;ib=10#40,30,50,60))",
    ),
    (
      "block_absolute_minmax_bottom_right_min_max__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=100;h=100#0,0,100,100(d=b;bs=c;pos=a;mw=50;mh=60;xw=40;xh=30;ir=10;ib=10#40,30,50,60))",
    ),
    (
      "block_absolute_minmax_bottom_right_min_max__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(d=b;dir=r;bs=c;pos=a;mw=50;mh=60;xw=40;xh=30;ir=10;ib=10#40,30,50,60))",
    ),
    (
      "block_absolute_minmax_bottom_right_min_max_preferred__border_box_ltr", "1|M,M|(d=b;pos=a;w=100;h=100#0,0,100,100(d=b;pos=a;w=200;h=200;mw=50;mh=60;xw=40;xh=30;ir=10;ib=10#40,30,50,60))",
    ),
    (
      "block_absolute_minmax_bottom_right_min_max_preferred__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=100;h=100#0,0,100,100(d=b;dir=r;pos=a;w=200;h=200;mw=50;mh=60;xw=40;xh=30;ir=10;ib=10#40,30,50,60))",
    ),
    (
      "block_absolute_minmax_bottom_right_min_max_preferred__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=100;h=100#0,0,100,100(d=b;bs=c;pos=a;w=200;h=200;mw=50;mh=60;xw=40;xh=30;ir=10;ib=10#40,30,50,60))",
    ),
    (
      "block_absolute_minmax_bottom_right_min_max_preferred__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(d=b;dir=r;bs=c;pos=a;w=200;h=200;mw=50;mh=60;xw=40;xh=30;ir=10;ib=10#40,30,50,60))",
    ),
    (
      "block_absolute_minmax_top_left_bottom_right_max__border_box_ltr", "1|M,M|(d=b;pos=a;w=100;h=100#0,0,100,100(d=b;pos=a;xw=40;xh=30;it=10;ir=10;ib=10;il=10#10,10,40,30))",
    ),
    (
      "block_absolute_minmax_top_left_bottom_right_max__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=100;h=100#0,0,100,100(d=b;dir=r;pos=a;xw=40;xh=30;it=10;ir=10;ib=10;il=10#50,10,40,30))",
    ),
    (
      "block_absolute_minmax_top_left_bottom_right_max__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=100;h=100#0,0,100,100(d=b;bs=c;pos=a;xw=40;xh=30;it=10;ir=10;ib=10;il=10#10,10,40,30))",
    ),
    (
      "block_absolute_minmax_top_left_bottom_right_max__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(d=b;dir=r;bs=c;pos=a;xw=40;xh=30;it=10;ir=10;ib=10;il=10#50,10,40,30))",
    ),
    (
      "block_absolute_minmax_top_left_bottom_right_min_max__border_box_ltr", "1|M,M|(d=b;pos=a;w=100;h=100#0,0,100,100(d=b;pos=a;mw=50;mh=60;xw=40;xh=30;it=10;ir=10;ib=10;il=10#10,10,50,60))",
    ),
    (
      "block_absolute_minmax_top_left_bottom_right_min_max__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=100;h=100#0,0,100,100(d=b;dir=r;pos=a;mw=50;mh=60;xw=40;xh=30;it=10;ir=10;ib=10;il=10#40,10,50,60))",
    ),
    (
      "block_absolute_minmax_top_left_bottom_right_min_max__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=100;h=100#0,0,100,100(d=b;bs=c;pos=a;mw=50;mh=60;xw=40;xh=30;it=10;ir=10;ib=10;il=10#10,10,50,60))",
    ),
    (
      "block_absolute_minmax_top_left_bottom_right_min_max__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(d=b;dir=r;bs=c;pos=a;mw=50;mh=60;xw=40;xh=30;it=10;ir=10;ib=10;il=10#40,10,50,60))",
    ),
    (
      "block_absolute_no_styles__border_box_ltr", "1|M,M|(d=b;pos=a#0,0,50,10(d=b;pos=r;w=50;h=10#0,0,50,10)(d=b;pos=a#0,10,0,0))",
    ),
    (
      "block_absolute_no_styles__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a#0,0,50,10(d=b;dir=r;pos=r;w=50;h=10#0,0,50,10)(d=b;dir=r;pos=a#50,10,0,0))",
    ),
    (
      "block_absolute_no_styles__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a#0,0,50,10(d=b;bs=c;pos=r;w=50;h=10#0,0,50,10)(d=b;bs=c;pos=a#0,10,0,0))",
    ),
    (
      "block_absolute_no_styles__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a#0,0,50,10(d=b;dir=r;bs=c;pos=r;w=50;h=10#0,0,50,10)(d=b;dir=r;bs=c;pos=a#50,10,0,0))",
    ),
    (
      "block_absolute_padding_border_overrides_max_size__border_box_ltr", "1|M,M|(d=b;pos=a#0,0,0,0(d=b;pos=a;xw=12;xh=12;pt=2;pr=4;pb=6;pl=8;bt=1;br=3;bb=5;bl=7#0,0,22,14))",
    ),
    (
      "block_absolute_padding_border_overrides_max_size__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a#0,0,0,0(d=b;dir=r;pos=a;xw=12;xh=12;pt=2;pr=4;pb=6;pl=8;bt=1;br=3;bb=5;bl=7#-22,0,22,14))",
    ),
    (
      "block_absolute_padding_border_overrides_max_size__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a#0,0,0,0(d=b;bs=c;pos=a;xw=12;xh=12;pt=2;pr=4;pb=6;pl=8;bt=1;br=3;bb=5;bl=7#0,0,22,14))",
    ),
    (
      "block_absolute_padding_border_overrides_max_size__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a#0,0,0,0(d=b;dir=r;bs=c;pos=a;xw=12;xh=12;pt=2;pr=4;pb=6;pl=8;bt=1;br=3;bb=5;bl=7#-22,0,22,14))",
    ),
    (
      "block_absolute_padding_border_overrides_size__border_box_ltr", "1|M,M|(d=b;pos=a#0,0,0,0(d=b;pos=a;w=12;h=12;pt=2;pr=4;pb=6;pl=8;bt=1;br=3;bb=5;bl=7#0,0,22,14))",
    ),
    (
      "block_absolute_padding_border_overrides_size__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a#0,0,0,0(d=b;dir=r;pos=a;w=12;h=12;pt=2;pr=4;pb=6;pl=8;bt=1;br=3;bb=5;bl=7#-22,0,22,14))",
    ),
    (
      "block_absolute_padding_border_overrides_size__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a#0,0,0,0(d=b;bs=c;pos=a;w=12;h=12;pt=2;pr=4;pb=6;pl=8;bt=1;br=3;bb=5;bl=7#0,0,34,26))",
    ),
    (
      "block_absolute_padding_border_overrides_size__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a#0,0,0,0(d=b;dir=r;bs=c;pos=a;w=12;h=12;pt=2;pr=4;pb=6;pl=8;bt=1;br=3;bb=5;bl=7#-34,0,34,26))",
    ),
    (
      "block_absolute_percent_child_of_auto_height_clamped_by_min_height_is_auto__border_box_ltr",
      "1|M,M|(d=b;pos=r;w=200;h=400#0,0,200,400(d=b;pos=a;w=100;mh=300;it=0#0,0,100,300(d=b;pos=r;h=50%#0,0,100,100(d=b;pos=r;h=100#0,0,100,100))))",
    ),
    (
      "block_absolute_percent_child_of_auto_height_clamped_by_min_height_is_auto__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=r;w=200;h=400#0,0,200,400(d=b;dir=r;pos=a;w=100;mh=300;it=0#100,0,100,300(d=b;dir=r;pos=r;h=50%#0,0,100,100(d=b;dir=r;pos=r;h=100#0,0,100,100))))",
    ),
  ])
}

///|
test "gentest/block/part_2" {
  run_gentest_suite([
    (
      "block_absolute_percent_child_of_auto_height_clamped_by_min_height_is_auto__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=r;w=200;h=400#0,0,200,400(d=b;bs=c;pos=a;w=100;mh=300;it=0#0,0,100,300(d=b;bs=c;pos=r;h=50%#0,0,100,100(d=b;bs=c;pos=r;h=100#0,0,100,100))))",
    ),
    (
      "block_absolute_percent_child_of_auto_height_clamped_by_min_height_is_auto__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=r;w=200;h=400#0,0,200,400(d=b;dir=r;bs=c;pos=a;w=100;mh=300;it=0#100,0,100,300(d=b;dir=r;bs=c;pos=r;h=50%#0,0,100,100(d=b;dir=r;bs=c;pos=r;h=100#0,0,100,100))))",
    ),
    (
      "block_absolute_percent_child_of_auto_height_is_auto__border_box_ltr", "1|M,M|(d=b;pos=r;w=200;h=400#0,0,200,400(d=b;pos=a;w=100;it=0#0,0,100,100(d=b;pos=r;h=50%#0,0,100,100(d=b;pos=r;h=100#0,0,100,100))))",
    ),
    (
      "block_absolute_percent_child_of_auto_height_is_auto__border_box_rtl", "1|M,M|(d=b;dir=r;pos=r;w=200;h=400#0,0,200,400(d=b;dir=r;pos=a;w=100;it=0#100,0,100,100(d=b;dir=r;pos=r;h=50%#0,0,100,100(d=b;dir=r;pos=r;h=100#0,0,100,100))))",
    ),
    (
      "block_absolute_percent_child_of_auto_height_is_auto__content_box_ltr", "1|M,M|(d=b;bs=c;pos=r;w=200;h=400#0,0,200,400(d=b;bs=c;pos=a;w=100;it=0#0,0,100,100(d=b;bs=c;pos=r;h=50%#0,0,100,100(d=b;bs=c;pos=r;h=100#0,0,100,100))))",
    ),
    (
      "block_absolute_percent_child_of_auto_height_is_auto__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=r;w=200;h=400#0,0,200,400(d=b;dir=r;bs=c;pos=a;w=100;it=0#100,0,100,100(d=b;dir=r;bs=c;pos=r;h=50%#0,0,100,100(d=b;dir=r;bs=c;pos=r;h=100#0,0,100,100))))",
    ),
    (
      "block_absolute_percent_child_of_auto_height_row_flex_is_auto__border_box_ltr",
      "1|M,M|(d=b;pos=r;w=200;h=400#0,0,200,400(pos=a;w=100;it=0#0,0,100,100(d=b;pos=r;w=20;h=50%#0,0,20,100(d=b;pos=r;h=100#0,0,20,100))))",
    ),
    (
      "block_absolute_percent_child_of_auto_height_row_flex_is_auto__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=r;w=200;h=400#0,0,200,400(dir=r;pos=a;w=100;it=0#100,0,100,100(d=b;dir=r;pos=r;w=20;h=50%#80,0,20,100(d=b;dir=r;pos=r;h=100#0,0,20,100))))",
    ),
    (
      "block_absolute_percent_child_of_auto_height_row_flex_is_auto__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=r;w=200;h=400#0,0,200,400(bs=c;pos=a;w=100;it=0#0,0,100,100(d=b;bs=c;pos=r;w=20;h=50%#0,0,20,100(d=b;bs=c;pos=r;h=100#0,0,20,100))))",
    ),
    (
      "block_absolute_percent_child_of_auto_height_row_flex_is_auto__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=r;w=200;h=400#0,0,200,400(dir=r;bs=c;pos=a;w=100;it=0#100,0,100,100(d=b;dir=r;bs=c;pos=r;w=20;h=50%#80,0,20,100(d=b;dir=r;bs=c;pos=r;h=100#0,0,20,100))))",
    ),
    (
      "block_absolute_percent_child_of_fit_content_height_is_auto__border_box_ltr",
      "1|M,M|(d=b;pos=r;w=200;h=400#0,0,200,400(d=b;pos=a;w=100;h=fc;it=0#0,0,100,100(d=b;pos=r;h=50%#0,0,100,100(d=b;pos=r;h=100#0,0,100,100))))",
    ),
    (
      "block_absolute_percent_child_of_fit_content_height_is_auto__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=r;w=200;h=400#0,0,200,400(d=b;dir=r;pos=a;w=100;h=fc;it=0#100,0,100,100(d=b;dir=r;pos=r;h=50%#0,0,100,100(d=b;dir=r;pos=r;h=100#0,0,100,100))))",
    ),
    (
      "block_absolute_percent_child_of_fit_content_height_is_auto__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=r;w=200;h=400#0,0,200,400(d=b;bs=c;pos=a;w=100;h=fc;it=0#0,0,100,100(d=b;bs=c;pos=r;h=50%#0,0,100,100(d=b;bs=c;pos=r;h=100#0,0,100,100))))",
    ),
    (
      "block_absolute_percent_child_of_fit_content_height_is_auto__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=r;w=200;h=400#0,0,200,400(d=b;dir=r;bs=c;pos=a;w=100;h=fc;it=0#100,0,100,100(d=b;dir=r;bs=c;pos=r;h=50%#0,0,100,100(d=b;dir=r;bs=c;pos=r;h=100#0,0,100,100))))",
    ),
    (
      "block_absolute_percent_child_of_inset_stretched_height_resolves__border_box_ltr",
      "1|M,M|(d=b;pos=r;w=200;h=400#0,0,200,400(d=b;pos=a;w=100;it=0;ib=0#0,0,100,400(d=b;pos=r;h=50%#0,0,100,200(d=b;pos=r;h=100#0,0,100,100))))",
    ),
    (
      "block_absolute_percent_child_of_inset_stretched_height_resolves__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=r;w=200;h=400#0,0,200,400(d=b;dir=r;pos=a;w=100;it=0;ib=0#100,0,100,400(d=b;dir=r;pos=r;h=50%#0,0,100,200(d=b;dir=r;pos=r;h=100#0,0,100,100))))",
    ),
    (
      "block_absolute_percent_child_of_inset_stretched_height_resolves__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=r;w=200;h=400#0,0,200,400(d=b;bs=c;pos=a;w=100;it=0;ib=0#0,0,100,400(d=b;bs=c;pos=r;h=50%#0,0,100,200(d=b;bs=c;pos=r;h=100#0,0,100,100))))",
    ),
    (
      "block_absolute_percent_child_of_inset_stretched_height_resolves__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=r;w=200;h=400#0,0,200,400(d=b;dir=r;bs=c;pos=a;w=100;it=0;ib=0#100,0,100,400(d=b;dir=r;bs=c;pos=r;h=50%#0,0,100,200(d=b;dir=r;bs=c;pos=r;h=100#0,0,100,100))))",
    ),
    (
      "block_absolute_percent_child_of_max_content_height_is_auto__border_box_ltr",
      "1|M,M|(d=b;pos=r;w=200;h=400#0,0,200,400(d=b;pos=a;w=100;h=mx;it=0#0,0,100,100(d=b;pos=r;h=50%#0,0,100,100(d=b;pos=r;h=100#0,0,100,100))))",
    ),
    (
      "block_absolute_percent_child_of_max_content_height_is_auto__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=r;w=200;h=400#0,0,200,400(d=b;dir=r;pos=a;w=100;h=mx;it=0#100,0,100,100(d=b;dir=r;pos=r;h=50%#0,0,100,100(d=b;dir=r;pos=r;h=100#0,0,100,100))))",
    ),
    (
      "block_absolute_percent_child_of_max_content_height_is_auto__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=r;w=200;h=400#0,0,200,400(d=b;bs=c;pos=a;w=100;h=mx;it=0#0,0,100,100(d=b;bs=c;pos=r;h=50%#0,0,100,100(d=b;bs=c;pos=r;h=100#0,0,100,100))))",
    ),
    (
      "block_absolute_percent_child_of_max_content_height_is_auto__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=r;w=200;h=400#0,0,200,400(d=b;dir=r;bs=c;pos=a;w=100;h=mx;it=0#100,0,100,100(d=b;dir=r;bs=c;pos=r;h=50%#0,0,100,100(d=b;dir=r;bs=c;pos=r;h=100#0,0,100,100))))",
    ),
    (
      "block_absolute_percent_child_of_min_content_height_is_auto__border_box_ltr",
      "1|M,M|(d=b;pos=r;w=200;h=400#0,0,200,400(d=b;pos=a;w=100;h=mn;it=0#0,0,100,100(d=b;pos=r;h=50%#0,0,100,100(d=b;pos=r;h=100#0,0,100,100))))",
    ),
    (
      "block_absolute_percent_child_of_min_content_height_is_auto__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=r;w=200;h=400#0,0,200,400(d=b;dir=r;pos=a;w=100;h=mn;it=0#100,0,100,100(d=b;dir=r;pos=r;h=50%#0,0,100,100(d=b;dir=r;pos=r;h=100#0,0,100,100))))",
    ),
    (
      "block_absolute_percent_child_of_min_content_height_is_auto__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=r;w=200;h=400#0,0,200,400(d=b;bs=c;pos=a;w=100;h=mn;it=0#0,0,100,100(d=b;bs=c;pos=r;h=50%#0,0,100,100(d=b;bs=c;pos=r;h=100#0,0,100,100))))",
    ),
    (
      "block_absolute_percent_child_of_min_content_height_is_auto__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=r;w=200;h=400#0,0,200,400(d=b;dir=r;bs=c;pos=a;w=100;h=mn;it=0#100,0,100,100(d=b;dir=r;bs=c;pos=r;h=50%#0,0,100,100(d=b;dir=r;bs=c;pos=r;h=100#0,0,100,100))))",
    ),
    (
      "block_absolute_resolved_insets__border_box_ltr", "1|M,M|(pos=a#0,0,600,200(d=b;pos=r;w=200;h=200;pt=15;pr=15;pb=15;pl=15;bt=20;br=20;bb=20;bl=20#0,0,200,200(pos=a;it=a;il=a#35,35,0,0)(pos=a;it=0;il=0#20,20,0,0)(pos=a;it=100%;il=100%#180,180,0,0)(pos=a;ir=100%;ib=100%#20,20,0,0)(pos=a;it=30;il=30#50,50,0,0)(pos=a;w=100%;h=100%;it=0;il=0#20,20,160,160))(d=b;ox=s;oy=s;sb=15;pos=r;w=200;h=200;pt=15;pr=15;pb=15;pl=15;bt=20;br=20;bb=20;bl=20#200,0,200,200,0,0(pos=a;it=a;il=a#35,35,0,0)(pos=a;it=0;il=0#20,20,0,0)(pos=a;it=100%;il=100%#165,165,0,0)(pos=a;ir=100%;ib=100%#20,20,0,0)(pos=a;it=30;il=30#50,50,0,0)(pos=a;w=100%;h=100%;it=0;il=0#20,20,145,145))(d=b;pos=r;w=200;h=200;pt=15;pr=15;pb=15;pl=15;bt=20;br=20;bb=20;bl=20#400,0,200,200(d=b;pos=r;w=50;h=10#35,35,50,10)(pos=a;it=a;il=a#35,45,0,0)))",
    ),
    (
      "block_absolute_resolved_insets__border_box_rtl", "1|M,M|(dir=r;pos=a#0,0,600,200(d=b;dir=r;pos=r;w=200;h=200;pt=15;pr=15;pb=15;pl=15;bt=20;br=20;bb=20;bl=20#400,0,200,200(dir=r;pos=a;it=a;il=a#165,35,0,0)(dir=r;pos=a;it=0;il=0#20,20,0,0)(dir=r;pos=a;it=100%;il=100%#180,180,0,0)(dir=r;pos=a;ir=100%;ib=100%#20,20,0,0)(dir=r;pos=a;it=30;il=30#50,50,0,0)(dir=r;pos=a;w=100%;h=100%;it=0;il=0#20,20,160,160))(d=b;dir=r;ox=s;oy=s;sb=15;pos=r;w=200;h=200;pt=15;pr=15;pb=15;pl=15;bt=20;br=20;bb=20;bl=20#200,0,200,200,0,0(dir=r;pos=a;it=a;il=a#165,35,0,0)(dir=r;pos=a;it=0;il=0#35,20,0,0)(dir=r;pos=a;it=100%;il=100%#180,165,0,0)(dir=r;pos=a;ir=100%;ib=100%#35,20,0,0)(dir=r;pos=a;it=30;il=30#65,50,0,0)(dir=r;pos=a;w=100%;h=100%;it=0;il=0#35,20,145,145))(d=b;dir=r;pos=r;w=200;h=200;pt=15;pr=15;pb=15;pl=15;bt=20;br=20;bb=20;bl=20#0,0,200,200(d=b;dir=r;pos=r;w=50;h=10#115,35,50,10)(dir=r;pos=a;it=a;il=a#165,45,0,0)))",
    ),
    (
      "block_absolute_resolved_insets__content_box_ltr", "1|M,M|(bs=c;pos=a#0,0,810,270(d=b;bs=c;pos=r;w=200;h=200;pt=15;pr=15;pb=15;pl=15;bt=20;br=20;bb=20;bl=20#0,0,270,270(bs=c;pos=a;it=a;il=a#35,35,0,0)(bs=c;pos=a;it=0;il=0#20,20,0,0)(bs=c;pos=a;it=100%;il=100%#250,250,0,0)(bs=c;pos=a;ir=100%;ib=100%#20,20,0,0)(bs=c;pos=a;it=30;il=30#50,50,0,0)(bs=c;pos=a;w=100%;h=100%;it=0;il=0#20,20,230,230))(d=b;bs=c;ox=s;oy=s;sb=15;pos=r;w=200;h=200;pt=15;pr=15;pb=15;pl=15;bt=20;br=20;bb=20;bl=20#270,0,270,270,0,0(bs=c;pos=a;it=a;il=a#35,35,0,0)(bs=c;pos=a;it=0;il=0#20,20,0,0)(bs=c;pos=a;it=100%;il=100%#235,235,0,0)(bs=c;pos=a;ir=100%;ib=100%#20,20,0,0)(bs=c;pos=a;it=30;il=30#50,50,0,0)(bs=c;pos=a;w=100%;h=100%;it=0;il=0#20,20,215,215))(d=b;bs=c;pos=r;w=200;h=200;pt=15;pr=15;pb=15;pl=15;bt=20;br=20;bb=20;bl=20#540,0,270,270(d=b;bs=c;pos=r;w=50;h=10#35,35,50,10)(bs=c;pos=a;it=a;il=a#35,45,0,0)))",
    ),
    (
      "block_absolute_resolved_insets__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a#0,0,810,270(d=b;dir=r;bs=c;pos=r;w=200;h=200;pt=15;pr=15;pb=15;pl=15;bt=20;br=20;bb=20;bl=20#540,0,270,270(dir=r;bs=c;pos=a;it=a;il=a#235,35,0,0)(dir=r;bs=c;pos=a;it=0;il=0#20,20,0,0)(dir=r;bs=c;pos=a;it=100%;il=100%#250,250,0,0)(dir=r;bs=c;pos=a;ir=100%;ib=100%#20,20,0,0)(dir=r;bs=c;pos=a;it=30;il=30#50,50,0,0)(dir=r;bs=c;pos=a;w=100%;h=100%;it=0;il=0#20,20,230,230))(d=b;dir=r;bs=c;ox=s;oy=s;sb=15;pos=r;w=200;h=200;pt=15;pr=15;pb=15;pl=15;bt=20;br=20;bb=20;bl=20#270,0,270,270,0,0(dir=r;bs=c;pos=a;it=a;il=a#235,35,0,0)(dir=r;bs=c;pos=a;it=0;il=0#35,20,0,0)(dir=r;bs=c;pos=a;it=100%;il=100%#250,235,0,0)(dir=r;bs=c;pos=a;ir=100%;ib=100%#35,20,0,0)(dir=r;bs=c;pos=a;it=30;il=30#65,50,0,0)(dir=r;bs=c;pos=a;w=100%;h=100%;it=0;il=0#35,20,215,215))(d=b;dir=r;bs=c;pos=r;w=200;h=200;pt=15;pr=15;pb=15;pl=15;bt=20;br=20;bb=20;bl=20#0,0,270,270(d=b;dir=r;bs=c;pos=r;w=50;h=10#185,35,50,10)(dir=r;bs=c;pos=a;it=a;il=a#235,45,0,0)))",
    ),
    (
      "block_absolute_rtl__border_box_ltr", "1|M,M|(d=b;dir=r;pos=r;w=100;h=100#0,0,100,100(pos=a;w=20;h=20;it=10;il=10#10,10,20,20)(pos=a;w=20;h=20;it=40;ir=10#70,40,20,20)(pos=a;w=20;h=20;it=70#80,70,20,20))",
    ),
    (
      "block_absolute_rtl__border_box_rtl", "1|M,M|(d=b;dir=r;pos=r;w=100;h=100#0,0,100,100(dir=r;pos=a;w=20;h=20;it=10;il=10#10,10,20,20)(dir=r;pos=a;w=20;h=20;it=40;ir=10#70,40,20,20)(dir=r;pos=a;w=20;h=20;it=70#80,70,20,20))",
    ),
    (
      "block_absolute_rtl__content_box_ltr", "1|M,M|(d=b;dir=r;bs=c;pos=r;w=100;h=100#0,0,100,100(bs=c;pos=a;w=20;h=20;it=10;il=10#10,10,20,20)(bs=c;pos=a;w=20;h=20;it=40;ir=10#70,40,20,20)(bs=c;pos=a;w=20;h=20;it=70#80,70,20,20))",
    ),
    (
      "block_absolute_rtl__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=r;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=a;w=20;h=20;it=10;il=10#10,10,20,20)(dir=r;bs=c;pos=a;w=20;h=20;it=40;ir=10#70,40,20,20)(dir=r;bs=c;pos=a;w=20;h=20;it=70#80,70,20,20))",
    ),
    (
      "block_absolute_safe_static_outer_cb_tentative__border_box_ltr", "1|M,M|(d=b;pos=r;w=200;h=200;bt=3;br=3;bb=3;bl=3#0,0,200,200(d=b;w=30;h=25;pt=2;pr=1;pb=2;pl=1;bt=1;br=1;bb=1;bl=1#3,3,30,25(pos=a;w=45;h=35;js=S:e#3,6,45,35)(pos=a;w=15;h=10;js=S:e#16,6,15,10)(pos=a;w=45;h=35;mt=2;mr=4;mb=2;ml=4;js=S:e#7,8,45,35)(pos=a;w=45;h=35;js=U:e#-14,6,45,35))(d=b;pos=r;w=30;h=25;pt=2;pr=1;pb=2;pl=1;bt=1;br=1;bb=1;bl=1#3,28,30,25(pos=a;w=45;h=35;js=S:e#1,3,45,35)(pos=a;w=15;h=10;js=S:e#13,3,15,10)))",
    ),
    (
      "block_absolute_safe_static_outer_cb_tentative__border_box_rtl", "1|M,M|(d=b;dir=r;pos=r;w=200;h=200;bt=3;br=3;bb=3;bl=3#0,0,200,200(d=b;dir=r;w=30;h=25;pt=2;pr=1;pb=2;pl=1;bt=1;br=1;bb=1;bl=1#167,3,30,25(dir=r;pos=a;w=45;h=35;js=S:e#152,6,45,35)(dir=r;pos=a;w=15;h=10;js=S:e#169,6,15,10)(dir=r;pos=a;w=45;h=35;mt=2;mr=4;mb=2;ml=4;js=S:e#148,8,45,35)(dir=r;pos=a;w=45;h=35;js=U:e#169,6,45,35))(d=b;dir=r;pos=r;w=30;h=25;pt=2;pr=1;pb=2;pl=1;bt=1;br=1;bb=1;bl=1#167,28,30,25(dir=r;pos=a;w=45;h=35;js=S:e#-16,3,45,35)(dir=r;pos=a;w=15;h=10;js=S:e#2,3,15,10)))",
    ),
    (
      "block_absolute_safe_static_outer_cb_tentative__content_box_ltr", "1|M,M|(d=b;bs=c;pos=r;w=200;h=200;bt=3;br=3;bb=3;bl=3#0,0,206,206(d=b;bs=c;w=30;h=25;pt=2;pr=1;pb=2;pl=1;bt=1;br=1;bb=1;bl=1#3,3,34,31(bs=c;pos=a;w=45;h=35;js=S:e#3,6,45,35)(bs=c;pos=a;w=15;h=10;js=S:e#20,6,15,10)(bs=c;pos=a;w=45;h=35;mt=2;mr=4;mb=2;ml=4;js=S:e#7,8,45,35)(bs=c;pos=a;w=45;h=35;js=U:e#-10,6,45,35))(d=b;bs=c;pos=r;w=30;h=25;pt=2;pr=1;pb=2;pl=1;bt=1;br=1;bb=1;bl=1#3,34,34,31(bs=c;pos=a;w=45;h=35;js=S:e#1,3,45,35)(bs=c;pos=a;w=15;h=10;js=S:e#17,3,15,10)))",
    ),
    (
      "block_absolute_safe_static_outer_cb_tentative__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=r;w=200;h=200;bt=3;br=3;bb=3;bl=3#0,0,206,206(d=b;dir=r;bs=c;w=30;h=25;pt=2;pr=1;pb=2;pl=1;bt=1;br=1;bb=1;bl=1#169,3,34,31(dir=r;bs=c;pos=a;w=45;h=35;js=S:e#158,6,45,35)(dir=r;bs=c;pos=a;w=15;h=10;js=S:e#171,6,15,10)(dir=r;bs=c;pos=a;w=45;h=35;mt=2;mr=4;mb=2;ml=4;js=S:e#154,8,45,35)(dir=r;bs=c;pos=a;w=45;h=35;js=U:e#171,6,45,35))(d=b;dir=r;bs=c;pos=r;w=30;h=25;pt=2;pr=1;pb=2;pl=1;bt=1;br=1;bb=1;bl=1#169,34,34,31(dir=r;bs=c;pos=a;w=45;h=35;js=S:e#-12,3,45,35)(dir=r;bs=c;pos=a;w=15;h=10;js=S:e#2,3,15,10)))",
    ),
    (
      "block_absolute_shrink_to_fit_excludes_inset__border_box_ltr", "1|M,M|(d=b;pos=a#0,0,100,400(d=b;pos=r;w=100;h=100#0,0,100,100(pos=a;il=60;fw=w#60,0,40,30(pos=r;w=30;h=10;fs=0#0,0,30,10)(pos=r;w=30;h=10;fs=0#0,10,30,10)(pos=r;w=30;h=10;fs=0#0,20,30,10)))(d=b;pos=r;w=100;h=100#0,100,100,100(pos=a;ir=60;fw=w#0,0,40,30(pos=r;w=30;h=10;fs=0#0,0,30,10)(pos=r;w=30;h=10;fs=0#0,10,30,10)(pos=r;w=30;h=10;fs=0#0,20,30,10)))(d=b;pos=r;w=100;h=100#0,200,100,100(pos=a;il=40;ml=20;fw=w#60,0,40,30(pos=r;w=30;h=10;fs=0#0,0,30,10)(pos=r;w=30;h=10;fs=0#0,10,30,10)(pos=r;w=30;h=10;fs=0#0,20,30,10)))(d=b;pos=r;w=100;h=100#0,300,100,100(pos=a;ml=60;fw=w#60,0,40,30(pos=r;w=30;h=10;fs=0#0,0,30,10)(pos=r;w=30;h=10;fs=0#0,10,30,10)(pos=r;w=30;h=10;fs=0#0,20,30,10))))",
    ),
    (
      "block_absolute_shrink_to_fit_excludes_inset__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a#0,0,100,400(d=b;dir=r;pos=r;w=100;h=100#0,0,100,100(dir=r;pos=a;il=60;fw=w#60,0,40,30(dir=r;pos=r;w=30;h=10;fs=0#10,0,30,10)(dir=r;pos=r;w=30;h=10;fs=0#10,10,30,10)(dir=r;pos=r;w=30;h=10;fs=0#10,20,30,10)))(d=b;dir=r;pos=r;w=100;h=100#0,100,100,100(dir=r;pos=a;ir=60;fw=w#0,0,40,30(dir=r;pos=r;w=30;h=10;fs=0#10,0,30,10)(dir=r;pos=r;w=30;h=10;fs=0#10,10,30,10)(dir=r;pos=r;w=30;h=10;fs=0#10,20,30,10)))(d=b;dir=r;pos=r;w=100;h=100#0,200,100,100(dir=r;pos=a;il=40;ml=20;fw=w#60,0,40,30(dir=r;pos=r;w=30;h=10;fs=0#10,0,30,10)(dir=r;pos=r;w=30;h=10;fs=0#10,10,30,10)(dir=r;pos=r;w=30;h=10;fs=0#10,20,30,10)))(d=b;dir=r;pos=r;w=100;h=100#0,300,100,100(dir=r;pos=a;ml=60;fw=w#60,0,40,30(dir=r;pos=r;w=30;h=10;fs=0#10,0,30,10)(dir=r;pos=r;w=30;h=10;fs=0#10,10,30,10)(dir=r;pos=r;w=30;h=10;fs=0#10,20,30,10))))",
    ),
    (
      "block_absolute_shrink_to_fit_excludes_inset__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a#0,0,100,400(d=b;bs=c;pos=r;w=100;h=100#0,0,100,100(bs=c;pos=a;il=60;fw=w#60,0,40,30(bs=c;pos=r;w=30;h=10;fs=0#0,0,30,10)(bs=c;pos=r;w=30;h=10;fs=0#0,10,30,10)(bs=c;pos=r;w=30;h=10;fs=0#0,20,30,10)))(d=b;bs=c;pos=r;w=100;h=100#0,100,100,100(bs=c;pos=a;ir=60;fw=w#0,0,40,30(bs=c;pos=r;w=30;h=10;fs=0#0,0,30,10)(bs=c;pos=r;w=30;h=10;fs=0#0,10,30,10)(bs=c;pos=r;w=30;h=10;fs=0#0,20,30,10)))(d=b;bs=c;pos=r;w=100;h=100#0,200,100,100(bs=c;pos=a;il=40;ml=20;fw=w#60,0,40,30(bs=c;pos=r;w=30;h=10;fs=0#0,0,30,10)(bs=c;pos=r;w=30;h=10;fs=0#0,10,30,10)(bs=c;pos=r;w=30;h=10;fs=0#0,20,30,10)))(d=b;bs=c;pos=r;w=100;h=100#0,300,100,100(bs=c;pos=a;ml=60;fw=w#60,0,40,30(bs=c;pos=r;w=30;h=10;fs=0#0,0,30,10)(bs=c;pos=r;w=30;h=10;fs=0#0,10,30,10)(bs=c;pos=r;w=30;h=10;fs=0#0,20,30,10))))",
    ),
    (
      "block_absolute_shrink_to_fit_excludes_inset__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a#0,0,100,400(d=b;dir=r;bs=c;pos=r;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=a;il=60;fw=w#60,0,40,30(dir=r;bs=c;pos=r;w=30;h=10;fs=0#10,0,30,10)(dir=r;bs=c;pos=r;w=30;h=10;fs=0#10,10,30,10)(dir=r;bs=c;pos=r;w=30;h=10;fs=0#10,20,30,10)))(d=b;dir=r;bs=c;pos=r;w=100;h=100#0,100,100,100(dir=r;bs=c;pos=a;ir=60;fw=w#0,0,40,30(dir=r;bs=c;pos=r;w=30;h=10;fs=0#10,0,30,10)(dir=r;bs=c;pos=r;w=30;h=10;fs=0#10,10,30,10)(dir=r;bs=c;pos=r;w=30;h=10;fs=0#10,20,30,10)))(d=b;dir=r;bs=c;pos=r;w=100;h=100#0,200,100,100(dir=r;bs=c;pos=a;il=40;ml=20;fw=w#60,0,40,30(dir=r;bs=c;pos=r;w=30;h=10;fs=0#10,0,30,10)(dir=r;bs=c;pos=r;w=30;h=10;fs=0#10,10,30,10)(dir=r;bs=c;pos=r;w=30;h=10;fs=0#10,20,30,10)))(d=b;dir=r;bs=c;pos=r;w=100;h=100#0,300,100,100(dir=r;bs=c;pos=a;ml=60;fw=w#60,0,40,30(dir=r;bs=c;pos=r;w=30;h=10;fs=0#10,0,30,10)(dir=r;bs=c;pos=r;w=30;h=10;fs=0#10,10,30,10)(dir=r;bs=c;pos=r;w=30;h=10;fs=0#10,20,30,10))))",
    ),
    (
      "block_absolute_shrink_to_fit_excludes_inset_vertical__border_box_ltr", "1|M,M|(d=b;pos=a#0,0,100,300(d=b;pos=r;w=100;h=100#0,0,100,100(pos=a;it=60;fd=c;fw=w#0,60,10,90(pos=r;w=10;h=30;fs=0#0,0,10,30)(pos=r;w=10;h=30;fs=0#0,30,10,30)(pos=r;w=10;h=30;fs=0#0,60,10,30)))(d=b;pos=r;w=100;h=100#0,100,100,100(pos=a;ib=60;fd=c;fw=w#0,-50,10,90(pos=r;w=10;h=30;fs=0#0,0,10,30)(pos=r;w=10;h=30;fs=0#0,30,10,30)(pos=r;w=10;h=30;fs=0#0,60,10,30)))(d=b;pos=r;w=100;h=100#0,200,100,100(pos=a;it=40;mt=20;fd=c;fw=w#0,60,10,90(pos=r;w=10;h=30;fs=0#0,0,10,30)(pos=r;w=10;h=30;fs=0#0,30,10,30)(pos=r;w=10;h=30;fs=0#0,60,10,30))))",
    ),
    (
      "block_absolute_shrink_to_fit_excludes_inset_vertical__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a#0,0,100,300(d=b;dir=r;pos=r;w=100;h=100#0,0,100,100(dir=r;pos=a;it=60;fd=c;fw=w#90,60,10,90(dir=r;pos=r;w=10;h=30;fs=0#0,0,10,30)(dir=r;pos=r;w=10;h=30;fs=0#0,30,10,30)(dir=r;pos=r;w=10;h=30;fs=0#0,60,10,30)))(d=b;dir=r;pos=r;w=100;h=100#0,100,100,100(dir=r;pos=a;ib=60;fd=c;fw=w#90,-50,10,90(dir=r;pos=r;w=10;h=30;fs=0#0,0,10,30)(dir=r;pos=r;w=10;h=30;fs=0#0,30,10,30)(dir=r;pos=r;w=10;h=30;fs=0#0,60,10,30)))(d=b;dir=r;pos=r;w=100;h=100#0,200,100,100(dir=r;pos=a;it=40;mt=20;fd=c;fw=w#90,60,10,90(dir=r;pos=r;w=10;h=30;fs=0#0,0,10,30)(dir=r;pos=r;w=10;h=30;fs=0#0,30,10,30)(dir=r;pos=r;w=10;h=30;fs=0#0,60,10,30))))",
    ),
    (
      "block_absolute_shrink_to_fit_excludes_inset_vertical__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a#0,0,100,300(d=b;bs=c;pos=r;w=100;h=100#0,0,100,100(bs=c;pos=a;it=60;fd=c;fw=w#0,60,10,90(bs=c;pos=r;w=10;h=30;fs=0#0,0,10,30)(bs=c;pos=r;w=10;h=30;fs=0#0,30,10,30)(bs=c;pos=r;w=10;h=30;fs=0#0,60,10,30)))(d=b;bs=c;pos=r;w=100;h=100#0,100,100,100(bs=c;pos=a;ib=60;fd=c;fw=w#0,-50,10,90(bs=c;pos=r;w=10;h=30;fs=0#0,0,10,30)(bs=c;pos=r;w=10;h=30;fs=0#0,30,10,30)(bs=c;pos=r;w=10;h=30;fs=0#0,60,10,30)))(d=b;bs=c;pos=r;w=100;h=100#0,200,100,100(bs=c;pos=a;it=40;mt=20;fd=c;fw=w#0,60,10,90(bs=c;pos=r;w=10;h=30;fs=0#0,0,10,30)(bs=c;pos=r;w=10;h=30;fs=0#0,30,10,30)(bs=c;pos=r;w=10;h=30;fs=0#0,60,10,30))))",
    ),
    (
      "block_absolute_shrink_to_fit_excludes_inset_vertical__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a#0,0,100,300(d=b;dir=r;bs=c;pos=r;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=a;it=60;fd=c;fw=w#90,60,10,90(dir=r;bs=c;pos=r;w=10;h=30;fs=0#0,0,10,30)(dir=r;bs=c;pos=r;w=10;h=30;fs=0#0,30,10,30)(dir=r;bs=c;pos=r;w=10;h=30;fs=0#0,60,10,30)))(d=b;dir=r;bs=c;pos=r;w=100;h=100#0,100,100,100(dir=r;bs=c;pos=a;ib=60;fd=c;fw=w#90,-50,10,90(dir=r;bs=c;pos=r;w=10;h=30;fs=0#0,0,10,30)(dir=r;bs=c;pos=r;w=10;h=30;fs=0#0,30,10,30)(dir=r;bs=c;pos=r;w=10;h=30;fs=0#0,60,10,30)))(d=b;dir=r;bs=c;pos=r;w=100;h=100#0,200,100,100(dir=r;bs=c;pos=a;it=40;mt=20;fd=c;fw=w#90,60,10,90(dir=r;bs=c;pos=r;w=10;h=30;fs=0#0,0,10,30)(dir=r;bs=c;pos=r;w=10;h=30;fs=0#0,30,10,30)(dir=r;bs=c;pos=r;w=10;h=30;fs=0#0,60,10,30))))",
    ),
    (
      "block_absolute_shrink_to_fit_negative_inset__border_box_ltr", "1|M,M|(d=b;pos=a#0,0,100,300(d=b;pos=r;w=100;h=100#0,0,100,100(pos=a;il=-50;fw=w#-50,0,150,20(pos=r;w=40;h=10;fs=0#0,0,40,10)(pos=r;w=40;h=10;fs=0#40,0,40,10)(pos=r;w=40;h=10;fs=0#80,0,40,10)(pos=r;w=40;h=10;fs=0#0,10,40,10)(pos=r;w=40;h=10;fs=0#40,10,40,10)))(d=b;pos=r;w=100;h=100#0,100,100,100(pos=a;ir=-50;fw=w#0,0,150,20(pos=r;w=40;h=10;fs=0#0,0,40,10)(pos=r;w=40;h=10;fs=0#40,0,40,10)(pos=r;w=40;h=10;fs=0#80,0,40,10)(pos=r;w=40;h=10;fs=0#0,10,40,10)(pos=r;w=40;h=10;fs=0#40,10,40,10)))(d=b;pos=r;w=100;h=100#0,200,100,100(pos=a;ml=-50;fw=w#-50,0,150,20(pos=r;w=40;h=10;fs=0#0,0,40,10)(pos=r;w=40;h=10;fs=0#40,0,40,10)(pos=r;w=40;h=10;fs=0#80,0,40,10)(pos=r;w=40;h=10;fs=0#0,10,40,10)(pos=r;w=40;h=10;fs=0#40,10,40,10))))",
    ),
    (
      "block_absolute_shrink_to_fit_negative_inset__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a#0,0,100,300(d=b;dir=r;pos=r;w=100;h=100#0,0,100,100(dir=r;pos=a;il=-50;fw=w#-50,0,150,20(dir=r;pos=r;w=40;h=10;fs=0#110,0,40,10)(dir=r;pos=r;w=40;h=10;fs=0#70,0,40,10)(dir=r;pos=r;w=40;h=10;fs=0#30,0,40,10)(dir=r;pos=r;w=40;h=10;fs=0#110,10,40,10)(dir=r;pos=r;w=40;h=10;fs=0#70,10,40,10)))(d=b;dir=r;pos=r;w=100;h=100#0,100,100,100(dir=r;pos=a;ir=-50;fw=w#0,0,150,20(dir=r;pos=r;w=40;h=10;fs=0#110,0,40,10)(dir=r;pos=r;w=40;h=10;fs=0#70,0,40,10)(dir=r;pos=r;w=40;h=10;fs=0#30,0,40,10)(dir=r;pos=r;w=40;h=10;fs=0#110,10,40,10)(dir=r;pos=r;w=40;h=10;fs=0#70,10,40,10)))(d=b;dir=r;pos=r;w=100;h=100#0,200,100,100(dir=r;pos=a;ml=-50;fw=w#-50,0,150,20(dir=r;pos=r;w=40;h=10;fs=0#110,0,40,10)(dir=r;pos=r;w=40;h=10;fs=0#70,0,40,10)(dir=r;pos=r;w=40;h=10;fs=0#30,0,40,10)(dir=r;pos=r;w=40;h=10;fs=0#110,10,40,10)(dir=r;pos=r;w=40;h=10;fs=0#70,10,40,10))))",
    ),
    (
      "block_absolute_shrink_to_fit_negative_inset__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a#0,0,100,300(d=b;bs=c;pos=r;w=100;h=100#0,0,100,100(bs=c;pos=a;il=-50;fw=w#-50,0,150,20(bs=c;pos=r;w=40;h=10;fs=0#0,0,40,10)(bs=c;pos=r;w=40;h=10;fs=0#40,0,40,10)(bs=c;pos=r;w=40;h=10;fs=0#80,0,40,10)(bs=c;pos=r;w=40;h=10;fs=0#0,10,40,10)(bs=c;pos=r;w=40;h=10;fs=0#40,10,40,10)))(d=b;bs=c;pos=r;w=100;h=100#0,100,100,100(bs=c;pos=a;ir=-50;fw=w#0,0,150,20(bs=c;pos=r;w=40;h=10;fs=0#0,0,40,10)(bs=c;pos=r;w=40;h=10;fs=0#40,0,40,10)(bs=c;pos=r;w=40;h=10;fs=0#80,0,40,10)(bs=c;pos=r;w=40;h=10;fs=0#0,10,40,10)(bs=c;pos=r;w=40;h=10;fs=0#40,10,40,10)))(d=b;bs=c;pos=r;w=100;h=100#0,200,100,100(bs=c;pos=a;ml=-50;fw=w#-50,0,150,20(bs=c;pos=r;w=40;h=10;fs=0#0,0,40,10)(bs=c;pos=r;w=40;h=10;fs=0#40,0,40,10)(bs=c;pos=r;w=40;h=10;fs=0#80,0,40,10)(bs=c;pos=r;w=40;h=10;fs=0#0,10,40,10)(bs=c;pos=r;w=40;h=10;fs=0#40,10,40,10))))",
    ),
    (
      "block_absolute_shrink_to_fit_negative_inset__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a#0,0,100,300(d=b;dir=r;bs=c;pos=r;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=a;il=-50;fw=w#-50,0,150,20(dir=r;bs=c;pos=r;w=40;h=10;fs=0#110,0,40,10)(dir=r;bs=c;pos=r;w=40;h=10;fs=0#70,0,40,10)(dir=r;bs=c;pos=r;w=40;h=10;fs=0#30,0,40,10)(dir=r;bs=c;pos=r;w=40;h=10;fs=0#110,10,40,10)(dir=r;bs=c;pos=r;w=40;h=10;fs=0#70,10,40,10)))(d=b;dir=r;bs=c;pos=r;w=100;h=100#0,100,100,100(dir=r;bs=c;pos=a;ir=-50;fw=w#0,0,150,20(dir=r;bs=c;pos=r;w=40;h=10;fs=0#110,0,40,10)(dir=r;bs=c;pos=r;w=40;h=10;fs=0#70,0,40,10)(dir=r;bs=c;pos=r;w=40;h=10;fs=0#30,0,40,10)(dir=r;bs=c;pos=r;w=40;h=10;fs=0#110,10,40,10)(dir=r;bs=c;pos=r;w=40;h=10;fs=0#70,10,40,10)))(d=b;dir=r;bs=c;pos=r;w=100;h=100#0,200,100,100(dir=r;bs=c;pos=a;ml=-50;fw=w#-50,0,150,20(dir=r;bs=c;pos=r;w=40;h=10;fs=0#110,0,40,10)(dir=r;bs=c;pos=r;w=40;h=10;fs=0#70,0,40,10)(dir=r;bs=c;pos=r;w=40;h=10;fs=0#30,0,40,10)(dir=r;bs=c;pos=r;w=40;h=10;fs=0#110,10,40,10)(dir=r;bs=c;pos=r;w=40;h=10;fs=0#70,10,40,10))))",
    ),
    (
      "block_absolute_width_keywords__border_box_ltr", "1|M,M|(d=b;pos=r;w=120;h=120#0,0,120,120(pos=a;w=st;it=0;tx=2.2#0,0,120,10)(pos=a;w=fc;it=30;tx=2.2#0,30,40,10)(pos=a;w=mn;it=60;tx=2.2#0,60,20,20)(pos=a;w=mx;it=90;tx=2.2#0,90,40,10))",
    ),
    (
      "block_absolute_width_keywords__border_box_rtl", "1|M,M|(d=b;dir=r;pos=r;w=120;h=120#0,0,120,120(dir=r;pos=a;w=st;it=0;tx=2.2#0,0,120,10)(dir=r;pos=a;w=fc;it=30;tx=2.2#80,30,40,10)(dir=r;pos=a;w=mn;it=60;tx=2.2#100,60,20,20)(dir=r;pos=a;w=mx;it=90;tx=2.2#80,90,40,10))",
    ),
    (
      "block_absolute_width_keywords__content_box_ltr", "1|M,M|(d=b;bs=c;pos=r;w=120;h=120#0,0,120,120(bs=c;pos=a;w=st;it=0;tx=2.2#0,0,120,10)(bs=c;pos=a;w=fc;it=30;tx=2.2#0,30,40,10)(bs=c;pos=a;w=mn;it=60;tx=2.2#0,60,20,20)(bs=c;pos=a;w=mx;it=90;tx=2.2#0,90,40,10))",
    ),
    (
      "block_absolute_width_keywords__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=r;w=120;h=120#0,0,120,120(dir=r;bs=c;pos=a;w=st;it=0;tx=2.2#0,0,120,10)(dir=r;bs=c;pos=a;w=fc;it=30;tx=2.2#80,30,40,10)(dir=r;bs=c;pos=a;w=mn;it=60;tx=2.2#100,60,20,20)(dir=r;bs=c;pos=a;w=mx;it=90;tx=2.2#80,90,40,10))",
    ),
    (
      "block_absolute_width_stretch_inset_margin__border_box_ltr", "1|M,M|(d=b;pos=r;w=120;h=120#0,0,120,120(pos=a;w=st;it=0;il=10;mr=5;tx=2.2#10,0,105,10)(pos=a;w=st;it=40;ir=20;tx=2.2#0,40,100,10)(pos=a;w=20;h=st;it=0;il=10;tx=2#10,0,20,120))",
    ),
    (
      "block_absolute_width_stretch_inset_margin__border_box_rtl", "1|M,M|(d=b;dir=r;pos=r;w=120;h=120#0,0,120,120(dir=r;pos=a;w=st;it=0;il=10;mr=5;tx=2.2#10,0,105,10)(dir=r;pos=a;w=st;it=40;ir=20;tx=2.2#0,40,100,10)(dir=r;pos=a;w=20;h=st;it=0;il=10;tx=2#10,0,20,120))",
    ),
    (
      "block_absolute_width_stretch_inset_margin__content_box_ltr", "1|M,M|(d=b;bs=c;pos=r;w=120;h=120#0,0,120,120(bs=c;pos=a;w=st;it=0;il=10;mr=5;tx=2.2#10,0,105,10)(bs=c;pos=a;w=st;it=40;ir=20;tx=2.2#0,40,100,10)(bs=c;pos=a;w=20;h=st;it=0;il=10;tx=2#10,0,20,120))",
    ),
    (
      "block_absolute_width_stretch_inset_margin__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=r;w=120;h=120#0,0,120,120(dir=r;bs=c;pos=a;w=st;it=0;il=10;mr=5;tx=2.2#10,0,105,10)(dir=r;bs=c;pos=a;w=st;it=40;ir=20;tx=2.2#0,40,100,10)(dir=r;bs=c;pos=a;w=20;h=st;it=0;il=10;tx=2#10,0,20,120))",
    ),
    (
      "block_align_baseline_child__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;ai=b#0,0,100,100(d=b;pos=r;w=50;h=50#0,0,50,50)(d=b;pos=r;w=50;h=20#50,30,50,20(pos=r;w=50;h=10#0,0,50,10)))",
    ),
    (
      "block_align_baseline_child__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;ai=b#0,0,100,100(d=b;dir=r;pos=r;w=50;h=50#50,0,50,50)(d=b;dir=r;pos=r;w=50;h=20#0,30,50,20(dir=r;pos=r;w=50;h=10#0,0,50,10)))",
    ),
    (
      "block_align_baseline_child__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;ai=b#0,0,100,100(d=b;bs=c;pos=r;w=50;h=50#0,0,50,50)(d=b;bs=c;pos=r;w=50;h=20#50,30,50,20(bs=c;pos=r;w=50;h=10#0,0,50,10)))",
    ),
    (
      "block_align_baseline_child__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;ai=b#0,0,100,100(d=b;dir=r;bs=c;pos=r;w=50;h=50#50,0,50,50)(d=b;dir=r;bs=c;pos=r;w=50;h=20#0,30,50,20(dir=r;bs=c;pos=r;w=50;h=10#0,0,50,10)))",
    ),
    (
      "block_align_baseline_child_margin__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;ai=b#0,0,100,100(d=b;pos=r;w=50;h=50;mt=5;mr=5;mb=5;ml=5#5,5,40,50)(d=b;pos=r;w=50;h=20#50,35,50,20(pos=r;w=50;h=10;mt=5;mr=5;mb=5;ml=5#5,5,50,10)))",
    ),
    (
      "block_align_baseline_child_margin__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;ai=b#0,0,100,100(d=b;dir=r;pos=r;w=50;h=50;mt=5;mr=5;mb=5;ml=5#55,5,40,50)(d=b;dir=r;pos=r;w=50;h=20#0,35,50,20(dir=r;pos=r;w=50;h=10;mt=5;mr=5;mb=5;ml=5#-5,5,50,10)))",
    ),
    (
      "block_align_baseline_child_margin__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;ai=b#0,0,100,100(d=b;bs=c;pos=r;w=50;h=50;mt=5;mr=5;mb=5;ml=5#5,5,40,50)(d=b;bs=c;pos=r;w=50;h=20#50,35,50,20(bs=c;pos=r;w=50;h=10;mt=5;mr=5;mb=5;ml=5#5,5,50,10)))",
    ),
    (
      "block_align_baseline_child_margin__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;ai=b#0,0,100,100(d=b;dir=r;bs=c;pos=r;w=50;h=50;mt=5;mr=5;mb=5;ml=5#55,5,40,50)(d=b;dir=r;bs=c;pos=r;w=50;h=20#0,35,50,20(dir=r;bs=c;pos=r;w=50;h=10;mt=5;mr=5;mb=5;ml=5#-5,5,50,10)))",
    ),
    (
      "block_align_baseline_child_margin_percent__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;ai=b#0,0,100,100(d=b;pos=r;w=50;h=50;mt=5%;mr=5%;mb=5%;ml=5%#5,5,40,50)(d=b;pos=r;w=50;h=20#50,35,50,20(d=b;pos=r;w=50;h=10;mt=1%;mr=1%;mb=1%;ml=1%#1,1,50,10)))",
    ),
    (
      "block_align_baseline_child_margin_percent__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;ai=b#0,0,100,100(d=b;dir=r;pos=r;w=50;h=50;mt=5%;mr=5%;mb=5%;ml=5%#55,5,40,50)(d=b;dir=r;pos=r;w=50;h=20#0,35,50,20(d=b;dir=r;pos=r;w=50;h=10;mt=1%;mr=1%;mb=1%;ml=1%#0,1,50,10)))",
    ),
    (
      "block_align_baseline_child_margin_percent__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;ai=b#0,0,100,100(d=b;bs=c;pos=r;w=50;h=50;mt=5%;mr=5%;mb=5%;ml=5%#5,5,40,50)(d=b;bs=c;pos=r;w=50;h=20#50,35,50,20(d=b;bs=c;pos=r;w=50;h=10;mt=1%;mr=1%;mb=1%;ml=1%#1,1,50,10)))",
    ),
    (
      "block_align_baseline_child_margin_percent__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;ai=b#0,0,100,100(d=b;dir=r;bs=c;pos=r;w=50;h=50;mt=5%;mr=5%;mb=5%;ml=5%#55,5,40,50)(d=b;dir=r;bs=c;pos=r;w=50;h=20#0,35,50,20(d=b;dir=r;bs=c;pos=r;w=50;h=10;mt=1%;mr=1%;mb=1%;ml=1%#0,1,50,10)))",
    ),
    (
      "block_align_baseline_child_padding__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;pt=5;pr=5;pb=5;pl=5;ai=b#0,0,100,100(d=b;pos=r;w=50;h=50#5,5,40,50)(d=b;pos=r;w=50;h=20;pt=5;pr=5;pb=5;pl=5#45,35,50,20(d=b;pos=r;w=50;h=10#5,5,50,10)))",
    ),
    (
      "block_align_baseline_child_padding__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;pt=5;pr=5;pb=5;pl=5;ai=b#0,0,100,100(d=b;dir=r;pos=r;w=50;h=50#55,5,40,50)(d=b;dir=r;pos=r;w=50;h=20;pt=5;pr=5;pb=5;pl=5#5,35,50,20(d=b;dir=r;pos=r;w=50;h=10#-5,5,50,10)))",
    ),
    (
      "block_align_baseline_child_padding__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;pt=5;pr=5;pb=5;pl=5;ai=b#0,0,110,110(d=b;bs=c;pos=r;w=50;h=50#5,5,40,50)(d=b;bs=c;pos=r;w=50;h=20;pt=5;pr=5;pb=5;pl=5#45,25,60,30(d=b;bs=c;pos=r;w=50;h=10#5,5,50,10)))",
    ),
    (
      "block_align_baseline_child_padding__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;pt=5;pr=5;pb=5;pl=5;ai=b#0,0,110,110(d=b;dir=r;bs=c;pos=r;w=50;h=50#65,5,40,50)(d=b;dir=r;bs=c;pos=r;w=50;h=20;pt=5;pr=5;pb=5;pl=5#5,25,60,30(d=b;dir=r;bs=c;pos=r;w=50;h=10#5,5,50,10)))",
    ),
    (
      "block_align_baseline_child_top2__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;ai=b#0,0,100,100(d=b;pos=r;w=50;h=50#0,0,50,50)(d=b;pos=r;w=50;h=20;it=5#50,35,50,20(d=b;pos=r;w=50;h=10#0,0,50,10)))",
    ),
    (
      "block_align_baseline_child_top2__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;ai=b#0,0,100,100(d=b;dir=r;pos=r;w=50;h=50#50,0,50,50)(d=b;dir=r;pos=r;w=50;h=20;it=5#0,35,50,20(d=b;dir=r;pos=r;w=50;h=10#0,0,50,10)))",
    ),
    (
      "block_align_baseline_child_top2__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;ai=b#0,0,100,100(d=b;bs=c;pos=r;w=50;h=50#0,0,50,50)(d=b;bs=c;pos=r;w=50;h=20;it=5#50,35,50,20(d=b;bs=c;pos=r;w=50;h=10#0,0,50,10)))",
    ),
    (
      "block_align_baseline_child_top2__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;ai=b#0,0,100,100(d=b;dir=r;bs=c;pos=r;w=50;h=50#50,0,50,50)(d=b;dir=r;bs=c;pos=r;w=50;h=20;it=5#0,35,50,20(d=b;dir=r;bs=c;pos=r;w=50;h=10#0,0,50,10)))",
    ),
    (
      "block_align_baseline_child_top__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;ai=b#0,0,100,100(d=b;pos=r;w=50;h=50;it=10#0,10,50,50)(d=b;pos=r;w=50;h=20#50,30,50,20(d=b;pos=r;w=50;h=10#0,0,50,10)))",
    ),
    (
      "block_align_baseline_child_top__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;ai=b#0,0,100,100(d=b;dir=r;pos=r;w=50;h=50;it=10#50,10,50,50)(d=b;dir=r;pos=r;w=50;h=20#0,30,50,20(d=b;dir=r;pos=r;w=50;h=10#0,0,50,10)))",
    ),
    (
      "block_align_baseline_child_top__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;ai=b#0,0,100,100(d=b;bs=c;pos=r;w=50;h=50;it=10#0,10,50,50)(d=b;bs=c;pos=r;w=50;h=20#50,30,50,20(d=b;bs=c;pos=r;w=50;h=10#0,0,50,10)))",
    ),
    (
      "block_align_baseline_child_top__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;ai=b#0,0,100,100(d=b;dir=r;bs=c;pos=r;w=50;h=50;it=10#50,10,50,50)(d=b;dir=r;bs=c;pos=r;w=50;h=20#0,30,50,20(d=b;dir=r;bs=c;pos=r;w=50;h=10#0,0,50,10)))",
    ),
    (
      "block_align_baseline_double_nested_child__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;ai=b#0,0,100,100(d=b;pos=r;w=50;h=50#0,0,50,50(d=b;pos=r;w=50;h=20#0,0,50,20))(d=b;pos=r;w=50;h=20#50,30,50,20(d=b;pos=r;w=50;h=15#0,0,50,15)))",
    ),
    (
      "block_align_baseline_double_nested_child__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;ai=b#0,0,100,100(d=b;dir=r;pos=r;w=50;h=50#50,0,50,50(d=b;dir=r;pos=r;w=50;h=20#0,0,50,20))(d=b;dir=r;pos=r;w=50;h=20#0,30,50,20(d=b;dir=r;pos=r;w=50;h=15#0,0,50,15)))",
    ),
    (
      "block_align_baseline_double_nested_child__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;ai=b#0,0,100,100(d=b;bs=c;pos=r;w=50;h=50#0,0,50,50(d=b;bs=c;pos=r;w=50;h=20#0,0,50,20))(d=b;bs=c;pos=r;w=50;h=20#50,30,50,20(d=b;bs=c;pos=r;w=50;h=15#0,0,50,15)))",
    ),
    (
      "block_align_baseline_double_nested_child__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;ai=b#0,0,100,100(d=b;dir=r;bs=c;pos=r;w=50;h=50#50,0,50,50(d=b;dir=r;bs=c;pos=r;w=50;h=20#0,0,50,20))(d=b;dir=r;bs=c;pos=r;w=50;h=20#0,30,50,20(d=b;dir=r;bs=c;pos=r;w=50;h=15#0,0,50,15)))",
    ),
    (
      "block_align_content_center__border_box_ltr", "1|M,M|(d=b;pos=a;w=100;h=120;ac=c#0,0,100,120(pos=r;w=50;h=20#0,30,50,20)(pos=r;w=50;h=20#0,50,50,20)(pos=r;w=50;h=20#0,70,50,20))",
    ),
    (
      "block_align_content_center__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=100;h=120;ac=c#0,0,100,120(dir=r;pos=r;w=50;h=20#50,30,50,20)(dir=r;pos=r;w=50;h=20#50,50,50,20)(dir=r;pos=r;w=50;h=20#50,70,50,20))",
    ),
    (
      "block_align_content_center__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=100;h=120;ac=c#0,0,100,120(bs=c;pos=r;w=50;h=20#0,30,50,20)(bs=c;pos=r;w=50;h=20#0,50,50,20)(bs=c;pos=r;w=50;h=20#0,70,50,20))",
    ),
    (
      "block_align_content_center__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=100;h=120;ac=c#0,0,100,120(dir=r;bs=c;pos=r;w=50;h=20#50,30,50,20)(dir=r;bs=c;pos=r;w=50;h=20#50,50,50,20)(dir=r;bs=c;pos=r;w=50;h=20#50,70,50,20))",
    ),
    (
      "block_align_content_end__border_box_ltr", "1|M,M|(d=b;pos=a;w=100;h=120;ac=e#0,0,100,120(pos=r;w=50;h=20#0,60,50,20)(pos=r;w=50;h=20#0,80,50,20)(pos=r;w=50;h=20#0,100,50,20))",
    ),
    (
      "block_align_content_end__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=100;h=120;ac=e#0,0,100,120(dir=r;pos=r;w=50;h=20#50,60,50,20)(dir=r;pos=r;w=50;h=20#50,80,50,20)(dir=r;pos=r;w=50;h=20#50,100,50,20))",
    ),
    (
      "block_align_content_end__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=100;h=120;ac=e#0,0,100,120(bs=c;pos=r;w=50;h=20#0,60,50,20)(bs=c;pos=r;w=50;h=20#0,80,50,20)(bs=c;pos=r;w=50;h=20#0,100,50,20))",
    ),
    (
      "block_align_content_end__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=100;h=120;ac=e#0,0,100,120(dir=r;bs=c;pos=r;w=50;h=20#50,60,50,20)(dir=r;bs=c;pos=r;w=50;h=20#50,80,50,20)(dir=r;bs=c;pos=r;w=50;h=20#50,100,50,20))",
    ),
    (
      "block_align_content_nested_independent__border_box_ltr", "1|M,M|(d=b;pos=a;w=100;h=100#0,0,100,100(d=b;pos=r;w=100;h=60;ac=c#0,0,100,60(pos=r;w=50;h=20;mt=10#0,25,50,20))(pos=r;w=50;h=10;mt=10#0,70,50,10))",
    ),
    (
      "block_align_content_nested_independent__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=100;h=100#0,0,100,100(d=b;dir=r;pos=r;w=100;h=60;ac=c#0,0,100,60(dir=r;pos=r;w=50;h=20;mt=10#50,25,50,20))(dir=r;pos=r;w=50;h=10;mt=10#50,70,50,10))",
    ),
    (
      "block_align_content_nested_independent__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=100;h=100#0,0,100,100(d=b;bs=c;pos=r;w=100;h=60;ac=c#0,0,100,60(bs=c;pos=r;w=50;h=20;mt=10#0,25,50,20))(bs=c;pos=r;w=50;h=10;mt=10#0,70,50,10))",
    ),
    (
      "block_align_content_nested_independent__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(d=b;dir=r;bs=c;pos=r;w=100;h=60;ac=c#0,0,100,60(dir=r;bs=c;pos=r;w=50;h=20;mt=10#50,25,50,20))(dir=r;bs=c;pos=r;w=50;h=10;mt=10#50,70,50,10))",
    ),
    (
      "block_align_content_safe_end_overflow__border_box_ltr", "1|M,M|(d=b;pos=a;w=100;h=100;ac=S:e#0,0,100,100(pos=r;w=50;h=80#0,0,50,80)(pos=r;w=50;h=80#0,80,50,80))",
    ),
    (
      "block_align_content_safe_end_overflow__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=100;h=100;ac=S:e#0,0,100,100(dir=r;pos=r;w=50;h=80#50,0,50,80)(dir=r;pos=r;w=50;h=80#50,80,50,80))",
    ),
    (
      "block_align_content_safe_end_overflow__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=100;h=100;ac=S:e#0,0,100,100(bs=c;pos=r;w=50;h=80#0,0,50,80)(bs=c;pos=r;w=50;h=80#0,80,50,80))",
    ),
    (
      "block_align_content_safe_end_overflow__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=100;h=100;ac=S:e#0,0,100,100(dir=r;bs=c;pos=r;w=50;h=80#50,0,50,80)(dir=r;bs=c;pos=r;w=50;h=80#50,80,50,80))",
    ),
    (
      "block_align_content_space_around__border_box_ltr", "1|M,M|(d=b;pos=a;w=100;h=120;ac=sa#0,0,100,120(pos=r;w=50;h=20#0,30,50,20)(pos=r;w=50;h=20#0,50,50,20)(pos=r;w=50;h=20#0,70,50,20))",
    ),
    (
      "block_align_content_space_around__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=100;h=120;ac=sa#0,0,100,120(dir=r;pos=r;w=50;h=20#50,30,50,20)(dir=r;pos=r;w=50;h=20#50,50,50,20)(dir=r;pos=r;w=50;h=20#50,70,50,20))",
    ),
    (
      "block_align_content_space_around__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=100;h=120;ac=sa#0,0,100,120(bs=c;pos=r;w=50;h=20#0,30,50,20)(bs=c;pos=r;w=50;h=20#0,50,50,20)(bs=c;pos=r;w=50;h=20#0,70,50,20))",
    ),
    (
      "block_align_content_space_around__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=100;h=120;ac=sa#0,0,100,120(dir=r;bs=c;pos=r;w=50;h=20#50,30,50,20)(dir=r;bs=c;pos=r;w=50;h=20#50,50,50,20)(dir=r;bs=c;pos=r;w=50;h=20#50,70,50,20))",
    ),
    (
      "block_align_content_space_between__border_box_ltr", "1|M,M|(d=b;pos=a;w=100;h=120;ac=sb#0,0,100,120(pos=r;w=50;h=20#0,0,50,20)(pos=r;w=50;h=20#0,20,50,20)(pos=r;w=50;h=20#0,40,50,20))",
    ),
    (
      "block_align_content_space_between__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=100;h=120;ac=sb#0,0,100,120(dir=r;pos=r;w=50;h=20#50,0,50,20)(dir=r;pos=r;w=50;h=20#50,20,50,20)(dir=r;pos=r;w=50;h=20#50,40,50,20))",
    ),
    (
      "block_align_content_space_between__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=100;h=120;ac=sb#0,0,100,120(bs=c;pos=r;w=50;h=20#0,0,50,20)(bs=c;pos=r;w=50;h=20#0,20,50,20)(bs=c;pos=r;w=50;h=20#0,40,50,20))",
    ),
    (
      "block_align_content_space_between__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=100;h=120;ac=sb#0,0,100,120(dir=r;bs=c;pos=r;w=50;h=20#50,0,50,20)(dir=r;bs=c;pos=r;w=50;h=20#50,20,50,20)(dir=r;bs=c;pos=r;w=50;h=20#50,40,50,20))",
    ),
    (
      "block_align_content_space_evenly__border_box_ltr", "1|M,M|(d=b;pos=a;w=100;h=120;ac=se#0,0,100,120(pos=r;w=50;h=20#0,30,50,20)(pos=r;w=50;h=20#0,50,50,20)(pos=r;w=50;h=20#0,70,50,20))",
    ),
    (
      "block_align_content_space_evenly__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=100;h=120;ac=se#0,0,100,120(dir=r;pos=r;w=50;h=20#50,30,50,20)(dir=r;pos=r;w=50;h=20#50,50,50,20)(dir=r;pos=r;w=50;h=20#50,70,50,20))",
    ),
    (
      "block_align_content_space_evenly__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=100;h=120;ac=se#0,0,100,120(bs=c;pos=r;w=50;h=20#0,30,50,20)(bs=c;pos=r;w=50;h=20#0,50,50,20)(bs=c;pos=r;w=50;h=20#0,70,50,20))",
    ),
    (
      "block_align_content_space_evenly__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=100;h=120;ac=se#0,0,100,120(dir=r;bs=c;pos=r;w=50;h=20#50,30,50,20)(dir=r;bs=c;pos=r;w=50;h=20#50,50,50,20)(dir=r;bs=c;pos=r;w=50;h=20#50,70,50,20))",
    ),
    (
      "block_align_content_start__border_box_ltr", "1|M,M|(d=b;pos=a;w=100;h=120;ac=s#0,0,100,120(pos=r;w=50;h=20#0,0,50,20)(pos=r;w=50;h=20#0,20,50,20)(pos=r;w=50;h=20#0,40,50,20))",
    ),
    (
      "block_align_content_start__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=100;h=120;ac=s#0,0,100,120(dir=r;pos=r;w=50;h=20#50,0,50,20)(dir=r;pos=r;w=50;h=20#50,20,50,20)(dir=r;pos=r;w=50;h=20#50,40,50,20))",
    ),
    (
      "block_align_content_start__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=100;h=120;ac=s#0,0,100,120(bs=c;pos=r;w=50;h=20#0,0,50,20)(bs=c;pos=r;w=50;h=20#0,20,50,20)(bs=c;pos=r;w=50;h=20#0,40,50,20))",
    ),
    (
      "block_align_content_start__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=100;h=120;ac=s#0,0,100,120(dir=r;bs=c;pos=r;w=50;h=20#50,0,50,20)(dir=r;bs=c;pos=r;w=50;h=20#50,20,50,20)(dir=r;bs=c;pos=r;w=50;h=20#50,40,50,20))",
    ),
    (
      "block_align_content_stretch_single_child__border_box_ltr", "1|M,M|(d=b;pos=a;w=100;h=120;ac=st#0,0,100,120(pos=r;w=50;h=20#0,0,50,20))",
    ),
    (
      "block_align_content_stretch_single_child__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=100;h=120;ac=st#0,0,100,120(dir=r;pos=r;w=50;h=20#50,0,50,20))",
    ),
    (
      "block_align_content_stretch_single_child__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=100;h=120;ac=st#0,0,100,120(bs=c;pos=r;w=50;h=20#0,0,50,20))",
    ),
    (
      "block_align_content_stretch_single_child__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=100;h=120;ac=st#0,0,100,120(dir=r;bs=c;pos=r;w=50;h=20#50,0,50,20))",
    ),
    (
      "block_align_content_with_abs_child__border_box_ltr", "1|M,M|(d=b;pos=r;w=100;h=120;ac=e#0,0,100,120(pos=r;w=50;h=20#0,100,50,20)(pos=a;w=30;h=30;it=5;il=10#10,5,30,30))",
    ),
    (
      "block_align_content_with_abs_child__border_box_rtl", "1|M,M|(d=b;dir=r;pos=r;w=100;h=120;ac=e#0,0,100,120(dir=r;pos=r;w=50;h=20#50,100,50,20)(dir=r;pos=a;w=30;h=30;it=5;il=10#10,5,30,30))",
    ),
    (
      "block_align_content_with_abs_child__content_box_ltr", "1|M,M|(d=b;bs=c;pos=r;w=100;h=120;ac=e#0,0,100,120(bs=c;pos=r;w=50;h=20#0,100,50,20)(bs=c;pos=a;w=30;h=30;it=5;il=10#10,5,30,30))",
    ),
    (
      "block_align_content_with_abs_child__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=r;w=100;h=120;ac=e#0,0,100,120(dir=r;bs=c;pos=r;w=50;h=20#50,100,50,20)(dir=r;bs=c;pos=a;w=30;h=30;it=5;il=10#10,5,30,30))",
    ),
    (
      "block_aspect_ratio_fill_height__border_box_ltr", "1|M,M|(d=b;pos=a;w=100;h=100#0,0,100,100(d=b;pos=r;w=40;ar=2#0,0,40,20))",
    ),
    (
      "block_aspect_ratio_fill_height__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=100;h=100#0,0,100,100(d=b;dir=r;pos=r;w=40;ar=2#60,0,40,20))",
    ),
    (
      "block_aspect_ratio_fill_height__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=100;h=100#0,0,100,100(d=b;bs=c;pos=r;w=40;ar=2#0,0,40,20))",
    ),
    (
      "block_aspect_ratio_fill_height__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(d=b;dir=r;bs=c;pos=r;w=40;ar=2#60,0,40,20))",
    ),
    (
      "block_aspect_ratio_fill_max_height__border_box_ltr", "1|M,M|(d=b;pos=a;w=100;h=100#0,0,100,100(d=b;pos=r;xw=40;ar=2;tx=2.2.2.2.2.2.2.2.2.2.2#0,0,40,60))",
    ),
    (
      "block_aspect_ratio_fill_max_height__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=100;h=100#0,0,100,100(d=b;dir=r;pos=r;xw=40;ar=2;tx=2.2.2.2.2.2.2.2.2.2.2#60,0,40,60))",
    ),
    (
      "block_aspect_ratio_fill_max_height__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=100;h=100#0,0,100,100(d=b;bs=c;pos=r;xw=40;ar=2;tx=2.2.2.2.2.2.2.2.2.2.2#0,0,40,60))",
    ),
    (
      "block_aspect_ratio_fill_max_height__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(d=b;dir=r;bs=c;pos=r;xw=40;ar=2;tx=2.2.2.2.2.2.2.2.2.2.2#60,0,40,60))",
    ),
    (
      "block_aspect_ratio_fill_max_width__border_box_ltr", "1|M,M|(d=b;pos=a;w=100;h=100#0,0,100,100(d=b;pos=r;xh=20;ar=2;tx=2.2.2.2#0,0,40,20))",
    ),
    (
      "block_aspect_ratio_fill_max_width__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=100;h=100#0,0,100,100(d=b;dir=r;pos=r;xh=20;ar=2;tx=2.2.2.2#60,0,40,20))",
    ),
    (
      "block_aspect_ratio_fill_max_width__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=100;h=100#0,0,100,100(d=b;bs=c;pos=r;xh=20;ar=2;tx=2.2.2.2#0,0,40,20))",
    ),
    (
      "block_aspect_ratio_fill_max_width__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(d=b;dir=r;bs=c;pos=r;xh=20;ar=2;tx=2.2.2.2#60,0,40,20))",
    ),
    (
      "block_aspect_ratio_fill_min_height__border_box_ltr", "1|M,M|(d=b;pos=a;w=100;h=100#0,0,100,100(d=b;pos=r;mw=40;ar=2#0,0,100,50))",
    ),
    (
      "block_aspect_ratio_fill_min_height__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=100;h=100#0,0,100,100(d=b;dir=r;pos=r;mw=40;ar=2#0,0,100,50))",
    ),
    (
      "block_aspect_ratio_fill_min_height__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=100;h=100#0,0,100,100(d=b;bs=c;pos=r;mw=40;ar=2#0,0,100,50))",
    ),
    (
      "block_aspect_ratio_fill_min_height__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(d=b;dir=r;bs=c;pos=r;mw=40;ar=2#0,0,100,50))",
    ),
    (
      "block_aspect_ratio_fill_min_width__border_box_ltr", "1|M,M|(d=b;pos=a;w=100;h=100#0,0,100,100(d=b;pos=r;mh=40;ar=2#0,0,100,50))",
    ),
    (
      "block_aspect_ratio_fill_min_width__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=100;h=100#0,0,100,100(d=b;dir=r;pos=r;mh=40;ar=2#0,0,100,50))",
    ),
    (
      "block_aspect_ratio_fill_min_width__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=100;h=100#0,0,100,100(d=b;bs=c;pos=r;mh=40;ar=2#0,0,100,50))",
    ),
    (
      "block_aspect_ratio_fill_min_width__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(d=b;dir=r;bs=c;pos=r;mh=40;ar=2#0,0,100,50))",
    ),
    (
      "block_aspect_ratio_fill_width__border_box_ltr", "1|M,M|(d=b;pos=a;w=100;h=100#0,0,100,100(d=b;pos=r;h=40;ar=2#0,0,80,40))",
    ),
    (
      "block_aspect_ratio_fill_width__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=100;h=100#0,0,100,100(d=b;dir=r;pos=r;h=40;ar=2#20,0,80,40))",
    ),
    (
      "block_aspect_ratio_fill_width__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=100;h=100#0,0,100,100(d=b;bs=c;pos=r;h=40;ar=2#0,0,80,40))",
    ),
    (
      "block_aspect_ratio_fill_width__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(d=b;dir=r;bs=c;pos=r;h=40;ar=2#20,0,80,40))",
    ),
    (
      "block_aspect_ratio_stretch_width__border_box_ltr", "1|M,M|(d=b;pos=a;w=100;h=200#0,0,100,200(d=b;pos=r;ar=1#0,0,100,100(d=b;pos=r#0,0,100,0)))",
    ),
    (
      "block_aspect_ratio_stretch_width__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=100;h=200#0,0,100,200(d=b;dir=r;pos=r;ar=1#0,0,100,100(d=b;dir=r;pos=r#0,0,100,0)))",
    ),
    (
      "block_aspect_ratio_stretch_width__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=100;h=200#0,0,100,200(d=b;bs=c;pos=r;ar=1#0,0,100,100(d=b;bs=c;pos=r#0,0,100,0)))",
    ),
    (
      "block_aspect_ratio_stretch_width__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=100;h=200#0,0,100,200(d=b;dir=r;bs=c;pos=r;ar=1#0,0,100,100(d=b;dir=r;bs=c;pos=r#0,0,100,0)))",
    ),
    (
      "block_aspect_ratio_stretch_width_max_height__border_box_ltr", "1|M,M|(d=b;pos=a;w=100;h=200#0,0,100,200(d=b;pos=r;xh=40;ar=1#0,0,40,40(d=b;pos=r#0,0,40,0)))",
    ),
    (
      "block_aspect_ratio_stretch_width_max_height__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=100;h=200#0,0,100,200(d=b;dir=r;pos=r;xh=40;ar=1#60,0,40,40(d=b;dir=r;pos=r#0,0,40,0)))",
    ),
    (
      "block_aspect_ratio_stretch_width_max_height__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=100;h=200#0,0,100,200(d=b;bs=c;pos=r;xh=40;ar=1#0,0,40,40(d=b;bs=c;pos=r#0,0,40,0)))",
    ),
    (
      "block_aspect_ratio_stretch_width_max_height__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=100;h=200#0,0,100,200(d=b;dir=r;bs=c;pos=r;xh=40;ar=1#60,0,40,40(d=b;dir=r;bs=c;pos=r#0,0,40,0)))",
    ),
    (
      "block_aspect_ratio_stretch_width_percentage_child__border_box_ltr", "1|M,M|(d=b;pos=a;w=100;h=200#0,0,100,200(d=b;pos=r;ar=2#0,0,100,50(d=b;pos=r;h=100%#0,0,100,50)))",
    ),
    (
      "block_aspect_ratio_stretch_width_percentage_child__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=100;h=200#0,0,100,200(d=b;dir=r;pos=r;ar=2#0,0,100,50(d=b;dir=r;pos=r;h=100%#0,0,100,50)))",
    ),
    (
      "block_aspect_ratio_stretch_width_percentage_child__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=100;h=200#0,0,100,200(d=b;bs=c;pos=r;ar=2#0,0,100,50(d=b;bs=c;pos=r;h=100%#0,0,100,50)))",
    ),
    (
      "block_aspect_ratio_stretch_width_percentage_child__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=100;h=200#0,0,100,200(d=b;dir=r;bs=c;pos=r;ar=2#0,0,100,50(d=b;dir=r;bs=c;pos=r;h=100%#0,0,100,50)))",
    ),
    (
      "block_basic__border_box_ltr", "1|M,M|(d=b;pos=a;w=50#0,0,50,20(pos=r;h=10#0,0,50,10)(pos=r;h=10#0,10,50,10))",
    ),
    (
      "block_basic__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,20(dir=r;pos=r;h=10#0,0,50,10)(dir=r;pos=r;h=10#0,10,50,10))",
    ),
    (
      "block_basic__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,20(bs=c;pos=r;h=10#0,0,50,10)(bs=c;pos=r;h=10#0,10,50,10))",
    ),
    (
      "block_basic__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,20(dir=r;bs=c;pos=r;h=10#0,0,50,10)(dir=r;bs=c;pos=r;h=10#0,10,50,10))",
    ),
    (
      "block_border_fixed_size__border_box_ltr", "1|M,M|(d=b;pos=a;w=50;h=50;bt=2;br=4;bb=6;bl=8#0,0,50,50(pos=r;h=10#8,2,38,10)(pos=r;h=10#8,12,38,10))",
    ),
    (
      "block_border_fixed_size__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=50;h=50;bt=2;br=4;bb=6;bl=8#0,0,50,50(dir=r;pos=r;h=10#8,2,38,10)(dir=r;pos=r;h=10#8,12,38,10))",
    ),
    (
      "block_border_fixed_size__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=50;h=50;bt=2;br=4;bb=6;bl=8#0,0,62,58(bs=c;pos=r;h=10#8,2,50,10)(bs=c;pos=r;h=10#8,12,50,10))",
    ),
    (
      "block_border_fixed_size__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50;h=50;bt=2;br=4;bb=6;bl=8#0,0,62,58(dir=r;bs=c;pos=r;h=10#8,2,50,10)(dir=r;bs=c;pos=r;h=10#8,12,50,10))",
    ),
    (
      "block_border_intrinsic_size__border_box_ltr", "1|M,M|(d=b;pos=a;bt=2;br=4;bb=6;bl=8#0,0,62,28(pos=r;w=50;h=10#8,2,50,10)(pos=r;h=10#8,12,50,10))",
    ),
    (
      "block_border_intrinsic_size__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;bt=2;br=4;bb=6;bl=8#0,0,62,28(dir=r;pos=r;w=50;h=10#8,2,50,10)(dir=r;pos=r;h=10#8,12,50,10))",
    ),
    (
      "block_border_intrinsic_size__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;bt=2;br=4;bb=6;bl=8#0,0,62,28(bs=c;pos=r;w=50;h=10#8,2,50,10)(bs=c;pos=r;h=10#8,12,50,10))",
    ),
    (
      "block_border_intrinsic_size__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;bt=2;br=4;bb=6;bl=8#0,0,62,28(dir=r;bs=c;pos=r;w=50;h=10#8,2,50,10)(dir=r;bs=c;pos=r;h=10#8,12,50,10))",
    ),
    (
      "block_border_percentage_fixed_size__border_box_ltr", "1|M,M|(d=b;pos=a;w=50;h=50#0,0,50,50(d=b;pos=r#0,0,50,10(d=b;pos=r;h=10#0,0,50,10)))",
    ),
    (
      "block_border_percentage_fixed_size__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=50;h=50#0,0,50,50(d=b;dir=r;pos=r#0,0,50,10(d=b;dir=r;pos=r;h=10#0,0,50,10)))",
    ),
    (
      "block_border_percentage_fixed_size__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=50;h=50#0,0,50,50(d=b;bs=c;pos=r#0,0,50,10(d=b;bs=c;pos=r;h=10#0,0,50,10)))",
    ),
    (
      "block_border_percentage_fixed_size__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50;h=50#0,0,50,50(d=b;dir=r;bs=c;pos=r#0,0,50,10(d=b;dir=r;bs=c;pos=r;h=10#0,0,50,10)))",
    ),
    (
      "block_border_percentage_intrinsic_size__border_box_ltr", "1|M,M|(d=b;pos=a#0,0,0,10(d=b;pos=r#0,0,0,10(d=b;pos=r;h=10#0,0,0,10)))",
    ),
    (
      "block_border_percentage_intrinsic_size__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a#0,0,0,10(d=b;dir=r;pos=r#0,0,0,10(d=b;dir=r;pos=r;h=10#0,0,0,10)))",
    ),
    (
      "block_border_percentage_intrinsic_size__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a#0,0,0,10(d=b;bs=c;pos=r#0,0,0,10(d=b;bs=c;pos=r;h=10#0,0,0,10)))",
    ),
    (
      "block_border_percentage_intrinsic_size__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a#0,0,0,10(d=b;dir=r;bs=c;pos=r#0,0,0,10(d=b;dir=r;bs=c;pos=r;h=10#0,0,0,10)))",
    ),
    (
      "block_direction_rtl__border_box_ltr", "1|M,M|(d=b;dir=r;pos=a;w=100#0,0,100,20(pos=r;w=20;h=10#80,0,20,10)(pos=r;w=50;h=10#50,10,50,10))",
    ),
    (
      "block_direction_rtl__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=100#0,0,100,20(dir=r;pos=r;w=20;h=10#80,0,20,10)(dir=r;pos=r;w=50;h=10#50,10,50,10))",
    ),
    (
      "block_direction_rtl__content_box_ltr", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=100#0,0,100,20(bs=c;pos=r;w=20;h=10#80,0,20,10)(bs=c;pos=r;w=50;h=10#50,10,50,10))",
    ),
    (
      "block_direction_rtl__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=100#0,0,100,20(dir=r;bs=c;pos=r;w=20;h=10#80,0,20,10)(dir=r;bs=c;pos=r;w=50;h=10#50,10,50,10))",
    ),
    (
      "block_display_none__border_box_ltr", "1|M,M|(d=b;pos=a;w=50#0,0,50,20(pos=r;h=10#0,0,50,10)(d=n;pos=r;h=10#0,0,0,0)(pos=r;h=10#0,10,50,10))",
    ),
    (
      "block_display_none__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,20(dir=r;pos=r;h=10#0,0,50,10)(d=n;dir=r;pos=r;h=10#0,0,0,0)(dir=r;pos=r;h=10#0,10,50,10))",
    ),
    (
      "block_display_none__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,20(bs=c;pos=r;h=10#0,0,50,10)(d=n;bs=c;pos=r;h=10#0,0,0,0)(bs=c;pos=r;h=10#0,10,50,10))",
    ),
    (
      "block_display_none__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,20(dir=r;bs=c;pos=r;h=10#0,0,50,10)(d=n;dir=r;bs=c;pos=r;h=10#0,0,0,0)(dir=r;bs=c;pos=r;h=10#0,10,50,10))",
    ),
    (
      "block_display_none_with_child__border_box_ltr", "1|M,M|(d=b;pos=a;w=100;h=100#0,0,100,100(pos=r;h=10#0,0,100,10)(d=n;pos=r#0,0,0,0(pos=r;w=20;h=10#0,0,0,0))(pos=r;h=10#0,10,100,10))",
    ),
    (
      "block_display_none_with_child__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=r;h=10#0,0,100,10)(d=n;dir=r;pos=r#0,0,0,0(dir=r;pos=r;w=20;h=10#0,0,0,0))(dir=r;pos=r;h=10#0,10,100,10))",
    ),
    (
      "block_display_none_with_child__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=r;h=10#0,0,100,10)(d=n;bs=c;pos=r#0,0,0,0(bs=c;pos=r;w=20;h=10#0,0,0,0))(bs=c;pos=r;h=10#0,10,100,10))",
    ),
    (
      "block_display_none_with_child__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=r;h=10#0,0,100,10)(d=n;dir=r;bs=c;pos=r#0,0,0,0(dir=r;bs=c;pos=r;w=20;h=10#0,0,0,0))(dir=r;bs=c;pos=r;h=10#0,10,100,10))",
    ),
    (
      "block_display_none_with_inset__border_box_ltr", "1|M,M|(d=b;pos=a;w=100;h=100#0,0,100,100(pos=r;h=10#0,0,100,10)(d=n;pos=r;h=10;it=10#0,0,0,0))",
    ),
    (
      "block_display_none_with_inset__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=r;h=10#0,0,100,10)(d=n;dir=r;pos=r;h=10;it=10#0,0,0,0))",
    ),
    (
      "block_display_none_with_inset__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=r;h=10#0,0,100,10)(d=n;bs=c;pos=r;h=10;it=10#0,0,0,0))",
    ),
    (
      "block_display_none_with_inset__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=r;h=10#0,0,100,10)(d=n;dir=r;bs=c;pos=r;h=10;it=10#0,0,0,0))",
    ),
    (
      "block_display_none_with_margin__border_box_ltr", "1|M,M|(d=b;pos=a;w=100;h=100#0,0,100,100(d=n;pos=r;w=20;h=20;mt=10;mr=10;mb=10;ml=10#0,0,0,0)(pos=r;h=10#0,0,100,10))",
    ),
    (
      "block_display_none_with_margin__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=100;h=100#0,0,100,100(d=n;dir=r;pos=r;w=20;h=20;mt=10;mr=10;mb=10;ml=10#0,0,0,0)(dir=r;pos=r;h=10#0,0,100,10))",
    ),
    (
      "block_display_none_with_margin__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=100;h=100#0,0,100,100(d=n;bs=c;pos=r;w=20;h=20;mt=10;mr=10;mb=10;ml=10#0,0,0,0)(bs=c;pos=r;h=10#0,0,100,10))",
    ),
    (
      "block_display_none_with_margin__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(d=n;dir=r;bs=c;pos=r;w=20;h=20;mt=10;mr=10;mb=10;ml=10#0,0,0,0)(dir=r;bs=c;pos=r;h=10#0,0,100,10))",
    ),
    (
      "block_display_none_with_position_absolute__border_box_ltr", "1|M,M|(d=b;pos=a;w=100;h=100#0,0,100,100(d=n;pos=a;w=100;h=100#0,0,0,0))",
    ),
    (
      "block_display_none_with_position_absolute__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=100;h=100#0,0,100,100(d=n;dir=r;pos=a;w=100;h=100#0,0,0,0))",
    ),
    (
      "block_display_none_with_position_absolute__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=100;h=100#0,0,100,100(d=n;bs=c;pos=a;w=100;h=100#0,0,0,0))",
    ),
    (
      "block_display_none_with_position_absolute__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(d=n;dir=r;bs=c;pos=a;w=100;h=100#0,0,0,0))",
    ),
    (
      "block_flow_root_margin_non_collapse__border_box_ltr", "1|M,M|(d=b;pos=a;w=200#0,0,200,120(d=b;pos=r;w=100#0,20,100,10(d=b;pos=r;w=40;h=10;mt=20;mb=30#0,0,40,10))(d=r;pos=r;w=100#0,60,100,60(d=b;pos=r;w=40;h=10;mt=20;mb=30#0,20,40,10)))",
    ),
    (
      "block_flow_root_margin_non_collapse__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=200#0,0,200,120(d=b;dir=r;pos=r;w=100#100,20,100,10(d=b;dir=r;pos=r;w=40;h=10;mt=20;mb=30#60,0,40,10))(d=r;dir=r;pos=r;w=100#100,60,100,60(d=b;dir=r;pos=r;w=40;h=10;mt=20;mb=30#60,20,40,10)))",
    ),
    (
      "block_flow_root_margin_non_collapse__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=200#0,0,200,120(d=b;bs=c;pos=r;w=100#0,20,100,10(d=b;bs=c;pos=r;w=40;h=10;mt=20;mb=30#0,0,40,10))(d=r;bs=c;pos=r;w=100#0,60,100,60(d=b;bs=c;pos=r;w=40;h=10;mt=20;mb=30#0,20,40,10)))",
    ),
    (
      "block_flow_root_margin_non_collapse__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=200#0,0,200,120(d=b;dir=r;bs=c;pos=r;w=100#100,20,100,10(d=b;dir=r;bs=c;pos=r;w=40;h=10;mt=20;mb=30#60,0,40,10))(d=r;dir=r;bs=c;pos=r;w=100#100,60,100,60(d=b;dir=r;bs=c;pos=r;w=40;h=10;mt=20;mb=30#60,20,40,10)))",
    ),
    (
      "block_height_stretch__border_box_ltr", "1|M,M|(d=b;pos=a;w=100;h=80#0,0,100,80(pos=r;h=st;mt=5;mr=0;mb=10;ml=0;tx=2.2#0,5,100,65))",
    ),
    (
      "block_height_stretch__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=100;h=80#0,0,100,80(dir=r;pos=r;h=st;mt=5;mr=0;mb=10;ml=0;tx=2.2#0,5,100,65))",
    ),
    (
      "block_height_stretch__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=100;h=80#0,0,100,80(bs=c;pos=r;h=st;mt=5;mr=0;mb=10;ml=0;tx=2.2#0,5,100,65))",
    ),
    (
      "block_height_stretch__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=100;h=80#0,0,100,80(dir=r;bs=c;pos=r;h=st;mt=5;mr=0;mb=10;ml=0;tx=2.2#0,5,100,65))",
    ),
    (
      "block_height_stretch_margins_bfc_root__border_box_ltr", "1|M,M|(d=b;pos=a;w=100;h=100#0,0,100,100(d=b;pos=r;h=st;mt=10;mr=10;mb=10;ml=10#10,10,80,80))",
    ),
    (
      "block_height_stretch_margins_bfc_root__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=100;h=100#0,0,100,100(d=b;dir=r;pos=r;h=st;mt=10;mr=10;mb=10;ml=10#10,10,80,80))",
    ),
    (
      "block_height_stretch_margins_bfc_root__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=100;h=100#0,0,100,100(d=b;bs=c;pos=r;h=st;mt=10;mr=10;mb=10;ml=10#10,10,80,80))",
    ),
    (
      "block_height_stretch_margins_bfc_root__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(d=b;dir=r;bs=c;pos=r;h=st;mt=10;mr=10;mb=10;ml=10#10,10,80,80))",
    ),
    (
      "block_height_stretch_margins_border__border_box_ltr", "1|M,M|(d=b;pos=a;w=100;h=100;bt=3;br=3;bb=3;bl=3#0,0,100,100(d=b;pos=r;h=st;mt=10;mr=10;mb=10;ml=10#13,13,74,74))",
    ),
    (
      "block_height_stretch_margins_border__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=100;h=100;bt=3;br=3;bb=3;bl=3#0,0,100,100(d=b;dir=r;pos=r;h=st;mt=10;mr=10;mb=10;ml=10#13,13,74,74))",
    ),
    (
      "block_height_stretch_margins_border__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=100;h=100;bt=3;br=3;bb=3;bl=3#0,0,106,106(d=b;bs=c;pos=r;h=st;mt=10;mr=10;mb=10;ml=10#13,13,80,80))",
    ),
    (
      "block_height_stretch_margins_border__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=100;h=100;bt=3;br=3;bb=3;bl=3#0,0,106,106(d=b;dir=r;bs=c;pos=r;h=st;mt=10;mr=10;mb=10;ml=10#13,13,80,80))",
    ),
    (
      "block_height_stretch_margins_border_bottom_only__border_box_ltr", "1|M,M|(d=b;pos=a;w=100#0,0,100,110(d=b;pos=r;h=100;bb=5#0,10,100,100(d=b;pos=r;h=st;mt=10;mr=10;mb=10;ml=10#10,0,80,85)))",
    ),
    (
      "block_height_stretch_margins_border_bottom_only__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=100#0,0,100,110(d=b;dir=r;pos=r;h=100;bb=5#0,10,100,100(d=b;dir=r;pos=r;h=st;mt=10;mr=10;mb=10;ml=10#10,0,80,85)))",
    ),
    (
      "block_height_stretch_margins_border_bottom_only__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=100#0,0,100,115(d=b;bs=c;pos=r;h=100;bb=5#0,10,100,105(d=b;bs=c;pos=r;h=st;mt=10;mr=10;mb=10;ml=10#10,0,80,90)))",
    ),
    (
      "block_height_stretch_margins_border_bottom_only__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=100#0,0,100,115(d=b;dir=r;bs=c;pos=r;h=100;bb=5#0,10,100,105(d=b;dir=r;bs=c;pos=r;h=st;mt=10;mr=10;mb=10;ml=10#10,0,80,90)))",
    ),
    (
      "block_height_stretch_margins_flex_item_container__border_box_ltr", "1|M,M|(pos=a;w=100#0,0,100,100(d=b;pos=r;w=100;h=100#0,0,100,100(d=b;pos=r;h=st;mt=10;mr=10;mb=10;ml=10#10,10,80,80)))",
    ),
    (
      "block_height_stretch_margins_flex_item_container__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100#0,0,100,100(d=b;dir=r;pos=r;w=100;h=100#0,0,100,100(d=b;dir=r;pos=r;h=st;mt=10;mr=10;mb=10;ml=10#10,10,80,80)))",
    ),
    (
      "block_height_stretch_margins_flex_item_container__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100#0,0,100,100(d=b;bs=c;pos=r;w=100;h=100#0,0,100,100(d=b;bs=c;pos=r;h=st;mt=10;mr=10;mb=10;ml=10#10,10,80,80)))",
    ),
    (
      "block_height_stretch_margins_flex_item_container__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100#0,0,100,100(d=b;dir=r;bs=c;pos=r;w=100;h=100#0,0,100,100(d=b;dir=r;bs=c;pos=r;h=st;mt=10;mr=10;mb=10;ml=10#10,10,80,80)))",
    ),
    (
      "block_height_stretch_margins_flow_root__border_box_ltr", "1|M,M|(d=b;pos=a;w=100#0,0,100,100(d=r;pos=r;h=100#0,0,100,100(d=b;pos=r;h=st;mt=10;mr=10;mb=10;ml=10#10,10,80,80)))",
    ),
    (
      "block_height_stretch_margins_flow_root__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=100#0,0,100,100(d=r;dir=r;pos=r;h=100#0,0,100,100(d=b;dir=r;pos=r;h=st;mt=10;mr=10;mb=10;ml=10#10,10,80,80)))",
    ),
    (
      "block_height_stretch_margins_flow_root__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=100#0,0,100,100(d=r;bs=c;pos=r;h=100#0,0,100,100(d=b;bs=c;pos=r;h=st;mt=10;mr=10;mb=10;ml=10#10,10,80,80)))",
    ),
    (
      "block_height_stretch_margins_flow_root__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=100#0,0,100,100(d=r;dir=r;bs=c;pos=r;h=100#0,0,100,100(d=b;dir=r;bs=c;pos=r;h=st;mt=10;mr=10;mb=10;ml=10#10,10,80,80)))",
    ),
    (
      "block_height_stretch_margins_flow_root_child__border_box_ltr", "1|M,M|(d=b;pos=a;w=100#0,0,100,110(d=b;pos=r;h=100#0,10,100,100(d=r;pos=r;h=st;mt=10;mr=10;mb=10;ml=10#10,0,80,100)))",
    ),
    (
      "block_height_stretch_margins_flow_root_child__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=100#0,0,100,110(d=b;dir=r;pos=r;h=100#0,10,100,100(d=r;dir=r;pos=r;h=st;mt=10;mr=10;mb=10;ml=10#10,0,80,100)))",
    ),
    (
      "block_height_stretch_margins_flow_root_child__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=100#0,0,100,110(d=b;bs=c;pos=r;h=100#0,10,100,100(d=r;bs=c;pos=r;h=st;mt=10;mr=10;mb=10;ml=10#10,0,80,100)))",
    ),
    (
      "block_height_stretch_margins_flow_root_child__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=100#0,0,100,110(d=b;dir=r;bs=c;pos=r;h=100#0,10,100,100(d=r;dir=r;bs=c;pos=r;h=st;mt=10;mr=10;mb=10;ml=10#10,0,80,100)))",
    ),
    (
      "block_height_stretch_margins_no_border__border_box_ltr", "1|M,M|(d=b;pos=a;w=100#0,0,100,110(d=b;pos=r;h=100#0,10,100,100(d=b;pos=r;h=st;mt=10;mr=10;mb=10;ml=10#10,0,80,100)))",
    ),
    (
      "block_height_stretch_margins_no_border__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=100#0,0,100,110(d=b;dir=r;pos=r;h=100#0,10,100,100(d=b;dir=r;pos=r;h=st;mt=10;mr=10;mb=10;ml=10#10,0,80,100)))",
    ),
    (
      "block_height_stretch_margins_no_border__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=100#0,0,100,110(d=b;bs=c;pos=r;h=100#0,10,100,100(d=b;bs=c;pos=r;h=st;mt=10;mr=10;mb=10;ml=10#10,0,80,100)))",
    ),
    (
      "block_height_stretch_margins_no_border__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=100#0,0,100,110(d=b;dir=r;bs=c;pos=r;h=100#0,10,100,100(d=b;dir=r;bs=c;pos=r;h=st;mt=10;mr=10;mb=10;ml=10#10,0,80,100)))",
    ),
    (
      "block_height_stretch_margins_overflow_hidden__border_box_ltr", "1|M,M|(d=b;pos=a;w=100#0,0,100,100(d=b;ox=h;oy=h;sb=15;pos=r;h=100#0,0,100,100,0,0(d=b;pos=r;h=st;mt=10;mr=10;mb=10;ml=10#10,10,80,80)))",
    ),
    (
      "block_height_stretch_margins_overflow_hidden__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=100#0,0,100,100(d=b;dir=r;ox=h;oy=h;sb=15;pos=r;h=100#0,0,100,100,0,0(d=b;dir=r;pos=r;h=st;mt=10;mr=10;mb=10;ml=10#10,10,80,80)))",
    ),
    (
      "block_height_stretch_margins_overflow_hidden__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=100#0,0,100,100(d=b;bs=c;ox=h;oy=h;sb=15;pos=r;h=100#0,0,100,100,0,0(d=b;bs=c;pos=r;h=st;mt=10;mr=10;mb=10;ml=10#10,10,80,80)))",
    ),
    (
      "block_height_stretch_margins_overflow_hidden__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=100#0,0,100,100(d=b;dir=r;bs=c;ox=h;oy=h;sb=15;pos=r;h=100#0,0,100,100,0,0(d=b;dir=r;bs=c;pos=r;h=st;mt=10;mr=10;mb=10;ml=10#10,10,80,80)))",
    ),
    (
      "block_height_stretch_margins_padding_top_only__border_box_ltr", "1|M,M|(d=b;pos=a;w=100#0,0,100,100(d=b;pos=r;h=100;pt=5#0,0,100,100(d=b;pos=r;h=st;mt=10;mr=10;mb=10;ml=10#10,15,80,85)))",
    ),
    (
      "block_height_stretch_margins_padding_top_only__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=100#0,0,100,100(d=b;dir=r;pos=r;h=100;pt=5#0,0,100,100(d=b;dir=r;pos=r;h=st;mt=10;mr=10;mb=10;ml=10#10,15,80,85)))",
    ),
    (
      "block_height_stretch_margins_padding_top_only__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=100#0,0,100,105(d=b;bs=c;pos=r;h=100;pt=5#0,0,100,105(d=b;bs=c;pos=r;h=st;mt=10;mr=10;mb=10;ml=10#10,15,80,90)))",
    ),
    (
      "block_height_stretch_margins_padding_top_only__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=100#0,0,100,105(d=b;dir=r;bs=c;pos=r;h=100;pt=5#0,0,100,105(d=b;dir=r;bs=c;pos=r;h=st;mt=10;mr=10;mb=10;ml=10#10,15,80,90)))",
    ),
  ])
}

///|
test "gentest/block/part_3" {
  run_gentest_suite([
    (
      "block_height_stretch_margins_siblings__border_box_ltr", "1|M,M|(d=b;pos=a;w=100#0,0,100,100(d=b;pos=r;h=100#0,0,100,100(d=b;pos=r#0,0,100,0)(d=b;ox=h;oy=h;sb=15;pos=r#0,0,100,0,0,0)(d=b;pos=r;h=st;mt=10;mr=10;mb=10;ml=10#10,10,80,100)(d=b;ox=h;oy=h;sb=15;pos=r#0,120,100,0,0,0)(d=b;pos=r#0,120,100,0)))",
    ),
    (
      "block_height_stretch_margins_siblings__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=100#0,0,100,100(d=b;dir=r;pos=r;h=100#0,0,100,100(d=b;dir=r;pos=r#0,0,100,0)(d=b;dir=r;ox=h;oy=h;sb=15;pos=r#0,0,100,0,0,0)(d=b;dir=r;pos=r;h=st;mt=10;mr=10;mb=10;ml=10#10,10,80,100)(d=b;dir=r;ox=h;oy=h;sb=15;pos=r#0,120,100,0,0,0)(d=b;dir=r;pos=r#0,120,100,0)))",
    ),
    (
      "block_height_stretch_margins_siblings__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=100#0,0,100,100(d=b;bs=c;pos=r;h=100#0,0,100,100(d=b;bs=c;pos=r#0,0,100,0)(d=b;bs=c;ox=h;oy=h;sb=15;pos=r#0,0,100,0,0,0)(d=b;bs=c;pos=r;h=st;mt=10;mr=10;mb=10;ml=10#10,10,80,100)(d=b;bs=c;ox=h;oy=h;sb=15;pos=r#0,120,100,0,0,0)(d=b;bs=c;pos=r#0,120,100,0)))",
    ),
    (
      "block_height_stretch_margins_siblings__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=100#0,0,100,100(d=b;dir=r;bs=c;pos=r;h=100#0,0,100,100(d=b;dir=r;bs=c;pos=r#0,0,100,0)(d=b;dir=r;bs=c;ox=h;oy=h;sb=15;pos=r#0,0,100,0,0,0)(d=b;dir=r;bs=c;pos=r;h=st;mt=10;mr=10;mb=10;ml=10#10,10,80,100)(d=b;dir=r;bs=c;ox=h;oy=h;sb=15;pos=r#0,120,100,0,0,0)(d=b;dir=r;bs=c;pos=r#0,120,100,0)))",
    ),
    (
      "block_inset_direction_rtl__border_box_ltr", "1|M,M|(d=b;dir=r;pos=r;w=100;h=100#0,0,100,100(pos=r;w=40;h=20;il=10#70,0,40,20)(pos=r;w=40;h=20;ir=10#50,20,40,20))",
    ),
    (
      "block_inset_direction_rtl__border_box_rtl", "1|M,M|(d=b;dir=r;pos=r;w=100;h=100#0,0,100,100(dir=r;pos=r;w=40;h=20;il=10#70,0,40,20)(dir=r;pos=r;w=40;h=20;ir=10#50,20,40,20))",
    ),
    (
      "block_inset_direction_rtl__content_box_ltr", "1|M,M|(d=b;dir=r;bs=c;pos=r;w=100;h=100#0,0,100,100(bs=c;pos=r;w=40;h=20;il=10#70,0,40,20)(bs=c;pos=r;w=40;h=20;ir=10#50,20,40,20))",
    ),
    (
      "block_inset_direction_rtl__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=r;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=r;w=40;h=20;il=10#70,0,40,20)(dir=r;bs=c;pos=r;w=40;h=20;ir=10#50,20,40,20))",
    ),
    (
      "block_inset_fixed__border_box_ltr", "1|M,M|(d=b;pos=a;w=50#0,0,50,30(pos=r;h=10;it=4;il=2#2,4,50,10)(pos=r;h=10;ir=6;ib=8#-6,2,50,10)(pos=r;h=10;it=4;ir=6;ib=8;il=2#2,24,50,10))",
    ),
    (
      "block_inset_fixed__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,30(dir=r;pos=r;h=10;it=4;il=2#2,4,50,10)(dir=r;pos=r;h=10;ir=6;ib=8#-6,2,50,10)(dir=r;pos=r;h=10;it=4;ir=6;ib=8;il=2#-6,24,50,10))",
    ),
    (
      "block_inset_fixed__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,30(bs=c;pos=r;h=10;it=4;il=2#2,4,50,10)(bs=c;pos=r;h=10;ir=6;ib=8#-6,2,50,10)(bs=c;pos=r;h=10;it=4;ir=6;ib=8;il=2#2,24,50,10))",
    ),
    (
      "block_inset_fixed__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,30(dir=r;bs=c;pos=r;h=10;it=4;il=2#2,4,50,10)(dir=r;bs=c;pos=r;h=10;ir=6;ib=8#-6,2,50,10)(dir=r;bs=c;pos=r;h=10;it=4;ir=6;ib=8;il=2#-6,24,50,10))",
    ),
    (
      "block_inset_percentage__border_box_ltr", "1|M,M|(d=b;pos=a;w=50#0,0,50,30(pos=r;h=10;it=4%;il=2%#1,0,50,10)(pos=r;h=10;ir=6%;ib=8%#-3,10,50,10)(pos=r;h=10;it=4%;ir=6%;ib=8%;il=2%#1,20,50,10))",
    ),
    (
      "block_inset_percentage__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,30(dir=r;pos=r;h=10;it=4%;il=2%#1,0,50,10)(dir=r;pos=r;h=10;ir=6%;ib=8%#-3,10,50,10)(dir=r;pos=r;h=10;it=4%;ir=6%;ib=8%;il=2%#-3,20,50,10))",
    ),
    (
      "block_inset_percentage__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,30(bs=c;pos=r;h=10;it=4%;il=2%#1,0,50,10)(bs=c;pos=r;h=10;ir=6%;ib=8%#-3,10,50,10)(bs=c;pos=r;h=10;it=4%;ir=6%;ib=8%;il=2%#1,20,50,10))",
    ),
    (
      "block_inset_percentage__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,30(dir=r;bs=c;pos=r;h=10;it=4%;il=2%#1,0,50,10)(dir=r;bs=c;pos=r;h=10;ir=6%;ib=8%#-3,10,50,10)(dir=r;bs=c;pos=r;h=10;it=4%;ir=6%;ib=8%;il=2%#-3,20,50,10))",
    ),
    (
      "block_intrinsic_width__border_box_ltr", "1|M,M|(d=b;pos=a#0,0,50,20(pos=r;w=50;h=10#0,0,50,10)(pos=r;h=10#0,10,50,10))",
    ),
    (
      "block_intrinsic_width__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a#0,0,50,20(dir=r;pos=r;w=50;h=10#0,0,50,10)(dir=r;pos=r;h=10#0,10,50,10))",
    ),
    (
      "block_intrinsic_width__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a#0,0,50,20(bs=c;pos=r;w=50;h=10#0,0,50,10)(bs=c;pos=r;h=10#0,10,50,10))",
    ),
    (
      "block_intrinsic_width__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a#0,0,50,20(dir=r;bs=c;pos=r;w=50;h=10#0,0,50,10)(dir=r;bs=c;pos=r;h=10#0,10,50,10))",
    ),
    (
      "block_item_max_width__border_box_ltr", "1|M,M|(d=b;pos=a;w=200;h=200#0,0,200,200(pos=r;h=50;xw=100#0,0,100,50)(pos=r;h=50;xw=300#0,50,200,50))",
    ),
    (
      "block_item_max_width__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=200;h=200#0,0,200,200(dir=r;pos=r;h=50;xw=100#100,0,100,50)(dir=r;pos=r;h=50;xw=300#0,50,200,50))",
    ),
    (
      "block_item_max_width__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=200;h=200#0,0,200,200(bs=c;pos=r;h=50;xw=100#0,0,100,50)(bs=c;pos=r;h=50;xw=300#0,50,200,50))",
    ),
    (
      "block_item_max_width__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=200;h=200#0,0,200,200(dir=r;bs=c;pos=r;h=50;xw=100#100,0,100,50)(dir=r;bs=c;pos=r;h=50;xw=300#0,50,200,50))",
    ),
    (
      "block_item_min_width_overrides_max_width__border_box_ltr", "1|M,M|(d=b;pos=a;w=100;h=100#0,0,100,100(pos=r;h=50;mw=200;xw=50#0,0,200,50))",
    ),
    (
      "block_item_min_width_overrides_max_width__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=r;h=50;mw=200;xw=50#-100,0,200,50))",
    ),
    (
      "block_item_min_width_overrides_max_width__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=r;h=50;mw=200;xw=50#0,0,200,50))",
    ),
    (
      "block_item_min_width_overrides_max_width__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=r;h=50;mw=200;xw=50#-100,0,200,50))",
    ),
    (
      "block_item_text_align_center__border_box_ltr", "1|M,M|(d=b;pos=a;w=200;h=200;ta=c#0,0,200,200(pos=r;h=50;xw=100#50,0,100,50)(pos=r;h=50;xw=300#0,50,200,50))",
    ),
    (
      "block_item_text_align_center__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=200;h=200;ta=c#0,0,200,200(dir=r;pos=r;h=50;xw=100#50,0,100,50)(dir=r;pos=r;h=50;xw=300#0,50,200,50))",
    ),
    (
      "block_item_text_align_center__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=200;h=200;ta=c#0,0,200,200(bs=c;pos=r;h=50;xw=100#50,0,100,50)(bs=c;pos=r;h=50;xw=300#0,50,200,50))",
    ),
    (
      "block_item_text_align_center__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=200;h=200;ta=c#0,0,200,200(dir=r;bs=c;pos=r;h=50;xw=100#50,0,100,50)(dir=r;bs=c;pos=r;h=50;xw=300#0,50,200,50))",
    ),
    (
      "block_item_text_align_left__border_box_ltr", "1|M,M|(d=b;pos=a;w=200;h=200;ta=l#0,0,200,200(pos=r;h=50;xw=100#0,0,100,50)(pos=r;h=50;xw=300#0,50,200,50))",
    ),
    (
      "block_item_text_align_left__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=200;h=200;ta=l#0,0,200,200(dir=r;pos=r;h=50;xw=100#0,0,100,50)(dir=r;pos=r;h=50;xw=300#0,50,200,50))",
    ),
    (
      "block_item_text_align_left__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=200;h=200;ta=l#0,0,200,200(bs=c;pos=r;h=50;xw=100#0,0,100,50)(bs=c;pos=r;h=50;xw=300#0,50,200,50))",
    ),
    (
      "block_item_text_align_left__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=200;h=200;ta=l#0,0,200,200(dir=r;bs=c;pos=r;h=50;xw=100#0,0,100,50)(dir=r;bs=c;pos=r;h=50;xw=300#0,50,200,50))",
    ),
    (
      "block_item_text_align_right__border_box_ltr", "1|M,M|(d=b;pos=a;w=200;h=200;ta=r#0,0,200,200(pos=r;h=50;xw=100#100,0,100,50)(pos=r;h=50;xw=300#0,50,200,50))",
    ),
    (
      "block_item_text_align_right__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=200;h=200;ta=r#0,0,200,200(dir=r;pos=r;h=50;xw=100#100,0,100,50)(dir=r;pos=r;h=50;xw=300#0,50,200,50))",
    ),
    (
      "block_item_text_align_right__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=200;h=200;ta=r#0,0,200,200(bs=c;pos=r;h=50;xw=100#100,0,100,50)(bs=c;pos=r;h=50;xw=300#0,50,200,50))",
    ),
    (
      "block_item_text_align_right__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=200;h=200;ta=r#0,0,200,200(dir=r;bs=c;pos=r;h=50;xw=100#100,0,100,50)(dir=r;bs=c;pos=r;h=50;xw=300#0,50,200,50))",
    ),
    (
      "block_justify_items_end__border_box_ltr", "1|M,M|(d=b;pos=a;w=200;h=100;ji=e#0,0,200,100(pos=r;w=50;h=20#150,0,50,20)(pos=r;w=50;h=20;js=c#75,20,50,20)(pos=r;w=50;h=20#150,40,50,20))",
    ),
    (
      "block_justify_items_end__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=200;h=100;ji=e#0,0,200,100(dir=r;pos=r;w=50;h=20#0,0,50,20)(dir=r;pos=r;w=50;h=20;js=c#75,20,50,20)(dir=r;pos=r;w=50;h=20#0,40,50,20))",
    ),
    (
      "block_justify_items_end__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=200;h=100;ji=e#0,0,200,100(bs=c;pos=r;w=50;h=20#150,0,50,20)(bs=c;pos=r;w=50;h=20;js=c#75,20,50,20)(bs=c;pos=r;w=50;h=20#150,40,50,20))",
    ),
    (
      "block_justify_items_end__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=200;h=100;ji=e#0,0,200,100(dir=r;bs=c;pos=r;w=50;h=20#0,0,50,20)(dir=r;bs=c;pos=r;w=50;h=20;js=c#75,20,50,20)(dir=r;bs=c;pos=r;w=50;h=20#0,40,50,20))",
    ),
    (
      "block_justify_self_auto_margins_precedence__border_box_ltr", "1|M,M|(d=b;pos=a;w=200;h=100#0,0,200,100(pos=r;w=50;h=20;mr=a;js=e#0,0,50,20)(pos=r;w=50;h=20;ml=a;js=s#150,20,50,20)(pos=r;w=50;h=20;mr=a;ml=a;js=s#75,40,50,20))",
    ),
    (
      "block_justify_self_auto_margins_precedence__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=200;h=100#0,0,200,100(dir=r;pos=r;w=50;h=20;mr=a;js=e#0,0,50,20)(dir=r;pos=r;w=50;h=20;ml=a;js=s#150,20,50,20)(dir=r;pos=r;w=50;h=20;mr=a;ml=a;js=s#75,40,50,20))",
    ),
    (
      "block_justify_self_auto_margins_precedence__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=200;h=100#0,0,200,100(bs=c;pos=r;w=50;h=20;mr=a;js=e#0,0,50,20)(bs=c;pos=r;w=50;h=20;ml=a;js=s#150,20,50,20)(bs=c;pos=r;w=50;h=20;mr=a;ml=a;js=s#75,40,50,20))",
    ),
    (
      "block_justify_self_auto_margins_precedence__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=200;h=100#0,0,200,100(dir=r;bs=c;pos=r;w=50;h=20;mr=a;js=e#0,0,50,20)(dir=r;bs=c;pos=r;w=50;h=20;ml=a;js=s#150,20,50,20)(dir=r;bs=c;pos=r;w=50;h=20;mr=a;ml=a;js=s#75,40,50,20))",
    ),
    (
      "block_justify_self_center__border_box_ltr", "1|M,M|(d=b;pos=a;w=200;h=100#0,0,200,100(pos=r;w=50;h=20;js=c#75,0,50,20)(pos=r;w=50;h=20;js=e#150,20,50,20)(pos=r;w=50;h=20;js=s#0,40,50,20))",
    ),
    (
      "block_justify_self_center__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=200;h=100#0,0,200,100(dir=r;pos=r;w=50;h=20;js=c#75,0,50,20)(dir=r;pos=r;w=50;h=20;js=e#0,20,50,20)(dir=r;pos=r;w=50;h=20;js=s#150,40,50,20))",
    ),
    (
      "block_justify_self_center__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=200;h=100#0,0,200,100(bs=c;pos=r;w=50;h=20;js=c#75,0,50,20)(bs=c;pos=r;w=50;h=20;js=e#150,20,50,20)(bs=c;pos=r;w=50;h=20;js=s#0,40,50,20))",
    ),
    (
      "block_justify_self_center__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=200;h=100#0,0,200,100(dir=r;bs=c;pos=r;w=50;h=20;js=c#75,0,50,20)(dir=r;bs=c;pos=r;w=50;h=20;js=e#0,20,50,20)(dir=r;bs=c;pos=r;w=50;h=20;js=s#150,40,50,20))",
    ),
    (
      "block_justify_self_fit_content_width__border_box_ltr", "1|M,M|(d=b;pos=a;w=200;h=100#0,0,200,100(pos=r;h=20;js=c#70,0,60,20(pos=r;w=60;h=20#0,0,60,20))(pos=r;h=20;pt=5;pr=5;pb=5;pl=5;js=e#130,20,70,20(pos=r;w=60;h=10#5,5,60,10))(pos=r;h=20;js=st#0,40,200,20(pos=r;w=60;h=20#0,0,60,20)))",
    ),
    (
      "block_justify_self_fit_content_width__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=200;h=100#0,0,200,100(dir=r;pos=r;h=20;js=c#70,0,60,20(dir=r;pos=r;w=60;h=20#0,0,60,20))(dir=r;pos=r;h=20;pt=5;pr=5;pb=5;pl=5;js=e#0,20,70,20(dir=r;pos=r;w=60;h=10#5,5,60,10))(dir=r;pos=r;h=20;js=st#0,40,200,20(dir=r;pos=r;w=60;h=20#140,0,60,20)))",
    ),
    (
      "block_justify_self_fit_content_width__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=200;h=100#0,0,200,100(bs=c;pos=r;h=20;js=c#70,0,60,20(bs=c;pos=r;w=60;h=20#0,0,60,20))(bs=c;pos=r;h=20;pt=5;pr=5;pb=5;pl=5;js=e#130,20,70,30(bs=c;pos=r;w=60;h=10#5,5,60,10))(bs=c;pos=r;h=20;js=st#0,50,200,20(bs=c;pos=r;w=60;h=20#0,0,60,20)))",
    ),
    (
      "block_justify_self_fit_content_width__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=200;h=100#0,0,200,100(dir=r;bs=c;pos=r;h=20;js=c#70,0,60,20(dir=r;bs=c;pos=r;w=60;h=20#0,0,60,20))(dir=r;bs=c;pos=r;h=20;pt=5;pr=5;pb=5;pl=5;js=e#0,20,70,30(dir=r;bs=c;pos=r;w=60;h=10#5,5,60,10))(dir=r;bs=c;pos=r;h=20;js=st#0,50,200,20(dir=r;bs=c;pos=r;w=60;h=20#140,0,60,20)))",
    ),
    (
      "block_justify_self_safe_center_overflow__border_box_ltr", "1|M,M|(d=b;pos=a;w=100;h=100#0,0,100,100(pos=r;w=150;h=20;js=S:c#0,0,150,20)(pos=r;w=150;h=20;js=U:c#-25,20,150,20)(pos=r;w=150;h=20;js=S:e#0,40,150,20)(pos=r;w=150;h=20;js=e#-50,60,150,20))",
    ),
    (
      "block_justify_self_safe_center_overflow__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=r;w=150;h=20;js=S:c#-50,0,150,20)(dir=r;pos=r;w=150;h=20;js=U:c#-25,20,150,20)(dir=r;pos=r;w=150;h=20;js=S:e#-50,40,150,20)(dir=r;pos=r;w=150;h=20;js=e#0,60,150,20))",
    ),
    (
      "block_justify_self_safe_center_overflow__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=r;w=150;h=20;js=S:c#0,0,150,20)(bs=c;pos=r;w=150;h=20;js=U:c#-25,20,150,20)(bs=c;pos=r;w=150;h=20;js=S:e#0,40,150,20)(bs=c;pos=r;w=150;h=20;js=e#-50,60,150,20))",
    ),
    (
      "block_justify_self_safe_center_overflow__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=r;w=150;h=20;js=S:c#-50,0,150,20)(dir=r;bs=c;pos=r;w=150;h=20;js=U:c#-25,20,150,20)(dir=r;bs=c;pos=r;w=150;h=20;js=S:e#-50,40,150,20)(dir=r;bs=c;pos=r;w=150;h=20;js=e#0,60,150,20))",
    ),
    (
      "block_justify_self_self_end__border_box_ltr", "1|M,M|(d=b;pos=a;w=200;h=100#0,0,200,100(pos=r;w=50;h=20;js=se#150,0,50,20)(dir=r;pos=r;w=50;h=20;js=ss#150,20,50,20))",
    ),
    (
      "block_justify_self_self_end__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=200;h=100#0,0,200,100(dir=r;pos=r;w=50;h=20;js=se#0,0,50,20)(dir=r;pos=r;w=50;h=20;js=ss#150,20,50,20))",
    ),
    (
      "block_justify_self_self_end__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=200;h=100#0,0,200,100(bs=c;pos=r;w=50;h=20;js=se#150,0,50,20)(dir=r;bs=c;pos=r;w=50;h=20;js=ss#150,20,50,20))",
    ),
    (
      "block_justify_self_self_end__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=200;h=100#0,0,200,100(dir=r;bs=c;pos=r;w=50;h=20;js=se#0,0,50,20)(dir=r;bs=c;pos=r;w=50;h=20;js=ss#150,20,50,20))",
    ),
    (
      "block_justify_self_text_align_precedence__border_box_ltr", "1|M,M|(d=b;pos=a;w=200;h=100;ta=r#0,0,200,100(pos=r;w=50;h=20;js=s#0,0,50,20)(pos=r;w=50;h=20;js=c#75,20,50,20)(pos=r;w=50;h=20#150,40,50,20))",
    ),
    (
      "block_justify_self_text_align_precedence__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=200;h=100;ta=r#0,0,200,100(dir=r;pos=r;w=50;h=20;js=s#150,0,50,20)(dir=r;pos=r;w=50;h=20;js=c#75,20,50,20)(dir=r;pos=r;w=50;h=20#150,40,50,20))",
    ),
    (
      "block_justify_self_text_align_precedence__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=200;h=100;ta=r#0,0,200,100(bs=c;pos=r;w=50;h=20;js=s#0,0,50,20)(bs=c;pos=r;w=50;h=20;js=c#75,20,50,20)(bs=c;pos=r;w=50;h=20#150,40,50,20))",
    ),
    (
      "block_justify_self_text_align_precedence__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=200;h=100;ta=r#0,0,200,100(dir=r;bs=c;pos=r;w=50;h=20;js=s#150,0,50,20)(dir=r;bs=c;pos=r;w=50;h=20;js=c#75,20,50,20)(dir=r;bs=c;pos=r;w=50;h=20#150,40,50,20))",
    ),
    (
      "block_justify_self_with_margins__border_box_ltr", "1|M,M|(d=b;pos=a;w=200;h=100#0,0,200,100(pos=r;w=50;h=20;mr=30;ml=10;js=c#65,0,50,20)(pos=r;w=50;h=20;mr=10;js=e#140,20,50,20)(pos=r;w=50;h=20;ml=10;js=s#10,40,50,20))",
    ),
    (
      "block_justify_self_with_margins__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=200;h=100#0,0,200,100(dir=r;pos=r;w=50;h=20;mr=30;ml=10;js=c#65,0,50,20)(dir=r;pos=r;w=50;h=20;mr=10;js=e#0,20,50,20)(dir=r;pos=r;w=50;h=20;ml=10;js=s#150,40,50,20))",
    ),
    (
      "block_justify_self_with_margins__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=200;h=100#0,0,200,100(bs=c;pos=r;w=50;h=20;mr=30;ml=10;js=c#65,0,50,20)(bs=c;pos=r;w=50;h=20;mr=10;js=e#140,20,50,20)(bs=c;pos=r;w=50;h=20;ml=10;js=s#10,40,50,20))",
    ),
    (
      "block_justify_self_with_margins__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=200;h=100#0,0,200,100(dir=r;bs=c;pos=r;w=50;h=20;mr=30;ml=10;js=c#65,0,50,20)(dir=r;bs=c;pos=r;w=50;h=20;mr=10;js=e#0,20,50,20)(dir=r;bs=c;pos=r;w=50;h=20;ml=10;js=s#150,40,50,20))",
    ),
    (
      "block_margin_auto_bottom__border_box_ltr", "1|M,M|(d=b;pos=a;w=200;h=200;ai=c#0,0,200,200(pos=r;w=50;h=50;mb=a#0,0,50,50)(pos=r;w=50;h=50#0,50,50,50))",
    ),
    (
      "block_margin_auto_bottom__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=200;h=200;ai=c#0,0,200,200(dir=r;pos=r;w=50;h=50;mb=a#150,0,50,50)(dir=r;pos=r;w=50;h=50#150,50,50,50))",
    ),
    (
      "block_margin_auto_bottom__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=200;h=200;ai=c#0,0,200,200(bs=c;pos=r;w=50;h=50;mb=a#0,0,50,50)(bs=c;pos=r;w=50;h=50#0,50,50,50))",
    ),
    (
      "block_margin_auto_bottom__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=200;h=200;ai=c#0,0,200,200(dir=r;bs=c;pos=r;w=50;h=50;mb=a#150,0,50,50)(dir=r;bs=c;pos=r;w=50;h=50#150,50,50,50))",
    ),
    (
      "block_margin_auto_bottom_and_top__border_box_ltr", "1|M,M|(d=b;pos=a;w=200;h=200#0,0,200,200(pos=r;w=50;h=50;mt=a;mb=a#0,0,50,50)(pos=r;w=50;h=50#0,50,50,50))",
    ),
    (
      "block_margin_auto_bottom_and_top__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=200;h=200#0,0,200,200(dir=r;pos=r;w=50;h=50;mt=a;mb=a#150,0,50,50)(dir=r;pos=r;w=50;h=50#150,50,50,50))",
    ),
    (
      "block_margin_auto_bottom_and_top__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=200;h=200#0,0,200,200(bs=c;pos=r;w=50;h=50;mt=a;mb=a#0,0,50,50)(bs=c;pos=r;w=50;h=50#0,50,50,50))",
    ),
    (
      "block_margin_auto_bottom_and_top__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=200;h=200#0,0,200,200(dir=r;bs=c;pos=r;w=50;h=50;mt=a;mb=a#150,0,50,50)(dir=r;bs=c;pos=r;w=50;h=50#150,50,50,50))",
    ),
    (
      "block_margin_auto_left__border_box_ltr", "1|M,M|(d=b;pos=a;w=200;h=200#0,0,200,200(pos=r;w=50;h=50;ml=a#150,0,50,50)(pos=r;w=50;h=50#0,50,50,50))",
    ),
    (
      "block_margin_auto_left__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=200;h=200#0,0,200,200(dir=r;pos=r;w=50;h=50;ml=a#150,0,50,50)(dir=r;pos=r;w=50;h=50#150,50,50,50))",
    ),
    (
      "block_margin_auto_left__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=200;h=200#0,0,200,200(bs=c;pos=r;w=50;h=50;ml=a#150,0,50,50)(bs=c;pos=r;w=50;h=50#0,50,50,50))",
    ),
    (
      "block_margin_auto_left__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=200;h=200#0,0,200,200(dir=r;bs=c;pos=r;w=50;h=50;ml=a#150,0,50,50)(dir=r;bs=c;pos=r;w=50;h=50#150,50,50,50))",
    ),
    (
      "block_margin_auto_left_and_right__border_box_ltr", "1|M,M|(d=b;pos=a;w=200;h=200#0,0,200,200(pos=r;w=50;h=50;mr=a;ml=a#75,0,50,50)(pos=r;w=50;h=50#0,50,50,50))",
    ),
    (
      "block_margin_auto_left_and_right__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=200;h=200#0,0,200,200(dir=r;pos=r;w=50;h=50;mr=a;ml=a#75,0,50,50)(dir=r;pos=r;w=50;h=50#150,50,50,50))",
    ),
    (
      "block_margin_auto_left_and_right__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=200;h=200#0,0,200,200(bs=c;pos=r;w=50;h=50;mr=a;ml=a#75,0,50,50)(bs=c;pos=r;w=50;h=50#0,50,50,50))",
    ),
    (
      "block_margin_auto_left_and_right__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=200;h=200#0,0,200,200(dir=r;bs=c;pos=r;w=50;h=50;mr=a;ml=a#75,0,50,50)(dir=r;bs=c;pos=r;w=50;h=50#150,50,50,50))",
    ),
    (
      "block_margin_auto_left_and_right_with_auto_width__border_box_ltr", "1|M,M|(d=b;pos=a;w=200;h=200#0,0,200,200(pos=r;h=50;xw=100;mr=a;ml=a#50,0,100,50))",
    ),
    (
      "block_margin_auto_left_and_right_with_auto_width__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=200;h=200#0,0,200,200(dir=r;pos=r;h=50;xw=100;mr=a;ml=a#50,0,100,50))",
    ),
    (
      "block_margin_auto_left_and_right_with_auto_width__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=200;h=200#0,0,200,200(bs=c;pos=r;h=50;xw=100;mr=a;ml=a#50,0,100,50))",
    ),
    (
      "block_margin_auto_left_and_right_with_auto_width__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=200;h=200#0,0,200,200(dir=r;bs=c;pos=r;h=50;xw=100;mr=a;ml=a#50,0,100,50))",
    ),
    (
      "block_margin_auto_left_child_bigger_than_parent__border_box_ltr", "1|M,M|(d=b;pos=a;w=52;h=52#0,0,52,52(pos=r;w=72;h=72;ml=a#0,0,72,72))",
    ),
    (
      "block_margin_auto_left_child_bigger_than_parent__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=52;h=52#0,0,52,52(dir=r;pos=r;w=72;h=72;ml=a#-20,0,72,72))",
    ),
    (
      "block_margin_auto_left_child_bigger_than_parent__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=52;h=52#0,0,52,52(bs=c;pos=r;w=72;h=72;ml=a#0,0,72,72))",
    ),
    (
      "block_margin_auto_left_child_bigger_than_parent__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=52;h=52#0,0,52,52(dir=r;bs=c;pos=r;w=72;h=72;ml=a#-20,0,72,72))",
    ),
    (
      "block_margin_auto_left_fix_right_child_bigger_than_parent__border_box_ltr",
      "1|M,M|(d=b;pos=a;w=52;h=52#0,0,52,52(pos=r;w=72;h=72;mr=10;ml=a#0,0,72,72))",
    ),
    (
      "block_margin_auto_left_fix_right_child_bigger_than_parent__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=a;w=52;h=52#0,0,52,52(dir=r;pos=r;w=72;h=72;mr=10;ml=a#-30,0,72,72))",
    ),
    (
      "block_margin_auto_left_fix_right_child_bigger_than_parent__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a;w=52;h=52#0,0,52,52(bs=c;pos=r;w=72;h=72;mr=10;ml=a#0,0,72,72))",
    ),
    (
      "block_margin_auto_left_fix_right_child_bigger_than_parent__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a;w=52;h=52#0,0,52,52(dir=r;bs=c;pos=r;w=72;h=72;mr=10;ml=a#-30,0,72,72))",
    ),
    (
      "block_margin_auto_left_right_child_bigger_than_parent__border_box_ltr", "1|M,M|(d=b;pos=a;w=52;h=52#0,0,52,52(pos=r;w=72;h=72;mr=a;ml=a#0,0,72,72))",
    ),
    (
      "block_margin_auto_left_right_child_bigger_than_parent__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=52;h=52#0,0,52,52(dir=r;pos=r;w=72;h=72;mr=a;ml=a#-20,0,72,72))",
    ),
    (
      "block_margin_auto_left_right_child_bigger_than_parent__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=52;h=52#0,0,52,52(bs=c;pos=r;w=72;h=72;mr=a;ml=a#0,0,72,72))",
    ),
    (
      "block_margin_auto_left_right_child_bigger_than_parent__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=52;h=52#0,0,52,52(dir=r;bs=c;pos=r;w=72;h=72;mr=a;ml=a#-20,0,72,72))",
    ),
    (
      "block_margin_auto_multiple_children__border_box_ltr", "1|M,M|(d=b;pos=a;w=200;h=200;ai=c#0,0,200,200(pos=r;w=100;h=50;mr=a#0,0,100,50)(pos=r;w=50;h=50;mr=a#0,50,50,50)(pos=r;w=50;h=50#0,100,50,50))",
    ),
    (
      "block_margin_auto_multiple_children__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=200;h=200;ai=c#0,0,200,200(dir=r;pos=r;w=100;h=50;mr=a#0,0,100,50)(dir=r;pos=r;w=50;h=50;mr=a#0,50,50,50)(dir=r;pos=r;w=50;h=50#150,100,50,50))",
    ),
    (
      "block_margin_auto_multiple_children__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=200;h=200;ai=c#0,0,200,200(bs=c;pos=r;w=100;h=50;mr=a#0,0,100,50)(bs=c;pos=r;w=50;h=50;mr=a#0,50,50,50)(bs=c;pos=r;w=50;h=50#0,100,50,50))",
    ),
    (
      "block_margin_auto_multiple_children__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=200;h=200;ai=c#0,0,200,200(dir=r;bs=c;pos=r;w=100;h=50;mr=a#0,0,100,50)(dir=r;bs=c;pos=r;w=50;h=50;mr=a#0,50,50,50)(dir=r;bs=c;pos=r;w=50;h=50#150,100,50,50))",
    ),
    (
      "block_margin_auto_right__border_box_ltr", "1|M,M|(d=b;pos=a;w=200;h=200;ai=c#0,0,200,200(pos=r;w=50;h=50;mr=a#0,0,50,50)(pos=r;w=50;h=50#0,50,50,50))",
    ),
    (
      "block_margin_auto_right__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=200;h=200;ai=c#0,0,200,200(dir=r;pos=r;w=50;h=50;mr=a#0,0,50,50)(dir=r;pos=r;w=50;h=50#150,50,50,50))",
    ),
    (
      "block_margin_auto_right__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=200;h=200;ai=c#0,0,200,200(bs=c;pos=r;w=50;h=50;mr=a#0,0,50,50)(bs=c;pos=r;w=50;h=50#0,50,50,50))",
    ),
    (
      "block_margin_auto_right__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=200;h=200;ai=c#0,0,200,200(dir=r;bs=c;pos=r;w=50;h=50;mr=a#0,0,50,50)(dir=r;bs=c;pos=r;w=50;h=50#150,50,50,50))",
    ),
    (
      "block_margin_auto_rtl__border_box_ltr", "1|M,M|(d=b;dir=r;pos=a;w=100#0,0,100,30(pos=r;w=20;h=10;ml=a#80,0,20,10)(pos=r;w=20;h=10;mr=a#0,10,20,10)(pos=r;w=20;h=10;mr=a;ml=a#40,20,20,10))",
    ),
    (
      "block_margin_auto_rtl__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=100#0,0,100,30(dir=r;pos=r;w=20;h=10;ml=a#80,0,20,10)(dir=r;pos=r;w=20;h=10;mr=a#0,10,20,10)(dir=r;pos=r;w=20;h=10;mr=a;ml=a#40,20,20,10))",
    ),
    (
      "block_margin_auto_rtl__content_box_ltr", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=100#0,0,100,30(bs=c;pos=r;w=20;h=10;ml=a#80,0,20,10)(bs=c;pos=r;w=20;h=10;mr=a#0,10,20,10)(bs=c;pos=r;w=20;h=10;mr=a;ml=a#40,20,20,10))",
    ),
    (
      "block_margin_auto_rtl__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=100#0,0,100,30(dir=r;bs=c;pos=r;w=20;h=10;ml=a#80,0,20,10)(dir=r;bs=c;pos=r;w=20;h=10;mr=a#0,10,20,10)(dir=r;bs=c;pos=r;w=20;h=10;mr=a;ml=a#40,20,20,10))",
    ),
    (
      "block_margin_auto_top__border_box_ltr", "1|M,M|(d=b;pos=a;w=200;h=200;ai=c#0,0,200,200(pos=r;w=50;h=50;mt=a#0,0,50,50)(pos=r;w=50;h=50#0,50,50,50))",
    ),
    (
      "block_margin_auto_top__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=200;h=200;ai=c#0,0,200,200(dir=r;pos=r;w=50;h=50;mt=a#150,0,50,50)(dir=r;pos=r;w=50;h=50#150,50,50,50))",
    ),
    (
      "block_margin_auto_top__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=200;h=200;ai=c#0,0,200,200(bs=c;pos=r;w=50;h=50;mt=a#0,0,50,50)(bs=c;pos=r;w=50;h=50#0,50,50,50))",
    ),
    (
      "block_margin_auto_top__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=200;h=200;ai=c#0,0,200,200(dir=r;bs=c;pos=r;w=50;h=50;mt=a#150,0,50,50)(dir=r;bs=c;pos=r;w=50;h=50#150,50,50,50))",
    ),
    (
      "block_margin_x_exceeds_container_width__border_box_ltr", "1|M,M|(d=b;pos=a;w=20#0,0,20,20(pos=r;h=10;mr=10;ml=30#30,0,0,10)(pos=r;h=10;mr=10;ml=30#30,10,0,10(pos=r;h=10#0,0,0,10)))",
    ),
    (
      "block_margin_x_exceeds_container_width__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=20#0,0,20,20(dir=r;pos=r;h=10;mr=10;ml=30#10,0,0,10)(dir=r;pos=r;h=10;mr=10;ml=30#10,10,0,10(dir=r;pos=r;h=10#0,0,0,10)))",
    ),
    (
      "block_margin_x_exceeds_container_width__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=20#0,0,20,20(bs=c;pos=r;h=10;mr=10;ml=30#30,0,0,10)(bs=c;pos=r;h=10;mr=10;ml=30#30,10,0,10(bs=c;pos=r;h=10#0,0,0,10)))",
    ),
    (
      "block_margin_x_exceeds_container_width__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=20#0,0,20,20(dir=r;bs=c;pos=r;h=10;mr=10;ml=30#10,0,0,10)(dir=r;bs=c;pos=r;h=10;mr=10;ml=30#10,10,0,10(dir=r;bs=c;pos=r;h=10#0,0,0,10)))",
    ),
    (
      "block_margin_x_fixed_auto_bottom__border_box_ltr", "1|M,M|(d=b;pos=a;w=50#0,0,50,20(pos=r;w=20;h=10;mb=a#0,0,20,10)(pos=r;h=10#0,10,50,10))",
    ),
    (
      "block_margin_x_fixed_auto_bottom__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,20(dir=r;pos=r;w=20;h=10;mb=a#30,0,20,10)(dir=r;pos=r;h=10#0,10,50,10))",
    ),
    (
      "block_margin_x_fixed_auto_bottom__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,20(bs=c;pos=r;w=20;h=10;mb=a#0,0,20,10)(bs=c;pos=r;h=10#0,10,50,10))",
    ),
    (
      "block_margin_x_fixed_auto_bottom__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,20(dir=r;bs=c;pos=r;w=20;h=10;mb=a#30,0,20,10)(dir=r;bs=c;pos=r;h=10#0,10,50,10))",
    ),
    (
      "block_margin_x_fixed_auto_left__border_box_ltr", "1|M,M|(d=b;pos=a;w=50#0,0,50,20(pos=r;w=20;h=10;ml=a#30,0,20,10)(pos=r;h=10#0,10,50,10))",
    ),
    (
      "block_margin_x_fixed_auto_left__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,20(dir=r;pos=r;w=20;h=10;ml=a#30,0,20,10)(dir=r;pos=r;h=10#0,10,50,10))",
    ),
    (
      "block_margin_x_fixed_auto_left__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,20(bs=c;pos=r;w=20;h=10;ml=a#30,0,20,10)(bs=c;pos=r;h=10#0,10,50,10))",
    ),
    (
      "block_margin_x_fixed_auto_left__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,20(dir=r;bs=c;pos=r;w=20;h=10;ml=a#30,0,20,10)(dir=r;bs=c;pos=r;h=10#0,10,50,10))",
    ),
    (
      "block_margin_x_fixed_auto_left_and_right__border_box_ltr", "1|M,M|(d=b;pos=a;w=50#0,0,50,20(pos=r;w=20;h=10;mr=a;ml=a#15,0,20,10)(pos=r;h=10#0,10,50,10))",
    ),
    (
      "block_margin_x_fixed_auto_left_and_right__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,20(dir=r;pos=r;w=20;h=10;mr=a;ml=a#15,0,20,10)(dir=r;pos=r;h=10#0,10,50,10))",
    ),
    (
      "block_margin_x_fixed_auto_left_and_right__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,20(bs=c;pos=r;w=20;h=10;mr=a;ml=a#15,0,20,10)(bs=c;pos=r;h=10#0,10,50,10))",
    ),
    (
      "block_margin_x_fixed_auto_left_and_right__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,20(dir=r;bs=c;pos=r;w=20;h=10;mr=a;ml=a#15,0,20,10)(dir=r;bs=c;pos=r;h=10#0,10,50,10))",
    ),
    (
      "block_margin_x_fixed_auto_right__border_box_ltr", "1|M,M|(d=b;pos=a;w=50#0,0,50,20(pos=r;w=20;h=10;mr=a#0,0,20,10)(pos=r;h=10#0,10,50,10))",
    ),
    (
      "block_margin_x_fixed_auto_right__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,20(dir=r;pos=r;w=20;h=10;mr=a#0,0,20,10)(dir=r;pos=r;h=10#0,10,50,10))",
    ),
    (
      "block_margin_x_fixed_auto_right__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,20(bs=c;pos=r;w=20;h=10;mr=a#0,0,20,10)(bs=c;pos=r;h=10#0,10,50,10))",
    ),
    (
      "block_margin_x_fixed_auto_right__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,20(dir=r;bs=c;pos=r;w=20;h=10;mr=a#0,0,20,10)(dir=r;bs=c;pos=r;h=10#0,10,50,10))",
    ),
    (
      "block_margin_x_fixed_auto_top__border_box_ltr", "1|M,M|(d=b;pos=a;w=50#0,0,50,20(pos=r;w=20;h=10;mt=a#0,0,20,10)(pos=r;h=10#0,10,50,10))",
    ),
    (
      "block_margin_x_fixed_auto_top__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,20(dir=r;pos=r;w=20;h=10;mt=a#30,0,20,10)(dir=r;pos=r;h=10#0,10,50,10))",
    ),
    (
      "block_margin_x_fixed_auto_top__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,20(bs=c;pos=r;w=20;h=10;mt=a#0,0,20,10)(bs=c;pos=r;h=10#0,10,50,10))",
    ),
    (
      "block_margin_x_fixed_auto_top__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,20(dir=r;bs=c;pos=r;w=20;h=10;mt=a#30,0,20,10)(dir=r;bs=c;pos=r;h=10#0,10,50,10))",
    ),
    (
      "block_margin_x_fixed_size_negative__border_box_ltr", "1|M,M|(d=b;pos=a;w=50#0,0,50,20(pos=r;h=10;mr=-5;ml=-10#-10,0,65,10)(pos=r;h=10#0,10,50,10))",
    ),
    (
      "block_margin_x_fixed_size_negative__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,20(dir=r;pos=r;h=10;mr=-5;ml=-10#-10,0,65,10)(dir=r;pos=r;h=10#0,10,50,10))",
    ),
    (
      "block_margin_x_fixed_size_negative__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,20(bs=c;pos=r;h=10;mr=-5;ml=-10#-10,0,65,10)(bs=c;pos=r;h=10#0,10,50,10))",
    ),
    (
      "block_margin_x_fixed_size_negative__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,20(dir=r;bs=c;pos=r;h=10;mr=-5;ml=-10#-10,0,65,10)(dir=r;bs=c;pos=r;h=10#0,10,50,10))",
    ),
    (
      "block_margin_x_fixed_size_positive__border_box_ltr", "1|M,M|(d=b;pos=a;w=50#0,0,50,20(pos=r;h=10;mr=5;ml=10#10,0,35,10)(pos=r;h=10#0,10,50,10))",
    ),
    (
      "block_margin_x_fixed_size_positive__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,20(dir=r;pos=r;h=10;mr=5;ml=10#10,0,35,10)(dir=r;pos=r;h=10#0,10,50,10))",
    ),
    (
      "block_margin_x_fixed_size_positive__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,20(bs=c;pos=r;h=10;mr=5;ml=10#10,0,35,10)(bs=c;pos=r;h=10#0,10,50,10))",
    ),
    (
      "block_margin_x_fixed_size_positive__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,20(dir=r;bs=c;pos=r;h=10;mr=5;ml=10#10,0,35,10)(dir=r;bs=c;pos=r;h=10#0,10,50,10))",
    ),
    (
      "block_margin_x_intrinsic_size_negative__border_box_ltr", "1|M,M|(d=b;pos=a#0,0,0,20(pos=r;h=10;mr=-5;ml=-10#-10,0,15,10)(pos=r;h=10#0,10,0,10))",
    ),
    (
      "block_margin_x_intrinsic_size_negative__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a#0,0,0,20(dir=r;pos=r;h=10;mr=-5;ml=-10#-10,0,15,10)(dir=r;pos=r;h=10#0,10,0,10))",
    ),
    (
      "block_margin_x_intrinsic_size_negative__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a#0,0,0,20(bs=c;pos=r;h=10;mr=-5;ml=-10#-10,0,15,10)(bs=c;pos=r;h=10#0,10,0,10))",
    ),
    (
      "block_margin_x_intrinsic_size_negative__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a#0,0,0,20(dir=r;bs=c;pos=r;h=10;mr=-5;ml=-10#-10,0,15,10)(dir=r;bs=c;pos=r;h=10#0,10,0,10))",
    ),
    (
      "block_margin_x_intrinsic_size_positive__border_box_ltr", "1|M,M|(d=b;pos=a#0,0,15,20(pos=r;h=10;mr=5;ml=10#10,0,0,10)(pos=r;h=10#0,10,15,10))",
    ),
    (
      "block_margin_x_intrinsic_size_positive__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a#0,0,15,20(dir=r;pos=r;h=10;mr=5;ml=10#10,0,0,10)(dir=r;pos=r;h=10#0,10,15,10))",
    ),
    (
      "block_margin_x_intrinsic_size_positive__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a#0,0,15,20(bs=c;pos=r;h=10;mr=5;ml=10#10,0,0,10)(bs=c;pos=r;h=10#0,10,15,10))",
    ),
    (
      "block_margin_x_intrinsic_size_positive__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a#0,0,15,20(dir=r;bs=c;pos=r;h=10;mr=5;ml=10#10,0,0,10)(dir=r;bs=c;pos=r;h=10#0,10,15,10))",
    ),
    (
      "block_margin_x_percentage_fixed_size_negative__border_box_ltr", "1|M,M|(d=b;pos=a;w=50#0,0,50,20(pos=r;h=10;mr=-10%;ml=-20%#-10,0,65,10)(pos=r;h=10#0,10,50,10))",
    ),
    (
      "block_margin_x_percentage_fixed_size_negative__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,20(dir=r;pos=r;h=10;mr=-10%;ml=-20%#-10,0,65,10)(dir=r;pos=r;h=10#0,10,50,10))",
    ),
    (
      "block_margin_x_percentage_fixed_size_negative__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,20(bs=c;pos=r;h=10;mr=-10%;ml=-20%#-10,0,65,10)(bs=c;pos=r;h=10#0,10,50,10))",
    ),
    (
      "block_margin_x_percentage_fixed_size_negative__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,20(dir=r;bs=c;pos=r;h=10;mr=-10%;ml=-20%#-10,0,65,10)(dir=r;bs=c;pos=r;h=10#0,10,50,10))",
    ),
    (
      "block_margin_x_percentage_fixed_size_positive__border_box_ltr", "1|M,M|(d=b;pos=a;w=50#0,0,50,20(pos=r;h=10;mr=10%;ml=20%#10,0,35,10)(pos=r;h=10#0,10,50,10))",
    ),
    (
      "block_margin_x_percentage_fixed_size_positive__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,20(dir=r;pos=r;h=10;mr=10%;ml=20%#10,0,35,10)(dir=r;pos=r;h=10#0,10,50,10))",
    ),
    (
      "block_margin_x_percentage_fixed_size_positive__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,20(bs=c;pos=r;h=10;mr=10%;ml=20%#10,0,35,10)(bs=c;pos=r;h=10#0,10,50,10))",
    ),
    (
      "block_margin_x_percentage_fixed_size_positive__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,20(dir=r;bs=c;pos=r;h=10;mr=10%;ml=20%#10,0,35,10)(dir=r;bs=c;pos=r;h=10#0,10,50,10))",
    ),
    (
      "block_margin_x_percentage_intrinsic_size_other_negative__border_box_ltr",
      "1|M,M|(d=b;pos=a#0,0,100,20(pos=r;h=10;mr=-10%;ml=-20%#-20,0,130,10)(pos=r;w=100;h=10#0,10,100,10))",
    ),
    (
      "block_margin_x_percentage_intrinsic_size_other_negative__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=a#0,0,100,20(dir=r;pos=r;h=10;mr=-10%;ml=-20%#-20,0,130,10)(dir=r;pos=r;w=100;h=10#0,10,100,10))",
    ),
    (
      "block_margin_x_percentage_intrinsic_size_other_negative__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a#0,0,100,20(bs=c;pos=r;h=10;mr=-10%;ml=-20%#-20,0,130,10)(bs=c;pos=r;w=100;h=10#0,10,100,10))",
    ),
    (
      "block_margin_x_percentage_intrinsic_size_other_negative__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a#0,0,100,20(dir=r;bs=c;pos=r;h=10;mr=-10%;ml=-20%#-20,0,130,10)(dir=r;bs=c;pos=r;w=100;h=10#0,10,100,10))",
    ),
    (
      "block_margin_x_percentage_intrinsic_size_other_positive__border_box_ltr",
      "1|M,M|(d=b;pos=a#0,0,100,20(pos=r;h=10;mr=10%;ml=20%#20,0,70,10)(pos=r;w=100;h=10#0,10,100,10))",
    ),
    (
      "block_margin_x_percentage_intrinsic_size_other_positive__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=a#0,0,100,20(dir=r;pos=r;h=10;mr=10%;ml=20%#20,0,70,10)(dir=r;pos=r;w=100;h=10#0,10,100,10))",
    ),
    (
      "block_margin_x_percentage_intrinsic_size_other_positive__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a#0,0,100,20(bs=c;pos=r;h=10;mr=10%;ml=20%#20,0,70,10)(bs=c;pos=r;w=100;h=10#0,10,100,10))",
    ),
    (
      "block_margin_x_percentage_intrinsic_size_other_positive__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a#0,0,100,20(dir=r;bs=c;pos=r;h=10;mr=10%;ml=20%#20,0,70,10)(dir=r;bs=c;pos=r;w=100;h=10#0,10,100,10))",
    ),
    (
      "block_margin_x_percentage_intrinsic_size_self_negative__border_box_ltr", "1|M,M|(d=b;pos=a#0,0,100,10(pos=r;w=100;h=10;mr=-10%;ml=-20%#-20,0,100,10))",
    ),
    (
      "block_margin_x_percentage_intrinsic_size_self_negative__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a#0,0,100,10(dir=r;pos=r;w=100;h=10;mr=-10%;ml=-20%#10,0,100,10))",
    ),
    (
      "block_margin_x_percentage_intrinsic_size_self_negative__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a#0,0,100,10(bs=c;pos=r;w=100;h=10;mr=-10%;ml=-20%#-20,0,100,10))",
    ),
    (
      "block_margin_x_percentage_intrinsic_size_self_negative__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a#0,0,100,10(dir=r;bs=c;pos=r;w=100;h=10;mr=-10%;ml=-20%#10,0,100,10))",
    ),
    (
      "block_margin_x_percentage_intrinsic_size_self_positive__border_box_ltr", "1|M,M|(d=b;pos=a#0,0,100,10(pos=r;w=100;h=10;mr=10%;ml=20%#20,0,100,10))",
    ),
    (
      "block_margin_x_percentage_intrinsic_size_self_positive__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a#0,0,100,10(dir=r;pos=r;w=100;h=10;mr=10%;ml=20%#-10,0,100,10))",
    ),
    (
      "block_margin_x_percentage_intrinsic_size_self_positive__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a#0,0,100,10(bs=c;pos=r;w=100;h=10;mr=10%;ml=20%#20,0,100,10))",
    ),
    (
      "block_margin_x_percentage_intrinsic_size_self_positive__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a#0,0,100,10(dir=r;bs=c;pos=r;w=100;h=10;mr=10%;ml=20%#-10,0,100,10))",
    ),
    (
      "block_margin_y_collapse_complex__border_box_ltr", "1|M,M|(d=b;pos=a;w=50#0,0,50,0(pos=r;h=10;mt=-10;mb=-10#0,-10,50,10)(pos=r;h=10;mt=-10;mb=-10#0,-10,50,10(pos=r;h=10;mt=-5;mb=-5#0,-5,0,10)(pos=r;h=10;mt=7;mb=3#0,7,0,10)(pos=r;h=10;mt=-6;mb=9#0,-6,0,10))(pos=r;h=10;mt=-5;mb=-5#0,-10,50,10)(pos=r;h=10;mt=-10;mb=-10#0,-10,50,10))",
    ),
    (
      "block_margin_y_collapse_complex__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,0(dir=r;pos=r;h=10;mt=-10;mb=-10#0,-10,50,10)(dir=r;pos=r;h=10;mt=-10;mb=-10#0,-10,50,10(dir=r;pos=r;h=10;mt=-5;mb=-5#50,-5,0,10)(dir=r;pos=r;h=10;mt=7;mb=3#50,7,0,10)(dir=r;pos=r;h=10;mt=-6;mb=9#50,-6,0,10))(dir=r;pos=r;h=10;mt=-5;mb=-5#0,-10,50,10)(dir=r;pos=r;h=10;mt=-10;mb=-10#0,-10,50,10))",
    ),
    (
      "block_margin_y_collapse_complex__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,0(bs=c;pos=r;h=10;mt=-10;mb=-10#0,-10,50,10)(bs=c;pos=r;h=10;mt=-10;mb=-10#0,-10,50,10(bs=c;pos=r;h=10;mt=-5;mb=-5#0,-5,0,10)(bs=c;pos=r;h=10;mt=7;mb=3#0,7,0,10)(bs=c;pos=r;h=10;mt=-6;mb=9#0,-6,0,10))(bs=c;pos=r;h=10;mt=-5;mb=-5#0,-10,50,10)(bs=c;pos=r;h=10;mt=-10;mb=-10#0,-10,50,10))",
    ),
    (
      "block_margin_y_collapse_complex__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,0(dir=r;bs=c;pos=r;h=10;mt=-10;mb=-10#0,-10,50,10)(dir=r;bs=c;pos=r;h=10;mt=-10;mb=-10#0,-10,50,10(dir=r;bs=c;pos=r;h=10;mt=-5;mb=-5#50,-5,0,10)(dir=r;bs=c;pos=r;h=10;mt=7;mb=3#50,7,0,10)(dir=r;bs=c;pos=r;h=10;mt=-6;mb=9#50,-6,0,10))(dir=r;bs=c;pos=r;h=10;mt=-5;mb=-5#0,-10,50,10)(dir=r;bs=c;pos=r;h=10;mt=-10;mb=-10#0,-10,50,10))",
    ),
    (
      "block_margin_y_collapse_through_blocked_by_aspect_ratio__border_box_ltr",
      "1|M,M|(d=b;pos=a;w=50#0,0,50,65(d=b;pos=r;h=10;mb=10#0,0,50,10)(d=b;pos=r;mt=10;mb=10;ar=2#0,20,50,25)(d=b;pos=r;h=10;mt=10#0,55,50,10))",
    ),
    (
      "block_margin_y_collapse_through_blocked_by_aspect_ratio__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,65(d=b;dir=r;pos=r;h=10;mb=10#0,0,50,10)(d=b;dir=r;pos=r;mt=10;mb=10;ar=2#0,20,50,25)(d=b;dir=r;pos=r;h=10;mt=10#0,55,50,10))",
    ),
    (
      "block_margin_y_collapse_through_blocked_by_aspect_ratio__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,65(d=b;bs=c;pos=r;h=10;mb=10#0,0,50,10)(d=b;bs=c;pos=r;mt=10;mb=10;ar=2#0,20,50,25)(d=b;bs=c;pos=r;h=10;mt=10#0,55,50,10))",
    ),
    (
      "block_margin_y_collapse_through_blocked_by_aspect_ratio__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,65(d=b;dir=r;bs=c;pos=r;h=10;mb=10#0,0,50,10)(d=b;dir=r;bs=c;pos=r;mt=10;mb=10;ar=2#0,20,50,25)(d=b;dir=r;bs=c;pos=r;h=10;mt=10#0,55,50,10))",
    ),
    (
      "block_margin_y_collapse_through_blocked_by_border_bottom__border_box_ltr",
      "1|M,M|(d=b;pos=a;w=50#0,0,50,30(d=b;pos=r;h=10;mb=10#0,0,50,10)(d=b;pos=r;mt=10;mb=10#0,20,50,0)(d=b;pos=r;h=10;mt=10#0,20,50,10))",
    ),
    (
      "block_margin_y_collapse_through_blocked_by_border_bottom__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,30(d=b;dir=r;pos=r;h=10;mb=10#0,0,50,10)(d=b;dir=r;pos=r;mt=10;mb=10#0,20,50,0)(d=b;dir=r;pos=r;h=10;mt=10#0,20,50,10))",
    ),
    (
      "block_margin_y_collapse_through_blocked_by_border_bottom__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,30(d=b;bs=c;pos=r;h=10;mb=10#0,0,50,10)(d=b;bs=c;pos=r;mt=10;mb=10#0,20,50,0)(d=b;bs=c;pos=r;h=10;mt=10#0,20,50,10))",
    ),
    (
      "block_margin_y_collapse_through_blocked_by_border_bottom__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,30(d=b;dir=r;bs=c;pos=r;h=10;mb=10#0,0,50,10)(d=b;dir=r;bs=c;pos=r;mt=10;mb=10#0,20,50,0)(d=b;dir=r;bs=c;pos=r;h=10;mt=10#0,20,50,10))",
    ),
    (
      "block_margin_y_collapse_through_blocked_by_border_top__border_box_ltr", "1|M,M|(d=b;pos=a;w=50#0,0,50,30(d=b;pos=r;h=10;mb=10#0,0,50,10)(d=b;pos=r;mt=10;mb=10#0,20,50,0)(d=b;pos=r;h=10;mt=10#0,20,50,10))",
    ),
    (
      "block_margin_y_collapse_through_blocked_by_border_top__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,30(d=b;dir=r;pos=r;h=10;mb=10#0,0,50,10)(d=b;dir=r;pos=r;mt=10;mb=10#0,20,50,0)(d=b;dir=r;pos=r;h=10;mt=10#0,20,50,10))",
    ),
    (
      "block_margin_y_collapse_through_blocked_by_border_top__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,30(d=b;bs=c;pos=r;h=10;mb=10#0,0,50,10)(d=b;bs=c;pos=r;mt=10;mb=10#0,20,50,0)(d=b;bs=c;pos=r;h=10;mt=10#0,20,50,10))",
    ),
    (
      "block_margin_y_collapse_through_blocked_by_border_top__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,30(d=b;dir=r;bs=c;pos=r;h=10;mb=10#0,0,50,10)(d=b;dir=r;bs=c;pos=r;mt=10;mb=10#0,20,50,0)(d=b;dir=r;bs=c;pos=r;h=10;mt=10#0,20,50,10))",
    ),
    (
      "block_margin_y_collapse_through_blocked_by_height__border_box_ltr", "1|M,M|(d=b;pos=a;w=50#0,0,50,41(d=b;pos=r;h=10;mb=10#0,0,50,10)(d=b;pos=r;h=1;mt=10;mb=10#0,20,50,1)(d=b;pos=r;h=10;mt=10#0,31,50,10))",
    ),
    (
      "block_margin_y_collapse_through_blocked_by_height__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,41(d=b;dir=r;pos=r;h=10;mb=10#0,0,50,10)(d=b;dir=r;pos=r;h=1;mt=10;mb=10#0,20,50,1)(d=b;dir=r;pos=r;h=10;mt=10#0,31,50,10))",
    ),
    (
      "block_margin_y_collapse_through_blocked_by_height__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,41(d=b;bs=c;pos=r;h=10;mb=10#0,0,50,10)(d=b;bs=c;pos=r;h=1;mt=10;mb=10#0,20,50,1)(d=b;bs=c;pos=r;h=10;mt=10#0,31,50,10))",
    ),
    (
      "block_margin_y_collapse_through_blocked_by_height__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,41(d=b;dir=r;bs=c;pos=r;h=10;mb=10#0,0,50,10)(d=b;dir=r;bs=c;pos=r;h=1;mt=10;mb=10#0,20,50,1)(d=b;dir=r;bs=c;pos=r;h=10;mt=10#0,31,50,10))",
    ),
    (
      "block_margin_y_collapse_through_blocked_by_line_box__border_box_ltr", "1|M,M|(d=b;pos=a;w=50#0,0,50,50(d=b;pos=r;h=10;mb=10#0,0,50,10)(d=b;pos=r;mt=10;mb=10;tx=2#0,20,50,10)(d=b;pos=r;h=10;mt=10#0,40,50,10))",
    ),
    (
      "block_margin_y_collapse_through_blocked_by_line_box__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,50(d=b;dir=r;pos=r;h=10;mb=10#0,0,50,10)(d=b;dir=r;pos=r;mt=10;mb=10;tx=2#0,20,50,10)(d=b;dir=r;pos=r;h=10;mt=10#0,40,50,10))",
    ),
    (
      "block_margin_y_collapse_through_blocked_by_line_box__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,50(d=b;bs=c;pos=r;h=10;mb=10#0,0,50,10)(d=b;bs=c;pos=r;mt=10;mb=10;tx=2#0,20,50,10)(d=b;bs=c;pos=r;h=10;mt=10#0,40,50,10))",
    ),
    (
      "block_margin_y_collapse_through_blocked_by_line_box__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,50(d=b;dir=r;bs=c;pos=r;h=10;mb=10#0,0,50,10)(d=b;dir=r;bs=c;pos=r;mt=10;mb=10;tx=2#0,20,50,10)(d=b;dir=r;bs=c;pos=r;h=10;mt=10#0,40,50,10))",
    ),
    (
      "block_margin_y_collapse_through_blocked_by_line_box_with_height_zero__border_box_ltr",
      "1|M,M|(d=b;pos=a;w=50#0,0,50,40(d=b;pos=r;h=10;mb=10#0,0,50,10)(d=b;pos=r;h=0;mt=10;mb=10;tx=2#0,20,50,0)(d=b;pos=r;h=10;mt=10#0,30,50,10))",
    ),
    (
      "block_margin_y_collapse_through_blocked_by_line_box_with_height_zero__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,40(d=b;dir=r;pos=r;h=10;mb=10#0,0,50,10)(d=b;dir=r;pos=r;h=0;mt=10;mb=10;tx=2#0,20,50,0)(d=b;dir=r;pos=r;h=10;mt=10#0,30,50,10))",
    ),
    (
      "block_margin_y_collapse_through_blocked_by_line_box_with_height_zero__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,40(d=b;bs=c;pos=r;h=10;mb=10#0,0,50,10)(d=b;bs=c;pos=r;h=0;mt=10;mb=10;tx=2#0,20,50,0)(d=b;bs=c;pos=r;h=10;mt=10#0,30,50,10))",
    ),
    (
      "block_margin_y_collapse_through_blocked_by_line_box_with_height_zero__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,40(d=b;dir=r;bs=c;pos=r;h=10;mb=10#0,0,50,10)(d=b;dir=r;bs=c;pos=r;h=0;mt=10;mb=10;tx=2#0,20,50,0)(d=b;dir=r;bs=c;pos=r;h=10;mt=10#0,30,50,10))",
    ),
    (
      "block_margin_y_collapse_through_blocked_by_line_box_with_max_height_zero__border_box_ltr",
      "1|M,M|(d=b;pos=a;w=50#0,0,50,40(d=b;pos=r;h=10;mb=10#0,0,50,10)(d=b;pos=r;xh=0;mt=10;mb=10;tx=2#0,20,50,0)(d=b;pos=r;h=10;mt=10#0,30,50,10))",
    ),
    (
      "block_margin_y_collapse_through_blocked_by_line_box_with_max_height_zero__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,40(d=b;dir=r;pos=r;h=10;mb=10#0,0,50,10)(d=b;dir=r;pos=r;xh=0;mt=10;mb=10;tx=2#0,20,50,0)(d=b;dir=r;pos=r;h=10;mt=10#0,30,50,10))",
    ),
    (
      "block_margin_y_collapse_through_blocked_by_line_box_with_max_height_zero__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,40(d=b;bs=c;pos=r;h=10;mb=10#0,0,50,10)(d=b;bs=c;pos=r;xh=0;mt=10;mb=10;tx=2#0,20,50,0)(d=b;bs=c;pos=r;h=10;mt=10#0,30,50,10))",
    ),
    (
      "block_margin_y_collapse_through_blocked_by_line_box_with_max_height_zero__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,40(d=b;dir=r;bs=c;pos=r;h=10;mb=10#0,0,50,10)(d=b;dir=r;bs=c;pos=r;xh=0;mt=10;mb=10;tx=2#0,20,50,0)(d=b;dir=r;bs=c;pos=r;h=10;mt=10#0,30,50,10))",
    ),
    (
      "block_margin_y_collapse_through_blocked_by_min_height__border_box_ltr", "1|M,M|(d=b;pos=a;w=50#0,0,50,41(d=b;pos=r;h=10;mb=10#0,0,50,10)(d=b;pos=r;mh=1;mt=10;mb=10#0,20,50,1)(d=b;pos=r;h=10;mt=10#0,31,50,10))",
    ),
    (
      "block_margin_y_collapse_through_blocked_by_min_height__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,41(d=b;dir=r;pos=r;h=10;mb=10#0,0,50,10)(d=b;dir=r;pos=r;mh=1;mt=10;mb=10#0,20,50,1)(d=b;dir=r;pos=r;h=10;mt=10#0,31,50,10))",
    ),
    (
      "block_margin_y_collapse_through_blocked_by_min_height__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,41(d=b;bs=c;pos=r;h=10;mb=10#0,0,50,10)(d=b;bs=c;pos=r;mh=1;mt=10;mb=10#0,20,50,1)(d=b;bs=c;pos=r;h=10;mt=10#0,31,50,10))",
    ),
    (
      "block_margin_y_collapse_through_blocked_by_min_height__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,41(d=b;dir=r;bs=c;pos=r;h=10;mb=10#0,0,50,10)(d=b;dir=r;bs=c;pos=r;mh=1;mt=10;mb=10#0,20,50,1)(d=b;dir=r;bs=c;pos=r;h=10;mt=10#0,31,50,10))",
    ),
    (
      "block_margin_y_collapse_through_blocked_by_overflow_x_hidden__border_box_ltr",
      "1|M,M|(d=b;pos=a;w=50#0,0,50,40(d=b;pos=r;h=10;mb=10#0,0,50,10)(d=b;ox=h;sb=15;pos=r;mt=10;mb=10#0,20,50,0,0,0)(d=b;pos=r;h=10;mt=10#0,30,50,10))",
    ),
    (
      "block_margin_y_collapse_through_blocked_by_overflow_x_hidden__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,40(d=b;dir=r;pos=r;h=10;mb=10#0,0,50,10)(d=b;dir=r;ox=h;sb=15;pos=r;mt=10;mb=10#0,20,50,0,0,0)(d=b;dir=r;pos=r;h=10;mt=10#0,30,50,10))",
    ),
    (
      "block_margin_y_collapse_through_blocked_by_overflow_x_hidden__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,40(d=b;bs=c;pos=r;h=10;mb=10#0,0,50,10)(d=b;bs=c;ox=h;sb=15;pos=r;mt=10;mb=10#0,20,50,0,0,0)(d=b;bs=c;pos=r;h=10;mt=10#0,30,50,10))",
    ),
    (
      "block_margin_y_collapse_through_blocked_by_overflow_x_hidden__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,40(d=b;dir=r;bs=c;pos=r;h=10;mb=10#0,0,50,10)(d=b;dir=r;bs=c;ox=h;sb=15;pos=r;mt=10;mb=10#0,20,50,0,0,0)(d=b;dir=r;bs=c;pos=r;h=10;mt=10#0,30,50,10))",
    ),
    (
      "block_margin_y_collapse_through_blocked_by_overflow_x_scroll__border_box_ltr",
      "1|M,M|(d=b;pos=a;w=50#0,0,50,55(d=b;pos=r;h=10;mb=10#0,0,50,10)(d=b;ox=s;sb=15;pos=r;mt=10;mb=10#0,20,50,15,0,0)(d=b;pos=r;h=10;mt=10#0,45,50,10))",
    ),
    (
      "block_margin_y_collapse_through_blocked_by_overflow_x_scroll__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,55(d=b;dir=r;pos=r;h=10;mb=10#0,0,50,10)(d=b;dir=r;ox=s;sb=15;pos=r;mt=10;mb=10#0,20,50,15,0,0)(d=b;dir=r;pos=r;h=10;mt=10#0,45,50,10))",
    ),
    (
      "block_margin_y_collapse_through_blocked_by_overflow_x_scroll__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,55(d=b;bs=c;pos=r;h=10;mb=10#0,0,50,10)(d=b;bs=c;ox=s;sb=15;pos=r;mt=10;mb=10#0,20,50,15,0,0)(d=b;bs=c;pos=r;h=10;mt=10#0,45,50,10))",
    ),
    (
      "block_margin_y_collapse_through_blocked_by_overflow_x_scroll__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,55(d=b;dir=r;bs=c;pos=r;h=10;mb=10#0,0,50,10)(d=b;dir=r;bs=c;ox=s;sb=15;pos=r;mt=10;mb=10#0,20,50,15,0,0)(d=b;dir=r;bs=c;pos=r;h=10;mt=10#0,45,50,10))",
    ),
    (
      "block_margin_y_collapse_through_blocked_by_overflow_y_hidden__border_box_ltr",
      "1|M,M|(d=b;pos=a;w=50#0,0,50,40(d=b;pos=r;h=10;mb=10#0,0,50,10)(d=b;oy=h;sb=15;pos=r;mt=10;mb=10#0,20,50,0,0,0)(d=b;pos=r;h=10;mt=10#0,30,50,10))",
    ),
    (
      "block_margin_y_collapse_through_blocked_by_overflow_y_hidden__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,40(d=b;dir=r;pos=r;h=10;mb=10#0,0,50,10)(d=b;dir=r;oy=h;sb=15;pos=r;mt=10;mb=10#0,20,50,0,0,0)(d=b;dir=r;pos=r;h=10;mt=10#0,30,50,10))",
    ),
    (
      "block_margin_y_collapse_through_blocked_by_overflow_y_hidden__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,40(d=b;bs=c;pos=r;h=10;mb=10#0,0,50,10)(d=b;bs=c;oy=h;sb=15;pos=r;mt=10;mb=10#0,20,50,0,0,0)(d=b;bs=c;pos=r;h=10;mt=10#0,30,50,10))",
    ),
    (
      "block_margin_y_collapse_through_blocked_by_overflow_y_hidden__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,40(d=b;dir=r;bs=c;pos=r;h=10;mb=10#0,0,50,10)(d=b;dir=r;bs=c;oy=h;sb=15;pos=r;mt=10;mb=10#0,20,50,0,0,0)(d=b;dir=r;bs=c;pos=r;h=10;mt=10#0,30,50,10))",
    ),
    (
      "block_margin_y_collapse_through_blocked_by_overflow_y_scroll__border_box_ltr",
      "1|M,M|(d=b;pos=a;w=50#0,0,50,40(d=b;pos=r;h=10;mb=10#0,0,50,10)(d=b;oy=s;sb=15;pos=r;mt=10;mb=10#0,20,50,0,0,0)(d=b;pos=r;h=10;mt=10#0,30,50,10))",
    ),
    (
      "block_margin_y_collapse_through_blocked_by_overflow_y_scroll__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,40(d=b;dir=r;pos=r;h=10;mb=10#0,0,50,10)(d=b;dir=r;oy=s;sb=15;pos=r;mt=10;mb=10#0,20,50,0,0,0)(d=b;dir=r;pos=r;h=10;mt=10#0,30,50,10))",
    ),
    (
      "block_margin_y_collapse_through_blocked_by_overflow_y_scroll__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,40(d=b;bs=c;pos=r;h=10;mb=10#0,0,50,10)(d=b;bs=c;oy=s;sb=15;pos=r;mt=10;mb=10#0,20,50,0,0,0)(d=b;bs=c;pos=r;h=10;mt=10#0,30,50,10))",
    ),
    (
      "block_margin_y_collapse_through_blocked_by_overflow_y_scroll__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,40(d=b;dir=r;bs=c;pos=r;h=10;mb=10#0,0,50,10)(d=b;dir=r;bs=c;oy=s;sb=15;pos=r;mt=10;mb=10#0,20,50,0,0,0)(d=b;dir=r;bs=c;pos=r;h=10;mt=10#0,30,50,10))",
    ),
    (
      "block_margin_y_collapse_through_blocked_by_padding_bottom__border_box_ltr",
      "1|M,M|(d=b;pos=a;w=50#0,0,50,41(d=b;pos=r;h=10;mb=10#0,0,50,10)(d=b;pos=r;mt=10;mb=10;pb=1#0,20,50,1)(d=b;pos=r;h=10;mt=10#0,31,50,10))",
    ),
    (
      "block_margin_y_collapse_through_blocked_by_padding_bottom__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,41(d=b;dir=r;pos=r;h=10;mb=10#0,0,50,10)(d=b;dir=r;pos=r;mt=10;mb=10;pb=1#0,20,50,1)(d=b;dir=r;pos=r;h=10;mt=10#0,31,50,10))",
    ),
    (
      "block_margin_y_collapse_through_blocked_by_padding_bottom__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,41(d=b;bs=c;pos=r;h=10;mb=10#0,0,50,10)(d=b;bs=c;pos=r;mt=10;mb=10;pb=1#0,20,50,1)(d=b;bs=c;pos=r;h=10;mt=10#0,31,50,10))",
    ),
    (
      "block_margin_y_collapse_through_blocked_by_padding_bottom__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,41(d=b;dir=r;bs=c;pos=r;h=10;mb=10#0,0,50,10)(d=b;dir=r;bs=c;pos=r;mt=10;mb=10;pb=1#0,20,50,1)(d=b;dir=r;bs=c;pos=r;h=10;mt=10#0,31,50,10))",
    ),
    (
      "block_margin_y_collapse_through_blocked_by_padding_top__border_box_ltr", "1|M,M|(d=b;pos=a;w=50#0,0,50,41(d=b;pos=r;h=10;mb=10#0,0,50,10)(d=b;pos=r;mt=10;mb=10;pt=1#0,20,50,1)(d=b;pos=r;h=10;mt=10#0,31,50,10))",
    ),
    (
      "block_margin_y_collapse_through_blocked_by_padding_top__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,41(d=b;dir=r;pos=r;h=10;mb=10#0,0,50,10)(d=b;dir=r;pos=r;mt=10;mb=10;pt=1#0,20,50,1)(d=b;dir=r;pos=r;h=10;mt=10#0,31,50,10))",
    ),
    (
      "block_margin_y_collapse_through_blocked_by_padding_top__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,41(d=b;bs=c;pos=r;h=10;mb=10#0,0,50,10)(d=b;bs=c;pos=r;mt=10;mb=10;pt=1#0,20,50,1)(d=b;bs=c;pos=r;h=10;mt=10#0,31,50,10))",
    ),
    (
      "block_margin_y_collapse_through_blocked_by_padding_top__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,41(d=b;dir=r;bs=c;pos=r;h=10;mb=10#0,0,50,10)(d=b;dir=r;bs=c;pos=r;mt=10;mb=10;pt=1#0,20,50,1)(d=b;dir=r;bs=c;pos=r;h=10;mt=10#0,31,50,10))",
    ),
    (
      "block_margin_y_collapse_through_blocked_by_percentage_height__border_box_ltr",
      "1|M,M|(d=b;pos=a;w=50;h=100#0,0,50,100(d=b;pos=r;h=10;mb=10#0,0,50,10)(d=b;pos=r;h=10%;mt=10;mb=10#0,20,50,10(d=b;pos=r#0,0,50,0))(d=b;pos=r;h=10;mt=10#0,40,50,10))",
    ),
    (
      "block_margin_y_collapse_through_blocked_by_percentage_height__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=a;w=50;h=100#0,0,50,100(d=b;dir=r;pos=r;h=10;mb=10#0,0,50,10)(d=b;dir=r;pos=r;h=10%;mt=10;mb=10#0,20,50,10(d=b;dir=r;pos=r#0,0,50,0))(d=b;dir=r;pos=r;h=10;mt=10#0,40,50,10))",
    ),
    (
      "block_margin_y_collapse_through_blocked_by_percentage_height__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a;w=50;h=100#0,0,50,100(d=b;bs=c;pos=r;h=10;mb=10#0,0,50,10)(d=b;bs=c;pos=r;h=10%;mt=10;mb=10#0,20,50,10(d=b;bs=c;pos=r#0,0,50,0))(d=b;bs=c;pos=r;h=10;mt=10#0,40,50,10))",
    ),
    (
      "block_margin_y_collapse_through_blocked_by_percentage_height__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50;h=100#0,0,50,100(d=b;dir=r;bs=c;pos=r;h=10;mb=10#0,0,50,10)(d=b;dir=r;bs=c;pos=r;h=10%;mt=10;mb=10#0,20,50,10(d=b;dir=r;bs=c;pos=r#0,0,50,0))(d=b;dir=r;bs=c;pos=r;h=10;mt=10#0,40,50,10))",
    ),
    (
      "block_margin_y_collapse_through_child_blocked_by_parent_min_height__border_box_ltr",
      "1|M,M|(d=b;pos=a;w=50#0,0,50,60(d=b;pos=r;mh=30#0,20,50,30(d=b;pos=r;mb=20#0,0,50,0))(d=b;pos=r;h=10#0,50,50,10))",
    ),
    (
      "block_margin_y_collapse_through_child_blocked_by_parent_min_height__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,60(d=b;dir=r;pos=r;mh=30#0,20,50,30(d=b;dir=r;pos=r;mb=20#0,0,50,0))(d=b;dir=r;pos=r;h=10#0,50,50,10))",
    ),
  ])
}

///|
test "gentest/block/part_4" {
  run_gentest_suite([
    (
      "block_margin_y_collapse_through_child_blocked_by_parent_min_height__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,60(d=b;bs=c;pos=r;mh=30#0,20,50,30(d=b;bs=c;pos=r;mb=20#0,0,50,0))(d=b;bs=c;pos=r;h=10#0,50,50,10))",
    ),
    (
      "block_margin_y_collapse_through_child_blocked_by_parent_min_height__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,60(d=b;dir=r;bs=c;pos=r;mh=30#0,20,50,30(d=b;dir=r;bs=c;pos=r;mb=20#0,0,50,0))(d=b;dir=r;bs=c;pos=r;h=10#0,50,50,10))",
    ),
    (
      "block_margin_y_collapse_through_height_clamped_by_max_height__border_box_ltr",
      "1|M,M|(d=b;pos=a;w=50#0,0,50,30(d=b;pos=r;h=10;mb=10#0,0,50,10)(d=b;pos=r;h=10;xh=0;mt=10;mb=10#0,20,50,0(d=b;pos=r#0,0,50,0))(d=b;pos=r;h=10;mt=10#0,20,50,10))",
    ),
    (
      "block_margin_y_collapse_through_height_clamped_by_max_height__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,30(d=b;dir=r;pos=r;h=10;mb=10#0,0,50,10)(d=b;dir=r;pos=r;h=10;xh=0;mt=10;mb=10#0,20,50,0(d=b;dir=r;pos=r#0,0,50,0))(d=b;dir=r;pos=r;h=10;mt=10#0,20,50,10))",
    ),
    (
      "block_margin_y_collapse_through_height_clamped_by_max_height__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,30(d=b;bs=c;pos=r;h=10;mb=10#0,0,50,10)(d=b;bs=c;pos=r;h=10;xh=0;mt=10;mb=10#0,20,50,0(d=b;bs=c;pos=r#0,0,50,0))(d=b;bs=c;pos=r;h=10;mt=10#0,20,50,10))",
    ),
    (
      "block_margin_y_collapse_through_height_clamped_by_max_height__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,30(d=b;dir=r;bs=c;pos=r;h=10;mb=10#0,0,50,10)(d=b;dir=r;bs=c;pos=r;h=10;xh=0;mt=10;mb=10#0,20,50,0(d=b;dir=r;bs=c;pos=r#0,0,50,0))(d=b;dir=r;bs=c;pos=r;h=10;mt=10#0,20,50,10))",
    ),
    (
      "block_margin_y_collapse_through_negative__border_box_ltr", "1|M,M|(d=b;pos=a;w=50#0,0,50,13(d=b;pos=r;h=10;mb=-5#0,0,50,10)(d=b;pos=r;mt=-7;mb=-3#0,3,50,0)(d=b;pos=r;h=10;mt=-2#0,3,50,10))",
    ),
    (
      "block_margin_y_collapse_through_negative__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,13(d=b;dir=r;pos=r;h=10;mb=-5#0,0,50,10)(d=b;dir=r;pos=r;mt=-7;mb=-3#0,3,50,0)(d=b;dir=r;pos=r;h=10;mt=-2#0,3,50,10))",
    ),
    (
      "block_margin_y_collapse_through_negative__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,13(d=b;bs=c;pos=r;h=10;mb=-5#0,0,50,10)(d=b;bs=c;pos=r;mt=-7;mb=-3#0,3,50,0)(d=b;bs=c;pos=r;h=10;mt=-2#0,3,50,10))",
    ),
    (
      "block_margin_y_collapse_through_negative__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,13(d=b;dir=r;bs=c;pos=r;h=10;mb=-5#0,0,50,10)(d=b;dir=r;bs=c;pos=r;mt=-7;mb=-3#0,3,50,0)(d=b;dir=r;bs=c;pos=r;h=10;mt=-2#0,3,50,10))",
    ),
    (
      "block_margin_y_collapse_through_percentage_min_height_indefinite_parent__border_box_ltr",
      "1|M,M|(d=b;pos=a;w=50#0,0,50,30(d=b;pos=r;h=10;mb=10#0,0,50,10)(d=b;pos=r;mh=10%;mt=10;mb=10#0,20,50,0(d=b;pos=r#0,0,50,0))(d=b;pos=r;h=10;mt=10#0,20,50,10))",
    ),
    (
      "block_margin_y_collapse_through_percentage_min_height_indefinite_parent__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,30(d=b;dir=r;pos=r;h=10;mb=10#0,0,50,10)(d=b;dir=r;pos=r;mh=10%;mt=10;mb=10#0,20,50,0(d=b;dir=r;pos=r#0,0,50,0))(d=b;dir=r;pos=r;h=10;mt=10#0,20,50,10))",
    ),
    (
      "block_margin_y_collapse_through_percentage_min_height_indefinite_parent__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,30(d=b;bs=c;pos=r;h=10;mb=10#0,0,50,10)(d=b;bs=c;pos=r;mh=10%;mt=10;mb=10#0,20,50,0(d=b;bs=c;pos=r#0,0,50,0))(d=b;bs=c;pos=r;h=10;mt=10#0,20,50,10))",
    ),
    (
      "block_margin_y_collapse_through_percentage_min_height_indefinite_parent__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,30(d=b;dir=r;bs=c;pos=r;h=10;mb=10#0,0,50,10)(d=b;dir=r;bs=c;pos=r;mh=10%;mt=10;mb=10#0,20,50,0(d=b;dir=r;bs=c;pos=r#0,0,50,0))(d=b;dir=r;bs=c;pos=r;h=10;mt=10#0,20,50,10))",
    ),
    (
      "block_margin_y_collapse_through_positive__border_box_ltr", "1|M,M|(d=b;pos=a;w=50#0,0,50,30(d=b;pos=r;h=10;mb=10#0,0,50,10)(d=b;pos=r;mt=10;mb=10#0,20,50,0)(d=b;pos=r;h=10;mt=10#0,20,50,10))",
    ),
    (
      "block_margin_y_collapse_through_positive__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,30(d=b;dir=r;pos=r;h=10;mb=10#0,0,50,10)(d=b;dir=r;pos=r;mt=10;mb=10#0,20,50,0)(d=b;dir=r;pos=r;h=10;mt=10#0,20,50,10))",
    ),
    (
      "block_margin_y_collapse_through_positive__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,30(d=b;bs=c;pos=r;h=10;mb=10#0,0,50,10)(d=b;bs=c;pos=r;mt=10;mb=10#0,20,50,0)(d=b;bs=c;pos=r;h=10;mt=10#0,20,50,10))",
    ),
    (
      "block_margin_y_collapse_through_positive__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,30(d=b;dir=r;bs=c;pos=r;h=10;mb=10#0,0,50,10)(d=b;dir=r;bs=c;pos=r;mt=10;mb=10#0,20,50,0)(d=b;dir=r;bs=c;pos=r;h=10;mt=10#0,20,50,10))",
    ),
    (
      "block_margin_y_collapse_through_positive_and_negative__border_box_ltr", "1|M,M|(d=b;pos=a;w=50#0,0,50,17(d=b;pos=r;h=10;mb=-10#0,0,50,10)(d=b;pos=r;mt=5;mb=-4#0,5,50,0)(d=b;pos=r;h=10;mt=7#0,7,50,10))",
    ),
    (
      "block_margin_y_collapse_through_positive_and_negative__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,17(d=b;dir=r;pos=r;h=10;mb=-10#0,0,50,10)(d=b;dir=r;pos=r;mt=5;mb=-4#0,5,50,0)(d=b;dir=r;pos=r;h=10;mt=7#0,7,50,10))",
    ),
    (
      "block_margin_y_collapse_through_positive_and_negative__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,17(d=b;bs=c;pos=r;h=10;mb=-10#0,0,50,10)(d=b;bs=c;pos=r;mt=5;mb=-4#0,5,50,0)(d=b;bs=c;pos=r;h=10;mt=7#0,7,50,10))",
    ),
    (
      "block_margin_y_collapse_through_positive_and_negative__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,17(d=b;dir=r;bs=c;pos=r;h=10;mb=-10#0,0,50,10)(d=b;dir=r;bs=c;pos=r;mt=5;mb=-4#0,5,50,0)(d=b;dir=r;bs=c;pos=r;h=10;mt=7#0,7,50,10))",
    ),
    (
      "block_margin_y_collapse_through_with_absolute_child__border_box_ltr", "1|M,M|(d=b;pos=a;w=50#0,0,50,30(d=b;pos=r;h=10;mb=10#0,0,50,10)(d=b;pos=r;mt=10;mb=10#0,20,50,0(pos=a;tx=2#0,0,20,10))(d=b;pos=r;h=10;mt=10#0,20,50,10))",
    ),
    (
      "block_margin_y_collapse_through_with_absolute_child__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,30(d=b;dir=r;pos=r;h=10;mb=10#0,0,50,10)(d=b;dir=r;pos=r;mt=10;mb=10#0,20,50,0(dir=r;pos=a;tx=2#30,0,20,10))(d=b;dir=r;pos=r;h=10;mt=10#0,20,50,10))",
    ),
    (
      "block_margin_y_collapse_through_with_absolute_child__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,30(d=b;bs=c;pos=r;h=10;mb=10#0,0,50,10)(d=b;bs=c;pos=r;mt=10;mb=10#0,20,50,0(bs=c;pos=a;tx=2#0,0,20,10))(d=b;bs=c;pos=r;h=10;mt=10#0,20,50,10))",
    ),
    (
      "block_margin_y_collapse_through_with_absolute_child__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,30(d=b;dir=r;bs=c;pos=r;h=10;mb=10#0,0,50,10)(d=b;dir=r;bs=c;pos=r;mt=10;mb=10#0,20,50,0(dir=r;bs=c;pos=a;tx=2#30,0,20,10))(d=b;dir=r;bs=c;pos=r;h=10;mt=10#0,20,50,10))",
    ),
    (
      "block_margin_y_first_child_collapse_blocked_by_border_top__border_box_ltr",
      "1|M,M|(d=b;pos=a;w=50#0,0,50,20(d=b;pos=r;mt=10#0,10,50,10(d=b;pos=r;mt=10#0,0,50,10(pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_first_child_collapse_blocked_by_border_top__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,20(d=b;dir=r;pos=r;mt=10#0,10,50,10(d=b;dir=r;pos=r;mt=10#0,0,50,10(dir=r;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_first_child_collapse_blocked_by_border_top__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,20(d=b;bs=c;pos=r;mt=10#0,10,50,10(d=b;bs=c;pos=r;mt=10#0,0,50,10(bs=c;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_first_child_collapse_blocked_by_border_top__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,20(d=b;dir=r;bs=c;pos=r;mt=10#0,10,50,10(d=b;dir=r;bs=c;pos=r;mt=10#0,0,50,10(dir=r;bs=c;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_first_child_collapse_blocked_by_overflow_x_hidden__border_box_ltr",
      "1|M,M|(d=b;pos=a;w=50#0,0,50,30(d=b;ox=h;sb=15;pos=r;mt=10#0,10,50,20,0,0(d=b;pos=r;mt=10#0,10,50,10(pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_first_child_collapse_blocked_by_overflow_x_hidden__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,30(d=b;dir=r;ox=h;sb=15;pos=r;mt=10#0,10,50,20,0,0(d=b;dir=r;pos=r;mt=10#0,10,50,10(dir=r;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_first_child_collapse_blocked_by_overflow_x_hidden__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,30(d=b;bs=c;ox=h;sb=15;pos=r;mt=10#0,10,50,20,0,0(d=b;bs=c;pos=r;mt=10#0,10,50,10(bs=c;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_first_child_collapse_blocked_by_overflow_x_hidden__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,30(d=b;dir=r;bs=c;ox=h;sb=15;pos=r;mt=10#0,10,50,20,0,0(d=b;dir=r;bs=c;pos=r;mt=10#0,10,50,10(dir=r;bs=c;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_first_child_collapse_blocked_by_overflow_x_scroll__border_box_ltr",
      "1|M,M|(d=b;pos=a;w=50#0,0,50,45(d=b;ox=s;sb=15;pos=r;mt=10#0,10,50,35,0,0(d=b;pos=r;mt=10#0,10,50,10(pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_first_child_collapse_blocked_by_overflow_x_scroll__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,45(d=b;dir=r;ox=s;sb=15;pos=r;mt=10#0,10,50,35,0,0(d=b;dir=r;pos=r;mt=10#0,10,50,10(dir=r;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_first_child_collapse_blocked_by_overflow_x_scroll__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,45(d=b;bs=c;ox=s;sb=15;pos=r;mt=10#0,10,50,35,0,0(d=b;bs=c;pos=r;mt=10#0,10,50,10(bs=c;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_first_child_collapse_blocked_by_overflow_x_scroll__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,45(d=b;dir=r;bs=c;ox=s;sb=15;pos=r;mt=10#0,10,50,35,0,0(d=b;dir=r;bs=c;pos=r;mt=10#0,10,50,10(dir=r;bs=c;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_first_child_collapse_blocked_by_overflow_y_hidden__border_box_ltr",
      "1|M,M|(d=b;pos=a;w=50#0,0,50,30(d=b;oy=h;sb=15;pos=r;mt=10#0,10,50,20,0,0(d=b;pos=r;mt=10#0,10,50,10(pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_first_child_collapse_blocked_by_overflow_y_hidden__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,30(d=b;dir=r;oy=h;sb=15;pos=r;mt=10#0,10,50,20,0,0(d=b;dir=r;pos=r;mt=10#0,10,50,10(dir=r;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_first_child_collapse_blocked_by_overflow_y_hidden__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,30(d=b;bs=c;oy=h;sb=15;pos=r;mt=10#0,10,50,20,0,0(d=b;bs=c;pos=r;mt=10#0,10,50,10(bs=c;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_first_child_collapse_blocked_by_overflow_y_hidden__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,30(d=b;dir=r;bs=c;oy=h;sb=15;pos=r;mt=10#0,10,50,20,0,0(d=b;dir=r;bs=c;pos=r;mt=10#0,10,50,10(dir=r;bs=c;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_first_child_collapse_blocked_by_overflow_y_scroll__border_box_ltr",
      "1|M,M|(d=b;pos=a;w=50#0,0,50,30(d=b;oy=s;sb=15;pos=r;mt=10#0,10,50,20,0,0(d=b;pos=r;mt=10#0,10,35,10(pos=r;h=10#0,0,35,10))))",
    ),
    (
      "block_margin_y_first_child_collapse_blocked_by_overflow_y_scroll__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,30(d=b;dir=r;oy=s;sb=15;pos=r;mt=10#0,10,50,20,0,0(d=b;dir=r;pos=r;mt=10#15,10,35,10(dir=r;pos=r;h=10#0,0,35,10))))",
    ),
    (
      "block_margin_y_first_child_collapse_blocked_by_overflow_y_scroll__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,30(d=b;bs=c;oy=s;sb=15;pos=r;mt=10#0,10,50,20,0,0(d=b;bs=c;pos=r;mt=10#0,10,35,10(bs=c;pos=r;h=10#0,0,35,10))))",
    ),
    (
      "block_margin_y_first_child_collapse_blocked_by_overflow_y_scroll__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,30(d=b;dir=r;bs=c;oy=s;sb=15;pos=r;mt=10#0,10,50,20,0,0(d=b;dir=r;bs=c;pos=r;mt=10#15,10,35,10(dir=r;bs=c;pos=r;h=10#0,0,35,10))))",
    ),
    (
      "block_margin_y_first_child_collapse_blocked_by_padding_top__border_box_ltr",
      "1|M,M|(d=b;pos=a;w=50#0,0,50,31(d=b;pos=r;mt=10;pt=1#0,10,50,21(d=b;pos=r;mt=10#0,11,50,10(pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_first_child_collapse_blocked_by_padding_top__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,31(d=b;dir=r;pos=r;mt=10;pt=1#0,10,50,21(d=b;dir=r;pos=r;mt=10#0,11,50,10(dir=r;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_first_child_collapse_blocked_by_padding_top__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,31(d=b;bs=c;pos=r;mt=10;pt=1#0,10,50,21(d=b;bs=c;pos=r;mt=10#0,11,50,10(bs=c;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_first_child_collapse_blocked_by_padding_top__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,31(d=b;dir=r;bs=c;pos=r;mt=10;pt=1#0,10,50,21(d=b;dir=r;bs=c;pos=r;mt=10#0,11,50,10(dir=r;bs=c;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_first_child_collapse_negative_equal__border_box_ltr", "1|M,M|(d=b;pos=a;w=50#0,0,50,0(d=b;pos=r;mt=-10#0,-10,50,10(d=b;pos=r;mt=-10#0,0,50,10(pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_first_child_collapse_negative_equal__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,0(d=b;dir=r;pos=r;mt=-10#0,-10,50,10(d=b;dir=r;pos=r;mt=-10#0,0,50,10(dir=r;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_first_child_collapse_negative_equal__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,0(d=b;bs=c;pos=r;mt=-10#0,-10,50,10(d=b;bs=c;pos=r;mt=-10#0,0,50,10(bs=c;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_first_child_collapse_negative_equal__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,0(d=b;dir=r;bs=c;pos=r;mt=-10#0,-10,50,10(d=b;dir=r;bs=c;pos=r;mt=-10#0,0,50,10(dir=r;bs=c;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_first_child_collapse_negative_parent_larger__border_box_ltr",
      "1|M,M|(d=b;pos=a;w=50#0,0,50,0(d=b;pos=r;mt=-10#0,-10,50,10(d=b;pos=r;mt=-5#0,0,50,10(pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_first_child_collapse_negative_parent_larger__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,0(d=b;dir=r;pos=r;mt=-10#0,-10,50,10(d=b;dir=r;pos=r;mt=-5#0,0,50,10(dir=r;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_first_child_collapse_negative_parent_larger__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,0(d=b;bs=c;pos=r;mt=-10#0,-10,50,10(d=b;bs=c;pos=r;mt=-5#0,0,50,10(bs=c;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_first_child_collapse_negative_parent_larger__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,0(d=b;dir=r;bs=c;pos=r;mt=-10#0,-10,50,10(d=b;dir=r;bs=c;pos=r;mt=-5#0,0,50,10(dir=r;bs=c;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_first_child_collapse_negative_parent_smaller__border_box_ltr",
      "1|M,M|(d=b;pos=a;w=50#0,0,50,0(d=b;pos=r;mt=-5#0,-10,50,10(d=b;pos=r;mt=-10#0,0,50,10(pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_first_child_collapse_negative_parent_smaller__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,0(d=b;dir=r;pos=r;mt=-5#0,-10,50,10(d=b;dir=r;pos=r;mt=-10#0,0,50,10(dir=r;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_first_child_collapse_negative_parent_smaller__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,0(d=b;bs=c;pos=r;mt=-5#0,-10,50,10(d=b;bs=c;pos=r;mt=-10#0,0,50,10(bs=c;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_first_child_collapse_negative_parent_smaller__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,0(d=b;dir=r;bs=c;pos=r;mt=-5#0,-10,50,10(d=b;dir=r;bs=c;pos=r;mt=-10#0,0,50,10(dir=r;bs=c;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_first_child_collapse_not_blocked_by_border_bottom__border_box_ltr",
      "1|M,M|(d=b;pos=a;w=50#0,0,50,20(d=b;pos=r;mt=10#0,10,50,10(d=b;pos=r;mt=10#0,0,50,10(pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_first_child_collapse_not_blocked_by_border_bottom__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,20(d=b;dir=r;pos=r;mt=10#0,10,50,10(d=b;dir=r;pos=r;mt=10#0,0,50,10(dir=r;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_first_child_collapse_not_blocked_by_border_bottom__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,20(d=b;bs=c;pos=r;mt=10#0,10,50,10(d=b;bs=c;pos=r;mt=10#0,0,50,10(bs=c;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_first_child_collapse_not_blocked_by_border_bottom__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,20(d=b;dir=r;bs=c;pos=r;mt=10#0,10,50,10(d=b;dir=r;bs=c;pos=r;mt=10#0,0,50,10(dir=r;bs=c;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_first_child_collapse_not_blocked_by_padding_bottom__border_box_ltr",
      "1|M,M|(d=b;pos=a;w=50#0,0,50,21(d=b;pos=r;mt=10;pb=1#0,10,50,11(d=b;pos=r;mt=10#0,0,50,10(pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_first_child_collapse_not_blocked_by_padding_bottom__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,21(d=b;dir=r;pos=r;mt=10;pb=1#0,10,50,11(d=b;dir=r;pos=r;mt=10#0,0,50,10(dir=r;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_first_child_collapse_not_blocked_by_padding_bottom__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,21(d=b;bs=c;pos=r;mt=10;pb=1#0,10,50,11(d=b;bs=c;pos=r;mt=10#0,0,50,10(bs=c;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_first_child_collapse_not_blocked_by_padding_bottom__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,21(d=b;dir=r;bs=c;pos=r;mt=10;pb=1#0,10,50,11(d=b;dir=r;bs=c;pos=r;mt=10#0,0,50,10(dir=r;bs=c;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_first_child_collapse_positive_and_negative__border_box_ltr",
      "1|M,M|(d=b;pos=a;w=50#0,0,50,30(d=b;pos=r;mt=-10#0,0,50,10(d=b;pos=r;mt=10#0,0,50,10(pos=r;h=10#0,0,50,10)))(d=b;pos=r;mt=-10#0,5,50,10(d=b;pos=r;mt=5#0,0,50,10(pos=r;h=10#0,0,50,10)))(d=b;pos=r;mt=-5#0,20,50,10(d=b;pos=r;mt=10#0,0,50,10(pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_first_child_collapse_positive_and_negative__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,30(d=b;dir=r;pos=r;mt=-10#0,0,50,10(d=b;dir=r;pos=r;mt=10#0,0,50,10(dir=r;pos=r;h=10#0,0,50,10)))(d=b;dir=r;pos=r;mt=-10#0,5,50,10(d=b;dir=r;pos=r;mt=5#0,0,50,10(dir=r;pos=r;h=10#0,0,50,10)))(d=b;dir=r;pos=r;mt=-5#0,20,50,10(d=b;dir=r;pos=r;mt=10#0,0,50,10(dir=r;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_first_child_collapse_positive_and_negative__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,30(d=b;bs=c;pos=r;mt=-10#0,0,50,10(d=b;bs=c;pos=r;mt=10#0,0,50,10(bs=c;pos=r;h=10#0,0,50,10)))(d=b;bs=c;pos=r;mt=-10#0,5,50,10(d=b;bs=c;pos=r;mt=5#0,0,50,10(bs=c;pos=r;h=10#0,0,50,10)))(d=b;bs=c;pos=r;mt=-5#0,20,50,10(d=b;bs=c;pos=r;mt=10#0,0,50,10(bs=c;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_first_child_collapse_positive_and_negative__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,30(d=b;dir=r;bs=c;pos=r;mt=-10#0,0,50,10(d=b;dir=r;bs=c;pos=r;mt=10#0,0,50,10(dir=r;bs=c;pos=r;h=10#0,0,50,10)))(d=b;dir=r;bs=c;pos=r;mt=-10#0,5,50,10(d=b;dir=r;bs=c;pos=r;mt=5#0,0,50,10(dir=r;bs=c;pos=r;h=10#0,0,50,10)))(d=b;dir=r;bs=c;pos=r;mt=-5#0,20,50,10(d=b;dir=r;bs=c;pos=r;mt=10#0,0,50,10(dir=r;bs=c;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_first_child_collapse_positive_equal__border_box_ltr", "1|M,M|(d=b;pos=a;w=50#0,0,50,20(d=b;pos=r;mt=10#0,10,50,10(d=b;pos=r;mt=10#0,0,50,10(pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_first_child_collapse_positive_equal__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,20(d=b;dir=r;pos=r;mt=10#0,10,50,10(d=b;dir=r;pos=r;mt=10#0,0,50,10(dir=r;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_first_child_collapse_positive_equal__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,20(d=b;bs=c;pos=r;mt=10#0,10,50,10(d=b;bs=c;pos=r;mt=10#0,0,50,10(bs=c;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_first_child_collapse_positive_equal__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,20(d=b;dir=r;bs=c;pos=r;mt=10#0,10,50,10(d=b;dir=r;bs=c;pos=r;mt=10#0,0,50,10(dir=r;bs=c;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_first_child_collapse_positive_parent_larger__border_box_ltr",
      "1|M,M|(d=b;pos=a;w=50#0,0,50,20(d=b;pos=r;mt=10#0,10,50,10(d=b;pos=r;mt=5#0,0,50,10(pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_first_child_collapse_positive_parent_larger__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,20(d=b;dir=r;pos=r;mt=10#0,10,50,10(d=b;dir=r;pos=r;mt=5#0,0,50,10(dir=r;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_first_child_collapse_positive_parent_larger__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,20(d=b;bs=c;pos=r;mt=10#0,10,50,10(d=b;bs=c;pos=r;mt=5#0,0,50,10(bs=c;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_first_child_collapse_positive_parent_larger__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,20(d=b;dir=r;bs=c;pos=r;mt=10#0,10,50,10(d=b;dir=r;bs=c;pos=r;mt=5#0,0,50,10(dir=r;bs=c;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_first_child_collapse_positive_parent_smaller__border_box_ltr",
      "1|M,M|(d=b;pos=a;w=50#0,0,50,20(d=b;pos=r;mt=5#0,10,50,10(d=b;pos=r;mt=10#0,0,50,10(pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_first_child_collapse_positive_parent_smaller__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,20(d=b;dir=r;pos=r;mt=5#0,10,50,10(d=b;dir=r;pos=r;mt=10#0,0,50,10(dir=r;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_first_child_collapse_positive_parent_smaller__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,20(d=b;bs=c;pos=r;mt=5#0,10,50,10(d=b;bs=c;pos=r;mt=10#0,0,50,10(bs=c;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_first_child_collapse_positive_parent_smaller__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,20(d=b;dir=r;bs=c;pos=r;mt=5#0,10,50,10(d=b;dir=r;bs=c;pos=r;mt=10#0,0,50,10(dir=r;bs=c;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_first_child_collapse_through_with_border_bottom__border_box_ltr",
      "1|M,M|(d=b;pos=a;w=50#0,0,50,20(d=b;pos=r;bb=10#0,10,50,10(d=b;pos=r;mt=10;mb=10#0,0,50,0)))",
    ),
    (
      "block_margin_y_first_child_collapse_through_with_border_bottom__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,20(d=b;dir=r;pos=r;bb=10#0,10,50,10(d=b;dir=r;pos=r;mt=10;mb=10#0,0,50,0)))",
    ),
    (
      "block_margin_y_first_child_collapse_through_with_border_bottom__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,20(d=b;bs=c;pos=r;bb=10#0,10,50,10(d=b;bs=c;pos=r;mt=10;mb=10#0,0,50,0)))",
    ),
    (
      "block_margin_y_first_child_collapse_through_with_border_bottom__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,20(d=b;dir=r;bs=c;pos=r;bb=10#0,10,50,10(d=b;dir=r;bs=c;pos=r;mt=10;mb=10#0,0,50,0)))",
    ),
    (
      "block_margin_y_first_granchild_collapse_positive_and_negative__border_box_ltr",
      "1|M,M|(d=b;pos=a;w=50#0,0,50,30(d=b;pos=r;mt=-10#0,0,50,10(d=b;pos=r;mt=10#0,0,50,10(d=b;pos=r;mt=-10#0,0,50,10(pos=r;h=10#0,0,50,10))))(d=b;pos=r;mt=-10#0,5,50,10(d=b;pos=r;mt=5#0,0,50,10(d=b;pos=r;mt=-2#0,0,50,10(pos=r;h=10#0,0,50,10))))(d=b;pos=r;mt=-10#0,20,50,10(d=b;pos=r;mt=5#0,0,50,10(d=b;pos=r;mt=15#0,0,50,10(pos=r;h=10#0,0,50,10)))))",
    ),
    (
      "block_margin_y_first_granchild_collapse_positive_and_negative__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,30(d=b;dir=r;pos=r;mt=-10#0,0,50,10(d=b;dir=r;pos=r;mt=10#0,0,50,10(d=b;dir=r;pos=r;mt=-10#0,0,50,10(dir=r;pos=r;h=10#0,0,50,10))))(d=b;dir=r;pos=r;mt=-10#0,5,50,10(d=b;dir=r;pos=r;mt=5#0,0,50,10(d=b;dir=r;pos=r;mt=-2#0,0,50,10(dir=r;pos=r;h=10#0,0,50,10))))(d=b;dir=r;pos=r;mt=-10#0,20,50,10(d=b;dir=r;pos=r;mt=5#0,0,50,10(d=b;dir=r;pos=r;mt=15#0,0,50,10(dir=r;pos=r;h=10#0,0,50,10)))))",
    ),
    (
      "block_margin_y_first_granchild_collapse_positive_and_negative__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,30(d=b;bs=c;pos=r;mt=-10#0,0,50,10(d=b;bs=c;pos=r;mt=10#0,0,50,10(d=b;bs=c;pos=r;mt=-10#0,0,50,10(bs=c;pos=r;h=10#0,0,50,10))))(d=b;bs=c;pos=r;mt=-10#0,5,50,10(d=b;bs=c;pos=r;mt=5#0,0,50,10(d=b;bs=c;pos=r;mt=-2#0,0,50,10(bs=c;pos=r;h=10#0,0,50,10))))(d=b;bs=c;pos=r;mt=-10#0,20,50,10(d=b;bs=c;pos=r;mt=5#0,0,50,10(d=b;bs=c;pos=r;mt=15#0,0,50,10(bs=c;pos=r;h=10#0,0,50,10)))))",
    ),
    (
      "block_margin_y_first_granchild_collapse_positive_and_negative__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,30(d=b;dir=r;bs=c;pos=r;mt=-10#0,0,50,10(d=b;dir=r;bs=c;pos=r;mt=10#0,0,50,10(d=b;dir=r;bs=c;pos=r;mt=-10#0,0,50,10(dir=r;bs=c;pos=r;h=10#0,0,50,10))))(d=b;dir=r;bs=c;pos=r;mt=-10#0,5,50,10(d=b;dir=r;bs=c;pos=r;mt=5#0,0,50,10(d=b;dir=r;bs=c;pos=r;mt=-2#0,0,50,10(dir=r;bs=c;pos=r;h=10#0,0,50,10))))(d=b;dir=r;bs=c;pos=r;mt=-10#0,20,50,10(d=b;dir=r;bs=c;pos=r;mt=5#0,0,50,10(d=b;dir=r;bs=c;pos=r;mt=15#0,0,50,10(dir=r;bs=c;pos=r;h=10#0,0,50,10)))))",
    ),
    (
      "block_margin_y_first_granchild_collapse_positive_equal__border_box_ltr", "1|M,M|(d=b;pos=a;w=50#0,0,50,20(d=b;pos=r;mt=10#0,10,50,10(d=b;pos=r;mt=10#0,0,50,10(d=b;pos=r;mt=10#0,0,50,10(pos=r;h=10#0,0,50,10)))))",
    ),
    (
      "block_margin_y_first_granchild_collapse_positive_equal__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,20(d=b;dir=r;pos=r;mt=10#0,10,50,10(d=b;dir=r;pos=r;mt=10#0,0,50,10(d=b;dir=r;pos=r;mt=10#0,0,50,10(dir=r;pos=r;h=10#0,0,50,10)))))",
    ),
    (
      "block_margin_y_first_granchild_collapse_positive_equal__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,20(d=b;bs=c;pos=r;mt=10#0,10,50,10(d=b;bs=c;pos=r;mt=10#0,0,50,10(d=b;bs=c;pos=r;mt=10#0,0,50,10(bs=c;pos=r;h=10#0,0,50,10)))))",
    ),
    (
      "block_margin_y_first_granchild_collapse_positive_equal__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,20(d=b;dir=r;bs=c;pos=r;mt=10#0,10,50,10(d=b;dir=r;bs=c;pos=r;mt=10#0,0,50,10(d=b;dir=r;bs=c;pos=r;mt=10#0,0,50,10(dir=r;bs=c;pos=r;h=10#0,0,50,10)))))",
    ),
    (
      "block_margin_y_last_child_collapse_blocked_by_border_bottom__border_box_ltr",
      "1|M,M|(d=b;pos=a;w=50#0,0,50,20(d=b;pos=r;mb=10#0,0,50,10(d=b;pos=r;mb=10#0,0,50,10(pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_last_child_collapse_blocked_by_border_bottom__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,20(d=b;dir=r;pos=r;mb=10#0,0,50,10(d=b;dir=r;pos=r;mb=10#0,0,50,10(dir=r;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_last_child_collapse_blocked_by_border_bottom__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,20(d=b;bs=c;pos=r;mb=10#0,0,50,10(d=b;bs=c;pos=r;mb=10#0,0,50,10(bs=c;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_last_child_collapse_blocked_by_border_bottom__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,20(d=b;dir=r;bs=c;pos=r;mb=10#0,0,50,10(d=b;dir=r;bs=c;pos=r;mb=10#0,0,50,10(dir=r;bs=c;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_last_child_collapse_blocked_by_min_height__border_box_ltr",
      "1|M,M|(d=b;pos=a;w=50#0,0,50,60(d=b;pos=r;mh=40;mb=10#0,0,50,40(d=b;pos=r;h=10;mb=20#0,0,50,10))(d=b;pos=r;h=10#0,50,50,10))",
    ),
    (
      "block_margin_y_last_child_collapse_blocked_by_min_height__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,60(d=b;dir=r;pos=r;mh=40;mb=10#0,0,50,40(d=b;dir=r;pos=r;h=10;mb=20#0,0,50,10))(d=b;dir=r;pos=r;h=10#0,50,50,10))",
    ),
    (
      "block_margin_y_last_child_collapse_blocked_by_min_height__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,60(d=b;bs=c;pos=r;mh=40;mb=10#0,0,50,40(d=b;bs=c;pos=r;h=10;mb=20#0,0,50,10))(d=b;bs=c;pos=r;h=10#0,50,50,10))",
    ),
    (
      "block_margin_y_last_child_collapse_blocked_by_min_height__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,60(d=b;dir=r;bs=c;pos=r;mh=40;mb=10#0,0,50,40(d=b;dir=r;bs=c;pos=r;h=10;mb=20#0,0,50,10))(d=b;dir=r;bs=c;pos=r;h=10#0,50,50,10))",
    ),
    (
      "block_margin_y_last_child_collapse_blocked_by_overflow_x_hidden__border_box_ltr",
      "1|M,M|(d=b;pos=a;w=50#0,0,50,30(d=b;ox=h;sb=15;pos=r;mb=10#0,0,50,20,0,0(d=b;pos=r;mb=10#0,0,50,10(pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_last_child_collapse_blocked_by_overflow_x_hidden__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,30(d=b;dir=r;ox=h;sb=15;pos=r;mb=10#0,0,50,20,0,0(d=b;dir=r;pos=r;mb=10#0,0,50,10(dir=r;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_last_child_collapse_blocked_by_overflow_x_hidden__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,30(d=b;bs=c;ox=h;sb=15;pos=r;mb=10#0,0,50,20,0,0(d=b;bs=c;pos=r;mb=10#0,0,50,10(bs=c;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_last_child_collapse_blocked_by_overflow_x_hidden__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,30(d=b;dir=r;bs=c;ox=h;sb=15;pos=r;mb=10#0,0,50,20,0,0(d=b;dir=r;bs=c;pos=r;mb=10#0,0,50,10(dir=r;bs=c;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_last_child_collapse_blocked_by_overflow_x_scroll__border_box_ltr",
      "1|M,M|(d=b;pos=a;w=50#0,0,50,45(d=b;ox=s;sb=15;pos=r;mb=10#0,0,50,35,0,0(d=b;pos=r;mb=10#0,0,50,10(pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_last_child_collapse_blocked_by_overflow_x_scroll__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,45(d=b;dir=r;ox=s;sb=15;pos=r;mb=10#0,0,50,35,0,0(d=b;dir=r;pos=r;mb=10#0,0,50,10(dir=r;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_last_child_collapse_blocked_by_overflow_x_scroll__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,45(d=b;bs=c;ox=s;sb=15;pos=r;mb=10#0,0,50,35,0,0(d=b;bs=c;pos=r;mb=10#0,0,50,10(bs=c;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_last_child_collapse_blocked_by_overflow_x_scroll__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,45(d=b;dir=r;bs=c;ox=s;sb=15;pos=r;mb=10#0,0,50,35,0,0(d=b;dir=r;bs=c;pos=r;mb=10#0,0,50,10(dir=r;bs=c;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_last_child_collapse_blocked_by_overflow_y_hidden__border_box_ltr",
      "1|M,M|(d=b;pos=a;w=50#0,0,50,30(d=b;oy=h;sb=15;pos=r;mb=10#0,0,50,20,0,0(d=b;pos=r;mb=10#0,0,50,10(pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_last_child_collapse_blocked_by_overflow_y_hidden__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,30(d=b;dir=r;oy=h;sb=15;pos=r;mb=10#0,0,50,20,0,0(d=b;dir=r;pos=r;mb=10#0,0,50,10(dir=r;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_last_child_collapse_blocked_by_overflow_y_hidden__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,30(d=b;bs=c;oy=h;sb=15;pos=r;mb=10#0,0,50,20,0,0(d=b;bs=c;pos=r;mb=10#0,0,50,10(bs=c;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_last_child_collapse_blocked_by_overflow_y_hidden__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,30(d=b;dir=r;bs=c;oy=h;sb=15;pos=r;mb=10#0,0,50,20,0,0(d=b;dir=r;bs=c;pos=r;mb=10#0,0,50,10(dir=r;bs=c;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_last_child_collapse_blocked_by_overflow_y_scroll__border_box_ltr",
      "1|M,M|(d=b;pos=a;w=50#0,0,50,30(d=b;oy=s;sb=15;pos=r;mb=10#0,0,50,20,0,0(d=b;pos=r;mb=10#0,0,35,10(pos=r;h=10#0,0,35,10))))",
    ),
    (
      "block_margin_y_last_child_collapse_blocked_by_overflow_y_scroll__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,30(d=b;dir=r;oy=s;sb=15;pos=r;mb=10#0,0,50,20,0,0(d=b;dir=r;pos=r;mb=10#15,0,35,10(dir=r;pos=r;h=10#0,0,35,10))))",
    ),
    (
      "block_margin_y_last_child_collapse_blocked_by_overflow_y_scroll__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,30(d=b;bs=c;oy=s;sb=15;pos=r;mb=10#0,0,50,20,0,0(d=b;bs=c;pos=r;mb=10#0,0,35,10(bs=c;pos=r;h=10#0,0,35,10))))",
    ),
    (
      "block_margin_y_last_child_collapse_blocked_by_overflow_y_scroll__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,30(d=b;dir=r;bs=c;oy=s;sb=15;pos=r;mb=10#0,0,50,20,0,0(d=b;dir=r;bs=c;pos=r;mb=10#15,0,35,10(dir=r;bs=c;pos=r;h=10#0,0,35,10))))",
    ),
    (
      "block_margin_y_last_child_collapse_blocked_by_padding_bottom__border_box_ltr",
      "1|M,M|(d=b;pos=a;w=50#0,0,50,31(d=b;pos=r;mb=10;pb=1#0,0,50,21(d=b;pos=r;mb=10#0,0,50,10(pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_last_child_collapse_blocked_by_padding_bottom__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,31(d=b;dir=r;pos=r;mb=10;pb=1#0,0,50,21(d=b;dir=r;pos=r;mb=10#0,0,50,10(dir=r;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_last_child_collapse_blocked_by_padding_bottom__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,31(d=b;bs=c;pos=r;mb=10;pb=1#0,0,50,21(d=b;bs=c;pos=r;mb=10#0,0,50,10(bs=c;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_last_child_collapse_blocked_by_padding_bottom__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,31(d=b;dir=r;bs=c;pos=r;mb=10;pb=1#0,0,50,21(d=b;dir=r;bs=c;pos=r;mb=10#0,0,50,10(dir=r;bs=c;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_last_child_collapse_negative_equal__border_box_ltr", "1|M,M|(d=b;pos=a;w=50#0,0,50,0(d=b;pos=r;mb=-10#0,0,50,10(d=b;pos=r;mb=-10#0,0,50,10(pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_last_child_collapse_negative_equal__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,0(d=b;dir=r;pos=r;mb=-10#0,0,50,10(d=b;dir=r;pos=r;mb=-10#0,0,50,10(dir=r;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_last_child_collapse_negative_equal__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,0(d=b;bs=c;pos=r;mb=-10#0,0,50,10(d=b;bs=c;pos=r;mb=-10#0,0,50,10(bs=c;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_last_child_collapse_negative_equal__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,0(d=b;dir=r;bs=c;pos=r;mb=-10#0,0,50,10(d=b;dir=r;bs=c;pos=r;mb=-10#0,0,50,10(dir=r;bs=c;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_last_child_collapse_negative_parent_larger__border_box_ltr",
      "1|M,M|(d=b;pos=a;w=50#0,0,50,0(d=b;pos=r;mb=-10#0,0,50,10(d=b;pos=r;mb=-5#0,0,50,10(pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_last_child_collapse_negative_parent_larger__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,0(d=b;dir=r;pos=r;mb=-10#0,0,50,10(d=b;dir=r;pos=r;mb=-5#0,0,50,10(dir=r;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_last_child_collapse_negative_parent_larger__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,0(d=b;bs=c;pos=r;mb=-10#0,0,50,10(d=b;bs=c;pos=r;mb=-5#0,0,50,10(bs=c;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_last_child_collapse_negative_parent_larger__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,0(d=b;dir=r;bs=c;pos=r;mb=-10#0,0,50,10(d=b;dir=r;bs=c;pos=r;mb=-5#0,0,50,10(dir=r;bs=c;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_last_child_collapse_negative_parent_smaller__border_box_ltr",
      "1|M,M|(d=b;pos=a;w=50#0,0,50,0(d=b;pos=r;mb=-5#0,0,50,10(d=b;pos=r;mb=-10#0,0,50,10(pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_last_child_collapse_negative_parent_smaller__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,0(d=b;dir=r;pos=r;mb=-5#0,0,50,10(d=b;dir=r;pos=r;mb=-10#0,0,50,10(dir=r;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_last_child_collapse_negative_parent_smaller__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,0(d=b;bs=c;pos=r;mb=-5#0,0,50,10(d=b;bs=c;pos=r;mb=-10#0,0,50,10(bs=c;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_last_child_collapse_negative_parent_smaller__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,0(d=b;dir=r;bs=c;pos=r;mb=-5#0,0,50,10(d=b;dir=r;bs=c;pos=r;mb=-10#0,0,50,10(dir=r;bs=c;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_last_child_collapse_not_blocked_by_border_top__border_box_ltr",
      "1|M,M|(d=b;pos=a;w=50#0,0,50,20(d=b;pos=r;mb=10#0,0,50,10(d=b;pos=r;mb=10#0,0,50,10(pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_last_child_collapse_not_blocked_by_border_top__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,20(d=b;dir=r;pos=r;mb=10#0,0,50,10(d=b;dir=r;pos=r;mb=10#0,0,50,10(dir=r;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_last_child_collapse_not_blocked_by_border_top__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,20(d=b;bs=c;pos=r;mb=10#0,0,50,10(d=b;bs=c;pos=r;mb=10#0,0,50,10(bs=c;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_last_child_collapse_not_blocked_by_border_top__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,20(d=b;dir=r;bs=c;pos=r;mb=10#0,0,50,10(d=b;dir=r;bs=c;pos=r;mb=10#0,0,50,10(dir=r;bs=c;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_last_child_collapse_not_blocked_by_padding_top__border_box_ltr",
      "1|M,M|(d=b;pos=a;w=50#0,0,50,21(d=b;pos=r;mb=10;pt=1#0,0,50,11(d=b;pos=r;mb=10#0,1,50,10(pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_last_child_collapse_not_blocked_by_padding_top__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,21(d=b;dir=r;pos=r;mb=10;pt=1#0,0,50,11(d=b;dir=r;pos=r;mb=10#0,1,50,10(dir=r;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_last_child_collapse_not_blocked_by_padding_top__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,21(d=b;bs=c;pos=r;mb=10;pt=1#0,0,50,11(d=b;bs=c;pos=r;mb=10#0,1,50,10(bs=c;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_last_child_collapse_not_blocked_by_padding_top__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,21(d=b;dir=r;bs=c;pos=r;mb=10;pt=1#0,0,50,11(d=b;dir=r;bs=c;pos=r;mb=10#0,1,50,10(dir=r;bs=c;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_last_child_collapse_not_blocked_by_smaller_min_height__border_box_ltr",
      "1|M,M|(d=b;pos=a;w=50#0,0,50,60(d=b;pos=r;mh=10;mb=10#0,0,50,20(d=b;pos=r;h=20;mb=30#0,0,50,20))(d=b;pos=r;h=10#0,50,50,10))",
    ),
    (
      "block_margin_y_last_child_collapse_not_blocked_by_smaller_min_height__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,60(d=b;dir=r;pos=r;mh=10;mb=10#0,0,50,20(d=b;dir=r;pos=r;h=20;mb=30#0,0,50,20))(d=b;dir=r;pos=r;h=10#0,50,50,10))",
    ),
    (
      "block_margin_y_last_child_collapse_not_blocked_by_smaller_min_height__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,60(d=b;bs=c;pos=r;mh=10;mb=10#0,0,50,20(d=b;bs=c;pos=r;h=20;mb=30#0,0,50,20))(d=b;bs=c;pos=r;h=10#0,50,50,10))",
    ),
    (
      "block_margin_y_last_child_collapse_not_blocked_by_smaller_min_height__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,60(d=b;dir=r;bs=c;pos=r;mh=10;mb=10#0,0,50,20(d=b;dir=r;bs=c;pos=r;h=20;mb=30#0,0,50,20))(d=b;dir=r;bs=c;pos=r;h=10#0,50,50,10))",
    ),
    (
      "block_margin_y_last_child_collapse_positive_and_negative__border_box_ltr",
      "1|M,M|(d=b;pos=a;w=50#0,0,50,30(d=b;pos=r;mb=-10#0,0,50,10(d=b;pos=r;mb=10#0,0,50,10(pos=r;h=10#0,0,50,10)))(d=b;pos=r;mb=-10#0,10,50,10(d=b;pos=r;mb=5#0,0,50,10(pos=r;h=10#0,0,50,10)))(d=b;pos=r;mb=-5#0,15,50,10(d=b;pos=r;mb=10#0,0,50,10(pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_last_child_collapse_positive_and_negative__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,30(d=b;dir=r;pos=r;mb=-10#0,0,50,10(d=b;dir=r;pos=r;mb=10#0,0,50,10(dir=r;pos=r;h=10#0,0,50,10)))(d=b;dir=r;pos=r;mb=-10#0,10,50,10(d=b;dir=r;pos=r;mb=5#0,0,50,10(dir=r;pos=r;h=10#0,0,50,10)))(d=b;dir=r;pos=r;mb=-5#0,15,50,10(d=b;dir=r;pos=r;mb=10#0,0,50,10(dir=r;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_last_child_collapse_positive_and_negative__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,30(d=b;bs=c;pos=r;mb=-10#0,0,50,10(d=b;bs=c;pos=r;mb=10#0,0,50,10(bs=c;pos=r;h=10#0,0,50,10)))(d=b;bs=c;pos=r;mb=-10#0,10,50,10(d=b;bs=c;pos=r;mb=5#0,0,50,10(bs=c;pos=r;h=10#0,0,50,10)))(d=b;bs=c;pos=r;mb=-5#0,15,50,10(d=b;bs=c;pos=r;mb=10#0,0,50,10(bs=c;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_last_child_collapse_positive_and_negative__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,30(d=b;dir=r;bs=c;pos=r;mb=-10#0,0,50,10(d=b;dir=r;bs=c;pos=r;mb=10#0,0,50,10(dir=r;bs=c;pos=r;h=10#0,0,50,10)))(d=b;dir=r;bs=c;pos=r;mb=-10#0,10,50,10(d=b;dir=r;bs=c;pos=r;mb=5#0,0,50,10(dir=r;bs=c;pos=r;h=10#0,0,50,10)))(d=b;dir=r;bs=c;pos=r;mb=-5#0,15,50,10(d=b;dir=r;bs=c;pos=r;mb=10#0,0,50,10(dir=r;bs=c;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_last_child_collapse_positive_equal__border_box_ltr", "1|M,M|(d=b;pos=a;w=50#0,0,50,20(d=b;pos=r;mb=10#0,0,50,10(d=b;pos=r;mb=10#0,0,50,10(pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_last_child_collapse_positive_equal__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,20(d=b;dir=r;pos=r;mb=10#0,0,50,10(d=b;dir=r;pos=r;mb=10#0,0,50,10(dir=r;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_last_child_collapse_positive_equal__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,20(d=b;bs=c;pos=r;mb=10#0,0,50,10(d=b;bs=c;pos=r;mb=10#0,0,50,10(bs=c;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_last_child_collapse_positive_equal__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,20(d=b;dir=r;bs=c;pos=r;mb=10#0,0,50,10(d=b;dir=r;bs=c;pos=r;mb=10#0,0,50,10(dir=r;bs=c;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_last_child_collapse_positive_parent_larger__border_box_ltr",
      "1|M,M|(d=b;pos=a;w=50#0,0,50,20(d=b;pos=r;mb=10#0,0,50,10(d=b;pos=r;mb=5#0,0,50,10(pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_last_child_collapse_positive_parent_larger__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,20(d=b;dir=r;pos=r;mb=10#0,0,50,10(d=b;dir=r;pos=r;mb=5#0,0,50,10(dir=r;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_last_child_collapse_positive_parent_larger__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,20(d=b;bs=c;pos=r;mb=10#0,0,50,10(d=b;bs=c;pos=r;mb=5#0,0,50,10(bs=c;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_last_child_collapse_positive_parent_larger__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,20(d=b;dir=r;bs=c;pos=r;mb=10#0,0,50,10(d=b;dir=r;bs=c;pos=r;mb=5#0,0,50,10(dir=r;bs=c;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_last_child_collapse_positive_parent_smaller__border_box_ltr",
      "1|M,M|(d=b;pos=a;w=50#0,0,50,20(d=b;pos=r;mb=5#0,0,50,10(d=b;pos=r;mb=10#0,0,50,10(pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_last_child_collapse_positive_parent_smaller__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,20(d=b;dir=r;pos=r;mb=5#0,0,50,10(d=b;dir=r;pos=r;mb=10#0,0,50,10(dir=r;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_last_child_collapse_positive_parent_smaller__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,20(d=b;bs=c;pos=r;mb=5#0,0,50,10(d=b;bs=c;pos=r;mb=10#0,0,50,10(bs=c;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_last_child_collapse_positive_parent_smaller__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,20(d=b;dir=r;bs=c;pos=r;mb=5#0,0,50,10(d=b;dir=r;bs=c;pos=r;mb=10#0,0,50,10(dir=r;bs=c;pos=r;h=10#0,0,50,10))))",
    ),
    (
      "block_margin_y_last_granchild_collapse_positive_equal__border_box_ltr", "1|M,M|(d=b;pos=a;w=50#0,0,50,20(d=b;pos=r;mb=10#0,0,50,10(d=b;pos=r;mb=10#0,0,50,10(d=b;pos=r;mb=10#0,0,50,10(pos=r;h=10#0,0,50,10)))))",
    ),
    (
      "block_margin_y_last_granchild_collapse_positive_equal__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,20(d=b;dir=r;pos=r;mb=10#0,0,50,10(d=b;dir=r;pos=r;mb=10#0,0,50,10(d=b;dir=r;pos=r;mb=10#0,0,50,10(dir=r;pos=r;h=10#0,0,50,10)))))",
    ),
    (
      "block_margin_y_last_granchild_collapse_positive_equal__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,20(d=b;bs=c;pos=r;mb=10#0,0,50,10(d=b;bs=c;pos=r;mb=10#0,0,50,10(d=b;bs=c;pos=r;mb=10#0,0,50,10(bs=c;pos=r;h=10#0,0,50,10)))))",
    ),
    (
      "block_margin_y_last_granchild_collapse_positive_equal__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,20(d=b;dir=r;bs=c;pos=r;mb=10#0,0,50,10(d=b;dir=r;bs=c;pos=r;mb=10#0,0,50,10(d=b;dir=r;bs=c;pos=r;mb=10#0,0,50,10(dir=r;bs=c;pos=r;h=10#0,0,50,10)))))",
    ),
    (
      "block_margin_y_sibling_collapse_negative__border_box_ltr", "1|M,M|(d=b;pos=a;w=50#0,0,50,0(pos=r;h=10;mt=-10;mb=-10#0,-10,50,10)(pos=r;h=10;mt=-10;mb=-10#0,-10,50,10)(pos=r;h=10;mt=-5;mb=-5#0,-10,50,10)(pos=r;h=10;mt=-10;mb=-10#0,-10,50,10))",
    ),
    (
      "block_margin_y_sibling_collapse_negative__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,0(dir=r;pos=r;h=10;mt=-10;mb=-10#0,-10,50,10)(dir=r;pos=r;h=10;mt=-10;mb=-10#0,-10,50,10)(dir=r;pos=r;h=10;mt=-5;mb=-5#0,-10,50,10)(dir=r;pos=r;h=10;mt=-10;mb=-10#0,-10,50,10))",
    ),
    (
      "block_margin_y_sibling_collapse_negative__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,0(bs=c;pos=r;h=10;mt=-10;mb=-10#0,-10,50,10)(bs=c;pos=r;h=10;mt=-10;mb=-10#0,-10,50,10)(bs=c;pos=r;h=10;mt=-5;mb=-5#0,-10,50,10)(bs=c;pos=r;h=10;mt=-10;mb=-10#0,-10,50,10))",
    ),
    (
      "block_margin_y_sibling_collapse_negative__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,0(dir=r;bs=c;pos=r;h=10;mt=-10;mb=-10#0,-10,50,10)(dir=r;bs=c;pos=r;h=10;mt=-10;mb=-10#0,-10,50,10)(dir=r;bs=c;pos=r;h=10;mt=-5;mb=-5#0,-10,50,10)(dir=r;bs=c;pos=r;h=10;mt=-10;mb=-10#0,-10,50,10))",
    ),
    (
      "block_margin_y_sibling_collapse_negative_percentage__border_box_ltr", "1|M,M|(d=b;pos=a;w=50#0,0,50,15(pos=r;h=10;mt=-10%;mb=-10%#0,-5,50,10)(pos=r;h=10;mt=-10%;mb=-10%#0,0,50,10)(pos=r;h=10;mt=-5%;mb=-5%#0,5,50,10)(pos=r;h=10;mt=-10%;mb=-10%#0,10,50,10))",
    ),
    (
      "block_margin_y_sibling_collapse_negative_percentage__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,15(dir=r;pos=r;h=10;mt=-10%;mb=-10%#0,-5,50,10)(dir=r;pos=r;h=10;mt=-10%;mb=-10%#0,0,50,10)(dir=r;pos=r;h=10;mt=-5%;mb=-5%#0,5,50,10)(dir=r;pos=r;h=10;mt=-10%;mb=-10%#0,10,50,10))",
    ),
    (
      "block_margin_y_sibling_collapse_negative_percentage__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,15(bs=c;pos=r;h=10;mt=-10%;mb=-10%#0,-5,50,10)(bs=c;pos=r;h=10;mt=-10%;mb=-10%#0,0,50,10)(bs=c;pos=r;h=10;mt=-5%;mb=-5%#0,5,50,10)(bs=c;pos=r;h=10;mt=-10%;mb=-10%#0,10,50,10))",
    ),
    (
      "block_margin_y_sibling_collapse_negative_percentage__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,15(dir=r;bs=c;pos=r;h=10;mt=-10%;mb=-10%#0,-5,50,10)(dir=r;bs=c;pos=r;h=10;mt=-10%;mb=-10%#0,0,50,10)(dir=r;bs=c;pos=r;h=10;mt=-5%;mb=-5%#0,5,50,10)(dir=r;bs=c;pos=r;h=10;mt=-10%;mb=-10%#0,10,50,10))",
    ),
    (
      "block_margin_y_sibling_collapse_positive__border_box_ltr", "1|M,M|(d=b;pos=a;w=50#0,0,50,90(pos=r;h=10;mt=10;mb=10#0,10,50,10)(pos=r;h=10;mt=10;mb=10#0,30,50,10)(pos=r;h=10;mt=5;mb=5#0,50,50,10)(pos=r;h=10;mt=10;mb=10#0,70,50,10))",
    ),
    (
      "block_margin_y_sibling_collapse_positive__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,90(dir=r;pos=r;h=10;mt=10;mb=10#0,10,50,10)(dir=r;pos=r;h=10;mt=10;mb=10#0,30,50,10)(dir=r;pos=r;h=10;mt=5;mb=5#0,50,50,10)(dir=r;pos=r;h=10;mt=10;mb=10#0,70,50,10))",
    ),
    (
      "block_margin_y_sibling_collapse_positive__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,90(bs=c;pos=r;h=10;mt=10;mb=10#0,10,50,10)(bs=c;pos=r;h=10;mt=10;mb=10#0,30,50,10)(bs=c;pos=r;h=10;mt=5;mb=5#0,50,50,10)(bs=c;pos=r;h=10;mt=10;mb=10#0,70,50,10))",
    ),
    (
      "block_margin_y_sibling_collapse_positive__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,90(dir=r;bs=c;pos=r;h=10;mt=10;mb=10#0,10,50,10)(dir=r;bs=c;pos=r;h=10;mt=10;mb=10#0,30,50,10)(dir=r;bs=c;pos=r;h=10;mt=5;mb=5#0,50,50,10)(dir=r;bs=c;pos=r;h=10;mt=10;mb=10#0,70,50,10))",
    ),
    (
      "block_margin_y_sibling_collapse_positive_and_negative__border_box_ltr", "1|M,M|(d=b;pos=a;w=50#0,0,50,90(pos=r;h=10;mt=10;mb=10#0,10,50,10)(pos=r;h=10;mt=-10;mb=10#0,20,50,10)(pos=r;h=10;mt=-5;mb=5#0,35,50,10)(pos=r;h=10;mt=-10;mb=-10#0,40,50,10)(pos=r;h=10;mt=10;mb=-10#0,50,50,10)(pos=r;h=10;mt=5;mb=-5#0,55,50,10)(pos=r;h=10;mt=10;mb=10#0,70,50,10))",
    ),
    (
      "block_margin_y_sibling_collapse_positive_and_negative__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,90(dir=r;pos=r;h=10;mt=10;mb=10#0,10,50,10)(dir=r;pos=r;h=10;mt=-10;mb=10#0,20,50,10)(dir=r;pos=r;h=10;mt=-5;mb=5#0,35,50,10)(dir=r;pos=r;h=10;mt=-10;mb=-10#0,40,50,10)(dir=r;pos=r;h=10;mt=10;mb=-10#0,50,50,10)(dir=r;pos=r;h=10;mt=5;mb=-5#0,55,50,10)(dir=r;pos=r;h=10;mt=10;mb=10#0,70,50,10))",
    ),
    (
      "block_margin_y_sibling_collapse_positive_and_negative__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,90(bs=c;pos=r;h=10;mt=10;mb=10#0,10,50,10)(bs=c;pos=r;h=10;mt=-10;mb=10#0,20,50,10)(bs=c;pos=r;h=10;mt=-5;mb=5#0,35,50,10)(bs=c;pos=r;h=10;mt=-10;mb=-10#0,40,50,10)(bs=c;pos=r;h=10;mt=10;mb=-10#0,50,50,10)(bs=c;pos=r;h=10;mt=5;mb=-5#0,55,50,10)(bs=c;pos=r;h=10;mt=10;mb=10#0,70,50,10))",
    ),
    (
      "block_margin_y_sibling_collapse_positive_and_negative__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,90(dir=r;bs=c;pos=r;h=10;mt=10;mb=10#0,10,50,10)(dir=r;bs=c;pos=r;h=10;mt=-10;mb=10#0,20,50,10)(dir=r;bs=c;pos=r;h=10;mt=-5;mb=5#0,35,50,10)(dir=r;bs=c;pos=r;h=10;mt=-10;mb=-10#0,40,50,10)(dir=r;bs=c;pos=r;h=10;mt=10;mb=-10#0,50,50,10)(dir=r;bs=c;pos=r;h=10;mt=5;mb=-5#0,55,50,10)(dir=r;bs=c;pos=r;h=10;mt=10;mb=10#0,70,50,10))",
    ),
    (
      "block_margin_y_sibling_collapse_positive_and_negative_percentage__border_box_ltr",
      "1|M,M|(d=b;pos=a;w=50#0,0,50,80(pos=r;h=10;mt=10%;mb=10%#0,5,50,10)(pos=r;h=10;mt=-10%;mb=10%#0,15,50,10)(pos=r;h=10;mt=-5%;mb=5%#0,28,50,10)(pos=r;h=10;mt=-10%;mb=-10%#0,35,50,10)(pos=r;h=10;mt=10%;mb=-10%#0,45,50,10)(pos=r;h=10;mt=5%;mb=-5%#0,53,50,10)(pos=r;h=10;mt=10%;mb=10%#0,65,50,10))",
    ),
    (
      "block_margin_y_sibling_collapse_positive_and_negative_percentage__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,80(dir=r;pos=r;h=10;mt=10%;mb=10%#0,5,50,10)(dir=r;pos=r;h=10;mt=-10%;mb=10%#0,15,50,10)(dir=r;pos=r;h=10;mt=-5%;mb=5%#0,28,50,10)(dir=r;pos=r;h=10;mt=-10%;mb=-10%#0,35,50,10)(dir=r;pos=r;h=10;mt=10%;mb=-10%#0,45,50,10)(dir=r;pos=r;h=10;mt=5%;mb=-5%#0,53,50,10)(dir=r;pos=r;h=10;mt=10%;mb=10%#0,65,50,10))",
    ),
    (
      "block_margin_y_sibling_collapse_positive_and_negative_percentage__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,80(bs=c;pos=r;h=10;mt=10%;mb=10%#0,5,50,10)(bs=c;pos=r;h=10;mt=-10%;mb=10%#0,15,50,10)(bs=c;pos=r;h=10;mt=-5%;mb=5%#0,28,50,10)(bs=c;pos=r;h=10;mt=-10%;mb=-10%#0,35,50,10)(bs=c;pos=r;h=10;mt=10%;mb=-10%#0,45,50,10)(bs=c;pos=r;h=10;mt=5%;mb=-5%#0,53,50,10)(bs=c;pos=r;h=10;mt=10%;mb=10%#0,65,50,10))",
    ),
    (
      "block_margin_y_sibling_collapse_positive_and_negative_percentage__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,80(dir=r;bs=c;pos=r;h=10;mt=10%;mb=10%#0,5,50,10)(dir=r;bs=c;pos=r;h=10;mt=-10%;mb=10%#0,15,50,10)(dir=r;bs=c;pos=r;h=10;mt=-5%;mb=5%#0,28,50,10)(dir=r;bs=c;pos=r;h=10;mt=-10%;mb=-10%#0,35,50,10)(dir=r;bs=c;pos=r;h=10;mt=10%;mb=-10%#0,45,50,10)(dir=r;bs=c;pos=r;h=10;mt=5%;mb=-5%#0,53,50,10)(dir=r;bs=c;pos=r;h=10;mt=10%;mb=10%#0,65,50,10))",
    ),
    (
      "block_margin_y_sibling_collapse_positive_percentage__border_box_ltr", "1|M,M|(d=b;pos=a;w=50#0,0,50,65(pos=r;h=10;mt=10%;mb=10%#0,5,50,10)(pos=r;h=10;mt=10%;mb=10%#0,20,50,10)(pos=r;h=10;mt=5%;mb=5%#0,35,50,10)(pos=r;h=10;mt=10%;mb=10%#0,50,50,10))",
    ),
    (
      "block_margin_y_sibling_collapse_positive_percentage__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,65(dir=r;pos=r;h=10;mt=10%;mb=10%#0,5,50,10)(dir=r;pos=r;h=10;mt=10%;mb=10%#0,20,50,10)(dir=r;pos=r;h=10;mt=5%;mb=5%#0,35,50,10)(dir=r;pos=r;h=10;mt=10%;mb=10%#0,50,50,10))",
    ),
    (
      "block_margin_y_sibling_collapse_positive_percentage__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,65(bs=c;pos=r;h=10;mt=10%;mb=10%#0,5,50,10)(bs=c;pos=r;h=10;mt=10%;mb=10%#0,20,50,10)(bs=c;pos=r;h=10;mt=5%;mb=5%#0,35,50,10)(bs=c;pos=r;h=10;mt=10%;mb=10%#0,50,50,10))",
    ),
    (
      "block_margin_y_sibling_collapse_positive_percentage__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,65(dir=r;bs=c;pos=r;h=10;mt=10%;mb=10%#0,5,50,10)(dir=r;bs=c;pos=r;h=10;mt=10%;mb=10%#0,20,50,10)(dir=r;bs=c;pos=r;h=10;mt=5%;mb=5%#0,35,50,10)(dir=r;bs=c;pos=r;h=10;mt=10%;mb=10%#0,50,50,10))",
    ),
    (
      "block_margin_y_simple_negative__border_box_ltr", "1|M,M|(d=b;pos=a;w=50#0,0,50,0(pos=r;h=10;mt=-10;mb=-10#0,-10,50,10)(pos=r;h=10#0,-10,50,10))",
    ),
    (
      "block_margin_y_simple_negative__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,0(dir=r;pos=r;h=10;mt=-10;mb=-10#0,-10,50,10)(dir=r;pos=r;h=10#0,-10,50,10))",
    ),
    (
      "block_margin_y_simple_negative__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,0(bs=c;pos=r;h=10;mt=-10;mb=-10#0,-10,50,10)(bs=c;pos=r;h=10#0,-10,50,10))",
    ),
    (
      "block_margin_y_simple_negative__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,0(dir=r;bs=c;pos=r;h=10;mt=-10;mb=-10#0,-10,50,10)(dir=r;bs=c;pos=r;h=10#0,-10,50,10))",
    ),
    (
      "block_margin_y_simple_negative_percentage_other__border_box_ltr", "1|M,M|(d=b;pos=a;w=50#0,0,50,10(pos=r;h=10;mt=-10%;mb=-10%#0,-5,50,10)(pos=r;w=50;h=10#0,0,50,10))",
    ),
    (
      "block_margin_y_simple_negative_percentage_other__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,10(dir=r;pos=r;h=10;mt=-10%;mb=-10%#0,-5,50,10)(dir=r;pos=r;w=50;h=10#0,0,50,10))",
    ),
    (
      "block_margin_y_simple_negative_percentage_other__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,10(bs=c;pos=r;h=10;mt=-10%;mb=-10%#0,-5,50,10)(bs=c;pos=r;w=50;h=10#0,0,50,10))",
    ),
    (
      "block_margin_y_simple_negative_percentage_other__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,10(dir=r;bs=c;pos=r;h=10;mt=-10%;mb=-10%#0,-5,50,10)(dir=r;bs=c;pos=r;w=50;h=10#0,0,50,10))",
    ),
    (
      "block_margin_y_simple_negative_percentage_self__border_box_ltr", "1|M,M|(d=b;pos=a;w=50#0,0,50,10(pos=r;w=50;h=10;mt=-10%;mb=-10%#0,-5,50,10)(pos=r;h=10#0,0,50,10))",
    ),
    (
      "block_margin_y_simple_negative_percentage_self__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,10(dir=r;pos=r;w=50;h=10;mt=-10%;mb=-10%#0,-5,50,10)(dir=r;pos=r;h=10#0,0,50,10))",
    ),
    (
      "block_margin_y_simple_negative_percentage_self__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,10(bs=c;pos=r;w=50;h=10;mt=-10%;mb=-10%#0,-5,50,10)(bs=c;pos=r;h=10#0,0,50,10))",
    ),
    (
      "block_margin_y_simple_negative_percentage_self__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,10(dir=r;bs=c;pos=r;w=50;h=10;mt=-10%;mb=-10%#0,-5,50,10)(dir=r;bs=c;pos=r;h=10#0,0,50,10))",
    ),
    (
      "block_margin_y_simple_positive__border_box_ltr", "1|M,M|(d=b;pos=a;w=50#0,0,50,40(pos=r;h=10;mt=10;mb=10#0,10,50,10)(pos=r;h=10#0,30,50,10))",
    ),
    (
      "block_margin_y_simple_positive__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,40(dir=r;pos=r;h=10;mt=10;mb=10#0,10,50,10)(dir=r;pos=r;h=10#0,30,50,10))",
    ),
    (
      "block_margin_y_simple_positive__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,40(bs=c;pos=r;h=10;mt=10;mb=10#0,10,50,10)(bs=c;pos=r;h=10#0,30,50,10))",
    ),
    (
      "block_margin_y_simple_positive__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,40(dir=r;bs=c;pos=r;h=10;mt=10;mb=10#0,10,50,10)(dir=r;bs=c;pos=r;h=10#0,30,50,10))",
    ),
    (
      "block_margin_y_simple_positive_percentage_other__border_box_ltr", "1|M,M|(d=b;pos=a#0,0,50,30(pos=r;h=10;mt=10%;mb=10%#0,5,50,10)(pos=r;w=50;h=10#0,20,50,10))",
    ),
    (
      "block_margin_y_simple_positive_percentage_other__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a#0,0,50,30(dir=r;pos=r;h=10;mt=10%;mb=10%#0,5,50,10)(dir=r;pos=r;w=50;h=10#0,20,50,10))",
    ),
    (
      "block_margin_y_simple_positive_percentage_other__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a#0,0,50,30(bs=c;pos=r;h=10;mt=10%;mb=10%#0,5,50,10)(bs=c;pos=r;w=50;h=10#0,20,50,10))",
    ),
    (
      "block_margin_y_simple_positive_percentage_other__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a#0,0,50,30(dir=r;bs=c;pos=r;h=10;mt=10%;mb=10%#0,5,50,10)(dir=r;bs=c;pos=r;w=50;h=10#0,20,50,10))",
    ),
    (
      "block_margin_y_simple_positive_percentage_self__border_box_ltr", "1|M,M|(d=b;pos=a#0,0,50,30(pos=r;w=50;h=10;mt=10%;mb=10%#0,5,50,10)(pos=r;h=10#0,20,50,10))",
    ),
    (
      "block_margin_y_simple_positive_percentage_self__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a#0,0,50,30(dir=r;pos=r;w=50;h=10;mt=10%;mb=10%#0,5,50,10)(dir=r;pos=r;h=10#0,20,50,10))",
    ),
    (
      "block_margin_y_simple_positive_percentage_self__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a#0,0,50,30(bs=c;pos=r;w=50;h=10;mt=10%;mb=10%#0,5,50,10)(bs=c;pos=r;h=10#0,20,50,10))",
    ),
    (
      "block_margin_y_simple_positive_percentage_self__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a#0,0,50,30(dir=r;bs=c;pos=r;w=50;h=10;mt=10%;mb=10%#0,5,50,10)(dir=r;bs=c;pos=r;h=10#0,20,50,10))",
    ),
    (
      "block_margin_y_total_collapse__border_box_ltr", "1|M,M|(d=b;pos=a;w=50#0,0,50,30(d=b;pos=r;h=10;mt=10;mb=10#0,10,50,10(d=b;pos=r;h=10;mb=10#0,0,50,10)(d=b;pos=r;mt=10;mb=10#0,20,50,0)(d=b;pos=r;h=10;mt=10#0,20,50,10)))",
    ),
    (
      "block_margin_y_total_collapse__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,30(d=b;dir=r;pos=r;h=10;mt=10;mb=10#0,10,50,10(d=b;dir=r;pos=r;h=10;mb=10#0,0,50,10)(d=b;dir=r;pos=r;mt=10;mb=10#0,20,50,0)(d=b;dir=r;pos=r;h=10;mt=10#0,20,50,10)))",
    ),
    (
      "block_margin_y_total_collapse__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,30(d=b;bs=c;pos=r;h=10;mt=10;mb=10#0,10,50,10(d=b;bs=c;pos=r;h=10;mb=10#0,0,50,10)(d=b;bs=c;pos=r;mt=10;mb=10#0,20,50,0)(d=b;bs=c;pos=r;h=10;mt=10#0,20,50,10)))",
    ),
    (
      "block_margin_y_total_collapse__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,30(d=b;dir=r;bs=c;pos=r;h=10;mt=10;mb=10#0,10,50,10(d=b;dir=r;bs=c;pos=r;h=10;mb=10#0,0,50,10)(d=b;dir=r;bs=c;pos=r;mt=10;mb=10#0,20,50,0)(d=b;dir=r;bs=c;pos=r;h=10;mt=10#0,20,50,10)))",
    ),
    (
      "block_margin_y_total_collapse_complex__border_box_ltr", "1|M,M|(d=b;pos=a;w=50#0,0,50,0(pos=r;h=10;mt=-10;mb=-10#0,-10,50,10)(pos=r;h=10;mt=-10;mb=-10#0,-10,50,10(pos=r;h=10;mt=-5;mb=-5#0,-5,0,10)(pos=r;h=10;mt=7;mb=3#0,7,0,10)(pos=r;h=10;mt=-6;mb=9#0,-6,0,10))(pos=r;h=10;mt=-5;mb=-5#0,-10,50,10)(pos=r;h=10;mt=-10;mb=-10#0,-10,50,10))",
    ),
    (
      "block_margin_y_total_collapse_complex__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=50#0,0,50,0(dir=r;pos=r;h=10;mt=-10;mb=-10#0,-10,50,10)(dir=r;pos=r;h=10;mt=-10;mb=-10#0,-10,50,10(dir=r;pos=r;h=10;mt=-5;mb=-5#50,-5,0,10)(dir=r;pos=r;h=10;mt=7;mb=3#50,7,0,10)(dir=r;pos=r;h=10;mt=-6;mb=9#50,-6,0,10))(dir=r;pos=r;h=10;mt=-5;mb=-5#0,-10,50,10)(dir=r;pos=r;h=10;mt=-10;mb=-10#0,-10,50,10))",
    ),
    (
      "block_margin_y_total_collapse_complex__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=50#0,0,50,0(bs=c;pos=r;h=10;mt=-10;mb=-10#0,-10,50,10)(bs=c;pos=r;h=10;mt=-10;mb=-10#0,-10,50,10(bs=c;pos=r;h=10;mt=-5;mb=-5#0,-5,0,10)(bs=c;pos=r;h=10;mt=7;mb=3#0,7,0,10)(bs=c;pos=r;h=10;mt=-6;mb=9#0,-6,0,10))(bs=c;pos=r;h=10;mt=-5;mb=-5#0,-10,50,10)(bs=c;pos=r;h=10;mt=-10;mb=-10#0,-10,50,10))",
    ),
    (
      "block_margin_y_total_collapse_complex__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50#0,0,50,0(dir=r;bs=c;pos=r;h=10;mt=-10;mb=-10#0,-10,50,10)(dir=r;bs=c;pos=r;h=10;mt=-10;mb=-10#0,-10,50,10(dir=r;bs=c;pos=r;h=10;mt=-5;mb=-5#50,-5,0,10)(dir=r;bs=c;pos=r;h=10;mt=7;mb=3#50,7,0,10)(dir=r;bs=c;pos=r;h=10;mt=-6;mb=9#50,-6,0,10))(dir=r;bs=c;pos=r;h=10;mt=-5;mb=-5#0,-10,50,10)(dir=r;bs=c;pos=r;h=10;mt=-10;mb=-10#0,-10,50,10))",
    ),
    (
      "block_nested_direction_rtl__border_box_ltr", "1|M,M|(d=b;dir=r;pos=a;w=200#0,0,200,20(d=b;pos=r;w=100#100,0,100,20(pos=r;w=50;h=20#0,0,50,20)))",
    ),
    (
      "block_nested_direction_rtl__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=200#0,0,200,20(d=b;dir=r;pos=r;w=100#100,0,100,20(dir=r;pos=r;w=50;h=20#50,0,50,20)))",
    ),
    (
      "block_nested_direction_rtl__content_box_ltr", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=200#0,0,200,20(d=b;bs=c;pos=r;w=100#100,0,100,20(bs=c;pos=r;w=50;h=20#0,0,50,20)))",
    ),
    (
      "block_nested_direction_rtl__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=200#0,0,200,20(d=b;dir=r;bs=c;pos=r;w=100#100,0,100,20(dir=r;bs=c;pos=r;w=50;h=20#50,0,50,20)))",
    ),
    (
      "block_overflow_scroll_container_padding__border_box_ltr", "1|M,M|(d=b;ox=s;oy=s;sb=15;pos=a;w=300;h=200;pt=20;pr=10;pb=20;pl=10#0,0,300,200,0,855(pos=r;w=100;h=1000#10,20,100,1000))",
    ),
    (
      "block_overflow_scroll_container_padding__border_box_rtl", "1|M,M|(d=b;dir=r;ox=s;oy=s;sb=15;pos=a;w=300;h=200;pt=20;pr=10;pb=20;pl=10#0,0,300,200,0,855(dir=r;pos=r;w=100;h=1000#190,20,100,1000))",
    ),
    (
      "block_overflow_scroll_container_padding__content_box_ltr", "1|M,M|(d=b;bs=c;ox=s;oy=s;sb=15;pos=a;w=300;h=200;pt=20;pr=10;pb=20;pl=10#0,0,320,240,0,815(bs=c;pos=r;w=100;h=1000#10,20,100,1000))",
    ),
    (
      "block_overflow_scroll_container_padding__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;ox=s;oy=s;sb=15;pos=a;w=300;h=200;pt=20;pr=10;pb=20;pl=10#0,0,320,240,0,815(dir=r;bs=c;pos=r;w=100;h=1000#210,20,100,1000))",
    ),
    (
      "block_overflow_scroll_direction_rtl__border_box_ltr", "1|M,M|(d=b;dir=r;oy=s;sb=15;pos=a;w=200;h=200#0,0,200,200,0,0(pos=r;w=50;h=20#150,0,50,20))",
    ),
    (
      "block_overflow_scroll_direction_rtl__border_box_rtl", "1|M,M|(d=b;dir=r;oy=s;sb=15;pos=a;w=200;h=200#0,0,200,200,0,0(dir=r;pos=r;w=50;h=20#150,0,50,20))",
    ),
    (
      "block_overflow_scroll_direction_rtl__content_box_ltr", "1|M,M|(d=b;dir=r;bs=c;oy=s;sb=15;pos=a;w=200;h=200#0,0,200,200,0,0(bs=c;pos=r;w=50;h=20#150,0,50,20))",
    ),
    (
      "block_overflow_scroll_direction_rtl__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;oy=s;sb=15;pos=a;w=200;h=200#0,0,200,200,0,0(dir=r;bs=c;pos=r;w=50;h=20#150,0,50,20))",
    ),
    (
      "block_overflow_scrollbars_overridden_by_available_space__border_box_ltr",
      "1|M,M|(d=b;pos=a;w=2;h=4#0,0,2,4(d=b;ox=s;oy=s;sb=15;pos=r#0,0,2,15,0,0(pos=a;it=0;ir=0;ib=0;il=0#0,0,0,0)))",
    ),
    (
      "block_overflow_scrollbars_overridden_by_available_space__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=a;w=2;h=4#0,0,2,4(d=b;dir=r;ox=s;oy=s;sb=15;pos=r#0,0,2,15,0,0(dir=r;pos=a;it=0;ir=0;ib=0;il=0#2,0,0,0)))",
    ),
    (
      "block_overflow_scrollbars_overridden_by_available_space__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a;w=2;h=4#0,0,2,4(d=b;bs=c;ox=s;oy=s;sb=15;pos=r#0,0,2,15,0,0(bs=c;pos=a;it=0;ir=0;ib=0;il=0#0,0,0,0)))",
    ),
    (
      "block_overflow_scrollbars_overridden_by_available_space__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a;w=2;h=4#0,0,2,4(d=b;dir=r;bs=c;ox=s;oy=s;sb=15;pos=r#0,0,2,15,0,0(dir=r;bs=c;pos=a;it=0;ir=0;ib=0;il=0#2,0,0,0)))",
    ),
    (
      "block_overflow_scrollbars_overridden_by_max_size__border_box_ltr", "1|M,M|(d=b;ox=s;oy=s;sb=15;pos=a;xw=2;xh=4#0,0,2,4,0,0(pos=a;it=0;ir=0;ib=0;il=0#0,0,0,0))",
    ),
    (
      "block_overflow_scrollbars_overridden_by_max_size__border_box_rtl", "1|M,M|(d=b;dir=r;ox=s;oy=s;sb=15;pos=a;xw=2;xh=4#0,0,2,4,0,0(dir=r;pos=a;it=0;ir=0;ib=0;il=0#2,0,0,0))",
    ),
    (
      "block_overflow_scrollbars_overridden_by_max_size__content_box_ltr", "1|M,M|(d=b;bs=c;ox=s;oy=s;sb=15;pos=a;xw=2;xh=4#0,0,2,4,0,0(bs=c;pos=a;it=0;ir=0;ib=0;il=0#0,0,0,0))",
    ),
    (
      "block_overflow_scrollbars_overridden_by_max_size__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;ox=s;oy=s;sb=15;pos=a;xw=2;xh=4#0,0,2,4,0,0(dir=r;bs=c;pos=a;it=0;ir=0;ib=0;il=0#2,0,0,0))",
    ),
    (
      "block_overflow_scrollbars_overridden_by_size__border_box_ltr", "1|M,M|(d=b;ox=s;oy=s;sb=15;pos=a;w=2;h=4#0,0,2,4,0,0(pos=a;it=0;ir=0;ib=0;il=0#0,0,0,0))",
    ),
    (
      "block_overflow_scrollbars_overridden_by_size__border_box_rtl", "1|M,M|(d=b;dir=r;ox=s;oy=s;sb=15;pos=a;w=2;h=4#0,0,2,4,0,0(dir=r;pos=a;it=0;ir=0;ib=0;il=0#2,0,0,0))",
    ),
    (
      "block_overflow_scrollbars_overridden_by_size__content_box_ltr", "1|M,M|(d=b;bs=c;ox=s;oy=s;sb=15;pos=a;w=2;h=4#0,0,2,4,0,0(bs=c;pos=a;it=0;ir=0;ib=0;il=0#0,0,0,0))",
    ),
    (
      "block_overflow_scrollbars_overridden_by_size__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;ox=s;oy=s;sb=15;pos=a;w=2;h=4#0,0,2,4,0,0(dir=r;bs=c;pos=a;it=0;ir=0;ib=0;il=0#2,0,0,0))",
    ),
  ])
}

///|
test "gentest/block/part_5" {
  run_gentest_suite([
    (
      "block_overflow_scrollbars_take_up_space_both_axis__border_box_ltr", "1|M,M|(d=b;ox=s;oy=s;sb=15;pos=a;w=50;h=50#0,0,50,50,0,0(pos=a;it=0;ir=0;ib=0;il=0#0,0,35,35))",
    ),
    (
      "block_overflow_scrollbars_take_up_space_both_axis__border_box_rtl", "1|M,M|(d=b;dir=r;ox=s;oy=s;sb=15;pos=a;w=50;h=50#0,0,50,50,0,0(dir=r;pos=a;it=0;ir=0;ib=0;il=0#15,0,35,35))",
    ),
    (
      "block_overflow_scrollbars_take_up_space_both_axis__content_box_ltr", "1|M,M|(d=b;bs=c;ox=s;oy=s;sb=15;pos=a;w=50;h=50#0,0,50,50,0,0(bs=c;pos=a;it=0;ir=0;ib=0;il=0#0,0,35,35))",
    ),
    (
      "block_overflow_scrollbars_take_up_space_both_axis__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;ox=s;oy=s;sb=15;pos=a;w=50;h=50#0,0,50,50,0,0(dir=r;bs=c;pos=a;it=0;ir=0;ib=0;il=0#15,0,35,35))",
    ),
    (
      "block_overflow_scrollbars_take_up_space_cross_axis__border_box_ltr", "1|M,M|(d=b;oy=s;sb=15;pos=a;w=50;h=50#0,0,50,50,0,0(pos=a;it=0;ir=0;ib=0;il=0#0,0,35,50))",
    ),
    (
      "block_overflow_scrollbars_take_up_space_cross_axis__border_box_rtl", "1|M,M|(d=b;dir=r;oy=s;sb=15;pos=a;w=50;h=50#0,0,50,50,0,0(dir=r;pos=a;it=0;ir=0;ib=0;il=0#15,0,35,50))",
    ),
    (
      "block_overflow_scrollbars_take_up_space_cross_axis__content_box_ltr", "1|M,M|(d=b;bs=c;oy=s;sb=15;pos=a;w=50;h=50#0,0,50,50,0,0(bs=c;pos=a;it=0;ir=0;ib=0;il=0#0,0,35,50))",
    ),
    (
      "block_overflow_scrollbars_take_up_space_cross_axis__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;oy=s;sb=15;pos=a;w=50;h=50#0,0,50,50,0,0(dir=r;bs=c;pos=a;it=0;ir=0;ib=0;il=0#15,0,35,50))",
    ),
    (
      "block_overflow_scrollbars_take_up_space_main_axis__border_box_ltr", "1|M,M|(d=b;ox=s;sb=15;pos=a;w=50;h=50#0,0,50,50,0,0(pos=a;it=0;ir=0;ib=0;il=0#0,0,50,35))",
    ),
    (
      "block_overflow_scrollbars_take_up_space_main_axis__border_box_rtl", "1|M,M|(d=b;dir=r;ox=s;sb=15;pos=a;w=50;h=50#0,0,50,50,0,0(dir=r;pos=a;it=0;ir=0;ib=0;il=0#0,0,50,35))",
    ),
    (
      "block_overflow_scrollbars_take_up_space_main_axis__content_box_ltr", "1|M,M|(d=b;bs=c;ox=s;sb=15;pos=a;w=50;h=50#0,0,50,50,0,0(bs=c;pos=a;it=0;ir=0;ib=0;il=0#0,0,50,35))",
    ),
    (
      "block_overflow_scrollbars_take_up_space_main_axis__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;ox=s;sb=15;pos=a;w=50;h=50#0,0,50,50,0,0(dir=r;bs=c;pos=a;it=0;ir=0;ib=0;il=0#0,0,50,35))",
    ),
    (
      "block_overflow_start_edge_absolute_child__border_box_ltr", "1|M,M|(d=b;ox=h;oy=h;sb=15;pos=a;w=100;h=100#0,0,100,100,0,0(d=b;pos=r;w=40;h=20;ml=60#60,0,40,20(pos=a;w=80;h=40;it=0;ir=0#-40,0,80,40)))",
    ),
    (
      "block_overflow_start_edge_absolute_child__border_box_rtl", "1|M,M|(d=b;dir=r;ox=h;oy=h;sb=15;pos=a;w=100;h=100#0,0,100,100,0,0(d=b;dir=r;pos=r;w=40;h=20;ml=60#60,0,40,20(dir=r;pos=a;w=80;h=40;it=0;ir=0#-40,0,80,40)))",
    ),
    (
      "block_overflow_start_edge_absolute_child__content_box_ltr", "1|M,M|(d=b;bs=c;ox=h;oy=h;sb=15;pos=a;w=100;h=100#0,0,100,100,0,0(d=b;bs=c;pos=r;w=40;h=20;ml=60#60,0,40,20(bs=c;pos=a;w=80;h=40;it=0;ir=0#-40,0,80,40)))",
    ),
    (
      "block_overflow_start_edge_absolute_child__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;ox=h;oy=h;sb=15;pos=a;w=100;h=100#0,0,100,100,0,0(d=b;dir=r;bs=c;pos=r;w=40;h=20;ml=60#60,0,40,20(dir=r;bs=c;pos=a;w=80;h=40;it=0;ir=0#-40,0,80,40)))",
    ),
    (
      "block_padding_border_fixed_size__border_box_ltr", "1|M,M|(d=b;pos=a;w=50;h=50;pt=1;pr=3;pb=5;pl=7;bt=2;br=4;bb=6;bl=8#0,0,50,50(pos=r;h=10#15,3,28,10)(pos=r;h=10#15,13,28,10))",
    ),
    (
      "block_padding_border_fixed_size__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=50;h=50;pt=1;pr=3;pb=5;pl=7;bt=2;br=4;bb=6;bl=8#0,0,50,50(dir=r;pos=r;h=10#15,3,28,10)(dir=r;pos=r;h=10#15,13,28,10))",
    ),
    (
      "block_padding_border_fixed_size__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=50;h=50;pt=1;pr=3;pb=5;pl=7;bt=2;br=4;bb=6;bl=8#0,0,72,64(bs=c;pos=r;h=10#15,3,50,10)(bs=c;pos=r;h=10#15,13,50,10))",
    ),
    (
      "block_padding_border_fixed_size__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50;h=50;pt=1;pr=3;pb=5;pl=7;bt=2;br=4;bb=6;bl=8#0,0,72,64(dir=r;bs=c;pos=r;h=10#15,3,50,10)(dir=r;bs=c;pos=r;h=10#15,13,50,10))",
    ),
    (
      "block_padding_border_intrinsic_size__border_box_ltr", "1|M,M|(d=b;pos=a;pt=1;pr=3;pb=5;pl=7;bt=2;br=4;bb=6;bl=8#0,0,72,34(pos=r;w=50;h=10#15,3,50,10)(pos=r;h=10#15,13,50,10))",
    ),
    (
      "block_padding_border_intrinsic_size__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;pt=1;pr=3;pb=5;pl=7;bt=2;br=4;bb=6;bl=8#0,0,72,34(dir=r;pos=r;w=50;h=10#15,3,50,10)(dir=r;pos=r;h=10#15,13,50,10))",
    ),
    (
      "block_padding_border_intrinsic_size__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;pt=1;pr=3;pb=5;pl=7;bt=2;br=4;bb=6;bl=8#0,0,72,34(bs=c;pos=r;w=50;h=10#15,3,50,10)(bs=c;pos=r;h=10#15,13,50,10))",
    ),
    (
      "block_padding_border_intrinsic_size__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;pt=1;pr=3;pb=5;pl=7;bt=2;br=4;bb=6;bl=8#0,0,72,34(dir=r;bs=c;pos=r;w=50;h=10#15,3,50,10)(dir=r;bs=c;pos=r;h=10#15,13,50,10))",
    ),
    (
      "block_padding_border_overrides_max_size__border_box_ltr", "1|M,M|(d=b;pos=a#0,0,22,14(d=b;pos=r;xw=12;xh=12;pt=2;pr=4;pb=6;pl=8;bt=1;br=3;bb=5;bl=7#0,0,22,14(pos=r#15,3,0,0)))",
    ),
    (
      "block_padding_border_overrides_max_size__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a#0,0,22,14(d=b;dir=r;pos=r;xw=12;xh=12;pt=2;pr=4;pb=6;pl=8;bt=1;br=3;bb=5;bl=7#0,0,22,14(dir=r;pos=r#15,3,0,0)))",
    ),
    (
      "block_padding_border_overrides_max_size__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a#0,0,22,14(d=b;bs=c;pos=r;xw=12;xh=12;pt=2;pr=4;pb=6;pl=8;bt=1;br=3;bb=5;bl=7#0,0,22,14(bs=c;pos=r#15,3,0,0)))",
    ),
    (
      "block_padding_border_overrides_max_size__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a#0,0,22,14(d=b;dir=r;bs=c;pos=r;xw=12;xh=12;pt=2;pr=4;pb=6;pl=8;bt=1;br=3;bb=5;bl=7#0,0,22,14(dir=r;bs=c;pos=r#15,3,0,0)))",
    ),
    (
      "block_padding_border_overrides_min_size__border_box_ltr", "1|M,M|(d=b;pos=a#0,0,22,14(d=b;pos=r;mw=0;mh=0;pt=2;pr=4;pb=6;pl=8;bt=1;br=3;bb=5;bl=7#0,0,22,14(pos=r#15,3,0,0)))",
    ),
    (
      "block_padding_border_overrides_min_size__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a#0,0,22,14(d=b;dir=r;pos=r;mw=0;mh=0;pt=2;pr=4;pb=6;pl=8;bt=1;br=3;bb=5;bl=7#0,0,22,14(dir=r;pos=r#15,3,0,0)))",
    ),
    (
      "block_padding_border_overrides_min_size__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a#0,0,22,14(d=b;bs=c;pos=r;mw=0;mh=0;pt=2;pr=4;pb=6;pl=8;bt=1;br=3;bb=5;bl=7#0,0,22,14(bs=c;pos=r#15,3,0,0)))",
    ),
    (
      "block_padding_border_overrides_min_size__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a#0,0,22,14(d=b;dir=r;bs=c;pos=r;mw=0;mh=0;pt=2;pr=4;pb=6;pl=8;bt=1;br=3;bb=5;bl=7#0,0,22,14(dir=r;bs=c;pos=r#15,3,0,0)))",
    ),
    (
      "block_padding_border_overrides_size__border_box_ltr", "1|M,M|(d=b;pos=a#0,0,22,14(d=b;pos=r;w=12;h=12;pt=2;pr=4;pb=6;pl=8;bt=1;br=3;bb=5;bl=7#0,0,22,14(pos=r#15,3,0,0)))",
    ),
    (
      "block_padding_border_overrides_size__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a#0,0,22,14(d=b;dir=r;pos=r;w=12;h=12;pt=2;pr=4;pb=6;pl=8;bt=1;br=3;bb=5;bl=7#0,0,22,14(dir=r;pos=r#15,3,0,0)))",
    ),
    (
      "block_padding_border_overrides_size__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a#0,0,34,26(d=b;bs=c;pos=r;w=12;h=12;pt=2;pr=4;pb=6;pl=8;bt=1;br=3;bb=5;bl=7#0,0,34,26(bs=c;pos=r#15,3,12,0)))",
    ),
    (
      "block_padding_border_overrides_size__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a#0,0,34,26(d=b;dir=r;bs=c;pos=r;w=12;h=12;pt=2;pr=4;pb=6;pl=8;bt=1;br=3;bb=5;bl=7#0,0,34,26(dir=r;bs=c;pos=r#15,3,12,0)))",
    ),
    (
      "block_padding_border_percentage_fixed_size__border_box_ltr", "1|M,M|(d=b;pos=a;w=50;h=50#0,0,50,50(d=b;pos=r;pt=1%;pr=2%;pb=3%;pl=4%#0,0,50,12(d=b;pos=r;h=10#2,1,47,10)))",
    ),
    (
      "block_padding_border_percentage_fixed_size__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=50;h=50#0,0,50,50(d=b;dir=r;pos=r;pt=1%;pr=2%;pb=3%;pl=4%#0,0,50,12(d=b;dir=r;pos=r;h=10#2,1,47,10)))",
    ),
    (
      "block_padding_border_percentage_fixed_size__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=50;h=50#0,0,50,50(d=b;bs=c;pos=r;pt=1%;pr=2%;pb=3%;pl=4%#0,0,50,12(d=b;bs=c;pos=r;h=10#2,1,47,10)))",
    ),
    (
      "block_padding_border_percentage_fixed_size__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50;h=50#0,0,50,50(d=b;dir=r;bs=c;pos=r;pt=1%;pr=2%;pb=3%;pl=4%#0,0,50,12(d=b;dir=r;bs=c;pos=r;h=10#2,1,47,10)))",
    ),
    (
      "block_padding_border_percentage_intrinsic_size__border_box_ltr", "1|M,M|(d=b;pos=a#0,0,0,10(d=b;pos=r;pt=1%;pr=2%;pb=3%;pl=4%#0,0,0,10(d=b;pos=r;h=10#0,0,0,10)))",
    ),
    (
      "block_padding_border_percentage_intrinsic_size__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a#0,0,0,10(d=b;dir=r;pos=r;pt=1%;pr=2%;pb=3%;pl=4%#0,0,0,10(d=b;dir=r;pos=r;h=10#0,0,0,10)))",
    ),
    (
      "block_padding_border_percentage_intrinsic_size__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a#0,0,0,10(d=b;bs=c;pos=r;pt=1%;pr=2%;pb=3%;pl=4%#0,0,0,10(d=b;bs=c;pos=r;h=10#0,0,0,10)))",
    ),
    (
      "block_padding_border_percentage_intrinsic_size__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a#0,0,0,10(d=b;dir=r;bs=c;pos=r;pt=1%;pr=2%;pb=3%;pl=4%#0,0,0,10(d=b;dir=r;bs=c;pos=r;h=10#0,0,0,10)))",
    ),
    (
      "block_padding_exceeds_container_width__border_box_ltr", "1|M,M|(d=b;pos=a;w=10;pr=20;pl=20#0,0,40,20(pos=r;h=10;ml=5#25,0,0,10)(pos=r;w=50%;h=10#20,10,0,10))",
    ),
    (
      "block_padding_exceeds_container_width__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=10;pr=20;pl=20#0,0,40,20(dir=r;pos=r;h=10;ml=5#20,0,0,10)(dir=r;pos=r;w=50%;h=10#20,10,0,10))",
    ),
    (
      "block_padding_exceeds_container_width__content_box_ltr", "1|M,M|(d=b;pos=a;w=10;pr=20;pl=20#0,0,40,20(bs=c;pos=r;h=10;ml=5#25,0,0,10)(bs=c;pos=r;w=50%;h=10#20,10,0,10))",
    ),
    (
      "block_padding_exceeds_container_width__content_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=10;pr=20;pl=20#0,0,40,20(dir=r;bs=c;pos=r;h=10;ml=5#20,0,0,10)(dir=r;bs=c;pos=r;w=50%;h=10#20,10,0,10))",
    ),
    (
      "block_padding_fixed_size__border_box_ltr", "1|M,M|(d=b;pos=a;w=50;h=50;pt=2;pr=4;pb=6;pl=8#0,0,50,50(pos=r;h=10#8,2,38,10)(pos=r;h=10#8,12,38,10))",
    ),
    (
      "block_padding_fixed_size__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=50;h=50;pt=2;pr=4;pb=6;pl=8#0,0,50,50(dir=r;pos=r;h=10#8,2,38,10)(dir=r;pos=r;h=10#8,12,38,10))",
    ),
    (
      "block_padding_fixed_size__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=50;h=50;pt=2;pr=4;pb=6;pl=8#0,0,62,58(bs=c;pos=r;h=10#8,2,50,10)(bs=c;pos=r;h=10#8,12,50,10))",
    ),
    (
      "block_padding_fixed_size__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50;h=50;pt=2;pr=4;pb=6;pl=8#0,0,62,58(dir=r;bs=c;pos=r;h=10#8,2,50,10)(dir=r;bs=c;pos=r;h=10#8,12,50,10))",
    ),
    (
      "block_padding_intrinsic_size__border_box_ltr", "1|M,M|(d=b;pos=a;pt=2;pr=4;pb=6;pl=8#0,0,62,28(pos=r;w=50;h=10#8,2,50,10)(pos=r;h=10#8,12,50,10))",
    ),
    (
      "block_padding_intrinsic_size__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;pt=2;pr=4;pb=6;pl=8#0,0,62,28(dir=r;pos=r;w=50;h=10#8,2,50,10)(dir=r;pos=r;h=10#8,12,50,10))",
    ),
    (
      "block_padding_intrinsic_size__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;pt=2;pr=4;pb=6;pl=8#0,0,62,28(bs=c;pos=r;w=50;h=10#8,2,50,10)(bs=c;pos=r;h=10#8,12,50,10))",
    ),
    (
      "block_padding_intrinsic_size__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;pt=2;pr=4;pb=6;pl=8#0,0,62,28(dir=r;bs=c;pos=r;w=50;h=10#8,2,50,10)(dir=r;bs=c;pos=r;h=10#8,12,50,10))",
    ),
    (
      "block_padding_percentage_fixed_size__border_box_ltr", "1|M,M|(d=b;pos=a;w=50;h=50#0,0,50,50(d=b;pos=r;pt=1%;pr=2%;pb=3%;pl=4%#0,0,50,12(d=b;pos=r;h=10#2,1,47,10)))",
    ),
    (
      "block_padding_percentage_fixed_size__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=50;h=50#0,0,50,50(d=b;dir=r;pos=r;pt=1%;pr=2%;pb=3%;pl=4%#0,0,50,12(d=b;dir=r;pos=r;h=10#2,1,47,10)))",
    ),
    (
      "block_padding_percentage_fixed_size__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=50;h=50#0,0,50,50(d=b;bs=c;pos=r;pt=1%;pr=2%;pb=3%;pl=4%#0,0,50,12(d=b;bs=c;pos=r;h=10#2,1,47,10)))",
    ),
    (
      "block_padding_percentage_fixed_size__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=50;h=50#0,0,50,50(d=b;dir=r;bs=c;pos=r;pt=1%;pr=2%;pb=3%;pl=4%#0,0,50,12(d=b;dir=r;bs=c;pos=r;h=10#2,1,47,10)))",
    ),
    (
      "block_padding_percentage_intrinsic_size__border_box_ltr", "1|M,M|(d=b;pos=a#0,0,0,10(d=b;pos=r;pt=1%;pr=2%;pb=3%;pl=4%#0,0,0,10(d=b;pos=r;h=10#0,0,0,10)))",
    ),
    (
      "block_padding_percentage_intrinsic_size__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a#0,0,0,10(d=b;dir=r;pos=r;pt=1%;pr=2%;pb=3%;pl=4%#0,0,0,10(d=b;dir=r;pos=r;h=10#0,0,0,10)))",
    ),
    (
      "block_padding_percentage_intrinsic_size__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a#0,0,0,10(d=b;bs=c;pos=r;pt=1%;pr=2%;pb=3%;pl=4%#0,0,0,10(d=b;bs=c;pos=r;h=10#0,0,0,10)))",
    ),
    (
      "block_padding_percentage_intrinsic_size__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a#0,0,0,10(d=b;dir=r;bs=c;pos=r;pt=1%;pr=2%;pb=3%;pl=4%#0,0,0,10(d=b;dir=r;bs=c;pos=r;h=10#0,0,0,10)))",
    ),
    (
      "block_padding_percentage_nonstretch_width__border_box_ltr", "1|M,M|(d=b;pos=a;w=40#0,0,40,18(d=b;pos=r;w=100;pt=10%;pr=10%;pb=10%;pl=10%#0,0,100,18(d=b;pos=r;h=10#4,4,92,10)))",
    ),
    (
      "block_padding_percentage_nonstretch_width__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=40#0,0,40,18(d=b;dir=r;pos=r;w=100;pt=10%;pr=10%;pb=10%;pl=10%#-60,0,100,18(d=b;dir=r;pos=r;h=10#4,4,92,10)))",
    ),
    (
      "block_padding_percentage_nonstretch_width__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=40#0,0,40,18(d=b;bs=c;pos=r;w=100;pt=10%;pr=10%;pb=10%;pl=10%#0,0,108,18(d=b;bs=c;pos=r;h=10#4,4,100,10)))",
    ),
    (
      "block_padding_percentage_nonstretch_width__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=40#0,0,40,18(d=b;dir=r;bs=c;pos=r;w=100;pt=10%;pr=10%;pb=10%;pl=10%#-68,0,108,18(d=b;dir=r;bs=c;pos=r;h=10#4,4,100,10)))",
    ),
    (
      "block_padding_percentage_vertical_indefinite_container_height__border_box_ltr",
      "1|M,M|(d=b;pos=a;w=100#0,0,100,30(d=b;pos=r;h=20;pt=10%;pr=5%;pb=20%;pl=15%#0,0,100,30(d=b;pos=r;h=10#15,10,80,10)))",
    ),
    (
      "block_padding_percentage_vertical_indefinite_container_height__border_box_rtl",
      "1|M,M|(d=b;dir=r;pos=a;w=100#0,0,100,30(d=b;dir=r;pos=r;h=20;pt=10%;pr=5%;pb=20%;pl=15%#0,0,100,30(d=b;dir=r;pos=r;h=10#15,10,80,10)))",
    ),
    (
      "block_padding_percentage_vertical_indefinite_container_height__content_box_ltr",
      "1|M,M|(d=b;bs=c;pos=a;w=100#0,0,100,50(d=b;bs=c;pos=r;h=20;pt=10%;pr=5%;pb=20%;pl=15%#0,0,100,50(d=b;bs=c;pos=r;h=10#15,10,80,10)))",
    ),
    (
      "block_padding_percentage_vertical_indefinite_container_height__content_box_rtl",
      "1|M,M|(d=b;dir=r;bs=c;pos=a;w=100#0,0,100,50(d=b;dir=r;bs=c;pos=r;h=20;pt=10%;pr=5%;pb=20%;pl=15%#0,0,100,50(d=b;dir=r;bs=c;pos=r;h=10#15,10,80,10)))",
    ),
    (
      "block_padding_rtl__border_box_ltr", "1|M,M|(d=b;dir=r;pos=a;w=100;pr=20;pl=10;br=15;bl=5#0,0,100,10(pos=r;w=20;h=10#45,0,20,10))",
    ),
    (
      "block_padding_rtl__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=100;pr=20;pl=10;br=15;bl=5#0,0,100,10(dir=r;pos=r;w=20;h=10#45,0,20,10))",
    ),
    (
      "block_padding_rtl__content_box_ltr", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=100;pr=20;pl=10;br=15;bl=5#0,0,150,10(bs=c;pos=r;w=20;h=10#95,0,20,10))",
    ),
    (
      "block_padding_rtl__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=100;pr=20;pl=10;br=15;bl=5#0,0,150,10(dir=r;bs=c;pos=r;w=20;h=10#95,0,20,10))",
    ),
    (
      "block_percentage_height_with_min_height_parent__border_box_ltr", "1|M,M|(d=b;pos=a;w=100;mh=80#0,0,100,80(d=b;pos=r;h=50%#0,0,100,20(d=b;pos=r;w=20;h=20#0,0,20,20)))",
    ),
    (
      "block_percentage_height_with_min_height_parent__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=100;mh=80#0,0,100,80(d=b;dir=r;pos=r;h=50%#0,0,100,20(d=b;dir=r;pos=r;w=20;h=20#80,0,20,20)))",
    ),
    (
      "block_percentage_height_with_min_height_parent__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=100;mh=80#0,0,100,80(d=b;bs=c;pos=r;h=50%#0,0,100,20(d=b;bs=c;pos=r;w=20;h=20#0,0,20,20)))",
    ),
    (
      "block_percentage_height_with_min_height_parent__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=100;mh=80#0,0,100,80(d=b;dir=r;bs=c;pos=r;h=50%#0,0,100,20(d=b;dir=r;bs=c;pos=r;w=20;h=20#80,0,20,20)))",
    ),
    (
      "block_relative_inset_percentage_auto_height__border_box_ltr", "1|M,M|(d=b;pos=a;w=100#0,0,100,20(d=b;pos=r;w=20;h=20;it=50%#0,0,20,20))",
    ),
    (
      "block_relative_inset_percentage_auto_height__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=100#0,0,100,20(d=b;dir=r;pos=r;w=20;h=20;it=50%#80,0,20,20))",
    ),
    (
      "block_relative_inset_percentage_auto_height__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=100#0,0,100,20(d=b;bs=c;pos=r;w=20;h=20;it=50%#0,0,20,20))",
    ),
    (
      "block_relative_inset_percentage_auto_height__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=100#0,0,100,20(d=b;dir=r;bs=c;pos=r;w=20;h=20;it=50%#80,0,20,20))",
    ),
    (
      "block_relative_inset_percentage_definite_height__border_box_ltr", "1|M,M|(d=b;pos=a;w=100;h=200#0,0,100,200(d=b;pos=r;w=20;h=20;it=50%;il=10%#10,100,20,20))",
    ),
    (
      "block_relative_inset_percentage_definite_height__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=100;h=200#0,0,100,200(d=b;dir=r;pos=r;w=20;h=20;it=50%;il=10%#90,100,20,20))",
    ),
    (
      "block_relative_inset_percentage_definite_height__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=100;h=200#0,0,100,200(d=b;bs=c;pos=r;w=20;h=20;it=50%;il=10%#10,100,20,20))",
    ),
    (
      "block_relative_inset_percentage_definite_height__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=100;h=200#0,0,100,200(d=b;dir=r;bs=c;pos=r;w=20;h=20;it=50%;il=10%#90,100,20,20))",
    ),
    (
      "block_root_absolute_inset_all__border_box_ltr", "1|400,300|(d=b;pos=a;it=20;ir=30;ib=40;il=50#50,20,320,240(pos=r;h=10#0,0,320,10))",
    ),
    (
      "block_root_absolute_inset_all__border_box_rtl", "1|400,300|(d=b;dir=r;pos=a;it=20;ir=30;ib=40;il=50#50,20,320,240(dir=r;pos=r;h=10#0,0,320,10))",
    ),
    (
      "block_root_absolute_inset_all__content_box_ltr", "1|400,300|(d=b;bs=c;pos=a;it=20;ir=30;ib=40;il=50#50,20,320,240(bs=c;pos=r;h=10#0,0,320,10))",
    ),
    (
      "block_root_absolute_inset_all__content_box_rtl", "1|400,300|(d=b;dir=r;bs=c;pos=a;it=20;ir=30;ib=40;il=50#50,20,320,240(dir=r;bs=c;pos=r;h=10#0,0,320,10))",
    ),
    (
      "block_root_absolute_inset_left_top__border_box_ltr", "1|400,300|(d=b;pos=a;w=100;h=50;it=10%;il=30;bt=5;br=5;bb=5;bl=5#30,30,100,50(pos=r;h=10#5,5,90,10))",
    ),
    (
      "block_root_absolute_inset_left_top__border_box_rtl", "1|400,300|(d=b;dir=r;pos=a;w=100;h=50;it=10%;il=30;bt=5;br=5;bb=5;bl=5#30,30,100,50(dir=r;pos=r;h=10#5,5,90,10))",
    ),
    (
      "block_root_absolute_inset_left_top__content_box_ltr", "1|400,300|(d=b;bs=c;pos=a;w=100;h=50;it=10%;il=30;bt=5;br=5;bb=5;bl=5#30,30,110,60(bs=c;pos=r;h=10#5,5,100,10))",
    ),
    (
      "block_root_absolute_inset_left_top__content_box_rtl", "1|400,300|(d=b;dir=r;bs=c;pos=a;w=100;h=50;it=10%;il=30;bt=5;br=5;bb=5;bl=5#30,30,110,60(dir=r;bs=c;pos=r;h=10#5,5,100,10))",
    ),
    (
      "block_root_absolute_inset_right_bottom__border_box_ltr", "1|400,300|(d=b;pos=a;w=100;h=50;ir=10%;ib=20;mt=5;mr=10;mb=5;ml=10#250,225,100,50(pos=r;h=10#0,0,100,10))",
    ),
    (
      "block_root_absolute_inset_right_bottom__border_box_rtl", "1|400,300|(d=b;dir=r;pos=a;w=100;h=50;ir=10%;ib=20;mt=5;mr=10;mb=5;ml=10#250,225,100,50(dir=r;pos=r;h=10#0,0,100,10))",
    ),
    (
      "block_root_absolute_inset_right_bottom__content_box_ltr", "1|400,300|(d=b;bs=c;pos=a;w=100;h=50;ir=10%;ib=20;mt=5;mr=10;mb=5;ml=10#250,225,100,50(bs=c;pos=r;h=10#0,0,100,10))",
    ),
    (
      "block_root_absolute_inset_right_bottom__content_box_rtl", "1|400,300|(d=b;dir=r;bs=c;pos=a;w=100;h=50;ir=10%;ib=20;mt=5;mr=10;mb=5;ml=10#250,225,100,50(dir=r;bs=c;pos=r;h=10#0,0,100,10))",
    ),
    (
      "block_root_absolute_shrink_to_fit__border_box_ltr", "1|400,300|(d=b;pos=a;pt=5;pr=5;pb=5;pl=5#0,0,70,20(pos=r;w=60;h=10#5,5,60,10))",
    ),
    (
      "block_root_absolute_shrink_to_fit__border_box_rtl", "1|400,300|(d=b;dir=r;pos=a;pt=5;pr=5;pb=5;pl=5#330,0,70,20(dir=r;pos=r;w=60;h=10#5,5,60,10))",
    ),
    (
      "block_root_absolute_shrink_to_fit__content_box_ltr", "1|400,300|(d=b;bs=c;pos=a;pt=5;pr=5;pb=5;pl=5#0,0,70,20(bs=c;pos=r;w=60;h=10#5,5,60,10))",
    ),
    (
      "block_root_absolute_shrink_to_fit__content_box_rtl", "1|400,300|(d=b;dir=r;bs=c;pos=a;pt=5;pr=5;pb=5;pl=5#330,0,70,20(dir=r;bs=c;pos=r;w=60;h=10#5,5,60,10))",
    ),
    (
      "block_root_relative_inset__border_box_ltr", "1|400,300|(d=b;pos=r;w=100;h=50;ib=15;il=25;mt=10;mr=10;mb=10;ml=10;bt=5;br=5;bb=5;bl=5#35,-5,100,50(pos=r;h=10#5,5,90,10)(pos=a;w=20;h=20;ir=0;ib=10#75,15,20,20))",
    ),
    (
      "block_root_relative_inset__border_box_rtl", "1|400,300|(d=b;dir=r;pos=r;w=100;h=50;ib=15;il=25;mt=10;mr=10;mb=10;ml=10;bt=5;br=5;bb=5;bl=5#315,-5,100,50(dir=r;pos=r;h=10#5,5,90,10)(dir=r;pos=a;w=20;h=20;ir=0;ib=10#75,15,20,20))",
    ),
    (
      "block_root_relative_inset__content_box_ltr", "1|400,300|(d=b;bs=c;pos=r;w=100;h=50;ib=15;il=25;mt=10;mr=10;mb=10;ml=10;bt=5;br=5;bb=5;bl=5#35,-5,110,60(bs=c;pos=r;h=10#5,5,100,10)(bs=c;pos=a;w=20;h=20;ir=0;ib=10#85,25,20,20))",
    ),
    (
      "block_root_relative_inset__content_box_rtl", "1|400,300|(d=b;dir=r;bs=c;pos=r;w=100;h=50;ib=15;il=25;mt=10;mr=10;mb=10;ml=10;bt=5;br=5;bb=5;bl=5#305,-5,110,60(dir=r;bs=c;pos=r;h=10#5,5,100,10)(dir=r;bs=c;pos=a;w=20;h=20;ir=0;ib=10#85,25,20,20))",
    ),
    (
      "block_root_shrink_to_fit_excludes_margin__border_box_ltr", "1|100,M|(d=b;pos=r;ml=20#20,0,80,30(pos=r;tx=2.2.2.2.2.2.2.2.2.2#0,0,80,30))",
    ),
    (
      "block_root_shrink_to_fit_excludes_margin__border_box_rtl", "1|100,M|(d=b;dir=r;pos=r;ml=20#20,0,80,30(dir=r;pos=r;tx=2.2.2.2.2.2.2.2.2.2#0,0,80,30))",
    ),
    (
      "block_root_shrink_to_fit_excludes_margin__content_box_ltr", "1|100,M|(d=b;bs=c;pos=r;ml=20#20,0,80,30(bs=c;pos=r;tx=2.2.2.2.2.2.2.2.2.2#0,0,80,30))",
    ),
    (
      "block_root_shrink_to_fit_excludes_margin__content_box_rtl", "1|100,M|(d=b;dir=r;bs=c;pos=r;ml=20#20,0,80,30(dir=r;bs=c;pos=r;tx=2.2.2.2.2.2.2.2.2.2#0,0,80,30))",
    ),
    (
      "block_scrollbar_rtl__border_box_ltr", "1|M,M|(d=b;dir=r;oy=s;sb=15;pos=a;w=100;h=100#0,0,100,100,0,100(pos=r;h=200#15,0,85,200))",
    ),
    (
      "block_scrollbar_rtl__border_box_rtl", "1|M,M|(d=b;dir=r;oy=s;sb=15;pos=a;w=100;h=100#0,0,100,100,0,100(dir=r;pos=r;h=200#15,0,85,200))",
    ),
    (
      "block_scrollbar_rtl__content_box_ltr", "1|M,M|(d=b;dir=r;bs=c;oy=s;sb=15;pos=a;w=100;h=100#0,0,100,100,0,100(bs=c;pos=r;h=200#15,0,85,200))",
    ),
    (
      "block_scrollbar_rtl__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;oy=s;sb=15;pos=a;w=100;h=100#0,0,100,100,0,100(dir=r;bs=c;pos=r;h=200#15,0,85,200))",
    ),
    (
      "block_text_align_center_rtl__border_box_ltr", "1|M,M|(d=b;dir=r;pos=a;w=200;ta=c#0,0,200,50(pos=r;w=100;h=50#50,0,100,50))",
    ),
    (
      "block_text_align_center_rtl__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=200;ta=c#0,0,200,50(dir=r;pos=r;w=100;h=50#50,0,100,50))",
    ),
    (
      "block_text_align_center_rtl__content_box_ltr", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=200;ta=c#0,0,200,50(bs=c;pos=r;w=100;h=50#50,0,100,50))",
    ),
    (
      "block_text_align_center_rtl__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=200;ta=c#0,0,200,50(dir=r;bs=c;pos=r;w=100;h=50#50,0,100,50))",
    ),
    (
      "block_width_keywords__border_box_ltr", "1|M,M|(d=b;pos=a;w=120#0,0,120,50(pos=r;w=st;tx=2.2#0,0,120,10)(pos=r;w=fc;tx=2.2#0,10,40,10)(pos=r;w=mn;tx=2.2#0,20,20,20)(pos=r;w=mx;tx=2.2#0,40,40,10))",
    ),
    (
      "block_width_keywords__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=120#0,0,120,50(dir=r;pos=r;w=st;tx=2.2#0,0,120,10)(dir=r;pos=r;w=fc;tx=2.2#80,10,40,10)(dir=r;pos=r;w=mn;tx=2.2#100,20,20,20)(dir=r;pos=r;w=mx;tx=2.2#80,40,40,10))",
    ),
    (
      "block_width_keywords__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=120#0,0,120,50(bs=c;pos=r;w=st;tx=2.2#0,0,120,10)(bs=c;pos=r;w=fc;tx=2.2#0,10,40,10)(bs=c;pos=r;w=mn;tx=2.2#0,20,20,20)(bs=c;pos=r;w=mx;tx=2.2#0,40,40,10))",
    ),
    (
      "block_width_keywords__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=120#0,0,120,50(dir=r;bs=c;pos=r;w=st;tx=2.2#0,0,120,10)(dir=r;bs=c;pos=r;w=fc;tx=2.2#80,10,40,10)(dir=r;bs=c;pos=r;w=mn;tx=2.2#100,20,20,20)(dir=r;bs=c;pos=r;w=mx;tx=2.2#80,40,40,10))",
    ),
  ])
}

///|
test "gentest/block/part_grid" {
  run_gentest_suite([
    (
      "block_absolute_shrink_to_fit_excludes_margin__border_box_ltr", "1|M,M|(d=b;pos=a#0,0,100,400(d=b;pos=r;w=100;h=100#0,0,100,100(pos=a;ml=20;tx=2.2.2.2.2.2.2.2.2.2#20,0,80,30))(d=b;pos=r;w=100;h=100#0,100,100,100(pos=a;ml=20;fw=w#20,0,80,30(pos=r;w=20;h=10;fs=0#0,0,20,10)(pos=r;w=20;h=10;fs=0#20,0,20,10)(pos=r;w=20;h=10;fs=0#40,0,20,10)(pos=r;w=20;h=10;fs=0#60,0,20,10)(pos=r;w=20;h=10;fs=0#0,10,20,10)(pos=r;w=20;h=10;fs=0#20,10,20,10)(pos=r;w=20;h=10;fs=0#40,10,20,10)(pos=r;w=20;h=10;fs=0#60,10,20,10)(pos=r;w=20;h=10;fs=0#0,20,20,10)(pos=r;w=20;h=10;fs=0#20,20,20,10)))(d=b;pos=r;w=100;h=100#0,200,100,100(d=b;pos=a;ml=20#20,0,80,30(pos=r;tx=2.2.2.2.2.2.2.2.2.2#0,0,80,30)))(d=b;pos=r;w=100;h=100#0,300,100,100(d=g;pos=a;ml=20#20,0,80,30(pos=r;tx=2.2.2.2.2.2.2.2.2.2#0,0,80,30))))",
    ),
    (
      "block_absolute_shrink_to_fit_excludes_margin__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a#0,0,100,400(d=b;dir=r;pos=r;w=100;h=100#0,0,100,100(dir=r;pos=a;ml=20;tx=2.2.2.2.2.2.2.2.2.2#20,0,80,30))(d=b;dir=r;pos=r;w=100;h=100#0,100,100,100(dir=r;pos=a;ml=20;fw=w#20,0,80,30(dir=r;pos=r;w=20;h=10;fs=0#60,0,20,10)(dir=r;pos=r;w=20;h=10;fs=0#40,0,20,10)(dir=r;pos=r;w=20;h=10;fs=0#20,0,20,10)(dir=r;pos=r;w=20;h=10;fs=0#0,0,20,10)(dir=r;pos=r;w=20;h=10;fs=0#60,10,20,10)(dir=r;pos=r;w=20;h=10;fs=0#40,10,20,10)(dir=r;pos=r;w=20;h=10;fs=0#20,10,20,10)(dir=r;pos=r;w=20;h=10;fs=0#0,10,20,10)(dir=r;pos=r;w=20;h=10;fs=0#60,20,20,10)(dir=r;pos=r;w=20;h=10;fs=0#40,20,20,10)))(d=b;dir=r;pos=r;w=100;h=100#0,200,100,100(d=b;dir=r;pos=a;ml=20#20,0,80,30(dir=r;pos=r;tx=2.2.2.2.2.2.2.2.2.2#0,0,80,30)))(d=b;dir=r;pos=r;w=100;h=100#0,300,100,100(d=g;dir=r;pos=a;ml=20#20,0,80,30(dir=r;pos=r;tx=2.2.2.2.2.2.2.2.2.2#0,0,80,30))))",
    ),
    (
      "block_absolute_shrink_to_fit_excludes_margin__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a#0,0,100,400(d=b;bs=c;pos=r;w=100;h=100#0,0,100,100(bs=c;pos=a;ml=20;tx=2.2.2.2.2.2.2.2.2.2#20,0,80,30))(d=b;bs=c;pos=r;w=100;h=100#0,100,100,100(bs=c;pos=a;ml=20;fw=w#20,0,80,30(bs=c;pos=r;w=20;h=10;fs=0#0,0,20,10)(bs=c;pos=r;w=20;h=10;fs=0#20,0,20,10)(bs=c;pos=r;w=20;h=10;fs=0#40,0,20,10)(bs=c;pos=r;w=20;h=10;fs=0#60,0,20,10)(bs=c;pos=r;w=20;h=10;fs=0#0,10,20,10)(bs=c;pos=r;w=20;h=10;fs=0#20,10,20,10)(bs=c;pos=r;w=20;h=10;fs=0#40,10,20,10)(bs=c;pos=r;w=20;h=10;fs=0#60,10,20,10)(bs=c;pos=r;w=20;h=10;fs=0#0,20,20,10)(bs=c;pos=r;w=20;h=10;fs=0#20,20,20,10)))(d=b;bs=c;pos=r;w=100;h=100#0,200,100,100(d=b;bs=c;pos=a;ml=20#20,0,80,30(bs=c;pos=r;tx=2.2.2.2.2.2.2.2.2.2#0,0,80,30)))(d=b;bs=c;pos=r;w=100;h=100#0,300,100,100(d=g;bs=c;pos=a;ml=20#20,0,80,30(bs=c;pos=r;tx=2.2.2.2.2.2.2.2.2.2#0,0,80,30))))",
    ),
    (
      "block_absolute_shrink_to_fit_excludes_margin__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a#0,0,100,400(d=b;dir=r;bs=c;pos=r;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=a;ml=20;tx=2.2.2.2.2.2.2.2.2.2#20,0,80,30))(d=b;dir=r;bs=c;pos=r;w=100;h=100#0,100,100,100(dir=r;bs=c;pos=a;ml=20;fw=w#20,0,80,30(dir=r;bs=c;pos=r;w=20;h=10;fs=0#60,0,20,10)(dir=r;bs=c;pos=r;w=20;h=10;fs=0#40,0,20,10)(dir=r;bs=c;pos=r;w=20;h=10;fs=0#20,0,20,10)(dir=r;bs=c;pos=r;w=20;h=10;fs=0#0,0,20,10)(dir=r;bs=c;pos=r;w=20;h=10;fs=0#60,10,20,10)(dir=r;bs=c;pos=r;w=20;h=10;fs=0#40,10,20,10)(dir=r;bs=c;pos=r;w=20;h=10;fs=0#20,10,20,10)(dir=r;bs=c;pos=r;w=20;h=10;fs=0#0,10,20,10)(dir=r;bs=c;pos=r;w=20;h=10;fs=0#60,20,20,10)(dir=r;bs=c;pos=r;w=20;h=10;fs=0#40,20,20,10)))(d=b;dir=r;bs=c;pos=r;w=100;h=100#0,200,100,100(d=b;dir=r;bs=c;pos=a;ml=20#20,0,80,30(dir=r;bs=c;pos=r;tx=2.2.2.2.2.2.2.2.2.2#0,0,80,30)))(d=b;dir=r;bs=c;pos=r;w=100;h=100#0,300,100,100(d=g;dir=r;bs=c;pos=a;ml=20#20,0,80,30(dir=r;bs=c;pos=r;tx=2.2.2.2.2.2.2.2.2.2#0,0,80,30))))",
    ),
    (
      "block_container_baseline_ignores_relative_offset__border_box_ltr", "1|M,M|(pos=a;w=200;h=100;ai=b#0,0,200,100(d=b;pos=r;w=100;h=50#0,0,100,50(d=g;pos=r;w=30;h=30;it=7#0,7,30,30(pos=r;w=30;h=20#0,0,30,20)))(pos=r;w=10;h=10#100,10,10,10))",
    ),
    (
      "block_container_baseline_ignores_relative_offset__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=100;ai=b#0,0,200,100(d=b;dir=r;pos=r;w=100;h=50#100,0,100,50(d=g;dir=r;pos=r;w=30;h=30;it=7#70,7,30,30(dir=r;pos=r;w=30;h=20#0,0,30,20)))(dir=r;pos=r;w=10;h=10#90,10,10,10))",
    ),
    (
      "block_container_baseline_ignores_relative_offset__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=100;ai=b#0,0,200,100(d=b;bs=c;pos=r;w=100;h=50#0,0,100,50(d=g;bs=c;pos=r;w=30;h=30;it=7#0,7,30,30(bs=c;pos=r;w=30;h=20#0,0,30,20)))(bs=c;pos=r;w=10;h=10#100,10,10,10))",
    ),
    (
      "block_container_baseline_ignores_relative_offset__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=100;ai=b#0,0,200,100(d=b;dir=r;bs=c;pos=r;w=100;h=50#100,0,100,50(d=g;dir=r;bs=c;pos=r;w=30;h=30;it=7#70,7,30,30(dir=r;bs=c;pos=r;w=30;h=20#0,0,30,20)))(dir=r;bs=c;pos=r;w=10;h=10#90,10,10,10))",
    ),
  ])
}
