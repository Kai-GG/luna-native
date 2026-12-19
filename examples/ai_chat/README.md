# Luna AI Chat (`examples/ai_chat`)

The **v0.6.0 flagship desktop application** for Luna Native — a multi-file TSX native AI streaming & WebSocket live-collaboration chat client running on Linux (GTK 3), macOS arm64 (AppKit), and Windows (Win32).

## What It Showcases

- **Multi-file TSX with Wave 1C Symbol Isolation**: 7 `.luna.tsx` modules (`app.luna.tsx`, `components.luna.tsx`, `sidebar.luna.tsx`, `chat_pane.luna.tsx`, `inspector.luna.tsx`, `modals.luna.tsx`, `settings_window.luna.tsx`) compiled into `app.gen.mbt` by `luna-tsx`, with pure MoonBit domain/protocol/store/services modules testable headlessly on both `--target native` and `--target js`.
- **AI SSE Streaming + Built-in Offline Demo Mode**:
  - **Demo Mode** (default — zero API key required): deterministic scripted Markdown streaming with headings, bold/italic/inline code, fenced code blocks with working **Copy**, clickable links (`OpenExternal`), lists, blockquotes, and tables.
  - **OpenAI SSE Mode**: streams `/v1/chat/completions` (`fetch_sse` + `CancelToken`, Bearer token via password `<Input>` kept in memory only).
- **WebSocket Collaboration Room Mode**: connects to any `ws://` / `wss://` relay or echo server using `net/` full-duplex WebSocket + `reconnecting` helper + `CancelToken`.
- **v0.6.0 Core & Widgets**:
  - Variable-height `<VirtualList measure stickToBottom>` with a **2k Msgs** benchmark button demonstrating bounded mounted nodes (`<= 50`) across 2,000 variable-height messages.
  - Pure MoonBit `<Markdown streaming>` rendering inside message cards.
  - Collapsible `<Tree>` workspace sidebar with keyboard navigation and reactive `<ContextMenu>` (Rename, Pin/Unpin, Export JSON, Delete).
  - Sortable, column-resizable `<Table>` inside `<Tabs>` + nested keyboard/mouse-resizable `<SplitPane>`.
  - Protocol v10 secondary **Settings & Connections** `<Window>` with `WindowBounds` persistence, `<Modal>` Command Palette (`Ctrl/Cmd+K`) / Confirm Clear / Export JSON, anchored Mode/Model `<Popover>`, tooltips, focusable template cards with `focusStyle`, file drop context attachment, atomic JSON persistence, system tray, and desktop notifications.

## Running Locally

```sh
# Regenerate app.gen.mbt from the 7 .luna.tsx modules (verified in CI by --check)
moon run cmd/luna-tsx --target native -- examples/ai_chat/app.luna.tsx

# Run on Linux (GTK 3)
moon build cmd/ai_chat --target native
_build/native/debug/build/cmd/ai_chat/ai_chat.exe

# Run offline with built-in loopback SSE + WebSocket fixture servers & protocol trace
LUNA_DATA_DIR=/tmp/luna-ai-demo _build/native/debug/build/cmd/ai_chat/ai_chat.exe --fixture --trace

# macOS arm64 (AppKit) / Windows (Win32)
moon run cmd/ai_chat_macos --target native
moon run cmd/ai_chat_windows --target native
```

> **macOS note:** macOS arm64 (Apple Silicon, macOS 13.0+) is supported; **macOS x86-64 (Intel) is not supported** (MoonBit ships no toolchain for it).

## Testing

```sh
# Headless unit + MemoryHost + MockHttpClient/MockWebSocketClient tests
moon test examples/ai_chat --target native
moon test examples/ai_chat --target js

# GTK 3 end-to-end test under Xvfb
xvfb-run -a -s '-screen 0 1280x1024x24' sh tests/gtk-ai-chat.sh
```
