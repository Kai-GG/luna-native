// Generated from upstream Taffy XML Gentest fixtures (Flexbox, MIT License).

///|
test "gentest/flex/part_1" {
  run_gentest_suite([
    (
      "absolute_aspect_ratio_aspect_ratio_overrides_height_of_full_inset__border_box_ltr",
      "1|M,M|(pos=a;w=400;h=300#0,0,400,300(pos=a;it=5%;ir=5%;ib=5%;il=5%;ar=3#20,15,360,120))",
    ),
    (
      "absolute_aspect_ratio_aspect_ratio_overrides_height_of_full_inset__border_box_rtl",
      "1|M,M|(dir=r;pos=a;w=400;h=300#0,0,400,300(dir=r;pos=a;it=5%;ir=5%;ib=5%;il=5%;ar=3#20,15,360,120))",
    ),
    (
      "absolute_aspect_ratio_aspect_ratio_overrides_height_of_full_inset__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=400;h=300#0,0,400,300(bs=c;pos=a;it=5%;ir=5%;ib=5%;il=5%;ar=3#20,15,360,120))",
    ),
    (
      "absolute_aspect_ratio_aspect_ratio_overrides_height_of_full_inset__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=400;h=300#0,0,400,300(dir=r;bs=c;pos=a;it=5%;ir=5%;ib=5%;il=5%;ar=3#20,15,360,120))",
    ),
    (
      "absolute_aspect_ratio_fill_height__border_box_ltr", "1|M,M|(pos=a;w=400;h=300#0,0,400,300(pos=a;w=50%;it=5%;il=5%;ar=3#20,15,200,67))",
    ),
    (
      "absolute_aspect_ratio_fill_height__border_box_rtl", "1|M,M|(dir=r;pos=a;w=400;h=300#0,0,400,300(dir=r;pos=a;w=50%;it=5%;il=5%;ar=3#20,15,200,67))",
    ),
    (
      "absolute_aspect_ratio_fill_height__content_box_ltr", "1|M,M|(bs=c;pos=a;w=400;h=300#0,0,400,300(bs=c;pos=a;w=50%;it=5%;il=5%;ar=3#20,15,200,67))",
    ),
    (
      "absolute_aspect_ratio_fill_height__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=400;h=300#0,0,400,300(dir=r;bs=c;pos=a;w=50%;it=5%;il=5%;ar=3#20,15,200,67))",
    ),
    (
      "absolute_aspect_ratio_fill_height_from_inset__border_box_ltr", "1|M,M|(pos=a;w=400;h=300#0,0,400,300(pos=a;it=5%;ir=10%;il=10%;ar=3#40,15,320,107))",
    ),
    (
      "absolute_aspect_ratio_fill_height_from_inset__border_box_rtl", "1|M,M|(dir=r;pos=a;w=400;h=300#0,0,400,300(dir=r;pos=a;it=5%;ir=10%;il=10%;ar=3#40,15,320,107))",
    ),
    (
      "absolute_aspect_ratio_fill_height_from_inset__content_box_ltr", "1|M,M|(bs=c;pos=a;w=400;h=300#0,0,400,300(bs=c;pos=a;it=5%;ir=10%;il=10%;ar=3#40,15,320,107))",
    ),
    (
      "absolute_aspect_ratio_fill_height_from_inset__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=400;h=300#0,0,400,300(dir=r;bs=c;pos=a;it=5%;ir=10%;il=10%;ar=3#40,15,320,107))",
    ),
    (
      "absolute_aspect_ratio_fill_max_height__border_box_ltr", "1|M,M|(pos=a;w=400;h=300#0,0,400,300(pos=a;xw=50;ar=3;tx=4.4.4.4.4.4.4.4.4#0,0,50,17))",
    ),
    (
      "absolute_aspect_ratio_fill_max_height__border_box_rtl", "1|M,M|(dir=r;pos=a;w=400;h=300#0,0,400,300(dir=r;pos=a;xw=50;ar=3;tx=4.4.4.4.4.4.4.4.4#350,0,50,17))",
    ),
    (
      "absolute_aspect_ratio_fill_max_height__content_box_ltr", "1|M,M|(bs=c;pos=a;w=400;h=300#0,0,400,300(bs=c;pos=a;xw=50;ar=3;tx=4.4.4.4.4.4.4.4.4#0,0,50,17))",
    ),
    (
      "absolute_aspect_ratio_fill_max_height__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=400;h=300#0,0,400,300(dir=r;bs=c;pos=a;xw=50;ar=3;tx=4.4.4.4.4.4.4.4.4#350,0,50,17))",
    ),
    (
      "absolute_aspect_ratio_fill_max_width__border_box_ltr", "1|M,M|(pos=a;w=400;h=300#0,0,400,300(pos=a;xh=50;ar=0.5;tx=4.4.4.4.4.4.4.4.4#0,0,25,50))",
    ),
    (
      "absolute_aspect_ratio_fill_max_width__border_box_rtl", "1|M,M|(dir=r;pos=a;w=400;h=300#0,0,400,300(dir=r;pos=a;xh=50;ar=0.5;tx=4.4.4.4.4.4.4.4.4#375,0,25,50))",
    ),
    (
      "absolute_aspect_ratio_fill_max_width__content_box_ltr", "1|M,M|(bs=c;pos=a;w=400;h=300#0,0,400,300(bs=c;pos=a;xh=50;ar=0.5;tx=4.4.4.4.4.4.4.4.4#0,0,25,50))",
    ),
    (
      "absolute_aspect_ratio_fill_max_width__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=400;h=300#0,0,400,300(dir=r;bs=c;pos=a;xh=50;ar=0.5;tx=4.4.4.4.4.4.4.4.4#375,0,25,50))",
    ),
    (
      "absolute_aspect_ratio_fill_min_height__border_box_ltr", "1|M,M|(pos=a;w=400;h=300#0,0,400,300(pos=a;mw=50;ar=3#0,0,50,17))",
    ),
    (
      "absolute_aspect_ratio_fill_min_height__border_box_rtl", "1|M,M|(dir=r;pos=a;w=400;h=300#0,0,400,300(dir=r;pos=a;mw=50;ar=3#350,0,50,17))",
    ),
    (
      "absolute_aspect_ratio_fill_min_height__content_box_ltr", "1|M,M|(bs=c;pos=a;w=400;h=300#0,0,400,300(bs=c;pos=a;mw=50;ar=3#0,0,50,17))",
    ),
    (
      "absolute_aspect_ratio_fill_min_height__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=400;h=300#0,0,400,300(dir=r;bs=c;pos=a;mw=50;ar=3#350,0,50,17))",
    ),
    (
      "absolute_aspect_ratio_fill_min_width__border_box_ltr", "1|M,M|(pos=a;w=400;h=300#0,0,400,300(pos=a;mh=50;ar=0.5#0,0,25,50))",
    ),
    (
      "absolute_aspect_ratio_fill_min_width__border_box_rtl", "1|M,M|(dir=r;pos=a;w=400;h=300#0,0,400,300(dir=r;pos=a;mh=50;ar=0.5#375,0,25,50))",
    ),
    (
      "absolute_aspect_ratio_fill_min_width__content_box_ltr", "1|M,M|(bs=c;pos=a;w=400;h=300#0,0,400,300(bs=c;pos=a;mh=50;ar=0.5#0,0,25,50))",
    ),
    (
      "absolute_aspect_ratio_fill_min_width__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=400;h=300#0,0,400,300(dir=r;bs=c;pos=a;mh=50;ar=0.5#375,0,25,50))",
    ),
    (
      "absolute_aspect_ratio_fill_width__border_box_ltr", "1|M,M|(pos=a;w=400;h=300#0,0,400,300(pos=a;h=20%;it=5%;il=5%;ar=3#20,15,180,60))",
    ),
    (
      "absolute_aspect_ratio_fill_width__border_box_rtl", "1|M,M|(dir=r;pos=a;w=400;h=300#0,0,400,300(dir=r;pos=a;h=20%;it=5%;il=5%;ar=3#20,15,180,60))",
    ),
    (
      "absolute_aspect_ratio_fill_width__content_box_ltr", "1|M,M|(bs=c;pos=a;w=400;h=300#0,0,400,300(bs=c;pos=a;h=20%;it=5%;il=5%;ar=3#20,15,180,60))",
    ),
    (
      "absolute_aspect_ratio_fill_width__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=400;h=300#0,0,400,300(dir=r;bs=c;pos=a;h=20%;it=5%;il=5%;ar=3#20,15,180,60))",
    ),
    (
      "absolute_aspect_ratio_fill_width_from_inset__border_box_ltr", "1|M,M|(pos=a;w=400;h=300#0,0,400,300(pos=a;it=30%;ib=50%;ar=3#0,90,180,60))",
    ),
    (
      "absolute_aspect_ratio_fill_width_from_inset__border_box_rtl", "1|M,M|(dir=r;pos=a;w=400;h=300#0,0,400,300(dir=r;pos=a;it=30%;ib=50%;ar=3#220,90,180,60))",
    ),
    (
      "absolute_aspect_ratio_fill_width_from_inset__content_box_ltr", "1|M,M|(bs=c;pos=a;w=400;h=300#0,0,400,300(bs=c;pos=a;it=30%;ib=50%;ar=3#0,90,180,60))",
    ),
    (
      "absolute_aspect_ratio_fill_width_from_inset__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=400;h=300#0,0,400,300(dir=r;bs=c;pos=a;it=30%;ib=50%;ar=3#220,90,180,60))",
    ),
    (
      "absolute_aspect_ratio_height_overrides_inset__border_box_ltr", "1|M,M|(pos=a;w=400;h=300#0,0,400,300(pos=a;h=10%;it=30%;ib=50%;ar=3#0,90,90,30))",
    ),
    (
      "absolute_aspect_ratio_height_overrides_inset__border_box_rtl", "1|M,M|(dir=r;pos=a;w=400;h=300#0,0,400,300(dir=r;pos=a;h=10%;it=30%;ib=50%;ar=3#310,90,90,30))",
    ),
    (
      "absolute_aspect_ratio_height_overrides_inset__content_box_ltr", "1|M,M|(bs=c;pos=a;w=400;h=300#0,0,400,300(bs=c;pos=a;h=10%;it=30%;ib=50%;ar=3#0,90,90,30))",
    ),
    (
      "absolute_aspect_ratio_height_overrides_inset__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=400;h=300#0,0,400,300(dir=r;bs=c;pos=a;h=10%;it=30%;ib=50%;ar=3#310,90,90,30))",
    ),
    (
      "absolute_aspect_ratio_width_overrides_inset__border_box_ltr", "1|M,M|(pos=a;w=400;h=300#0,0,400,300(pos=a;w=40%;it=5%;ir=10%;il=10%;ar=3#40,15,160,53))",
    ),
    (
      "absolute_aspect_ratio_width_overrides_inset__border_box_rtl", "1|M,M|(dir=r;pos=a;w=400;h=300#0,0,400,300(dir=r;pos=a;w=40%;it=5%;ir=10%;il=10%;ar=3#200,15,160,53))",
    ),
    (
      "absolute_aspect_ratio_width_overrides_inset__content_box_ltr", "1|M,M|(bs=c;pos=a;w=400;h=300#0,0,400,300(bs=c;pos=a;w=40%;it=5%;ir=10%;il=10%;ar=3#40,15,160,53))",
    ),
    (
      "absolute_aspect_ratio_width_overrides_inset__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=400;h=300#0,0,400,300(dir=r;bs=c;pos=a;w=40%;it=5%;ir=10%;il=10%;ar=3#200,15,160,53))",
    ),
    (
      "absolute_child_with_cross_margin__border_box_ltr", "1|M,M|(pos=a;mw=311;mh=0;xw=311;xh=36893500000000000000;jc=sb#0,0,311,27(pos=r;w=28;h=27;ac=st#0,0,28,27)(pos=a;w=100%;h=15;mt=4;ac=st#0,4,311,15)(pos=r;w=25;h=27;ac=st#286,0,25,27))",
    ),
    (
      "absolute_child_with_cross_margin__border_box_rtl", "1|M,M|(dir=r;pos=a;mw=311;mh=0;xw=311;xh=36893500000000000000;jc=sb#0,0,311,27(dir=r;pos=r;w=28;h=27;ac=st#283,0,28,27)(dir=r;pos=a;w=100%;h=15;mt=4;ac=st#0,4,311,15)(dir=r;pos=r;w=25;h=27;ac=st#0,0,25,27))",
    ),
    (
      "absolute_child_with_cross_margin__content_box_ltr", "1|M,M|(bs=c;pos=a;mw=311;mh=0;xw=311;xh=36893500000000000000;jc=sb#0,0,311,27(bs=c;pos=r;w=28;h=27;ac=st#0,0,28,27)(bs=c;pos=a;w=100%;h=15;mt=4;ac=st#0,4,311,15)(bs=c;pos=r;w=25;h=27;ac=st#286,0,25,27))",
    ),
    (
      "absolute_child_with_cross_margin__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;mw=311;mh=0;xw=311;xh=36893500000000000000;jc=sb#0,0,311,27(dir=r;bs=c;pos=r;w=28;h=27;ac=st#283,0,28,27)(dir=r;bs=c;pos=a;w=100%;h=15;mt=4;ac=st#0,4,311,15)(dir=r;bs=c;pos=r;w=25;h=27;ac=st#0,0,25,27))",
    ),
    (
      "absolute_child_with_main_margin__border_box_ltr", "1|M,M|(pos=a;w=20;h=37#0,0,20,37(pos=a;w=9;h=9;ml=7#7,0,9,9))",
    ),
    (
      "absolute_child_with_main_margin__border_box_rtl", "1|M,M|(dir=r;pos=a;w=20;h=37#0,0,20,37(dir=r;pos=a;w=9;h=9;ml=7#11,0,9,9))",
    ),
    (
      "absolute_child_with_main_margin__content_box_ltr", "1|M,M|(bs=c;pos=a;w=20;h=37#0,0,20,37(bs=c;pos=a;w=9;h=9;ml=7#7,0,9,9))",
    ),
    (
      "absolute_child_with_main_margin__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=20;h=37#0,0,20,37(dir=r;bs=c;pos=a;w=9;h=9;ml=7#11,0,9,9))",
    ),
    (
      "absolute_child_with_max_height__border_box_ltr", "1|M,M|(pos=a;w=100;h=200;fd=c#0,0,100,200(pos=a;xh=100;ib=20;fd=c#0,150,100,30(pos=r;w=100;h=30#0,0,100,30)))",
    ),
    (
      "absolute_child_with_max_height__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=200;fd=c#0,0,100,200(dir=r;pos=a;xh=100;ib=20;fd=c#0,150,100,30(dir=r;pos=r;w=100;h=30#0,0,100,30)))",
    ),
    (
      "absolute_child_with_max_height__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=200;fd=c#0,0,100,200(bs=c;pos=a;xh=100;ib=20;fd=c#0,150,100,30(bs=c;pos=r;w=100;h=30#0,0,100,30)))",
    ),
    (
      "absolute_child_with_max_height__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=200;fd=c#0,0,100,200(dir=r;bs=c;pos=a;xh=100;ib=20;fd=c#0,150,100,30(dir=r;bs=c;pos=r;w=100;h=30#0,0,100,30)))",
    ),
    (
      "absolute_child_with_max_height_larger_shrinkable_grandchild__border_box_ltr",
      "1|M,M|(pos=a;w=100;h=200;fd=c#0,0,100,200(pos=a;xh=100;ib=20;fd=c#0,80,100,100(pos=r;w=100;fb=150#0,0,100,100)))",
    ),
    (
      "absolute_child_with_max_height_larger_shrinkable_grandchild__border_box_rtl",
      "1|M,M|(dir=r;pos=a;w=100;h=200;fd=c#0,0,100,200(dir=r;pos=a;xh=100;ib=20;fd=c#0,80,100,100(dir=r;pos=r;w=100;fb=150#0,0,100,100)))",
    ),
    (
      "absolute_child_with_max_height_larger_shrinkable_grandchild__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=100;h=200;fd=c#0,0,100,200(bs=c;pos=a;xh=100;ib=20;fd=c#0,80,100,100(bs=c;pos=r;w=100;fb=150#0,0,100,100)))",
    ),
    (
      "absolute_child_with_max_height_larger_shrinkable_grandchild__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=100;h=200;fd=c#0,0,100,200(dir=r;bs=c;pos=a;xh=100;ib=20;fd=c#0,80,100,100(dir=r;bs=c;pos=r;w=100;fb=150#0,0,100,100)))",
    ),
    (
      "absolute_correct_cross_child_size_with_percentage__border_box_ltr", "1|M,M|(pos=r;w=300;h=110#0,0,300,110(pos=a;it=40;il=50;fd=c#50,40,200,30(pos=r;w=200;h=10#0,0,200,10)(pos=r;w=100%;h=10#0,10,200,10)(pos=r;w=100%;h=10#0,20,200,10(pos=r;w=10;h=10#0,0,10,10))))",
    ),
    (
      "absolute_correct_cross_child_size_with_percentage__border_box_rtl", "1|M,M|(dir=r;pos=r;w=300;h=110#0,0,300,110(dir=r;pos=a;it=40;il=50;fd=c#50,40,200,30(dir=r;pos=r;w=200;h=10#0,0,200,10)(dir=r;pos=r;w=100%;h=10#0,10,200,10)(dir=r;pos=r;w=100%;h=10#0,20,200,10(dir=r;pos=r;w=10;h=10#190,0,10,10))))",
    ),
    (
      "absolute_correct_cross_child_size_with_percentage__content_box_ltr", "1|M,M|(bs=c;pos=r;w=300;h=110#0,0,300,110(bs=c;pos=a;it=40;il=50;fd=c#50,40,200,30(bs=c;pos=r;w=200;h=10#0,0,200,10)(bs=c;pos=r;w=100%;h=10#0,10,200,10)(bs=c;pos=r;w=100%;h=10#0,20,200,10(bs=c;pos=r;w=10;h=10#0,0,10,10))))",
    ),
    (
      "absolute_correct_cross_child_size_with_percentage__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=r;w=300;h=110#0,0,300,110(dir=r;bs=c;pos=a;it=40;il=50;fd=c#50,40,200,30(dir=r;bs=c;pos=r;w=200;h=10#0,0,200,10)(dir=r;bs=c;pos=r;w=100%;h=10#0,10,200,10)(dir=r;bs=c;pos=r;w=100%;h=10#0,20,200,10(dir=r;bs=c;pos=r;w=10;h=10#190,0,10,10))))",
    ),
    (
      "absolute_layout_align_items_and_justify_content_center__border_box_ltr", "1|M,M|(pos=a;w=110;h=100;ai=c;jc=c#0,0,110,100(pos=a;w=60;h=40#25,30,60,40))",
    ),
    (
      "absolute_layout_align_items_and_justify_content_center__border_box_rtl", "1|M,M|(dir=r;pos=a;w=110;h=100;ai=c;jc=c#0,0,110,100(dir=r;pos=a;w=60;h=40#25,30,60,40))",
    ),
    (
      "absolute_layout_align_items_and_justify_content_center__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=110;h=100;ai=c;jc=c#0,0,110,100(bs=c;pos=a;w=60;h=40#25,30,60,40))",
    ),
    (
      "absolute_layout_align_items_and_justify_content_center__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=110;h=100;ai=c;jc=c#0,0,110,100(dir=r;bs=c;pos=a;w=60;h=40#25,30,60,40))",
    ),
    (
      "absolute_layout_align_items_and_justify_content_center_and_bottom_position__border_box_ltr",
      "1|M,M|(pos=a;w=110;h=100;ai=c;jc=c#0,0,110,100(pos=a;w=60;h=40;ib=10#25,50,60,40))",
    ),
    (
      "absolute_layout_align_items_and_justify_content_center_and_bottom_position__border_box_rtl",
      "1|M,M|(dir=r;pos=a;w=110;h=100;ai=c;jc=c#0,0,110,100(dir=r;pos=a;w=60;h=40;ib=10#25,50,60,40))",
    ),
    (
      "absolute_layout_align_items_and_justify_content_center_and_bottom_position__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=110;h=100;ai=c;jc=c#0,0,110,100(bs=c;pos=a;w=60;h=40;ib=10#25,50,60,40))",
    ),
    (
      "absolute_layout_align_items_and_justify_content_center_and_bottom_position__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=110;h=100;ai=c;jc=c#0,0,110,100(dir=r;bs=c;pos=a;w=60;h=40;ib=10#25,50,60,40))",
    ),
    (
      "absolute_layout_align_items_and_justify_content_center_and_left_position__border_box_ltr",
      "1|M,M|(pos=a;w=110;h=100;ai=c;jc=c#0,0,110,100(pos=a;w=60;h=40;il=5#5,30,60,40))",
    ),
    (
      "absolute_layout_align_items_and_justify_content_center_and_left_position__border_box_rtl",
      "1|M,M|(dir=r;pos=a;w=110;h=100;ai=c;jc=c#0,0,110,100(dir=r;pos=a;w=60;h=40;il=5#5,30,60,40))",
    ),
    (
      "absolute_layout_align_items_and_justify_content_center_and_left_position__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=110;h=100;ai=c;jc=c#0,0,110,100(bs=c;pos=a;w=60;h=40;il=5#5,30,60,40))",
    ),
    (
      "absolute_layout_align_items_and_justify_content_center_and_left_position__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=110;h=100;ai=c;jc=c#0,0,110,100(dir=r;bs=c;pos=a;w=60;h=40;il=5#5,30,60,40))",
    ),
    (
      "absolute_layout_align_items_and_justify_content_center_and_right_position__border_box_ltr",
      "1|M,M|(pos=a;w=110;h=100;ai=c;jc=c#0,0,110,100(pos=a;w=60;h=40;ir=5#45,30,60,40))",
    ),
    (
      "absolute_layout_align_items_and_justify_content_center_and_right_position__border_box_rtl",
      "1|M,M|(dir=r;pos=a;w=110;h=100;ai=c;jc=c#0,0,110,100(dir=r;pos=a;w=60;h=40;ir=5#45,30,60,40))",
    ),
    (
      "absolute_layout_align_items_and_justify_content_center_and_right_position__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=110;h=100;ai=c;jc=c#0,0,110,100(bs=c;pos=a;w=60;h=40;ir=5#45,30,60,40))",
    ),
    (
      "absolute_layout_align_items_and_justify_content_center_and_right_position__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=110;h=100;ai=c;jc=c#0,0,110,100(dir=r;bs=c;pos=a;w=60;h=40;ir=5#45,30,60,40))",
    ),
    (
      "absolute_layout_align_items_and_justify_content_center_and_top_position__border_box_ltr",
      "1|M,M|(pos=a;w=110;h=100;ai=c;jc=c#0,0,110,100(pos=a;w=60;h=40;it=10#25,10,60,40))",
    ),
    (
      "absolute_layout_align_items_and_justify_content_center_and_top_position__border_box_rtl",
      "1|M,M|(dir=r;pos=a;w=110;h=100;ai=c;jc=c#0,0,110,100(dir=r;pos=a;w=60;h=40;it=10#25,10,60,40))",
    ),
    (
      "absolute_layout_align_items_and_justify_content_center_and_top_position__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=110;h=100;ai=c;jc=c#0,0,110,100(bs=c;pos=a;w=60;h=40;it=10#25,10,60,40))",
    ),
    (
      "absolute_layout_align_items_and_justify_content_center_and_top_position__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=110;h=100;ai=c;jc=c#0,0,110,100(dir=r;bs=c;pos=a;w=60;h=40;it=10#25,10,60,40))",
    ),
    (
      "absolute_layout_align_items_and_justify_content_flex_end__border_box_ltr",
      "1|M,M|(pos=a;w=110;h=100;ai=fe;jc=fe#0,0,110,100(pos=a;w=60;h=40#50,60,60,40))",
    ),
    (
      "absolute_layout_align_items_and_justify_content_flex_end__border_box_rtl",
      "1|M,M|(dir=r;pos=a;w=110;h=100;ai=fe;jc=fe#0,0,110,100(dir=r;pos=a;w=60;h=40#0,60,60,40))",
    ),
    (
      "absolute_layout_align_items_and_justify_content_flex_end__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=110;h=100;ai=fe;jc=fe#0,0,110,100(bs=c;pos=a;w=60;h=40#50,60,60,40))",
    ),
    (
      "absolute_layout_align_items_and_justify_content_flex_end__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=110;h=100;ai=fe;jc=fe#0,0,110,100(dir=r;bs=c;pos=a;w=60;h=40#0,60,60,40))",
    ),
    (
      "absolute_layout_align_items_center__border_box_ltr", "1|M,M|(pos=a;w=110;h=100;ai=c#0,0,110,100(pos=a;w=60;h=40#0,30,60,40))",
    ),
    (
      "absolute_layout_align_items_center__border_box_rtl", "1|M,M|(dir=r;pos=a;w=110;h=100;ai=c#0,0,110,100(dir=r;pos=a;w=60;h=40#50,30,60,40))",
    ),
    (
      "absolute_layout_align_items_center__content_box_ltr", "1|M,M|(bs=c;pos=a;w=110;h=100;ai=c#0,0,110,100(bs=c;pos=a;w=60;h=40#0,30,60,40))",
    ),
    (
      "absolute_layout_align_items_center__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=110;h=100;ai=c#0,0,110,100(dir=r;bs=c;pos=a;w=60;h=40#50,30,60,40))",
    ),
    (
      "absolute_layout_align_items_center_on_child_only__border_box_ltr", "1|M,M|(pos=a;w=110;h=100#0,0,110,100(pos=a;w=60;h=40;as=c#0,30,60,40))",
    ),
    (
      "absolute_layout_align_items_center_on_child_only__border_box_rtl", "1|M,M|(dir=r;pos=a;w=110;h=100#0,0,110,100(dir=r;pos=a;w=60;h=40;as=c#50,30,60,40))",
    ),
    (
      "absolute_layout_align_items_center_on_child_only__content_box_ltr", "1|M,M|(bs=c;pos=a;w=110;h=100#0,0,110,100(bs=c;pos=a;w=60;h=40;as=c#0,30,60,40))",
    ),
    (
      "absolute_layout_align_items_center_on_child_only__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=110;h=100#0,0,110,100(dir=r;bs=c;pos=a;w=60;h=40;as=c#50,30,60,40))",
    ),
    (
      "absolute_layout_align_self_baseline_wrap_reverse__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;fw=wr#0,0,100,100(pos=a;w=20;h=20;as=b#0,0,20,20))",
    ),
    (
      "absolute_layout_align_self_baseline_wrap_reverse__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;fw=wr#0,0,100,100(dir=r;pos=a;w=20;h=20;as=b#80,0,20,20))",
    ),
    (
      "absolute_layout_align_self_baseline_wrap_reverse__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;fw=wr#0,0,100,100(bs=c;pos=a;w=20;h=20;as=b#0,0,20,20))",
    ),
    (
      "absolute_layout_align_self_baseline_wrap_reverse__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;fw=wr#0,0,100,100(dir=r;bs=c;pos=a;w=20;h=20;as=b#80,0,20,20))",
    ),
    (
      "absolute_layout_align_self_end_wrap_reverse__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;fw=wr#0,0,100,100(pos=a;w=20;h=20;as=e#0,80,20,20))",
    ),
    (
      "absolute_layout_align_self_end_wrap_reverse__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;fw=wr#0,0,100,100(dir=r;pos=a;w=20;h=20;as=e#80,80,20,20))",
    ),
    (
      "absolute_layout_align_self_end_wrap_reverse__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;fw=wr#0,0,100,100(bs=c;pos=a;w=20;h=20;as=e#0,80,20,20))",
    ),
    (
      "absolute_layout_align_self_end_wrap_reverse__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;fw=wr#0,0,100,100(dir=r;bs=c;pos=a;w=20;h=20;as=e#80,80,20,20))",
    ),
    (
      "absolute_layout_align_self_self_end_column_child_rtl__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;fd=c#0,0,100,100(dir=r;pos=a;w=20;h=20;as=se#0,0,20,20)(pos=a;w=20;h=20;as=se#80,0,20,20))",
    ),
    (
      "absolute_layout_align_self_self_end_column_child_rtl__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;fd=c#0,0,100,100(dir=r;pos=a;w=20;h=20;as=se#0,0,20,20)(pos=a;w=20;h=20;as=se#80,0,20,20))",
    ),
    (
      "absolute_layout_align_self_self_end_column_child_rtl__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;fd=c#0,0,100,100(dir=r;bs=c;pos=a;w=20;h=20;as=se#0,0,20,20)(bs=c;pos=a;w=20;h=20;as=se#80,0,20,20))",
    ),
    (
      "absolute_layout_align_self_self_end_column_child_rtl__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;fd=c#0,0,100,100(dir=r;bs=c;pos=a;w=20;h=20;as=se#0,0,20,20)(bs=c;pos=a;w=20;h=20;as=se#80,0,20,20))",
    ),
    (
      "absolute_layout_align_self_self_start_column_child_rtl__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;fd=c#0,0,100,100(dir=r;pos=a;w=20;h=20;as=ss#80,0,20,20)(pos=a;w=20;h=20;as=ss#0,0,20,20))",
    ),
    (
      "absolute_layout_align_self_self_start_column_child_rtl__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;fd=c#0,0,100,100(dir=r;pos=a;w=20;h=20;as=ss#80,0,20,20)(pos=a;w=20;h=20;as=ss#0,0,20,20))",
    ),
    (
      "absolute_layout_align_self_self_start_column_child_rtl__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=100;h=100;fd=c#0,0,100,100(dir=r;bs=c;pos=a;w=20;h=20;as=ss#80,0,20,20)(bs=c;pos=a;w=20;h=20;as=ss#0,0,20,20))",
    ),
    (
      "absolute_layout_align_self_self_start_column_child_rtl__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;fd=c#0,0,100,100(dir=r;bs=c;pos=a;w=20;h=20;as=ss#80,0,20,20)(bs=c;pos=a;w=20;h=20;as=ss#0,0,20,20))",
    ),
    (
      "absolute_layout_align_self_start_wrap_reverse__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;fw=wr#0,0,100,100(pos=a;w=20;h=20;as=s#0,0,20,20))",
    ),
    (
      "absolute_layout_align_self_start_wrap_reverse__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;fw=wr#0,0,100,100(dir=r;pos=a;w=20;h=20;as=s#80,0,20,20))",
    ),
    (
      "absolute_layout_align_self_start_wrap_reverse__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;fw=wr#0,0,100,100(bs=c;pos=a;w=20;h=20;as=s#0,0,20,20))",
    ),
    (
      "absolute_layout_align_self_start_wrap_reverse__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;fw=wr#0,0,100,100(dir=r;bs=c;pos=a;w=20;h=20;as=s#80,0,20,20))",
    ),
    (
      "absolute_layout_child_order__border_box_ltr", "1|M,M|(pos=a;w=110;h=100;ai=c;jc=c#0,0,110,100(pos=r;w=60;h=40#0,30,55,40)(pos=a;w=60;h=40#25,30,60,40)(pos=r;w=60;h=40#55,30,55,40))",
    ),
    (
      "absolute_layout_child_order__border_box_rtl", "1|M,M|(dir=r;pos=a;w=110;h=100;ai=c;jc=c#0,0,110,100(dir=r;pos=r;w=60;h=40#55,30,55,40)(dir=r;pos=a;w=60;h=40#25,30,60,40)(dir=r;pos=r;w=60;h=40#0,30,55,40))",
    ),
    (
      "absolute_layout_child_order__content_box_ltr", "1|M,M|(bs=c;pos=a;w=110;h=100;ai=c;jc=c#0,0,110,100(bs=c;pos=r;w=60;h=40#0,30,55,40)(bs=c;pos=a;w=60;h=40#25,30,60,40)(bs=c;pos=r;w=60;h=40#55,30,55,40))",
    ),
    (
      "absolute_layout_child_order__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=110;h=100;ai=c;jc=c#0,0,110,100(dir=r;bs=c;pos=r;w=60;h=40#55,30,55,40)(dir=r;bs=c;pos=a;w=60;h=40#25,30,60,40)(dir=r;bs=c;pos=r;w=60;h=40#0,30,55,40))",
    ),
    (
      "absolute_layout_in_row_reverse_container__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;fd=rr#0,0,100,100(pos=a;w=20;h=20#80,0,20,20))",
    ),
    (
      "absolute_layout_in_row_reverse_container__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;fd=rr#0,0,100,100(dir=r;pos=a;w=20;h=20#0,0,20,20))",
    ),
    (
      "absolute_layout_in_row_reverse_container__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;fd=rr#0,0,100,100(bs=c;pos=a;w=20;h=20#80,0,20,20))",
    ),
    (
      "absolute_layout_in_row_reverse_container__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;fd=rr#0,0,100,100(dir=r;bs=c;pos=a;w=20;h=20#0,0,20,20))",
    ),
    (
      "absolute_layout_in_wrap_reverse_column_container__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;fd=c;fw=wr#0,0,100,100(pos=a;w=20;h=20#80,0,20,20))",
    ),
    (
      "absolute_layout_in_wrap_reverse_column_container__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;fd=c;fw=wr#0,0,100,100(dir=r;pos=a;w=20;h=20#0,0,20,20))",
    ),
    (
      "absolute_layout_in_wrap_reverse_column_container__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;fd=c;fw=wr#0,0,100,100(bs=c;pos=a;w=20;h=20#80,0,20,20))",
    ),
    (
      "absolute_layout_in_wrap_reverse_column_container__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;fd=c;fw=wr#0,0,100,100(dir=r;bs=c;pos=a;w=20;h=20#0,0,20,20))",
    ),
    (
      "absolute_layout_in_wrap_reverse_column_container_flex_end__border_box_ltr",
      "1|M,M|(pos=a;w=100;h=100;fd=c;fw=wr#0,0,100,100(pos=a;w=20;h=20;as=fe#0,0,20,20))",
    ),
    (
      "absolute_layout_in_wrap_reverse_column_container_flex_end__border_box_rtl",
      "1|M,M|(dir=r;pos=a;w=100;h=100;fd=c;fw=wr#0,0,100,100(dir=r;pos=a;w=20;h=20;as=fe#80,0,20,20))",
    ),
    (
      "absolute_layout_in_wrap_reverse_column_container_flex_end__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=100;h=100;fd=c;fw=wr#0,0,100,100(bs=c;pos=a;w=20;h=20;as=fe#0,0,20,20))",
    ),
    (
      "absolute_layout_in_wrap_reverse_column_container_flex_end__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;fd=c;fw=wr#0,0,100,100(dir=r;bs=c;pos=a;w=20;h=20;as=fe#80,0,20,20))",
    ),
    (
      "absolute_layout_in_wrap_reverse_row_container__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;fw=wr#0,0,100,100(pos=a;w=20;h=20#0,80,20,20))",
    ),
    (
      "absolute_layout_in_wrap_reverse_row_container__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;fw=wr#0,0,100,100(dir=r;pos=a;w=20;h=20#80,80,20,20))",
    ),
    (
      "absolute_layout_in_wrap_reverse_row_container__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;fw=wr#0,0,100,100(bs=c;pos=a;w=20;h=20#0,80,20,20))",
    ),
    (
      "absolute_layout_in_wrap_reverse_row_container__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;fw=wr#0,0,100,100(dir=r;bs=c;pos=a;w=20;h=20#80,80,20,20))",
    ),
    (
      "absolute_layout_in_wrap_reverse_row_container_flex_end__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;fw=wr#0,0,100,100(pos=a;w=20;h=20;as=fe#0,0,20,20))",
    ),
    (
      "absolute_layout_in_wrap_reverse_row_container_flex_end__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;fw=wr#0,0,100,100(dir=r;pos=a;w=20;h=20;as=fe#80,0,20,20))",
    ),
    (
      "absolute_layout_in_wrap_reverse_row_container_flex_end__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=100;h=100;fw=wr#0,0,100,100(bs=c;pos=a;w=20;h=20;as=fe#0,0,20,20))",
    ),
    (
      "absolute_layout_in_wrap_reverse_row_container_flex_end__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;fw=wr#0,0,100,100(dir=r;bs=c;pos=a;w=20;h=20;as=fe#80,0,20,20))",
    ),
    (
      "absolute_layout_justify_content_center__border_box_ltr", "1|M,M|(pos=a;w=110;h=100;jc=c#0,0,110,100(pos=a;w=60;h=40#25,0,60,40))",
    ),
    (
      "absolute_layout_justify_content_center__border_box_rtl", "1|M,M|(dir=r;pos=a;w=110;h=100;jc=c#0,0,110,100(dir=r;pos=a;w=60;h=40#25,0,60,40))",
    ),
    (
      "absolute_layout_justify_content_center__content_box_ltr", "1|M,M|(bs=c;pos=a;w=110;h=100;jc=c#0,0,110,100(bs=c;pos=a;w=60;h=40#25,0,60,40))",
    ),
    (
      "absolute_layout_justify_content_center__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=110;h=100;jc=c#0,0,110,100(dir=r;bs=c;pos=a;w=60;h=40#25,0,60,40))",
    ),
    (
      "absolute_layout_justify_content_end_row_reverse__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;jc=e;fd=rr#0,0,100,100(pos=a;w=20;h=20#80,0,20,20))",
    ),
    (
      "absolute_layout_justify_content_end_row_reverse__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;jc=e;fd=rr#0,0,100,100(dir=r;pos=a;w=20;h=20#0,0,20,20))",
    ),
    (
      "absolute_layout_justify_content_end_row_reverse__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;jc=e;fd=rr#0,0,100,100(bs=c;pos=a;w=20;h=20#80,0,20,20))",
    ),
    (
      "absolute_layout_justify_content_end_row_reverse__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;jc=e;fd=rr#0,0,100,100(dir=r;bs=c;pos=a;w=20;h=20#0,0,20,20))",
    ),
    (
      "absolute_layout_justify_content_end_rtl__border_box_ltr", "1|M,M|(dir=r;pos=a;w=100;h=100;jc=e#0,0,100,100(pos=a;w=20;h=20#0,0,20,20))",
    ),
    (
      "absolute_layout_justify_content_end_rtl__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;jc=e#0,0,100,100(dir=r;pos=a;w=20;h=20#0,0,20,20))",
    ),
    (
      "absolute_layout_justify_content_end_rtl__content_box_ltr", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;jc=e#0,0,100,100(bs=c;pos=a;w=20;h=20#0,0,20,20))",
    ),
    (
      "absolute_layout_justify_content_end_rtl__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;jc=e#0,0,100,100(dir=r;bs=c;pos=a;w=20;h=20#0,0,20,20))",
    ),
    (
      "absolute_layout_justify_content_space_between_row_reverse__border_box_ltr",
      "1|M,M|(pos=a;w=100;h=100;jc=sb;fd=rr#0,0,100,100(pos=a;w=20;h=20#80,0,20,20))",
    ),
    (
      "absolute_layout_justify_content_space_between_row_reverse__border_box_rtl",
      "1|M,M|(dir=r;pos=a;w=100;h=100;jc=sb;fd=rr#0,0,100,100(dir=r;pos=a;w=20;h=20#0,0,20,20))",
    ),
    (
      "absolute_layout_justify_content_space_between_row_reverse__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=100;h=100;jc=sb;fd=rr#0,0,100,100(bs=c;pos=a;w=20;h=20#80,0,20,20))",
    ),
    (
      "absolute_layout_justify_content_space_between_row_reverse__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;jc=sb;fd=rr#0,0,100,100(dir=r;bs=c;pos=a;w=20;h=20#0,0,20,20))",
    ),
    (
      "absolute_layout_justify_content_start_row_reverse__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;jc=s;fd=rr#0,0,100,100(pos=a;w=20;h=20#0,0,20,20))",
    ),
    (
      "absolute_layout_justify_content_start_row_reverse__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;jc=s;fd=rr#0,0,100,100(dir=r;pos=a;w=20;h=20#80,0,20,20))",
    ),
    (
      "absolute_layout_justify_content_start_row_reverse__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;jc=s;fd=rr#0,0,100,100(bs=c;pos=a;w=20;h=20#0,0,20,20))",
    ),
    (
      "absolute_layout_justify_content_start_row_reverse__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;jc=s;fd=rr#0,0,100,100(dir=r;bs=c;pos=a;w=20;h=20#80,0,20,20))",
    ),
    (
      "absolute_layout_justify_content_start_rtl__border_box_ltr", "1|M,M|(dir=r;pos=a;w=100;h=100;jc=s#0,0,100,100(pos=a;w=20;h=20#80,0,20,20))",
    ),
    (
      "absolute_layout_justify_content_start_rtl__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;jc=s#0,0,100,100(dir=r;pos=a;w=20;h=20#80,0,20,20))",
    ),
    (
      "absolute_layout_justify_content_start_rtl__content_box_ltr", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;jc=s#0,0,100,100(bs=c;pos=a;w=20;h=20#80,0,20,20))",
    ),
    (
      "absolute_layout_justify_content_start_rtl__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;jc=s#0,0,100,100(dir=r;bs=c;pos=a;w=20;h=20#80,0,20,20))",
    ),
    (
      "absolute_layout_no_inset_margin_auto__border_box_ltr", "1|M,M|(pos=a;w=100;h=100#0,0,100,100(pos=a;w=20;h=20;mt=a;mr=a;mb=a;ml=a#0,0,20,20))",
    ),
    (
      "absolute_layout_no_inset_margin_auto__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=a;w=20;h=20;mt=a;mr=a;mb=a;ml=a#80,0,20,20))",
    ),
    (
      "absolute_layout_no_inset_margin_auto__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=a;w=20;h=20;mt=a;mr=a;mb=a;ml=a#0,0,20,20))",
    ),
    (
      "absolute_layout_no_inset_margin_auto__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=a;w=20;h=20;mt=a;mr=a;mb=a;ml=a#80,0,20,20))",
    ),
    (
      "absolute_layout_no_inset_margin_left_auto__border_box_ltr", "1|M,M|(pos=a;w=100;h=100#0,0,100,100(pos=a;w=20;h=20;mt=a;ml=a#0,0,20,20))",
    ),
    (
      "absolute_layout_no_inset_margin_left_auto__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=a;w=20;h=20;mt=a;ml=a#80,0,20,20))",
    ),
    (
      "absolute_layout_no_inset_margin_left_auto__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=a;w=20;h=20;mt=a;ml=a#0,0,20,20))",
    ),
    (
      "absolute_layout_no_inset_margin_left_auto__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=a;w=20;h=20;mt=a;ml=a#80,0,20,20))",
    ),
    (
      "absolute_layout_no_inset_margins__border_box_ltr", "1|M,M|(pos=a;w=100;h=100#0,0,100,100(pos=a;w=20;h=20;mt=1;mr=2;mb=3;ml=4#4,1,20,20))",
    ),
    (
      "absolute_layout_no_inset_margins__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=a;w=20;h=20;mt=1;mr=2;mb=3;ml=4#78,1,20,20))",
    ),
    (
      "absolute_layout_no_inset_margins__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=a;w=20;h=20;mt=1;mr=2;mb=3;ml=4#4,1,20,20))",
    ),
    (
      "absolute_layout_no_inset_margins__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=a;w=20;h=20;mt=1;mr=2;mb=3;ml=4#78,1,20,20))",
    ),
    (
      "absolute_layout_no_size__border_box_ltr", "1|M,M|(pos=a;w=100;h=100#0,0,100,100(pos=a#0,0,0,0))",
    ),
    (
      "absolute_layout_no_size__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=a#100,0,0,0))",
    ),
    (
      "absolute_layout_no_size__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=a#0,0,0,0))",
    ),
    (
      "absolute_layout_no_size__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=a#100,0,0,0))",
    ),
    (
      "absolute_layout_percentage_bottom_based_on_parent_height__border_box_ltr",
      "1|M,M|(pos=a;w=100;h=200#0,0,100,200(pos=a;w=10;h=10;it=50%#0,100,10,10)(pos=a;w=10;h=10;ib=50%#0,90,10,10)(pos=a;w=10;it=10%;ib=10%#0,20,10,160))",
    ),
    (
      "absolute_layout_percentage_bottom_based_on_parent_height__border_box_rtl",
      "1|M,M|(dir=r;pos=a;w=100;h=200#0,0,100,200(dir=r;pos=a;w=10;h=10;it=50%#90,100,10,10)(dir=r;pos=a;w=10;h=10;ib=50%#90,90,10,10)(dir=r;pos=a;w=10;it=10%;ib=10%#90,20,10,160))",
    ),
    (
      "absolute_layout_percentage_bottom_based_on_parent_height__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=100;h=200#0,0,100,200(bs=c;pos=a;w=10;h=10;it=50%#0,100,10,10)(bs=c;pos=a;w=10;h=10;ib=50%#0,90,10,10)(bs=c;pos=a;w=10;it=10%;ib=10%#0,20,10,160))",
    ),
    (
      "absolute_layout_percentage_bottom_based_on_parent_height__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=100;h=200#0,0,100,200(dir=r;bs=c;pos=a;w=10;h=10;it=50%#90,100,10,10)(dir=r;bs=c;pos=a;w=10;h=10;ib=50%#90,90,10,10)(dir=r;bs=c;pos=a;w=10;it=10%;ib=10%#90,20,10,160))",
    ),
    (
      "absolute_layout_percentage_height__border_box_ltr", "1|M,M|(pos=a;w=200;h=100#0,0,200,100(pos=a;w=10;h=50%;it=10;il=10#10,10,10,50))",
    ),
    (
      "absolute_layout_percentage_height__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=100#0,0,200,100(dir=r;pos=a;w=10;h=50%;it=10;il=10#10,10,10,50))",
    ),
    (
      "absolute_layout_percentage_height__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=100#0,0,200,100(bs=c;pos=a;w=10;h=50%;it=10;il=10#10,10,10,50))",
    ),
    (
      "absolute_layout_percentage_height__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=100#0,0,200,100(dir=r;bs=c;pos=a;w=10;h=50%;it=10;il=10#10,10,10,50))",
    ),
    (
      "absolute_layout_row_width_height_end_bottom__border_box_ltr", "1|M,M|(pos=a;w=100;h=100#0,0,100,100(pos=a;w=10;h=10;ir=10;ib=10#80,80,10,10))",
    ),
    (
      "absolute_layout_row_width_height_end_bottom__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=a;w=10;h=10;ir=10;ib=10#80,80,10,10))",
    ),
    (
      "absolute_layout_row_width_height_end_bottom__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=a;w=10;h=10;ir=10;ib=10#80,80,10,10))",
    ),
    (
      "absolute_layout_row_width_height_end_bottom__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=a;w=10;h=10;ir=10;ib=10#80,80,10,10))",
    ),
    (
      "absolute_layout_start_top_end_bottom__border_box_ltr", "1|M,M|(pos=a;w=100;h=100#0,0,100,100(pos=a;it=10;ir=10;ib=10;il=10#10,10,80,80))",
    ),
    (
      "absolute_layout_start_top_end_bottom__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=a;it=10;ir=10;ib=10;il=10#10,10,80,80))",
    ),
    (
      "absolute_layout_start_top_end_bottom__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=a;it=10;ir=10;ib=10;il=10#10,10,80,80))",
    ),
    (
      "absolute_layout_start_top_end_bottom__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=a;it=10;ir=10;ib=10;il=10#10,10,80,80))",
    ),
    (
      "absolute_layout_static_container_static_position_content_box__border_box_ltr",
      "1|M,M|(pos=a;w=100;h=300;fd=c#0,0,100,300(w=100;h=100;pt=10;pr=10;pb=10;pl=10;bt=5;br=5;bb=5;bl=5;jc=s#0,0,100,100(pos=a;w=30;h=30;as=s#15,15,30,30))(w=100;h=100;pt=10;pr=10;pb=10;pl=10;bt=5;br=5;bb=5;bl=5;jc=c#0,100,100,100(pos=a;w=30;h=30;as=c#35,135,30,30))(w=100;h=100;pt=10;pr=10;pb=10;pl=10;bt=5;br=5;bb=5;bl=5;jc=e#0,200,100,100(pos=a;w=30;h=30;as=e#55,255,30,30)))",
    ),
    (
      "absolute_layout_static_container_static_position_content_box__border_box_rtl",
      "1|M,M|(dir=r;pos=a;w=100;h=300;fd=c#0,0,100,300(dir=r;w=100;h=100;pt=10;pr=10;pb=10;pl=10;bt=5;br=5;bb=5;bl=5;jc=s#0,0,100,100(dir=r;pos=a;w=30;h=30;as=s#55,15,30,30))(dir=r;w=100;h=100;pt=10;pr=10;pb=10;pl=10;bt=5;br=5;bb=5;bl=5;jc=c#0,100,100,100(dir=r;pos=a;w=30;h=30;as=c#35,135,30,30))(dir=r;w=100;h=100;pt=10;pr=10;pb=10;pl=10;bt=5;br=5;bb=5;bl=5;jc=e#0,200,100,100(dir=r;pos=a;w=30;h=30;as=e#15,255,30,30)))",
    ),
    (
      "absolute_layout_static_container_static_position_content_box__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=100;h=300;fd=c#0,0,100,300(bs=c;w=100;h=100;pt=10;pr=10;pb=10;pl=10;bt=5;br=5;bb=5;bl=5;jc=s#0,0,130,100(bs=c;pos=a;w=30;h=30;as=s#15,15,30,30))(bs=c;w=100;h=100;pt=10;pr=10;pb=10;pl=10;bt=5;br=5;bb=5;bl=5;jc=c#0,100,130,100(bs=c;pos=a;w=30;h=30;as=c#50,135,30,30))(bs=c;w=100;h=100;pt=10;pr=10;pb=10;pl=10;bt=5;br=5;bb=5;bl=5;jc=e#0,200,130,100(bs=c;pos=a;w=30;h=30;as=e#85,255,30,30)))",
    ),
    (
      "absolute_layout_static_container_static_position_content_box__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=100;h=300;fd=c#0,0,100,300(dir=r;bs=c;w=100;h=100;pt=10;pr=10;pb=10;pl=10;bt=5;br=5;bb=5;bl=5;jc=s#-30,0,130,100(dir=r;bs=c;pos=a;w=30;h=30;as=s#55,15,30,30))(dir=r;bs=c;w=100;h=100;pt=10;pr=10;pb=10;pl=10;bt=5;br=5;bb=5;bl=5;jc=c#-30,100,130,100(dir=r;bs=c;pos=a;w=30;h=30;as=c#20,135,30,30))(dir=r;bs=c;w=100;h=100;pt=10;pr=10;pb=10;pl=10;bt=5;br=5;bb=5;bl=5;jc=e#-30,200,130,100(dir=r;bs=c;pos=a;w=30;h=30;as=e#-15,255,30,30)))",
    ),
    (
      "absolute_layout_width_height_end_bottom__border_box_ltr", "1|M,M|(pos=a;w=100;h=100#0,0,100,100(pos=a;w=10;h=10;ir=10;ib=10#80,80,10,10))",
    ),
    (
      "absolute_layout_width_height_end_bottom__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=a;w=10;h=10;ir=10;ib=10#80,80,10,10))",
    ),
    (
      "absolute_layout_width_height_end_bottom__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=a;w=10;h=10;ir=10;ib=10#80,80,10,10))",
    ),
    (
      "absolute_layout_width_height_end_bottom__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=a;w=10;h=10;ir=10;ib=10#80,80,10,10))",
    ),
    (
      "absolute_layout_width_height_start_top__border_box_ltr", "1|M,M|(pos=a;w=100;h=100#0,0,100,100(pos=a;w=10;h=10;it=10;il=10#10,10,10,10))",
    ),
    (
      "absolute_layout_width_height_start_top__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=a;w=10;h=10;it=10;il=10#10,10,10,10))",
    ),
    (
      "absolute_layout_width_height_start_top__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=a;w=10;h=10;it=10;il=10#10,10,10,10))",
    ),
    (
      "absolute_layout_width_height_start_top__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=a;w=10;h=10;it=10;il=10#10,10,10,10))",
    ),
    (
      "absolute_layout_width_height_start_top_end_bottom__border_box_ltr", "1|M,M|(pos=a;w=100;h=100#0,0,100,100(pos=a;w=10;h=10;it=10;ir=10;ib=10;il=10#10,10,10,10))",
    ),
    (
      "absolute_layout_width_height_start_top_end_bottom__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=a;w=10;h=10;it=10;ir=10;ib=10;il=10#80,10,10,10))",
    ),
    (
      "absolute_layout_width_height_start_top_end_bottom__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=a;w=10;h=10;it=10;ir=10;ib=10;il=10#10,10,10,10))",
    ),
    (
      "absolute_layout_width_height_start_top_end_bottom__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=a;w=10;h=10;it=10;ir=10;ib=10;il=10#80,10,10,10))",
    ),
    (
      "absolute_layout_within_border__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;pt=10;pr=10;pb=10;pl=10;bt=10;br=10;bb=10;bl=10#0,0,100,100(pos=a;w=50;h=50;it=0;il=0#10,10,50,50)(pos=a;w=50;h=50;ir=0;ib=0#40,40,50,50)(pos=a;w=50;h=50;it=0;il=0;mt=10;mr=10;mb=10;ml=10#20,20,50,50)(pos=a;w=50;h=50;ir=0;ib=0;mt=10;mr=10;mb=10;ml=10#30,30,50,50))",
    ),
    (
      "absolute_layout_within_border__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;pt=10;pr=10;pb=10;pl=10;bt=10;br=10;bb=10;bl=10#0,0,100,100(dir=r;pos=a;w=50;h=50;it=0;il=0#10,10,50,50)(dir=r;pos=a;w=50;h=50;ir=0;ib=0#40,40,50,50)(dir=r;pos=a;w=50;h=50;it=0;il=0;mt=10;mr=10;mb=10;ml=10#20,20,50,50)(dir=r;pos=a;w=50;h=50;ir=0;ib=0;mt=10;mr=10;mb=10;ml=10#30,30,50,50))",
    ),
    (
      "absolute_layout_within_border__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;pt=10;pr=10;pb=10;pl=10;bt=10;br=10;bb=10;bl=10#0,0,140,140(bs=c;pos=a;w=50;h=50;it=0;il=0#10,10,50,50)(bs=c;pos=a;w=50;h=50;ir=0;ib=0#80,80,50,50)(bs=c;pos=a;w=50;h=50;it=0;il=0;mt=10;mr=10;mb=10;ml=10#20,20,50,50)(bs=c;pos=a;w=50;h=50;ir=0;ib=0;mt=10;mr=10;mb=10;ml=10#70,70,50,50))",
    ),
    (
      "absolute_layout_within_border__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;pt=10;pr=10;pb=10;pl=10;bt=10;br=10;bb=10;bl=10#0,0,140,140(dir=r;bs=c;pos=a;w=50;h=50;it=0;il=0#10,10,50,50)(dir=r;bs=c;pos=a;w=50;h=50;ir=0;ib=0#80,80,50,50)(dir=r;bs=c;pos=a;w=50;h=50;it=0;il=0;mt=10;mr=10;mb=10;ml=10#20,20,50,50)(dir=r;bs=c;pos=a;w=50;h=50;ir=0;ib=0;mt=10;mr=10;mb=10;ml=10#70,70,50,50))",
    ),
    (
      "absolute_margin_auto_right_bottom_only_inset__border_box_ltr", "1|M,M|(pos=a;w=200;h=200#0,0,200,200(pos=a;w=50;h=50;ir=20;ib=20;mt=a;mr=a;mb=a;ml=a#130,130,50,50))",
    ),
    (
      "absolute_margin_auto_right_bottom_only_inset__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=200#0,0,200,200(dir=r;pos=a;w=50;h=50;ir=20;ib=20;mt=a;mr=a;mb=a;ml=a#130,130,50,50))",
    ),
    (
      "absolute_margin_auto_right_bottom_only_inset__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=200#0,0,200,200(bs=c;pos=a;w=50;h=50;ir=20;ib=20;mt=a;mr=a;mb=a;ml=a#130,130,50,50))",
    ),
    (
      "absolute_margin_auto_right_bottom_only_inset__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=200#0,0,200,200(dir=r;bs=c;pos=a;w=50;h=50;ir=20;ib=20;mt=a;mr=a;mb=a;ml=a#130,130,50,50))",
    ),
    (
      "absolute_margin_bottom_left__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;jc=fe;fd=c#0,0,100,100(pos=a;w=10;h=10;mb=10;ml=10#10,80,10,10))",
    ),
    (
      "absolute_margin_bottom_left__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;jc=fe;fd=c#0,0,100,100(dir=r;pos=a;w=10;h=10;mb=10;ml=10#90,80,10,10))",
    ),
    (
      "absolute_margin_bottom_left__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;jc=fe;fd=c#0,0,100,100(bs=c;pos=a;w=10;h=10;mb=10;ml=10#10,80,10,10))",
    ),
    (
      "absolute_margin_bottom_left__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;jc=fe;fd=c#0,0,100,100(dir=r;bs=c;pos=a;w=10;h=10;mb=10;ml=10#90,80,10,10))",
    ),
    (
      "absolute_minmax_bottom_right_max__border_box_ltr", "1|M,M|(pos=a;w=100;h=100#0,0,100,100(pos=a;w=100;h=100;xw=40;xh=30;ir=10;ib=10#50,60,40,30))",
    ),
    (
      "absolute_minmax_bottom_right_max__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=a;w=100;h=100;xw=40;xh=30;ir=10;ib=10#50,60,40,30))",
    ),
    (
      "absolute_minmax_bottom_right_max__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=a;w=100;h=100;xw=40;xh=30;ir=10;ib=10#50,60,40,30))",
    ),
    (
      "absolute_minmax_bottom_right_max__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=a;w=100;h=100;xw=40;xh=30;ir=10;ib=10#50,60,40,30))",
    ),
    (
      "absolute_minmax_bottom_right_min_max__border_box_ltr", "1|M,M|(pos=a;w=100;h=100#0,0,100,100(pos=a;mw=50;mh=60;xw=40;xh=30;ir=10;ib=10#40,30,50,60))",
    ),
    (
      "absolute_minmax_bottom_right_min_max__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=a;mw=50;mh=60;xw=40;xh=30;ir=10;ib=10#40,30,50,60))",
    ),
    (
      "absolute_minmax_bottom_right_min_max__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=a;mw=50;mh=60;xw=40;xh=30;ir=10;ib=10#40,30,50,60))",
    ),
    (
      "absolute_minmax_bottom_right_min_max__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=a;mw=50;mh=60;xw=40;xh=30;ir=10;ib=10#40,30,50,60))",
    ),
    (
      "absolute_minmax_bottom_right_min_max_preferred__border_box_ltr", "1|M,M|(pos=a;w=100;h=100#0,0,100,100(pos=a;w=200;h=200;mw=50;mh=60;xw=40;xh=30;ir=10;ib=10#40,30,50,60))",
    ),
    (
      "absolute_minmax_bottom_right_min_max_preferred__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=a;w=200;h=200;mw=50;mh=60;xw=40;xh=30;ir=10;ib=10#40,30,50,60))",
    ),
    (
      "absolute_minmax_bottom_right_min_max_preferred__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=a;w=200;h=200;mw=50;mh=60;xw=40;xh=30;ir=10;ib=10#40,30,50,60))",
    ),
    (
      "absolute_minmax_bottom_right_min_max_preferred__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=a;w=200;h=200;mw=50;mh=60;xw=40;xh=30;ir=10;ib=10#40,30,50,60))",
    ),
    (
      "absolute_minmax_top_left_bottom_right_max__border_box_ltr", "1|M,M|(pos=a;w=100;h=100#0,0,100,100(pos=a;xw=40;xh=30;it=10;ir=10;ib=10;il=10#10,10,40,30))",
    ),
    (
      "absolute_minmax_top_left_bottom_right_max__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=a;xw=40;xh=30;it=10;ir=10;ib=10;il=10#50,10,40,30))",
    ),
    (
      "absolute_minmax_top_left_bottom_right_max__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=a;xw=40;xh=30;it=10;ir=10;ib=10;il=10#10,10,40,30))",
    ),
    (
      "absolute_minmax_top_left_bottom_right_max__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=a;xw=40;xh=30;it=10;ir=10;ib=10;il=10#50,10,40,30))",
    ),
    (
      "absolute_minmax_top_left_bottom_right_min_max__border_box_ltr", "1|M,M|(pos=a;w=100;h=100#0,0,100,100(pos=a;mw=50;mh=60;xw=40;xh=30;it=10;ir=10;ib=10;il=10#10,10,50,60))",
    ),
    (
      "absolute_minmax_top_left_bottom_right_min_max__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=a;mw=50;mh=60;xw=40;xh=30;it=10;ir=10;ib=10;il=10#40,10,50,60))",
    ),
    (
      "absolute_minmax_top_left_bottom_right_min_max__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=a;mw=50;mh=60;xw=40;xh=30;it=10;ir=10;ib=10;il=10#10,10,50,60))",
    ),
    (
      "absolute_minmax_top_left_bottom_right_min_max__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=a;mw=50;mh=60;xw=40;xh=30;it=10;ir=10;ib=10;il=10#40,10,50,60))",
    ),
    (
      "absolute_padding_border_overrides_max_size__border_box_ltr", "1|M,M|(pos=a#0,0,0,0(pos=a;xw=12;xh=12;pt=2;pr=4;pb=6;pl=8;bt=1;br=3;bb=5;bl=7#0,0,22,14))",
    ),
    (
      "absolute_padding_border_overrides_max_size__border_box_rtl", "1|M,M|(dir=r;pos=a#0,0,0,0(dir=r;pos=a;xw=12;xh=12;pt=2;pr=4;pb=6;pl=8;bt=1;br=3;bb=5;bl=7#-22,0,22,14))",
    ),
    (
      "absolute_padding_border_overrides_max_size__content_box_ltr", "1|M,M|(bs=c;pos=a#0,0,0,0(bs=c;pos=a;xw=12;xh=12;pt=2;pr=4;pb=6;pl=8;bt=1;br=3;bb=5;bl=7#0,0,22,14))",
    ),
    (
      "absolute_padding_border_overrides_max_size__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a#0,0,0,0(dir=r;bs=c;pos=a;xw=12;xh=12;pt=2;pr=4;pb=6;pl=8;bt=1;br=3;bb=5;bl=7#-22,0,22,14))",
    ),
    (
      "absolute_padding_border_overrides_size__border_box_ltr", "1|M,M|(pos=a#0,0,0,0(pos=a;w=12;h=12;pt=2;pr=4;pb=6;pl=8;bt=1;br=3;bb=5;bl=7#0,0,22,14))",
    ),
    (
      "absolute_padding_border_overrides_size__border_box_rtl", "1|M,M|(dir=r;pos=a#0,0,0,0(dir=r;pos=a;w=12;h=12;pt=2;pr=4;pb=6;pl=8;bt=1;br=3;bb=5;bl=7#-22,0,22,14))",
    ),
  ])
}

///|
test "gentest/flex/part_2" {
  run_gentest_suite([
    (
      "absolute_padding_border_overrides_size__content_box_ltr", "1|M,M|(bs=c;pos=a#0,0,0,0(bs=c;pos=a;w=12;h=12;pt=2;pr=4;pb=6;pl=8;bt=1;br=3;bb=5;bl=7#0,0,34,26))",
    ),
    (
      "absolute_padding_border_overrides_size__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a#0,0,0,0(dir=r;bs=c;pos=a;w=12;h=12;pt=2;pr=4;pb=6;pl=8;bt=1;br=3;bb=5;bl=7#-34,0,34,26))",
    ),
    (
      "absolute_percent_child_of_auto_height_is_auto__border_box_ltr", "1|M,M|(pos=r;w=200;h=400#0,0,200,400(d=b;pos=a;w=100;it=0#0,0,100,100(d=b;pos=r;h=50%#0,0,100,100(d=b;pos=r;h=100#0,0,100,100))))",
    ),
    (
      "absolute_percent_child_of_auto_height_is_auto__border_box_rtl", "1|M,M|(dir=r;pos=r;w=200;h=400#0,0,200,400(d=b;dir=r;pos=a;w=100;it=0#100,0,100,100(d=b;dir=r;pos=r;h=50%#0,0,100,100(d=b;dir=r;pos=r;h=100#0,0,100,100))))",
    ),
    (
      "absolute_percent_child_of_auto_height_is_auto__content_box_ltr", "1|M,M|(bs=c;pos=r;w=200;h=400#0,0,200,400(d=b;bs=c;pos=a;w=100;it=0#0,0,100,100(d=b;bs=c;pos=r;h=50%#0,0,100,100(d=b;bs=c;pos=r;h=100#0,0,100,100))))",
    ),
    (
      "absolute_percent_child_of_auto_height_is_auto__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=r;w=200;h=400#0,0,200,400(d=b;dir=r;bs=c;pos=a;w=100;it=0#100,0,100,100(d=b;dir=r;bs=c;pos=r;h=50%#0,0,100,100(d=b;dir=r;bs=c;pos=r;h=100#0,0,100,100))))",
    ),
    (
      "absolute_resolved_insets__border_box_ltr", "1|M,M|(pos=a#0,0,400,200(pos=r;w=200;h=200;pt=15;pr=15;pb=15;pl=15;bt=20;br=20;bb=20;bl=20#0,0,200,200(pos=a;it=a;il=a#35,35,0,0)(pos=a;it=0;il=0#20,20,0,0)(pos=a;it=100%;il=100%#180,180,0,0)(pos=a;ir=100%;ib=100%#20,20,0,0)(pos=a;it=30;il=30#50,50,0,0)(pos=a;w=100%;h=100%;it=0;il=0#20,20,160,160))(ox=s;oy=s;sb=15;pos=r;w=200;h=200;pt=15;pr=15;pb=15;pl=15;bt=20;br=20;bb=20;bl=20#200,0,200,200,0,0(pos=a;it=a;il=a#35,35,0,0)(pos=a;it=0;il=0#20,20,0,0)(pos=a;it=100%;il=100%#165,165,0,0)(pos=a;ir=100%;ib=100%#20,20,0,0)(pos=a;it=30;il=30#50,50,0,0)(pos=a;w=100%;h=100%;it=0;il=0#20,20,145,145)))",
    ),
    (
      "absolute_resolved_insets__border_box_rtl", "1|M,M|(dir=r;pos=a#0,0,400,200(dir=r;pos=r;w=200;h=200;pt=15;pr=15;pb=15;pl=15;bt=20;br=20;bb=20;bl=20#200,0,200,200(dir=r;pos=a;it=a;il=a#165,35,0,0)(dir=r;pos=a;it=0;il=0#20,20,0,0)(dir=r;pos=a;it=100%;il=100%#180,180,0,0)(dir=r;pos=a;ir=100%;ib=100%#20,20,0,0)(dir=r;pos=a;it=30;il=30#50,50,0,0)(dir=r;pos=a;w=100%;h=100%;it=0;il=0#20,20,160,160))(dir=r;ox=s;oy=s;sb=15;pos=r;w=200;h=200;pt=15;pr=15;pb=15;pl=15;bt=20;br=20;bb=20;bl=20#0,0,200,200,0,0(dir=r;pos=a;it=a;il=a#165,35,0,0)(dir=r;pos=a;it=0;il=0#35,20,0,0)(dir=r;pos=a;it=100%;il=100%#180,165,0,0)(dir=r;pos=a;ir=100%;ib=100%#35,20,0,0)(dir=r;pos=a;it=30;il=30#65,50,0,0)(dir=r;pos=a;w=100%;h=100%;it=0;il=0#35,20,145,145)))",
    ),
    (
      "absolute_resolved_insets__content_box_ltr", "1|M,M|(bs=c;pos=a#0,0,540,270(bs=c;pos=r;w=200;h=200;pt=15;pr=15;pb=15;pl=15;bt=20;br=20;bb=20;bl=20#0,0,270,270(bs=c;pos=a;it=a;il=a#35,35,0,0)(bs=c;pos=a;it=0;il=0#20,20,0,0)(bs=c;pos=a;it=100%;il=100%#250,250,0,0)(bs=c;pos=a;ir=100%;ib=100%#20,20,0,0)(bs=c;pos=a;it=30;il=30#50,50,0,0)(bs=c;pos=a;w=100%;h=100%;it=0;il=0#20,20,230,230))(bs=c;ox=s;oy=s;sb=15;pos=r;w=200;h=200;pt=15;pr=15;pb=15;pl=15;bt=20;br=20;bb=20;bl=20#270,0,270,270,0,0(bs=c;pos=a;it=a;il=a#35,35,0,0)(bs=c;pos=a;it=0;il=0#20,20,0,0)(bs=c;pos=a;it=100%;il=100%#235,235,0,0)(bs=c;pos=a;ir=100%;ib=100%#20,20,0,0)(bs=c;pos=a;it=30;il=30#50,50,0,0)(bs=c;pos=a;w=100%;h=100%;it=0;il=0#20,20,215,215)))",
    ),
    (
      "absolute_resolved_insets__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a#0,0,540,270(dir=r;bs=c;pos=r;w=200;h=200;pt=15;pr=15;pb=15;pl=15;bt=20;br=20;bb=20;bl=20#270,0,270,270(dir=r;bs=c;pos=a;it=a;il=a#235,35,0,0)(dir=r;bs=c;pos=a;it=0;il=0#20,20,0,0)(dir=r;bs=c;pos=a;it=100%;il=100%#250,250,0,0)(dir=r;bs=c;pos=a;ir=100%;ib=100%#20,20,0,0)(dir=r;bs=c;pos=a;it=30;il=30#50,50,0,0)(dir=r;bs=c;pos=a;w=100%;h=100%;it=0;il=0#20,20,230,230))(dir=r;bs=c;ox=s;oy=s;sb=15;pos=r;w=200;h=200;pt=15;pr=15;pb=15;pl=15;bt=20;br=20;bb=20;bl=20#0,0,270,270,0,0(dir=r;bs=c;pos=a;it=a;il=a#235,35,0,0)(dir=r;bs=c;pos=a;it=0;il=0#35,20,0,0)(dir=r;bs=c;pos=a;it=100%;il=100%#250,235,0,0)(dir=r;bs=c;pos=a;ir=100%;ib=100%#35,20,0,0)(dir=r;bs=c;pos=a;it=30;il=30#65,50,0,0)(dir=r;bs=c;pos=a;w=100%;h=100%;it=0;il=0#35,20,215,215)))",
    ),
    (
      "absolute_safe_align_self_end_no_overflow__border_box_ltr", "1|M,M|(pos=a;w=100;h=100#0,0,100,100(pos=a;w=50;h=50;as=S:e#0,50,50,50))",
    ),
    (
      "absolute_safe_align_self_end_no_overflow__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=a;w=50;h=50;as=S:e#50,50,50,50))",
    ),
    (
      "absolute_safe_align_self_end_no_overflow__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=a;w=50;h=50;as=S:e#0,50,50,50))",
    ),
    (
      "absolute_safe_align_self_end_no_overflow__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=a;w=50;h=50;as=S:e#50,50,50,50))",
    ),
    (
      "absolute_safe_align_self_end_overflow__border_box_ltr", "1|M,M|(pos=a;w=100;h=100#0,0,100,100(pos=a;w=50;h=200;as=S:e#0,0,50,200))",
    ),
    (
      "absolute_safe_align_self_end_overflow__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=a;w=50;h=200;as=S:e#50,0,50,200))",
    ),
    (
      "absolute_safe_align_self_end_overflow__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=a;w=50;h=200;as=S:e#0,0,50,200))",
    ),
    (
      "absolute_safe_align_self_end_overflow__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=a;w=50;h=200;as=S:e#50,0,50,200))",
    ),
    (
      "absolute_safe_justify_content_end_no_overflow__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;jc=S:e#0,0,100,100(pos=a;w=50;h=50#50,0,50,50))",
    ),
    (
      "absolute_safe_justify_content_end_no_overflow__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;jc=S:e#0,0,100,100(dir=r;pos=a;w=50;h=50#0,0,50,50))",
    ),
    (
      "absolute_safe_justify_content_end_no_overflow__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;jc=S:e#0,0,100,100(bs=c;pos=a;w=50;h=50#50,0,50,50))",
    ),
    (
      "absolute_safe_justify_content_end_no_overflow__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;jc=S:e#0,0,100,100(dir=r;bs=c;pos=a;w=50;h=50#0,0,50,50))",
    ),
    (
      "absolute_safe_justify_content_end_overflow__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;jc=S:e#0,0,100,100(pos=a;w=200;h=50#-100,0,200,50))",
    ),
    (
      "absolute_safe_justify_content_end_overflow__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;jc=S:e#0,0,100,100(dir=r;pos=a;w=200;h=50#0,0,200,50))",
    ),
    (
      "absolute_safe_justify_content_end_overflow__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;jc=S:e#0,0,100,100(bs=c;pos=a;w=200;h=50#-100,0,200,50))",
    ),
    (
      "absolute_safe_justify_content_end_overflow__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;jc=S:e#0,0,100,100(dir=r;bs=c;pos=a;w=200;h=50#0,0,200,50))",
    ),
    (
      "absolute_safe_static_outer_cb_tentative__border_box_ltr", "1|M,M|(d=b;pos=r;w=200;h=200;bt=3;br=3;bb=3;bl=3#0,0,200,200(w=30;h=25;pt=2;pr=1;pb=2;pl=1;bt=1;br=1;bb=1;bl=1;ai=c;jc=e#3,3,30,25(pos=a;w=45;h=35;as=S:c#-14,3,45,35)(pos=a;w=15;h=10;as=S:c#16,11,15,10)(pos=a;w=45;h=35;mt=2;mr=4;mb=2;ml=4;as=S:c#-18,5,45,35)(pos=a;w=45;h=35;as=U:c#-14,-2,45,35)(pos=a;w=45;h=35#-14,-2,45,35))(w=30;h=25;pt=2;pr=1;pb=2;pl=1;bt=1;br=1;bb=1;bl=1;ai=c;jc=fs;fd=rr#3,28,30,25(pos=a;w=45;h=35;as=S:c#-14,23,45,35)(pos=a;w=15;h=10;as=S:c#16,36,15,10)))",
    ),
    (
      "absolute_safe_static_outer_cb_tentative__border_box_rtl", "1|M,M|(d=b;dir=r;pos=r;w=200;h=200;bt=3;br=3;bb=3;bl=3#0,0,200,200(dir=r;w=30;h=25;pt=2;pr=1;pb=2;pl=1;bt=1;br=1;bb=1;bl=1;ai=c;jc=e#167,3,30,25(dir=r;pos=a;w=45;h=35;as=S:c#169,3,45,35)(dir=r;pos=a;w=15;h=10;as=S:c#169,11,15,10)(dir=r;pos=a;w=45;h=35;mt=2;mr=4;mb=2;ml=4;as=S:c#173,5,45,35)(dir=r;pos=a;w=45;h=35;as=U:c#169,-2,45,35)(dir=r;pos=a;w=45;h=35#169,-2,45,35))(dir=r;w=30;h=25;pt=2;pr=1;pb=2;pl=1;bt=1;br=1;bb=1;bl=1;ai=c;jc=fs;fd=rr#167,28,30,25(dir=r;pos=a;w=45;h=35;as=S:c#169,23,45,35)(dir=r;pos=a;w=15;h=10;as=S:c#169,36,15,10)))",
    ),
    (
      "absolute_safe_static_outer_cb_tentative__content_box_ltr", "1|M,M|(d=b;bs=c;pos=r;w=200;h=200;bt=3;br=3;bb=3;bl=3#0,0,206,206(bs=c;w=30;h=25;pt=2;pr=1;pb=2;pl=1;bt=1;br=1;bb=1;bl=1;ai=c;jc=e#3,3,34,31(bs=c;pos=a;w=45;h=35;as=S:c#-10,3,45,35)(bs=c;pos=a;w=15;h=10;as=S:c#20,14,15,10)(bs=c;pos=a;w=45;h=35;mt=2;mr=4;mb=2;ml=4;as=S:c#-14,5,45,35)(bs=c;pos=a;w=45;h=35;as=U:c#-10,1,45,35)(bs=c;pos=a;w=45;h=35#-10,1,45,35))(bs=c;w=30;h=25;pt=2;pr=1;pb=2;pl=1;bt=1;br=1;bb=1;bl=1;ai=c;jc=fs;fd=rr#3,34,34,31(bs=c;pos=a;w=45;h=35;as=S:c#-10,32,45,35)(bs=c;pos=a;w=15;h=10;as=S:c#20,45,15,10)))",
    ),
    (
      "absolute_safe_static_outer_cb_tentative__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=r;w=200;h=200;bt=3;br=3;bb=3;bl=3#0,0,206,206(dir=r;bs=c;w=30;h=25;pt=2;pr=1;pb=2;pl=1;bt=1;br=1;bb=1;bl=1;ai=c;jc=e#169,3,34,31(dir=r;bs=c;pos=a;w=45;h=35;as=S:c#171,3,45,35)(dir=r;bs=c;pos=a;w=15;h=10;as=S:c#171,14,15,10)(dir=r;bs=c;pos=a;w=45;h=35;mt=2;mr=4;mb=2;ml=4;as=S:c#175,5,45,35)(dir=r;bs=c;pos=a;w=45;h=35;as=U:c#171,1,45,35)(dir=r;bs=c;pos=a;w=45;h=35#171,1,45,35))(dir=r;bs=c;w=30;h=25;pt=2;pr=1;pb=2;pl=1;bt=1;br=1;bb=1;bl=1;ai=c;jc=fs;fd=rr#169,34,34,31(dir=r;bs=c;pos=a;w=45;h=35;as=S:c#171,32,45,35)(dir=r;bs=c;pos=a;w=15;h=10;as=S:c#171,45,15,10)))",
    ),
    (
      "align_baseline__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;ai=b#0,0,100,100(pos=r;w=50;h=50#0,0,50,50)(pos=r;w=50;h=20#50,30,50,20))",
    ),
    (
      "align_baseline__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;ai=b#0,0,100,100(dir=r;pos=r;w=50;h=50#50,0,50,50)(dir=r;pos=r;w=50;h=20#0,30,50,20))",
    ),
    (
      "align_baseline__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;ai=b#0,0,100,100(bs=c;pos=r;w=50;h=50#0,0,50,50)(bs=c;pos=r;w=50;h=20#50,30,50,20))",
    ),
    (
      "align_baseline__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;ai=b#0,0,100,100(dir=r;bs=c;pos=r;w=50;h=50#50,0,50,50)(dir=r;bs=c;pos=r;w=50;h=20#0,30,50,20))",
    ),
    (
      "align_baseline_child__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;ai=b#0,0,100,100(pos=r;w=50;h=50#0,0,50,50)(pos=r;w=50;h=20;fd=c#50,40,50,20(pos=r;w=50;h=10#0,0,50,10)))",
    ),
    (
      "align_baseline_child__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;ai=b#0,0,100,100(dir=r;pos=r;w=50;h=50#50,0,50,50)(dir=r;pos=r;w=50;h=20;fd=c#0,40,50,20(dir=r;pos=r;w=50;h=10#0,0,50,10)))",
    ),
    (
      "align_baseline_child__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;ai=b#0,0,100,100(bs=c;pos=r;w=50;h=50#0,0,50,50)(bs=c;pos=r;w=50;h=20;fd=c#50,40,50,20(bs=c;pos=r;w=50;h=10#0,0,50,10)))",
    ),
    (
      "align_baseline_child__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;ai=b#0,0,100,100(dir=r;bs=c;pos=r;w=50;h=50#50,0,50,50)(dir=r;bs=c;pos=r;w=50;h=20;fd=c#0,40,50,20(dir=r;bs=c;pos=r;w=50;h=10#0,0,50,10)))",
    ),
    (
      "align_baseline_child_auto_margin_cross_end__border_box_ltr", "1|M,M|(pos=a;w=200;h=100;ai=b#0,0,200,100(pos=r;w=50;h=40;fd=c#0,10,50,40(pos=r;w=50;h=20#0,0,50,20))(pos=r;w=50;h=60;fd=c#50,0,50,60(pos=r;w=50;h=30#0,0,50,30))(pos=r;w=50;h=50;mb=a;fd=c#100,0,50,50(pos=r;w=50;h=45#0,0,50,45)))",
    ),
    (
      "align_baseline_child_auto_margin_cross_end__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=100;ai=b#0,0,200,100(dir=r;pos=r;w=50;h=40;fd=c#150,10,50,40(dir=r;pos=r;w=50;h=20#0,0,50,20))(dir=r;pos=r;w=50;h=60;fd=c#100,0,50,60(dir=r;pos=r;w=50;h=30#0,0,50,30))(dir=r;pos=r;w=50;h=50;mb=a;fd=c#50,0,50,50(dir=r;pos=r;w=50;h=45#0,0,50,45)))",
    ),
    (
      "align_baseline_child_auto_margin_cross_end__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=100;ai=b#0,0,200,100(bs=c;pos=r;w=50;h=40;fd=c#0,10,50,40(bs=c;pos=r;w=50;h=20#0,0,50,20))(bs=c;pos=r;w=50;h=60;fd=c#50,0,50,60(bs=c;pos=r;w=50;h=30#0,0,50,30))(bs=c;pos=r;w=50;h=50;mb=a;fd=c#100,0,50,50(bs=c;pos=r;w=50;h=45#0,0,50,45)))",
    ),
    (
      "align_baseline_child_auto_margin_cross_end__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=100;ai=b#0,0,200,100(dir=r;bs=c;pos=r;w=50;h=40;fd=c#150,10,50,40(dir=r;bs=c;pos=r;w=50;h=20#0,0,50,20))(dir=r;bs=c;pos=r;w=50;h=60;fd=c#100,0,50,60(dir=r;bs=c;pos=r;w=50;h=30#0,0,50,30))(dir=r;bs=c;pos=r;w=50;h=50;mb=a;fd=c#50,0,50,50(dir=r;bs=c;pos=r;w=50;h=45#0,0,50,45)))",
    ),
    (
      "align_baseline_child_auto_margin_cross_start__border_box_ltr", "1|M,M|(pos=a;w=200;h=100;ai=b#0,0,200,100(pos=r;w=50;h=40;fd=c#0,10,50,40(pos=r;w=50;h=20#0,0,50,20))(pos=r;w=50;h=60;fd=c#50,0,50,60(pos=r;w=50;h=30#0,0,50,30))(pos=r;w=50;h=50;mt=a;fd=c#100,50,50,50(pos=r;w=50;h=45#0,0,50,45)))",
    ),
    (
      "align_baseline_child_auto_margin_cross_start__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=100;ai=b#0,0,200,100(dir=r;pos=r;w=50;h=40;fd=c#150,10,50,40(dir=r;pos=r;w=50;h=20#0,0,50,20))(dir=r;pos=r;w=50;h=60;fd=c#100,0,50,60(dir=r;pos=r;w=50;h=30#0,0,50,30))(dir=r;pos=r;w=50;h=50;mt=a;fd=c#50,50,50,50(dir=r;pos=r;w=50;h=45#0,0,50,45)))",
    ),
    (
      "align_baseline_child_auto_margin_cross_start__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=100;ai=b#0,0,200,100(bs=c;pos=r;w=50;h=40;fd=c#0,10,50,40(bs=c;pos=r;w=50;h=20#0,0,50,20))(bs=c;pos=r;w=50;h=60;fd=c#50,0,50,60(bs=c;pos=r;w=50;h=30#0,0,50,30))(bs=c;pos=r;w=50;h=50;mt=a;fd=c#100,50,50,50(bs=c;pos=r;w=50;h=45#0,0,50,45)))",
    ),
    (
      "align_baseline_child_auto_margin_cross_start__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=100;ai=b#0,0,200,100(dir=r;bs=c;pos=r;w=50;h=40;fd=c#150,10,50,40(dir=r;bs=c;pos=r;w=50;h=20#0,0,50,20))(dir=r;bs=c;pos=r;w=50;h=60;fd=c#100,0,50,60(dir=r;bs=c;pos=r;w=50;h=30#0,0,50,30))(dir=r;bs=c;pos=r;w=50;h=50;mt=a;fd=c#50,50,50,50(dir=r;bs=c;pos=r;w=50;h=45#0,0,50,45)))",
    ),
    (
      "align_baseline_child_margin__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;ai=b#0,0,100,100(pos=r;w=50;h=50;mt=5;mr=5;mb=5;ml=5#5,5,40,50)(pos=r;w=50;h=20;fd=c#50,40,50,20(pos=r;w=50;h=10;mt=5;mr=5;mb=5;ml=5#5,5,50,10)))",
    ),
    (
      "align_baseline_child_margin__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;ai=b#0,0,100,100(dir=r;pos=r;w=50;h=50;mt=5;mr=5;mb=5;ml=5#55,5,40,50)(dir=r;pos=r;w=50;h=20;fd=c#0,40,50,20(dir=r;pos=r;w=50;h=10;mt=5;mr=5;mb=5;ml=5#-5,5,50,10)))",
    ),
    (
      "align_baseline_child_margin__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;ai=b#0,0,100,100(bs=c;pos=r;w=50;h=50;mt=5;mr=5;mb=5;ml=5#5,5,40,50)(bs=c;pos=r;w=50;h=20;fd=c#50,40,50,20(bs=c;pos=r;w=50;h=10;mt=5;mr=5;mb=5;ml=5#5,5,50,10)))",
    ),
    (
      "align_baseline_child_margin__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;ai=b#0,0,100,100(dir=r;bs=c;pos=r;w=50;h=50;mt=5;mr=5;mb=5;ml=5#55,5,40,50)(dir=r;bs=c;pos=r;w=50;h=20;fd=c#0,40,50,20(dir=r;bs=c;pos=r;w=50;h=10;mt=5;mr=5;mb=5;ml=5#-5,5,50,10)))",
    ),
    (
      "align_baseline_child_margin_percent__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;ai=b#0,0,100,100(pos=r;w=50;h=50;mt=5%;mr=5%;mb=5%;ml=5%#5,5,40,50)(pos=r;w=50;h=20;fd=c#50,45,50,20(pos=r;w=50;h=10;mt=1%;mr=1%;mb=1%;ml=1%#1,0,50,10)))",
    ),
    (
      "align_baseline_child_margin_percent__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;ai=b#0,0,100,100(dir=r;pos=r;w=50;h=50;mt=5%;mr=5%;mb=5%;ml=5%#55,5,40,50)(dir=r;pos=r;w=50;h=20;fd=c#0,45,50,20(dir=r;pos=r;w=50;h=10;mt=1%;mr=1%;mb=1%;ml=1%#0,0,50,10)))",
    ),
    (
      "align_baseline_child_margin_percent__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;ai=b#0,0,100,100(bs=c;pos=r;w=50;h=50;mt=5%;mr=5%;mb=5%;ml=5%#5,5,40,50)(bs=c;pos=r;w=50;h=20;fd=c#50,45,50,20(bs=c;pos=r;w=50;h=10;mt=1%;mr=1%;mb=1%;ml=1%#1,0,50,10)))",
    ),
    (
      "align_baseline_child_margin_percent__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;ai=b#0,0,100,100(dir=r;bs=c;pos=r;w=50;h=50;mt=5%;mr=5%;mb=5%;ml=5%#55,5,40,50)(dir=r;bs=c;pos=r;w=50;h=20;fd=c#0,45,50,20(dir=r;bs=c;pos=r;w=50;h=10;mt=1%;mr=1%;mb=1%;ml=1%#0,0,50,10)))",
    ),
    (
      "align_baseline_child_multiline__border_box_ltr", "1|M,M|(pos=a;w=100;ai=b#0,0,100,80(pos=r;w=50;h=60#0,0,50,60)(pos=r;w=50;fw=w#50,40,50,40(pos=r;w=25;h=20#0,0,25,20)(pos=r;w=25;h=10#25,0,25,10)(pos=r;w=25;h=20#0,20,25,20)(pos=r;w=25;h=10#25,20,25,10)))",
    ),
    (
      "align_baseline_child_multiline__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;ai=b#0,0,100,80(dir=r;pos=r;w=50;h=60#50,0,50,60)(dir=r;pos=r;w=50;fw=w#0,40,50,40(dir=r;pos=r;w=25;h=20#25,0,25,20)(dir=r;pos=r;w=25;h=10#0,0,25,10)(dir=r;pos=r;w=25;h=20#25,20,25,20)(dir=r;pos=r;w=25;h=10#0,20,25,10)))",
    ),
    (
      "align_baseline_child_multiline__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;ai=b#0,0,100,80(bs=c;pos=r;w=50;h=60#0,0,50,60)(bs=c;pos=r;w=50;fw=w#50,40,50,40(bs=c;pos=r;w=25;h=20#0,0,25,20)(bs=c;pos=r;w=25;h=10#25,0,25,10)(bs=c;pos=r;w=25;h=20#0,20,25,20)(bs=c;pos=r;w=25;h=10#25,20,25,10)))",
    ),
    (
      "align_baseline_child_multiline__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;ai=b#0,0,100,80(dir=r;bs=c;pos=r;w=50;h=60#50,0,50,60)(dir=r;bs=c;pos=r;w=50;fw=w#0,40,50,40(dir=r;bs=c;pos=r;w=25;h=20#25,0,25,20)(dir=r;bs=c;pos=r;w=25;h=10#0,0,25,10)(dir=r;bs=c;pos=r;w=25;h=20#25,20,25,20)(dir=r;bs=c;pos=r;w=25;h=10#0,20,25,10)))",
    ),
    (
      "align_baseline_child_multiline_no_override_on_secondline__border_box_ltr",
      "1|M,M|(pos=a;w=100;h=100;ai=b#0,0,100,100(pos=r;w=50;h=60#0,0,50,60)(pos=r;w=50;h=25;fw=w#50,40,50,25(pos=r;w=25;h=20#0,0,25,20)(pos=r;w=25;h=10#25,0,25,10)(pos=r;w=25;h=20#0,20,25,20)(pos=r;w=25;h=10;as=b#25,20,25,10)))",
    ),
    (
      "align_baseline_child_multiline_no_override_on_secondline__border_box_rtl",
      "1|M,M|(dir=r;pos=a;w=100;h=100;ai=b#0,0,100,100(dir=r;pos=r;w=50;h=60#50,0,50,60)(dir=r;pos=r;w=50;h=25;fw=w#0,40,50,25(dir=r;pos=r;w=25;h=20#25,0,25,20)(dir=r;pos=r;w=25;h=10#0,0,25,10)(dir=r;pos=r;w=25;h=20#25,20,25,20)(dir=r;pos=r;w=25;h=10;as=b#0,20,25,10)))",
    ),
    (
      "align_baseline_child_multiline_no_override_on_secondline__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=100;h=100;ai=b#0,0,100,100(bs=c;pos=r;w=50;h=60#0,0,50,60)(bs=c;pos=r;w=50;h=25;fw=w#50,40,50,25(bs=c;pos=r;w=25;h=20#0,0,25,20)(bs=c;pos=r;w=25;h=10#25,0,25,10)(bs=c;pos=r;w=25;h=20#0,20,25,20)(bs=c;pos=r;w=25;h=10;as=b#25,20,25,10)))",
    ),
    (
      "align_baseline_child_multiline_no_override_on_secondline__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;ai=b#0,0,100,100(dir=r;bs=c;pos=r;w=50;h=60#50,0,50,60)(dir=r;bs=c;pos=r;w=50;h=25;fw=w#0,40,50,25(dir=r;bs=c;pos=r;w=25;h=20#25,0,25,20)(dir=r;bs=c;pos=r;w=25;h=10#0,0,25,10)(dir=r;bs=c;pos=r;w=25;h=20#25,20,25,20)(dir=r;bs=c;pos=r;w=25;h=10;as=b#0,20,25,10)))",
    ),
    (
      "align_baseline_child_multiline_override__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;ai=b#0,0,100,100(pos=r;w=50;h=60#0,0,50,60)(pos=r;w=50;h=25;fw=w#50,50,50,25(pos=r;w=25;h=20#0,0,25,20)(pos=r;w=25;h=10;as=b#25,0,25,10)(pos=r;w=25;h=20#0,20,25,20)(pos=r;w=25;h=10;as=b#25,20,25,10)))",
    ),
    (
      "align_baseline_child_multiline_override__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;ai=b#0,0,100,100(dir=r;pos=r;w=50;h=60#50,0,50,60)(dir=r;pos=r;w=50;h=25;fw=w#0,50,50,25(dir=r;pos=r;w=25;h=20#25,0,25,20)(dir=r;pos=r;w=25;h=10;as=b#0,0,25,10)(dir=r;pos=r;w=25;h=20#25,20,25,20)(dir=r;pos=r;w=25;h=10;as=b#0,20,25,10)))",
    ),
    (
      "align_baseline_child_multiline_override__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;ai=b#0,0,100,100(bs=c;pos=r;w=50;h=60#0,0,50,60)(bs=c;pos=r;w=50;h=25;fw=w#50,50,50,25(bs=c;pos=r;w=25;h=20#0,0,25,20)(bs=c;pos=r;w=25;h=10;as=b#25,0,25,10)(bs=c;pos=r;w=25;h=20#0,20,25,20)(bs=c;pos=r;w=25;h=10;as=b#25,20,25,10)))",
    ),
    (
      "align_baseline_child_multiline_override__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;ai=b#0,0,100,100(dir=r;bs=c;pos=r;w=50;h=60#50,0,50,60)(dir=r;bs=c;pos=r;w=50;h=25;fw=w#0,50,50,25(dir=r;bs=c;pos=r;w=25;h=20#25,0,25,20)(dir=r;bs=c;pos=r;w=25;h=10;as=b#0,0,25,10)(dir=r;bs=c;pos=r;w=25;h=20#25,20,25,20)(dir=r;bs=c;pos=r;w=25;h=10;as=b#0,20,25,10)))",
    ),
    (
      "align_baseline_child_padding__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;pt=5;pr=5;pb=5;pl=5;ai=b#0,0,100,100(pos=r;w=50;h=50#5,5,40,50)(pos=r;w=50;h=20;pt=5;pr=5;pb=5;pl=5;fd=c#45,40,50,20(pos=r;w=50;h=10#5,5,50,10)))",
    ),
    (
      "align_baseline_child_padding__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;pt=5;pr=5;pb=5;pl=5;ai=b#0,0,100,100(dir=r;pos=r;w=50;h=50#55,5,40,50)(dir=r;pos=r;w=50;h=20;pt=5;pr=5;pb=5;pl=5;fd=c#5,40,50,20(dir=r;pos=r;w=50;h=10#-5,5,50,10)))",
    ),
    (
      "align_baseline_child_padding__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;pt=5;pr=5;pb=5;pl=5;ai=b#0,0,110,110(bs=c;pos=r;w=50;h=50#5,5,40,50)(bs=c;pos=r;w=50;h=20;pt=5;pr=5;pb=5;pl=5;fd=c#45,40,60,30(bs=c;pos=r;w=50;h=10#5,5,50,10)))",
    ),
    (
      "align_baseline_child_padding__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;pt=5;pr=5;pb=5;pl=5;ai=b#0,0,110,110(dir=r;bs=c;pos=r;w=50;h=50#65,5,40,50)(dir=r;bs=c;pos=r;w=50;h=20;pt=5;pr=5;pb=5;pl=5;fd=c#5,40,60,30(dir=r;bs=c;pos=r;w=50;h=10#5,5,50,10)))",
    ),
    (
      "align_baseline_child_top2__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;ai=b#0,0,100,100(pos=r;w=50;h=50#0,0,50,50)(pos=r;w=50;h=20;it=5#50,45,50,20(pos=r;w=50;h=10#0,0,50,10)))",
    ),
    (
      "align_baseline_child_top2__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;ai=b#0,0,100,100(dir=r;pos=r;w=50;h=50#50,0,50,50)(dir=r;pos=r;w=50;h=20;it=5#0,45,50,20(dir=r;pos=r;w=50;h=10#0,0,50,10)))",
    ),
    (
      "align_baseline_child_top2__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;ai=b#0,0,100,100(bs=c;pos=r;w=50;h=50#0,0,50,50)(bs=c;pos=r;w=50;h=20;it=5#50,45,50,20(bs=c;pos=r;w=50;h=10#0,0,50,10)))",
    ),
    (
      "align_baseline_child_top2__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;ai=b#0,0,100,100(dir=r;bs=c;pos=r;w=50;h=50#50,0,50,50)(dir=r;bs=c;pos=r;w=50;h=20;it=5#0,45,50,20(dir=r;bs=c;pos=r;w=50;h=10#0,0,50,10)))",
    ),
    (
      "align_baseline_child_top__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;ai=b#0,0,100,100(pos=r;w=50;h=50;it=10#0,10,50,50)(pos=r;w=50;h=20;fd=c#50,40,50,20(pos=r;w=50;h=10#0,0,50,10)))",
    ),
    (
      "align_baseline_child_top__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;ai=b#0,0,100,100(dir=r;pos=r;w=50;h=50;it=10#50,10,50,50)(dir=r;pos=r;w=50;h=20;fd=c#0,40,50,20(dir=r;pos=r;w=50;h=10#0,0,50,10)))",
    ),
    (
      "align_baseline_child_top__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;ai=b#0,0,100,100(bs=c;pos=r;w=50;h=50;it=10#0,10,50,50)(bs=c;pos=r;w=50;h=20;fd=c#50,40,50,20(bs=c;pos=r;w=50;h=10#0,0,50,10)))",
    ),
    (
      "align_baseline_child_top__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;ai=b#0,0,100,100(dir=r;bs=c;pos=r;w=50;h=50;it=10#50,10,50,50)(dir=r;bs=c;pos=r;w=50;h=20;fd=c#0,40,50,20(dir=r;bs=c;pos=r;w=50;h=10#0,0,50,10)))",
    ),
    (
      "align_baseline_column__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;ai=b;fd=c#0,0,100,100(pos=r;w=50;h=50#0,0,50,50)(pos=r;w=50;h=20#0,50,50,20))",
    ),
    (
      "align_baseline_column__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;ai=b;fd=c#0,0,100,100(dir=r;pos=r;w=50;h=50#50,0,50,50)(dir=r;pos=r;w=50;h=20#50,50,50,20))",
    ),
    (
      "align_baseline_column__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;ai=b;fd=c#0,0,100,100(bs=c;pos=r;w=50;h=50#0,0,50,50)(bs=c;pos=r;w=50;h=20#0,50,50,20))",
    ),
    (
      "align_baseline_column__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;ai=b;fd=c#0,0,100,100(dir=r;bs=c;pos=r;w=50;h=50#50,0,50,50)(dir=r;bs=c;pos=r;w=50;h=20#50,50,50,20))",
    ),
    (
      "align_baseline_double_nested_child__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;ai=b#0,0,100,100(pos=r;w=50;h=50#0,0,50,50(pos=r;w=50;h=20#0,0,50,20))(pos=r;w=50;h=20#50,5,50,20(pos=r;w=50;h=15#0,0,50,15)))",
    ),
    (
      "align_baseline_double_nested_child__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;ai=b#0,0,100,100(dir=r;pos=r;w=50;h=50#50,0,50,50(dir=r;pos=r;w=50;h=20#0,0,50,20))(dir=r;pos=r;w=50;h=20#0,5,50,20(dir=r;pos=r;w=50;h=15#0,0,50,15)))",
    ),
    (
      "align_baseline_double_nested_child__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;ai=b#0,0,100,100(bs=c;pos=r;w=50;h=50#0,0,50,50(bs=c;pos=r;w=50;h=20#0,0,50,20))(bs=c;pos=r;w=50;h=20#50,5,50,20(bs=c;pos=r;w=50;h=15#0,0,50,15)))",
    ),
    (
      "align_baseline_double_nested_child__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;ai=b#0,0,100,100(dir=r;bs=c;pos=r;w=50;h=50#50,0,50,50(dir=r;bs=c;pos=r;w=50;h=20#0,0,50,20))(dir=r;bs=c;pos=r;w=50;h=20#0,5,50,20(dir=r;bs=c;pos=r;w=50;h=15#0,0,50,15)))",
    ),
    (
      "align_baseline_multiline__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;ai=b;fw=w#0,0,100,100(pos=r;w=50;h=50#0,0,50,50)(pos=r;w=50;h=20;fd=c#50,40,50,20(pos=r;w=50;h=10#0,0,50,10))(pos=r;w=50;h=20;fd=c#0,100,50,20(pos=r;w=50;h=10#0,0,50,10))(pos=r;w=50;h=50#50,60,50,50))",
    ),
    (
      "align_baseline_multiline__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;ai=b;fw=w#0,0,100,100(dir=r;pos=r;w=50;h=50#50,0,50,50)(dir=r;pos=r;w=50;h=20;fd=c#0,40,50,20(dir=r;pos=r;w=50;h=10#0,0,50,10))(dir=r;pos=r;w=50;h=20;fd=c#50,100,50,20(dir=r;pos=r;w=50;h=10#0,0,50,10))(dir=r;pos=r;w=50;h=50#0,60,50,50))",
    ),
    (
      "align_baseline_multiline__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;ai=b;fw=w#0,0,100,100(bs=c;pos=r;w=50;h=50#0,0,50,50)(bs=c;pos=r;w=50;h=20;fd=c#50,40,50,20(bs=c;pos=r;w=50;h=10#0,0,50,10))(bs=c;pos=r;w=50;h=20;fd=c#0,100,50,20(bs=c;pos=r;w=50;h=10#0,0,50,10))(bs=c;pos=r;w=50;h=50#50,60,50,50))",
    ),
    (
      "align_baseline_multiline__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;ai=b;fw=w#0,0,100,100(dir=r;bs=c;pos=r;w=50;h=50#50,0,50,50)(dir=r;bs=c;pos=r;w=50;h=20;fd=c#0,40,50,20(dir=r;bs=c;pos=r;w=50;h=10#0,0,50,10))(dir=r;bs=c;pos=r;w=50;h=20;fd=c#50,100,50,20(dir=r;bs=c;pos=r;w=50;h=10#0,0,50,10))(dir=r;bs=c;pos=r;w=50;h=50#0,60,50,50))",
    ),
    (
      "align_baseline_multiline_column2__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;ai=b;fd=c;fw=w#0,0,100,100(pos=r;w=50;h=50;fd=c#0,0,50,50)(pos=r;w=30;h=50;fd=c#0,50,30,50(pos=r;w=20;h=20;fd=c#0,0,20,20))(pos=r;w=40;h=70;fd=c#50,0,40,70(pos=r;w=10;h=10;fd=c#0,0,10,10))(pos=r;w=50;h=20;fd=c#50,70,50,20))",
    ),
    (
      "align_baseline_multiline_column2__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;ai=b;fd=c;fw=w#0,0,100,100(dir=r;pos=r;w=50;h=50;fd=c#50,0,50,50)(dir=r;pos=r;w=30;h=50;fd=c#50,50,30,50(dir=r;pos=r;w=20;h=20;fd=c#10,0,20,20))(dir=r;pos=r;w=40;h=70;fd=c#0,0,40,70(dir=r;pos=r;w=10;h=10;fd=c#30,0,10,10))(dir=r;pos=r;w=50;h=20;fd=c#0,70,50,20))",
    ),
    (
      "align_baseline_multiline_column2__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;ai=b;fd=c;fw=w#0,0,100,100(bs=c;pos=r;w=50;h=50;fd=c#0,0,50,50)(bs=c;pos=r;w=30;h=50;fd=c#0,50,30,50(bs=c;pos=r;w=20;h=20;fd=c#0,0,20,20))(bs=c;pos=r;w=40;h=70;fd=c#50,0,40,70(bs=c;pos=r;w=10;h=10;fd=c#0,0,10,10))(bs=c;pos=r;w=50;h=20;fd=c#50,70,50,20))",
    ),
    (
      "align_baseline_multiline_column2__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;ai=b;fd=c;fw=w#0,0,100,100(dir=r;bs=c;pos=r;w=50;h=50;fd=c#50,0,50,50)(dir=r;bs=c;pos=r;w=30;h=50;fd=c#50,50,30,50(dir=r;bs=c;pos=r;w=20;h=20;fd=c#10,0,20,20))(dir=r;bs=c;pos=r;w=40;h=70;fd=c#0,0,40,70(dir=r;bs=c;pos=r;w=10;h=10;fd=c#30,0,10,10))(dir=r;bs=c;pos=r;w=50;h=20;fd=c#0,70,50,20))",
    ),
    (
      "align_baseline_multiline_column__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;ai=b;fd=c;fw=w#0,0,100,100(pos=r;w=50;h=50#0,0,50,50)(pos=r;w=30;h=50;fd=c#0,50,30,50(pos=r;w=20;h=20#0,0,20,20))(pos=r;w=40;h=70;fd=c#50,0,40,70(pos=r;w=10;h=10#0,0,10,10))(pos=r;w=50;h=20#50,70,50,20))",
    ),
    (
      "align_baseline_multiline_column__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;ai=b;fd=c;fw=w#0,0,100,100(dir=r;pos=r;w=50;h=50#50,0,50,50)(dir=r;pos=r;w=30;h=50;fd=c#50,50,30,50(dir=r;pos=r;w=20;h=20#10,0,20,20))(dir=r;pos=r;w=40;h=70;fd=c#0,0,40,70(dir=r;pos=r;w=10;h=10#30,0,10,10))(dir=r;pos=r;w=50;h=20#0,70,50,20))",
    ),
    (
      "align_baseline_multiline_column__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;ai=b;fd=c;fw=w#0,0,100,100(bs=c;pos=r;w=50;h=50#0,0,50,50)(bs=c;pos=r;w=30;h=50;fd=c#0,50,30,50(bs=c;pos=r;w=20;h=20#0,0,20,20))(bs=c;pos=r;w=40;h=70;fd=c#50,0,40,70(bs=c;pos=r;w=10;h=10#0,0,10,10))(bs=c;pos=r;w=50;h=20#50,70,50,20))",
    ),
    (
      "align_baseline_multiline_column__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;ai=b;fd=c;fw=w#0,0,100,100(dir=r;bs=c;pos=r;w=50;h=50#50,0,50,50)(dir=r;bs=c;pos=r;w=30;h=50;fd=c#50,50,30,50(dir=r;bs=c;pos=r;w=20;h=20#10,0,20,20))(dir=r;bs=c;pos=r;w=40;h=70;fd=c#0,0,40,70(dir=r;bs=c;pos=r;w=10;h=10#30,0,10,10))(dir=r;bs=c;pos=r;w=50;h=20#0,70,50,20))",
    ),
    (
      "align_baseline_multiline_row_and_column__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;ai=b;fw=w#0,0,100,100(pos=r;w=50;h=50#0,0,50,50)(pos=r;w=50;h=50;fd=c#50,40,50,50(pos=r;w=50;h=10#0,0,50,10))(pos=r;w=50;h=20;fd=c#0,100,50,20(pos=r;w=50;h=10#0,0,50,10))(pos=r;w=50;h=20#50,90,50,20))",
    ),
    (
      "align_baseline_multiline_row_and_column__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;ai=b;fw=w#0,0,100,100(dir=r;pos=r;w=50;h=50#50,0,50,50)(dir=r;pos=r;w=50;h=50;fd=c#0,40,50,50(dir=r;pos=r;w=50;h=10#0,0,50,10))(dir=r;pos=r;w=50;h=20;fd=c#50,100,50,20(dir=r;pos=r;w=50;h=10#0,0,50,10))(dir=r;pos=r;w=50;h=20#0,90,50,20))",
    ),
    (
      "align_baseline_multiline_row_and_column__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;ai=b;fw=w#0,0,100,100(bs=c;pos=r;w=50;h=50#0,0,50,50)(bs=c;pos=r;w=50;h=50;fd=c#50,40,50,50(bs=c;pos=r;w=50;h=10#0,0,50,10))(bs=c;pos=r;w=50;h=20;fd=c#0,100,50,20(bs=c;pos=r;w=50;h=10#0,0,50,10))(bs=c;pos=r;w=50;h=20#50,90,50,20))",
    ),
    (
      "align_baseline_multiline_row_and_column__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;ai=b;fw=w#0,0,100,100(dir=r;bs=c;pos=r;w=50;h=50#50,0,50,50)(dir=r;bs=c;pos=r;w=50;h=50;fd=c#0,40,50,50(dir=r;bs=c;pos=r;w=50;h=10#0,0,50,10))(dir=r;bs=c;pos=r;w=50;h=20;fd=c#50,100,50,20(dir=r;bs=c;pos=r;w=50;h=10#0,0,50,10))(dir=r;bs=c;pos=r;w=50;h=20#0,90,50,20))",
    ),
    (
      "align_baseline_nested_child__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;ai=b#0,0,100,100(pos=r;w=50;h=50#0,0,50,50)(pos=r;w=50;h=20;fd=c#50,40,50,20(pos=r;w=50;h=10#0,0,50,10)))",
    ),
    (
      "align_baseline_nested_child__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;ai=b#0,0,100,100(dir=r;pos=r;w=50;h=50#50,0,50,50)(dir=r;pos=r;w=50;h=20;fd=c#0,40,50,20(dir=r;pos=r;w=50;h=10#0,0,50,10)))",
    ),
    (
      "align_baseline_nested_child__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;ai=b#0,0,100,100(bs=c;pos=r;w=50;h=50#0,0,50,50)(bs=c;pos=r;w=50;h=20;fd=c#50,40,50,20(bs=c;pos=r;w=50;h=10#0,0,50,10)))",
    ),
    (
      "align_baseline_nested_child__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;ai=b#0,0,100,100(dir=r;bs=c;pos=r;w=50;h=50#50,0,50,50)(dir=r;bs=c;pos=r;w=50;h=20;fd=c#0,40,50,20(dir=r;bs=c;pos=r;w=50;h=10#0,0,50,10)))",
    ),
    (
      "align_baseline_nested_column__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;ai=b#0,0,100,100(pos=r;w=50;h=60#0,0,50,60)(pos=r;fd=c#50,30,50,80(pos=r;w=50;h=80;fd=c#0,0,50,80(pos=r;w=50;h=30;fd=c#0,0,50,30)(pos=r;w=50;h=40;fd=c#0,30,50,40))))",
    ),
    (
      "align_baseline_nested_column__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;ai=b#0,0,100,100(dir=r;pos=r;w=50;h=60#50,0,50,60)(dir=r;pos=r;fd=c#0,30,50,80(dir=r;pos=r;w=50;h=80;fd=c#0,0,50,80(dir=r;pos=r;w=50;h=30;fd=c#0,0,50,30)(dir=r;pos=r;w=50;h=40;fd=c#0,30,50,40))))",
    ),
    (
      "align_baseline_nested_column__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;ai=b#0,0,100,100(bs=c;pos=r;w=50;h=60#0,0,50,60)(bs=c;pos=r;fd=c#50,30,50,80(bs=c;pos=r;w=50;h=80;fd=c#0,0,50,80(bs=c;pos=r;w=50;h=30;fd=c#0,0,50,30)(bs=c;pos=r;w=50;h=40;fd=c#0,30,50,40))))",
    ),
    (
      "align_baseline_nested_column__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;ai=b#0,0,100,100(dir=r;bs=c;pos=r;w=50;h=60#50,0,50,60)(dir=r;bs=c;pos=r;fd=c#0,30,50,80(dir=r;bs=c;pos=r;w=50;h=80;fd=c#0,0,50,80(dir=r;bs=c;pos=r;w=50;h=30;fd=c#0,0,50,30)(dir=r;bs=c;pos=r;w=50;h=40;fd=c#0,30,50,40))))",
    ),
    (
      "align_baseline_nested_container__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;ai=b#0,0,100,100(pos=r;w=50;h=50#0,0,50,50)(pos=r;w=50;h=40;pt=5;fd=c#50,35,50,40(pos=r;w=25;h=10#0,5,25,10)))",
    ),
    (
      "align_baseline_nested_container__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;ai=b#0,0,100,100(dir=r;pos=r;w=50;h=50#50,0,50,50)(dir=r;pos=r;w=50;h=40;pt=5;fd=c#0,35,50,40(dir=r;pos=r;w=25;h=10#25,5,25,10)))",
    ),
    (
      "align_baseline_nested_container__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;ai=b#0,0,100,100(bs=c;pos=r;w=50;h=50#0,0,50,50)(bs=c;pos=r;w=50;h=40;pt=5;fd=c#50,35,50,45(bs=c;pos=r;w=25;h=10#0,5,25,10)))",
    ),
    (
      "align_baseline_nested_container__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;ai=b#0,0,100,100(dir=r;bs=c;pos=r;w=50;h=50#50,0,50,50)(dir=r;bs=c;pos=r;w=50;h=40;pt=5;fd=c#0,35,50,45(dir=r;bs=c;pos=r;w=25;h=10#25,5,25,10)))",
    ),
    (
      "align_baseline_wrap_reverse__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;ai=b;fw=wr#0,0,100,100(pos=r;w=60;h=20#0,80,60,20)(pos=r;w=40;h=40#60,60,40,40)(pos=r;w=60;h=30#0,15,60,30)(pos=r;w=40;h=10#60,35,40,10))",
    ),
    (
      "align_baseline_wrap_reverse__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;ai=b;fw=wr#0,0,100,100(dir=r;pos=r;w=60;h=20#40,80,60,20)(dir=r;pos=r;w=40;h=40#0,60,40,40)(dir=r;pos=r;w=60;h=30#40,15,60,30)(dir=r;pos=r;w=40;h=10#0,35,40,10))",
    ),
    (
      "align_baseline_wrap_reverse__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;ai=b;fw=wr#0,0,100,100(bs=c;pos=r;w=60;h=20#0,80,60,20)(bs=c;pos=r;w=40;h=40#60,60,40,40)(bs=c;pos=r;w=60;h=30#0,15,60,30)(bs=c;pos=r;w=40;h=10#60,35,40,10))",
    ),
    (
      "align_baseline_wrap_reverse__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;ai=b;fw=wr#0,0,100,100(dir=r;bs=c;pos=r;w=60;h=20#40,80,60,20)(dir=r;bs=c;pos=r;w=40;h=40#0,60,40,40)(dir=r;bs=c;pos=r;w=60;h=30#40,15,60,30)(dir=r;bs=c;pos=r;w=40;h=10#0,35,40,10))",
    ),
    (
      "align_baseline_wrap_reverse_overflow_margin_bottom__border_box_ltr", "1|M,M|(pos=a;w=40;h=40;ai=b;fw=wr#0,0,40,40(pos=r;h=22;mb=25;fg=1;tx=1#0,-7,40,22))",
    ),
    (
      "align_baseline_wrap_reverse_overflow_margin_bottom__border_box_rtl", "1|M,M|(dir=r;pos=a;w=40;h=40;ai=b;fw=wr#0,0,40,40(dir=r;pos=r;h=22;mb=25;fg=1;tx=1#0,-7,40,22))",
    ),
    (
      "align_baseline_wrap_reverse_overflow_margin_bottom__content_box_ltr", "1|M,M|(bs=c;pos=a;w=40;h=40;ai=b;fw=wr#0,0,40,40(bs=c;pos=r;h=22;mb=25;fg=1;tx=1#0,-7,40,22))",
    ),
    (
      "align_baseline_wrap_reverse_overflow_margin_bottom__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=40;h=40;ai=b;fw=wr#0,0,40,40(dir=r;bs=c;pos=r;h=22;mb=25;fg=1;tx=1#0,-7,40,22))",
    ),
    (
      "align_baseline_wrap_reverse_overflow_margin_top__border_box_ltr", "1|M,M|(pos=a;w=40;h=40;ai=b;fw=wr#0,0,40,40(pos=r;h=22;mt=25;fg=1;tx=1#0,18,40,22))",
    ),
    (
      "align_baseline_wrap_reverse_overflow_margin_top__border_box_rtl", "1|M,M|(dir=r;pos=a;w=40;h=40;ai=b;fw=wr#0,0,40,40(dir=r;pos=r;h=22;mt=25;fg=1;tx=1#0,18,40,22))",
    ),
    (
      "align_baseline_wrap_reverse_overflow_margin_top__content_box_ltr", "1|M,M|(bs=c;pos=a;w=40;h=40;ai=b;fw=wr#0,0,40,40(bs=c;pos=r;h=22;mt=25;fg=1;tx=1#0,18,40,22))",
    ),
    (
      "align_baseline_wrap_reverse_overflow_margin_top__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=40;h=40;ai=b;fw=wr#0,0,40,40(dir=r;bs=c;pos=r;h=22;mt=25;fg=1;tx=1#0,18,40,22))",
    ),
    (
      "align_center_should_size_based_on_content__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;ai=c#0,0,100,100(pos=r;jc=c#0,40,20,20(pos=r;fg=1#0,0,20,20(pos=r;w=20;h=20#0,0,20,20))))",
    ),
    (
      "align_center_should_size_based_on_content__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;ai=c#0,0,100,100(dir=r;pos=r;jc=c#80,40,20,20(dir=r;pos=r;fg=1#0,0,20,20(dir=r;pos=r;w=20;h=20#0,0,20,20))))",
    ),
    (
      "align_center_should_size_based_on_content__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;ai=c#0,0,100,100(bs=c;pos=r;jc=c#0,40,20,20(bs=c;pos=r;fg=1#0,0,20,20(bs=c;pos=r;w=20;h=20#0,0,20,20))))",
    ),
    (
      "align_center_should_size_based_on_content__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;ai=c#0,0,100,100(dir=r;bs=c;pos=r;jc=c#80,40,20,20(dir=r;bs=c;pos=r;fg=1#0,0,20,20(dir=r;bs=c;pos=r;w=20;h=20#0,0,20,20))))",
    ),
    (
      "align_content_center_single_line__border_box_ltr", "1|M,M|(pos=a;w=120;h=100;ac=c#0,0,120,100(pos=r;w=50;h=10#0,0,20,10)(pos=r;w=50;h=10#20,0,20,10)(pos=r;w=50;h=10#40,0,20,10)(pos=r;w=50;h=10#60,0,20,10)(pos=r;w=50;h=10#80,0,20,10)(pos=r;w=50;h=10#100,0,20,10))",
    ),
    (
      "align_content_center_single_line__border_box_rtl", "1|M,M|(dir=r;pos=a;w=120;h=100;ac=c#0,0,120,100(dir=r;pos=r;w=50;h=10#100,0,20,10)(dir=r;pos=r;w=50;h=10#80,0,20,10)(dir=r;pos=r;w=50;h=10#60,0,20,10)(dir=r;pos=r;w=50;h=10#40,0,20,10)(dir=r;pos=r;w=50;h=10#20,0,20,10)(dir=r;pos=r;w=50;h=10#0,0,20,10))",
    ),
    (
      "align_content_center_single_line__content_box_ltr", "1|M,M|(bs=c;pos=a;w=120;h=100;ac=c#0,0,120,100(bs=c;pos=r;w=50;h=10#0,0,20,10)(bs=c;pos=r;w=50;h=10#20,0,20,10)(bs=c;pos=r;w=50;h=10#40,0,20,10)(bs=c;pos=r;w=50;h=10#60,0,20,10)(bs=c;pos=r;w=50;h=10#80,0,20,10)(bs=c;pos=r;w=50;h=10#100,0,20,10))",
    ),
    (
      "align_content_center_single_line__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=120;h=100;ac=c#0,0,120,100(dir=r;bs=c;pos=r;w=50;h=10#100,0,20,10)(dir=r;bs=c;pos=r;w=50;h=10#80,0,20,10)(dir=r;bs=c;pos=r;w=50;h=10#60,0,20,10)(dir=r;bs=c;pos=r;w=50;h=10#40,0,20,10)(dir=r;bs=c;pos=r;w=50;h=10#20,0,20,10)(dir=r;bs=c;pos=r;w=50;h=10#0,0,20,10))",
    ),
    (
      "align_content_center_single_line_negative_space__border_box_ltr", "1|M,M|(pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(pos=r;h=10;ac=c;jc=c#60,60,200,10(pos=r;w=80%;h=60;fs=0#20,0,160,60)))",
    ),
    (
      "align_content_center_single_line_negative_space__border_box_rtl", "1|M,M|(dir=r;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(dir=r;pos=r;h=10;ac=c;jc=c#60,60,200,10(dir=r;pos=r;w=80%;h=60;fs=0#20,0,160,60)))",
    ),
    (
      "align_content_center_single_line_negative_space__content_box_ltr", "1|M,M|(bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(bs=c;pos=r;h=10;ac=c;jc=c#60,60,320,10(bs=c;pos=r;w=80%;h=60;fs=0#32,0,256,60)))",
    ),
    (
      "align_content_center_single_line_negative_space__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(dir=r;bs=c;pos=r;h=10;ac=c;jc=c#60,60,320,10(dir=r;bs=c;pos=r;w=80%;h=60;fs=0#32,0,256,60)))",
    ),
    (
      "align_content_center_single_line_negative_space_gap__border_box_ltr", "1|M,M|(pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(pos=r;h=10;cg=10;rg=10;ac=c;jc=c#60,60,200,10(pos=r;w=80%;h=60;fs=0#20,0,160,60)))",
    ),
    (
      "align_content_center_single_line_negative_space_gap__border_box_rtl", "1|M,M|(dir=r;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(dir=r;pos=r;h=10;cg=10;rg=10;ac=c;jc=c#60,60,200,10(dir=r;pos=r;w=80%;h=60;fs=0#20,0,160,60)))",
    ),
    (
      "align_content_center_single_line_negative_space_gap__content_box_ltr", "1|M,M|(bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(bs=c;pos=r;h=10;cg=10;rg=10;ac=c;jc=c#60,60,320,10(bs=c;pos=r;w=80%;h=60;fs=0#32,0,256,60)))",
    ),
    (
      "align_content_center_single_line_negative_space_gap__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(dir=r;bs=c;pos=r;h=10;cg=10;rg=10;ac=c;jc=c#60,60,320,10(dir=r;bs=c;pos=r;w=80%;h=60;fs=0#32,0,256,60)))",
    ),
    (
      "align_content_center_wrapped__border_box_ltr", "1|M,M|(pos=a;w=120;h=100;ac=c;fw=w#0,0,120,100(pos=r;w=50;h=10#0,35,50,10)(pos=r;w=50;h=10#50,35,50,10)(pos=r;w=50;h=10#0,45,50,10)(pos=r;w=50;h=10#50,45,50,10)(pos=r;w=50;h=10#0,55,50,10)(pos=r;w=50;h=10#50,55,50,10))",
    ),
    (
      "align_content_center_wrapped__border_box_rtl", "1|M,M|(dir=r;pos=a;w=120;h=100;ac=c;fw=w#0,0,120,100(dir=r;pos=r;w=50;h=10#70,35,50,10)(dir=r;pos=r;w=50;h=10#20,35,50,10)(dir=r;pos=r;w=50;h=10#70,45,50,10)(dir=r;pos=r;w=50;h=10#20,45,50,10)(dir=r;pos=r;w=50;h=10#70,55,50,10)(dir=r;pos=r;w=50;h=10#20,55,50,10))",
    ),
    (
      "align_content_center_wrapped__content_box_ltr", "1|M,M|(bs=c;pos=a;w=120;h=100;ac=c;fw=w#0,0,120,100(bs=c;pos=r;w=50;h=10#0,35,50,10)(bs=c;pos=r;w=50;h=10#50,35,50,10)(bs=c;pos=r;w=50;h=10#0,45,50,10)(bs=c;pos=r;w=50;h=10#50,45,50,10)(bs=c;pos=r;w=50;h=10#0,55,50,10)(bs=c;pos=r;w=50;h=10#50,55,50,10))",
    ),
    (
      "align_content_center_wrapped__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=120;h=100;ac=c;fw=w#0,0,120,100(dir=r;bs=c;pos=r;w=50;h=10#70,35,50,10)(dir=r;bs=c;pos=r;w=50;h=10#20,35,50,10)(dir=r;bs=c;pos=r;w=50;h=10#70,45,50,10)(dir=r;bs=c;pos=r;w=50;h=10#20,45,50,10)(dir=r;bs=c;pos=r;w=50;h=10#70,55,50,10)(dir=r;bs=c;pos=r;w=50;h=10#20,55,50,10))",
    ),
    (
      "align_content_center_wrapped_negative_space__border_box_ltr", "1|M,M|(pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(pos=r;h=10;ac=c;jc=c;fw=w#60,60,200,10(pos=r;w=80%;h=20;fs=0#20,-25,160,20)(pos=r;w=80%;h=20;fs=0#20,-5,160,20)(pos=r;w=80%;h=20;fs=0#20,15,160,20)))",
    ),
    (
      "align_content_center_wrapped_negative_space__border_box_rtl", "1|M,M|(dir=r;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(dir=r;pos=r;h=10;ac=c;jc=c;fw=w#60,60,200,10(dir=r;pos=r;w=80%;h=20;fs=0#20,-25,160,20)(dir=r;pos=r;w=80%;h=20;fs=0#20,-5,160,20)(dir=r;pos=r;w=80%;h=20;fs=0#20,15,160,20)))",
    ),
    (
      "align_content_center_wrapped_negative_space__content_box_ltr", "1|M,M|(bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(bs=c;pos=r;h=10;ac=c;jc=c;fw=w#60,60,320,10(bs=c;pos=r;w=80%;h=20;fs=0#32,-25,256,20)(bs=c;pos=r;w=80%;h=20;fs=0#32,-5,256,20)(bs=c;pos=r;w=80%;h=20;fs=0#32,15,256,20)))",
    ),
    (
      "align_content_center_wrapped_negative_space__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(dir=r;bs=c;pos=r;h=10;ac=c;jc=c;fw=w#60,60,320,10(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,-25,256,20)(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,-5,256,20)(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,15,256,20)))",
    ),
    (
      "align_content_center_wrapped_negative_space_gap__border_box_ltr", "1|M,M|(pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(pos=r;h=10;cg=10;rg=10;ac=c;jc=c;fw=w#60,60,200,10(pos=r;w=80%;h=20;fs=0#20,-35,160,20)(pos=r;w=80%;h=20;fs=0#20,-5,160,20)(pos=r;w=80%;h=20;fs=0#20,25,160,20)))",
    ),
    (
      "align_content_center_wrapped_negative_space_gap__border_box_rtl", "1|M,M|(dir=r;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(dir=r;pos=r;h=10;cg=10;rg=10;ac=c;jc=c;fw=w#60,60,200,10(dir=r;pos=r;w=80%;h=20;fs=0#20,-35,160,20)(dir=r;pos=r;w=80%;h=20;fs=0#20,-5,160,20)(dir=r;pos=r;w=80%;h=20;fs=0#20,25,160,20)))",
    ),
    (
      "align_content_center_wrapped_negative_space_gap__content_box_ltr", "1|M,M|(bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(bs=c;pos=r;h=10;cg=10;rg=10;ac=c;jc=c;fw=w#60,60,320,10(bs=c;pos=r;w=80%;h=20;fs=0#32,-35,256,20)(bs=c;pos=r;w=80%;h=20;fs=0#32,-5,256,20)(bs=c;pos=r;w=80%;h=20;fs=0#32,25,256,20)))",
    ),
    (
      "align_content_center_wrapped_negative_space_gap__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(dir=r;bs=c;pos=r;h=10;cg=10;rg=10;ac=c;jc=c;fw=w#60,60,320,10(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,-35,256,20)(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,-5,256,20)(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,25,256,20)))",
    ),
    (
      "align_content_end__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;ac=e;fd=c;fw=w#0,0,100,100(pos=r;w=50;h=10#50,0,50,10)(pos=r;w=50;h=10#50,10,50,10)(pos=r;w=50;h=10#50,20,50,10)(pos=r;w=50;h=10#50,30,50,10)(pos=r;w=50;h=10#50,40,50,10))",
    ),
    (
      "align_content_end__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;ac=e;fd=c;fw=w#0,0,100,100(dir=r;pos=r;w=50;h=10#0,0,50,10)(dir=r;pos=r;w=50;h=10#0,10,50,10)(dir=r;pos=r;w=50;h=10#0,20,50,10)(dir=r;pos=r;w=50;h=10#0,30,50,10)(dir=r;pos=r;w=50;h=10#0,40,50,10))",
    ),
    (
      "align_content_end__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;ac=e;fd=c;fw=w#0,0,100,100(bs=c;pos=r;w=50;h=10#50,0,50,10)(bs=c;pos=r;w=50;h=10#50,10,50,10)(bs=c;pos=r;w=50;h=10#50,20,50,10)(bs=c;pos=r;w=50;h=10#50,30,50,10)(bs=c;pos=r;w=50;h=10#50,40,50,10))",
    ),
    (
      "align_content_end__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;ac=e;fd=c;fw=w#0,0,100,100(dir=r;bs=c;pos=r;w=50;h=10#0,0,50,10)(dir=r;bs=c;pos=r;w=50;h=10#0,10,50,10)(dir=r;bs=c;pos=r;w=50;h=10#0,20,50,10)(dir=r;bs=c;pos=r;w=50;h=10#0,30,50,10)(dir=r;bs=c;pos=r;w=50;h=10#0,40,50,10))",
    ),
    (
      "align_content_end_single_line_negative_space__border_box_ltr", "1|M,M|(pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(pos=r;h=10;ac=e;jc=c#60,60,200,10(pos=r;w=80%;h=60;fs=0#20,0,160,60)))",
    ),
    (
      "align_content_end_single_line_negative_space__border_box_rtl", "1|M,M|(dir=r;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(dir=r;pos=r;h=10;ac=e;jc=c#60,60,200,10(dir=r;pos=r;w=80%;h=60;fs=0#20,0,160,60)))",
    ),
    (
      "align_content_end_single_line_negative_space__content_box_ltr", "1|M,M|(bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(bs=c;pos=r;h=10;ac=e;jc=c#60,60,320,10(bs=c;pos=r;w=80%;h=60;fs=0#32,0,256,60)))",
    ),
    (
      "align_content_end_single_line_negative_space__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(dir=r;bs=c;pos=r;h=10;ac=e;jc=c#60,60,320,10(dir=r;bs=c;pos=r;w=80%;h=60;fs=0#32,0,256,60)))",
    ),
    (
      "align_content_end_single_line_negative_space_gap__border_box_ltr", "1|M,M|(pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(pos=r;h=10;cg=10;rg=10;ac=e;jc=c#60,60,200,10(pos=r;w=80%;h=60;fs=0#20,0,160,60)))",
    ),
    (
      "align_content_end_single_line_negative_space_gap__border_box_rtl", "1|M,M|(dir=r;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(dir=r;pos=r;h=10;cg=10;rg=10;ac=e;jc=c#60,60,200,10(dir=r;pos=r;w=80%;h=60;fs=0#20,0,160,60)))",
    ),
    (
      "align_content_end_single_line_negative_space_gap__content_box_ltr", "1|M,M|(bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(bs=c;pos=r;h=10;cg=10;rg=10;ac=e;jc=c#60,60,320,10(bs=c;pos=r;w=80%;h=60;fs=0#32,0,256,60)))",
    ),
    (
      "align_content_end_single_line_negative_space_gap__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(dir=r;bs=c;pos=r;h=10;cg=10;rg=10;ac=e;jc=c#60,60,320,10(dir=r;bs=c;pos=r;w=80%;h=60;fs=0#32,0,256,60)))",
    ),
    (
      "align_content_end_wrapped_negative_space__border_box_ltr", "1|M,M|(pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(pos=r;h=10;ac=e;jc=c;fw=w#60,60,200,10(pos=r;w=80%;h=20;fs=0#20,-50,160,20)(pos=r;w=80%;h=20;fs=0#20,-30,160,20)(pos=r;w=80%;h=20;fs=0#20,-10,160,20)))",
    ),
    (
      "align_content_end_wrapped_negative_space__border_box_rtl", "1|M,M|(dir=r;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(dir=r;pos=r;h=10;ac=e;jc=c;fw=w#60,60,200,10(dir=r;pos=r;w=80%;h=20;fs=0#20,-50,160,20)(dir=r;pos=r;w=80%;h=20;fs=0#20,-30,160,20)(dir=r;pos=r;w=80%;h=20;fs=0#20,-10,160,20)))",
    ),
    (
      "align_content_end_wrapped_negative_space__content_box_ltr", "1|M,M|(bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(bs=c;pos=r;h=10;ac=e;jc=c;fw=w#60,60,320,10(bs=c;pos=r;w=80%;h=20;fs=0#32,-50,256,20)(bs=c;pos=r;w=80%;h=20;fs=0#32,-30,256,20)(bs=c;pos=r;w=80%;h=20;fs=0#32,-10,256,20)))",
    ),
    (
      "align_content_end_wrapped_negative_space__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(dir=r;bs=c;pos=r;h=10;ac=e;jc=c;fw=w#60,60,320,10(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,-50,256,20)(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,-30,256,20)(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,-10,256,20)))",
    ),
    (
      "align_content_end_wrapped_negative_space_gap__border_box_ltr", "1|M,M|(pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(pos=r;h=10;cg=10;rg=10;ac=e;jc=c;fw=w#60,60,200,10(pos=r;w=80%;h=20;fs=0#20,-70,160,20)(pos=r;w=80%;h=20;fs=0#20,-40,160,20)(pos=r;w=80%;h=20;fs=0#20,-10,160,20)))",
    ),
    (
      "align_content_end_wrapped_negative_space_gap__border_box_rtl", "1|M,M|(dir=r;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(dir=r;pos=r;h=10;cg=10;rg=10;ac=e;jc=c;fw=w#60,60,200,10(dir=r;pos=r;w=80%;h=20;fs=0#20,-70,160,20)(dir=r;pos=r;w=80%;h=20;fs=0#20,-40,160,20)(dir=r;pos=r;w=80%;h=20;fs=0#20,-10,160,20)))",
    ),
    (
      "align_content_end_wrapped_negative_space_gap__content_box_ltr", "1|M,M|(bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(bs=c;pos=r;h=10;cg=10;rg=10;ac=e;jc=c;fw=w#60,60,320,10(bs=c;pos=r;w=80%;h=20;fs=0#32,-70,256,20)(bs=c;pos=r;w=80%;h=20;fs=0#32,-40,256,20)(bs=c;pos=r;w=80%;h=20;fs=0#32,-10,256,20)))",
    ),
    (
      "align_content_end_wrapped_negative_space_gap__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(dir=r;bs=c;pos=r;h=10;cg=10;rg=10;ac=e;jc=c;fw=w#60,60,320,10(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,-70,256,20)(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,-40,256,20)(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,-10,256,20)))",
    ),
    (
      "align_content_flex_end__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;ac=fe;fd=c;fw=w#0,0,100,100(pos=r;w=50;h=10#50,0,50,10)(pos=r;w=50;h=10#50,10,50,10)(pos=r;w=50;h=10#50,20,50,10)(pos=r;w=50;h=10#50,30,50,10)(pos=r;w=50;h=10#50,40,50,10))",
    ),
    (
      "align_content_flex_end__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;ac=fe;fd=c;fw=w#0,0,100,100(dir=r;pos=r;w=50;h=10#0,0,50,10)(dir=r;pos=r;w=50;h=10#0,10,50,10)(dir=r;pos=r;w=50;h=10#0,20,50,10)(dir=r;pos=r;w=50;h=10#0,30,50,10)(dir=r;pos=r;w=50;h=10#0,40,50,10))",
    ),
    (
      "align_content_flex_end__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;ac=fe;fd=c;fw=w#0,0,100,100(bs=c;pos=r;w=50;h=10#50,0,50,10)(bs=c;pos=r;w=50;h=10#50,10,50,10)(bs=c;pos=r;w=50;h=10#50,20,50,10)(bs=c;pos=r;w=50;h=10#50,30,50,10)(bs=c;pos=r;w=50;h=10#50,40,50,10))",
    ),
    (
      "align_content_flex_end__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;ac=fe;fd=c;fw=w#0,0,100,100(dir=r;bs=c;pos=r;w=50;h=10#0,0,50,10)(dir=r;bs=c;pos=r;w=50;h=10#0,10,50,10)(dir=r;bs=c;pos=r;w=50;h=10#0,20,50,10)(dir=r;bs=c;pos=r;w=50;h=10#0,30,50,10)(dir=r;bs=c;pos=r;w=50;h=10#0,40,50,10))",
    ),
    (
      "align_content_flex_start__border_box_ltr", "1|M,M|(pos=a;w=130;h=100;ac=fs;fw=w#0,0,130,100(pos=r;w=50;h=10#0,0,50,10)(pos=r;w=50;h=10#50,0,50,10)(pos=r;w=50;h=10#0,10,50,10)(pos=r;w=50;h=10#50,10,50,10)(pos=r;w=50;h=10#0,20,50,10))",
    ),
    (
      "align_content_flex_start__border_box_rtl", "1|M,M|(dir=r;pos=a;w=130;h=100;ac=fs;fw=w#0,0,130,100(dir=r;pos=r;w=50;h=10#80,0,50,10)(dir=r;pos=r;w=50;h=10#30,0,50,10)(dir=r;pos=r;w=50;h=10#80,10,50,10)(dir=r;pos=r;w=50;h=10#30,10,50,10)(dir=r;pos=r;w=50;h=10#80,20,50,10))",
    ),
    (
      "align_content_flex_start__content_box_ltr", "1|M,M|(bs=c;pos=a;w=130;h=100;ac=fs;fw=w#0,0,130,100(bs=c;pos=r;w=50;h=10#0,0,50,10)(bs=c;pos=r;w=50;h=10#50,0,50,10)(bs=c;pos=r;w=50;h=10#0,10,50,10)(bs=c;pos=r;w=50;h=10#50,10,50,10)(bs=c;pos=r;w=50;h=10#0,20,50,10))",
    ),
    (
      "align_content_flex_start__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=130;h=100;ac=fs;fw=w#0,0,130,100(dir=r;bs=c;pos=r;w=50;h=10#80,0,50,10)(dir=r;bs=c;pos=r;w=50;h=10#30,0,50,10)(dir=r;bs=c;pos=r;w=50;h=10#80,10,50,10)(dir=r;bs=c;pos=r;w=50;h=10#30,10,50,10)(dir=r;bs=c;pos=r;w=50;h=10#80,20,50,10))",
    ),
    (
      "align_content_flex_start_with_flex__border_box_ltr", "1|M,M|(pos=a;w=100;h=120;ac=fs;fd=c;fw=w#0,0,100,120(pos=r;w=50;fb=0%;fg=1;fs=0#0,0,50,40)(pos=r;w=50;h=10;fb=0%;fg=1;fs=0#0,40,50,40)(pos=r;w=50#0,80,50,0)(pos=r;w=50;fb=0%;fg=1#0,80,50,40)(pos=r;w=50#0,120,50,0))",
    ),
    (
      "align_content_flex_start_with_flex__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=120;ac=fs;fd=c;fw=w#0,0,100,120(dir=r;pos=r;w=50;fb=0%;fg=1;fs=0#50,0,50,40)(dir=r;pos=r;w=50;h=10;fb=0%;fg=1;fs=0#50,40,50,40)(dir=r;pos=r;w=50#50,80,50,0)(dir=r;pos=r;w=50;fb=0%;fg=1#50,80,50,40)(dir=r;pos=r;w=50#50,120,50,0))",
    ),
    (
      "align_content_flex_start_with_flex__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=120;ac=fs;fd=c;fw=w#0,0,100,120(bs=c;pos=r;w=50;fb=0%;fg=1;fs=0#0,0,50,40)(bs=c;pos=r;w=50;h=10;fb=0%;fg=1;fs=0#0,40,50,40)(bs=c;pos=r;w=50#0,80,50,0)(bs=c;pos=r;w=50;fb=0%;fg=1#0,80,50,40)(bs=c;pos=r;w=50#0,120,50,0))",
    ),
    (
      "align_content_flex_start_with_flex__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=120;ac=fs;fd=c;fw=w#0,0,100,120(dir=r;bs=c;pos=r;w=50;fb=0%;fg=1;fs=0#50,0,50,40)(dir=r;bs=c;pos=r;w=50;h=10;fb=0%;fg=1;fs=0#50,40,50,40)(dir=r;bs=c;pos=r;w=50#50,80,50,0)(dir=r;bs=c;pos=r;w=50;fb=0%;fg=1#50,80,50,40)(dir=r;bs=c;pos=r;w=50#50,120,50,0))",
    ),
    (
      "align_content_flex_start_without_height_on_children__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;ac=fs;fd=c;fw=w#0,0,100,100(pos=r;w=50#0,0,50,0)(pos=r;w=50;h=10#0,0,50,10)(pos=r;w=50#0,10,50,0)(pos=r;w=50;h=10#0,10,50,10)(pos=r;w=50#0,20,50,0))",
    ),
    (
      "align_content_flex_start_without_height_on_children__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;ac=fs;fd=c;fw=w#0,0,100,100(dir=r;pos=r;w=50#50,0,50,0)(dir=r;pos=r;w=50;h=10#50,0,50,10)(dir=r;pos=r;w=50#50,10,50,0)(dir=r;pos=r;w=50;h=10#50,10,50,10)(dir=r;pos=r;w=50#50,20,50,0))",
    ),
    (
      "align_content_flex_start_without_height_on_children__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;ac=fs;fd=c;fw=w#0,0,100,100(bs=c;pos=r;w=50#0,0,50,0)(bs=c;pos=r;w=50;h=10#0,0,50,10)(bs=c;pos=r;w=50#0,10,50,0)(bs=c;pos=r;w=50;h=10#0,10,50,10)(bs=c;pos=r;w=50#0,20,50,0))",
    ),
    (
      "align_content_flex_start_without_height_on_children__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;ac=fs;fd=c;fw=w#0,0,100,100(dir=r;bs=c;pos=r;w=50#50,0,50,0)(dir=r;bs=c;pos=r;w=50;h=10#50,0,50,10)(dir=r;bs=c;pos=r;w=50#50,10,50,0)(dir=r;bs=c;pos=r;w=50;h=10#50,10,50,10)(dir=r;bs=c;pos=r;w=50#50,20,50,0))",
    ),
    (
      "align_content_not_stretch_with_align_items_stretch__border_box_ltr", "1|M,M|(pos=a;w=328;h=52;ac=fs;fw=w#0,0,328,52(pos=r;fd=c#0,0,272,44(pos=r;w=272;h=44#0,0,272,44))(pos=r;fd=c#272,0,56,44(pos=r;w=56;h=44#0,0,56,44)))",
    ),
    (
      "align_content_not_stretch_with_align_items_stretch__border_box_rtl", "1|M,M|(dir=r;pos=a;w=328;h=52;ac=fs;fw=w#0,0,328,52(dir=r;pos=r;fd=c#56,0,272,44(dir=r;pos=r;w=272;h=44#0,0,272,44))(dir=r;pos=r;fd=c#0,0,56,44(dir=r;pos=r;w=56;h=44#0,0,56,44)))",
    ),
    (
      "align_content_not_stretch_with_align_items_stretch__content_box_ltr", "1|M,M|(bs=c;pos=a;w=328;h=52;ac=fs;fw=w#0,0,328,52(bs=c;pos=r;fd=c#0,0,272,44(bs=c;pos=r;w=272;h=44#0,0,272,44))(bs=c;pos=r;fd=c#272,0,56,44(bs=c;pos=r;w=56;h=44#0,0,56,44)))",
    ),
    (
      "align_content_not_stretch_with_align_items_stretch__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=328;h=52;ac=fs;fw=w#0,0,328,52(dir=r;bs=c;pos=r;fd=c#56,0,272,44(dir=r;bs=c;pos=r;w=272;h=44#0,0,272,44))(dir=r;bs=c;pos=r;fd=c#0,0,56,44(dir=r;bs=c;pos=r;w=56;h=44#0,0,56,44)))",
    ),
    (
      "align_content_space_around_single_line__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;ac=sa#0,0,100,100(pos=r;w=50;h=10#0,0,17,10)(pos=r;w=50;h=10#17,0,16,10)(pos=r;w=50;h=10#33,0,17,10)(pos=r;w=50;h=10#50,0,17,10)(pos=r;w=50;h=10#67,0,16,10)(pos=r;w=50;h=10#83,0,17,10))",
    ),
    (
      "align_content_space_around_single_line__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;ac=sa#0,0,100,100(dir=r;pos=r;w=50;h=10#83,0,17,10)(dir=r;pos=r;w=50;h=10#67,0,16,10)(dir=r;pos=r;w=50;h=10#50,0,17,10)(dir=r;pos=r;w=50;h=10#33,0,17,10)(dir=r;pos=r;w=50;h=10#17,0,16,10)(dir=r;pos=r;w=50;h=10#0,0,17,10))",
    ),
    (
      "align_content_space_around_single_line__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;ac=sa#0,0,100,100(bs=c;pos=r;w=50;h=10#0,0,17,10)(bs=c;pos=r;w=50;h=10#17,0,16,10)(bs=c;pos=r;w=50;h=10#33,0,17,10)(bs=c;pos=r;w=50;h=10#50,0,17,10)(bs=c;pos=r;w=50;h=10#67,0,16,10)(bs=c;pos=r;w=50;h=10#83,0,17,10))",
    ),
    (
      "align_content_space_around_single_line__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;ac=sa#0,0,100,100(dir=r;bs=c;pos=r;w=50;h=10#83,0,17,10)(dir=r;bs=c;pos=r;w=50;h=10#67,0,16,10)(dir=r;bs=c;pos=r;w=50;h=10#50,0,17,10)(dir=r;bs=c;pos=r;w=50;h=10#33,0,17,10)(dir=r;bs=c;pos=r;w=50;h=10#17,0,16,10)(dir=r;bs=c;pos=r;w=50;h=10#0,0,17,10))",
    ),
    (
      "align_content_space_around_single_line_negative_space__border_box_ltr", "1|M,M|(pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(pos=r;h=10;ac=sa;jc=c#60,60,200,10(pos=r;w=80%;h=60;fs=0#20,0,160,60)))",
    ),
    (
      "align_content_space_around_single_line_negative_space__border_box_rtl", "1|M,M|(dir=r;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(dir=r;pos=r;h=10;ac=sa;jc=c#60,60,200,10(dir=r;pos=r;w=80%;h=60;fs=0#20,0,160,60)))",
    ),
    (
      "align_content_space_around_single_line_negative_space__content_box_ltr", "1|M,M|(bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(bs=c;pos=r;h=10;ac=sa;jc=c#60,60,320,10(bs=c;pos=r;w=80%;h=60;fs=0#32,0,256,60)))",
    ),
    (
      "align_content_space_around_single_line_negative_space__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(dir=r;bs=c;pos=r;h=10;ac=sa;jc=c#60,60,320,10(dir=r;bs=c;pos=r;w=80%;h=60;fs=0#32,0,256,60)))",
    ),
    (
      "align_content_space_around_single_line_negative_space_gap__border_box_ltr",
      "1|M,M|(pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(pos=r;h=10;cg=10;rg=10;ac=sa;jc=c#60,60,200,10(pos=r;w=80%;h=60;fs=0#20,0,160,60)))",
    ),
    (
      "align_content_space_around_single_line_negative_space_gap__border_box_rtl",
      "1|M,M|(dir=r;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(dir=r;pos=r;h=10;cg=10;rg=10;ac=sa;jc=c#60,60,200,10(dir=r;pos=r;w=80%;h=60;fs=0#20,0,160,60)))",
    ),
    (
      "align_content_space_around_single_line_negative_space_gap__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(bs=c;pos=r;h=10;cg=10;rg=10;ac=sa;jc=c#60,60,320,10(bs=c;pos=r;w=80%;h=60;fs=0#32,0,256,60)))",
    ),
    (
      "align_content_space_around_single_line_negative_space_gap__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(dir=r;bs=c;pos=r;h=10;cg=10;rg=10;ac=sa;jc=c#60,60,320,10(dir=r;bs=c;pos=r;w=80%;h=60;fs=0#32,0,256,60)))",
    ),
    (
      "align_content_space_around_wrapped__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;ac=sa;fw=w#0,0,100,100(pos=r;w=50;h=10#0,12,50,10)(pos=r;w=50;h=10#50,12,50,10)(pos=r;w=50;h=10#0,45,50,10)(pos=r;w=50;h=10#50,45,50,10)(pos=r;w=50;h=10#0,78,50,10)(pos=r;w=50;h=10#50,78,50,10))",
    ),
    (
      "align_content_space_around_wrapped__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;ac=sa;fw=w#0,0,100,100(dir=r;pos=r;w=50;h=10#50,12,50,10)(dir=r;pos=r;w=50;h=10#0,12,50,10)(dir=r;pos=r;w=50;h=10#50,45,50,10)(dir=r;pos=r;w=50;h=10#0,45,50,10)(dir=r;pos=r;w=50;h=10#50,78,50,10)(dir=r;pos=r;w=50;h=10#0,78,50,10))",
    ),
    (
      "align_content_space_around_wrapped__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;ac=sa;fw=w#0,0,100,100(bs=c;pos=r;w=50;h=10#0,12,50,10)(bs=c;pos=r;w=50;h=10#50,12,50,10)(bs=c;pos=r;w=50;h=10#0,45,50,10)(bs=c;pos=r;w=50;h=10#50,45,50,10)(bs=c;pos=r;w=50;h=10#0,78,50,10)(bs=c;pos=r;w=50;h=10#50,78,50,10))",
    ),
    (
      "align_content_space_around_wrapped__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;ac=sa;fw=w#0,0,100,100(dir=r;bs=c;pos=r;w=50;h=10#50,12,50,10)(dir=r;bs=c;pos=r;w=50;h=10#0,12,50,10)(dir=r;bs=c;pos=r;w=50;h=10#50,45,50,10)(dir=r;bs=c;pos=r;w=50;h=10#0,45,50,10)(dir=r;bs=c;pos=r;w=50;h=10#50,78,50,10)(dir=r;bs=c;pos=r;w=50;h=10#0,78,50,10))",
    ),
    (
      "align_content_space_around_wrapped_negative_space__border_box_ltr", "1|M,M|(pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(pos=r;h=10;ac=sa;jc=c;fw=w#60,60,200,10(pos=r;w=80%;h=20;fs=0#20,0,160,20)(pos=r;w=80%;h=20;fs=0#20,20,160,20)(pos=r;w=80%;h=20;fs=0#20,40,160,20)))",
    ),
    (
      "align_content_space_around_wrapped_negative_space__border_box_rtl", "1|M,M|(dir=r;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(dir=r;pos=r;h=10;ac=sa;jc=c;fw=w#60,60,200,10(dir=r;pos=r;w=80%;h=20;fs=0#20,0,160,20)(dir=r;pos=r;w=80%;h=20;fs=0#20,20,160,20)(dir=r;pos=r;w=80%;h=20;fs=0#20,40,160,20)))",
    ),
    (
      "align_content_space_around_wrapped_negative_space__content_box_ltr", "1|M,M|(bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(bs=c;pos=r;h=10;ac=sa;jc=c;fw=w#60,60,320,10(bs=c;pos=r;w=80%;h=20;fs=0#32,0,256,20)(bs=c;pos=r;w=80%;h=20;fs=0#32,20,256,20)(bs=c;pos=r;w=80%;h=20;fs=0#32,40,256,20)))",
    ),
    (
      "align_content_space_around_wrapped_negative_space__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(dir=r;bs=c;pos=r;h=10;ac=sa;jc=c;fw=w#60,60,320,10(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,0,256,20)(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,20,256,20)(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,40,256,20)))",
    ),
    (
      "align_content_space_around_wrapped_negative_space_gap__border_box_ltr", "1|M,M|(pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(pos=r;h=10;cg=10;rg=10;ac=sa;jc=c;fw=w#60,60,200,10(pos=r;w=80%;h=20;fs=0#20,0,160,20)(pos=r;w=80%;h=20;fs=0#20,30,160,20)(pos=r;w=80%;h=20;fs=0#20,60,160,20)))",
    ),
    (
      "align_content_space_around_wrapped_negative_space_gap__border_box_rtl", "1|M,M|(dir=r;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(dir=r;pos=r;h=10;cg=10;rg=10;ac=sa;jc=c;fw=w#60,60,200,10(dir=r;pos=r;w=80%;h=20;fs=0#20,0,160,20)(dir=r;pos=r;w=80%;h=20;fs=0#20,30,160,20)(dir=r;pos=r;w=80%;h=20;fs=0#20,60,160,20)))",
    ),
    (
      "align_content_space_around_wrapped_negative_space_gap__content_box_ltr", "1|M,M|(bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(bs=c;pos=r;h=10;cg=10;rg=10;ac=sa;jc=c;fw=w#60,60,320,10(bs=c;pos=r;w=80%;h=20;fs=0#32,0,256,20)(bs=c;pos=r;w=80%;h=20;fs=0#32,30,256,20)(bs=c;pos=r;w=80%;h=20;fs=0#32,60,256,20)))",
    ),
    (
      "align_content_space_around_wrapped_negative_space_gap__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(dir=r;bs=c;pos=r;h=10;cg=10;rg=10;ac=sa;jc=c;fw=w#60,60,320,10(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,0,256,20)(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,30,256,20)(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,60,256,20)))",
    ),
    (
      "align_content_space_around_wrapped_single__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;ac=sa;fw=w#0,0,100,100(pos=r;w=50;h=10#0,45,50,10))",
    ),
    (
      "align_content_space_around_wrapped_single__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;ac=sa;fw=w#0,0,100,100(dir=r;pos=r;w=50;h=10#50,45,50,10))",
    ),
    (
      "align_content_space_around_wrapped_single__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;ac=sa;fw=w#0,0,100,100(bs=c;pos=r;w=50;h=10#0,45,50,10))",
    ),
    (
      "align_content_space_around_wrapped_single__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;ac=sa;fw=w#0,0,100,100(dir=r;bs=c;pos=r;w=50;h=10#50,45,50,10))",
    ),
    (
      "align_content_space_between_single_line__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;ac=sb#0,0,100,100(pos=r;w=10;h=10#0,0,10,10)(pos=r;w=10;h=10#10,0,10,10)(pos=r;w=10;h=10#20,0,10,10)(pos=r;w=10;h=10#30,0,10,10)(pos=r;w=10;h=10#40,0,10,10)(pos=r;w=10;h=10#50,0,10,10))",
    ),
    (
      "align_content_space_between_single_line__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;ac=sb#0,0,100,100(dir=r;pos=r;w=10;h=10#90,0,10,10)(dir=r;pos=r;w=10;h=10#80,0,10,10)(dir=r;pos=r;w=10;h=10#70,0,10,10)(dir=r;pos=r;w=10;h=10#60,0,10,10)(dir=r;pos=r;w=10;h=10#50,0,10,10)(dir=r;pos=r;w=10;h=10#40,0,10,10))",
    ),
    (
      "align_content_space_between_single_line__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;ac=sb#0,0,100,100(bs=c;pos=r;w=10;h=10#0,0,10,10)(bs=c;pos=r;w=10;h=10#10,0,10,10)(bs=c;pos=r;w=10;h=10#20,0,10,10)(bs=c;pos=r;w=10;h=10#30,0,10,10)(bs=c;pos=r;w=10;h=10#40,0,10,10)(bs=c;pos=r;w=10;h=10#50,0,10,10))",
    ),
    (
      "align_content_space_between_single_line__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;ac=sb#0,0,100,100(dir=r;bs=c;pos=r;w=10;h=10#90,0,10,10)(dir=r;bs=c;pos=r;w=10;h=10#80,0,10,10)(dir=r;bs=c;pos=r;w=10;h=10#70,0,10,10)(dir=r;bs=c;pos=r;w=10;h=10#60,0,10,10)(dir=r;bs=c;pos=r;w=10;h=10#50,0,10,10)(dir=r;bs=c;pos=r;w=10;h=10#40,0,10,10))",
    ),
    (
      "align_content_space_between_single_line_negative_space__border_box_ltr", "1|M,M|(pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(pos=r;h=10;ac=sb;jc=c#60,60,200,10(pos=r;w=80%;h=60;fs=0#20,0,160,60)))",
    ),
    (
      "align_content_space_between_single_line_negative_space__border_box_rtl", "1|M,M|(dir=r;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(dir=r;pos=r;h=10;ac=sb;jc=c#60,60,200,10(dir=r;pos=r;w=80%;h=60;fs=0#20,0,160,60)))",
    ),
    (
      "align_content_space_between_single_line_negative_space__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(bs=c;pos=r;h=10;ac=sb;jc=c#60,60,320,10(bs=c;pos=r;w=80%;h=60;fs=0#32,0,256,60)))",
    ),
    (
      "align_content_space_between_single_line_negative_space__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(dir=r;bs=c;pos=r;h=10;ac=sb;jc=c#60,60,320,10(dir=r;bs=c;pos=r;w=80%;h=60;fs=0#32,0,256,60)))",
    ),
    (
      "align_content_space_between_single_line_negative_space_gap__border_box_ltr",
      "1|M,M|(pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(pos=r;h=10;cg=10;rg=10;ac=sb;jc=c#60,60,200,10(pos=r;w=80%;h=60;fs=0#20,0,160,60)))",
    ),
    (
      "align_content_space_between_single_line_negative_space_gap__border_box_rtl",
      "1|M,M|(dir=r;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(dir=r;pos=r;h=10;cg=10;rg=10;ac=sb;jc=c#60,60,200,10(dir=r;pos=r;w=80%;h=60;fs=0#20,0,160,60)))",
    ),
    (
      "align_content_space_between_single_line_negative_space_gap__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(bs=c;pos=r;h=10;cg=10;rg=10;ac=sb;jc=c#60,60,320,10(bs=c;pos=r;w=80%;h=60;fs=0#32,0,256,60)))",
    ),
    (
      "align_content_space_between_single_line_negative_space_gap__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(dir=r;bs=c;pos=r;h=10;cg=10;rg=10;ac=sb;jc=c#60,60,320,10(dir=r;bs=c;pos=r;w=80%;h=60;fs=0#32,0,256,60)))",
    ),
    (
      "align_content_space_between_wrapped__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;ac=sb;fw=w#0,0,100,100(pos=r;w=50;h=10#0,0,50,10)(pos=r;w=50;h=10#50,0,50,10)(pos=r;w=50;h=10#0,45,50,10)(pos=r;w=50;h=10#50,45,50,10)(pos=r;w=50;h=10#0,90,50,10)(pos=r;w=50;h=10#50,90,50,10))",
    ),
    (
      "align_content_space_between_wrapped__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;ac=sb;fw=w#0,0,100,100(dir=r;pos=r;w=50;h=10#50,0,50,10)(dir=r;pos=r;w=50;h=10#0,0,50,10)(dir=r;pos=r;w=50;h=10#50,45,50,10)(dir=r;pos=r;w=50;h=10#0,45,50,10)(dir=r;pos=r;w=50;h=10#50,90,50,10)(dir=r;pos=r;w=50;h=10#0,90,50,10))",
    ),
    (
      "align_content_space_between_wrapped__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;ac=sb;fw=w#0,0,100,100(bs=c;pos=r;w=50;h=10#0,0,50,10)(bs=c;pos=r;w=50;h=10#50,0,50,10)(bs=c;pos=r;w=50;h=10#0,45,50,10)(bs=c;pos=r;w=50;h=10#50,45,50,10)(bs=c;pos=r;w=50;h=10#0,90,50,10)(bs=c;pos=r;w=50;h=10#50,90,50,10))",
    ),
    (
      "align_content_space_between_wrapped__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;ac=sb;fw=w#0,0,100,100(dir=r;bs=c;pos=r;w=50;h=10#50,0,50,10)(dir=r;bs=c;pos=r;w=50;h=10#0,0,50,10)(dir=r;bs=c;pos=r;w=50;h=10#50,45,50,10)(dir=r;bs=c;pos=r;w=50;h=10#0,45,50,10)(dir=r;bs=c;pos=r;w=50;h=10#50,90,50,10)(dir=r;bs=c;pos=r;w=50;h=10#0,90,50,10))",
    ),
    (
      "align_content_space_between_wrapped_negative_space__border_box_ltr", "1|M,M|(pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(pos=r;h=10;ac=sb;jc=c;fw=w#60,60,200,10(pos=r;w=80%;h=20;fs=0#20,0,160,20)(pos=r;w=80%;h=20;fs=0#20,20,160,20)(pos=r;w=80%;h=20;fs=0#20,40,160,20)))",
    ),
    (
      "align_content_space_between_wrapped_negative_space__border_box_rtl", "1|M,M|(dir=r;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(dir=r;pos=r;h=10;ac=sb;jc=c;fw=w#60,60,200,10(dir=r;pos=r;w=80%;h=20;fs=0#20,0,160,20)(dir=r;pos=r;w=80%;h=20;fs=0#20,20,160,20)(dir=r;pos=r;w=80%;h=20;fs=0#20,40,160,20)))",
    ),
    (
      "align_content_space_between_wrapped_negative_space__content_box_ltr", "1|M,M|(bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(bs=c;pos=r;h=10;ac=sb;jc=c;fw=w#60,60,320,10(bs=c;pos=r;w=80%;h=20;fs=0#32,0,256,20)(bs=c;pos=r;w=80%;h=20;fs=0#32,20,256,20)(bs=c;pos=r;w=80%;h=20;fs=0#32,40,256,20)))",
    ),
    (
      "align_content_space_between_wrapped_negative_space__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(dir=r;bs=c;pos=r;h=10;ac=sb;jc=c;fw=w#60,60,320,10(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,0,256,20)(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,20,256,20)(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,40,256,20)))",
    ),
    (
      "align_content_space_between_wrapped_negative_space_gap__border_box_ltr", "1|M,M|(pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(pos=r;h=10;cg=10;rg=10;ac=sb;jc=c;fw=w#60,60,200,10(pos=r;w=80%;h=20;fs=0#20,0,160,20)(pos=r;w=80%;h=20;fs=0#20,30,160,20)(pos=r;w=80%;h=20;fs=0#20,60,160,20)))",
    ),
    (
      "align_content_space_between_wrapped_negative_space_gap__border_box_rtl", "1|M,M|(dir=r;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(dir=r;pos=r;h=10;cg=10;rg=10;ac=sb;jc=c;fw=w#60,60,200,10(dir=r;pos=r;w=80%;h=20;fs=0#20,0,160,20)(dir=r;pos=r;w=80%;h=20;fs=0#20,30,160,20)(dir=r;pos=r;w=80%;h=20;fs=0#20,60,160,20)))",
    ),
    (
      "align_content_space_between_wrapped_negative_space_gap__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(bs=c;pos=r;h=10;cg=10;rg=10;ac=sb;jc=c;fw=w#60,60,320,10(bs=c;pos=r;w=80%;h=20;fs=0#32,0,256,20)(bs=c;pos=r;w=80%;h=20;fs=0#32,30,256,20)(bs=c;pos=r;w=80%;h=20;fs=0#32,60,256,20)))",
    ),
    (
      "align_content_space_between_wrapped_negative_space_gap__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(dir=r;bs=c;pos=r;h=10;cg=10;rg=10;ac=sb;jc=c;fw=w#60,60,320,10(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,0,256,20)(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,30,256,20)(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,60,256,20)))",
    ),
    (
      "align_content_space_between_wrapped_single__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;ac=sb;fw=w#0,0,100,100(pos=r;w=50;h=10#0,0,50,10))",
    ),
    (
      "align_content_space_between_wrapped_single__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;ac=sb;fw=w#0,0,100,100(dir=r;pos=r;w=50;h=10#50,0,50,10))",
    ),
    (
      "align_content_space_between_wrapped_single__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;ac=sb;fw=w#0,0,100,100(bs=c;pos=r;w=50;h=10#0,0,50,10))",
    ),
    (
      "align_content_space_between_wrapped_single__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;ac=sb;fw=w#0,0,100,100(dir=r;bs=c;pos=r;w=50;h=10#50,0,50,10))",
    ),
  ])
}

///|
test "gentest/flex/part_3" {
  run_gentest_suite([
    (
      "align_content_space_evenly_single_line__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;ac=se#0,0,100,100(pos=r;w=10;h=10#0,0,10,10)(pos=r;w=10;h=10#10,0,10,10)(pos=r;w=10;h=10#20,0,10,10)(pos=r;w=10;h=10#30,0,10,10)(pos=r;w=10;h=10#40,0,10,10)(pos=r;w=10;h=10#50,0,10,10))",
    ),
    (
      "align_content_space_evenly_single_line__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;ac=se#0,0,100,100(dir=r;pos=r;w=10;h=10#90,0,10,10)(dir=r;pos=r;w=10;h=10#80,0,10,10)(dir=r;pos=r;w=10;h=10#70,0,10,10)(dir=r;pos=r;w=10;h=10#60,0,10,10)(dir=r;pos=r;w=10;h=10#50,0,10,10)(dir=r;pos=r;w=10;h=10#40,0,10,10))",
    ),
    (
      "align_content_space_evenly_single_line__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;ac=se#0,0,100,100(bs=c;pos=r;w=10;h=10#0,0,10,10)(bs=c;pos=r;w=10;h=10#10,0,10,10)(bs=c;pos=r;w=10;h=10#20,0,10,10)(bs=c;pos=r;w=10;h=10#30,0,10,10)(bs=c;pos=r;w=10;h=10#40,0,10,10)(bs=c;pos=r;w=10;h=10#50,0,10,10))",
    ),
    (
      "align_content_space_evenly_single_line__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;ac=se#0,0,100,100(dir=r;bs=c;pos=r;w=10;h=10#90,0,10,10)(dir=r;bs=c;pos=r;w=10;h=10#80,0,10,10)(dir=r;bs=c;pos=r;w=10;h=10#70,0,10,10)(dir=r;bs=c;pos=r;w=10;h=10#60,0,10,10)(dir=r;bs=c;pos=r;w=10;h=10#50,0,10,10)(dir=r;bs=c;pos=r;w=10;h=10#40,0,10,10))",
    ),
    (
      "align_content_space_evenly_single_line_negative_space__border_box_ltr", "1|M,M|(pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(pos=r;h=10;ac=se;jc=c#60,60,200,10(pos=r;w=80%;h=60;fs=0#20,0,160,60)))",
    ),
    (
      "align_content_space_evenly_single_line_negative_space__border_box_rtl", "1|M,M|(dir=r;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(dir=r;pos=r;h=10;ac=se;jc=c#60,60,200,10(dir=r;pos=r;w=80%;h=60;fs=0#20,0,160,60)))",
    ),
    (
      "align_content_space_evenly_single_line_negative_space__content_box_ltr", "1|M,M|(bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(bs=c;pos=r;h=10;ac=se;jc=c#60,60,320,10(bs=c;pos=r;w=80%;h=60;fs=0#32,0,256,60)))",
    ),
    (
      "align_content_space_evenly_single_line_negative_space__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(dir=r;bs=c;pos=r;h=10;ac=se;jc=c#60,60,320,10(dir=r;bs=c;pos=r;w=80%;h=60;fs=0#32,0,256,60)))",
    ),
    (
      "align_content_space_evenly_single_line_negative_space_gap__border_box_ltr",
      "1|M,M|(pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(pos=r;h=10;cg=10;rg=10;ac=se;jc=c#60,60,200,10(pos=r;w=80%;h=60;fs=0#20,0,160,60)))",
    ),
    (
      "align_content_space_evenly_single_line_negative_space_gap__border_box_rtl",
      "1|M,M|(dir=r;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(dir=r;pos=r;h=10;cg=10;rg=10;ac=se;jc=c#60,60,200,10(dir=r;pos=r;w=80%;h=60;fs=0#20,0,160,60)))",
    ),
    (
      "align_content_space_evenly_single_line_negative_space_gap__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(bs=c;pos=r;h=10;cg=10;rg=10;ac=se;jc=c#60,60,320,10(bs=c;pos=r;w=80%;h=60;fs=0#32,0,256,60)))",
    ),
    (
      "align_content_space_evenly_single_line_negative_space_gap__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(dir=r;bs=c;pos=r;h=10;cg=10;rg=10;ac=se;jc=c#60,60,320,10(dir=r;bs=c;pos=r;w=80%;h=60;fs=0#32,0,256,60)))",
    ),
    (
      "align_content_space_evenly_wrapped__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;ac=se;fw=w#0,0,100,100(pos=r;w=50;h=10#0,18,50,10)(pos=r;w=50;h=10#50,18,50,10)(pos=r;w=50;h=10#0,45,50,10)(pos=r;w=50;h=10#50,45,50,10)(pos=r;w=50;h=10#0,73,50,10)(pos=r;w=50;h=10#50,73,50,10))",
    ),
    (
      "align_content_space_evenly_wrapped__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;ac=se;fw=w#0,0,100,100(dir=r;pos=r;w=50;h=10#50,18,50,10)(dir=r;pos=r;w=50;h=10#0,18,50,10)(dir=r;pos=r;w=50;h=10#50,45,50,10)(dir=r;pos=r;w=50;h=10#0,45,50,10)(dir=r;pos=r;w=50;h=10#50,73,50,10)(dir=r;pos=r;w=50;h=10#0,73,50,10))",
    ),
    (
      "align_content_space_evenly_wrapped__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;ac=se;fw=w#0,0,100,100(bs=c;pos=r;w=50;h=10#0,18,50,10)(bs=c;pos=r;w=50;h=10#50,18,50,10)(bs=c;pos=r;w=50;h=10#0,45,50,10)(bs=c;pos=r;w=50;h=10#50,45,50,10)(bs=c;pos=r;w=50;h=10#0,73,50,10)(bs=c;pos=r;w=50;h=10#50,73,50,10))",
    ),
    (
      "align_content_space_evenly_wrapped__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;ac=se;fw=w#0,0,100,100(dir=r;bs=c;pos=r;w=50;h=10#50,18,50,10)(dir=r;bs=c;pos=r;w=50;h=10#0,18,50,10)(dir=r;bs=c;pos=r;w=50;h=10#50,45,50,10)(dir=r;bs=c;pos=r;w=50;h=10#0,45,50,10)(dir=r;bs=c;pos=r;w=50;h=10#50,73,50,10)(dir=r;bs=c;pos=r;w=50;h=10#0,73,50,10))",
    ),
    (
      "align_content_space_evenly_wrapped_negative_space__border_box_ltr", "1|M,M|(pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(pos=r;h=10;ac=se;jc=c;fw=w#60,60,200,10(pos=r;w=80%;h=20;fs=0#20,0,160,20)(pos=r;w=80%;h=20;fs=0#20,20,160,20)(pos=r;w=80%;h=20;fs=0#20,40,160,20)))",
    ),
    (
      "align_content_space_evenly_wrapped_negative_space__border_box_rtl", "1|M,M|(dir=r;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(dir=r;pos=r;h=10;ac=se;jc=c;fw=w#60,60,200,10(dir=r;pos=r;w=80%;h=20;fs=0#20,0,160,20)(dir=r;pos=r;w=80%;h=20;fs=0#20,20,160,20)(dir=r;pos=r;w=80%;h=20;fs=0#20,40,160,20)))",
    ),
    (
      "align_content_space_evenly_wrapped_negative_space__content_box_ltr", "1|M,M|(bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(bs=c;pos=r;h=10;ac=se;jc=c;fw=w#60,60,320,10(bs=c;pos=r;w=80%;h=20;fs=0#32,0,256,20)(bs=c;pos=r;w=80%;h=20;fs=0#32,20,256,20)(bs=c;pos=r;w=80%;h=20;fs=0#32,40,256,20)))",
    ),
    (
      "align_content_space_evenly_wrapped_negative_space__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(dir=r;bs=c;pos=r;h=10;ac=se;jc=c;fw=w#60,60,320,10(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,0,256,20)(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,20,256,20)(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,40,256,20)))",
    ),
    (
      "align_content_space_evenly_wrapped_negative_space_gap__border_box_ltr", "1|M,M|(pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(pos=r;h=10;cg=10;rg=10;ac=se;jc=c;fw=w#60,60,200,10(pos=r;w=80%;h=20;fs=0#20,0,160,20)(pos=r;w=80%;h=20;fs=0#20,30,160,20)(pos=r;w=80%;h=20;fs=0#20,60,160,20)))",
    ),
    (
      "align_content_space_evenly_wrapped_negative_space_gap__border_box_rtl", "1|M,M|(dir=r;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(dir=r;pos=r;h=10;cg=10;rg=10;ac=se;jc=c;fw=w#60,60,200,10(dir=r;pos=r;w=80%;h=20;fs=0#20,0,160,20)(dir=r;pos=r;w=80%;h=20;fs=0#20,30,160,20)(dir=r;pos=r;w=80%;h=20;fs=0#20,60,160,20)))",
    ),
    (
      "align_content_space_evenly_wrapped_negative_space_gap__content_box_ltr", "1|M,M|(bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(bs=c;pos=r;h=10;cg=10;rg=10;ac=se;jc=c;fw=w#60,60,320,10(bs=c;pos=r;w=80%;h=20;fs=0#32,0,256,20)(bs=c;pos=r;w=80%;h=20;fs=0#32,30,256,20)(bs=c;pos=r;w=80%;h=20;fs=0#32,60,256,20)))",
    ),
    (
      "align_content_space_evenly_wrapped_negative_space_gap__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(dir=r;bs=c;pos=r;h=10;cg=10;rg=10;ac=se;jc=c;fw=w#60,60,320,10(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,0,256,20)(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,30,256,20)(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,60,256,20)))",
    ),
    (
      "align_content_space_evenly_wrapped_single__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;ac=sb;fw=w#0,0,100,100(pos=r;w=50;h=10#0,0,50,10))",
    ),
    (
      "align_content_space_evenly_wrapped_single__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;ac=sb;fw=w#0,0,100,100(dir=r;pos=r;w=50;h=10#50,0,50,10))",
    ),
    (
      "align_content_space_evenly_wrapped_single__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;ac=sb;fw=w#0,0,100,100(bs=c;pos=r;w=50;h=10#0,0,50,10))",
    ),
    (
      "align_content_space_evenly_wrapped_single__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;ac=sb;fw=w#0,0,100,100(dir=r;bs=c;pos=r;w=50;h=10#50,0,50,10))",
    ),
    (
      "align_content_spacearound__border_box_ltr", "1|M,M|(pos=a;w=140;h=120;ac=sa;fw=w#0,0,140,120(pos=r;w=50;h=10#0,15,50,10)(pos=r;w=50;h=10#50,15,50,10)(pos=r;w=50;h=10#0,55,50,10)(pos=r;w=50;h=10#50,55,50,10)(pos=r;w=50;h=10#0,95,50,10))",
    ),
    (
      "align_content_spacearound__border_box_rtl", "1|M,M|(dir=r;pos=a;w=140;h=120;ac=sa;fw=w#0,0,140,120(dir=r;pos=r;w=50;h=10#90,15,50,10)(dir=r;pos=r;w=50;h=10#40,15,50,10)(dir=r;pos=r;w=50;h=10#90,55,50,10)(dir=r;pos=r;w=50;h=10#40,55,50,10)(dir=r;pos=r;w=50;h=10#90,95,50,10))",
    ),
    (
      "align_content_spacearound__content_box_ltr", "1|M,M|(bs=c;pos=a;w=140;h=120;ac=sa;fw=w#0,0,140,120(bs=c;pos=r;w=50;h=10#0,15,50,10)(bs=c;pos=r;w=50;h=10#50,15,50,10)(bs=c;pos=r;w=50;h=10#0,55,50,10)(bs=c;pos=r;w=50;h=10#50,55,50,10)(bs=c;pos=r;w=50;h=10#0,95,50,10))",
    ),
    (
      "align_content_spacearound__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=140;h=120;ac=sa;fw=w#0,0,140,120(dir=r;bs=c;pos=r;w=50;h=10#90,15,50,10)(dir=r;bs=c;pos=r;w=50;h=10#40,15,50,10)(dir=r;bs=c;pos=r;w=50;h=10#90,55,50,10)(dir=r;bs=c;pos=r;w=50;h=10#40,55,50,10)(dir=r;bs=c;pos=r;w=50;h=10#90,95,50,10))",
    ),
    (
      "align_content_spacebetween__border_box_ltr", "1|M,M|(pos=a;w=130;h=100;ac=sb;fw=w#0,0,130,100(pos=r;w=50;h=10#0,0,50,10)(pos=r;w=50;h=10#50,0,50,10)(pos=r;w=50;h=10#0,45,50,10)(pos=r;w=50;h=10#50,45,50,10)(pos=r;w=50;h=10#0,90,50,10))",
    ),
    (
      "align_content_spacebetween__border_box_rtl", "1|M,M|(dir=r;pos=a;w=130;h=100;ac=sb;fw=w#0,0,130,100(dir=r;pos=r;w=50;h=10#80,0,50,10)(dir=r;pos=r;w=50;h=10#30,0,50,10)(dir=r;pos=r;w=50;h=10#80,45,50,10)(dir=r;pos=r;w=50;h=10#30,45,50,10)(dir=r;pos=r;w=50;h=10#80,90,50,10))",
    ),
    (
      "align_content_spacebetween__content_box_ltr", "1|M,M|(bs=c;pos=a;w=130;h=100;ac=sb;fw=w#0,0,130,100(bs=c;pos=r;w=50;h=10#0,0,50,10)(bs=c;pos=r;w=50;h=10#50,0,50,10)(bs=c;pos=r;w=50;h=10#0,45,50,10)(bs=c;pos=r;w=50;h=10#50,45,50,10)(bs=c;pos=r;w=50;h=10#0,90,50,10))",
    ),
    (
      "align_content_spacebetween__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=130;h=100;ac=sb;fw=w#0,0,130,100(dir=r;bs=c;pos=r;w=50;h=10#80,0,50,10)(dir=r;bs=c;pos=r;w=50;h=10#30,0,50,10)(dir=r;bs=c;pos=r;w=50;h=10#80,45,50,10)(dir=r;bs=c;pos=r;w=50;h=10#30,45,50,10)(dir=r;bs=c;pos=r;w=50;h=10#80,90,50,10))",
    ),
    (
      "align_content_start__border_box_ltr", "1|M,M|(pos=a;w=130;h=100;ac=s;fw=w#0,0,130,100(pos=r;w=50;h=10#0,0,50,10)(pos=r;w=50;h=10#50,0,50,10)(pos=r;w=50;h=10#0,10,50,10)(pos=r;w=50;h=10#50,10,50,10)(pos=r;w=50;h=10#0,20,50,10))",
    ),
    (
      "align_content_start__border_box_rtl", "1|M,M|(dir=r;pos=a;w=130;h=100;ac=s;fw=w#0,0,130,100(dir=r;pos=r;w=50;h=10#80,0,50,10)(dir=r;pos=r;w=50;h=10#30,0,50,10)(dir=r;pos=r;w=50;h=10#80,10,50,10)(dir=r;pos=r;w=50;h=10#30,10,50,10)(dir=r;pos=r;w=50;h=10#80,20,50,10))",
    ),
    (
      "align_content_start__content_box_ltr", "1|M,M|(bs=c;pos=a;w=130;h=100;ac=s;fw=w#0,0,130,100(bs=c;pos=r;w=50;h=10#0,0,50,10)(bs=c;pos=r;w=50;h=10#50,0,50,10)(bs=c;pos=r;w=50;h=10#0,10,50,10)(bs=c;pos=r;w=50;h=10#50,10,50,10)(bs=c;pos=r;w=50;h=10#0,20,50,10))",
    ),
    (
      "align_content_start__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=130;h=100;ac=s;fw=w#0,0,130,100(dir=r;bs=c;pos=r;w=50;h=10#80,0,50,10)(dir=r;bs=c;pos=r;w=50;h=10#30,0,50,10)(dir=r;bs=c;pos=r;w=50;h=10#80,10,50,10)(dir=r;bs=c;pos=r;w=50;h=10#30,10,50,10)(dir=r;bs=c;pos=r;w=50;h=10#80,20,50,10))",
    ),
    (
      "align_content_start_single_line_negative_space__border_box_ltr", "1|M,M|(pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(pos=r;h=10;ac=s;jc=c#60,60,200,10(pos=r;w=80%;h=60;fs=0#20,0,160,60)))",
    ),
    (
      "align_content_start_single_line_negative_space__border_box_rtl", "1|M,M|(dir=r;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(dir=r;pos=r;h=10;ac=s;jc=c#60,60,200,10(dir=r;pos=r;w=80%;h=60;fs=0#20,0,160,60)))",
    ),
    (
      "align_content_start_single_line_negative_space__content_box_ltr", "1|M,M|(bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(bs=c;pos=r;h=10;ac=s;jc=c#60,60,320,10(bs=c;pos=r;w=80%;h=60;fs=0#32,0,256,60)))",
    ),
    (
      "align_content_start_single_line_negative_space__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(dir=r;bs=c;pos=r;h=10;ac=s;jc=c#60,60,320,10(dir=r;bs=c;pos=r;w=80%;h=60;fs=0#32,0,256,60)))",
    ),
    (
      "align_content_start_single_line_negative_space_gap__border_box_ltr", "1|M,M|(pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(pos=r;h=10;cg=10;rg=10;ac=s;jc=c#60,60,200,10(pos=r;w=80%;h=60;fs=0#20,0,160,60)))",
    ),
    (
      "align_content_start_single_line_negative_space_gap__border_box_rtl", "1|M,M|(dir=r;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(dir=r;pos=r;h=10;cg=10;rg=10;ac=s;jc=c#60,60,200,10(dir=r;pos=r;w=80%;h=60;fs=0#20,0,160,60)))",
    ),
    (
      "align_content_start_single_line_negative_space_gap__content_box_ltr", "1|M,M|(bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(bs=c;pos=r;h=10;cg=10;rg=10;ac=s;jc=c#60,60,320,10(bs=c;pos=r;w=80%;h=60;fs=0#32,0,256,60)))",
    ),
    (
      "align_content_start_single_line_negative_space_gap__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(dir=r;bs=c;pos=r;h=10;cg=10;rg=10;ac=s;jc=c#60,60,320,10(dir=r;bs=c;pos=r;w=80%;h=60;fs=0#32,0,256,60)))",
    ),
    (
      "align_content_start_wrapped_negative_space__border_box_ltr", "1|M,M|(pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(pos=r;h=10;ac=s;jc=c;fw=w#60,60,200,10(pos=r;w=80%;h=20;fs=0#20,0,160,20)(pos=r;w=80%;h=20;fs=0#20,20,160,20)(pos=r;w=80%;h=20;fs=0#20,40,160,20)))",
    ),
    (
      "align_content_start_wrapped_negative_space__border_box_rtl", "1|M,M|(dir=r;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(dir=r;pos=r;h=10;ac=s;jc=c;fw=w#60,60,200,10(dir=r;pos=r;w=80%;h=20;fs=0#20,0,160,20)(dir=r;pos=r;w=80%;h=20;fs=0#20,20,160,20)(dir=r;pos=r;w=80%;h=20;fs=0#20,40,160,20)))",
    ),
    (
      "align_content_start_wrapped_negative_space__content_box_ltr", "1|M,M|(bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(bs=c;pos=r;h=10;ac=s;jc=c;fw=w#60,60,320,10(bs=c;pos=r;w=80%;h=20;fs=0#32,0,256,20)(bs=c;pos=r;w=80%;h=20;fs=0#32,20,256,20)(bs=c;pos=r;w=80%;h=20;fs=0#32,40,256,20)))",
    ),
    (
      "align_content_start_wrapped_negative_space__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(dir=r;bs=c;pos=r;h=10;ac=s;jc=c;fw=w#60,60,320,10(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,0,256,20)(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,20,256,20)(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,40,256,20)))",
    ),
    (
      "align_content_stretch__border_box_ltr", "1|M,M|(pos=a;w=150;h=100;ac=st;fd=c;fw=w#0,0,150,100(pos=r;w=50#0,0,50,0)(pos=r;w=50#0,0,50,0)(pos=r;w=50#0,0,50,0)(pos=r;w=50#0,0,50,0)(pos=r;w=50#0,0,50,0))",
    ),
    (
      "align_content_stretch__border_box_rtl", "1|M,M|(dir=r;pos=a;w=150;h=100;ac=st;fd=c;fw=w#0,0,150,100(dir=r;pos=r;w=50#100,0,50,0)(dir=r;pos=r;w=50#100,0,50,0)(dir=r;pos=r;w=50#100,0,50,0)(dir=r;pos=r;w=50#100,0,50,0)(dir=r;pos=r;w=50#100,0,50,0))",
    ),
    (
      "align_content_stretch__content_box_ltr", "1|M,M|(bs=c;pos=a;w=150;h=100;ac=st;fd=c;fw=w#0,0,150,100(bs=c;pos=r;w=50#0,0,50,0)(bs=c;pos=r;w=50#0,0,50,0)(bs=c;pos=r;w=50#0,0,50,0)(bs=c;pos=r;w=50#0,0,50,0)(bs=c;pos=r;w=50#0,0,50,0))",
    ),
    (
      "align_content_stretch__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=150;h=100;ac=st;fd=c;fw=w#0,0,150,100(dir=r;bs=c;pos=r;w=50#100,0,50,0)(dir=r;bs=c;pos=r;w=50#100,0,50,0)(dir=r;bs=c;pos=r;w=50#100,0,50,0)(dir=r;bs=c;pos=r;w=50#100,0,50,0)(dir=r;bs=c;pos=r;w=50#100,0,50,0))",
    ),
    (
      "align_content_stretch_column__border_box_ltr", "1|M,M|(pos=a;w=100;h=150;ac=st;fd=c;fw=w#0,0,100,150(pos=r;h=50;fd=c#0,0,50,50(pos=r;fb=0%;fg=1#0,0,50,50))(pos=r;h=50;fb=0%;fg=1#0,50,50,0)(pos=r;h=50#0,50,50,50)(pos=r;h=50#0,100,50,50)(pos=r;h=50#50,0,50,50))",
    ),
    (
      "align_content_stretch_column__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=150;ac=st;fd=c;fw=w#0,0,100,150(dir=r;pos=r;h=50;fd=c#50,0,50,50(dir=r;pos=r;fb=0%;fg=1#0,0,50,50))(dir=r;pos=r;h=50;fb=0%;fg=1#50,50,50,0)(dir=r;pos=r;h=50#50,50,50,50)(dir=r;pos=r;h=50#50,100,50,50)(dir=r;pos=r;h=50#0,0,50,50))",
    ),
    (
      "align_content_stretch_column__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=150;ac=st;fd=c;fw=w#0,0,100,150(bs=c;pos=r;h=50;fd=c#0,0,50,50(bs=c;pos=r;fb=0%;fg=1#0,0,50,50))(bs=c;pos=r;h=50;fb=0%;fg=1#0,50,50,0)(bs=c;pos=r;h=50#0,50,50,50)(bs=c;pos=r;h=50#0,100,50,50)(bs=c;pos=r;h=50#50,0,50,50))",
    ),
    (
      "align_content_stretch_column__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=150;ac=st;fd=c;fw=w#0,0,100,150(dir=r;bs=c;pos=r;h=50;fd=c#50,0,50,50(dir=r;bs=c;pos=r;fb=0%;fg=1#0,0,50,50))(dir=r;bs=c;pos=r;h=50;fb=0%;fg=1#50,50,50,0)(dir=r;bs=c;pos=r;h=50#50,50,50,50)(dir=r;bs=c;pos=r;h=50#50,100,50,50)(dir=r;bs=c;pos=r;h=50#0,0,50,50))",
    ),
    (
      "align_content_stretch_is_not_overriding_align_items__border_box_ltr", "1|M,M|(pos=a;ac=st#0,0,100,100(pos=r;w=100;h=100;ai=c;ac=st#0,0,100,100(pos=r;w=10;h=10;ac=st#0,45,10,10)))",
    ),
    (
      "align_content_stretch_is_not_overriding_align_items__border_box_rtl", "1|M,M|(dir=r;pos=a;ac=st#0,0,100,100(dir=r;pos=r;w=100;h=100;ai=c;ac=st#0,0,100,100(dir=r;pos=r;w=10;h=10;ac=st#90,45,10,10)))",
    ),
    (
      "align_content_stretch_is_not_overriding_align_items__content_box_ltr", "1|M,M|(bs=c;pos=a;ac=st#0,0,100,100(bs=c;pos=r;w=100;h=100;ai=c;ac=st#0,0,100,100(bs=c;pos=r;w=10;h=10;ac=st#0,45,10,10)))",
    ),
    (
      "align_content_stretch_is_not_overriding_align_items__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;ac=st#0,0,100,100(dir=r;bs=c;pos=r;w=100;h=100;ai=c;ac=st#0,0,100,100(dir=r;bs=c;pos=r;w=10;h=10;ac=st#90,45,10,10)))",
    ),
    (
      "align_content_stretch_row__border_box_ltr", "1|M,M|(pos=a;w=150;h=100;ac=st;fw=w#0,0,150,100(pos=r;w=50#0,0,50,50)(pos=r;w=50#50,0,50,50)(pos=r;w=50#100,0,50,50)(pos=r;w=50#0,50,50,50)(pos=r;w=50#50,50,50,50))",
    ),
    (
      "align_content_stretch_row__border_box_rtl", "1|M,M|(dir=r;pos=a;w=150;h=100;ac=st;fw=w#0,0,150,100(dir=r;pos=r;w=50#100,0,50,50)(dir=r;pos=r;w=50#50,0,50,50)(dir=r;pos=r;w=50#0,0,50,50)(dir=r;pos=r;w=50#100,50,50,50)(dir=r;pos=r;w=50#50,50,50,50))",
    ),
    (
      "align_content_stretch_row__content_box_ltr", "1|M,M|(bs=c;pos=a;w=150;h=100;ac=st;fw=w#0,0,150,100(bs=c;pos=r;w=50#0,0,50,50)(bs=c;pos=r;w=50#50,0,50,50)(bs=c;pos=r;w=50#100,0,50,50)(bs=c;pos=r;w=50#0,50,50,50)(bs=c;pos=r;w=50#50,50,50,50))",
    ),
    (
      "align_content_stretch_row__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=150;h=100;ac=st;fw=w#0,0,150,100(dir=r;bs=c;pos=r;w=50#100,0,50,50)(dir=r;bs=c;pos=r;w=50#50,0,50,50)(dir=r;bs=c;pos=r;w=50#0,0,50,50)(dir=r;bs=c;pos=r;w=50#100,50,50,50)(dir=r;bs=c;pos=r;w=50#50,50,50,50))",
    ),
    (
      "align_content_stretch_row_with_children__border_box_ltr", "1|M,M|(pos=a;w=150;h=100;ac=st;fw=w#0,0,150,100(pos=r;w=50;fd=c#0,0,50,50(pos=r;fb=0%;fg=1#0,0,50,50))(pos=r;w=50#50,0,50,50)(pos=r;w=50#100,0,50,50)(pos=r;w=50#0,50,50,50)(pos=r;w=50#50,50,50,50))",
    ),
    (
      "align_content_stretch_row_with_children__border_box_rtl", "1|M,M|(dir=r;pos=a;w=150;h=100;ac=st;fw=w#0,0,150,100(dir=r;pos=r;w=50;fd=c#100,0,50,50(dir=r;pos=r;fb=0%;fg=1#0,0,50,50))(dir=r;pos=r;w=50#50,0,50,50)(dir=r;pos=r;w=50#0,0,50,50)(dir=r;pos=r;w=50#100,50,50,50)(dir=r;pos=r;w=50#50,50,50,50))",
    ),
    (
      "align_content_stretch_row_with_children__content_box_ltr", "1|M,M|(bs=c;pos=a;w=150;h=100;ac=st;fw=w#0,0,150,100(bs=c;pos=r;w=50;fd=c#0,0,50,50(bs=c;pos=r;fb=0%;fg=1#0,0,50,50))(bs=c;pos=r;w=50#50,0,50,50)(bs=c;pos=r;w=50#100,0,50,50)(bs=c;pos=r;w=50#0,50,50,50)(bs=c;pos=r;w=50#50,50,50,50))",
    ),
    (
      "align_content_stretch_row_with_children__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=150;h=100;ac=st;fw=w#0,0,150,100(dir=r;bs=c;pos=r;w=50;fd=c#100,0,50,50(dir=r;bs=c;pos=r;fb=0%;fg=1#0,0,50,50))(dir=r;bs=c;pos=r;w=50#50,0,50,50)(dir=r;bs=c;pos=r;w=50#0,0,50,50)(dir=r;bs=c;pos=r;w=50#100,50,50,50)(dir=r;bs=c;pos=r;w=50#50,50,50,50))",
    ),
    (
      "align_content_stretch_row_with_fixed_height__border_box_ltr", "1|M,M|(pos=a;w=150;h=100;ac=st;fw=w#0,0,150,100(pos=r;w=50#0,0,50,80)(pos=r;w=50;h=60#50,0,50,60)(pos=r;w=50#100,0,50,80)(pos=r;w=50#0,80,50,20)(pos=r;w=50#50,80,50,20))",
    ),
    (
      "align_content_stretch_row_with_fixed_height__border_box_rtl", "1|M,M|(dir=r;pos=a;w=150;h=100;ac=st;fw=w#0,0,150,100(dir=r;pos=r;w=50#100,0,50,80)(dir=r;pos=r;w=50;h=60#50,0,50,60)(dir=r;pos=r;w=50#0,0,50,80)(dir=r;pos=r;w=50#100,80,50,20)(dir=r;pos=r;w=50#50,80,50,20))",
    ),
    (
      "align_content_stretch_row_with_fixed_height__content_box_ltr", "1|M,M|(bs=c;pos=a;w=150;h=100;ac=st;fw=w#0,0,150,100(bs=c;pos=r;w=50#0,0,50,80)(bs=c;pos=r;w=50;h=60#50,0,50,60)(bs=c;pos=r;w=50#100,0,50,80)(bs=c;pos=r;w=50#0,80,50,20)(bs=c;pos=r;w=50#50,80,50,20))",
    ),
    (
      "align_content_stretch_row_with_fixed_height__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=150;h=100;ac=st;fw=w#0,0,150,100(dir=r;bs=c;pos=r;w=50#100,0,50,80)(dir=r;bs=c;pos=r;w=50;h=60#50,0,50,60)(dir=r;bs=c;pos=r;w=50#0,0,50,80)(dir=r;bs=c;pos=r;w=50#100,80,50,20)(dir=r;bs=c;pos=r;w=50#50,80,50,20))",
    ),
    (
      "align_content_stretch_row_with_flex__border_box_ltr", "1|M,M|(pos=a;w=150;h=100;ac=st;fw=w#0,0,150,100(pos=r;w=50#0,0,50,100)(pos=r;w=50;fb=0%;fg=1#50,0,0,100)(pos=r;w=50#50,0,50,100)(pos=r;w=50;fb=0%;fg=1#100,0,0,100)(pos=r;w=50#100,0,50,100))",
    ),
    (
      "align_content_stretch_row_with_flex__border_box_rtl", "1|M,M|(dir=r;pos=a;w=150;h=100;ac=st;fw=w#0,0,150,100(dir=r;pos=r;w=50#100,0,50,100)(dir=r;pos=r;w=50;fb=0%;fg=1#100,0,0,100)(dir=r;pos=r;w=50#50,0,50,100)(dir=r;pos=r;w=50;fb=0%;fg=1#50,0,0,100)(dir=r;pos=r;w=50#0,0,50,100))",
    ),
    (
      "align_content_stretch_row_with_flex__content_box_ltr", "1|M,M|(bs=c;pos=a;w=150;h=100;ac=st;fw=w#0,0,150,100(bs=c;pos=r;w=50#0,0,50,100)(bs=c;pos=r;w=50;fb=0%;fg=1#50,0,0,100)(bs=c;pos=r;w=50#50,0,50,100)(bs=c;pos=r;w=50;fb=0%;fg=1#100,0,0,100)(bs=c;pos=r;w=50#100,0,50,100))",
    ),
    (
      "align_content_stretch_row_with_flex__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=150;h=100;ac=st;fw=w#0,0,150,100(dir=r;bs=c;pos=r;w=50#100,0,50,100)(dir=r;bs=c;pos=r;w=50;fb=0%;fg=1#100,0,0,100)(dir=r;bs=c;pos=r;w=50#50,0,50,100)(dir=r;bs=c;pos=r;w=50;fb=0%;fg=1#50,0,0,100)(dir=r;bs=c;pos=r;w=50#0,0,50,100))",
    ),
    (
      "align_content_stretch_row_with_flex_no_shrink__border_box_ltr", "1|M,M|(pos=a;w=150;h=100;ac=st;fw=w#0,0,150,100(pos=r;w=50#0,0,50,100)(pos=r;w=50;fb=0%;fg=1#50,0,0,100)(pos=r;w=50#50,0,50,100)(pos=r;w=50;fb=0%;fg=1;fs=0#100,0,0,100)(pos=r;w=50#100,0,50,100))",
    ),
    (
      "align_content_stretch_row_with_flex_no_shrink__border_box_rtl", "1|M,M|(dir=r;pos=a;w=150;h=100;ac=st;fw=w#0,0,150,100(dir=r;pos=r;w=50#100,0,50,100)(dir=r;pos=r;w=50;fb=0%;fg=1#100,0,0,100)(dir=r;pos=r;w=50#50,0,50,100)(dir=r;pos=r;w=50;fb=0%;fg=1;fs=0#50,0,0,100)(dir=r;pos=r;w=50#0,0,50,100))",
    ),
    (
      "align_content_stretch_row_with_flex_no_shrink__content_box_ltr", "1|M,M|(bs=c;pos=a;w=150;h=100;ac=st;fw=w#0,0,150,100(bs=c;pos=r;w=50#0,0,50,100)(bs=c;pos=r;w=50;fb=0%;fg=1#50,0,0,100)(bs=c;pos=r;w=50#50,0,50,100)(bs=c;pos=r;w=50;fb=0%;fg=1;fs=0#100,0,0,100)(bs=c;pos=r;w=50#100,0,50,100))",
    ),
    (
      "align_content_stretch_row_with_flex_no_shrink__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=150;h=100;ac=st;fw=w#0,0,150,100(dir=r;bs=c;pos=r;w=50#100,0,50,100)(dir=r;bs=c;pos=r;w=50;fb=0%;fg=1#100,0,0,100)(dir=r;bs=c;pos=r;w=50#50,0,50,100)(dir=r;bs=c;pos=r;w=50;fb=0%;fg=1;fs=0#50,0,0,100)(dir=r;bs=c;pos=r;w=50#0,0,50,100))",
    ),
    (
      "align_content_stretch_row_with_margin__border_box_ltr", "1|M,M|(pos=a;w=150;h=100;ac=st;fw=w#0,0,150,100(pos=r;w=50#0,0,50,40)(pos=r;w=50;mt=10;mr=10;mb=10;ml=10#60,10,50,20)(pos=r;w=50#0,40,50,40)(pos=r;w=50;mt=10;mr=10;mb=10;ml=10#60,50,50,20)(pos=r;w=50#0,80,50,20))",
    ),
    (
      "align_content_stretch_row_with_margin__border_box_rtl", "1|M,M|(dir=r;pos=a;w=150;h=100;ac=st;fw=w#0,0,150,100(dir=r;pos=r;w=50#100,0,50,40)(dir=r;pos=r;w=50;mt=10;mr=10;mb=10;ml=10#40,10,50,20)(dir=r;pos=r;w=50#100,40,50,40)(dir=r;pos=r;w=50;mt=10;mr=10;mb=10;ml=10#40,50,50,20)(dir=r;pos=r;w=50#100,80,50,20))",
    ),
    (
      "align_content_stretch_row_with_margin__content_box_ltr", "1|M,M|(bs=c;pos=a;w=150;h=100;ac=st;fw=w#0,0,150,100(bs=c;pos=r;w=50#0,0,50,40)(bs=c;pos=r;w=50;mt=10;mr=10;mb=10;ml=10#60,10,50,20)(bs=c;pos=r;w=50#0,40,50,40)(bs=c;pos=r;w=50;mt=10;mr=10;mb=10;ml=10#60,50,50,20)(bs=c;pos=r;w=50#0,80,50,20))",
    ),
    (
      "align_content_stretch_row_with_margin__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=150;h=100;ac=st;fw=w#0,0,150,100(dir=r;bs=c;pos=r;w=50#100,0,50,40)(dir=r;bs=c;pos=r;w=50;mt=10;mr=10;mb=10;ml=10#40,10,50,20)(dir=r;bs=c;pos=r;w=50#100,40,50,40)(dir=r;bs=c;pos=r;w=50;mt=10;mr=10;mb=10;ml=10#40,50,50,20)(dir=r;bs=c;pos=r;w=50#100,80,50,20))",
    ),
    (
      "align_content_stretch_row_with_max_height__border_box_ltr", "1|M,M|(pos=a;w=150;h=100;ac=st;fw=w#0,0,150,100(pos=r;w=50#0,0,50,50)(pos=r;w=50;xh=20#50,0,50,20)(pos=r;w=50#100,0,50,50)(pos=r;w=50#0,50,50,50)(pos=r;w=50#50,50,50,50))",
    ),
    (
      "align_content_stretch_row_with_max_height__border_box_rtl", "1|M,M|(dir=r;pos=a;w=150;h=100;ac=st;fw=w#0,0,150,100(dir=r;pos=r;w=50#100,0,50,50)(dir=r;pos=r;w=50;xh=20#50,0,50,20)(dir=r;pos=r;w=50#0,0,50,50)(dir=r;pos=r;w=50#100,50,50,50)(dir=r;pos=r;w=50#50,50,50,50))",
    ),
    (
      "align_content_stretch_row_with_max_height__content_box_ltr", "1|M,M|(bs=c;pos=a;w=150;h=100;ac=st;fw=w#0,0,150,100(bs=c;pos=r;w=50#0,0,50,50)(bs=c;pos=r;w=50;xh=20#50,0,50,20)(bs=c;pos=r;w=50#100,0,50,50)(bs=c;pos=r;w=50#0,50,50,50)(bs=c;pos=r;w=50#50,50,50,50))",
    ),
    (
      "align_content_stretch_row_with_max_height__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=150;h=100;ac=st;fw=w#0,0,150,100(dir=r;bs=c;pos=r;w=50#100,0,50,50)(dir=r;bs=c;pos=r;w=50;xh=20#50,0,50,20)(dir=r;bs=c;pos=r;w=50#0,0,50,50)(dir=r;bs=c;pos=r;w=50#100,50,50,50)(dir=r;bs=c;pos=r;w=50#50,50,50,50))",
    ),
    (
      "align_content_stretch_row_with_min_height__border_box_ltr", "1|M,M|(pos=a;w=150;h=100;ac=st;fw=w#0,0,150,100(pos=r;w=50#0,0,50,90)(pos=r;w=50;mh=80#50,0,50,90)(pos=r;w=50#100,0,50,90)(pos=r;w=50#0,90,50,10)(pos=r;w=50#50,90,50,10))",
    ),
    (
      "align_content_stretch_row_with_min_height__border_box_rtl", "1|M,M|(dir=r;pos=a;w=150;h=100;ac=st;fw=w#0,0,150,100(dir=r;pos=r;w=50#100,0,50,90)(dir=r;pos=r;w=50;mh=80#50,0,50,90)(dir=r;pos=r;w=50#0,0,50,90)(dir=r;pos=r;w=50#100,90,50,10)(dir=r;pos=r;w=50#50,90,50,10))",
    ),
    (
      "align_content_stretch_row_with_min_height__content_box_ltr", "1|M,M|(bs=c;pos=a;w=150;h=100;ac=st;fw=w#0,0,150,100(bs=c;pos=r;w=50#0,0,50,90)(bs=c;pos=r;w=50;mh=80#50,0,50,90)(bs=c;pos=r;w=50#100,0,50,90)(bs=c;pos=r;w=50#0,90,50,10)(bs=c;pos=r;w=50#50,90,50,10))",
    ),
    (
      "align_content_stretch_row_with_min_height__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=150;h=100;ac=st;fw=w#0,0,150,100(dir=r;bs=c;pos=r;w=50#100,0,50,90)(dir=r;bs=c;pos=r;w=50;mh=80#50,0,50,90)(dir=r;bs=c;pos=r;w=50#0,0,50,90)(dir=r;bs=c;pos=r;w=50#100,90,50,10)(dir=r;bs=c;pos=r;w=50#50,90,50,10))",
    ),
    (
      "align_content_stretch_row_with_padding__border_box_ltr", "1|M,M|(pos=a;w=150;h=100;ac=st;fw=w#0,0,150,100(pos=r;w=50#0,0,50,50)(pos=r;w=50;pt=10;pr=10;pb=10;pl=10#50,0,50,50)(pos=r;w=50#100,0,50,50)(pos=r;w=50;pt=10;pr=10;pb=10;pl=10#0,50,50,50)(pos=r;w=50#50,50,50,50))",
    ),
    (
      "align_content_stretch_row_with_padding__border_box_rtl", "1|M,M|(dir=r;pos=a;w=150;h=100;ac=st;fw=w#0,0,150,100(dir=r;pos=r;w=50#100,0,50,50)(dir=r;pos=r;w=50;pt=10;pr=10;pb=10;pl=10#50,0,50,50)(dir=r;pos=r;w=50#0,0,50,50)(dir=r;pos=r;w=50;pt=10;pr=10;pb=10;pl=10#100,50,50,50)(dir=r;pos=r;w=50#50,50,50,50))",
    ),
    (
      "align_content_stretch_row_with_padding__content_box_ltr", "1|M,M|(bs=c;pos=a;w=150;h=100;ac=st;fw=w#0,0,150,100(bs=c;pos=r;w=50#0,0,50,40)(bs=c;pos=r;w=50;pt=10;pr=10;pb=10;pl=10#50,0,70,40)(bs=c;pos=r;w=50#0,40,50,40)(bs=c;pos=r;w=50;pt=10;pr=10;pb=10;pl=10#50,40,70,40)(bs=c;pos=r;w=50#0,80,50,20))",
    ),
    (
      "align_content_stretch_row_with_padding__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=150;h=100;ac=st;fw=w#0,0,150,100(dir=r;bs=c;pos=r;w=50#100,0,50,40)(dir=r;bs=c;pos=r;w=50;pt=10;pr=10;pb=10;pl=10#30,0,70,40)(dir=r;bs=c;pos=r;w=50#100,40,50,40)(dir=r;bs=c;pos=r;w=50;pt=10;pr=10;pb=10;pl=10#30,40,70,40)(dir=r;bs=c;pos=r;w=50#100,80,50,20))",
    ),
    (
      "align_content_stretch_row_with_single_row__border_box_ltr", "1|M,M|(pos=a;w=150;h=100;ac=st;fw=w#0,0,150,100(pos=r;w=50#0,0,50,100)(pos=r;w=50#50,0,50,100))",
    ),
    (
      "align_content_stretch_row_with_single_row__border_box_rtl", "1|M,M|(dir=r;pos=a;w=150;h=100;ac=st;fw=w#0,0,150,100(dir=r;pos=r;w=50#100,0,50,100)(dir=r;pos=r;w=50#50,0,50,100))",
    ),
    (
      "align_content_stretch_row_with_single_row__content_box_ltr", "1|M,M|(bs=c;pos=a;w=150;h=100;ac=st;fw=w#0,0,150,100(bs=c;pos=r;w=50#0,0,50,100)(bs=c;pos=r;w=50#50,0,50,100))",
    ),
    (
      "align_content_stretch_row_with_single_row__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=150;h=100;ac=st;fw=w#0,0,150,100(dir=r;bs=c;pos=r;w=50#100,0,50,100)(dir=r;bs=c;pos=r;w=50#50,0,50,100))",
    ),
    (
      "align_content_stretch_row_wrap__border_box_ltr", "1|M,M|(pos=a;w=150;h=100;ac=st;fw=w#0,0,150,100(pos=r;w=100#0,0,100,150(pos=r;w=50;h=150#0,0,50,150)))",
    ),
    (
      "align_content_stretch_row_wrap__border_box_rtl", "1|M,M|(dir=r;pos=a;w=150;h=100;ac=st;fw=w#0,0,150,100(dir=r;pos=r;w=100#50,0,100,150(dir=r;pos=r;w=50;h=150#50,0,50,150)))",
    ),
    (
      "align_content_stretch_row_wrap__content_box_ltr", "1|M,M|(bs=c;pos=a;w=150;h=100;ac=st;fw=w#0,0,150,100(bs=c;pos=r;w=100#0,0,100,150(bs=c;pos=r;w=50;h=150#0,0,50,150)))",
    ),
    (
      "align_content_stretch_row_wrap__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=150;h=100;ac=st;fw=w#0,0,150,100(dir=r;bs=c;pos=r;w=100#50,0,100,150(dir=r;bs=c;pos=r;w=50;h=150#50,0,50,150)))",
    ),
    (
      "align_flex_start_with_shrinking_children__border_box_ltr", "1|M,M|(pos=a;w=500;h=500#0,0,500,500(pos=r;ai=fs#0,0,0,500(pos=r;fg=1#0,0,0,0(pos=r;fg=1#0,0,0,0))))",
    ),
    (
      "align_flex_start_with_shrinking_children__border_box_rtl", "1|M,M|(dir=r;pos=a;w=500;h=500#0,0,500,500(dir=r;pos=r;ai=fs#500,0,0,500(dir=r;pos=r;fg=1#0,0,0,0(dir=r;pos=r;fg=1#0,0,0,0))))",
    ),
    (
      "align_flex_start_with_shrinking_children__content_box_ltr", "1|M,M|(bs=c;pos=a;w=500;h=500#0,0,500,500(bs=c;pos=r;ai=fs#0,0,0,500(bs=c;pos=r;fg=1#0,0,0,0(bs=c;pos=r;fg=1#0,0,0,0))))",
    ),
    (
      "align_flex_start_with_shrinking_children__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=500;h=500#0,0,500,500(dir=r;bs=c;pos=r;ai=fs#500,0,0,500(dir=r;bs=c;pos=r;fg=1#0,0,0,0(dir=r;bs=c;pos=r;fg=1#0,0,0,0))))",
    ),
    (
      "align_flex_start_with_shrinking_children_with_stretch__border_box_ltr", "1|M,M|(pos=a;w=500;h=500#0,0,500,500(pos=r;ai=fs#0,0,0,500(pos=r;ai=st;fg=1#0,0,0,0(pos=r;fg=1#0,0,0,0))))",
    ),
    (
      "align_flex_start_with_shrinking_children_with_stretch__border_box_rtl", "1|M,M|(dir=r;pos=a;w=500;h=500#0,0,500,500(dir=r;pos=r;ai=fs#500,0,0,500(dir=r;pos=r;ai=st;fg=1#0,0,0,0(dir=r;pos=r;fg=1#0,0,0,0))))",
    ),
    (
      "align_flex_start_with_shrinking_children_with_stretch__content_box_ltr", "1|M,M|(bs=c;pos=a;w=500;h=500#0,0,500,500(bs=c;pos=r;ai=fs#0,0,0,500(bs=c;pos=r;ai=st;fg=1#0,0,0,0(bs=c;pos=r;fg=1#0,0,0,0))))",
    ),
    (
      "align_flex_start_with_shrinking_children_with_stretch__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=500;h=500#0,0,500,500(dir=r;bs=c;pos=r;ai=fs#500,0,0,500(dir=r;bs=c;pos=r;ai=st;fg=1#0,0,0,0(dir=r;bs=c;pos=r;fg=1#0,0,0,0))))",
    ),
    (
      "align_flex_start_with_stretching_children__border_box_ltr", "1|M,M|(pos=a;w=500;h=500#0,0,500,500(pos=r;ai=st#0,0,0,500(pos=r;fg=1#0,0,0,500(pos=r;fg=1#0,0,0,500))))",
    ),
    (
      "align_flex_start_with_stretching_children__border_box_rtl", "1|M,M|(dir=r;pos=a;w=500;h=500#0,0,500,500(dir=r;pos=r;ai=st#500,0,0,500(dir=r;pos=r;fg=1#0,0,0,500(dir=r;pos=r;fg=1#0,0,0,500))))",
    ),
    (
      "align_flex_start_with_stretching_children__content_box_ltr", "1|M,M|(bs=c;pos=a;w=500;h=500#0,0,500,500(bs=c;pos=r;ai=st#0,0,0,500(bs=c;pos=r;fg=1#0,0,0,500(bs=c;pos=r;fg=1#0,0,0,500))))",
    ),
    (
      "align_flex_start_with_stretching_children__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=500;h=500#0,0,500,500(dir=r;bs=c;pos=r;ai=st#500,0,0,500(dir=r;bs=c;pos=r;fg=1#0,0,0,500(dir=r;bs=c;pos=r;fg=1#0,0,0,500))))",
    ),
    (
      "align_items_center__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;ai=c#0,0,100,100(pos=r;w=10;h=10#0,45,10,10))",
    ),
    (
      "align_items_center__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;ai=c#0,0,100,100(dir=r;pos=r;w=10;h=10#90,45,10,10))",
    ),
    (
      "align_items_center__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;ai=c#0,0,100,100(bs=c;pos=r;w=10;h=10#0,45,10,10))",
    ),
    (
      "align_items_center__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;ai=c#0,0,100,100(dir=r;bs=c;pos=r;w=10;h=10#90,45,10,10))",
    ),
    (
      "align_items_center_child_with_margin_bigger_than_parent__border_box_ltr",
      "1|M,M|(pos=a;w=50;h=50;ai=c;jc=c#0,0,50,50(pos=r;ai=c#-10,0,70,50(pos=r;w=50;h=50;mr=10;ml=10#10,0,50,50)))",
    ),
    (
      "align_items_center_child_with_margin_bigger_than_parent__border_box_rtl",
      "1|M,M|(dir=r;pos=a;w=50;h=50;ai=c;jc=c#0,0,50,50(dir=r;pos=r;ai=c#-10,0,70,50(dir=r;pos=r;w=50;h=50;mr=10;ml=10#10,0,50,50)))",
    ),
    (
      "align_items_center_child_with_margin_bigger_than_parent__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=50;h=50;ai=c;jc=c#0,0,50,50(bs=c;pos=r;ai=c#-10,0,70,50(bs=c;pos=r;w=50;h=50;mr=10;ml=10#10,0,50,50)))",
    ),
    (
      "align_items_center_child_with_margin_bigger_than_parent__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=50;h=50;ai=c;jc=c#0,0,50,50(dir=r;bs=c;pos=r;ai=c#-10,0,70,50(dir=r;bs=c;pos=r;w=50;h=50;mr=10;ml=10#10,0,50,50)))",
    ),
    (
      "align_items_center_child_without_margin_bigger_than_parent__border_box_ltr",
      "1|M,M|(pos=a;w=50;h=50;ai=c;jc=c#0,0,50,50(pos=r;ai=c#-10,-10,70,70(pos=r;w=70;h=70#0,0,70,70)))",
    ),
    (
      "align_items_center_child_without_margin_bigger_than_parent__border_box_rtl",
      "1|M,M|(dir=r;pos=a;w=50;h=50;ai=c;jc=c#0,0,50,50(dir=r;pos=r;ai=c#-10,-10,70,70(dir=r;pos=r;w=70;h=70#0,0,70,70)))",
    ),
    (
      "align_items_center_child_without_margin_bigger_than_parent__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=50;h=50;ai=c;jc=c#0,0,50,50(bs=c;pos=r;ai=c#-10,-10,70,70(bs=c;pos=r;w=70;h=70#0,0,70,70)))",
    ),
    (
      "align_items_center_child_without_margin_bigger_than_parent__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=50;h=50;ai=c;jc=c#0,0,50,50(dir=r;bs=c;pos=r;ai=c#-10,-10,70,70(dir=r;bs=c;pos=r;w=70;h=70#0,0,70,70)))",
    ),
    (
      "align_items_center_justify_content_center__border_box_ltr", "1|M,M|(pos=a;w=500;h=500;fd=c#0,0,500,500(pos=r;h=50;ai=c;jc=c;fd=c#0,0,500,50(pos=r;h=100%;mr=10;ml=10;ai=c;jc=c;fd=c#245,0,10,50(pos=r;w=10;h=10#0,20,10,10))))",
    ),
    (
      "align_items_center_justify_content_center__border_box_rtl", "1|M,M|(dir=r;pos=a;w=500;h=500;fd=c#0,0,500,500(dir=r;pos=r;h=50;ai=c;jc=c;fd=c#0,0,500,50(dir=r;pos=r;h=100%;mr=10;ml=10;ai=c;jc=c;fd=c#245,0,10,50(dir=r;pos=r;w=10;h=10#0,20,10,10))))",
    ),
    (
      "align_items_center_justify_content_center__content_box_ltr", "1|M,M|(bs=c;pos=a;w=500;h=500;fd=c#0,0,500,500(bs=c;pos=r;h=50;ai=c;jc=c;fd=c#0,0,500,50(bs=c;pos=r;h=100%;mr=10;ml=10;ai=c;jc=c;fd=c#245,0,10,50(bs=c;pos=r;w=10;h=10#0,20,10,10))))",
    ),
    (
      "align_items_center_justify_content_center__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=500;h=500;fd=c#0,0,500,500(dir=r;bs=c;pos=r;h=50;ai=c;jc=c;fd=c#0,0,500,50(dir=r;bs=c;pos=r;h=100%;mr=10;ml=10;ai=c;jc=c;fd=c#245,0,10,50(dir=r;bs=c;pos=r;w=10;h=10#0,20,10,10))))",
    ),
    (
      "align_items_center_min_max_with_padding__border_box_ltr", "1|M,M|(pos=a;mw=320;mh=72;xw=320;xh=504;pt=8;pb=8;ai=c#0,0,320,78(pos=r;w=62;h=62#0,8,62,62))",
    ),
    (
      "align_items_center_min_max_with_padding__border_box_rtl", "1|M,M|(dir=r;pos=a;mw=320;mh=72;xw=320;xh=504;pt=8;pb=8;ai=c#0,0,320,78(dir=r;pos=r;w=62;h=62#258,8,62,62))",
    ),
    (
      "align_items_center_min_max_with_padding__content_box_ltr", "1|M,M|(bs=c;pos=a;mw=320;mh=72;xw=320;xh=504;pt=8;pb=8;ai=c#0,0,320,88(bs=c;pos=r;w=62;h=62#0,13,62,62))",
    ),
    (
      "align_items_center_min_max_with_padding__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;mw=320;mh=72;xw=320;xh=504;pt=8;pb=8;ai=c#0,0,320,88(dir=r;bs=c;pos=r;w=62;h=62#258,13,62,62))",
    ),
    (
      "align_items_center_with_child_margin__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;ai=c#0,0,100,100(pos=r;w=10;h=10;mt=10#0,50,10,10))",
    ),
    (
      "align_items_center_with_child_margin__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;ai=c#0,0,100,100(dir=r;pos=r;w=10;h=10;mt=10#90,50,10,10))",
    ),
    (
      "align_items_center_with_child_margin__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;ai=c#0,0,100,100(bs=c;pos=r;w=10;h=10;mt=10#0,50,10,10))",
    ),
    (
      "align_items_center_with_child_margin__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;ai=c#0,0,100,100(dir=r;bs=c;pos=r;w=10;h=10;mt=10#90,50,10,10))",
    ),
    (
      "align_items_center_with_child_top__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;ai=c#0,0,100,100(pos=r;w=10;h=10;it=10#0,55,10,10))",
    ),
    (
      "align_items_center_with_child_top__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;ai=c#0,0,100,100(dir=r;pos=r;w=10;h=10;it=10#90,55,10,10))",
    ),
    (
      "align_items_center_with_child_top__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;ai=c#0,0,100,100(bs=c;pos=r;w=10;h=10;it=10#0,55,10,10))",
    ),
    (
      "align_items_center_with_child_top__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;ai=c#0,0,100,100(dir=r;bs=c;pos=r;w=10;h=10;it=10#90,55,10,10))",
    ),
    (
      "align_items_center_with_height_with_padding_border_with_wrap__border_box_ltr",
      "1|M,M|(pos=a#0,0,200,100(pos=r;w=100;h=100;ai=c;ac=fs;fw=w#0,0,100,100(pos=r;w=10;h=10#0,5,10,10)(pos=r;w=10;h=20#10,0,10,20))(pos=r;w=100;h=100;ai=c;fw=w#100,0,100,100(pos=r;w=10;h=10#0,45,10,10)(pos=r;w=10;h=20#10,40,10,20)))",
    ),
    (
      "align_items_center_with_height_with_padding_border_with_wrap__border_box_rtl",
      "1|M,M|(dir=r;pos=a#0,0,200,100(dir=r;pos=r;w=100;h=100;ai=c;ac=fs;fw=w#100,0,100,100(dir=r;pos=r;w=10;h=10#90,5,10,10)(dir=r;pos=r;w=10;h=20#80,0,10,20))(dir=r;pos=r;w=100;h=100;ai=c;fw=w#0,0,100,100(dir=r;pos=r;w=10;h=10#90,45,10,10)(dir=r;pos=r;w=10;h=20#80,40,10,20)))",
    ),
    (
      "align_items_center_with_height_with_padding_border_with_wrap__content_box_ltr",
      "1|M,M|(bs=c;pos=a#0,0,200,100(bs=c;pos=r;w=100;h=100;ai=c;ac=fs;fw=w#0,0,100,100(bs=c;pos=r;w=10;h=10#0,5,10,10)(bs=c;pos=r;w=10;h=20#10,0,10,20))(bs=c;pos=r;w=100;h=100;ai=c;fw=w#100,0,100,100(bs=c;pos=r;w=10;h=10#0,45,10,10)(bs=c;pos=r;w=10;h=20#10,40,10,20)))",
    ),
    (
      "align_items_center_with_height_with_padding_border_with_wrap__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a#0,0,200,100(dir=r;bs=c;pos=r;w=100;h=100;ai=c;ac=fs;fw=w#100,0,100,100(dir=r;bs=c;pos=r;w=10;h=10#90,5,10,10)(dir=r;bs=c;pos=r;w=10;h=20#80,0,10,20))(dir=r;bs=c;pos=r;w=100;h=100;ai=c;fw=w#0,0,100,100(dir=r;bs=c;pos=r;w=10;h=10#90,45,10,10)(dir=r;bs=c;pos=r;w=10;h=20#80,40,10,20)))",
    ),
    (
      "align_items_center_with_max_height_percentage_with_align_content_flex_start__border_box_ltr",
      "1|M,M|(pos=a;w=100;h=100#0,0,100,100(pos=r;w=100;h=100;xh=50%;ai=c;ac=fs#0,0,100,50(pos=r;w=10;h=10#0,20,10,10)(pos=r;w=10;h=20#10,15,10,20)))",
    ),
    (
      "align_items_center_with_max_height_percentage_with_align_content_flex_start__border_box_rtl",
      "1|M,M|(dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=r;w=100;h=100;xh=50%;ai=c;ac=fs#0,0,100,50(dir=r;pos=r;w=10;h=10#90,20,10,10)(dir=r;pos=r;w=10;h=20#80,15,10,20)))",
    ),
    (
      "align_items_center_with_max_height_percentage_with_align_content_flex_start__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=r;w=100;h=100;xh=50%;ai=c;ac=fs#0,0,100,50(bs=c;pos=r;w=10;h=10#0,20,10,10)(bs=c;pos=r;w=10;h=20#10,15,10,20)))",
    ),
    (
      "align_items_center_with_max_height_percentage_with_align_content_flex_start__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=r;w=100;h=100;xh=50%;ai=c;ac=fs#0,0,100,50(dir=r;bs=c;pos=r;w=10;h=10#90,20,10,10)(dir=r;bs=c;pos=r;w=10;h=20#80,15,10,20)))",
    ),
    (
      "align_items_center_with_max_height_with_align_content_flex_start__border_box_ltr",
      "1|M,M|(pos=a;w=100;xh=100;ai=c;ac=fs#0,0,100,100(pos=r;w=10;h=50#0,25,10,50)(pos=r;w=10;h=150#10,-25,10,150))",
    ),
    (
      "align_items_center_with_max_height_with_align_content_flex_start__border_box_rtl",
      "1|M,M|(dir=r;pos=a;w=100;xh=100;ai=c;ac=fs#0,0,100,100(dir=r;pos=r;w=10;h=50#90,25,10,50)(dir=r;pos=r;w=10;h=150#80,-25,10,150))",
    ),
    (
      "align_items_center_with_max_height_with_align_content_flex_start__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=100;xh=100;ai=c;ac=fs#0,0,100,100(bs=c;pos=r;w=10;h=50#0,25,10,50)(bs=c;pos=r;w=10;h=150#10,-25,10,150))",
    ),
    (
      "align_items_center_with_max_height_with_align_content_flex_start__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=100;xh=100;ai=c;ac=fs#0,0,100,100(dir=r;bs=c;pos=r;w=10;h=50#90,25,10,50)(dir=r;bs=c;pos=r;w=10;h=150#80,-25,10,150))",
    ),
    (
      "align_items_center_with_max_height_with_padding_border__border_box_ltr", "1|M,M|(pos=a;fd=c#0,0,100,200(pos=r;w=100;xh=100;pt=10;pr=10;pb=10;pl=10;bt=10;br=10;bb=10;bl=10;ai=c;ac=fs#0,0,100,100(pos=r;w=10;h=10#20,45,10,10)(pos=r;w=10;h=150#30,-25,10,150))(pos=r;w=100;xh=100;pt=10;pr=10;pb=10;pl=10;bt=10;br=10;bb=10;bl=10;ai=c;ac=fs;fw=w#0,100,100,100(pos=r;w=10;h=10#20,90,10,10)(pos=r;w=10;h=150#30,20,10,150)))",
    ),
    (
      "align_items_center_with_max_height_with_padding_border__border_box_rtl", "1|M,M|(dir=r;pos=a;fd=c#0,0,100,200(dir=r;pos=r;w=100;xh=100;pt=10;pr=10;pb=10;pl=10;bt=10;br=10;bb=10;bl=10;ai=c;ac=fs#0,0,100,100(dir=r;pos=r;w=10;h=10#70,45,10,10)(dir=r;pos=r;w=10;h=150#60,-25,10,150))(dir=r;pos=r;w=100;xh=100;pt=10;pr=10;pb=10;pl=10;bt=10;br=10;bb=10;bl=10;ai=c;ac=fs;fw=w#0,100,100,100(dir=r;pos=r;w=10;h=10#70,90,10,10)(dir=r;pos=r;w=10;h=150#60,20,10,150)))",
    ),
    (
      "align_items_center_with_max_height_with_padding_border__content_box_ltr",
      "1|M,M|(bs=c;pos=a;fd=c#0,0,140,280(bs=c;pos=r;w=100;xh=100;pt=10;pr=10;pb=10;pl=10;bt=10;br=10;bb=10;bl=10;ai=c;ac=fs#0,0,140,140(bs=c;pos=r;w=10;h=10#20,65,10,10)(bs=c;pos=r;w=10;h=150#30,-5,10,150))(bs=c;pos=r;w=100;xh=100;pt=10;pr=10;pb=10;pl=10;bt=10;br=10;bb=10;bl=10;ai=c;ac=fs;fw=w#0,140,140,140(bs=c;pos=r;w=10;h=10#20,90,10,10)(bs=c;pos=r;w=10;h=150#30,20,10,150)))",
    ),
    (
      "align_items_center_with_max_height_with_padding_border__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;fd=c#0,0,140,280(dir=r;bs=c;pos=r;w=100;xh=100;pt=10;pr=10;pb=10;pl=10;bt=10;br=10;bb=10;bl=10;ai=c;ac=fs#0,0,140,140(dir=r;bs=c;pos=r;w=10;h=10#110,65,10,10)(dir=r;bs=c;pos=r;w=10;h=150#100,-5,10,150))(dir=r;bs=c;pos=r;w=100;xh=100;pt=10;pr=10;pb=10;pl=10;bt=10;br=10;bb=10;bl=10;ai=c;ac=fs;fw=w#0,140,140,140(dir=r;bs=c;pos=r;w=10;h=10#110,90,10,10)(dir=r;bs=c;pos=r;w=10;h=150#100,20,10,150)))",
    ),
    (
      "align_items_center_with_min_height_percentage_with_align_content_flex_start__border_box_ltr",
      "1|M,M|(pos=a;w=100;h=100#0,0,100,100(pos=r;w=100;mh=100%;ai=c;ac=fs#0,0,100,100(pos=r;w=10;h=10#0,45,10,10)(pos=r;w=10;h=20#10,40,10,20)))",
    ),
    (
      "align_items_center_with_min_height_percentage_with_align_content_flex_start__border_box_rtl",
      "1|M,M|(dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=r;w=100;mh=100%;ai=c;ac=fs#0,0,100,100(dir=r;pos=r;w=10;h=10#90,45,10,10)(dir=r;pos=r;w=10;h=20#80,40,10,20)))",
    ),
    (
      "align_items_center_with_min_height_percentage_with_align_content_flex_start__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=r;w=100;mh=100%;ai=c;ac=fs#0,0,100,100(bs=c;pos=r;w=10;h=10#0,45,10,10)(bs=c;pos=r;w=10;h=20#10,40,10,20)))",
    ),
    (
      "align_items_center_with_min_height_percentage_with_align_content_flex_start__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=r;w=100;mh=100%;ai=c;ac=fs#0,0,100,100(dir=r;bs=c;pos=r;w=10;h=10#90,45,10,10)(dir=r;bs=c;pos=r;w=10;h=20#80,40,10,20)))",
    ),
    (
      "align_items_center_with_min_height_with_align_content_flex_start__border_box_ltr",
      "1|M,M|(pos=a;w=100;mh=100;ai=c;ac=fs#0,0,100,100(pos=r;w=10;h=10#0,45,10,10)(pos=r;w=10;h=20#10,40,10,20))",
    ),
    (
      "align_items_center_with_min_height_with_align_content_flex_start__border_box_rtl",
      "1|M,M|(dir=r;pos=a;w=100;mh=100;ai=c;ac=fs#0,0,100,100(dir=r;pos=r;w=10;h=10#90,45,10,10)(dir=r;pos=r;w=10;h=20#80,40,10,20))",
    ),
    (
      "align_items_center_with_min_height_with_align_content_flex_start__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=100;mh=100;ai=c;ac=fs#0,0,100,100(bs=c;pos=r;w=10;h=10#0,45,10,10)(bs=c;pos=r;w=10;h=20#10,40,10,20))",
    ),
    (
      "align_items_center_with_min_height_with_align_content_flex_start__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=100;mh=100;ai=c;ac=fs#0,0,100,100(dir=r;bs=c;pos=r;w=10;h=10#90,45,10,10)(dir=r;bs=c;pos=r;w=10;h=20#80,40,10,20))",
    ),
    (
      "align_items_center_with_min_height_with_align_content_flex_start_with_wrap__border_box_ltr",
      "1|M,M|(pos=a#0,0,400,100(pos=r;w=100;mh=100;ai=c;ac=fs;fw=w#0,0,100,100(pos=r;w=10;h=10#0,5,10,10)(pos=r;w=10;h=20#10,0,10,20))(pos=r;w=100;mh=100;ai=c;fw=w#100,0,100,100(pos=r;w=10;h=10#0,45,10,10)(pos=r;w=10;h=20#10,40,10,20))(pos=r;w=100;mh=100;ai=c#200,0,100,100(pos=r;w=10;h=10#0,45,10,10)(pos=r;w=10;h=20#10,40,10,20))(pos=r;w=100;mh=100;ai=c;ac=fs#300,0,100,100(pos=r;w=10;h=10#0,45,10,10)(pos=r;w=10;h=20#10,40,10,20)))",
    ),
    (
      "align_items_center_with_min_height_with_align_content_flex_start_with_wrap__border_box_rtl",
      "1|M,M|(dir=r;pos=a#0,0,400,100(dir=r;pos=r;w=100;mh=100;ai=c;ac=fs;fw=w#300,0,100,100(dir=r;pos=r;w=10;h=10#90,5,10,10)(dir=r;pos=r;w=10;h=20#80,0,10,20))(dir=r;pos=r;w=100;mh=100;ai=c;fw=w#200,0,100,100(dir=r;pos=r;w=10;h=10#90,45,10,10)(dir=r;pos=r;w=10;h=20#80,40,10,20))(dir=r;pos=r;w=100;mh=100;ai=c#100,0,100,100(dir=r;pos=r;w=10;h=10#90,45,10,10)(dir=r;pos=r;w=10;h=20#80,40,10,20))(dir=r;pos=r;w=100;mh=100;ai=c;ac=fs#0,0,100,100(dir=r;pos=r;w=10;h=10#90,45,10,10)(dir=r;pos=r;w=10;h=20#80,40,10,20)))",
    ),
    (
      "align_items_center_with_min_height_with_align_content_flex_start_with_wrap__content_box_ltr",
      "1|M,M|(bs=c;pos=a#0,0,400,100(bs=c;pos=r;w=100;mh=100;ai=c;ac=fs;fw=w#0,0,100,100(bs=c;pos=r;w=10;h=10#0,5,10,10)(bs=c;pos=r;w=10;h=20#10,0,10,20))(bs=c;pos=r;w=100;mh=100;ai=c;fw=w#100,0,100,100(bs=c;pos=r;w=10;h=10#0,45,10,10)(bs=c;pos=r;w=10;h=20#10,40,10,20))(bs=c;pos=r;w=100;mh=100;ai=c#200,0,100,100(bs=c;pos=r;w=10;h=10#0,45,10,10)(bs=c;pos=r;w=10;h=20#10,40,10,20))(bs=c;pos=r;w=100;mh=100;ai=c;ac=fs#300,0,100,100(bs=c;pos=r;w=10;h=10#0,45,10,10)(bs=c;pos=r;w=10;h=20#10,40,10,20)))",
    ),
    (
      "align_items_center_with_min_height_with_align_content_flex_start_with_wrap__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a#0,0,400,100(dir=r;bs=c;pos=r;w=100;mh=100;ai=c;ac=fs;fw=w#300,0,100,100(dir=r;bs=c;pos=r;w=10;h=10#90,5,10,10)(dir=r;bs=c;pos=r;w=10;h=20#80,0,10,20))(dir=r;bs=c;pos=r;w=100;mh=100;ai=c;fw=w#200,0,100,100(dir=r;bs=c;pos=r;w=10;h=10#90,45,10,10)(dir=r;bs=c;pos=r;w=10;h=20#80,40,10,20))(dir=r;bs=c;pos=r;w=100;mh=100;ai=c#100,0,100,100(dir=r;bs=c;pos=r;w=10;h=10#90,45,10,10)(dir=r;bs=c;pos=r;w=10;h=20#80,40,10,20))(dir=r;bs=c;pos=r;w=100;mh=100;ai=c;ac=fs#0,0,100,100(dir=r;bs=c;pos=r;w=10;h=10#90,45,10,10)(dir=r;bs=c;pos=r;w=10;h=20#80,40,10,20)))",
    ),
    (
      "align_items_center_with_min_height_with_padding_border__border_box_ltr", "1|M,M|(pos=a#0,0,200,100(pos=r;w=100;mh=100;pt=8;pr=8;pb=8;pl=8;bt=7;br=7;bb=7;bl=7;ai=c;ac=fs#0,0,100,100(pos=r;w=10;h=10#15,45,10,10)(pos=r;w=10;h=20#25,40,10,20))(pos=r;w=100;mh=100;pt=8;pr=8;pb=8;pl=8;bt=7;br=7;bb=7;bl=7;ai=c;ac=fs;fw=w#100,0,100,100(pos=r;w=10;h=10#15,20,10,10)(pos=r;w=10;h=20#25,15,10,20)))",
    ),
    (
      "align_items_center_with_min_height_with_padding_border__border_box_rtl", "1|M,M|(dir=r;pos=a#0,0,200,100(dir=r;pos=r;w=100;mh=100;pt=8;pr=8;pb=8;pl=8;bt=7;br=7;bb=7;bl=7;ai=c;ac=fs#100,0,100,100(dir=r;pos=r;w=10;h=10#75,45,10,10)(dir=r;pos=r;w=10;h=20#65,40,10,20))(dir=r;pos=r;w=100;mh=100;pt=8;pr=8;pb=8;pl=8;bt=7;br=7;bb=7;bl=7;ai=c;ac=fs;fw=w#0,0,100,100(dir=r;pos=r;w=10;h=10#75,20,10,10)(dir=r;pos=r;w=10;h=20#65,15,10,20)))",
    ),
    (
      "align_items_center_with_min_height_with_padding_border__content_box_ltr",
      "1|M,M|(bs=c;pos=a#0,0,260,130(bs=c;pos=r;w=100;mh=100;pt=8;pr=8;pb=8;pl=8;bt=7;br=7;bb=7;bl=7;ai=c;ac=fs#0,0,130,130(bs=c;pos=r;w=10;h=10#15,60,10,10)(bs=c;pos=r;w=10;h=20#25,55,10,20))(bs=c;pos=r;w=100;mh=100;pt=8;pr=8;pb=8;pl=8;bt=7;br=7;bb=7;bl=7;ai=c;ac=fs;fw=w#130,0,130,130(bs=c;pos=r;w=10;h=10#15,20,10,10)(bs=c;pos=r;w=10;h=20#25,15,10,20)))",
    ),
    (
      "align_items_center_with_min_height_with_padding_border__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a#0,0,260,130(dir=r;bs=c;pos=r;w=100;mh=100;pt=8;pr=8;pb=8;pl=8;bt=7;br=7;bb=7;bl=7;ai=c;ac=fs#130,0,130,130(dir=r;bs=c;pos=r;w=10;h=10#105,60,10,10)(dir=r;bs=c;pos=r;w=10;h=20#95,55,10,20))(dir=r;bs=c;pos=r;w=100;mh=100;pt=8;pr=8;pb=8;pl=8;bt=7;br=7;bb=7;bl=7;ai=c;ac=fs;fw=w#0,0,130,130(dir=r;bs=c;pos=r;w=10;h=10#105,20,10,10)(dir=r;bs=c;pos=r;w=10;h=20#95,15,10,20)))",
    ),
    (
      "align_items_flex_end__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;ai=fe#0,0,100,100(pos=r;w=10;h=10#0,90,10,10))",
    ),
    (
      "align_items_flex_end__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;ai=fe#0,0,100,100(dir=r;pos=r;w=10;h=10#90,90,10,10))",
    ),
    (
      "align_items_flex_end__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;ai=fe#0,0,100,100(bs=c;pos=r;w=10;h=10#0,90,10,10))",
    ),
    (
      "align_items_flex_end__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;ai=fe#0,0,100,100(dir=r;bs=c;pos=r;w=10;h=10#90,90,10,10))",
    ),
    (
      "align_items_flex_end_child_with_margin_bigger_than_parent__border_box_ltr",
      "1|M,M|(pos=a;w=50;h=50;ai=c;jc=c#0,0,50,50(pos=r;ai=fe#-10,0,70,50(pos=r;w=50;h=50;mr=10;ml=10#10,0,50,50)))",
    ),
    (
      "align_items_flex_end_child_with_margin_bigger_than_parent__border_box_rtl",
      "1|M,M|(dir=r;pos=a;w=50;h=50;ai=c;jc=c#0,0,50,50(dir=r;pos=r;ai=fe#-10,0,70,50(dir=r;pos=r;w=50;h=50;mr=10;ml=10#10,0,50,50)))",
    ),
    (
      "align_items_flex_end_child_with_margin_bigger_than_parent__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=50;h=50;ai=c;jc=c#0,0,50,50(bs=c;pos=r;ai=fe#-10,0,70,50(bs=c;pos=r;w=50;h=50;mr=10;ml=10#10,0,50,50)))",
    ),
    (
      "align_items_flex_end_child_with_margin_bigger_than_parent__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=50;h=50;ai=c;jc=c#0,0,50,50(dir=r;bs=c;pos=r;ai=fe#-10,0,70,50(dir=r;bs=c;pos=r;w=50;h=50;mr=10;ml=10#10,0,50,50)))",
    ),
    (
      "align_items_flex_end_child_without_margin_bigger_than_parent__border_box_ltr",
      "1|M,M|(pos=a;w=50;h=50;ai=c;jc=c#0,0,50,50(pos=r;ai=fe#-10,-10,70,70(pos=r;w=70;h=70#0,0,70,70)))",
    ),
    (
      "align_items_flex_end_child_without_margin_bigger_than_parent__border_box_rtl",
      "1|M,M|(dir=r;pos=a;w=50;h=50;ai=c;jc=c#0,0,50,50(dir=r;pos=r;ai=fe#-10,-10,70,70(dir=r;pos=r;w=70;h=70#0,0,70,70)))",
    ),
    (
      "align_items_flex_end_child_without_margin_bigger_than_parent__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=50;h=50;ai=c;jc=c#0,0,50,50(bs=c;pos=r;ai=fe#-10,-10,70,70(bs=c;pos=r;w=70;h=70#0,0,70,70)))",
    ),
    (
      "align_items_flex_end_child_without_margin_bigger_than_parent__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=50;h=50;ai=c;jc=c#0,0,50,50(dir=r;bs=c;pos=r;ai=fe#-10,-10,70,70(dir=r;bs=c;pos=r;w=70;h=70#0,0,70,70)))",
    ),
    (
      "align_items_flex_start__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;ai=fs#0,0,100,100(pos=r;w=10;h=10#0,0,10,10))",
    ),
    (
      "align_items_flex_start__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;ai=fs#0,0,100,100(dir=r;pos=r;w=10;h=10#90,0,10,10))",
    ),
    (
      "align_items_flex_start__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;ai=fs#0,0,100,100(bs=c;pos=r;w=10;h=10#0,0,10,10))",
    ),
    (
      "align_items_flex_start__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;ai=fs#0,0,100,100(dir=r;bs=c;pos=r;w=10;h=10#90,0,10,10))",
    ),
    (
      "align_items_min_max__border_box_ltr", "1|M,M|(pos=a;h=100;mw=100;xw=200;ai=c;fd=c#0,0,100,100(pos=r;w=60;h=60#20,0,60,60))",
    ),
    (
      "align_items_min_max__border_box_rtl", "1|M,M|(dir=r;pos=a;h=100;mw=100;xw=200;ai=c;fd=c#0,0,100,100(dir=r;pos=r;w=60;h=60#20,0,60,60))",
    ),
    (
      "align_items_min_max__content_box_ltr", "1|M,M|(bs=c;pos=a;h=100;mw=100;xw=200;ai=c;fd=c#0,0,100,100(bs=c;pos=r;w=60;h=60#20,0,60,60))",
    ),
    (
      "align_items_min_max__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;h=100;mw=100;xw=200;ai=c;fd=c#0,0,100,100(dir=r;bs=c;pos=r;w=60;h=60#20,0,60,60))",
    ),
    (
      "align_items_stretch__border_box_ltr", "1|M,M|(pos=a;w=100;h=100#0,0,100,100(pos=r;w=10#0,0,10,100))",
    ),
    (
      "align_items_stretch__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=r;w=10#90,0,10,100))",
    ),
    (
      "align_items_stretch__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=r;w=10#0,0,10,100))",
    ),
    (
      "align_items_stretch__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=r;w=10#90,0,10,100))",
    ),
    (
      "align_items_stretch_min_cross__border_box_ltr", "1|M,M|(pos=a;mw=400;mh=50;fd=c#0,0,400,50(pos=r;h=36;fs=0#0,0,400,36))",
    ),
    (
      "align_items_stretch_min_cross__border_box_rtl", "1|M,M|(dir=r;pos=a;mw=400;mh=50;fd=c#0,0,400,50(dir=r;pos=r;h=36;fs=0#0,0,400,36))",
    ),
    (
      "align_items_stretch_min_cross__content_box_ltr", "1|M,M|(bs=c;pos=a;mw=400;mh=50;fd=c#0,0,400,50(bs=c;pos=r;h=36;fs=0#0,0,400,36))",
    ),
    (
      "align_items_stretch_min_cross__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;mw=400;mh=50;fd=c#0,0,400,50(dir=r;bs=c;pos=r;h=36;fs=0#0,0,400,36))",
    ),
    (
      "align_self_baseline__border_box_ltr", "1|M,M|(pos=a;w=100;h=100#0,0,100,100(pos=r;w=50;h=50;as=b#0,0,50,50)(pos=r;w=50;h=20;as=b#50,40,50,20(pos=r;w=50;h=10#0,0,50,10)))",
    ),
    (
      "align_self_baseline__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=r;w=50;h=50;as=b#50,0,50,50)(dir=r;pos=r;w=50;h=20;as=b#0,40,50,20(dir=r;pos=r;w=50;h=10#0,0,50,10)))",
    ),
    (
      "align_self_baseline__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=r;w=50;h=50;as=b#0,0,50,50)(bs=c;pos=r;w=50;h=20;as=b#50,40,50,20(bs=c;pos=r;w=50;h=10#0,0,50,10)))",
    ),
    (
      "align_self_baseline__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=r;w=50;h=50;as=b#50,0,50,50)(dir=r;bs=c;pos=r;w=50;h=20;as=b#0,40,50,20(dir=r;bs=c;pos=r;w=50;h=10#0,0,50,10)))",
    ),
    (
      "align_self_center__border_box_ltr", "1|M,M|(pos=a;w=100;h=100#0,0,100,100(pos=r;w=10;h=10;as=c#0,45,10,10))",
    ),
    (
      "align_self_center__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=r;w=10;h=10;as=c#90,45,10,10))",
    ),
    (
      "align_self_center__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=r;w=10;h=10;as=c#0,45,10,10))",
    ),
    (
      "align_self_center__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=r;w=10;h=10;as=c#90,45,10,10))",
    ),
    (
      "align_self_center_undefined_max_height__border_box_ltr", "1|M,M|(pos=a;w=280;mh=52#0,0,280,56(pos=r;w=240;h=44#0,0,240,44)(pos=r;w=40;h=56;as=c#240,0,40,56))",
    ),
    (
      "align_self_center_undefined_max_height__border_box_rtl", "1|M,M|(dir=r;pos=a;w=280;mh=52#0,0,280,56(dir=r;pos=r;w=240;h=44#40,0,240,44)(dir=r;pos=r;w=40;h=56;as=c#0,0,40,56))",
    ),
    (
      "align_self_center_undefined_max_height__content_box_ltr", "1|M,M|(bs=c;pos=a;w=280;mh=52#0,0,280,56(bs=c;pos=r;w=240;h=44#0,0,240,44)(bs=c;pos=r;w=40;h=56;as=c#240,0,40,56))",
    ),
    (
      "align_self_center_undefined_max_height__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=280;mh=52#0,0,280,56(dir=r;bs=c;pos=r;w=240;h=44#40,0,240,44)(dir=r;bs=c;pos=r;w=40;h=56;as=c#0,0,40,56))",
    ),
    (
      "align_self_flex_end__border_box_ltr", "1|M,M|(pos=a;w=100;h=100#0,0,100,100(pos=r;w=10;h=10;as=fe#0,90,10,10))",
    ),
    (
      "align_self_flex_end__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=r;w=10;h=10;as=fe#90,90,10,10))",
    ),
    (
      "align_self_flex_end__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=r;w=10;h=10;as=fe#0,90,10,10))",
    ),
    (
      "align_self_flex_end__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=r;w=10;h=10;as=fe#90,90,10,10))",
    ),
    (
      "align_self_flex_end_override_flex_start__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;ai=fs#0,0,100,100(pos=r;w=10;h=10;as=fe#0,90,10,10))",
    ),
    (
      "align_self_flex_end_override_flex_start__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;ai=fs#0,0,100,100(dir=r;pos=r;w=10;h=10;as=fe#90,90,10,10))",
    ),
    (
      "align_self_flex_end_override_flex_start__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;ai=fs#0,0,100,100(bs=c;pos=r;w=10;h=10;as=fe#0,90,10,10))",
    ),
    (
      "align_self_flex_end_override_flex_start__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;ai=fs#0,0,100,100(dir=r;bs=c;pos=r;w=10;h=10;as=fe#90,90,10,10))",
    ),
    (
      "align_self_flex_start__border_box_ltr", "1|M,M|(pos=a;w=100;h=100#0,0,100,100(pos=r;w=10;h=10;as=fs#0,0,10,10))",
    ),
    (
      "align_self_flex_start__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=r;w=10;h=10;as=fs#90,0,10,10))",
    ),
    (
      "align_self_flex_start__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=r;w=10;h=10;as=fs#0,0,10,10))",
    ),
    (
      "align_self_flex_start__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=r;w=10;h=10;as=fs#90,0,10,10))",
    ),
    (
      "align_self_self_end__border_box_ltr", "1|M,M|(pos=a;w=100;h=100#0,0,100,100(pos=r;w=10;h=10;as=se#0,90,10,10))",
    ),
    (
      "align_self_self_end__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=r;w=10;h=10;as=se#90,90,10,10))",
    ),
    (
      "align_self_self_end__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=r;w=10;h=10;as=se#0,90,10,10))",
    ),
    (
      "align_self_self_end__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=r;w=10;h=10;as=se#90,90,10,10))",
    ),
    (
      "align_self_self_end_wrap_reverse__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;fw=wr#0,0,100,100(pos=r;w=10;h=10;as=se#0,90,10,10))",
    ),
    (
      "align_self_self_end_wrap_reverse__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;fw=wr#0,0,100,100(dir=r;pos=r;w=10;h=10;as=se#90,90,10,10))",
    ),
    (
      "align_self_self_end_wrap_reverse__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;fw=wr#0,0,100,100(bs=c;pos=r;w=10;h=10;as=se#0,90,10,10))",
    ),
    (
      "align_self_self_end_wrap_reverse__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;fw=wr#0,0,100,100(dir=r;bs=c;pos=r;w=10;h=10;as=se#90,90,10,10))",
    ),
    (
      "align_self_self_start__border_box_ltr", "1|M,M|(pos=a;w=100;h=100#0,0,100,100(pos=r;w=10;h=10;as=ss#0,0,10,10))",
    ),
    (
      "align_self_self_start__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=r;w=10;h=10;as=ss#90,0,10,10))",
    ),
    (
      "align_self_self_start__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=r;w=10;h=10;as=ss#0,0,10,10))",
    ),
    (
      "align_self_self_start__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=r;w=10;h=10;as=ss#90,0,10,10))",
    ),
    (
      "align_stretch_should_size_based_on_parent__border_box_ltr", "1|M,M|(pos=a;w=100;h=100#0,0,100,100(pos=r;jc=c#0,0,20,100(pos=r;fg=1#0,0,20,100(pos=r;w=20;h=20#0,0,20,20))))",
    ),
    (
      "align_stretch_should_size_based_on_parent__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=r;jc=c#80,0,20,100(dir=r;pos=r;fg=1#0,0,20,100(dir=r;pos=r;w=20;h=20#0,0,20,20))))",
    ),
    (
      "align_stretch_should_size_based_on_parent__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=r;jc=c#0,0,20,100(bs=c;pos=r;fg=1#0,0,20,100(bs=c;pos=r;w=20;h=20#0,0,20,20))))",
    ),
    (
      "align_stretch_should_size_based_on_parent__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=r;jc=c#80,0,20,100(dir=r;bs=c;pos=r;fg=1#0,0,20,100(dir=r;bs=c;pos=r;w=20;h=20#0,0,20,20))))",
    ),
    (
      "android_news_feed__border_box_ltr", "1|M,M|(pos=a;w=1080;ac=st;fd=c;fs=0#0,0,1080,240(pos=r;fd=c;fs=0#0,0,1080,240(pos=r;ac=st;fd=c#0,0,1080,240(pos=r;ac=st;fd=c#0,0,1080,144(pos=r;mt=24;ml=36;ai=fs;ac=st#36,24,1044,120(pos=r;ac=st;fs=0#0,0,120,120(pos=r;w=120;h=120;ac=st;fs=0#0,0,120,120))(pos=r;mr=36;pt=21;pr=36;pb=18;pl=36;ac=st;fd=c#120,0,72,39(pos=r;ac=st#36,21,0,0)(pos=r;ac=st#36,21,0,0))))(pos=r;ac=st;fd=c#0,144,1080,96(pos=r;mt=24;ml=174;ai=fs;ac=st#174,24,906,72(pos=r;ac=st;fs=0#0,0,72,72(pos=r;w=72;h=72;ac=st;fs=0#0,0,72,72))(pos=r;mr=36;pt=21;pr=36;pb=18;pl=36;ac=st;fd=c#72,0,72,39(pos=r;ac=st#36,21,0,0)(pos=r;ac=st#36,21,0,0)))))))",
    ),
    (
      "android_news_feed__border_box_rtl", "1|M,M|(dir=r;pos=a;w=1080;ac=st;fd=c;fs=0#0,0,1080,240(dir=r;pos=r;fd=c;fs=0#0,0,1080,240(dir=r;pos=r;ac=st;fd=c#0,0,1080,240(dir=r;pos=r;ac=st;fd=c#0,0,1080,144(dir=r;pos=r;mt=24;ml=36;ai=fs;ac=st#36,24,1044,120(dir=r;pos=r;ac=st;fs=0#924,0,120,120(dir=r;pos=r;w=120;h=120;ac=st;fs=0#0,0,120,120))(dir=r;pos=r;mr=36;pt=21;pr=36;pb=18;pl=36;ac=st;fd=c#816,0,72,39(dir=r;pos=r;ac=st#36,21,0,0)(dir=r;pos=r;ac=st#36,21,0,0))))(dir=r;pos=r;ac=st;fd=c#0,144,1080,96(dir=r;pos=r;mt=24;ml=174;ai=fs;ac=st#174,24,906,72(dir=r;pos=r;ac=st;fs=0#834,0,72,72(dir=r;pos=r;w=72;h=72;ac=st;fs=0#0,0,72,72))(dir=r;pos=r;mr=36;pt=21;pr=36;pb=18;pl=36;ac=st;fd=c#726,0,72,39(dir=r;pos=r;ac=st#36,21,0,0)(dir=r;pos=r;ac=st#36,21,0,0)))))))",
    ),
  ])
}

///|
test "gentest/flex/part_4" {
  run_gentest_suite([
    (
      "android_news_feed__content_box_ltr", "1|M,M|(bs=c;pos=a;w=1080;ac=st;fd=c;fs=0#0,0,1080,240(bs=c;pos=r;fd=c;fs=0#0,0,1080,240(bs=c;pos=r;ac=st;fd=c#0,0,1080,240(bs=c;pos=r;ac=st;fd=c#0,0,1080,144(bs=c;pos=r;mt=24;ml=36;ai=fs;ac=st#36,24,1044,120(bs=c;pos=r;ac=st;fs=0#0,0,120,120(bs=c;pos=r;w=120;h=120;ac=st;fs=0#0,0,120,120))(bs=c;pos=r;mr=36;pt=21;pr=36;pb=18;pl=36;ac=st;fd=c#120,0,72,39(bs=c;pos=r;ac=st#36,21,0,0)(bs=c;pos=r;ac=st#36,21,0,0))))(bs=c;pos=r;ac=st;fd=c#0,144,1080,96(bs=c;pos=r;mt=24;ml=174;ai=fs;ac=st#174,24,906,72(bs=c;pos=r;ac=st;fs=0#0,0,72,72(bs=c;pos=r;w=72;h=72;ac=st;fs=0#0,0,72,72))(bs=c;pos=r;mr=36;pt=21;pr=36;pb=18;pl=36;ac=st;fd=c#72,0,72,39(bs=c;pos=r;ac=st#36,21,0,0)(bs=c;pos=r;ac=st#36,21,0,0)))))))",
    ),
    (
      "android_news_feed__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=1080;ac=st;fd=c;fs=0#0,0,1080,240(dir=r;bs=c;pos=r;fd=c;fs=0#0,0,1080,240(dir=r;bs=c;pos=r;ac=st;fd=c#0,0,1080,240(dir=r;bs=c;pos=r;ac=st;fd=c#0,0,1080,144(dir=r;bs=c;pos=r;mt=24;ml=36;ai=fs;ac=st#36,24,1044,120(dir=r;bs=c;pos=r;ac=st;fs=0#924,0,120,120(dir=r;bs=c;pos=r;w=120;h=120;ac=st;fs=0#0,0,120,120))(dir=r;bs=c;pos=r;mr=36;pt=21;pr=36;pb=18;pl=36;ac=st;fd=c#816,0,72,39(dir=r;bs=c;pos=r;ac=st#36,21,0,0)(dir=r;bs=c;pos=r;ac=st#36,21,0,0))))(dir=r;bs=c;pos=r;ac=st;fd=c#0,144,1080,96(dir=r;bs=c;pos=r;mt=24;ml=174;ai=fs;ac=st#174,24,906,72(dir=r;bs=c;pos=r;ac=st;fs=0#834,0,72,72(dir=r;bs=c;pos=r;w=72;h=72;ac=st;fs=0#0,0,72,72))(dir=r;bs=c;pos=r;mr=36;pt=21;pr=36;pb=18;pl=36;ac=st;fd=c#726,0,72,39(dir=r;bs=c;pos=r;ac=st#36,21,0,0)(dir=r;bs=c;pos=r;ac=st#36,21,0,0)))))))",
    ),
    (
      "aspect_ratio_flex_column_fill_height__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;ai=s;fd=c#0,0,100,100(pos=r;w=40;ar=2#0,0,40,20))",
    ),
    (
      "aspect_ratio_flex_column_fill_height__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;ai=s;fd=c#0,0,100,100(dir=r;pos=r;w=40;ar=2#60,0,40,20))",
    ),
    (
      "aspect_ratio_flex_column_fill_height__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;ai=s;fd=c#0,0,100,100(bs=c;pos=r;w=40;ar=2#0,0,40,20))",
    ),
    (
      "aspect_ratio_flex_column_fill_height__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;ai=s;fd=c#0,0,100,100(dir=r;bs=c;pos=r;w=40;ar=2#60,0,40,20))",
    ),
    (
      "aspect_ratio_flex_column_fill_max_height__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;ai=s;fd=c#0,0,100,100(pos=r;xw=40;ar=2;tx=2.2.2.2.2.2.2.2.2.2.2#0,0,40,20))",
    ),
    (
      "aspect_ratio_flex_column_fill_max_height__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;ai=s;fd=c#0,0,100,100(dir=r;pos=r;xw=40;ar=2;tx=2.2.2.2.2.2.2.2.2.2.2#60,0,40,20))",
    ),
    (
      "aspect_ratio_flex_column_fill_max_height__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;ai=s;fd=c#0,0,100,100(bs=c;pos=r;xw=40;ar=2;tx=2.2.2.2.2.2.2.2.2.2.2#0,0,40,20))",
    ),
    (
      "aspect_ratio_flex_column_fill_max_height__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;ai=s;fd=c#0,0,100,100(dir=r;bs=c;pos=r;xw=40;ar=2;tx=2.2.2.2.2.2.2.2.2.2.2#60,0,40,20))",
    ),
    (
      "aspect_ratio_flex_column_fill_max_width__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;ai=s;fd=c#0,0,100,100(pos=r;xh=20;ar=2;tx=2.2.2.2#0,0,40,20))",
    ),
    (
      "aspect_ratio_flex_column_fill_max_width__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;ai=s;fd=c#0,0,100,100(dir=r;pos=r;xh=20;ar=2;tx=2.2.2.2#60,0,40,20))",
    ),
    (
      "aspect_ratio_flex_column_fill_max_width__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;ai=s;fd=c#0,0,100,100(bs=c;pos=r;xh=20;ar=2;tx=2.2.2.2#0,0,40,20))",
    ),
    (
      "aspect_ratio_flex_column_fill_max_width__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;ai=s;fd=c#0,0,100,100(dir=r;bs=c;pos=r;xh=20;ar=2;tx=2.2.2.2#60,0,40,20))",
    ),
    (
      "aspect_ratio_flex_column_fill_min_height__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;ai=s;fd=c#0,0,100,100(pos=r;mw=40;ar=2#0,0,40,20))",
    ),
    (
      "aspect_ratio_flex_column_fill_min_height__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;ai=s;fd=c#0,0,100,100(dir=r;pos=r;mw=40;ar=2#60,0,40,20))",
    ),
    (
      "aspect_ratio_flex_column_fill_min_height__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;ai=s;fd=c#0,0,100,100(bs=c;pos=r;mw=40;ar=2#0,0,40,20))",
    ),
    (
      "aspect_ratio_flex_column_fill_min_height__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;ai=s;fd=c#0,0,100,100(dir=r;bs=c;pos=r;mw=40;ar=2#60,0,40,20))",
    ),
    (
      "aspect_ratio_flex_column_fill_min_width__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;ai=s;fd=c#0,0,100,100(pos=r;mh=40;ar=2#0,0,80,40))",
    ),
    (
      "aspect_ratio_flex_column_fill_min_width__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;ai=s;fd=c#0,0,100,100(dir=r;pos=r;mh=40;ar=2#20,0,80,40))",
    ),
    (
      "aspect_ratio_flex_column_fill_min_width__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;ai=s;fd=c#0,0,100,100(bs=c;pos=r;mh=40;ar=2#0,0,80,40))",
    ),
    (
      "aspect_ratio_flex_column_fill_min_width__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;ai=s;fd=c#0,0,100,100(dir=r;bs=c;pos=r;mh=40;ar=2#20,0,80,40))",
    ),
    (
      "aspect_ratio_flex_column_fill_width__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;ai=s;fd=c#0,0,100,100(pos=r;h=40;ar=2#0,0,80,40))",
    ),
    (
      "aspect_ratio_flex_column_fill_width__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;ai=s;fd=c#0,0,100,100(dir=r;pos=r;h=40;ar=2#20,0,80,40))",
    ),
    (
      "aspect_ratio_flex_column_fill_width__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;ai=s;fd=c#0,0,100,100(bs=c;pos=r;h=40;ar=2#0,0,80,40))",
    ),
    (
      "aspect_ratio_flex_column_fill_width__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;ai=s;fd=c#0,0,100,100(dir=r;bs=c;pos=r;h=40;ar=2#20,0,80,40))",
    ),
    (
      "aspect_ratio_flex_column_stretch_fill_height__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;fd=c#0,0,100,100(pos=r;w=40;ar=2#0,0,40,20))",
    ),
    (
      "aspect_ratio_flex_column_stretch_fill_height__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;fd=c#0,0,100,100(dir=r;pos=r;w=40;ar=2#60,0,40,20))",
    ),
    (
      "aspect_ratio_flex_column_stretch_fill_height__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;fd=c#0,0,100,100(bs=c;pos=r;w=40;ar=2#0,0,40,20))",
    ),
    (
      "aspect_ratio_flex_column_stretch_fill_height__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;fd=c#0,0,100,100(dir=r;bs=c;pos=r;w=40;ar=2#60,0,40,20))",
    ),
    (
      "aspect_ratio_flex_column_stretch_fill_max_height__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;fd=c#0,0,100,100(pos=r;xw=40;ar=2;tx=2.2.2.2.2.2.2.2.2.2.2#0,0,40,20))",
    ),
    (
      "aspect_ratio_flex_column_stretch_fill_max_height__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;fd=c#0,0,100,100(dir=r;pos=r;xw=40;ar=2;tx=2.2.2.2.2.2.2.2.2.2.2#60,0,40,20))",
    ),
    (
      "aspect_ratio_flex_column_stretch_fill_max_height__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;fd=c#0,0,100,100(bs=c;pos=r;xw=40;ar=2;tx=2.2.2.2.2.2.2.2.2.2.2#0,0,40,20))",
    ),
    (
      "aspect_ratio_flex_column_stretch_fill_max_height__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;fd=c#0,0,100,100(dir=r;bs=c;pos=r;xw=40;ar=2;tx=2.2.2.2.2.2.2.2.2.2.2#60,0,40,20))",
    ),
    (
      "aspect_ratio_flex_column_stretch_fill_max_width__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;fd=c#0,0,100,100(pos=r;xh=20;ar=2;tx=2.2.2.2#0,0,100,20))",
    ),
    (
      "aspect_ratio_flex_column_stretch_fill_max_width__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;fd=c#0,0,100,100(dir=r;pos=r;xh=20;ar=2;tx=2.2.2.2#0,0,100,20))",
    ),
    (
      "aspect_ratio_flex_column_stretch_fill_max_width__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;fd=c#0,0,100,100(bs=c;pos=r;xh=20;ar=2;tx=2.2.2.2#0,0,100,20))",
    ),
    (
      "aspect_ratio_flex_column_stretch_fill_max_width__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;fd=c#0,0,100,100(dir=r;bs=c;pos=r;xh=20;ar=2;tx=2.2.2.2#0,0,100,20))",
    ),
    (
      "aspect_ratio_flex_column_stretch_fill_width__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;fd=c#0,0,100,100(pos=r;h=40;ar=2#0,0,100,40))",
    ),
    (
      "aspect_ratio_flex_column_stretch_fill_width__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;fd=c#0,0,100,100(dir=r;pos=r;h=40;ar=2#0,0,100,40))",
    ),
    (
      "aspect_ratio_flex_column_stretch_fill_width__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;fd=c#0,0,100,100(bs=c;pos=r;h=40;ar=2#0,0,100,40))",
    ),
    (
      "aspect_ratio_flex_column_stretch_fill_width__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;fd=c#0,0,100,100(dir=r;bs=c;pos=r;h=40;ar=2#0,0,100,40))",
    ),
    (
      "aspect_ratio_flex_row_fill_height__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;ai=s#0,0,100,100(pos=r;w=40;ar=2#0,0,40,20))",
    ),
    (
      "aspect_ratio_flex_row_fill_height__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;ai=s#0,0,100,100(dir=r;pos=r;w=40;ar=2#60,0,40,20))",
    ),
    (
      "aspect_ratio_flex_row_fill_height__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;ai=s#0,0,100,100(bs=c;pos=r;w=40;ar=2#0,0,40,20))",
    ),
    (
      "aspect_ratio_flex_row_fill_height__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;ai=s#0,0,100,100(dir=r;bs=c;pos=r;w=40;ar=2#60,0,40,20))",
    ),
    (
      "aspect_ratio_flex_row_fill_max_height__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;ai=s#0,0,100,100(pos=r;xw=40;ar=2;tx=2.2.2.2.2.2.2.2.2.2.2#0,0,40,20))",
    ),
    (
      "aspect_ratio_flex_row_fill_max_height__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;ai=s#0,0,100,100(dir=r;pos=r;xw=40;ar=2;tx=2.2.2.2.2.2.2.2.2.2.2#60,0,40,20))",
    ),
    (
      "aspect_ratio_flex_row_fill_max_height__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;ai=s#0,0,100,100(bs=c;pos=r;xw=40;ar=2;tx=2.2.2.2.2.2.2.2.2.2.2#0,0,40,20))",
    ),
    (
      "aspect_ratio_flex_row_fill_max_height__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;ai=s#0,0,100,100(dir=r;bs=c;pos=r;xw=40;ar=2;tx=2.2.2.2.2.2.2.2.2.2.2#60,0,40,20))",
    ),
    (
      "aspect_ratio_flex_row_fill_max_width__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;ai=s#0,0,100,100(pos=r;xh=20;ar=2;tx=2.2.2.2#0,0,40,20))",
    ),
    (
      "aspect_ratio_flex_row_fill_max_width__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;ai=s#0,0,100,100(dir=r;pos=r;xh=20;ar=2;tx=2.2.2.2#60,0,40,20))",
    ),
    (
      "aspect_ratio_flex_row_fill_max_width__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;ai=s#0,0,100,100(bs=c;pos=r;xh=20;ar=2;tx=2.2.2.2#0,0,40,20))",
    ),
    (
      "aspect_ratio_flex_row_fill_max_width__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;ai=s#0,0,100,100(dir=r;bs=c;pos=r;xh=20;ar=2;tx=2.2.2.2#60,0,40,20))",
    ),
    (
      "aspect_ratio_flex_row_fill_min_height__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;ai=s#0,0,100,100(pos=r;mw=40;ar=2#0,0,40,20))",
    ),
    (
      "aspect_ratio_flex_row_fill_min_height__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;ai=s#0,0,100,100(dir=r;pos=r;mw=40;ar=2#60,0,40,20))",
    ),
    (
      "aspect_ratio_flex_row_fill_min_height__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;ai=s#0,0,100,100(bs=c;pos=r;mw=40;ar=2#0,0,40,20))",
    ),
    (
      "aspect_ratio_flex_row_fill_min_height__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;ai=s#0,0,100,100(dir=r;bs=c;pos=r;mw=40;ar=2#60,0,40,20))",
    ),
    (
      "aspect_ratio_flex_row_fill_min_width__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;ai=s#0,0,100,100(pos=r;mh=40;ar=2#0,0,80,40))",
    ),
    (
      "aspect_ratio_flex_row_fill_min_width__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;ai=s#0,0,100,100(dir=r;pos=r;mh=40;ar=2#20,0,80,40))",
    ),
    (
      "aspect_ratio_flex_row_fill_min_width__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;ai=s#0,0,100,100(bs=c;pos=r;mh=40;ar=2#0,0,80,40))",
    ),
    (
      "aspect_ratio_flex_row_fill_min_width__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;ai=s#0,0,100,100(dir=r;bs=c;pos=r;mh=40;ar=2#20,0,80,40))",
    ),
    (
      "aspect_ratio_flex_row_fill_width__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;ai=s#0,0,100,100(pos=r;h=40;ar=2#0,0,80,40))",
    ),
    (
      "aspect_ratio_flex_row_fill_width__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;ai=s#0,0,100,100(dir=r;pos=r;h=40;ar=2#20,0,80,40))",
    ),
    (
      "aspect_ratio_flex_row_fill_width__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;ai=s#0,0,100,100(bs=c;pos=r;h=40;ar=2#0,0,80,40))",
    ),
    (
      "aspect_ratio_flex_row_fill_width__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;ai=s#0,0,100,100(dir=r;bs=c;pos=r;h=40;ar=2#20,0,80,40))",
    ),
    (
      "aspect_ratio_flex_row_stretch_fill_height__border_box_ltr", "1|M,M|(pos=a;w=100;h=100#0,0,100,100(pos=r;w=40;ar=2#0,0,40,100))",
    ),
    (
      "aspect_ratio_flex_row_stretch_fill_height__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=r;w=40;ar=2#60,0,40,100))",
    ),
    (
      "aspect_ratio_flex_row_stretch_fill_height__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=r;w=40;ar=2#0,0,40,100))",
    ),
    (
      "aspect_ratio_flex_row_stretch_fill_height__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=r;w=40;ar=2#60,0,40,100))",
    ),
    (
      "aspect_ratio_flex_row_stretch_fill_max_height__border_box_ltr", "1|M,M|(pos=a;w=100;h=100#0,0,100,100(pos=r;xw=40;ar=2;tx=2.2.2.2.2.2.2.2.2.2.2#0,0,40,100))",
    ),
    (
      "aspect_ratio_flex_row_stretch_fill_max_height__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=r;xw=40;ar=2;tx=2.2.2.2.2.2.2.2.2.2.2#60,0,40,100))",
    ),
    (
      "aspect_ratio_flex_row_stretch_fill_max_height__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=r;xw=40;ar=2;tx=2.2.2.2.2.2.2.2.2.2.2#0,0,40,100))",
    ),
    (
      "aspect_ratio_flex_row_stretch_fill_max_height__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=r;xw=40;ar=2;tx=2.2.2.2.2.2.2.2.2.2.2#60,0,40,100))",
    ),
    (
      "aspect_ratio_flex_row_stretch_fill_max_width__border_box_ltr", "1|M,M|(pos=a;w=100;h=100#0,0,100,100(pos=r;xh=20;ar=2;tx=2.2.2.2#0,0,40,20))",
    ),
    (
      "aspect_ratio_flex_row_stretch_fill_max_width__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=r;xh=20;ar=2;tx=2.2.2.2#60,0,40,20))",
    ),
    (
      "aspect_ratio_flex_row_stretch_fill_max_width__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=r;xh=20;ar=2;tx=2.2.2.2#0,0,40,20))",
    ),
    (
      "aspect_ratio_flex_row_stretch_fill_max_width__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=r;xh=20;ar=2;tx=2.2.2.2#60,0,40,20))",
    ),
    (
      "aspect_ratio_flex_row_stretch_fill_width__border_box_ltr", "1|M,M|(pos=a;w=100;h=100#0,0,100,100(pos=r;h=40;ar=2#0,0,80,40))",
    ),
    (
      "aspect_ratio_flex_row_stretch_fill_width__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=r;h=40;ar=2#20,0,80,40))",
    ),
    (
      "aspect_ratio_flex_row_stretch_fill_width__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=r;h=40;ar=2#0,0,80,40))",
    ),
    (
      "aspect_ratio_flex_row_stretch_fill_width__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=r;h=40;ar=2#20,0,80,40))",
    ),
    (
      "balance_column__border_box_ltr", "1|M,M|(pos=a;h=100;fd=c;fw=b#0,0,60,100(pos=r;w=30;h=31#0,0,30,31)(pos=r;w=30;h=32#0,31,30,32)(pos=r;w=30;h=33#30,0,30,33)(pos=r;w=30;h=34#30,33,30,34))",
    ),
    (
      "balance_column__border_box_rtl", "1|M,M|(dir=r;pos=a;h=100;fd=c;fw=b#0,0,60,100(dir=r;pos=r;w=30;h=31#30,0,30,31)(dir=r;pos=r;w=30;h=32#30,31,30,32)(dir=r;pos=r;w=30;h=33#0,0,30,33)(dir=r;pos=r;w=30;h=34#0,33,30,34))",
    ),
    (
      "balance_column__content_box_ltr", "1|M,M|(bs=c;pos=a;h=100;fd=c;fw=b#0,0,60,100(bs=c;pos=r;w=30;h=31#0,0,30,31)(bs=c;pos=r;w=30;h=32#0,31,30,32)(bs=c;pos=r;w=30;h=33#30,0,30,33)(bs=c;pos=r;w=30;h=34#30,33,30,34))",
    ),
    (
      "balance_column__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;h=100;fd=c;fw=b#0,0,60,100(dir=r;bs=c;pos=r;w=30;h=31#30,0,30,31)(dir=r;bs=c;pos=r;w=30;h=32#30,31,30,32)(dir=r;bs=c;pos=r;w=30;h=33#0,0,30,33)(dir=r;bs=c;pos=r;w=30;h=34#0,33,30,34))",
    ),
    (
      "balance_column_intrinsic_line_count__border_box_ltr", "1|M,M|(pos=a;rg=20;fd=c;fw=b;flc=2#0,0,80,100(pos=r;w=40;h=80#0,0,40,80)(pos=r;w=40;h=40#40,0,40,40)(pos=r;w=40;h=40#40,60,40,40))",
    ),
    (
      "balance_column_intrinsic_line_count__border_box_rtl", "1|M,M|(dir=r;pos=a;rg=20;fd=c;fw=b;flc=2#0,0,80,100(dir=r;pos=r;w=40;h=80#40,0,40,80)(dir=r;pos=r;w=40;h=40#0,0,40,40)(dir=r;pos=r;w=40;h=40#0,60,40,40))",
    ),
    (
      "balance_column_intrinsic_line_count__content_box_ltr", "1|M,M|(bs=c;pos=a;rg=20;fd=c;fw=b;flc=2#0,0,80,100(bs=c;pos=r;w=40;h=80#0,0,40,80)(bs=c;pos=r;w=40;h=40#40,0,40,40)(bs=c;pos=r;w=40;h=40#40,60,40,40))",
    ),
    (
      "balance_column_intrinsic_line_count__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;rg=20;fd=c;fw=b;flc=2#0,0,80,100(dir=r;bs=c;pos=r;w=40;h=80#40,0,40,80)(dir=r;bs=c;pos=r;w=40;h=40#0,0,40,40)(dir=r;bs=c;pos=r;w=40;h=40#0,60,40,40))",
    ),
    (
      "balance_column_line_count_content_measure__border_box_ltr", "1|M,M|(pos=a;w=220;cg=20;ai=s;ac=s;fd=c;fw=b;flc=2#0,0,220,20(pos=r;w=200;tx=10.10#0,0,200,10)(pos=r;w=200;tx=10.10#0,10,200,10)(pos=r;w=200;tx=10.10#220,0,200,10))",
    ),
    (
      "balance_column_line_count_content_measure__border_box_rtl", "1|M,M|(dir=r;pos=a;w=220;cg=20;ai=s;ac=s;fd=c;fw=b;flc=2#0,0,220,20(dir=r;pos=r;w=200;tx=10.10#20,0,200,10)(dir=r;pos=r;w=200;tx=10.10#20,10,200,10)(dir=r;pos=r;w=200;tx=10.10#-200,0,200,10))",
    ),
    (
      "balance_column_line_count_content_measure__content_box_ltr", "1|M,M|(bs=c;pos=a;w=220;cg=20;ai=s;ac=s;fd=c;fw=b;flc=2#0,0,220,20(bs=c;pos=r;w=200;tx=10.10#0,0,200,10)(bs=c;pos=r;w=200;tx=10.10#0,10,200,10)(bs=c;pos=r;w=200;tx=10.10#220,0,200,10))",
    ),
    (
      "balance_column_line_count_content_measure__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=220;cg=20;ai=s;ac=s;fd=c;fw=b;flc=2#0,0,220,20(dir=r;bs=c;pos=r;w=200;tx=10.10#20,0,200,10)(dir=r;bs=c;pos=r;w=200;tx=10.10#20,10,200,10)(dir=r;bs=c;pos=r;w=200;tx=10.10#-200,0,200,10))",
    ),
    (
      "balance_column_line_count_cross_space__border_box_ltr", "1|M,M|(pos=a;w=210;h=100;cg=10;ai=s;ac=s;fd=c;fw=b;flc=2#0,0,210,100(pos=r;tx=10.10.10#0,0,100,30)(pos=r;w=30;h=60#110,0,30,60))",
    ),
    (
      "balance_column_line_count_cross_space__border_box_rtl", "1|M,M|(dir=r;pos=a;w=210;h=100;cg=10;ai=s;ac=s;fd=c;fw=b;flc=2#0,0,210,100(dir=r;pos=r;tx=10.10.10#110,0,100,30)(dir=r;pos=r;w=30;h=60#70,0,30,60))",
    ),
    (
      "balance_column_line_count_cross_space__content_box_ltr", "1|M,M|(bs=c;pos=a;w=210;h=100;cg=10;ai=s;ac=s;fd=c;fw=b;flc=2#0,0,210,100(bs=c;pos=r;tx=10.10.10#0,0,100,30)(bs=c;pos=r;w=30;h=60#110,0,30,60))",
    ),
    (
      "balance_column_line_count_cross_space__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=210;h=100;cg=10;ai=s;ac=s;fd=c;fw=b;flc=2#0,0,210,100(dir=r;bs=c;pos=r;tx=10.10.10#110,0,100,30)(dir=r;bs=c;pos=r;w=30;h=60#70,0,30,60))",
    ),
    (
      "balance_nowrap_line_count_no_effect__border_box_ltr", "1|M,M|(pos=a;w=20;cg=20;flc=10000#0,0,20,20(pos=r;w=20;h=20;fs=0#0,0,20,20)(pos=r;w=20;h=20;fs=0#40,0,20,20)(pos=r;w=20;h=20;fs=0#80,0,20,20)(pos=r;w=20;h=20;fs=0#120,0,20,20)(pos=r;w=20;h=20;fs=0#160,0,20,20)(pos=r;w=20;h=20;fs=0#200,0,20,20))",
    ),
    (
      "balance_nowrap_line_count_no_effect__border_box_rtl", "1|M,M|(dir=r;pos=a;w=20;cg=20;flc=10000#0,0,20,20(dir=r;pos=r;w=20;h=20;fs=0#0,0,20,20)(dir=r;pos=r;w=20;h=20;fs=0#-40,0,20,20)(dir=r;pos=r;w=20;h=20;fs=0#-80,0,20,20)(dir=r;pos=r;w=20;h=20;fs=0#-120,0,20,20)(dir=r;pos=r;w=20;h=20;fs=0#-160,0,20,20)(dir=r;pos=r;w=20;h=20;fs=0#-200,0,20,20))",
    ),
    (
      "balance_nowrap_line_count_no_effect__content_box_ltr", "1|M,M|(bs=c;pos=a;w=20;cg=20;flc=10000#0,0,20,20(bs=c;pos=r;w=20;h=20;fs=0#0,0,20,20)(bs=c;pos=r;w=20;h=20;fs=0#40,0,20,20)(bs=c;pos=r;w=20;h=20;fs=0#80,0,20,20)(bs=c;pos=r;w=20;h=20;fs=0#120,0,20,20)(bs=c;pos=r;w=20;h=20;fs=0#160,0,20,20)(bs=c;pos=r;w=20;h=20;fs=0#200,0,20,20))",
    ),
    (
      "balance_nowrap_line_count_no_effect__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=20;cg=20;flc=10000#0,0,20,20(dir=r;bs=c;pos=r;w=20;h=20;fs=0#0,0,20,20)(dir=r;bs=c;pos=r;w=20;h=20;fs=0#-40,0,20,20)(dir=r;bs=c;pos=r;w=20;h=20;fs=0#-80,0,20,20)(dir=r;bs=c;pos=r;w=20;h=20;fs=0#-120,0,20,20)(dir=r;bs=c;pos=r;w=20;h=20;fs=0#-160,0,20,20)(dir=r;bs=c;pos=r;w=20;h=20;fs=0#-200,0,20,20))",
    ),
    (
      "balance_row__border_box_ltr", "1|M,M|(pos=a;w=100;fw=b#0,0,100,60(pos=r;w=31;h=30#0,0,31,30)(pos=r;w=32;h=30#31,0,32,30)(pos=r;w=33;h=30#0,30,33,30)(pos=r;w=34;h=30#33,30,34,30))",
    ),
    (
      "balance_row__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;fw=b#0,0,100,60(dir=r;pos=r;w=31;h=30#69,0,31,30)(dir=r;pos=r;w=32;h=30#37,0,32,30)(dir=r;pos=r;w=33;h=30#67,30,33,30)(dir=r;pos=r;w=34;h=30#33,30,34,30))",
    ),
    (
      "balance_row__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;fw=b#0,0,100,60(bs=c;pos=r;w=31;h=30#0,0,31,30)(bs=c;pos=r;w=32;h=30#31,0,32,30)(bs=c;pos=r;w=33;h=30#0,30,33,30)(bs=c;pos=r;w=34;h=30#33,30,34,30))",
    ),
    (
      "balance_row__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;fw=b#0,0,100,60(dir=r;bs=c;pos=r;w=31;h=30#69,0,31,30)(dir=r;bs=c;pos=r;w=32;h=30#37,0,32,30)(dir=r;bs=c;pos=r;w=33;h=30#67,30,33,30)(dir=r;bs=c;pos=r;w=34;h=30#33,30,34,30))",
    ),
    (
      "balance_row_all_oversized_items__border_box_ltr", "1|M,M|(pos=a;w=100;fw=b#0,0,100,40(pos=r;w=150;h=20#0,0,100,20)(pos=r;w=150;h=20#0,20,100,20))",
    ),
    (
      "balance_row_all_oversized_items__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;fw=b#0,0,100,40(dir=r;pos=r;w=150;h=20#0,0,100,20)(dir=r;pos=r;w=150;h=20#0,20,100,20))",
    ),
    (
      "balance_row_all_oversized_items__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;fw=b#0,0,100,40(bs=c;pos=r;w=150;h=20#0,0,100,20)(bs=c;pos=r;w=150;h=20#0,20,100,20))",
    ),
    (
      "balance_row_all_oversized_items__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;fw=b#0,0,100,40(dir=r;bs=c;pos=r;w=150;h=20#0,0,100,20)(dir=r;bs=c;pos=r;w=150;h=20#0,20,100,20))",
    ),
    (
      "balance_row_all_perfect_fit__border_box_ltr", "1|M,M|(pos=a;w=100;fw=b#0,0,100,60(pos=r;w=100;h=20#0,0,100,20)(pos=r;w=100;h=20#0,20,100,20)(pos=r;w=100;h=20#0,40,100,20))",
    ),
    (
      "balance_row_all_perfect_fit__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;fw=b#0,0,100,60(dir=r;pos=r;w=100;h=20#0,0,100,20)(dir=r;pos=r;w=100;h=20#0,20,100,20)(dir=r;pos=r;w=100;h=20#0,40,100,20))",
    ),
    (
      "balance_row_all_perfect_fit__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;fw=b#0,0,100,60(bs=c;pos=r;w=100;h=20#0,0,100,20)(bs=c;pos=r;w=100;h=20#0,20,100,20)(bs=c;pos=r;w=100;h=20#0,40,100,20))",
    ),
    (
      "balance_row_all_perfect_fit__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;fw=b#0,0,100,60(dir=r;bs=c;pos=r;w=100;h=20#0,0,100,20)(dir=r;bs=c;pos=r;w=100;h=20#0,20,100,20)(dir=r;bs=c;pos=r;w=100;h=20#0,40,100,20))",
    ),
    (
      "balance_row_complex__border_box_ltr", "1|M,M|(pos=a;w=250;cg=10;fw=b#0,0,250,200(pos=r;w=100;h=20#0,0,100,20)(pos=r;w=20;h=20#110,0,20,20)(pos=r;w=40;h=20#0,20,40,20)(pos=r;w=70;h=20#50,20,70,20)(pos=r;w=20;h=20#130,20,20,20)(pos=r;w=10;h=20#160,20,10,20)(pos=r;w=250;h=20#0,40,250,20)(pos=r;w=20;h=20#0,60,20,20)(pos=r;w=50;h=20#30,60,50,20)(pos=r;w=65;h=20#90,60,65,20)(pos=r;w=50;h=20#0,80,50,20)(pos=r;w=55;h=20#60,80,55,20)(pos=r;w=50;h=20#125,80,50,20)(pos=r;w=50;h=20#0,100,50,20)(pos=r;w=90;h=20#60,100,90,20)(pos=r;w=50;h=20#160,100,50,20)(pos=r;w=20;h=20#0,120,20,20)(pos=r;w=20;h=20#30,120,20,20)(pos=r;w=50;h=20#60,120,50,20)(pos=r;w=50;h=20#120,120,50,20)(pos=r;w=65;h=20#0,140,65,20)(pos=r;w=65;h=20#75,140,65,20)(pos=r;w=50;h=20#150,140,50,20)(pos=r;w=150;h=20#0,160,150,20)(pos=r;w=50;h=20#0,180,50,20)(pos=r;w=50;h=20#60,180,50,20))",
    ),
    (
      "balance_row_complex__border_box_rtl", "1|M,M|(dir=r;pos=a;w=250;cg=10;fw=b#0,0,250,200(dir=r;pos=r;w=100;h=20#150,0,100,20)(dir=r;pos=r;w=20;h=20#120,0,20,20)(dir=r;pos=r;w=40;h=20#210,20,40,20)(dir=r;pos=r;w=70;h=20#130,20,70,20)(dir=r;pos=r;w=20;h=20#100,20,20,20)(dir=r;pos=r;w=10;h=20#80,20,10,20)(dir=r;pos=r;w=250;h=20#0,40,250,20)(dir=r;pos=r;w=20;h=20#230,60,20,20)(dir=r;pos=r;w=50;h=20#170,60,50,20)(dir=r;pos=r;w=65;h=20#95,60,65,20)(dir=r;pos=r;w=50;h=20#200,80,50,20)(dir=r;pos=r;w=55;h=20#135,80,55,20)(dir=r;pos=r;w=50;h=20#75,80,50,20)(dir=r;pos=r;w=50;h=20#200,100,50,20)(dir=r;pos=r;w=90;h=20#100,100,90,20)(dir=r;pos=r;w=50;h=20#40,100,50,20)(dir=r;pos=r;w=20;h=20#230,120,20,20)(dir=r;pos=r;w=20;h=20#200,120,20,20)(dir=r;pos=r;w=50;h=20#140,120,50,20)(dir=r;pos=r;w=50;h=20#80,120,50,20)(dir=r;pos=r;w=65;h=20#185,140,65,20)(dir=r;pos=r;w=65;h=20#110,140,65,20)(dir=r;pos=r;w=50;h=20#50,140,50,20)(dir=r;pos=r;w=150;h=20#100,160,150,20)(dir=r;pos=r;w=50;h=20#200,180,50,20)(dir=r;pos=r;w=50;h=20#140,180,50,20))",
    ),
    (
      "balance_row_complex__content_box_ltr", "1|M,M|(bs=c;pos=a;w=250;cg=10;fw=b#0,0,250,200(bs=c;pos=r;w=100;h=20#0,0,100,20)(bs=c;pos=r;w=20;h=20#110,0,20,20)(bs=c;pos=r;w=40;h=20#0,20,40,20)(bs=c;pos=r;w=70;h=20#50,20,70,20)(bs=c;pos=r;w=20;h=20#130,20,20,20)(bs=c;pos=r;w=10;h=20#160,20,10,20)(bs=c;pos=r;w=250;h=20#0,40,250,20)(bs=c;pos=r;w=20;h=20#0,60,20,20)(bs=c;pos=r;w=50;h=20#30,60,50,20)(bs=c;pos=r;w=65;h=20#90,60,65,20)(bs=c;pos=r;w=50;h=20#0,80,50,20)(bs=c;pos=r;w=55;h=20#60,80,55,20)(bs=c;pos=r;w=50;h=20#125,80,50,20)(bs=c;pos=r;w=50;h=20#0,100,50,20)(bs=c;pos=r;w=90;h=20#60,100,90,20)(bs=c;pos=r;w=50;h=20#160,100,50,20)(bs=c;pos=r;w=20;h=20#0,120,20,20)(bs=c;pos=r;w=20;h=20#30,120,20,20)(bs=c;pos=r;w=50;h=20#60,120,50,20)(bs=c;pos=r;w=50;h=20#120,120,50,20)(bs=c;pos=r;w=65;h=20#0,140,65,20)(bs=c;pos=r;w=65;h=20#75,140,65,20)(bs=c;pos=r;w=50;h=20#150,140,50,20)(bs=c;pos=r;w=150;h=20#0,160,150,20)(bs=c;pos=r;w=50;h=20#0,180,50,20)(bs=c;pos=r;w=50;h=20#60,180,50,20))",
    ),
    (
      "balance_row_complex__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=250;cg=10;fw=b#0,0,250,200(dir=r;bs=c;pos=r;w=100;h=20#150,0,100,20)(dir=r;bs=c;pos=r;w=20;h=20#120,0,20,20)(dir=r;bs=c;pos=r;w=40;h=20#210,20,40,20)(dir=r;bs=c;pos=r;w=70;h=20#130,20,70,20)(dir=r;bs=c;pos=r;w=20;h=20#100,20,20,20)(dir=r;bs=c;pos=r;w=10;h=20#80,20,10,20)(dir=r;bs=c;pos=r;w=250;h=20#0,40,250,20)(dir=r;bs=c;pos=r;w=20;h=20#230,60,20,20)(dir=r;bs=c;pos=r;w=50;h=20#170,60,50,20)(dir=r;bs=c;pos=r;w=65;h=20#95,60,65,20)(dir=r;bs=c;pos=r;w=50;h=20#200,80,50,20)(dir=r;bs=c;pos=r;w=55;h=20#135,80,55,20)(dir=r;bs=c;pos=r;w=50;h=20#75,80,50,20)(dir=r;bs=c;pos=r;w=50;h=20#200,100,50,20)(dir=r;bs=c;pos=r;w=90;h=20#100,100,90,20)(dir=r;bs=c;pos=r;w=50;h=20#40,100,50,20)(dir=r;bs=c;pos=r;w=20;h=20#230,120,20,20)(dir=r;bs=c;pos=r;w=20;h=20#200,120,20,20)(dir=r;bs=c;pos=r;w=50;h=20#140,120,50,20)(dir=r;bs=c;pos=r;w=50;h=20#80,120,50,20)(dir=r;bs=c;pos=r;w=65;h=20#185,140,65,20)(dir=r;bs=c;pos=r;w=65;h=20#110,140,65,20)(dir=r;bs=c;pos=r;w=50;h=20#50,140,50,20)(dir=r;bs=c;pos=r;w=150;h=20#100,160,150,20)(dir=r;bs=c;pos=r;w=50;h=20#200,180,50,20)(dir=r;bs=c;pos=r;w=50;h=20#140,180,50,20))",
    ),
    (
      "balance_row_flex_grow__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;cg=10;fw=b#0,0,100,100(pos=r;w=30;fg=1#0,0,50,50)(pos=r;w=20;fg=1#60,0,40,50)(pos=r;w=20;fg=1#0,50,40,50)(pos=r;w=30;fg=1#50,50,50,50))",
    ),
    (
      "balance_row_flex_grow__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;cg=10;fw=b#0,0,100,100(dir=r;pos=r;w=30;fg=1#50,0,50,50)(dir=r;pos=r;w=20;fg=1#0,0,40,50)(dir=r;pos=r;w=20;fg=1#60,50,40,50)(dir=r;pos=r;w=30;fg=1#0,50,50,50))",
    ),
    (
      "balance_row_flex_grow__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;cg=10;fw=b#0,0,100,100(bs=c;pos=r;w=30;fg=1#0,0,50,50)(bs=c;pos=r;w=20;fg=1#60,0,40,50)(bs=c;pos=r;w=20;fg=1#0,50,40,50)(bs=c;pos=r;w=30;fg=1#50,50,50,50))",
    ),
    (
      "balance_row_flex_grow__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;cg=10;fw=b#0,0,100,100(dir=r;bs=c;pos=r;w=30;fg=1#50,0,50,50)(dir=r;bs=c;pos=r;w=20;fg=1#0,0,40,50)(dir=r;bs=c;pos=r;w=20;fg=1#60,50,40,50)(dir=r;bs=c;pos=r;w=30;fg=1#0,50,50,50))",
    ),
    (
      "balance_row_gap__border_box_ltr", "1|M,M|(pos=a;w=100;cg=10;fw=b#0,0,100,60(pos=r;w=31;h=30#0,0,31,30)(pos=r;w=32;h=30#41,0,32,30)(pos=r;w=33;h=30#0,30,33,30)(pos=r;w=34;h=30#43,30,34,30))",
    ),
    (
      "balance_row_gap__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;cg=10;fw=b#0,0,100,60(dir=r;pos=r;w=31;h=30#69,0,31,30)(dir=r;pos=r;w=32;h=30#27,0,32,30)(dir=r;pos=r;w=33;h=30#67,30,33,30)(dir=r;pos=r;w=34;h=30#23,30,34,30))",
    ),
    (
      "balance_row_gap__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;cg=10;fw=b#0,0,100,60(bs=c;pos=r;w=31;h=30#0,0,31,30)(bs=c;pos=r;w=32;h=30#41,0,32,30)(bs=c;pos=r;w=33;h=30#0,30,33,30)(bs=c;pos=r;w=34;h=30#43,30,34,30))",
    ),
    (
      "balance_row_gap__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;cg=10;fw=b#0,0,100,60(dir=r;bs=c;pos=r;w=31;h=30#69,0,31,30)(dir=r;bs=c;pos=r;w=32;h=30#27,0,32,30)(dir=r;bs=c;pos=r;w=33;h=30#67,30,33,30)(dir=r;bs=c;pos=r;w=34;h=30#23,30,34,30))",
    ),
    (
      "balance_row_intrinsic_line_count__border_box_ltr", "1|M,M|(pos=a;fw=b;flc=2#0,0,60,60(pos=r;w=30;h=30#0,0,30,30)(pos=r;w=30;h=30#30,0,30,30)(pos=r;w=30;h=30#0,30,30,30)(pos=r;w=30;h=30#30,30,30,30))",
    ),
    (
      "balance_row_intrinsic_line_count__border_box_rtl", "1|M,M|(dir=r;pos=a;fw=b;flc=2#0,0,60,60(dir=r;pos=r;w=30;h=30#30,0,30,30)(dir=r;pos=r;w=30;h=30#0,0,30,30)(dir=r;pos=r;w=30;h=30#30,30,30,30)(dir=r;pos=r;w=30;h=30#0,30,30,30))",
    ),
    (
      "balance_row_intrinsic_line_count__content_box_ltr", "1|M,M|(bs=c;pos=a;fw=b;flc=2#0,0,60,60(bs=c;pos=r;w=30;h=30#0,0,30,30)(bs=c;pos=r;w=30;h=30#30,0,30,30)(bs=c;pos=r;w=30;h=30#0,30,30,30)(bs=c;pos=r;w=30;h=30#30,30,30,30))",
    ),
    (
      "balance_row_intrinsic_line_count__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;fw=b;flc=2#0,0,60,60(dir=r;bs=c;pos=r;w=30;h=30#30,0,30,30)(dir=r;bs=c;pos=r;w=30;h=30#0,0,30,30)(dir=r;bs=c;pos=r;w=30;h=30#30,30,30,30)(dir=r;bs=c;pos=r;w=30;h=30#0,30,30,30))",
    ),
    (
      "balance_row_large_sizes__border_box_ltr", "1|M,M|(pos=a;w=20000000;fw=b#0,0,20000000,25(pos=r;w=10000000;h=25#0,0,10000000,25)(pos=r;w=10000000;h=25#10000000,0,10000000,25))",
    ),
    (
      "balance_row_large_sizes__border_box_rtl", "1|M,M|(dir=r;pos=a;w=20000000;fw=b#0,0,20000000,25(dir=r;pos=r;w=10000000;h=25#10000000,0,10000000,25)(dir=r;pos=r;w=10000000;h=25#0,0,10000000,25))",
    ),
    (
      "balance_row_large_sizes__content_box_ltr", "1|M,M|(bs=c;pos=a;w=20000000;fw=b#0,0,20000000,25(bs=c;pos=r;w=10000000;h=25#0,0,10000000,25)(bs=c;pos=r;w=10000000;h=25#10000000,0,10000000,25))",
    ),
    (
      "balance_row_large_sizes__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=20000000;fw=b#0,0,20000000,25(dir=r;bs=c;pos=r;w=10000000;h=25#10000000,0,10000000,25)(dir=r;bs=c;pos=r;w=10000000;h=25#0,0,10000000,25))",
    ),
    (
      "balance_row_line_count__border_box_ltr", "1|M,M|(pos=a;w=100;fw=b;flc=3#0,0,100,90(pos=r;w=31;h=30#0,0,31,30)(pos=r;w=32;h=30#31,0,32,30)(pos=r;w=33;h=30#0,30,33,30)(pos=r;w=34;h=30#0,60,34,30))",
    ),
    (
      "balance_row_line_count__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;fw=b;flc=3#0,0,100,90(dir=r;pos=r;w=31;h=30#69,0,31,30)(dir=r;pos=r;w=32;h=30#37,0,32,30)(dir=r;pos=r;w=33;h=30#67,30,33,30)(dir=r;pos=r;w=34;h=30#66,60,34,30))",
    ),
    (
      "balance_row_line_count__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;fw=b;flc=3#0,0,100,90(bs=c;pos=r;w=31;h=30#0,0,31,30)(bs=c;pos=r;w=32;h=30#31,0,32,30)(bs=c;pos=r;w=33;h=30#0,30,33,30)(bs=c;pos=r;w=34;h=30#0,60,34,30))",
    ),
    (
      "balance_row_line_count__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;fw=b;flc=3#0,0,100,90(dir=r;bs=c;pos=r;w=31;h=30#69,0,31,30)(dir=r;bs=c;pos=r;w=32;h=30#37,0,32,30)(dir=r;bs=c;pos=r;w=33;h=30#67,30,33,30)(dir=r;bs=c;pos=r;w=34;h=30#66,60,34,30))",
    ),
    (
      "balance_row_line_count_exceeds_items__border_box_ltr", "1|M,M|(pos=a;w=100;fw=b;flc=10#0,0,100,90(pos=r;w=31;h=30#0,0,31,30)(pos=r;w=32;h=30#0,30,32,30)(pos=r;w=33;h=30#0,60,33,30))",
    ),
    (
      "balance_row_line_count_exceeds_items__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;fw=b;flc=10#0,0,100,90(dir=r;pos=r;w=31;h=30#69,0,31,30)(dir=r;pos=r;w=32;h=30#68,30,32,30)(dir=r;pos=r;w=33;h=30#67,60,33,30))",
    ),
    (
      "balance_row_line_count_exceeds_items__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;fw=b;flc=10#0,0,100,90(bs=c;pos=r;w=31;h=30#0,0,31,30)(bs=c;pos=r;w=32;h=30#0,30,32,30)(bs=c;pos=r;w=33;h=30#0,60,33,30))",
    ),
    (
      "balance_row_line_count_exceeds_items__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;fw=b;flc=10#0,0,100,90(dir=r;bs=c;pos=r;w=31;h=30#69,0,31,30)(dir=r;bs=c;pos=r;w=32;h=30#68,30,32,30)(dir=r;bs=c;pos=r;w=33;h=30#67,60,33,30))",
    ),
    (
      "balance_row_line_count_fit_content__border_box_ltr", "1|M,M|(pos=a;w=200;h=200;ai=fs;fd=c#0,0,200,200(pos=r;w=fc;cg=20;rg=20;fw=b;flc=2#0,0,100,70(pos=r;w=40;h=25#0,0,40,25)(pos=r;w=40;h=25#60,0,40,25)(pos=r;w=40;h=25#0,45,40,25)))",
    ),
    (
      "balance_row_line_count_fit_content__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=200;ai=fs;fd=c#0,0,200,200(dir=r;pos=r;w=fc;cg=20;rg=20;fw=b;flc=2#100,0,100,70(dir=r;pos=r;w=40;h=25#60,0,40,25)(dir=r;pos=r;w=40;h=25#0,0,40,25)(dir=r;pos=r;w=40;h=25#60,45,40,25)))",
    ),
    (
      "balance_row_line_count_fit_content__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=200;ai=fs;fd=c#0,0,200,200(bs=c;pos=r;w=fc;cg=20;rg=20;fw=b;flc=2#0,0,100,70(bs=c;pos=r;w=40;h=25#0,0,40,25)(bs=c;pos=r;w=40;h=25#60,0,40,25)(bs=c;pos=r;w=40;h=25#0,45,40,25)))",
    ),
    (
      "balance_row_line_count_fit_content__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=200;ai=fs;fd=c#0,0,200,200(dir=r;bs=c;pos=r;w=fc;cg=20;rg=20;fw=b;flc=2#100,0,100,70(dir=r;bs=c;pos=r;w=40;h=25#60,0,40,25)(dir=r;bs=c;pos=r;w=40;h=25#0,0,40,25)(dir=r;bs=c;pos=r;w=40;h=25#60,45,40,25)))",
    ),
    (
      "balance_row_line_count_identical_items__border_box_ltr", "1|M,M|(pos=a;w=100;fw=b;flc=3#0,0,100,90(pos=r;w=50;h=30#0,0,50,30)(pos=r;w=50;h=30#50,0,50,30)(pos=r;w=50;h=30#0,30,50,30)(pos=r;w=50;h=30#0,60,50,30))",
    ),
    (
      "balance_row_line_count_identical_items__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;fw=b;flc=3#0,0,100,90(dir=r;pos=r;w=50;h=30#50,0,50,30)(dir=r;pos=r;w=50;h=30#0,0,50,30)(dir=r;pos=r;w=50;h=30#50,30,50,30)(dir=r;pos=r;w=50;h=30#50,60,50,30))",
    ),
    (
      "balance_row_line_count_identical_items__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;fw=b;flc=3#0,0,100,90(bs=c;pos=r;w=50;h=30#0,0,50,30)(bs=c;pos=r;w=50;h=30#50,0,50,30)(bs=c;pos=r;w=50;h=30#0,30,50,30)(bs=c;pos=r;w=50;h=30#0,60,50,30))",
    ),
    (
      "balance_row_line_count_identical_items__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;fw=b;flc=3#0,0,100,90(dir=r;bs=c;pos=r;w=50;h=30#50,0,50,30)(dir=r;bs=c;pos=r;w=50;h=30#0,0,50,30)(dir=r;bs=c;pos=r;w=50;h=30#50,30,50,30)(dir=r;bs=c;pos=r;w=50;h=30#50,60,50,30))",
    ),
    (
      "balance_row_max_content_uneven_line_count__border_box_ltr", "1|M,M|(pos=a;cg=20;fw=b;flc=2#0,0,100,100(pos=r;w=100;h=50#0,0,100,50)(pos=r;w=30;h=50#0,50,30,50)(pos=r;w=30;h=50#50,50,30,50))",
    ),
    (
      "balance_row_max_content_uneven_line_count__border_box_rtl", "1|M,M|(dir=r;pos=a;cg=20;fw=b;flc=2#0,0,100,100(dir=r;pos=r;w=100;h=50#0,0,100,50)(dir=r;pos=r;w=30;h=50#70,50,30,50)(dir=r;pos=r;w=30;h=50#20,50,30,50))",
    ),
    (
      "balance_row_max_content_uneven_line_count__content_box_ltr", "1|M,M|(bs=c;pos=a;cg=20;fw=b;flc=2#0,0,100,100(bs=c;pos=r;w=100;h=50#0,0,100,50)(bs=c;pos=r;w=30;h=50#0,50,30,50)(bs=c;pos=r;w=30;h=50#50,50,30,50))",
    ),
    (
      "balance_row_max_content_uneven_line_count__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;cg=20;fw=b;flc=2#0,0,100,100(dir=r;bs=c;pos=r;w=100;h=50#0,0,100,50)(dir=r;bs=c;pos=r;w=30;h=50#70,50,30,50)(dir=r;bs=c;pos=r;w=30;h=50#20,50,30,50))",
    ),
    (
      "balance_row_min_content_line_count__border_box_ltr", "1|M,M|(pos=a;w=400;ai=fs#0,0,400,150(pos=r;w=mn;cg=20;fw=b;flc=2#0,0,100,150(pos=r;w=100;h=50#0,0,100,50)(pos=r;w=100;h=50#0,50,100,50)(pos=r;w=100;h=50#0,100,100,50)))",
    ),
    (
      "balance_row_min_content_line_count__border_box_rtl", "1|M,M|(dir=r;pos=a;w=400;ai=fs#0,0,400,150(dir=r;pos=r;w=mn;cg=20;fw=b;flc=2#300,0,100,150(dir=r;pos=r;w=100;h=50#0,0,100,50)(dir=r;pos=r;w=100;h=50#0,50,100,50)(dir=r;pos=r;w=100;h=50#0,100,100,50)))",
    ),
    (
      "balance_row_min_content_line_count__content_box_ltr", "1|M,M|(bs=c;pos=a;w=400;ai=fs#0,0,400,150(bs=c;pos=r;w=mn;cg=20;fw=b;flc=2#0,0,100,150(bs=c;pos=r;w=100;h=50#0,0,100,50)(bs=c;pos=r;w=100;h=50#0,50,100,50)(bs=c;pos=r;w=100;h=50#0,100,100,50)))",
    ),
    (
      "balance_row_min_content_line_count__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=400;ai=fs#0,0,400,150(dir=r;bs=c;pos=r;w=mn;cg=20;fw=b;flc=2#300,0,100,150(dir=r;bs=c;pos=r;w=100;h=50#0,0,100,50)(dir=r;bs=c;pos=r;w=100;h=50#0,50,100,50)(dir=r;bs=c;pos=r;w=100;h=50#0,100,100,50)))",
    ),
    (
      "balance_row_negative_margin__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;fw=b#0,0,100,100(pos=r;w=150;h=50;fg=1#0,0,100,50)(pos=r;w=0;h=50;mr=-50;ml=-50;fg=1#-50,50,200,50))",
    ),
    (
      "balance_row_negative_margin__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;fw=b#0,0,100,100(dir=r;pos=r;w=150;h=50;fg=1#0,0,100,50)(dir=r;pos=r;w=0;h=50;mr=-50;ml=-50;fg=1#-50,50,200,50))",
    ),
    (
      "balance_row_negative_margin__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;fw=b#0,0,100,100(bs=c;pos=r;w=150;h=50;fg=1#0,0,100,50)(bs=c;pos=r;w=0;h=50;mr=-50;ml=-50;fg=1#-50,50,200,50))",
    ),
    (
      "balance_row_negative_margin__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;fw=b#0,0,100,100(dir=r;bs=c;pos=r;w=150;h=50;fg=1#0,0,100,50)(dir=r;bs=c;pos=r;w=0;h=50;mr=-50;ml=-50;fg=1#-50,50,200,50))",
    ),
    (
      "balance_row_negative_margin_flexed__border_box_ltr", "1|M,M|(pos=a;w=100;cg=10;fw=b#0,0,100,60(pos=r;w=150;h=30;fg=1#0,0,100,30)(pos=r;w=0;h=30;xw=10;mr=-50;ml=-50;fg=1#-50,30,10,30)(pos=r;w=0;h=30;fg=1#-80,30,120,30)(pos=r;h=30;xw=50;fg=1#50,30,50,30))",
    ),
    (
      "balance_row_negative_margin_flexed__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;cg=10;fw=b#0,0,100,60(dir=r;pos=r;w=150;h=30;fg=1#0,0,100,30)(dir=r;pos=r;w=0;h=30;xw=10;mr=-50;ml=-50;fg=1#140,30,10,30)(dir=r;pos=r;w=0;h=30;fg=1#60,30,120,30)(dir=r;pos=r;h=30;xw=50;fg=1#0,30,50,30))",
    ),
    (
      "balance_row_negative_margin_flexed__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;cg=10;fw=b#0,0,100,60(bs=c;pos=r;w=150;h=30;fg=1#0,0,100,30)(bs=c;pos=r;w=0;h=30;xw=10;mr=-50;ml=-50;fg=1#-50,30,10,30)(bs=c;pos=r;w=0;h=30;fg=1#-80,30,120,30)(bs=c;pos=r;h=30;xw=50;fg=1#50,30,50,30))",
    ),
    (
      "balance_row_negative_margin_flexed__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;cg=10;fw=b#0,0,100,60(dir=r;bs=c;pos=r;w=150;h=30;fg=1#0,0,100,30)(dir=r;bs=c;pos=r;w=0;h=30;xw=10;mr=-50;ml=-50;fg=1#140,30,10,30)(dir=r;bs=c;pos=r;w=0;h=30;fg=1#60,30,120,30)(dir=r;bs=c;pos=r;h=30;xw=50;fg=1#0,30,50,30))",
    ),
    (
      "balance_row_oversized_item__border_box_ltr", "1|M,M|(pos=a;w=100;fw=b#0,0,100,90(pos=r;w=30;h=30;fs=0#0,0,30,30)(pos=r;w=150;h=30;fs=0#0,30,150,30)(pos=r;w=30;h=30;fs=0#0,60,30,30)(pos=r;w=30;h=30;fs=0#30,60,30,30))",
    ),
    (
      "balance_row_oversized_item__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;fw=b#0,0,100,90(dir=r;pos=r;w=30;h=30;fs=0#70,0,30,30)(dir=r;pos=r;w=150;h=30;fs=0#-50,30,150,30)(dir=r;pos=r;w=30;h=30;fs=0#70,60,30,30)(dir=r;pos=r;w=30;h=30;fs=0#40,60,30,30))",
    ),
    (
      "balance_row_oversized_item__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;fw=b#0,0,100,90(bs=c;pos=r;w=30;h=30;fs=0#0,0,30,30)(bs=c;pos=r;w=150;h=30;fs=0#0,30,150,30)(bs=c;pos=r;w=30;h=30;fs=0#0,60,30,30)(bs=c;pos=r;w=30;h=30;fs=0#30,60,30,30))",
    ),
    (
      "balance_row_oversized_item__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;fw=b#0,0,100,90(dir=r;bs=c;pos=r;w=30;h=30;fs=0#70,0,30,30)(dir=r;bs=c;pos=r;w=150;h=30;fs=0#-50,30,150,30)(dir=r;bs=c;pos=r;w=30;h=30;fs=0#70,60,30,30)(dir=r;bs=c;pos=r;w=30;h=30;fs=0#40,60,30,30))",
    ),
    (
      "balance_row_percent__border_box_ltr", "1|M,M|(pos=a;w=100;fw=b#0,0,100,60(pos=r;w=45%;h=30#0,0,45,30)(pos=r;w=45%;h=30#45,0,45,30)(pos=r;w=45%;h=30#0,30,45,30))",
    ),
    (
      "balance_row_percent__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;fw=b#0,0,100,60(dir=r;pos=r;w=45%;h=30#55,0,45,30)(dir=r;pos=r;w=45%;h=30#10,0,45,30)(dir=r;pos=r;w=45%;h=30#55,30,45,30))",
    ),
    (
      "balance_row_percent__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;fw=b#0,0,100,60(bs=c;pos=r;w=45%;h=30#0,0,45,30)(bs=c;pos=r;w=45%;h=30#45,0,45,30)(bs=c;pos=r;w=45%;h=30#0,30,45,30))",
    ),
    (
      "balance_row_percent__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;fw=b#0,0,100,60(dir=r;bs=c;pos=r;w=45%;h=30#55,0,45,30)(dir=r;bs=c;pos=r;w=45%;h=30#10,0,45,30)(dir=r;bs=c;pos=r;w=45%;h=30#55,30,45,30))",
    ),
    (
      "balance_row_percent_aspect_ratio_line_count__border_box_ltr", "1|M,M|(pos=a;w=220;h=100;cg=20;rg=20;ai=s;ac=s;fw=b;flc=2#0,0,220,100(pos=r;h=60%;ar=1#0,0,60,60)(pos=r;h=60%;ar=1#80,0,60,60)(pos=r;h=60%;ar=1#0,80,60,60))",
    ),
    (
      "balance_row_percent_aspect_ratio_line_count__border_box_rtl", "1|M,M|(dir=r;pos=a;w=220;h=100;cg=20;rg=20;ai=s;ac=s;fw=b;flc=2#0,0,220,100(dir=r;pos=r;h=60%;ar=1#160,0,60,60)(dir=r;pos=r;h=60%;ar=1#80,0,60,60)(dir=r;pos=r;h=60%;ar=1#160,80,60,60))",
    ),
    (
      "balance_row_percent_aspect_ratio_line_count__content_box_ltr", "1|M,M|(bs=c;pos=a;w=220;h=100;cg=20;rg=20;ai=s;ac=s;fw=b;flc=2#0,0,220,100(bs=c;pos=r;h=60%;ar=1#0,0,60,60)(bs=c;pos=r;h=60%;ar=1#80,0,60,60)(bs=c;pos=r;h=60%;ar=1#0,80,60,60))",
    ),
    (
      "balance_row_percent_aspect_ratio_line_count__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=220;h=100;cg=20;rg=20;ai=s;ac=s;fw=b;flc=2#0,0,220,100(dir=r;bs=c;pos=r;h=60%;ar=1#160,0,60,60)(dir=r;bs=c;pos=r;h=60%;ar=1#80,0,60,60)(dir=r;bs=c;pos=r;h=60%;ar=1#160,80,60,60))",
    ),
    (
      "balance_row_single_oversized_item__border_box_ltr", "1|M,M|(pos=a;w=100;fw=b#0,0,100,20(pos=r;w=150;h=20#0,0,100,20))",
    ),
    (
      "balance_row_single_oversized_item__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;fw=b#0,0,100,20(dir=r;pos=r;w=150;h=20#0,0,100,20))",
    ),
    (
      "balance_row_single_oversized_item__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;fw=b#0,0,100,20(bs=c;pos=r;w=150;h=20#0,0,100,20))",
    ),
    (
      "balance_row_single_oversized_item__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;fw=b#0,0,100,20(dir=r;bs=c;pos=r;w=150;h=20#0,0,100,20))",
    ),
    (
      "balance_row_start_bias__border_box_ltr", "1|M,M|(pos=a;w=100;cg=10;fw=b#0,0,100,175(pos=r;w=25;h=25#0,0,25,25)(pos=r;w=25;h=25#35,0,25,25)(pos=r;w=25;h=25#70,0,25,25)(pos=r;w=25;h=25#0,25,25,25)(pos=r;w=25;h=25#35,25,25,25)(pos=r;w=25;h=25#0,50,25,25)(pos=r;w=25;h=25#35,50,25,25)(pos=r;w=100;h=25#0,75,100,25)(pos=r;w=25;h=25#0,100,25,25)(pos=r;w=25;h=25#35,100,25,25)(pos=r;w=25;h=25#70,100,25,25)(pos=r;w=25;h=25#0,125,25,25)(pos=r;w=25;h=25#35,125,25,25)(pos=r;w=25;h=25#70,125,25,25)(pos=r;w=25;h=25#0,150,25,25)(pos=r;w=25;h=25#35,150,25,25))",
    ),
    (
      "balance_row_start_bias__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;cg=10;fw=b#0,0,100,175(dir=r;pos=r;w=25;h=25#75,0,25,25)(dir=r;pos=r;w=25;h=25#40,0,25,25)(dir=r;pos=r;w=25;h=25#5,0,25,25)(dir=r;pos=r;w=25;h=25#75,25,25,25)(dir=r;pos=r;w=25;h=25#40,25,25,25)(dir=r;pos=r;w=25;h=25#75,50,25,25)(dir=r;pos=r;w=25;h=25#40,50,25,25)(dir=r;pos=r;w=100;h=25#0,75,100,25)(dir=r;pos=r;w=25;h=25#75,100,25,25)(dir=r;pos=r;w=25;h=25#40,100,25,25)(dir=r;pos=r;w=25;h=25#5,100,25,25)(dir=r;pos=r;w=25;h=25#75,125,25,25)(dir=r;pos=r;w=25;h=25#40,125,25,25)(dir=r;pos=r;w=25;h=25#5,125,25,25)(dir=r;pos=r;w=25;h=25#75,150,25,25)(dir=r;pos=r;w=25;h=25#40,150,25,25))",
    ),
    (
      "balance_row_start_bias__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;cg=10;fw=b#0,0,100,175(bs=c;pos=r;w=25;h=25#0,0,25,25)(bs=c;pos=r;w=25;h=25#35,0,25,25)(bs=c;pos=r;w=25;h=25#70,0,25,25)(bs=c;pos=r;w=25;h=25#0,25,25,25)(bs=c;pos=r;w=25;h=25#35,25,25,25)(bs=c;pos=r;w=25;h=25#0,50,25,25)(bs=c;pos=r;w=25;h=25#35,50,25,25)(bs=c;pos=r;w=100;h=25#0,75,100,25)(bs=c;pos=r;w=25;h=25#0,100,25,25)(bs=c;pos=r;w=25;h=25#35,100,25,25)(bs=c;pos=r;w=25;h=25#70,100,25,25)(bs=c;pos=r;w=25;h=25#0,125,25,25)(bs=c;pos=r;w=25;h=25#35,125,25,25)(bs=c;pos=r;w=25;h=25#70,125,25,25)(bs=c;pos=r;w=25;h=25#0,150,25,25)(bs=c;pos=r;w=25;h=25#35,150,25,25))",
    ),
    (
      "balance_row_start_bias__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;cg=10;fw=b#0,0,100,175(dir=r;bs=c;pos=r;w=25;h=25#75,0,25,25)(dir=r;bs=c;pos=r;w=25;h=25#40,0,25,25)(dir=r;bs=c;pos=r;w=25;h=25#5,0,25,25)(dir=r;bs=c;pos=r;w=25;h=25#75,25,25,25)(dir=r;bs=c;pos=r;w=25;h=25#40,25,25,25)(dir=r;bs=c;pos=r;w=25;h=25#75,50,25,25)(dir=r;bs=c;pos=r;w=25;h=25#40,50,25,25)(dir=r;bs=c;pos=r;w=100;h=25#0,75,100,25)(dir=r;bs=c;pos=r;w=25;h=25#75,100,25,25)(dir=r;bs=c;pos=r;w=25;h=25#40,100,25,25)(dir=r;bs=c;pos=r;w=25;h=25#5,100,25,25)(dir=r;bs=c;pos=r;w=25;h=25#75,125,25,25)(dir=r;bs=c;pos=r;w=25;h=25#40,125,25,25)(dir=r;bs=c;pos=r;w=25;h=25#5,125,25,25)(dir=r;bs=c;pos=r;w=25;h=25#75,150,25,25)(dir=r;bs=c;pos=r;w=25;h=25#40,150,25,25))",
    ),
    (
      "balance_row_start_bias_line_count__border_box_ltr", "1|M,M|(pos=a;w=100;cg=10;fw=b;flc=5#0,0,100,125(pos=r;w=25;h=25#0,0,25,25)(pos=r;w=25;h=25#35,0,25,25)(pos=r;w=25;h=25#0,25,25,25)(pos=r;w=25;h=25#35,25,25,25)(pos=r;w=25;h=25#0,50,25,25)(pos=r;w=25;h=25#0,75,25,25)(pos=r;w=25;h=25#0,100,25,25))",
    ),
    (
      "balance_row_start_bias_line_count__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;cg=10;fw=b;flc=5#0,0,100,125(dir=r;pos=r;w=25;h=25#75,0,25,25)(dir=r;pos=r;w=25;h=25#40,0,25,25)(dir=r;pos=r;w=25;h=25#75,25,25,25)(dir=r;pos=r;w=25;h=25#40,25,25,25)(dir=r;pos=r;w=25;h=25#75,50,25,25)(dir=r;pos=r;w=25;h=25#75,75,25,25)(dir=r;pos=r;w=25;h=25#75,100,25,25))",
    ),
    (
      "balance_row_start_bias_line_count__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;cg=10;fw=b;flc=5#0,0,100,125(bs=c;pos=r;w=25;h=25#0,0,25,25)(bs=c;pos=r;w=25;h=25#35,0,25,25)(bs=c;pos=r;w=25;h=25#0,25,25,25)(bs=c;pos=r;w=25;h=25#35,25,25,25)(bs=c;pos=r;w=25;h=25#0,50,25,25)(bs=c;pos=r;w=25;h=25#0,75,25,25)(bs=c;pos=r;w=25;h=25#0,100,25,25))",
    ),
    (
      "balance_row_start_bias_line_count__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;cg=10;fw=b;flc=5#0,0,100,125(dir=r;bs=c;pos=r;w=25;h=25#75,0,25,25)(dir=r;bs=c;pos=r;w=25;h=25#40,0,25,25)(dir=r;bs=c;pos=r;w=25;h=25#75,25,25,25)(dir=r;bs=c;pos=r;w=25;h=25#40,25,25,25)(dir=r;bs=c;pos=r;w=25;h=25#75,50,25,25)(dir=r;bs=c;pos=r;w=25;h=25#75,75,25,25)(dir=r;bs=c;pos=r;w=25;h=25#75,100,25,25))",
    ),
    (
      "balance_row_ties__border_box_ltr", "1|M,M|(pos=a;w=100;fw=b#0,0,100,60(pos=r;w=40;h=30#0,0,40,30)(pos=r;w=40;h=30#40,0,40,30)(pos=r;w=40;h=30#0,30,40,30)(pos=r;w=40;h=30#40,30,40,30))",
    ),
    (
      "balance_row_ties__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;fw=b#0,0,100,60(dir=r;pos=r;w=40;h=30#60,0,40,30)(dir=r;pos=r;w=40;h=30#20,0,40,30)(dir=r;pos=r;w=40;h=30#60,30,40,30)(dir=r;pos=r;w=40;h=30#20,30,40,30))",
    ),
    (
      "balance_row_ties__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;fw=b#0,0,100,60(bs=c;pos=r;w=40;h=30#0,0,40,30)(bs=c;pos=r;w=40;h=30#40,0,40,30)(bs=c;pos=r;w=40;h=30#0,30,40,30)(bs=c;pos=r;w=40;h=30#40,30,40,30))",
    ),
    (
      "balance_row_ties__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;fw=b#0,0,100,60(dir=r;bs=c;pos=r;w=40;h=30#60,0,40,30)(dir=r;bs=c;pos=r;w=40;h=30#20,0,40,30)(dir=r;bs=c;pos=r;w=40;h=30#60,30,40,30)(dir=r;bs=c;pos=r;w=40;h=30#20,30,40,30))",
    ),
    (
      "balance_row_zero_after_oversized__border_box_ltr", "1|M,M|(pos=a;w=100;fw=b#0,0,100,100(pos=r;w=150;h=50#0,0,100,50)(pos=r;w=0;h=50;fg=1#0,50,100,50))",
    ),
    (
      "balance_row_zero_after_oversized__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;fw=b#0,0,100,100(dir=r;pos=r;w=150;h=50#0,0,100,50)(dir=r;pos=r;w=0;h=50;fg=1#0,50,100,50))",
    ),
    (
      "balance_row_zero_after_oversized__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;fw=b#0,0,100,100(bs=c;pos=r;w=150;h=50#0,0,100,50)(bs=c;pos=r;w=0;h=50;fg=1#0,50,100,50))",
    ),
    (
      "balance_row_zero_after_oversized__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;fw=b#0,0,100,100(dir=r;bs=c;pos=r;w=150;h=50#0,0,100,50)(dir=r;bs=c;pos=r;w=0;h=50;fg=1#0,50,100,50))",
    ),
    (
      "balance_row_zero_perfect_fit__border_box_ltr", "1|M,M|(pos=a;w=100;fw=b#0,0,100,25(pos=r;w=100;h=25#0,0,100,25)(pos=r;w=0;h=25#100,0,0,25))",
    ),
    (
      "balance_row_zero_perfect_fit__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;fw=b#0,0,100,25(dir=r;pos=r;w=100;h=25#0,0,100,25)(dir=r;pos=r;w=0;h=25#0,0,0,25))",
    ),
    (
      "balance_row_zero_perfect_fit__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;fw=b#0,0,100,25(bs=c;pos=r;w=100;h=25#0,0,100,25)(bs=c;pos=r;w=0;h=25#100,0,0,25))",
    ),
    (
      "balance_row_zero_perfect_fit__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;fw=b#0,0,100,25(dir=r;bs=c;pos=r;w=100;h=25#0,0,100,25)(dir=r;bs=c;pos=r;w=0;h=25#0,0,0,25))",
    ),
    (
      "balance_row_zero_sized_items__border_box_ltr", "1|M,M|(pos=a;w=100;fw=b#0,0,100,60(pos=r;w=40;h=30#0,0,40,30)(pos=r;w=0;h=10#40,0,0,10)(pos=r;w=40;h=30#40,0,40,30)(pos=r;w=0;h=10#80,0,0,10)(pos=r;w=40;h=30#0,30,40,30))",
    ),
    (
      "balance_row_zero_sized_items__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;fw=b#0,0,100,60(dir=r;pos=r;w=40;h=30#60,0,40,30)(dir=r;pos=r;w=0;h=10#60,0,0,10)(dir=r;pos=r;w=40;h=30#20,0,40,30)(dir=r;pos=r;w=0;h=10#20,0,0,10)(dir=r;pos=r;w=40;h=30#60,30,40,30))",
    ),
    (
      "balance_row_zero_sized_items__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;fw=b#0,0,100,60(bs=c;pos=r;w=40;h=30#0,0,40,30)(bs=c;pos=r;w=0;h=10#40,0,0,10)(bs=c;pos=r;w=40;h=30#40,0,40,30)(bs=c;pos=r;w=0;h=10#80,0,0,10)(bs=c;pos=r;w=40;h=30#0,30,40,30))",
    ),
    (
      "balance_row_zero_sized_items__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;fw=b#0,0,100,60(dir=r;bs=c;pos=r;w=40;h=30#60,0,40,30)(dir=r;bs=c;pos=r;w=0;h=10#60,0,0,10)(dir=r;bs=c;pos=r;w=40;h=30#20,0,40,30)(dir=r;bs=c;pos=r;w=0;h=10#20,0,0,10)(dir=r;bs=c;pos=r;w=40;h=30#60,30,40,30))",
    ),
    (
      "balance_wrap_reverse_row__border_box_ltr", "1|M,M|(pos=a;w=100;fw=br#0,0,100,60(pos=r;w=31;h=30#0,30,31,30)(pos=r;w=32;h=30#31,30,32,30)(pos=r;w=33;h=30#0,0,33,30)(pos=r;w=34;h=30#33,0,34,30))",
    ),
    (
      "balance_wrap_reverse_row__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;fw=br#0,0,100,60(dir=r;pos=r;w=31;h=30#69,30,31,30)(dir=r;pos=r;w=32;h=30#37,30,32,30)(dir=r;pos=r;w=33;h=30#67,0,33,30)(dir=r;pos=r;w=34;h=30#33,0,34,30))",
    ),
    (
      "balance_wrap_reverse_row__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;fw=br#0,0,100,60(bs=c;pos=r;w=31;h=30#0,30,31,30)(bs=c;pos=r;w=32;h=30#31,30,32,30)(bs=c;pos=r;w=33;h=30#0,0,33,30)(bs=c;pos=r;w=34;h=30#33,0,34,30))",
    ),
    (
      "balance_wrap_reverse_row__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;fw=br#0,0,100,60(dir=r;bs=c;pos=r;w=31;h=30#69,30,31,30)(dir=r;bs=c;pos=r;w=32;h=30#37,30,32,30)(dir=r;bs=c;pos=r;w=33;h=30#67,0,33,30)(dir=r;bs=c;pos=r;w=34;h=30#33,0,34,30))",
    ),
    (
      "balance_wrap_row__border_box_ltr", "1|M,M|(pos=a;w=100;fw=b#0,0,100,60(pos=r;w=31;h=30#0,0,31,30)(pos=r;w=32;h=30#31,0,32,30)(pos=r;w=33;h=30#0,30,33,30)(pos=r;w=34;h=30#33,30,34,30))",
    ),
    (
      "balance_wrap_row__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;fw=b#0,0,100,60(dir=r;pos=r;w=31;h=30#69,0,31,30)(dir=r;pos=r;w=32;h=30#37,0,32,30)(dir=r;pos=r;w=33;h=30#67,30,33,30)(dir=r;pos=r;w=34;h=30#33,30,34,30))",
    ),
    (
      "balance_wrap_row__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;fw=b#0,0,100,60(bs=c;pos=r;w=31;h=30#0,0,31,30)(bs=c;pos=r;w=32;h=30#31,0,32,30)(bs=c;pos=r;w=33;h=30#0,30,33,30)(bs=c;pos=r;w=34;h=30#33,30,34,30))",
    ),
    (
      "balance_wrap_row__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;fw=b#0,0,100,60(dir=r;bs=c;pos=r;w=31;h=30#69,0,31,30)(dir=r;bs=c;pos=r;w=32;h=30#37,0,32,30)(dir=r;bs=c;pos=r;w=33;h=30#67,30,33,30)(dir=r;bs=c;pos=r;w=34;h=30#33,30,34,30))",
    ),
    (
      "balance_wrap_row_line_count_no_effect__border_box_ltr", "1|M,M|(pos=a;w=100;fw=w;flc=3#0,0,100,60(pos=r;w=31;h=30#0,0,31,30)(pos=r;w=32;h=30#31,0,32,30)(pos=r;w=33;h=30#63,0,33,30)(pos=r;w=34;h=30#0,30,34,30))",
    ),
    (
      "balance_wrap_row_line_count_no_effect__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;fw=w;flc=3#0,0,100,60(dir=r;pos=r;w=31;h=30#69,0,31,30)(dir=r;pos=r;w=32;h=30#37,0,32,30)(dir=r;pos=r;w=33;h=30#4,0,33,30)(dir=r;pos=r;w=34;h=30#66,30,34,30))",
    ),
    (
      "balance_wrap_row_line_count_no_effect__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;fw=w;flc=3#0,0,100,60(bs=c;pos=r;w=31;h=30#0,0,31,30)(bs=c;pos=r;w=32;h=30#31,0,32,30)(bs=c;pos=r;w=33;h=30#63,0,33,30)(bs=c;pos=r;w=34;h=30#0,30,34,30))",
    ),
    (
      "balance_wrap_row_line_count_no_effect__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;fw=w;flc=3#0,0,100,60(dir=r;bs=c;pos=r;w=31;h=30#69,0,31,30)(dir=r;bs=c;pos=r;w=32;h=30#37,0,32,30)(dir=r;bs=c;pos=r;w=33;h=30#4,0,33,30)(dir=r;bs=c;pos=r;w=34;h=30#66,30,34,30))",
    ),
    (
      "bevy_issue_10343_block__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;jc=sa;fd=c#0,0,100,100(pos=r#0,0,100,210(d=b;pos=r;w=200;h=200;mt=5;mr=5;mb=5;ml=5#5,5,90,200(pos=r#0,0,90,0))))",
    ),
    (
      "bevy_issue_10343_block__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;jc=sa;fd=c#0,0,100,100(dir=r;pos=r#0,0,100,210(d=b;dir=r;pos=r;w=200;h=200;mt=5;mr=5;mb=5;ml=5#5,5,90,200(dir=r;pos=r#0,0,90,0))))",
    ),
    (
      "bevy_issue_10343_block__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;jc=sa;fd=c#0,0,100,100(bs=c;pos=r#0,0,100,210(d=b;bs=c;pos=r;w=200;h=200;mt=5;mr=5;mb=5;ml=5#5,5,90,200(bs=c;pos=r#0,0,90,0))))",
    ),
    (
      "bevy_issue_10343_block__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;jc=sa;fd=c#0,0,100,100(dir=r;bs=c;pos=r#0,0,100,210(d=b;dir=r;bs=c;pos=r;w=200;h=200;mt=5;mr=5;mb=5;ml=5#5,5,90,200(dir=r;bs=c;pos=r#0,0,90,0))))",
    ),
    (
      "bevy_issue_10343_flex__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;jc=sa;fd=c#0,0,100,100(pos=r#0,0,100,210(pos=r;w=200;h=200;mt=5;mr=5;mb=5;ml=5#5,5,90,200(pos=r#0,0,0,200))))",
    ),
    (
      "bevy_issue_10343_flex__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;jc=sa;fd=c#0,0,100,100(dir=r;pos=r#0,0,100,210(dir=r;pos=r;w=200;h=200;mt=5;mr=5;mb=5;ml=5#5,5,90,200(dir=r;pos=r#90,0,0,200))))",
    ),
    (
      "bevy_issue_10343_flex__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;jc=sa;fd=c#0,0,100,100(bs=c;pos=r#0,0,100,210(bs=c;pos=r;w=200;h=200;mt=5;mr=5;mb=5;ml=5#5,5,90,200(bs=c;pos=r#0,0,0,200))))",
    ),
    (
      "bevy_issue_10343_flex__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;jc=sa;fd=c#0,0,100,100(dir=r;bs=c;pos=r#0,0,100,210(dir=r;bs=c;pos=r;w=200;h=200;mt=5;mr=5;mb=5;ml=5#5,5,90,200(dir=r;bs=c;pos=r#90,0,0,200))))",
    ),
    (
      "bevy_issue_16304__border_box_ltr", "1|M,M|(pos=a#0,0,50,40(pos=r;w=50;fd=c#0,0,50,40(pos=r;mw=50;cg=10;rg=10;fw=w#0,0,50,40(pos=r;w=20;h=40#0,0,20,40)(pos=r;w=20;h=40#30,0,20,40))))",
    ),
    (
      "bevy_issue_16304__border_box_rtl", "1|M,M|(dir=r;pos=a#0,0,50,40(dir=r;pos=r;w=50;fd=c#0,0,50,40(dir=r;pos=r;mw=50;cg=10;rg=10;fw=w#0,0,50,40(dir=r;pos=r;w=20;h=40#30,0,20,40)(dir=r;pos=r;w=20;h=40#0,0,20,40))))",
    ),
    (
      "bevy_issue_16304__content_box_ltr", "1|M,M|(bs=c;pos=a#0,0,50,40(bs=c;pos=r;w=50;fd=c#0,0,50,40(bs=c;pos=r;mw=50;cg=10;rg=10;fw=w#0,0,50,40(bs=c;pos=r;w=20;h=40#0,0,20,40)(bs=c;pos=r;w=20;h=40#30,0,20,40))))",
    ),
    (
      "bevy_issue_16304__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a#0,0,50,40(dir=r;bs=c;pos=r;w=50;fd=c#0,0,50,40(dir=r;bs=c;pos=r;mw=50;cg=10;rg=10;fw=w#0,0,50,40(dir=r;bs=c;pos=r;w=20;h=40#30,0,20,40)(dir=r;bs=c;pos=r;w=20;h=40#0,0,20,40))))",
    ),
    (
      "bevy_issue_7976_3_level__border_box_ltr", "1|M,M|(pos=a;w=200;h=200;ac=s#0,0,200,200(pos=r;mw=40;mh=40;mt=5;mr=5;mb=5;ml=5;pt=5;pr=5;pb=5;pl=5#5,5,40,190(pos=r;w=100%;h=100%;pt=5;pr=5;pb=5;pl=5#5,5,30,180)))",
    ),
    (
      "bevy_issue_7976_3_level__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=200;ac=s#0,0,200,200(dir=r;pos=r;mw=40;mh=40;mt=5;mr=5;mb=5;ml=5;pt=5;pr=5;pb=5;pl=5#155,5,40,190(dir=r;pos=r;w=100%;h=100%;pt=5;pr=5;pb=5;pl=5#5,5,30,180)))",
    ),
    (
      "bevy_issue_7976_3_level__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=200;ac=s#0,0,200,200(bs=c;pos=r;mw=40;mh=40;mt=5;mr=5;mb=5;ml=5;pt=5;pr=5;pb=5;pl=5#5,5,50,190(bs=c;pos=r;w=100%;h=100%;pt=5;pr=5;pb=5;pl=5#5,5,40,190)))",
    ),
    (
      "bevy_issue_7976_3_level__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=200;ac=s#0,0,200,200(dir=r;bs=c;pos=r;mw=40;mh=40;mt=5;mr=5;mb=5;ml=5;pt=5;pr=5;pb=5;pl=5#145,5,50,190(dir=r;bs=c;pos=r;w=100%;h=100%;pt=5;pr=5;pb=5;pl=5#5,5,40,190)))",
    ),
    (
      "bevy_issue_7976_4_level__border_box_ltr", "1|M,M|(pos=a;w=200;h=200;ac=s#0,0,200,200(pos=r;mw=40;mh=40;mt=5;mr=5;mb=5;ml=5;pt=5;pr=5;pb=5;pl=5#5,5,40,190(pos=r;w=100%;h=100%;pt=5;pr=5;pb=5;pl=5#5,5,30,180(pos=r#5,5,0,170))))",
    ),
    (
      "bevy_issue_7976_4_level__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=200;ac=s#0,0,200,200(dir=r;pos=r;mw=40;mh=40;mt=5;mr=5;mb=5;ml=5;pt=5;pr=5;pb=5;pl=5#155,5,40,190(dir=r;pos=r;w=100%;h=100%;pt=5;pr=5;pb=5;pl=5#5,5,30,180(dir=r;pos=r#25,5,0,170))))",
    ),
    (
      "bevy_issue_7976_4_level__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=200;ac=s#0,0,200,200(bs=c;pos=r;mw=40;mh=40;mt=5;mr=5;mb=5;ml=5;pt=5;pr=5;pb=5;pl=5#5,5,50,190(bs=c;pos=r;w=100%;h=100%;pt=5;pr=5;pb=5;pl=5#5,5,40,190(bs=c;pos=r#5,5,0,180))))",
    ),
    (
      "bevy_issue_7976_4_level__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=200;ac=s#0,0,200,200(dir=r;bs=c;pos=r;mw=40;mh=40;mt=5;mr=5;mb=5;ml=5;pt=5;pr=5;pb=5;pl=5#145,5,50,190(dir=r;bs=c;pos=r;w=100%;h=100%;pt=5;pr=5;pb=5;pl=5#5,5,40,190(dir=r;bs=c;pos=r#35,5,0,180))))",
    ),
    (
      "bevy_issue_7976_reduced__border_box_ltr", "1|M,M|(pos=a;h=200;ac=s#0,0,40,200(pos=r;w=40#0,0,40,200))",
    ),
    (
      "bevy_issue_7976_reduced__border_box_rtl", "1|M,M|(dir=r;pos=a;h=200;ac=s#0,0,40,200(dir=r;pos=r;w=40#0,0,40,200))",
    ),
    (
      "bevy_issue_7976_reduced__content_box_ltr", "1|M,M|(bs=c;pos=a;h=200;ac=s#0,0,40,200(bs=c;pos=r;w=40#0,0,40,200))",
    ),
    (
      "bevy_issue_7976_reduced__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;h=200;ac=s#0,0,40,200(dir=r;bs=c;pos=r;w=40#0,0,40,200))",
    ),
    (
      "bevy_issue_8017__border_box_ltr", "1|M,M|(pos=a;w=400;h=400;pt=8;pr=8;pb=8;pl=8;cg=8;rg=8;fd=c#0,0,400,400(pos=r;w=100%;h=50%;cg=8;rg=8#8,8,384,188(pos=r;w=100%;h=100%#0,0,188,188)(pos=r;w=100%;h=100%#196,0,188,188))(pos=r;w=100%;h=50%;cg=8;rg=8#8,204,384,188(pos=r;w=100%;h=100%#0,0,188,188)(pos=r;w=100%;h=100%#196,0,188,188)))",
    ),
    (
      "bevy_issue_8017__border_box_rtl", "1|M,M|(dir=r;pos=a;w=400;h=400;pt=8;pr=8;pb=8;pl=8;cg=8;rg=8;fd=c#0,0,400,400(dir=r;pos=r;w=100%;h=50%;cg=8;rg=8#8,8,384,188(dir=r;pos=r;w=100%;h=100%#196,0,188,188)(dir=r;pos=r;w=100%;h=100%#0,0,188,188))(dir=r;pos=r;w=100%;h=50%;cg=8;rg=8#8,204,384,188(dir=r;pos=r;w=100%;h=100%#196,0,188,188)(dir=r;pos=r;w=100%;h=100%#0,0,188,188)))",
    ),
    (
      "bevy_issue_8017__content_box_ltr", "1|M,M|(bs=c;pos=a;w=400;h=400;pt=8;pr=8;pb=8;pl=8;cg=8;rg=8;fd=c#0,0,416,416(bs=c;pos=r;w=100%;h=50%;cg=8;rg=8#8,8,400,196(bs=c;pos=r;w=100%;h=100%#0,0,196,196)(bs=c;pos=r;w=100%;h=100%#204,0,196,196))(bs=c;pos=r;w=100%;h=50%;cg=8;rg=8#8,212,400,196(bs=c;pos=r;w=100%;h=100%#0,0,196,196)(bs=c;pos=r;w=100%;h=100%#204,0,196,196)))",
    ),
    (
      "bevy_issue_8017__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=400;h=400;pt=8;pr=8;pb=8;pl=8;cg=8;rg=8;fd=c#0,0,416,416(dir=r;bs=c;pos=r;w=100%;h=50%;cg=8;rg=8#8,8,400,196(dir=r;bs=c;pos=r;w=100%;h=100%#204,0,196,196)(dir=r;bs=c;pos=r;w=100%;h=100%#0,0,196,196))(dir=r;bs=c;pos=r;w=100%;h=50%;cg=8;rg=8#8,212,400,196(dir=r;bs=c;pos=r;w=100%;h=100%#204,0,196,196)(dir=r;bs=c;pos=r;w=100%;h=100%#0,0,196,196)))",
    ),
    (
      "bevy_issue_8017_reduced__border_box_ltr", "1|M,M|(pos=a;w=200;h=400;cg=8;rg=8;fd=c#0,0,200,400(pos=r;h=50%#0,0,200,196(pos=r#0,0,0,196))(pos=r;h=50%#0,204,200,196(pos=r#0,0,0,196)))",
    ),
    (
      "bevy_issue_8017_reduced__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=400;cg=8;rg=8;fd=c#0,0,200,400(dir=r;pos=r;h=50%#0,0,200,196(dir=r;pos=r#200,0,0,196))(dir=r;pos=r;h=50%#0,204,200,196(dir=r;pos=r#200,0,0,196)))",
    ),
    (
      "bevy_issue_8017_reduced__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=400;cg=8;rg=8;fd=c#0,0,200,400(bs=c;pos=r;h=50%#0,0,200,196(bs=c;pos=r#0,0,0,196))(bs=c;pos=r;h=50%#0,204,200,196(bs=c;pos=r#0,0,0,196)))",
    ),
    (
      "bevy_issue_8017_reduced__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=400;cg=8;rg=8;fd=c#0,0,200,400(dir=r;bs=c;pos=r;h=50%#0,0,200,196(dir=r;bs=c;pos=r#200,0,0,196))(dir=r;bs=c;pos=r;h=50%#0,204,200,196(dir=r;bs=c;pos=r#200,0,0,196)))",
    ),
  ])
}

///|
test "gentest/flex/part_5" {
  run_gentest_suite([
    (
      "bevy_issue_8082__border_box_ltr", "1|M,M|(pos=a;w=200;h=400;ai=st;ac=c;jc=fs;fd=c#0,0,200,400(pos=r;ai=fs;ac=c;jc=c;fw=w#0,0,200,140(pos=r;w=50;h=50;mt=10;mr=10;mb=10;ml=10#40,10,50,50)(pos=r;w=50;h=50;mt=10;mr=10;mb=10;ml=10#110,10,50,50)(pos=r;w=50;h=50;mt=10;mr=10;mb=10;ml=10#40,80,50,50)(pos=r;w=50;h=50;mt=10;mr=10;mb=10;ml=10#110,80,50,50)))",
    ),
    (
      "bevy_issue_8082__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=400;ai=st;ac=c;jc=fs;fd=c#0,0,200,400(dir=r;pos=r;ai=fs;ac=c;jc=c;fw=w#0,0,200,140(dir=r;pos=r;w=50;h=50;mt=10;mr=10;mb=10;ml=10#110,10,50,50)(dir=r;pos=r;w=50;h=50;mt=10;mr=10;mb=10;ml=10#40,10,50,50)(dir=r;pos=r;w=50;h=50;mt=10;mr=10;mb=10;ml=10#110,80,50,50)(dir=r;pos=r;w=50;h=50;mt=10;mr=10;mb=10;ml=10#40,80,50,50)))",
    ),
    (
      "bevy_issue_8082__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=400;ai=st;ac=c;jc=fs;fd=c#0,0,200,400(bs=c;pos=r;ai=fs;ac=c;jc=c;fw=w#0,0,200,140(bs=c;pos=r;w=50;h=50;mt=10;mr=10;mb=10;ml=10#40,10,50,50)(bs=c;pos=r;w=50;h=50;mt=10;mr=10;mb=10;ml=10#110,10,50,50)(bs=c;pos=r;w=50;h=50;mt=10;mr=10;mb=10;ml=10#40,80,50,50)(bs=c;pos=r;w=50;h=50;mt=10;mr=10;mb=10;ml=10#110,80,50,50)))",
    ),
    (
      "bevy_issue_8082__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=400;ai=st;ac=c;jc=fs;fd=c#0,0,200,400(dir=r;bs=c;pos=r;ai=fs;ac=c;jc=c;fw=w#0,0,200,140(dir=r;bs=c;pos=r;w=50;h=50;mt=10;mr=10;mb=10;ml=10#110,10,50,50)(dir=r;bs=c;pos=r;w=50;h=50;mt=10;mr=10;mb=10;ml=10#40,10,50,50)(dir=r;bs=c;pos=r;w=50;h=50;mt=10;mr=10;mb=10;ml=10#110,80,50,50)(dir=r;bs=c;pos=r;w=50;h=50;mt=10;mr=10;mb=10;ml=10#40,80,50,50)))",
    ),
    (
      "bevy_issue_8082_percent__border_box_ltr", "1|M,M|(pos=a;w=200;h=400;ai=st;ac=c;jc=fs;fd=c#0,0,200,400(pos=r;w=50%;ai=fs;ac=c;jc=c;fw=w#0,0,100,100(pos=r;w=50;h=50#0,0,50,50)(pos=r;w=50;h=50#50,0,50,50)(pos=r;w=50;h=50#0,50,50,50)(pos=r;w=50;h=50#50,50,50,50)))",
    ),
    (
      "bevy_issue_8082_percent__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=400;ai=st;ac=c;jc=fs;fd=c#0,0,200,400(dir=r;pos=r;w=50%;ai=fs;ac=c;jc=c;fw=w#100,0,100,100(dir=r;pos=r;w=50;h=50#50,0,50,50)(dir=r;pos=r;w=50;h=50#0,0,50,50)(dir=r;pos=r;w=50;h=50#50,50,50,50)(dir=r;pos=r;w=50;h=50#0,50,50,50)))",
    ),
    (
      "bevy_issue_8082_percent__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=400;ai=st;ac=c;jc=fs;fd=c#0,0,200,400(bs=c;pos=r;w=50%;ai=fs;ac=c;jc=c;fw=w#0,0,100,100(bs=c;pos=r;w=50;h=50#0,0,50,50)(bs=c;pos=r;w=50;h=50#50,0,50,50)(bs=c;pos=r;w=50;h=50#0,50,50,50)(bs=c;pos=r;w=50;h=50#50,50,50,50)))",
    ),
    (
      "bevy_issue_8082_percent__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=400;ai=st;ac=c;jc=fs;fd=c#0,0,200,400(dir=r;bs=c;pos=r;w=50%;ai=fs;ac=c;jc=c;fw=w#100,0,100,100(dir=r;bs=c;pos=r;w=50;h=50#50,0,50,50)(dir=r;bs=c;pos=r;w=50;h=50#0,0,50,50)(dir=r;bs=c;pos=r;w=50;h=50#50,50,50,50)(dir=r;bs=c;pos=r;w=50;h=50#0,50,50,50)))",
    ),
    (
      "bevy_issue_9530__border_box_ltr", "1|M,M|(pos=a;w=300;h=300;mt=a;mr=a;mb=a;ml=a;ai=c;ac=c;fd=c#0,0,300,300(pos=r;w=100%;h=20;fd=c#0,0,300,0)(pos=r;w=100%;mt=20;mr=20;mb=20;ml=20;pt=20;pr=20;pb=20;pl=20;fd=c;fg=1#0,20,300,420(pos=r;w=100%;h=50#20,20,260,50)(pos=r;mt=20;mr=20;mb=20;ml=20;ai=c;ac=c;jc=c;fg=1;tx=4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4#40,90,220,240)(pos=r;w=100%;h=50#20,350,260,50)))",
    ),
    (
      "bevy_issue_9530__border_box_rtl", "1|M,M|(dir=r;pos=a;w=300;h=300;mt=a;mr=a;mb=a;ml=a;ai=c;ac=c;fd=c#0,0,300,300(dir=r;pos=r;w=100%;h=20;fd=c#0,0,300,0)(dir=r;pos=r;w=100%;mt=20;mr=20;mb=20;ml=20;pt=20;pr=20;pb=20;pl=20;fd=c;fg=1#0,20,300,420(dir=r;pos=r;w=100%;h=50#20,20,260,50)(dir=r;pos=r;mt=20;mr=20;mb=20;ml=20;ai=c;ac=c;jc=c;fg=1;tx=4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4#40,90,220,240)(dir=r;pos=r;w=100%;h=50#20,350,260,50)))",
    ),
    (
      "bevy_issue_9530__content_box_ltr", "1|M,M|(bs=c;pos=a;w=300;h=300;mt=a;mr=a;mb=a;ml=a;ai=c;ac=c;fd=c#0,0,300,300(bs=c;pos=r;w=100%;h=20;fd=c#0,0,300,0)(bs=c;pos=r;w=100%;mt=20;mr=20;mb=20;ml=20;pt=20;pr=20;pb=20;pl=20;fd=c;fg=1#-20,20,340,380(bs=c;pos=r;w=100%;h=50#20,20,300,50)(bs=c;pos=r;mt=20;mr=20;mb=20;ml=20;ai=c;ac=c;jc=c;fg=1;tx=4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4#40,90,260,200)(bs=c;pos=r;w=100%;h=50#20,310,300,50)))",
    ),
    (
      "bevy_issue_9530__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=300;h=300;mt=a;mr=a;mb=a;ml=a;ai=c;ac=c;fd=c#0,0,300,300(dir=r;bs=c;pos=r;w=100%;h=20;fd=c#0,0,300,0)(dir=r;bs=c;pos=r;w=100%;mt=20;mr=20;mb=20;ml=20;pt=20;pr=20;pb=20;pl=20;fd=c;fg=1#-20,20,340,380(dir=r;bs=c;pos=r;w=100%;h=50#20,20,300,50)(dir=r;bs=c;pos=r;mt=20;mr=20;mb=20;ml=20;ai=c;ac=c;jc=c;fg=1;tx=4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4.4#40,90,260,200)(dir=r;bs=c;pos=r;w=100%;h=50#20,310,300,50)))",
    ),
    (
      "bevy_issue_9530_reduced2__border_box_ltr", "1|M,M|(pos=a;fd=c#0,0,120,20(pos=r;w=80;mt=0;mr=20;mb=0;ml=20;fd=c;fg=1#20,0,80,20(pos=r;fg=1;tx=2.2.2.2.2.2.2.2#0,0,80,20)))",
    ),
    (
      "bevy_issue_9530_reduced2__border_box_rtl", "1|M,M|(dir=r;pos=a;fd=c#0,0,120,20(dir=r;pos=r;w=80;mt=0;mr=20;mb=0;ml=20;fd=c;fg=1#20,0,80,20(dir=r;pos=r;fg=1;tx=2.2.2.2.2.2.2.2#0,0,80,20)))",
    ),
    (
      "bevy_issue_9530_reduced2__content_box_ltr", "1|M,M|(bs=c;pos=a;fd=c#0,0,120,20(bs=c;pos=r;w=80;mt=0;mr=20;mb=0;ml=20;fd=c;fg=1#20,0,80,20(bs=c;pos=r;fg=1;tx=2.2.2.2.2.2.2.2#0,0,80,20)))",
    ),
    (
      "bevy_issue_9530_reduced2__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;fd=c#0,0,120,20(dir=r;bs=c;pos=r;w=80;mt=0;mr=20;mb=0;ml=20;fd=c;fg=1#20,0,80,20(dir=r;bs=c;pos=r;fg=1;tx=2.2.2.2.2.2.2.2#0,0,80,20)))",
    ),
    (
      "bevy_issue_9530_reduced3__border_box_ltr", "1|M,M|(pos=a;w=80;fd=c#0,0,80,40(pos=r;mt=0;mr=20;mb=0;ml=20;fg=1;tx=2.2.2.2.2.2.2.2#20,0,40,40))",
    ),
    (
      "bevy_issue_9530_reduced3__border_box_rtl", "1|M,M|(dir=r;pos=a;w=80;fd=c#0,0,80,40(dir=r;pos=r;mt=0;mr=20;mb=0;ml=20;fg=1;tx=2.2.2.2.2.2.2.2#20,0,40,40))",
    ),
    (
      "bevy_issue_9530_reduced3__content_box_ltr", "1|M,M|(bs=c;pos=a;w=80;fd=c#0,0,80,40(bs=c;pos=r;mt=0;mr=20;mb=0;ml=20;fg=1;tx=2.2.2.2.2.2.2.2#20,0,40,40))",
    ),
    (
      "bevy_issue_9530_reduced3__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=80;fd=c#0,0,80,40(dir=r;bs=c;pos=r;mt=0;mr=20;mb=0;ml=20;fg=1;tx=2.2.2.2.2.2.2.2#20,0,40,40))",
    ),
    (
      "bevy_issue_9530_reduced4__border_box_ltr", "1|M,M|(pos=a;w=80;fd=c#0,0,80,80(pos=r;mt=20;mr=20;mb=20;ml=20;tx=2.2.2.2.2.2.2.2#20,20,40,40))",
    ),
    (
      "bevy_issue_9530_reduced4__border_box_rtl", "1|M,M|(dir=r;pos=a;w=80;fd=c#0,0,80,80(dir=r;pos=r;mt=20;mr=20;mb=20;ml=20;tx=2.2.2.2.2.2.2.2#20,20,40,40))",
    ),
    (
      "bevy_issue_9530_reduced4__content_box_ltr", "1|M,M|(bs=c;pos=a;w=80;fd=c#0,0,80,80(bs=c;pos=r;mt=20;mr=20;mb=20;ml=20;tx=2.2.2.2.2.2.2.2#20,20,40,40))",
    ),
    (
      "bevy_issue_9530_reduced4__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=80;fd=c#0,0,80,80(dir=r;bs=c;pos=r;mt=20;mr=20;mb=20;ml=20;tx=2.2.2.2.2.2.2.2#20,20,40,40))",
    ),
    (
      "bevy_issue_9530_reduced__border_box_ltr", "1|M,M|(pos=a;w=40;fd=c#0,0,40,20(pos=r;fd=c;fg=1#0,0,40,20(pos=r;fg=1;tx=2.2.2.2#0,0,40,20)))",
    ),
    (
      "bevy_issue_9530_reduced__border_box_rtl", "1|M,M|(dir=r;pos=a;w=40;fd=c#0,0,40,20(dir=r;pos=r;fd=c;fg=1#0,0,40,20(dir=r;pos=r;fg=1;tx=2.2.2.2#0,0,40,20)))",
    ),
    (
      "bevy_issue_9530_reduced__content_box_ltr", "1|M,M|(bs=c;pos=a;w=40;fd=c#0,0,40,20(bs=c;pos=r;fd=c;fg=1#0,0,40,20(bs=c;pos=r;fg=1;tx=2.2.2.2#0,0,40,20)))",
    ),
    (
      "bevy_issue_9530_reduced__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=40;fd=c#0,0,40,20(dir=r;bs=c;pos=r;fd=c;fg=1#0,0,40,20(dir=r;bs=c;pos=r;fg=1;tx=2.2.2.2#0,0,40,20)))",
    ),
    (
      "blitz_issue_88__border_box_ltr", "1|M,M|(d=b;pos=a;w=600#0,0,600,10(pos=r;jc=s;fd=c#0,0,600,10(pos=r;fg=1#0,0,600,10(d=b;pos=r;fb=0;fg=1;tx=4.4.4.4.4#0,0,600,10))))",
    ),
    (
      "blitz_issue_88__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a;w=600#0,0,600,10(dir=r;pos=r;jc=s;fd=c#0,0,600,10(dir=r;pos=r;fg=1#0,0,600,10(d=b;dir=r;pos=r;fb=0;fg=1;tx=4.4.4.4.4#0,0,600,10))))",
    ),
    (
      "blitz_issue_88__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a;w=600#0,0,600,10(bs=c;pos=r;jc=s;fd=c#0,0,600,10(bs=c;pos=r;fg=1#0,0,600,10(d=b;bs=c;pos=r;fb=0;fg=1;tx=4.4.4.4.4#0,0,600,10))))",
    ),
    (
      "blitz_issue_88__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a;w=600#0,0,600,10(dir=r;bs=c;pos=r;jc=s;fd=c#0,0,600,10(dir=r;bs=c;pos=r;fg=1#0,0,600,10(d=b;dir=r;bs=c;pos=r;fb=0;fg=1;tx=4.4.4.4.4#0,0,600,10))))",
    ),
    (
      "border_center_child__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;bt=10;bb=20;ai=c;jc=c#0,0,100,100(pos=r;w=10;h=10#45,40,10,10))",
    ),
    (
      "border_center_child__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;bt=10;bb=20;ai=c;jc=c#0,0,100,100(dir=r;pos=r;w=10;h=10#45,40,10,10))",
    ),
    (
      "border_center_child__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;bt=10;bb=20;ai=c;jc=c#0,0,100,130(bs=c;pos=r;w=10;h=10#45,55,10,10))",
    ),
    (
      "border_center_child__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;bt=10;bb=20;ai=c;jc=c#0,0,100,130(dir=r;bs=c;pos=r;w=10;h=10#45,55,10,10))",
    ),
    (
      "border_container_match_child__border_box_ltr", "1|M,M|(pos=a;bt=10;br=10;bb=10;bl=10;fd=c#0,0,30,30(pos=r;w=10;h=10#10,10,10,10))",
    ),
    (
      "border_container_match_child__border_box_rtl", "1|M,M|(dir=r;pos=a;bt=10;br=10;bb=10;bl=10;fd=c#0,0,30,30(dir=r;pos=r;w=10;h=10#10,10,10,10))",
    ),
    (
      "border_container_match_child__content_box_ltr", "1|M,M|(bs=c;pos=a;bt=10;br=10;bb=10;bl=10;fd=c#0,0,30,30(bs=c;pos=r;w=10;h=10#10,10,10,10))",
    ),
    (
      "border_container_match_child__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;bt=10;br=10;bb=10;bl=10;fd=c#0,0,30,30(dir=r;bs=c;pos=r;w=10;h=10#10,10,10,10))",
    ),
    (
      "border_flex_child__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;bt=10;br=10;bb=10;bl=10#0,0,100,100(pos=r;w=10;fg=1#10,10,80,80))",
    ),
    (
      "border_flex_child__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;bt=10;br=10;bb=10;bl=10#0,0,100,100(dir=r;pos=r;w=10;fg=1#10,10,80,80))",
    ),
    (
      "border_flex_child__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;bt=10;br=10;bb=10;bl=10#0,0,120,120(bs=c;pos=r;w=10;fg=1#10,10,100,100))",
    ),
    (
      "border_flex_child__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;bt=10;br=10;bb=10;bl=10#0,0,120,120(dir=r;bs=c;pos=r;w=10;fg=1#10,10,100,100))",
    ),
    (
      "border_no_child__border_box_ltr", "1|M,M|(pos=a;bt=10;br=10;bb=10;bl=10#0,0,20,20)",
    ),
    (
      "border_no_child__border_box_rtl", "1|M,M|(dir=r;pos=a;bt=10;br=10;bb=10;bl=10#0,0,20,20)",
    ),
    (
      "border_no_child__content_box_ltr", "1|M,M|(bs=c;pos=a;bt=10;br=10;bb=10;bl=10#0,0,20,20)",
    ),
    (
      "border_no_child__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;bt=10;br=10;bb=10;bl=10#0,0,20,20)",
    ),
    (
      "border_no_size__border_box_ltr", "1|M,M|(pos=a;bt=10;br=10;bb=10;bl=10;fd=c#0,0,20,20)",
    ),
    (
      "border_no_size__border_box_rtl", "1|M,M|(dir=r;pos=a;bt=10;br=10;bb=10;bl=10;fd=c#0,0,20,20)",
    ),
    (
      "border_no_size__content_box_ltr", "1|M,M|(bs=c;pos=a;bt=10;br=10;bb=10;bl=10;fd=c#0,0,20,20)",
    ),
    (
      "border_no_size__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;bt=10;br=10;bb=10;bl=10;fd=c#0,0,20,20)",
    ),
    (
      "border_stretch_child__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;bt=10;br=10;bb=10;bl=10#0,0,100,100(pos=r;w=10#10,10,10,80))",
    ),
    (
      "border_stretch_child__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;bt=10;br=10;bb=10;bl=10#0,0,100,100(dir=r;pos=r;w=10#80,10,10,80))",
    ),
    (
      "border_stretch_child__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;bt=10;br=10;bb=10;bl=10#0,0,120,120(bs=c;pos=r;w=10#10,10,10,100))",
    ),
    (
      "border_stretch_child__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;bt=10;br=10;bb=10;bl=10#0,0,120,120(dir=r;bs=c;pos=r;w=10#100,10,10,100))",
    ),
    (
      "child_min_max_width_flexing__border_box_ltr", "1|M,M|(pos=a;w=120;h=50;ai=st#0,0,120,50(pos=r;fb=0;mw=60;fg=1;fs=0#0,0,100,50)(pos=r;fb=50%;xw=20;fg=1;fs=0#100,0,20,50))",
    ),
    (
      "child_min_max_width_flexing__border_box_rtl", "1|M,M|(dir=r;pos=a;w=120;h=50;ai=st#0,0,120,50(dir=r;pos=r;fb=0;mw=60;fg=1;fs=0#20,0,100,50)(dir=r;pos=r;fb=50%;xw=20;fg=1;fs=0#0,0,20,50))",
    ),
    (
      "child_min_max_width_flexing__content_box_ltr", "1|M,M|(bs=c;pos=a;w=120;h=50;ai=st#0,0,120,50(bs=c;pos=r;fb=0;mw=60;fg=1;fs=0#0,0,100,50)(bs=c;pos=r;fb=50%;xw=20;fg=1;fs=0#100,0,20,50))",
    ),
    (
      "child_min_max_width_flexing__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=120;h=50;ai=st#0,0,120,50(dir=r;bs=c;pos=r;fb=0;mw=60;fg=1;fs=0#20,0,100,50)(dir=r;bs=c;pos=r;fb=50%;xw=20;fg=1;fs=0#0,0,20,50))",
    ),
    (
      "child_with_padding_align_end__border_box_ltr", "1|M,M|(pos=a;w=200;h=200;ai=fe;jc=fe;fd=c#0,0,200,200(pos=r;w=100;h=100;pt=20;pr=20;pb=20;pl=20#100,100,100,100))",
    ),
    (
      "child_with_padding_align_end__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=200;ai=fe;jc=fe;fd=c#0,0,200,200(dir=r;pos=r;w=100;h=100;pt=20;pr=20;pb=20;pl=20#0,100,100,100))",
    ),
    (
      "child_with_padding_align_end__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=200;ai=fe;jc=fe;fd=c#0,0,200,200(bs=c;pos=r;w=100;h=100;pt=20;pr=20;pb=20;pl=20#60,60,140,140))",
    ),
    (
      "child_with_padding_align_end__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=200;ai=fe;jc=fe;fd=c#0,0,200,200(dir=r;bs=c;pos=r;w=100;h=100;pt=20;pr=20;pb=20;pl=20#0,60,140,140))",
    ),
    (
      "container_with_unsized_child__border_box_ltr", "1|M,M|(pos=a;w=100;h=100#0,0,100,100(pos=r#0,0,0,100))",
    ),
    (
      "container_with_unsized_child__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=r#100,0,0,100))",
    ),
    (
      "container_with_unsized_child__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=r#0,0,0,100))",
    ),
    (
      "container_with_unsized_child__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=r#100,0,0,100))",
    ),
    (
      "content_size__border_box_ltr", "1|M,M|(oy=s;sb=15;pos=a;w=100;h=100;fd=c#0,0,100,100,0,0(pos=r;h=30#0,0,85,30(pos=a;w=100%;h=20;it=-10;fs=0;tx=4.4#0,-10,85,20)))",
    ),
    (
      "content_size__border_box_rtl", "1|M,M|(dir=r;oy=s;sb=15;pos=a;w=100;h=100;fd=c#0,0,100,100,0,0(dir=r;pos=r;h=30#15,0,85,30(dir=r;pos=a;w=100%;h=20;it=-10;fs=0;tx=4.4#0,-10,85,20)))",
    ),
    (
      "content_size__content_box_ltr", "1|M,M|(bs=c;oy=s;sb=15;pos=a;w=100;h=100;fd=c#0,0,100,100,0,0(bs=c;pos=r;h=30#0,0,85,30(bs=c;pos=a;w=100%;h=20;it=-10;fs=0;tx=4.4#0,-10,85,20)))",
    ),
    (
      "content_size__content_box_rtl", "1|M,M|(dir=r;bs=c;oy=s;sb=15;pos=a;w=100;h=100;fd=c#0,0,100,100,0,0(dir=r;bs=c;pos=r;h=30#15,0,85,30(dir=r;bs=c;pos=a;w=100%;h=20;it=-10;fs=0;tx=4.4#0,-10,85,20)))",
    ),
    (
      "display_none__border_box_ltr", "1|M,M|(pos=a;w=100;h=100#0,0,100,100(pos=r;fg=1#0,0,100,100)(d=n;pos=r;fg=1#0,0,0,0))",
    ),
    (
      "display_none__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=r;fg=1#0,0,100,100)(d=n;dir=r;pos=r;fg=1#0,0,0,0))",
    ),
    (
      "display_none__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=r;fg=1#0,0,100,100)(d=n;bs=c;pos=r;fg=1#0,0,0,0))",
    ),
    (
      "display_none__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=r;fg=1#0,0,100,100)(d=n;dir=r;bs=c;pos=r;fg=1#0,0,0,0))",
    ),
    (
      "display_none_absolute_child__border_box_ltr", "1|M,M|(pos=a;w=100;h=100#0,0,100,100(pos=r;fg=1#0,0,100,100)(d=n;pos=a;w=20;h=20;it=10;il=10#0,0,0,0))",
    ),
    (
      "display_none_absolute_child__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=r;fg=1#0,0,100,100)(d=n;dir=r;pos=a;w=20;h=20;it=10;il=10#0,0,0,0))",
    ),
    (
      "display_none_absolute_child__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=r;fg=1#0,0,100,100)(d=n;bs=c;pos=a;w=20;h=20;it=10;il=10#0,0,0,0))",
    ),
    (
      "display_none_absolute_child__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=r;fg=1#0,0,100,100)(d=n;dir=r;bs=c;pos=a;w=20;h=20;it=10;il=10#0,0,0,0))",
    ),
    (
      "display_none_fixed_size__border_box_ltr", "1|M,M|(pos=a;w=100;h=100#0,0,100,100(pos=r;fg=1#0,0,100,100)(d=n;pos=r;w=20;h=20#0,0,0,0))",
    ),
    (
      "display_none_fixed_size__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=r;fg=1#0,0,100,100)(d=n;dir=r;pos=r;w=20;h=20#0,0,0,0))",
    ),
    (
      "display_none_fixed_size__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=r;fg=1#0,0,100,100)(d=n;bs=c;pos=r;w=20;h=20#0,0,0,0))",
    ),
    (
      "display_none_fixed_size__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=r;fg=1#0,0,100,100)(d=n;dir=r;bs=c;pos=r;w=20;h=20#0,0,0,0))",
    ),
    (
      "display_none_only_node__border_box_ltr", "1|M,M|(d=n;pos=a;w=100;h=100#0,0,0,0)",
    ),
    (
      "display_none_only_node__border_box_rtl", "1|M,M|(d=n;dir=r;pos=a;w=100;h=100#0,0,0,0)",
    ),
    (
      "display_none_only_node__content_box_ltr", "1|M,M|(d=n;bs=c;pos=a;w=100;h=100#0,0,0,0)",
    ),
    (
      "display_none_only_node__content_box_rtl", "1|M,M|(d=n;dir=r;bs=c;pos=a;w=100;h=100#0,0,0,0)",
    ),
    (
      "display_none_with_child__border_box_ltr", "1|M,M|(pos=a;w=100;h=100#0,0,100,100(pos=r;fb=0%;fg=1#0,0,50,100)(d=n;pos=r;fb=0%;fd=c;fg=1#0,0,0,0(pos=r;w=20;fb=0%;fg=1#0,0,0,0))(pos=r;fb=0%;fg=1#50,0,50,100))",
    ),
    (
      "display_none_with_child__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=r;fb=0%;fg=1#50,0,50,100)(d=n;dir=r;pos=r;fb=0%;fd=c;fg=1#0,0,0,0(dir=r;pos=r;w=20;fb=0%;fg=1#0,0,0,0))(dir=r;pos=r;fb=0%;fg=1#0,0,50,100))",
    ),
    (
      "display_none_with_child__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=r;fb=0%;fg=1#0,0,50,100)(d=n;bs=c;pos=r;fb=0%;fd=c;fg=1#0,0,0,0(bs=c;pos=r;w=20;fb=0%;fg=1#0,0,0,0))(bs=c;pos=r;fb=0%;fg=1#50,0,50,100))",
    ),
    (
      "display_none_with_child__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=r;fb=0%;fg=1#50,0,50,100)(d=n;dir=r;bs=c;pos=r;fb=0%;fd=c;fg=1#0,0,0,0(dir=r;bs=c;pos=r;w=20;fb=0%;fg=1#0,0,0,0))(dir=r;bs=c;pos=r;fb=0%;fg=1#0,0,50,100))",
    ),
    (
      "display_none_with_margin__border_box_ltr", "1|M,M|(pos=a;w=100;h=100#0,0,100,100(d=n;pos=r;w=20;h=20;mt=10;mr=10;mb=10;ml=10#0,0,0,0)(pos=r;fg=1#0,0,100,100))",
    ),
    (
      "display_none_with_margin__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100#0,0,100,100(d=n;dir=r;pos=r;w=20;h=20;mt=10;mr=10;mb=10;ml=10#0,0,0,0)(dir=r;pos=r;fg=1#0,0,100,100))",
    ),
    (
      "display_none_with_margin__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100#0,0,100,100(d=n;bs=c;pos=r;w=20;h=20;mt=10;mr=10;mb=10;ml=10#0,0,0,0)(bs=c;pos=r;fg=1#0,0,100,100))",
    ),
    (
      "display_none_with_margin__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(d=n;dir=r;bs=c;pos=r;w=20;h=20;mt=10;mr=10;mb=10;ml=10#0,0,0,0)(dir=r;bs=c;pos=r;fg=1#0,0,100,100))",
    ),
    (
      "display_none_with_position__border_box_ltr", "1|M,M|(pos=a;w=100;h=100#0,0,100,100(pos=r;fg=1#0,0,100,100)(d=n;pos=r;it=10;fg=1#0,0,0,0))",
    ),
    (
      "display_none_with_position__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=r;fg=1#0,0,100,100)(d=n;dir=r;pos=r;it=10;fg=1#0,0,0,0))",
    ),
    (
      "display_none_with_position__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=r;fg=1#0,0,100,100)(d=n;bs=c;pos=r;it=10;fg=1#0,0,0,0))",
    ),
    (
      "display_none_with_position__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=r;fg=1#0,0,100,100)(d=n;dir=r;bs=c;pos=r;it=10;fg=1#0,0,0,0))",
    ),
    (
      "display_none_with_position_absolute__border_box_ltr", "1|M,M|(pos=a;w=100;h=100#0,0,100,100(d=n;pos=a;w=100;h=100#0,0,0,0))",
    ),
    (
      "display_none_with_position_absolute__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100#0,0,100,100(d=n;dir=r;pos=a;w=100;h=100#0,0,0,0))",
    ),
    (
      "display_none_with_position_absolute__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100#0,0,100,100(d=n;bs=c;pos=a;w=100;h=100#0,0,0,0))",
    ),
    (
      "display_none_with_position_absolute__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(d=n;dir=r;bs=c;pos=a;w=100;h=100#0,0,0,0))",
    ),
    (
      "do_not_clamp_height_of_absolute_node_to_height_of_its_overflow_hidden_parent__border_box_ltr",
      "1|M,M|(ox=h;oy=h;sb=15;pos=a;w=50;h=50#0,0,50,50,50,50(pos=a;it=0;il=0;fd=c#0,0,100,100(pos=r;w=100;h=100#0,0,100,100)))",
    ),
    (
      "do_not_clamp_height_of_absolute_node_to_height_of_its_overflow_hidden_parent__border_box_rtl",
      "1|M,M|(dir=r;ox=h;oy=h;sb=15;pos=a;w=50;h=50#0,0,50,50,0,50(dir=r;pos=a;it=0;il=0;fd=c#0,0,100,100(dir=r;pos=r;w=100;h=100#0,0,100,100)))",
    ),
    (
      "do_not_clamp_height_of_absolute_node_to_height_of_its_overflow_hidden_parent__content_box_ltr",
      "1|M,M|(bs=c;ox=h;oy=h;sb=15;pos=a;w=50;h=50#0,0,50,50,50,50(bs=c;pos=a;it=0;il=0;fd=c#0,0,100,100(bs=c;pos=r;w=100;h=100#0,0,100,100)))",
    ),
    (
      "do_not_clamp_height_of_absolute_node_to_height_of_its_overflow_hidden_parent__content_box_rtl",
      "1|M,M|(dir=r;bs=c;ox=h;oy=h;sb=15;pos=a;w=50;h=50#0,0,50,50,0,50(dir=r;bs=c;pos=a;it=0;il=0;fd=c#0,0,100,100(dir=r;bs=c;pos=r;w=100;h=100#0,0,100,100)))",
    ),
    (
      "flex_absolute_direction_rtl__border_box_ltr", "1|M,M|(dir=r;pos=r;w=100;h=100#0,0,100,100(pos=a;w=20;h=20;it=10;il=10#10,10,20,20)(pos=a;w=20;h=20;it=40;ir=10#70,40,20,20)(pos=a;w=20;h=20;it=70#80,70,20,20))",
    ),
    (
      "flex_absolute_direction_rtl__border_box_rtl", "1|M,M|(dir=r;pos=r;w=100;h=100#0,0,100,100(dir=r;pos=a;w=20;h=20;it=10;il=10#10,10,20,20)(dir=r;pos=a;w=20;h=20;it=40;ir=10#70,40,20,20)(dir=r;pos=a;w=20;h=20;it=70#80,70,20,20))",
    ),
    (
      "flex_absolute_direction_rtl__content_box_ltr", "1|M,M|(dir=r;bs=c;pos=r;w=100;h=100#0,0,100,100(bs=c;pos=a;w=20;h=20;it=10;il=10#10,10,20,20)(bs=c;pos=a;w=20;h=20;it=40;ir=10#70,40,20,20)(bs=c;pos=a;w=20;h=20;it=70#80,70,20,20))",
    ),
    (
      "flex_absolute_direction_rtl__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=r;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=a;w=20;h=20;it=10;il=10#10,10,20,20)(dir=r;bs=c;pos=a;w=20;h=20;it=40;ir=10#70,40,20,20)(dir=r;bs=c;pos=a;w=20;h=20;it=70#80,70,20,20))",
    ),
    (
      "flex_absolute_width_keywords__border_box_ltr", "1|M,M|(pos=r;w=120;h=120#0,0,120,120(pos=a;w=st;it=0;tx=2.2#0,0,120,10)(pos=a;w=fc;it=30;tx=2.2#0,30,40,10)(pos=a;w=mn;it=60;tx=2.2#0,60,20,20)(pos=a;w=mx;it=90;tx=2.2#0,90,40,10))",
    ),
    (
      "flex_absolute_width_keywords__border_box_rtl", "1|M,M|(dir=r;pos=r;w=120;h=120#0,0,120,120(dir=r;pos=a;w=st;it=0;tx=2.2#0,0,120,10)(dir=r;pos=a;w=fc;it=30;tx=2.2#80,30,40,10)(dir=r;pos=a;w=mn;it=60;tx=2.2#100,60,20,20)(dir=r;pos=a;w=mx;it=90;tx=2.2#80,90,40,10))",
    ),
    (
      "flex_absolute_width_keywords__content_box_ltr", "1|M,M|(bs=c;pos=r;w=120;h=120#0,0,120,120(bs=c;pos=a;w=st;it=0;tx=2.2#0,0,120,10)(bs=c;pos=a;w=fc;it=30;tx=2.2#0,30,40,10)(bs=c;pos=a;w=mn;it=60;tx=2.2#0,60,20,20)(bs=c;pos=a;w=mx;it=90;tx=2.2#0,90,40,10))",
    ),
    (
      "flex_absolute_width_keywords__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=r;w=120;h=120#0,0,120,120(dir=r;bs=c;pos=a;w=st;it=0;tx=2.2#0,0,120,10)(dir=r;bs=c;pos=a;w=fc;it=30;tx=2.2#80,30,40,10)(dir=r;bs=c;pos=a;w=mn;it=60;tx=2.2#100,60,20,20)(dir=r;bs=c;pos=a;w=mx;it=90;tx=2.2#80,90,40,10))",
    ),
    (
      "flex_absolute_width_stretch_inset_margin__border_box_ltr", "1|M,M|(pos=r;w=120;h=120#0,0,120,120(pos=a;w=st;it=0;il=10;mr=5;tx=2.2#10,0,105,10)(pos=a;w=st;it=40;ir=20;tx=2.2#0,40,100,10)(pos=a;w=20;h=st;it=0;il=10;tx=2#10,0,20,120))",
    ),
    (
      "flex_absolute_width_stretch_inset_margin__border_box_rtl", "1|M,M|(dir=r;pos=r;w=120;h=120#0,0,120,120(dir=r;pos=a;w=st;it=0;il=10;mr=5;tx=2.2#10,0,105,10)(dir=r;pos=a;w=st;it=40;ir=20;tx=2.2#0,40,100,10)(dir=r;pos=a;w=20;h=st;it=0;il=10;tx=2#10,0,20,120))",
    ),
    (
      "flex_absolute_width_stretch_inset_margin__content_box_ltr", "1|M,M|(bs=c;pos=r;w=120;h=120#0,0,120,120(bs=c;pos=a;w=st;it=0;il=10;mr=5;tx=2.2#10,0,105,10)(bs=c;pos=a;w=st;it=40;ir=20;tx=2.2#0,40,100,10)(bs=c;pos=a;w=20;h=st;it=0;il=10;tx=2#10,0,20,120))",
    ),
    (
      "flex_absolute_width_stretch_inset_margin__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=r;w=120;h=120#0,0,120,120(dir=r;bs=c;pos=a;w=st;it=0;il=10;mr=5;tx=2.2#10,0,105,10)(dir=r;bs=c;pos=a;w=st;it=40;ir=20;tx=2.2#0,40,100,10)(dir=r;bs=c;pos=a;w=20;h=st;it=0;il=10;tx=2#10,0,20,120))",
    ),
    (
      "flex_align_items_baseline_text__border_box_ltr", "1|M,M|(pos=a;w=100;ai=b#0,0,100,60(pos=r;pt=25;tx=1#0,0,10,35)(pos=r;pb=25;tx=1#10,25,10,35))",
    ),
    (
      "flex_align_items_baseline_text__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;ai=b#0,0,100,60(dir=r;pos=r;pt=25;tx=1#90,0,10,35)(dir=r;pos=r;pb=25;tx=1#80,25,10,35))",
    ),
    (
      "flex_align_items_baseline_text__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;ai=b#0,0,100,60(bs=c;pos=r;pt=25;tx=1#0,0,10,35)(bs=c;pos=r;pb=25;tx=1#10,25,10,35))",
    ),
    (
      "flex_align_items_baseline_text__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;ai=b#0,0,100,60(dir=r;bs=c;pos=r;pt=25;tx=1#90,0,10,35)(dir=r;bs=c;pos=r;pb=25;tx=1#80,25,10,35))",
    ),
    (
      "flex_basis_and_main_dimen_set_when_flexing__border_box_ltr", "1|M,M|(pos=a;w=100#0,0,100,50(pos=r;w=50;h=50;fb=10;fg=1#0,0,50,50)(pos=r;w=0;h=50;fb=10;fg=1#50,0,50,50))",
    ),
    (
      "flex_basis_and_main_dimen_set_when_flexing__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100#0,0,100,50(dir=r;pos=r;w=50;h=50;fb=10;fg=1#50,0,50,50)(dir=r;pos=r;w=0;h=50;fb=10;fg=1#0,0,50,50))",
    ),
    (
      "flex_basis_and_main_dimen_set_when_flexing__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100#0,0,100,50(bs=c;pos=r;w=50;h=50;fb=10;fg=1#0,0,50,50)(bs=c;pos=r;w=0;h=50;fb=10;fg=1#50,0,50,50))",
    ),
    (
      "flex_basis_and_main_dimen_set_when_flexing__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100#0,0,100,50(dir=r;bs=c;pos=r;w=50;h=50;fb=10;fg=1#50,0,50,50)(dir=r;bs=c;pos=r;w=0;h=50;fb=10;fg=1#0,0,50,50))",
    ),
    (
      "flex_basis_content_column__border_box_ltr", "1|M,M|(pos=a;w=50;h=200;fd=c#0,0,50,200(pos=r;h=100;fb=c;fs=0;tx=4.4#0,0,50,20))",
    ),
    (
      "flex_basis_content_column__border_box_rtl", "1|M,M|(dir=r;pos=a;w=50;h=200;fd=c#0,0,50,200(dir=r;pos=r;h=100;fb=c;fs=0;tx=4.4#0,0,50,20))",
    ),
    (
      "flex_basis_content_column__content_box_ltr", "1|M,M|(bs=c;pos=a;w=50;h=200;fd=c#0,0,50,200(bs=c;pos=r;h=100;fb=c;fs=0;tx=4.4#0,0,50,20))",
    ),
    (
      "flex_basis_content_column__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=50;h=200;fd=c#0,0,50,200(dir=r;bs=c;pos=r;h=100;fb=c;fs=0;tx=4.4#0,0,50,20))",
    ),
    (
      "flex_basis_content_row__border_box_ltr", "1|M,M|(pos=a;w=200;h=50#0,0,200,50(pos=r;w=30;fb=c;fs=0;tx=4.4#0,0,80,50))",
    ),
    (
      "flex_basis_content_row__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=50#0,0,200,50(dir=r;pos=r;w=30;fb=c;fs=0;tx=4.4#120,0,80,50))",
    ),
    (
      "flex_basis_content_row__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=50#0,0,200,50(bs=c;pos=r;w=30;fb=c;fs=0;tx=4.4#0,0,80,50))",
    ),
    (
      "flex_basis_content_row__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=50#0,0,200,50(dir=r;bs=c;pos=r;w=30;fb=c;fs=0;tx=4.4#120,0,80,50))",
    ),
    (
      "flex_basis_fit_content_row__border_box_ltr", "1|M,M|(pos=a;w=60;h=50#0,0,60,50(pos=r;fb=fc;fs=0;tx=4.4#0,0,60,50))",
    ),
    (
      "flex_basis_fit_content_row__border_box_rtl", "1|M,M|(dir=r;pos=a;w=60;h=50#0,0,60,50(dir=r;pos=r;fb=fc;fs=0;tx=4.4#0,0,60,50))",
    ),
    (
      "flex_basis_fit_content_row__content_box_ltr", "1|M,M|(bs=c;pos=a;w=60;h=50#0,0,60,50(bs=c;pos=r;fb=fc;fs=0;tx=4.4#0,0,60,50))",
    ),
    (
      "flex_basis_fit_content_row__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=60;h=50#0,0,60,50(dir=r;bs=c;pos=r;fb=fc;fs=0;tx=4.4#0,0,60,50))",
    ),
    (
      "flex_basis_flex_grow_column__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;fd=c#0,0,100,100(pos=r;fb=50;fg=1#0,0,100,75)(pos=r;fg=1#0,75,100,25))",
    ),
    (
      "flex_basis_flex_grow_column__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;fd=c#0,0,100,100(dir=r;pos=r;fb=50;fg=1#0,0,100,75)(dir=r;pos=r;fg=1#0,75,100,25))",
    ),
    (
      "flex_basis_flex_grow_column__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;fd=c#0,0,100,100(bs=c;pos=r;fb=50;fg=1#0,0,100,75)(bs=c;pos=r;fg=1#0,75,100,25))",
    ),
    (
      "flex_basis_flex_grow_column__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;fd=c#0,0,100,100(dir=r;bs=c;pos=r;fb=50;fg=1#0,0,100,75)(dir=r;bs=c;pos=r;fg=1#0,75,100,25))",
    ),
    (
      "flex_basis_flex_grow_row__border_box_ltr", "1|M,M|(pos=a;w=100;h=100#0,0,100,100(pos=r;fb=50;fg=1#0,0,75,100)(pos=r;fg=1#75,0,25,100))",
    ),
    (
      "flex_basis_flex_grow_row__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=r;fb=50;fg=1#25,0,75,100)(dir=r;pos=r;fg=1#0,0,25,100))",
    ),
    (
      "flex_basis_flex_grow_row__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=r;fb=50;fg=1#0,0,75,100)(bs=c;pos=r;fg=1#75,0,25,100))",
    ),
    (
      "flex_basis_flex_grow_row__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=r;fb=50;fg=1#25,0,75,100)(dir=r;bs=c;pos=r;fg=1#0,0,25,100))",
    ),
    (
      "flex_basis_flex_shrink_column__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;fd=c#0,0,100,100(pos=r;fb=100#0,0,100,67)(pos=r;fb=50#0,67,100,33))",
    ),
    (
      "flex_basis_flex_shrink_column__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;fd=c#0,0,100,100(dir=r;pos=r;fb=100#0,0,100,67)(dir=r;pos=r;fb=50#0,67,100,33))",
    ),
    (
      "flex_basis_flex_shrink_column__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;fd=c#0,0,100,100(bs=c;pos=r;fb=100#0,0,100,67)(bs=c;pos=r;fb=50#0,67,100,33))",
    ),
    (
      "flex_basis_flex_shrink_column__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;fd=c#0,0,100,100(dir=r;bs=c;pos=r;fb=100#0,0,100,67)(dir=r;bs=c;pos=r;fb=50#0,67,100,33))",
    ),
    (
      "flex_basis_flex_shrink_row__border_box_ltr", "1|M,M|(pos=a;w=100;h=100#0,0,100,100(pos=r;fb=100#0,0,67,100)(pos=r;fb=50#67,0,33,100))",
    ),
    (
      "flex_basis_flex_shrink_row__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=r;fb=100#33,0,67,100)(dir=r;pos=r;fb=50#0,0,33,100))",
    ),
    (
      "flex_basis_flex_shrink_row__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=r;fb=100#0,0,67,100)(bs=c;pos=r;fb=50#67,0,33,100))",
    ),
    (
      "flex_basis_flex_shrink_row__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=r;fb=100#33,0,67,100)(dir=r;bs=c;pos=r;fb=50#0,0,33,100))",
    ),
    (
      "flex_basis_larger_than_content_column__border_box_ltr", "1|M,M|(pos=a;h=100;fd=c#0,0,100,100(pos=r;fb=50;fd=c#0,0,100,50(pos=r;w=100;h=10#0,0,100,10)))",
    ),
    (
      "flex_basis_larger_than_content_column__border_box_rtl", "1|M,M|(dir=r;pos=a;h=100;fd=c#0,0,100,100(dir=r;pos=r;fb=50;fd=c#0,0,100,50(dir=r;pos=r;w=100;h=10#0,0,100,10)))",
    ),
    (
      "flex_basis_larger_than_content_column__content_box_ltr", "1|M,M|(bs=c;pos=a;h=100;fd=c#0,0,100,100(bs=c;pos=r;fb=50;fd=c#0,0,100,50(bs=c;pos=r;w=100;h=10#0,0,100,10)))",
    ),
    (
      "flex_basis_larger_than_content_column__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;h=100;fd=c#0,0,100,100(dir=r;bs=c;pos=r;fb=50;fd=c#0,0,100,50(dir=r;bs=c;pos=r;w=100;h=10#0,0,100,10)))",
    ),
    (
      "flex_basis_larger_than_content_row__border_box_ltr", "1|M,M|(pos=a;w=100#0,0,100,100(pos=r;fb=50;fd=c#0,0,50,100(pos=r;w=10;h=100#0,0,10,100)))",
    ),
    (
      "flex_basis_larger_than_content_row__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100#0,0,100,100(dir=r;pos=r;fb=50;fd=c#50,0,50,100(dir=r;pos=r;w=10;h=100#40,0,10,100)))",
    ),
    (
      "flex_basis_larger_than_content_row__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100#0,0,100,100(bs=c;pos=r;fb=50;fd=c#0,0,50,100(bs=c;pos=r;w=10;h=100#0,0,10,100)))",
    ),
    (
      "flex_basis_larger_than_content_row__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100#0,0,100,100(dir=r;bs=c;pos=r;fb=50;fd=c#50,0,50,100(dir=r;bs=c;pos=r;w=10;h=100#40,0,10,100)))",
    ),
    (
      "flex_basis_max_content_column__border_box_ltr", "1|M,M|(pos=a;w=50;h=200;fd=c#0,0,50,200(pos=r;fb=mx;fs=0;tx=4.4#0,0,50,20))",
    ),
    (
      "flex_basis_max_content_column__border_box_rtl", "1|M,M|(dir=r;pos=a;w=50;h=200;fd=c#0,0,50,200(dir=r;pos=r;fb=mx;fs=0;tx=4.4#0,0,50,20))",
    ),
    (
      "flex_basis_max_content_column__content_box_ltr", "1|M,M|(bs=c;pos=a;w=50;h=200;fd=c#0,0,50,200(bs=c;pos=r;fb=mx;fs=0;tx=4.4#0,0,50,20))",
    ),
    (
      "flex_basis_max_content_column__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=50;h=200;fd=c#0,0,50,200(dir=r;bs=c;pos=r;fb=mx;fs=0;tx=4.4#0,0,50,20))",
    ),
    (
      "flex_basis_max_content_row__border_box_ltr", "1|M,M|(pos=a;w=60;h=50#0,0,60,50(pos=r;fb=mx;fs=0;tx=4.4#0,0,80,50))",
    ),
    (
      "flex_basis_max_content_row__border_box_rtl", "1|M,M|(dir=r;pos=a;w=60;h=50#0,0,60,50(dir=r;pos=r;fb=mx;fs=0;tx=4.4#-20,0,80,50))",
    ),
    (
      "flex_basis_max_content_row__content_box_ltr", "1|M,M|(bs=c;pos=a;w=60;h=50#0,0,60,50(bs=c;pos=r;fb=mx;fs=0;tx=4.4#0,0,80,50))",
    ),
    (
      "flex_basis_max_content_row__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=60;h=50#0,0,60,50(dir=r;bs=c;pos=r;fb=mx;fs=0;tx=4.4#-20,0,80,50))",
    ),
    (
      "flex_basis_min_content_column__border_box_ltr", "1|M,M|(pos=a;w=50;h=200;fd=c#0,0,50,200(pos=r;fb=mn;fs=0;tx=4.4#0,0,50,20))",
    ),
    (
      "flex_basis_min_content_column__border_box_rtl", "1|M,M|(dir=r;pos=a;w=50;h=200;fd=c#0,0,50,200(dir=r;pos=r;fb=mn;fs=0;tx=4.4#0,0,50,20))",
    ),
    (
      "flex_basis_min_content_column__content_box_ltr", "1|M,M|(bs=c;pos=a;w=50;h=200;fd=c#0,0,50,200(bs=c;pos=r;fb=mn;fs=0;tx=4.4#0,0,50,20))",
    ),
    (
      "flex_basis_min_content_column__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=50;h=200;fd=c#0,0,50,200(dir=r;bs=c;pos=r;fb=mn;fs=0;tx=4.4#0,0,50,20))",
    ),
    (
      "flex_basis_min_content_row__border_box_ltr", "1|M,M|(pos=a;w=200;h=50#0,0,200,50(pos=r;fb=mn;fs=0;tx=4.4#0,0,40,50))",
    ),
    (
      "flex_basis_min_content_row__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=50#0,0,200,50(dir=r;pos=r;fb=mn;fs=0;tx=4.4#160,0,40,50))",
    ),
    (
      "flex_basis_min_content_row__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=50#0,0,200,50(bs=c;pos=r;fb=mn;fs=0;tx=4.4#0,0,40,50))",
    ),
    (
      "flex_basis_min_content_row__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=50#0,0,200,50(dir=r;bs=c;pos=r;fb=mn;fs=0;tx=4.4#160,0,40,50))",
    ),
    (
      "flex_basis_overrides_main_size__border_box_ltr", "1|M,M|(pos=a;w=100;h=100#0,0,100,100(pos=r;w=20;fb=50;fg=1#0,0,60,100)(pos=r;w=10;fg=1#60,0,20,100)(pos=r;w=10;fg=1#80,0,20,100))",
    ),
    (
      "flex_basis_overrides_main_size__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=r;w=20;fb=50;fg=1#40,0,60,100)(dir=r;pos=r;w=10;fg=1#20,0,20,100)(dir=r;pos=r;w=10;fg=1#0,0,20,100))",
    ),
    (
      "flex_basis_overrides_main_size__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=r;w=20;fb=50;fg=1#0,0,60,100)(bs=c;pos=r;w=10;fg=1#60,0,20,100)(bs=c;pos=r;w=10;fg=1#80,0,20,100))",
    ),
    (
      "flex_basis_overrides_main_size__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=r;w=20;fb=50;fg=1#40,0,60,100)(dir=r;bs=c;pos=r;w=10;fg=1#20,0,20,100)(dir=r;bs=c;pos=r;w=10;fg=1#0,0,20,100))",
    ),
    (
      "flex_basis_slightly_smaller_then_content_with_flex_grow_large_size__border_box_ltr",
      "1|M,M|(pos=a;w=100#0,0,100,100(pos=r;fb=60;fd=c;fg=1#0,0,80,100(pos=r;w=70;h=100#0,0,70,100))(pos=r;fb=0;fd=c;fg=1#80,0,20,100(pos=r;w=20;h=100#0,0,20,100)))",
    ),
    (
      "flex_basis_slightly_smaller_then_content_with_flex_grow_large_size__border_box_rtl",
      "1|M,M|(dir=r;pos=a;w=100#0,0,100,100(dir=r;pos=r;fb=60;fd=c;fg=1#20,0,80,100(dir=r;pos=r;w=70;h=100#10,0,70,100))(dir=r;pos=r;fb=0;fd=c;fg=1#0,0,20,100(dir=r;pos=r;w=20;h=100#0,0,20,100)))",
    ),
    (
      "flex_basis_slightly_smaller_then_content_with_flex_grow_large_size__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=100#0,0,100,100(bs=c;pos=r;fb=60;fd=c;fg=1#0,0,80,100(bs=c;pos=r;w=70;h=100#0,0,70,100))(bs=c;pos=r;fb=0;fd=c;fg=1#80,0,20,100(bs=c;pos=r;w=20;h=100#0,0,20,100)))",
    ),
    (
      "flex_basis_slightly_smaller_then_content_with_flex_grow_large_size__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=100#0,0,100,100(dir=r;bs=c;pos=r;fb=60;fd=c;fg=1#20,0,80,100(dir=r;bs=c;pos=r;w=70;h=100#10,0,70,100))(dir=r;bs=c;pos=r;fb=0;fd=c;fg=1#0,0,20,100(dir=r;bs=c;pos=r;w=20;h=100#0,0,20,100)))",
    ),
    (
      "flex_basis_smaller_than_content_column__border_box_ltr", "1|M,M|(pos=a;h=100;fd=c#0,0,100,100(pos=r;fb=50;fd=c#0,0,100,100(pos=r;w=100;h=100#0,0,100,100)))",
    ),
    (
      "flex_basis_smaller_than_content_column__border_box_rtl", "1|M,M|(dir=r;pos=a;h=100;fd=c#0,0,100,100(dir=r;pos=r;fb=50;fd=c#0,0,100,100(dir=r;pos=r;w=100;h=100#0,0,100,100)))",
    ),
    (
      "flex_basis_smaller_than_content_column__content_box_ltr", "1|M,M|(bs=c;pos=a;h=100;fd=c#0,0,100,100(bs=c;pos=r;fb=50;fd=c#0,0,100,100(bs=c;pos=r;w=100;h=100#0,0,100,100)))",
    ),
    (
      "flex_basis_smaller_than_content_column__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;h=100;fd=c#0,0,100,100(dir=r;bs=c;pos=r;fb=50;fd=c#0,0,100,100(dir=r;bs=c;pos=r;w=100;h=100#0,0,100,100)))",
    ),
    (
      "flex_basis_smaller_than_content_row__border_box_ltr", "1|M,M|(pos=a;w=100#0,0,100,100(pos=r;fb=50;fd=c#0,0,100,100(pos=r;w=100;h=100#0,0,100,100)))",
    ),
    (
      "flex_basis_smaller_than_content_row__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100#0,0,100,100(dir=r;pos=r;fb=50;fd=c#0,0,100,100(dir=r;pos=r;w=100;h=100#0,0,100,100)))",
    ),
    (
      "flex_basis_smaller_than_content_row__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100#0,0,100,100(bs=c;pos=r;fb=50;fd=c#0,0,100,100(bs=c;pos=r;w=100;h=100#0,0,100,100)))",
    ),
    (
      "flex_basis_smaller_than_content_row__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100#0,0,100,100(dir=r;bs=c;pos=r;fb=50;fd=c#0,0,100,100(dir=r;bs=c;pos=r;w=100;h=100#0,0,100,100)))",
    ),
    (
      "flex_basis_smaller_than_main_dimen_column__border_box_ltr", "1|M,M|(pos=a;h=100;fd=c#0,0,50,100(pos=r;w=50;h=50;fb=10#0,0,50,10))",
    ),
    (
      "flex_basis_smaller_than_main_dimen_column__border_box_rtl", "1|M,M|(dir=r;pos=a;h=100;fd=c#0,0,50,100(dir=r;pos=r;w=50;h=50;fb=10#0,0,50,10))",
    ),
    (
      "flex_basis_smaller_than_main_dimen_column__content_box_ltr", "1|M,M|(bs=c;pos=a;h=100;fd=c#0,0,50,100(bs=c;pos=r;w=50;h=50;fb=10#0,0,50,10))",
    ),
    (
      "flex_basis_smaller_than_main_dimen_column__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;h=100;fd=c#0,0,50,100(dir=r;bs=c;pos=r;w=50;h=50;fb=10#0,0,50,10))",
    ),
    (
      "flex_basis_smaller_than_main_dimen_row__border_box_ltr", "1|M,M|(pos=a;w=100#0,0,100,50(pos=r;w=50;h=50;fb=10#0,0,10,50))",
    ),
    (
      "flex_basis_smaller_than_main_dimen_row__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100#0,0,100,50(dir=r;pos=r;w=50;h=50;fb=10#90,0,10,50))",
    ),
    (
      "flex_basis_smaller_than_main_dimen_row__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100#0,0,100,50(bs=c;pos=r;w=50;h=50;fb=10#0,0,10,50))",
    ),
    (
      "flex_basis_smaller_than_main_dimen_row__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100#0,0,100,50(dir=r;bs=c;pos=r;w=50;h=50;fb=10#90,0,10,50))",
    ),
    (
      "flex_basis_smaller_then_content_with_flex_grow_large_size__border_box_ltr",
      "1|M,M|(pos=a;w=100#0,0,100,100(pos=r;fb=0;fd=c;fg=1#0,0,70,100(pos=r;w=70;h=100#0,0,70,100))(pos=r;fb=0;fd=c;fg=1#70,0,30,100(pos=r;w=20;h=100#0,0,20,100)))",
    ),
    (
      "flex_basis_smaller_then_content_with_flex_grow_large_size__border_box_rtl",
      "1|M,M|(dir=r;pos=a;w=100#0,0,100,100(dir=r;pos=r;fb=0;fd=c;fg=1#30,0,70,100(dir=r;pos=r;w=70;h=100#0,0,70,100))(dir=r;pos=r;fb=0;fd=c;fg=1#0,0,30,100(dir=r;pos=r;w=20;h=100#10,0,20,100)))",
    ),
    (
      "flex_basis_smaller_then_content_with_flex_grow_large_size__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=100#0,0,100,100(bs=c;pos=r;fb=0;fd=c;fg=1#0,0,70,100(bs=c;pos=r;w=70;h=100#0,0,70,100))(bs=c;pos=r;fb=0;fd=c;fg=1#70,0,30,100(bs=c;pos=r;w=20;h=100#0,0,20,100)))",
    ),
    (
      "flex_basis_smaller_then_content_with_flex_grow_large_size__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=100#0,0,100,100(dir=r;bs=c;pos=r;fb=0;fd=c;fg=1#30,0,70,100(dir=r;bs=c;pos=r;w=70;h=100#0,0,70,100))(dir=r;bs=c;pos=r;fb=0;fd=c;fg=1#0,0,30,100(dir=r;bs=c;pos=r;w=20;h=100#10,0,20,100)))",
    ),
    (
      "flex_basis_smaller_then_content_with_flex_grow_small_size__border_box_ltr",
      "1|M,M|(pos=a;w=10#0,0,10,100(pos=r;fb=0;fd=c;fg=1#0,0,70,100(pos=r;w=70;h=100#0,0,70,100))(pos=r;fb=0;fd=c;fg=1#70,0,20,100(pos=r;w=20;h=100#0,0,20,100)))",
    ),
    (
      "flex_basis_smaller_then_content_with_flex_grow_small_size__border_box_rtl",
      "1|M,M|(dir=r;pos=a;w=10#0,0,10,100(dir=r;pos=r;fb=0;fd=c;fg=1#-60,0,70,100(dir=r;pos=r;w=70;h=100#0,0,70,100))(dir=r;pos=r;fb=0;fd=c;fg=1#-80,0,20,100(dir=r;pos=r;w=20;h=100#0,0,20,100)))",
    ),
    (
      "flex_basis_smaller_then_content_with_flex_grow_small_size__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=10#0,0,10,100(bs=c;pos=r;fb=0;fd=c;fg=1#0,0,70,100(bs=c;pos=r;w=70;h=100#0,0,70,100))(bs=c;pos=r;fb=0;fd=c;fg=1#70,0,20,100(bs=c;pos=r;w=20;h=100#0,0,20,100)))",
    ),
    (
      "flex_basis_smaller_then_content_with_flex_grow_small_size__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=10#0,0,10,100(dir=r;bs=c;pos=r;fb=0;fd=c;fg=1#-60,0,70,100(dir=r;bs=c;pos=r;w=70;h=100#0,0,70,100))(dir=r;bs=c;pos=r;fb=0;fd=c;fg=1#-80,0,20,100(dir=r;bs=c;pos=r;w=20;h=100#0,0,20,100)))",
    ),
    (
      "flex_basis_smaller_then_content_with_flex_grow_unconstraint_size__border_box_ltr",
      "1|M,M|(pos=a#0,0,90,100(pos=r;fb=0;fd=c;fg=1#0,0,70,100(pos=r;w=70;h=100#0,0,70,100))(pos=r;fb=0;fd=c;fg=1#70,0,20,100(pos=r;w=20;h=100#0,0,20,100)))",
    ),
    (
      "flex_basis_smaller_then_content_with_flex_grow_unconstraint_size__border_box_rtl",
      "1|M,M|(dir=r;pos=a#0,0,90,100(dir=r;pos=r;fb=0;fd=c;fg=1#20,0,70,100(dir=r;pos=r;w=70;h=100#0,0,70,100))(dir=r;pos=r;fb=0;fd=c;fg=1#0,0,20,100(dir=r;pos=r;w=20;h=100#0,0,20,100)))",
    ),
    (
      "flex_basis_smaller_then_content_with_flex_grow_unconstraint_size__content_box_ltr",
      "1|M,M|(bs=c;pos=a#0,0,90,100(bs=c;pos=r;fb=0;fd=c;fg=1#0,0,70,100(bs=c;pos=r;w=70;h=100#0,0,70,100))(bs=c;pos=r;fb=0;fd=c;fg=1#70,0,20,100(bs=c;pos=r;w=20;h=100#0,0,20,100)))",
    ),
    (
      "flex_basis_smaller_then_content_with_flex_grow_unconstraint_size__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a#0,0,90,100(dir=r;bs=c;pos=r;fb=0;fd=c;fg=1#20,0,70,100(dir=r;bs=c;pos=r;w=70;h=100#0,0,70,100))(dir=r;bs=c;pos=r;fb=0;fd=c;fg=1#0,0,20,100(dir=r;bs=c;pos=r;w=20;h=100#0,0,20,100)))",
    ),
    (
      "flex_basis_smaller_then_content_with_flex_grow_very_large_size__border_box_ltr",
      "1|M,M|(pos=a;w=200#0,0,200,100(pos=r;fb=0;fd=c;fg=1#0,0,100,100(pos=r;w=70;h=100#0,0,70,100))(pos=r;fb=0;fd=c;fg=1#100,0,100,100(pos=r;w=20;h=100#0,0,20,100)))",
    ),
    (
      "flex_basis_smaller_then_content_with_flex_grow_very_large_size__border_box_rtl",
      "1|M,M|(dir=r;pos=a;w=200#0,0,200,100(dir=r;pos=r;fb=0;fd=c;fg=1#100,0,100,100(dir=r;pos=r;w=70;h=100#30,0,70,100))(dir=r;pos=r;fb=0;fd=c;fg=1#0,0,100,100(dir=r;pos=r;w=20;h=100#80,0,20,100)))",
    ),
    (
      "flex_basis_smaller_then_content_with_flex_grow_very_large_size__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=200#0,0,200,100(bs=c;pos=r;fb=0;fd=c;fg=1#0,0,100,100(bs=c;pos=r;w=70;h=100#0,0,70,100))(bs=c;pos=r;fb=0;fd=c;fg=1#100,0,100,100(bs=c;pos=r;w=20;h=100#0,0,20,100)))",
    ),
    (
      "flex_basis_smaller_then_content_with_flex_grow_very_large_size__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=200#0,0,200,100(dir=r;bs=c;pos=r;fb=0;fd=c;fg=1#100,0,100,100(dir=r;bs=c;pos=r;w=70;h=100#30,0,70,100))(dir=r;bs=c;pos=r;fb=0;fd=c;fg=1#0,0,100,100(dir=r;bs=c;pos=r;w=20;h=100#80,0,20,100)))",
    ),
    (
      "flex_basis_stretch_column__border_box_ltr", "1|M,M|(pos=a;w=50;h=200;fd=c#0,0,50,200(pos=r;fb=st;fs=0;tx=4.4#0,0,50,200))",
    ),
    (
      "flex_basis_stretch_column__border_box_rtl", "1|M,M|(dir=r;pos=a;w=50;h=200;fd=c#0,0,50,200(dir=r;pos=r;fb=st;fs=0;tx=4.4#0,0,50,200))",
    ),
    (
      "flex_basis_stretch_column__content_box_ltr", "1|M,M|(bs=c;pos=a;w=50;h=200;fd=c#0,0,50,200(bs=c;pos=r;fb=st;fs=0;tx=4.4#0,0,50,200))",
    ),
    (
      "flex_basis_stretch_column__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=50;h=200;fd=c#0,0,50,200(dir=r;bs=c;pos=r;fb=st;fs=0;tx=4.4#0,0,50,200))",
    ),
    (
      "flex_basis_stretch_row__border_box_ltr", "1|M,M|(pos=a;w=200;h=50#0,0,200,50(pos=r;fb=st;fs=0;tx=4.4#0,0,200,50))",
    ),
    (
      "flex_basis_stretch_row__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=50#0,0,200,50(dir=r;pos=r;fb=st;fs=0;tx=4.4#0,0,200,50))",
    ),
    (
      "flex_basis_stretch_row__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=50#0,0,200,50(bs=c;pos=r;fb=st;fs=0;tx=4.4#0,0,200,50))",
    ),
    (
      "flex_basis_stretch_row__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=50#0,0,200,50(dir=r;bs=c;pos=r;fb=st;fs=0;tx=4.4#0,0,200,50))",
    ),
    (
      "flex_basis_unconstraint_column__border_box_ltr", "1|M,M|(pos=a;fd=c#0,0,100,50(pos=r;w=100;fb=50#0,0,100,50))",
    ),
    (
      "flex_basis_unconstraint_column__border_box_rtl", "1|M,M|(dir=r;pos=a;fd=c#0,0,100,50(dir=r;pos=r;w=100;fb=50#0,0,100,50))",
    ),
    (
      "flex_basis_unconstraint_column__content_box_ltr", "1|M,M|(bs=c;pos=a;fd=c#0,0,100,50(bs=c;pos=r;w=100;fb=50#0,0,100,50))",
    ),
    (
      "flex_basis_unconstraint_column__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;fd=c#0,0,100,50(dir=r;bs=c;pos=r;w=100;fb=50#0,0,100,50))",
    ),
    (
      "flex_basis_unconstraint_row__border_box_ltr", "1|M,M|(pos=a#0,0,0,100(pos=r;h=100;fb=50#0,0,0,100))",
    ),
    (
      "flex_basis_unconstraint_row__border_box_rtl", "1|M,M|(dir=r;pos=a#0,0,0,100(dir=r;pos=r;h=100;fb=50#0,0,0,100))",
    ),
    (
      "flex_basis_unconstraint_row__content_box_ltr", "1|M,M|(bs=c;pos=a#0,0,0,100(bs=c;pos=r;h=100;fb=50#0,0,0,100))",
    ),
    (
      "flex_basis_unconstraint_row__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a#0,0,0,100(dir=r;bs=c;pos=r;h=100;fb=50#0,0,0,100))",
    ),
    (
      "flex_basis_zero_undefined_main_size__border_box_ltr", "1|M,M|(pos=a#0,0,100,50(pos=r;fb=0;fd=c#0,0,100,50(pos=r;w=100;h=50#0,0,100,50)))",
    ),
    (
      "flex_basis_zero_undefined_main_size__border_box_rtl", "1|M,M|(dir=r;pos=a#0,0,100,50(dir=r;pos=r;fb=0;fd=c#0,0,100,50(dir=r;pos=r;w=100;h=50#0,0,100,50)))",
    ),
    (
      "flex_basis_zero_undefined_main_size__content_box_ltr", "1|M,M|(bs=c;pos=a#0,0,100,50(bs=c;pos=r;fb=0;fd=c#0,0,100,50(bs=c;pos=r;w=100;h=50#0,0,100,50)))",
    ),
    (
      "flex_basis_zero_undefined_main_size__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a#0,0,100,50(dir=r;bs=c;pos=r;fb=0;fd=c#0,0,100,50(dir=r;bs=c;pos=r;w=100;h=50#0,0,100,50)))",
    ),
    (
      "flex_column_align_items_self_start_child_rtl__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;ai=ss;fd=c#0,0,100,100(dir=r;pos=r;w=10;h=10#90,0,10,10)(pos=r;w=10;h=10#0,10,10,10))",
    ),
    (
      "flex_column_align_items_self_start_child_rtl__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;ai=ss;fd=c#0,0,100,100(dir=r;pos=r;w=10;h=10#90,0,10,10)(pos=r;w=10;h=10#0,10,10,10))",
    ),
    (
      "flex_column_align_items_self_start_child_rtl__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;ai=ss;fd=c#0,0,100,100(dir=r;bs=c;pos=r;w=10;h=10#90,0,10,10)(bs=c;pos=r;w=10;h=10#0,10,10,10))",
    ),
    (
      "flex_column_align_items_self_start_child_rtl__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;ai=ss;fd=c#0,0,100,100(dir=r;bs=c;pos=r;w=10;h=10#90,0,10,10)(bs=c;pos=r;w=10;h=10#0,10,10,10))",
    ),
    (
      "flex_column_align_self_self_end_child_rtl__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;fd=c#0,0,100,100(dir=r;pos=r;w=10;h=10;as=se#0,0,10,10)(pos=r;w=10;h=10;as=se#90,10,10,10))",
    ),
    (
      "flex_column_align_self_self_end_child_rtl__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;fd=c#0,0,100,100(dir=r;pos=r;w=10;h=10;as=se#0,0,10,10)(pos=r;w=10;h=10;as=se#90,10,10,10))",
    ),
    (
      "flex_column_align_self_self_end_child_rtl__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;fd=c#0,0,100,100(dir=r;bs=c;pos=r;w=10;h=10;as=se#0,0,10,10)(bs=c;pos=r;w=10;h=10;as=se#90,10,10,10))",
    ),
    (
      "flex_column_align_self_self_end_child_rtl__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;fd=c#0,0,100,100(dir=r;bs=c;pos=r;w=10;h=10;as=se#0,0,10,10)(bs=c;pos=r;w=10;h=10;as=se#90,10,10,10))",
    ),
    (
      "flex_column_align_self_self_start_child_rtl__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;fd=c#0,0,100,100(dir=r;pos=r;w=10;h=10;as=ss#90,0,10,10)(pos=r;w=10;h=10;as=ss#0,10,10,10))",
    ),
    (
      "flex_column_align_self_self_start_child_rtl__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;fd=c#0,0,100,100(dir=r;pos=r;w=10;h=10;as=ss#90,0,10,10)(pos=r;w=10;h=10;as=ss#0,10,10,10))",
    ),
  ])
}

///|
test "gentest/flex/part_6" {
  run_gentest_suite([
    (
      "flex_column_align_self_self_start_child_rtl__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;fd=c#0,0,100,100(dir=r;bs=c;pos=r;w=10;h=10;as=ss#90,0,10,10)(bs=c;pos=r;w=10;h=10;as=ss#0,10,10,10))",
    ),
    (
      "flex_column_align_self_self_start_child_rtl__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;fd=c#0,0,100,100(dir=r;bs=c;pos=r;w=10;h=10;as=ss#90,0,10,10)(bs=c;pos=r;w=10;h=10;as=ss#0,10,10,10))",
    ),
    (
      "flex_column_intrinsic_height_measures_child_at_max_width__border_box_ltr",
      "1|M,M|(pos=a;w=300;fd=c#0,0,300,30(pos=r;w=100%;fb=0;xw=200;fg=1;tx=12.12.12#0,0,200,30))",
    ),
    (
      "flex_column_intrinsic_height_measures_child_at_max_width__border_box_rtl",
      "1|M,M|(dir=r;pos=a;w=300;fd=c#0,0,300,30(dir=r;pos=r;w=100%;fb=0;xw=200;fg=1;tx=12.12.12#100,0,200,30))",
    ),
    (
      "flex_column_intrinsic_height_measures_child_at_max_width__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=300;fd=c#0,0,300,30(bs=c;pos=r;w=100%;fb=0;xw=200;fg=1;tx=12.12.12#0,0,200,30))",
    ),
    (
      "flex_column_intrinsic_height_measures_child_at_max_width__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=300;fd=c#0,0,300,30(dir=r;bs=c;pos=r;w=100%;fb=0;xw=200;fg=1;tx=12.12.12#100,0,200,30))",
    ),
    (
      "flex_column_relative_all_sides__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;fd=c#0,0,100,100(pos=r;w=40;it=10;ir=10;ib=10;il=10#10,10,40,0))",
    ),
    (
      "flex_column_relative_all_sides__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;fd=c#0,0,100,100(dir=r;pos=r;w=40;it=10;ir=10;ib=10;il=10#50,10,40,0))",
    ),
    (
      "flex_column_relative_all_sides__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;fd=c#0,0,100,100(bs=c;pos=r;w=40;it=10;ir=10;ib=10;il=10#10,10,40,0))",
    ),
    (
      "flex_column_relative_all_sides__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;fd=c#0,0,100,100(dir=r;bs=c;pos=r;w=40;it=10;ir=10;ib=10;il=10#50,10,40,0))",
    ),
    (
      "flex_column_stretch_margin_x_exceeds_container_width__border_box_ltr", "1|M,M|(pos=a;w=20;h=100;fd=c#0,0,20,100(pos=r;h=20;mr=10;ml=30#30,0,0,20(pos=r;h=20;fb=10;fg=1#0,0,0,20)(pos=r;h=20;fb=10;fg=1#0,0,0,20))(pos=r;h=20;mr=10;ml=30#30,20,0,20)(pos=r;mr=10;ml=30;fw=w#30,40,0,20(pos=r;w=5;h=10#0,0,0,10)(pos=r;w=5;h=10#0,10,0,10)))",
    ),
    (
      "flex_column_stretch_margin_x_exceeds_container_width__border_box_rtl", "1|M,M|(dir=r;pos=a;w=20;h=100;fd=c#0,0,20,100(dir=r;pos=r;h=20;mr=10;ml=30#10,0,0,20(dir=r;pos=r;h=20;fb=10;fg=1#0,0,0,20)(dir=r;pos=r;h=20;fb=10;fg=1#0,0,0,20))(dir=r;pos=r;h=20;mr=10;ml=30#10,20,0,20)(dir=r;pos=r;mr=10;ml=30;fw=w#10,40,0,20(dir=r;pos=r;w=5;h=10#0,0,0,10)(dir=r;pos=r;w=5;h=10#0,10,0,10)))",
    ),
    (
      "flex_column_stretch_margin_x_exceeds_container_width__content_box_ltr", "1|M,M|(bs=c;pos=a;w=20;h=100;fd=c#0,0,20,100(bs=c;pos=r;h=20;mr=10;ml=30#30,0,0,20(bs=c;pos=r;h=20;fb=10;fg=1#0,0,0,20)(bs=c;pos=r;h=20;fb=10;fg=1#0,0,0,20))(bs=c;pos=r;h=20;mr=10;ml=30#30,20,0,20)(bs=c;pos=r;mr=10;ml=30;fw=w#30,40,0,20(bs=c;pos=r;w=5;h=10#0,0,0,10)(bs=c;pos=r;w=5;h=10#0,10,0,10)))",
    ),
    (
      "flex_column_stretch_margin_x_exceeds_container_width__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=20;h=100;fd=c#0,0,20,100(dir=r;bs=c;pos=r;h=20;mr=10;ml=30#10,0,0,20(dir=r;bs=c;pos=r;h=20;fb=10;fg=1#0,0,0,20)(dir=r;bs=c;pos=r;h=20;fb=10;fg=1#0,0,0,20))(dir=r;bs=c;pos=r;h=20;mr=10;ml=30#10,20,0,20)(dir=r;bs=c;pos=r;mr=10;ml=30;fw=w#10,40,0,20(dir=r;bs=c;pos=r;w=5;h=10#0,0,0,10)(dir=r;bs=c;pos=r;w=5;h=10#0,10,0,10)))",
    ),
    (
      "flex_container_baseline_column_reverse__border_box_ltr", "1|M,M|(pos=a;w=200;h=200;ai=b#0,0,200,200(pos=r;w=50;h=100#0,0,50,100)(pos=r;w=60;h=90;fd=cr#50,30,60,90(pos=r;w=60;h=20#0,70,60,20)(pos=r;w=60;h=30#0,40,60,30)))",
    ),
    (
      "flex_container_baseline_column_reverse__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=200;ai=b#0,0,200,200(dir=r;pos=r;w=50;h=100#150,0,50,100)(dir=r;pos=r;w=60;h=90;fd=cr#90,30,60,90(dir=r;pos=r;w=60;h=20#0,70,60,20)(dir=r;pos=r;w=60;h=30#0,40,60,30)))",
    ),
    (
      "flex_container_baseline_column_reverse__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=200;ai=b#0,0,200,200(bs=c;pos=r;w=50;h=100#0,0,50,100)(bs=c;pos=r;w=60;h=90;fd=cr#50,30,60,90(bs=c;pos=r;w=60;h=20#0,70,60,20)(bs=c;pos=r;w=60;h=30#0,40,60,30)))",
    ),
    (
      "flex_container_baseline_column_reverse__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=200;ai=b#0,0,200,200(dir=r;bs=c;pos=r;w=50;h=100#150,0,50,100)(dir=r;bs=c;pos=r;w=60;h=90;fd=cr#90,30,60,90(dir=r;bs=c;pos=r;w=60;h=20#0,70,60,20)(dir=r;bs=c;pos=r;w=60;h=30#0,40,60,30)))",
    ),
    (
      "flex_container_baseline_column_reverse_wrap_reverse__border_box_ltr", "1|M,M|(pos=a;w=300;h=200;ai=b#0,0,300,200(pos=r;w=50;h=150#0,0,50,150)(pos=r;w=120;h=130;ac=fs;fd=cr;fw=wr#50,70,120,130(pos=r;w=40;h=60#80,70,40,60)(pos=r;w=40;h=60#80,10,40,60)(pos=r;w=40;h=50#40,80,40,50)(pos=r;w=40;h=40#40,40,40,40)))",
    ),
    (
      "flex_container_baseline_column_reverse_wrap_reverse__border_box_rtl", "1|M,M|(dir=r;pos=a;w=300;h=200;ai=b#0,0,300,200(dir=r;pos=r;w=50;h=150#250,0,50,150)(dir=r;pos=r;w=120;h=130;ac=fs;fd=cr;fw=wr#130,70,120,130(dir=r;pos=r;w=40;h=60#0,70,40,60)(dir=r;pos=r;w=40;h=60#0,10,40,60)(dir=r;pos=r;w=40;h=50#40,80,40,50)(dir=r;pos=r;w=40;h=40#40,40,40,40)))",
    ),
    (
      "flex_container_baseline_column_reverse_wrap_reverse__content_box_ltr", "1|M,M|(bs=c;pos=a;w=300;h=200;ai=b#0,0,300,200(bs=c;pos=r;w=50;h=150#0,0,50,150)(bs=c;pos=r;w=120;h=130;ac=fs;fd=cr;fw=wr#50,70,120,130(bs=c;pos=r;w=40;h=60#80,70,40,60)(bs=c;pos=r;w=40;h=60#80,10,40,60)(bs=c;pos=r;w=40;h=50#40,80,40,50)(bs=c;pos=r;w=40;h=40#40,40,40,40)))",
    ),
    (
      "flex_container_baseline_column_reverse_wrap_reverse__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=300;h=200;ai=b#0,0,300,200(dir=r;bs=c;pos=r;w=50;h=150#250,0,50,150)(dir=r;bs=c;pos=r;w=120;h=130;ac=fs;fd=cr;fw=wr#130,70,120,130(dir=r;bs=c;pos=r;w=40;h=60#0,70,40,60)(dir=r;bs=c;pos=r;w=40;h=60#0,10,40,60)(dir=r;bs=c;pos=r;w=40;h=50#40,80,40,50)(dir=r;bs=c;pos=r;w=40;h=40#40,40,40,40)))",
    ),
    (
      "flex_container_baseline_wrap_reverse_multiline__border_box_ltr", "1|M,M|(pos=a;w=200;h=200;ai=b#0,0,200,200(pos=r;w=50;h=100#0,0,50,100)(pos=r;w=100;h=120;ai=b;ac=fs;fw=wr#50,20,100,120(pos=r;w=60;h=20#0,100,60,20)(pos=r;w=40;h=40#60,80,40,40)(pos=r;w=60;h=30#0,50,60,30)(pos=r;w=40;h=10#60,70,40,10)))",
    ),
    (
      "flex_container_baseline_wrap_reverse_multiline__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=200;ai=b#0,0,200,200(dir=r;pos=r;w=50;h=100#150,0,50,100)(dir=r;pos=r;w=100;h=120;ai=b;ac=fs;fw=wr#50,20,100,120(dir=r;pos=r;w=60;h=20#40,100,60,20)(dir=r;pos=r;w=40;h=40#0,80,40,40)(dir=r;pos=r;w=60;h=30#40,50,60,30)(dir=r;pos=r;w=40;h=10#0,70,40,10)))",
    ),
    (
      "flex_container_baseline_wrap_reverse_multiline__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=200;ai=b#0,0,200,200(bs=c;pos=r;w=50;h=100#0,0,50,100)(bs=c;pos=r;w=100;h=120;ai=b;ac=fs;fw=wr#50,20,100,120(bs=c;pos=r;w=60;h=20#0,100,60,20)(bs=c;pos=r;w=40;h=40#60,80,40,40)(bs=c;pos=r;w=60;h=30#0,50,60,30)(bs=c;pos=r;w=40;h=10#60,70,40,10)))",
    ),
    (
      "flex_container_baseline_wrap_reverse_multiline__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=200;ai=b#0,0,200,200(dir=r;bs=c;pos=r;w=50;h=100#150,0,50,100)(dir=r;bs=c;pos=r;w=100;h=120;ai=b;ac=fs;fw=wr#50,20,100,120(dir=r;bs=c;pos=r;w=60;h=20#40,100,60,20)(dir=r;bs=c;pos=r;w=40;h=40#0,80,40,40)(dir=r;bs=c;pos=r;w=60;h=30#40,50,60,30)(dir=r;bs=c;pos=r;w=40;h=10#0,70,40,10)))",
    ),
    (
      "flex_container_baseline_wrap_reverse_multiline_column__border_box_ltr", "1|M,M|(pos=a;w=200;h=200;ai=b#0,0,200,200(pos=r;w=50;h=100#0,0,50,100)(pos=r;w=120;h=100;ac=fs;fd=c;fw=wr#50,40,120,100(pos=r;w=40;h=60#80,0,40,60)(pos=r;w=40;h=60#40,0,40,60)(pos=r;w=40;h=60#0,0,40,60)))",
    ),
    (
      "flex_container_baseline_wrap_reverse_multiline_column__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=200;ai=b#0,0,200,200(dir=r;pos=r;w=50;h=100#150,0,50,100)(dir=r;pos=r;w=120;h=100;ac=fs;fd=c;fw=wr#30,40,120,100(dir=r;pos=r;w=40;h=60#0,0,40,60)(dir=r;pos=r;w=40;h=60#40,0,40,60)(dir=r;pos=r;w=40;h=60#80,0,40,60)))",
    ),
    (
      "flex_container_baseline_wrap_reverse_multiline_column__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=200;ai=b#0,0,200,200(bs=c;pos=r;w=50;h=100#0,0,50,100)(bs=c;pos=r;w=120;h=100;ac=fs;fd=c;fw=wr#50,40,120,100(bs=c;pos=r;w=40;h=60#80,0,40,60)(bs=c;pos=r;w=40;h=60#40,0,40,60)(bs=c;pos=r;w=40;h=60#0,0,40,60)))",
    ),
    (
      "flex_container_baseline_wrap_reverse_multiline_column__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=200;ai=b#0,0,200,200(dir=r;bs=c;pos=r;w=50;h=100#150,0,50,100)(dir=r;bs=c;pos=r;w=120;h=100;ac=fs;fd=c;fw=wr#30,40,120,100(dir=r;bs=c;pos=r;w=40;h=60#0,0,40,60)(dir=r;bs=c;pos=r;w=40;h=60#40,0,40,60)(dir=r;bs=c;pos=r;w=40;h=60#80,0,40,60)))",
    ),
    (
      "flex_container_baseline_wrap_reverse_multiline_text__border_box_ltr", "1|M,M|(pos=a;w=300;h=200;ai=b#0,0,300,200(pos=r;w=50;h=100#0,0,50,100)(pos=r;w=100;h=120;ac=fs;fw=wr#50,20,100,120(pos=r;w=60;as=b;tx=2#0,110,60,10)(pos=r;w=40;h=40#60,80,40,40)(pos=r;w=60;h=30#0,50,60,30)(pos=r;w=40;h=10#60,70,40,10)))",
    ),
    (
      "flex_container_baseline_wrap_reverse_multiline_text__border_box_rtl", "1|M,M|(dir=r;pos=a;w=300;h=200;ai=b#0,0,300,200(dir=r;pos=r;w=50;h=100#250,0,50,100)(dir=r;pos=r;w=100;h=120;ac=fs;fw=wr#150,20,100,120(dir=r;pos=r;w=60;as=b;tx=2#40,110,60,10)(dir=r;pos=r;w=40;h=40#0,80,40,40)(dir=r;pos=r;w=60;h=30#40,50,60,30)(dir=r;pos=r;w=40;h=10#0,70,40,10)))",
    ),
    (
      "flex_container_baseline_wrap_reverse_multiline_text__content_box_ltr", "1|M,M|(bs=c;pos=a;w=300;h=200;ai=b#0,0,300,200(bs=c;pos=r;w=50;h=100#0,0,50,100)(bs=c;pos=r;w=100;h=120;ac=fs;fw=wr#50,20,100,120(bs=c;pos=r;w=60;as=b;tx=2#0,110,60,10)(bs=c;pos=r;w=40;h=40#60,80,40,40)(bs=c;pos=r;w=60;h=30#0,50,60,30)(bs=c;pos=r;w=40;h=10#60,70,40,10)))",
    ),
    (
      "flex_container_baseline_wrap_reverse_multiline_text__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=300;h=200;ai=b#0,0,300,200(dir=r;bs=c;pos=r;w=50;h=100#250,0,50,100)(dir=r;bs=c;pos=r;w=100;h=120;ac=fs;fw=wr#150,20,100,120(dir=r;bs=c;pos=r;w=60;as=b;tx=2#40,110,60,10)(dir=r;bs=c;pos=r;w=40;h=40#0,80,40,40)(dir=r;bs=c;pos=r;w=60;h=30#40,50,60,30)(dir=r;bs=c;pos=r;w=40;h=10#0,70,40,10)))",
    ),
    (
      "flex_direction_column__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;fd=c#0,0,100,100(pos=r;h=10#0,0,100,10)(pos=r;h=10#0,10,100,10)(pos=r;h=10#0,20,100,10))",
    ),
    (
      "flex_direction_column__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;fd=c#0,0,100,100(dir=r;pos=r;h=10#0,0,100,10)(dir=r;pos=r;h=10#0,10,100,10)(dir=r;pos=r;h=10#0,20,100,10))",
    ),
    (
      "flex_direction_column__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;fd=c#0,0,100,100(bs=c;pos=r;h=10#0,0,100,10)(bs=c;pos=r;h=10#0,10,100,10)(bs=c;pos=r;h=10#0,20,100,10))",
    ),
    (
      "flex_direction_column__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;fd=c#0,0,100,100(dir=r;bs=c;pos=r;h=10#0,0,100,10)(dir=r;bs=c;pos=r;h=10#0,10,100,10)(dir=r;bs=c;pos=r;h=10#0,20,100,10))",
    ),
    (
      "flex_direction_column_direction_rtl__border_box_ltr", "1|M,M|(dir=r;pos=a;w=100;h=100;fd=c#0,0,100,100(pos=r;w=10#90,0,10,0)(pos=r;w=10#90,0,10,0)(pos=r;w=10#90,0,10,0))",
    ),
    (
      "flex_direction_column_direction_rtl__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;fd=c#0,0,100,100(dir=r;pos=r;w=10#90,0,10,0)(dir=r;pos=r;w=10#90,0,10,0)(dir=r;pos=r;w=10#90,0,10,0))",
    ),
    (
      "flex_direction_column_direction_rtl__content_box_ltr", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;fd=c#0,0,100,100(bs=c;pos=r;w=10#90,0,10,0)(bs=c;pos=r;w=10#90,0,10,0)(bs=c;pos=r;w=10#90,0,10,0))",
    ),
    (
      "flex_direction_column_direction_rtl__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;fd=c#0,0,100,100(dir=r;bs=c;pos=r;w=10#90,0,10,0)(dir=r;bs=c;pos=r;w=10#90,0,10,0)(dir=r;bs=c;pos=r;w=10#90,0,10,0))",
    ),
    (
      "flex_direction_column_no_height__border_box_ltr", "1|M,M|(pos=a;w=100;fd=c#0,0,100,30(pos=r;h=10#0,0,100,10)(pos=r;h=10#0,10,100,10)(pos=r;h=10#0,20,100,10))",
    ),
    (
      "flex_direction_column_no_height__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;fd=c#0,0,100,30(dir=r;pos=r;h=10#0,0,100,10)(dir=r;pos=r;h=10#0,10,100,10)(dir=r;pos=r;h=10#0,20,100,10))",
    ),
    (
      "flex_direction_column_no_height__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;fd=c#0,0,100,30(bs=c;pos=r;h=10#0,0,100,10)(bs=c;pos=r;h=10#0,10,100,10)(bs=c;pos=r;h=10#0,20,100,10))",
    ),
    (
      "flex_direction_column_no_height__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;fd=c#0,0,100,30(dir=r;bs=c;pos=r;h=10#0,0,100,10)(dir=r;bs=c;pos=r;h=10#0,10,100,10)(dir=r;bs=c;pos=r;h=10#0,20,100,10))",
    ),
    (
      "flex_direction_column_reverse__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;fd=cr#0,0,100,100(pos=r;h=10#0,90,100,10)(pos=r;h=10#0,80,100,10)(pos=r;h=10#0,70,100,10))",
    ),
    (
      "flex_direction_column_reverse__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;fd=cr#0,0,100,100(dir=r;pos=r;h=10#0,90,100,10)(dir=r;pos=r;h=10#0,80,100,10)(dir=r;pos=r;h=10#0,70,100,10))",
    ),
    (
      "flex_direction_column_reverse__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;fd=cr#0,0,100,100(bs=c;pos=r;h=10#0,90,100,10)(bs=c;pos=r;h=10#0,80,100,10)(bs=c;pos=r;h=10#0,70,100,10))",
    ),
    (
      "flex_direction_column_reverse__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;fd=cr#0,0,100,100(dir=r;bs=c;pos=r;h=10#0,90,100,10)(dir=r;bs=c;pos=r;h=10#0,80,100,10)(dir=r;bs=c;pos=r;h=10#0,70,100,10))",
    ),
    (
      "flex_direction_column_reverse_direction_rtl__border_box_ltr", "1|M,M|(dir=r;pos=a;w=100;h=100;fd=cr#0,0,100,100(pos=r;w=10#90,100,10,0)(pos=r;w=10#90,100,10,0)(pos=r;w=10#90,100,10,0))",
    ),
    (
      "flex_direction_column_reverse_direction_rtl__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;fd=cr#0,0,100,100(dir=r;pos=r;w=10#90,100,10,0)(dir=r;pos=r;w=10#90,100,10,0)(dir=r;pos=r;w=10#90,100,10,0))",
    ),
    (
      "flex_direction_column_reverse_direction_rtl__content_box_ltr", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;fd=cr#0,0,100,100(bs=c;pos=r;w=10#90,100,10,0)(bs=c;pos=r;w=10#90,100,10,0)(bs=c;pos=r;w=10#90,100,10,0))",
    ),
    (
      "flex_direction_column_reverse_direction_rtl__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;fd=cr#0,0,100,100(dir=r;bs=c;pos=r;w=10#90,100,10,0)(dir=r;bs=c;pos=r;w=10#90,100,10,0)(dir=r;bs=c;pos=r;w=10#90,100,10,0))",
    ),
    (
      "flex_direction_column_reverse_no_height__border_box_ltr", "1|M,M|(pos=a;w=100;fd=cr#0,0,100,30(pos=r;h=10#0,20,100,10)(pos=r;h=10#0,10,100,10)(pos=r;h=10#0,0,100,10))",
    ),
    (
      "flex_direction_column_reverse_no_height__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;fd=cr#0,0,100,30(dir=r;pos=r;h=10#0,20,100,10)(dir=r;pos=r;h=10#0,10,100,10)(dir=r;pos=r;h=10#0,0,100,10))",
    ),
    (
      "flex_direction_column_reverse_no_height__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;fd=cr#0,0,100,30(bs=c;pos=r;h=10#0,20,100,10)(bs=c;pos=r;h=10#0,10,100,10)(bs=c;pos=r;h=10#0,0,100,10))",
    ),
    (
      "flex_direction_column_reverse_no_height__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;fd=cr#0,0,100,30(dir=r;bs=c;pos=r;h=10#0,20,100,10)(dir=r;bs=c;pos=r;h=10#0,10,100,10)(dir=r;bs=c;pos=r;h=10#0,0,100,10))",
    ),
    (
      "flex_direction_row__border_box_ltr", "1|M,M|(pos=a;w=100;h=100#0,0,100,100(pos=r;w=10#0,0,10,100)(pos=r;w=10#10,0,10,100)(pos=r;w=10#20,0,10,100))",
    ),
    (
      "flex_direction_row__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=r;w=10#90,0,10,100)(dir=r;pos=r;w=10#80,0,10,100)(dir=r;pos=r;w=10#70,0,10,100))",
    ),
    (
      "flex_direction_row__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=r;w=10#0,0,10,100)(bs=c;pos=r;w=10#10,0,10,100)(bs=c;pos=r;w=10#20,0,10,100))",
    ),
    (
      "flex_direction_row__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=r;w=10#90,0,10,100)(dir=r;bs=c;pos=r;w=10#80,0,10,100)(dir=r;bs=c;pos=r;w=10#70,0,10,100))",
    ),
    (
      "flex_direction_row_direction_rtl__border_box_ltr", "1|M,M|(dir=r;pos=a;w=100;h=100#0,0,100,100(pos=r;w=10#90,0,10,100)(pos=r;w=10#80,0,10,100)(pos=r;w=10#70,0,10,100))",
    ),
    (
      "flex_direction_row_direction_rtl__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=r;w=10#90,0,10,100)(dir=r;pos=r;w=10#80,0,10,100)(dir=r;pos=r;w=10#70,0,10,100))",
    ),
    (
      "flex_direction_row_direction_rtl__content_box_ltr", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=r;w=10#90,0,10,100)(bs=c;pos=r;w=10#80,0,10,100)(bs=c;pos=r;w=10#70,0,10,100))",
    ),
    (
      "flex_direction_row_direction_rtl__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=r;w=10#90,0,10,100)(dir=r;bs=c;pos=r;w=10#80,0,10,100)(dir=r;bs=c;pos=r;w=10#70,0,10,100))",
    ),
    (
      "flex_direction_row_no_width__border_box_ltr", "1|M,M|(pos=a;h=100#0,0,30,100(pos=r;w=10#0,0,10,100)(pos=r;w=10#10,0,10,100)(pos=r;w=10#20,0,10,100))",
    ),
    (
      "flex_direction_row_no_width__border_box_rtl", "1|M,M|(dir=r;pos=a;h=100#0,0,30,100(dir=r;pos=r;w=10#20,0,10,100)(dir=r;pos=r;w=10#10,0,10,100)(dir=r;pos=r;w=10#0,0,10,100))",
    ),
    (
      "flex_direction_row_no_width__content_box_ltr", "1|M,M|(bs=c;pos=a;h=100#0,0,30,100(bs=c;pos=r;w=10#0,0,10,100)(bs=c;pos=r;w=10#10,0,10,100)(bs=c;pos=r;w=10#20,0,10,100))",
    ),
    (
      "flex_direction_row_no_width__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;h=100#0,0,30,100(dir=r;bs=c;pos=r;w=10#20,0,10,100)(dir=r;bs=c;pos=r;w=10#10,0,10,100)(dir=r;bs=c;pos=r;w=10#0,0,10,100))",
    ),
    (
      "flex_direction_row_reverse__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;fd=rr#0,0,100,100(pos=r;w=10#90,0,10,100)(pos=r;w=10#80,0,10,100)(pos=r;w=10#70,0,10,100))",
    ),
    (
      "flex_direction_row_reverse__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;fd=rr#0,0,100,100(dir=r;pos=r;w=10#0,0,10,100)(dir=r;pos=r;w=10#10,0,10,100)(dir=r;pos=r;w=10#20,0,10,100))",
    ),
    (
      "flex_direction_row_reverse__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;fd=rr#0,0,100,100(bs=c;pos=r;w=10#90,0,10,100)(bs=c;pos=r;w=10#80,0,10,100)(bs=c;pos=r;w=10#70,0,10,100))",
    ),
    (
      "flex_direction_row_reverse__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;fd=rr#0,0,100,100(dir=r;bs=c;pos=r;w=10#0,0,10,100)(dir=r;bs=c;pos=r;w=10#10,0,10,100)(dir=r;bs=c;pos=r;w=10#20,0,10,100))",
    ),
    (
      "flex_direction_row_reverse_direction_rtl__border_box_ltr", "1|M,M|(dir=r;pos=a;w=100;h=100;fd=rr#0,0,100,100(pos=r;w=10#0,0,10,100)(pos=r;w=10#10,0,10,100)(pos=r;w=10#20,0,10,100))",
    ),
    (
      "flex_direction_row_reverse_direction_rtl__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;fd=rr#0,0,100,100(dir=r;pos=r;w=10#0,0,10,100)(dir=r;pos=r;w=10#10,0,10,100)(dir=r;pos=r;w=10#20,0,10,100))",
    ),
    (
      "flex_direction_row_reverse_direction_rtl__content_box_ltr", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;fd=rr#0,0,100,100(bs=c;pos=r;w=10#0,0,10,100)(bs=c;pos=r;w=10#10,0,10,100)(bs=c;pos=r;w=10#20,0,10,100))",
    ),
    (
      "flex_direction_row_reverse_direction_rtl__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;fd=rr#0,0,100,100(dir=r;bs=c;pos=r;w=10#0,0,10,100)(dir=r;bs=c;pos=r;w=10#10,0,10,100)(dir=r;bs=c;pos=r;w=10#20,0,10,100))",
    ),
    (
      "flex_grow_0_min_size__border_box_ltr", "1|M,M|(pos=a;w=400;h=100;bt=1;br=1;bb=1;bl=1#0,0,400,100(pos=r;fb=0%;fs=0;tx=3#1,1,30,98)(pos=r;fb=0%;fs=0;tx=3#31,1,30,98)(pos=r;fb=0%;fs=0;tx=5#61,1,50,98)(pos=r;fb=0%;fs=0;tx=4#111,1,40,98))",
    ),
    (
      "flex_grow_0_min_size__border_box_rtl", "1|M,M|(dir=r;pos=a;w=400;h=100;bt=1;br=1;bb=1;bl=1#0,0,400,100(dir=r;pos=r;fb=0%;fs=0;tx=3#369,1,30,98)(dir=r;pos=r;fb=0%;fs=0;tx=3#339,1,30,98)(dir=r;pos=r;fb=0%;fs=0;tx=5#289,1,50,98)(dir=r;pos=r;fb=0%;fs=0;tx=4#249,1,40,98))",
    ),
    (
      "flex_grow_0_min_size__content_box_ltr", "1|M,M|(bs=c;pos=a;w=400;h=100;bt=1;br=1;bb=1;bl=1#0,0,402,102(bs=c;pos=r;fb=0%;fs=0;tx=3#1,1,30,100)(bs=c;pos=r;fb=0%;fs=0;tx=3#31,1,30,100)(bs=c;pos=r;fb=0%;fs=0;tx=5#61,1,50,100)(bs=c;pos=r;fb=0%;fs=0;tx=4#111,1,40,100))",
    ),
    (
      "flex_grow_0_min_size__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=400;h=100;bt=1;br=1;bb=1;bl=1#0,0,402,102(dir=r;bs=c;pos=r;fb=0%;fs=0;tx=3#371,1,30,100)(dir=r;bs=c;pos=r;fb=0%;fs=0;tx=3#341,1,30,100)(dir=r;bs=c;pos=r;fb=0%;fs=0;tx=5#291,1,50,100)(dir=r;bs=c;pos=r;fb=0%;fs=0;tx=4#251,1,40,100))",
    ),
    (
      "flex_grow_child__border_box_ltr", "1|M,M|(pos=a#0,0,0,100(pos=r;h=100;fb=0;fg=1#0,0,0,100))",
    ),
    (
      "flex_grow_child__border_box_rtl", "1|M,M|(dir=r;pos=a#0,0,0,100(dir=r;pos=r;h=100;fb=0;fg=1#0,0,0,100))",
    ),
    (
      "flex_grow_child__content_box_ltr", "1|M,M|(bs=c;pos=a#0,0,0,100(bs=c;pos=r;h=100;fb=0;fg=1#0,0,0,100))",
    ),
    (
      "flex_grow_child__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a#0,0,0,100(dir=r;bs=c;pos=r;h=100;fb=0;fg=1#0,0,0,100))",
    ),
    (
      "flex_grow_flex_basis_percent_min_max__border_box_ltr", "1|M,M|(pos=a;w=120#0,0,120,20(pos=r;h=20;fb=0;mw=60;fg=1;fs=0#0,0,100,20)(pos=r;w=20;h=20;fb=50%;xw=20;fg=1;fs=0#100,0,20,20))",
    ),
    (
      "flex_grow_flex_basis_percent_min_max__border_box_rtl", "1|M,M|(dir=r;pos=a;w=120#0,0,120,20(dir=r;pos=r;h=20;fb=0;mw=60;fg=1;fs=0#20,0,100,20)(dir=r;pos=r;w=20;h=20;fb=50%;xw=20;fg=1;fs=0#0,0,20,20))",
    ),
    (
      "flex_grow_flex_basis_percent_min_max__content_box_ltr", "1|M,M|(bs=c;pos=a;w=120#0,0,120,20(bs=c;pos=r;h=20;fb=0;mw=60;fg=1;fs=0#0,0,100,20)(bs=c;pos=r;w=20;h=20;fb=50%;xw=20;fg=1;fs=0#100,0,20,20))",
    ),
    (
      "flex_grow_flex_basis_percent_min_max__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=120#0,0,120,20(dir=r;bs=c;pos=r;h=20;fb=0;mw=60;fg=1;fs=0#20,0,100,20)(dir=r;bs=c;pos=r;w=20;h=20;fb=50%;xw=20;fg=1;fs=0#0,0,20,20))",
    ),
    (
      "flex_grow_flex_shrink_negative_margin_intrinsic_column__border_box_ltr", "1|M,M|(pos=a;w=300;fd=c#0,0,300,76(pos=r;w=100;h=100;mt=-24;fg=1#0,-24,100,100))",
    ),
    (
      "flex_grow_flex_shrink_negative_margin_intrinsic_column__border_box_rtl", "1|M,M|(dir=r;pos=a;w=300;fd=c#0,0,300,76(dir=r;pos=r;w=100;h=100;mt=-24;fg=1#200,-24,100,100))",
    ),
    (
      "flex_grow_flex_shrink_negative_margin_intrinsic_column__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=300;fd=c#0,0,300,76(bs=c;pos=r;w=100;h=100;mt=-24;fg=1#0,-24,100,100))",
    ),
    (
      "flex_grow_flex_shrink_negative_margin_intrinsic_column__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=300;fd=c#0,0,300,76(dir=r;bs=c;pos=r;w=100;h=100;mt=-24;fg=1#200,-24,100,100))",
    ),
    (
      "flex_grow_height_maximized__border_box_ltr", "1|M,M|(pos=a;w=100;h=500;fd=c#0,0,100,500(pos=r;mh=100;xh=500;fd=c;fg=1#0,0,100,500(pos=r;fb=200;fg=1#0,0,100,400)(pos=r;h=100#0,400,100,100)))",
    ),
    (
      "flex_grow_height_maximized__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=500;fd=c#0,0,100,500(dir=r;pos=r;mh=100;xh=500;fd=c;fg=1#0,0,100,500(dir=r;pos=r;fb=200;fg=1#0,0,100,400)(dir=r;pos=r;h=100#0,400,100,100)))",
    ),
    (
      "flex_grow_height_maximized__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=500;fd=c#0,0,100,500(bs=c;pos=r;mh=100;xh=500;fd=c;fg=1#0,0,100,500(bs=c;pos=r;fb=200;fg=1#0,0,100,400)(bs=c;pos=r;h=100#0,400,100,100)))",
    ),
    (
      "flex_grow_height_maximized__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=500;fd=c#0,0,100,500(dir=r;bs=c;pos=r;mh=100;xh=500;fd=c;fg=1#0,0,100,500(dir=r;bs=c;pos=r;fb=200;fg=1#0,0,100,400)(dir=r;bs=c;pos=r;h=100#0,400,100,100)))",
    ),
    (
      "flex_grow_in_at_most_container__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;ai=fs#0,0,100,100(pos=r#0,0,0,0(pos=r;fb=0;fg=1#0,0,0,0)))",
    ),
    (
      "flex_grow_in_at_most_container__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;ai=fs#0,0,100,100(dir=r;pos=r#100,0,0,0(dir=r;pos=r;fb=0;fg=1#0,0,0,0)))",
    ),
    (
      "flex_grow_in_at_most_container__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;ai=fs#0,0,100,100(bs=c;pos=r#0,0,0,0(bs=c;pos=r;fb=0;fg=1#0,0,0,0)))",
    ),
    (
      "flex_grow_in_at_most_container__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;ai=fs#0,0,100,100(dir=r;bs=c;pos=r#100,0,0,0(dir=r;bs=c;pos=r;fb=0;fg=1#0,0,0,0)))",
    ),
    (
      "flex_grow_less_than_factor_one__border_box_ltr", "1|M,M|(pos=a;w=500;h=200#0,0,500,200(pos=r;fb=40;fg=0.2;fs=0#0,0,132,200)(pos=r;fg=0.2;fs=0#132,0,92,200)(pos=r;fg=0.4;fs=0#224,0,184,200))",
    ),
    (
      "flex_grow_less_than_factor_one__border_box_rtl", "1|M,M|(dir=r;pos=a;w=500;h=200#0,0,500,200(dir=r;pos=r;fb=40;fg=0.2;fs=0#368,0,132,200)(dir=r;pos=r;fg=0.2;fs=0#276,0,92,200)(dir=r;pos=r;fg=0.4;fs=0#92,0,184,200))",
    ),
    (
      "flex_grow_less_than_factor_one__content_box_ltr", "1|M,M|(bs=c;pos=a;w=500;h=200#0,0,500,200(bs=c;pos=r;fb=40;fg=0.2;fs=0#0,0,132,200)(bs=c;pos=r;fg=0.2;fs=0#132,0,92,200)(bs=c;pos=r;fg=0.4;fs=0#224,0,184,200))",
    ),
    (
      "flex_grow_less_than_factor_one__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=500;h=200#0,0,500,200(dir=r;bs=c;pos=r;fb=40;fg=0.2;fs=0#368,0,132,200)(dir=r;bs=c;pos=r;fg=0.2;fs=0#276,0,92,200)(dir=r;bs=c;pos=r;fg=0.4;fs=0#92,0,184,200))",
    ),
    (
      "flex_grow_negative_margin_intrinsic_column__border_box_ltr", "1|M,M|(pos=a;w=300;fd=c#0,0,300,76(pos=r;w=100;h=100;mt=-24;fg=1;fs=0#0,-24,100,100))",
    ),
    (
      "flex_grow_negative_margin_intrinsic_column__border_box_rtl", "1|M,M|(dir=r;pos=a;w=300;fd=c#0,0,300,76(dir=r;pos=r;w=100;h=100;mt=-24;fg=1;fs=0#200,-24,100,100))",
    ),
    (
      "flex_grow_negative_margin_intrinsic_column__content_box_ltr", "1|M,M|(bs=c;pos=a;w=300;fd=c#0,0,300,76(bs=c;pos=r;w=100;h=100;mt=-24;fg=1;fs=0#0,-24,100,100))",
    ),
    (
      "flex_grow_negative_margin_intrinsic_column__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=300;fd=c#0,0,300,76(dir=r;bs=c;pos=r;w=100;h=100;mt=-24;fg=1;fs=0#200,-24,100,100))",
    ),
    (
      "flex_grow_padding_auto_size_column__border_box_ltr", "1|M,M|(pos=a;pt=100;pr=100;pb=100;pl=100;fd=c#0,0,250,220(pos=r;w=50;h=10;fg=1#100,100,50,10)(pos=r;w=50;h=10#100,110,50,10))",
    ),
    (
      "flex_grow_padding_auto_size_column__border_box_rtl", "1|M,M|(dir=r;pos=a;pt=100;pr=100;pb=100;pl=100;fd=c#0,0,250,220(dir=r;pos=r;w=50;h=10;fg=1#100,100,50,10)(dir=r;pos=r;w=50;h=10#100,110,50,10))",
    ),
    (
      "flex_grow_padding_auto_size_column__content_box_ltr", "1|M,M|(bs=c;pos=a;pt=100;pr=100;pb=100;pl=100;fd=c#0,0,250,220(bs=c;pos=r;w=50;h=10;fg=1#100,100,50,10)(bs=c;pos=r;w=50;h=10#100,110,50,10))",
    ),
    (
      "flex_grow_padding_auto_size_column__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;pt=100;pr=100;pb=100;pl=100;fd=c#0,0,250,220(dir=r;bs=c;pos=r;w=50;h=10;fg=1#100,100,50,10)(dir=r;bs=c;pos=r;w=50;h=10#100,110,50,10))",
    ),
    (
      "flex_grow_padding_auto_size_row__border_box_ltr", "1|M,M|(pos=a;pt=100;pr=100;pb=100;pl=100#0,0,220,250(pos=r;w=10;h=50;fg=1#100,100,10,50)(pos=r;w=10;h=50#110,100,10,50))",
    ),
    (
      "flex_grow_padding_auto_size_row__border_box_rtl", "1|M,M|(dir=r;pos=a;pt=100;pr=100;pb=100;pl=100#0,0,220,250(dir=r;pos=r;w=10;h=50;fg=1#110,100,10,50)(dir=r;pos=r;w=10;h=50#100,100,10,50))",
    ),
    (
      "flex_grow_padding_auto_size_row__content_box_ltr", "1|M,M|(bs=c;pos=a;pt=100;pr=100;pb=100;pl=100#0,0,220,250(bs=c;pos=r;w=10;h=50;fg=1#100,100,10,50)(bs=c;pos=r;w=10;h=50#110,100,10,50))",
    ),
    (
      "flex_grow_padding_auto_size_row__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;pt=100;pr=100;pb=100;pl=100#0,0,220,250(dir=r;bs=c;pos=r;w=10;h=50;fg=1#110,100,10,50)(dir=r;bs=c;pos=r;w=10;h=50#100,100,10,50))",
    ),
    (
      "flex_grow_root_minimized__border_box_ltr", "1|M,M|(pos=a;w=100;mh=100;xh=500;fd=c#0,0,100,300(pos=r;mh=100;xh=500;fd=c;fg=1#0,0,100,300(pos=r;fb=200;fg=1#0,0,100,200)(pos=r;h=100#0,200,100,100)))",
    ),
    (
      "flex_grow_root_minimized__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;mh=100;xh=500;fd=c#0,0,100,300(dir=r;pos=r;mh=100;xh=500;fd=c;fg=1#0,0,100,300(dir=r;pos=r;fb=200;fg=1#0,0,100,200)(dir=r;pos=r;h=100#0,200,100,100)))",
    ),
    (
      "flex_grow_root_minimized__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;mh=100;xh=500;fd=c#0,0,100,300(bs=c;pos=r;mh=100;xh=500;fd=c;fg=1#0,0,100,300(bs=c;pos=r;fb=200;fg=1#0,0,100,200)(bs=c;pos=r;h=100#0,200,100,100)))",
    ),
    (
      "flex_grow_root_minimized__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;mh=100;xh=500;fd=c#0,0,100,300(dir=r;bs=c;pos=r;mh=100;xh=500;fd=c;fg=1#0,0,100,300(dir=r;bs=c;pos=r;fb=200;fg=1#0,0,100,200)(dir=r;bs=c;pos=r;h=100#0,200,100,100)))",
    ),
    (
      "flex_grow_shrink_at_most__border_box_ltr", "1|M,M|(pos=a;w=100;h=100#0,0,100,100(pos=r#0,0,0,100(pos=r;fg=1#0,0,0,100)))",
    ),
    (
      "flex_grow_shrink_at_most__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=r#100,0,0,100(dir=r;pos=r;fg=1#0,0,0,100)))",
    ),
    (
      "flex_grow_shrink_at_most__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=r#0,0,0,100(bs=c;pos=r;fg=1#0,0,0,100)))",
    ),
    (
      "flex_grow_shrink_at_most__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=r#100,0,0,100(dir=r;bs=c;pos=r;fg=1#0,0,0,100)))",
    ),
    (
      "flex_grow_to_min__border_box_ltr", "1|M,M|(pos=a;w=100;mh=100;xh=500;fd=c#0,0,100,100(pos=r;fg=1#0,0,100,50)(pos=r;h=50#0,50,100,50))",
    ),
    (
      "flex_grow_to_min__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;mh=100;xh=500;fd=c#0,0,100,100(dir=r;pos=r;fg=1#0,0,100,50)(dir=r;pos=r;h=50#0,50,100,50))",
    ),
    (
      "flex_grow_to_min__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;mh=100;xh=500;fd=c#0,0,100,100(bs=c;pos=r;fg=1#0,0,100,50)(bs=c;pos=r;h=50#0,50,100,50))",
    ),
    (
      "flex_grow_to_min__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;mh=100;xh=500;fd=c#0,0,100,100(dir=r;bs=c;pos=r;fg=1#0,0,100,50)(dir=r;bs=c;pos=r;h=50#0,50,100,50))",
    ),
    (
      "flex_grow_within_constrained_max_column__border_box_ltr", "1|M,M|(pos=a;w=100;xh=100;fd=c#0,0,100,100(pos=r;fb=100#0,0,100,67)(pos=r;h=50#0,67,100,33))",
    ),
    (
      "flex_grow_within_constrained_max_column__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;xh=100;fd=c#0,0,100,100(dir=r;pos=r;fb=100#0,0,100,67)(dir=r;pos=r;h=50#0,67,100,33))",
    ),
    (
      "flex_grow_within_constrained_max_column__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;xh=100;fd=c#0,0,100,100(bs=c;pos=r;fb=100#0,0,100,67)(bs=c;pos=r;h=50#0,67,100,33))",
    ),
    (
      "flex_grow_within_constrained_max_column__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;xh=100;fd=c#0,0,100,100(dir=r;bs=c;pos=r;fb=100#0,0,100,67)(dir=r;bs=c;pos=r;h=50#0,67,100,33))",
    ),
    (
      "flex_grow_within_constrained_max_row__border_box_ltr", "1|M,M|(pos=a;w=200;fd=c#0,0,200,100(pos=r;h=100;xw=100#0,0,100,100(pos=r;fb=100#0,0,67,100)(pos=r;w=50#67,0,33,100)))",
    ),
    (
      "flex_grow_within_constrained_max_row__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;fd=c#0,0,200,100(dir=r;pos=r;h=100;xw=100#100,0,100,100(dir=r;pos=r;fb=100#33,0,67,100)(dir=r;pos=r;w=50#0,0,33,100)))",
    ),
    (
      "flex_grow_within_constrained_max_row__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;fd=c#0,0,200,100(bs=c;pos=r;h=100;xw=100#0,0,100,100(bs=c;pos=r;fb=100#0,0,67,100)(bs=c;pos=r;w=50#67,0,33,100)))",
    ),
    (
      "flex_grow_within_constrained_max_row__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;fd=c#0,0,200,100(dir=r;bs=c;pos=r;h=100;xw=100#100,0,100,100(dir=r;bs=c;pos=r;fb=100#33,0,67,100)(dir=r;bs=c;pos=r;w=50#0,0,33,100)))",
    ),
    (
      "flex_grow_within_constrained_max_width__border_box_ltr", "1|M,M|(pos=a;w=200;h=100;fd=c#0,0,200,100(pos=r;xw=300#0,0,200,20(pos=r;h=20;fg=1#0,0,200,20)))",
    ),
    (
      "flex_grow_within_constrained_max_width__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=100;fd=c#0,0,200,100(dir=r;pos=r;xw=300#0,0,200,20(dir=r;pos=r;h=20;fg=1#0,0,200,20)))",
    ),
    (
      "flex_grow_within_constrained_max_width__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=100;fd=c#0,0,200,100(bs=c;pos=r;xw=300#0,0,200,20(bs=c;pos=r;h=20;fg=1#0,0,200,20)))",
    ),
    (
      "flex_grow_within_constrained_max_width__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=100;fd=c#0,0,200,100(dir=r;bs=c;pos=r;xw=300#0,0,200,20(dir=r;bs=c;pos=r;h=20;fg=1#0,0,200,20)))",
    ),
    (
      "flex_grow_within_constrained_min_column__border_box_ltr", "1|M,M|(pos=a;mh=100;fd=c#0,0,0,100(pos=r;fg=1#0,0,0,50)(pos=r;h=50#0,50,0,50))",
    ),
    (
      "flex_grow_within_constrained_min_column__border_box_rtl", "1|M,M|(dir=r;pos=a;mh=100;fd=c#0,0,0,100(dir=r;pos=r;fg=1#0,0,0,50)(dir=r;pos=r;h=50#0,50,0,50))",
    ),
    (
      "flex_grow_within_constrained_min_column__content_box_ltr", "1|M,M|(bs=c;pos=a;mh=100;fd=c#0,0,0,100(bs=c;pos=r;fg=1#0,0,0,50)(bs=c;pos=r;h=50#0,50,0,50))",
    ),
    (
      "flex_grow_within_constrained_min_column__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;mh=100;fd=c#0,0,0,100(dir=r;bs=c;pos=r;fg=1#0,0,0,50)(dir=r;bs=c;pos=r;h=50#0,50,0,50))",
    ),
    (
      "flex_grow_within_constrained_min_max_column__border_box_ltr", "1|M,M|(pos=a;mh=100;xh=200;fd=c#0,0,0,100(pos=r;fg=1#0,0,0,50)(pos=r;h=50#0,50,0,50))",
    ),
    (
      "flex_grow_within_constrained_min_max_column__border_box_rtl", "1|M,M|(dir=r;pos=a;mh=100;xh=200;fd=c#0,0,0,100(dir=r;pos=r;fg=1#0,0,0,50)(dir=r;pos=r;h=50#0,50,0,50))",
    ),
    (
      "flex_grow_within_constrained_min_max_column__content_box_ltr", "1|M,M|(bs=c;pos=a;mh=100;xh=200;fd=c#0,0,0,100(bs=c;pos=r;fg=1#0,0,0,50)(bs=c;pos=r;h=50#0,50,0,50))",
    ),
    (
      "flex_grow_within_constrained_min_max_column__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;mh=100;xh=200;fd=c#0,0,0,100(dir=r;bs=c;pos=r;fg=1#0,0,0,50)(dir=r;bs=c;pos=r;h=50#0,50,0,50))",
    ),
    (
      "flex_grow_within_constrained_min_row__border_box_ltr", "1|M,M|(pos=a;h=100;mw=100#0,0,100,100(pos=r;fg=1#0,0,50,100)(pos=r;w=50#50,0,50,100))",
    ),
    (
      "flex_grow_within_constrained_min_row__border_box_rtl", "1|M,M|(dir=r;pos=a;h=100;mw=100#0,0,100,100(dir=r;pos=r;fg=1#50,0,50,100)(dir=r;pos=r;w=50#0,0,50,100))",
    ),
    (
      "flex_grow_within_constrained_min_row__content_box_ltr", "1|M,M|(bs=c;pos=a;h=100;mw=100#0,0,100,100(bs=c;pos=r;fg=1#0,0,50,100)(bs=c;pos=r;w=50#50,0,50,100))",
    ),
    (
      "flex_grow_within_constrained_min_row__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;h=100;mw=100#0,0,100,100(dir=r;bs=c;pos=r;fg=1#50,0,50,100)(dir=r;bs=c;pos=r;w=50#0,0,50,100))",
    ),
    (
      "flex_grow_within_max_width__border_box_ltr", "1|M,M|(pos=a;w=200;h=100;fd=c#0,0,200,100(pos=r;xw=100#0,0,100,20(pos=r;h=20;fg=1#0,0,100,20)))",
    ),
    (
      "flex_grow_within_max_width__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=100;fd=c#0,0,200,100(dir=r;pos=r;xw=100#100,0,100,20(dir=r;pos=r;h=20;fg=1#0,0,100,20)))",
    ),
    (
      "flex_grow_within_max_width__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=100;fd=c#0,0,200,100(bs=c;pos=r;xw=100#0,0,100,20(bs=c;pos=r;h=20;fg=1#0,0,100,20)))",
    ),
    (
      "flex_grow_within_max_width__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=100;fd=c#0,0,200,100(dir=r;bs=c;pos=r;xw=100#100,0,100,20(dir=r;bs=c;pos=r;h=20;fg=1#0,0,100,20)))",
    ),
    (
      "flex_intrinsic_fractional_grow_keeps_full_contribution__border_box_ltr", "1|M,M|(pos=a;w=mx;h=100#0,0,200,100(pos=r;w=200;fb=0;fg=0.5#0,0,100,100))",
    ),
    (
      "flex_intrinsic_fractional_grow_keeps_full_contribution__border_box_rtl", "1|M,M|(dir=r;pos=a;w=mx;h=100#0,0,200,100(dir=r;pos=r;w=200;fb=0;fg=0.5#100,0,100,100))",
    ),
    (
      "flex_intrinsic_fractional_grow_keeps_full_contribution__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=mx;h=100#0,0,200,100(bs=c;pos=r;w=200;fb=0;fg=0.5#0,0,100,100))",
    ),
    (
      "flex_intrinsic_fractional_grow_keeps_full_contribution__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=mx;h=100#0,0,200,100(dir=r;bs=c;pos=r;w=200;fb=0;fg=0.5#100,0,100,100))",
    ),
    (
      "flex_intrinsic_min_width_floors_item_contribution__border_box_ltr", "1|M,M|(pos=a;w=mx;h=100#0,0,50,100(pos=r;w=200;fb=0;mw=50#0,0,50,100))",
    ),
    (
      "flex_intrinsic_min_width_floors_item_contribution__border_box_rtl", "1|M,M|(dir=r;pos=a;w=mx;h=100#0,0,50,100(dir=r;pos=r;w=200;fb=0;mw=50#0,0,50,100))",
    ),
    (
      "flex_intrinsic_min_width_floors_item_contribution__content_box_ltr", "1|M,M|(bs=c;pos=a;w=mx;h=100#0,0,50,100(bs=c;pos=r;w=200;fb=0;mw=50#0,0,50,100))",
    ),
    (
      "flex_intrinsic_min_width_floors_item_contribution__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=mx;h=100#0,0,50,100(dir=r;bs=c;pos=r;w=200;fb=0;mw=50#0,0,50,100))",
    ),
    (
      "flex_intrinsic_zero_grow_ignores_content_fraction__border_box_ltr", "1|M,M|(pos=a;w=mx;h=100#0,0,0,100(pos=r;w=200;fb=0#0,0,0,100))",
    ),
    (
      "flex_intrinsic_zero_grow_ignores_content_fraction__border_box_rtl", "1|M,M|(dir=r;pos=a;w=mx;h=100#0,0,0,100(dir=r;pos=r;w=200;fb=0#0,0,0,100))",
    ),
    (
      "flex_intrinsic_zero_grow_ignores_content_fraction__content_box_ltr", "1|M,M|(bs=c;pos=a;w=mx;h=100#0,0,0,100(bs=c;pos=r;w=200;fb=0#0,0,0,100))",
    ),
    (
      "flex_intrinsic_zero_grow_ignores_content_fraction__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=mx;h=100#0,0,0,100(dir=r;bs=c;pos=r;w=200;fb=0#0,0,0,100))",
    ),
    (
      "flex_intrinsic_zero_grow_wrap_floors_by_content_contribution__border_box_ltr",
      "1|M,M|(pos=a;w=mx;h=100;fw=w#0,0,200,100(pos=r;w=200;fb=0#0,0,0,100))",
    ),
    (
      "flex_intrinsic_zero_grow_wrap_floors_by_content_contribution__border_box_rtl",
      "1|M,M|(dir=r;pos=a;w=mx;h=100;fw=w#0,0,200,100(dir=r;pos=r;w=200;fb=0#200,0,0,100))",
    ),
    (
      "flex_intrinsic_zero_grow_wrap_floors_by_content_contribution__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=mx;h=100;fw=w#0,0,200,100(bs=c;pos=r;w=200;fb=0#0,0,0,100))",
    ),
    (
      "flex_intrinsic_zero_grow_wrap_floors_by_content_contribution__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=mx;h=100;fw=w#0,0,200,100(dir=r;bs=c;pos=r;w=200;fb=0#200,0,0,100))",
    ),
    (
      "flex_intrinsic_zero_grow_wrap_multiple_items__border_box_ltr", "1|M,M|(pos=a;w=mx;h=100;fw=w#0,0,200,100(pos=r;w=200;fb=0#0,0,0,100)(pos=r;w=60;fb=0;mw=20#0,0,20,100))",
    ),
    (
      "flex_intrinsic_zero_grow_wrap_multiple_items__border_box_rtl", "1|M,M|(dir=r;pos=a;w=mx;h=100;fw=w#0,0,200,100(dir=r;pos=r;w=200;fb=0#200,0,0,100)(dir=r;pos=r;w=60;fb=0;mw=20#180,0,20,100))",
    ),
    (
      "flex_intrinsic_zero_grow_wrap_multiple_items__content_box_ltr", "1|M,M|(bs=c;pos=a;w=mx;h=100;fw=w#0,0,200,100(bs=c;pos=r;w=200;fb=0#0,0,0,100)(bs=c;pos=r;w=60;fb=0;mw=20#0,0,20,100))",
    ),
    (
      "flex_intrinsic_zero_grow_wrap_multiple_items__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=mx;h=100;fw=w#0,0,200,100(dir=r;bs=c;pos=r;w=200;fb=0#200,0,0,100)(dir=r;bs=c;pos=r;w=60;fb=0;mw=20#180,0,20,100))",
    ),
    (
      "flex_item_height_stretch__border_box_ltr", "1|M,M|(pos=a;w=120;h=60;ai=fs#0,0,120,60(pos=r;w=40;h=st;tx=2.2#0,0,40,60)(pos=r;w=40;h=st;mt=5;mr=0;mb=10;ml=0;tx=2.2#40,5,40,45))",
    ),
    (
      "flex_item_height_stretch__border_box_rtl", "1|M,M|(dir=r;pos=a;w=120;h=60;ai=fs#0,0,120,60(dir=r;pos=r;w=40;h=st;tx=2.2#80,0,40,60)(dir=r;pos=r;w=40;h=st;mt=5;mr=0;mb=10;ml=0;tx=2.2#40,5,40,45))",
    ),
    (
      "flex_item_height_stretch__content_box_ltr", "1|M,M|(bs=c;pos=a;w=120;h=60;ai=fs#0,0,120,60(bs=c;pos=r;w=40;h=st;tx=2.2#0,0,40,60)(bs=c;pos=r;w=40;h=st;mt=5;mr=0;mb=10;ml=0;tx=2.2#40,5,40,45))",
    ),
    (
      "flex_item_height_stretch__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=120;h=60;ai=fs#0,0,120,60(dir=r;bs=c;pos=r;w=40;h=st;tx=2.2#80,0,40,60)(dir=r;bs=c;pos=r;w=40;h=st;mt=5;mr=0;mb=10;ml=0;tx=2.2#40,5,40,45))",
    ),
    (
      "flex_item_width_keywords__border_box_ltr", "1|M,M|(pos=a;w=200;ai=fs#0,0,200,20(pos=r;w=mn;tx=2.2#0,0,20,20)(pos=r;w=mx;tx=2.2#20,0,40,10)(pos=r;w=fc;tx=2.2#60,0,40,10))",
    ),
    (
      "flex_item_width_keywords__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;ai=fs#0,0,200,20(dir=r;pos=r;w=mn;tx=2.2#180,0,20,20)(dir=r;pos=r;w=mx;tx=2.2#140,0,40,10)(dir=r;pos=r;w=fc;tx=2.2#100,0,40,10))",
    ),
    (
      "flex_item_width_keywords__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;ai=fs#0,0,200,20(bs=c;pos=r;w=mn;tx=2.2#0,0,20,20)(bs=c;pos=r;w=mx;tx=2.2#20,0,40,10)(bs=c;pos=r;w=fc;tx=2.2#60,0,40,10))",
    ),
    (
      "flex_item_width_keywords__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;ai=fs#0,0,200,20(dir=r;bs=c;pos=r;w=mn;tx=2.2#180,0,20,20)(dir=r;bs=c;pos=r;w=mx;tx=2.2#140,0,40,10)(dir=r;bs=c;pos=r;w=fc;tx=2.2#100,0,40,10))",
    ),
    (
      "flex_item_width_stretch__border_box_ltr", "1|M,M|(pos=a;w=150#0,0,150,10(pos=r;w=st;tx=2.2#0,0,120,10)(pos=r;w=30;fs=0#120,0,30,10))",
    ),
    (
      "flex_item_width_stretch__border_box_rtl", "1|M,M|(dir=r;pos=a;w=150#0,0,150,10(dir=r;pos=r;w=st;tx=2.2#30,0,120,10)(dir=r;pos=r;w=30;fs=0#0,0,30,10))",
    ),
    (
      "flex_item_width_stretch__content_box_ltr", "1|M,M|(bs=c;pos=a;w=150#0,0,150,10(bs=c;pos=r;w=st;tx=2.2#0,0,120,10)(bs=c;pos=r;w=30;fs=0#120,0,30,10))",
    ),
    (
      "flex_item_width_stretch__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=150#0,0,150,10(dir=r;bs=c;pos=r;w=st;tx=2.2#30,0,120,10)(dir=r;bs=c;pos=r;w=30;fs=0#0,0,30,10))",
    ),
    (
      "flex_justify_content_center_direction_rtl__border_box_ltr", "1|M,M|(dir=r;pos=a;w=200;h=100;jc=c#0,0,200,100(pos=r;w=20;h=20#110,0,20,20)(pos=r;w=20;h=20#90,0,20,20)(pos=r;w=20;h=20#70,0,20,20))",
    ),
    (
      "flex_justify_content_center_direction_rtl__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=100;jc=c#0,0,200,100(dir=r;pos=r;w=20;h=20#110,0,20,20)(dir=r;pos=r;w=20;h=20#90,0,20,20)(dir=r;pos=r;w=20;h=20#70,0,20,20))",
    ),
    (
      "flex_justify_content_center_direction_rtl__content_box_ltr", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=100;jc=c#0,0,200,100(bs=c;pos=r;w=20;h=20#110,0,20,20)(bs=c;pos=r;w=20;h=20#90,0,20,20)(bs=c;pos=r;w=20;h=20#70,0,20,20))",
    ),
    (
      "flex_justify_content_center_direction_rtl__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=100;jc=c#0,0,200,100(dir=r;bs=c;pos=r;w=20;h=20#110,0,20,20)(dir=r;bs=c;pos=r;w=20;h=20#90,0,20,20)(dir=r;bs=c;pos=r;w=20;h=20#70,0,20,20))",
    ),
    (
      "flex_justify_content_end_direction_rtl__border_box_ltr", "1|M,M|(dir=r;pos=a;w=200;h=100;jc=fe#0,0,200,100(pos=r;w=20;h=20#40,0,20,20)(pos=r;w=20;h=20#20,0,20,20)(pos=r;w=20;h=20#0,0,20,20))",
    ),
    (
      "flex_justify_content_end_direction_rtl__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=100;jc=fe#0,0,200,100(dir=r;pos=r;w=20;h=20#40,0,20,20)(dir=r;pos=r;w=20;h=20#20,0,20,20)(dir=r;pos=r;w=20;h=20#0,0,20,20))",
    ),
    (
      "flex_justify_content_end_direction_rtl__content_box_ltr", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=100;jc=fe#0,0,200,100(bs=c;pos=r;w=20;h=20#40,0,20,20)(bs=c;pos=r;w=20;h=20#20,0,20,20)(bs=c;pos=r;w=20;h=20#0,0,20,20))",
    ),
    (
      "flex_justify_content_end_direction_rtl__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=100;jc=fe#0,0,200,100(dir=r;bs=c;pos=r;w=20;h=20#40,0,20,20)(dir=r;bs=c;pos=r;w=20;h=20#20,0,20,20)(dir=r;bs=c;pos=r;w=20;h=20#0,0,20,20))",
    ),
    (
      "flex_min_height_percent_of_indefinite_basis_item_is_auto__border_box_ltr",
      "1|M,M|(pos=a;w=200;mh=200;fd=c#0,0,200,200(d=b;pos=r;fg=1#0,0,200,200(d=b;pos=r;mh=100%#0,0,200,0)))",
    ),
    (
      "flex_min_height_percent_of_indefinite_basis_item_is_auto__border_box_rtl",
      "1|M,M|(dir=r;pos=a;w=200;mh=200;fd=c#0,0,200,200(d=b;dir=r;pos=r;fg=1#0,0,200,200(d=b;dir=r;pos=r;mh=100%#0,0,200,0)))",
    ),
    (
      "flex_min_height_percent_of_indefinite_basis_item_is_auto__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=200;mh=200;fd=c#0,0,200,200(d=b;bs=c;pos=r;fg=1#0,0,200,200(d=b;bs=c;pos=r;mh=100%#0,0,200,0)))",
    ),
    (
      "flex_min_height_percent_of_indefinite_basis_item_is_auto__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=200;mh=200;fd=c#0,0,200,200(d=b;dir=r;bs=c;pos=r;fg=1#0,0,200,200(d=b;dir=r;bs=c;pos=r;mh=100%#0,0,200,0)))",
    ),
    (
      "flex_nested_direction_rtl__border_box_ltr", "1|M,M|(dir=r;pos=a;w=200;h=100#0,0,200,100(pos=r;w=100#100,0,100,100(pos=r;w=50;h=20#0,0,50,20)))",
    ),
    (
      "flex_nested_direction_rtl__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=100#0,0,200,100(dir=r;pos=r;w=100#100,0,100,100(dir=r;pos=r;w=50;h=20#50,0,50,20)))",
    ),
    (
      "flex_nested_direction_rtl__content_box_ltr", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=100#0,0,200,100(bs=c;pos=r;w=100#100,0,100,100(bs=c;pos=r;w=50;h=20#0,0,50,20)))",
    ),
    (
      "flex_nested_direction_rtl__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=100#0,0,200,100(dir=r;bs=c;pos=r;w=100#100,0,100,100(dir=r;bs=c;pos=r;w=50;h=20#50,0,50,20)))",
    ),
    (
      "flex_overflow_scroll_container_padding__border_box_ltr", "1|M,M|(ox=s;oy=s;sb=15;pos=a;w=300;h=200;pt=20;pr=10;pb=20;pl=10#0,0,300,200,0,855(pos=r;w=100;h=1000#10,20,100,1000))",
    ),
    (
      "flex_overflow_scroll_container_padding__border_box_rtl", "1|M,M|(dir=r;ox=s;oy=s;sb=15;pos=a;w=300;h=200;pt=20;pr=10;pb=20;pl=10#0,0,300,200,0,855(dir=r;pos=r;w=100;h=1000#190,20,100,1000))",
    ),
    (
      "flex_overflow_scroll_container_padding__content_box_ltr", "1|M,M|(bs=c;ox=s;oy=s;sb=15;pos=a;w=300;h=200;pt=20;pr=10;pb=20;pl=10#0,0,320,240,0,815(bs=c;pos=r;w=100;h=1000#10,20,100,1000))",
    ),
    (
      "flex_overflow_scroll_container_padding__content_box_rtl", "1|M,M|(dir=r;bs=c;ox=s;oy=s;sb=15;pos=a;w=300;h=200;pt=20;pr=10;pb=20;pl=10#0,0,320,240,0,815(dir=r;bs=c;pos=r;w=100;h=1000#210,20,100,1000))",
    ),
    (
      "flex_percent_child_of_align_start_row_flex_item_is_auto__border_box_ltr",
      "1|M,M|(pos=a;w=200;h=300#0,0,200,300(pos=r;w=100;as=fs#0,0,100,100(d=b;pos=r;w=20;h=50%#0,0,20,100(d=b;pos=r;h=100#0,0,20,100))))",
    ),
    (
      "flex_percent_child_of_align_start_row_flex_item_is_auto__border_box_rtl",
      "1|M,M|(dir=r;pos=a;w=200;h=300#0,0,200,300(dir=r;pos=r;w=100;as=fs#100,0,100,100(d=b;dir=r;pos=r;w=20;h=50%#80,0,20,100(d=b;dir=r;pos=r;h=100#0,0,20,100))))",
    ),
    (
      "flex_percent_child_of_align_start_row_flex_item_is_auto__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=200;h=300#0,0,200,300(bs=c;pos=r;w=100;as=fs#0,0,100,100(d=b;bs=c;pos=r;w=20;h=50%#0,0,20,100(d=b;bs=c;pos=r;h=100#0,0,20,100))))",
    ),
    (
      "flex_percent_child_of_align_start_row_flex_item_is_auto__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=200;h=300#0,0,200,300(dir=r;bs=c;pos=r;w=100;as=fs#100,0,100,100(d=b;dir=r;bs=c;pos=r;w=20;h=50%#80,0,20,100(d=b;dir=r;bs=c;pos=r;h=100#0,0,20,100))))",
    ),
    (
      "flex_percent_child_of_aspect_ratio_stretched_item_resolves__border_box_ltr",
      "1|M,M|(pos=a;w=100;fd=c#0,0,100,100(d=b;pos=r;ar=1#0,0,100,100(d=b;pos=r;w=20;h=100%#0,0,20,100)))",
    ),
    (
      "flex_percent_child_of_aspect_ratio_stretched_item_resolves__border_box_rtl",
      "1|M,M|(dir=r;pos=a;w=100;fd=c#0,0,100,100(d=b;dir=r;pos=r;ar=1#0,0,100,100(d=b;dir=r;pos=r;w=20;h=100%#80,0,20,100)))",
    ),
    (
      "flex_percent_child_of_aspect_ratio_stretched_item_resolves__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=100;fd=c#0,0,100,100(d=b;bs=c;pos=r;ar=1#0,0,100,100(d=b;bs=c;pos=r;w=20;h=100%#0,0,20,100)))",
    ),
    (
      "flex_percent_child_of_aspect_ratio_stretched_item_resolves__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=100;fd=c#0,0,100,100(d=b;dir=r;bs=c;pos=r;ar=1#0,0,100,100(d=b;dir=r;bs=c;pos=r;w=20;h=100%#80,0,20,100)))",
    ),
    (
      "flex_percent_child_of_auto_margin_row_flex_item_is_auto__border_box_ltr",
      "1|M,M|(pos=a;w=200;h=300#0,0,200,300(pos=r;w=100;mt=a#0,200,100,100(d=b;pos=r;w=20;h=50%#0,0,20,100(d=b;pos=r;h=100#0,0,20,100))))",
    ),
    (
      "flex_percent_child_of_auto_margin_row_flex_item_is_auto__border_box_rtl",
      "1|M,M|(dir=r;pos=a;w=200;h=300#0,0,200,300(dir=r;pos=r;w=100;mt=a#100,200,100,100(d=b;dir=r;pos=r;w=20;h=50%#80,0,20,100(d=b;dir=r;pos=r;h=100#0,0,20,100))))",
    ),
    (
      "flex_percent_child_of_auto_margin_row_flex_item_is_auto__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=200;h=300#0,0,200,300(bs=c;pos=r;w=100;mt=a#0,200,100,100(d=b;bs=c;pos=r;w=20;h=50%#0,0,20,100(d=b;bs=c;pos=r;h=100#0,0,20,100))))",
    ),
    (
      "flex_percent_child_of_auto_margin_row_flex_item_is_auto__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=200;h=300#0,0,200,300(dir=r;bs=c;pos=r;w=100;mt=a#100,200,100,100(d=b;dir=r;bs=c;pos=r;w=20;h=50%#80,0,20,100(d=b;dir=r;bs=c;pos=r;h=100#0,0,20,100))))",
    ),
    (
      "flex_percent_child_of_definite_basis_item_resolves__border_box_ltr", "1|M,M|(pos=a;w=200;mh=200;fd=c#0,0,200,200(d=b;pos=r;fb=200;fg=1#0,0,200,200(d=b;pos=r;h=100%#0,0,200,200)))",
    ),
    (
      "flex_percent_child_of_definite_basis_item_resolves__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;mh=200;fd=c#0,0,200,200(d=b;dir=r;pos=r;fb=200;fg=1#0,0,200,200(d=b;dir=r;pos=r;h=100%#0,0,200,200)))",
    ),
    (
      "flex_percent_child_of_definite_basis_item_resolves__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;mh=200;fd=c#0,0,200,200(d=b;bs=c;pos=r;fb=200;fg=1#0,0,200,200(d=b;bs=c;pos=r;h=100%#0,0,200,200)))",
    ),
    (
      "flex_percent_child_of_definite_basis_item_resolves__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;mh=200;fd=c#0,0,200,200(d=b;dir=r;bs=c;pos=r;fb=200;fg=1#0,0,200,200(d=b;dir=r;bs=c;pos=r;h=100%#0,0,200,200)))",
    ),
    (
      "flex_percent_child_of_definite_height_item_resolves__border_box_ltr", "1|M,M|(pos=a;w=200;mh=200;fd=c#0,0,200,200(d=b;pos=r;h=200#0,0,200,200(d=b;pos=r;h=100%#0,0,200,200)))",
    ),
    (
      "flex_percent_child_of_definite_height_item_resolves__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;mh=200;fd=c#0,0,200,200(d=b;dir=r;pos=r;h=200#0,0,200,200(d=b;dir=r;pos=r;h=100%#0,0,200,200)))",
    ),
    (
      "flex_percent_child_of_definite_height_item_resolves__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;mh=200;fd=c#0,0,200,200(d=b;bs=c;pos=r;h=200#0,0,200,200(d=b;bs=c;pos=r;h=100%#0,0,200,200)))",
    ),
    (
      "flex_percent_child_of_definite_height_item_resolves__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;mh=200;fd=c#0,0,200,200(d=b;dir=r;bs=c;pos=r;h=200#0,0,200,200(d=b;dir=r;bs=c;pos=r;h=100%#0,0,200,200)))",
    ),
    (
      "flex_percent_child_of_grown_item_in_definite_container_resolves__border_box_ltr",
      "1|M,M|(pos=a;w=200;h=200;fd=c#0,0,200,200(d=b;pos=r;fg=1#0,0,200,200(d=b;pos=r;h=100%#0,0,200,200)))",
    ),
    (
      "flex_percent_child_of_grown_item_in_definite_container_resolves__border_box_rtl",
      "1|M,M|(dir=r;pos=a;w=200;h=200;fd=c#0,0,200,200(d=b;dir=r;pos=r;fg=1#0,0,200,200(d=b;dir=r;pos=r;h=100%#0,0,200,200)))",
    ),
    (
      "flex_percent_child_of_grown_item_in_definite_container_resolves__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=200;h=200;fd=c#0,0,200,200(d=b;bs=c;pos=r;fg=1#0,0,200,200(d=b;bs=c;pos=r;h=100%#0,0,200,200)))",
    ),
    (
      "flex_percent_child_of_grown_item_in_definite_container_resolves__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=200;h=200;fd=c#0,0,200,200(d=b;dir=r;bs=c;pos=r;fg=1#0,0,200,200(d=b;dir=r;bs=c;pos=r;h=100%#0,0,200,200)))",
    ),
    (
      "flex_percent_child_of_indefinite_basis_item_is_auto__border_box_ltr", "1|M,M|(pos=a;w=200;mh=200;fd=c#0,0,200,200(d=b;pos=r;fg=1#0,0,200,200(d=b;pos=r;h=100%#0,0,200,0)))",
    ),
    (
      "flex_percent_child_of_indefinite_basis_item_is_auto__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;mh=200;fd=c#0,0,200,200(d=b;dir=r;pos=r;fg=1#0,0,200,200(d=b;dir=r;pos=r;h=100%#0,0,200,0)))",
    ),
    (
      "flex_percent_child_of_indefinite_basis_item_is_auto__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;mh=200;fd=c#0,0,200,200(d=b;bs=c;pos=r;fg=1#0,0,200,200(d=b;bs=c;pos=r;h=100%#0,0,200,0)))",
    ),
    (
      "flex_percent_child_of_indefinite_basis_item_is_auto__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;mh=200;fd=c#0,0,200,200(d=b;dir=r;bs=c;pos=r;fg=1#0,0,200,200(d=b;dir=r;bs=c;pos=r;h=100%#0,0,200,0)))",
    ),
    (
      "flex_percent_child_of_stretched_block_item_in_auto_height_row_resolves__border_box_ltr",
      "1|M,M|(pos=a;w=200#0,0,200,100(d=b;pos=r;w=100#0,0,100,100(d=b;pos=r;w=20;h=50%#0,0,20,50(d=b;pos=r;h=10#0,0,20,10)))(d=b;pos=r;w=50;h=100#100,0,50,100))",
    ),
    (
      "flex_percent_child_of_stretched_block_item_in_auto_height_row_resolves__border_box_rtl",
      "1|M,M|(dir=r;pos=a;w=200#0,0,200,100(d=b;dir=r;pos=r;w=100#100,0,100,100(d=b;dir=r;pos=r;w=20;h=50%#80,0,20,50(d=b;dir=r;pos=r;h=10#0,0,20,10)))(d=b;dir=r;pos=r;w=50;h=100#50,0,50,100))",
    ),
    (
      "flex_percent_child_of_stretched_block_item_in_auto_height_row_resolves__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=200#0,0,200,100(d=b;bs=c;pos=r;w=100#0,0,100,100(d=b;bs=c;pos=r;w=20;h=50%#0,0,20,50(d=b;bs=c;pos=r;h=10#0,0,20,10)))(d=b;bs=c;pos=r;w=50;h=100#100,0,50,100))",
    ),
    (
      "flex_percent_child_of_stretched_block_item_in_auto_height_row_resolves__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=200#0,0,200,100(d=b;dir=r;bs=c;pos=r;w=100#100,0,100,100(d=b;dir=r;bs=c;pos=r;w=20;h=50%#80,0,20,50(d=b;dir=r;bs=c;pos=r;h=10#0,0,20,10)))(d=b;dir=r;bs=c;pos=r;w=50;h=100#50,0,50,100))",
    ),
    (
      "flex_percent_child_of_stretched_flex_item_in_auto_height_row_resolves__border_box_ltr",
      "1|M,M|(pos=a;w=200#0,0,200,100(pos=r;w=100#0,0,100,100(d=b;pos=r;w=20;h=50%#0,0,20,50(d=b;pos=r;h=10#0,0,20,10)))(d=b;pos=r;w=50;h=100#100,0,50,100))",
    ),
    (
      "flex_percent_child_of_stretched_flex_item_in_auto_height_row_resolves__border_box_rtl",
      "1|M,M|(dir=r;pos=a;w=200#0,0,200,100(dir=r;pos=r;w=100#100,0,100,100(d=b;dir=r;pos=r;w=20;h=50%#80,0,20,50(d=b;dir=r;pos=r;h=10#0,0,20,10)))(d=b;dir=r;pos=r;w=50;h=100#50,0,50,100))",
    ),
    (
      "flex_percent_child_of_stretched_flex_item_in_auto_height_row_resolves__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=200#0,0,200,100(bs=c;pos=r;w=100#0,0,100,100(d=b;bs=c;pos=r;w=20;h=50%#0,0,20,50(d=b;bs=c;pos=r;h=10#0,0,20,10)))(d=b;bs=c;pos=r;w=50;h=100#100,0,50,100))",
    ),
    (
      "flex_percent_child_of_stretched_flex_item_in_auto_height_row_resolves__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=200#0,0,200,100(dir=r;bs=c;pos=r;w=100#100,0,100,100(d=b;dir=r;bs=c;pos=r;w=20;h=50%#80,0,20,50(d=b;dir=r;bs=c;pos=r;h=10#0,0,20,10)))(d=b;dir=r;bs=c;pos=r;w=50;h=100#50,0,50,100))",
    ),
    (
      "flex_percent_child_of_stretched_row_flex_item_resolves__border_box_ltr", "1|M,M|(pos=a;w=200;h=300#0,0,200,300(pos=r;w=100#0,0,100,300(d=b;pos=r;w=20;h=50%#0,0,20,150(d=b;pos=r;h=100#0,0,20,100))))",
    ),
    (
      "flex_percent_child_of_stretched_row_flex_item_resolves__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=300#0,0,200,300(dir=r;pos=r;w=100#100,0,100,300(d=b;dir=r;pos=r;w=20;h=50%#80,0,20,150(d=b;dir=r;pos=r;h=100#0,0,20,100))))",
    ),
    (
      "flex_percent_child_of_stretched_row_flex_item_resolves__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=200;h=300#0,0,200,300(bs=c;pos=r;w=100#0,0,100,300(d=b;bs=c;pos=r;w=20;h=50%#0,0,20,150(d=b;bs=c;pos=r;h=100#0,0,20,100))))",
    ),
    (
      "flex_percent_child_of_stretched_row_flex_item_resolves__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=200;h=300#0,0,200,300(dir=r;bs=c;pos=r;w=100#100,0,100,300(d=b;dir=r;bs=c;pos=r;w=20;h=50%#80,0,20,150(d=b;dir=r;bs=c;pos=r;h=100#0,0,20,100))))",
    ),
  ])
}

///|
test "gentest/flex/part_7" {
  run_gentest_suite([
    (
      "flex_percent_propagates_through_nested_flex_container__border_box_ltr", "1|M,M|(pos=a;w=200;mh=200;fd=c#0,0,200,200(pos=r;fd=c;fg=1#0,0,200,200(d=b;pos=r;h=100%#0,0,200,0)))",
    ),
    (
      "flex_percent_propagates_through_nested_flex_container__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;mh=200;fd=c#0,0,200,200(dir=r;pos=r;fd=c;fg=1#0,0,200,200(d=b;dir=r;pos=r;h=100%#0,0,200,0)))",
    ),
    (
      "flex_percent_propagates_through_nested_flex_container__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;mh=200;fd=c#0,0,200,200(bs=c;pos=r;fd=c;fg=1#0,0,200,200(d=b;bs=c;pos=r;h=100%#0,0,200,0)))",
    ),
    (
      "flex_percent_propagates_through_nested_flex_container__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;mh=200;fd=c#0,0,200,200(dir=r;bs=c;pos=r;fd=c;fg=1#0,0,200,200(d=b;dir=r;bs=c;pos=r;h=100%#0,0,200,0)))",
    ),
    (
      "flex_percent_width_child_of_align_start_column_flex_item_resolves__border_box_ltr",
      "1|M,M|(pos=a;w=mx;fd=c#0,0,100,40(pos=r;as=fs;fd=c#0,0,100,40(d=b;pos=r;w=50%;h=20#0,0,50,20)(d=b;pos=r;w=100;h=20#0,20,100,20)))",
    ),
    (
      "flex_percent_width_child_of_align_start_column_flex_item_resolves__border_box_rtl",
      "1|M,M|(dir=r;pos=a;w=mx;fd=c#0,0,100,40(dir=r;pos=r;as=fs;fd=c#0,0,100,40(d=b;dir=r;pos=r;w=50%;h=20#50,0,50,20)(d=b;dir=r;pos=r;w=100;h=20#0,20,100,20)))",
    ),
    (
      "flex_percent_width_child_of_align_start_column_flex_item_resolves__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=mx;fd=c#0,0,100,40(bs=c;pos=r;as=fs;fd=c#0,0,100,40(d=b;bs=c;pos=r;w=50%;h=20#0,0,50,20)(d=b;bs=c;pos=r;w=100;h=20#0,20,100,20)))",
    ),
    (
      "flex_percent_width_child_of_align_start_column_flex_item_resolves__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=mx;fd=c#0,0,100,40(dir=r;bs=c;pos=r;as=fs;fd=c#0,0,100,40(d=b;dir=r;bs=c;pos=r;w=50%;h=20#50,0,50,20)(d=b;dir=r;bs=c;pos=r;w=100;h=20#0,20,100,20)))",
    ),
    (
      "flex_percent_width_child_of_grown_item_in_indefinite_container_resolves__border_box_ltr",
      "1|M,M|(pos=a#0,0,160,10(pos=r;fg=1#0,0,100,10(d=b;pos=r;w=50%#0,0,50,10(d=b;pos=r;w=100;h=10#0,0,100,10)))(pos=r;w=60#100,0,60,10))",
    ),
    (
      "flex_percent_width_child_of_grown_item_in_indefinite_container_resolves__border_box_rtl",
      "1|M,M|(dir=r;pos=a#0,0,160,10(dir=r;pos=r;fg=1#60,0,100,10(d=b;dir=r;pos=r;w=50%#50,0,50,10(d=b;dir=r;pos=r;w=100;h=10#-50,0,100,10)))(dir=r;pos=r;w=60#0,0,60,10))",
    ),
    (
      "flex_percent_width_child_of_grown_item_in_indefinite_container_resolves__content_box_ltr",
      "1|M,M|(bs=c;pos=a#0,0,160,10(bs=c;pos=r;fg=1#0,0,100,10(d=b;bs=c;pos=r;w=50%#0,0,50,10(d=b;bs=c;pos=r;w=100;h=10#0,0,100,10)))(bs=c;pos=r;w=60#100,0,60,10))",
    ),
    (
      "flex_percent_width_child_of_grown_item_in_indefinite_container_resolves__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a#0,0,160,10(dir=r;bs=c;pos=r;fg=1#60,0,100,10(d=b;dir=r;bs=c;pos=r;w=50%#50,0,50,10(d=b;dir=r;bs=c;pos=r;w=100;h=10#-50,0,100,10)))(dir=r;bs=c;pos=r;w=60#0,0,60,10))",
    ),
    (
      "flex_percent_width_child_of_grown_item_in_min_width_container_resolves__border_box_ltr",
      "1|M,M|(pos=a;mw=400#0,0,400,10(pos=r;fg=1#0,0,340,10(d=b;pos=r;w=50%#0,0,170,10(d=b;pos=r;w=100;h=10#0,0,100,10)))(pos=r;w=60#340,0,60,10))",
    ),
    (
      "flex_percent_width_child_of_grown_item_in_min_width_container_resolves__border_box_rtl",
      "1|M,M|(dir=r;pos=a;mw=400#0,0,400,10(dir=r;pos=r;fg=1#60,0,340,10(d=b;dir=r;pos=r;w=50%#170,0,170,10(d=b;dir=r;pos=r;w=100;h=10#70,0,100,10)))(dir=r;pos=r;w=60#0,0,60,10))",
    ),
    (
      "flex_percent_width_child_of_grown_item_in_min_width_container_resolves__content_box_ltr",
      "1|M,M|(bs=c;pos=a;mw=400#0,0,400,10(bs=c;pos=r;fg=1#0,0,340,10(d=b;bs=c;pos=r;w=50%#0,0,170,10(d=b;bs=c;pos=r;w=100;h=10#0,0,100,10)))(bs=c;pos=r;w=60#340,0,60,10))",
    ),
    (
      "flex_percent_width_child_of_grown_item_in_min_width_container_resolves__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;mw=400#0,0,400,10(dir=r;bs=c;pos=r;fg=1#60,0,340,10(d=b;dir=r;bs=c;pos=r;w=50%#170,0,170,10(d=b;dir=r;bs=c;pos=r;w=100;h=10#70,0,100,10)))(dir=r;bs=c;pos=r;w=60#0,0,60,10))",
    ),
    (
      "flex_root_ignored__border_box_ltr", "1|M,M|(pos=a;w=100;mh=100;xh=500;fd=c#0,0,100,300(pos=r;fb=200;fg=1#0,0,100,200)(pos=r;h=100#0,200,100,100))",
    ),
    (
      "flex_root_ignored__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;mh=100;xh=500;fd=c#0,0,100,300(dir=r;pos=r;fb=200;fg=1#0,0,100,200)(dir=r;pos=r;h=100#0,200,100,100))",
    ),
    (
      "flex_root_ignored__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;mh=100;xh=500;fd=c#0,0,100,300(bs=c;pos=r;fb=200;fg=1#0,0,100,200)(bs=c;pos=r;h=100#0,200,100,100))",
    ),
    (
      "flex_root_ignored__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;mh=100;xh=500;fd=c#0,0,100,300(dir=r;bs=c;pos=r;fb=200;fg=1#0,0,100,200)(dir=r;bs=c;pos=r;h=100#0,200,100,100))",
    ),
    (
      "flex_root_shrink_to_fit_excludes_margin__border_box_ltr", "1|100,M|(pos=r;ml=20;fw=w#20,0,80,30(pos=r;w=20;h=10;fs=0#0,0,20,10)(pos=r;w=20;h=10;fs=0#20,0,20,10)(pos=r;w=20;h=10;fs=0#40,0,20,10)(pos=r;w=20;h=10;fs=0#60,0,20,10)(pos=r;w=20;h=10;fs=0#0,10,20,10)(pos=r;w=20;h=10;fs=0#20,10,20,10)(pos=r;w=20;h=10;fs=0#40,10,20,10)(pos=r;w=20;h=10;fs=0#60,10,20,10)(pos=r;w=20;h=10;fs=0#0,20,20,10)(pos=r;w=20;h=10;fs=0#20,20,20,10))",
    ),
    (
      "flex_root_shrink_to_fit_excludes_margin__border_box_rtl", "1|100,M|(dir=r;pos=r;ml=20;fw=w#20,0,80,30(dir=r;pos=r;w=20;h=10;fs=0#60,0,20,10)(dir=r;pos=r;w=20;h=10;fs=0#40,0,20,10)(dir=r;pos=r;w=20;h=10;fs=0#20,0,20,10)(dir=r;pos=r;w=20;h=10;fs=0#0,0,20,10)(dir=r;pos=r;w=20;h=10;fs=0#60,10,20,10)(dir=r;pos=r;w=20;h=10;fs=0#40,10,20,10)(dir=r;pos=r;w=20;h=10;fs=0#20,10,20,10)(dir=r;pos=r;w=20;h=10;fs=0#0,10,20,10)(dir=r;pos=r;w=20;h=10;fs=0#60,20,20,10)(dir=r;pos=r;w=20;h=10;fs=0#40,20,20,10))",
    ),
    (
      "flex_root_shrink_to_fit_excludes_margin__content_box_ltr", "1|100,M|(bs=c;pos=r;ml=20;fw=w#20,0,80,30(bs=c;pos=r;w=20;h=10;fs=0#0,0,20,10)(bs=c;pos=r;w=20;h=10;fs=0#20,0,20,10)(bs=c;pos=r;w=20;h=10;fs=0#40,0,20,10)(bs=c;pos=r;w=20;h=10;fs=0#60,0,20,10)(bs=c;pos=r;w=20;h=10;fs=0#0,10,20,10)(bs=c;pos=r;w=20;h=10;fs=0#20,10,20,10)(bs=c;pos=r;w=20;h=10;fs=0#40,10,20,10)(bs=c;pos=r;w=20;h=10;fs=0#60,10,20,10)(bs=c;pos=r;w=20;h=10;fs=0#0,20,20,10)(bs=c;pos=r;w=20;h=10;fs=0#20,20,20,10))",
    ),
    (
      "flex_root_shrink_to_fit_excludes_margin__content_box_rtl", "1|100,M|(dir=r;bs=c;pos=r;ml=20;fw=w#20,0,80,30(dir=r;bs=c;pos=r;w=20;h=10;fs=0#60,0,20,10)(dir=r;bs=c;pos=r;w=20;h=10;fs=0#40,0,20,10)(dir=r;bs=c;pos=r;w=20;h=10;fs=0#20,0,20,10)(dir=r;bs=c;pos=r;w=20;h=10;fs=0#0,0,20,10)(dir=r;bs=c;pos=r;w=20;h=10;fs=0#60,10,20,10)(dir=r;bs=c;pos=r;w=20;h=10;fs=0#40,10,20,10)(dir=r;bs=c;pos=r;w=20;h=10;fs=0#20,10,20,10)(dir=r;bs=c;pos=r;w=20;h=10;fs=0#0,10,20,10)(dir=r;bs=c;pos=r;w=20;h=10;fs=0#60,20,20,10)(dir=r;bs=c;pos=r;w=20;h=10;fs=0#40,20,20,10))",
    ),
    (
      "flex_row_relative_all_sides__border_box_ltr", "1|M,M|(pos=a;w=100;h=100#0,0,100,100(pos=r;w=40;it=10;ir=10;ib=10;il=10#10,10,40,100))",
    ),
    (
      "flex_row_relative_all_sides__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=r;w=40;it=10;ir=10;ib=10;il=10#50,10,40,100))",
    ),
    (
      "flex_row_relative_all_sides__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=r;w=40;it=10;ir=10;ib=10;il=10#10,10,40,100))",
    ),
    (
      "flex_row_relative_all_sides__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=r;w=40;it=10;ir=10;ib=10;il=10#50,10,40,100))",
    ),
    (
      "flex_safe_align_content_end_overflow__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;ac=S:e;fw=w#0,0,100,100(pos=r;w=60;h=80;fs=0#0,0,60,80)(pos=r;w=60;h=80;fs=0#0,80,60,80))",
    ),
    (
      "flex_safe_align_content_end_overflow__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;ac=S:e;fw=w#0,0,100,100(dir=r;pos=r;w=60;h=80;fs=0#40,0,60,80)(dir=r;pos=r;w=60;h=80;fs=0#40,80,60,80))",
    ),
    (
      "flex_safe_align_content_end_overflow__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;ac=S:e;fw=w#0,0,100,100(bs=c;pos=r;w=60;h=80;fs=0#0,0,60,80)(bs=c;pos=r;w=60;h=80;fs=0#0,80,60,80))",
    ),
    (
      "flex_safe_align_content_end_overflow__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;ac=S:e;fw=w#0,0,100,100(dir=r;bs=c;pos=r;w=60;h=80;fs=0#40,0,60,80)(dir=r;bs=c;pos=r;w=60;h=80;fs=0#40,80,60,80))",
    ),
    (
      "flex_safe_align_self_center_overflow__border_box_ltr", "1|M,M|(pos=a;w=100;h=100#0,0,100,100(pos=r;w=50;h=150;as=S:c;fs=0#0,0,50,150))",
    ),
    (
      "flex_safe_align_self_center_overflow__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=r;w=50;h=150;as=S:c;fs=0#50,0,50,150))",
    ),
    (
      "flex_safe_align_self_center_overflow__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=r;w=50;h=150;as=S:c;fs=0#0,0,50,150))",
    ),
    (
      "flex_safe_align_self_center_overflow__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=r;w=50;h=150;as=S:c;fs=0#50,0,50,150))",
    ),
    (
      "flex_safe_align_self_end_overflow__border_box_ltr", "1|M,M|(pos=a;w=100;h=100#0,0,100,100(pos=r;w=50;h=150;as=S:e;fs=0#0,0,50,150))",
    ),
    (
      "flex_safe_align_self_end_overflow__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=r;w=50;h=150;as=S:e;fs=0#50,0,50,150))",
    ),
    (
      "flex_safe_align_self_end_overflow__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=r;w=50;h=150;as=S:e;fs=0#0,0,50,150))",
    ),
    (
      "flex_safe_align_self_end_overflow__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=r;w=50;h=150;as=S:e;fs=0#50,0,50,150))",
    ),
    (
      "flex_safe_justify_content_center_overflow__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;jc=S:c#0,0,100,100(pos=r;w=80;h=50;fs=0#0,0,80,50)(pos=r;w=80;h=50;fs=0#80,0,80,50))",
    ),
    (
      "flex_safe_justify_content_center_overflow__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;jc=S:c#0,0,100,100(dir=r;pos=r;w=80;h=50;fs=0#20,0,80,50)(dir=r;pos=r;w=80;h=50;fs=0#-60,0,80,50))",
    ),
    (
      "flex_safe_justify_content_center_overflow__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;jc=S:c#0,0,100,100(bs=c;pos=r;w=80;h=50;fs=0#0,0,80,50)(bs=c;pos=r;w=80;h=50;fs=0#80,0,80,50))",
    ),
    (
      "flex_safe_justify_content_center_overflow__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;jc=S:c#0,0,100,100(dir=r;bs=c;pos=r;w=80;h=50;fs=0#20,0,80,50)(dir=r;bs=c;pos=r;w=80;h=50;fs=0#-60,0,80,50))",
    ),
    (
      "flex_safe_justify_content_end_overflow__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;jc=S:e#0,0,100,100(pos=r;w=80;h=50;fs=0#0,0,80,50)(pos=r;w=80;h=50;fs=0#80,0,80,50))",
    ),
    (
      "flex_safe_justify_content_end_overflow__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;jc=S:e#0,0,100,100(dir=r;pos=r;w=80;h=50;fs=0#20,0,80,50)(dir=r;pos=r;w=80;h=50;fs=0#-60,0,80,50))",
    ),
    (
      "flex_safe_justify_content_end_overflow__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;jc=S:e#0,0,100,100(bs=c;pos=r;w=80;h=50;fs=0#0,0,80,50)(bs=c;pos=r;w=80;h=50;fs=0#80,0,80,50))",
    ),
    (
      "flex_safe_justify_content_end_overflow__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;jc=S:e#0,0,100,100(dir=r;bs=c;pos=r;w=80;h=50;fs=0#20,0,80,50)(dir=r;bs=c;pos=r;w=80;h=50;fs=0#-60,0,80,50))",
    ),
    (
      "flex_shrink_by_outer_margin_with_max_size__border_box_ltr", "1|M,M|(pos=a;h=100;xh=80;fd=c#0,0,20,80(pos=r;w=20;h=20;mt=100#0,100,20,0))",
    ),
    (
      "flex_shrink_by_outer_margin_with_max_size__border_box_rtl", "1|M,M|(dir=r;pos=a;h=100;xh=80;fd=c#0,0,20,80(dir=r;pos=r;w=20;h=20;mt=100#0,100,20,0))",
    ),
    (
      "flex_shrink_by_outer_margin_with_max_size__content_box_ltr", "1|M,M|(bs=c;pos=a;h=100;xh=80;fd=c#0,0,20,80(bs=c;pos=r;w=20;h=20;mt=100#0,100,20,0))",
    ),
    (
      "flex_shrink_by_outer_margin_with_max_size__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;h=100;xh=80;fd=c#0,0,20,80(dir=r;bs=c;pos=r;w=20;h=20;mt=100#0,100,20,0))",
    ),
    (
      "flex_shrink_flex_grow_child_flex_shrink_other_child__border_box_ltr", "1|M,M|(pos=a;w=500;h=500#0,0,500,500(pos=r;w=500;h=100#0,0,250,100)(pos=r;w=500;h=100;fg=1#250,0,250,100))",
    ),
    (
      "flex_shrink_flex_grow_child_flex_shrink_other_child__border_box_rtl", "1|M,M|(dir=r;pos=a;w=500;h=500#0,0,500,500(dir=r;pos=r;w=500;h=100#250,0,250,100)(dir=r;pos=r;w=500;h=100;fg=1#0,0,250,100))",
    ),
    (
      "flex_shrink_flex_grow_child_flex_shrink_other_child__content_box_ltr", "1|M,M|(bs=c;pos=a;w=500;h=500#0,0,500,500(bs=c;pos=r;w=500;h=100#0,0,250,100)(bs=c;pos=r;w=500;h=100;fg=1#250,0,250,100))",
    ),
    (
      "flex_shrink_flex_grow_child_flex_shrink_other_child__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=500;h=500#0,0,500,500(dir=r;bs=c;pos=r;w=500;h=100#250,0,250,100)(dir=r;bs=c;pos=r;w=500;h=100;fg=1#0,0,250,100))",
    ),
    (
      "flex_shrink_flex_grow_row__border_box_ltr", "1|M,M|(pos=a;w=500;h=500#0,0,500,500(pos=r;w=500;h=100#0,0,250,100)(pos=r;w=500;h=100#250,0,250,100))",
    ),
    (
      "flex_shrink_flex_grow_row__border_box_rtl", "1|M,M|(dir=r;pos=a;w=500;h=500#0,0,500,500(dir=r;pos=r;w=500;h=100#250,0,250,100)(dir=r;pos=r;w=500;h=100#0,0,250,100))",
    ),
    (
      "flex_shrink_flex_grow_row__content_box_ltr", "1|M,M|(bs=c;pos=a;w=500;h=500#0,0,500,500(bs=c;pos=r;w=500;h=100#0,0,250,100)(bs=c;pos=r;w=500;h=100#250,0,250,100))",
    ),
    (
      "flex_shrink_flex_grow_row__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=500;h=500#0,0,500,500(dir=r;bs=c;pos=r;w=500;h=100#250,0,250,100)(dir=r;bs=c;pos=r;w=500;h=100#0,0,250,100))",
    ),
    (
      "flex_shrink_to_zero__border_box_ltr", "1|M,M|(pos=a;w=75#0,0,75,50(pos=r;w=50;h=50;fs=0#0,0,50,50)(pos=r;w=50;h=50#50,0,0,50)(pos=r;w=50;h=50;fs=0#50,0,50,50))",
    ),
    (
      "flex_shrink_to_zero__border_box_rtl", "1|M,M|(dir=r;pos=a;w=75#0,0,75,50(dir=r;pos=r;w=50;h=50;fs=0#25,0,50,50)(dir=r;pos=r;w=50;h=50#25,0,0,50)(dir=r;pos=r;w=50;h=50;fs=0#-25,0,50,50))",
    ),
    (
      "flex_shrink_to_zero__content_box_ltr", "1|M,M|(bs=c;pos=a;w=75#0,0,75,50(bs=c;pos=r;w=50;h=50;fs=0#0,0,50,50)(bs=c;pos=r;w=50;h=50#50,0,0,50)(bs=c;pos=r;w=50;h=50;fs=0#50,0,50,50))",
    ),
    (
      "flex_shrink_to_zero__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=75#0,0,75,50(dir=r;bs=c;pos=r;w=50;h=50;fs=0#25,0,50,50)(dir=r;bs=c;pos=r;w=50;h=50#25,0,0,50)(dir=r;bs=c;pos=r;w=50;h=50;fs=0#-25,0,50,50))",
    ),
    (
      "flex_unsafe_align_self_end_overflow__border_box_ltr", "1|M,M|(pos=a;w=100;h=100#0,0,100,100(pos=r;w=50;h=150;as=U:e;fs=0#0,-50,50,150))",
    ),
    (
      "flex_unsafe_align_self_end_overflow__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=r;w=50;h=150;as=U:e;fs=0#50,-50,50,150))",
    ),
    (
      "flex_unsafe_align_self_end_overflow__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=r;w=50;h=150;as=U:e;fs=0#0,-50,50,150))",
    ),
    (
      "flex_unsafe_align_self_end_overflow__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=r;w=50;h=150;as=U:e;fs=0#50,-50,50,150))",
    ),
    (
      "flex_wrap_align_stretch_fits_one_row__border_box_ltr", "1|M,M|(pos=a;w=150;h=100;fw=w#0,0,150,100(pos=r;w=50#0,0,50,100)(pos=r;w=50#50,0,50,100))",
    ),
    (
      "flex_wrap_align_stretch_fits_one_row__border_box_rtl", "1|M,M|(dir=r;pos=a;w=150;h=100;fw=w#0,0,150,100(dir=r;pos=r;w=50#100,0,50,100)(dir=r;pos=r;w=50#50,0,50,100))",
    ),
    (
      "flex_wrap_align_stretch_fits_one_row__content_box_ltr", "1|M,M|(bs=c;pos=a;w=150;h=100;fw=w#0,0,150,100(bs=c;pos=r;w=50#0,0,50,100)(bs=c;pos=r;w=50#50,0,50,100))",
    ),
    (
      "flex_wrap_align_stretch_fits_one_row__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=150;h=100;fw=w#0,0,150,100(dir=r;bs=c;pos=r;w=50#100,0,50,100)(dir=r;bs=c;pos=r;w=50#50,0,50,100))",
    ),
    (
      "flex_wrap_children_with_min_main_overriding_flex_basis__border_box_ltr", "1|M,M|(pos=a;w=100;fw=w#0,0,100,100(pos=r;h=50;fb=50;mw=55#0,0,55,50)(pos=r;h=50;fb=50;mw=55#0,50,55,50))",
    ),
    (
      "flex_wrap_children_with_min_main_overriding_flex_basis__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;fw=w#0,0,100,100(dir=r;pos=r;h=50;fb=50;mw=55#45,0,55,50)(dir=r;pos=r;h=50;fb=50;mw=55#45,50,55,50))",
    ),
    (
      "flex_wrap_children_with_min_main_overriding_flex_basis__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=100;fw=w#0,0,100,100(bs=c;pos=r;h=50;fb=50;mw=55#0,0,55,50)(bs=c;pos=r;h=50;fb=50;mw=55#0,50,55,50))",
    ),
    (
      "flex_wrap_children_with_min_main_overriding_flex_basis__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=100;fw=w#0,0,100,100(dir=r;bs=c;pos=r;h=50;fb=50;mw=55#45,0,55,50)(dir=r;bs=c;pos=r;h=50;fb=50;mw=55#45,50,55,50))",
    ),
    (
      "flex_wrap_column_stretch_width_aspect_ratio_max_height__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;ac=fs;fd=c;fw=w#0,0,100,100(pos=r;w=st;h=20;xh=50;ar=1#0,0,100,20))",
    ),
    (
      "flex_wrap_column_stretch_width_aspect_ratio_max_height__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;ac=fs;fd=c;fw=w#0,0,100,100(dir=r;pos=r;w=st;h=20;xh=50;ar=1#0,0,100,20))",
    ),
    (
      "flex_wrap_column_stretch_width_aspect_ratio_max_height__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=100;h=100;ac=fs;fd=c;fw=w#0,0,100,100(bs=c;pos=r;w=st;h=20;xh=50;ar=1#0,0,100,20))",
    ),
    (
      "flex_wrap_column_stretch_width_aspect_ratio_max_height__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;ac=fs;fd=c;fw=w#0,0,100,100(dir=r;bs=c;pos=r;w=st;h=20;xh=50;ar=1#0,0,100,20))",
    ),
    (
      "flex_wrap_column_stretch_width_measured_against_container__border_box_ltr",
      "1|M,M|(pos=a;w=100;h=100;ac=fs;fd=c;fw=w#0,0,100,100(bs=c;pos=r;w=st;h=75;bt=3;br=3;bb=3;bl=3;tx=2#0,0,100,81)(bs=c;pos=r;w=st;h=75;bt=3;br=3;bb=3;bl=3;tx=2#100,0,100,81))",
    ),
    (
      "flex_wrap_column_stretch_width_measured_against_container__border_box_rtl",
      "1|M,M|(dir=r;pos=a;w=100;h=100;ac=fs;fd=c;fw=w#0,0,100,100(dir=r;bs=c;pos=r;w=st;h=75;bt=3;br=3;bb=3;bl=3;tx=2#0,0,100,81)(dir=r;bs=c;pos=r;w=st;h=75;bt=3;br=3;bb=3;bl=3;tx=2#-100,0,100,81))",
    ),
    (
      "flex_wrap_column_stretch_width_measured_against_container__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=100;h=100;ac=fs;fd=c;fw=w#0,0,100,100(bs=c;pos=r;w=st;h=75;bt=3;br=3;bb=3;bl=3;tx=2#0,0,100,81)(bs=c;pos=r;w=st;h=75;bt=3;br=3;bb=3;bl=3;tx=2#100,0,100,81))",
    ),
    (
      "flex_wrap_column_stretch_width_measured_against_container__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;ac=fs;fd=c;fw=w#0,0,100,100(dir=r;bs=c;pos=r;w=st;h=75;bt=3;br=3;bb=3;bl=3;tx=2#0,0,100,81)(dir=r;bs=c;pos=r;w=st;h=75;bt=3;br=3;bb=3;bl=3;tx=2#-100,0,100,81))",
    ),
    (
      "flex_wrap_column_stretch_width_wider_sibling_in_line__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;ac=fs;fd=c;fw=w#0,0,100,100(bs=c;pos=r;w=st;h=75;bt=3;br=3;bb=3;bl=3;tx=2#0,0,156,81)(bs=c;pos=r;w=150;bt=3;br=3;bb=3;bl=3#0,81,156,6)(bs=c;pos=r;w=st;h=75;bt=3;br=3;bb=3;bl=3;tx=2#156,0,100,81))",
    ),
    (
      "flex_wrap_column_stretch_width_wider_sibling_in_line__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;ac=fs;fd=c;fw=w#0,0,100,100(dir=r;bs=c;pos=r;w=st;h=75;bt=3;br=3;bb=3;bl=3;tx=2#-56,0,156,81)(dir=r;bs=c;pos=r;w=150;bt=3;br=3;bb=3;bl=3#-56,81,156,6)(dir=r;bs=c;pos=r;w=st;h=75;bt=3;br=3;bb=3;bl=3;tx=2#-156,0,100,81))",
    ),
    (
      "flex_wrap_column_stretch_width_wider_sibling_in_line__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;ac=fs;fd=c;fw=w#0,0,100,100(bs=c;pos=r;w=st;h=75;bt=3;br=3;bb=3;bl=3;tx=2#0,0,156,81)(bs=c;pos=r;w=150;bt=3;br=3;bb=3;bl=3#0,81,156,6)(bs=c;pos=r;w=st;h=75;bt=3;br=3;bb=3;bl=3;tx=2#156,0,100,81))",
    ),
    (
      "flex_wrap_column_stretch_width_wider_sibling_in_line__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;ac=fs;fd=c;fw=w#0,0,100,100(dir=r;bs=c;pos=r;w=st;h=75;bt=3;br=3;bb=3;bl=3;tx=2#-56,0,156,81)(dir=r;bs=c;pos=r;w=150;bt=3;br=3;bb=3;bl=3#-56,81,156,6)(dir=r;bs=c;pos=r;w=st;h=75;bt=3;br=3;bb=3;bl=3;tx=2#-156,0,100,81))",
    ),
    (
      "flex_wrap_direction_rtl__border_box_ltr", "1|M,M|(dir=r;pos=a;w=100;h=100;fw=w#0,0,100,100(pos=r;w=40;h=20#60,0,40,20)(pos=r;w=40;h=20#20,0,40,20)(pos=r;w=40;h=20#60,50,40,20))",
    ),
    (
      "flex_wrap_direction_rtl__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;fw=w#0,0,100,100(dir=r;pos=r;w=40;h=20#60,0,40,20)(dir=r;pos=r;w=40;h=20#20,0,40,20)(dir=r;pos=r;w=40;h=20#60,50,40,20))",
    ),
    (
      "flex_wrap_direction_rtl__content_box_ltr", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;fw=w#0,0,100,100(bs=c;pos=r;w=40;h=20#60,0,40,20)(bs=c;pos=r;w=40;h=20#20,0,40,20)(bs=c;pos=r;w=40;h=20#60,50,40,20))",
    ),
    (
      "flex_wrap_direction_rtl__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;fw=w#0,0,100,100(dir=r;bs=c;pos=r;w=40;h=20#60,0,40,20)(dir=r;bs=c;pos=r;w=40;h=20#20,0,40,20)(dir=r;bs=c;pos=r;w=40;h=20#60,50,40,20))",
    ),
    (
      "flex_wrap_reverse_direction_rtl__border_box_ltr", "1|M,M|(dir=r;pos=a;w=100;h=100;fw=wr#0,0,100,100(pos=r;w=40;h=20#60,80,40,20)(pos=r;w=40;h=20#20,80,40,20)(pos=r;w=40;h=20#60,30,40,20))",
    ),
    (
      "flex_wrap_reverse_direction_rtl__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;fw=wr#0,0,100,100(dir=r;pos=r;w=40;h=20#60,80,40,20)(dir=r;pos=r;w=40;h=20#20,80,40,20)(dir=r;pos=r;w=40;h=20#60,30,40,20))",
    ),
    (
      "flex_wrap_reverse_direction_rtl__content_box_ltr", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;fw=wr#0,0,100,100(bs=c;pos=r;w=40;h=20#60,80,40,20)(bs=c;pos=r;w=40;h=20#20,80,40,20)(bs=c;pos=r;w=40;h=20#60,30,40,20))",
    ),
    (
      "flex_wrap_reverse_direction_rtl__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;fw=wr#0,0,100,100(dir=r;bs=c;pos=r;w=40;h=20#60,80,40,20)(dir=r;bs=c;pos=r;w=40;h=20#20,80,40,20)(dir=r;bs=c;pos=r;w=40;h=20#60,30,40,20))",
    ),
    (
      "flex_wrap_row_stretch_height_aspect_ratio_max_width__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;ac=fs;fw=w#0,0,100,100(pos=r;w=20;h=st;xw=50;ar=1#0,0,20,100))",
    ),
    (
      "flex_wrap_row_stretch_height_aspect_ratio_max_width__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;ac=fs;fw=w#0,0,100,100(dir=r;pos=r;w=20;h=st;xw=50;ar=1#80,0,20,100))",
    ),
    (
      "flex_wrap_row_stretch_height_aspect_ratio_max_width__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;ac=fs;fw=w#0,0,100,100(bs=c;pos=r;w=20;h=st;xw=50;ar=1#0,0,20,100))",
    ),
    (
      "flex_wrap_row_stretch_height_aspect_ratio_max_width__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;ac=fs;fw=w#0,0,100,100(dir=r;bs=c;pos=r;w=20;h=st;xw=50;ar=1#80,0,20,100))",
    ),
    (
      "flex_wrap_row_stretch_height_measured_against_container__border_box_ltr",
      "1|M,M|(pos=a;w=100;h=100;ac=fs;fw=w#0,0,100,100(bs=c;pos=r;w=75;h=st;bt=3;br=3;bb=3;bl=3;tx=2#0,0,81,100)(bs=c;pos=r;w=75;h=st;bt=3;br=3;bb=3;bl=3;tx=2#0,100,81,100))",
    ),
    (
      "flex_wrap_row_stretch_height_measured_against_container__border_box_rtl",
      "1|M,M|(dir=r;pos=a;w=100;h=100;ac=fs;fw=w#0,0,100,100(dir=r;bs=c;pos=r;w=75;h=st;bt=3;br=3;bb=3;bl=3;tx=2#19,0,81,100)(dir=r;bs=c;pos=r;w=75;h=st;bt=3;br=3;bb=3;bl=3;tx=2#19,100,81,100))",
    ),
    (
      "flex_wrap_row_stretch_height_measured_against_container__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=100;h=100;ac=fs;fw=w#0,0,100,100(bs=c;pos=r;w=75;h=st;bt=3;br=3;bb=3;bl=3;tx=2#0,0,81,100)(bs=c;pos=r;w=75;h=st;bt=3;br=3;bb=3;bl=3;tx=2#0,100,81,100))",
    ),
    (
      "flex_wrap_row_stretch_height_measured_against_container__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;ac=fs;fw=w#0,0,100,100(dir=r;bs=c;pos=r;w=75;h=st;bt=3;br=3;bb=3;bl=3;tx=2#19,0,81,100)(dir=r;bs=c;pos=r;w=75;h=st;bt=3;br=3;bb=3;bl=3;tx=2#19,100,81,100))",
    ),
    (
      "flex_wrap_wrap_to_child_height__border_box_ltr", "1|M,M|(pos=a;fd=c#0,0,100,200(pos=r;ai=fs;fw=w#0,0,100,100(pos=r;w=100;fd=c#0,0,100,100(pos=r;w=100;h=100#0,0,100,100)))(pos=r;w=100;h=100#0,100,100,100))",
    ),
    (
      "flex_wrap_wrap_to_child_height__border_box_rtl", "1|M,M|(dir=r;pos=a;fd=c#0,0,100,200(dir=r;pos=r;ai=fs;fw=w#0,0,100,100(dir=r;pos=r;w=100;fd=c#0,0,100,100(dir=r;pos=r;w=100;h=100#0,0,100,100)))(dir=r;pos=r;w=100;h=100#0,100,100,100))",
    ),
    (
      "flex_wrap_wrap_to_child_height__content_box_ltr", "1|M,M|(bs=c;pos=a;fd=c#0,0,100,200(bs=c;pos=r;ai=fs;fw=w#0,0,100,100(bs=c;pos=r;w=100;fd=c#0,0,100,100(bs=c;pos=r;w=100;h=100#0,0,100,100)))(bs=c;pos=r;w=100;h=100#0,100,100,100))",
    ),
    (
      "flex_wrap_wrap_to_child_height__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;fd=c#0,0,100,200(dir=r;bs=c;pos=r;ai=fs;fw=w#0,0,100,100(dir=r;bs=c;pos=r;w=100;fd=c#0,0,100,100(dir=r;bs=c;pos=r;w=100;h=100#0,0,100,100)))(dir=r;bs=c;pos=r;w=100;h=100#0,100,100,100))",
    ),
    (
      "gap_column_gap_child_margins__border_box_ltr", "1|M,M|(pos=a;w=80;h=100;cg=10#0,0,80,100(pos=r;fb=0%;mr=2;ml=2;fg=1#2,0,2,100)(pos=r;fb=0%;mr=10;ml=10;fg=1#26,0,2,100)(pos=r;fb=0%;mr=15;ml=15;fg=1#63,0,2,100))",
    ),
    (
      "gap_column_gap_child_margins__border_box_rtl", "1|M,M|(dir=r;pos=a;w=80;h=100;cg=10#0,0,80,100(dir=r;pos=r;fb=0%;mr=2;ml=2;fg=1#76,0,2,100)(dir=r;pos=r;fb=0%;mr=10;ml=10;fg=1#52,0,2,100)(dir=r;pos=r;fb=0%;mr=15;ml=15;fg=1#15,0,2,100))",
    ),
    (
      "gap_column_gap_child_margins__content_box_ltr", "1|M,M|(bs=c;pos=a;w=80;h=100;cg=10#0,0,80,100(bs=c;pos=r;fb=0%;mr=2;ml=2;fg=1#2,0,2,100)(bs=c;pos=r;fb=0%;mr=10;ml=10;fg=1#26,0,2,100)(bs=c;pos=r;fb=0%;mr=15;ml=15;fg=1#63,0,2,100))",
    ),
    (
      "gap_column_gap_child_margins__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=80;h=100;cg=10#0,0,80,100(dir=r;bs=c;pos=r;fb=0%;mr=2;ml=2;fg=1#76,0,2,100)(dir=r;bs=c;pos=r;fb=0%;mr=10;ml=10;fg=1#52,0,2,100)(dir=r;bs=c;pos=r;fb=0%;mr=15;ml=15;fg=1#15,0,2,100))",
    ),
    (
      "gap_column_gap_determines_parent_width__border_box_ltr", "1|M,M|(pos=a;h=100;cg=10;ai=st#0,0,80,100(pos=r;w=10#0,0,10,100)(pos=r;w=20#20,0,20,100)(pos=r;w=30#50,0,30,100))",
    ),
    (
      "gap_column_gap_determines_parent_width__border_box_rtl", "1|M,M|(dir=r;pos=a;h=100;cg=10;ai=st#0,0,80,100(dir=r;pos=r;w=10#70,0,10,100)(dir=r;pos=r;w=20#40,0,20,100)(dir=r;pos=r;w=30#0,0,30,100))",
    ),
    (
      "gap_column_gap_determines_parent_width__content_box_ltr", "1|M,M|(bs=c;pos=a;h=100;cg=10;ai=st#0,0,80,100(bs=c;pos=r;w=10#0,0,10,100)(bs=c;pos=r;w=20#20,0,20,100)(bs=c;pos=r;w=30#50,0,30,100))",
    ),
    (
      "gap_column_gap_determines_parent_width__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;h=100;cg=10;ai=st#0,0,80,100(dir=r;bs=c;pos=r;w=10#70,0,10,100)(dir=r;bs=c;pos=r;w=20#40,0,20,100)(dir=r;bs=c;pos=r;w=30#0,0,30,100))",
    ),
    (
      "gap_column_gap_flexible__border_box_ltr", "1|M,M|(pos=a;w=80;h=100;cg=10;rg=20#0,0,80,100(pos=r;fb=0%;fg=1#0,0,20,100)(pos=r;fb=0%;fg=1#30,0,20,100)(pos=r;fb=0%;fg=1#60,0,20,100))",
    ),
    (
      "gap_column_gap_flexible__border_box_rtl", "1|M,M|(dir=r;pos=a;w=80;h=100;cg=10;rg=20#0,0,80,100(dir=r;pos=r;fb=0%;fg=1#60,0,20,100)(dir=r;pos=r;fb=0%;fg=1#30,0,20,100)(dir=r;pos=r;fb=0%;fg=1#0,0,20,100))",
    ),
    (
      "gap_column_gap_flexible__content_box_ltr", "1|M,M|(bs=c;pos=a;w=80;h=100;cg=10;rg=20#0,0,80,100(bs=c;pos=r;fb=0%;fg=1#0,0,20,100)(bs=c;pos=r;fb=0%;fg=1#30,0,20,100)(bs=c;pos=r;fb=0%;fg=1#60,0,20,100))",
    ),
    (
      "gap_column_gap_flexible__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=80;h=100;cg=10;rg=20#0,0,80,100(dir=r;bs=c;pos=r;fb=0%;fg=1#60,0,20,100)(dir=r;bs=c;pos=r;fb=0%;fg=1#30,0,20,100)(dir=r;bs=c;pos=r;fb=0%;fg=1#0,0,20,100))",
    ),
    (
      "gap_column_gap_flexible_undefined_parent__border_box_ltr", "1|M,M|(pos=a;h=100;cg=10;rg=20#0,0,20,100(pos=r;fb=0%;fg=1#0,0,0,100)(pos=r;fb=0%;fg=1#10,0,0,100)(pos=r;fb=0%;fg=1#20,0,0,100))",
    ),
    (
      "gap_column_gap_flexible_undefined_parent__border_box_rtl", "1|M,M|(dir=r;pos=a;h=100;cg=10;rg=20#0,0,20,100(dir=r;pos=r;fb=0%;fg=1#20,0,0,100)(dir=r;pos=r;fb=0%;fg=1#10,0,0,100)(dir=r;pos=r;fb=0%;fg=1#0,0,0,100))",
    ),
    (
      "gap_column_gap_flexible_undefined_parent__content_box_ltr", "1|M,M|(bs=c;pos=a;h=100;cg=10;rg=20#0,0,20,100(bs=c;pos=r;fb=0%;fg=1#0,0,0,100)(bs=c;pos=r;fb=0%;fg=1#10,0,0,100)(bs=c;pos=r;fb=0%;fg=1#20,0,0,100))",
    ),
    (
      "gap_column_gap_flexible_undefined_parent__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;h=100;cg=10;rg=20#0,0,20,100(dir=r;bs=c;pos=r;fb=0%;fg=1#20,0,0,100)(dir=r;bs=c;pos=r;fb=0%;fg=1#10,0,0,100)(dir=r;bs=c;pos=r;fb=0%;fg=1#0,0,0,100))",
    ),
    (
      "gap_column_gap_inflexible__border_box_ltr", "1|M,M|(pos=a;w=80;h=100;cg=10#0,0,80,100(pos=r;w=20#0,0,20,100)(pos=r;w=20#30,0,20,100)(pos=r;w=20#60,0,20,100))",
    ),
    (
      "gap_column_gap_inflexible__border_box_rtl", "1|M,M|(dir=r;pos=a;w=80;h=100;cg=10#0,0,80,100(dir=r;pos=r;w=20#60,0,20,100)(dir=r;pos=r;w=20#30,0,20,100)(dir=r;pos=r;w=20#0,0,20,100))",
    ),
    (
      "gap_column_gap_inflexible__content_box_ltr", "1|M,M|(bs=c;pos=a;w=80;h=100;cg=10#0,0,80,100(bs=c;pos=r;w=20#0,0,20,100)(bs=c;pos=r;w=20#30,0,20,100)(bs=c;pos=r;w=20#60,0,20,100))",
    ),
    (
      "gap_column_gap_inflexible__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=80;h=100;cg=10#0,0,80,100(dir=r;bs=c;pos=r;w=20#60,0,20,100)(dir=r;bs=c;pos=r;w=20#30,0,20,100)(dir=r;bs=c;pos=r;w=20#0,0,20,100))",
    ),
    (
      "gap_column_gap_inflexible_undefined_parent__border_box_ltr", "1|M,M|(pos=a;h=100;cg=10#0,0,80,100(pos=r;w=20#0,0,20,100)(pos=r;w=20#30,0,20,100)(pos=r;w=20#60,0,20,100))",
    ),
    (
      "gap_column_gap_inflexible_undefined_parent__border_box_rtl", "1|M,M|(dir=r;pos=a;h=100;cg=10#0,0,80,100(dir=r;pos=r;w=20#60,0,20,100)(dir=r;pos=r;w=20#30,0,20,100)(dir=r;pos=r;w=20#0,0,20,100))",
    ),
    (
      "gap_column_gap_inflexible_undefined_parent__content_box_ltr", "1|M,M|(bs=c;pos=a;h=100;cg=10#0,0,80,100(bs=c;pos=r;w=20#0,0,20,100)(bs=c;pos=r;w=20#30,0,20,100)(bs=c;pos=r;w=20#60,0,20,100))",
    ),
    (
      "gap_column_gap_inflexible_undefined_parent__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;h=100;cg=10#0,0,80,100(dir=r;bs=c;pos=r;w=20#60,0,20,100)(dir=r;bs=c;pos=r;w=20#30,0,20,100)(dir=r;bs=c;pos=r;w=20#0,0,20,100))",
    ),
    (
      "gap_column_gap_justify_center__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;cg=10;jc=c#0,0,100,100(pos=r;w=20#10,0,20,100)(pos=r;w=20#40,0,20,100)(pos=r;w=20#70,0,20,100))",
    ),
    (
      "gap_column_gap_justify_center__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;cg=10;jc=c#0,0,100,100(dir=r;pos=r;w=20#70,0,20,100)(dir=r;pos=r;w=20#40,0,20,100)(dir=r;pos=r;w=20#10,0,20,100))",
    ),
    (
      "gap_column_gap_justify_center__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;cg=10;jc=c#0,0,100,100(bs=c;pos=r;w=20#10,0,20,100)(bs=c;pos=r;w=20#40,0,20,100)(bs=c;pos=r;w=20#70,0,20,100))",
    ),
    (
      "gap_column_gap_justify_center__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;cg=10;jc=c#0,0,100,100(dir=r;bs=c;pos=r;w=20#70,0,20,100)(dir=r;bs=c;pos=r;w=20#40,0,20,100)(dir=r;bs=c;pos=r;w=20#10,0,20,100))",
    ),
    (
      "gap_column_gap_justify_flex_end__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;cg=10;jc=fe#0,0,100,100(pos=r;w=20#20,0,20,100)(pos=r;w=20#50,0,20,100)(pos=r;w=20#80,0,20,100))",
    ),
    (
      "gap_column_gap_justify_flex_end__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;cg=10;jc=fe#0,0,100,100(dir=r;pos=r;w=20#60,0,20,100)(dir=r;pos=r;w=20#30,0,20,100)(dir=r;pos=r;w=20#0,0,20,100))",
    ),
    (
      "gap_column_gap_justify_flex_end__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;cg=10;jc=fe#0,0,100,100(bs=c;pos=r;w=20#20,0,20,100)(bs=c;pos=r;w=20#50,0,20,100)(bs=c;pos=r;w=20#80,0,20,100))",
    ),
    (
      "gap_column_gap_justify_flex_end__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;cg=10;jc=fe#0,0,100,100(dir=r;bs=c;pos=r;w=20#60,0,20,100)(dir=r;bs=c;pos=r;w=20#30,0,20,100)(dir=r;bs=c;pos=r;w=20#0,0,20,100))",
    ),
    (
      "gap_column_gap_justify_flex_start__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;cg=10;jc=fs#0,0,100,100(pos=r;w=20#0,0,20,100)(pos=r;w=20#30,0,20,100)(pos=r;w=20#60,0,20,100))",
    ),
    (
      "gap_column_gap_justify_flex_start__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;cg=10;jc=fs#0,0,100,100(dir=r;pos=r;w=20#80,0,20,100)(dir=r;pos=r;w=20#50,0,20,100)(dir=r;pos=r;w=20#20,0,20,100))",
    ),
    (
      "gap_column_gap_justify_flex_start__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;cg=10;jc=fs#0,0,100,100(bs=c;pos=r;w=20#0,0,20,100)(bs=c;pos=r;w=20#30,0,20,100)(bs=c;pos=r;w=20#60,0,20,100))",
    ),
    (
      "gap_column_gap_justify_flex_start__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;cg=10;jc=fs#0,0,100,100(dir=r;bs=c;pos=r;w=20#80,0,20,100)(dir=r;bs=c;pos=r;w=20#50,0,20,100)(dir=r;bs=c;pos=r;w=20#20,0,20,100))",
    ),
    (
      "gap_column_gap_justify_space_around__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;cg=10;jc=sa#0,0,100,100(pos=r;w=20#3,0,20,100)(pos=r;w=20#40,0,20,100)(pos=r;w=20#77,0,20,100))",
    ),
    (
      "gap_column_gap_justify_space_around__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;cg=10;jc=sa#0,0,100,100(dir=r;pos=r;w=20#77,0,20,100)(dir=r;pos=r;w=20#40,0,20,100)(dir=r;pos=r;w=20#3,0,20,100))",
    ),
    (
      "gap_column_gap_justify_space_around__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;cg=10;jc=sa#0,0,100,100(bs=c;pos=r;w=20#3,0,20,100)(bs=c;pos=r;w=20#40,0,20,100)(bs=c;pos=r;w=20#77,0,20,100))",
    ),
    (
      "gap_column_gap_justify_space_around__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;cg=10;jc=sa#0,0,100,100(dir=r;bs=c;pos=r;w=20#77,0,20,100)(dir=r;bs=c;pos=r;w=20#40,0,20,100)(dir=r;bs=c;pos=r;w=20#3,0,20,100))",
    ),
    (
      "gap_column_gap_justify_space_between__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;cg=10;jc=sb#0,0,100,100(pos=r;w=20#0,0,20,100)(pos=r;w=20#40,0,20,100)(pos=r;w=20#80,0,20,100))",
    ),
    (
      "gap_column_gap_justify_space_between__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;cg=10;jc=sb#0,0,100,100(dir=r;pos=r;w=20#80,0,20,100)(dir=r;pos=r;w=20#40,0,20,100)(dir=r;pos=r;w=20#0,0,20,100))",
    ),
    (
      "gap_column_gap_justify_space_between__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;cg=10;jc=sb#0,0,100,100(bs=c;pos=r;w=20#0,0,20,100)(bs=c;pos=r;w=20#40,0,20,100)(bs=c;pos=r;w=20#80,0,20,100))",
    ),
    (
      "gap_column_gap_justify_space_between__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;cg=10;jc=sb#0,0,100,100(dir=r;bs=c;pos=r;w=20#80,0,20,100)(dir=r;bs=c;pos=r;w=20#40,0,20,100)(dir=r;bs=c;pos=r;w=20#0,0,20,100))",
    ),
    (
      "gap_column_gap_justify_space_evenly__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;cg=10;jc=se#0,0,100,100(pos=r;w=20#5,0,20,100)(pos=r;w=20#40,0,20,100)(pos=r;w=20#75,0,20,100))",
    ),
    (
      "gap_column_gap_justify_space_evenly__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;cg=10;jc=se#0,0,100,100(dir=r;pos=r;w=20#75,0,20,100)(dir=r;pos=r;w=20#40,0,20,100)(dir=r;pos=r;w=20#5,0,20,100))",
    ),
    (
      "gap_column_gap_justify_space_evenly__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;cg=10;jc=se#0,0,100,100(bs=c;pos=r;w=20#5,0,20,100)(bs=c;pos=r;w=20#40,0,20,100)(bs=c;pos=r;w=20#75,0,20,100))",
    ),
    (
      "gap_column_gap_justify_space_evenly__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;cg=10;jc=se#0,0,100,100(dir=r;bs=c;pos=r;w=20#75,0,20,100)(dir=r;bs=c;pos=r;w=20#40,0,20,100)(dir=r;bs=c;pos=r;w=20#5,0,20,100))",
    ),
    (
      "gap_column_gap_mixed_flexible__border_box_ltr", "1|M,M|(pos=a;w=80;h=100;cg=10#0,0,80,100(pos=r;w=20#0,0,20,100)(pos=r;fb=0%;fg=1#30,0,20,100)(pos=r;w=20#60,0,20,100))",
    ),
    (
      "gap_column_gap_mixed_flexible__border_box_rtl", "1|M,M|(dir=r;pos=a;w=80;h=100;cg=10#0,0,80,100(dir=r;pos=r;w=20#60,0,20,100)(dir=r;pos=r;fb=0%;fg=1#30,0,20,100)(dir=r;pos=r;w=20#0,0,20,100))",
    ),
    (
      "gap_column_gap_mixed_flexible__content_box_ltr", "1|M,M|(bs=c;pos=a;w=80;h=100;cg=10#0,0,80,100(bs=c;pos=r;w=20#0,0,20,100)(bs=c;pos=r;fb=0%;fg=1#30,0,20,100)(bs=c;pos=r;w=20#60,0,20,100))",
    ),
    (
      "gap_column_gap_mixed_flexible__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=80;h=100;cg=10#0,0,80,100(dir=r;bs=c;pos=r;w=20#60,0,20,100)(dir=r;bs=c;pos=r;fb=0%;fg=1#30,0,20,100)(dir=r;bs=c;pos=r;w=20#0,0,20,100))",
    ),
    (
      "gap_column_gap_percentage_cyclic_partially_shrinkable__border_box_ltr", "1|M,M|(pos=a;cg=50%#0,0,60,40(pos=r;w=20;h=40;fs=0#0,0,20,40)(pos=r;w=20;h=40#50,0,0,40)(pos=r;w=20;h=40;fs=0#80,0,20,40))",
    ),
    (
      "gap_column_gap_percentage_cyclic_partially_shrinkable__border_box_rtl", "1|M,M|(dir=r;pos=a;cg=50%#0,0,60,40(dir=r;pos=r;w=20;h=40;fs=0#40,0,20,40)(dir=r;pos=r;w=20;h=40#10,0,0,40)(dir=r;pos=r;w=20;h=40;fs=0#-40,0,20,40))",
    ),
    (
      "gap_column_gap_percentage_cyclic_partially_shrinkable__content_box_ltr", "1|M,M|(bs=c;pos=a;cg=50%#0,0,60,40(bs=c;pos=r;w=20;h=40;fs=0#0,0,20,40)(bs=c;pos=r;w=20;h=40#50,0,0,40)(bs=c;pos=r;w=20;h=40;fs=0#80,0,20,40))",
    ),
    (
      "gap_column_gap_percentage_cyclic_partially_shrinkable__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;cg=50%#0,0,60,40(dir=r;bs=c;pos=r;w=20;h=40;fs=0#40,0,20,40)(dir=r;bs=c;pos=r;w=20;h=40#10,0,0,40)(dir=r;bs=c;pos=r;w=20;h=40;fs=0#-40,0,20,40))",
    ),
    (
      "gap_column_gap_percentage_cyclic_shrinkable__border_box_ltr", "1|M,M|(pos=a;cg=20%#0,0,60,40(pos=r;w=20;h=40#0,0,12,40)(pos=r;w=20;h=40#24,0,12,40)(pos=r;w=20;h=40#48,0,12,40))",
    ),
    (
      "gap_column_gap_percentage_cyclic_shrinkable__border_box_rtl", "1|M,M|(dir=r;pos=a;cg=20%#0,0,60,40(dir=r;pos=r;w=20;h=40#48,0,12,40)(dir=r;pos=r;w=20;h=40#24,0,12,40)(dir=r;pos=r;w=20;h=40#0,0,12,40))",
    ),
    (
      "gap_column_gap_percentage_cyclic_shrinkable__content_box_ltr", "1|M,M|(bs=c;pos=a;cg=20%#0,0,60,40(bs=c;pos=r;w=20;h=40#0,0,12,40)(bs=c;pos=r;w=20;h=40#24,0,12,40)(bs=c;pos=r;w=20;h=40#48,0,12,40))",
    ),
    (
      "gap_column_gap_percentage_cyclic_shrinkable__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;cg=20%#0,0,60,40(dir=r;bs=c;pos=r;w=20;h=40#48,0,12,40)(dir=r;bs=c;pos=r;w=20;h=40#24,0,12,40)(dir=r;bs=c;pos=r;w=20;h=40#0,0,12,40))",
    ),
    (
      "gap_column_gap_percentage_cyclic_unshrinkable__border_box_ltr", "1|M,M|(pos=a;cg=20%#0,0,60,40(pos=r;w=20;h=40;fs=0#0,0,20,40)(pos=r;w=20;h=40;fs=0#32,0,20,40)(pos=r;w=20;h=40;fs=0#64,0,20,40))",
    ),
    (
      "gap_column_gap_percentage_cyclic_unshrinkable__border_box_rtl", "1|M,M|(dir=r;pos=a;cg=20%#0,0,60,40(dir=r;pos=r;w=20;h=40;fs=0#40,0,20,40)(dir=r;pos=r;w=20;h=40;fs=0#8,0,20,40)(dir=r;pos=r;w=20;h=40;fs=0#-24,0,20,40))",
    ),
    (
      "gap_column_gap_percentage_cyclic_unshrinkable__content_box_ltr", "1|M,M|(bs=c;pos=a;cg=20%#0,0,60,40(bs=c;pos=r;w=20;h=40;fs=0#0,0,20,40)(bs=c;pos=r;w=20;h=40;fs=0#32,0,20,40)(bs=c;pos=r;w=20;h=40;fs=0#64,0,20,40))",
    ),
    (
      "gap_column_gap_percentage_cyclic_unshrinkable__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;cg=20%#0,0,60,40(dir=r;bs=c;pos=r;w=20;h=40;fs=0#40,0,20,40)(dir=r;bs=c;pos=r;w=20;h=40;fs=0#8,0,20,40)(dir=r;bs=c;pos=r;w=20;h=40;fs=0#-24,0,20,40))",
    ),
    (
      "gap_column_gap_percentage_flexible__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;cg=10%;rg=20#0,0,100,100(pos=r;fb=0%;fg=1#0,0,27,100)(pos=r;fb=0%;fg=1#37,0,26,100)(pos=r;fb=0%;fg=1#73,0,27,100))",
    ),
    (
      "gap_column_gap_percentage_flexible__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;cg=10%;rg=20#0,0,100,100(dir=r;pos=r;fb=0%;fg=1#73,0,27,100)(dir=r;pos=r;fb=0%;fg=1#37,0,26,100)(dir=r;pos=r;fb=0%;fg=1#0,0,27,100))",
    ),
    (
      "gap_column_gap_percentage_flexible__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;cg=10%;rg=20#0,0,100,100(bs=c;pos=r;fb=0%;fg=1#0,0,27,100)(bs=c;pos=r;fb=0%;fg=1#37,0,26,100)(bs=c;pos=r;fb=0%;fg=1#73,0,27,100))",
    ),
    (
      "gap_column_gap_percentage_flexible__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;cg=10%;rg=20#0,0,100,100(dir=r;bs=c;pos=r;fb=0%;fg=1#73,0,27,100)(dir=r;bs=c;pos=r;fb=0%;fg=1#37,0,26,100)(dir=r;bs=c;pos=r;fb=0%;fg=1#0,0,27,100))",
    ),
    (
      "gap_column_gap_percentage_flexible_with_padding__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;pt=10;pr=10;pb=10;pl=10;cg=10%;rg=20#0,0,100,100(pos=r;fb=0%;fg=1#10,10,21,80)(pos=r;fb=0%;fg=1#39,10,22,80)(pos=r;fb=0%;fg=1#69,10,21,80))",
    ),
    (
      "gap_column_gap_percentage_flexible_with_padding__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;pt=10;pr=10;pb=10;pl=10;cg=10%;rg=20#0,0,100,100(dir=r;pos=r;fb=0%;fg=1#69,10,21,80)(dir=r;pos=r;fb=0%;fg=1#39,10,22,80)(dir=r;pos=r;fb=0%;fg=1#10,10,21,80))",
    ),
    (
      "gap_column_gap_percentage_flexible_with_padding__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;pt=10;pr=10;pb=10;pl=10;cg=10%;rg=20#0,0,120,120(bs=c;pos=r;fb=0%;fg=1#10,10,27,100)(bs=c;pos=r;fb=0%;fg=1#47,10,26,100)(bs=c;pos=r;fb=0%;fg=1#83,10,27,100))",
    ),
    (
      "gap_column_gap_percentage_flexible_with_padding__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;pt=10;pr=10;pb=10;pl=10;cg=10%;rg=20#0,0,120,120(dir=r;bs=c;pos=r;fb=0%;fg=1#83,10,27,100)(dir=r;bs=c;pos=r;fb=0%;fg=1#47,10,26,100)(dir=r;bs=c;pos=r;fb=0%;fg=1#10,10,27,100))",
    ),
    (
      "gap_column_gap_percentage_inflexible__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;cg=20%#0,0,100,100(pos=r;w=20#0,0,20,100)(pos=r;w=20#40,0,20,100)(pos=r;w=20#80,0,20,100))",
    ),
    (
      "gap_column_gap_percentage_inflexible__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;cg=20%#0,0,100,100(dir=r;pos=r;w=20#80,0,20,100)(dir=r;pos=r;w=20#40,0,20,100)(dir=r;pos=r;w=20#0,0,20,100))",
    ),
    (
      "gap_column_gap_percentage_inflexible__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;cg=20%#0,0,100,100(bs=c;pos=r;w=20#0,0,20,100)(bs=c;pos=r;w=20#40,0,20,100)(bs=c;pos=r;w=20#80,0,20,100))",
    ),
    (
      "gap_column_gap_percentage_inflexible__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;cg=20%#0,0,100,100(dir=r;bs=c;pos=r;w=20#80,0,20,100)(dir=r;bs=c;pos=r;w=20#40,0,20,100)(dir=r;bs=c;pos=r;w=20#0,0,20,100))",
    ),
    (
      "gap_column_gap_row_gap_wrapping__border_box_ltr", "1|M,M|(pos=a;w=80;cg=10;rg=20;fw=w#0,0,80,100(pos=r;w=20;h=20#0,0,20,20)(pos=r;w=20;h=20#30,0,20,20)(pos=r;w=20;h=20#60,0,20,20)(pos=r;w=20;h=20#0,40,20,20)(pos=r;w=20;h=20#30,40,20,20)(pos=r;w=20;h=20#60,40,20,20)(pos=r;w=20;h=20#0,80,20,20)(pos=r;w=20;h=20#30,80,20,20)(pos=r;w=20;h=20#60,80,20,20))",
    ),
    (
      "gap_column_gap_row_gap_wrapping__border_box_rtl", "1|M,M|(dir=r;pos=a;w=80;cg=10;rg=20;fw=w#0,0,80,100(dir=r;pos=r;w=20;h=20#60,0,20,20)(dir=r;pos=r;w=20;h=20#30,0,20,20)(dir=r;pos=r;w=20;h=20#0,0,20,20)(dir=r;pos=r;w=20;h=20#60,40,20,20)(dir=r;pos=r;w=20;h=20#30,40,20,20)(dir=r;pos=r;w=20;h=20#0,40,20,20)(dir=r;pos=r;w=20;h=20#60,80,20,20)(dir=r;pos=r;w=20;h=20#30,80,20,20)(dir=r;pos=r;w=20;h=20#0,80,20,20))",
    ),
    (
      "gap_column_gap_row_gap_wrapping__content_box_ltr", "1|M,M|(bs=c;pos=a;w=80;cg=10;rg=20;fw=w#0,0,80,100(bs=c;pos=r;w=20;h=20#0,0,20,20)(bs=c;pos=r;w=20;h=20#30,0,20,20)(bs=c;pos=r;w=20;h=20#60,0,20,20)(bs=c;pos=r;w=20;h=20#0,40,20,20)(bs=c;pos=r;w=20;h=20#30,40,20,20)(bs=c;pos=r;w=20;h=20#60,40,20,20)(bs=c;pos=r;w=20;h=20#0,80,20,20)(bs=c;pos=r;w=20;h=20#30,80,20,20)(bs=c;pos=r;w=20;h=20#60,80,20,20))",
    ),
    (
      "gap_column_gap_row_gap_wrapping__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=80;cg=10;rg=20;fw=w#0,0,80,100(dir=r;bs=c;pos=r;w=20;h=20#60,0,20,20)(dir=r;bs=c;pos=r;w=20;h=20#30,0,20,20)(dir=r;bs=c;pos=r;w=20;h=20#0,0,20,20)(dir=r;bs=c;pos=r;w=20;h=20#60,40,20,20)(dir=r;bs=c;pos=r;w=20;h=20#30,40,20,20)(dir=r;bs=c;pos=r;w=20;h=20#0,40,20,20)(dir=r;bs=c;pos=r;w=20;h=20#60,80,20,20)(dir=r;bs=c;pos=r;w=20;h=20#30,80,20,20)(dir=r;bs=c;pos=r;w=20;h=20#0,80,20,20))",
    ),
    (
      "gap_column_gap_start_index__border_box_ltr", "1|M,M|(pos=a;w=80;cg=10;rg=20;fw=w#0,0,80,20(pos=a;w=20;h=20#0,0,20,20)(pos=r;w=20;h=20#0,0,20,20)(pos=r;w=20;h=20#30,0,20,20)(pos=r;w=20;h=20#60,0,20,20))",
    ),
    (
      "gap_column_gap_start_index__border_box_rtl", "1|M,M|(dir=r;pos=a;w=80;cg=10;rg=20;fw=w#0,0,80,20(dir=r;pos=a;w=20;h=20#60,0,20,20)(dir=r;pos=r;w=20;h=20#60,0,20,20)(dir=r;pos=r;w=20;h=20#30,0,20,20)(dir=r;pos=r;w=20;h=20#0,0,20,20))",
    ),
    (
      "gap_column_gap_start_index__content_box_ltr", "1|M,M|(bs=c;pos=a;w=80;cg=10;rg=20;fw=w#0,0,80,20(bs=c;pos=a;w=20;h=20#0,0,20,20)(bs=c;pos=r;w=20;h=20#0,0,20,20)(bs=c;pos=r;w=20;h=20#30,0,20,20)(bs=c;pos=r;w=20;h=20#60,0,20,20))",
    ),
    (
      "gap_column_gap_start_index__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=80;cg=10;rg=20;fw=w#0,0,80,20(dir=r;bs=c;pos=a;w=20;h=20#60,0,20,20)(dir=r;bs=c;pos=r;w=20;h=20#60,0,20,20)(dir=r;bs=c;pos=r;w=20;h=20#30,0,20,20)(dir=r;bs=c;pos=r;w=20;h=20#0,0,20,20))",
    ),
    (
      "gap_column_gap_wrap_align_center__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;cg=10;rg=20;ac=c;fw=w#0,0,100,100(pos=r;w=20;h=20#0,20,20,20)(pos=r;w=20;h=20#30,20,20,20)(pos=r;w=20;h=20#60,20,20,20)(pos=r;w=20;h=20#0,60,20,20)(pos=r;w=20;h=20#30,60,20,20)(pos=r;w=20;h=20#60,60,20,20))",
    ),
    (
      "gap_column_gap_wrap_align_center__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;cg=10;rg=20;ac=c;fw=w#0,0,100,100(dir=r;pos=r;w=20;h=20#80,20,20,20)(dir=r;pos=r;w=20;h=20#50,20,20,20)(dir=r;pos=r;w=20;h=20#20,20,20,20)(dir=r;pos=r;w=20;h=20#80,60,20,20)(dir=r;pos=r;w=20;h=20#50,60,20,20)(dir=r;pos=r;w=20;h=20#20,60,20,20))",
    ),
    (
      "gap_column_gap_wrap_align_center__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;cg=10;rg=20;ac=c;fw=w#0,0,100,100(bs=c;pos=r;w=20;h=20#0,20,20,20)(bs=c;pos=r;w=20;h=20#30,20,20,20)(bs=c;pos=r;w=20;h=20#60,20,20,20)(bs=c;pos=r;w=20;h=20#0,60,20,20)(bs=c;pos=r;w=20;h=20#30,60,20,20)(bs=c;pos=r;w=20;h=20#60,60,20,20))",
    ),
    (
      "gap_column_gap_wrap_align_center__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;cg=10;rg=20;ac=c;fw=w#0,0,100,100(dir=r;bs=c;pos=r;w=20;h=20#80,20,20,20)(dir=r;bs=c;pos=r;w=20;h=20#50,20,20,20)(dir=r;bs=c;pos=r;w=20;h=20#20,20,20,20)(dir=r;bs=c;pos=r;w=20;h=20#80,60,20,20)(dir=r;bs=c;pos=r;w=20;h=20#50,60,20,20)(dir=r;bs=c;pos=r;w=20;h=20#20,60,20,20))",
    ),
    (
      "gap_column_gap_wrap_align_flex_end__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;cg=10;rg=20;ac=fe;fw=w#0,0,100,100(pos=r;w=20;h=20#0,40,20,20)(pos=r;w=20;h=20#30,40,20,20)(pos=r;w=20;h=20#60,40,20,20)(pos=r;w=20;h=20#0,80,20,20)(pos=r;w=20;h=20#30,80,20,20)(pos=r;w=20;h=20#60,80,20,20))",
    ),
    (
      "gap_column_gap_wrap_align_flex_end__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;cg=10;rg=20;ac=fe;fw=w#0,0,100,100(dir=r;pos=r;w=20;h=20#80,40,20,20)(dir=r;pos=r;w=20;h=20#50,40,20,20)(dir=r;pos=r;w=20;h=20#20,40,20,20)(dir=r;pos=r;w=20;h=20#80,80,20,20)(dir=r;pos=r;w=20;h=20#50,80,20,20)(dir=r;pos=r;w=20;h=20#20,80,20,20))",
    ),
    (
      "gap_column_gap_wrap_align_flex_end__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;cg=10;rg=20;ac=fe;fw=w#0,0,100,100(bs=c;pos=r;w=20;h=20#0,40,20,20)(bs=c;pos=r;w=20;h=20#30,40,20,20)(bs=c;pos=r;w=20;h=20#60,40,20,20)(bs=c;pos=r;w=20;h=20#0,80,20,20)(bs=c;pos=r;w=20;h=20#30,80,20,20)(bs=c;pos=r;w=20;h=20#60,80,20,20))",
    ),
    (
      "gap_column_gap_wrap_align_flex_end__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;cg=10;rg=20;ac=fe;fw=w#0,0,100,100(dir=r;bs=c;pos=r;w=20;h=20#80,40,20,20)(dir=r;bs=c;pos=r;w=20;h=20#50,40,20,20)(dir=r;bs=c;pos=r;w=20;h=20#20,40,20,20)(dir=r;bs=c;pos=r;w=20;h=20#80,80,20,20)(dir=r;bs=c;pos=r;w=20;h=20#50,80,20,20)(dir=r;bs=c;pos=r;w=20;h=20#20,80,20,20))",
    ),
    (
      "gap_column_gap_wrap_align_flex_start__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;cg=10;rg=20;ac=fs;fw=w#0,0,100,100(pos=r;w=20;h=20#0,0,20,20)(pos=r;w=20;h=20#30,0,20,20)(pos=r;w=20;h=20#60,0,20,20)(pos=r;w=20;h=20#0,40,20,20)(pos=r;w=20;h=20#30,40,20,20)(pos=r;w=20;h=20#60,40,20,20))",
    ),
    (
      "gap_column_gap_wrap_align_flex_start__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;cg=10;rg=20;ac=fs;fw=w#0,0,100,100(dir=r;pos=r;w=20;h=20#80,0,20,20)(dir=r;pos=r;w=20;h=20#50,0,20,20)(dir=r;pos=r;w=20;h=20#20,0,20,20)(dir=r;pos=r;w=20;h=20#80,40,20,20)(dir=r;pos=r;w=20;h=20#50,40,20,20)(dir=r;pos=r;w=20;h=20#20,40,20,20))",
    ),
    (
      "gap_column_gap_wrap_align_flex_start__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;cg=10;rg=20;ac=fs;fw=w#0,0,100,100(bs=c;pos=r;w=20;h=20#0,0,20,20)(bs=c;pos=r;w=20;h=20#30,0,20,20)(bs=c;pos=r;w=20;h=20#60,0,20,20)(bs=c;pos=r;w=20;h=20#0,40,20,20)(bs=c;pos=r;w=20;h=20#30,40,20,20)(bs=c;pos=r;w=20;h=20#60,40,20,20))",
    ),
    (
      "gap_column_gap_wrap_align_flex_start__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;cg=10;rg=20;ac=fs;fw=w#0,0,100,100(dir=r;bs=c;pos=r;w=20;h=20#80,0,20,20)(dir=r;bs=c;pos=r;w=20;h=20#50,0,20,20)(dir=r;bs=c;pos=r;w=20;h=20#20,0,20,20)(dir=r;bs=c;pos=r;w=20;h=20#80,40,20,20)(dir=r;bs=c;pos=r;w=20;h=20#50,40,20,20)(dir=r;bs=c;pos=r;w=20;h=20#20,40,20,20))",
    ),
    (
      "gap_column_gap_wrap_align_space_around__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;cg=10;rg=20;ac=sa;fw=w#0,0,100,100(pos=r;w=20;h=20#0,10,20,20)(pos=r;w=20;h=20#30,10,20,20)(pos=r;w=20;h=20#60,10,20,20)(pos=r;w=20;h=20#0,70,20,20)(pos=r;w=20;h=20#30,70,20,20)(pos=r;w=20;h=20#60,70,20,20))",
    ),
    (
      "gap_column_gap_wrap_align_space_around__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;cg=10;rg=20;ac=sa;fw=w#0,0,100,100(dir=r;pos=r;w=20;h=20#80,10,20,20)(dir=r;pos=r;w=20;h=20#50,10,20,20)(dir=r;pos=r;w=20;h=20#20,10,20,20)(dir=r;pos=r;w=20;h=20#80,70,20,20)(dir=r;pos=r;w=20;h=20#50,70,20,20)(dir=r;pos=r;w=20;h=20#20,70,20,20))",
    ),
    (
      "gap_column_gap_wrap_align_space_around__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;cg=10;rg=20;ac=sa;fw=w#0,0,100,100(bs=c;pos=r;w=20;h=20#0,10,20,20)(bs=c;pos=r;w=20;h=20#30,10,20,20)(bs=c;pos=r;w=20;h=20#60,10,20,20)(bs=c;pos=r;w=20;h=20#0,70,20,20)(bs=c;pos=r;w=20;h=20#30,70,20,20)(bs=c;pos=r;w=20;h=20#60,70,20,20))",
    ),
    (
      "gap_column_gap_wrap_align_space_around__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;cg=10;rg=20;ac=sa;fw=w#0,0,100,100(dir=r;bs=c;pos=r;w=20;h=20#80,10,20,20)(dir=r;bs=c;pos=r;w=20;h=20#50,10,20,20)(dir=r;bs=c;pos=r;w=20;h=20#20,10,20,20)(dir=r;bs=c;pos=r;w=20;h=20#80,70,20,20)(dir=r;bs=c;pos=r;w=20;h=20#50,70,20,20)(dir=r;bs=c;pos=r;w=20;h=20#20,70,20,20))",
    ),
    (
      "gap_column_gap_wrap_align_space_between__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;cg=10;rg=20;ac=sb;fw=w#0,0,100,100(pos=r;w=20;h=20#0,0,20,20)(pos=r;w=20;h=20#30,0,20,20)(pos=r;w=20;h=20#60,0,20,20)(pos=r;w=20;h=20#0,80,20,20)(pos=r;w=20;h=20#30,80,20,20)(pos=r;w=20;h=20#60,80,20,20))",
    ),
    (
      "gap_column_gap_wrap_align_space_between__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;cg=10;rg=20;ac=sb;fw=w#0,0,100,100(dir=r;pos=r;w=20;h=20#80,0,20,20)(dir=r;pos=r;w=20;h=20#50,0,20,20)(dir=r;pos=r;w=20;h=20#20,0,20,20)(dir=r;pos=r;w=20;h=20#80,80,20,20)(dir=r;pos=r;w=20;h=20#50,80,20,20)(dir=r;pos=r;w=20;h=20#20,80,20,20))",
    ),
    (
      "gap_column_gap_wrap_align_space_between__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;cg=10;rg=20;ac=sb;fw=w#0,0,100,100(bs=c;pos=r;w=20;h=20#0,0,20,20)(bs=c;pos=r;w=20;h=20#30,0,20,20)(bs=c;pos=r;w=20;h=20#60,0,20,20)(bs=c;pos=r;w=20;h=20#0,80,20,20)(bs=c;pos=r;w=20;h=20#30,80,20,20)(bs=c;pos=r;w=20;h=20#60,80,20,20))",
    ),
    (
      "gap_column_gap_wrap_align_space_between__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;cg=10;rg=20;ac=sb;fw=w#0,0,100,100(dir=r;bs=c;pos=r;w=20;h=20#80,0,20,20)(dir=r;bs=c;pos=r;w=20;h=20#50,0,20,20)(dir=r;bs=c;pos=r;w=20;h=20#20,0,20,20)(dir=r;bs=c;pos=r;w=20;h=20#80,80,20,20)(dir=r;bs=c;pos=r;w=20;h=20#50,80,20,20)(dir=r;bs=c;pos=r;w=20;h=20#20,80,20,20))",
    ),
    (
      "gap_column_gap_wrap_align_stretch__border_box_ltr", "1|M,M|(pos=a;w=300;h=300;cg=5;ac=st;fw=w#0,0,300,300(pos=r;mw=60;fg=1#0,0,71,150)(pos=r;mw=60;fg=1#76,0,72,150)(pos=r;mw=60;fg=1#153,0,71,150)(pos=r;mw=60;fg=1#229,0,71,150)(pos=r;mw=60;fg=1#0,150,300,150))",
    ),
    (
      "gap_column_gap_wrap_align_stretch__border_box_rtl", "1|M,M|(dir=r;pos=a;w=300;h=300;cg=5;ac=st;fw=w#0,0,300,300(dir=r;pos=r;mw=60;fg=1#229,0,71,150)(dir=r;pos=r;mw=60;fg=1#153,0,71,150)(dir=r;pos=r;mw=60;fg=1#76,0,72,150)(dir=r;pos=r;mw=60;fg=1#0,0,71,150)(dir=r;pos=r;mw=60;fg=1#0,150,300,150))",
    ),
    (
      "gap_column_gap_wrap_align_stretch__content_box_ltr", "1|M,M|(bs=c;pos=a;w=300;h=300;cg=5;ac=st;fw=w#0,0,300,300(bs=c;pos=r;mw=60;fg=1#0,0,71,150)(bs=c;pos=r;mw=60;fg=1#76,0,72,150)(bs=c;pos=r;mw=60;fg=1#153,0,71,150)(bs=c;pos=r;mw=60;fg=1#229,0,71,150)(bs=c;pos=r;mw=60;fg=1#0,150,300,150))",
    ),
    (
      "gap_column_gap_wrap_align_stretch__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=300;h=300;cg=5;ac=st;fw=w#0,0,300,300(dir=r;bs=c;pos=r;mw=60;fg=1#229,0,71,150)(dir=r;bs=c;pos=r;mw=60;fg=1#153,0,71,150)(dir=r;bs=c;pos=r;mw=60;fg=1#76,0,72,150)(dir=r;bs=c;pos=r;mw=60;fg=1#0,0,71,150)(dir=r;bs=c;pos=r;mw=60;fg=1#0,150,300,150))",
    ),
    (
      "gap_column_row_gap_wrapping__border_box_ltr", "1|M,M|(pos=a;w=80;cg=10;rg=20;fw=w#0,0,80,100(pos=r;w=20;h=20#0,0,20,20)(pos=r;w=20;h=20#30,0,20,20)(pos=r;w=20;h=20#60,0,20,20)(pos=r;w=20;h=20#0,40,20,20)(pos=r;w=20;h=20#30,40,20,20)(pos=r;w=20;h=20#60,40,20,20)(pos=r;w=20;h=20#0,80,20,20)(pos=r;w=20;h=20#30,80,20,20)(pos=r;w=20;h=20#60,80,20,20))",
    ),
    (
      "gap_column_row_gap_wrapping__border_box_rtl", "1|M,M|(dir=r;pos=a;w=80;cg=10;rg=20;fw=w#0,0,80,100(dir=r;pos=r;w=20;h=20#60,0,20,20)(dir=r;pos=r;w=20;h=20#30,0,20,20)(dir=r;pos=r;w=20;h=20#0,0,20,20)(dir=r;pos=r;w=20;h=20#60,40,20,20)(dir=r;pos=r;w=20;h=20#30,40,20,20)(dir=r;pos=r;w=20;h=20#0,40,20,20)(dir=r;pos=r;w=20;h=20#60,80,20,20)(dir=r;pos=r;w=20;h=20#30,80,20,20)(dir=r;pos=r;w=20;h=20#0,80,20,20))",
    ),
    (
      "gap_column_row_gap_wrapping__content_box_ltr", "1|M,M|(bs=c;pos=a;w=80;cg=10;rg=20;fw=w#0,0,80,100(bs=c;pos=r;w=20;h=20#0,0,20,20)(bs=c;pos=r;w=20;h=20#30,0,20,20)(bs=c;pos=r;w=20;h=20#60,0,20,20)(bs=c;pos=r;w=20;h=20#0,40,20,20)(bs=c;pos=r;w=20;h=20#30,40,20,20)(bs=c;pos=r;w=20;h=20#60,40,20,20)(bs=c;pos=r;w=20;h=20#0,80,20,20)(bs=c;pos=r;w=20;h=20#30,80,20,20)(bs=c;pos=r;w=20;h=20#60,80,20,20))",
    ),
    (
      "gap_column_row_gap_wrapping__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=80;cg=10;rg=20;fw=w#0,0,80,100(dir=r;bs=c;pos=r;w=20;h=20#60,0,20,20)(dir=r;bs=c;pos=r;w=20;h=20#30,0,20,20)(dir=r;bs=c;pos=r;w=20;h=20#0,0,20,20)(dir=r;bs=c;pos=r;w=20;h=20#60,40,20,20)(dir=r;bs=c;pos=r;w=20;h=20#30,40,20,20)(dir=r;bs=c;pos=r;w=20;h=20#0,40,20,20)(dir=r;bs=c;pos=r;w=20;h=20#60,80,20,20)(dir=r;bs=c;pos=r;w=20;h=20#30,80,20,20)(dir=r;bs=c;pos=r;w=20;h=20#0,80,20,20))",
    ),
    (
      "gap_row_gap_align_items_end__border_box_ltr", "1|M,M|(pos=a;w=100;h=200;cg=10;rg=20;ai=fe;fw=w#0,0,100,200(pos=r;w=20#0,90,20,0)(pos=r;w=20#30,90,20,0)(pos=r;w=20#60,90,20,0)(pos=r;w=20#0,200,20,0)(pos=r;w=20#30,200,20,0)(pos=r;w=20#60,200,20,0))",
    ),
    (
      "gap_row_gap_align_items_end__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=200;cg=10;rg=20;ai=fe;fw=w#0,0,100,200(dir=r;pos=r;w=20#80,90,20,0)(dir=r;pos=r;w=20#50,90,20,0)(dir=r;pos=r;w=20#20,90,20,0)(dir=r;pos=r;w=20#80,200,20,0)(dir=r;pos=r;w=20#50,200,20,0)(dir=r;pos=r;w=20#20,200,20,0))",
    ),
    (
      "gap_row_gap_align_items_end__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=200;cg=10;rg=20;ai=fe;fw=w#0,0,100,200(bs=c;pos=r;w=20#0,90,20,0)(bs=c;pos=r;w=20#30,90,20,0)(bs=c;pos=r;w=20#60,90,20,0)(bs=c;pos=r;w=20#0,200,20,0)(bs=c;pos=r;w=20#30,200,20,0)(bs=c;pos=r;w=20#60,200,20,0))",
    ),
    (
      "gap_row_gap_align_items_end__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=200;cg=10;rg=20;ai=fe;fw=w#0,0,100,200(dir=r;bs=c;pos=r;w=20#80,90,20,0)(dir=r;bs=c;pos=r;w=20#50,90,20,0)(dir=r;bs=c;pos=r;w=20#20,90,20,0)(dir=r;bs=c;pos=r;w=20#80,200,20,0)(dir=r;bs=c;pos=r;w=20#50,200,20,0)(dir=r;bs=c;pos=r;w=20#20,200,20,0))",
    ),
    (
      "gap_row_gap_align_items_stretch__border_box_ltr", "1|M,M|(pos=a;w=100;h=200;cg=10;rg=20;ai=st;ac=st;fw=w#0,0,100,200(pos=r;w=20#0,0,20,90)(pos=r;w=20#30,0,20,90)(pos=r;w=20#60,0,20,90)(pos=r;w=20#0,110,20,90)(pos=r;w=20#30,110,20,90)(pos=r;w=20#60,110,20,90))",
    ),
    (
      "gap_row_gap_align_items_stretch__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=200;cg=10;rg=20;ai=st;ac=st;fw=w#0,0,100,200(dir=r;pos=r;w=20#80,0,20,90)(dir=r;pos=r;w=20#50,0,20,90)(dir=r;pos=r;w=20#20,0,20,90)(dir=r;pos=r;w=20#80,110,20,90)(dir=r;pos=r;w=20#50,110,20,90)(dir=r;pos=r;w=20#20,110,20,90))",
    ),
    (
      "gap_row_gap_align_items_stretch__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=200;cg=10;rg=20;ai=st;ac=st;fw=w#0,0,100,200(bs=c;pos=r;w=20#0,0,20,90)(bs=c;pos=r;w=20#30,0,20,90)(bs=c;pos=r;w=20#60,0,20,90)(bs=c;pos=r;w=20#0,110,20,90)(bs=c;pos=r;w=20#30,110,20,90)(bs=c;pos=r;w=20#60,110,20,90))",
    ),
    (
      "gap_row_gap_align_items_stretch__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=200;cg=10;rg=20;ai=st;ac=st;fw=w#0,0,100,200(dir=r;bs=c;pos=r;w=20#80,0,20,90)(dir=r;bs=c;pos=r;w=20#50,0,20,90)(dir=r;bs=c;pos=r;w=20#20,0,20,90)(dir=r;bs=c;pos=r;w=20#80,110,20,90)(dir=r;bs=c;pos=r;w=20#50,110,20,90)(dir=r;bs=c;pos=r;w=20#20,110,20,90))",
    ),
    (
      "gap_row_gap_column_child_margins__border_box_ltr", "1|M,M|(pos=a;w=100;h=200;rg=10;fd=c#0,0,100,200(pos=r;fb=0%;mt=2;mb=2;fg=1#0,2,100,42)(pos=r;fb=0%;mt=10;mb=10;fg=1#0,66,100,42)(pos=r;fb=0%;mt=15;mb=15;fg=1#0,143,100,42))",
    ),
    (
      "gap_row_gap_column_child_margins__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=200;rg=10;fd=c#0,0,100,200(dir=r;pos=r;fb=0%;mt=2;mb=2;fg=1#0,2,100,42)(dir=r;pos=r;fb=0%;mt=10;mb=10;fg=1#0,66,100,42)(dir=r;pos=r;fb=0%;mt=15;mb=15;fg=1#0,143,100,42))",
    ),
    (
      "gap_row_gap_column_child_margins__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=200;rg=10;fd=c#0,0,100,200(bs=c;pos=r;fb=0%;mt=2;mb=2;fg=1#0,2,100,42)(bs=c;pos=r;fb=0%;mt=10;mb=10;fg=1#0,66,100,42)(bs=c;pos=r;fb=0%;mt=15;mb=15;fg=1#0,143,100,42))",
    ),
    (
      "gap_row_gap_column_child_margins__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=200;rg=10;fd=c#0,0,100,200(dir=r;bs=c;pos=r;fb=0%;mt=2;mb=2;fg=1#0,2,100,42)(dir=r;bs=c;pos=r;fb=0%;mt=10;mb=10;fg=1#0,66,100,42)(dir=r;bs=c;pos=r;fb=0%;mt=15;mb=15;fg=1#0,143,100,42))",
    ),
    (
      "gap_row_gap_determines_parent_height__border_box_ltr", "1|M,M|(pos=a;w=100;rg=10;ai=st;fd=c#0,0,100,80(pos=r;h=10#0,0,100,10)(pos=r;h=20#0,20,100,20)(pos=r;h=30#0,50,100,30))",
    ),
    (
      "gap_row_gap_determines_parent_height__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;rg=10;ai=st;fd=c#0,0,100,80(dir=r;pos=r;h=10#0,0,100,10)(dir=r;pos=r;h=20#0,20,100,20)(dir=r;pos=r;h=30#0,50,100,30))",
    ),
    (
      "gap_row_gap_determines_parent_height__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;rg=10;ai=st;fd=c#0,0,100,80(bs=c;pos=r;h=10#0,0,100,10)(bs=c;pos=r;h=20#0,20,100,20)(bs=c;pos=r;h=30#0,50,100,30))",
    ),
    (
      "gap_row_gap_determines_parent_height__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;rg=10;ai=st;fd=c#0,0,100,80(dir=r;bs=c;pos=r;h=10#0,0,100,10)(dir=r;bs=c;pos=r;h=20#0,20,100,20)(dir=r;bs=c;pos=r;h=30#0,50,100,30))",
    ),
    (
      "gap_row_gap_percentage_wrapping__border_box_ltr", "1|M,M|(pos=a;w=80;cg=10;rg=10%;fw=w#0,0,80,60(pos=r;w=20;h=20#0,0,20,20)(pos=r;w=20;h=20#30,0,20,20)(pos=r;w=20;h=20#60,0,20,20)(pos=r;w=20;h=20#0,20,20,20)(pos=r;w=20;h=20#30,20,20,20)(pos=r;w=20;h=20#60,20,20,20)(pos=r;w=20;h=20#0,40,20,20)(pos=r;w=20;h=20#30,40,20,20)(pos=r;w=20;h=20#60,40,20,20))",
    ),
    (
      "gap_row_gap_percentage_wrapping__border_box_rtl", "1|M,M|(dir=r;pos=a;w=80;cg=10;rg=10%;fw=w#0,0,80,60(dir=r;pos=r;w=20;h=20#60,0,20,20)(dir=r;pos=r;w=20;h=20#30,0,20,20)(dir=r;pos=r;w=20;h=20#0,0,20,20)(dir=r;pos=r;w=20;h=20#60,20,20,20)(dir=r;pos=r;w=20;h=20#30,20,20,20)(dir=r;pos=r;w=20;h=20#0,20,20,20)(dir=r;pos=r;w=20;h=20#60,40,20,20)(dir=r;pos=r;w=20;h=20#30,40,20,20)(dir=r;pos=r;w=20;h=20#0,40,20,20))",
    ),
    (
      "gap_row_gap_percentage_wrapping__content_box_ltr", "1|M,M|(bs=c;pos=a;w=80;cg=10;rg=10%;fw=w#0,0,80,60(bs=c;pos=r;w=20;h=20#0,0,20,20)(bs=c;pos=r;w=20;h=20#30,0,20,20)(bs=c;pos=r;w=20;h=20#60,0,20,20)(bs=c;pos=r;w=20;h=20#0,20,20,20)(bs=c;pos=r;w=20;h=20#30,20,20,20)(bs=c;pos=r;w=20;h=20#60,20,20,20)(bs=c;pos=r;w=20;h=20#0,40,20,20)(bs=c;pos=r;w=20;h=20#30,40,20,20)(bs=c;pos=r;w=20;h=20#60,40,20,20))",
    ),
    (
      "gap_row_gap_percentage_wrapping__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=80;cg=10;rg=10%;fw=w#0,0,80,60(dir=r;bs=c;pos=r;w=20;h=20#60,0,20,20)(dir=r;bs=c;pos=r;w=20;h=20#30,0,20,20)(dir=r;bs=c;pos=r;w=20;h=20#0,0,20,20)(dir=r;bs=c;pos=r;w=20;h=20#60,20,20,20)(dir=r;bs=c;pos=r;w=20;h=20#30,20,20,20)(dir=r;bs=c;pos=r;w=20;h=20#0,20,20,20)(dir=r;bs=c;pos=r;w=20;h=20#60,40,20,20)(dir=r;bs=c;pos=r;w=20;h=20#30,40,20,20)(dir=r;bs=c;pos=r;w=20;h=20#0,40,20,20))",
    ),
    (
      "gap_row_gap_row_wrap_child_margins__border_box_ltr", "1|M,M|(pos=a;w=100;h=200;rg=10;fw=w#0,0,100,200(pos=r;w=60;mt=2;mb=2#0,2,60,42)(pos=r;w=60;mt=10;mb=10#0,66,60,42)(pos=r;w=60;mt=15;mb=15#0,143,60,42))",
    ),
    (
      "gap_row_gap_row_wrap_child_margins__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=200;rg=10;fw=w#0,0,100,200(dir=r;pos=r;w=60;mt=2;mb=2#40,2,60,42)(dir=r;pos=r;w=60;mt=10;mb=10#40,66,60,42)(dir=r;pos=r;w=60;mt=15;mb=15#40,143,60,42))",
    ),
    (
      "gap_row_gap_row_wrap_child_margins__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=200;rg=10;fw=w#0,0,100,200(bs=c;pos=r;w=60;mt=2;mb=2#0,2,60,42)(bs=c;pos=r;w=60;mt=10;mb=10#0,66,60,42)(bs=c;pos=r;w=60;mt=15;mb=15#0,143,60,42))",
    ),
    (
      "gap_row_gap_row_wrap_child_margins__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=200;rg=10;fw=w#0,0,100,200(dir=r;bs=c;pos=r;w=60;mt=2;mb=2#40,2,60,42)(dir=r;bs=c;pos=r;w=60;mt=10;mb=10#40,66,60,42)(dir=r;bs=c;pos=r;w=60;mt=15;mb=15#40,143,60,42))",
    ),
    (
      "intrinsic_sizing_cross_size_column__border_box_ltr", "1|M,M|(pos=a;fd=c;tx=2.2#0,0,40,10)",
    ),
    (
      "intrinsic_sizing_cross_size_column__border_box_rtl", "1|M,M|(dir=r;pos=a;fd=c;tx=2.2#0,0,40,10)",
    ),
    (
      "intrinsic_sizing_cross_size_column__content_box_ltr", "1|M,M|(bs=c;pos=a;fd=c;tx=2.2#0,0,40,10)",
    ),
    (
      "intrinsic_sizing_cross_size_column__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;fd=c;tx=2.2#0,0,40,10)",
    ),
    (
      "intrinsic_sizing_main_size_aspect_ratio_stretched_column__border_box_ltr",
      "1|M,M|(pos=a;w=100;fd=c#0,0,100,200(pos=r;ar=0.5#0,0,100,200))",
    ),
    (
      "intrinsic_sizing_main_size_aspect_ratio_stretched_column__border_box_rtl",
      "1|M,M|(dir=r;pos=a;w=100;fd=c#0,0,100,200(dir=r;pos=r;ar=0.5#0,0,100,200))",
    ),
  ])
}

///|
test "gentest/flex/part_8" {
  run_gentest_suite([
    (
      "intrinsic_sizing_main_size_aspect_ratio_stretched_column__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=100;fd=c#0,0,100,200(bs=c;pos=r;ar=0.5#0,0,100,200))",
    ),
    (
      "intrinsic_sizing_main_size_aspect_ratio_stretched_column__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=100;fd=c#0,0,100,200(dir=r;bs=c;pos=r;ar=0.5#0,0,100,200))",
    ),
    (
      "intrinsic_sizing_main_size_aspect_ratio_stretched_row__border_box_ltr", "1|M,M|(pos=a;h=100#0,0,200,100(pos=r;ar=2#0,0,200,100))",
    ),
    (
      "intrinsic_sizing_main_size_aspect_ratio_stretched_row__border_box_rtl", "1|M,M|(dir=r;pos=a;h=100#0,0,200,100(dir=r;pos=r;ar=2#0,0,200,100))",
    ),
    (
      "intrinsic_sizing_main_size_aspect_ratio_stretched_row__content_box_ltr", "1|M,M|(bs=c;pos=a;h=100#0,0,200,100(bs=c;pos=r;ar=2#0,0,200,100))",
    ),
    (
      "intrinsic_sizing_main_size_aspect_ratio_stretched_row__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;h=100#0,0,200,100(dir=r;bs=c;pos=r;ar=2#0,0,200,100))",
    ),
    (
      "intrinsic_sizing_main_size_column__border_box_ltr", "1|M,M|(pos=a;fd=c;wm=v;tx=2.2#0,0,10,40)",
    ),
    (
      "intrinsic_sizing_main_size_column__border_box_rtl", "1|M,M|(dir=r;pos=a;fd=c;wm=v;tx=2.2#0,0,10,40)",
    ),
    (
      "intrinsic_sizing_main_size_column__content_box_ltr", "1|M,M|(bs=c;pos=a;fd=c;wm=v;tx=2.2#0,0,10,40)",
    ),
    (
      "intrinsic_sizing_main_size_column__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;fd=c;wm=v;tx=2.2#0,0,10,40)",
    ),
    (
      "intrinsic_sizing_main_size_column_negative_margin_fractional_padding_border__border_box_ltr",
      "1|M,M|(pos=a;fd=c#0,0,0,0(pos=r;mt=-1;pt=0.3;bb=1#0,-1,0,1))",
    ),
    (
      "intrinsic_sizing_main_size_column_negative_margin_fractional_padding_border__border_box_rtl",
      "1|M,M|(dir=r;pos=a;fd=c#0,0,0,0(dir=r;pos=r;mt=-1;pt=0.3;bb=1#0,-1,0,1))",
    ),
    (
      "intrinsic_sizing_main_size_column_negative_margin_fractional_padding_border__content_box_ltr",
      "1|M,M|(bs=c;pos=a;fd=c#0,0,0,0(bs=c;pos=r;mt=-1;pt=0.3;bb=1#0,-1,0,1))",
    ),
    (
      "intrinsic_sizing_main_size_column_negative_margin_fractional_padding_border__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;fd=c#0,0,0,0(dir=r;bs=c;pos=r;mt=-1;pt=0.3;bb=1#0,-1,0,1))",
    ),
    (
      "intrinsic_sizing_main_size_column_negative_margin_padding_border__border_box_ltr",
      "1|M,M|(pos=a;fd=c#0,0,0,4(pos=r;mt=-2;pt=5;bb=1#0,-2,0,6))",
    ),
    (
      "intrinsic_sizing_main_size_column_negative_margin_padding_border__border_box_rtl",
      "1|M,M|(dir=r;pos=a;fd=c#0,0,0,4(dir=r;pos=r;mt=-2;pt=5;bb=1#0,-2,0,6))",
    ),
    (
      "intrinsic_sizing_main_size_column_negative_margin_padding_border__content_box_ltr",
      "1|M,M|(bs=c;pos=a;fd=c#0,0,0,4(bs=c;pos=r;mt=-2;pt=5;bb=1#0,-2,0,6))",
    ),
    (
      "intrinsic_sizing_main_size_column_negative_margin_padding_border__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;fd=c#0,0,0,4(dir=r;bs=c;pos=r;mt=-2;pt=5;bb=1#0,-2,0,6))",
    ),
    (
      "intrinsic_sizing_main_size_column_nested__border_box_ltr", "1|M,M|(pos=a;fd=c#0,0,10,40(pos=r;fd=c;wm=v;tx=2.2#0,0,10,40))",
    ),
    (
      "intrinsic_sizing_main_size_column_nested__border_box_rtl", "1|M,M|(dir=r;pos=a;fd=c#0,0,10,40(dir=r;pos=r;fd=c;wm=v;tx=2.2#0,0,10,40))",
    ),
    (
      "intrinsic_sizing_main_size_column_nested__content_box_ltr", "1|M,M|(bs=c;pos=a;fd=c#0,0,10,40(bs=c;pos=r;fd=c;wm=v;tx=2.2#0,0,10,40))",
    ),
    (
      "intrinsic_sizing_main_size_column_nested__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;fd=c#0,0,10,40(dir=r;bs=c;pos=r;fd=c;wm=v;tx=2.2#0,0,10,40))",
    ),
    (
      "intrinsic_sizing_main_size_column_wrap__border_box_ltr", "1|M,M|(pos=a;fd=c;fw=w#0,0,10,80(pos=r;fd=c;wm=v;tx=2.2#0,0,10,40)(pos=r;fd=c;wm=v;tx=2.2#0,40,10,40))",
    ),
    (
      "intrinsic_sizing_main_size_column_wrap__border_box_rtl", "1|M,M|(dir=r;pos=a;fd=c;fw=w#0,0,10,80(dir=r;pos=r;fd=c;wm=v;tx=2.2#0,0,10,40)(dir=r;pos=r;fd=c;wm=v;tx=2.2#0,40,10,40))",
    ),
    (
      "intrinsic_sizing_main_size_column_wrap__content_box_ltr", "1|M,M|(bs=c;pos=a;fd=c;fw=w#0,0,10,80(bs=c;pos=r;fd=c;wm=v;tx=2.2#0,0,10,40)(bs=c;pos=r;fd=c;wm=v;tx=2.2#0,40,10,40))",
    ),
    (
      "intrinsic_sizing_main_size_column_wrap__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;fd=c;fw=w#0,0,10,80(dir=r;bs=c;pos=r;fd=c;wm=v;tx=2.2#0,0,10,40)(dir=r;bs=c;pos=r;fd=c;wm=v;tx=2.2#0,40,10,40))",
    ),
    (
      "intrinsic_sizing_main_size_column_wrap_negative_margin_multiple_items__border_box_ltr",
      "1|M,M|(pos=a;fd=c;fw=w#0,0,0,90(pos=r;h=100#0,0,0,100)(pos=r;h=0;mt=-10#0,90,0,0))",
    ),
    (
      "intrinsic_sizing_main_size_column_wrap_negative_margin_multiple_items__border_box_rtl",
      "1|M,M|(dir=r;pos=a;fd=c;fw=w#0,0,0,90(dir=r;pos=r;h=100#0,0,0,100)(dir=r;pos=r;h=0;mt=-10#0,90,0,0))",
    ),
    (
      "intrinsic_sizing_main_size_column_wrap_negative_margin_multiple_items__content_box_ltr",
      "1|M,M|(bs=c;pos=a;fd=c;fw=w#0,0,0,90(bs=c;pos=r;h=100#0,0,0,100)(bs=c;pos=r;h=0;mt=-10#0,90,0,0))",
    ),
    (
      "intrinsic_sizing_main_size_column_wrap_negative_margin_multiple_items__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;fd=c;fw=w#0,0,0,90(dir=r;bs=c;pos=r;h=100#0,0,0,100)(dir=r;bs=c;pos=r;h=0;mt=-10#0,90,0,0))",
    ),
    (
      "intrinsic_sizing_main_size_min_size__border_box_ltr", "1|M,M|(pos=a;w=300;h=200#0,0,300,200(pos=a;xw=100;xh=100;it=0;il=0;pt=10;pr=10;pb=10;pl=10;ai=c;jc=c#0,0,70,70(pos=r;mw=50;mh=50;pt=10;pr=10;pb=10;pl=10#10,10,50,50)))",
    ),
    (
      "intrinsic_sizing_main_size_min_size__border_box_rtl", "1|M,M|(dir=r;pos=a;w=300;h=200#0,0,300,200(dir=r;pos=a;xw=100;xh=100;it=0;il=0;pt=10;pr=10;pb=10;pl=10;ai=c;jc=c#0,0,70,70(dir=r;pos=r;mw=50;mh=50;pt=10;pr=10;pb=10;pl=10#10,10,50,50)))",
    ),
    (
      "intrinsic_sizing_main_size_min_size__content_box_ltr", "1|M,M|(bs=c;pos=a;w=300;h=200#0,0,300,200(bs=c;pos=a;xw=100;xh=100;it=0;il=0;pt=10;pr=10;pb=10;pl=10;ai=c;jc=c#0,0,90,90(bs=c;pos=r;mw=50;mh=50;pt=10;pr=10;pb=10;pl=10#10,10,70,70)))",
    ),
    (
      "intrinsic_sizing_main_size_min_size__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=300;h=200#0,0,300,200(dir=r;bs=c;pos=a;xw=100;xh=100;it=0;il=0;pt=10;pr=10;pb=10;pl=10;ai=c;jc=c#0,0,90,90(dir=r;bs=c;pos=r;mw=50;mh=50;pt=10;pr=10;pb=10;pl=10#10,10,70,70)))",
    ),
    (
      "intrinsic_sizing_main_size_row__border_box_ltr", "1|M,M|(pos=a;tx=2.2#0,0,40,10)",
    ),
    (
      "intrinsic_sizing_main_size_row__border_box_rtl", "1|M,M|(dir=r;pos=a;tx=2.2#0,0,40,10)",
    ),
    (
      "intrinsic_sizing_main_size_row__content_box_ltr", "1|M,M|(bs=c;pos=a;tx=2.2#0,0,40,10)",
    ),
    (
      "intrinsic_sizing_main_size_row__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;tx=2.2#0,0,40,10)",
    ),
    (
      "intrinsic_sizing_main_size_row_negative_margin_fractional_padding_border__border_box_ltr",
      "1|M,M|(pos=a#0,0,0,0(pos=r;ml=-1;pl=0.3;br=1#-1,0,1,0))",
    ),
    (
      "intrinsic_sizing_main_size_row_negative_margin_fractional_padding_border__border_box_rtl",
      "1|M,M|(dir=r;pos=a#0,0,0,0(dir=r;pos=r;ml=-1;pl=0.3;br=1#-1,0,1,0))",
    ),
    (
      "intrinsic_sizing_main_size_row_negative_margin_fractional_padding_border__content_box_ltr",
      "1|M,M|(bs=c;pos=a#0,0,0,0(bs=c;pos=r;ml=-1;pl=0.3;br=1#-1,0,1,0))",
    ),
    (
      "intrinsic_sizing_main_size_row_negative_margin_fractional_padding_border__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a#0,0,0,0(dir=r;bs=c;pos=r;ml=-1;pl=0.3;br=1#-1,0,1,0))",
    ),
    (
      "intrinsic_sizing_main_size_row_negative_margin_multiple_items__border_box_ltr",
      "1|M,M|(pos=a#0,0,86,0(pos=r;w=100#0,0,100,0)(pos=r;w=0;ml=-10#90,0,0,0)(pos=r;ml=-10;pl=5;br=1#80,0,6,0))",
    ),
    (
      "intrinsic_sizing_main_size_row_negative_margin_multiple_items__border_box_rtl",
      "1|M,M|(dir=r;pos=a#0,0,86,0(dir=r;pos=r;w=100#-14,0,100,0)(dir=r;pos=r;w=0;ml=-10#-14,0,0,0)(dir=r;pos=r;ml=-10;pl=5;br=1#-10,0,6,0))",
    ),
    (
      "intrinsic_sizing_main_size_row_negative_margin_multiple_items__content_box_ltr",
      "1|M,M|(bs=c;pos=a#0,0,86,0(bs=c;pos=r;w=100#0,0,100,0)(bs=c;pos=r;w=0;ml=-10#90,0,0,0)(bs=c;pos=r;ml=-10;pl=5;br=1#80,0,6,0))",
    ),
    (
      "intrinsic_sizing_main_size_row_negative_margin_multiple_items__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a#0,0,86,0(dir=r;bs=c;pos=r;w=100#-14,0,100,0)(dir=r;bs=c;pos=r;w=0;ml=-10#-14,0,0,0)(dir=r;bs=c;pos=r;ml=-10;pl=5;br=1#-10,0,6,0))",
    ),
    (
      "intrinsic_sizing_main_size_row_negative_margin_padding_border__border_box_ltr",
      "1|M,M|(pos=a#0,0,4,0(pos=r;ml=-2;pl=5;br=1#-2,0,6,0))",
    ),
    (
      "intrinsic_sizing_main_size_row_negative_margin_padding_border__border_box_rtl",
      "1|M,M|(dir=r;pos=a#0,0,4,0(dir=r;pos=r;ml=-2;pl=5;br=1#-2,0,6,0))",
    ),
    (
      "intrinsic_sizing_main_size_row_negative_margin_padding_border__content_box_ltr",
      "1|M,M|(bs=c;pos=a#0,0,4,0(bs=c;pos=r;ml=-2;pl=5;br=1#-2,0,6,0))",
    ),
    (
      "intrinsic_sizing_main_size_row_negative_margin_padding_border__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a#0,0,4,0(dir=r;bs=c;pos=r;ml=-2;pl=5;br=1#-2,0,6,0))",
    ),
    (
      "intrinsic_sizing_main_size_row_nested__border_box_ltr", "1|M,M|(pos=a#0,0,40,10(pos=r;tx=2.2#0,0,40,10))",
    ),
    (
      "intrinsic_sizing_main_size_row_nested__border_box_rtl", "1|M,M|(dir=r;pos=a#0,0,40,10(dir=r;pos=r;tx=2.2#0,0,40,10))",
    ),
    (
      "intrinsic_sizing_main_size_row_nested__content_box_ltr", "1|M,M|(bs=c;pos=a#0,0,40,10(bs=c;pos=r;tx=2.2#0,0,40,10))",
    ),
    (
      "intrinsic_sizing_main_size_row_nested__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a#0,0,40,10(dir=r;bs=c;pos=r;tx=2.2#0,0,40,10))",
    ),
    (
      "intrinsic_sizing_main_size_row_wrap__border_box_ltr", "1|M,M|(pos=a;fw=w#0,0,80,10(pos=r;tx=2.2#0,0,40,10)(pos=r;tx=2.2#40,0,40,10))",
    ),
    (
      "intrinsic_sizing_main_size_row_wrap__border_box_rtl", "1|M,M|(dir=r;pos=a;fw=w#0,0,80,10(dir=r;pos=r;tx=2.2#40,0,40,10)(dir=r;pos=r;tx=2.2#0,0,40,10))",
    ),
    (
      "intrinsic_sizing_main_size_row_wrap__content_box_ltr", "1|M,M|(bs=c;pos=a;fw=w#0,0,80,10(bs=c;pos=r;tx=2.2#0,0,40,10)(bs=c;pos=r;tx=2.2#40,0,40,10))",
    ),
    (
      "intrinsic_sizing_main_size_row_wrap__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;fw=w#0,0,80,10(dir=r;bs=c;pos=r;tx=2.2#40,0,40,10)(dir=r;bs=c;pos=r;tx=2.2#0,0,40,10))",
    ),
    (
      "intrinsic_sizing_main_size_row_wrap_negative_margin_multiple_items__border_box_ltr",
      "1|M,M|(pos=a;fw=w#0,0,140,0(pos=r;w=100#0,0,100,0)(pos=r;w=0;ml=-10#90,0,0,0)(pos=r;w=50#90,0,50,0))",
    ),
    (
      "intrinsic_sizing_main_size_row_wrap_negative_margin_multiple_items__border_box_rtl",
      "1|M,M|(dir=r;pos=a;fw=w#0,0,140,0(dir=r;pos=r;w=100#40,0,100,0)(dir=r;pos=r;w=0;ml=-10#40,0,0,0)(dir=r;pos=r;w=50#0,0,50,0))",
    ),
    (
      "intrinsic_sizing_main_size_row_wrap_negative_margin_multiple_items__content_box_ltr",
      "1|M,M|(bs=c;pos=a;fw=w#0,0,140,0(bs=c;pos=r;w=100#0,0,100,0)(bs=c;pos=r;w=0;ml=-10#90,0,0,0)(bs=c;pos=r;w=50#90,0,50,0))",
    ),
    (
      "intrinsic_sizing_main_size_row_wrap_negative_margin_multiple_items__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;fw=w#0,0,140,0(dir=r;bs=c;pos=r;w=100#40,0,100,0)(dir=r;bs=c;pos=r;w=0;ml=-10#40,0,0,0)(dir=r;bs=c;pos=r;w=50#0,0,50,0))",
    ),
    (
      "justify_content_column_center__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;jc=c;fd=c#0,0,100,100(pos=r;h=10#0,35,100,10)(pos=r;h=10#0,45,100,10)(pos=r;h=10#0,55,100,10))",
    ),
    (
      "justify_content_column_center__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;jc=c;fd=c#0,0,100,100(dir=r;pos=r;h=10#0,35,100,10)(dir=r;pos=r;h=10#0,45,100,10)(dir=r;pos=r;h=10#0,55,100,10))",
    ),
    (
      "justify_content_column_center__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;jc=c;fd=c#0,0,100,100(bs=c;pos=r;h=10#0,35,100,10)(bs=c;pos=r;h=10#0,45,100,10)(bs=c;pos=r;h=10#0,55,100,10))",
    ),
    (
      "justify_content_column_center__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;jc=c;fd=c#0,0,100,100(dir=r;bs=c;pos=r;h=10#0,35,100,10)(dir=r;bs=c;pos=r;h=10#0,45,100,10)(dir=r;bs=c;pos=r;h=10#0,55,100,10))",
    ),
    (
      "justify_content_column_center_negative_space__border_box_ltr", "1|M,M|(pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(pos=r;h=10;ai=c;jc=c;fd=c#60,60,200,10(pos=r;w=80%;h=20;fs=0#20,-25,160,20)(pos=r;w=80%;h=20;fs=0#20,-5,160,20)(pos=r;w=80%;h=20;fs=0#20,15,160,20)))",
    ),
    (
      "justify_content_column_center_negative_space__border_box_rtl", "1|M,M|(dir=r;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(dir=r;pos=r;h=10;ai=c;jc=c;fd=c#60,60,200,10(dir=r;pos=r;w=80%;h=20;fs=0#20,-25,160,20)(dir=r;pos=r;w=80%;h=20;fs=0#20,-5,160,20)(dir=r;pos=r;w=80%;h=20;fs=0#20,15,160,20)))",
    ),
    (
      "justify_content_column_center_negative_space__content_box_ltr", "1|M,M|(bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(bs=c;pos=r;h=10;ai=c;jc=c;fd=c#60,60,320,10(bs=c;pos=r;w=80%;h=20;fs=0#32,-25,256,20)(bs=c;pos=r;w=80%;h=20;fs=0#32,-5,256,20)(bs=c;pos=r;w=80%;h=20;fs=0#32,15,256,20)))",
    ),
    (
      "justify_content_column_center_negative_space__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(dir=r;bs=c;pos=r;h=10;ai=c;jc=c;fd=c#60,60,320,10(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,-25,256,20)(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,-5,256,20)(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,15,256,20)))",
    ),
    (
      "justify_content_column_center_negative_space_gap__border_box_ltr", "1|M,M|(pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(pos=r;h=10;cg=10;rg=10;ai=c;jc=c;fd=c#60,60,200,10(pos=r;w=80%;h=20;fs=0#20,-35,160,20)(pos=r;w=80%;h=20;fs=0#20,-5,160,20)(pos=r;w=80%;h=20;fs=0#20,25,160,20)))",
    ),
    (
      "justify_content_column_center_negative_space_gap__border_box_rtl", "1|M,M|(dir=r;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(dir=r;pos=r;h=10;cg=10;rg=10;ai=c;jc=c;fd=c#60,60,200,10(dir=r;pos=r;w=80%;h=20;fs=0#20,-35,160,20)(dir=r;pos=r;w=80%;h=20;fs=0#20,-5,160,20)(dir=r;pos=r;w=80%;h=20;fs=0#20,25,160,20)))",
    ),
    (
      "justify_content_column_center_negative_space_gap__content_box_ltr", "1|M,M|(bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(bs=c;pos=r;h=10;cg=10;rg=10;ai=c;jc=c;fd=c#60,60,320,10(bs=c;pos=r;w=80%;h=20;fs=0#32,-35,256,20)(bs=c;pos=r;w=80%;h=20;fs=0#32,-5,256,20)(bs=c;pos=r;w=80%;h=20;fs=0#32,25,256,20)))",
    ),
    (
      "justify_content_column_center_negative_space_gap__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(dir=r;bs=c;pos=r;h=10;cg=10;rg=10;ai=c;jc=c;fd=c#60,60,320,10(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,-35,256,20)(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,-5,256,20)(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,25,256,20)))",
    ),
    (
      "justify_content_column_end__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;jc=fe;fd=c#0,0,100,100(pos=r;h=10#0,70,100,10)(pos=r;h=10#0,80,100,10)(pos=r;h=10#0,90,100,10))",
    ),
    (
      "justify_content_column_end__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;jc=fe;fd=c#0,0,100,100(dir=r;pos=r;h=10#0,70,100,10)(dir=r;pos=r;h=10#0,80,100,10)(dir=r;pos=r;h=10#0,90,100,10))",
    ),
    (
      "justify_content_column_end__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;jc=fe;fd=c#0,0,100,100(bs=c;pos=r;h=10#0,70,100,10)(bs=c;pos=r;h=10#0,80,100,10)(bs=c;pos=r;h=10#0,90,100,10))",
    ),
    (
      "justify_content_column_end__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;jc=fe;fd=c#0,0,100,100(dir=r;bs=c;pos=r;h=10#0,70,100,10)(dir=r;bs=c;pos=r;h=10#0,80,100,10)(dir=r;bs=c;pos=r;h=10#0,90,100,10))",
    ),
    (
      "justify_content_column_end_negative_space__border_box_ltr", "1|M,M|(pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(pos=r;h=10;ai=c;jc=e;fd=c#60,60,200,10(pos=r;w=80%;h=20;fs=0#20,-50,160,20)(pos=r;w=80%;h=20;fs=0#20,-30,160,20)(pos=r;w=80%;h=20;fs=0#20,-10,160,20)))",
    ),
    (
      "justify_content_column_end_negative_space__border_box_rtl", "1|M,M|(dir=r;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(dir=r;pos=r;h=10;ai=c;jc=e;fd=c#60,60,200,10(dir=r;pos=r;w=80%;h=20;fs=0#20,-50,160,20)(dir=r;pos=r;w=80%;h=20;fs=0#20,-30,160,20)(dir=r;pos=r;w=80%;h=20;fs=0#20,-10,160,20)))",
    ),
    (
      "justify_content_column_end_negative_space__content_box_ltr", "1|M,M|(bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(bs=c;pos=r;h=10;ai=c;jc=e;fd=c#60,60,320,10(bs=c;pos=r;w=80%;h=20;fs=0#32,-50,256,20)(bs=c;pos=r;w=80%;h=20;fs=0#32,-30,256,20)(bs=c;pos=r;w=80%;h=20;fs=0#32,-10,256,20)))",
    ),
    (
      "justify_content_column_end_negative_space__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(dir=r;bs=c;pos=r;h=10;ai=c;jc=e;fd=c#60,60,320,10(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,-50,256,20)(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,-30,256,20)(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,-10,256,20)))",
    ),
    (
      "justify_content_column_end_negative_space_gap__border_box_ltr", "1|M,M|(pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(pos=r;h=10;cg=10;rg=10;ai=c;jc=e;fd=c#60,60,200,10(pos=r;w=80%;h=20;fs=0#20,-70,160,20)(pos=r;w=80%;h=20;fs=0#20,-40,160,20)(pos=r;w=80%;h=20;fs=0#20,-10,160,20)))",
    ),
    (
      "justify_content_column_end_negative_space_gap__border_box_rtl", "1|M,M|(dir=r;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(dir=r;pos=r;h=10;cg=10;rg=10;ai=c;jc=e;fd=c#60,60,200,10(dir=r;pos=r;w=80%;h=20;fs=0#20,-70,160,20)(dir=r;pos=r;w=80%;h=20;fs=0#20,-40,160,20)(dir=r;pos=r;w=80%;h=20;fs=0#20,-10,160,20)))",
    ),
    (
      "justify_content_column_end_negative_space_gap__content_box_ltr", "1|M,M|(bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(bs=c;pos=r;h=10;cg=10;rg=10;ai=c;jc=e;fd=c#60,60,320,10(bs=c;pos=r;w=80%;h=20;fs=0#32,-70,256,20)(bs=c;pos=r;w=80%;h=20;fs=0#32,-40,256,20)(bs=c;pos=r;w=80%;h=20;fs=0#32,-10,256,20)))",
    ),
    (
      "justify_content_column_end_negative_space_gap__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(dir=r;bs=c;pos=r;h=10;cg=10;rg=10;ai=c;jc=e;fd=c#60,60,320,10(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,-70,256,20)(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,-40,256,20)(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,-10,256,20)))",
    ),
    (
      "justify_content_column_end_reverse__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;jc=fe;fd=c#0,0,100,100(pos=r;h=10#0,70,100,10)(pos=r;h=10#0,80,100,10)(pos=r;h=10#0,90,100,10))",
    ),
    (
      "justify_content_column_end_reverse__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;jc=fe;fd=c#0,0,100,100(dir=r;pos=r;h=10#0,70,100,10)(dir=r;pos=r;h=10#0,80,100,10)(dir=r;pos=r;h=10#0,90,100,10))",
    ),
    (
      "justify_content_column_end_reverse__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;jc=fe;fd=c#0,0,100,100(bs=c;pos=r;h=10#0,70,100,10)(bs=c;pos=r;h=10#0,80,100,10)(bs=c;pos=r;h=10#0,90,100,10))",
    ),
    (
      "justify_content_column_end_reverse__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;jc=fe;fd=c#0,0,100,100(dir=r;bs=c;pos=r;h=10#0,70,100,10)(dir=r;bs=c;pos=r;h=10#0,80,100,10)(dir=r;bs=c;pos=r;h=10#0,90,100,10))",
    ),
    (
      "justify_content_column_flex_end__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;jc=fe;fd=c#0,0,100,100(pos=r;h=10#0,70,100,10)(pos=r;h=10#0,80,100,10)(pos=r;h=10#0,90,100,10))",
    ),
    (
      "justify_content_column_flex_end__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;jc=fe;fd=c#0,0,100,100(dir=r;pos=r;h=10#0,70,100,10)(dir=r;pos=r;h=10#0,80,100,10)(dir=r;pos=r;h=10#0,90,100,10))",
    ),
    (
      "justify_content_column_flex_end__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;jc=fe;fd=c#0,0,100,100(bs=c;pos=r;h=10#0,70,100,10)(bs=c;pos=r;h=10#0,80,100,10)(bs=c;pos=r;h=10#0,90,100,10))",
    ),
    (
      "justify_content_column_flex_end__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;jc=fe;fd=c#0,0,100,100(dir=r;bs=c;pos=r;h=10#0,70,100,10)(dir=r;bs=c;pos=r;h=10#0,80,100,10)(dir=r;bs=c;pos=r;h=10#0,90,100,10))",
    ),
    (
      "justify_content_column_flex_end_reverse__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;jc=fe;fd=cr#0,0,100,100(pos=r;h=10#0,20,100,10)(pos=r;h=10#0,10,100,10)(pos=r;h=10#0,0,100,10))",
    ),
    (
      "justify_content_column_flex_end_reverse__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;jc=fe;fd=cr#0,0,100,100(dir=r;pos=r;h=10#0,20,100,10)(dir=r;pos=r;h=10#0,10,100,10)(dir=r;pos=r;h=10#0,0,100,10))",
    ),
    (
      "justify_content_column_flex_end_reverse__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;jc=fe;fd=cr#0,0,100,100(bs=c;pos=r;h=10#0,20,100,10)(bs=c;pos=r;h=10#0,10,100,10)(bs=c;pos=r;h=10#0,0,100,10))",
    ),
    (
      "justify_content_column_flex_end_reverse__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;jc=fe;fd=cr#0,0,100,100(dir=r;bs=c;pos=r;h=10#0,20,100,10)(dir=r;bs=c;pos=r;h=10#0,10,100,10)(dir=r;bs=c;pos=r;h=10#0,0,100,10))",
    ),
    (
      "justify_content_column_flex_start__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;jc=fs;fd=c#0,0,100,100(pos=r;h=10#0,0,100,10)(pos=r;h=10#0,10,100,10)(pos=r;h=10#0,20,100,10))",
    ),
    (
      "justify_content_column_flex_start__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;jc=fs;fd=c#0,0,100,100(dir=r;pos=r;h=10#0,0,100,10)(dir=r;pos=r;h=10#0,10,100,10)(dir=r;pos=r;h=10#0,20,100,10))",
    ),
    (
      "justify_content_column_flex_start__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;jc=fs;fd=c#0,0,100,100(bs=c;pos=r;h=10#0,0,100,10)(bs=c;pos=r;h=10#0,10,100,10)(bs=c;pos=r;h=10#0,20,100,10))",
    ),
    (
      "justify_content_column_flex_start__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;jc=fs;fd=c#0,0,100,100(dir=r;bs=c;pos=r;h=10#0,0,100,10)(dir=r;bs=c;pos=r;h=10#0,10,100,10)(dir=r;bs=c;pos=r;h=10#0,20,100,10))",
    ),
    (
      "justify_content_column_flex_start_reverse__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;jc=fs;fd=cr#0,0,100,100(pos=r;h=10#0,90,100,10)(pos=r;h=10#0,80,100,10)(pos=r;h=10#0,70,100,10))",
    ),
    (
      "justify_content_column_flex_start_reverse__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;jc=fs;fd=cr#0,0,100,100(dir=r;pos=r;h=10#0,90,100,10)(dir=r;pos=r;h=10#0,80,100,10)(dir=r;pos=r;h=10#0,70,100,10))",
    ),
    (
      "justify_content_column_flex_start_reverse__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;jc=fs;fd=cr#0,0,100,100(bs=c;pos=r;h=10#0,90,100,10)(bs=c;pos=r;h=10#0,80,100,10)(bs=c;pos=r;h=10#0,70,100,10))",
    ),
    (
      "justify_content_column_flex_start_reverse__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;jc=fs;fd=cr#0,0,100,100(dir=r;bs=c;pos=r;h=10#0,90,100,10)(dir=r;bs=c;pos=r;h=10#0,80,100,10)(dir=r;bs=c;pos=r;h=10#0,70,100,10))",
    ),
    (
      "justify_content_column_max_height_and_margin__border_box_ltr", "1|M,M|(pos=a#0,0,20,180(pos=r;h=100;xh=80;mt=100;jc=c;fd=c#0,100,20,80(pos=r;w=20;h=20#0,30,20,20)))",
    ),
    (
      "justify_content_column_max_height_and_margin__border_box_rtl", "1|M,M|(dir=r;pos=a#0,0,20,180(dir=r;pos=r;h=100;xh=80;mt=100;jc=c;fd=c#0,100,20,80(dir=r;pos=r;w=20;h=20#0,30,20,20)))",
    ),
    (
      "justify_content_column_max_height_and_margin__content_box_ltr", "1|M,M|(bs=c;pos=a#0,0,20,180(bs=c;pos=r;h=100;xh=80;mt=100;jc=c;fd=c#0,100,20,80(bs=c;pos=r;w=20;h=20#0,30,20,20)))",
    ),
    (
      "justify_content_column_max_height_and_margin__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a#0,0,20,180(dir=r;bs=c;pos=r;h=100;xh=80;mt=100;jc=c;fd=c#0,100,20,80(dir=r;bs=c;pos=r;w=20;h=20#0,30,20,20)))",
    ),
    (
      "justify_content_column_min_height_and_margin__border_box_ltr", "1|M,M|(pos=a#0,0,20,150(pos=r;mh=50;mt=100;jc=c;fd=c#0,100,20,50(pos=r;w=20;h=20#0,15,20,20)))",
    ),
    (
      "justify_content_column_min_height_and_margin__border_box_rtl", "1|M,M|(dir=r;pos=a#0,0,20,150(dir=r;pos=r;mh=50;mt=100;jc=c;fd=c#0,100,20,50(dir=r;pos=r;w=20;h=20#0,15,20,20)))",
    ),
    (
      "justify_content_column_min_height_and_margin__content_box_ltr", "1|M,M|(bs=c;pos=a#0,0,20,150(bs=c;pos=r;mh=50;mt=100;jc=c;fd=c#0,100,20,50(bs=c;pos=r;w=20;h=20#0,15,20,20)))",
    ),
    (
      "justify_content_column_min_height_and_margin__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a#0,0,20,150(dir=r;bs=c;pos=r;mh=50;mt=100;jc=c;fd=c#0,100,20,50(dir=r;bs=c;pos=r;w=20;h=20#0,15,20,20)))",
    ),
    (
      "justify_content_column_min_height_and_margin_bottom__border_box_ltr", "1|M,M|(pos=a;mh=50;jc=c;fd=c#0,0,20,50(pos=r;w=20;h=20;mb=10#0,10,20,20))",
    ),
    (
      "justify_content_column_min_height_and_margin_bottom__border_box_rtl", "1|M,M|(dir=r;pos=a;mh=50;jc=c;fd=c#0,0,20,50(dir=r;pos=r;w=20;h=20;mb=10#0,10,20,20))",
    ),
    (
      "justify_content_column_min_height_and_margin_bottom__content_box_ltr", "1|M,M|(bs=c;pos=a;mh=50;jc=c;fd=c#0,0,20,50(bs=c;pos=r;w=20;h=20;mb=10#0,10,20,20))",
    ),
    (
      "justify_content_column_min_height_and_margin_bottom__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;mh=50;jc=c;fd=c#0,0,20,50(dir=r;bs=c;pos=r;w=20;h=20;mb=10#0,10,20,20))",
    ),
    (
      "justify_content_column_min_height_and_margin_top__border_box_ltr", "1|M,M|(pos=a;mh=50;jc=c;fd=c#0,0,20,50(pos=r;w=20;h=20;mt=10#0,20,20,20))",
    ),
    (
      "justify_content_column_min_height_and_margin_top__border_box_rtl", "1|M,M|(dir=r;pos=a;mh=50;jc=c;fd=c#0,0,20,50(dir=r;pos=r;w=20;h=20;mt=10#0,20,20,20))",
    ),
    (
      "justify_content_column_min_height_and_margin_top__content_box_ltr", "1|M,M|(bs=c;pos=a;mh=50;jc=c;fd=c#0,0,20,50(bs=c;pos=r;w=20;h=20;mt=10#0,20,20,20))",
    ),
    (
      "justify_content_column_min_height_and_margin_top__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;mh=50;jc=c;fd=c#0,0,20,50(dir=r;bs=c;pos=r;w=20;h=20;mt=10#0,20,20,20))",
    ),
    (
      "justify_content_column_space_around__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;jc=sa;fd=c#0,0,100,100(pos=r;h=10#0,12,100,10)(pos=r;h=10#0,45,100,10)(pos=r;h=10#0,78,100,10))",
    ),
    (
      "justify_content_column_space_around__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;jc=sa;fd=c#0,0,100,100(dir=r;pos=r;h=10#0,12,100,10)(dir=r;pos=r;h=10#0,45,100,10)(dir=r;pos=r;h=10#0,78,100,10))",
    ),
    (
      "justify_content_column_space_around__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;jc=sa;fd=c#0,0,100,100(bs=c;pos=r;h=10#0,12,100,10)(bs=c;pos=r;h=10#0,45,100,10)(bs=c;pos=r;h=10#0,78,100,10))",
    ),
    (
      "justify_content_column_space_around__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;jc=sa;fd=c#0,0,100,100(dir=r;bs=c;pos=r;h=10#0,12,100,10)(dir=r;bs=c;pos=r;h=10#0,45,100,10)(dir=r;bs=c;pos=r;h=10#0,78,100,10))",
    ),
    (
      "justify_content_column_space_around_negative_space__border_box_ltr", "1|M,M|(pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(pos=r;h=10;ai=c;jc=sa;fd=c#60,60,200,10(pos=r;w=80%;h=20;fs=0#20,0,160,20)(pos=r;w=80%;h=20;fs=0#20,20,160,20)(pos=r;w=80%;h=20;fs=0#20,40,160,20)))",
    ),
    (
      "justify_content_column_space_around_negative_space__border_box_rtl", "1|M,M|(dir=r;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(dir=r;pos=r;h=10;ai=c;jc=sa;fd=c#60,60,200,10(dir=r;pos=r;w=80%;h=20;fs=0#20,0,160,20)(dir=r;pos=r;w=80%;h=20;fs=0#20,20,160,20)(dir=r;pos=r;w=80%;h=20;fs=0#20,40,160,20)))",
    ),
    (
      "justify_content_column_space_around_negative_space__content_box_ltr", "1|M,M|(bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(bs=c;pos=r;h=10;ai=c;jc=sa;fd=c#60,60,320,10(bs=c;pos=r;w=80%;h=20;fs=0#32,0,256,20)(bs=c;pos=r;w=80%;h=20;fs=0#32,20,256,20)(bs=c;pos=r;w=80%;h=20;fs=0#32,40,256,20)))",
    ),
    (
      "justify_content_column_space_around_negative_space__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(dir=r;bs=c;pos=r;h=10;ai=c;jc=sa;fd=c#60,60,320,10(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,0,256,20)(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,20,256,20)(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,40,256,20)))",
    ),
    (
      "justify_content_column_space_around_negative_space_gap__border_box_ltr", "1|M,M|(pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(pos=r;h=10;cg=10;rg=10;ai=c;jc=sa;fd=c#60,60,200,10(pos=r;w=80%;h=20;fs=0#20,0,160,20)(pos=r;w=80%;h=20;fs=0#20,30,160,20)(pos=r;w=80%;h=20;fs=0#20,60,160,20)))",
    ),
    (
      "justify_content_column_space_around_negative_space_gap__border_box_rtl", "1|M,M|(dir=r;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(dir=r;pos=r;h=10;cg=10;rg=10;ai=c;jc=sa;fd=c#60,60,200,10(dir=r;pos=r;w=80%;h=20;fs=0#20,0,160,20)(dir=r;pos=r;w=80%;h=20;fs=0#20,30,160,20)(dir=r;pos=r;w=80%;h=20;fs=0#20,60,160,20)))",
    ),
    (
      "justify_content_column_space_around_negative_space_gap__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(bs=c;pos=r;h=10;cg=10;rg=10;ai=c;jc=sa;fd=c#60,60,320,10(bs=c;pos=r;w=80%;h=20;fs=0#32,0,256,20)(bs=c;pos=r;w=80%;h=20;fs=0#32,30,256,20)(bs=c;pos=r;w=80%;h=20;fs=0#32,60,256,20)))",
    ),
    (
      "justify_content_column_space_around_negative_space_gap__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(dir=r;bs=c;pos=r;h=10;cg=10;rg=10;ai=c;jc=sa;fd=c#60,60,320,10(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,0,256,20)(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,30,256,20)(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,60,256,20)))",
    ),
    (
      "justify_content_column_space_between__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;jc=sb;fd=c#0,0,100,100(pos=r;h=10#0,0,100,10)(pos=r;h=10#0,45,100,10)(pos=r;h=10#0,90,100,10))",
    ),
    (
      "justify_content_column_space_between__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;jc=sb;fd=c#0,0,100,100(dir=r;pos=r;h=10#0,0,100,10)(dir=r;pos=r;h=10#0,45,100,10)(dir=r;pos=r;h=10#0,90,100,10))",
    ),
    (
      "justify_content_column_space_between__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;jc=sb;fd=c#0,0,100,100(bs=c;pos=r;h=10#0,0,100,10)(bs=c;pos=r;h=10#0,45,100,10)(bs=c;pos=r;h=10#0,90,100,10))",
    ),
    (
      "justify_content_column_space_between__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;jc=sb;fd=c#0,0,100,100(dir=r;bs=c;pos=r;h=10#0,0,100,10)(dir=r;bs=c;pos=r;h=10#0,45,100,10)(dir=r;bs=c;pos=r;h=10#0,90,100,10))",
    ),
    (
      "justify_content_column_space_between_negative_space__border_box_ltr", "1|M,M|(pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(pos=r;h=10;ai=c;jc=sb;fd=c#60,60,200,10(pos=r;w=80%;h=20;fs=0#20,0,160,20)(pos=r;w=80%;h=20;fs=0#20,20,160,20)(pos=r;w=80%;h=20;fs=0#20,40,160,20)))",
    ),
    (
      "justify_content_column_space_between_negative_space__border_box_rtl", "1|M,M|(dir=r;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(dir=r;pos=r;h=10;ai=c;jc=sb;fd=c#60,60,200,10(dir=r;pos=r;w=80%;h=20;fs=0#20,0,160,20)(dir=r;pos=r;w=80%;h=20;fs=0#20,20,160,20)(dir=r;pos=r;w=80%;h=20;fs=0#20,40,160,20)))",
    ),
    (
      "justify_content_column_space_between_negative_space__content_box_ltr", "1|M,M|(bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(bs=c;pos=r;h=10;ai=c;jc=sb;fd=c#60,60,320,10(bs=c;pos=r;w=80%;h=20;fs=0#32,0,256,20)(bs=c;pos=r;w=80%;h=20;fs=0#32,20,256,20)(bs=c;pos=r;w=80%;h=20;fs=0#32,40,256,20)))",
    ),
    (
      "justify_content_column_space_between_negative_space__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(dir=r;bs=c;pos=r;h=10;ai=c;jc=sb;fd=c#60,60,320,10(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,0,256,20)(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,20,256,20)(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,40,256,20)))",
    ),
    (
      "justify_content_column_space_between_negative_space_gap__border_box_ltr",
      "1|M,M|(pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(pos=r;h=10;cg=10;rg=10;ai=c;jc=sb;fd=c#60,60,200,10(pos=r;w=80%;h=20;fs=0#20,0,160,20)(pos=r;w=80%;h=20;fs=0#20,30,160,20)(pos=r;w=80%;h=20;fs=0#20,60,160,20)))",
    ),
    (
      "justify_content_column_space_between_negative_space_gap__border_box_rtl",
      "1|M,M|(dir=r;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(dir=r;pos=r;h=10;cg=10;rg=10;ai=c;jc=sb;fd=c#60,60,200,10(dir=r;pos=r;w=80%;h=20;fs=0#20,0,160,20)(dir=r;pos=r;w=80%;h=20;fs=0#20,30,160,20)(dir=r;pos=r;w=80%;h=20;fs=0#20,60,160,20)))",
    ),
    (
      "justify_content_column_space_between_negative_space_gap__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(bs=c;pos=r;h=10;cg=10;rg=10;ai=c;jc=sb;fd=c#60,60,320,10(bs=c;pos=r;w=80%;h=20;fs=0#32,0,256,20)(bs=c;pos=r;w=80%;h=20;fs=0#32,30,256,20)(bs=c;pos=r;w=80%;h=20;fs=0#32,60,256,20)))",
    ),
    (
      "justify_content_column_space_between_negative_space_gap__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(dir=r;bs=c;pos=r;h=10;cg=10;rg=10;ai=c;jc=sb;fd=c#60,60,320,10(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,0,256,20)(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,30,256,20)(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,60,256,20)))",
    ),
    (
      "justify_content_column_space_evenly__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;jc=se;fd=c#0,0,100,100(pos=r;h=10#0,18,100,10)(pos=r;h=10#0,45,100,10)(pos=r;h=10#0,73,100,10))",
    ),
    (
      "justify_content_column_space_evenly__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;jc=se;fd=c#0,0,100,100(dir=r;pos=r;h=10#0,18,100,10)(dir=r;pos=r;h=10#0,45,100,10)(dir=r;pos=r;h=10#0,73,100,10))",
    ),
    (
      "justify_content_column_space_evenly__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;jc=se;fd=c#0,0,100,100(bs=c;pos=r;h=10#0,18,100,10)(bs=c;pos=r;h=10#0,45,100,10)(bs=c;pos=r;h=10#0,73,100,10))",
    ),
    (
      "justify_content_column_space_evenly__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;jc=se;fd=c#0,0,100,100(dir=r;bs=c;pos=r;h=10#0,18,100,10)(dir=r;bs=c;pos=r;h=10#0,45,100,10)(dir=r;bs=c;pos=r;h=10#0,73,100,10))",
    ),
    (
      "justify_content_column_space_evenly_negative_space__border_box_ltr", "1|M,M|(pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(pos=r;h=10;ai=c;jc=se;fd=c#60,60,200,10(pos=r;w=80%;h=20;fs=0#20,0,160,20)(pos=r;w=80%;h=20;fs=0#20,20,160,20)(pos=r;w=80%;h=20;fs=0#20,40,160,20)))",
    ),
    (
      "justify_content_column_space_evenly_negative_space__border_box_rtl", "1|M,M|(dir=r;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(dir=r;pos=r;h=10;ai=c;jc=se;fd=c#60,60,200,10(dir=r;pos=r;w=80%;h=20;fs=0#20,0,160,20)(dir=r;pos=r;w=80%;h=20;fs=0#20,20,160,20)(dir=r;pos=r;w=80%;h=20;fs=0#20,40,160,20)))",
    ),
    (
      "justify_content_column_space_evenly_negative_space__content_box_ltr", "1|M,M|(bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(bs=c;pos=r;h=10;ai=c;jc=se;fd=c#60,60,320,10(bs=c;pos=r;w=80%;h=20;fs=0#32,0,256,20)(bs=c;pos=r;w=80%;h=20;fs=0#32,20,256,20)(bs=c;pos=r;w=80%;h=20;fs=0#32,40,256,20)))",
    ),
    (
      "justify_content_column_space_evenly_negative_space__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(dir=r;bs=c;pos=r;h=10;ai=c;jc=se;fd=c#60,60,320,10(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,0,256,20)(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,20,256,20)(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,40,256,20)))",
    ),
    (
      "justify_content_column_space_evenly_negative_space_gap__border_box_ltr", "1|M,M|(pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(pos=r;h=10;cg=10;rg=10;ai=c;jc=se;fd=c#60,60,200,10(pos=r;w=80%;h=20;fs=0#20,0,160,20)(pos=r;w=80%;h=20;fs=0#20,30,160,20)(pos=r;w=80%;h=20;fs=0#20,60,160,20)))",
    ),
    (
      "justify_content_column_space_evenly_negative_space_gap__border_box_rtl", "1|M,M|(dir=r;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(dir=r;pos=r;h=10;cg=10;rg=10;ai=c;jc=se;fd=c#60,60,200,10(dir=r;pos=r;w=80%;h=20;fs=0#20,0,160,20)(dir=r;pos=r;w=80%;h=20;fs=0#20,30,160,20)(dir=r;pos=r;w=80%;h=20;fs=0#20,60,160,20)))",
    ),
    (
      "justify_content_column_space_evenly_negative_space_gap__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(bs=c;pos=r;h=10;cg=10;rg=10;ai=c;jc=se;fd=c#60,60,320,10(bs=c;pos=r;w=80%;h=20;fs=0#32,0,256,20)(bs=c;pos=r;w=80%;h=20;fs=0#32,30,256,20)(bs=c;pos=r;w=80%;h=20;fs=0#32,60,256,20)))",
    ),
    (
      "justify_content_column_space_evenly_negative_space_gap__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(dir=r;bs=c;pos=r;h=10;cg=10;rg=10;ai=c;jc=se;fd=c#60,60,320,10(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,0,256,20)(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,30,256,20)(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,60,256,20)))",
    ),
    (
      "justify_content_column_start__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;jc=s;fd=c#0,0,100,100(pos=r;h=10#0,0,100,10)(pos=r;h=10#0,10,100,10)(pos=r;h=10#0,20,100,10))",
    ),
    (
      "justify_content_column_start__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;jc=s;fd=c#0,0,100,100(dir=r;pos=r;h=10#0,0,100,10)(dir=r;pos=r;h=10#0,10,100,10)(dir=r;pos=r;h=10#0,20,100,10))",
    ),
    (
      "justify_content_column_start__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;jc=s;fd=c#0,0,100,100(bs=c;pos=r;h=10#0,0,100,10)(bs=c;pos=r;h=10#0,10,100,10)(bs=c;pos=r;h=10#0,20,100,10))",
    ),
    (
      "justify_content_column_start__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;jc=s;fd=c#0,0,100,100(dir=r;bs=c;pos=r;h=10#0,0,100,10)(dir=r;bs=c;pos=r;h=10#0,10,100,10)(dir=r;bs=c;pos=r;h=10#0,20,100,10))",
    ),
    (
      "justify_content_column_start_negative_space__border_box_ltr", "1|M,M|(pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(pos=r;h=10;ai=c;jc=s;fd=c#60,60,200,10(pos=r;w=80%;h=20;fs=0#20,0,160,20)(pos=r;w=80%;h=20;fs=0#20,20,160,20)(pos=r;w=80%;h=20;fs=0#20,40,160,20)))",
    ),
    (
      "justify_content_column_start_negative_space__border_box_rtl", "1|M,M|(dir=r;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(dir=r;pos=r;h=10;ai=c;jc=s;fd=c#60,60,200,10(dir=r;pos=r;w=80%;h=20;fs=0#20,0,160,20)(dir=r;pos=r;w=80%;h=20;fs=0#20,20,160,20)(dir=r;pos=r;w=80%;h=20;fs=0#20,40,160,20)))",
    ),
    (
      "justify_content_column_start_negative_space__content_box_ltr", "1|M,M|(bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(bs=c;pos=r;h=10;ai=c;jc=s;fd=c#60,60,320,10(bs=c;pos=r;w=80%;h=20;fs=0#32,0,256,20)(bs=c;pos=r;w=80%;h=20;fs=0#32,20,256,20)(bs=c;pos=r;w=80%;h=20;fs=0#32,40,256,20)))",
    ),
    (
      "justify_content_column_start_negative_space__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(dir=r;bs=c;pos=r;h=10;ai=c;jc=s;fd=c#60,60,320,10(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,0,256,20)(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,20,256,20)(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,40,256,20)))",
    ),
    (
      "justify_content_column_start_negative_space_gap__border_box_ltr", "1|M,M|(pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(pos=r;h=10;cg=10;rg=10;ai=c;jc=s;fd=c#60,60,200,10(pos=r;w=80%;h=20;fs=0#20,0,160,20)(pos=r;w=80%;h=20;fs=0#20,30,160,20)(pos=r;w=80%;h=20;fs=0#20,60,160,20)))",
    ),
    (
      "justify_content_column_start_negative_space_gap__border_box_rtl", "1|M,M|(dir=r;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,320,320(dir=r;pos=r;h=10;cg=10;rg=10;ai=c;jc=s;fd=c#60,60,200,10(dir=r;pos=r;w=80%;h=20;fs=0#20,0,160,20)(dir=r;pos=r;w=80%;h=20;fs=0#20,30,160,20)(dir=r;pos=r;w=80%;h=20;fs=0#20,60,160,20)))",
    ),
    (
      "justify_content_column_start_negative_space_gap__content_box_ltr", "1|M,M|(bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(bs=c;pos=r;h=10;cg=10;rg=10;ai=c;jc=s;fd=c#60,60,320,10(bs=c;pos=r;w=80%;h=20;fs=0#32,0,256,20)(bs=c;pos=r;w=80%;h=20;fs=0#32,30,256,20)(bs=c;pos=r;w=80%;h=20;fs=0#32,60,256,20)))",
    ),
    (
      "justify_content_column_start_negative_space_gap__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=320;h=320;bt=60;br=60;bb=60;bl=60;fd=c#0,0,440,440(dir=r;bs=c;pos=r;h=10;cg=10;rg=10;ai=c;jc=s;fd=c#60,60,320,10(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,0,256,20)(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,30,256,20)(dir=r;bs=c;pos=r;w=80%;h=20;fs=0#32,60,256,20)))",
    ),
    (
      "justify_content_column_start_reverse__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;jc=s;fd=cr#0,0,100,100(pos=r;h=10#0,20,100,10)(pos=r;h=10#0,10,100,10)(pos=r;h=10#0,0,100,10))",
    ),
    (
      "justify_content_column_start_reverse__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;jc=s;fd=cr#0,0,100,100(dir=r;pos=r;h=10#0,20,100,10)(dir=r;pos=r;h=10#0,10,100,10)(dir=r;pos=r;h=10#0,0,100,10))",
    ),
    (
      "justify_content_column_start_reverse__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;jc=s;fd=cr#0,0,100,100(bs=c;pos=r;h=10#0,20,100,10)(bs=c;pos=r;h=10#0,10,100,10)(bs=c;pos=r;h=10#0,0,100,10))",
    ),
    (
      "justify_content_column_start_reverse__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;jc=s;fd=cr#0,0,100,100(dir=r;bs=c;pos=r;h=10#0,20,100,10)(dir=r;bs=c;pos=r;h=10#0,10,100,10)(dir=r;bs=c;pos=r;h=10#0,0,100,10))",
    ),
    (
      "justify_content_min_max__border_box_ltr", "1|M,M|(pos=a;w=100;mh=100;xh=200;jc=c;fd=c#0,0,100,100(pos=r;w=60;h=60#0,20,60,60))",
    ),
    (
      "justify_content_min_max__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;mh=100;xh=200;jc=c;fd=c#0,0,100,100(dir=r;pos=r;w=60;h=60#40,20,60,60))",
    ),
    (
      "justify_content_min_max__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;mh=100;xh=200;jc=c;fd=c#0,0,100,100(bs=c;pos=r;w=60;h=60#0,20,60,60))",
    ),
    (
      "justify_content_min_max__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;mh=100;xh=200;jc=c;fd=c#0,0,100,100(dir=r;bs=c;pos=r;w=60;h=60#40,20,60,60))",
    ),
    (
      "justify_content_min_width_with_padding_child_width_greater_than_parent__border_box_ltr",
      "1|M,M|(pos=a;w=1000;h=1584;ac=st;fd=c#0,0,1000,1584(pos=r;ac=st#0,0,1000,100(pos=r;mw=400;pr=100;pl=100;ac=st;jc=c#0,0,500,100(pos=r;w=300;h=100;ac=st#100,0,300,100))))",
    ),
    (
      "justify_content_min_width_with_padding_child_width_greater_than_parent__border_box_rtl",
      "1|M,M|(dir=r;pos=a;w=1000;h=1584;ac=st;fd=c#0,0,1000,1584(dir=r;pos=r;ac=st#0,0,1000,100(dir=r;pos=r;mw=400;pr=100;pl=100;ac=st;jc=c#500,0,500,100(dir=r;pos=r;w=300;h=100;ac=st#100,0,300,100))))",
    ),
    (
      "justify_content_min_width_with_padding_child_width_greater_than_parent__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=1000;h=1584;ac=st;fd=c#0,0,1000,1584(bs=c;pos=r;ac=st#0,0,1000,100(bs=c;pos=r;mw=400;pr=100;pl=100;ac=st;jc=c#0,0,600,100(bs=c;pos=r;w=300;h=100;ac=st#150,0,300,100))))",
    ),
    (
      "justify_content_min_width_with_padding_child_width_greater_than_parent__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=1000;h=1584;ac=st;fd=c#0,0,1000,1584(dir=r;bs=c;pos=r;ac=st#0,0,1000,100(dir=r;bs=c;pos=r;mw=400;pr=100;pl=100;ac=st;jc=c#400,0,600,100(dir=r;bs=c;pos=r;w=300;h=100;ac=st#150,0,300,100))))",
    ),
    (
      "justify_content_min_width_with_padding_child_width_lower_than_parent__border_box_ltr",
      "1|M,M|(pos=a;w=1080;h=1584;ac=st;fd=c#0,0,1080,1584(pos=r;ac=st#0,0,1080,100(pos=r;mw=400;pr=100;pl=100;ac=st;jc=c#0,0,400,100(pos=r;w=199;h=100;ac=st#101,0,199,100))))",
    ),
    (
      "justify_content_min_width_with_padding_child_width_lower_than_parent__border_box_rtl",
      "1|M,M|(dir=r;pos=a;w=1080;h=1584;ac=st;fd=c#0,0,1080,1584(dir=r;pos=r;ac=st#0,0,1080,100(dir=r;pos=r;mw=400;pr=100;pl=100;ac=st;jc=c#680,0,400,100(dir=r;pos=r;w=199;h=100;ac=st#101,0,199,100))))",
    ),
    (
      "justify_content_min_width_with_padding_child_width_lower_than_parent__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=1080;h=1584;ac=st;fd=c#0,0,1080,1584(bs=c;pos=r;ac=st#0,0,1080,100(bs=c;pos=r;mw=400;pr=100;pl=100;ac=st;jc=c#0,0,600,100(bs=c;pos=r;w=199;h=100;ac=st#201,0,199,100))))",
    ),
    (
      "justify_content_min_width_with_padding_child_width_lower_than_parent__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=1080;h=1584;ac=st;fd=c#0,0,1080,1584(dir=r;bs=c;pos=r;ac=st#0,0,1080,100(dir=r;bs=c;pos=r;mw=400;pr=100;pl=100;ac=st;jc=c#480,0,600,100(dir=r;bs=c;pos=r;w=199;h=100;ac=st#201,0,199,100))))",
    ),
    (
      "justify_content_overflow_min_max__border_box_ltr", "1|M,M|(pos=a;mh=100;xh=110;jc=c;fd=c#0,0,50,110(pos=r;w=50;h=50;fs=0#0,-20,50,50)(pos=r;w=50;h=50;fs=0#0,30,50,50)(pos=r;w=50;h=50;fs=0#0,80,50,50))",
    ),
    (
      "justify_content_overflow_min_max__border_box_rtl", "1|M,M|(dir=r;pos=a;mh=100;xh=110;jc=c;fd=c#0,0,50,110(dir=r;pos=r;w=50;h=50;fs=0#0,-20,50,50)(dir=r;pos=r;w=50;h=50;fs=0#0,30,50,50)(dir=r;pos=r;w=50;h=50;fs=0#0,80,50,50))",
    ),
    (
      "justify_content_overflow_min_max__content_box_ltr", "1|M,M|(bs=c;pos=a;mh=100;xh=110;jc=c;fd=c#0,0,50,110(bs=c;pos=r;w=50;h=50;fs=0#0,-20,50,50)(bs=c;pos=r;w=50;h=50;fs=0#0,30,50,50)(bs=c;pos=r;w=50;h=50;fs=0#0,80,50,50))",
    ),
    (
      "justify_content_overflow_min_max__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;mh=100;xh=110;jc=c;fd=c#0,0,50,110(dir=r;bs=c;pos=r;w=50;h=50;fs=0#0,-20,50,50)(dir=r;bs=c;pos=r;w=50;h=50;fs=0#0,30,50,50)(dir=r;bs=c;pos=r;w=50;h=50;fs=0#0,80,50,50))",
    ),
    (
      "justify_content_row_center__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;jc=c#0,0,100,100(pos=r;w=10#35,0,10,100)(pos=r;w=10#45,0,10,100)(pos=r;w=10#55,0,10,100))",
    ),
    (
      "justify_content_row_center__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;jc=c#0,0,100,100(dir=r;pos=r;w=10#55,0,10,100)(dir=r;pos=r;w=10#45,0,10,100)(dir=r;pos=r;w=10#35,0,10,100))",
    ),
    (
      "justify_content_row_center__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;jc=c#0,0,100,100(bs=c;pos=r;w=10#35,0,10,100)(bs=c;pos=r;w=10#45,0,10,100)(bs=c;pos=r;w=10#55,0,10,100))",
    ),
    (
      "justify_content_row_center__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;jc=c#0,0,100,100(dir=r;bs=c;pos=r;w=10#55,0,10,100)(dir=r;bs=c;pos=r;w=10#45,0,10,100)(dir=r;bs=c;pos=r;w=10#35,0,10,100))",
    ),
    (
      "justify_content_row_flex_end__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;jc=fe#0,0,100,100(pos=r;w=10#70,0,10,100)(pos=r;w=10#80,0,10,100)(pos=r;w=10#90,0,10,100))",
    ),
    (
      "justify_content_row_flex_end__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;jc=fe#0,0,100,100(dir=r;pos=r;w=10#20,0,10,100)(dir=r;pos=r;w=10#10,0,10,100)(dir=r;pos=r;w=10#0,0,10,100))",
    ),
    (
      "justify_content_row_flex_end__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;jc=fe#0,0,100,100(bs=c;pos=r;w=10#70,0,10,100)(bs=c;pos=r;w=10#80,0,10,100)(bs=c;pos=r;w=10#90,0,10,100))",
    ),
    (
      "justify_content_row_flex_end__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;jc=fe#0,0,100,100(dir=r;bs=c;pos=r;w=10#20,0,10,100)(dir=r;bs=c;pos=r;w=10#10,0,10,100)(dir=r;bs=c;pos=r;w=10#0,0,10,100))",
    ),
    (
      "justify_content_row_flex_start__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;jc=fs#0,0,100,100(pos=r;w=10#0,0,10,100)(pos=r;w=10#10,0,10,100)(pos=r;w=10#20,0,10,100))",
    ),
    (
      "justify_content_row_flex_start__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;jc=fs#0,0,100,100(dir=r;pos=r;w=10#90,0,10,100)(dir=r;pos=r;w=10#80,0,10,100)(dir=r;pos=r;w=10#70,0,10,100))",
    ),
    (
      "justify_content_row_flex_start__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;jc=fs#0,0,100,100(bs=c;pos=r;w=10#0,0,10,100)(bs=c;pos=r;w=10#10,0,10,100)(bs=c;pos=r;w=10#20,0,10,100))",
    ),
    (
      "justify_content_row_flex_start__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;jc=fs#0,0,100,100(dir=r;bs=c;pos=r;w=10#90,0,10,100)(dir=r;bs=c;pos=r;w=10#80,0,10,100)(dir=r;bs=c;pos=r;w=10#70,0,10,100))",
    ),
    (
      "justify_content_row_max_width_and_margin__border_box_ltr", "1|M,M|(pos=a;w=100;xw=80;jc=c#0,0,80,20(pos=r;w=20;h=20;ml=100#90,0,0,20))",
    ),
    (
      "justify_content_row_max_width_and_margin__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;xw=80;jc=c#0,0,80,20(dir=r;pos=r;w=20;h=20;ml=100#90,0,0,20))",
    ),
    (
      "justify_content_row_max_width_and_margin__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;xw=80;jc=c#0,0,80,20(bs=c;pos=r;w=20;h=20;ml=100#90,0,0,20))",
    ),
    (
      "justify_content_row_max_width_and_margin__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;xw=80;jc=c#0,0,80,20(dir=r;bs=c;pos=r;w=20;h=20;ml=100#90,0,0,20))",
    ),
    (
      "justify_content_row_min_width_and_margin__border_box_ltr", "1|M,M|(pos=a;mw=50;jc=c#0,0,50,20(pos=r;w=20;h=20;ml=10#20,0,20,20))",
    ),
    (
      "justify_content_row_min_width_and_margin__border_box_rtl", "1|M,M|(dir=r;pos=a;mw=50;jc=c#0,0,50,20(dir=r;pos=r;w=20;h=20;ml=10#20,0,20,20))",
    ),
    (
      "justify_content_row_min_width_and_margin__content_box_ltr", "1|M,M|(bs=c;pos=a;mw=50;jc=c#0,0,50,20(bs=c;pos=r;w=20;h=20;ml=10#20,0,20,20))",
    ),
    (
      "justify_content_row_min_width_and_margin__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;mw=50;jc=c#0,0,50,20(dir=r;bs=c;pos=r;w=20;h=20;ml=10#20,0,20,20))",
    ),
    (
      "justify_content_row_reverse_stretch_overflow__border_box_ltr", "1|M,M|(pos=a;w=40;h=40;jc=st;fd=rr#0,0,40,40(pos=r;w=47;h=20;fs=0#-7,0,47,20))",
    ),
    (
      "justify_content_row_reverse_stretch_overflow__border_box_rtl", "1|M,M|(dir=r;pos=a;w=40;h=40;jc=st;fd=rr#0,0,40,40(dir=r;pos=r;w=47;h=20;fs=0#0,0,47,20))",
    ),
    (
      "justify_content_row_reverse_stretch_overflow__content_box_ltr", "1|M,M|(bs=c;pos=a;w=40;h=40;jc=st;fd=rr#0,0,40,40(bs=c;pos=r;w=47;h=20;fs=0#-7,0,47,20))",
    ),
    (
      "justify_content_row_reverse_stretch_overflow__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=40;h=40;jc=st;fd=rr#0,0,40,40(dir=r;bs=c;pos=r;w=47;h=20;fs=0#0,0,47,20))",
    ),
    (
      "justify_content_row_space_around__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;jc=sa#0,0,100,100(pos=r;w=10#12,0,10,100)(pos=r;w=10#45,0,10,100)(pos=r;w=10#78,0,10,100))",
    ),
    (
      "justify_content_row_space_around__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;jc=sa#0,0,100,100(dir=r;pos=r;w=10#78,0,10,100)(dir=r;pos=r;w=10#45,0,10,100)(dir=r;pos=r;w=10#12,0,10,100))",
    ),
    (
      "justify_content_row_space_around__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;jc=sa#0,0,100,100(bs=c;pos=r;w=10#12,0,10,100)(bs=c;pos=r;w=10#45,0,10,100)(bs=c;pos=r;w=10#78,0,10,100))",
    ),
    (
      "justify_content_row_space_around__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;jc=sa#0,0,100,100(dir=r;bs=c;pos=r;w=10#78,0,10,100)(dir=r;bs=c;pos=r;w=10#45,0,10,100)(dir=r;bs=c;pos=r;w=10#12,0,10,100))",
    ),
    (
      "justify_content_row_space_between__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;jc=sb#0,0,100,100(pos=r;w=10#0,0,10,100)(pos=r;w=10#45,0,10,100)(pos=r;w=10#90,0,10,100))",
    ),
    (
      "justify_content_row_space_between__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;jc=sb#0,0,100,100(dir=r;pos=r;w=10#90,0,10,100)(dir=r;pos=r;w=10#45,0,10,100)(dir=r;pos=r;w=10#0,0,10,100))",
    ),
    (
      "justify_content_row_space_between__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;jc=sb#0,0,100,100(bs=c;pos=r;w=10#0,0,10,100)(bs=c;pos=r;w=10#45,0,10,100)(bs=c;pos=r;w=10#90,0,10,100))",
    ),
    (
      "justify_content_row_space_between__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;jc=sb#0,0,100,100(dir=r;bs=c;pos=r;w=10#90,0,10,100)(dir=r;bs=c;pos=r;w=10#45,0,10,100)(dir=r;bs=c;pos=r;w=10#0,0,10,100))",
    ),
    (
      "justify_content_row_space_evenly__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;jc=se#0,0,100,100(pos=r;h=10#25,0,0,10)(pos=r;h=10#50,0,0,10)(pos=r;h=10#75,0,0,10))",
    ),
    (
      "justify_content_row_space_evenly__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;jc=se#0,0,100,100(dir=r;pos=r;h=10#75,0,0,10)(dir=r;pos=r;h=10#50,0,0,10)(dir=r;pos=r;h=10#25,0,0,10))",
    ),
    (
      "justify_content_row_space_evenly__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;jc=se#0,0,100,100(bs=c;pos=r;h=10#25,0,0,10)(bs=c;pos=r;h=10#50,0,0,10)(bs=c;pos=r;h=10#75,0,0,10))",
    ),
    (
      "justify_content_row_space_evenly__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;jc=se#0,0,100,100(dir=r;bs=c;pos=r;h=10#75,0,0,10)(dir=r;bs=c;pos=r;h=10#50,0,0,10)(dir=r;bs=c;pos=r;h=10#25,0,0,10))",
    ),
    (
      "margin_and_flex_column__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;fd=c#0,0,100,100(pos=r;mt=10;mb=10;fg=1#0,10,100,80))",
    ),
    (
      "margin_and_flex_column__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;fd=c#0,0,100,100(dir=r;pos=r;mt=10;mb=10;fg=1#0,10,100,80))",
    ),
    (
      "margin_and_flex_column__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;fd=c#0,0,100,100(bs=c;pos=r;mt=10;mb=10;fg=1#0,10,100,80))",
    ),
    (
      "margin_and_flex_column__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;fd=c#0,0,100,100(dir=r;bs=c;pos=r;mt=10;mb=10;fg=1#0,10,100,80))",
    ),
    (
      "margin_and_flex_row__border_box_ltr", "1|M,M|(pos=a;w=100;h=100#0,0,100,100(pos=r;mr=10;ml=10;fg=1#10,0,80,100))",
    ),
    (
      "margin_and_flex_row__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=r;mr=10;ml=10;fg=1#10,0,80,100))",
    ),
    (
      "margin_and_flex_row__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=r;mr=10;ml=10;fg=1#10,0,80,100))",
    ),
    (
      "margin_and_flex_row__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=r;mr=10;ml=10;fg=1#10,0,80,100))",
    ),
    (
      "margin_and_stretch_column__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;fd=c#0,0,100,100(pos=r;mr=10;ml=10;fg=1#10,0,80,100))",
    ),
    (
      "margin_and_stretch_column__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;fd=c#0,0,100,100(dir=r;pos=r;mr=10;ml=10;fg=1#10,0,80,100))",
    ),
    (
      "margin_and_stretch_column__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;fd=c#0,0,100,100(bs=c;pos=r;mr=10;ml=10;fg=1#10,0,80,100))",
    ),
    (
      "margin_and_stretch_column__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;fd=c#0,0,100,100(dir=r;bs=c;pos=r;mr=10;ml=10;fg=1#10,0,80,100))",
    ),
    (
      "margin_and_stretch_row__border_box_ltr", "1|M,M|(pos=a;w=100;h=100#0,0,100,100(pos=r;mt=10;mb=10;fg=1#0,10,100,80))",
    ),
    (
      "margin_and_stretch_row__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=r;mt=10;mb=10;fg=1#0,10,100,80))",
    ),
    (
      "margin_and_stretch_row__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=r;mt=10;mb=10;fg=1#0,10,100,80))",
    ),
    (
      "margin_and_stretch_row__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=r;mt=10;mb=10;fg=1#0,10,100,80))",
    ),
    (
      "margin_auto_bottom__border_box_ltr", "1|M,M|(pos=a;w=200;h=200;ai=c#0,0,200,200(pos=r;w=50;h=50;mb=a#0,0,50,50)(pos=r;w=50;h=50#50,75,50,50))",
    ),
    (
      "margin_auto_bottom__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=200;ai=c#0,0,200,200(dir=r;pos=r;w=50;h=50;mb=a#150,0,50,50)(dir=r;pos=r;w=50;h=50#100,75,50,50))",
    ),
    (
      "margin_auto_bottom__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=200;ai=c#0,0,200,200(bs=c;pos=r;w=50;h=50;mb=a#0,0,50,50)(bs=c;pos=r;w=50;h=50#50,75,50,50))",
    ),
    (
      "margin_auto_bottom__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=200;ai=c#0,0,200,200(dir=r;bs=c;pos=r;w=50;h=50;mb=a#150,0,50,50)(dir=r;bs=c;pos=r;w=50;h=50#100,75,50,50))",
    ),
    (
      "margin_auto_bottom_and_top__border_box_ltr", "1|M,M|(pos=a;w=200;h=200;ai=c#0,0,200,200(pos=r;w=50;h=50;mt=a;mb=a#0,75,50,50)(pos=r;w=50;h=50#50,75,50,50))",
    ),
    (
      "margin_auto_bottom_and_top__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=200;ai=c#0,0,200,200(dir=r;pos=r;w=50;h=50;mt=a;mb=a#150,75,50,50)(dir=r;pos=r;w=50;h=50#100,75,50,50))",
    ),
    (
      "margin_auto_bottom_and_top__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=200;ai=c#0,0,200,200(bs=c;pos=r;w=50;h=50;mt=a;mb=a#0,75,50,50)(bs=c;pos=r;w=50;h=50#50,75,50,50))",
    ),
    (
      "margin_auto_bottom_and_top__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=200;ai=c#0,0,200,200(dir=r;bs=c;pos=r;w=50;h=50;mt=a;mb=a#150,75,50,50)(dir=r;bs=c;pos=r;w=50;h=50#100,75,50,50))",
    ),
  ])
}

///|
test "gentest/flex/part_9" {
  run_gentest_suite([
    (
      "margin_auto_bottom_and_top_justify_center__border_box_ltr", "1|M,M|(pos=a;w=200;h=200;jc=c#0,0,200,200(pos=r;w=50;h=50;mt=a;mb=a#50,75,50,50)(pos=r;w=50;h=50#100,0,50,50))",
    ),
    (
      "margin_auto_bottom_and_top_justify_center__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=200;jc=c#0,0,200,200(dir=r;pos=r;w=50;h=50;mt=a;mb=a#100,75,50,50)(dir=r;pos=r;w=50;h=50#50,0,50,50))",
    ),
    (
      "margin_auto_bottom_and_top_justify_center__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=200;jc=c#0,0,200,200(bs=c;pos=r;w=50;h=50;mt=a;mb=a#50,75,50,50)(bs=c;pos=r;w=50;h=50#100,0,50,50))",
    ),
    (
      "margin_auto_bottom_and_top_justify_center__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=200;jc=c#0,0,200,200(dir=r;bs=c;pos=r;w=50;h=50;mt=a;mb=a#100,75,50,50)(dir=r;bs=c;pos=r;w=50;h=50#50,0,50,50))",
    ),
    (
      "margin_auto_left__border_box_ltr", "1|M,M|(pos=a;w=200;h=200;ai=c#0,0,200,200(pos=r;w=50;h=50;ml=a#100,75,50,50)(pos=r;w=50;h=50#150,75,50,50))",
    ),
    (
      "margin_auto_left__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=200;ai=c#0,0,200,200(dir=r;pos=r;w=50;h=50;ml=a#150,75,50,50)(dir=r;pos=r;w=50;h=50#0,75,50,50))",
    ),
    (
      "margin_auto_left__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=200;ai=c#0,0,200,200(bs=c;pos=r;w=50;h=50;ml=a#100,75,50,50)(bs=c;pos=r;w=50;h=50#150,75,50,50))",
    ),
    (
      "margin_auto_left__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=200;ai=c#0,0,200,200(dir=r;bs=c;pos=r;w=50;h=50;ml=a#150,75,50,50)(dir=r;bs=c;pos=r;w=50;h=50#0,75,50,50))",
    ),
    (
      "margin_auto_left_and_right__border_box_ltr", "1|M,M|(pos=a;w=200;h=200#0,0,200,200(pos=r;w=50;h=50;mr=a;ml=a#50,0,50,50)(pos=r;w=50;h=50#150,0,50,50))",
    ),
    (
      "margin_auto_left_and_right__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=200#0,0,200,200(dir=r;pos=r;w=50;h=50;mr=a;ml=a#100,0,50,50)(dir=r;pos=r;w=50;h=50#0,0,50,50))",
    ),
    (
      "margin_auto_left_and_right__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=200#0,0,200,200(bs=c;pos=r;w=50;h=50;mr=a;ml=a#50,0,50,50)(bs=c;pos=r;w=50;h=50#150,0,50,50))",
    ),
    (
      "margin_auto_left_and_right__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=200#0,0,200,200(dir=r;bs=c;pos=r;w=50;h=50;mr=a;ml=a#100,0,50,50)(dir=r;bs=c;pos=r;w=50;h=50#0,0,50,50))",
    ),
    (
      "margin_auto_left_and_right_column__border_box_ltr", "1|M,M|(pos=a;w=200;h=200;ai=c#0,0,200,200(pos=r;w=50;h=50;mr=a;ml=a#50,75,50,50)(pos=r;w=50;h=50#150,75,50,50))",
    ),
    (
      "margin_auto_left_and_right_column__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=200;ai=c#0,0,200,200(dir=r;pos=r;w=50;h=50;mr=a;ml=a#100,75,50,50)(dir=r;pos=r;w=50;h=50#0,75,50,50))",
    ),
    (
      "margin_auto_left_and_right_column__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=200;ai=c#0,0,200,200(bs=c;pos=r;w=50;h=50;mr=a;ml=a#50,75,50,50)(bs=c;pos=r;w=50;h=50#150,75,50,50))",
    ),
    (
      "margin_auto_left_and_right_column__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=200;ai=c#0,0,200,200(dir=r;bs=c;pos=r;w=50;h=50;mr=a;ml=a#100,75,50,50)(dir=r;bs=c;pos=r;w=50;h=50#0,75,50,50))",
    ),
    (
      "margin_auto_left_and_right_column_and_center__border_box_ltr", "1|M,M|(pos=a;w=200;h=200;ai=c#0,0,200,200(pos=r;w=50;h=50;mr=a;ml=a#50,75,50,50)(pos=r;w=50;h=50#150,75,50,50))",
    ),
    (
      "margin_auto_left_and_right_column_and_center__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=200;ai=c#0,0,200,200(dir=r;pos=r;w=50;h=50;mr=a;ml=a#100,75,50,50)(dir=r;pos=r;w=50;h=50#0,75,50,50))",
    ),
    (
      "margin_auto_left_and_right_column_and_center__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=200;ai=c#0,0,200,200(bs=c;pos=r;w=50;h=50;mr=a;ml=a#50,75,50,50)(bs=c;pos=r;w=50;h=50#150,75,50,50))",
    ),
    (
      "margin_auto_left_and_right_column_and_center__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=200;ai=c#0,0,200,200(dir=r;bs=c;pos=r;w=50;h=50;mr=a;ml=a#100,75,50,50)(dir=r;bs=c;pos=r;w=50;h=50#0,75,50,50))",
    ),
    (
      "margin_auto_left_and_right_justify_center__border_box_ltr", "1|M,M|(pos=a;w=200;h=200;jc=c#0,0,200,200(pos=r;w=50;h=50;mr=a;ml=a#75,0,50,50))",
    ),
    (
      "margin_auto_left_and_right_justify_center__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=200;jc=c#0,0,200,200(dir=r;pos=r;w=50;h=50;mr=a;ml=a#75,0,50,50))",
    ),
    (
      "margin_auto_left_and_right_justify_center__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=200;jc=c#0,0,200,200(bs=c;pos=r;w=50;h=50;mr=a;ml=a#75,0,50,50))",
    ),
    (
      "margin_auto_left_and_right_justify_center__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=200;jc=c#0,0,200,200(dir=r;bs=c;pos=r;w=50;h=50;mr=a;ml=a#75,0,50,50))",
    ),
    (
      "margin_auto_left_and_right_stretch__border_box_ltr", "1|M,M|(pos=a;w=200;h=200;ai=st#0,0,200,200(pos=r;w=50;h=50;mr=a;ml=a#50,0,50,50)(pos=r;w=50;h=50#150,0,50,50))",
    ),
    (
      "margin_auto_left_and_right_stretch__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=200;ai=st#0,0,200,200(dir=r;pos=r;w=50;h=50;mr=a;ml=a#100,0,50,50)(dir=r;pos=r;w=50;h=50#0,0,50,50))",
    ),
    (
      "margin_auto_left_and_right_stretch__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=200;ai=st#0,0,200,200(bs=c;pos=r;w=50;h=50;mr=a;ml=a#50,0,50,50)(bs=c;pos=r;w=50;h=50#150,0,50,50))",
    ),
    (
      "margin_auto_left_and_right_stretch__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=200;ai=st#0,0,200,200(dir=r;bs=c;pos=r;w=50;h=50;mr=a;ml=a#100,0,50,50)(dir=r;bs=c;pos=r;w=50;h=50#0,0,50,50))",
    ),
    (
      "margin_auto_left_child_bigger_than_parent__border_box_ltr", "1|M,M|(pos=a;w=52;h=52;jc=c#0,0,52,52(pos=r;w=72;h=72;ml=a#0,0,52,72))",
    ),
    (
      "margin_auto_left_child_bigger_than_parent__border_box_rtl", "1|M,M|(dir=r;pos=a;w=52;h=52;jc=c#0,0,52,52(dir=r;pos=r;w=72;h=72;ml=a#0,0,52,72))",
    ),
    (
      "margin_auto_left_child_bigger_than_parent__content_box_ltr", "1|M,M|(bs=c;pos=a;w=52;h=52;jc=c#0,0,52,52(bs=c;pos=r;w=72;h=72;ml=a#0,0,52,72))",
    ),
    (
      "margin_auto_left_child_bigger_than_parent__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=52;h=52;jc=c#0,0,52,52(dir=r;bs=c;pos=r;w=72;h=72;ml=a#0,0,52,72))",
    ),
    (
      "margin_auto_left_fix_right_child_bigger_than_parent__border_box_ltr", "1|M,M|(pos=a;w=52;h=52;jc=c#0,0,52,52(pos=r;w=72;h=72;mr=10;ml=a#0,0,42,72))",
    ),
    (
      "margin_auto_left_fix_right_child_bigger_than_parent__border_box_rtl", "1|M,M|(dir=r;pos=a;w=52;h=52;jc=c#0,0,52,52(dir=r;pos=r;w=72;h=72;mr=10;ml=a#0,0,42,72))",
    ),
    (
      "margin_auto_left_fix_right_child_bigger_than_parent__content_box_ltr", "1|M,M|(bs=c;pos=a;w=52;h=52;jc=c#0,0,52,52(bs=c;pos=r;w=72;h=72;mr=10;ml=a#0,0,42,72))",
    ),
    (
      "margin_auto_left_fix_right_child_bigger_than_parent__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=52;h=52;jc=c#0,0,52,52(dir=r;bs=c;pos=r;w=72;h=72;mr=10;ml=a#0,0,42,72))",
    ),
    (
      "margin_auto_left_justify_flex_end__border_box_ltr", "1|M,M|(pos=a;w=200;h=200;jc=fe#0,0,200,200(pos=r;w=50;h=50;ml=a#150,0,50,50))",
    ),
    (
      "margin_auto_left_justify_flex_end__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=200;jc=fe#0,0,200,200(dir=r;pos=r;w=50;h=50;ml=a#150,0,50,50))",
    ),
    (
      "margin_auto_left_justify_flex_end__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=200;jc=fe#0,0,200,200(bs=c;pos=r;w=50;h=50;ml=a#150,0,50,50))",
    ),
    (
      "margin_auto_left_justify_flex_end__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=200;jc=fe#0,0,200,200(dir=r;bs=c;pos=r;w=50;h=50;ml=a#150,0,50,50))",
    ),
    (
      "margin_auto_left_right_child_bigger_than_parent__border_box_ltr", "1|M,M|(pos=a;w=52;h=52;jc=c#0,0,52,52(pos=r;w=72;h=72;mr=a;ml=a#0,0,52,72))",
    ),
    (
      "margin_auto_left_right_child_bigger_than_parent__border_box_rtl", "1|M,M|(dir=r;pos=a;w=52;h=52;jc=c#0,0,52,52(dir=r;pos=r;w=72;h=72;mr=a;ml=a#0,0,52,72))",
    ),
    (
      "margin_auto_left_right_child_bigger_than_parent__content_box_ltr", "1|M,M|(bs=c;pos=a;w=52;h=52;jc=c#0,0,52,52(bs=c;pos=r;w=72;h=72;mr=a;ml=a#0,0,52,72))",
    ),
    (
      "margin_auto_left_right_child_bigger_than_parent__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=52;h=52;jc=c#0,0,52,52(dir=r;bs=c;pos=r;w=72;h=72;mr=a;ml=a#0,0,52,72))",
    ),
    (
      "margin_auto_left_stretching_child__border_box_ltr", "1|M,M|(pos=a;w=200;h=200;ai=c#0,0,200,200(pos=r;fb=0%;ml=a;fg=1#0,100,150,0)(pos=r;w=50;h=50#150,75,50,50))",
    ),
    (
      "margin_auto_left_stretching_child__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=200;ai=c#0,0,200,200(dir=r;pos=r;fb=0%;ml=a;fg=1#50,100,150,0)(dir=r;pos=r;w=50;h=50#0,75,50,50))",
    ),
    (
      "margin_auto_left_stretching_child__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=200;ai=c#0,0,200,200(bs=c;pos=r;fb=0%;ml=a;fg=1#0,100,150,0)(bs=c;pos=r;w=50;h=50#150,75,50,50))",
    ),
    (
      "margin_auto_left_stretching_child__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=200;ai=c#0,0,200,200(dir=r;bs=c;pos=r;fb=0%;ml=a;fg=1#50,100,150,0)(dir=r;bs=c;pos=r;w=50;h=50#0,75,50,50))",
    ),
    (
      "margin_auto_multiple_children_column__border_box_ltr", "1|M,M|(pos=a;w=200;h=200;ai=c;fd=c#0,0,200,200(pos=r;w=50;h=50;mt=a#75,25,50,50)(pos=r;w=50;h=50;mt=a#75,100,50,50)(pos=r;w=50;h=50#75,150,50,50))",
    ),
    (
      "margin_auto_multiple_children_column__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=200;ai=c;fd=c#0,0,200,200(dir=r;pos=r;w=50;h=50;mt=a#75,25,50,50)(dir=r;pos=r;w=50;h=50;mt=a#75,100,50,50)(dir=r;pos=r;w=50;h=50#75,150,50,50))",
    ),
    (
      "margin_auto_multiple_children_column__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=200;ai=c;fd=c#0,0,200,200(bs=c;pos=r;w=50;h=50;mt=a#75,25,50,50)(bs=c;pos=r;w=50;h=50;mt=a#75,100,50,50)(bs=c;pos=r;w=50;h=50#75,150,50,50))",
    ),
    (
      "margin_auto_multiple_children_column__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=200;ai=c;fd=c#0,0,200,200(dir=r;bs=c;pos=r;w=50;h=50;mt=a#75,25,50,50)(dir=r;bs=c;pos=r;w=50;h=50;mt=a#75,100,50,50)(dir=r;bs=c;pos=r;w=50;h=50#75,150,50,50))",
    ),
    (
      "margin_auto_multiple_children_row__border_box_ltr", "1|M,M|(pos=a;w=200;h=200;ai=c#0,0,200,200(pos=r;w=50;h=50;mr=a#0,75,50,50)(pos=r;w=50;h=50;mr=a#75,75,50,50)(pos=r;w=50;h=50#150,75,50,50))",
    ),
    (
      "margin_auto_multiple_children_row__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=200;ai=c#0,0,200,200(dir=r;pos=r;w=50;h=50;mr=a#125,75,50,50)(dir=r;pos=r;w=50;h=50;mr=a#50,75,50,50)(dir=r;pos=r;w=50;h=50#0,75,50,50))",
    ),
    (
      "margin_auto_multiple_children_row__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=200;ai=c#0,0,200,200(bs=c;pos=r;w=50;h=50;mr=a#0,75,50,50)(bs=c;pos=r;w=50;h=50;mr=a#75,75,50,50)(bs=c;pos=r;w=50;h=50#150,75,50,50))",
    ),
    (
      "margin_auto_multiple_children_row__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=200;ai=c#0,0,200,200(dir=r;bs=c;pos=r;w=50;h=50;mr=a#125,75,50,50)(dir=r;bs=c;pos=r;w=50;h=50;mr=a#50,75,50,50)(dir=r;bs=c;pos=r;w=50;h=50#0,75,50,50))",
    ),
    (
      "margin_auto_multiple_children_row_justify_center__border_box_ltr", "1|M,M|(pos=a;w=200;h=200;jc=c#0,0,200,200(pos=r;w=50;h=50;mr=a#0,0,50,50)(pos=r;w=50;h=50#150,0,50,50))",
    ),
    (
      "margin_auto_multiple_children_row_justify_center__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=200;jc=c#0,0,200,200(dir=r;pos=r;w=50;h=50;mr=a#50,0,50,50)(dir=r;pos=r;w=50;h=50#0,0,50,50))",
    ),
    (
      "margin_auto_multiple_children_row_justify_center__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=200;jc=c#0,0,200,200(bs=c;pos=r;w=50;h=50;mr=a#0,0,50,50)(bs=c;pos=r;w=50;h=50#150,0,50,50))",
    ),
    (
      "margin_auto_multiple_children_row_justify_center__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=200;jc=c#0,0,200,200(dir=r;bs=c;pos=r;w=50;h=50;mr=a#50,0,50,50)(dir=r;bs=c;pos=r;w=50;h=50#0,0,50,50))",
    ),
    (
      "margin_auto_right__border_box_ltr", "1|M,M|(pos=a;w=200;h=200;ai=c#0,0,200,200(pos=r;w=50;h=50;mr=a#0,75,50,50)(pos=r;w=50;h=50#150,75,50,50))",
    ),
    (
      "margin_auto_right__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=200;ai=c#0,0,200,200(dir=r;pos=r;w=50;h=50;mr=a#50,75,50,50)(dir=r;pos=r;w=50;h=50#0,75,50,50))",
    ),
    (
      "margin_auto_right__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=200;ai=c#0,0,200,200(bs=c;pos=r;w=50;h=50;mr=a#0,75,50,50)(bs=c;pos=r;w=50;h=50#150,75,50,50))",
    ),
    (
      "margin_auto_right__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=200;ai=c#0,0,200,200(dir=r;bs=c;pos=r;w=50;h=50;mr=a#50,75,50,50)(dir=r;bs=c;pos=r;w=50;h=50#0,75,50,50))",
    ),
    (
      "margin_auto_right_justify_center__border_box_ltr", "1|M,M|(pos=a;w=200;h=200;jc=c#0,0,200,200(pos=r;w=50;h=50;mr=a#0,0,50,50))",
    ),
    (
      "margin_auto_right_justify_center__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=200;jc=c#0,0,200,200(dir=r;pos=r;w=50;h=50;mr=a#0,0,50,50))",
    ),
    (
      "margin_auto_right_justify_center__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=200;jc=c#0,0,200,200(bs=c;pos=r;w=50;h=50;mr=a#0,0,50,50))",
    ),
    (
      "margin_auto_right_justify_center__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=200;jc=c#0,0,200,200(dir=r;bs=c;pos=r;w=50;h=50;mr=a#0,0,50,50))",
    ),
    (
      "margin_auto_top__border_box_ltr", "1|M,M|(pos=a;w=200;h=200;ai=c#0,0,200,200(pos=r;w=50;h=50;mt=a#0,150,50,50)(pos=r;w=50;h=50#50,75,50,50))",
    ),
    (
      "margin_auto_top__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=200;ai=c#0,0,200,200(dir=r;pos=r;w=50;h=50;mt=a#150,150,50,50)(dir=r;pos=r;w=50;h=50#100,75,50,50))",
    ),
    (
      "margin_auto_top__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=200;ai=c#0,0,200,200(bs=c;pos=r;w=50;h=50;mt=a#0,150,50,50)(bs=c;pos=r;w=50;h=50#50,75,50,50))",
    ),
    (
      "margin_auto_top__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=200;ai=c#0,0,200,200(dir=r;bs=c;pos=r;w=50;h=50;mt=a#150,150,50,50)(dir=r;bs=c;pos=r;w=50;h=50#100,75,50,50))",
    ),
    (
      "margin_auto_top_and_bottom_justify_center_column__border_box_ltr", "1|M,M|(pos=a;w=200;h=200;jc=c;fd=c#0,0,200,200(pos=r;w=50;h=50;mt=a;mb=a#0,75,50,50))",
    ),
    (
      "margin_auto_top_and_bottom_justify_center_column__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=200;jc=c;fd=c#0,0,200,200(dir=r;pos=r;w=50;h=50;mt=a;mb=a#150,75,50,50))",
    ),
    (
      "margin_auto_top_and_bottom_justify_center_column__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=200;jc=c;fd=c#0,0,200,200(bs=c;pos=r;w=50;h=50;mt=a;mb=a#0,75,50,50))",
    ),
    (
      "margin_auto_top_and_bottom_justify_center_column__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=200;jc=c;fd=c#0,0,200,200(dir=r;bs=c;pos=r;w=50;h=50;mt=a;mb=a#150,75,50,50))",
    ),
    (
      "margin_auto_top_and_bottom_stretch__border_box_ltr", "1|M,M|(pos=a;w=200;h=200;ai=st;fd=c#0,0,200,200(pos=r;w=50;h=50;mt=a;mb=a#0,50,50,50)(pos=r;w=50;h=50#0,150,50,50))",
    ),
    (
      "margin_auto_top_and_bottom_stretch__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=200;ai=st;fd=c#0,0,200,200(dir=r;pos=r;w=50;h=50;mt=a;mb=a#150,50,50,50)(dir=r;pos=r;w=50;h=50#150,150,50,50))",
    ),
    (
      "margin_auto_top_and_bottom_stretch__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=200;ai=st;fd=c#0,0,200,200(bs=c;pos=r;w=50;h=50;mt=a;mb=a#0,50,50,50)(bs=c;pos=r;w=50;h=50#0,150,50,50))",
    ),
    (
      "margin_auto_top_and_bottom_stretch__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=200;ai=st;fd=c#0,0,200,200(dir=r;bs=c;pos=r;w=50;h=50;mt=a;mb=a#150,50,50,50)(dir=r;bs=c;pos=r;w=50;h=50#150,150,50,50))",
    ),
    (
      "margin_auto_top_stretching_child__border_box_ltr", "1|M,M|(pos=a;w=200;h=200;ai=c#0,0,200,200(pos=r;fb=0%;mt=a;fg=1#0,200,150,0)(pos=r;w=50;h=50#150,75,50,50))",
    ),
    (
      "margin_auto_top_stretching_child__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=200;ai=c#0,0,200,200(dir=r;pos=r;fb=0%;mt=a;fg=1#50,200,150,0)(dir=r;pos=r;w=50;h=50#0,75,50,50))",
    ),
    (
      "margin_auto_top_stretching_child__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=200;ai=c#0,0,200,200(bs=c;pos=r;fb=0%;mt=a;fg=1#0,200,150,0)(bs=c;pos=r;w=50;h=50#150,75,50,50))",
    ),
    (
      "margin_auto_top_stretching_child__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=200;ai=c#0,0,200,200(dir=r;bs=c;pos=r;fb=0%;mt=a;fg=1#50,200,150,0)(dir=r;bs=c;pos=r;w=50;h=50#0,75,50,50))",
    ),
    (
      "margin_bottom__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;jc=fe;fd=c#0,0,100,100(pos=r;h=10;mb=10#0,80,100,10))",
    ),
    (
      "margin_bottom__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;jc=fe;fd=c#0,0,100,100(dir=r;pos=r;h=10;mb=10#0,80,100,10))",
    ),
    (
      "margin_bottom__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;jc=fe;fd=c#0,0,100,100(bs=c;pos=r;h=10;mb=10#0,80,100,10))",
    ),
    (
      "margin_bottom__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;jc=fe;fd=c#0,0,100,100(dir=r;bs=c;pos=r;h=10;mb=10#0,80,100,10))",
    ),
    (
      "margin_fix_left_auto_right_child_bigger_than_parent__border_box_ltr", "1|M,M|(pos=a;w=52;h=52;jc=c#0,0,52,52(pos=r;w=72;h=72;mr=a;ml=10#10,0,42,72))",
    ),
    (
      "margin_fix_left_auto_right_child_bigger_than_parent__border_box_rtl", "1|M,M|(dir=r;pos=a;w=52;h=52;jc=c#0,0,52,52(dir=r;pos=r;w=72;h=72;mr=a;ml=10#10,0,42,72))",
    ),
    (
      "margin_fix_left_auto_right_child_bigger_than_parent__content_box_ltr", "1|M,M|(bs=c;pos=a;w=52;h=52;jc=c#0,0,52,52(bs=c;pos=r;w=72;h=72;mr=a;ml=10#10,0,42,72))",
    ),
    (
      "margin_fix_left_auto_right_child_bigger_than_parent__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=52;h=52;jc=c#0,0,52,52(dir=r;bs=c;pos=r;w=72;h=72;mr=a;ml=10#10,0,42,72))",
    ),
    (
      "margin_left__border_box_ltr", "1|M,M|(pos=a;w=100;h=100#0,0,100,100(pos=r;w=10;ml=10#10,0,10,100))",
    ),
    (
      "margin_left__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=r;w=10;ml=10#90,0,10,100))",
    ),
    (
      "margin_left__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=r;w=10;ml=10#10,0,10,100))",
    ),
    (
      "margin_left__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=r;w=10;ml=10#90,0,10,100))",
    ),
    (
      "margin_right__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;jc=fe#0,0,100,100(pos=r;w=10;mr=10#80,0,10,100))",
    ),
    (
      "margin_right__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;jc=fe#0,0,100,100(dir=r;pos=r;w=10;mr=10#0,0,10,100))",
    ),
    (
      "margin_right__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;jc=fe#0,0,100,100(bs=c;pos=r;w=10;mr=10#80,0,10,100))",
    ),
    (
      "margin_right__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;jc=fe#0,0,100,100(dir=r;bs=c;pos=r;w=10;mr=10#0,0,10,100))",
    ),
    (
      "margin_should_not_be_part_of_max_height__border_box_ltr", "1|M,M|(pos=a;w=250;h=250#0,0,250,250(pos=r;w=100;h=100;xh=100;mt=20#0,20,100,100))",
    ),
    (
      "margin_should_not_be_part_of_max_height__border_box_rtl", "1|M,M|(dir=r;pos=a;w=250;h=250#0,0,250,250(dir=r;pos=r;w=100;h=100;xh=100;mt=20#150,20,100,100))",
    ),
    (
      "margin_should_not_be_part_of_max_height__content_box_ltr", "1|M,M|(bs=c;pos=a;w=250;h=250#0,0,250,250(bs=c;pos=r;w=100;h=100;xh=100;mt=20#0,20,100,100))",
    ),
    (
      "margin_should_not_be_part_of_max_height__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=250;h=250#0,0,250,250(dir=r;bs=c;pos=r;w=100;h=100;xh=100;mt=20#150,20,100,100))",
    ),
    (
      "margin_should_not_be_part_of_max_width__border_box_ltr", "1|M,M|(pos=a;w=250;h=250#0,0,250,250(pos=r;w=100;h=100;xw=100;ml=20#20,0,100,100))",
    ),
    (
      "margin_should_not_be_part_of_max_width__border_box_rtl", "1|M,M|(dir=r;pos=a;w=250;h=250#0,0,250,250(dir=r;pos=r;w=100;h=100;xw=100;ml=20#150,0,100,100))",
    ),
    (
      "margin_should_not_be_part_of_max_width__content_box_ltr", "1|M,M|(bs=c;pos=a;w=250;h=250#0,0,250,250(bs=c;pos=r;w=100;h=100;xw=100;ml=20#20,0,100,100))",
    ),
    (
      "margin_should_not_be_part_of_max_width__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=250;h=250#0,0,250,250(dir=r;bs=c;pos=r;w=100;h=100;xw=100;ml=20#150,0,100,100))",
    ),
    (
      "margin_top__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;fd=c#0,0,100,100(pos=r;h=10;mt=10#0,10,100,10))",
    ),
    (
      "margin_top__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;fd=c#0,0,100,100(dir=r;pos=r;h=10;mt=10#0,10,100,10))",
    ),
    (
      "margin_top__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;fd=c#0,0,100,100(bs=c;pos=r;h=10;mt=10#0,10,100,10))",
    ),
    (
      "margin_top__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;fd=c#0,0,100,100(dir=r;bs=c;pos=r;h=10;mt=10#0,10,100,10))",
    ),
    (
      "margin_with_sibling_column__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;fd=c#0,0,100,100(pos=r;mb=10;fg=1#0,0,100,45)(pos=r;fg=1#0,55,100,45))",
    ),
    (
      "margin_with_sibling_column__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;fd=c#0,0,100,100(dir=r;pos=r;mb=10;fg=1#0,0,100,45)(dir=r;pos=r;fg=1#0,55,100,45))",
    ),
    (
      "margin_with_sibling_column__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;fd=c#0,0,100,100(bs=c;pos=r;mb=10;fg=1#0,0,100,45)(bs=c;pos=r;fg=1#0,55,100,45))",
    ),
    (
      "margin_with_sibling_column__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;fd=c#0,0,100,100(dir=r;bs=c;pos=r;mb=10;fg=1#0,0,100,45)(dir=r;bs=c;pos=r;fg=1#0,55,100,45))",
    ),
    (
      "margin_with_sibling_row__border_box_ltr", "1|M,M|(pos=a;w=100;h=100#0,0,100,100(pos=r;mr=10;fg=1#0,0,45,100)(pos=r;fg=1#55,0,45,100))",
    ),
    (
      "margin_with_sibling_row__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=r;mr=10;fg=1#45,0,45,100)(dir=r;pos=r;fg=1#0,0,45,100))",
    ),
    (
      "margin_with_sibling_row__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=r;mr=10;fg=1#0,0,45,100)(bs=c;pos=r;fg=1#55,0,45,100))",
    ),
    (
      "margin_with_sibling_row__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=r;mr=10;fg=1#45,0,45,100)(dir=r;bs=c;pos=r;fg=1#0,0,45,100))",
    ),
    (
      "max_height__border_box_ltr", "1|M,M|(pos=a;w=100;h=100#0,0,100,100(pos=r;w=10;xh=50#0,0,10,50))",
    ),
    (
      "max_height__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=r;w=10;xh=50#90,0,10,50))",
    ),
    (
      "max_height__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=r;w=10;xh=50#0,0,10,50))",
    ),
    (
      "max_height__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=r;w=10;xh=50#90,0,10,50))",
    ),
    (
      "max_height_overrides_height__border_box_ltr", "1|M,M|(pos=a#0,0,0,100(pos=r;h=200;xh=100#0,0,0,100))",
    ),
    (
      "max_height_overrides_height__border_box_rtl", "1|M,M|(dir=r;pos=a#0,0,0,100(dir=r;pos=r;h=200;xh=100#0,0,0,100))",
    ),
    (
      "max_height_overrides_height__content_box_ltr", "1|M,M|(bs=c;pos=a#0,0,0,100(bs=c;pos=r;h=200;xh=100#0,0,0,100))",
    ),
    (
      "max_height_overrides_height__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a#0,0,0,100(dir=r;bs=c;pos=r;h=200;xh=100#0,0,0,100))",
    ),
    (
      "max_height_overrides_height_on_root__border_box_ltr", "1|M,M|(pos=a;h=200;xh=100#0,0,0,100)",
    ),
    (
      "max_height_overrides_height_on_root__border_box_rtl", "1|M,M|(dir=r;pos=a;h=200;xh=100#0,0,0,100)",
    ),
    (
      "max_height_overrides_height_on_root__content_box_ltr", "1|M,M|(bs=c;pos=a;h=200;xh=100#0,0,0,100)",
    ),
    (
      "max_height_overrides_height_on_root__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;h=200;xh=100#0,0,0,100)",
    ),
    (
      "max_width__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;fd=c#0,0,100,100(pos=r;h=10;xw=50#0,0,50,10))",
    ),
    (
      "max_width__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;fd=c#0,0,100,100(dir=r;pos=r;h=10;xw=50#50,0,50,10))",
    ),
    (
      "max_width__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;fd=c#0,0,100,100(bs=c;pos=r;h=10;xw=50#0,0,50,10))",
    ),
    (
      "max_width__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;fd=c#0,0,100,100(dir=r;bs=c;pos=r;h=10;xw=50#50,0,50,10))",
    ),
    (
      "max_width_overrides_width__border_box_ltr", "1|M,M|(pos=a#0,0,100,0(pos=r;w=200;xw=100#0,0,100,0))",
    ),
    (
      "max_width_overrides_width__border_box_rtl", "1|M,M|(dir=r;pos=a#0,0,100,0(dir=r;pos=r;w=200;xw=100#0,0,100,0))",
    ),
    (
      "max_width_overrides_width__content_box_ltr", "1|M,M|(bs=c;pos=a#0,0,100,0(bs=c;pos=r;w=200;xw=100#0,0,100,0))",
    ),
    (
      "max_width_overrides_width__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a#0,0,100,0(dir=r;bs=c;pos=r;w=200;xw=100#0,0,100,0))",
    ),
    (
      "max_width_overrides_width_on_root__border_box_ltr", "1|M,M|(pos=a;w=200;xw=100#0,0,100,0)",
    ),
    (
      "max_width_overrides_width_on_root__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;xw=100#0,0,100,0)",
    ),
    (
      "max_width_overrides_width_on_root__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;xw=100#0,0,100,0)",
    ),
    (
      "max_width_overrides_width_on_root__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;xw=100#0,0,100,0)",
    ),
    (
      "measure_child__border_box_ltr", "1|M,M|(pos=a#0,0,60,10(pos=r;tx=6#0,0,60,10))",
    ),
    (
      "measure_child__border_box_rtl", "1|M,M|(dir=r;pos=a#0,0,60,10(dir=r;pos=r;tx=6#0,0,60,10))",
    ),
    (
      "measure_child__content_box_ltr", "1|M,M|(bs=c;pos=a#0,0,60,10(bs=c;pos=r;tx=6#0,0,60,10))",
    ),
    (
      "measure_child__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a#0,0,60,10(dir=r;bs=c;pos=r;tx=6#0,0,60,10))",
    ),
    (
      "measure_child_absolute__border_box_ltr", "1|M,M|(pos=a;w=100;h=100#0,0,100,100(pos=a;tx=6#0,0,60,10))",
    ),
    (
      "measure_child_absolute__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=a;tx=6#40,0,60,10))",
    ),
    (
      "measure_child_absolute__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=a;tx=6#0,0,60,10))",
    ),
    (
      "measure_child_absolute__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=a;tx=6#40,0,60,10))",
    ),
    (
      "measure_child_constraint__border_box_ltr", "1|M,M|(pos=a;w=50#0,0,50,100(pos=r;tx=10.10.10.10.10.10.10.10.10.10#0,0,100,100))",
    ),
    (
      "measure_child_constraint__border_box_rtl", "1|M,M|(dir=r;pos=a;w=50#0,0,50,100(dir=r;pos=r;tx=10.10.10.10.10.10.10.10.10.10#-50,0,100,100))",
    ),
    (
      "measure_child_constraint__content_box_ltr", "1|M,M|(bs=c;pos=a;w=50#0,0,50,100(bs=c;pos=r;tx=10.10.10.10.10.10.10.10.10.10#0,0,100,100))",
    ),
    (
      "measure_child_constraint__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=50#0,0,50,100(dir=r;bs=c;pos=r;tx=10.10.10.10.10.10.10.10.10.10#-50,0,100,100))",
    ),
    (
      "measure_child_constraint_padding_parent__border_box_ltr", "1|M,M|(pos=a;w=50;pt=10;pr=10;pb=10;pl=10#0,0,50,120(pos=r;tx=10.10.10.10.10.10.10.10.10.10#10,10,100,100))",
    ),
    (
      "measure_child_constraint_padding_parent__border_box_rtl", "1|M,M|(dir=r;pos=a;w=50;pt=10;pr=10;pb=10;pl=10#0,0,50,120(dir=r;pos=r;tx=10.10.10.10.10.10.10.10.10.10#-60,10,100,100))",
    ),
    (
      "measure_child_constraint_padding_parent__content_box_ltr", "1|M,M|(bs=c;pos=a;w=50;pt=10;pr=10;pb=10;pl=10#0,0,70,120(bs=c;pos=r;tx=10.10.10.10.10.10.10.10.10.10#10,10,100,100))",
    ),
    (
      "measure_child_constraint_padding_parent__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=50;pt=10;pr=10;pb=10;pl=10#0,0,70,120(dir=r;bs=c;pos=r;tx=10.10.10.10.10.10.10.10.10.10#-40,10,100,100))",
    ),
    (
      "measure_child_with_flex_grow__border_box_ltr", "1|M,M|(pos=a;w=100#0,0,100,50(pos=r;w=50;h=50#0,0,50,50)(pos=r;tx=1.1.1.1.1#50,0,50,50))",
    ),
    (
      "measure_child_with_flex_grow__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100#0,0,100,50(dir=r;pos=r;w=50;h=50#50,0,50,50)(dir=r;pos=r;tx=1.1.1.1.1#0,0,50,50))",
    ),
    (
      "measure_child_with_flex_grow__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100#0,0,100,50(bs=c;pos=r;w=50;h=50#0,0,50,50)(bs=c;pos=r;tx=1.1.1.1.1#50,0,50,50))",
    ),
    (
      "measure_child_with_flex_grow__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100#0,0,100,50(dir=r;bs=c;pos=r;w=50;h=50#50,0,50,50)(dir=r;bs=c;pos=r;tx=1.1.1.1.1#0,0,50,50))",
    ),
    (
      "measure_child_with_flex_shrink__border_box_ltr", "1|M,M|(pos=a;w=100#0,0,100,50(pos=r;w=50;h=50#0,0,0,50)(pos=r;tx=10.10.10.10.10#0,0,100,50))",
    ),
    (
      "measure_child_with_flex_shrink__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100#0,0,100,50(dir=r;pos=r;w=50;h=50#100,0,0,50)(dir=r;pos=r;tx=10.10.10.10.10#0,0,100,50))",
    ),
    (
      "measure_child_with_flex_shrink__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100#0,0,100,50(bs=c;pos=r;w=50;h=50#0,0,0,50)(bs=c;pos=r;tx=10.10.10.10.10#0,0,100,50))",
    ),
    (
      "measure_child_with_flex_shrink__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100#0,0,100,50(dir=r;bs=c;pos=r;w=50;h=50#100,0,0,50)(dir=r;bs=c;pos=r;tx=10.10.10.10.10#0,0,100,50))",
    ),
    (
      "measure_child_with_flex_shrink_hidden__border_box_ltr", "1|M,M|(pos=a;w=100#0,0,100,50(pos=r;w=50;h=50#0,0,9,50)(ox=h;oy=h;sb=15;pos=r;tx=10.10.10.10.10#9,0,91,50,9,0))",
    ),
    (
      "measure_child_with_flex_shrink_hidden__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100#0,0,100,50(dir=r;pos=r;w=50;h=50#91,0,9,50)(dir=r;ox=h;oy=h;sb=15;pos=r;tx=10.10.10.10.10#0,0,91,50,9,0))",
    ),
    (
      "measure_child_with_flex_shrink_hidden__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100#0,0,100,50(bs=c;pos=r;w=50;h=50#0,0,9,50)(bs=c;ox=h;oy=h;sb=15;pos=r;tx=10.10.10.10.10#9,0,91,50,9,0))",
    ),
    (
      "measure_child_with_flex_shrink_hidden__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100#0,0,100,50(dir=r;bs=c;pos=r;w=50;h=50#91,0,9,50)(dir=r;bs=c;ox=h;oy=h;sb=15;pos=r;tx=10.10.10.10.10#0,0,91,50,9,0))",
    ),
    (
      "measure_child_with_min_size_greater_than_available_space__border_box_ltr",
      "1|M,M|(pos=a;w=100;fd=c#0,0,100,10(pos=r;mw=200;tx=8.8#0,0,200,10))",
    ),
    (
      "measure_child_with_min_size_greater_than_available_space__border_box_rtl",
      "1|M,M|(dir=r;pos=a;w=100;fd=c#0,0,100,10(dir=r;pos=r;mw=200;tx=8.8#-100,0,200,10))",
    ),
    (
      "measure_child_with_min_size_greater_than_available_space__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=100;fd=c#0,0,100,10(bs=c;pos=r;mw=200;tx=8.8#0,0,200,10))",
    ),
    (
      "measure_child_with_min_size_greater_than_available_space__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=100;fd=c#0,0,100,10(dir=r;bs=c;pos=r;mw=200;tx=8.8#-100,0,200,10))",
    ),
    (
      "measure_flex_basis_overrides_measure__border_box_ltr", "1|M,M|(pos=a;w=50;h=50#0,0,50,50(pos=r;tx=1#0,0,10,50))",
    ),
    (
      "measure_flex_basis_overrides_measure__border_box_rtl", "1|M,M|(dir=r;pos=a;w=50;h=50#0,0,50,50(dir=r;pos=r;tx=1#40,0,10,50))",
    ),
    (
      "measure_flex_basis_overrides_measure__content_box_ltr", "1|M,M|(bs=c;pos=a;w=50;h=50#0,0,50,50(bs=c;pos=r;tx=1#0,0,10,50))",
    ),
    (
      "measure_flex_basis_overrides_measure__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=50;h=50#0,0,50,50(dir=r;bs=c;pos=r;tx=1#40,0,10,50))",
    ),
    (
      "measure_height_overrides_measure__border_box_ltr", "1|M,M|(pos=a#0,0,10,5(pos=r;h=5;tx=1#0,0,10,5))",
    ),
    (
      "measure_height_overrides_measure__border_box_rtl", "1|M,M|(dir=r;pos=a#0,0,10,5(dir=r;pos=r;h=5;tx=1#0,0,10,5))",
    ),
    (
      "measure_height_overrides_measure__content_box_ltr", "1|M,M|(bs=c;pos=a#0,0,10,5(bs=c;pos=r;h=5;tx=1#0,0,10,5))",
    ),
    (
      "measure_height_overrides_measure__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a#0,0,10,5(dir=r;bs=c;pos=r;h=5;tx=1#0,0,10,5))",
    ),
    (
      "measure_remeasure_child_after_growing__border_box_ltr", "1|M,M|(pos=a;w=100;ai=s#0,0,100,50(pos=r;w=50;h=50#0,0,50,50)(pos=r;tx=2#50,0,20,10))",
    ),
    (
      "measure_remeasure_child_after_growing__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;ai=s#0,0,100,50(dir=r;pos=r;w=50;h=50#50,0,50,50)(dir=r;pos=r;tx=2#30,0,20,10))",
    ),
    (
      "measure_remeasure_child_after_growing__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;ai=s#0,0,100,50(bs=c;pos=r;w=50;h=50#0,0,50,50)(bs=c;pos=r;tx=2#50,0,20,10))",
    ),
    (
      "measure_remeasure_child_after_growing__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;ai=s#0,0,100,50(dir=r;bs=c;pos=r;w=50;h=50#50,0,50,50)(dir=r;bs=c;pos=r;tx=2#30,0,20,10))",
    ),
    (
      "measure_remeasure_child_after_shrinking__border_box_ltr", "1|M,M|(pos=a;w=100;ai=s#0,0,100,50(pos=r;w=50;h=50;fs=0#0,0,50,50)(pos=r;tx=2#50,0,20,10))",
    ),
    (
      "measure_remeasure_child_after_shrinking__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;ai=s#0,0,100,50(dir=r;pos=r;w=50;h=50;fs=0#50,0,50,50)(dir=r;pos=r;tx=2#30,0,20,10))",
    ),
    (
      "measure_remeasure_child_after_shrinking__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;ai=s#0,0,100,50(bs=c;pos=r;w=50;h=50;fs=0#0,0,50,50)(bs=c;pos=r;tx=2#50,0,20,10))",
    ),
    (
      "measure_remeasure_child_after_shrinking__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;ai=s#0,0,100,50(dir=r;bs=c;pos=r;w=50;h=50;fs=0#50,0,50,50)(dir=r;bs=c;pos=r;tx=2#30,0,20,10))",
    ),
    (
      "measure_remeasure_child_after_stretching__border_box_ltr", "1|M,M|(pos=a;w=100;h=100#0,0,100,100(pos=r;tx=2#0,0,20,100))",
    ),
    (
      "measure_remeasure_child_after_stretching__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=r;tx=2#80,0,20,100))",
    ),
    (
      "measure_remeasure_child_after_stretching__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=r;tx=2#0,0,20,100))",
    ),
    (
      "measure_remeasure_child_after_stretching__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=r;tx=2#80,0,20,100))",
    ),
    ("measure_root__border_box_ltr", "1|M,M|(pos=a;tx=6#0,0,60,10)"),
    ("measure_root__border_box_rtl", "1|M,M|(dir=r;pos=a;tx=6#0,0,60,10)"),
    ("measure_root__content_box_ltr", "1|M,M|(bs=c;pos=a;tx=6#0,0,60,10)"),
    ("measure_root__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;tx=6#0,0,60,10)"),
    (
      "measure_stretch_overrides_measure__border_box_ltr", "1|M,M|(pos=a;w=20;h=10#0,0,20,10(pos=r;fb=5;fg=1#0,0,10,10)(pos=r;fb=5;fg=1;tx=1#10,0,10,10))",
    ),
    (
      "measure_stretch_overrides_measure__border_box_rtl", "1|M,M|(dir=r;pos=a;w=20;h=10#0,0,20,10(dir=r;pos=r;fb=5;fg=1#10,0,10,10)(dir=r;pos=r;fb=5;fg=1;tx=1#0,0,10,10))",
    ),
    (
      "measure_stretch_overrides_measure__content_box_ltr", "1|M,M|(bs=c;pos=a;w=20;h=10#0,0,20,10(bs=c;pos=r;fb=5;fg=1#0,0,10,10)(bs=c;pos=r;fb=5;fg=1;tx=1#10,0,10,10))",
    ),
    (
      "measure_stretch_overrides_measure__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=20;h=10#0,0,20,10(dir=r;bs=c;pos=r;fb=5;fg=1#10,0,10,10)(dir=r;bs=c;pos=r;fb=5;fg=1;tx=1#0,0,10,10))",
    ),
    (
      "measure_width_overrides_measure__border_box_ltr", "1|M,M|(pos=a#0,0,50,10(pos=r;w=50;tx=10#0,0,50,10))",
    ),
    (
      "measure_width_overrides_measure__border_box_rtl", "1|M,M|(dir=r;pos=a#0,0,50,10(dir=r;pos=r;w=50;tx=10#0,0,50,10))",
    ),
    (
      "measure_width_overrides_measure__content_box_ltr", "1|M,M|(bs=c;pos=a#0,0,50,10(bs=c;pos=r;w=50;tx=10#0,0,50,10))",
    ),
    (
      "measure_width_overrides_measure__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a#0,0,50,10(dir=r;bs=c;pos=r;w=50;tx=10#0,0,50,10))",
    ),
    (
      "min_height__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;fd=c#0,0,100,100(pos=r;mh=60;fg=1#0,0,100,60)(pos=r;fg=1#0,60,100,40))",
    ),
    (
      "min_height__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;fd=c#0,0,100,100(dir=r;pos=r;mh=60;fg=1#0,0,100,60)(dir=r;pos=r;fg=1#0,60,100,40))",
    ),
    (
      "min_height__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;fd=c#0,0,100,100(bs=c;pos=r;mh=60;fg=1#0,0,100,60)(bs=c;pos=r;fg=1#0,60,100,40))",
    ),
    (
      "min_height__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;fd=c#0,0,100,100(dir=r;bs=c;pos=r;mh=60;fg=1#0,0,100,60)(dir=r;bs=c;pos=r;fg=1#0,60,100,40))",
    ),
    (
      "min_height_larger_than_height__border_box_ltr", "1|M,M|(pos=a;w=100;h=100#0,0,100,100(pos=r;h=25;mh=50#0,0,0,50))",
    ),
    (
      "min_height_larger_than_height__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=r;h=25;mh=50#100,0,0,50))",
    ),
    (
      "min_height_larger_than_height__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=r;h=25;mh=50#0,0,0,50))",
    ),
    (
      "min_height_larger_than_height__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=r;h=25;mh=50#100,0,0,50))",
    ),
    (
      "min_height_overrides_height__border_box_ltr", "1|M,M|(pos=a#0,0,0,100(pos=r;h=50;mh=100#0,0,0,100))",
    ),
    (
      "min_height_overrides_height__border_box_rtl", "1|M,M|(dir=r;pos=a#0,0,0,100(dir=r;pos=r;h=50;mh=100#0,0,0,100))",
    ),
    (
      "min_height_overrides_height__content_box_ltr", "1|M,M|(bs=c;pos=a#0,0,0,100(bs=c;pos=r;h=50;mh=100#0,0,0,100))",
    ),
    (
      "min_height_overrides_height__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a#0,0,0,100(dir=r;bs=c;pos=r;h=50;mh=100#0,0,0,100))",
    ),
    (
      "min_height_overrides_height_on_root__border_box_ltr", "1|M,M|(pos=a;h=50;mh=100#0,0,0,100)",
    ),
    (
      "min_height_overrides_height_on_root__border_box_rtl", "1|M,M|(dir=r;pos=a;h=50;mh=100#0,0,0,100)",
    ),
    (
      "min_height_overrides_height_on_root__content_box_ltr", "1|M,M|(bs=c;pos=a;h=50;mh=100#0,0,0,100)",
    ),
    (
      "min_height_overrides_height_on_root__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;h=50;mh=100#0,0,0,100)",
    ),
    (
      "min_height_overrides_max_height__border_box_ltr", "1|M,M|(pos=a#0,0,0,100(pos=r;mh=100;xh=50#0,0,0,100))",
    ),
    (
      "min_height_overrides_max_height__border_box_rtl", "1|M,M|(dir=r;pos=a#0,0,0,100(dir=r;pos=r;mh=100;xh=50#0,0,0,100))",
    ),
    (
      "min_height_overrides_max_height__content_box_ltr", "1|M,M|(bs=c;pos=a#0,0,0,100(bs=c;pos=r;mh=100;xh=50#0,0,0,100))",
    ),
    (
      "min_height_overrides_max_height__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a#0,0,0,100(dir=r;bs=c;pos=r;mh=100;xh=50#0,0,0,100))",
    ),
    (
      "min_height_with_nested_fixed_height__border_box_ltr", "1|M,M|(pos=a;w=320;mh=44;pr=16;pl=16#0,0,320,57(pos=r;mh=28;mt=8;mb=9;as=fs;fd=c;fs=0#16,8,40,40(pos=r;w=40;h=40#0,0,40,40)))",
    ),
    (
      "min_height_with_nested_fixed_height__border_box_rtl", "1|M,M|(dir=r;pos=a;w=320;mh=44;pr=16;pl=16#0,0,320,57(dir=r;pos=r;mh=28;mt=8;mb=9;as=fs;fd=c;fs=0#264,8,40,40(dir=r;pos=r;w=40;h=40#0,0,40,40)))",
    ),
    (
      "min_height_with_nested_fixed_height__content_box_ltr", "1|M,M|(bs=c;pos=a;w=320;mh=44;pr=16;pl=16#0,0,352,57(bs=c;pos=r;mh=28;mt=8;mb=9;as=fs;fd=c;fs=0#16,8,40,40(bs=c;pos=r;w=40;h=40#0,0,40,40)))",
    ),
    (
      "min_height_with_nested_fixed_height__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=320;mh=44;pr=16;pl=16#0,0,352,57(dir=r;bs=c;pos=r;mh=28;mt=8;mb=9;as=fs;fd=c;fs=0#296,8,40,40(dir=r;bs=c;pos=r;w=40;h=40#0,0,40,40)))",
    ),
    (
      "min_max_percent_different_width_height__border_box_ltr", "1|M,M|(pos=a;w=100;h=200;ai=fs;fd=c#0,0,100,200(pos=r;mw=10%;mh=10%;xw=10%;xh=10%#0,0,10,20))",
    ),
    (
      "min_max_percent_different_width_height__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=200;ai=fs;fd=c#0,0,100,200(dir=r;pos=r;mw=10%;mh=10%;xw=10%;xh=10%#90,0,10,20))",
    ),
    (
      "min_max_percent_different_width_height__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=200;ai=fs;fd=c#0,0,100,200(bs=c;pos=r;mw=10%;mh=10%;xw=10%;xh=10%#0,0,10,20))",
    ),
    (
      "min_max_percent_different_width_height__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=200;ai=fs;fd=c#0,0,100,200(dir=r;bs=c;pos=r;mw=10%;mh=10%;xw=10%;xh=10%#90,0,10,20))",
    ),
    (
      "min_max_percent_no_width_height__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;ai=fs;fd=c#0,0,100,100(pos=r;mw=10%;mh=10%;xw=10%;xh=10%#0,0,10,10))",
    ),
    (
      "min_max_percent_no_width_height__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;ai=fs;fd=c#0,0,100,100(dir=r;pos=r;mw=10%;mh=10%;xw=10%;xh=10%#90,0,10,10))",
    ),
    (
      "min_max_percent_no_width_height__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;ai=fs;fd=c#0,0,100,100(bs=c;pos=r;mw=10%;mh=10%;xw=10%;xh=10%#0,0,10,10))",
    ),
    (
      "min_max_percent_no_width_height__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;ai=fs;fd=c#0,0,100,100(dir=r;bs=c;pos=r;mw=10%;mh=10%;xw=10%;xh=10%#90,0,10,10))",
    ),
    (
      "min_width__border_box_ltr", "1|M,M|(pos=a;w=100;h=100#0,0,100,100(pos=r;mw=60;fg=1#0,0,60,100)(pos=r;fg=1#60,0,40,100))",
    ),
    (
      "min_width__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=r;mw=60;fg=1#40,0,60,100)(dir=r;pos=r;fg=1#0,0,40,100))",
    ),
    (
      "min_width__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=r;mw=60;fg=1#0,0,60,100)(bs=c;pos=r;fg=1#60,0,40,100))",
    ),
    (
      "min_width__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=r;mw=60;fg=1#40,0,60,100)(dir=r;bs=c;pos=r;fg=1#0,0,40,100))",
    ),
    (
      "min_width_larger_than_width__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;fd=c#0,0,100,100(pos=r;w=25;mw=50#0,0,50,0))",
    ),
    (
      "min_width_larger_than_width__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;fd=c#0,0,100,100(dir=r;pos=r;w=25;mw=50#50,0,50,0))",
    ),
    (
      "min_width_larger_than_width__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;fd=c#0,0,100,100(bs=c;pos=r;w=25;mw=50#0,0,50,0))",
    ),
    (
      "min_width_larger_than_width__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;fd=c#0,0,100,100(dir=r;bs=c;pos=r;w=25;mw=50#50,0,50,0))",
    ),
    (
      "min_width_overrides_max_width__border_box_ltr", "1|M,M|(pos=a#0,0,100,0(pos=r;mw=100;xw=50#0,0,100,0))",
    ),
    (
      "min_width_overrides_max_width__border_box_rtl", "1|M,M|(dir=r;pos=a#0,0,100,0(dir=r;pos=r;mw=100;xw=50#0,0,100,0))",
    ),
  ])
}

///|
test "gentest/flex/part_10" {
  run_gentest_suite([
    (
      "min_width_overrides_max_width__content_box_ltr", "1|M,M|(bs=c;pos=a#0,0,100,0(bs=c;pos=r;mw=100;xw=50#0,0,100,0))",
    ),
    (
      "min_width_overrides_max_width__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a#0,0,100,0(dir=r;bs=c;pos=r;mw=100;xw=50#0,0,100,0))",
    ),
    (
      "min_width_overrides_width__border_box_ltr", "1|M,M|(pos=a#0,0,100,0(pos=r;w=50;mw=100#0,0,100,0))",
    ),
    (
      "min_width_overrides_width__border_box_rtl", "1|M,M|(dir=r;pos=a#0,0,100,0(dir=r;pos=r;w=50;mw=100#0,0,100,0))",
    ),
    (
      "min_width_overrides_width__content_box_ltr", "1|M,M|(bs=c;pos=a#0,0,100,0(bs=c;pos=r;w=50;mw=100#0,0,100,0))",
    ),
    (
      "min_width_overrides_width__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a#0,0,100,0(dir=r;bs=c;pos=r;w=50;mw=100#0,0,100,0))",
    ),
    (
      "min_width_overrides_width_on_root__border_box_ltr", "1|M,M|(pos=a;w=50;mw=100#0,0,100,0)",
    ),
    (
      "min_width_overrides_width_on_root__border_box_rtl", "1|M,M|(dir=r;pos=a;w=50;mw=100#0,0,100,0)",
    ),
    (
      "min_width_overrides_width_on_root__content_box_ltr", "1|M,M|(bs=c;pos=a;w=50;mw=100#0,0,100,0)",
    ),
    (
      "min_width_overrides_width_on_root__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=50;mw=100#0,0,100,0)",
    ),
    (
      "multiline_column_max_height__border_box_ltr", "1|M,M|(pos=a;xh=200;fd=c;fw=w#0,0,80,200(pos=r;w=40;h=20;fs=0#0,0,40,20)(pos=r;w=40;h=20;fs=0#0,20,40,20)(pos=r;w=40;h=20;fs=0#0,40,40,20)(pos=r;w=40;h=20;fs=0#0,60,40,20)(pos=r;w=40;h=20;fs=0#0,80,40,20)(pos=r;w=40;h=20;fs=0#0,100,40,20)(pos=r;w=40;h=20;fs=0#0,120,40,20)(pos=r;w=40;h=20;fs=0#0,140,40,20)(pos=r;w=40;h=20;fs=0#0,160,40,20)(pos=r;w=40;h=20;fs=0#0,180,40,20)(pos=r;w=40;h=20;fs=0#40,0,40,20)(pos=r;w=40;h=20;fs=0#40,20,40,20)(pos=r;w=40;h=20;fs=0#40,40,40,20)(pos=r;w=40;h=20;fs=0#40,60,40,20)(pos=r;w=40;h=20;fs=0#40,80,40,20)(pos=r;w=40;h=20;fs=0#40,100,40,20)(pos=r;w=40;h=20;fs=0#40,120,40,20)(pos=r;w=40;h=20;fs=0#40,140,40,20)(pos=r;w=40;h=20;fs=0#40,160,40,20)(pos=r;w=40;h=20;fs=0#40,180,40,20))",
    ),
    (
      "multiline_column_max_height__border_box_rtl", "1|M,M|(dir=r;pos=a;xh=200;fd=c;fw=w#0,0,80,200(dir=r;pos=r;w=40;h=20;fs=0#40,0,40,20)(dir=r;pos=r;w=40;h=20;fs=0#40,20,40,20)(dir=r;pos=r;w=40;h=20;fs=0#40,40,40,20)(dir=r;pos=r;w=40;h=20;fs=0#40,60,40,20)(dir=r;pos=r;w=40;h=20;fs=0#40,80,40,20)(dir=r;pos=r;w=40;h=20;fs=0#40,100,40,20)(dir=r;pos=r;w=40;h=20;fs=0#40,120,40,20)(dir=r;pos=r;w=40;h=20;fs=0#40,140,40,20)(dir=r;pos=r;w=40;h=20;fs=0#40,160,40,20)(dir=r;pos=r;w=40;h=20;fs=0#40,180,40,20)(dir=r;pos=r;w=40;h=20;fs=0#0,0,40,20)(dir=r;pos=r;w=40;h=20;fs=0#0,20,40,20)(dir=r;pos=r;w=40;h=20;fs=0#0,40,40,20)(dir=r;pos=r;w=40;h=20;fs=0#0,60,40,20)(dir=r;pos=r;w=40;h=20;fs=0#0,80,40,20)(dir=r;pos=r;w=40;h=20;fs=0#0,100,40,20)(dir=r;pos=r;w=40;h=20;fs=0#0,120,40,20)(dir=r;pos=r;w=40;h=20;fs=0#0,140,40,20)(dir=r;pos=r;w=40;h=20;fs=0#0,160,40,20)(dir=r;pos=r;w=40;h=20;fs=0#0,180,40,20))",
    ),
    (
      "multiline_column_max_height__content_box_ltr", "1|M,M|(bs=c;pos=a;xh=200;fd=c;fw=w#0,0,80,200(bs=c;pos=r;w=40;h=20;fs=0#0,0,40,20)(bs=c;pos=r;w=40;h=20;fs=0#0,20,40,20)(bs=c;pos=r;w=40;h=20;fs=0#0,40,40,20)(bs=c;pos=r;w=40;h=20;fs=0#0,60,40,20)(bs=c;pos=r;w=40;h=20;fs=0#0,80,40,20)(bs=c;pos=r;w=40;h=20;fs=0#0,100,40,20)(bs=c;pos=r;w=40;h=20;fs=0#0,120,40,20)(bs=c;pos=r;w=40;h=20;fs=0#0,140,40,20)(bs=c;pos=r;w=40;h=20;fs=0#0,160,40,20)(bs=c;pos=r;w=40;h=20;fs=0#0,180,40,20)(bs=c;pos=r;w=40;h=20;fs=0#40,0,40,20)(bs=c;pos=r;w=40;h=20;fs=0#40,20,40,20)(bs=c;pos=r;w=40;h=20;fs=0#40,40,40,20)(bs=c;pos=r;w=40;h=20;fs=0#40,60,40,20)(bs=c;pos=r;w=40;h=20;fs=0#40,80,40,20)(bs=c;pos=r;w=40;h=20;fs=0#40,100,40,20)(bs=c;pos=r;w=40;h=20;fs=0#40,120,40,20)(bs=c;pos=r;w=40;h=20;fs=0#40,140,40,20)(bs=c;pos=r;w=40;h=20;fs=0#40,160,40,20)(bs=c;pos=r;w=40;h=20;fs=0#40,180,40,20))",
    ),
    (
      "multiline_column_max_height__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;xh=200;fd=c;fw=w#0,0,80,200(dir=r;bs=c;pos=r;w=40;h=20;fs=0#40,0,40,20)(dir=r;bs=c;pos=r;w=40;h=20;fs=0#40,20,40,20)(dir=r;bs=c;pos=r;w=40;h=20;fs=0#40,40,40,20)(dir=r;bs=c;pos=r;w=40;h=20;fs=0#40,60,40,20)(dir=r;bs=c;pos=r;w=40;h=20;fs=0#40,80,40,20)(dir=r;bs=c;pos=r;w=40;h=20;fs=0#40,100,40,20)(dir=r;bs=c;pos=r;w=40;h=20;fs=0#40,120,40,20)(dir=r;bs=c;pos=r;w=40;h=20;fs=0#40,140,40,20)(dir=r;bs=c;pos=r;w=40;h=20;fs=0#40,160,40,20)(dir=r;bs=c;pos=r;w=40;h=20;fs=0#40,180,40,20)(dir=r;bs=c;pos=r;w=40;h=20;fs=0#0,0,40,20)(dir=r;bs=c;pos=r;w=40;h=20;fs=0#0,20,40,20)(dir=r;bs=c;pos=r;w=40;h=20;fs=0#0,40,40,20)(dir=r;bs=c;pos=r;w=40;h=20;fs=0#0,60,40,20)(dir=r;bs=c;pos=r;w=40;h=20;fs=0#0,80,40,20)(dir=r;bs=c;pos=r;w=40;h=20;fs=0#0,100,40,20)(dir=r;bs=c;pos=r;w=40;h=20;fs=0#0,120,40,20)(dir=r;bs=c;pos=r;w=40;h=20;fs=0#0,140,40,20)(dir=r;bs=c;pos=r;w=40;h=20;fs=0#0,160,40,20)(dir=r;bs=c;pos=r;w=40;h=20;fs=0#0,180,40,20))",
    ),
    (
      "multiline_min_max_12__border_box_ltr", "1|M,M|(bs=c;pos=r;w=600;h=20;bt=5;br=5;bb=5;bl=5;fw=w#0,0,610,30(pos=r;h=10;fb=600;xw=300;pl=10;fg=1#5,5,300,10)(pos=r;w=100;h=10;fg=1#305,5,100,10)(pos=r;w=100;h=10;fg=1#405,5,100,10)(pos=r;w=100;h=10;fg=1#505,5,100,10))",
    ),
    (
      "multiline_min_max_12__border_box_rtl", "1|M,M|(dir=r;bs=c;pos=r;w=600;h=20;bt=5;br=5;bb=5;bl=5;fw=w#0,0,610,30(dir=r;pos=r;h=10;fb=600;xw=300;pl=10;fg=1#305,5,300,10)(dir=r;pos=r;w=100;h=10;fg=1#205,5,100,10)(dir=r;pos=r;w=100;h=10;fg=1#105,5,100,10)(dir=r;pos=r;w=100;h=10;fg=1#5,5,100,10))",
    ),
    (
      "multiline_min_max_12__content_box_ltr", "1|M,M|(bs=c;pos=r;w=600;h=20;bt=5;br=5;bb=5;bl=5;fw=w#0,0,610,30(pos=r;h=10;fb=600;xw=300;pl=10;fg=1#5,5,300,10)(pos=r;w=100;h=10;fg=1#305,5,100,10)(pos=r;w=100;h=10;fg=1#405,5,100,10)(pos=r;w=100;h=10;fg=1#505,5,100,10))",
    ),
    (
      "multiline_min_max_12__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=r;w=600;h=20;bt=5;br=5;bb=5;bl=5;fw=w#0,0,610,30(dir=r;pos=r;h=10;fb=600;xw=300;pl=10;fg=1#305,5,300,10)(dir=r;pos=r;w=100;h=10;fg=1#205,5,100,10)(dir=r;pos=r;w=100;h=10;fg=1#105,5,100,10)(dir=r;pos=r;w=100;h=10;fg=1#5,5,100,10))",
    ),
    (
      "multiline_min_max_13__border_box_ltr", "1|M,M|(bs=c;pos=r;w=600;h=20;bt=5;br=5;bb=5;bl=5;fw=w#0,0,610,30(pos=r;h=10;fb=600;xw=300;bl=10;fg=1#5,5,300,10)(pos=r;w=100;h=10;fg=1#305,5,100,10)(pos=r;w=100;h=10;fg=1#405,5,100,10)(pos=r;w=100;h=10;fg=1#505,5,100,10))",
    ),
    (
      "multiline_min_max_13__border_box_rtl", "1|M,M|(dir=r;bs=c;pos=r;w=600;h=20;bt=5;br=5;bb=5;bl=5;fw=w#0,0,610,30(dir=r;pos=r;h=10;fb=600;xw=300;bl=10;fg=1#305,5,300,10)(dir=r;pos=r;w=100;h=10;fg=1#205,5,100,10)(dir=r;pos=r;w=100;h=10;fg=1#105,5,100,10)(dir=r;pos=r;w=100;h=10;fg=1#5,5,100,10))",
    ),
    (
      "multiline_min_max_13__content_box_ltr", "1|M,M|(bs=c;pos=r;w=600;h=20;bt=5;br=5;bb=5;bl=5;fw=w#0,0,610,30(pos=r;h=10;fb=600;xw=300;bl=10;fg=1#5,5,300,10)(pos=r;w=100;h=10;fg=1#305,5,100,10)(pos=r;w=100;h=10;fg=1#405,5,100,10)(pos=r;w=100;h=10;fg=1#505,5,100,10))",
    ),
    (
      "multiline_min_max_13__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=r;w=600;h=20;bt=5;br=5;bb=5;bl=5;fw=w#0,0,610,30(dir=r;pos=r;h=10;fb=600;xw=300;bl=10;fg=1#305,5,300,10)(dir=r;pos=r;w=100;h=10;fg=1#205,5,100,10)(dir=r;pos=r;w=100;h=10;fg=1#105,5,100,10)(dir=r;pos=r;w=100;h=10;fg=1#5,5,100,10))",
    ),
    (
      "multiline_min_max_14__border_box_ltr", "1|M,M|(bs=c;pos=r;w=600;h=20;bt=5;br=5;bb=5;bl=5;fw=w#0,0,610,30(pos=r;h=10;fb=600;xw=300;ml=10;fg=1#15,5,300,10)(pos=r;w=100;h=10;fg=1#315,5,145,10)(pos=r;w=100;h=10;fg=1#460,5,145,10)(pos=r;w=100;h=10;fg=1#5,15,600,10))",
    ),
    (
      "multiline_min_max_14__border_box_rtl", "1|M,M|(dir=r;bs=c;pos=r;w=600;h=20;bt=5;br=5;bb=5;bl=5;fw=w#0,0,610,30(dir=r;pos=r;h=10;fb=600;xw=300;ml=10;fg=1#305,5,300,10)(dir=r;pos=r;w=100;h=10;fg=1#150,5,145,10)(dir=r;pos=r;w=100;h=10;fg=1#5,5,145,10)(dir=r;pos=r;w=100;h=10;fg=1#5,15,600,10))",
    ),
    (
      "multiline_min_max_14__content_box_ltr", "1|M,M|(bs=c;pos=r;w=600;h=20;bt=5;br=5;bb=5;bl=5;fw=w#0,0,610,30(pos=r;h=10;fb=600;xw=300;ml=10;fg=1#15,5,300,10)(pos=r;w=100;h=10;fg=1#315,5,145,10)(pos=r;w=100;h=10;fg=1#460,5,145,10)(pos=r;w=100;h=10;fg=1#5,15,600,10))",
    ),
    (
      "multiline_min_max_14__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=r;w=600;h=20;bt=5;br=5;bb=5;bl=5;fw=w#0,0,610,30(dir=r;pos=r;h=10;fb=600;xw=300;ml=10;fg=1#305,5,300,10)(dir=r;pos=r;w=100;h=10;fg=1#150,5,145,10)(dir=r;pos=r;w=100;h=10;fg=1#5,5,145,10)(dir=r;pos=r;w=100;h=10;fg=1#5,15,600,10))",
    ),
    (
      "multiline_min_max_5__border_box_ltr", "1|M,M|(bs=c;pos=r;w=600;h=20;bt=5;br=5;bb=5;bl=5;fw=w#0,0,610,30(bs=c;pos=r;h=10;fb=600;xw=300;fg=1#5,5,300,10)(bs=c;pos=r;w=100;h=10;fg=1#305,5,100,10)(bs=c;pos=r;w=100;h=10;fg=1#405,5,100,10)(bs=c;pos=r;w=100;h=10;fg=1#505,5,100,10))",
    ),
    (
      "multiline_min_max_5__border_box_rtl", "1|M,M|(dir=r;bs=c;pos=r;w=600;h=20;bt=5;br=5;bb=5;bl=5;fw=w#0,0,610,30(dir=r;bs=c;pos=r;h=10;fb=600;xw=300;fg=1#305,5,300,10)(dir=r;bs=c;pos=r;w=100;h=10;fg=1#205,5,100,10)(dir=r;bs=c;pos=r;w=100;h=10;fg=1#105,5,100,10)(dir=r;bs=c;pos=r;w=100;h=10;fg=1#5,5,100,10))",
    ),
    (
      "multiline_min_max_5__content_box_ltr", "1|M,M|(bs=c;pos=r;w=600;h=20;bt=5;br=5;bb=5;bl=5;fw=w#0,0,610,30(bs=c;pos=r;h=10;fb=600;xw=300;fg=1#5,5,300,10)(bs=c;pos=r;w=100;h=10;fg=1#305,5,100,10)(bs=c;pos=r;w=100;h=10;fg=1#405,5,100,10)(bs=c;pos=r;w=100;h=10;fg=1#505,5,100,10))",
    ),
    (
      "multiline_min_max_5__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=r;w=600;h=20;bt=5;br=5;bb=5;bl=5;fw=w#0,0,610,30(dir=r;bs=c;pos=r;h=10;fb=600;xw=300;fg=1#305,5,300,10)(dir=r;bs=c;pos=r;w=100;h=10;fg=1#205,5,100,10)(dir=r;bs=c;pos=r;w=100;h=10;fg=1#105,5,100,10)(dir=r;bs=c;pos=r;w=100;h=10;fg=1#5,5,100,10))",
    ),
    (
      "multiline_min_max_8__border_box_ltr", "1|M,M|(bs=c;pos=r;w=600;h=20;bt=5;br=5;bb=5;bl=5;fw=w#0,0,610,30(pos=r;h=10;fb=600;xw=300;ml=10;fg=1#15,5,300,10)(pos=r;w=100;h=10;fg=1#315,5,145,10)(pos=r;w=100;h=10;fg=1#460,5,145,10)(pos=r;w=100;h=10;fg=1#5,15,600,10))",
    ),
    (
      "multiline_min_max_8__border_box_rtl", "1|M,M|(dir=r;bs=c;pos=r;w=600;h=20;bt=5;br=5;bb=5;bl=5;fw=w#0,0,610,30(dir=r;pos=r;h=10;fb=600;xw=300;ml=10;fg=1#305,5,300,10)(dir=r;pos=r;w=100;h=10;fg=1#150,5,145,10)(dir=r;pos=r;w=100;h=10;fg=1#5,5,145,10)(dir=r;pos=r;w=100;h=10;fg=1#5,15,600,10))",
    ),
    (
      "multiline_min_max_8__content_box_ltr", "1|M,M|(bs=c;pos=r;w=600;h=20;bt=5;br=5;bb=5;bl=5;fw=w#0,0,610,30(bs=c;pos=r;h=10;fb=600;xw=300;ml=10;fg=1#15,5,300,10)(bs=c;pos=r;w=100;h=10;fg=1#315,5,145,10)(bs=c;pos=r;w=100;h=10;fg=1#460,5,145,10)(bs=c;pos=r;w=100;h=10;fg=1#5,15,600,10))",
    ),
    (
      "multiline_min_max_8__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=r;w=600;h=20;bt=5;br=5;bb=5;bl=5;fw=w#0,0,610,30(dir=r;bs=c;pos=r;h=10;fb=600;xw=300;ml=10;fg=1#305,5,300,10)(dir=r;bs=c;pos=r;w=100;h=10;fg=1#150,5,145,10)(dir=r;bs=c;pos=r;w=100;h=10;fg=1#5,5,145,10)(dir=r;bs=c;pos=r;w=100;h=10;fg=1#5,15,600,10))",
    ),
    (
      "nested_overflowing_child__border_box_ltr", "1|M,M|(pos=a;w=100;h=100#0,0,100,100(pos=r#0,0,200,100(pos=r;w=200;h=200#0,0,200,200)))",
    ),
    (
      "nested_overflowing_child__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=r#-100,0,200,100(dir=r;pos=r;w=200;h=200#0,0,200,200)))",
    ),
    (
      "nested_overflowing_child__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=r#0,0,200,100(bs=c;pos=r;w=200;h=200#0,0,200,200)))",
    ),
    (
      "nested_overflowing_child__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=r#-100,0,200,100(dir=r;bs=c;pos=r;w=200;h=200#0,0,200,200)))",
    ),
    (
      "nested_overflowing_child_in_constraint_parent__border_box_ltr", "1|M,M|(pos=a;w=100;h=100#0,0,100,100(pos=r;w=100;h=100#0,0,100,100(pos=r;w=200;h=200#0,0,100,200)))",
    ),
    (
      "nested_overflowing_child_in_constraint_parent__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=r;w=100;h=100#0,0,100,100(dir=r;pos=r;w=200;h=200#0,0,100,200)))",
    ),
    (
      "nested_overflowing_child_in_constraint_parent__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=r;w=100;h=100#0,0,100,100(bs=c;pos=r;w=200;h=200#0,0,100,200)))",
    ),
    (
      "nested_overflowing_child_in_constraint_parent__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=r;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=r;w=200;h=200#0,0,100,200)))",
    ),
    (
      "only_shrinkable_item_with_flex_basis_zero__border_box_ltr", "1|M,M|(pos=a;w=480;xh=764;fd=c#0,0,480,764(pos=r;fb=0#0,0,480,0)(pos=r;fb=93;mb=6;fs=0#0,0,480,93)(pos=r;fb=764;fs=0#0,99,480,764))",
    ),
    (
      "only_shrinkable_item_with_flex_basis_zero__border_box_rtl", "1|M,M|(dir=r;pos=a;w=480;xh=764;fd=c#0,0,480,764(dir=r;pos=r;fb=0#0,0,480,0)(dir=r;pos=r;fb=93;mb=6;fs=0#0,0,480,93)(dir=r;pos=r;fb=764;fs=0#0,99,480,764))",
    ),
    (
      "only_shrinkable_item_with_flex_basis_zero__content_box_ltr", "1|M,M|(bs=c;pos=a;w=480;xh=764;fd=c#0,0,480,764(bs=c;pos=r;fb=0#0,0,480,0)(bs=c;pos=r;fb=93;mb=6;fs=0#0,0,480,93)(bs=c;pos=r;fb=764;fs=0#0,99,480,764))",
    ),
    (
      "only_shrinkable_item_with_flex_basis_zero__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=480;xh=764;fd=c#0,0,480,764(dir=r;bs=c;pos=r;fb=0#0,0,480,0)(dir=r;bs=c;pos=r;fb=93;mb=6;fs=0#0,0,480,93)(dir=r;bs=c;pos=r;fb=764;fs=0#0,99,480,764))",
    ),
    (
      "overflow_cross_axis__border_box_ltr", "1|M,M|(pos=a;w=100;h=100#0,0,100,100(pos=r;w=100;h=200#0,0,100,200))",
    ),
    (
      "overflow_cross_axis__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=r;w=100;h=200#0,0,100,200))",
    ),
    (
      "overflow_cross_axis__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=r;w=100;h=200#0,0,100,200))",
    ),
    (
      "overflow_cross_axis__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=r;w=100;h=200#0,0,100,200))",
    ),
    (
      "overflow_main_axis__border_box_ltr", "1|M,M|(pos=a;w=100;h=100#0,0,100,100(pos=r;w=200;fs=0#0,0,200,100))",
    ),
    (
      "overflow_main_axis__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=r;w=200;fs=0#-100,0,200,100))",
    ),
    (
      "overflow_main_axis__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=r;w=200;fs=0#0,0,200,100))",
    ),
    (
      "overflow_main_axis__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=r;w=200;fs=0#-100,0,200,100))",
    ),
    (
      "overflow_main_axis_shrink_hidden__border_box_ltr", "1|M,M|(pos=a;w=50;h=50#0,0,50,50(ox=h;oy=h;sb=15;pos=r;tx=10#0,0,50,50,50,0))",
    ),
    (
      "overflow_main_axis_shrink_hidden__border_box_rtl", "1|M,M|(dir=r;pos=a;w=50;h=50#0,0,50,50(dir=r;ox=h;oy=h;sb=15;pos=r;tx=10#0,0,50,50,50,0))",
    ),
    (
      "overflow_main_axis_shrink_hidden__content_box_ltr", "1|M,M|(bs=c;pos=a;w=50;h=50#0,0,50,50(bs=c;ox=h;oy=h;sb=15;pos=r;tx=10#0,0,50,50,50,0))",
    ),
    (
      "overflow_main_axis_shrink_hidden__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=50;h=50#0,0,50,50(dir=r;bs=c;ox=h;oy=h;sb=15;pos=r;tx=10#0,0,50,50,50,0))",
    ),
    (
      "overflow_main_axis_shrink_scroll__border_box_ltr", "1|M,M|(pos=a;w=50;h=50#0,0,50,50(ox=s;oy=s;sb=15;pos=r;tx=10#0,0,50,50,65,0))",
    ),
    (
      "overflow_main_axis_shrink_scroll__border_box_rtl", "1|M,M|(dir=r;pos=a;w=50;h=50#0,0,50,50(dir=r;ox=s;oy=s;sb=15;pos=r;tx=10#0,0,50,50,65,0))",
    ),
    (
      "overflow_main_axis_shrink_scroll__content_box_ltr", "1|M,M|(bs=c;pos=a;w=50;h=50#0,0,50,50(bs=c;ox=s;oy=s;sb=15;pos=r;tx=10#0,0,50,50,65,0))",
    ),
    (
      "overflow_main_axis_shrink_scroll__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=50;h=50#0,0,50,50(dir=r;bs=c;ox=s;oy=s;sb=15;pos=r;tx=10#0,0,50,50,65,0))",
    ),
    (
      "overflow_main_axis_shrink_visible__border_box_ltr", "1|M,M|(pos=a;w=50;h=50#0,0,50,50(pos=r;tx=10#0,0,100,50))",
    ),
    (
      "overflow_main_axis_shrink_visible__border_box_rtl", "1|M,M|(dir=r;pos=a;w=50;h=50#0,0,50,50(dir=r;pos=r;tx=10#-50,0,100,50))",
    ),
    (
      "overflow_main_axis_shrink_visible__content_box_ltr", "1|M,M|(bs=c;pos=a;w=50;h=50#0,0,50,50(bs=c;pos=r;tx=10#0,0,100,50))",
    ),
    (
      "overflow_main_axis_shrink_visible__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=50;h=50#0,0,50,50(dir=r;bs=c;pos=r;tx=10#-50,0,100,50))",
    ),
    (
      "overflow_scroll_main_axis_justify_content_end__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;jc=e#0,0,100,100(pos=r;w=200;fs=0#-100,0,200,100))",
    ),
    (
      "overflow_scroll_main_axis_justify_content_end__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;jc=e#0,0,100,100(dir=r;pos=r;w=200;fs=0#0,0,200,100))",
    ),
    (
      "overflow_scroll_main_axis_justify_content_end__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;jc=e#0,0,100,100(bs=c;pos=r;w=200;fs=0#-100,0,200,100))",
    ),
    (
      "overflow_scroll_main_axis_justify_content_end__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;jc=e#0,0,100,100(dir=r;bs=c;pos=r;w=200;fs=0#0,0,200,100))",
    ),
    (
      "overflow_scrollbars_overridden_by_available_space__border_box_ltr", "1|M,M|(pos=a;w=2;h=4#0,0,2,4(ox=s;oy=s;sb=15;pos=r;fg=1#0,0,2,4,0,0(pos=r;fg=1#0,0,0,0)))",
    ),
    (
      "overflow_scrollbars_overridden_by_available_space__border_box_rtl", "1|M,M|(dir=r;pos=a;w=2;h=4#0,0,2,4(dir=r;ox=s;oy=s;sb=15;pos=r;fg=1#0,0,2,4,0,0(dir=r;pos=r;fg=1#2,0,0,0)))",
    ),
    (
      "overflow_scrollbars_overridden_by_available_space__content_box_ltr", "1|M,M|(bs=c;pos=a;w=2;h=4#0,0,2,4(bs=c;ox=s;oy=s;sb=15;pos=r;fg=1#0,0,2,4,0,0(bs=c;pos=r;fg=1#0,0,0,0)))",
    ),
    (
      "overflow_scrollbars_overridden_by_available_space__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=2;h=4#0,0,2,4(dir=r;bs=c;ox=s;oy=s;sb=15;pos=r;fg=1#0,0,2,4,0,0(dir=r;bs=c;pos=r;fg=1#2,0,0,0)))",
    ),
    (
      "overflow_scrollbars_overridden_by_max_size__border_box_ltr", "1|M,M|(ox=s;oy=s;sb=15;pos=a;xw=2;xh=4#0,0,2,4,0,0(pos=r;fg=1#0,0,0,0))",
    ),
    (
      "overflow_scrollbars_overridden_by_max_size__border_box_rtl", "1|M,M|(dir=r;ox=s;oy=s;sb=15;pos=a;xw=2;xh=4#0,0,2,4,0,0(dir=r;pos=r;fg=1#2,0,0,0))",
    ),
    (
      "overflow_scrollbars_overridden_by_max_size__content_box_ltr", "1|M,M|(bs=c;ox=s;oy=s;sb=15;pos=a;xw=2;xh=4#0,0,2,4,0,0(bs=c;pos=r;fg=1#0,0,0,0))",
    ),
    (
      "overflow_scrollbars_overridden_by_max_size__content_box_rtl", "1|M,M|(dir=r;bs=c;ox=s;oy=s;sb=15;pos=a;xw=2;xh=4#0,0,2,4,0,0(dir=r;bs=c;pos=r;fg=1#2,0,0,0))",
    ),
    (
      "overflow_scrollbars_overridden_by_size__border_box_ltr", "1|M,M|(ox=s;oy=s;sb=15;pos=a;w=2;h=4#0,0,2,4,0,0(pos=r;fg=1#0,0,0,0))",
    ),
    (
      "overflow_scrollbars_overridden_by_size__border_box_rtl", "1|M,M|(dir=r;ox=s;oy=s;sb=15;pos=a;w=2;h=4#0,0,2,4,0,0(dir=r;pos=r;fg=1#2,0,0,0))",
    ),
    (
      "overflow_scrollbars_overridden_by_size__content_box_ltr", "1|M,M|(bs=c;ox=s;oy=s;sb=15;pos=a;w=2;h=4#0,0,2,4,0,0(bs=c;pos=r;fg=1#0,0,0,0))",
    ),
    (
      "overflow_scrollbars_overridden_by_size__content_box_rtl", "1|M,M|(dir=r;bs=c;ox=s;oy=s;sb=15;pos=a;w=2;h=4#0,0,2,4,0,0(dir=r;bs=c;pos=r;fg=1#2,0,0,0))",
    ),
    (
      "overflow_scrollbars_take_up_space_both_axis__border_box_ltr", "1|M,M|(ox=s;oy=s;sb=15;pos=a;w=50;h=50#0,0,50,50,0,0(pos=r;fg=1#0,0,35,35))",
    ),
    (
      "overflow_scrollbars_take_up_space_both_axis__border_box_rtl", "1|M,M|(dir=r;ox=s;oy=s;sb=15;pos=a;w=50;h=50#0,0,50,50,0,0(dir=r;pos=r;fg=1#15,0,35,35))",
    ),
    (
      "overflow_scrollbars_take_up_space_both_axis__content_box_ltr", "1|M,M|(bs=c;ox=s;oy=s;sb=15;pos=a;w=50;h=50#0,0,50,50,0,0(bs=c;pos=r;fg=1#0,0,35,35))",
    ),
    (
      "overflow_scrollbars_take_up_space_both_axis__content_box_rtl", "1|M,M|(dir=r;bs=c;ox=s;oy=s;sb=15;pos=a;w=50;h=50#0,0,50,50,0,0(dir=r;bs=c;pos=r;fg=1#15,0,35,35))",
    ),
    (
      "overflow_scrollbars_take_up_space_cross_axis__border_box_ltr", "1|M,M|(oy=s;sb=15;pos=a;w=50;h=50#0,0,50,50,0,0(pos=r;fg=1#0,0,35,50))",
    ),
    (
      "overflow_scrollbars_take_up_space_cross_axis__border_box_rtl", "1|M,M|(dir=r;oy=s;sb=15;pos=a;w=50;h=50#0,0,50,50,0,0(dir=r;pos=r;fg=1#15,0,35,50))",
    ),
    (
      "overflow_scrollbars_take_up_space_cross_axis__content_box_ltr", "1|M,M|(bs=c;oy=s;sb=15;pos=a;w=50;h=50#0,0,50,50,0,0(bs=c;pos=r;fg=1#0,0,35,50))",
    ),
    (
      "overflow_scrollbars_take_up_space_cross_axis__content_box_rtl", "1|M,M|(dir=r;bs=c;oy=s;sb=15;pos=a;w=50;h=50#0,0,50,50,0,0(dir=r;bs=c;pos=r;fg=1#15,0,35,50))",
    ),
    (
      "overflow_scrollbars_take_up_space_main_axis__border_box_ltr", "1|M,M|(ox=s;sb=15;pos=a;w=50;h=50#0,0,50,50,0,0(pos=r;fg=1#0,0,50,35))",
    ),
    (
      "overflow_scrollbars_take_up_space_main_axis__border_box_rtl", "1|M,M|(dir=r;ox=s;sb=15;pos=a;w=50;h=50#0,0,50,50,0,0(dir=r;pos=r;fg=1#0,0,50,35))",
    ),
    (
      "overflow_scrollbars_take_up_space_main_axis__content_box_ltr", "1|M,M|(bs=c;ox=s;sb=15;pos=a;w=50;h=50#0,0,50,50,0,0(bs=c;pos=r;fg=1#0,0,50,35))",
    ),
    (
      "overflow_scrollbars_take_up_space_main_axis__content_box_rtl", "1|M,M|(dir=r;bs=c;ox=s;sb=15;pos=a;w=50;h=50#0,0,50,50,0,0(dir=r;bs=c;pos=r;fg=1#0,0,50,35))",
    ),
    (
      "overflow_start_edge_absolute_child__border_box_ltr", "1|M,M|(ox=h;oy=h;sb=15;pos=a;w=100;h=100#0,0,100,100,0,0(d=b;pos=r;w=40;h=20;ml=60#60,0,40,20(pos=a;w=80;h=40;it=0;ir=0#-40,0,80,40)))",
    ),
    (
      "overflow_start_edge_absolute_child__border_box_rtl", "1|M,M|(dir=r;ox=h;oy=h;sb=15;pos=a;w=100;h=100#0,0,100,100,0,0(d=b;dir=r;pos=r;w=40;h=20;ml=60#60,0,40,20(dir=r;pos=a;w=80;h=40;it=0;ir=0#-40,0,80,40)))",
    ),
    (
      "overflow_start_edge_absolute_child__content_box_ltr", "1|M,M|(bs=c;ox=h;oy=h;sb=15;pos=a;w=100;h=100#0,0,100,100,0,0(d=b;bs=c;pos=r;w=40;h=20;ml=60#60,0,40,20(bs=c;pos=a;w=80;h=40;it=0;ir=0#-40,0,80,40)))",
    ),
    (
      "overflow_start_edge_absolute_child__content_box_rtl", "1|M,M|(dir=r;bs=c;ox=h;oy=h;sb=15;pos=a;w=100;h=100#0,0,100,100,0,0(d=b;dir=r;bs=c;pos=r;w=40;h=20;ml=60#60,0,40,20(dir=r;bs=c;pos=a;w=80;h=40;it=0;ir=0#-40,0,80,40)))",
    ),
    (
      "padding_align_end_child__border_box_ltr", "1|M,M|(pos=a;w=200;h=200;ai=fe;jc=fe#0,0,200,200(pos=r;w=100;h=100;pt=20;pr=20;pb=20;pl=20#100,100,100,100))",
    ),
    (
      "padding_align_end_child__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=200;ai=fe;jc=fe#0,0,200,200(dir=r;pos=r;w=100;h=100;pt=20;pr=20;pb=20;pl=20#0,100,100,100))",
    ),
    (
      "padding_align_end_child__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=200;ai=fe;jc=fe#0,0,200,200(bs=c;pos=r;w=100;h=100;pt=20;pr=20;pb=20;pl=20#60,60,140,140))",
    ),
    (
      "padding_align_end_child__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=200;ai=fe;jc=fe#0,0,200,200(dir=r;bs=c;pos=r;w=100;h=100;pt=20;pr=20;pb=20;pl=20#0,60,140,140))",
    ),
    (
      "padding_border_overrides_max_size__border_box_ltr", "1|M,M|(pos=a#0,0,22,14(pos=r;xw=12;xh=12;pt=2;pr=4;pb=6;pl=8;bt=1;br=3;bb=5;bl=7#0,0,22,14))",
    ),
    (
      "padding_border_overrides_max_size__border_box_rtl", "1|M,M|(dir=r;pos=a#0,0,22,14(dir=r;pos=r;xw=12;xh=12;pt=2;pr=4;pb=6;pl=8;bt=1;br=3;bb=5;bl=7#0,0,22,14))",
    ),
    (
      "padding_border_overrides_max_size__content_box_ltr", "1|M,M|(bs=c;pos=a#0,0,22,14(bs=c;pos=r;xw=12;xh=12;pt=2;pr=4;pb=6;pl=8;bt=1;br=3;bb=5;bl=7#0,0,22,14))",
    ),
    (
      "padding_border_overrides_max_size__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a#0,0,22,14(dir=r;bs=c;pos=r;xw=12;xh=12;pt=2;pr=4;pb=6;pl=8;bt=1;br=3;bb=5;bl=7#0,0,22,14))",
    ),
    (
      "padding_border_overrides_min_size__border_box_ltr", "1|M,M|(pos=a#0,0,22,14(pos=r;mw=0;mh=0;pt=2;pr=4;pb=6;pl=8;bt=1;br=3;bb=5;bl=7#0,0,22,14))",
    ),
    (
      "padding_border_overrides_min_size__border_box_rtl", "1|M,M|(dir=r;pos=a#0,0,22,14(dir=r;pos=r;mw=0;mh=0;pt=2;pr=4;pb=6;pl=8;bt=1;br=3;bb=5;bl=7#0,0,22,14))",
    ),
    (
      "padding_border_overrides_min_size__content_box_ltr", "1|M,M|(bs=c;pos=a#0,0,22,14(bs=c;pos=r;mw=0;mh=0;pt=2;pr=4;pb=6;pl=8;bt=1;br=3;bb=5;bl=7#0,0,22,14))",
    ),
    (
      "padding_border_overrides_min_size__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a#0,0,22,14(dir=r;bs=c;pos=r;mw=0;mh=0;pt=2;pr=4;pb=6;pl=8;bt=1;br=3;bb=5;bl=7#0,0,22,14))",
    ),
    (
      "padding_border_overrides_size__border_box_ltr", "1|M,M|(pos=a#0,0,22,14(pos=r;w=12;h=12;pt=2;pr=4;pb=6;pl=8;bt=1;br=3;bb=5;bl=7#0,0,22,14))",
    ),
    (
      "padding_border_overrides_size__border_box_rtl", "1|M,M|(dir=r;pos=a#0,0,22,14(dir=r;pos=r;w=12;h=12;pt=2;pr=4;pb=6;pl=8;bt=1;br=3;bb=5;bl=7#0,0,22,14))",
    ),
    (
      "padding_border_overrides_size__content_box_ltr", "1|M,M|(bs=c;pos=a#0,0,34,26(bs=c;pos=r;w=12;h=12;pt=2;pr=4;pb=6;pl=8;bt=1;br=3;bb=5;bl=7#0,0,34,26))",
    ),
    (
      "padding_border_overrides_size__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a#0,0,34,26(dir=r;bs=c;pos=r;w=12;h=12;pt=2;pr=4;pb=6;pl=8;bt=1;br=3;bb=5;bl=7#0,0,34,26))",
    ),
    (
      "padding_border_overrides_size_flex_basis_0_growable__border_box_ltr", "1|M,M|(pos=a#0,0,34,14(pos=r;w=12;h=12;fb=0;pt=2;pr=4;pb=6;pl=8;bt=1;br=3;bb=5;bl=7;fg=1#0,0,28,14)(pos=r;w=12;h=12;fb=0;fg=1#28,0,6,12))",
    ),
    (
      "padding_border_overrides_size_flex_basis_0_growable__border_box_rtl", "1|M,M|(dir=r;pos=a#0,0,34,14(dir=r;pos=r;w=12;h=12;fb=0;pt=2;pr=4;pb=6;pl=8;bt=1;br=3;bb=5;bl=7;fg=1#6,0,28,14)(dir=r;pos=r;w=12;h=12;fb=0;fg=1#0,0,6,12))",
    ),
    (
      "padding_border_overrides_size_flex_basis_0_growable__content_box_ltr", "1|M,M|(bs=c;pos=a#0,0,46,26(bs=c;pos=r;w=12;h=12;fb=0;pt=2;pr=4;pb=6;pl=8;bt=1;br=3;bb=5;bl=7;fg=1#0,0,34,26)(bs=c;pos=r;w=12;h=12;fb=0;fg=1#34,0,12,12))",
    ),
    (
      "padding_border_overrides_size_flex_basis_0_growable__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a#0,0,46,26(dir=r;bs=c;pos=r;w=12;h=12;fb=0;pt=2;pr=4;pb=6;pl=8;bt=1;br=3;bb=5;bl=7;fg=1#12,0,34,26)(dir=r;bs=c;pos=r;w=12;h=12;fb=0;fg=1#0,0,12,12))",
    ),
    (
      "padding_border_overrides_size_root__border_box_ltr", "1|M,M|(pos=a;w=12;h=12;pt=2;pr=4;pb=6;pl=8;bt=1;br=3;bb=5;bl=7#0,0,22,14(pos=r#15,3,0,0))",
    ),
    (
      "padding_border_overrides_size_root__border_box_rtl", "1|M,M|(dir=r;pos=a;w=12;h=12;pt=2;pr=4;pb=6;pl=8;bt=1;br=3;bb=5;bl=7#0,0,22,14(dir=r;pos=r#15,3,0,0))",
    ),
    (
      "padding_border_overrides_size_root__content_box_ltr", "1|M,M|(bs=c;pos=a;w=12;h=12;pt=2;pr=4;pb=6;pl=8;bt=1;br=3;bb=5;bl=7#0,0,34,26(bs=c;pos=r#15,3,0,12))",
    ),
    (
      "padding_border_overrides_size_root__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=12;h=12;pt=2;pr=4;pb=6;pl=8;bt=1;br=3;bb=5;bl=7#0,0,34,26(dir=r;bs=c;pos=r#27,3,0,12))",
    ),
    (
      "padding_center_child__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;pt=10;pr=20;pb=20;pl=10;ai=c;jc=c#0,0,100,100(pos=r;w=10;h=10#40,40,10,10))",
    ),
    (
      "padding_center_child__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;pt=10;pr=20;pb=20;pl=10;ai=c;jc=c#0,0,100,100(dir=r;pos=r;w=10;h=10#40,40,10,10))",
    ),
    (
      "padding_center_child__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;pt=10;pr=20;pb=20;pl=10;ai=c;jc=c#0,0,130,130(bs=c;pos=r;w=10;h=10#55,55,10,10))",
    ),
    (
      "padding_center_child__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;pt=10;pr=20;pb=20;pl=10;ai=c;jc=c#0,0,130,130(dir=r;bs=c;pos=r;w=10;h=10#55,55,10,10))",
    ),
    (
      "padding_container_match_child__border_box_ltr", "1|M,M|(pos=a;pt=10;pr=10;pb=10;pl=10;fd=c#0,0,30,30(pos=r;w=10;h=10#10,10,10,10))",
    ),
    (
      "padding_container_match_child__border_box_rtl", "1|M,M|(dir=r;pos=a;pt=10;pr=10;pb=10;pl=10;fd=c#0,0,30,30(dir=r;pos=r;w=10;h=10#10,10,10,10))",
    ),
    (
      "padding_container_match_child__content_box_ltr", "1|M,M|(bs=c;pos=a;pt=10;pr=10;pb=10;pl=10;fd=c#0,0,30,30(bs=c;pos=r;w=10;h=10#10,10,10,10))",
    ),
    (
      "padding_container_match_child__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;pt=10;pr=10;pb=10;pl=10;fd=c#0,0,30,30(dir=r;bs=c;pos=r;w=10;h=10#10,10,10,10))",
    ),
    (
      "padding_flex_child__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;pt=10;pr=10;pb=10;pl=10#0,0,100,100(pos=r;w=10;fg=1#10,10,80,80))",
    ),
    (
      "padding_flex_child__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;pt=10;pr=10;pb=10;pl=10#0,0,100,100(dir=r;pos=r;w=10;fg=1#10,10,80,80))",
    ),
    (
      "padding_flex_child__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;pt=10;pr=10;pb=10;pl=10#0,0,120,120(bs=c;pos=r;w=10;fg=1#10,10,100,100))",
    ),
    (
      "padding_flex_child__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;pt=10;pr=10;pb=10;pl=10#0,0,120,120(dir=r;bs=c;pos=r;w=10;fg=1#10,10,100,100))",
    ),
    (
      "padding_no_child__border_box_ltr", "1|M,M|(pos=a;pt=10;pr=10;pb=10;pl=10#0,0,20,20)",
    ),
    (
      "padding_no_child__border_box_rtl", "1|M,M|(dir=r;pos=a;pt=10;pr=10;pb=10;pl=10#0,0,20,20)",
    ),
    (
      "padding_no_child__content_box_ltr", "1|M,M|(bs=c;pos=a;pt=10;pr=10;pb=10;pl=10#0,0,20,20)",
    ),
    (
      "padding_no_child__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;pt=10;pr=10;pb=10;pl=10#0,0,20,20)",
    ),
    (
      "padding_no_size__border_box_ltr", "1|M,M|(pos=a;pt=10;pr=10;pb=10;pl=10#0,0,20,20)",
    ),
    (
      "padding_no_size__border_box_rtl", "1|M,M|(dir=r;pos=a;pt=10;pr=10;pb=10;pl=10#0,0,20,20)",
    ),
    (
      "padding_no_size__content_box_ltr", "1|M,M|(bs=c;pos=a;pt=10;pr=10;pb=10;pl=10#0,0,20,20)",
    ),
    (
      "padding_no_size__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;pt=10;pr=10;pb=10;pl=10#0,0,20,20)",
    ),
    (
      "padding_stretch_child__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;pt=10;pr=10;pb=10;pl=10#0,0,100,100(pos=r;h=10#10,10,0,10))",
    ),
    (
      "padding_stretch_child__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;pt=10;pr=10;pb=10;pl=10#0,0,100,100(dir=r;pos=r;h=10#90,10,0,10))",
    ),
    (
      "padding_stretch_child__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;pt=10;pr=10;pb=10;pl=10#0,0,120,120(bs=c;pos=r;h=10#10,10,0,10))",
    ),
    (
      "padding_stretch_child__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;pt=10;pr=10;pb=10;pl=10#0,0,120,120(dir=r;bs=c;pos=r;h=10#110,10,0,10))",
    ),
    (
      "parent_wrap_child_size_overflowing_parent__border_box_ltr", "1|M,M|(pos=a;w=100;h=100#0,0,100,100(pos=r;w=100#0,0,100,100(pos=r;w=100;h=200#0,0,100,200)))",
    ),
    (
      "parent_wrap_child_size_overflowing_parent__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=r;w=100#0,0,100,100(dir=r;pos=r;w=100;h=200#0,0,100,200)))",
    ),
    (
      "parent_wrap_child_size_overflowing_parent__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=r;w=100#0,0,100,100(bs=c;pos=r;w=100;h=200#0,0,100,200)))",
    ),
    (
      "parent_wrap_child_size_overflowing_parent__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=r;w=100#0,0,100,100(dir=r;bs=c;pos=r;w=100;h=200#0,0,100,200)))",
    ),
    (
      "percent_absolute_position__border_box_ltr", "1|M,M|(pos=a;w=60;h=50;fd=c#0,0,60,50(pos=a;w=100%;h=50;il=50%#30,0,60,50(pos=r;w=100%#0,0,30,50)(pos=r;w=100%#30,0,30,50)))",
    ),
    (
      "percent_absolute_position__border_box_rtl", "1|M,M|(dir=r;pos=a;w=60;h=50;fd=c#0,0,60,50(dir=r;pos=a;w=100%;h=50;il=50%#30,0,60,50(dir=r;pos=r;w=100%#30,0,30,50)(dir=r;pos=r;w=100%#0,0,30,50)))",
    ),
    (
      "percent_absolute_position__content_box_ltr", "1|M,M|(bs=c;pos=a;w=60;h=50;fd=c#0,0,60,50(bs=c;pos=a;w=100%;h=50;il=50%#30,0,60,50(bs=c;pos=r;w=100%#0,0,30,50)(bs=c;pos=r;w=100%#30,0,30,50)))",
    ),
    (
      "percent_absolute_position__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=60;h=50;fd=c#0,0,60,50(dir=r;bs=c;pos=a;w=100%;h=50;il=50%#30,0,60,50(dir=r;bs=c;pos=r;w=100%#30,0,30,50)(dir=r;bs=c;pos=r;w=100%#0,0,30,50)))",
    ),
    (
      "percent_within_flex_grow__border_box_ltr", "1|M,M|(pos=a;w=350;h=100#0,0,350,100(pos=r;w=100#0,0,100,100)(pos=r;fd=c;fg=1#100,0,150,100(pos=r;w=100%#0,0,150,0))(pos=r;w=100#250,0,100,100))",
    ),
    (
      "percent_within_flex_grow__border_box_rtl", "1|M,M|(dir=r;pos=a;w=350;h=100#0,0,350,100(dir=r;pos=r;w=100#250,0,100,100)(dir=r;pos=r;fd=c;fg=1#100,0,150,100(dir=r;pos=r;w=100%#0,0,150,0))(dir=r;pos=r;w=100#0,0,100,100))",
    ),
    (
      "percent_within_flex_grow__content_box_ltr", "1|M,M|(bs=c;pos=a;w=350;h=100#0,0,350,100(bs=c;pos=r;w=100#0,0,100,100)(bs=c;pos=r;fd=c;fg=1#100,0,150,100(bs=c;pos=r;w=100%#0,0,150,0))(bs=c;pos=r;w=100#250,0,100,100))",
    ),
    (
      "percent_within_flex_grow__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=350;h=100#0,0,350,100(dir=r;bs=c;pos=r;w=100#250,0,100,100)(dir=r;bs=c;pos=r;fd=c;fg=1#100,0,150,100(dir=r;bs=c;pos=r;w=100%#0,0,150,0))(dir=r;bs=c;pos=r;w=100#0,0,100,100))",
    ),
    (
      "percentage_absolute_position__border_box_ltr", "1|M,M|(pos=a;w=200;h=100;fd=c#0,0,200,100(pos=a;w=10;h=10;it=10%;il=30%#60,10,10,10))",
    ),
    (
      "percentage_absolute_position__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=100;fd=c#0,0,200,100(dir=r;pos=a;w=10;h=10;it=10%;il=30%#60,10,10,10))",
    ),
    (
      "percentage_absolute_position__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=100;fd=c#0,0,200,100(bs=c;pos=a;w=10;h=10;it=10%;il=30%#60,10,10,10))",
    ),
    (
      "percentage_absolute_position__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=100;fd=c#0,0,200,100(dir=r;bs=c;pos=a;w=10;h=10;it=10%;il=30%#60,10,10,10))",
    ),
    (
      "percentage_container_in_wrapping_container__border_box_ltr", "1|M,M|(pos=a;w=200;h=200;ai=c;jc=c;fd=c#0,0,200,200(pos=r;fd=c#50,75,100,50(pos=r;w=100%;jc=c#0,0,100,50(pos=r;w=50;h=50#0,0,50,50)(pos=r;w=50;h=50#50,0,50,50))))",
    ),
    (
      "percentage_container_in_wrapping_container__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=200;ai=c;jc=c;fd=c#0,0,200,200(dir=r;pos=r;fd=c#50,75,100,50(dir=r;pos=r;w=100%;jc=c#0,0,100,50(dir=r;pos=r;w=50;h=50#50,0,50,50)(dir=r;pos=r;w=50;h=50#0,0,50,50))))",
    ),
    (
      "percentage_container_in_wrapping_container__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=200;ai=c;jc=c;fd=c#0,0,200,200(bs=c;pos=r;fd=c#50,75,100,50(bs=c;pos=r;w=100%;jc=c#0,0,100,50(bs=c;pos=r;w=50;h=50#0,0,50,50)(bs=c;pos=r;w=50;h=50#50,0,50,50))))",
    ),
    (
      "percentage_container_in_wrapping_container__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=200;ai=c;jc=c;fd=c#0,0,200,200(dir=r;bs=c;pos=r;fd=c#50,75,100,50(dir=r;bs=c;pos=r;w=100%;jc=c#0,0,100,50(dir=r;bs=c;pos=r;w=50;h=50#50,0,50,50)(dir=r;bs=c;pos=r;w=50;h=50#0,0,50,50))))",
    ),
    (
      "percentage_different_width_height__border_box_ltr", "1|M,M|(pos=a;w=200;h=300#0,0,200,300(pos=r;h=30%;fg=1#0,0,200,90)(pos=r;h=30%#200,0,0,90))",
    ),
    (
      "percentage_different_width_height__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=300#0,0,200,300(dir=r;pos=r;h=30%;fg=1#0,0,200,90)(dir=r;pos=r;h=30%#0,0,0,90))",
    ),
    (
      "percentage_different_width_height__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=300#0,0,200,300(bs=c;pos=r;h=30%;fg=1#0,0,200,90)(bs=c;pos=r;h=30%#200,0,0,90))",
    ),
    (
      "percentage_different_width_height__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=300#0,0,200,300(dir=r;bs=c;pos=r;h=30%;fg=1#0,0,200,90)(dir=r;bs=c;pos=r;h=30%#0,0,0,90))",
    ),
    (
      "percentage_different_width_height_column__border_box_ltr", "1|M,M|(pos=a;w=200;h=300;fd=c#0,0,200,300(pos=r;fg=1#0,0,200,210)(pos=r;h=30%#0,210,200,90))",
    ),
    (
      "percentage_different_width_height_column__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=300;fd=c#0,0,200,300(dir=r;pos=r;fg=1#0,0,200,210)(dir=r;pos=r;h=30%#0,210,200,90))",
    ),
    (
      "percentage_different_width_height_column__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=300;fd=c#0,0,200,300(bs=c;pos=r;fg=1#0,0,200,210)(bs=c;pos=r;h=30%#0,210,200,90))",
    ),
    (
      "percentage_different_width_height_column__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=300;fd=c#0,0,200,300(dir=r;bs=c;pos=r;fg=1#0,0,200,210)(dir=r;bs=c;pos=r;h=30%#0,210,200,90))",
    ),
    (
      "percentage_flex_basis__border_box_ltr", "1|M,M|(pos=a;w=200;h=200#0,0,200,200(pos=r;fb=50%;fg=1#0,0,125,200)(pos=r;fb=25%;fg=1#125,0,75,200))",
    ),
    (
      "percentage_flex_basis__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=200#0,0,200,200(dir=r;pos=r;fb=50%;fg=1#75,0,125,200)(dir=r;pos=r;fb=25%;fg=1#0,0,75,200))",
    ),
    (
      "percentage_flex_basis__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=200#0,0,200,200(bs=c;pos=r;fb=50%;fg=1#0,0,125,200)(bs=c;pos=r;fb=25%;fg=1#125,0,75,200))",
    ),
    (
      "percentage_flex_basis__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=200#0,0,200,200(dir=r;bs=c;pos=r;fb=50%;fg=1#75,0,125,200)(dir=r;bs=c;pos=r;fb=25%;fg=1#0,0,75,200))",
    ),
    (
      "percentage_flex_basis_cross__border_box_ltr", "1|M,M|(pos=a;w=200;h=400;fd=c#0,0,200,400(pos=r;fb=50%;fg=1#0,0,200,250)(pos=r;fb=25%;fg=1#0,250,200,150))",
    ),
    (
      "percentage_flex_basis_cross__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=400;fd=c#0,0,200,400(dir=r;pos=r;fb=50%;fg=1#0,0,200,250)(dir=r;pos=r;fb=25%;fg=1#0,250,200,150))",
    ),
    (
      "percentage_flex_basis_cross__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=400;fd=c#0,0,200,400(bs=c;pos=r;fb=50%;fg=1#0,0,200,250)(bs=c;pos=r;fb=25%;fg=1#0,250,200,150))",
    ),
    (
      "percentage_flex_basis_cross__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=400;fd=c#0,0,200,400(dir=r;bs=c;pos=r;fb=50%;fg=1#0,0,200,250)(dir=r;bs=c;pos=r;fb=25%;fg=1#0,250,200,150))",
    ),
    (
      "percentage_flex_basis_cross_max_height__border_box_ltr", "1|M,M|(pos=a;w=200;h=400;fd=c#0,0,200,400(pos=r;fb=10%;xh=60%;fg=1#0,0,200,240)(pos=r;fb=10%;xh=20%;fg=4#0,240,200,80))",
    ),
    (
      "percentage_flex_basis_cross_max_height__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=400;fd=c#0,0,200,400(dir=r;pos=r;fb=10%;xh=60%;fg=1#0,0,200,240)(dir=r;pos=r;fb=10%;xh=20%;fg=4#0,240,200,80))",
    ),
    (
      "percentage_flex_basis_cross_max_height__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=400;fd=c#0,0,200,400(bs=c;pos=r;fb=10%;xh=60%;fg=1#0,0,200,240)(bs=c;pos=r;fb=10%;xh=20%;fg=4#0,240,200,80))",
    ),
    (
      "percentage_flex_basis_cross_max_height__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=400;fd=c#0,0,200,400(dir=r;bs=c;pos=r;fb=10%;xh=60%;fg=1#0,0,200,240)(dir=r;bs=c;pos=r;fb=10%;xh=20%;fg=4#0,240,200,80))",
    ),
    (
      "percentage_flex_basis_cross_max_width__border_box_ltr", "1|M,M|(pos=a;w=200;h=400;fd=c#0,0,200,400(pos=r;fb=10%;xw=60%;fg=1#0,0,120,100)(pos=r;fb=15%;xw=20%;fg=4#0,100,40,300))",
    ),
    (
      "percentage_flex_basis_cross_max_width__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=400;fd=c#0,0,200,400(dir=r;pos=r;fb=10%;xw=60%;fg=1#80,0,120,100)(dir=r;pos=r;fb=15%;xw=20%;fg=4#160,100,40,300))",
    ),
    (
      "percentage_flex_basis_cross_max_width__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=400;fd=c#0,0,200,400(bs=c;pos=r;fb=10%;xw=60%;fg=1#0,0,120,100)(bs=c;pos=r;fb=15%;xw=20%;fg=4#0,100,40,300))",
    ),
    (
      "percentage_flex_basis_cross_max_width__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=400;fd=c#0,0,200,400(dir=r;bs=c;pos=r;fb=10%;xw=60%;fg=1#80,0,120,100)(dir=r;bs=c;pos=r;fb=15%;xw=20%;fg=4#160,100,40,300))",
    ),
    (
      "percentage_flex_basis_cross_min_height__border_box_ltr", "1|M,M|(pos=a;w=200;h=400;fd=c#0,0,200,400(pos=r;mh=60%;fg=1#0,0,200,240)(pos=r;mh=10%;fg=2#0,240,200,160))",
    ),
    (
      "percentage_flex_basis_cross_min_height__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=400;fd=c#0,0,200,400(dir=r;pos=r;mh=60%;fg=1#0,0,200,240)(dir=r;pos=r;mh=10%;fg=2#0,240,200,160))",
    ),
    (
      "percentage_flex_basis_cross_min_height__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=400;fd=c#0,0,200,400(bs=c;pos=r;mh=60%;fg=1#0,0,200,240)(bs=c;pos=r;mh=10%;fg=2#0,240,200,160))",
    ),
    (
      "percentage_flex_basis_cross_min_height__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=400;fd=c#0,0,200,400(dir=r;bs=c;pos=r;mh=60%;fg=1#0,0,200,240)(dir=r;bs=c;pos=r;mh=10%;fg=2#0,240,200,160))",
    ),
    (
      "percentage_flex_basis_cross_min_width__border_box_ltr", "1|M,M|(pos=a;w=200;h=400;fd=c#0,0,200,400(pos=r;fb=10%;mw=60%;fg=1#0,0,200,100)(pos=r;fb=15%;mw=20%;fg=4#0,100,200,300))",
    ),
    (
      "percentage_flex_basis_cross_min_width__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=400;fd=c#0,0,200,400(dir=r;pos=r;fb=10%;mw=60%;fg=1#0,0,200,100)(dir=r;pos=r;fb=15%;mw=20%;fg=4#0,100,200,300))",
    ),
    (
      "percentage_flex_basis_cross_min_width__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=400;fd=c#0,0,200,400(bs=c;pos=r;fb=10%;mw=60%;fg=1#0,0,200,100)(bs=c;pos=r;fb=15%;mw=20%;fg=4#0,100,200,300))",
    ),
    (
      "percentage_flex_basis_cross_min_width__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=400;fd=c#0,0,200,400(dir=r;bs=c;pos=r;fb=10%;mw=60%;fg=1#0,0,200,100)(dir=r;bs=c;pos=r;fb=15%;mw=20%;fg=4#0,100,200,300))",
    ),
    (
      "percentage_flex_basis_main_max_height__border_box_ltr", "1|M,M|(pos=a;w=200;h=400#0,0,200,400(pos=r;fb=10%;xh=60%;fg=1#0,0,52,240)(pos=r;fb=10%;xh=20%;fg=4#52,0,148,80))",
    ),
    (
      "percentage_flex_basis_main_max_height__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=400#0,0,200,400(dir=r;pos=r;fb=10%;xh=60%;fg=1#148,0,52,240)(dir=r;pos=r;fb=10%;xh=20%;fg=4#0,0,148,80))",
    ),
    (
      "percentage_flex_basis_main_max_height__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=400#0,0,200,400(bs=c;pos=r;fb=10%;xh=60%;fg=1#0,0,52,240)(bs=c;pos=r;fb=10%;xh=20%;fg=4#52,0,148,80))",
    ),
    (
      "percentage_flex_basis_main_max_height__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=400#0,0,200,400(dir=r;bs=c;pos=r;fb=10%;xh=60%;fg=1#148,0,52,240)(dir=r;bs=c;pos=r;fb=10%;xh=20%;fg=4#0,0,148,80))",
    ),
    (
      "percentage_flex_basis_main_max_width__border_box_ltr", "1|M,M|(pos=a;w=200;h=400#0,0,200,400(pos=r;fb=15%;xw=60%;fg=1#0,0,120,400)(pos=r;fb=10%;xw=20%;fg=4#120,0,40,400))",
    ),
    (
      "percentage_flex_basis_main_max_width__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=400#0,0,200,400(dir=r;pos=r;fb=15%;xw=60%;fg=1#80,0,120,400)(dir=r;pos=r;fb=10%;xw=20%;fg=4#40,0,40,400))",
    ),
    (
      "percentage_flex_basis_main_max_width__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=400#0,0,200,400(bs=c;pos=r;fb=15%;xw=60%;fg=1#0,0,120,400)(bs=c;pos=r;fb=10%;xw=20%;fg=4#120,0,40,400))",
    ),
    (
      "percentage_flex_basis_main_max_width__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=400#0,0,200,400(dir=r;bs=c;pos=r;fb=15%;xw=60%;fg=1#80,0,120,400)(dir=r;bs=c;pos=r;fb=10%;xw=20%;fg=4#40,0,40,400))",
    ),
    (
      "percentage_flex_basis_main_min_width__border_box_ltr", "1|M,M|(pos=a;w=200;h=400#0,0,200,400(pos=r;fb=15%;mw=60%;fg=1#0,0,120,400)(pos=r;fb=10%;mw=20%;fg=4#120,0,80,400))",
    ),
    (
      "percentage_flex_basis_main_min_width__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=400#0,0,200,400(dir=r;pos=r;fb=15%;mw=60%;fg=1#80,0,120,400)(dir=r;pos=r;fb=10%;mw=20%;fg=4#0,0,80,400))",
    ),
    (
      "percentage_flex_basis_main_min_width__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=400#0,0,200,400(bs=c;pos=r;fb=15%;mw=60%;fg=1#0,0,120,400)(bs=c;pos=r;fb=10%;mw=20%;fg=4#120,0,80,400))",
    ),
    (
      "percentage_flex_basis_main_min_width__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=400#0,0,200,400(dir=r;bs=c;pos=r;fb=15%;mw=60%;fg=1#80,0,120,400)(dir=r;bs=c;pos=r;fb=10%;mw=20%;fg=4#0,0,80,400))",
    ),
    (
      "percentage_main_max_height__border_box_ltr", "1|M,M|(pos=a;w=71;fd=c#0,0,71,151(pos=r;h=151;ai=fs;fd=c#0,0,71,151(pos=r;fb=15#0,0,0,15)(pos=r;fb=48;xh=33%#0,15,0,48)))",
    ),
    (
      "percentage_main_max_height__border_box_rtl", "1|M,M|(dir=r;pos=a;w=71;fd=c#0,0,71,151(dir=r;pos=r;h=151;ai=fs;fd=c#0,0,71,151(dir=r;pos=r;fb=15#71,0,0,15)(dir=r;pos=r;fb=48;xh=33%#71,15,0,48)))",
    ),
    (
      "percentage_main_max_height__content_box_ltr", "1|M,M|(bs=c;pos=a;w=71;fd=c#0,0,71,151(bs=c;pos=r;h=151;ai=fs;fd=c#0,0,71,151(bs=c;pos=r;fb=15#0,0,0,15)(bs=c;pos=r;fb=48;xh=33%#0,15,0,48)))",
    ),
    (
      "percentage_main_max_height__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=71;fd=c#0,0,71,151(dir=r;bs=c;pos=r;h=151;ai=fs;fd=c#0,0,71,151(dir=r;bs=c;pos=r;fb=15#71,0,0,15)(dir=r;bs=c;pos=r;fb=48;xh=33%#71,15,0,48)))",
    ),
    (
      "percentage_margin_should_calculate_based_only_on_width__border_box_ltr", "1|M,M|(pos=a;w=200;h=100;fd=c#0,0,200,100(pos=r;mt=10%;mr=10%;mb=10%;ml=10%;fd=c;fg=1#20,20,160,60(pos=r;w=10;h=10#0,0,10,10)))",
    ),
    (
      "percentage_margin_should_calculate_based_only_on_width__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=100;fd=c#0,0,200,100(dir=r;pos=r;mt=10%;mr=10%;mb=10%;ml=10%;fd=c;fg=1#20,20,160,60(dir=r;pos=r;w=10;h=10#150,0,10,10)))",
    ),
    (
      "percentage_margin_should_calculate_based_only_on_width__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=200;h=100;fd=c#0,0,200,100(bs=c;pos=r;mt=10%;mr=10%;mb=10%;ml=10%;fd=c;fg=1#20,20,160,60(bs=c;pos=r;w=10;h=10#0,0,10,10)))",
    ),
    (
      "percentage_margin_should_calculate_based_only_on_width__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=200;h=100;fd=c#0,0,200,100(dir=r;bs=c;pos=r;mt=10%;mr=10%;mb=10%;ml=10%;fd=c;fg=1#20,20,160,60(dir=r;bs=c;pos=r;w=10;h=10#150,0,10,10)))",
    ),
    (
      "percentage_moderate_complexity2__border_box_ltr", "1|M,M|(pos=a;w=200;h=200;fd=c#0,0,200,200(pos=r;w=50%;pt=10%;pr=10%;pb=10%;pl=10%;fd=c#0,0,100,60(pos=r;w=20;h=20#20,20,20,20)))",
    ),
    (
      "percentage_moderate_complexity2__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=200;fd=c#0,0,200,200(dir=r;pos=r;w=50%;pt=10%;pr=10%;pb=10%;pl=10%;fd=c#100,0,100,60(dir=r;pos=r;w=20;h=20#60,20,20,20)))",
    ),
    (
      "percentage_moderate_complexity2__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=200;fd=c#0,0,200,200(bs=c;pos=r;w=50%;pt=10%;pr=10%;pb=10%;pl=10%;fd=c#0,0,140,60(bs=c;pos=r;w=20;h=20#20,20,20,20)))",
    ),
    (
      "percentage_moderate_complexity2__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=200;fd=c#0,0,200,200(dir=r;bs=c;pos=r;w=50%;pt=10%;pr=10%;pb=10%;pl=10%;fd=c#60,0,140,60(dir=r;bs=c;pos=r;w=20;h=20#100,20,20,20)))",
    ),
    (
      "percentage_moderate_complexity__border_box_ltr", "0|M,M|(pos=a;w=200;pt=3;pr=3;pb=3;pl=3;fd=c#0,0,200,42.15625(pos=r;w=50%;mt=5;mr=5;mb=5;ml=5;pt=3%;pr=3%;pb=3%;pl=3%;fd=c#8,8,97,26.15625(pos=r;w=45%;mt=5%;mr=5%;mb=5%;ml=5%;pt=3;pr=3;pb=3;pl=3#10.078125,10.078125,38.40625,6)))",
    ),
    (
      "percentage_moderate_complexity__border_box_rtl", "0|M,M|(dir=r;pos=a;w=200;pt=3;pr=3;pb=3;pl=3;fd=c#0,0,200,42.15625(dir=r;pos=r;w=50%;mt=5;mr=5;mb=5;ml=5;pt=3%;pr=3%;pb=3%;pl=3%;fd=c#95,8,97,26.15625(dir=r;pos=r;w=45%;mt=5%;mr=5%;mb=5%;ml=5%;pt=3;pr=3;pb=3;pl=3#48.515625,10.078125,38.40625,6)))",
    ),
    (
      "percentage_moderate_complexity__content_box_ltr", "0|M,M|(bs=c;pos=a;w=200;pt=3;pr=3;pb=3;pl=3;fd=c#0,0,206,44(bs=c;pos=r;w=50%;mt=5;mr=5;mb=5;ml=5;pt=3%;pr=3%;pb=3%;pl=3%;fd=c#8,8,112,28(bs=c;pos=r;w=45%;mt=5%;mr=5%;mb=5%;ml=5%;pt=3;pr=3;pb=3;pl=3#11,11,51,6)))",
    ),
    (
      "percentage_moderate_complexity__content_box_rtl", "0|M,M|(dir=r;bs=c;pos=a;w=200;pt=3;pr=3;pb=3;pl=3;fd=c#0,0,206,44(dir=r;bs=c;pos=r;w=50%;mt=5;mr=5;mb=5;ml=5;pt=3%;pr=3%;pb=3%;pl=3%;fd=c#86,8,112,28(dir=r;bs=c;pos=r;w=45%;mt=5%;mr=5%;mb=5%;ml=5%;pt=3;pr=3;pb=3;pl=3#50,11,51,6)))",
    ),
    (
      "percentage_multiple_nested_with_padding_margin_and_percentage_values__border_box_ltr",
      "0|M,M|(pos=a;w=200;h=200;fd=c#0,0,200,200(pos=r;fb=10%;mw=60%;mt=5;mr=5;mb=5;ml=5;pt=3;pr=3;pb=3;pl=3;fd=c;fg=1#5,5,190,48(pos=r;w=50%;mt=5;mr=5;mb=5;ml=5;pt=3%;pr=3%;pb=3%;pl=3%;fd=c#8,8,92,25.125(pos=r;w=45%;mt=5%;mr=5%;mb=5%;ml=5%;pt=3;pr=3;pb=3;pl=3#9.5625,9.5625,36.421875,6)))(pos=r;fb=15%;mw=20%;fg=4#0,58,200,142))",
    ),
    (
      "percentage_multiple_nested_with_padding_margin_and_percentage_values__border_box_rtl",
      "0|M,M|(dir=r;pos=a;w=200;h=200;fd=c#0,0,200,200(dir=r;pos=r;fb=10%;mw=60%;mt=5;mr=5;mb=5;ml=5;pt=3;pr=3;pb=3;pl=3;fd=c;fg=1#5,5,190,48(dir=r;pos=r;w=50%;mt=5;mr=5;mb=5;ml=5;pt=3%;pr=3%;pb=3%;pl=3%;fd=c#90,8,92,25.125(dir=r;pos=r;w=45%;mt=5%;mr=5%;mb=5%;ml=5%;pt=3;pr=3;pb=3;pl=3#46.015625,9.5625,36.421875,6)))(dir=r;pos=r;fb=15%;mw=20%;fg=4#0,58,200,142))",
    ),
    (
      "percentage_multiple_nested_with_padding_margin_and_percentage_values__content_box_ltr",
      "0|M,M|(bs=c;pos=a;w=200;h=200;fd=c#0,0,200,200(bs=c;pos=r;fb=10%;mw=60%;mt=5;mr=5;mb=5;ml=5;pt=3;pr=3;pb=3;pl=3;fd=c;fg=1#5,5,190,52.796875(bs=c;pos=r;w=50%;mt=5;mr=5;mb=5;ml=5;pt=3%;pr=3%;pb=3%;pl=3%;fd=c#8,8,103.03125,26.21875(bs=c;pos=r;w=45%;mt=5%;mr=5%;mb=5%;ml=5%;pt=3;pr=3;pb=3;pl=3#10.109375,10.109375,47.390625,6)))(bs=c;pos=r;fb=15%;mw=20%;fg=4#0,62.796875,200,137.20313))",
    ),
    (
      "percentage_multiple_nested_with_padding_margin_and_percentage_values__content_box_rtl",
      "0|M,M|(dir=r;bs=c;pos=a;w=200;h=200;fd=c#0,0,200,200(dir=r;bs=c;pos=r;fb=10%;mw=60%;mt=5;mr=5;mb=5;ml=5;pt=3;pr=3;pb=3;pl=3;fd=c;fg=1#5,5,190,52.796875(dir=r;bs=c;pos=r;w=50%;mt=5;mr=5;mb=5;ml=5;pt=3%;pr=3%;pb=3%;pl=3%;fd=c#78.96875,8,103.03125,26.21875(dir=r;bs=c;pos=r;w=45%;mt=5%;mr=5%;mb=5%;ml=5%;pt=3;pr=3;pb=3;pl=3#45.53125,10.109375,47.390625,6)))(dir=r;bs=c;pos=r;fb=15%;mw=20%;fg=4#0,62.796875,200,137.20313))",
    ),
    (
      "percentage_padding_flex_basis_column__border_box_ltr", "1|M,M|(pos=a;w=400;h=300;fd=c#0,0,400,300(pos=r;fb=50;pt=10%;pb=5%#0,0,400,60))",
    ),
    (
      "percentage_padding_flex_basis_column__border_box_rtl", "1|M,M|(dir=r;pos=a;w=400;h=300;fd=c#0,0,400,300(dir=r;pos=r;fb=50;pt=10%;pb=5%#0,0,400,60))",
    ),
    (
      "percentage_padding_flex_basis_column__content_box_ltr", "1|M,M|(bs=c;pos=a;w=400;h=300;fd=c#0,0,400,300(bs=c;pos=r;fb=50;pt=10%;pb=5%#0,0,400,110))",
    ),
    (
      "percentage_padding_flex_basis_column__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=400;h=300;fd=c#0,0,400,300(dir=r;bs=c;pos=r;fb=50;pt=10%;pb=5%#0,0,400,110))",
    ),
    (
      "percentage_padding_flex_basis_column_indefinite_container_height__border_box_ltr",
      "1|M,M|(pos=a;w=400;fd=c#0,0,400,50(pos=r;fb=50;pt=10%#0,0,400,50))",
    ),
    (
      "percentage_padding_flex_basis_column_indefinite_container_height__border_box_rtl",
      "1|M,M|(dir=r;pos=a;w=400;fd=c#0,0,400,50(dir=r;pos=r;fb=50;pt=10%#0,0,400,50))",
    ),
    (
      "percentage_padding_flex_basis_column_indefinite_container_height__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=400;fd=c#0,0,400,90(bs=c;pos=r;fb=50;pt=10%#0,0,400,90))",
    ),
    (
      "percentage_padding_flex_basis_column_indefinite_container_height__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=400;fd=c#0,0,400,90(dir=r;bs=c;pos=r;fb=50;pt=10%#0,0,400,90))",
    ),
    (
      "percentage_padding_should_calculate_based_only_on_width__border_box_ltr",
      "1|M,M|(pos=a;w=200;h=100;fd=c#0,0,200,100(pos=r;pt=10%;pr=10%;pb=10%;pl=10%;fd=c;fg=1#0,0,200,100(pos=r;w=10;h=10#20,20,10,10)))",
    ),
    (
      "percentage_padding_should_calculate_based_only_on_width__border_box_rtl",
      "1|M,M|(dir=r;pos=a;w=200;h=100;fd=c#0,0,200,100(dir=r;pos=r;pt=10%;pr=10%;pb=10%;pl=10%;fd=c;fg=1#0,0,200,100(dir=r;pos=r;w=10;h=10#170,20,10,10)))",
    ),
    (
      "percentage_padding_should_calculate_based_only_on_width__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=200;h=100;fd=c#0,0,200,100(bs=c;pos=r;pt=10%;pr=10%;pb=10%;pl=10%;fd=c;fg=1#0,0,200,100(bs=c;pos=r;w=10;h=10#20,20,10,10)))",
    ),
    (
      "percentage_padding_should_calculate_based_only_on_width__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=200;h=100;fd=c#0,0,200,100(dir=r;bs=c;pos=r;pt=10%;pr=10%;pb=10%;pl=10%;fd=c;fg=1#0,0,200,100(dir=r;bs=c;pos=r;w=10;h=10#170,20,10,10)))",
    ),
    (
      "percentage_padding_stretch_max_height__border_box_ltr", "1|M,M|(pos=a;w=400;h=300#0,0,400,300(pos=r;w=20;xh=50;pt=10%;pb=5%#0,0,20,60))",
    ),
    (
      "percentage_padding_stretch_max_height__border_box_rtl", "1|M,M|(dir=r;pos=a;w=400;h=300#0,0,400,300(dir=r;pos=r;w=20;xh=50;pt=10%;pb=5%#380,0,20,60))",
    ),
    (
      "percentage_padding_stretch_max_height__content_box_ltr", "1|M,M|(bs=c;pos=a;w=400;h=300#0,0,400,300(bs=c;pos=r;w=20;xh=50;pt=10%;pb=5%#0,0,20,110))",
    ),
    (
      "percentage_padding_stretch_max_height__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=400;h=300#0,0,400,300(dir=r;bs=c;pos=r;w=20;xh=50;pt=10%;pb=5%#380,0,20,110))",
    ),
    (
      "percentage_padding_stretch_max_height_indefinite_container_height__border_box_ltr",
      "1|M,M|(pos=a;w=400#0,0,400,200(pos=r;w=20;h=200#0,0,20,200)(pos=r;w=20;xh=50;pt=10%#20,0,20,50))",
    ),
    (
      "percentage_padding_stretch_max_height_indefinite_container_height__border_box_rtl",
      "1|M,M|(dir=r;pos=a;w=400#0,0,400,200(dir=r;pos=r;w=20;h=200#380,0,20,200)(dir=r;pos=r;w=20;xh=50;pt=10%#360,0,20,50))",
    ),
    (
      "percentage_padding_stretch_max_height_indefinite_container_height__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=400#0,0,400,200(bs=c;pos=r;w=20;h=200#0,0,20,200)(bs=c;pos=r;w=20;xh=50;pt=10%#20,0,20,90))",
    ),
    (
      "percentage_padding_stretch_max_height_indefinite_container_height__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=400#0,0,400,200(dir=r;bs=c;pos=r;w=20;h=200#380,0,20,200)(dir=r;bs=c;pos=r;w=20;xh=50;pt=10%#360,0,20,90))",
    ),
  ])
}

///|
test "gentest/flex/part_11" {
  run_gentest_suite([
    (
      "percentage_position_bottom_right__border_box_ltr", "1|M,M|(pos=a;w=500;h=500#0,0,500,500(pos=r;w=55.00000000000001%;h=15%;ir=20%;ib=10%#-100,-50,275,75))",
    ),
    (
      "percentage_position_bottom_right__border_box_rtl", "1|M,M|(dir=r;pos=a;w=500;h=500#0,0,500,500(dir=r;pos=r;w=55.00000000000001%;h=15%;ir=20%;ib=10%#125,-50,275,75))",
    ),
    (
      "percentage_position_bottom_right__content_box_ltr", "1|M,M|(bs=c;pos=a;w=500;h=500#0,0,500,500(bs=c;pos=r;w=55.00000000000001%;h=15%;ir=20%;ib=10%#-100,-50,275,75))",
    ),
    (
      "percentage_position_bottom_right__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=500;h=500#0,0,500,500(dir=r;bs=c;pos=r;w=55.00000000000001%;h=15%;ir=20%;ib=10%#125,-50,275,75))",
    ),
    (
      "percentage_position_left_top__border_box_ltr", "1|M,M|(pos=a;w=400;h=400#0,0,400,400(pos=r;w=45%;h=55.00000000000001%;it=20%;il=10%#40,80,180,220))",
    ),
    (
      "percentage_position_left_top__border_box_rtl", "1|M,M|(dir=r;pos=a;w=400;h=400#0,0,400,400(dir=r;pos=r;w=45%;h=55.00000000000001%;it=20%;il=10%#260,80,180,220))",
    ),
    (
      "percentage_position_left_top__content_box_ltr", "1|M,M|(bs=c;pos=a;w=400;h=400#0,0,400,400(bs=c;pos=r;w=45%;h=55.00000000000001%;it=20%;il=10%#40,80,180,220))",
    ),
    (
      "percentage_position_left_top__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=400;h=400#0,0,400,400(dir=r;bs=c;pos=r;w=45%;h=55.00000000000001%;it=20%;il=10%#260,80,180,220))",
    ),
    (
      "percentage_size_based_on_parent_inner_size__border_box_ltr", "1|M,M|(pos=a;w=200;h=400;pt=20;pr=20;pb=20;pl=20;fd=c#0,0,200,400(pos=r;w=50%;h=50%#20,20,80,180))",
    ),
    (
      "percentage_size_based_on_parent_inner_size__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=400;pt=20;pr=20;pb=20;pl=20;fd=c#0,0,200,400(dir=r;pos=r;w=50%;h=50%#100,20,80,180))",
    ),
    (
      "percentage_size_based_on_parent_inner_size__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=400;pt=20;pr=20;pb=20;pl=20;fd=c#0,0,240,440(bs=c;pos=r;w=50%;h=50%#20,20,100,200))",
    ),
    (
      "percentage_size_based_on_parent_inner_size__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=400;pt=20;pr=20;pb=20;pl=20;fd=c#0,0,240,440(dir=r;bs=c;pos=r;w=50%;h=50%#120,20,100,200))",
    ),
    (
      "percentage_size_of_flex_basis__border_box_ltr", "1|M,M|(pos=a;w=100#0,0,100,100(pos=r;fb=50#0,0,50,100(pos=r;w=100%;h=100#0,0,50,100)))",
    ),
    (
      "percentage_size_of_flex_basis__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100#0,0,100,100(dir=r;pos=r;fb=50#50,0,50,100(dir=r;pos=r;w=100%;h=100#0,0,50,100)))",
    ),
    (
      "percentage_size_of_flex_basis__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100#0,0,100,100(bs=c;pos=r;fb=50#0,0,50,100(bs=c;pos=r;w=100%;h=100#0,0,50,100)))",
    ),
    (
      "percentage_size_of_flex_basis__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100#0,0,100,100(dir=r;bs=c;pos=r;fb=50#50,0,50,100(dir=r;bs=c;pos=r;w=100%;h=100#0,0,50,100)))",
    ),
    (
      "percentage_sizes_should_not_prevent_flex_shrinking__border_box_ltr", "1|M,M|(pos=a;w=200;h=200#0,0,200,200(pos=r;w=120%#0,0,200,200(pos=r#0,0,0,200)))",
    ),
    (
      "percentage_sizes_should_not_prevent_flex_shrinking__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=200#0,0,200,200(dir=r;pos=r;w=120%#0,0,200,200(dir=r;pos=r#200,0,0,200)))",
    ),
    (
      "percentage_sizes_should_not_prevent_flex_shrinking__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=200#0,0,200,200(bs=c;pos=r;w=120%#0,0,200,200(bs=c;pos=r#0,0,0,200)))",
    ),
    (
      "percentage_sizes_should_not_prevent_flex_shrinking__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=200#0,0,200,200(dir=r;bs=c;pos=r;w=120%#0,0,200,200(dir=r;bs=c;pos=r#200,0,0,200)))",
    ),
    (
      "percentage_width_height__border_box_ltr", "1|M,M|(pos=a;w=200;h=400#0,0,200,400(pos=r;w=30%;h=30%#0,0,60,120))",
    ),
    (
      "percentage_width_height__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=400#0,0,200,400(dir=r;pos=r;w=30%;h=30%#140,0,60,120))",
    ),
    (
      "percentage_width_height__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=400#0,0,200,400(bs=c;pos=r;w=30%;h=30%#0,0,60,120))",
    ),
    (
      "percentage_width_height__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=400#0,0,200,400(dir=r;bs=c;pos=r;w=30%;h=30%#140,0,60,120))",
    ),
    (
      "percentage_width_height_undefined_parent_size__border_box_ltr", "1|M,M|(pos=a;fd=c#0,0,0,0(pos=r;w=50%;h=50%#0,0,0,0))",
    ),
    (
      "percentage_width_height_undefined_parent_size__border_box_rtl", "1|M,M|(dir=r;pos=a;fd=c#0,0,0,0(dir=r;pos=r;w=50%;h=50%#0,0,0,0))",
    ),
    (
      "percentage_width_height_undefined_parent_size__content_box_ltr", "1|M,M|(bs=c;pos=a;fd=c#0,0,0,0(bs=c;pos=r;w=50%;h=50%#0,0,0,0))",
    ),
    (
      "percentage_width_height_undefined_parent_size__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;fd=c#0,0,0,0(dir=r;bs=c;pos=r;w=50%;h=50%#0,0,0,0))",
    ),
    (
      "position_root_with_rtl_should_position_withoutdirection__border_box_ltr",
      "1|M,M|(pos=a#0,0,52,52(pos=r;w=52;h=52;il=72#72,0,52,52))",
    ),
    (
      "position_root_with_rtl_should_position_withoutdirection__border_box_rtl",
      "1|M,M|(dir=r;pos=a#0,0,52,52(dir=r;pos=r;w=52;h=52;il=72#72,0,52,52))",
    ),
    (
      "position_root_with_rtl_should_position_withoutdirection__content_box_ltr",
      "1|M,M|(bs=c;pos=a#0,0,52,52(bs=c;pos=r;w=52;h=52;il=72#72,0,52,52))",
    ),
    (
      "position_root_with_rtl_should_position_withoutdirection__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a#0,0,52,52(dir=r;bs=c;pos=r;w=52;h=52;il=72#72,0,52,52))",
    ),
    (
      "relative_position_should_not_nudge_siblings__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;fd=c#0,0,100,100(pos=r;h=10;it=15#0,15,100,10)(pos=r;h=10;it=15#0,25,100,10))",
    ),
    (
      "relative_position_should_not_nudge_siblings__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;fd=c#0,0,100,100(dir=r;pos=r;h=10;it=15#0,15,100,10)(dir=r;pos=r;h=10;it=15#0,25,100,10))",
    ),
    (
      "relative_position_should_not_nudge_siblings__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;fd=c#0,0,100,100(bs=c;pos=r;h=10;it=15#0,15,100,10)(bs=c;pos=r;h=10;it=15#0,25,100,10))",
    ),
    (
      "relative_position_should_not_nudge_siblings__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;fd=c#0,0,100,100(dir=r;bs=c;pos=r;h=10;it=15#0,15,100,10)(dir=r;bs=c;pos=r;h=10;it=15#0,25,100,10))",
    ),
    (
      "rounding_flex_basis_flex_grow_row_prime_number_width__border_box_ltr", "1|M,M|(pos=a;w=113;h=100#0,0,113,100(pos=r;fg=1#0,0,23,100)(pos=r;fg=1#23,0,22,100)(pos=r;fg=1#45,0,23,100)(pos=r;fg=1#68,0,22,100)(pos=r;fg=1#90,0,23,100))",
    ),
    (
      "rounding_flex_basis_flex_grow_row_prime_number_width__border_box_rtl", "1|M,M|(dir=r;pos=a;w=113;h=100#0,0,113,100(dir=r;pos=r;fg=1#90,0,23,100)(dir=r;pos=r;fg=1#68,0,22,100)(dir=r;pos=r;fg=1#45,0,23,100)(dir=r;pos=r;fg=1#23,0,22,100)(dir=r;pos=r;fg=1#0,0,23,100))",
    ),
    (
      "rounding_flex_basis_flex_grow_row_prime_number_width__content_box_ltr", "1|M,M|(bs=c;pos=a;w=113;h=100#0,0,113,100(bs=c;pos=r;fg=1#0,0,23,100)(bs=c;pos=r;fg=1#23,0,22,100)(bs=c;pos=r;fg=1#45,0,23,100)(bs=c;pos=r;fg=1#68,0,22,100)(bs=c;pos=r;fg=1#90,0,23,100))",
    ),
    (
      "rounding_flex_basis_flex_grow_row_prime_number_width__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=113;h=100#0,0,113,100(dir=r;bs=c;pos=r;fg=1#90,0,23,100)(dir=r;bs=c;pos=r;fg=1#68,0,22,100)(dir=r;bs=c;pos=r;fg=1#45,0,23,100)(dir=r;bs=c;pos=r;fg=1#23,0,22,100)(dir=r;bs=c;pos=r;fg=1#0,0,23,100))",
    ),
    (
      "rounding_flex_basis_flex_grow_row_width_of_100__border_box_ltr", "1|M,M|(pos=a;w=100;h=100#0,0,100,100(pos=r;fg=1#0,0,33,100)(pos=r;fg=1#33,0,34,100)(pos=r;fg=1#67,0,33,100))",
    ),
    (
      "rounding_flex_basis_flex_grow_row_width_of_100__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=r;fg=1#67,0,33,100)(dir=r;pos=r;fg=1#33,0,34,100)(dir=r;pos=r;fg=1#0,0,33,100))",
    ),
    (
      "rounding_flex_basis_flex_grow_row_width_of_100__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=r;fg=1#0,0,33,100)(bs=c;pos=r;fg=1#33,0,34,100)(bs=c;pos=r;fg=1#67,0,33,100))",
    ),
    (
      "rounding_flex_basis_flex_grow_row_width_of_100__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=r;fg=1#67,0,33,100)(dir=r;bs=c;pos=r;fg=1#33,0,34,100)(dir=r;bs=c;pos=r;fg=1#0,0,33,100))",
    ),
    (
      "rounding_flex_basis_flex_shrink_row__border_box_ltr", "1|M,M|(pos=a;w=101;h=100#0,0,101,100(pos=r;fb=100#0,0,67,100)(pos=r;fb=25#67,0,17,100)(pos=r;fb=25#84,0,17,100))",
    ),
    (
      "rounding_flex_basis_flex_shrink_row__border_box_rtl", "1|M,M|(dir=r;pos=a;w=101;h=100#0,0,101,100(dir=r;pos=r;fb=100#34,0,67,100)(dir=r;pos=r;fb=25#17,0,17,100)(dir=r;pos=r;fb=25#0,0,17,100))",
    ),
    (
      "rounding_flex_basis_flex_shrink_row__content_box_ltr", "1|M,M|(bs=c;pos=a;w=101;h=100#0,0,101,100(bs=c;pos=r;fb=100#0,0,67,100)(bs=c;pos=r;fb=25#67,0,17,100)(bs=c;pos=r;fb=25#84,0,17,100))",
    ),
    (
      "rounding_flex_basis_flex_shrink_row__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=101;h=100#0,0,101,100(dir=r;bs=c;pos=r;fb=100#34,0,67,100)(dir=r;bs=c;pos=r;fb=25#17,0,17,100)(dir=r;bs=c;pos=r;fb=25#0,0,17,100))",
    ),
    (
      "rounding_flex_basis_overrides_main_size__border_box_ltr", "1|M,M|(pos=a;w=100;h=113;fd=c#0,0,100,113(pos=r;h=20;fb=50;fg=1#0,0,100,64)(pos=r;h=10;fg=1#0,64,100,25)(pos=r;h=10;fg=1#0,89,100,24))",
    ),
    (
      "rounding_flex_basis_overrides_main_size__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=113;fd=c#0,0,100,113(dir=r;pos=r;h=20;fb=50;fg=1#0,0,100,64)(dir=r;pos=r;h=10;fg=1#0,64,100,25)(dir=r;pos=r;h=10;fg=1#0,89,100,24))",
    ),
    (
      "rounding_flex_basis_overrides_main_size__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=113;fd=c#0,0,100,113(bs=c;pos=r;h=20;fb=50;fg=1#0,0,100,64)(bs=c;pos=r;h=10;fg=1#0,64,100,25)(bs=c;pos=r;h=10;fg=1#0,89,100,24))",
    ),
    (
      "rounding_flex_basis_overrides_main_size__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=113;fd=c#0,0,100,113(dir=r;bs=c;pos=r;h=20;fb=50;fg=1#0,0,100,64)(dir=r;bs=c;pos=r;h=10;fg=1#0,64,100,25)(dir=r;bs=c;pos=r;h=10;fg=1#0,89,100,24))",
    ),
    (
      "rounding_fractial_input_1__border_box_ltr", "1|M,M|(pos=a;w=100;h=113.4;fd=c#0,0,100,113(pos=r;h=20;fb=50;fg=1#0,0,100,64)(pos=r;h=10;fg=1#0,64,100,25)(pos=r;h=10;fg=1#0,89,100,24))",
    ),
    (
      "rounding_fractial_input_1__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=113.4;fd=c#0,0,100,113(dir=r;pos=r;h=20;fb=50;fg=1#0,0,100,64)(dir=r;pos=r;h=10;fg=1#0,64,100,25)(dir=r;pos=r;h=10;fg=1#0,89,100,24))",
    ),
    (
      "rounding_fractial_input_1__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=113.4;fd=c#0,0,100,113(bs=c;pos=r;h=20;fb=50;fg=1#0,0,100,64)(bs=c;pos=r;h=10;fg=1#0,64,100,25)(bs=c;pos=r;h=10;fg=1#0,89,100,24))",
    ),
    (
      "rounding_fractial_input_1__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=113.4;fd=c#0,0,100,113(dir=r;bs=c;pos=r;h=20;fb=50;fg=1#0,0,100,64)(dir=r;bs=c;pos=r;h=10;fg=1#0,64,100,25)(dir=r;bs=c;pos=r;h=10;fg=1#0,89,100,24))",
    ),
    (
      "rounding_fractial_input_2__border_box_ltr", "1|M,M|(pos=a;w=100;h=113.6;fd=c#0,0,100,114(pos=r;h=20;fb=50;fg=1#0,0,100,65)(pos=r;h=10;fg=1#0,65,100,24)(pos=r;h=10;fg=1#0,89,100,25))",
    ),
    (
      "rounding_fractial_input_2__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=113.6;fd=c#0,0,100,114(dir=r;pos=r;h=20;fb=50;fg=1#0,0,100,65)(dir=r;pos=r;h=10;fg=1#0,65,100,24)(dir=r;pos=r;h=10;fg=1#0,89,100,25))",
    ),
    (
      "rounding_fractial_input_2__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=113.6;fd=c#0,0,100,114(bs=c;pos=r;h=20;fb=50;fg=1#0,0,100,65)(bs=c;pos=r;h=10;fg=1#0,65,100,24)(bs=c;pos=r;h=10;fg=1#0,89,100,25))",
    ),
    (
      "rounding_fractial_input_2__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=113.6;fd=c#0,0,100,114(dir=r;bs=c;pos=r;h=20;fb=50;fg=1#0,0,100,65)(dir=r;bs=c;pos=r;h=10;fg=1#0,65,100,24)(dir=r;bs=c;pos=r;h=10;fg=1#0,89,100,25))",
    ),
    (
      "rounding_fractial_input_3__border_box_ltr", "1|M,M|(pos=a;w=100;h=113.4;fd=c#0,0,100,113(pos=r;h=20;fb=50;fg=1#0,0,100,64)(pos=r;h=10;fg=1#0,64,100,25)(pos=r;h=10;fg=1#0,89,100,24))",
    ),
    (
      "rounding_fractial_input_3__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=113.4;fd=c#0,0,100,113(dir=r;pos=r;h=20;fb=50;fg=1#0,0,100,64)(dir=r;pos=r;h=10;fg=1#0,64,100,25)(dir=r;pos=r;h=10;fg=1#0,89,100,24))",
    ),
    (
      "rounding_fractial_input_3__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=113.4;fd=c#0,0,100,113(bs=c;pos=r;h=20;fb=50;fg=1#0,0,100,64)(bs=c;pos=r;h=10;fg=1#0,64,100,25)(bs=c;pos=r;h=10;fg=1#0,89,100,24))",
    ),
    (
      "rounding_fractial_input_3__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=113.4;fd=c#0,0,100,113(dir=r;bs=c;pos=r;h=20;fb=50;fg=1#0,0,100,64)(dir=r;bs=c;pos=r;h=10;fg=1#0,64,100,25)(dir=r;bs=c;pos=r;h=10;fg=1#0,89,100,24))",
    ),
    (
      "rounding_fractial_input_4__border_box_ltr", "1|M,M|(pos=a;w=100;h=113.4;fd=c#0,0,100,113(pos=r;h=20;fb=50;fg=1#0,0,100,64)(pos=r;h=10;fg=1#0,64,100,25)(pos=r;h=10;fg=1#0,89,100,24))",
    ),
    (
      "rounding_fractial_input_4__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=113.4;fd=c#0,0,100,113(dir=r;pos=r;h=20;fb=50;fg=1#0,0,100,64)(dir=r;pos=r;h=10;fg=1#0,64,100,25)(dir=r;pos=r;h=10;fg=1#0,89,100,24))",
    ),
    (
      "rounding_fractial_input_4__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=113.4;fd=c#0,0,100,113(bs=c;pos=r;h=20;fb=50;fg=1#0,0,100,64)(bs=c;pos=r;h=10;fg=1#0,64,100,25)(bs=c;pos=r;h=10;fg=1#0,89,100,24))",
    ),
    (
      "rounding_fractial_input_4__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=113.4;fd=c#0,0,100,113(dir=r;bs=c;pos=r;h=20;fb=50;fg=1#0,0,100,64)(dir=r;bs=c;pos=r;h=10;fg=1#0,64,100,25)(dir=r;bs=c;pos=r;h=10;fg=1#0,89,100,24))",
    ),
    (
      "rounding_fractial_input_5__border_box_ltr", "1|M,M|(pos=a;w=963.333;h=100;jc=c#0,0,963,100(pos=r;w=100.3;h=100.3#381,0,101,100)(pos=r;w=100.3;h=100.3#482,0,100,100))",
    ),
    (
      "rounding_fractial_input_5__border_box_rtl", "1|M,M|(dir=r;pos=a;w=963.333;h=100;jc=c#0,0,963,100(dir=r;pos=r;w=100.3;h=100.3#482,0,100,100)(dir=r;pos=r;w=100.3;h=100.3#381,0,101,100))",
    ),
    (
      "rounding_fractial_input_5__content_box_ltr", "1|M,M|(bs=c;pos=a;w=963.333;h=100;jc=c#0,0,963,100(bs=c;pos=r;w=100.3;h=100.3#381,0,101,100)(bs=c;pos=r;w=100.3;h=100.3#482,0,100,100))",
    ),
    (
      "rounding_fractial_input_5__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=963.333;h=100;jc=c#0,0,963,100(dir=r;bs=c;pos=r;w=100.3;h=100.3#482,0,100,100)(dir=r;bs=c;pos=r;w=100.3;h=100.3#381,0,101,100))",
    ),
    (
      "rounding_fractial_input_6__border_box_ltr", "1|M,M|(pos=a;w=7#0,0,7,20(pos=r;w=50%;fw=w#0,0,4,20(pos=r;w=2;h=10#0,0,2,10)(pos=r;w=2;h=10#0,10,2,10))(pos=r;w=50%;fw=w#4,0,3,20(pos=r;w=2;h=10#0,0,2,10)(pos=r;w=2;h=10#0,10,2,10)))",
    ),
    (
      "rounding_fractial_input_6__border_box_rtl", "1|M,M|(dir=r;pos=a;w=7#0,0,7,20(dir=r;pos=r;w=50%;fw=w#4,0,3,20(dir=r;pos=r;w=2;h=10#1,0,2,10)(dir=r;pos=r;w=2;h=10#1,10,2,10))(dir=r;pos=r;w=50%;fw=w#0,0,4,20(dir=r;pos=r;w=2;h=10#2,0,2,10)(dir=r;pos=r;w=2;h=10#2,10,2,10)))",
    ),
    (
      "rounding_fractial_input_6__content_box_ltr", "1|M,M|(bs=c;pos=a;w=7#0,0,7,20(bs=c;pos=r;w=50%;fw=w#0,0,4,20(bs=c;pos=r;w=2;h=10#0,0,2,10)(bs=c;pos=r;w=2;h=10#0,10,2,10))(bs=c;pos=r;w=50%;fw=w#4,0,3,20(bs=c;pos=r;w=2;h=10#0,0,2,10)(bs=c;pos=r;w=2;h=10#0,10,2,10)))",
    ),
    (
      "rounding_fractial_input_6__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=7#0,0,7,20(dir=r;bs=c;pos=r;w=50%;fw=w#4,0,3,20(dir=r;bs=c;pos=r;w=2;h=10#1,0,2,10)(dir=r;bs=c;pos=r;w=2;h=10#1,10,2,10))(dir=r;bs=c;pos=r;w=50%;fw=w#0,0,4,20(dir=r;bs=c;pos=r;w=2;h=10#2,0,2,10)(dir=r;bs=c;pos=r;w=2;h=10#2,10,2,10)))",
    ),
    (
      "rounding_fractial_input_7__border_box_ltr", "1|M,M|(pos=a;w=7#0,0,7,20(pos=r;w=25%;fw=w#0,0,2,20(pos=r;w=1;h=10#0,0,1,10)(pos=r;w=1;h=10#0,10,1,10))(pos=r;w=25%;fw=w#2,0,2,20(pos=r;w=1;h=10#0,0,1,10)(pos=r;w=1;h=10#0,10,1,10))(pos=r;w=25%;fw=w#4,0,1,20(pos=r;w=1;h=10#0,0,1,10)(pos=r;w=1;h=10#0,10,1,10))(pos=r;w=25%;fw=w#5,0,2,20(pos=r;w=1;h=10#0,0,1,10)(pos=r;w=1;h=10#0,10,1,10)))",
    ),
    (
      "rounding_fractial_input_7__border_box_rtl", "1|M,M|(dir=r;pos=a;w=7#0,0,7,20(dir=r;pos=r;w=25%;fw=w#5,0,2,20(dir=r;pos=r;w=1;h=10#1,0,1,10)(dir=r;pos=r;w=1;h=10#1,10,1,10))(dir=r;pos=r;w=25%;fw=w#4,0,1,20(dir=r;pos=r;w=1;h=10#0,0,1,10)(dir=r;pos=r;w=1;h=10#0,10,1,10))(dir=r;pos=r;w=25%;fw=w#2,0,2,20(dir=r;pos=r;w=1;h=10#1,0,1,10)(dir=r;pos=r;w=1;h=10#1,10,1,10))(dir=r;pos=r;w=25%;fw=w#0,0,2,20(dir=r;pos=r;w=1;h=10#1,0,1,10)(dir=r;pos=r;w=1;h=10#1,10,1,10)))",
    ),
    (
      "rounding_fractial_input_7__content_box_ltr", "1|M,M|(bs=c;pos=a;w=7#0,0,7,20(bs=c;pos=r;w=25%;fw=w#0,0,2,20(bs=c;pos=r;w=1;h=10#0,0,1,10)(bs=c;pos=r;w=1;h=10#0,10,1,10))(bs=c;pos=r;w=25%;fw=w#2,0,2,20(bs=c;pos=r;w=1;h=10#0,0,1,10)(bs=c;pos=r;w=1;h=10#0,10,1,10))(bs=c;pos=r;w=25%;fw=w#4,0,1,20(bs=c;pos=r;w=1;h=10#0,0,1,10)(bs=c;pos=r;w=1;h=10#0,10,1,10))(bs=c;pos=r;w=25%;fw=w#5,0,2,20(bs=c;pos=r;w=1;h=10#0,0,1,10)(bs=c;pos=r;w=1;h=10#0,10,1,10)))",
    ),
    (
      "rounding_fractial_input_7__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=7#0,0,7,20(dir=r;bs=c;pos=r;w=25%;fw=w#5,0,2,20(dir=r;bs=c;pos=r;w=1;h=10#1,0,1,10)(dir=r;bs=c;pos=r;w=1;h=10#1,10,1,10))(dir=r;bs=c;pos=r;w=25%;fw=w#4,0,1,20(dir=r;bs=c;pos=r;w=1;h=10#0,0,1,10)(dir=r;bs=c;pos=r;w=1;h=10#0,10,1,10))(dir=r;bs=c;pos=r;w=25%;fw=w#2,0,2,20(dir=r;bs=c;pos=r;w=1;h=10#1,0,1,10)(dir=r;bs=c;pos=r;w=1;h=10#1,10,1,10))(dir=r;bs=c;pos=r;w=25%;fw=w#0,0,2,20(dir=r;bs=c;pos=r;w=1;h=10#1,0,1,10)(dir=r;bs=c;pos=r;w=1;h=10#1,10,1,10)))",
    ),
    (
      "rounding_fractial_input_8__border_box_ltr", "1|M,M|(pos=a;w=100;h=200;pt=51.25;pl=20.625#0,0,100,200(pos=r;fd=c#21,51,14,149(pos=r;w=13.9375;h=13.9375#0,0,14,14)(pos=r;w=13.9375;h=13.9375#0,14,14,14)(pos=r;w=13.9375;h=13.9375#0,28,14,14)(pos=r;w=13.9375;h=13.9375#0,42,14,14)(pos=r;w=13.9375;h=13.9375#0,56,14,14)(pos=r;w=13.9375;h=13.9375#0,70,14,14)(pos=r;w=13.9375;h=13.9375#0,84,14,14)(pos=r;w=13.9375;h=13.9375#0,98,14,14)(pos=r;w=13.9375;h=13.9375#0,112,14,14)(pos=r;w=13.9375;h=13.9375#0,126,14,14)))",
    ),
    (
      "rounding_fractial_input_8__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=200;pt=51.25;pl=20.625#0,0,100,200(dir=r;pos=r;fd=c#86,51,14,149(dir=r;pos=r;w=13.9375;h=13.9375#0,0,14,14)(dir=r;pos=r;w=13.9375;h=13.9375#0,14,14,14)(dir=r;pos=r;w=13.9375;h=13.9375#0,28,14,14)(dir=r;pos=r;w=13.9375;h=13.9375#0,42,14,14)(dir=r;pos=r;w=13.9375;h=13.9375#0,56,14,14)(dir=r;pos=r;w=13.9375;h=13.9375#0,70,14,14)(dir=r;pos=r;w=13.9375;h=13.9375#0,84,14,14)(dir=r;pos=r;w=13.9375;h=13.9375#0,98,14,14)(dir=r;pos=r;w=13.9375;h=13.9375#0,112,14,14)(dir=r;pos=r;w=13.9375;h=13.9375#0,126,14,14)))",
    ),
    (
      "rounding_fractial_input_8__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=200;pt=51.25;pl=20.625#0,0,121,251(bs=c;pos=r;fd=c#21,51,14,200(bs=c;pos=r;w=13.9375;h=13.9375#0,0,14,14)(bs=c;pos=r;w=13.9375;h=13.9375#0,14,14,14)(bs=c;pos=r;w=13.9375;h=13.9375#0,28,14,14)(bs=c;pos=r;w=13.9375;h=13.9375#0,42,14,14)(bs=c;pos=r;w=13.9375;h=13.9375#0,56,14,14)(bs=c;pos=r;w=13.9375;h=13.9375#0,70,14,14)(bs=c;pos=r;w=13.9375;h=13.9375#0,84,14,14)(bs=c;pos=r;w=13.9375;h=13.9375#0,98,14,14)(bs=c;pos=r;w=13.9375;h=13.9375#0,112,14,14)(bs=c;pos=r;w=13.9375;h=13.9375#0,126,14,14)))",
    ),
    (
      "rounding_fractial_input_8__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=200;pt=51.25;pl=20.625#0,0,121,251(dir=r;bs=c;pos=r;fd=c#107,51,14,200(dir=r;bs=c;pos=r;w=13.9375;h=13.9375#0,0,14,14)(dir=r;bs=c;pos=r;w=13.9375;h=13.9375#0,14,14,14)(dir=r;bs=c;pos=r;w=13.9375;h=13.9375#0,28,14,14)(dir=r;bs=c;pos=r;w=13.9375;h=13.9375#0,42,14,14)(dir=r;bs=c;pos=r;w=13.9375;h=13.9375#0,56,14,14)(dir=r;bs=c;pos=r;w=13.9375;h=13.9375#0,70,14,14)(dir=r;bs=c;pos=r;w=13.9375;h=13.9375#0,84,14,14)(dir=r;bs=c;pos=r;w=13.9375;h=13.9375#0,98,14,14)(dir=r;bs=c;pos=r;w=13.9375;h=13.9375#0,112,14,14)(dir=r;bs=c;pos=r;w=13.9375;h=13.9375#0,126,14,14)))",
    ),
    (
      "rounding_inner_node_controversy_combined__border_box_ltr", "1|M,M|(pos=a;w=640;h=320#0,0,640,320(pos=r;h=100%;fg=1#0,0,213,320)(pos=r;h=100%;fd=c;fg=1#213,0,214,320(pos=r;w=100%;fg=1#0,0,214,107)(pos=r;w=100%;fd=c;fg=1#0,107,214,106(pos=r;w=100%;fg=1#0,0,214,106))(pos=r;w=100%;fg=1#0,213,214,107))(pos=r;h=100%;fg=1#427,0,213,320))",
    ),
    (
      "rounding_inner_node_controversy_combined__border_box_rtl", "1|M,M|(dir=r;pos=a;w=640;h=320#0,0,640,320(dir=r;pos=r;h=100%;fg=1#427,0,213,320)(dir=r;pos=r;h=100%;fd=c;fg=1#213,0,214,320(dir=r;pos=r;w=100%;fg=1#0,0,214,107)(dir=r;pos=r;w=100%;fd=c;fg=1#0,107,214,106(dir=r;pos=r;w=100%;fg=1#0,0,214,106))(dir=r;pos=r;w=100%;fg=1#0,213,214,107))(dir=r;pos=r;h=100%;fg=1#0,0,213,320))",
    ),
    (
      "rounding_inner_node_controversy_combined__content_box_ltr", "1|M,M|(bs=c;pos=a;w=640;h=320#0,0,640,320(bs=c;pos=r;h=100%;fg=1#0,0,213,320)(bs=c;pos=r;h=100%;fd=c;fg=1#213,0,214,320(bs=c;pos=r;w=100%;fg=1#0,0,214,107)(bs=c;pos=r;w=100%;fd=c;fg=1#0,107,214,106(bs=c;pos=r;w=100%;fg=1#0,0,214,106))(bs=c;pos=r;w=100%;fg=1#0,213,214,107))(bs=c;pos=r;h=100%;fg=1#427,0,213,320))",
    ),
    (
      "rounding_inner_node_controversy_combined__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=640;h=320#0,0,640,320(dir=r;bs=c;pos=r;h=100%;fg=1#427,0,213,320)(dir=r;bs=c;pos=r;h=100%;fd=c;fg=1#213,0,214,320(dir=r;bs=c;pos=r;w=100%;fg=1#0,0,214,107)(dir=r;bs=c;pos=r;w=100%;fd=c;fg=1#0,107,214,106(dir=r;bs=c;pos=r;w=100%;fg=1#0,0,214,106))(dir=r;bs=c;pos=r;w=100%;fg=1#0,213,214,107))(dir=r;bs=c;pos=r;h=100%;fg=1#0,0,213,320))",
    ),
    (
      "rounding_inner_node_controversy_horizontal__border_box_ltr", "1|M,M|(pos=a;w=320#0,0,320,10(pos=r;h=10;fg=1#0,0,107,10)(pos=r;h=10;fd=c;fg=1#107,0,106,10(pos=r;h=10;fg=1#0,0,106,10))(pos=r;h=10;fg=1#213,0,107,10))",
    ),
    (
      "rounding_inner_node_controversy_horizontal__border_box_rtl", "1|M,M|(dir=r;pos=a;w=320#0,0,320,10(dir=r;pos=r;h=10;fg=1#213,0,107,10)(dir=r;pos=r;h=10;fd=c;fg=1#107,0,106,10(dir=r;pos=r;h=10;fg=1#0,0,106,10))(dir=r;pos=r;h=10;fg=1#0,0,107,10))",
    ),
    (
      "rounding_inner_node_controversy_horizontal__content_box_ltr", "1|M,M|(bs=c;pos=a;w=320#0,0,320,10(bs=c;pos=r;h=10;fg=1#0,0,107,10)(bs=c;pos=r;h=10;fd=c;fg=1#107,0,106,10(bs=c;pos=r;h=10;fg=1#0,0,106,10))(bs=c;pos=r;h=10;fg=1#213,0,107,10))",
    ),
    (
      "rounding_inner_node_controversy_horizontal__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=320#0,0,320,10(dir=r;bs=c;pos=r;h=10;fg=1#213,0,107,10)(dir=r;bs=c;pos=r;h=10;fd=c;fg=1#107,0,106,10(dir=r;bs=c;pos=r;h=10;fg=1#0,0,106,10))(dir=r;bs=c;pos=r;h=10;fg=1#0,0,107,10))",
    ),
    (
      "rounding_inner_node_controversy_vertical__border_box_ltr", "1|M,M|(pos=a;h=320;fd=c#0,0,10,320(pos=r;w=10;fg=1#0,0,10,107)(pos=r;w=10;fd=c;fg=1#0,107,10,106(pos=r;w=10;fg=1#0,0,10,106))(pos=r;w=10;fg=1#0,213,10,107))",
    ),
    (
      "rounding_inner_node_controversy_vertical__border_box_rtl", "1|M,M|(dir=r;pos=a;h=320;fd=c#0,0,10,320(dir=r;pos=r;w=10;fg=1#0,0,10,107)(dir=r;pos=r;w=10;fd=c;fg=1#0,107,10,106(dir=r;pos=r;w=10;fg=1#0,0,10,106))(dir=r;pos=r;w=10;fg=1#0,213,10,107))",
    ),
    (
      "rounding_inner_node_controversy_vertical__content_box_ltr", "1|M,M|(bs=c;pos=a;h=320;fd=c#0,0,10,320(bs=c;pos=r;w=10;fg=1#0,0,10,107)(bs=c;pos=r;w=10;fd=c;fg=1#0,107,10,106(bs=c;pos=r;w=10;fg=1#0,0,10,106))(bs=c;pos=r;w=10;fg=1#0,213,10,107))",
    ),
    (
      "rounding_inner_node_controversy_vertical__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;h=320;fd=c#0,0,10,320(dir=r;bs=c;pos=r;w=10;fg=1#0,0,10,107)(dir=r;bs=c;pos=r;w=10;fd=c;fg=1#0,107,10,106(dir=r;bs=c;pos=r;w=10;fg=1#0,0,10,106))(dir=r;bs=c;pos=r;w=10;fg=1#0,213,10,107))",
    ),
    (
      "rounding_total_fractial__border_box_ltr", "1|M,M|(pos=a;w=87.4;h=113.4;fd=c#0,0,87,113(pos=r;h=20.3;fb=50.3;fg=0.7#0,0,87,59)(pos=r;h=10;fg=1.6#0,59,87,30)(pos=r;h=10.7;fg=1.1#0,89,87,24))",
    ),
    (
      "rounding_total_fractial__border_box_rtl", "1|M,M|(dir=r;pos=a;w=87.4;h=113.4;fd=c#0,0,87,113(dir=r;pos=r;h=20.3;fb=50.3;fg=0.7#0,0,87,59)(dir=r;pos=r;h=10;fg=1.6#0,59,87,30)(dir=r;pos=r;h=10.7;fg=1.1#0,89,87,24))",
    ),
    (
      "rounding_total_fractial__content_box_ltr", "1|M,M|(bs=c;pos=a;w=87.4;h=113.4;fd=c#0,0,87,113(bs=c;pos=r;h=20.3;fb=50.3;fg=0.7#0,0,87,59)(bs=c;pos=r;h=10;fg=1.6#0,59,87,30)(bs=c;pos=r;h=10.7;fg=1.1#0,89,87,24))",
    ),
    (
      "rounding_total_fractial__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=87.4;h=113.4;fd=c#0,0,87,113(dir=r;bs=c;pos=r;h=20.3;fb=50.3;fg=0.7#0,0,87,59)(dir=r;bs=c;pos=r;h=10;fg=1.6#0,59,87,30)(dir=r;bs=c;pos=r;h=10.7;fg=1.1#0,89,87,24))",
    ),
    (
      "rounding_total_fractial_nested__border_box_ltr", "1|M,M|(pos=a;w=87.4;h=113.4;fd=c#0,0,87,113(pos=r;h=20.3;fb=50.3;fd=c;fg=0.7#0,0,87,59(pos=r;h=9.9;fb=0.3;ib=13.3;fg=1#0,-13,87,12)(pos=r;h=1.1;fb=0.3;it=13.3;fg=4#0,25,87,47))(pos=r;h=10;fg=1.6#0,59,87,30)(pos=r;h=10.7;fg=1.1#0,89,87,24))",
    ),
    (
      "rounding_total_fractial_nested__border_box_rtl", "1|M,M|(dir=r;pos=a;w=87.4;h=113.4;fd=c#0,0,87,113(dir=r;pos=r;h=20.3;fb=50.3;fd=c;fg=0.7#0,0,87,59(dir=r;pos=r;h=9.9;fb=0.3;ib=13.3;fg=1#0,-13,87,12)(dir=r;pos=r;h=1.1;fb=0.3;it=13.3;fg=4#0,25,87,47))(dir=r;pos=r;h=10;fg=1.6#0,59,87,30)(dir=r;pos=r;h=10.7;fg=1.1#0,89,87,24))",
    ),
    (
      "rounding_total_fractial_nested__content_box_ltr", "1|M,M|(bs=c;pos=a;w=87.4;h=113.4;fd=c#0,0,87,113(bs=c;pos=r;h=20.3;fb=50.3;fd=c;fg=0.7#0,0,87,59(bs=c;pos=r;h=9.9;fb=0.3;ib=13.3;fg=1#0,-13,87,12)(bs=c;pos=r;h=1.1;fb=0.3;it=13.3;fg=4#0,25,87,47))(bs=c;pos=r;h=10;fg=1.6#0,59,87,30)(bs=c;pos=r;h=10.7;fg=1.1#0,89,87,24))",
    ),
    (
      "rounding_total_fractial_nested__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=87.4;h=113.4;fd=c#0,0,87,113(dir=r;bs=c;pos=r;h=20.3;fb=50.3;fd=c;fg=0.7#0,0,87,59(dir=r;bs=c;pos=r;h=9.9;fb=0.3;ib=13.3;fg=1#0,-13,87,12)(dir=r;bs=c;pos=r;h=1.1;fb=0.3;it=13.3;fg=4#0,25,87,47))(dir=r;bs=c;pos=r;h=10;fg=1.6#0,59,87,30)(dir=r;bs=c;pos=r;h=10.7;fg=1.1#0,89,87,24))",
    ),
    (
      "scroll_size__border_box_ltr", "1|M,M|(ox=s;oy=s;sb=15;pos=a;w=50;h=50;ai=s;jc=s#0,0,50,50,65,65(pos=r;w=100;h=100;fs=0#0,0,100,100))",
    ),
    (
      "scroll_size__border_box_rtl", "1|M,M|(dir=r;ox=s;oy=s;sb=15;pos=a;w=50;h=50;ai=s;jc=s#0,0,50,50,65,65(dir=r;pos=r;w=100;h=100;fs=0#-50,0,100,100))",
    ),
    (
      "scroll_size__content_box_ltr", "1|M,M|(bs=c;ox=s;oy=s;sb=15;pos=a;w=50;h=50;ai=s;jc=s#0,0,50,50,65,65(bs=c;pos=r;w=100;h=100;fs=0#0,0,100,100))",
    ),
    (
      "scroll_size__content_box_rtl", "1|M,M|(dir=r;bs=c;ox=s;oy=s;sb=15;pos=a;w=50;h=50;ai=s;jc=s#0,0,50,50,65,65(dir=r;bs=c;pos=r;w=100;h=100;fs=0#-50,0,100,100))",
    ),
    (
      "simple_child__border_box_ltr", "1|M,M|(pos=a;w=100;h=100#0,0,100,100(pos=r;w=100%;h=100%#0,0,100,100(pos=r;w=10;h=10#0,0,10,10(pos=r;w=10;h=10#0,0,10,10))(pos=r#10,0,20,100(pos=r;w=10;h=10;as=c#0,45,10,10)(pos=r;w=10;h=10;as=c#10,45,10,10))))",
    ),
    (
      "simple_child__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100#0,0,100,100(dir=r;pos=r;w=100%;h=100%#0,0,100,100(dir=r;pos=r;w=10;h=10#90,0,10,10(dir=r;pos=r;w=10;h=10#0,0,10,10))(dir=r;pos=r#70,0,20,100(dir=r;pos=r;w=10;h=10;as=c#10,45,10,10)(dir=r;pos=r;w=10;h=10;as=c#0,45,10,10))))",
    ),
    (
      "simple_child__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100#0,0,100,100(bs=c;pos=r;w=100%;h=100%#0,0,100,100(bs=c;pos=r;w=10;h=10#0,0,10,10(bs=c;pos=r;w=10;h=10#0,0,10,10))(bs=c;pos=r#10,0,20,100(bs=c;pos=r;w=10;h=10;as=c#0,45,10,10)(bs=c;pos=r;w=10;h=10;as=c#10,45,10,10))))",
    ),
    (
      "simple_child__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100#0,0,100,100(dir=r;bs=c;pos=r;w=100%;h=100%#0,0,100,100(dir=r;bs=c;pos=r;w=10;h=10#90,0,10,10(dir=r;bs=c;pos=r;w=10;h=10#0,0,10,10))(dir=r;bs=c;pos=r#70,0,20,100(dir=r;bs=c;pos=r;w=10;h=10;as=c#10,45,10,10)(dir=r;bs=c;pos=r;w=10;h=10;as=c#0,45,10,10))))",
    ),
    (
      "single_flex_child_after_absolute_child__border_box_ltr", "1|M,M|(pos=a;w=428;h=845;fd=c#0,0,428,845(pos=a;w=100%;h=100%#0,0,428,845)(pos=r;fg=1#0,0,428,671)(pos=r;fb=174;fs=0#0,671,428,174))",
    ),
    (
      "single_flex_child_after_absolute_child__border_box_rtl", "1|M,M|(dir=r;pos=a;w=428;h=845;fd=c#0,0,428,845(dir=r;pos=a;w=100%;h=100%#0,0,428,845)(dir=r;pos=r;fg=1#0,0,428,671)(dir=r;pos=r;fb=174;fs=0#0,671,428,174))",
    ),
    (
      "single_flex_child_after_absolute_child__content_box_ltr", "1|M,M|(bs=c;pos=a;w=428;h=845;fd=c#0,0,428,845(bs=c;pos=a;w=100%;h=100%#0,0,428,845)(bs=c;pos=r;fg=1#0,0,428,671)(bs=c;pos=r;fb=174;fs=0#0,671,428,174))",
    ),
    (
      "single_flex_child_after_absolute_child__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=428;h=845;fd=c#0,0,428,845(dir=r;bs=c;pos=a;w=100%;h=100%#0,0,428,845)(dir=r;bs=c;pos=r;fg=1#0,0,428,671)(dir=r;bs=c;pos=r;fb=174;fs=0#0,671,428,174))",
    ),
    (
      "size_defined_by_child__border_box_ltr", "1|M,M|(pos=a#0,0,100,100(pos=r;w=100;h=100#0,0,100,100))",
    ),
    (
      "size_defined_by_child__border_box_rtl", "1|M,M|(dir=r;pos=a#0,0,100,100(dir=r;pos=r;w=100;h=100#0,0,100,100))",
    ),
    (
      "size_defined_by_child__content_box_ltr", "1|M,M|(bs=c;pos=a#0,0,100,100(bs=c;pos=r;w=100;h=100#0,0,100,100))",
    ),
    (
      "size_defined_by_child__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a#0,0,100,100(dir=r;bs=c;pos=r;w=100;h=100#0,0,100,100))",
    ),
    (
      "size_defined_by_child_with_border__border_box_ltr", "1|M,M|(pos=a;bt=10;br=10;bb=10;bl=10#0,0,30,30(pos=r;w=10;h=10#10,10,10,10))",
    ),
    (
      "size_defined_by_child_with_border__border_box_rtl", "1|M,M|(dir=r;pos=a;bt=10;br=10;bb=10;bl=10#0,0,30,30(dir=r;pos=r;w=10;h=10#10,10,10,10))",
    ),
    (
      "size_defined_by_child_with_border__content_box_ltr", "1|M,M|(bs=c;pos=a;bt=10;br=10;bb=10;bl=10#0,0,30,30(bs=c;pos=r;w=10;h=10#10,10,10,10))",
    ),
    (
      "size_defined_by_child_with_border__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;bt=10;br=10;bb=10;bl=10#0,0,30,30(dir=r;bs=c;pos=r;w=10;h=10#10,10,10,10))",
    ),
    (
      "size_defined_by_child_with_padding__border_box_ltr", "1|M,M|(pos=a;pt=10;pr=10;pb=10;pl=10#0,0,30,30(pos=r;w=10;h=10#10,10,10,10))",
    ),
    (
      "size_defined_by_child_with_padding__border_box_rtl", "1|M,M|(dir=r;pos=a;pt=10;pr=10;pb=10;pl=10#0,0,30,30(dir=r;pos=r;w=10;h=10#10,10,10,10))",
    ),
    (
      "size_defined_by_child_with_padding__content_box_ltr", "1|M,M|(bs=c;pos=a;pt=10;pr=10;pb=10;pl=10#0,0,30,30(bs=c;pos=r;w=10;h=10#10,10,10,10))",
    ),
    (
      "size_defined_by_child_with_padding__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;pt=10;pr=10;pb=10;pl=10#0,0,30,30(dir=r;bs=c;pos=r;w=10;h=10#10,10,10,10))",
    ),
    (
      "size_defined_by_grand_child__border_box_ltr", "1|M,M|(pos=a#0,0,100,100(pos=r#0,0,100,100(pos=r;w=100;h=100#0,0,100,100)))",
    ),
    (
      "size_defined_by_grand_child__border_box_rtl", "1|M,M|(dir=r;pos=a#0,0,100,100(dir=r;pos=r#0,0,100,100(dir=r;pos=r;w=100;h=100#0,0,100,100)))",
    ),
    (
      "size_defined_by_grand_child__content_box_ltr", "1|M,M|(bs=c;pos=a#0,0,100,100(bs=c;pos=r#0,0,100,100(bs=c;pos=r;w=100;h=100#0,0,100,100)))",
    ),
    (
      "size_defined_by_grand_child__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a#0,0,100,100(dir=r;bs=c;pos=r#0,0,100,100(dir=r;bs=c;pos=r;w=100;h=100#0,0,100,100)))",
    ),
    (
      "taffy_issue_1151_negative_margin__border_box_ltr", "1|M,M|(pos=a;ai=fs;fd=c#0,0,100,55(pos=r;w=100;fd=c;fs=0#0,0,100,25(pos=r;w=20;h=10;mb=-0.5;fs=0#0,0,20,10)(pos=r;w=20;h=20;mt=-5;fs=0#0,5,20,20))(pos=r;fs=0#0,25,25,20(pos=r;w=10;h=20;mr=-0.5;fs=0#0,0,10,20)(pos=r;w=20;h=20;ml=-5;fs=0#5,0,20,20))(pos=r;fs=0#0,45,35,10(pos=r;ml=-5;fg=1;fs=0;tx=4#-5,0,40,10))(pos=r;w=mx;fw=w;fs=0#0,55,100,0(pos=r;w=100#0,0,100,0)(pos=r;w=0;ml=-10#90,0,0,0)))",
    ),
    (
      "taffy_issue_1151_negative_margin__border_box_rtl", "1|M,M|(dir=r;pos=a;ai=fs;fd=c#0,0,100,55(dir=r;pos=r;w=100;fd=c;fs=0#0,0,100,25(dir=r;pos=r;w=20;h=10;mb=-0.5;fs=0#80,0,20,10)(dir=r;pos=r;w=20;h=20;mt=-5;fs=0#80,5,20,20))(dir=r;pos=r;fs=0#76,25,24,20(dir=r;pos=r;w=10;h=20;mr=-0.5;fs=0#15,0,10,20)(dir=r;pos=r;w=20;h=20;ml=-5;fs=0#-5,0,20,20))(dir=r;pos=r;fs=0#65,45,35,10(dir=r;pos=r;ml=-5;fg=1;fs=0;tx=4#-5,0,40,10))(dir=r;pos=r;w=mx;fw=w;fs=0#0,55,100,0(dir=r;pos=r;w=100#0,0,100,0)(dir=r;pos=r;w=0;ml=-10#0,0,0,0)))",
    ),
    (
      "taffy_issue_1151_negative_margin__content_box_ltr", "1|M,M|(bs=c;pos=a;ai=fs;fd=c#0,0,100,55(bs=c;pos=r;w=100;fd=c;fs=0#0,0,100,25(bs=c;pos=r;w=20;h=10;mb=-0.5;fs=0#0,0,20,10)(bs=c;pos=r;w=20;h=20;mt=-5;fs=0#0,5,20,20))(bs=c;pos=r;fs=0#0,25,25,20(bs=c;pos=r;w=10;h=20;mr=-0.5;fs=0#0,0,10,20)(bs=c;pos=r;w=20;h=20;ml=-5;fs=0#5,0,20,20))(bs=c;pos=r;fs=0#0,45,35,10(bs=c;pos=r;ml=-5;fg=1;fs=0;tx=4#-5,0,40,10))(bs=c;pos=r;w=mx;fw=w;fs=0#0,55,100,0(bs=c;pos=r;w=100#0,0,100,0)(bs=c;pos=r;w=0;ml=-10#90,0,0,0)))",
    ),
    (
      "taffy_issue_1151_negative_margin__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;ai=fs;fd=c#0,0,100,55(dir=r;bs=c;pos=r;w=100;fd=c;fs=0#0,0,100,25(dir=r;bs=c;pos=r;w=20;h=10;mb=-0.5;fs=0#80,0,20,10)(dir=r;bs=c;pos=r;w=20;h=20;mt=-5;fs=0#80,5,20,20))(dir=r;bs=c;pos=r;fs=0#76,25,24,20(dir=r;bs=c;pos=r;w=10;h=20;mr=-0.5;fs=0#15,0,10,20)(dir=r;bs=c;pos=r;w=20;h=20;ml=-5;fs=0#-5,0,20,20))(dir=r;bs=c;pos=r;fs=0#65,45,35,10(dir=r;bs=c;pos=r;ml=-5;fg=1;fs=0;tx=4#-5,0,40,10))(dir=r;bs=c;pos=r;w=mx;fw=w;fs=0#0,55,100,0(dir=r;bs=c;pos=r;w=100#0,0,100,0)(dir=r;bs=c;pos=r;w=0;ml=-10#0,0,0,0)))",
    ),
    (
      "taffy_issue_696__border_box_ltr", "1|M,M|(pos=a;w=200;fd=c#0,0,200,100(ox=h;oy=h;sb=15;pos=r;fb=0;mh=100;pt=20;pr=20;pb=20;pl=20;fd=c#0,0,200,100,0,140(pos=r;h=200;fs=0#20,20,160,200)))",
    ),
    (
      "taffy_issue_696__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;fd=c#0,0,200,100(dir=r;ox=h;oy=h;sb=15;pos=r;fb=0;mh=100;pt=20;pr=20;pb=20;pl=20;fd=c#0,0,200,100,0,140(dir=r;pos=r;h=200;fs=0#20,20,160,200)))",
    ),
    (
      "taffy_issue_696__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;fd=c#0,0,200,140(bs=c;ox=h;oy=h;sb=15;pos=r;fb=0;mh=100;pt=20;pr=20;pb=20;pl=20;fd=c#0,0,200,140,0,100(bs=c;pos=r;h=200;fs=0#20,20,160,200)))",
    ),
    (
      "taffy_issue_696__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;fd=c#0,0,200,140(dir=r;bs=c;ox=h;oy=h;sb=15;pos=r;fb=0;mh=100;pt=20;pr=20;pb=20;pl=20;fd=c#0,0,200,140,0,100(dir=r;bs=c;pos=r;h=200;fs=0#20,20,160,200)))",
    ),
    (
      "taffy_issue_696_flex_basis_20__border_box_ltr", "1|M,M|(pos=a;w=200;fd=c#0,0,200,100(ox=h;oy=h;sb=15;pos=r;fb=20;mh=100;pt=20;pr=20;pb=20;pl=20;fd=c#0,0,200,100,0,140(pos=r;h=200;fs=0#20,20,160,200)))",
    ),
    (
      "taffy_issue_696_flex_basis_20__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;fd=c#0,0,200,100(dir=r;ox=h;oy=h;sb=15;pos=r;fb=20;mh=100;pt=20;pr=20;pb=20;pl=20;fd=c#0,0,200,100,0,140(dir=r;pos=r;h=200;fs=0#20,20,160,200)))",
    ),
    (
      "taffy_issue_696_flex_basis_20__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;fd=c#0,0,200,140(bs=c;ox=h;oy=h;sb=15;pos=r;fb=20;mh=100;pt=20;pr=20;pb=20;pl=20;fd=c#0,0,200,140,0,100(bs=c;pos=r;h=200;fs=0#20,20,160,200)))",
    ),
    (
      "taffy_issue_696_flex_basis_20__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;fd=c#0,0,200,140(dir=r;bs=c;ox=h;oy=h;sb=15;pos=r;fb=20;mh=100;pt=20;pr=20;pb=20;pl=20;fd=c#0,0,200,140,0,100(dir=r;bs=c;pos=r;h=200;fs=0#20,20,160,200)))",
    ),
    (
      "taffy_issue_696_min_height__border_box_ltr", "1|M,M|(pos=a;w=200;fd=c#0,0,200,100(pos=r;fb=0;mh=100;pt=20;pr=20;pb=20;pl=20;fd=c#0,0,200,100(pos=r;h=200;fs=0#20,20,160,200)))",
    ),
    (
      "taffy_issue_696_min_height__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;fd=c#0,0,200,100(dir=r;pos=r;fb=0;mh=100;pt=20;pr=20;pb=20;pl=20;fd=c#0,0,200,100(dir=r;pos=r;h=200;fs=0#20,20,160,200)))",
    ),
    (
      "taffy_issue_696_min_height__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;fd=c#0,0,200,140(bs=c;pos=r;fb=0;mh=100;pt=20;pr=20;pb=20;pl=20;fd=c#0,0,200,140(bs=c;pos=r;h=200;fs=0#20,20,160,200)))",
    ),
    (
      "taffy_issue_696_min_height__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;fd=c#0,0,200,140(dir=r;bs=c;pos=r;fb=0;mh=100;pt=20;pr=20;pb=20;pl=20;fd=c#0,0,200,140(dir=r;bs=c;pos=r;h=200;fs=0#20,20,160,200)))",
    ),
    (
      "taffy_issue_696_no_flex_basis__border_box_ltr", "1|M,M|(pos=a;w=200;fd=c#0,0,200,240(ox=h;oy=h;sb=15;pos=r;mh=100;pt=20;pr=20;pb=20;pl=20;fd=c#0,0,200,240,0,0(pos=r;h=200;fs=0#20,20,160,200)))",
    ),
    (
      "taffy_issue_696_no_flex_basis__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;fd=c#0,0,200,240(dir=r;ox=h;oy=h;sb=15;pos=r;mh=100;pt=20;pr=20;pb=20;pl=20;fd=c#0,0,200,240,0,0(dir=r;pos=r;h=200;fs=0#20,20,160,200)))",
    ),
    (
      "taffy_issue_696_no_flex_basis__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;fd=c#0,0,200,240(bs=c;ox=h;oy=h;sb=15;pos=r;mh=100;pt=20;pr=20;pb=20;pl=20;fd=c#0,0,200,240,0,0(bs=c;pos=r;h=200;fs=0#20,20,160,200)))",
    ),
    (
      "taffy_issue_696_no_flex_basis__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;fd=c#0,0,200,240(dir=r;bs=c;ox=h;oy=h;sb=15;pos=r;mh=100;pt=20;pr=20;pb=20;pl=20;fd=c#0,0,200,240,0,0(dir=r;bs=c;pos=r;h=200;fs=0#20,20,160,200)))",
    ),
    (
      "taffy_issue_696_overflow_hidden__border_box_ltr", "1|M,M|(pos=a;w=200;fd=c#0,0,200,40(ox=h;oy=h;sb=15;pos=r;fb=0;pt=20;pr=20;pb=20;pl=20;fd=c#0,0,200,40,0,200(pos=r;h=200;fs=0#20,20,160,200)))",
    ),
    (
      "taffy_issue_696_overflow_hidden__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;fd=c#0,0,200,40(dir=r;ox=h;oy=h;sb=15;pos=r;fb=0;pt=20;pr=20;pb=20;pl=20;fd=c#0,0,200,40,0,200(dir=r;pos=r;h=200;fs=0#20,20,160,200)))",
    ),
    (
      "taffy_issue_696_overflow_hidden__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;fd=c#0,0,200,40(bs=c;ox=h;oy=h;sb=15;pos=r;fb=0;pt=20;pr=20;pb=20;pl=20;fd=c#0,0,200,40,0,200(bs=c;pos=r;h=200;fs=0#20,20,160,200)))",
    ),
    (
      "taffy_issue_696_overflow_hidden__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;fd=c#0,0,200,40(dir=r;bs=c;ox=h;oy=h;sb=15;pos=r;fb=0;pt=20;pr=20;pb=20;pl=20;fd=c#0,0,200,40,0,200(dir=r;bs=c;pos=r;h=200;fs=0#20,20,160,200)))",
    ),
    (
      "taffy_issue_937_column_gap_margin_auto_3_items_no_flex_grow__border_box_ltr",
      "1|M,M|(pos=a;w=200;h=200;cg=10;rg=10;fd=c#0,0,200,200(pos=r;w=50;h=50;mb=a#0,0,50,50)(pos=r;w=50;h=50#0,90,50,50)(pos=r;w=50;h=50#0,150,50,50))",
    ),
    (
      "taffy_issue_937_column_gap_margin_auto_3_items_no_flex_grow__border_box_rtl",
      "1|M,M|(dir=r;pos=a;w=200;h=200;cg=10;rg=10;fd=c#0,0,200,200(dir=r;pos=r;w=50;h=50;mb=a#150,0,50,50)(dir=r;pos=r;w=50;h=50#150,90,50,50)(dir=r;pos=r;w=50;h=50#150,150,50,50))",
    ),
    (
      "taffy_issue_937_column_gap_margin_auto_3_items_no_flex_grow__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=200;h=200;cg=10;rg=10;fd=c#0,0,200,200(bs=c;pos=r;w=50;h=50;mb=a#0,0,50,50)(bs=c;pos=r;w=50;h=50#0,90,50,50)(bs=c;pos=r;w=50;h=50#0,150,50,50))",
    ),
    (
      "taffy_issue_937_column_gap_margin_auto_3_items_no_flex_grow__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=200;h=200;cg=10;rg=10;fd=c#0,0,200,200(dir=r;bs=c;pos=r;w=50;h=50;mb=a#150,0,50,50)(dir=r;bs=c;pos=r;w=50;h=50#150,90,50,50)(dir=r;bs=c;pos=r;w=50;h=50#150,150,50,50))",
    ),
    (
      "taffy_issue_937_column_gap_margin_auto_5_items__border_box_ltr", "1|M,M|(pos=a;w=200;h=200;cg=10;rg=10;fd=c#0,0,200,200(pos=r;w=50;h=50;mb=a#0,0,50,32)(pos=r;w=50;h=50#0,42,50,32)(pos=r;w=50;h=50#0,84,50,32)(pos=r;w=50;h=50#0,126,50,32)(pos=r;w=50;h=50#0,168,50,32))",
    ),
    (
      "taffy_issue_937_column_gap_margin_auto_5_items__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=200;cg=10;rg=10;fd=c#0,0,200,200(dir=r;pos=r;w=50;h=50;mb=a#150,0,50,32)(dir=r;pos=r;w=50;h=50#150,42,50,32)(dir=r;pos=r;w=50;h=50#150,84,50,32)(dir=r;pos=r;w=50;h=50#150,126,50,32)(dir=r;pos=r;w=50;h=50#150,168,50,32))",
    ),
    (
      "taffy_issue_937_column_gap_margin_auto_5_items__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=200;cg=10;rg=10;fd=c#0,0,200,200(bs=c;pos=r;w=50;h=50;mb=a#0,0,50,32)(bs=c;pos=r;w=50;h=50#0,42,50,32)(bs=c;pos=r;w=50;h=50#0,84,50,32)(bs=c;pos=r;w=50;h=50#0,126,50,32)(bs=c;pos=r;w=50;h=50#0,168,50,32))",
    ),
    (
      "taffy_issue_937_column_gap_margin_auto_5_items__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=200;cg=10;rg=10;fd=c#0,0,200,200(dir=r;bs=c;pos=r;w=50;h=50;mb=a#150,0,50,32)(dir=r;bs=c;pos=r;w=50;h=50#150,42,50,32)(dir=r;bs=c;pos=r;w=50;h=50#150,84,50,32)(dir=r;bs=c;pos=r;w=50;h=50#150,126,50,32)(dir=r;bs=c;pos=r;w=50;h=50#150,168,50,32))",
    ),
    (
      "taffy_issue_937_column_gap_margin_auto__border_box_ltr", "1|M,M|(pos=a;w=200;h=200;cg=10;rg=10;fd=c#0,0,200,200(pos=r;w=50;h=50;mb=a#0,0,50,50)(pos=r;w=50;h=50#0,150,50,50))",
    ),
    (
      "taffy_issue_937_column_gap_margin_auto__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=200;cg=10;rg=10;fd=c#0,0,200,200(dir=r;pos=r;w=50;h=50;mb=a#150,0,50,50)(dir=r;pos=r;w=50;h=50#150,150,50,50))",
    ),
    (
      "taffy_issue_937_column_gap_margin_auto__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=200;cg=10;rg=10;fd=c#0,0,200,200(bs=c;pos=r;w=50;h=50;mb=a#0,0,50,50)(bs=c;pos=r;w=50;h=50#0,150,50,50))",
    ),
    (
      "taffy_issue_937_column_gap_margin_auto__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=200;cg=10;rg=10;fd=c#0,0,200,200(dir=r;bs=c;pos=r;w=50;h=50;mb=a#150,0,50,50)(dir=r;bs=c;pos=r;w=50;h=50#150,150,50,50))",
    ),
    (
      "taffy_issue_937_row_gap_margin_auto_3_items_no_flex_grow__border_box_ltr",
      "1|M,M|(pos=a;w=200;h=200;cg=10;rg=10#0,0,200,200(pos=r;w=50;h=50;mb=a#0,0,50,50)(pos=r;w=50;h=50#60,0,50,50)(pos=r;w=50;h=50#120,0,50,50))",
    ),
    (
      "taffy_issue_937_row_gap_margin_auto_3_items_no_flex_grow__border_box_rtl",
      "1|M,M|(dir=r;pos=a;w=200;h=200;cg=10;rg=10#0,0,200,200(dir=r;pos=r;w=50;h=50;mb=a#150,0,50,50)(dir=r;pos=r;w=50;h=50#90,0,50,50)(dir=r;pos=r;w=50;h=50#30,0,50,50))",
    ),
    (
      "taffy_issue_937_row_gap_margin_auto_3_items_no_flex_grow__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=200;h=200;cg=10;rg=10#0,0,200,200(bs=c;pos=r;w=50;h=50;mb=a#0,0,50,50)(bs=c;pos=r;w=50;h=50#60,0,50,50)(bs=c;pos=r;w=50;h=50#120,0,50,50))",
    ),
    (
      "taffy_issue_937_row_gap_margin_auto_3_items_no_flex_grow__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=200;h=200;cg=10;rg=10#0,0,200,200(dir=r;bs=c;pos=r;w=50;h=50;mb=a#150,0,50,50)(dir=r;bs=c;pos=r;w=50;h=50#90,0,50,50)(dir=r;bs=c;pos=r;w=50;h=50#30,0,50,50))",
    ),
    (
      "taffy_issue_937_row_gap_margin_auto_5_items__border_box_ltr", "1|M,M|(pos=a;w=200;h=200;cg=10;rg=10#0,0,200,200(pos=r;w=50;h=50;mb=a#0,0,32,50)(pos=r;w=50;h=50#42,0,32,50)(pos=r;w=50;h=50#84,0,32,50)(pos=r;w=50;h=50#126,0,32,50)(pos=r;w=50;h=50#168,0,32,50))",
    ),
    (
      "taffy_issue_937_row_gap_margin_auto_5_items__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=200;cg=10;rg=10#0,0,200,200(dir=r;pos=r;w=50;h=50;mb=a#168,0,32,50)(dir=r;pos=r;w=50;h=50#126,0,32,50)(dir=r;pos=r;w=50;h=50#84,0,32,50)(dir=r;pos=r;w=50;h=50#42,0,32,50)(dir=r;pos=r;w=50;h=50#0,0,32,50))",
    ),
    (
      "taffy_issue_937_row_gap_margin_auto_5_items__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=200;cg=10;rg=10#0,0,200,200(bs=c;pos=r;w=50;h=50;mb=a#0,0,32,50)(bs=c;pos=r;w=50;h=50#42,0,32,50)(bs=c;pos=r;w=50;h=50#84,0,32,50)(bs=c;pos=r;w=50;h=50#126,0,32,50)(bs=c;pos=r;w=50;h=50#168,0,32,50))",
    ),
    (
      "taffy_issue_937_row_gap_margin_auto_5_items__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=200;cg=10;rg=10#0,0,200,200(dir=r;bs=c;pos=r;w=50;h=50;mb=a#168,0,32,50)(dir=r;bs=c;pos=r;w=50;h=50#126,0,32,50)(dir=r;bs=c;pos=r;w=50;h=50#84,0,32,50)(dir=r;bs=c;pos=r;w=50;h=50#42,0,32,50)(dir=r;bs=c;pos=r;w=50;h=50#0,0,32,50))",
    ),
    (
      "taffy_issue_937_row_gap_margin_auto__border_box_ltr", "1|M,M|(pos=a;w=200;h=200;cg=10;rg=10;fd=c#0,0,200,200(pos=r;w=50;h=50;mb=a#0,0,50,50)(pos=r;w=50;h=50#0,150,50,50))",
    ),
    (
      "taffy_issue_937_row_gap_margin_auto__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=200;cg=10;rg=10;fd=c#0,0,200,200(dir=r;pos=r;w=50;h=50;mb=a#150,0,50,50)(dir=r;pos=r;w=50;h=50#150,150,50,50))",
    ),
    (
      "taffy_issue_937_row_gap_margin_auto__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=200;cg=10;rg=10;fd=c#0,0,200,200(bs=c;pos=r;w=50;h=50;mb=a#0,0,50,50)(bs=c;pos=r;w=50;h=50#0,150,50,50))",
    ),
    (
      "taffy_issue_937_row_gap_margin_auto__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=200;cg=10;rg=10;fd=c#0,0,200,200(dir=r;bs=c;pos=r;w=50;h=50;mb=a#150,0,50,50)(dir=r;bs=c;pos=r;w=50;h=50#150,150,50,50))",
    ),
    (
      "undefined_height_with_min_max__border_box_ltr", "1|M,M|(pos=a;w=320;mh=0;fd=c#0,0,320,0(pos=r;mh=0;xh=100#0,0,320,0))",
    ),
    (
      "undefined_height_with_min_max__border_box_rtl", "1|M,M|(dir=r;pos=a;w=320;mh=0;fd=c#0,0,320,0(dir=r;pos=r;mh=0;xh=100#0,0,320,0))",
    ),
    (
      "undefined_height_with_min_max__content_box_ltr", "1|M,M|(bs=c;pos=a;w=320;mh=0;fd=c#0,0,320,0(bs=c;pos=r;mh=0;xh=100#0,0,320,0))",
    ),
    (
      "undefined_height_with_min_max__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=320;mh=0;fd=c#0,0,320,0(dir=r;bs=c;pos=r;mh=0;xh=100#0,0,320,0))",
    ),
    (
      "undefined_width_with_min_max__border_box_ltr", "1|M,M|(pos=a;h=50;fd=c#0,0,0,50(pos=r;mw=0;xw=100#0,0,0,0))",
    ),
    (
      "undefined_width_with_min_max__border_box_rtl", "1|M,M|(dir=r;pos=a;h=50;fd=c#0,0,0,50(dir=r;pos=r;mw=0;xw=100#0,0,0,0))",
    ),
    (
      "undefined_width_with_min_max__content_box_ltr", "1|M,M|(bs=c;pos=a;h=50;fd=c#0,0,0,50(bs=c;pos=r;mw=0;xw=100#0,0,0,0))",
    ),
    (
      "undefined_width_with_min_max__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;h=50;fd=c#0,0,0,50(dir=r;bs=c;pos=r;mw=0;xw=100#0,0,0,0))",
    ),
    (
      "undefined_width_with_min_max_row__border_box_ltr", "1|M,M|(pos=a;h=50#0,0,60,50(pos=r;mw=60;xw=300#0,0,60,50(pos=r;w=30;h=20#0,0,30,20)))",
    ),
    (
      "undefined_width_with_min_max_row__border_box_rtl", "1|M,M|(dir=r;pos=a;h=50#0,0,60,50(dir=r;pos=r;mw=60;xw=300#0,0,60,50(dir=r;pos=r;w=30;h=20#30,0,30,20)))",
    ),
    (
      "undefined_width_with_min_max_row__content_box_ltr", "1|M,M|(bs=c;pos=a;h=50#0,0,60,50(bs=c;pos=r;mw=60;xw=300#0,0,60,50(bs=c;pos=r;w=30;h=20#0,0,30,20)))",
    ),
    (
      "undefined_width_with_min_max_row__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;h=50#0,0,60,50(dir=r;bs=c;pos=r;mw=60;xw=300#0,0,60,50(dir=r;bs=c;pos=r;w=30;h=20#30,0,30,20)))",
    ),
    (
      "width_smaller_then_content_with_flex_grow_large_size__border_box_ltr", "1|M,M|(pos=a;w=100#0,0,100,100(pos=r;w=0;fd=c;fg=1#0,0,50,100(pos=r;w=70;h=100#0,0,70,100))(pos=r;w=0;fd=c;fg=1#50,0,50,100(pos=r;w=20;h=100#0,0,20,100)))",
    ),
    (
      "width_smaller_then_content_with_flex_grow_large_size__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100#0,0,100,100(dir=r;pos=r;w=0;fd=c;fg=1#50,0,50,100(dir=r;pos=r;w=70;h=100#-20,0,70,100))(dir=r;pos=r;w=0;fd=c;fg=1#0,0,50,100(dir=r;pos=r;w=20;h=100#30,0,20,100)))",
    ),
    (
      "width_smaller_then_content_with_flex_grow_large_size__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100#0,0,100,100(bs=c;pos=r;w=0;fd=c;fg=1#0,0,50,100(bs=c;pos=r;w=70;h=100#0,0,70,100))(bs=c;pos=r;w=0;fd=c;fg=1#50,0,50,100(bs=c;pos=r;w=20;h=100#0,0,20,100)))",
    ),
    (
      "width_smaller_then_content_with_flex_grow_large_size__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100#0,0,100,100(dir=r;bs=c;pos=r;w=0;fd=c;fg=1#50,0,50,100(dir=r;bs=c;pos=r;w=70;h=100#-20,0,70,100))(dir=r;bs=c;pos=r;w=0;fd=c;fg=1#0,0,50,100(dir=r;bs=c;pos=r;w=20;h=100#30,0,20,100)))",
    ),
    (
      "width_smaller_then_content_with_flex_grow_small_size__border_box_ltr", "1|M,M|(pos=a;w=10#0,0,10,100(pos=r;w=0;fd=c;fg=1#0,0,5,100(pos=r;w=70;h=100#0,0,70,100))(pos=r;w=0;fd=c;fg=1#5,0,5,100(pos=r;w=20;h=100#0,0,20,100)))",
    ),
    (
      "width_smaller_then_content_with_flex_grow_small_size__border_box_rtl", "1|M,M|(dir=r;pos=a;w=10#0,0,10,100(dir=r;pos=r;w=0;fd=c;fg=1#5,0,5,100(dir=r;pos=r;w=70;h=100#-65,0,70,100))(dir=r;pos=r;w=0;fd=c;fg=1#0,0,5,100(dir=r;pos=r;w=20;h=100#-15,0,20,100)))",
    ),
    (
      "width_smaller_then_content_with_flex_grow_small_size__content_box_ltr", "1|M,M|(bs=c;pos=a;w=10#0,0,10,100(bs=c;pos=r;w=0;fd=c;fg=1#0,0,5,100(bs=c;pos=r;w=70;h=100#0,0,70,100))(bs=c;pos=r;w=0;fd=c;fg=1#5,0,5,100(bs=c;pos=r;w=20;h=100#0,0,20,100)))",
    ),
    (
      "width_smaller_then_content_with_flex_grow_small_size__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=10#0,0,10,100(dir=r;bs=c;pos=r;w=0;fd=c;fg=1#5,0,5,100(dir=r;bs=c;pos=r;w=70;h=100#-65,0,70,100))(dir=r;bs=c;pos=r;w=0;fd=c;fg=1#0,0,5,100(dir=r;bs=c;pos=r;w=20;h=100#-15,0,20,100)))",
    ),
    (
      "width_smaller_then_content_with_flex_grow_unconstraint_size__border_box_ltr",
      "1|M,M|(pos=a#0,0,0,100(pos=r;w=0;fd=c;fg=1#0,0,0,100(pos=r;w=70;h=100#0,0,70,100))(pos=r;w=0;fd=c;fg=1#0,0,0,100(pos=r;w=20;h=100#0,0,20,100)))",
    ),
    (
      "width_smaller_then_content_with_flex_grow_unconstraint_size__border_box_rtl",
      "1|M,M|(dir=r;pos=a#0,0,0,100(dir=r;pos=r;w=0;fd=c;fg=1#0,0,0,100(dir=r;pos=r;w=70;h=100#-70,0,70,100))(dir=r;pos=r;w=0;fd=c;fg=1#0,0,0,100(dir=r;pos=r;w=20;h=100#-20,0,20,100)))",
    ),
    (
      "width_smaller_then_content_with_flex_grow_unconstraint_size__content_box_ltr",
      "1|M,M|(bs=c;pos=a#0,0,0,100(bs=c;pos=r;w=0;fd=c;fg=1#0,0,0,100(bs=c;pos=r;w=70;h=100#0,0,70,100))(bs=c;pos=r;w=0;fd=c;fg=1#0,0,0,100(bs=c;pos=r;w=20;h=100#0,0,20,100)))",
    ),
    (
      "width_smaller_then_content_with_flex_grow_unconstraint_size__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a#0,0,0,100(dir=r;bs=c;pos=r;w=0;fd=c;fg=1#0,0,0,100(dir=r;bs=c;pos=r;w=70;h=100#-70,0,70,100))(dir=r;bs=c;pos=r;w=0;fd=c;fg=1#0,0,0,100(dir=r;bs=c;pos=r;w=20;h=100#-20,0,20,100)))",
    ),
    (
      "width_smaller_then_content_with_flex_grow_very_large_size__border_box_ltr",
      "1|M,M|(pos=a;w=200#0,0,200,100(pos=r;w=0;fd=c;fg=1#0,0,100,100(pos=r;w=70;h=100#0,0,70,100))(pos=r;w=0;fd=c;fg=1#100,0,100,100(pos=r;w=20;h=100#0,0,20,100)))",
    ),
    (
      "width_smaller_then_content_with_flex_grow_very_large_size__border_box_rtl",
      "1|M,M|(dir=r;pos=a;w=200#0,0,200,100(dir=r;pos=r;w=0;fd=c;fg=1#100,0,100,100(dir=r;pos=r;w=70;h=100#30,0,70,100))(dir=r;pos=r;w=0;fd=c;fg=1#0,0,100,100(dir=r;pos=r;w=20;h=100#80,0,20,100)))",
    ),
    (
      "width_smaller_then_content_with_flex_grow_very_large_size__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=200#0,0,200,100(bs=c;pos=r;w=0;fd=c;fg=1#0,0,100,100(bs=c;pos=r;w=70;h=100#0,0,70,100))(bs=c;pos=r;w=0;fd=c;fg=1#100,0,100,100(bs=c;pos=r;w=20;h=100#0,0,20,100)))",
    ),
    (
      "width_smaller_then_content_with_flex_grow_very_large_size__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=200#0,0,200,100(dir=r;bs=c;pos=r;w=0;fd=c;fg=1#100,0,100,100(dir=r;bs=c;pos=r;w=70;h=100#30,0,70,100))(dir=r;bs=c;pos=r;w=0;fd=c;fg=1#0,0,100,100(dir=r;bs=c;pos=r;w=20;h=100#80,0,20,100)))",
    ),
    (
      "wrap_child__border_box_ltr", "1|M,M|(pos=a;fd=c#0,0,100,100(pos=r;w=100;h=100#0,0,100,100))",
    ),
    (
      "wrap_child__border_box_rtl", "1|M,M|(dir=r;pos=a;fd=c#0,0,100,100(dir=r;pos=r;w=100;h=100#0,0,100,100))",
    ),
    (
      "wrap_child__content_box_ltr", "1|M,M|(bs=c;pos=a;fd=c#0,0,100,100(bs=c;pos=r;w=100;h=100#0,0,100,100))",
    ),
    (
      "wrap_child__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;fd=c#0,0,100,100(dir=r;bs=c;pos=r;w=100;h=100#0,0,100,100))",
    ),
    (
      "wrap_column__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;fd=c;fw=w#0,0,100,100(pos=r;w=30;h=31#0,0,30,31)(pos=r;w=30;h=32#0,31,30,32)(pos=r;w=30;h=33#0,63,30,33)(pos=r;w=30;h=34#50,0,30,34))",
    ),
    (
      "wrap_column__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;fd=c;fw=w#0,0,100,100(dir=r;pos=r;w=30;h=31#70,0,30,31)(dir=r;pos=r;w=30;h=32#70,31,30,32)(dir=r;pos=r;w=30;h=33#70,63,30,33)(dir=r;pos=r;w=30;h=34#20,0,30,34))",
    ),
    (
      "wrap_column__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;fd=c;fw=w#0,0,100,100(bs=c;pos=r;w=30;h=31#0,0,30,31)(bs=c;pos=r;w=30;h=32#0,31,30,32)(bs=c;pos=r;w=30;h=33#0,63,30,33)(bs=c;pos=r;w=30;h=34#50,0,30,34))",
    ),
    (
      "wrap_column__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;fd=c;fw=w#0,0,100,100(dir=r;bs=c;pos=r;w=30;h=31#70,0,30,31)(dir=r;bs=c;pos=r;w=30;h=32#70,31,30,32)(dir=r;bs=c;pos=r;w=30;h=33#70,63,30,33)(dir=r;bs=c;pos=r;w=30;h=34#20,0,30,34))",
    ),
    (
      "wrap_column_auto_height_does_not_wrap_against_available_space__border_box_ltr",
      "1|M,M|(pos=a;w=400;h=150;ai=fs#0,0,400,150(pos=r;fd=c;fw=w#0,0,60,200(pos=r;w=60;h=100#0,0,60,100)(pos=r;w=60;h=100#0,100,60,100)))",
    ),
    (
      "wrap_column_auto_height_does_not_wrap_against_available_space__border_box_rtl",
      "1|M,M|(dir=r;pos=a;w=400;h=150;ai=fs#0,0,400,150(dir=r;pos=r;fd=c;fw=w#340,0,60,200(dir=r;pos=r;w=60;h=100#0,0,60,100)(dir=r;pos=r;w=60;h=100#0,100,60,100)))",
    ),
    (
      "wrap_column_auto_height_does_not_wrap_against_available_space__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=400;h=150;ai=fs#0,0,400,150(bs=c;pos=r;fd=c;fw=w#0,0,60,200(bs=c;pos=r;w=60;h=100#0,0,60,100)(bs=c;pos=r;w=60;h=100#0,100,60,100)))",
    ),
    (
      "wrap_column_auto_height_does_not_wrap_against_available_space__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=400;h=150;ai=fs#0,0,400,150(dir=r;bs=c;pos=r;fd=c;fw=w#340,0,60,200(dir=r;bs=c;pos=r;w=60;h=100#0,0,60,100)(dir=r;bs=c;pos=r;w=60;h=100#0,100,60,100)))",
    ),
    (
      "wrap_column_definite_main_size_percent_basis__border_box_ltr", "1|M,M|(pos=a;w=300;h=500;fd=c#0,0,300,500(pos=r;w=300;fd=c;fw=w#0,0,300,20(pos=r;fb=100%;fs=0;tx=10.10#0,0,200,20)(pos=r;tx=10.10#200,0,200,10)))",
    ),
    (
      "wrap_column_definite_main_size_percent_basis__border_box_rtl", "1|M,M|(dir=r;pos=a;w=300;h=500;fd=c#0,0,300,500(dir=r;pos=r;w=300;fd=c;fw=w#0,0,300,20(dir=r;pos=r;fb=100%;fs=0;tx=10.10#100,0,200,20)(dir=r;pos=r;tx=10.10#-100,0,200,10)))",
    ),
    (
      "wrap_column_definite_main_size_percent_basis__content_box_ltr", "1|M,M|(bs=c;pos=a;w=300;h=500;fd=c#0,0,300,500(bs=c;pos=r;w=300;fd=c;fw=w#0,0,300,20(bs=c;pos=r;fb=100%;fs=0;tx=10.10#0,0,200,20)(bs=c;pos=r;tx=10.10#200,0,200,10)))",
    ),
    (
      "wrap_column_definite_main_size_percent_basis__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=300;h=500;fd=c#0,0,300,500(dir=r;bs=c;pos=r;w=300;fd=c;fw=w#0,0,300,20(dir=r;bs=c;pos=r;fb=100%;fs=0;tx=10.10#100,0,200,20)(dir=r;bs=c;pos=r;tx=10.10#-100,0,200,10)))",
    ),
    (
      "wrap_column_indefinite_main_size_percent_basis__border_box_ltr", "1|M,M|(pos=a;w=300;fd=c#0,0,300,20(pos=r;w=300;fd=c;fw=w#0,0,300,20(pos=r;fb=100%;fs=0;tx=10.10#0,0,300,10)(pos=r;tx=10.10#0,10,300,10)))",
    ),
    (
      "wrap_column_indefinite_main_size_percent_basis__border_box_rtl", "1|M,M|(dir=r;pos=a;w=300;fd=c#0,0,300,20(dir=r;pos=r;w=300;fd=c;fw=w#0,0,300,20(dir=r;pos=r;fb=100%;fs=0;tx=10.10#0,0,300,10)(dir=r;pos=r;tx=10.10#0,10,300,10)))",
    ),
    (
      "wrap_column_indefinite_main_size_percent_basis__content_box_ltr", "1|M,M|(bs=c;pos=a;w=300;fd=c#0,0,300,20(bs=c;pos=r;w=300;fd=c;fw=w#0,0,300,20(bs=c;pos=r;fb=100%;fs=0;tx=10.10#0,0,300,10)(bs=c;pos=r;tx=10.10#0,10,300,10)))",
    ),
    (
      "wrap_column_indefinite_main_size_percent_basis__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=300;fd=c#0,0,300,20(dir=r;bs=c;pos=r;w=300;fd=c;fw=w#0,0,300,20(dir=r;bs=c;pos=r;fb=100%;fs=0;tx=10.10#0,0,300,10)(dir=r;bs=c;pos=r;tx=10.10#0,10,300,10)))",
    ),
    (
      "wrap_grandchild__border_box_ltr", "1|M,M|(pos=a#0,0,100,100(pos=r#0,0,100,100(pos=r;w=100;h=100#0,0,100,100)))",
    ),
    (
      "wrap_grandchild__border_box_rtl", "1|M,M|(dir=r;pos=a#0,0,100,100(dir=r;pos=r#0,0,100,100(dir=r;pos=r;w=100;h=100#0,0,100,100)))",
    ),
    (
      "wrap_grandchild__content_box_ltr", "1|M,M|(bs=c;pos=a#0,0,100,100(bs=c;pos=r#0,0,100,100(bs=c;pos=r;w=100;h=100#0,0,100,100)))",
    ),
    (
      "wrap_grandchild__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a#0,0,100,100(dir=r;bs=c;pos=r#0,0,100,100(dir=r;bs=c;pos=r;w=100;h=100#0,0,100,100)))",
    ),
    (
      "wrap_nodes_with_content_sizing_margin_cross__border_box_ltr", "1|M,M|(pos=a;w=500;h=500;fd=c#0,0,500,500(pos=r;w=70;fw=w#0,0,70,90(pos=r;fd=c#0,0,40,40(pos=r;w=40;h=40#0,0,40,40))(pos=r;mt=10;fd=c#0,50,40,40(pos=r;w=40;h=40#0,0,40,40))))",
    ),
    (
      "wrap_nodes_with_content_sizing_margin_cross__border_box_rtl", "1|M,M|(dir=r;pos=a;w=500;h=500;fd=c#0,0,500,500(dir=r;pos=r;w=70;fw=w#430,0,70,90(dir=r;pos=r;fd=c#30,0,40,40(dir=r;pos=r;w=40;h=40#0,0,40,40))(dir=r;pos=r;mt=10;fd=c#30,50,40,40(dir=r;pos=r;w=40;h=40#0,0,40,40))))",
    ),
    (
      "wrap_nodes_with_content_sizing_margin_cross__content_box_ltr", "1|M,M|(bs=c;pos=a;w=500;h=500;fd=c#0,0,500,500(bs=c;pos=r;w=70;fw=w#0,0,70,90(bs=c;pos=r;fd=c#0,0,40,40(bs=c;pos=r;w=40;h=40#0,0,40,40))(bs=c;pos=r;mt=10;fd=c#0,50,40,40(bs=c;pos=r;w=40;h=40#0,0,40,40))))",
    ),
    (
      "wrap_nodes_with_content_sizing_margin_cross__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=500;h=500;fd=c#0,0,500,500(dir=r;bs=c;pos=r;w=70;fw=w#430,0,70,90(dir=r;bs=c;pos=r;fd=c#30,0,40,40(dir=r;bs=c;pos=r;w=40;h=40#0,0,40,40))(dir=r;bs=c;pos=r;mt=10;fd=c#30,50,40,40(dir=r;bs=c;pos=r;w=40;h=40#0,0,40,40))))",
    ),
    (
      "wrap_nodes_with_content_sizing_overflowing_margin__border_box_ltr", "1|M,M|(pos=a;w=500;h=500;fd=c#0,0,500,500(pos=r;w=85;fw=w#0,0,85,80(pos=r;fd=c#0,0,40,40(pos=r;w=40;h=40#0,0,40,40))(pos=r;mr=10;fd=c#0,40,40,40(pos=r;w=40;h=40#0,0,40,40))))",
    ),
    (
      "wrap_nodes_with_content_sizing_overflowing_margin__border_box_rtl", "1|M,M|(dir=r;pos=a;w=500;h=500;fd=c#0,0,500,500(dir=r;pos=r;w=85;fw=w#415,0,85,80(dir=r;pos=r;fd=c#45,0,40,40(dir=r;pos=r;w=40;h=40#0,0,40,40))(dir=r;pos=r;mr=10;fd=c#35,40,40,40(dir=r;pos=r;w=40;h=40#0,0,40,40))))",
    ),
    (
      "wrap_nodes_with_content_sizing_overflowing_margin__content_box_ltr", "1|M,M|(bs=c;pos=a;w=500;h=500;fd=c#0,0,500,500(bs=c;pos=r;w=85;fw=w#0,0,85,80(bs=c;pos=r;fd=c#0,0,40,40(bs=c;pos=r;w=40;h=40#0,0,40,40))(bs=c;pos=r;mr=10;fd=c#0,40,40,40(bs=c;pos=r;w=40;h=40#0,0,40,40))))",
    ),
    (
      "wrap_nodes_with_content_sizing_overflowing_margin__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=500;h=500;fd=c#0,0,500,500(dir=r;bs=c;pos=r;w=85;fw=w#415,0,85,80(dir=r;bs=c;pos=r;fd=c#45,0,40,40(dir=r;bs=c;pos=r;w=40;h=40#0,0,40,40))(dir=r;bs=c;pos=r;mr=10;fd=c#35,40,40,40(dir=r;bs=c;pos=r;w=40;h=40#0,0,40,40))))",
    ),
    (
      "wrap_reverse_column__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;fd=c;fw=wr#0,0,100,100(pos=r;w=30;h=31#70,0,30,31)(pos=r;w=30;h=32#70,31,30,32)(pos=r;w=30;h=33#70,63,30,33)(pos=r;w=30;h=34#20,0,30,34))",
    ),
    (
      "wrap_reverse_column__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;fd=c;fw=wr#0,0,100,100(dir=r;pos=r;w=30;h=31#0,0,30,31)(dir=r;pos=r;w=30;h=32#0,31,30,32)(dir=r;pos=r;w=30;h=33#0,63,30,33)(dir=r;pos=r;w=30;h=34#50,0,30,34))",
    ),
    (
      "wrap_reverse_column__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;fd=c;fw=wr#0,0,100,100(bs=c;pos=r;w=30;h=31#70,0,30,31)(bs=c;pos=r;w=30;h=32#70,31,30,32)(bs=c;pos=r;w=30;h=33#70,63,30,33)(bs=c;pos=r;w=30;h=34#20,0,30,34))",
    ),
    (
      "wrap_reverse_column__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;fd=c;fw=wr#0,0,100,100(dir=r;bs=c;pos=r;w=30;h=31#0,0,30,31)(dir=r;bs=c;pos=r;w=30;h=32#0,31,30,32)(dir=r;bs=c;pos=r;w=30;h=33#0,63,30,33)(dir=r;bs=c;pos=r;w=30;h=34#50,0,30,34))",
    ),
    (
      "wrap_reverse_column_fixed_size__border_box_ltr", "1|M,M|(pos=a;w=200;h=100;ai=c;fd=c;fw=wr#0,0,200,100(pos=r;w=30;h=10#135,0,30,10)(pos=r;w=30;h=20#135,10,30,20)(pos=r;w=30;h=30#135,30,30,30)(pos=r;w=30;h=40#135,60,30,40)(pos=r;w=30;h=50#35,0,30,50))",
    ),
    (
      "wrap_reverse_column_fixed_size__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=100;ai=c;fd=c;fw=wr#0,0,200,100(dir=r;pos=r;w=30;h=10#35,0,30,10)(dir=r;pos=r;w=30;h=20#35,10,30,20)(dir=r;pos=r;w=30;h=30#35,30,30,30)(dir=r;pos=r;w=30;h=40#35,60,30,40)(dir=r;pos=r;w=30;h=50#135,0,30,50))",
    ),
    (
      "wrap_reverse_column_fixed_size__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=100;ai=c;fd=c;fw=wr#0,0,200,100(bs=c;pos=r;w=30;h=10#135,0,30,10)(bs=c;pos=r;w=30;h=20#135,10,30,20)(bs=c;pos=r;w=30;h=30#135,30,30,30)(bs=c;pos=r;w=30;h=40#135,60,30,40)(bs=c;pos=r;w=30;h=50#35,0,30,50))",
    ),
    (
      "wrap_reverse_column_fixed_size__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=100;ai=c;fd=c;fw=wr#0,0,200,100(dir=r;bs=c;pos=r;w=30;h=10#35,0,30,10)(dir=r;bs=c;pos=r;w=30;h=20#35,10,30,20)(dir=r;bs=c;pos=r;w=30;h=30#35,30,30,30)(dir=r;bs=c;pos=r;w=30;h=40#35,60,30,40)(dir=r;bs=c;pos=r;w=30;h=50#135,0,30,50))",
    ),
    (
      "wrap_reverse_row__border_box_ltr", "1|M,M|(pos=a;w=100;fw=wr#0,0,100,60(pos=r;w=31;h=30#0,30,31,30)(pos=r;w=32;h=30#31,30,32,30)(pos=r;w=33;h=30#63,30,33,30)(pos=r;w=34;h=30#0,0,34,30))",
    ),
    (
      "wrap_reverse_row__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;fw=wr#0,0,100,60(dir=r;pos=r;w=31;h=30#69,30,31,30)(dir=r;pos=r;w=32;h=30#37,30,32,30)(dir=r;pos=r;w=33;h=30#4,30,33,30)(dir=r;pos=r;w=34;h=30#66,0,34,30))",
    ),
  ])
}

///|
test "gentest/flex/part_12" {
  run_gentest_suite([
    (
      "wrap_reverse_row__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;fw=wr#0,0,100,60(bs=c;pos=r;w=31;h=30#0,30,31,30)(bs=c;pos=r;w=32;h=30#31,30,32,30)(bs=c;pos=r;w=33;h=30#63,30,33,30)(bs=c;pos=r;w=34;h=30#0,0,34,30))",
    ),
    (
      "wrap_reverse_row__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;fw=wr#0,0,100,60(dir=r;bs=c;pos=r;w=31;h=30#69,30,31,30)(dir=r;bs=c;pos=r;w=32;h=30#37,30,32,30)(dir=r;bs=c;pos=r;w=33;h=30#4,30,33,30)(dir=r;bs=c;pos=r;w=34;h=30#66,0,34,30))",
    ),
    (
      "wrap_reverse_row_align_content_center__border_box_ltr", "1|M,M|(pos=a;w=100;ac=c;fw=wr#0,0,100,80(pos=r;w=30;h=10#0,70,30,10)(pos=r;w=30;h=20#30,60,30,20)(pos=r;w=30;h=30#60,50,30,30)(pos=r;w=30;h=40#0,10,30,40)(pos=r;w=30;h=50#30,0,30,50))",
    ),
    (
      "wrap_reverse_row_align_content_center__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;ac=c;fw=wr#0,0,100,80(dir=r;pos=r;w=30;h=10#70,70,30,10)(dir=r;pos=r;w=30;h=20#40,60,30,20)(dir=r;pos=r;w=30;h=30#10,50,30,30)(dir=r;pos=r;w=30;h=40#70,10,30,40)(dir=r;pos=r;w=30;h=50#40,0,30,50))",
    ),
    (
      "wrap_reverse_row_align_content_center__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;ac=c;fw=wr#0,0,100,80(bs=c;pos=r;w=30;h=10#0,70,30,10)(bs=c;pos=r;w=30;h=20#30,60,30,20)(bs=c;pos=r;w=30;h=30#60,50,30,30)(bs=c;pos=r;w=30;h=40#0,10,30,40)(bs=c;pos=r;w=30;h=50#30,0,30,50))",
    ),
    (
      "wrap_reverse_row_align_content_center__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;ac=c;fw=wr#0,0,100,80(dir=r;bs=c;pos=r;w=30;h=10#70,70,30,10)(dir=r;bs=c;pos=r;w=30;h=20#40,60,30,20)(dir=r;bs=c;pos=r;w=30;h=30#10,50,30,30)(dir=r;bs=c;pos=r;w=30;h=40#70,10,30,40)(dir=r;bs=c;pos=r;w=30;h=50#40,0,30,50))",
    ),
    (
      "wrap_reverse_row_align_content_flex_start__border_box_ltr", "1|M,M|(pos=a;w=100;ac=fs;fw=wr#0,0,100,80(pos=r;w=30;h=10#0,70,30,10)(pos=r;w=30;h=20#30,60,30,20)(pos=r;w=30;h=30#60,50,30,30)(pos=r;w=30;h=40#0,10,30,40)(pos=r;w=30;h=50#30,0,30,50))",
    ),
    (
      "wrap_reverse_row_align_content_flex_start__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;ac=fs;fw=wr#0,0,100,80(dir=r;pos=r;w=30;h=10#70,70,30,10)(dir=r;pos=r;w=30;h=20#40,60,30,20)(dir=r;pos=r;w=30;h=30#10,50,30,30)(dir=r;pos=r;w=30;h=40#70,10,30,40)(dir=r;pos=r;w=30;h=50#40,0,30,50))",
    ),
    (
      "wrap_reverse_row_align_content_flex_start__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;ac=fs;fw=wr#0,0,100,80(bs=c;pos=r;w=30;h=10#0,70,30,10)(bs=c;pos=r;w=30;h=20#30,60,30,20)(bs=c;pos=r;w=30;h=30#60,50,30,30)(bs=c;pos=r;w=30;h=40#0,10,30,40)(bs=c;pos=r;w=30;h=50#30,0,30,50))",
    ),
    (
      "wrap_reverse_row_align_content_flex_start__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;ac=fs;fw=wr#0,0,100,80(dir=r;bs=c;pos=r;w=30;h=10#70,70,30,10)(dir=r;bs=c;pos=r;w=30;h=20#40,60,30,20)(dir=r;bs=c;pos=r;w=30;h=30#10,50,30,30)(dir=r;bs=c;pos=r;w=30;h=40#70,10,30,40)(dir=r;bs=c;pos=r;w=30;h=50#40,0,30,50))",
    ),
    (
      "wrap_reverse_row_align_content_space_around__border_box_ltr", "1|M,M|(pos=a;w=100;ac=sa;fw=wr#0,0,100,80(pos=r;w=30;h=10#0,70,30,10)(pos=r;w=30;h=20#30,60,30,20)(pos=r;w=30;h=30#60,50,30,30)(pos=r;w=30;h=40#0,10,30,40)(pos=r;w=30;h=50#30,0,30,50))",
    ),
    (
      "wrap_reverse_row_align_content_space_around__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;ac=sa;fw=wr#0,0,100,80(dir=r;pos=r;w=30;h=10#70,70,30,10)(dir=r;pos=r;w=30;h=20#40,60,30,20)(dir=r;pos=r;w=30;h=30#10,50,30,30)(dir=r;pos=r;w=30;h=40#70,10,30,40)(dir=r;pos=r;w=30;h=50#40,0,30,50))",
    ),
    (
      "wrap_reverse_row_align_content_space_around__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;ac=sa;fw=wr#0,0,100,80(bs=c;pos=r;w=30;h=10#0,70,30,10)(bs=c;pos=r;w=30;h=20#30,60,30,20)(bs=c;pos=r;w=30;h=30#60,50,30,30)(bs=c;pos=r;w=30;h=40#0,10,30,40)(bs=c;pos=r;w=30;h=50#30,0,30,50))",
    ),
    (
      "wrap_reverse_row_align_content_space_around__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;ac=sa;fw=wr#0,0,100,80(dir=r;bs=c;pos=r;w=30;h=10#70,70,30,10)(dir=r;bs=c;pos=r;w=30;h=20#40,60,30,20)(dir=r;bs=c;pos=r;w=30;h=30#10,50,30,30)(dir=r;bs=c;pos=r;w=30;h=40#70,10,30,40)(dir=r;bs=c;pos=r;w=30;h=50#40,0,30,50))",
    ),
    (
      "wrap_reverse_row_align_content_stretch__border_box_ltr", "1|M,M|(pos=a;w=100;ac=st;fw=wr#0,0,100,80(pos=r;w=30;h=10#0,70,30,10)(pos=r;w=30;h=20#30,60,30,20)(pos=r;w=30;h=30#60,50,30,30)(pos=r;w=30;h=40#0,10,30,40)(pos=r;w=30;h=50#30,0,30,50))",
    ),
    (
      "wrap_reverse_row_align_content_stretch__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;ac=st;fw=wr#0,0,100,80(dir=r;pos=r;w=30;h=10#70,70,30,10)(dir=r;pos=r;w=30;h=20#40,60,30,20)(dir=r;pos=r;w=30;h=30#10,50,30,30)(dir=r;pos=r;w=30;h=40#70,10,30,40)(dir=r;pos=r;w=30;h=50#40,0,30,50))",
    ),
    (
      "wrap_reverse_row_align_content_stretch__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;ac=st;fw=wr#0,0,100,80(bs=c;pos=r;w=30;h=10#0,70,30,10)(bs=c;pos=r;w=30;h=20#30,60,30,20)(bs=c;pos=r;w=30;h=30#60,50,30,30)(bs=c;pos=r;w=30;h=40#0,10,30,40)(bs=c;pos=r;w=30;h=50#30,0,30,50))",
    ),
    (
      "wrap_reverse_row_align_content_stretch__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;ac=st;fw=wr#0,0,100,80(dir=r;bs=c;pos=r;w=30;h=10#70,70,30,10)(dir=r;bs=c;pos=r;w=30;h=20#40,60,30,20)(dir=r;bs=c;pos=r;w=30;h=30#10,50,30,30)(dir=r;bs=c;pos=r;w=30;h=40#70,10,30,40)(dir=r;bs=c;pos=r;w=30;h=50#40,0,30,50))",
    ),
    (
      "wrap_reverse_row_align_content_stretch_overflow__border_box_ltr", "1|M,M|(pos=a;w=40;h=40;ac=st;fw=wr#0,0,40,40(pos=r;w=40;h=30;fs=0#0,10,40,30)(pos=r;w=40;h=30;fs=0#0,-20,40,30))",
    ),
    (
      "wrap_reverse_row_align_content_stretch_overflow__border_box_rtl", "1|M,M|(dir=r;pos=a;w=40;h=40;ac=st;fw=wr#0,0,40,40(dir=r;pos=r;w=40;h=30;fs=0#0,10,40,30)(dir=r;pos=r;w=40;h=30;fs=0#0,-20,40,30))",
    ),
    (
      "wrap_reverse_row_align_content_stretch_overflow__content_box_ltr", "1|M,M|(bs=c;pos=a;w=40;h=40;ac=st;fw=wr#0,0,40,40(bs=c;pos=r;w=40;h=30;fs=0#0,10,40,30)(bs=c;pos=r;w=40;h=30;fs=0#0,-20,40,30))",
    ),
    (
      "wrap_reverse_row_align_content_stretch_overflow__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=40;h=40;ac=st;fw=wr#0,0,40,40(dir=r;bs=c;pos=r;w=40;h=30;fs=0#0,10,40,30)(dir=r;bs=c;pos=r;w=40;h=30;fs=0#0,-20,40,30))",
    ),
    (
      "wrap_reverse_row_single_line_different_size__border_box_ltr", "1|M,M|(pos=a;w=300;ac=fs;fw=wr#0,0,300,50(pos=r;w=30;h=10#0,40,30,10)(pos=r;w=30;h=20#30,30,30,20)(pos=r;w=30;h=30#60,20,30,30)(pos=r;w=30;h=40#90,10,30,40)(pos=r;w=30;h=50#120,0,30,50))",
    ),
    (
      "wrap_reverse_row_single_line_different_size__border_box_rtl", "1|M,M|(dir=r;pos=a;w=300;ac=fs;fw=wr#0,0,300,50(dir=r;pos=r;w=30;h=10#270,40,30,10)(dir=r;pos=r;w=30;h=20#240,30,30,20)(dir=r;pos=r;w=30;h=30#210,20,30,30)(dir=r;pos=r;w=30;h=40#180,10,30,40)(dir=r;pos=r;w=30;h=50#150,0,30,50))",
    ),
    (
      "wrap_reverse_row_single_line_different_size__content_box_ltr", "1|M,M|(bs=c;pos=a;w=300;ac=fs;fw=wr#0,0,300,50(bs=c;pos=r;w=30;h=10#0,40,30,10)(bs=c;pos=r;w=30;h=20#30,30,30,20)(bs=c;pos=r;w=30;h=30#60,20,30,30)(bs=c;pos=r;w=30;h=40#90,10,30,40)(bs=c;pos=r;w=30;h=50#120,0,30,50))",
    ),
    (
      "wrap_reverse_row_single_line_different_size__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=300;ac=fs;fw=wr#0,0,300,50(dir=r;bs=c;pos=r;w=30;h=10#270,40,30,10)(dir=r;bs=c;pos=r;w=30;h=20#240,30,30,20)(dir=r;bs=c;pos=r;w=30;h=30#210,20,30,30)(dir=r;bs=c;pos=r;w=30;h=40#180,10,30,40)(dir=r;bs=c;pos=r;w=30;h=50#150,0,30,50))",
    ),
    (
      "wrap_row__border_box_ltr", "1|M,M|(pos=a;w=100;fw=w#0,0,100,60(pos=r;w=31;h=30#0,0,31,30)(pos=r;w=32;h=30#31,0,32,30)(pos=r;w=33;h=30#63,0,33,30)(pos=r;w=34;h=30#0,30,34,30))",
    ),
    (
      "wrap_row__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;fw=w#0,0,100,60(dir=r;pos=r;w=31;h=30#69,0,31,30)(dir=r;pos=r;w=32;h=30#37,0,32,30)(dir=r;pos=r;w=33;h=30#4,0,33,30)(dir=r;pos=r;w=34;h=30#66,30,34,30))",
    ),
    (
      "wrap_row__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;fw=w#0,0,100,60(bs=c;pos=r;w=31;h=30#0,0,31,30)(bs=c;pos=r;w=32;h=30#31,0,32,30)(bs=c;pos=r;w=33;h=30#63,0,33,30)(bs=c;pos=r;w=34;h=30#0,30,34,30))",
    ),
    (
      "wrap_row__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;fw=w#0,0,100,60(dir=r;bs=c;pos=r;w=31;h=30#69,0,31,30)(dir=r;bs=c;pos=r;w=32;h=30#37,0,32,30)(dir=r;bs=c;pos=r;w=33;h=30#4,0,33,30)(dir=r;bs=c;pos=r;w=34;h=30#66,30,34,30))",
    ),
    (
      "wrap_row_align_items_center__border_box_ltr", "1|M,M|(pos=a;w=100;ai=c;fw=w#0,0,100,60(pos=r;w=30;h=10#0,10,30,10)(pos=r;w=30;h=20#30,5,30,20)(pos=r;w=30;h=30#60,0,30,30)(pos=r;w=30;h=30#0,30,30,30))",
    ),
    (
      "wrap_row_align_items_center__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;ai=c;fw=w#0,0,100,60(dir=r;pos=r;w=30;h=10#70,10,30,10)(dir=r;pos=r;w=30;h=20#40,5,30,20)(dir=r;pos=r;w=30;h=30#10,0,30,30)(dir=r;pos=r;w=30;h=30#70,30,30,30))",
    ),
    (
      "wrap_row_align_items_center__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;ai=c;fw=w#0,0,100,60(bs=c;pos=r;w=30;h=10#0,10,30,10)(bs=c;pos=r;w=30;h=20#30,5,30,20)(bs=c;pos=r;w=30;h=30#60,0,30,30)(bs=c;pos=r;w=30;h=30#0,30,30,30))",
    ),
    (
      "wrap_row_align_items_center__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;ai=c;fw=w#0,0,100,60(dir=r;bs=c;pos=r;w=30;h=10#70,10,30,10)(dir=r;bs=c;pos=r;w=30;h=20#40,5,30,20)(dir=r;bs=c;pos=r;w=30;h=30#10,0,30,30)(dir=r;bs=c;pos=r;w=30;h=30#70,30,30,30))",
    ),
    (
      "wrap_row_align_items_flex_end__border_box_ltr", "1|M,M|(pos=a;w=100;ai=fe;fw=w#0,0,100,60(pos=r;w=30;h=10#0,20,30,10)(pos=r;w=30;h=20#30,10,30,20)(pos=r;w=30;h=30#60,0,30,30)(pos=r;w=30;h=30#0,30,30,30))",
    ),
    (
      "wrap_row_align_items_flex_end__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;ai=fe;fw=w#0,0,100,60(dir=r;pos=r;w=30;h=10#70,20,30,10)(dir=r;pos=r;w=30;h=20#40,10,30,20)(dir=r;pos=r;w=30;h=30#10,0,30,30)(dir=r;pos=r;w=30;h=30#70,30,30,30))",
    ),
    (
      "wrap_row_align_items_flex_end__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;ai=fe;fw=w#0,0,100,60(bs=c;pos=r;w=30;h=10#0,20,30,10)(bs=c;pos=r;w=30;h=20#30,10,30,20)(bs=c;pos=r;w=30;h=30#60,0,30,30)(bs=c;pos=r;w=30;h=30#0,30,30,30))",
    ),
    (
      "wrap_row_align_items_flex_end__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;ai=fe;fw=w#0,0,100,60(dir=r;bs=c;pos=r;w=30;h=10#70,20,30,10)(dir=r;bs=c;pos=r;w=30;h=20#40,10,30,20)(dir=r;bs=c;pos=r;w=30;h=30#10,0,30,30)(dir=r;bs=c;pos=r;w=30;h=30#70,30,30,30))",
    ),
    (
      "wrap_row_max_width_indefinite_width__border_box_ltr", "1|200,M|(pos=r;h=110;xw=20;fw=w#0,0,20,110(pos=r;w=20;h=10#0,0,20,10)(pos=r;w=20;h=40#0,40,20,40))",
    ),
    (
      "wrap_row_max_width_indefinite_width__border_box_rtl", "1|200,M|(dir=r;pos=r;h=110;xw=20;fw=w#180,0,20,110(dir=r;pos=r;w=20;h=10#0,0,20,10)(dir=r;pos=r;w=20;h=40#0,40,20,40))",
    ),
    (
      "wrap_row_max_width_indefinite_width__content_box_ltr", "1|200,M|(bs=c;pos=r;h=110;xw=20;fw=w#0,0,20,110(bs=c;pos=r;w=20;h=10#0,0,20,10)(bs=c;pos=r;w=20;h=40#0,40,20,40))",
    ),
    (
      "wrap_row_max_width_indefinite_width__content_box_rtl", "1|200,M|(dir=r;bs=c;pos=r;h=110;xw=20;fw=w#180,0,20,110(dir=r;bs=c;pos=r;w=20;h=10#0,0,20,10)(dir=r;bs=c;pos=r;w=20;h=40#0,40,20,40))",
    ),
    (
      "wrapped_column_max_height__border_box_ltr", "1|M,M|(pos=a;w=700;h=500;ai=c;ac=c;jc=c;fd=c;fw=w#0,0,700,500(pos=r;w=100;h=500;xh=200#250,30,100,200)(pos=r;w=200;h=200;mt=20;mr=20;mb=20;ml=20#200,250,200,200)(pos=r;w=100;h=100#420,200,100,100))",
    ),
    (
      "wrapped_column_max_height__border_box_rtl", "1|M,M|(dir=r;pos=a;w=700;h=500;ai=c;ac=c;jc=c;fd=c;fw=w#0,0,700,500(dir=r;pos=r;w=100;h=500;xh=200#350,30,100,200)(dir=r;pos=r;w=200;h=200;mt=20;mr=20;mb=20;ml=20#300,250,200,200)(dir=r;pos=r;w=100;h=100#180,200,100,100))",
    ),
    (
      "wrapped_column_max_height__content_box_ltr", "1|M,M|(bs=c;pos=a;w=700;h=500;ai=c;ac=c;jc=c;fd=c;fw=w#0,0,700,500(bs=c;pos=r;w=100;h=500;xh=200#250,30,100,200)(bs=c;pos=r;w=200;h=200;mt=20;mr=20;mb=20;ml=20#200,250,200,200)(bs=c;pos=r;w=100;h=100#420,200,100,100))",
    ),
    (
      "wrapped_column_max_height__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=700;h=500;ai=c;ac=c;jc=c;fd=c;fw=w#0,0,700,500(dir=r;bs=c;pos=r;w=100;h=500;xh=200#350,30,100,200)(dir=r;bs=c;pos=r;w=200;h=200;mt=20;mr=20;mb=20;ml=20#300,250,200,200)(dir=r;bs=c;pos=r;w=100;h=100#180,200,100,100))",
    ),
    (
      "wrapped_column_max_height_flex__border_box_ltr", "1|M,M|(pos=a;w=700;h=500;ai=c;ac=c;jc=c;fd=c;fw=w#0,0,700,500(pos=r;w=100;h=500;fb=0%;xh=200;fg=1#300,0,100,180)(pos=r;w=200;h=200;fb=0%;mt=20;mr=20;mb=20;ml=20;fg=1#250,200,200,180)(pos=r;w=100;h=100#300,400,100,100))",
    ),
    (
      "wrapped_column_max_height_flex__border_box_rtl", "1|M,M|(dir=r;pos=a;w=700;h=500;ai=c;ac=c;jc=c;fd=c;fw=w#0,0,700,500(dir=r;pos=r;w=100;h=500;fb=0%;xh=200;fg=1#300,0,100,180)(dir=r;pos=r;w=200;h=200;fb=0%;mt=20;mr=20;mb=20;ml=20;fg=1#250,200,200,180)(dir=r;pos=r;w=100;h=100#300,400,100,100))",
    ),
    (
      "wrapped_column_max_height_flex__content_box_ltr", "1|M,M|(bs=c;pos=a;w=700;h=500;ai=c;ac=c;jc=c;fd=c;fw=w#0,0,700,500(bs=c;pos=r;w=100;h=500;fb=0%;xh=200;fg=1#300,0,100,180)(bs=c;pos=r;w=200;h=200;fb=0%;mt=20;mr=20;mb=20;ml=20;fg=1#250,200,200,180)(bs=c;pos=r;w=100;h=100#300,400,100,100))",
    ),
    (
      "wrapped_column_max_height_flex__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=700;h=500;ai=c;ac=c;jc=c;fd=c;fw=w#0,0,700,500(dir=r;bs=c;pos=r;w=100;h=500;fb=0%;xh=200;fg=1#300,0,100,180)(dir=r;bs=c;pos=r;w=200;h=200;fb=0%;mt=20;mr=20;mb=20;ml=20;fg=1#250,200,200,180)(dir=r;bs=c;pos=r;w=100;h=100#300,400,100,100))",
    ),
    (
      "wrapped_row_within_align_items_center__border_box_ltr", "1|M,M|(pos=a;w=200;h=200;ai=c;fd=c#0,0,200,200(pos=r;fw=w#0,0,200,160(pos=r;w=150;h=80#0,0,150,80)(pos=r;w=80;h=80#0,80,80,80)))",
    ),
    (
      "wrapped_row_within_align_items_center__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=200;ai=c;fd=c#0,0,200,200(dir=r;pos=r;fw=w#0,0,200,160(dir=r;pos=r;w=150;h=80#50,0,150,80)(dir=r;pos=r;w=80;h=80#120,80,80,80)))",
    ),
    (
      "wrapped_row_within_align_items_center__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=200;ai=c;fd=c#0,0,200,200(bs=c;pos=r;fw=w#0,0,200,160(bs=c;pos=r;w=150;h=80#0,0,150,80)(bs=c;pos=r;w=80;h=80#0,80,80,80)))",
    ),
    (
      "wrapped_row_within_align_items_center__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=200;ai=c;fd=c#0,0,200,200(dir=r;bs=c;pos=r;fw=w#0,0,200,160(dir=r;bs=c;pos=r;w=150;h=80#50,0,150,80)(dir=r;bs=c;pos=r;w=80;h=80#120,80,80,80)))",
    ),
    (
      "wrapped_row_within_align_items_flex_end__border_box_ltr", "1|M,M|(pos=a;w=200;h=200;ai=fe;fd=c#0,0,200,200(pos=r;fw=w#0,0,200,160(pos=r;w=150;h=80#0,0,150,80)(pos=r;w=80;h=80#0,80,80,80)))",
    ),
    (
      "wrapped_row_within_align_items_flex_end__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=200;ai=fe;fd=c#0,0,200,200(dir=r;pos=r;fw=w#0,0,200,160(dir=r;pos=r;w=150;h=80#50,0,150,80)(dir=r;pos=r;w=80;h=80#120,80,80,80)))",
    ),
    (
      "wrapped_row_within_align_items_flex_end__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=200;ai=fe;fd=c#0,0,200,200(bs=c;pos=r;fw=w#0,0,200,160(bs=c;pos=r;w=150;h=80#0,0,150,80)(bs=c;pos=r;w=80;h=80#0,80,80,80)))",
    ),
    (
      "wrapped_row_within_align_items_flex_end__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=200;ai=fe;fd=c#0,0,200,200(dir=r;bs=c;pos=r;fw=w#0,0,200,160(dir=r;bs=c;pos=r;w=150;h=80#50,0,150,80)(dir=r;bs=c;pos=r;w=80;h=80#120,80,80,80)))",
    ),
    (
      "wrapped_row_within_align_items_flex_start__border_box_ltr", "1|M,M|(pos=a;w=200;h=200;ai=fs;fd=c#0,0,200,200(pos=r;fw=w#0,0,200,160(pos=r;w=150;h=80#0,0,150,80)(pos=r;w=80;h=80#0,80,80,80)))",
    ),
    (
      "wrapped_row_within_align_items_flex_start__border_box_rtl", "1|M,M|(dir=r;pos=a;w=200;h=200;ai=fs;fd=c#0,0,200,200(dir=r;pos=r;fw=w#0,0,200,160(dir=r;pos=r;w=150;h=80#50,0,150,80)(dir=r;pos=r;w=80;h=80#120,80,80,80)))",
    ),
    (
      "wrapped_row_within_align_items_flex_start__content_box_ltr", "1|M,M|(bs=c;pos=a;w=200;h=200;ai=fs;fd=c#0,0,200,200(bs=c;pos=r;fw=w#0,0,200,160(bs=c;pos=r;w=150;h=80#0,0,150,80)(bs=c;pos=r;w=80;h=80#0,80,80,80)))",
    ),
    (
      "wrapped_row_within_align_items_flex_start__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=200;h=200;ai=fs;fd=c#0,0,200,200(dir=r;bs=c;pos=r;fw=w#0,0,200,160(dir=r;bs=c;pos=r;w=150;h=80#50,0,150,80)(dir=r;bs=c;pos=r;w=80;h=80#120,80,80,80)))",
    ),
  ])
}

///|
test "gentest/flex/part_grid" {
  run_gentest_suite([
    (
      "aspect_ratio_flex_column_fill_width_flex__border_box_ltr", "1|M,M|(d=g;pos=a;w=100;h=100;fd=c#0,0,100,100(pos=r;h=50;ar=2#0,0,100,50))",
    ),
    (
      "aspect_ratio_flex_column_fill_width_flex__border_box_rtl", "1|M,M|(d=g;dir=r;pos=a;w=100;h=100;fd=c#0,0,100,100(dir=r;pos=r;h=50;ar=2#0,0,100,50))",
    ),
    (
      "aspect_ratio_flex_column_fill_width_flex__content_box_ltr", "1|M,M|(d=g;bs=c;pos=a;w=100;h=100;fd=c#0,0,100,100(bs=c;pos=r;h=50;ar=2#0,0,100,50))",
    ),
    (
      "aspect_ratio_flex_column_fill_width_flex__content_box_rtl", "1|M,M|(d=g;dir=r;bs=c;pos=a;w=100;h=100;fd=c#0,0,100,100(dir=r;bs=c;pos=r;h=50;ar=2#0,0,100,50))",
    ),
    (
      "aspect_ratio_flex_row_fill_width_flex__border_box_ltr", "1|M,M|(d=g;pos=a;w=100;h=100;ai=s#0,0,100,100(pos=r;h=50;ar=2#0,0,100,50))",
    ),
    (
      "aspect_ratio_flex_row_fill_width_flex__border_box_rtl", "1|M,M|(d=g;dir=r;pos=a;w=100;h=100;ai=s#0,0,100,100(dir=r;pos=r;h=50;ar=2#0,0,100,50))",
    ),
    (
      "aspect_ratio_flex_row_fill_width_flex__content_box_ltr", "1|M,M|(d=g;bs=c;pos=a;w=100;h=100;ai=s#0,0,100,100(bs=c;pos=r;h=50;ar=2#0,0,100,50))",
    ),
    (
      "aspect_ratio_flex_row_fill_width_flex__content_box_rtl", "1|M,M|(d=g;dir=r;bs=c;pos=a;w=100;h=100;ai=s#0,0,100,100(dir=r;bs=c;pos=r;h=50;ar=2#0,0,100,50))",
    ),
    (
      "bevy_issue_10343_grid__border_box_ltr", "1|M,M|(pos=a;w=100;h=100;jc=sa;fd=c#0,0,100,100(pos=r#0,0,100,210(d=g;pos=r;w=200;h=200;mt=5;mr=5;mb=5;ml=5#5,5,90,200(pos=r#0,0,90,200))))",
    ),
    (
      "bevy_issue_10343_grid__border_box_rtl", "1|M,M|(dir=r;pos=a;w=100;h=100;jc=sa;fd=c#0,0,100,100(dir=r;pos=r#0,0,100,210(d=g;dir=r;pos=r;w=200;h=200;mt=5;mr=5;mb=5;ml=5#5,5,90,200(dir=r;pos=r#0,0,90,200))))",
    ),
    (
      "bevy_issue_10343_grid__content_box_ltr", "1|M,M|(bs=c;pos=a;w=100;h=100;jc=sa;fd=c#0,0,100,100(bs=c;pos=r#0,0,100,210(d=g;bs=c;pos=r;w=200;h=200;mt=5;mr=5;mb=5;ml=5#5,5,90,200(bs=c;pos=r#0,0,90,200))))",
    ),
    (
      "bevy_issue_10343_grid__content_box_rtl", "1|M,M|(dir=r;bs=c;pos=a;w=100;h=100;jc=sa;fd=c#0,0,100,100(dir=r;bs=c;pos=r#0,0,100,210(d=g;dir=r;bs=c;pos=r;w=200;h=200;mt=5;mr=5;mb=5;ml=5#5,5,90,200(dir=r;bs=c;pos=r#0,0,90,200))))",
    ),
    (
      "bevy_issue_21240__border_box_ltr", "1|M,M|(d=g;pos=a;pt=8;pr=8;pb=8;pl=8;cg=8;rg=8;gtr=40 40 40;gtc=40 40 40 40#0,0,200,152(pos=r#8,8,40,40)(pos=r#56,8,40,40)(pos=r#104,8,40,40)(pos=r#152,8,40,40)(pos=r;gcs=1;gce=-1#8,56,184,40)(pos=r;gcs=1;gce=s:4#8,104,184,40))",
    ),
    (
      "bevy_issue_21240__border_box_rtl", "1|M,M|(d=g;dir=r;pos=a;pt=8;pr=8;pb=8;pl=8;cg=8;rg=8;gtr=40 40 40;gtc=40 40 40 40#0,0,200,152(dir=r;pos=r#152,8,40,40)(dir=r;pos=r#104,8,40,40)(dir=r;pos=r#56,8,40,40)(dir=r;pos=r#8,8,40,40)(dir=r;pos=r;gcs=1;gce=-1#8,56,184,40)(dir=r;pos=r;gcs=1;gce=s:4#8,104,184,40))",
    ),
    (
      "bevy_issue_21240__content_box_ltr", "1|M,M|(d=g;bs=c;pos=a;pt=8;pr=8;pb=8;pl=8;cg=8;rg=8;gtr=40 40 40;gtc=40 40 40 40#0,0,200,152(bs=c;pos=r#8,8,40,40)(bs=c;pos=r#56,8,40,40)(bs=c;pos=r#104,8,40,40)(bs=c;pos=r#152,8,40,40)(bs=c;pos=r;gcs=1;gce=-1#8,56,184,40)(bs=c;pos=r;gcs=1;gce=s:4#8,104,184,40))",
    ),
    (
      "bevy_issue_21240__content_box_rtl", "1|M,M|(d=g;dir=r;bs=c;pos=a;pt=8;pr=8;pb=8;pl=8;cg=8;rg=8;gtr=40 40 40;gtc=40 40 40 40#0,0,200,152(dir=r;bs=c;pos=r#152,8,40,40)(dir=r;bs=c;pos=r#104,8,40,40)(dir=r;bs=c;pos=r#56,8,40,40)(dir=r;bs=c;pos=r#8,8,40,40)(dir=r;bs=c;pos=r;gcs=1;gce=-1#8,56,184,40)(dir=r;bs=c;pos=r;gcs=1;gce=s:4#8,104,184,40))",
    ),
    (
      "flex_column_align_start_shrink_to_fit_excludes_margin__border_box_ltr", "1|M,M|(d=b;pos=a#0,0,100,120(pos=r;w=100;fd=c#0,0,100,30(pos=r;ml=20;as=fs;tx=2.2.2.2.2.2.2.2.2.2#20,0,80,30))(pos=r;w=100;fd=c#0,30,100,30(pos=r;ml=20;as=fs;fw=w#20,0,80,30(pos=r;w=20;h=10;fs=0#0,0,20,10)(pos=r;w=20;h=10;fs=0#20,0,20,10)(pos=r;w=20;h=10;fs=0#40,0,20,10)(pos=r;w=20;h=10;fs=0#60,0,20,10)(pos=r;w=20;h=10;fs=0#0,10,20,10)(pos=r;w=20;h=10;fs=0#20,10,20,10)(pos=r;w=20;h=10;fs=0#40,10,20,10)(pos=r;w=20;h=10;fs=0#60,10,20,10)(pos=r;w=20;h=10;fs=0#0,20,20,10)(pos=r;w=20;h=10;fs=0#20,20,20,10)))(pos=r;w=100;fd=c#0,60,100,30(d=b;pos=r;ml=20;as=fs#20,0,80,30(pos=r;tx=2.2.2.2.2.2.2.2.2.2#0,0,80,30)))(pos=r;w=100;fd=c#0,90,100,30(d=g;pos=r;ml=20;as=fs#20,0,80,30(pos=r;tx=2.2.2.2.2.2.2.2.2.2#0,0,80,30))))",
    ),
    (
      "flex_column_align_start_shrink_to_fit_excludes_margin__border_box_rtl", "1|M,M|(d=b;dir=r;pos=a#0,0,100,120(dir=r;pos=r;w=100;fd=c#0,0,100,30(dir=r;pos=r;ml=20;as=fs;tx=2.2.2.2.2.2.2.2.2.2#20,0,80,30))(dir=r;pos=r;w=100;fd=c#0,30,100,30(dir=r;pos=r;ml=20;as=fs;fw=w#20,0,80,30(dir=r;pos=r;w=20;h=10;fs=0#60,0,20,10)(dir=r;pos=r;w=20;h=10;fs=0#40,0,20,10)(dir=r;pos=r;w=20;h=10;fs=0#20,0,20,10)(dir=r;pos=r;w=20;h=10;fs=0#0,0,20,10)(dir=r;pos=r;w=20;h=10;fs=0#60,10,20,10)(dir=r;pos=r;w=20;h=10;fs=0#40,10,20,10)(dir=r;pos=r;w=20;h=10;fs=0#20,10,20,10)(dir=r;pos=r;w=20;h=10;fs=0#0,10,20,10)(dir=r;pos=r;w=20;h=10;fs=0#60,20,20,10)(dir=r;pos=r;w=20;h=10;fs=0#40,20,20,10)))(dir=r;pos=r;w=100;fd=c#0,60,100,30(d=b;dir=r;pos=r;ml=20;as=fs#20,0,80,30(dir=r;pos=r;tx=2.2.2.2.2.2.2.2.2.2#0,0,80,30)))(dir=r;pos=r;w=100;fd=c#0,90,100,30(d=g;dir=r;pos=r;ml=20;as=fs#20,0,80,30(dir=r;pos=r;tx=2.2.2.2.2.2.2.2.2.2#0,0,80,30))))",
    ),
    (
      "flex_column_align_start_shrink_to_fit_excludes_margin__content_box_ltr", "1|M,M|(d=b;bs=c;pos=a#0,0,100,120(bs=c;pos=r;w=100;fd=c#0,0,100,30(bs=c;pos=r;ml=20;as=fs;tx=2.2.2.2.2.2.2.2.2.2#20,0,80,30))(bs=c;pos=r;w=100;fd=c#0,30,100,30(bs=c;pos=r;ml=20;as=fs;fw=w#20,0,80,30(bs=c;pos=r;w=20;h=10;fs=0#0,0,20,10)(bs=c;pos=r;w=20;h=10;fs=0#20,0,20,10)(bs=c;pos=r;w=20;h=10;fs=0#40,0,20,10)(bs=c;pos=r;w=20;h=10;fs=0#60,0,20,10)(bs=c;pos=r;w=20;h=10;fs=0#0,10,20,10)(bs=c;pos=r;w=20;h=10;fs=0#20,10,20,10)(bs=c;pos=r;w=20;h=10;fs=0#40,10,20,10)(bs=c;pos=r;w=20;h=10;fs=0#60,10,20,10)(bs=c;pos=r;w=20;h=10;fs=0#0,20,20,10)(bs=c;pos=r;w=20;h=10;fs=0#20,20,20,10)))(bs=c;pos=r;w=100;fd=c#0,60,100,30(d=b;bs=c;pos=r;ml=20;as=fs#20,0,80,30(bs=c;pos=r;tx=2.2.2.2.2.2.2.2.2.2#0,0,80,30)))(bs=c;pos=r;w=100;fd=c#0,90,100,30(d=g;bs=c;pos=r;ml=20;as=fs#20,0,80,30(bs=c;pos=r;tx=2.2.2.2.2.2.2.2.2.2#0,0,80,30))))",
    ),
    (
      "flex_column_align_start_shrink_to_fit_excludes_margin__content_box_rtl", "1|M,M|(d=b;dir=r;bs=c;pos=a#0,0,100,120(dir=r;bs=c;pos=r;w=100;fd=c#0,0,100,30(dir=r;bs=c;pos=r;ml=20;as=fs;tx=2.2.2.2.2.2.2.2.2.2#20,0,80,30))(dir=r;bs=c;pos=r;w=100;fd=c#0,30,100,30(dir=r;bs=c;pos=r;ml=20;as=fs;fw=w#20,0,80,30(dir=r;bs=c;pos=r;w=20;h=10;fs=0#60,0,20,10)(dir=r;bs=c;pos=r;w=20;h=10;fs=0#40,0,20,10)(dir=r;bs=c;pos=r;w=20;h=10;fs=0#20,0,20,10)(dir=r;bs=c;pos=r;w=20;h=10;fs=0#0,0,20,10)(dir=r;bs=c;pos=r;w=20;h=10;fs=0#60,10,20,10)(dir=r;bs=c;pos=r;w=20;h=10;fs=0#40,10,20,10)(dir=r;bs=c;pos=r;w=20;h=10;fs=0#20,10,20,10)(dir=r;bs=c;pos=r;w=20;h=10;fs=0#0,10,20,10)(dir=r;bs=c;pos=r;w=20;h=10;fs=0#60,20,20,10)(dir=r;bs=c;pos=r;w=20;h=10;fs=0#40,20,20,10)))(dir=r;bs=c;pos=r;w=100;fd=c#0,60,100,30(d=b;dir=r;bs=c;pos=r;ml=20;as=fs#20,0,80,30(dir=r;bs=c;pos=r;tx=2.2.2.2.2.2.2.2.2.2#0,0,80,30)))(dir=r;bs=c;pos=r;w=100;fd=c#0,90,100,30(d=g;dir=r;bs=c;pos=r;ml=20;as=fs#20,0,80,30(dir=r;bs=c;pos=r;tx=2.2.2.2.2.2.2.2.2.2#0,0,80,30))))",
    ),
    (
      "flex_container_baseline_column_scroll_container_clamped__border_box_ltr",
      "1|M,M|(pos=a;w=200;h=100;ai=b#0,0,200,100(pos=r;w=100;h=50;ai=fs;fd=c#0,0,100,50(d=g;ox=h;oy=h;sb=15;pos=r;w=30;h=10#0,0,30,10,0,20(pos=r;w=30;h=30#0,0,30,30)))(pos=r;w=10;h=10#100,0,10,10))",
    ),
    (
      "flex_container_baseline_column_scroll_container_clamped__border_box_rtl",
      "1|M,M|(dir=r;pos=a;w=200;h=100;ai=b#0,0,200,100(dir=r;pos=r;w=100;h=50;ai=fs;fd=c#100,0,100,50(d=g;dir=r;ox=h;oy=h;sb=15;pos=r;w=30;h=10#70,0,30,10,0,20(dir=r;pos=r;w=30;h=30#0,0,30,30)))(dir=r;pos=r;w=10;h=10#90,0,10,10))",
    ),
    (
      "flex_container_baseline_column_scroll_container_clamped__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=200;h=100;ai=b#0,0,200,100(bs=c;pos=r;w=100;h=50;ai=fs;fd=c#0,0,100,50(d=g;bs=c;ox=h;oy=h;sb=15;pos=r;w=30;h=10#0,0,30,10,0,20(bs=c;pos=r;w=30;h=30#0,0,30,30)))(bs=c;pos=r;w=10;h=10#100,0,10,10))",
    ),
    (
      "flex_container_baseline_column_scroll_container_clamped__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=200;h=100;ai=b#0,0,200,100(dir=r;bs=c;pos=r;w=100;h=50;ai=fs;fd=c#100,0,100,50(d=g;dir=r;bs=c;ox=h;oy=h;sb=15;pos=r;w=30;h=10#70,0,30,10,0,20(dir=r;bs=c;pos=r;w=30;h=30#0,0,30,30)))(dir=r;bs=c;pos=r;w=10;h=10#90,0,10,10))",
    ),
    (
      "flex_percent_child_of_stretched_grid_item_in_auto_height_row_resolves__border_box_ltr",
      "1|M,M|(pos=a;w=200#0,0,200,100(d=g;pos=r;w=100#0,0,100,100(d=b;pos=r;w=20;h=50%#0,0,20,50(d=b;pos=r;h=10#0,0,20,10)))(d=b;pos=r;w=50;h=100#100,0,50,100))",
    ),
    (
      "flex_percent_child_of_stretched_grid_item_in_auto_height_row_resolves__border_box_rtl",
      "1|M,M|(dir=r;pos=a;w=200#0,0,200,100(d=g;dir=r;pos=r;w=100#100,0,100,100(d=b;dir=r;pos=r;w=20;h=50%#80,0,20,50(d=b;dir=r;pos=r;h=10#0,0,20,10)))(d=b;dir=r;pos=r;w=50;h=100#50,0,50,100))",
    ),
    (
      "flex_percent_child_of_stretched_grid_item_in_auto_height_row_resolves__content_box_ltr",
      "1|M,M|(bs=c;pos=a;w=200#0,0,200,100(d=g;bs=c;pos=r;w=100#0,0,100,100(d=b;bs=c;pos=r;w=20;h=50%#0,0,20,50(d=b;bs=c;pos=r;h=10#0,0,20,10)))(d=b;bs=c;pos=r;w=50;h=100#100,0,50,100))",
    ),
    (
      "flex_percent_child_of_stretched_grid_item_in_auto_height_row_resolves__content_box_rtl",
      "1|M,M|(dir=r;bs=c;pos=a;w=200#0,0,200,100(d=g;dir=r;bs=c;pos=r;w=100#100,0,100,100(d=b;dir=r;bs=c;pos=r;w=20;h=50%#80,0,20,50(d=b;dir=r;bs=c;pos=r;h=10#0,0,20,10)))(d=b;dir=r;bs=c;pos=r;w=50;h=100#50,0,50,100))",
    ),
  ])
}
