// GitHub Repo Explorer & Offline Notes Workbench: a real desktop tool written in
// TSX. It fetches a repository, its issues and the owner's avatar over HTTPS
// (the platform stack behind `net/`, never blocking the window), keeps
// bookmarks, per-repository notes and preferences in a JSON file in the user's
// data directory, and shows every Luna widget: Image, Select, Slider, Progress,
// context menus, keyboard shortcuts, a keyed <For> with an index and a reactive
// window title. The UI is this file; data, HTTP and persistence are plain MoonBit
// (model.mbt, store.mbt, fetch.mbt, hooks.mbt, services.mbt). `luna-tsx` compiles
// this file to `app.gen.mbt` (checked in; CI runs `luna-tsx --check`):
//   moon run cmd/luna-tsx -- examples/repo_explorer/app.luna.tsx
import { createSignal, createMemo, batch, Show, For } from "luna";

// ---- reusable components: inlined at compile time, props are plain values ----

function StatusBadge({ label, tone = "neutral", pct }: { label: string; tone?: string; pct: number }) {
  return (
    <Text style={{
      fontSize: scaled(12.0, pct),
      fontWeight: "semibold",
      padding: 4,
      borderRadius: 10,
      backgroundColor: tone_bg(tone, isDark()),
      color: tone_fg(tone, isDark()),
      flexShrink: 0,
    }}>{label}</Text>
  );
}

function StatCard({ label, value, pct }: { label: string; value: string; pct: number }) {
  return (
    <Column style={{
      padding: 8,
      gap: 2,
      borderWidth: 1,
      borderRadius: 8,
      borderColor: palette().border,
      backgroundColor: palette().card,
      flexGrow: 1,
    }}>
      <Text style={{ fontSize: scaled(18.0, pct), fontWeight: "bold", color: palette().text }}>{value}</Text>
      <Text style={{ fontSize: scaled(11.0, pct), color: palette().muted }}>{label}</Text>
    </Column>
  );
}

function SectionHeader({ title, pct }: { title: string; pct: number }) {
  return (
    <Text style={{ fontSize: scaled(13.0, pct), fontWeight: "bold", color: palette().muted }}>{title}</Text>
  );
}

function IssueRow({ issue, rank, pct }: { issue: Issue; rank: number; pct: number }) {
  return (
    <Row style={{
      gap: 8,
      padding: 6,
      alignItems: "center",
      borderWidth: 1,
      borderRadius: 6,
      borderColor: palette().border,
      backgroundColor: palette().card,
    }}>
      <Text style={{ fontSize: scaled(12.0, pct), fontWeight: "bold", color: palette().muted, flexShrink: 0 }}>{`${rank}.`}</Text>
      <Text style={{ fontSize: scaled(14.0, pct), color: palette().text, flexGrow: 1, minWidth: 0 }}>{issue_summary(issue)}</Text>
      <StatusBadge label={issue.state} tone={issue.state == "closed" ? "done" : "ok"} pct={pct} />
      <Text style={{ fontSize: scaled(12.0, pct), color: palette().muted, flexShrink: 0 }}>{issue_meta(issue)}</Text>
    </Row>
  );
}

// ---- the application ----

export default function RepoExplorer() {
  const presets = ["Kai-GG/luna-native", "moonbitlang/core", "longbridge/nsh"];
  const [model, setModel] = createSignal<Model>(initial_model());
  const [store, setStore] = createSignal<Store>(default_store());
  const [saved, setSaved] = createSignal<Store>(default_store());
  const [input, setInput] = createSignal(presets[0]);
  const [flash, setFlash] = createSignal("Starting...");

  const dirty = createMemo(() => store() != saved());
  const pct = createMemo(() => store().prefs.font_pct);
  const loading = createMemo(() => model().loading);
  const repo = createMemo(() => model().repo);
  const avatar = createMemo(() => model().avatar);
  const bannerText = createMemo(() => model().error);
  const issues = createMemo(() => visible_issues(model().issues, store().prefs.sort, store().prefs.limit));
  const note = createMemo(() => store_note(store(), model().target));
  const bookmarked = createMemo(() => store_is_bookmarked(store(), model().target));
  const windowTitle = createMemo(() => `Repo Explorer - ${model_title(model())}${dirty() ? " *" : ""}`);

  // fetch the repository in the input box: the previous fetch is cancelled first
  function refresh() {
    const target = repo_ref_or_empty(input());
    if (target == "") {
      setModel(m => model_failed(m, "Enter a repository as owner/name, for example moonbitlang/core"));
    } else {
      batch(() => {
        setModel(m => model_begin(m, target));
        // the last repository travels with the next Save but is not an unsaved change itself
        setStore(s => store_set_last_repo(s, target));
        setSaved(s => store_set_last_repo(s, target));
      });
      start_load(target, store().prefs.issue_state, limit_max, ev => setModel(m => model_apply(m, ev)));
    }
  }

  function cancel() {
    cancel_load();
    setModel(m => model_cancelled(m));
    setFlash("Cancelled the request");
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
        setStore(res.store);
        setSaved(res.store);
        setFlash(res.message);
      });
    });
  }

  function exportNotes() {
    const target = model().target;
    if (target == "") {
      setFlash("Open a repository first");
    } else {
      export_notes_async(target, store_note(store(), target), r => {
        setFlash(r.has_prefix("error: ") ? `Export failed: ${r}` : `Exported to ${r}`);
      });
    }
  }

  function toggleBookmark() {
    const target = model().target;
    setStore(s => store_is_bookmarked(s, target) ? store_without_bookmark(s, target) : store_with_bookmark(s, target));
  }

  function openRepo(name: string) {
    batch(() => {
      setInput(name);
    });
    refresh();
  }

  // start-up: read the data file, restore the last repository and fetch it
  on_ready(() => {
    load_store_async(res => {
      batch(() => {
        setStore(res.store);
        setSaved(res.store);
        setFlash(res.message);
        setInput(initial_repo(res.store, presets));
      });
      refresh();
    });
  });

  return (
    <Window title={windowTitle()} width={980} height={720}>
      <Menu title="File">
        <MenuItem id="menu_refresh" onSelect={() => refresh()}>Refresh</MenuItem>
        <MenuItem id="menu_save" onSelect={() => save()}>Save</MenuItem>
        <MenuItem id="menu_reload" onSelect={() => reload()}>Reload from file</MenuItem>
        <MenuItem id="menu_export" onSelect={() => exportNotes()}>Export notes</MenuItem>
      </Menu>
      <Shortcut keys="Mod+R" onTrigger={() => refresh()} />
      <Shortcut keys="Mod+S" onTrigger={() => save()} />
      <Shortcut keys="Mod+L" onTrigger={() => focus(id_repo_input)} />
      <Column id="root" style={{ padding: 12, gap: 10, backgroundColor: palette().surface }}>
        <Row id="header" style={{ gap: 10, alignItems: "center" }}>
          <Text id="app_title" style={{ fontSize: scaled(20.0, pct()), fontWeight: "bold", color: palette().text, flexGrow: 1 }}>GitHub Repo Explorer</Text>
          <StatusBadge label={status_label(model())} tone={status_tone(model())} pct={pct()} />
          <Text id="theme_note" style={{ fontSize: scaled(12.0, pct()), color: palette().muted }}>{isDark() ? "Dark theme" : "Light theme"}</Text>
        </Row>

        <Row id="controls" style={{ gap: 8, alignItems: "center" }}>
          <Input id="repo_input" value={input()} onInput={t => setInput(t)} style={{ flexGrow: 1, color: palette().text, backgroundColor: palette().input }} />
          <Select
            id="preset_select"
            options={presets}
            selected={preset_index(input(), presets)}
            onChange={i => { setInput(presets[i]); refresh(); }}
          />
          <Button id="refresh_button" onClick={() => refresh()}>Refresh</Button>
          <Button id="cancel_button" enabled={loading()} onClick={() => cancel()}>Cancel</Button>
        </Row>
        <Progress id="loading_bar" indeterminate={loading()} />

        <Show when={bannerText() != ""}>
          <Row style={{
            gap: 8,
            padding: 8,
            alignItems: "center",
            borderRadius: 6,
            backgroundColor: palette().danger,
          }}>
            <Text style={{ color: palette().on_danger, flexGrow: 1, fontSize: scaled(13.0, pct()) }}>{bannerText()}</Text>
            <Button onClick={() => setModel(m => model_dismiss_error(m))}>Dismiss</Button>
          </Row>
        </Show>

        <Row id="main" style={{ gap: 12, flexGrow: 1 }}>
          <Column id="left" style={{ width: 320, gap: 8 }}>
            <Row id="repo_card" style={{ gap: 10, alignItems: "center" }}>
              <Image
                id="avatar"
                src={avatar_source(avatar())}
                fit="cover"
                style={{ width: 72, height: 72, borderRadius: 8, borderWidth: 1, borderColor: palette().border }}
                onError={() => setFlash("The avatar could not be decoded; showing a placeholder")}
              />
              <Column style={{ gap: 2, flexGrow: 1 }}>
                <Text id="repo_name" style={{ fontSize: scaled(16.0, pct()), fontWeight: "bold", color: palette().text }}>
                  {model_title(model())}
                  <ContextMenu>
                    <MenuItem id="ctx_bookmark" onSelect={() => setStore(s => store_with_bookmark(s, model().target))}>Bookmark this repository</MenuItem>
                    <MenuItem id="ctx_unbookmark" onSelect={() => setStore(s => store_without_bookmark(s, model().target))}>Remove bookmark</MenuItem>
                    <MenuSeparator />
                    <MenuItem id="ctx_reset_note" onSelect={() => setStore(s => store_with_note(s, model().target, ""))}>Reset notes</MenuItem>
                  </ContextMenu>
                </Text>
                <Text id="repo_desc" style={{ fontSize: scaled(12.0, pct()), color: palette().muted }}>{repo_description(repo())}</Text>
              </Column>
            </Row>
            <Row id="stats" style={{ gap: 6 }}>
              <StatCard label="Stars" value={repo_stars(repo())} pct={pct()} />
              <StatCard label="Forks" value={repo_forks(repo())} pct={pct()} />
              <StatCard label="Open issues" value={repo_open_issues(repo())} pct={pct()} />
            </Row>
            <Row id="facts" style={{ gap: 6, alignItems: "center", flexWrap: "wrap" }}>
              <StatusBadge label={repo_language(repo())} tone="info" pct={pct()} />
              <StatusBadge label={repo_license(repo())} tone="done" pct={pct()} />
              <StatusBadge label={bookmarked() ? "Bookmarked" : "Not bookmarked"} tone={bookmarked() ? "ok" : "neutral"} pct={pct()} />
            </Row>
            <Row style={{ gap: 6 }}>
              <Button id="bookmark_button" enabled={model().target != ""} onClick={() => toggleBookmark()}>
                {bookmarked() ? "Remove bookmark" : "Bookmark"}
              </Button>
            </Row>
            <SectionHeader title="BOOKMARKS" pct={pct()} />
            <Column id="bookmarks" style={{ gap: 4 }}>
              <For each={store().bookmarks} key={b => b}>
                {(name, index) => (
                  <Button onClick={() => openRepo(name())}>
                    {`${index() + 1}. ${name()}`}
                    <ContextMenu>
                      <MenuItem onSelect={() => setStore(s => store_without_bookmark(s, name()))}>Remove bookmark</MenuItem>
                    </ContextMenu>
                  </Button>
                )}
              </For>
            </Column>
            <Show when={store().bookmarks.length() == 0}>
              <Text style={{ fontSize: scaled(12.0, pct()), color: palette().muted }}>No bookmarks yet. Right-click the repository name.</Text>
            </Show>
          </Column>

          <Column id="right" style={{ flexGrow: 1, gap: 8 }}>
            <Row id="issue_controls" style={{ gap: 8, alignItems: "center" }}>
              <SectionHeader title="ISSUES" pct={pct()} />
              <Select
                id="state_select"
                options={state_names}
                selected={store().prefs.issue_state}
                onChange={i => { setStore(s => store_set_issue_state(s, i)); refresh(); }}
              />
              <Select
                id="sort_select"
                options={sort_names}
                selected={store().prefs.sort}
                onChange={i => setStore(s => store_set_sort(s, i))}
              />
              <Slider
                id="limit_slider"
                value={store().prefs.limit.to_double()}
                min={5.0}
                max={30.0}
                step={5.0}
                onChange={v => setStore(s => store_set_limit(s, v.to_int()))}
                style={{ flexGrow: 1 }}
              />
              <Text id="limit_note" style={{ fontSize: scaled(12.0, pct()), color: palette().text }}>{`Show ${store().prefs.limit}`}</Text>
            </Row>
            <Text id="issue_count" style={{ fontSize: scaled(12.0, pct()), color: palette().muted }}>{`${issues().length()} of ${model().issues.length()} issues`}</Text>
            <Scroll id="issue_scroll" style={{ flexGrow: 1 }}>
              <Column id="issue_list" style={{ gap: 4 }}>
                <For each={issues()} key={i => i.number}>
                  {(issue, index) => <IssueRow issue={issue()} rank={index() + 1} pct={pct()} />}
                </For>
              </Column>
            </Scroll>
            <Show when={issues().length() == 0}>
              <Text style={{ fontSize: scaled(13.0, pct()), color: palette().muted }}>{loading() ? "Loading issues..." : "No issues to show"}</Text>
            </Show>

            <SectionHeader title="NOTES (saved per repository in the data file)" pct={pct()} />
            <Textarea
              id="notes"
              value={note()}
              enabled={model().target != ""}
              onInput={t => setStore(s => store_with_note(s, model().target, t))}
              style={{ height: 110, color: palette().text, backgroundColor: palette().input }}
            />
            <Row id="actions" style={{ gap: 8, alignItems: "center" }}>
              <Button id="save_button" onClick={() => save()}>Save</Button>
              <Button id="reload_button" onClick={() => reload()}>Reload</Button>
              <Button id="export_button" onClick={() => exportNotes()}>Export notes</Button>
              <Text id="dirty_note" style={{
                fontSize: scaled(12.0, pct()),
                fontWeight: "semibold",
                color: dirty() ? palette().accent : palette().muted,
                flexGrow: 1,
              }}>{dirty() ? "Unsaved changes" : "All changes saved"}</Text>
              <Text id="font_note" style={{ fontSize: scaled(12.0, pct()), color: palette().text }}>{`Font ${pct()}%`}</Text>
              <Slider
                id="font_slider"
                value={pct().to_double()}
                min={80.0}
                max={160.0}
                step={10.0}
                onChange={v => setStore(s => store_set_font_pct(s, v.to_int()))}
                style={{ width: 140 }}
              />
            </Row>
          </Column>
        </Row>
        <Text id="status_line" style={{ fontSize: scaled(12.0, pct()), color: palette().muted }}>{flash()}</Text>
      </Column>
    </Window>
  );
}
