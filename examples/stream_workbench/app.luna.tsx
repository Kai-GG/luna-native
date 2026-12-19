// Luna Stream & Log Workbench: the v0.5.0 flagship, a real cross-platform
// desktop tool written in TSX. It connects to a Server-Sent Events (or
// chunked text / NDJSON) endpoint through the platform HTTP stack's streaming
// API with live progress, an optional bearer token and a Stop button that
// cancels the transfer; lists every event in a <VirtualList> that stays smooth
// at 10,000+ rows; inspects the selected row in a <Tabs> panel beside a
// resizable <SplitPane>; keeps notes and the session in a JSON file; loads
// dropped .txt / .log / .jsonl files straight into the list; and talks to the
// system through a tray icon and native notifications (protocol v9).
//
// The UI is this file plus `components.luna.tsx` (compiled into one
// `app.gen.mbt`; CI runs `luna-tsx --check`):
//   moon run cmd/luna-tsx -- examples/stream_workbench/app.luna.tsx
// Data, streaming and persistence are plain MoonBit (model.mbt, stream.mbt,
// store.mbt, hooks.mbt, services.mbt).
import { createSignal, createMemo, createEffect, batch, Show } from "luna";
import { StatusPill, MetricCard, StreamRow, EmptyState } from "./components.luna.tsx";

export default function StreamWorkbench() {
  const [model, setModel] = createSignal<Model>(initial_model());
  const [url, setUrl] = createSignal("");
  const [token, setToken] = createSignal("");
  const [filterDraft, setFilterDraft] = createSignal("");
  const [filter, setFilter] = createSignal("");
  const [selected, setSelected] = createSignal(-1);
  const [tab, setTab] = createSignal("inspector");
  const [notes, setNotes] = createSignal("");
  const [trayOn, setTrayOn] = createSignal(false);
  const [trayClicks, setTrayClicks] = createSignal(0);
  const [files, setFiles] = createSignal<string[]>([]);
  const [saved, setSaved] = createSignal<Store>(default_store());
  const [flash, setFlash] = createSignal("Starting...");

  const store = createMemo(() => Store::{ url: url(), filter: filter(), notes: notes(), tray: trayOn() });
  const dirty = createMemo(() => store() != saved());
  const running = createMemo(() => is_running(model()));
  const visible = createMemo(() => filter_rows(model().rows, filter()));
  const link = createMemo(() => inspect_link(model().rows, selected()));
  const bannerText = createMemo(() => model().error);
  const windowTitle = createMemo(() => `Stream Workbench - ${phase_label(model())}${dirty() ? " *" : ""}`);

  // connect to the endpoint in the URL box: a connection already running is cancelled first
  function connect() {
    const problem = endpoint_error(url());
    if (problem != "") {
      setModel(m => model_failed(m, problem));
    } else {
      const target = endpoint_or_empty(url());
      setModel(m => model_begin(m, target));
      setFlash(`Connecting to ${target}`);
      start_stream(target, token(), ev => setModel(m => model_apply(m, ev)));
    }
  }

  function stop() {
    stop_stream();
    setModel(m => model_cancelled(m));
    setFlash("Stopped the stream");
  }

  function generate(n: number) {
    batch(() => {
      setSelected(-1);
      setModel(m => model_load(m, "bench", bench_items(n), `Loaded ${n} benchmark rows`));
    });
    setFlash(`Loaded ${n} benchmark rows: scroll the list, the window keeps a constant number of widgets`);
  }

  function clearRows() {
    batch(() => {
      setSelected(-1);
      setModel(m => model_clear(m));
    });
    setFlash("Cleared the list");
  }

  function dropFiles(paths: string[]) {
    setFlash(`Reading ${paths.length()} dropped file(s)...`);
    read_files_async(paths, loaded => {
      batch(() => {
        setSelected(-1);
        setModel(m => model_from_files(m, loaded));
        setFiles(loaded.map(f => base_name(f.path)));
        setTab("notes");
      });
      setFlash(model().note);
    });
  }

  function save() {
    const snapshot = store();
    setFlash("Saving...");
    save_store_async(snapshot, err => {
      if (err == "") {
        batch(() => {
          setSaved(snapshot);
          setFlash(`Saved to ${data_location()}`);
        });
      } else {
        setFlash(`Save failed: ${err}`);
      }
    });
  }

  function reload() {
    load_store_async(res => {
      batch(() => {
        setUrl(res.store.url);
        setFilter(res.store.filter);
        setFilterDraft(res.store.filter);
        setNotes(res.store.notes);
        setTrayOn(res.store.tray);
        setSaved(res.store);
        setFlash(res.message);
      });
    });
  }

  function exportSelected() {
    export_async(
      "inspect",
      export_text(notes(), inspect_title(model().rows, selected()), inspect_body(model().rows, selected())),
      r => setFlash(r.has_prefix("error: ") ? `Export failed: ${r}` : `Exported to ${r}`)
    );
  }

  function sendTestNotification() {
    notify("Luna Stream Workbench", `Test notification: ${model().events} events, ${model().rows.length()} rows`);
    setFlash("Sent a test notification (a headless or unbundled session shows none)");
  }

  // the tray icon follows the preference and the connection state
  createEffect(() => {
    if (trayOn()) {
      setTray(tray_spec(running()));
    } else {
      removeTray();
    }
  });

  // start-up: read the data file and pre-fill the endpoint
  on_ready(() => {
    load_store_async(res => {
      batch(() => {
        const start = initial_url(res.store.url);
        setUrl(start);
        setFilter(res.store.filter);
        setFilterDraft(res.store.filter);
        setNotes(res.store.notes);
        setTrayOn(res.store.tray);
        // the pre-filled endpoint (LUNA_STREAM_URL / fixture) is the baseline, not an unsaved edit
        setSaved(Store::{ url: start, filter: res.store.filter, notes: res.store.notes, tray: res.store.tray });
        setFlash(res.message);
      });
    });
  });

  return (
    <Window
      title={windowTitle()}
      width={1100}
      height={760}
      onFileDrop={paths => dropFiles(paths)}
      onTrayActivate={() => { setTrayClicks(trayClicks() + 1); setFlash(`Tray icon activated (${trayClicks()})`); }}
    >
      <Menu title="Stream">
        <MenuItem id="menu_connect" onSelect={() => connect()}>Connect</MenuItem>
        <MenuItem id="menu_stop" onSelect={() => stop()}>Stop</MenuItem>
        <MenuItem id="menu_bench" onSelect={() => generate(10000)}>Load 10,000 rows</MenuItem>
        <MenuSeparator />
        <MenuItem id="menu_save" onSelect={() => save()}>Save session</MenuItem>
        <MenuItem id="menu_reload" onSelect={() => reload()}>Reload session</MenuItem>
        <MenuItem id="menu_notify" onSelect={() => sendTestNotification()}>Send test notification</MenuItem>
        <MenuSeparator />
        <MenuItem id="menu_quit" onSelect={() => quit()}>Quit</MenuItem>
      </Menu>
      <Shortcut keys="Mod+Enter" onTrigger={() => connect()} />
      <Shortcut keys="Mod+S" onTrigger={() => save()} />
      <Shortcut keys="Mod+L" onTrigger={() => focus(id_url_input)} />
      <Shortcut keys="Mod+K" onTrigger={() => focus(id_filter_input)} />
      <Column id="root" style={{ padding: 12, gap: 8, backgroundColor: palette().surface }}>
        <Row id="header" style={{ gap: 10, alignItems: "center" }}>
          <Text id="app_title" style={{ fontSize: 20.0, fontWeight: "bold", color: palette().text, flexGrow: 1 }}>Stream & Log Workbench</Text>
          <StatusPill label={phase_label(model())} tone={phase_tone(model())} />
          <Text id="theme_note" style={{ fontSize: 12.0, color: palette().muted }}>{isDark() ? "Dark theme" : "Light theme"}</Text>
        </Row>

        <Row id="controls" style={{ gap: 8, alignItems: "center" }}>
          <Input
            id="url_input"
            value={url()}
            placeholder="https://... or fixture"
            onInput={t => setUrl(t)}
            onSubmit={() => connect()}
            style={{ flexGrow: 1, color: palette().text, backgroundColor: palette().input }}
          />
          <Input
            id="token_input"
            value={token()}
            password={true}
            placeholder="Optional Bearer token..."
            onInput={t => setToken(t)}
            onSubmit={() => connect()}
            style={{ width: 210, color: palette().text, backgroundColor: palette().input }}
          />
          <Button id="connect_button" enabled={!running()} onClick={() => connect()}>Connect</Button>
          <Button id="stop_button" enabled={running()} onClick={() => stop()}>Stop</Button>
        </Row>
        <Row id="progress_row" style={{ gap: 10, alignItems: "center" }}>
          <Progress id="stream_progress" value={progress_value(model())} indeterminate={progress_indeterminate(model())} style={{ flexGrow: 1 }} />
          <Text id="progress_text" style={{ fontSize: 12.0, color: palette().muted }}>{progress_text(model())}</Text>
        </Row>

        <Show when={bannerText() != ""}>
          <Row style={{
            gap: 8,
            padding: 8,
            alignItems: "center",
            borderRadius: 6,
            backgroundColor: palette().danger,
          }}>
            <Text style={{ color: palette().on_danger, flexGrow: 1, fontSize: 13.0 }}>{bannerText()}</Text>
            <Button onClick={() => setModel(m => model_dismiss_error(m))}>Dismiss</Button>
          </Row>
        </Show>

        <Row id="metrics" style={{ gap: 8 }}>
          <MetricCard label="Rows in the list" value={`${model().rows.length()}`} />
          <MetricCard label="Matching the filter" value={`${visible().length()}`} />
          <MetricCard label="Events this connection" value={`${model().events}`} live={running()} />
          <MetricCard label="Received" value={format_bytes(model().bytes)} live={running()} />
        </Row>

        <SplitPane id="split" initialRatio={0.56} minFirst={300} minSecond={320} style={{ flexGrow: 1 }}>
          <Column id="left" style={{ gap: 6, flexGrow: 1, minWidth: 0 }}>
            <Row id="list_controls" style={{ gap: 6, alignItems: "center" }}>
              <Input
                id="filter_input"
                value={filterDraft()}
                placeholder="Filter rows (Enter)..."
                onInput={t => setFilterDraft(t)}
                onSubmit={() => setFilter(filterDraft())}
                style={{ flexGrow: 1, color: palette().text, backgroundColor: palette().input }}
              />
              <Button id="bench_small_button" onClick={() => generate(5000)}>5,000 rows</Button>
              <Button id="bench_button" onClick={() => generate(10000)}>10,000 rows</Button>
              <Button id="clear_button" onClick={() => clearRows()}>Clear</Button>
            </Row>
            <Text id="list_count" style={{ fontSize: 12.0, color: palette().muted }}>{`${visible().length()} of ${model().rows.length()} rows`}</Text>
            <Show when={visible().length() == 0}>
              <EmptyState
                title={filter() == "" ? "No rows yet" : "No row matches the filter"}
                hint={filter() == "" ? "Connect to a stream, load benchmark rows, or drop a .log file here." : "Clear the filter box and press Enter."}
                busy={running() && model().rows.length() == 0}
              />
            </Show>
            <VirtualList
              id="row_list"
              each={visible()}
              key={r => r.id}
              itemHeight={28}
              overscan={4}
              viewport={420}
              style={{ flexGrow: 1, borderWidth: 1, borderColor: palette().border }}
            >
              {(row, _index) => (
                <StreamRow
                  id={row().id}
                  kind={row().kind}
                  text={row_summary(row())}
                  tone={row_tone(row())}
                  selected={selected() == row().id}
                  onPick={() => setSelected(row().id)}
                />
              )}
            </VirtualList>
          </Column>

          <Column id="right" style={{ gap: 6, flexGrow: 1, minWidth: 0 }}>
            <Tabs id="tabs" active={tab()} onChange={k => setTab(k)} style={{ flexGrow: 1 }}>
              <Tab id="inspector" label="Inspector">
                <Column style={{ gap: 6, flexGrow: 1, padding: 6 }}>
                  <Text style={{ fontSize: 15.0, fontWeight: "bold", color: palette().text }}>{inspect_title(model().rows, selected())}</Text>
                  <Text style={{ fontSize: 11.0, color: palette().muted }}>{inspect_meta(model().rows, selected())}</Text>
                  <Scroll style={{
                    flexGrow: 1,
                    padding: 6,
                    borderWidth: 1,
                    borderRadius: 6,
                    borderColor: palette().border,
                    backgroundColor: palette().card,
                  }}>
                    <Text style={{ fontSize: 12.0, fontFamily: "monospace", color: palette().text }}>{inspect_body(model().rows, selected())}</Text>
                  </Scroll>
                  <Row style={{ gap: 8, alignItems: "center" }}>
                    <Button enabled={link() != ""} onClick={() => openExternal(link())}>Open link</Button>
                    <Button enabled={selected() >= 0} onClick={() => setClipboard(inspect_body(model().rows, selected()))}>Copy</Button>
                    <Button enabled={selected() >= 0} onClick={() => exportSelected()}>Export</Button>
                    <Text style={{ fontSize: 11.0, color: palette().muted, flexGrow: 1 }}>{link() == "" ? "no link in this row" : link()}</Text>
                  </Row>
                </Column>
              </Tab>
              <Tab id="notes" label="Notes & Files">
                <Column style={{ gap: 6, flexGrow: 1, padding: 6 }}>
                  <Text style={{ fontSize: 12.0, fontWeight: "bold", color: palette().muted }}>SESSION NOTES (saved in the data file)</Text>
                  <Textarea

                    value={notes()}
                    onInput={t => setNotes(t)}
                    style={{ height: 150, color: palette().text, backgroundColor: palette().input }}
                  />
                  <Row style={{ gap: 8, alignItems: "center" }}>
                    <Button onClick={() => save()}>Save</Button>
                    <Button onClick={() => reload()}>Reload</Button>
                    <Text style={{
                      fontSize: 12.0,
                      fontWeight: "semibold",
                      color: dirty() ? palette().accent : palette().muted,
                      flexGrow: 1,
                    }}>{dirty() ? "Unsaved changes" : "All changes saved"}</Text>
                  </Row>
                  <Text style={{ fontSize: 12.0, fontWeight: "bold", color: palette().muted }}>LOADED FILES (drop .txt / .log / .jsonl on the window)</Text>
                  <Text style={{ fontSize: 12.0, color: palette().text }}>{files_text(files())}</Text>
                </Column>
              </Tab>
              <Tab id="settings" label="Settings & System">
                <Column style={{ gap: 8, flexGrow: 1, padding: 6 }}>
                  <Text style={{ fontSize: 12.0, fontWeight: "bold", color: palette().muted }}>STREAM</Text>
                  <Text style={{ fontSize: 12.0, color: palette().text }}>{endpoint_summary(url(), token())}</Text>
                  <Text style={{ fontSize: 12.0, fontWeight: "bold", color: palette().muted }}>SYSTEM</Text>
                  <Checkbox checked={trayOn()} onToggle={v => setTrayOn(v)}>Show the system tray icon</Checkbox>
                  <Row style={{ gap: 8, alignItems: "center" }}>
                    <Button onClick={() => sendTestNotification()}>Send test notification</Button>
                  </Row>
                  <Text style={{ fontSize: 12.0, color: palette().muted }}>{trayOn() ? `Tray icon on (clicked ${trayClicks()} times)` : "Tray icon off"}</Text>
                  <Text style={{ fontSize: 12.0, fontWeight: "bold", color: palette().muted }}>DATA</Text>
                  <Text style={{ fontSize: 12.0, color: palette().text }}>{data_location()}</Text>
                </Column>
              </Tab>
            </Tabs>
          </Column>
        </SplitPane>
        <Text id="status_line" style={{ fontSize: 12.0, color: palette().muted }}>{flash()}</Text>
      </Column>
    </Window>
  );
}
