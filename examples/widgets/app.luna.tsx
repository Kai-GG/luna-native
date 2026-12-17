// The widgets gallery of Luna v0.4: Image (PNG, JPEG, raw RGBA), Select,
// Progress, Slider, context menus, keyboard shortcuts and a keyed <For> whose
// reordering moves the native widgets instead of recreating them. `luna-tsx`
// compiles this file to `app.gen.mbt` (checked in; CI runs `luna-tsx --check`):
//   moon run cmd/luna-tsx -- examples/widgets/app.luna.tsx
import { createSignal, createMemo, Show, For } from "luna";

mbt`
#derive(Eq)
pub struct Item {
  id : Int
  name : String
}
`;

export default function WidgetsApp() {
  const themeNames = ["Light", "Dark", "System"];
  const [theme, setTheme] = createSignal(0);
  const [volume, setVolume] = createSignal(40.0);
  const [busy, setBusy] = createSignal(false);
  const [fit, setFit] = createSignal("cover");
  const [pngNote, setPngNote] = createSignal("png: waiting");
  const [jpegNote, setJpegNote] = createSignal("jpeg: waiting");
  const [badNote, setBadNote] = createSignal("corrupt: waiting");
  const [menuNote, setMenuNote] = createSignal("menu: none");
  const [saves, setSaves] = createSignal(0);
  const [items, setItems] = createSignal<Array<Item>>([
    { id: 1, name: "alpha" },
    { id: 2, name: "beta" },
    { id: 3, name: "gamma" },
    { id: 4, name: "delta" },
  ]);

  const order = createMemo(() => items().map(i => i.name));
  const percent = createMemo(() => volume() / 100.0);

  function reverse() {
    setItems(list => list.rev());
  }

  function rotate() {
    setItems(list => [...list.filter(i => i.id != list[0].id), list[0]]);
  }

  return (
    <Window title="Luna Widgets" width={520} height={640} onKeyDown={(key, _mods) => {
      if (key == "Escape") {
        setMenuNote("menu: escape");
      }
    }}>
      <Menu title="Demo">
        <MenuItem id="menu_reset" shortcut="r" onSelect={() => setVolume(40.0)}>Reset volume</MenuItem>
      </Menu>
      <Shortcut keys="Mod+S" onTrigger={() => setSaves(n => n + 1)} />
      <Shortcut keys="Mod+Shift+Z" onTrigger={() => setSaves(0)} />
      <Column id="root" style={{ padding: 10, gap: 8, backgroundColor: palette().surface }}>
        <Text id="title" style={{ fontSize: 20, fontWeight: "bold", color: palette().text }}>Widgets</Text>

        <Row id="images" style={{ gap: 8, alignItems: "center" }}>
          <Image
            id="img_png"
            src={encodedImage(sample_png)}
            style={{ width: 96, height: 48, borderWidth: 1, borderColor: palette().border }}
            onLoad={(w, h) => setPngNote(`png: ${w}x${h}`)}
          />
          <Image
            id="img_jpeg"
            src={encodedImage(sample_jpeg)}
            fit={fit()}
            style={{ width: 64, height: 64, borderRadius: 8 }}
            onLoad={(w, h) => setJpegNote(`jpeg: ${w}x${h}`)}
          />
          <Image id="img_rgba" src={card_rgba()} fit="fill" style={{ width: 48, height: 48 }} />
          <Image
            id="img_bad"
            src={encodedImage(corrupt_png)}
            style={{ width: 32, height: 32 }}
            onError={() => setBadNote("corrupt: rejected")}
          />
          <Image id="img_natural" src={encodedImage(sample_png)} />
        </Row>
        <Text id="png_note" style={{ fontSize: 12, color: palette().muted }}>{pngNote()}</Text>
        <Text id="jpeg_note" style={{ fontSize: 12, color: palette().muted }}>{jpegNote()}</Text>
        <Text id="bad_note" style={{ fontSize: 12, color: palette().muted }}>{badNote()}</Text>
        <Button id="fit_button" onClick={() => setFit(fit() == "cover" ? "contain" : "cover")}>
          {`Fit: ${fit()}`}
        </Button>

        <Row style={{ gap: 8, alignItems: "center" }}>
          <Text style={{ color: palette().text }}>Theme</Text>
          <Select
            id="theme_select"
            options={themeNames}
            selected={theme()}
            onChange={i => setTheme(i)}
            style={{ flexGrow: 1 }}
          />
        </Row>
        <Text id="theme_note" style={{ color: palette().text }}>{`Theme: ${themeNames[theme()]}`}</Text>

        <Slider id="volume" value={volume()} min={0.0} max={100.0} step={5.0} onChange={v => setVolume(v)} />
        <Text id="volume_note" style={{ color: palette().text }}>{`Volume: ${volume()}`}</Text>
        <Progress id="volume_bar" value={percent()} />
        <Checkbox id="busy_box" checked={busy()} onToggle={v => setBusy(v)}>Busy</Checkbox>
        <Progress id="busy_bar" indeterminate={busy()} />

        <Text id="menu_target" style={{ color: palette().text, padding: 6, borderWidth: 1, borderColor: palette().border }}>
          Right-click this text
          <ContextMenu>
            <MenuItem id="ctx_copy" shortcut="c" onSelect={() => setMenuNote("menu: copy")}>Copy</MenuItem>
            <MenuSeparator />
            <MenuItem id="ctx_paste" shortcut="v" onSelect={() => setMenuNote("menu: paste")}>Paste</MenuItem>
            <MenuItem id="ctx_off" disabled={true}>Unavailable</MenuItem>
          </ContextMenu>
        </Text>
        <Text id="menu_note" style={{ color: palette().text }}>{menuNote()}</Text>
        <Text id="save_note" style={{ color: palette().text }}>{`Saved ${saves()} times (Mod+S, undo Mod+Shift+Z)`}</Text>

        <Row style={{ gap: 8 }}>
          <Button id="reverse_button" onClick={reverse}>Reverse</Button>
          <Button id="rotate_button" onClick={rotate}>Rotate</Button>
        </Row>
        <Text id="order_note" style={{ color: palette().text }}>{`Order: ${order().join(",")}`}</Text>
        <Column id="rows" style={{ gap: 4 }}>
          <For id="list" each={items()} key={i => i.id}>
            {item => (
              <Row style={{ gap: 6, alignItems: "center" }}>
                <Input style={{ flexGrow: 1 }} />
                <Text style={{ color: palette().text }}>{item().name}</Text>
              </Row>
            )}
          </For>
        </Column>
      </Column>
    </Window>
  );
}
