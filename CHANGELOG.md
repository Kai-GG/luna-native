# Changelog

Versions are pre-1.0: minor versions may break the MoonBit API and the host
protocol. The host protocol has its own number (`core.protocol_version`).

## [Unreleased]

## [0.6.0] - 2026-12-19 — host protocol v10

Luna Native 0.6.0 brings the host protocol from v9 to **v10**, adds native 3-OS full-duplex WebSockets, variable-height virtualization, pure MoonBit rich widgets (`Markdown`, `Table`, `Tree`), TSX per-file symbol isolation & the unified `luna` CLI, and the **Luna AI Chat** flagship multi-file TSX application (built from five feature PRs #37–#41):

- **TSX symbol isolation, reactive `<ContextMenu>` and the `luna` CLI (#37, Wave 1C).**
  - Per-file TSX symbol tables with deterministic name mangling (`<module>__<symbol>`), allowing sibling `.luna.tsx` modules to define private helpers and constants with identical names without collision and to import/rename non-component helpers and constants.
  - Reactive `<ContextMenu>` lowering to `Runtime::bind_context_menu` (dynamic labels, `disabled` states, conditional `&&` / ternary entries) plus parenthesized and nested ternary JSX conditionals.
  - Unified `luna` developer CLI (`cmd/luna`, `docs/cli.md`) with `new`, `dev`, `check`, and `bundle` commands verified end-to-end on Linux, macOS arm64 (signed `.app`), and Windows (`tests/luna-cli.sh`, `tests/luna-cli.ps1`).
- **Native 3-OS full-duplex WebSocket (`net/`) and Windows cleanup (#38, Wave 1B).**
  - Portable `WebSocket` / `WebSocketClient` / `WsOptions` API, RFC 6455 frame codec & UTF-8 reassembler (`net/ws_frame.mbt`), deterministic `MockWebSocketClient` + `MockWsPeer`, and `reconnecting` helper with exponential backoff, jitter, and `CancelToken`.
  - Three independent native backends: Linux (`net/linux`, `libcurl` `CURLOPT_CONNECT_ONLY` + RFC 6455), macOS (`net/macos`, `NSURLSessionWebSocketTask` via Objective-C runtime, zero OpenSSL / `libcurl`, `/usr/lib/libSystem.B.dylib` only), and Windows (`net/windows`, `WinHttpWebSocket*`), verified with loopback RFC 6455 integration scenarios across all three platforms; isolated Windows leak tests and removed temporary v0.5.0 Windows debug scaffolding.
- **Protocol v10: keyboard focus system, overlays, one-shot timers and multi-window lifecycle (#39, Wave 1A).** `core.protocol_version` is **10**.
  - Container keyboard focus (`focusable`, `focus_style`, `Focused`/`Blurred`/`KeyDown`, Tab / Shift+Tab document-order traversal, node-scoped & window shortcuts, and keyboard-resizable `SplitPane` dividers with Arrow / Shift+Arrow).
  - Declarative overlay layers (`overlay_layer`, `bind_modal` with focus trap / backdrop / Escape close / suspended window shortcuts, anchored `bind_popover` with placement & outside-click close, hover-delayed `bind_tooltip`) — all applied as incremental patches without rebuilding the view.
  - One-shot timers (`SetTimer` / `TimerFired`, `Runtime::set_timeout` / `clear_timeout`) across GTK 3, AppKit, Win32, and `MemoryHost` virtual clock.
  - Multi-window lifecycle and geometry persistence (`WindowOptions` min/max constraints, start position, `center`, `always_on_top`; `CloseRequested` / `cancel_close` / `close_window`; `WindowMoved` / `on_window_geometry` + `WindowBounds` encode/decode/clamp/restore) across core, GTK 3, AppKit, and Win32, verified end-to-end by `tests/gtk-wave1a.sh`.
- **Variable-height `<VirtualList>`, `<Markdown>`, `<Table>`, `<Tree>` and TSX v10 bindings (#40, Wave 2A).**
  - Variable-height `VirtualList` (`Runtime::bind_virtual_list_var`, `O(log N)` Fenwick `HeightIndex`, `measure`, `estimateHeight`, `itemHeights`, `stickToBottom`, `scrollToIndex`, `scrollToIndexAt`, `scrollToEnd`).
  - Pure MoonBit `<Markdown>` (`core/markdown.mbt`, `core/markdown_view.mbt`) supporting headings, inline bold/italic/strike/code, links (`onLinkClick`), fenced code blocks with a working **Copy** button (`onCopyCode`), lists, blockquotes, tables, and `streaming` mode for partial mid-stream text.
  - Virtualized `<Table>` (`TableColumn`, clickable column sorting, draggable column resizing, row selection/activation, custom cell renderers) and `<Tree>` (expand/collapse hierarchy, badges/icons, keyboard Up/Down/Left/Right navigation).
  - Full TSX v10 compiler bindings (`<Markdown>`, `<Table>`/`<TableColumn>`, `<Tree>`, `<Modal>`, `<Popover>`, variable-height `<VirtualList>`, `focusable`/`focusStyle`/`onKeyDown`/`shortcuts`/`tooltip`, window options & `bounds`), verified on `MemoryHost` (`tests/tsx_fixtures/wave2a_wbtest.mbt`) and GTK 3 (`tests/gtk-wave2a-v060.sh`).
- **Luna AI Chat flagship multi-file TSX app (`examples/ai_chat`, `cmd/ai_chat*`, #41, Wave 2B).**
  - 7-file TSX desktop client (`app`, `components`, `sidebar`, `chat_pane`, `inspector`, `modals`, `settings_window`) with pure MoonBit state, protocol, store, and native services modules (`examples/ai_chat/README.md`).
  - Combines OpenAI-compatible `/v1/chat/completions` SSE streaming (`fetch_sse` + `CancelToken`), built-in offline **Demo Mode** streaming Markdown, and native WebSocket live collaboration rooms (`reconnecting` + `CancelToken`).
  - Exercises variable-height `<VirtualList measure stickToBottom>` (2,000 variable-height messages with `<= 50` mounted nodes), `<Markdown streaming>` with code Copy & `OpenExternal` links, `<Tree>` + reactive `<ContextMenu>`, sortable/resizable `<Table>` in `<Tabs>`, nested `<SplitPane>`, secondary Settings `<Window>` with `WindowBounds` persistence, `Ctrl/Cmd+K` Command Palette `<Modal>`, anchored `<Popover>`, tooltips, file drop context attachment, atomic JSON persistence, tray, and desktop notifications.
  - Verified by 21 native / 19 JS tests (`examples/ai_chat/*_wbtest.mbt`), 3-OS E2E suites (`tests/gtk-ai-chat.sh`, `tests/macos-ai-chat.sh`, `tests/windows-ai-chat.ps1`), and macOS arm64 `--release` binary checks (`minos = 13.0`, `/usr/lib/libSystem.B.dylib` only).
- **Release (this change).** `moon.mod`, `cmd/luna` (`luna_version` and `default_luna_dep`), and `tsx` (`version`) are `0.6.0`. The release workflow now ships **five** prebuilt apps on three platforms (**fifteen** archives plus `SHA256SUMS.txt`): the new **Luna AI Chat** (`luna-ai-chat-<tag>-linux-x64.tar.gz` / `-windows-x64.zip` / `-macos-arm64.zip`, `Luna AI Chat.app`, bundle id `io.github.kai-gg.luna-ai-chat`) joins Luna Stream Workbench, Luna Repo Explorer, Luna TSX Todo, and Luna Native; each `--release` binary is smoke-tested against its loopback fixture (`tests/gtk-ai-chat.sh`, `tests/macos-ai-chat.sh` with `LUNA_DISABLE_NOTIFY=1` for the bundled `.app`, `tests/windows-ai-chat.ps1`) before packaging. Every archive and every macOS `.app/Contents/Resources` carries `LICENSE`, `NOTICE`, and `taffy/LICENSE-MIT`; every macOS `.app` has `Info.plist` version `0.6.0`, `LSMinimumSystemVersion` / Mach-O `LC_BUILD_VERSION minos` `13.0`, and links only `/usr/lib/libSystem.B.dylib` (zero OpenSSL / `libcurl`). macOS x86-64 (Intel) remains unsupported.

## [0.5.0] - 2026-12-19 — host protocol v9

Luna Native 0.5.0 is the interaction-and-streaming release. It is built from five pull requests (#31–#35); the host protocol goes
from v7 to **v9** (v8: pointer interaction, v9: system tray and notifications). Custom hosts must handle the new `Patch` and `Event` variants
(see `docs/host-protocol.md`, "自定义宿主迁移").

- **Native streaming HTTP/HTTPS, SSE and progress (#31, Wave 1B).** `net/` gains `fetch_stream` (head, then body chunks as they arrive), `HttpProgress`
  callbacks, the portable `SseParser` / `fetch_sse` and prompt `CancelToken` cancellation with bounded-queue backpressure. libcurl (Linux), NSURLSession
  with a delegate (macOS) and WinHTTP (Windows) implement `StreamingHttpClient`; `MockHttpClient` scripts streams (`on_stream`, `route_stream`,
  mid-stream failures); loopback integration scenarios run on all three platforms. See `docs/networking.md`.
- **TSX multi-file components and conditional JSX (#32, Wave 1C).** `import { A } from "./components.luna.tsx"` inlines components across files (named,
  default, `as`, transitive; missing file / export, duplicates and cycles are `file:line:col` errors with the import chain; `luna-tsx --watch` follows
  imports); `cond ? <A /> : <B />`, `cond && <A />`, `? : null` and chains lower to `<Show>`.
- **Protocol v8: pointer interaction, input enhancements, file drop and OpenExternal (#33, Wave 1A).** Opt-in `SetInteractive` (click, double click,
  hover, press) on containers, labels and images with `hover_style` / `pressed_style` applied as incremental `SetVisualStyle`; `<Input>` placeholder,
  password mode and `Submitted` (Enter); `FilesDropped` from the file manager; the `OpenExternal` command with a deny-list safety policy checked in
  the core, `NativeHost` and every C shim (`LUNA_DISABLE_EXTERNAL_OPEN=1` for tests). New events `Clicked`, `DoubleClicked`, `PointerEntered`,
  `PointerExited`, `PointerDown`, `PointerUp`, `Submitted`, `FilesDropped`; shim ops 29..32, event kinds 19..26.
- **`<VirtualList>`, `<SplitPane>`, `<Tabs>` and TSX v8 syntax (#34, Wave 2A).** A windowed list that keeps a constant number of native rows for any
  data size (`VirtualList`, `Runtime::bind_virtual_list`, `scroll_to` echoes to `on_scroll`), a resizable two-pane `SplitPane` (drag bit
  `interact_drag = 16`, `PointerDragged(id, dx, dy)`, event kind 27) and `Tabs` (panels mount on demand), implemented in the core and wired to GTK,
  AppKit and Win32; TSX `onClick` / `onHover` / `hoverStyle` / `pressedStyle` / `placeholder` / `password` / `onSubmit` / `onFileDrop` / `openExternal`
  and `<VirtualList each key itemHeight>`, `<SplitPane>`, `<Tabs>`; `tests/gtk-wave2.sh`.
- **Protocol v9: system tray and native notifications (#35, Wave 2B).** `core.protocol_version` is **9**.
  - Core: `Patch::SetTray(TraySpec)` (title, tooltip, optional RGBA icon, menu items), `Patch::RemoveTray` and the command `Patch::Notify(title, body)`;
    `Event::TrayActivated` (a click on a tray menu item is an ordinary `MenuSelected(id)`, so one `<MenuItem onSelect>` serves the window and the tray
    menu); `Runtime::set_tray`, `remove_tray`, `notify`, `on_tray_activate`; invalid specs return `false` and queue nothing. `MemoryHost` records and
    simulates all of it (`tray()`, `notifications()`, `click_tray()`, `choose_tray_item`), `TracingHost` prints `set-tray` / `remove-tray` / `notify` /
    `tray-activated`. TSX: `notify(...)`, `setTray(spec)`, `removeTray()` and `<Window onTrayActivate>`. Shim ops 33..36, event kind 28.
  - GTK 3: `GtkStatusIcon` through the existing `dlopen` symbols (no symbols or no tray: accepted, nothing shown), `popup-menu` shows a `GtkMenu`, `activate` is
    `TrayActivated`; notifications spawn `notify-send` without blocking (double fork) when it exists and `LUNA_DISABLE_NOTIFY` is not set.
  - AppKit: `NSStatusItem` (title, tooltip, premultiplied RGBA `NSImage`, `NSMenu` reusing the `lunaMenu:` action; left click = `TrayActivated`,
    right / Control click opens the menu), removed on `RemoveTray` and `luna_macos_close`. **An unbundled binary (no bundle identifier: CLI, CI) records a
    notification and shows nothing and never calls an API that raises**; only a bundled `.app` delivers through the notification centre. Binaries still
    target macOS 13.0 and link only `/usr/lib/libSystem.B.dylib`.
  - Win32: `Shell_NotifyIconW` (`NIM_ADD` / `NIM_MODIFY` / `NIM_DELETE`, `WM_APP+2` callback, left click = `TrayActivated`, right click = `TrackPopupMenu`), balloon /
    toast notifications through `NIF_INFO` (a temporary icon when there is no tray), clean `NIM_DELETE` on `RemoveTray` and window close.
  - **Luna Stream & Log Workbench (`examples/stream_workbench`, `cmd/stream_workbench*`)**, the v0.5.0 flagship written in TSX: `components.luna.tsx`
    imported by `app.luna.tsx`; SSE / ndjson streaming with progress, Connect / Stop (`CancelToken`) and an optional in-memory Bearer token; a 10,000-row
    `VirtualList` with filter, clickable rows and selection in a `SplitPane`, with Inspector / Notes & Files / Settings & System `Tabs`; notes saved to
    `LUNA_DATA_DIR`, dropped `.txt` / `.log` / `.jsonl` files loaded into the list, `openExternal`, a test notification and the tray. `--fixture` starts a
    loopback SSE / chunked server (offline and deterministic), `--trace` prints the protocol lines.
  - Tests and CI: core `SetTray` / `RemoveTray` / `Notify` / `TrayActivated` on `MemoryHost`; GTK white-box tray tests; `examples/stream_workbench` (43 on
    native, 36 on JS: model, `MockHttpClient` SSE, 10,000-row `VirtualList`, `SplitPane`, `Tabs`, `FilesDropped`, `Notify`, tray, persistence);
    `tests/gtk-stream-workbench.sh`, `tests/macos-stream-workbench.sh` and `tests/windows-stream-workbench.ps1` run the app against its fixture in CI;
    `tests/macos_hardening` and `tests/windows_hardening` gain `check_tray`; CI also checks the new `app.luna.tsx` with `luna-tsx --check`, builds all
    three `stream_workbench` executables and verifies `stream_workbench_macos` for `minos 13.0` and libSystem only.
  - Honest limits: macOS and Windows tray / notification code is verified by CI only (the development machine is Linux, no real-machine record); an
    unbundled macOS binary never shows a notification; GNOME needs an AppIndicator extension to show a `GtkStatusIcon`; a notification click is not reported.
    See `docs/platform-hosts.md`.
- **Release (this change).** `moon.mod` is `0.5.0`. The release workflow now ships **four** prebuilt apps on three platforms (twelve archives plus
  `SHA256SUMS.txt`): the new **Luna Stream Workbench** (`luna-stream-workbench-<tag>-linux-x64.tar.gz` / `-windows-x64.zip` / `-macos-arm64.zip`,
  `Luna Stream Workbench.app`, bundle id `io.github.kai-gg.luna-stream-workbench`) joins Luna Repo Explorer, Luna TSX Todo and Luna Native; each
  `--release` binary is smoke-tested against its loopback fixture (`tests/gtk-stream-workbench.sh`, `tests/macos-stream-workbench.sh`,
  `tests/windows-stream-workbench.ps1`) before it is packaged. Every archive and every macOS `.app/Contents/Resources` still carries `LICENSE`,
  `NOTICE` and `taffy/LICENSE-MIT`; every macOS binary keeps `LSMinimumSystemVersion` / `minos` 13.0 and links only `/usr/lib/libSystem.B.dylib`
  (no OpenSSL, no libcurl). macOS x86-64 (Intel) remains unsupported.

## [0.4.2] - 2026-12-18 — host protocol v7

Luna Native 0.4.2 is a macOS fix release on top of 0.4.1 (PR #29); the host protocol is unchanged (v7).

- **AppKit label padding (fix for #27).** A padded, filled or bordered `<Text>` (a `StatusBadge` pill) drew its text at the top-left corner of
  the pill on real macOS: `LunaLabelCell` overrode `drawInteriorWithFrame:inView:`, which a layer-backed `NSTextField` never calls. Such a label
  is now a `LunaDecoView` over the whole frame (background, radius, per-side borders, context menu, cursor) with the transparent `NSTextField`
  framed inside the border and the padding, right in front of the decoration in the subview order. `LunaLabelCell` is gone.
- **AppKit input bezel.** An `<Input>` with only a `backgroundColor` keeps its native bezel (border, margin, vertical centring) and draws the
  colour itself (`drawsBackground` + `backgroundColor`, no layer behind the bezel). With a custom border the bezel is dropped and the
  text is centred inside the border with a 4pt margin.
- **Tests.** `tests/macos_hardening` reads the frames back (text field inset by the padding from the decoration) and renders the window into a
  bitmap: no text pixels in the padding bands of a 12pt green pill, ink inside it; an input with a background stays bezeled. `tests/windows_hardening
  --hold` checks the Win32 pill the same way (text box inset, padding ring painted).

## [0.4.1] - 2026-12-18 — host protocol v7

Luna Native 0.4.1 is the framework-hardening release after 0.4.0 (PRs #22–#27): every layer was audited against the real Repo Explorer and fixed, then the
cross-layer protocol gaps found on the way were closed together (#27). Per-PR summaries:

- **TSX style lowering (#22).** CSS `"50%"` lowers to a 0.5 fraction in lengths, gaps, flex, grid tracks, `minmax` and `fit-content` (it was
  100x); omitted `top/right/bottom/left` default to `auto`, not `0px`; `<Grid>`/`<Block>` and `<Show>`/`<For kind=grid|block>` keep their
  display under dynamic or spread styles; `...spread` with partial padding/margin/border/inset/gap/overflow keeps the base's other sides and
  axes; `<Scroll style={{ overflowX }}>` keeps vertical scrolling. Real `@core.layout` fixtures in `tests/tsx_fixtures/layout.luna.tsx`.
- **AppKit backend (#23).** Fixed crashes (`SetEnabled` on image/progress, out-of-range `SetSelected`/`SetSelection`), native measurement of
  select/progress/slider, text-area/radius/bezel rendering, z-order depth, the `ScrollTo` echo, slider and menu-shortcut duplicates;
  `tests/macos_hardening` runs in macOS CI.
- **GTK backend (#24).** Pixbuf leak on cropped images, image re-render on scale change, `<Input>` width, `display: none`, wrapped-text and
  select measurement, context-menu hit-testing inside scroll areas and hidden widgets, `SetWindowSize` with a menu bar, text alignment after
  `SetText`, styled scroll background, disabled styled controls, `:checked` toggles, containers owning a cursor.
- **Core layout and Taffy (#25).** Label min-content is the widest unbreakable word (short labels are no longer crushed mid-word); textarea,
  progress and slider shrink like input; images no longer count padding and border twice and never outgrow the offered width; incremental
  Taffy tree fixes (re-parenting, rebuilt children, bordered scroll containers); refused edits of bound controls are sent back; a queued
  `SetTitle` for a closed window is dropped; `ScrollTo` is applied after the same turn's relayout; Tab skips `display: none`.
- **Win32 backend (#26).** Close lifecycle (secondary windows are torn down in the right order), surfaces (children of a coloured container
  keep their background), native measurement of select/progress/slider, per-window DPI across monitors, z-order that follows the tree,
  cursors; `tests/windows_hardening` runs in Windows CI.
- **Cross-layer protocol v7 (#27).**
  - `core.protocol_version` is **7**. `Patch::SetVisualStyle(id, VisualStyle, VisualBox)` replaces the uniform `border_width`. `VisualBox` carries
    per-side border widths (`borderBottomWidth: 1` paints only the bottom edge instead of all four), the **leaf `<Text>` padding**, a `clip`
    intent (`overflow: hidden|clip`) and `scroll_x` (`overflowX: scroll`). `Style::visual_state`/`is_visually_plain` take the element kind;
    shim op 18's line is `v2`. `MemoryHost::box_of`; the trace line adds `border-sides=`, `padding=`, `clip`, `scroll-x` only when set.
  - **Padded `<Text>` pills** (`padding` + `backgroundColor` + `borderRadius`, e.g. Repo Explorer's `StatusBadge`): the text is inset by
    `border + padding` inside the painted pill on GTK (CSS padding), AppKit (`LunaLabelCell`) and Win32 (inset `STATIC`, host-painted pill).
    macOS labels and images, and Win32 controls, are also inset by the border so it never overlaps the content.
  - **Per-side borders** on all three backends (CSS `border-width`, edge `CALayer`s or the layer border, host-painted strips).
  - **Rounded `<Image>` on GTK**: pixels are clipped to the radius (circular avatars with `borderRadius: 999`), anti-aliased, and fitted inside the border.
  - **Horizontal scrolling** (`overflowX: scroll` on `<Scroll>`): GTK horizontal policy, AppKit horizontal scroller, Win32 `WS_HSCROLL` with
    `WM_HSCROLL` (`lParam == 0`; trackbar messages still go to the slider) and `WM_MOUSEHWHEEL`/Shift+wheel.
  - **Repo Explorer**: the rank, state badge and comment count of an issue row never shrink (`flexShrink: 0`), the summary has `minWidth: 0` and
    gives way, and the sidebar facts row wraps; a long-title layout regression test covers `#6511`/`#6497`-style titles.
  - CI also runs `luna-tsx --check` on `tests/tsx_fixtures/layout.luna.tsx`; `docs/platform-hosts.md` drops stale z-order claims and documents
    what each backend does (and does not do: `overflow: hidden|clip` does not clip descendants, see there).
  - Migration for custom hosts: match `SetVisualStyle(id, visual, box)` (the old width is `box.border.max_side()`); `border_width_of` still
    returns the widest side.

## 0.4.0 (2026-12-17) — host protocol v6

Luna Native 0.4.0 turns the 0.3 showcase into a toolkit that can build a real application. Highlights; the per-stage sections
below have the details and the migration notes (host protocol v4 → v5 → v6).

- **Native async HTTP/HTTPS** (`net/`, PR #16): macOS `NSURLSession`, Windows `WinHTTP`, Linux `libcurl` (loaded at run time),
  system TLS and proxies, cancellation, a MoonBit redirect engine; **no OpenSSL** on any platform.
- **Visual styling and light/dark theme** (Stage 1, PR #17, protocol v5): colours, font, border colour, corner radius and opacity,
  painted natively on GTK, AppKit and Win32; `ThemePalette`; TSX `style={{ ... }}`.
- **Core widgets, context menus, shortcuts and `Move`** (Stage 2, PR #18, protocol v6): `Image`, `Select`, `Progress`, `Slider`,
  `ContextMenu`, `Shortcut`, and in-place keyed reordering with `Patch::Move`.
- **TSX developer experience and Luna Repo Explorer** (Stage 3B + 4, PR #19): component prop diagnostics, fragments,
  `<For>` with an index, a reactive window title, `luna-tsx --watch`, and the GitHub Repo Explorer & Offline Notes Workbench
  written entirely in TSX (real HTTPS + local files).
- **Apache-2.0 `NOTICE`** (PR #20): attributions for NSH, NSGo and Taffy.
- **Release packaging**: the prebuilt downloads are now **Luna Repo Explorer**, Luna TSX Todo and Luna Native for Linux x64,
  macOS arm64 and Windows x64 (nine archives plus `SHA256SUMS.txt`). Every archive and every macOS `.app` bundle
  (`Contents/Resources`) ships `LICENSE`, `NOTICE` and `taffy/LICENSE-MIT` (Apache-2.0 section 4(d), MIT notice of the Taffy
  port). The Release workflow smoke-tests the `--release` Repo Explorer binaries on all three platforms (loopback fixture, no
  internet) and publishes a bilingual release note. `scripts/verify-macos-binary.sh --libsystem-only` runs on every macOS
  bundle: `LC_BUILD_VERSION minos 13.0`, `/usr/lib/libSystem.B.dylib` as the only dynamic library, no libssl, libcrypto or
  libcurl; the bundle's `CFBundleShortVersionString` and `CFBundleVersion` must equal the `moon.mod` version, and a release
  tag that differs from it now fails the publish job. `examples/widgets` stays a source example and is not packaged.
- Platform notes: macOS 13.0+ on Apple Silicon only (x86-64 is not supported); Luna Repo Explorer on Linux needs
  `libcurl4`; the apps are unsigned and not notarized.

### 0.4.0 Stage 3B + Stage 4 — host protocol v6 (unchanged)

**TSX developer experience and a real-world cross-platform desktop app (HTTPS + local files).** No protocol change; additive core API.

- **TSX components with diagnostics.** A component's declared props (destructuring names or `props: {...}` fields) are checked at the use
  site: missing required, unknown and duplicate props are `file:line:col` errors that list the valid props. Components and `<Show>`
  branches/`<For>` rows may return **fragments** (`<>...</>`, several siblings); components still inline at compile time with an isolated scope.
- **`<For>` with an index.** The render function is `(item, index) => ...`, both accessors. `Runtime::for_each_indexed` keeps the index
  reactive across `Patch::Move`, so only the text that uses it changes (no row is recreated). `for_each_many`/`show_many` back fragments.
- **Reactive window title.** `<Window title={expr}>` compiles to `Runtime::bind_window_title(win, fn)` (queues `Patch::SetTitle`); the
  three hosts apply it. Builtins `focus(id_name)`, `quit()` and `setClipboard(text)` in handlers.
- **`luna-tsx --watch`** (`--watch-interval`, `--watch-polls`): portable polling of mtime and size, recompiles on change, prints
  `file:line:col` diagnostics and keeps the previous output until the file compiles again. `// @luna-tsx <file>:<line>:<col>` markers in
  every `.gen.mbt` map MoonBit errors back to the TSX source; `--check` stays byte-deterministic.
- **`examples/repo_explorer`** (`cmd/repo_explorer`, `cmd/repo_explorer_macos`, `cmd/repo_explorer_windows`): *GitHub Repo Explorer & Offline
  Notes Workbench*, written entirely in `.luna.tsx`. Real HTTPS through `net/` + `core/async` (repository metadata, issues, the owner's
  PNG/JPEG avatar in `<Image>`, `CancelToken` cancel on switch or the Cancel button, `<Progress indeterminate>`, banners for network
  errors, 404 and 403 rate limits; `GITHUB_TOKEN` is optional and only sent to the API origin; `LUNA_API_BASE_URL` overrides the root) and
  local file I/O (bookmarks, per-repository notes, preferences and the last repository in one JSON file under the user data directory,
  overridable with `LUNA_DATA_DIR`; `Mod+S`/Save writes atomically, Reload, Export to Markdown, dirty indicator in the window title; all
  non-blocking). It shows the Stage 1/2/4 features: theme palette and styling, reusable components, Image/Select/Slider/Progress,
  context menus, `Mod+R`/`Mod+S`/`Mod+L`, a keyed `<For>` with index whose sort changes only emit `Move`, `<Show>` states.
  `--fixture` serves a built-in loopback GitHub-API fixture (404/403/slow/garbage routes) and `--trace` prints the protocol, which is
  what the end-to-end scripts use. `core.TracingHost` is now exposed through `run_app(..., trace=...)` on the three hosts.
- **Tests and CI.** 30 app tests (model, store, config, `fetch_repo` with `MockHttpClient` incl. cancel/403/404/garbage/avatar failure,
  native services over real temp files, the fixture server, full UI flows on `MemoryHost`) on native and JS; end-to-end scripts for
  GTK/Xvfb (`tests/gtk-repo-explorer.sh`), macOS (`tests/macos-repo-explorer.sh`) and Windows (`tests/windows-repo-explorer.ps1`): real
  boot, fetch of repository + issues + PNG avatar in `<Image>`, widget interactions, file save and reload persistence across restarts,
  cancel and error banners, clean shutdown; `tests/tsx-watch.sh`; CI also checks that `repo_explorer_macos` has `minos 13.0` and links only
  `/usr/lib/libSystem.B.dylib`. The `net/windows` `task cancel` loopback scenario was hardened (polling instead of fixed sleeps).
- **Fix found by the app tests:** on this toolchain `String < String` orders by length first, so a "Title A-Z" sort needs an explicit
  code-unit comparison (`model.mbt`); `Title A-Z` is covered by a regression test.
- **Honest caveats.** The macOS and Windows end-to-end scripts are verified by CI only (developed on Linux); the Linux script runs
  here under Xvfb. Real api.github.com access is not part of CI (it would be unauthenticated and rate-limited); the tests use the
  loopback fixture and `MockHttpClient`.

## 0.4.0 Stage 2 — host protocol v6

**Core widgets, in-memory images, context menus, keyboard shortcuts and in-place keyed reordering.** Migration from v5 (custom hosts and apps):

- `core.protocol_version` is **6**. New patches: `Move(id, parent, index)`, `SetImage(id, ImageSource)`, `SetImageFit(id, ImageFit)`,
  `SetOptions(id, options)`, `SetSelected(id, index)`, `SetProgress(id, value, indeterminate)`, `SetRange(id, min, max, step)`,
  `SetValue(id, value)`, `SetContextMenu(id, items)` (custom hosts must handle them; trace lines `move`, `set-image`, `set-image-fit`,
  `set-options`, `set-selected`, `set-progress`, `set-range`, `set-value`, `set-context-menu`). New events: `OptionSelected(id, index)`,
  `ValueChanged(id, value)`, `ImageDecoded(id, w, h)` (`0, 0` = could not decode) and the runner-synthesized `ShortcutActivated(id)`.
- **`Move` and keyed reordering.** `core.update` and the incremental `<For>` reconciliation no longer remove and recreate reordered
  siblings: they emit the fewest `Move`s (the longest already-ordered run of kept children stays) and `Create` new nodes at their final
  index. `Create` now accepts any `0 <= index <= child count` on every host (Win32/AppKit were append-only). Reordering keeps the native
  widget (focus, typed text, scroll position): `creates == 0`, `removes == 0` is a tested property, also in the GTK end-to-end
  test (the moved entry keeps its text) and on Win32/AppKit. `changes_structure` counts `Move`.
- **New elements** (`core/widgets.mbt`): `image(id, source, fit~)`, `select(id, options, selected~)`, `progress(id, value~, indeterminate~)`,
  `slider(id, value~, min~, max~, step~)`; kinds `image`, `select`, `progress`, `slider`. `Element` has a new `ext : Ext` field (shared
  `default_ext` for the classic elements; code using the constructors or `{ ..e, ... }` is unaffected, literals need `ext: default_ext`).
  Every constructor takes `menu~ : Array[MenuItem]` and `Element::with_menu` attaches a context menu. New `TreeError`s `InvalidWidget`,
  `InvalidShortcut`. `select` and `slider` are focusable (Tab traversal).
- **Images** are `ImageSource::{Empty, Encoded(Bytes) (PNG or JPEG file), Rgba(w, h, Bytes) (non-premultiplied RGBA8)}` with `ImageFit::{Contain,
  Cover, Fill, Original}`. The core never decodes: `image_dimensions` reads the PNG/JPEG header (pure MoonBit, native and JS) for the
  intrinsic size, the layout uses it (and its aspect ratio when only one side is styled); the hosts decode with the OS: GdkPixbuf
  (GTK), ImageIO through `NSImage` (AppKit), GDI+ loaded at run time (Win32). No third-party C dependency, macOS keeps `minos 13.0` and
  system libraries only (CI checks both). Empty, truncated or corrupt data draws nothing and reports `ImageDecoded(id, 0, 0)`.
- **Reactive**: `Runtime::bind_options/bind_selected/bind_value/bind_indeterminate/bind_range/bind_image/bind_image_fit/bind_context_menu`
  run on the incremental path (`view_evals == 1`); the runner records `OptionSelected`/`ValueChanged` in its shadow tree, so a signal
  that mirrors the user's choice produces no echo patch, and programmatic updates produce no event (no feedback loops).
- **Context menus**: GTK capture-phase right-button gesture on the toplevel + `GtkMenu`, AppKit `NSView.menu`, Win32 `WM_CONTEXTMENU` +
  `TrackPopupMenu`; items report `MenuSelected(id)`; item IDs are unique per window (checked together with the menu bar).
- **Keyboard shortcuts**: `Window::new(..., shortcuts=[shortcut(id, "Mod+Shift+S")])`; matched once in the core against the
  `KeyPressed` events every host already reports (so identical on GTK/AppKit/Win32, also while an input has focus), delivered as
  `ShortcutActivated(id)` for the active window; validated by `validate_windows`.
- **Shim**: `create` kinds 10-13, `set` ops 20-28, event kinds 16-18 (see `docs/host-protocol.md`); `desktop/common`'s `NativeHost` converts
  slider values to integer positions so the three C shims stay trivial.
- **MemoryHost** enforces the rules above and adds `pick_option`, `slide_to`, `choose_context_item`, `serial_of`, `children_of`,
  `image_of`, `fit_of`, `options_of`, `selected_of`, `progress_of`, `slider_of`, `context_menu_of`.
- **TSX**: `<Image src fit onLoad onError>`, `<Select options selected onChange>`, `<Progress value indeterminate>`,
  `<Slider value min max step onChange>`, `<ContextMenu>` inside any element, `<Shortcut keys onTrigger>` inside `<Window>`;
  `encodedImage(...)`/`rgbaImage(...)` helpers; diagnostics with `file:line:col`. New example `examples/widgets` (`cmd/widgets`,
  `cmd/widgets_macos`, `cmd/widgets_windows`) and end-to-end scripts for all three platforms.
- **Honest caveats**: macOS and Windows were developed without those machines (C syntax-checked on Linux; verified by CI end-to-end
  scripts only). Win32 shows an indeterminate progress bar as a sweeping animation, ignores `opacity` for images and uses classic control
  looks; AppKit shows a container's context menu only on its empty area; frames are absolute, so `Move` never changes where a control is drawn: AppKit (subview order, which is also the
  accessibility order) and Win32 (z-order, which is also the Tab order) follow the core's child order after `Create` at an index and
  `Move` without recreating anything, GTK keeps its creation order for overlapping siblings (the core drives Tab traversal itself).

## 0.4.0 Stage 1 — host protocol v5

**Basic visual styling, light/dark theme tokens and TSX `style` support.** Elements can now carry colours, a font, a border
colour, a corner radius and an opacity, hosts paint them natively, and the TSX compiler lowers them to incremental bindings.
Migration from v4 (custom hosts and apps):

- `core.protocol_version` is **5**. New `Patch::SetVisualStyle(id, VisualStyle, border_width)` (C shim `set` op `18`, trace line
  `set-visual id=N color=#.. bg=#.. font=size/weight/family align=.. border=#../w radius=.. opacity=..`, `-` = unset). Custom
  hosts must handle the patch (and shim op `18`); `Host::measure_styled` and shim op `19` are additive (defaults provided).
- **Model** (`core/visual.mbt`): `Color` (RGBA, `Color::rgb/rgba/hex`, `to_hex`, `Eq`/`Show`), `FontWeight` (`Normal` 400,
  `Medium` 500, `Semibold` 600, `Bold` 700), `TextAlignment` (`Start`/`Center`/`End`; named so it does not clash with the Taffy
  `TextAlign` block-layout keyword that `Style::text_align` still is) and `VisualStyle { color, background_color, font_size,
  font_weight, font_family, text_align, border_color, border_radius, opacity }`. `Style` has a new `visual : VisualStyle`
  field (default: nothing set, platform look, follows the system theme). `opacity` is clamped to `0..1`.
  There is **no style inheritance**: a container's `color` does not reach its children.
- **Border colour and width do not double count**: the width is the existing layout `Style::border` (Taffy already reserves it);
  `border_color` only says how to paint it, and the host receives the layout width in `SetVisualStyle` (a colour without a
  width draws nothing, a width without a colour is just layout space). A uniform width is derived from the widest edge.
- **Visual-only changes never touch layout**: `color`, `background_color`, `border_color`, `border_radius`, `opacity` and
  `text_align` change emit exactly one `SetVisualStyle` and nothing else - Taffy is not told, nothing is remeasured or relaid
  out (`SessionStats.layouts` stays put; proven in `core/visual_wbtest.mbt` and `examples/tsx_todo`). The three **text metrics**
  `font_size`, `font_weight`, `font_family` dirty the node in Taffy, are measured with that font
  (`Host::measure_styled(kind, text, max_width, FontSpec)`, shim op `19` "set measure font" then `measure`) and relayout the
  dirty path only. Measurement-cache keys include the font.
- **Reactive path**: `Runtime::bind_visual_style(id, f)` (visual part only) and `bind_style` (a full `Style`, whose visual part is
  honoured) both run on the incremental binding path: `view_evals == 1`, `full_commits == 0`. A `ThemeChanged` event no longer
  requests a full commit; bindings that read the theme re-run and restyle in place.
- **Theme tokens**: `ThemePalette { theme, surface, card, text, muted, border, accent, on_accent, danger, on_danger, input }`,
  `ThemePalette::of(theme)`, `Runtime::palette()` (reactive) and `Runtime::is_dark()`. `Runtime::theme()` updates on
  `Event::ThemeChanged`.
- **`MemoryHost`** validates `SetVisualStyle` (normalised value, non-negative width, known node) and exposes `visual_of`,
  `border_width_of`, `visual_patches`, `styled_measure_calls`; `TracingHost` prints the `set-visual` line and forwards
  `measure_styled`.
- **GTK**: a per-widget `GtkCssProvider` scoped by a `luna-s<id>` class (no global collisions, reloaded in place, freed when the
  node is removed) paints colour, background, font size/weight/family, border, radius and opacity; `xalign`/`justify` for text
  alignment. Containers get an inner decoration box (GTK containers here are plain boxes). Pango measurement is font aware.
- **AppKit**: layer-backed views (background, border, corner radius via `CALayer`, `alphaValue` for opacity), `NSFont`,
  `textColor`, an attributed title for buttons and `alignment`; containers own a hit-test-transparent decoration view.
  `measure` uses the matching `NSFont`. Deployment target stays 13.0. A plain push button that gets a background becomes
  borderless (the layer is its face); toggles and checkboxes keep their bezel.
- **Win32**: per-node style state with a managed `HFONT` (DPI scaled, replaced and freed on restyle/remove/close) and a bounded
  `HBRUSH` cache (freed on close); `WM_CTLCOLORSTATIC/EDIT/BTN` for text colour and background; push buttons with a colour or
  background are owner drawn (`WM_DRAWITEM`) because themed buttons ignore `WM_CTLCOLORBTN`; container backgrounds, borders and
  rounded corners are painted by the host window / scroll panel under the controls (`RoundRect`, `SetWindowRgn` clipping);
  `SS_LEFT/CENTER/RIGHT` and `ES_*` alignment; `measure` selects the matching font. **Opacity caveat**: Win32 child windows
  cannot be faded individually without layered-window support that the process manifest does not declare, so opacity is
  approximated by compositing the colours Luna paints (text, background, border) over the surface behind the node; native control
  chrome (a themed checkbox glyph, a toggle's face) is not faded and a container's opacity does not fade its children.
- **TSX** (`luna-tsx`): `style={{ color, backgroundColor, fontSize, fontWeight, fontFamily, textAlign, borderColor, borderRadius,
  opacity }}`, static or reactive. Colours: `#rgb`, `#rgba`, `#rrggbb`, `#rrggbbaa`, `rgb()`, `rgba()` (comma or space/slash
  forms, `%` channels), `transparent`/`black`/`white`, or any `Color` expression; `palette()`, `theme()`, `isDark()`, `rgb(r, g, b)`
  and `rgba(...)` are built-in helpers (`palette()`/`theme()`/`isDark()` read the system theme reactively). A style whose only
  reactive parts are visual lowers to `rt.bind_visual_style` (the layout style is not rebuilt); otherwise to `rt.bind_style`.
  Diagnostics are `file:line:col` at the property: invalid colours (with the reason), `textAlign`/`fontWeight` keywords,
  `opacity` outside `0..1`, `fontSize <= 0` or `> 1000`, negative `borderRadius`. **Breaking**: `textAlign` now maps to the visual
  `TextAlignment` (`start`/`left`, `center`, `end`/`right`), not the Taffy `TextAlign` block keyword.
- `docs/tsx-dsl.md` no longer claims that `Window` `width`/`height` are ignored for the main window (fixed in 0.3.0).
- `examples/tsx_todo` is restyled (card surfaces, typography, muted completed items, primary and danger buttons, rounded
  borders, reactive light/dark palette).
- Tests: `core` native 160 / JS 156 (new `core/visual_wbtest.mbt`), GTK shim 23 (new `desktop/gtk/visual_wbtest.mbt`), `tsx` 62,
  `examples/tsx_todo` 16, `tests/tsx_fixtures` 12; whole project (with the merged `net/` tests) native 431 / JS 335. End-to-end: `tests/gtk-tsx.sh` asserts the
  `set-visual` patches and **real pixels** read back from the X server (`tests/xwd_pixels.py`, needs `x11-apps`), light and dark
  (`GTK_THEME=Adwaita:dark`); `tests/macos-tsx.sh` asserts the patches, `NSFont`/layer/alpha read-back (`LUNA_VISUAL_READBACK=1`)
  and a live system light/dark switch; `tests/windows-tsx.ps1` asserts the patches, the `HFONT` size/weight and owner-draw
  read-back, a live `AppsUseLightTheme` switch and that repeated restyling does not leak GDI objects.

### Also in this release: native async HTTP/HTTPS (`net/`)

- **Native async HTTP/HTTPS (`net/`)**, additive: no change to `core`, `taffy`, `desktop/*` or the host protocol.
  - `net` (portable, `native` and `js`): `HttpMethod`, `HttpRequest`, `HttpResponse`, `HttpError`, `RedirectPolicy`,
    `CancelToken`, `Url` (parse and RFC 3986 relative resolution), the `HttpClient` trait, `send` (the redirect engine) and
    `MockHttpClient` for deterministic tests. Redirects (`301`/`302`/`303`/`307`/`308`) are followed in MoonBit for every
    backend; a hop that changes scheme, host or port permanently strips `Authorization`, `Cookie` and
    `Proxy-Authorization`; `4xx`/`5xx` are responses; `max_response_bytes` bounds every hop.
  - Three single-hop backends with system TLS and proxies, awaited through `core/async` without blocking the UI loop and
    cancellable: macOS `NSURLSession` (ephemeral, no cookie storage; **no OpenSSL**, CI proves it with `otool -L` and
    `minos 13.0`), Windows `WinHTTP` (Schannel; no OpenSSL) and Linux `libcurl` (`dlopen("libcurl.so.4")`, runtime package
    `libcurl4`). Apps that link `net/linux` add `-ldl -lpthread`.
  - Tests: 36 portable tests (native and JS) and 19 integration scenarios per OS (`net/testkit`: loopback server, redirects,
    cross-origin stripping, timeout, cancel, byte cap, non-blocking concurrency, leak check, self-signed TLS rejection, real
    HTTPS). `tests/layering.sh` enforces the new layering. See [`docs/networking.md`](docs/networking.md).

## 0.3.0 (2026-12-15) — host protocol v4

Protocol v2 and v3 only existed on `main` before 0.3.0; v4 is what 0.3.0
ships. First public GitHub Release: prebuilt `--release` demos (Luna TSX Todo
and Luna Native) for macOS arm64, Windows x64 and Linux x64. Migration from v3
on `main` (custom hosts and apps):

- `core.protocol_version` is **4** (unchanged by Taffy integration: `Frame`,
  `Patch`, `Event`, and the C shim ABI v4 stay wire-compatible).
- **Primary-window initial size (fix; additive, protocol stays 4)**: window 0 used to ignore the `width`/`height` of its
  `Window` declaration — `core` sent no size patch for it and the GTK, AppKit and Win32 shims hard-coded `360x240` when they
  opened it, so an app declaring a bigger window (the `460x560` `examples/tsx_todo`) opened clipped until it was resized by hand.
  - New `Patch::SetWindowSize(win_id, w, h)` (C shim `set` op `17`, trace line `set-window-size window=0 size=460x560`):
    resizes the content area of an existing window to `w` x `h` logical pixels. `Session::start`/`run` sends it once for
    window 0, after `SetTitle`/`SetIcon`/`SetMenu` and before the first `Create`, only when the app declares both a positive
    `width` and `height`; apps that declare none (e.g. `examples/counter`, `Window::new(0, ...)` with the defaults) send no
    patch and keep the `360x240` host default. Secondary windows are unchanged (`OpenWindow` carries the size). Hosts that
    predate the patch reject the batch with `BatchRejected`, so custom hosts must handle `SetWindowSize` (and shim op `17`).
  - GTK: `gtk_window_set_default_size` + `gtk_window_resize` (the window is not shown yet at startup); the window size includes
    the in-window menu bar, so the layout viewport is a menu bar shorter than the declared height. AppKit: `setContentSize:`
    and the title bar stays where it was (the window grows downwards). Win32: `SetWindowPos` with the frame computed by
    `AdjustWindowRectExForDpi` including the menu bar (a non-client area), so the client area is exactly `w` x `h`
    (DPI-scaled). `MemoryHost` applies it to any existing window and rejects `w`/`h` <= 0 and unknown windows.
  - Tests: three `core` tests (primary size applied before the first layout, no patch without a declared size, `MemoryHost`
    validation), a GTK shim test (before and after the window is shown), and the end-to-end scripts: `tests/gtk-tsx.sh`
    asserts the X11 window is `460x560` at start, `tests/gtk-app.sh` that the counter keeps `360x240` (also under
    `GDK_SCALE=2`), `tests/macos-tsx.sh` and `tests/windows-tsx.ps1` assert the AppKit frame / Win32 client area.
- **GitHub Release packaging (new in 0.3.0)**:
  - `.github/workflows/release.yml` runs on `v*` tags and `workflow_dispatch` (optional `tag` input to re-run a release):
    it builds `--release` binaries of **Luna TSX Todo** (`cmd/tsx_todo*`) and **Luna Native** (`cmd/counter*`) on Linux x64,
    macOS arm64 and Windows x64, runs the end-to-end scripts against those release binaries, packages six archives
    (`luna-<demo>-<tag>-<os>-<arch>.zip|tar.gz`), writes `SHA256SUMS.txt` and creates the GitHub Release with bilingual notes.
    A `pull_request` run touching the workflow or `scripts/` builds, tests and packages everything but does not publish.
  - `scripts/package-macos.sh` is parameterised (`LUNA_TARGET`, `LUNA_APP_NAME`, `LUNA_EXEC_NAME`, plus the existing
    `LUNA_BUNDLE_ID`, `LUNA_APP_VERSION`, `LUNA_SIGN_IDENTITY`) so any `cmd/<pkg>` AppKit target can be bundled, e.g.
    `Luna TSX Todo.app`; the defaults still produce `Luna Native.app`. `lipo -archs` (`arm64` only), `plutil -lint` and
    `codesign --verify --deep --strict` stay inside the script's flow.
  - macOS x86-64 (Intel) is not supported: MoonBit ships no toolchain for it, so macOS archives are Apple Silicon only and
    ad-hoc signed (not notarized). Windows executables are not code-signed (SmartScreen warns).
  - macOS deployment target: `scripts/package-macos.sh` now builds with `MACOSX_DEPLOYMENT_TARGET=13.0`
    (`LUNA_MACOS_MIN_VERSION`, also written to `LSMinimumSystemVersion`); the first build on `macos-latest` (macOS 26 SDK)
    produced `minos 26.0` binaries that would not open on macOS < 26. `scripts/verify-macos-binary.sh` (run by the packaging
    script and the Release workflow) fails unless `LC_BUILD_VERSION` `minos` is `13.0` and only `/usr/lib` or
    `/System/Library` dylibs are linked. The release notes also document the macOS 15+ Gatekeeper `xattr` workaround.
- **Non-blocking async I/O on the desktop via `moonbitlang/core/async`'s `ExternalEventLoop`** (additive; protocol stays 4):
  - Each backend now exports a single-step native event pump and registers it with `@async.set_external_event_loop`, so
    `@async.sleep`, `@async/fs`, `@async/http` (incl. a local loopback server), `@async/socket`, WebSocket and child processes
    run on the **OS main thread** next to window events (UI, Taffy layout and all MoonBit code stay single-threaded):
    - C shim ABI additions `luna_<os>_poll(timeout_ms)` / `try_next()` / `wakeup()` (callable from any thread, no MoonBit
      state touched, never loses a wakeup) / `loop_init()` / `loop_terminate()`. GTK: GLib default main context iteration with a
      temporary timeout source and `g_main_context_wakeup`; AppKit: `nextEventMatchingMask` + `sendEvent:` + `updateWindows` and an
      application-defined `NSEvent` wakeup; Win32: `PeekMessageW` + `MsgWaitForMultipleObjectsEx(MWMO_INPUTAVAILABLE)` and a hidden
      `HWND_MESSAGE` wake window. The blocking `luna_<os>_next()` is now layered on `poll(-1)`.
    - MoonBit: `GtkLoop` / `MacLoop` / `WinLoop` implement `ExternalEventLoop`; `run_app(app, tasks?)` per backend and
      `desktop/common.run_async(host, app, signal, tasks?)` run the app as an async task inside a `TaskGroup`; remaining tasks are
      cancelled (their `defer` blocks run) when the last window closes, `Runtime::quit()` is called or a task fails.
    - `moon.pkg` needs no experimental flag with the current toolchain (0.1.20261126); `desktop/*` now import
      `moonbitlang/core/async` (native only). `core` and `taffy` stay platform-independent and testable on `native` and `js`.
  - `core`: new `Session` (`start`/`handle_event`/`flush`/`pump`/`finish`/`is_finished`/`runtime`), the stepwise form of `run`
    (`run` is now a thin loop over it, behaviour unchanged); `Runtime::on_wake(hook)` / `Runtime::request_commit()` so any code on
    the UI thread (an async task, later Stage 2 reactive flushes and resources) can wake the runner; `Host::try_next_event`
    (default `None`; implemented by `NativeHost` and `MemoryHost`); `describe_run_error`.
  - `desktop/common`: `Shim::poll` / `try_next` (defaults: unsupported), `NativeHost::try_next_typed_event`, `LoopSignal`,
    `run_async`, `LoopError`, `HostUnavailable`.
  - New sample `examples/async_io` (+ `cmd/async_io`, `cmd/async_io_macos`, `cmd/async_io_windows`): a timer, an `@fs` round
    trip and a loopback `@http` request next to a live window; `--selftest` / `--selftest-click` for CI. New scripts
    `tests/gtk-async.sh`, `tests/macos-async.sh`, `tests/windows-async.ps1`; CI runs them on all three platforms.
  - Tests: `Session`/wake-hook tests (native + JS), `run_async` tests with `MemoryHost`, GTK contract tests (`poll(Some(0))`,
    timed wait, foreign-thread wakeup while blocked and before `poll`, queued events) and real async I/O concurrent with GUI events.
  - CI note: `moon test core examples` only ever tested `core` (`examples` is not a package); CI now lists `examples/counter` and
    `examples/async_io` explicitly.
  - Caveats: async tasks pause while a native modal dialog runs its own loop; CPU-bound handlers still block the UI; one external
    loop per process; on Linux and macOS HTTPS goes through OpenSSL loaded dynamically by `core/async/tls` (Windows uses
    Schannel), so a standalone macOS `.app` that makes HTTPS requests must bundle `libssl`/`libcrypto` (or use a future optional
    native HTTP bridge).
- **Solid-style fine-grained reactivity and incremental UI bindings (Stage 2; additive, protocol stays 4)**:
  - `core`: a pure MoonBit reactive graph (no new dependencies, native and JS): `Signal` (`get`/`peek`/`set`/`update`/`notify`),
    lazy `Memo` (diamond-safe, equality short-circuit), `Effect` / render effects, `Owner` scopes (`Runtime::create_root`,
    `create_scope`, `create_child_scope`, `on_cleanup`; re-running or disposing a computation disposes what it created),
    `Runtime::batch` / `untrack` / `flush`, bounded handling of cycles and re-entrant writes (`Runtime::reactive_errors`).
  - Bindings on mounted nodes: `Runtime::bind_text` / `bind_style` / `bind_checked` / `bind_enabled` / `bind_cursor` /
    `bind_children`, `Runtime::show` and keyed `Runtime::for_each` (one `Owner` per row). New `App::setup` (default: nothing)
    runs once after the first mount. `Session` applies bound changes straight to the mounted nodes (one patch per changed
    property, `TaffyTree::set_style` on the node, relayout of the dirty path only) without evaluating the view or diffing; a view
    that reads a changed signal still commits the whole tree exactly as before. `Session::stats()` / `SessionStats` expose what
    the commit path did.
  - `Resource[T]`: `Runtime::create_resource` (portable state machine; `loading`/`value`/`error` signals; stale request
    cancelled when the source changes or the owner is disposed) and native-only `Runtime::create_async_resource(group, ...)`
    over `moonbitlang/core/async` (`Task::cancel`). All on the UI thread through `Runtime::on_wake`; no `desktop/` change.
  - `taffy`: incremental rounding (`TaffyTree` skips subtrees whose unrounded layout and offset did not change), verified
    against full rounding on random edit sequences. Public API unchanged.
  - `diff_node` returns early for the physically same element object.
  - `examples/counter` and `examples/async_io` use bindings, a `Memo` and (async_io) a cancellable timer-driven `Resource`; their
    views are static skeletons. The E2E scripts are unchanged and pass.
  - Measured (Linux x86-64, i5-13500H, `moon bench core --release`), one text update, whole-tree rebuild+diff → one binding:
    103 nodes 45.42 → 8.48 µs, 503 nodes 218.54 → 18.64 µs, 1,003 nodes 456.68 → 32.59 µs (native); 52.39 → 10.81,
    254.99 → 29.79, 526.44 → 54.23 µs (JS). Style updates: 38.97 → 9.14, 191.85 → 18.87, 396.25 → 33.25 µs (native). Details and
    caveats in `docs/architecture.md` section 5.3.
  - Tests: core + examples 147 native / 138 JS, taffy 41 native / 41 JS, 212 in the full native run.
  - Migration: nothing breaks. Existing apps keep reading signals in `view`; to adopt bindings, make `view` a static skeleton and
    move state-dependent properties into `setup`. A dynamic region (`bind_children`/`show`/`for_each`) needs a stable root ID
    and must not reuse an ID that is already mounted elsewhere.
- **TSX → MoonBit DSL compiler `luna-tsx` (Stage 3; additive, protocol stays 4, no `core`/`desktop` API change)**:
  - New package `tsx/` (pure MoonBit, standard library only; lexer, parser, AST, analyzer, codegen, diagnostics, CLI argument
    handling) and command `cmd/luna-tsx` (native only; imports `tsx` only). No JS, Node, Python or Rust at build or run time.
  - Input is a `.luna.tsx` file: components (compile-time inlined, props with defaults, `children`), `createSignal` /
    `createMemo` / `createEffect` / `createResource` / `batch` / `untrack` / `onCleanup`, `<Window>` (multi-window via
    fragments, `<Menu>`/`<MenuItem>`, `onKeyDown`), layout containers, `Label`/`Button`/`Input`/`Textarea`/`Checkbox`/
    `Toggle`/`Spacer`, `<Show>` and keyed `<For>`, and `mbt` blocks for plain MoonBit.
  - Output follows the Stage 2 contract: static `App::view` skeleton with stable element ids (`id="name"` → `id_name`),
    `App::setup` with `bind_text` / `bind_style` / `bind_enabled` / `bind_checked` / `bind_cursor`, `<Show>` → `Runtime::show`,
    `<For key>` → keyed `Runtime::for_each` with a per-row `Owner` and `Runtime::new_id()` ids that cannot collide with the
    static ones.
  - `style={{...}}` lowers to Taffy `Style`: Flexbox (incl. the `flex` shorthand), sizes (px, `%`, `auto`), padding/margin/gap/
    border/inset shorthands, positioning, overflow, CSS Grid templates (`fr`, `minmax`, `repeat`) and placements. Static values
    become `Style` literals; reactive values produce a `bind_style` while the skeleton keeps the static part.
  - CLI: `luna-tsx [--out PATH] [--check] [--stdout] [--package ALIAS] <files|dirs>`; deterministic header; diagnostics as
    `file:line:col: error: message`; exit codes 0 (ok), 1 (compile errors or stale `--check`), 2 (usage or I/O).
  - New example `examples/tsx_todo` (`app.luna.tsx` → committed `app.gen.mbt`) with launchers `cmd/tsx_todo`,
    `cmd/tsx_todo_macos`, `cmd/tsx_todo_windows`; headless tests prove through `Session::stats` that updates are incremental
    (`view_evals == 1`, `full_commits == 0`). `tests/tsx_fixtures` compiles a broad TSX gallery with `moon check`/`moon test`.
  - Tests: `tsx` 52, `examples/tsx_todo` 12, `tests/tsx_fixtures` 8 (72 on native and 72 on JS); core + examples 148 native /
    139 JS, taffy 41 / 41, 285 in the full native run under Xvfb. New GUI end-to-end scripts `tests/gtk-tsx.sh`,
    `tests/macos-tsx.sh`, `tests/windows-tsx.ps1`; CI also runs `luna-tsx --check`, the TSX tests on native and JS and
    `tests/tsx-warnings.sh` (zero warnings in the new packages on both targets).
  - `tests/layering.sh`: `tsx` imports no Luna package, `cmd/luna-tsx` imports `tsx` only (it is exempt from the "exactly one
    backend" rule of `cmd/*`), `tests/tsx_fixtures` imports `core` only.
  - Fix found by the Windows/macOS end-to-end runs: the Win32 and AppKit shims only accept appending `Create`s (`index == child
    count`), but `diff_node` created a new child at its position even in front of kept siblings (e.g. a keyed `<For>` list whose
    filter brings rows back). `diff_node` now remounts the kept siblings after the first inserted child, so every `Create` is an
    append on all hosts; covered by a `core` test and a `tsx_todo` test that replays the batches against the append-only rule.
  - Docs: new `docs/tsx-dsl.md`; `docs/architecture.md`, `docs/testing.md`, `README.md` and `README.en.md` updated.
  - Limits (see `docs/tsx-dsl.md`): JSX only in `return`, `<For>` render functions and `fallback`; `<Show>`/`<For>` bodies are
    a single element; no `id=` inside them; window titles are static; no colours/fonts (core `Style` has none); `number` maps
    to `Int`; no source maps. macOS x86-64 stays unsupported (MoonBit ships no toolchain for it).
- **Pure MoonBit Taffy layout engine (`taffy/` + `core/` integration)**:
  - Added standalone pure MoonBit `taffy/` package implementing CSS Block,
    Flexbox (including multi-line `flex-wrap`), CSS Grid (explicit/implicit
    tracks, `fr`/percentage/`minmax`/`repeat`, named lines/areas, spans, dense
    auto-flow), out-of-flow (`absolute`/`fixed`) positioning, margins, borders,
    padding, gaps, `aspect-ratio`, and scrollable overflow — passing
    **6,604/6,604** non-float upstream Gentest fixtures on both `--target native`
    and `--target js`, with zero Luna/OS dependencies.
  - Replaced `core`'s hand-written single-line flexbox layout with `taffy/`:
    `core` now imports `taffy` only (`tests/layering.sh` updated to enforce
    `taffy ← core ← desktop/common ← desktop/<os>`).
  - `core.Style` now exposes Taffy's full CSS style surface (and re-exports
    Taffy's CSS value types so apps still import `@core` only), plus ergonomic
    helpers (`px`, `pct`, `edges_all`/`edges_xy`/`edges`, `margin_all`/
    `margin_sides`, `gap_all`/`gap_xy`, `track_px`/`track_fr`/`track_pct`/
    `track_minmax`/`track_repeat`, `grid_line`/`grid_span`/`grid_range`,
    `Style::grid`) and `grid()` / `block()` element constructors (emitting
    logical `kind_column` for protocol v4 compatibility). `Insets`, `Align`, and
    `Justify` are replaced by Taffy's `Rect[LengthPercentage]`, `AlignItems`,
    and `AlignContent`/`JustifyContent`.
  - `Placer` maintains a persistent `TaffyTree` per mounted window so unchanged
    subtrees hit Taffy's built-in layout cache, feeds `Host::measure` through
    Taffy's leaf measure callback with measurement caching intact, reports
    scroll content extent via `Layout::content_size()`, and triggers incremental
    relayout on style-only reactive changes as well as text/structure diffs.
  - Updated `examples/counter` desktop action bar (`Inspector`, `Clipboard`,
    `Alert`) to use a 3-column CSS Grid (`1fr 1fr 1fr`, `gap: 6px`) verified by
    E2E assertions on Linux, macOS arm64, and Windows CI.
  - Updated benchmarks in `core/bench_wbtest.mbt` (including a 504-node CSS
    Grid benchmark): on Linux native `--release`, 13 nodes `15.22 µs`, 103 nodes
    `54.47 µs`, 503 nodes `298.35 µs`, 1,003 nodes `634.46 µs`, 504-node CSS
    Grid `322.69 µs` (see `docs/architecture.md` Section 5.1).
- **Desktop integration & multi-window**:
  - `Element` gains `cursor : String` (constructors default `cursor~ = ""`;
    standard constants `cursor_default`, `cursor_pointer`, `cursor_text`,
    `cursor_wait`, `cursor_crosshair`, `cursor_not_allowed`,
    `cursor_ew_resize`, `cursor_ns_resize`).
  - New core types: `Theme` (`Light`/`Dark`), `Icon` (raw RGBA8888),
    `MenuItem` (`menu_item`, `menu_separator`), `Menu` (`menu`), and `Window`
    (`Window::new`, `window_parent`, `validate_windows`).
  - `App` gains defaulted `windows(Self) -> Array[Window]` (defaults to
    primary window `0` wrapping `view()`). `Host` gains defaulted
    `window_viewport`, `window_scale_percent` and `theme`.
  - `Patch` gains `SetCursor`, `OpenWindow`, `CloseWindow`, `SetTitle`,
    `SetIcon`, `SetMenu`, `SetClipboard`, `ReadClipboard`, `OpenFileDialog`,
    `SaveFileDialog`, and `MessageDialog`. `Create` with `parent <= 0` mounts
    the root of window `-parent`.
  - `Event` gains `WindowResized`, `CloseRequested`, `WindowClosed`,
    `Activated`, `ThemeChanged`, `MenuSelected`, `ClipboardRead`, and
    `DialogResult`. Window close buttons now emit `CloseRequested(win_id)`
    instead of immediately destroying the window; call `Runtime::cancel_close()`
    inside `on_event` to veto, otherwise `core.run` closes the window.
  - `Runtime` gains `set_clipboard`, `read_clipboard`, `open_file_dialog`,
    `save_file_dialog`, `message_dialog`, `cancel_close`, `quit`, and `theme()`.
  - C shim ABI v4 adds `luna_<os>_metric(win_id, kind)` and extends `set`
    opcodes (`6`–`16`) and `next` event kinds (`10`–`15`).
  - View-update cost benchmarks added in `core/bench_wbtest.mbt` (measured
    `5.86 µs` for 13 nodes and `585 µs` for 1,003 nodes on native release;
    decided not to add fine-grained reactivity — see `docs/architecture.md`
    Section 5.1).
  - Added `scripts/package-macos.sh` to build a release macOS arm64
    `Luna Native.app` bundle (`Info.plist`, generated `AppIcon.icns`, ad-hoc
    `codesign`) with CI bundle/architecture/signature verification; hardened
    Windows CI MoonBit installation with retries against transient directory
    lock errors.

v3 (also in this release):

- `core.protocol_version` is **3**. `Patch` gains `SetChecked`, `SetEnabled`,
  `Focus`, `SetSelection` and `ScrollTo`; `Event` gains `Toggled`,
  `FocusChanged`, `SelectionChanged`, `Scrolled`, `KeyPressed` and
  `Composition`. Exhaustive `match`es over either enum need new arms.
- `Element` has two new fields, `checked` and `enabled`; `label`, `button` and
  `input` take `enabled~`. New constructors `checkbox`, `toggle`, `textarea`
  and the new kinds `kind_checkbox`, `kind_toggle`, `kind_textarea`.
  `scroll` is implemented by all three backends.
- The C shim ABI is typed: `luna_<os>_next()` returns the event kind (0 closed,
  1 resized, 2 pressed, 3 text, 4 toggled, 5 focus, 6 selection, 7 scrolled,
  8 key, 9 composition) and the payload is read with `event_id/a/b/text_*`;
  `frame` takes the content size; `set(op, ...)` is new; `event_kind` is gone.
- The three backends implement `desktop/common`'s `Shim` trait and get their
  `Host` from `NativeHost[S]`. `@gtk.open_host()`, `@macos.open_host()` and
  `@windows.open_host()` replace the per-backend host types and the free
  `apply`/`next_typed_event`/`close` functions (use the methods on the host).
- `App` handlers can now call `Runtime::focus`, `select` and `scroll_to`; the
  runner moves focus on `Tab` itself (hosts swallow it and report
  `KeyPressed("Tab", mods)`), skipping disabled controls. A `scroll` child of a
  column with `grow > 0` starts at zero height (CSS `flex: 1`) instead of
  squeezing its siblings.
- The default window of the sample is unchanged (360x240); the sample app grew a
  scrolling settings area (ids 8-13).

v2 (also in this release):

Breaking (migration notes for custom hosts and apps):

- `core.protocol_version` is **2**. A host built for v1 is refused with
  `ProtocolMismatch(1)`.
- `Element.size` is replaced by `Element.style : Style`. Constructors take
  `style~` instead of `size~`: `label(2, "x", size=32)` becomes
  `label(2, "x", style=Style::tall(32))`. Children no longer share space equally
  by default; the default is now flexbox-like (content size, `grow` 0, `shrink`
  1, cross axis stretched). Equal sharing is `Style::flex(1)` on each child.
  The fixed 8-pixel gap is gone: set `gap`/`padding` explicitly.
- `Frame` has two new fields, `content_width` and `content_height` (use
  `Frame::new(id, x, y, w, h)` where they equal the size). Descendants of a
  `scroll` container are placed relative to the container's content origin.
- `Host::place` now receives only the frames that changed since the last call
  (all frames on mount and after a display-scale change); a host must not assume
  it is given the whole tree. The runner lays out again after every non-empty
  batch (a text change can change a measured size), not only after structural
  ones.
- `TreeError.NegativeSize` is now `NegativeStyle`.

Added:

- `Style` (`width`, `height`, `min_*`, `max_*`, `grow`, `shrink`, `padding`
  as `Insets`, `gap`, `align`, `justify`, `align_self`), `Align`, `Justify`,
  `layout_with(root, w, h, measure)` and the `scroll` element kind.
- `Host::measure(kind, text, max_width)` (defaulted to the deterministic
  `estimate_metrics`) and `Host::scale_percent()` (defaulted to 100). The
  runner caches measurements and drops the cache when the scale changes.
- `luna_<os>_scale`, `luna_<os>_measure` and `luna_<os>_measure_height` in the
  C shim ABI. GTK measures with GTK/Pango, AppKit with cell metrics, Win32 with
  GDI. Win32 is per-monitor DPI aware (v2) and converts logical to physical
  pixels; `LUNA_FORCE_SCALE=150` forces a scale for tests.
- `MemoryHost::push_scale` and `measure_calls`; `luna: scale N` in the trace.

## 0.2.0 — host protocol v1

Breaking (migration notes for custom hosts and tools):

- `Element` has a new required field `size : Int32` (0 = share the remaining
  space equally). Prefer the constructors `column`, `row`, `label`, `button`,
  `input`, which default it.
- `core.Counter`, `Counter::press` and `run_counter` are removed. Write an
  `App` (`runtime`, `view`, `on_event`) and call `core.run(host, app)`; the
  sample is `examples/counter`. `run` returns `Result[Unit, RunError]` instead
  of `Bool`.
- `core.update` no longer replaces the whole root when the shape changes: it
  matches by ID and kind, creates/removes only what differs (removals first)
  and remounts a parent's children only when their order changed.
- The runner no longer sends an empty batch for events that change nothing,
  and re-places frames only on resize or when a batch creates/removes nodes.
- The `tests/windows-ui.ps1` and `tests/macos-ui.sh` scripts (old counter
  prototype) are replaced by `tests/windows-app.ps1` and `tests/macos-app.sh`.

Added:

- `core.protocol_version` (1) and `Host::protocol_version` (defaulted);
  `run` rejects other versions with `ProtocolMismatch`.
- `Signal`, `Runtime` (one host event = one commit), `App`, `RunError`.
- `validate` / `TreeError` for the tree invariants the hosts rely on.
- `MemoryHost` (headless reference host) and `TracingHost` (stable `luna:`
  trace of batches, frames and events).
- `examples/counter`: counter + reset + text input, launched by all backends.
- `tests/layering.sh`, `tests/gtk-app.sh`, `tests/windows-app.ps1`,
  `tests/windows-physical.ps1`, `tests/macos-app.sh`; GitHub Actions CI on
  Linux, macOS and Windows.

## 0.1.0 — prototype

GTK 3, AppKit and Win32 hosts, shared row/column layout, single-line text
input, typed events (`Closed`, `Resized`, `Pressed`, `TextChanged`).
