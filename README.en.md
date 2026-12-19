# Luna Native

[简体中文](README.md) | English

**A MoonBit shared core plus three independent native desktop backends (Linux GTK 3, macOS AppKit, Windows Win32).**
The same MoonBit application code runs on all three desktops: window, layout, text, buttons, single-line input,
resizing and keyboard/mouse events use native controls. Desktop only — mobile, web and terminal are not goals.
**Experimental; not a production release.**

The design follows [NSH](https://nsh.dev/docs/architecture/) and
[NSGo](https://github.com/nsgo-dev/nsgo/blob/main/ARCHITECTURE.md): a platform-independent core produces one batch
of mutations per turn, and a thin native backend applies it and sends events back.
[`docs/architecture.md`](docs/architecture.md) (Chinese, with an English summary at the top) says what was and was
not borrowed, and why.

## Architecture at a glance

```
cmd/counter*, cmd/async_io*  ──►  desktop/{gtk,macos,windows}   (C shim + MoonBit adapter implementing core.Host)
      │                         │
      └──► examples/counter ───►├──► core  element tree · Signal/Runtime · diff/patches · layout wiring · visual styles · events · host protocol v10
            (app, depends on core only)       MemoryHost (headless reference host) · TracingHost (stable trace)
                                      │
                                      ▼
                                    taffy  pure MoonBit Block + Flexbox + CSS Grid layout engine (zero external deps)
```

- An app is `App { runtime, view, on_event }`: state lives in `Signal`s and `view` is a pure function;
  every host event causes at most one view evaluation, one diff and one patch batch.
- Solid-style fine-grained reactivity (`Signal` / `Memo` / `Effect` / `Owner` / `batch` / `Show` / `for_each` / `Resource`): in
  `App::setup`, `bind_text`, `bind_style` and friends wire signals to mounted nodes, so an update patches that one node and
  relayouts locally without rebuilding or diffing the tree (1,003 nodes: whole tree 457 µs → fine-grained 33 µs, native
  `--release`). See "Fine-grained reactivity" below.
- Each backend has its own directory and talks to the core only through the host protocol; the package dependency
  direction is enforced in CI by `tests/layering.sh`.
- Docs: [architecture and trade-offs](docs/architecture.md) · [host protocol v10](docs/host-protocol.md) ·
  [TSX DSL compiler](docs/tsx-dsl.md) · [`luna` CLI](docs/cli.md) · [testing and CI](docs/testing.md) · [platform backend notes](docs/platform-hosts.md) · [native HTTP/HTTPS/WebSocket](docs/networking.md) · [CHANGELOG](CHANGELOG.md)
  (the docs under `docs/` are in Chinese; identifiers and code are in English).

## Try the prebuilt demos (GitHub Releases)

Skip the build: download the prebuilt `--release` binaries from
[GitHub Releases](https://github.com/Kai-GG/luna-native/releases) and run five apps:
**Luna AI Chat** (the v0.6.0 flagship: 7-file TSX, SSE + WebSocket collaboration rooms, variable-height `<VirtualList>`, pure MoonBit `<Markdown>`, `<Table>` / `<Tree>`, `<Modal>` / `<Popover>` and secondary Settings window), **Luna Stream Workbench** (the v0.5.0 flagship: multi-file TSX, SSE streams, a 10,000-row list, system tray and notifications), **Luna Repo Explorer** (the v0.4 flagship: a GitHub repository browser and offline notes workbench written entirely in TSX, with real HTTPS and local files), **Luna TSX Todo** (a todo app compiled from TSX) and **Luna Native** (counter, input, CSS Grid action bar, native menu, multi-window sample).

| Platform | Archives | Notes |
| --- | --- | --- |
| macOS **arm64 (Apple Silicon)** | `luna-ai-chat-<tag>-macos-arm64.zip`, `luna-stream-workbench-<tag>-macos-arm64.zip`, `luna-repo-explorer-<tag>-macos-arm64.zip`, `luna-tsx-todo-<tag>-macos-arm64.zip`, `luna-native-<tag>-macos-arm64.zip` | Unzip to get the `.app` (`Luna AI Chat.app`, `Luna Stream Workbench.app`, …); requires macOS 13.0 or later; ad-hoc signed, not notarized — on macOS 15+ Gatekeeper often blocks right-click → Open, so before the first launch run `xattr -dr com.apple.quarantine "/Applications/Luna AI Chat.app"` (likewise for the other `.app` bundles). **macOS x86-64 (Intel) is not supported** — MoonBit ships no toolchain for it. |
| Windows x64 | `luna-ai-chat-<tag>-windows-x64.zip`, `luna-stream-workbench-<tag>-windows-x64.zip`, `luna-repo-explorer-<tag>-windows-x64.zip`, `luna-tsx-todo-<tag>-windows-x64.zip`, `luna-native-<tag>-windows-x64.zip` | Unzip and run the `.exe`; not code-signed, so SmartScreen may show "More info → Run anyway". |
| Linux x64 | `luna-ai-chat-<tag>-linux-x64.tar.gz`, `luna-stream-workbench-<tag>-linux-x64.tar.gz`, `luna-repo-explorer-<tag>-linux-x64.tar.gz`, `luna-tsx-todo-<tag>-linux-x64.tar.gz`, `luna-native-<tag>-linux-x64.tar.gz` | Needs `libgtk-3-0` (GTK 3) and an X11/Wayland display; Luna AI Chat, Luna Stream Workbench and Luna Repo Explorer also need `libcurl4` for HTTP/HTTPS/WebSocket. |

Every release also carries a `SHA256SUMS.txt` to verify the downloads. Every archive (and each macOS `.app`'s `Contents/Resources`) includes `LICENSE`, `NOTICE` and `taffy/LICENSE-MIT`.

## Quick start

Install [MoonBit](https://www.moonbitlang.com/download/) (development was validated with 0.1.20261126).

```sh
moon test core examples/counter examples/async_io --target native   # core and example tests (no display; incl. real async I/O, cancellation, visual styles and layout)
moon test core examples/counter examples/async_io --target js       # the same tests on the JS target (async tasks compile on native only)
moon test taffy --target native                # pure MoonBit Taffy layout tests (6,604/6,604 non-float Gentest fixtures)
moon test taffy --target js                    # the same Taffy fixtures on the JS target
moon run cmd/counter --target native           # Linux: needs libgtk-3.so.0, a C compiler and an X11/Wayland display
moon run cmd/counter_macos --target native     # on macOS
sh scripts/package-macos.sh                    # on macOS arm64: build & bundle dist/Luna Native.app (ad-hoc signed; LUNA_TARGET=cmd/tsx_todo_macos etc. packages another demo)
moon run cmd/counter_windows --target native   # on Windows (MSVC environment required)
moon run cmd/async_io --target native          # async I/O sample (Linux; cmd/async_io_macos on macOS, cmd/async_io_windows on Windows)
moon test tsx examples/tsx_todo examples/widgets examples/repo_explorer examples/stream_workbench examples/ai_chat tests/tsx_fixtures --target native   # TSX compiler + TSX examples (all flagship apps) + compiled fixtures (async/file parts compile on native only)
sh tests/tsx-watch.sh                          # luna-tsx --watch end to end (run moon build cmd/luna-tsx --target native first)
moon run cmd/tsx_todo --target native          # todo app compiled from TSX (Linux; cmd/tsx_todo_macos, cmd/tsx_todo_windows)
```

The sample app has a counter (increment, reset), a text input (typing a name shows a greeting), a native menu bar ("Actions"), a 16×16 RGBA window icon, light/dark theme reporting, clipboard copy/read, native alert/file dialogs, a secondary Inspector window, an interceptable close guard, and a scrolling settings area ("Shout" checkbox, "Lock counter" toggle, multi-line notes, a 3-column CSS Grid action bar, and Ctrl/Cmd+R, Esc, Tab shortcuts).
The `--trace` argument prints every batch, frame and event exchanged between the core and the backend as stable
`luna: ...` lines.

### Fine-grained reactivity (Solid style)

```moonbit
pub impl @core.App for CounterApp with fn view(_) {
  // static skeleton: reads no signal, stable element IDs
  column(1, [label(2, "Count: 0"), button(3, "+1")])
}

pub impl @core.App for CounterApp with fn setup(self) {
  let rt = self.runtime
  let parity = @core.Memo::new(rt, fn() { if self.count.get() % 2 == 0 { "even" } else { "odd" } })
  rt.bind_text(2, fn() { "Count: \{self.count.get()} (\{parity.get()})" }) // patches node 2 only
  rt.bind_enabled(3, fn() { !self.lock.get() })
}
```

- Graph: `Signal` (`get`/`peek`/`set`/`update`), lazy `Memo` (a diamond evaluates its join once; an unchanged value does not
  propagate), `Effect`, `Owner` (`create_root`, `on_cleanup`; re-running or disposing disposes the nested computations first),
  `batch`, `untrack`; cycles are detected and reported instead of looping.
- Bindings: `bind_text`/`bind_style`/`bind_checked`/`bind_enabled`/`bind_cursor`/`bind_children`, plus `show` (conditional) and
  `for_each` (keyed list, one `Owner` per row). A `view` that reads a signal still commits the whole tree as before; the two
  styles mix freely.
- `Resource`: `create_resource` (portable) and `create_async_resource` (native, on `core/async`'s `TaskGroup`): a stale request
  is cancelled when the source signal changes or the owning scope is disposed; `loading`/`value`/`error` are signals. It all
  runs on the UI thread and flushes through `Runtime::on_wake`, with no `desktop/` change.
- Design, measurements and caveats: [`docs/architecture.md` section 5.3](docs/architecture.md#53-细粒度响应式图与增量-ui-绑定第-2-阶段)
  (in Chinese). Whole-tree rebuild + diff vs. a single bound node (Linux x86-64, i5-13500H, `moon bench core --release`):

  | Update | Nodes | Native whole tree → fine-grained | JS whole tree → fine-grained |
  | --- | ---: | ---: | ---: |
  | text | 103 | 45.42 µs → 8.48 µs | 52.39 µs → 10.81 µs |
  | text | 503 | 218.54 µs → 18.64 µs | 254.99 µs → 29.79 µs |
  | text | 1,003 | 456.68 µs → 32.59 µs | 526.44 µs → 54.23 µs |
  | style | 103 | 38.97 µs → 9.14 µs | 48.30 µs → 11.06 µs |
  | style | 503 | 191.85 µs → 18.87 µs | 230.19 µs → 29.78 µs |
  | style | 1,003 | 396.25 µs → 33.25 µs | 509.00 µs → 52.78 µs |

  The fine-grained path still grows with tree width (dirty ancestors visit their cached children); these are `MemoryHost`
  micro-benchmarks, not re-run on macOS or Windows hardware.

### TSX → MoonBit DSL compiler (`luna-tsx`)

A compile-time compiler written in pure MoonBit (no JS, Node, Python or Rust). It turns a `.luna.tsx` file into plain
MoonBit that follows the Stage 2 contract: a static `App::view` skeleton with stable ids, fine-grained bindings in
`App::setup`, `<Show>` → `Runtime::show`, `<For key>` → keyed `Runtime::for_each` (rows get collision-free `new_id()` ids)
and `style={{...}}` → Taffy `Style` (a static literal or `bind_style`).

```tsx
export default function App() {
  const [n, setN] = createSignal(0);
  return (
    <Window title="Counter">
      <Column style={{ padding: 12, gap: 8 }}>
        <Label>Count: {n()}</Label>
        <Button onClick={() => setN(c => c + 1)}>Increment</Button>
      </Column>
    </Window>
  );
}
```

```sh
moon run cmd/luna-tsx --target native -- examples/tsx_todo/app.luna.tsx          # writes app.gen.mbt
moon run cmd/luna-tsx --target native -- --check examples/tsx_todo/app.luna.tsx  # exit 1 when stale (CI)
```

Diagnostics are `file:line:col: error: ...`. `examples/tsx_todo` is a complete TSX desktop app (state, memos, effects,
`batch`, `<Show>`, keyed `<For>`, grid, menu, shortcuts); its headless tests use `Session::stats` to prove that every
update is incremental (`view_evals == 1`, `full_commits == 0`). Syntax, the style property table, the CLI and the limits
are in [`docs/tsx-dsl.md`](docs/tsx-dsl.md).

Developer experience (0.4 stage 4): a component's props are checked at the use site (missing, unknown and duplicate props are
`file:line:col` errors); the `<For>` render function is `(item, index) =>` (`index()` stays reactive across reorders); `<Show>`
branches, `<For>` rows and components may return fragments `<>...</>`; `<Window title={...}>` is a reactive title applied by all three
hosts; `luna-tsx --watch` polls the files (mtime and size, portable), recompiles on change, prints `file:line:col` diagnostics and keeps
the previous output until the file compiles again; `// @luna-tsx file:line:col` markers in the generated file map MoonBit errors back
to the TSX source and `--check` stays byte-deterministic.

Multi-file components and inline conditional JSX (new in 0.5.0; not in v0.4.2):

```tsx
// app.luna.tsx
import Card, { StatCard } from "./components.luna.tsx";      // named and default; without an extension .luna.tsx, then .tsx is tried
import { StatusBadge as Badge } from "./badges";             // `as` aliases; an imported file may import further files

export default function App() {
  const [n, setN] = createSignal(0);
  return (
    <Window title="Multi-file">
      <Column style={{ padding: 12, gap: 8 }}>
        <Card title="Totals">
          <StatCard label="count" value={`${n()}`} />
          {n() > 2 ? <Badge label="hot" /> : <Text>quiet</Text>}
          {n() > 5 && <Text>very hot</Text>}
        </Card>
        <Button onClick={() => setN(n() + 1)}>Bump</Button>
      </Column>
    </Window>
  );
}
```

- `import { X } from "./other.luna.tsx"` resolves **relative paths only** (`./`, `../`); package imports such as `"luna"` are still ignored.
  A component that is `export function X` in the imported file is inlined into the entry file at compile time, and the whole program
  compiles to **one** `.gen.mbt` (its header lists `// Import:` lines and the `// @luna-tsx` markers point at the real position in the
  imported file). Exported plain functions and constants join the same MoonBit package, so two definitions of one name are an error.
  A missing file, a missing export, a component that is not `export`ed, a repeated import name and an **import cycle** (the diagnostic
  lists the whole `file:line:col` import chain) are compile errors.
- A file that only exports components and renders no `<Window>` is a **component library**: `luna-tsx` checks it (syntax and imports) but
  writes no file; an entry file still needs a root component that renders a `<Window>`.
- `luna-tsx --watch` watches the entry file and every `.luna.tsx` it imports, directly or transitively; editing any of them recompiles
  the entry. The compiler itself stays pure (it only calls a `read_file` resolver hook, so it is unit-tested on native and JS).
- `{cond ? <A /> : <B />}` lowers to the same `Runtime::show` path as `<Show when={cond} fallback={<B />}><A /></Show>`, and
  `{cond && <A />}` is a `<Show>` without a fallback. `{cond ? <A /> : null}`, `{cond ? null : <B />}`, chained ternaries and fragment
  branches work in JSX children; other JSX-in-expression forms (`list.map(x => <X />)`, a branch that is not JSX) are still
  `file:line:col` errors. A conditional produces a container element, like `<Show>` does.

#### A real application: GitHub Repo Explorer & Offline Notes Workbench

[`examples/repo_explorer`](examples/repo_explorer/app.luna.tsx) (`cmd/repo_explorer`, `cmd/repo_explorer_macos`,
`cmd/repo_explorer_windows`) is written entirely in `.luna.tsx`. It combines **real HTTPS** (`net/` + `core/async`: repository metadata,
issues and the owner's PNG/JPEG avatar in an `<Image>`; switching repository or pressing Cancel aborts the in-flight request through a
`CancelToken`; `<Progress indeterminate>`; banners for network errors, 404 and 403 rate limits; default root `https://api.github.com`,
optional `GITHUB_TOKEN` sent to the API origin only, `LUNA_API_BASE_URL` to override) with **local file I/O** (bookmarks, one note per
repository, font scale / issue filter / sort / last repository preferences in the user data directory, overridable with
`LUNA_DATA_DIR`; `Mod+S` saves atomically, Reload, Export to Markdown, a dirty marker in the window title; everything non-blocking). It
shows themes and styling, reusable components, `Image`/`Select`/`Slider`/`Progress`, context menus, the `Mod+R`/`Mod+S`/`Mod+L` shortcuts,
a keyed `<For>` with an index (a sort change only emits `Move`), `<Show>` states and the reactive window title.

```sh
moon build cmd/repo_explorer --target native && _build/native/debug/build/cmd/repo_explorer/repo_explorer.exe            # Linux (GTK), talks to GitHub
LUNA_DATA_DIR=/tmp/luna-demo _build/native/debug/build/cmd/repo_explorer/repo_explorer.exe --fixture  # offline: built-in loopback GitHub API fixture
```

Tests: `moon test examples/repo_explorer` (30 on native and on JS: model, store, config, `MockHttpClient` scenarios for cancel, 403, 404,
garbage bodies and avatar failure, native services over real temporary files, the fixture server and complete UI flows on
`MemoryHost`); three-platform end-to-end scripts `tests/gtk-repo-explorer.sh`, `tests/macos-repo-explorer.sh` and
`tests/windows-repo-explorer.ps1` (loopback fixture and a temporary data directory: real boot, fetch of repository + issues + PNG
avatar, widget interactions, save and reload persistence across restarts, cancel and error banners, clean shutdown). The macOS and
Windows scripts are verified by CI only (the development machine is Linux); CI also checks that `repo_explorer_macos` has `minos 13.0`
and links only `libSystem`.

#### The v0.5.0 flagship: Luna Stream & Log Workbench (multi-file TSX, SSE streams, a 10,000-row list, tray and notifications)

[`examples/stream_workbench`](examples/stream_workbench/app.luna.tsx) (`cmd/stream_workbench`, `cmd/stream_workbench_macos`,
`cmd/stream_workbench_windows`) ties every 0.5.0 feature together, written entirely in `.luna.tsx`:
**multi-file components** (`components.luna.tsx`: `StatusPill`, `MetricCard`, `StreamRow`, `EmptyState`, using `? :` and `&&` conditional JSX, imported by `app.luna.tsx`);
**streaming SSE with progress and cancel** (`net/`'s `fetch_stream` + `SseParser` + `HttpProgress` + `CancelToken` behind a mockable `Services` layer; Connect / Stop buttons, live event and byte counters,
error banners; an optional Bearer token typed into `<Input password={true}>` and kept in memory only; the endpoint in `<Input placeholder onSubmit>`);
a **10,000-row `<VirtualList>` + draggable `<SplitPane>` + `<Tabs>`** (the left pane lists streamed events and loaded log lines with a filter box, rows with click / hover / pressed styles and reactive selection, and
"5,000 / 10,000 rows" buttons that generate benchmark data while the number of native nodes stays constant; the right pane has Inspector / Notes & Files / Settings & System tabs: pretty-printed JSON, an `openExternal` link, copy and export;
session notes, save / reload under `LUNA_DATA_DIR`, drop `.txt`/`.log`/`.jsonl` files on the window to load them into the list; an endpoint summary, a test notification and the tray switch);
and the **system tray and native notifications** (protocol v9: `setTray` / `removeTray` / `notify` and `<Window onTrayActivate>`; tray menu items reuse the window menu's `MenuSelected`).

```sh
moon build cmd/stream_workbench --target native && _build/native/debug/build/cmd/stream_workbench/stream_workbench.exe            # Linux (GTK): type any SSE endpoint
LUNA_DATA_DIR=/tmp/luna-demo _build/native/debug/build/cmd/stream_workbench/stream_workbench.exe --fixture --trace  # offline: built-in loopback SSE / chunked fixture server
```

Tests: `moon test examples/stream_workbench` (43 on native, 36 on JS: model, config, store, `MockHttpClient` scenarios for SSE / line streams / progress / cancel / errors, a 10,000-row `VirtualList`, `SplitPane`, `Tabs`, `FilesDropped`, `Notify`, the tray,
save and reload through local files; the 7 that use real files, the fixture server and the launch options are native-only); `core/tray_wbtest.mbt` and `desktop/gtk/tray_wbtest.mbt` cover the protocol layer; three-platform end-to-end scripts
`tests/gtk-stream-workbench.sh`, `tests/macos-stream-workbench.sh` and `tests/windows-stream-workbench.ps1` (loopback fixture and a temporary data directory).
**Honest notes**: the macOS and Windows scripts are verified by CI only (the development machine is Linux); CI also checks that `stream_workbench_macos` has `minos 13.0` and links only `libSystem`.
**An unbundled macOS binary shows no notification** (`UNUserNotificationCenter` raises in a process without a bundle, so delivery happens only from an `.app` with a bundle identifier; see [platform host notes](docs/platform-hosts.md));
the GTK tray uses `GtkStatusIcon` (GNOME needs an AppIndicator extension) and notifications need `notify-send`.

#### The v0.6.0 flagship: Luna AI Chat (7-file TSX, SSE + WebSocket, variable-height VirtualList, Markdown/Table/Tree & multi-window)

[`examples/ai_chat`](examples/ai_chat/README.md) (`cmd/ai_chat`, `cmd/ai_chat_macos`, `cmd/ai_chat_windows`) showcases every v0.6.0 capability end-to-end:
- **Multi-file TSX with per-file symbol isolation**: 7 `.luna.tsx` modules (`app`, `components`, `sidebar`, `chat_pane`, `inspector`, `modals`, `settings_window`) with isolated private helpers compiled into one `app.gen.mbt` by `luna-tsx`, paired with pure MoonBit state, protocol, and store modules testable headlessly on both `--target native` and `--target js`.
- **Real-time SSE + Offline Demo Mode + Native WebSocket Live Rooms**: OpenAI-compatible `/v1/chat/completions` streaming (`fetch_sse` + `CancelToken`, password `<Input>` Bearer token kept in memory only), an out-of-the-box offline **Demo Mode** (scripted streaming Markdown with headings, code blocks, links, lists, blockquotes, and tables), and full-duplex `ws://`/`wss://` collaboration rooms via `net/` WebSocket + `reconnecting`.
- **v0.6.0 Widgets & Protocol v10**: variable-height `<VirtualList measure stickToBottom>` ("2k Msgs" benchmark loads 2,000 variable-height messages while keeping mounted nodes bounded `<= 50`) with pure MoonBit `<Markdown streaming>` (code Copy + `OpenExternal` links); collapsible `<Tree>` workspace sidebar with keyboard navigation and reactive `<ContextMenu>`; sortable & column-resizable `<Table>` inside `<Tabs>`; nested keyboard/mouse-resizable `<SplitPane>`; declarative secondary **Settings** `<Window>` with `WindowBounds` persistence; `Ctrl/Cmd+K` Command Palette `<Modal>`, anchored Mode/Model `<Popover>`, tooltips, focusable template cards with `focusStyle`, file drop attachment, atomic JSON persistence, system tray, and desktop notifications.

```sh
moon build cmd/ai_chat --target native && _build/native/debug/build/cmd/ai_chat/ai_chat.exe                       # Linux (GTK): starts in offline Demo Mode
LUNA_DATA_DIR=/tmp/luna-ai-demo _build/native/debug/build/cmd/ai_chat/ai_chat.exe --fixture --trace             # offline: built-in loopback SSE + WebSocket fixture servers
```

Tests: `moon test examples/ai_chat` (21 on native, 19 on JS: `MemoryHost`, `MockHttpClient`, `MockWebSocketClient`, 2,000-message variable-height bounded mounted nodes `<= 50`, `CancelToken`, `Tree`, `Table`, `Modal`, `Popover`, secondary window & `WindowBounds` persistence); 3-OS CI runs `tests/gtk-ai-chat.sh` under Xvfb, `tests/macos-ai-chat.sh`, and `tests/windows-ai-chat.ps1`, and macOS arm64 CI verifies the `--release` binary has `minos 13.0` and links only `/usr/lib/libSystem.B.dylib` (zero OpenSSL / `libcurl`) (**macOS x86-64 (Intel) remains unsupported**).

### Async I/O (non-blocking timers, files, HTTP, WebSocket, child processes)

UI state, Taffy layout and all MoonBit code stay on the OS main thread. Each backend implements `moonbitlang/core/async`'s
`ExternalEventLoop` (single-step `poll(timeout)`, thread-safe `wakeup()`, `terminate()`), so `@async.sleep`, `@async/fs`,
`@async/http`, `@async/socket` and friends interleave with window events on that one thread and the UI never freezes:

```moonbit
async fn main {
  let app = MyApp::new()
  let result = @gtk.run_app(app, tasks=async fn(group) { // @macos.run_app on macOS, @windows.run_app on Windows
    group.spawn_bg(no_wait=true, async fn() {
      let (_, body) = @http.get("http://127.0.0.1:8080/")
      app.reply.set(body.text()) // set a signal -> the runner wakes -> next turn commits + incremental relayout
    })
  })
  ...
}
```

When the app ends (last window closed or `Runtime::quit()`), tasks still running in the group are cancelled by structured
concurrency. See `examples/async_io` for a runnable sample and [`docs/architecture.md`](docs/architecture.md#52-异步-io-与事件循环moonbitlangcoreasync-的-externaleventloop)
for the design and per-platform notes; `Runtime::create_async_resource` builds the cancellable `Resource` on top of it.
**HTTPS packaging caveat:** Windows uses Schannel; on Linux and macOS `core/async/tls` loads OpenSSL dynamically, so a standalone
macOS `.app` that makes HTTPS requests must bundle `libssl`/`libcrypto` (or, in the future, use an optional native HTTP bridge).
Plain HTTP, loopback, files, timers and child processes are unaffected; CI only uses `127.0.0.1`, never the internet.

### Native HTTP / HTTPS (`net/`)

`net` is a portable HTTP client API (`native` and `js`) with three system-TLS backends: `NSURLSession` on macOS and `WinHTTP`
on Windows (neither uses OpenSSL) and `libcurl` on Linux (`libcurl4`, loaded at run time). Requests run on their own native
thread and wake a `core/async` task through a pipe, so awaiting one never blocks the UI loop, and cancelling the task aborts the
request. Redirects, credential stripping across origins, the response size cap and `4xx`/`5xx` handling are one MoonBit
implementation shared by all backends, with a `MockHttpClient` for tests. See [`docs/networking.md`](docs/networking.md).

```moonbit
let resp = @net_macos.fetch(@net.HttpRequest::get("https://example.com/")) // @net_linux / @net_windows alike
```

## Platform support status (honest record)

"**Verified**" means we observed it and it can be reproduced from the CI logs or the real-machine records below; "**build only**"
means it was only confirmed to compile/link; "**not verified**" means exactly that.

The table below summarizes the current **0.6.0 / Host Protocol v10 (pure MoonBit Taffy layout engine)** on GitHub Actions CI (Ubuntu, macOS 26 arm64, Windows Server 2025).
Entries marked "real" come from the **2026-12-12 real-machine pass**, which ran the **pre-Taffy 0.3 / protocol v4** build (macOS 15.7.1 arm64 on a Built-in Liquid Retina XDR 2x display and Windows 11 build 22631 x64, MoonBit `0.1.20261207`)
and has **not** been repeated since; everything added in 0.4 (widgets, visual styles, networking, backend hardening) has CI records only (see the "Added since 0.4" row).

| | Linux (GTK 3) | macOS (AppKit, arm64) | Windows (Win32, x64) |
| --- | --- | --- | --- |
| Core & example tests (native / JS) | **Verified**: CI + local, native and JS all pass | **Verified**: CI (macOS 26 arm64) native all pass (real 15.7.1 at 0.3: 59/59) | **Verified**: CI (Windows Server 2025) native all pass (real Win11 at 0.3: 59/59) |
| Taffy layout engine (Block/Flexbox/Grid) | **Verified**: CI + local, native and JS all pass (6,604/6,604 non-float upstream Gentest fixtures) | **Verified**: CI (macOS 26 arm64) native all pass (6,604/6,604 fixtures); E2E asserts 3-column CSS Grid action bar frames | **Verified**: CI (Windows Server 2025) native all pass (6,604/6,604 fixtures); E2E asserts 3-column CSS Grid action bar frames |
| Backend build | **Verified** (CI + local) | **Verified** (CI + real 15.7.1 arm64) | **Verified** (CI + real MSVC 2019) |
| Window, label, button, click updates | **Verified** (Xvfb + xdotool real X11 mouse events, CI + local) | **Verified** (CI + real 15.7.1: System Events + CGEvent mouse click) | **Verified** (CI + real Win11 22631: `BM_CLICK`) |
| Single-line input (ASCII) | **Verified** (xdotool keyboard) | **Verified** (CI + real 15.7.1: System Events typing) | **Verified** (CI + real Win11: `WM_SETTEXT`, not the keyboard) |
| Single-line input (CJK, non-BMP) | Partial: the white-box test injects `GtkEntry` edit events; **no** keyboard typing of these characters | **Verified** (CI + real 15.7.1: CGEvent Unicode incl. CJK + U+1F319; both `macos-app.sh` and `macos-text.sh` pass) | **Verified** (CI + real Win11: `WM_SETTEXT` incl. non-BMP; both `windows-app.ps1` and `windows-text.ps1` pass; `SendInput` keystrokes pass in CI, see "Real keyboard/mouse") |
| Text measurement (platform text engine feeding the shared layout) | **Verified**: GTK/Pango metrics; CI asserts the label height is not empty and clicks land on the laid-out frames | **Verified** (CI + real 15.7.1): AppKit cell metrics; relative button offsets and width deltas match traced frames exactly (macOS 15 reports push-button `AXFrame` inset by ~12×10 pt visual bezel; macOS 26 within ≤2 pt) | **Verified** (CI + real Win11): GDI `DrawText` metrics; native control rectangles equal the traced frames pixel for pixel |
| Resizing | **Verified** (xdotool `windowsize`, frames match) | **Verified** (CI + real 15.7.1): System Events resizes the window and receives `Resized`; button relative layout matches the traced frames, other controls are **not** compared one by one | **Verified** (CI + real Win11): native control rectangles equal the traced frames pixel for pixel before and after resizing |
| Checkbox, toggle, multi-line input, scroll container | **Verified** (CI + local, Xvfb + xdotool: click toggling, `Toggled` events, disabled button ignores clicks, multi-line typing and Enter, wheel scrolling with offset reports; also passes under `GDK_SCALE=2`) | **Verified** (CI + real 15.7.1: System Events clicks `AXCheckBox`, types multi-line text, CGEvent scroll wheel; control state matches the trace) | **Verified** (CI + real Win11: `BM_CLICK`/`BM_GETCHECK`, `EM_REPLACESEL`, `WM_VSCROLL`; `IsWindowEnabled` matches the trace; at 100% and at forced 150% scale). The toggle is a push-like toggle button on Win32 (no native switch); the **mouse-wheel** path exists in code only — automation verifies `WM_VSCROLL` |
| Focus and Tab traversal, shortcuts, selection events | **Verified** (CI + local: Escape/Ctrl+R/Tab reach the core, the core's `Focus` patch moves and reports focus, skipping disabled controls, multi-line selection events) | **Verified** (CI + real 15.7.1: `key code` and `keystroke ... using command down`; Tab is swallowed by the host and traversed by the core; programmatic focus changes are noticed through a 0.1 s periodic event) | **Verified** (CI + real Win11: `WM_KEYDOWN` for Escape/Tab posted to a control; **Ctrl-modified shortcuts exist in code only** because `GetKeyState` cannot be faked with posted messages; selection events poll `EM_GETSEL` and automation does not assert them separately) |
| Desktop integration: multi-window, title/icon, menus, clipboard, close veto | **Verified** (CI + local, Xvfb + xdotool: native `GtkMenuBar` click, clipboard write/read round-trip, secondary window open/interact/rename primary title verified via `xdotool getwindowname`/close, `gtk_window_get_icon` white-box check, `Confirm close` first-close veto then clean second close) | **Verified** (CI + real 15.7.1, System Events: native macOS menu bar click, clipboard write/read round-trip, secondary window open/interact/rename primary title/close, `Confirm close` veto then clean second close; Dock icon appearance **not verified**) | **Verified** (CI + real Win11, window messages: `WM_GETICON` icon and `GetMenu` menu bar checks, menu command, clipboard write/read round-trip, secondary window open/interact/rename primary title/close, `Confirm close` veto then clean second close) |
| Native dialogs (message / open / save) | **Verified** (CI + local: `GtkMessageDialog` accepted + `GtkFileChooserDialog` save dialog cancelled); open-file dialog is implemented, not triggered separately in CI | **Partly verified** (CI + real 15.7.1: `NSAlert` accepted); `NSOpenPanel`/`NSSavePanel` are implemented and built, **not driven by automation** | **Partly verified** (CI + real Win11: `MessageBoxW` accepted); `GetOpenFileNameW`/`GetSaveFileNameW` are implemented and built, **not driven by automation** |
| Light/dark theme and cursors | **Verified** (CI + local: `GTK_THEME=Adwaita:dark` reports `luna: theme dark`; white-box test triggers live `ThemeChanged(Dark)` via `GtkSettings`; `SetCursor` patch passes, visual cursor shape **not verified**) | **Partly verified** (CI + real 15.7.1: startup theme reported via `luna: theme light`, `SetCursor` patch passes); live OS theme switch (KVO), visual cursor shape, and `wait` cursor (falls back to arrow) **not verified** | **Partly verified** (CI + real Win11: startup theme read from registry as `luna: theme ...`, `SetCursor` patch passes); live OS theme switch (`WM_SETTINGCHANGE`) and visual cursor shape **not verified** |
| Real keyboard/mouse | Keyboard and mouse are XTEST (OS-level injection) | Buttons use accessibility `AXPress`, plus one CGEvent mouse click; the keyboard is CGEvent; all synthetic, **no** physical keyboard/mouse | Window messages mainly; `SendInput` (OS-level mouse click and Unicode keystrokes) passes in **Windows CI**; on the real machine the remote interactive session was disconnected (cannot foreground windows), so `SendInput` was **not verified** on the real machine |
| IME composition | **Partly verified** (CI + local: GTK's built-in compose table; `dead_acute` + `a` reports `Composition("´")` → `Composition("")` → commits `á`); real input methods such as ibus/fcitx **not verified** | **Implemented, not verified**: composition is reported through `hasMarkedText`/`markedRange` but automation does not trigger it (tests switch to ABC layout) | **Not supported**: the `EDIT` control handles IME composition itself and the host does not report `Composition` (the committed `TextChanged` still arrives); **not verified** |
| High DPI / scale factor | **Verified** (CI + local, `GDK_SCALE=2` under Xvfb: scale 200 is reported and clicks land on the logical frames); real HiDPI monitors, fractional scaling and Wayland scaling **not verified** | **Verified on real 2x Retina**: on real macOS 15.7.1 Liquid Retina XDR, both primary and secondary windows reported `scale 200` and passed the full end-to-end suite; dynamic scale change when dragging between monitors (`windowDidChangeBackingProperties:`) is **not verified** | **Partly verified**: per-monitor DPI v2; CI and real Win11 (at 100% display) exercise conversion, font and measurement through `LUNA_FORCE_SCALE=150`; **never run on a real high-DPI monitor**, and `WM_DPICHANGED` (dragging between monitors) is **not verified** |
| Added since 0.4: widgets, native HTTP, Repo Explorer, backend hardening | **Verified** (CI only): widgets gallery end to end (incl. `GDK_SCALE=2`), Repo Explorer end to end (loopback fixture, PNG avatar, save and reload), libcurl native HTTP (loopback + real HTTPS + cancellation), `luna-tsx --check` and `--watch` | **Verified** (CI only, no real-machine record): `tests/macos_hardening` (reads the frames back and renders a bitmap to check label padding and the input bezel), widgets and Repo Explorer UI tests, `NSURLSession` native HTTP, widgets/Repo Explorer binaries link system libraries only with `minos 13.0`, `.app` bundle checks | **Verified** (CI only, no real-machine record): `tests/windows_hardening`, widgets and Repo Explorer end to end, WinHTTP native HTTP (loopback + real HTTPS + cancellation) |
| Added in 0.5.0: protocol v8/v9, streaming HTTP/SSE, `VirtualList` / `SplitPane` / `Tabs`, tray and notifications, Stream Workbench | **Verified** (CI only): `tests/gtk-wave2.sh`, Stream Workbench end to end against its loopback SSE fixture (libcurl streaming, 10,000-row `VirtualList` with a constant number of native rows, `SplitPane`, `Tabs`, `SetTray` / `RemoveTray` / `Notify`), `luna-tsx --check` of every example | **Verified** (CI only, no real-machine record): `tests/macos_hardening` `check_tray` and pointer interaction, Stream Workbench UI test (`NSURLSession` streaming, `NSStatusItem`; `Notify` from an unbundled binary is recorded, not shown), binary `minos 13.0` and libSystem only | **Verified** (CI only, no real-machine record): `tests/windows_hardening` `check_tray`, Stream Workbench end to end (WinHTTP streaming, `Shell_NotifyIconW`; a balloon or nothing, never a crash) |
| Added in 0.6.0: protocol v10, native WebSocket, variable-height `VirtualList` / `Markdown` / `Table` / `Tree`, `luna` CLI, Luna AI Chat | **Verified** (CI only): `tests/gtk-wave1a.sh`, `tests/gtk-wave2a-v060.sh`, `tests/gtk-ai-chat.sh`, `net/linux` loopback WebSocket integration, `tests/luna-cli.sh`, `luna-tsx --check` of every example | **Verified** (CI only, no real-machine record): `net/macos` `NSURLSessionWebSocketTask` loopback integration, `tests/macos_hardening` v10 checks, `tests/macos-ai-chat.sh`, `tests/luna-cli.sh` (incl. signed `.app`), binary `minos 13.0` and `/usr/lib/libSystem.B.dylib` only | **Verified** (CI only, no real-machine record): `net/windows` `WinHttpWebSocket*` loopback integration and leak-test isolation, `tests/windows_hardening` v10 checks, `tests/windows-ai-chat.ps1`, `tests/luna-cli.ps1` |
| Other environments | Wayland and a real window manager **not verified** | macOS x86-64: **not supported** — MoonBit ships no toolchain for it; other macOS versions **not verified** | Other Windows versions **not verified** |
| Packaging, signing, installers, accessibility API | **Partial**: the Release workflow publishes a prebuilt `tar.gz` (no installer, no signing) | **Partial**: `scripts/package-macos.sh` builds a release arm64 `Luna Native.app` (with `Info.plist`, `AppIcon.icns`, and ad-hoc signing), verified in CI for bundle layout, `arm64` arch, and `codesign --verify`, and the Release workflow publishes it with the Windows/Linux archives to GitHub Releases; Developer ID signing, notarization, DMG installer, and accessibility API: **None** | **Partial**: the Release workflow publishes a prebuilt `zip` (no installer, no signing) |

Notes:

- **0.3 / Protocol v4 real-machine verification (2026-12-12, pre-Taffy; not repeated since)**:
  - **macOS 15.7.1 arm64 (Build 24G231, Built-in Liquid Retina XDR 2x display, MoonBit `0.1.20261207`)**: 59/59 core and example tests passed; pre-Taffy Apple Silicon native `--release` benchmarks measured 6.39 µs (13 nodes), 285.70 µs (503 nodes), and 596.74 µs (1,003 nodes); `tests/macos-app.sh` (both primary and secondary windows reporting real 2x `scale 200`, covering widgets, menu bar, clipboard, multi-window, title rename, `NSAlert`, and close veto) and `tests/macos-text.sh` passed. The real macOS 15 run uncovered that macOS 15 reports push-button `AXFrame` inset by ~12×10 pt of visual bezel (vs ≤2 pt on macOS 26 CI), so `tests/macos-app.sh` was updated to assert uniform bezel inset and exact relative layout.
  - **Windows 11 build 22631 x64 (MSVC 2019 BuildTools, MoonBit `0.1.20261207`)**: 59/59 core and example tests passed; `tests/windows-app.ps1` (both native 100% and forced 150% scale passes, covering icon, menu bar, clipboard, multi-window, title rename, `MessageBoxW`, and close veto) and `tests/windows-text.ps1` passed; `tests/windows-physical.ps1` (`SendInput`) could not foreground the window in a disconnected remote session and remains CI-verified only. The real MSVC 2019 build also surfaced 8 `C4133` pointer-type warnings in `windows.c` (`LoadCursorW`), which were fixed (`LPCTSTR` + `LoadCursor`) and re-verified clean on the real machine.
  - **Verification scope when Taffy was integrated (0.3)**: `taffy/` (6,604/6,604 non-float Gentest fixtures), `core/` and the example tests, and the 3-column CSS Grid sample app E2E suites were verified locally on Linux and on GitHub Actions CI across Linux (Ubuntu), macOS 26 arm64 and Windows Server 2025; the real macOS 15.7.1 and Win11 machines were not re-run after Taffy. Every later version is verified by CI only.
- **Earlier finding on a real Windows machine**: a synchronous `WM_SIZE`/`WM_COMMAND` may not wake the `GetMessage` loop, so the backend posts a `WM_APP` message instead (`b17cc8d`); the current code includes that fix.
- Each backend uses process-global host state: one host instance per process, which may own multiple native windows (since protocol v4).

## Current contract and limits

- Element kinds: `column`, `row`, `scroll`, `label`, `button`, `input`, `checkbox`, `toggle`, `textarea`, `image`, `select`,
  `progress`, `slider` (plus `grid` and `block` container helpers that emit logical `kind_column`). Layout is powered by the
  pure MoonBit `taffy/` engine supporting CSS Block, multi-line Flexbox (`flex-wrap`), CSS Grid (track templates, `fr`,
  percentages, `minmax`, `repeat`, spans, auto-flow), absolute/fixed/relative positioning, `margin`/`border`/`padding`/`gap`,
  `aspect-ratio`, and `display: None` (6,604/6,604 non-float upstream Gentest fixtures passing); labels wrap using the
  platform text engine's metrics.
- Desktop integration & events (protocol v4): multiple windows (`App::windows()`), window title and RGBA icon, native
  menu bars, 8 standard cursors, clipboard write/read, open/save/message dialogs, light/dark theme detection, and
  interceptable close (`CloseRequested` + `Runtime::cancel_close()`); full patch and event lists are in
  [`docs/host-protocol.md`](docs/host-protocol.md) (`core.protocol_version` is currently 10: v5 visual styles, v6 widgets/context menus/shortcuts/`Move`, v7 box metrics, v8 pointer interaction / input enhancements / file drop / OpenExternal / drag, v9 system tray and notifications, v10 keyboard focus / overlays (`Modal`, `Tooltip`, `Popover`) / one-shot timers / window management; described in `docs/host-protocol.md`).
- Widgets, context menus, shortcuts and in-place reordering (protocol v6, 0.4 stage 2): `image` (in-memory PNG, JPEG or raw RGBA with
  `Contain`/`Cover`/`Fill`/`Original`; the core reads the file header for the intrinsic size and the hosts decode with the **operating
  system's own decoders** - GdkPixbuf, ImageIO via `NSImage`, GDI+ - so corrupt data safely draws nothing), `select`, `progress`
  (including indeterminate) and `slider` (`min`/`max`/`step`); a right-click context menu on any element (`GtkMenu`/`NSMenu`/`TrackPopupMenu`,
  items report `MenuSelected`); window keyboard shortcuts (`Mod`/`Ctrl`/`Alt`/`Shift`/`Meta` + key, `ShortcutActivated`); and keyed `<For>`
  reordering that emits `Move`, so native widgets (focus, typed text) stay in place. TSX has `<Image>`, `<Select>`, `<Progress>`,
  `<Slider>`, `<ContextMenu>` and `<Shortcut>` with `file:line:col` diagnostics: see [`examples/widgets`](examples/widgets/app.luna.tsx),
  [`docs/tsx-dsl.md`](docs/tsx-dsl.md), [`docs/host-protocol.md`](docs/host-protocol.md) and the verification scope and platform limits in
  [`docs/platform-hosts.md`](docs/platform-hosts.md).
- Visual styling (protocol v5, 0.4; with box metrics since v7): `color`, `background_color`, `font_size`/`font_weight`/`font_family`, `text_align`, `border_color`,
  `border_radius`, `opacity`, painted by the native controls themselves. A purely visual change is one `SetVisualStyle` patch and never
  relayouts; a font change re-measures with that font and relayouts the dirty path only. `ThemePalette` (`surface`/`card`/`text`/
  `muted`/`border`/`accent`/`danger`/`input`) and the reactive `rt.palette()` make a light/dark switch a style-patch-only update. In TSX:
  `style={{ color: "#2563eb", backgroundColor: palette().card, borderRadius: 8 }}`, static or reactive.
  Protocol v7 (0.4.1) adds `VisualBox`: **per-side border widths** (`borderBottomWidth: 1` paints only the bottom edge), **leaf `<Text>` padding**
  (a badge with `padding` + `backgroundColor` + `borderRadius` insets its text inside the pill), the `overflow: hidden|clip` clip intent (hosts
  do **not** clip descendants, see [`docs/platform-hosts.md`](docs/platform-hosts.md)) and horizontal scrolling with
  `<Scroll style={{ overflowX: "scroll" }}>`, implemented on all three backends; rounded `<Image>` pixels are clipped to the radius on GTK.
  No style inheritance, no gradients, shadows or per-corner radii; per-platform differences (Win32 opacity is an approximation, a macOS push button with a background becomes
  borderless) are in [`docs/platform-hosts.md`](docs/platform-hosts.md) (in Chinese).
- View-update strategy: based on post-Taffy benchmarks (`298 µs` at 503 nodes, `323 µs` for a 504-node CSS Grid,
  `634 µs` at 1,003 nodes; see
  [`docs/architecture.md`](docs/architecture.md#51-视图更新开销测量与决定含-taffy-集成前后对比)), the core currently keeps pure
  `view` evaluation plus id-keyed diffing and persistent per-window `TaffyTree` caching.
- All host calls happen serially on the platform UI thread, and so do application handlers and async tasks (cooperative
  scheduling): async I/O never freezes the UI, CPU-bound work still does, and tasks pause while a native modal dialog is open.
- TSX compiler: JSX is allowed in a component's `return`, in `<For>` render functions, in `fallback={...}` and in the
  `{cond ? <A /> : <B />}` / `{cond && <A />}` conditionals among JSX children, but not inside other expressions (such as
  `list.map(x => <X />)`); `<Show>`/`<For>` branches and rows may be a single element or a fragment `<>...</>`; `<Window title={...}>` may be
  reactive; components can be split over several `.luna.tsx` files that import each other (relative paths only, import cycles are errors, the
  whole program generates one `.gen.mbt`); TSX styles cover the layout properties of section 5 and the visual properties of section 5.1 of
  [`docs/tsx-dsl.md`](docs/tsx-dsl.md) (colours, font, border colour and per-side widths, radius, opacity, alignment; no gradients, shadows or
  inheritance); there are no source maps. See [`docs/tsx-dsl.md`](docs/tsx-dsl.md#8-如实记录的限制).
- No accessibility API or distribution signing/installers. The full list of gaps is in
  [`docs/architecture.md`](docs/architecture.md#6-已知缺口与未决问题).

## License

Apache License 2.0, see [LICENSE](LICENSE). Copyright and third-party attributions are in [NOTICE](NOTICE).

## Acknowledgments and third-party notices

- **[Native Shell (NSH)](https://github.com/longbridge/nsh)** (Copyright 2026 Longbridge, Apache License 2.0) and
  **[NSGo](https://github.com/nsgo-dev/nsgo)** (Copyright 2026 ONEO, Apache License 2.0): the architecture of this
  project follows both (core decoupled from platforms, batch mutation protocol, layering and verification practice).
  We port the design, not the code; [`docs/architecture.md`](docs/architecture.md) records what was and was not
  borrowed. Luna Native is not affiliated with, or endorsed by, Longbridge or ONEO.
- **[Taffy](https://github.com/DioxusLabs/taffy)** (Copyright (c) 2018 Visly Inc., Copyright (c) 2026 Taffy Authors,
  MIT License): the layout algorithms and Gentest fixtures in `taffy/` are ported from Taffy; the full license text is
  in [`taffy/LICENSE-MIT`](taffy/LICENSE-MIT).

See [NOTICE](NOTICE) for the complete notices.
