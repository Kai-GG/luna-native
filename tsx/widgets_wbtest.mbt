///|
test "Image lowers to core.image with a static or bound source" {
  let code = gen(
    "", "<Image id=\"pic\" src={encodedImage(png)} fit=\"cover\" />",
  )
  assert_true(has(code, "@core.image(1, @core.Encoded(png), fit=@core.Cover)"))
  assert_false(has(code, "bind_image"))
  let code = gen(
    "  const [s, setS] = createSignal(0)\n", "<Image src={s() == 0 ? encodedImage(a) : encodedImage(b)} />",
  )
  assert_true(has(code, "rt.bind_image(1, fn() {"))
  assert_true(has(code, "@core.image(1, @core.Empty)"))
  // a fit that is not a literal is computed at run time
  let code = gen(
    "  const [m, setM] = createSignal(\"fill\")\n", "<Image src={encodedImage(a)} fit={m()} />",
  )
  assert_true(
    has(code, "rt.bind_image_fit(1, fn() { @core.image_fit_of(m.get()) })"),
  )
  let code = gen("", "<Image src={encodedImage(a)} fit={\"none\"} />")
  assert_true(has(code, "fit=@core.image_fit_of(\"none\")"))
  // load and error handlers share one dispatch arm
  let code = gen(
    "  const [n, setN] = createSignal(0)\n", "<Image src={encodedImage(a)} onLoad={(w, h) => setN(w + h)} onError={() => setN(-1)} />",
  )
  assert_true(has(code, "self.imgload[1] = fn(w, h) {"))
  assert_true(has(code, "self.imgerr[1] = fn() {"))
  assert_true(has(code, "ImageDecoded(id, w, h) => if w > 0 {"))
  // a handler that ignores its arguments is adapted
  let code = gen(
    "", "<Image src={encodedImage(a)} onLoad={() => println(\"x\")} />",
  )
  assert_true(has(code, "fn(_, _) {"))
}

///|
test "Image diagnostics carry file:line:col" {
  let bad = gen("", "<Image src={encodedImage(a)} fit=\"stretch\" />")
  assert_true(has(bad, "ERROR t.tsx:"))
  assert_true(
    has(
      bad, "unknown fit \"stretch\"; expected one of \"contain\", \"cover\", \"fill\", \"none\"",
    ),
  )
  let bad = gen("", "<Image />")
  assert_true(has(bad, "<Image> needs src={encodedImage(bytes)}"))
  let bad = gen("", "<Image src={encodedImage(a)} width={3} />")
  assert_true(has(bad, "unknown prop 'width' on <Image>"))
  let bad = gen("", "<Image src={encodedImage(a)}>hello</Image>")
  assert_true(has(bad, "<Image> takes no children"))
}

///|
test "Select, Progress and Slider lower to their constructors and bindings" {
  let code = gen(
    "  const [i, setI] = createSignal(1)\n  const [v, setV] = createSignal(0.5)\n",
    "<Column><Select options={[\"a\", \"b\"]} selected={i()} onChange={k => setI(k)} /><Progress value={v()} /><Slider value={v()} min={0.0} max={2.0} step={0.5} onChange={x => setV(x)} disabled={i() == 0} /></Column>",
  )
  assert_true(has(code, "@core.select(2, [\"a\", \"b\"])"))
  assert_true(has(code, "rt.bind_selected(2, fn() { i.get() })"))
  assert_true(has(code, "self.option[2] = fn(k) { i.set(k) }"))
  assert_true(has(code, "@core.progress(3)"))
  assert_true(has(code, "rt.bind_value(3, fn() { v.get() })"))
  assert_true(has(code, "@core.slider(4, min=0.0, max=2.0, step=0.5)"))
  assert_true(has(code, "rt.bind_value(4, fn() { v.get() })"))
  assert_true(has(code, "rt.bind_enabled(4, fn() { !(i.get() == 0) })"))
  assert_true(has(code, "self.slide[4] = fn(x) { v.set(x) }"))
  assert_true(
    has(code, "OptionSelected(id, index) => match self.option.get(id) {"),
  )
  assert_true(
    has(code, "ValueChanged(id, value) => match self.slide.get(id) {"),
  )
  // static values stay in the skeleton
  let code = gen(
    "", "<Column><Select options={[\"x\"]} selected={0} /><Progress value={0.25} indeterminate={false} /><Slider value={1.0} max={4.0} /></Column>",
  )
  assert_true(has(code, "@core.select(2, [\"x\"], selected=0)"))
  assert_true(has(code, "@core.progress(3, value=0.25, indeterminate=false)"))
  assert_true(has(code, "@core.slider(4, max=4.0, value=1.0)"))
  assert_false(has(code, "bind_"))
  // a reactive range is one binding; omitted parts use the defaults
  let code = gen(
    "  const [hi, setHi] = createSignal(10.0)\n", "<Slider max={hi()} />",
  )
  assert_true(has(code, "rt.bind_range(1, fn() { (0.0, hi.get(), 0.0) })"))
  // indeterminate is bound on its own
  let code = gen(
    "  const [b, setB] = createSignal(false)\n", "<Progress indeterminate={b()} />",
  )
  assert_true(has(code, "rt.bind_indeterminate(1, fn() { b.get() })"))
}

///|
test "Select, Progress and Slider diagnostics" {
  assert_true(has(gen("", "<Select />"), "<Select> needs options="))
  assert_true(
    has(
      gen("", "<Select options={[]} id={3} />"),
      "'id' must be a string literal",
    ),
  )
  assert_true(
    has(gen("", "<Progress max={3} />"), "unknown prop 'max' on <Progress>"),
  )
  assert_true(
    has(
      gen("", "<Slider onClick={() => 1} />"),
      "unknown prop 'onClick' on <Slider>",
    ),
  )
  assert_true(has(gen("", "<Slider>x</Slider>"), "<Slider> takes no children"))
}

///|
test "a ContextMenu attaches to the element it is written in" {
  let code = gen(
    "  const [n, setN] = createSignal(0)\n", "<Column><Text id=\"t\">Right click<ContextMenu><MenuItem id=\"c\" shortcut=\"c\" onSelect={() => setN(1)}>Copy</MenuItem><MenuSeparator /><MenuItem id=\"d\" disabled={true}>Off</MenuItem></ContextMenu></Text></Column>",
  )
  assert_true(has(code, "@core.label(2, \"Right click\", menu=["))
  assert_true(has(code, "@core.menu_item(3, \"Copy\", shortcut=\"c\")"))
  assert_true(has(code, "@core.menu_separator()"))
  assert_true(has(code, "@core.menu_item(4, \"Off\", enabled=!(true))"))
  assert_true(has(code, "self.menu[3] = fn() { n.set(1) }"))
  // containers, buttons and the new widgets take one too
  let code = gen(
    "", "<Row><ContextMenu><MenuItem id=\"a\">A</MenuItem></ContextMenu><Button>b<ContextMenu><MenuItem id=\"b\">B</MenuItem></ContextMenu></Button><Image src={encodedImage(x)}><ContextMenu><MenuItem id=\"i\">I</MenuItem></ContextMenu></Image></Row>",
  )
  assert_false(has(code, "ERROR"))
  assert_eq(code.split("menu=[").count(), 4)
  // inside a For row the items get run-time ids
  let code = gen(
    "  const [l, setL] = createSignal([1, 2])\n", "<For each={l()} key={i => i}>{item => <Text>{`${item()}`}<ContextMenu><MenuItem onSelect={() => println(\"x\")}>Hi</MenuItem></ContextMenu></Text>}</For>",
  )
  assert_true(has(code, "rt.on_cleanup(fn() { self.menu.remove("))
  assert_true(has(code, "@core.menu_item(_id"))
}

///|
test "ContextMenu diagnostics" {
  let bad = gen(
    "", "<Column><ContextMenu><MenuItem id=\"a\">A</MenuItem></ContextMenu><ContextMenu></ContextMenu></Column>",
  )
  assert_true(has(bad, "an element can have only one <ContextMenu>"))
  let bad = gen(
    "", "<Column><ContextMenu><Button>x</Button></ContextMenu></Column>",
  )
  assert_true(
    has(
      bad, "only <MenuItem> and <MenuSeparator> may appear inside <ContextMenu>",
    ),
  )
  let bad = gen("", "<Column><ContextMenu title=\"x\"></ContextMenu></Column>")
  assert_true(has(bad, "unknown prop 'title' on <ContextMenu>"))
  let bad = gen(
    "", "<ContextMenu><MenuItem id=\"a\">A</MenuItem></ContextMenu>",
  )
  assert_true(
    has(bad, "<ContextMenu> belongs inside the element it opens on right click"),
  )
  let bad = gen(
    "", "<Column><ContextMenu><MenuItem id=\"a\" onSelect=\"oops\">A</MenuItem></ContextMenu></Column>",
  )
  assert_true(has(bad, "'onSelect' needs a function"))
}

///|
test "Shortcut lowers to a window shortcut and a handler" {
  let code = gen(
    "  const [n, setN] = createSignal(0)\n", "<Shortcut keys=\"Mod+S\" onTrigger={() => setN(n() + 1)} /><Shortcut keys=\"Ctrl+Shift+z\" onPress={() => setN(0)} /><Column><Label>x</Label></Column>",
  )
  assert_true(has(code, "shortcuts=["))
  assert_true(has(code, "@core.shortcut(1, \"Mod+S\")"))
  assert_true(has(code, "@core.shortcut(2, \"Ctrl+Shift+z\")"))
  assert_true(has(code, "self.shortcut[1] = fn() { n.set(n.get() + 1) }"))
  assert_true(
    has(code, "ShortcutActivated(id) => match self.shortcut.get(id) {"),
  )
  assert_false(has(code, "ERROR"))
}

///|
test "Shortcut diagnostics" {
  let ok = fn(keys : String) {
    !has(
      gen(
        "",
        "<Shortcut keys=\"" +
        keys +
        "\" onTrigger={() => println(\"x\")} /><Column />",
      ),
      "ERROR",
    )
  }
  assert_true(ok("Mod+S"))
  assert_true(ok("Alt+F4"))
  assert_true(ok("Escape"))
  assert_true(ok("F5"))
  assert_true(ok("Ctrl+Alt+Shift+Meta+Q"))
  assert_false(ok("S"))
  assert_false(ok("Shift+S"))
  assert_false(ok("Hyper+S"))
  assert_false(ok("Mod+"))
  assert_false(ok("Mod+Tab"))
  assert_false(ok("Mod+F13"))
  let bad = gen(
    "", "<Shortcut keys=\"S\" onTrigger={() => println(\"x\")} /><Column />",
  )
  assert_true(has(bad, "ERROR t.tsx:"))
  assert_true(has(bad, "shortcut \"S\" needs Mod, Ctrl, Alt or Meta"))
  assert_true(
    has(
      gen("", "<Shortcut onTrigger={() => println(\"x\")} /><Column />"),
      "<Shortcut> needs keys=",
    ),
  )
  assert_true(
    has(
      gen("", "<Shortcut keys=\"Mod+S\" /><Column />"),
      "<Shortcut> needs an onTrigger",
    ),
  )
  assert_true(
    has(
      gen("", "<Shortcut keys={k} onTrigger={() => 1} /><Column />"),
      "keys must be a string literal",
    ),
  )
  assert_true(
    has(
      gen(
        "", "<Column><Shortcut keys=\"Mod+S\" onTrigger={() => 1} /></Column>",
      ),
      "<Shortcut> is only allowed directly inside <Window>",
    ),
  )
}
