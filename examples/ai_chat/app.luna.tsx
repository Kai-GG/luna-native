// Luna AI Chat — v0.6.0 Flagship Multi-File TSX Desktop Application.
//
// Showcases every v0.6.0 capability end-to-end:
// - Multi-file TSX with per-file symbol isolation (6 imported .luna.tsx modules)
// - Native SSE streaming (OpenAI-compatible /v1/chat/completions + offline Demo Mode)
// - Native full-duplex WebSocket collaboration rooms (reconnecting + CancelToken)
// - Variable-height <VirtualList measure stickToBottom> + 2,000-message benchmark
// - Pure MoonBit <Markdown streaming> with Copy button & OpenExternal links
// - Collapsible <Tree> sidebar with keyboard nav + reactive <ContextMenu>
// - Sortable/resizable <Table> in <Tabs> + keyboard-resizable <SplitPane>
// - Protocol v10 secondary Settings <Window> with WindowBounds persistence,
//   <Modal> Command Palette / Clear / Export, anchored <Popover>, tooltips,
//   focusable containers with focusStyle, and scoped shortcuts (Mod+K, Escape)
// - v0.5.0 file drop attachment, atomic JSON persistence, tray & notifications.
import { createSignal, createMemo, createEffect, batch } from "luna";
import { WorkspaceSidebar } from "./sidebar.luna.tsx";
import { ChatPane } from "./chat_pane.luna.tsx";
import { InspectorPanel } from "./inspector.luna.tsx";
import {
  CommandPaletteBody,
  ConfirmClearBody,
  ExportJsonBody,
  ModePopoverBody,
} from "./modals.luna.tsx";
import { SettingsWindowBody } from "./settings_window.luna.tsx";

export default function AiChat() {
  const [convs, setConvs] = createSignal<Conversation[]>(default_conversations());
  const [activeId, setActiveId] = createSignal("conv-welcome");
  const [selectedTree, setSelectedTree] = createSignal<string | null>(Some("conv-welcome"));
  const [treeFilter, setTreeFilter] = createSignal("");
  const [treeNote, setTreeNote] = createSignal("Click or arrow-navigate folders & sessions");

  const [mode, setMode] = createSignal("demo");
  const [sseUrl, setSseUrl] = createSignal(default_settings().sse_url);
  const [apiToken, setApiToken] = createSignal("");
  const [modelName, setModelName] = createSignal(default_settings().model_name);
  const [wsUrl, setWsUrl] = createSignal(default_settings().ws_url);
  const [themeMode, setThemeMode] = createSignal("system");
  const [trayOn, setTrayOn] = createSignal(false);
  const [trayClicks, setTrayClicks] = createSignal(0);

  const [mainBounds, setMainBounds] = createSignal("");
  const [settingsBounds, setSettingsBounds] = createSignal("");
  const [allowSettingsClose, setAllowSettingsClose] = createSignal(true);

  const [phase, setPhase] = createSignal("idle");
  const [streaming, setStreaming] = createSignal(false);
  const [streamMsgId, setStreamMsgId] = createSignal(-1);
  const [streamChunks, setStreamChunks] = createSignal(0);
  const [streamBytes, setStreamBytes] = createSignal(0);

  const [wsStatus, setWsStatus] = createSignal("Idle");
  const [wsConnected, setWsConnected] = createSignal(false);
  const [wsBytes, setWsBytes] = createSignal(0);

  const [draft, setDraft] = createSignal("");
  const [follow, setFollow] = createSignal(true);
  const [attachments, setAttachments] = createSignal<AttachedFile[]>([]);

  const [tab, setTab] = createSignal("session");
  const [metrics, setMetrics] = createSignal<MetricEntry[]>(default_metrics());
  const [selectedMetric, setSelectedMetric] = createSignal<number | null>(None);
  const [sortBy, setSortBy] = createSignal("");
  const [sortDir, setSortDir] = createSignal("");
  const [resizeNote, setResizeNote] = createSignal("drag column divider to resize");
  const [focusedTemplate, setFocusedTemplate] = createSignal("");

  const [modalKind, setModalKind] = createSignal("");
  const [showModePop, setShowModePop] = createSignal(false);
  const [lastLink, setLastLink] = createSignal("");
  const [lastCopied, setLastCopied] = createSignal("");
  const [flash, setFlash] = createSignal("Ready — Demo Mode active (Ctrl/Cmd+K for commands)");
  const [settingsStatus, setSettingsStatus] = createSignal("Changes apply immediately; Save persists JSON.");

  const dark = createMemo(() => effective_dark(themeMode(), isDark()));
  const treeNodes = createMemo(() => workspace_tree_nodes(convs(), treeFilter()));
  const messages = createMemo(() => active_messages(convs(), activeId()));
  const currentTitle = createMemo(() => active_title(convs(), activeId()));
  const selectedTreeId = createMemo(() => selectedTree().unwrap_or(activeId()));
  const selectedIsFolder = createMemo(() => is_folder_id(selectedTreeId()));
  const selectedTitle = createMemo(() => selected_conv_title(convs(), selectedTreeId()));
  const selectedPinned = createMemo(() => selected_conv_pinned(convs(), selectedTreeId()));
  const exportPreview = createMemo(() =>
    export_conversation_json(active_conversation_or_first(convs(), activeId()))
  );
  const windowTitle = createMemo(() =>
    `Luna AI Chat — ${currentTitle()} (${mode_label(mode())})`
  );

  function currentSnapshot(): StoreSnapshot {
    return StoreSnapshot::{
      settings: AppSettings::{
        mode: mode(),
        sse_url: sseUrl(),
        model_name: modelName(),
        ws_url: wsUrl(),
        theme_mode: themeMode(),
        tray_enabled: trayOn(),
        main_bounds: mainBounds(),
        settings_bounds: settingsBounds(),
      },
      active_id: activeId(),
      conversations: convs(),
    };
  }

  function recordMetric(kind: string, target: string, status: string, latency: number, bytes: number, detail: string) {
    setMetrics(list => push_metric(list, kind, target, status, latency, bytes, detail));
  }

  function saveWorkspace() {
    const snap = currentSnapshot();
    setFlash("Saving workspace...");
    setSettingsStatus("Saving...");
    save_store_async(snap, (err) => {
      if (err == "") {
        setFlash(`Saved workspace to ${data_location()}`);
        setSettingsStatus("Saved settings & WindowBounds.");
      } else {
        setFlash(`Save failed: ${err}`);
        setSettingsStatus(`Save failed: ${err}`);
      }
    });
  }

  function selectTreeNode(id: string) {
    setSelectedTree(Some(id));
    if (is_folder_id(id)) {
      setTreeNote(`Folder selected: ${id}`);
    } else {
      const nextMode = conv_mode_or(convs(), id, mode());
      batch(() => {
        setActiveId(id);
        setTreeNote(`Session: ${selected_conv_title(convs(), id)}`);
        setMode(nextMode);
      });
      scrollToEnd(id_chat_list);
    }
  }

  function addConversation(folder: string) {
    const m = folder == "rooms" ? "ws" : mode() == "ws" ? "demo" : mode();
    const res = create_conversation(convs(), folder, m, modelName());
    batch(() => {
      setConvs(res.convs);
      setActiveId(res.id);
      setSelectedTree(Some(res.id));
      setMode(m);
      setFlash(`Created ${folder == "rooms" ? "live room" : "AI session"} ${res.id}`);
    });
  }

  function renameSelected() {
    const target = selectedTreeId();
    if (!is_folder_id(target)) {
      const nextName = `${selected_conv_title(convs(), target)} (Renamed)`;
      setConvs(list => rename_conversation(list, target, nextName));
      setFlash(`Renamed session to ${nextName}`);
    }
  }

  function togglePinSelected() {
    const target = selectedTreeId();
    if (!is_folder_id(target)) {
      setConvs(list => toggle_pin_conversation(list, target));
      setFlash(`Toggled pin for ${target}`);
    }
  }

  function deleteSelected() {
    const target = selectedTreeId();
    if (!is_folder_id(target)) {
      const next = delete_conversation(convs(), target);
      batch(() => {
        setConvs(next);
        if (next.length() > 0) {
          setActiveId(next[0].id);
          setSelectedTree(Some(next[0].id));
        }
        setFlash(`Deleted session ${target}`);
      });
    }
  }

  function handleStreamEvent(convId: string, msgId: number, kind: string, ev: AiStreamEvent) {
    const tag = stream_ev_kind(ev);
    if (tag == "delta") {
      const chunk = stream_ev_text(ev);
      batch(() => {
        setStreamChunks(c => c + 1);
        setStreamBytes(b => b + chunk.length());
        setConvs(list => append_delta_to_message(list, convId, msgId, chunk, `${kind} • streaming (${streamChunks()} chunks)`));
      });
    } else if (tag == "progress") {
      setStreamBytes(stream_ev_bytes(ev));
    } else if (tag == "done") {
      const chunks = stream_ev_chunks(ev);
      const bytes = stream_ev_bytes(ev);
      batch(() => {
        setStreaming(false);
        setPhase("idle");
        setStreamMsgId(-1);
        setConvs(list => finish_message(list, convId, msgId, `${kind} • ${chunks} chunks • ${format_bytes(bytes)}`));
        setFlash(`Stream finished (${chunks} chunks, ${format_bytes(bytes)})`);
        recordMetric(kind, modelName(), "200 OK", 42, bytes, `Completed ${chunks} chunks in ${convId}`);
      });
      if (chunks >= 4) {
        ignore(notify("Luna AI Chat", `Reply complete (${chunks} chunks, ${format_bytes(bytes)})`));
      }
    } else if (tag == "cancelled") {
      batch(() => {
        setStreaming(false);
        setPhase("idle");
        setStreamMsgId(-1);
        setConvs(list => finish_message(list, convId, msgId, `${kind} • cancelled`, suffix="\n\n_(Stream cancelled)_"));
        setFlash("Cancelled in-flight stream");
        recordMetric(kind, modelName(), "CANCELLED", 0, streamBytes(), "Cancelled via CancelToken");
      });
    } else {
      const err = stream_ev_text(ev);
      batch(() => {
        setStreaming(false);
        setPhase("error");
        setStreamMsgId(-1);
        setConvs(list => finish_message(list, convId, msgId, `${kind} • error`, suffix=`\n\n> **Error:** ${err}`));
        setFlash(`Stream failed: ${err}`);
        recordMetric(kind, sseUrl(), "ERR", 0, streamBytes(), err);
      });
    }
  }

  function launchAiStream(promptText: string, forceDemo: boolean) {
    const clean = promptText.trim(chars=" \t\r\n").to_owned();
    if (clean == "") {
      return;
    }
    const convId = activeId();
    const useDemo = forceDemo || mode() == "demo";
    if (!useDemo) {
      const err = sse_endpoint_error(sseUrl());
      if (err != "") {
        setPhase("error");
        setFlash(err);
        return;
      }
    }
    const fullPrompt = compose_prompt_with_attachments(clean, attachments());
    const prior = active_messages(convs(), convId);
    const userMsgId = next_message_id(convs());
    const replyMsgId = userMsgId + 1;
    const kind = useDemo ? "DEMO" : "SSE";
    batch(() => {
      setFollow(true);
      setDraft("");
      setAttachments([]);
      setStreaming(true);
      setPhase("streaming");
      setStreamMsgId(replyMsgId);
      setStreamChunks(0);
      setStreamBytes(0);
      setConvs(list =>
        append_message(
          append_message(list, convId, ChatMessage::{
            id: userMsgId,
            role: "user",
            author: "You",
            content: fullPrompt,
            meta: mode_label(useDemo ? "demo" : "sse"),
            streaming: false,
          }),
          convId,
          ChatMessage::{
            id: replyMsgId,
            role: "assistant",
            author: useDemo ? "Luna Demo AI" : modelName(),
            content: "",
            meta: `${kind} • connecting`,
            streaming: true,
          }
        )
      );
      setFlash(useDemo ? "Streaming Demo Markdown response..." : `Streaming SSE from ${sseUrl()}...`);
    });
    scrollToEnd(id_chat_list);
    if (useDemo) {
      start_demo_stream(fullPrompt, (ev) => handleStreamEvent(convId, replyMsgId, "DEMO", ev));
    } else {
      const resolved = sse_endpoint_resolved(sseUrl());
      start_sse_stream(resolved, apiToken(), modelName(), prior, fullPrompt, (ev) =>
        handleStreamEvent(convId, replyMsgId, "SSE", ev)
      );
    }
  }

  function cancelActiveStream() {
    if (streaming()) {
      stop_ai_stream();
      const mid = streamMsgId();
      const cid = activeId();
      batch(() => {
        setStreaming(false);
        setPhase("idle");
        setStreamMsgId(-1);
        if (mid >= 0) {
          setConvs(list => finish_message(list, cid, mid, "Cancelled", suffix="\n\n_(Stopped)_"));
        }
        setFlash("Stopped in-flight stream");
      });
    }
  }

  function toggleWsRoom() {
    if (wsConnected() || wsStatus() == "Connecting") {
      disconnect_ws_room();
      batch(() => {
        setWsConnected(false);
        setWsStatus("Closed");
        setPhase("idle");
        setFlash("Disconnected from WebSocket room");
      });
      return;
    }
    const err = ws_endpoint_error(wsUrl());
    if (err != "") {
      setPhase("error");
      setFlash(err);
      return;
    }
    const target = ws_endpoint_resolved(wsUrl());
    const cid = activeId();
    batch(() => {
      setMode("ws");
      setWsStatus("Connecting");
      setPhase("connecting");
      setFlash(`Connecting WebSocket room ${target}...`);
    });
    connect_ws_room(target, apiToken(), (ev) => {
      const tag = ws_ev_kind(ev);
      if (tag == "connecting") {
        setWsStatus("Connecting");
        setFlash(`Dialing ${ws_ev_text(ev)}...`);
      } else if (tag == "connected") {
        const proto = ws_ev_text(ev);
        batch(() => {
          setWsConnected(true);
          setWsStatus("Open");
          setPhase("connected");
          setFlash(`Connected to WebSocket room${proto == "" ? "" : ` (${proto})`}`);
          recordMetric("WS", target, "101 OPEN", 18, 0, "WebSocket upgraded");
        });
      } else if (tag == "message") {
        const body = ws_ev_text(ev);
        const bytes = ws_ev_bytes(ev);
        const mid = next_message_id(convs());
        batch(() => {
          setWsBytes(b => b + bytes);
          setConvs(list => append_message(list, cid, ChatMessage::{
            id: mid,
            role: "peer",
            author: "Room Peer",
            content: body,
            meta: `WS • ${format_bytes(bytes)}`,
            streaming: false,
          }));
          recordMetric("WS", target, "RECV", 6, bytes, body);
        });
        scrollToEnd(id_chat_list);
      } else if (tag == "pong") {
        const bytes = ws_ev_bytes(ev);
        setWsBytes(b => b + bytes);
        recordMetric("WS", target, "PONG", 5, bytes, "Heartbeat pong");
      } else if (tag == "reconnecting") {
        const attempt = ws_ev_code(ev);
        const delayMs = ws_ev_bytes(ev);
        const reason = ws_ev_text(ev);
        batch(() => {
          setWsConnected(false);
          setWsStatus(`Retry #${attempt}`);
          setPhase("connecting");
          setFlash(`Reconnecting in ${delayMs}ms (${reason})`);
        });
      } else if (tag == "disconnected") {
        const code = ws_ev_code(ev);
        const reason = ws_ev_text(ev);
        batch(() => {
          setWsConnected(false);
          setWsStatus("Closed");
          setPhase("idle");
          setFlash(`WebSocket closed (${code}${reason == "" ? "" : `: ${reason}`})`);
          recordMetric("WS", target, `CLOSE ${code}`, 0, wsBytes(), reason);
        });
      } else {
        const msg = ws_ev_text(ev);
        batch(() => {
          setWsConnected(false);
          setWsStatus("Error");
          setPhase("error");
          setFlash(`WebSocket error: ${msg}`);
          recordMetric("WS", target, "WS ERR", 0, wsBytes(), msg);
        });
      }
    });
  }

  function sendPrompt() {
    const text = draft().trim(chars=" \t\r\n").to_owned();
    if (text == "") {
      return;
    }
    if (mode() == "ws") {
      if (!wsConnected()) {
        setFlash("Connect to the WebSocket room before sending.");
        return;
      }
      const err = send_ws_error(text);
      if (err != "") {
        setFlash(`WS send failed: ${err}`);
      } else {
        const cid = activeId();
        const mid = next_message_id(convs());
        const bytes = text.length();
        batch(() => {
          setDraft("");
          setWsBytes(b => b + bytes);
          setConvs(list => append_message(list, cid, ChatMessage::{
            id: mid,
            role: "user",
            author: "You (WS)",
            content: text,
            meta: `WS sent • ${format_bytes(bytes)}`,
            streaming: false,
          }));
          setFlash(`Sent ${format_bytes(bytes)} to live room`);
          recordMetric("WS", wsUrl(), "SENT", 2, bytes, text);
        });
        scrollToEnd(id_chat_list);
      }
    } else {
      launchAiStream(text, false);
    }
  }

  function loadBenchmark() {
    const cid = activeId();
    batch(() => {
      setFollow(true);
      setConvs(list => load_bench_into(list, cid, 2000));
      setFlash("Loaded 2,000 variable-height messages (bounded mounted nodes)");
      recordMetric("TOOL", "bench_2000", "200 OK", 9, 184000, "2,000 variable-height Markdown messages");
    });
    scrollToEnd(id_chat_list);
  }

  function handleDropFiles(paths: string[]) {
    setFlash(`Reading ${paths.length()} dropped file(s)...`);
    read_files_async(paths, (loaded) => {
      const res = convert_loaded_files(loaded);
      batch(() => {
        setAttachments(res.files);
        setFlash(res.note);
        recordMetric("TOOL", "file_drop", "ATTACH", 3, res.files.length(), res.note);
      });
    });
  }

  function handleLinkClick(url: string) {
    setLastLink(url);
    ignore(openExternal(url));
    setFlash(`Opened link: ${url}`);
  }

  function handleCopyCode(code: string) {
    setClipboard(code);
    setLastCopied(code);
    setFlash(`Copied ${code.length()} chars of code to clipboard`);
  }

  function handleEscape() {
    if (modalKind() != "") {
      setModalKind("");
      setFlash("Closed modal");
    } else if (showModePop()) {
      setShowModePop(false);
      setFlash("Closed mode popover");
    } else if (streaming()) {
      cancelActiveStream();
    }
  }

  function writeExportFile() {
    const cid = activeId();
    export_json_async(cid, exportPreview(), (res) => {
      setFlash(res.has_prefix("error:") ? res : `Exported JSON to ${res}`);
    });
  }

  // Keep system tray synced with user toggle and active streaming/WS state
  createEffect(() => {
    if (trayOn()) {
      ignore(setTray(tray_spec(streaming() || wsConnected(), mode())));
    } else {
      removeTray();
    }
  });

  // Load persisted workspace on startup
  on_ready(() => {
    load_store_async((res) => {
      batch(() => {
        setConvs(res.snapshot.conversations);
        setActiveId(res.snapshot.active_id);
        setSelectedTree(Some(res.snapshot.active_id));
        setMode(res.snapshot.settings.mode);
        setSseUrl(sse_url_or_default(res.snapshot.settings.sse_url));
        setModelName(res.snapshot.settings.model_name);
        setWsUrl(ws_url_or_default(res.snapshot.settings.ws_url));
        setThemeMode(res.snapshot.settings.theme_mode);
        setTrayOn(res.snapshot.settings.tray_enabled);
        setMainBounds(res.snapshot.settings.main_bounds);
        setSettingsBounds(res.snapshot.settings.settings_bounds);
        setFlash(res.message);
      });
    });
  });

  return (
    <>
      <Window
        id="main"
        title={windowTitle()}
        width={1180}
        height={760}
        minWidth={820}
        minHeight={540}
        bounds={initial_main_bounds()}
        onGeometry={(b) => setMainBounds(b.encode())}
        onFileDrop={(paths) => handleDropFiles(paths)}
        onTrayActivate={() => {
          setTrayClicks(c => c + 1);
          setFlash(`Tray icon activated (${trayClicks()})`);
        }}
      >
        <Menu title="Luna AI">
          <MenuItem id="menu_new_chat" onSelect={() => addConversation("ai")}>New AI Chat</MenuItem>
          <MenuItem id="menu_demo_stream" onSelect={() => launchAiStream("Demonstrate Luna Native v0.6.0 streaming Markdown", true)}>
            Run Demo Stream
          </MenuItem>
          <MenuItem id="menu_bench" onSelect={() => loadBenchmark()}>Load 2,000 Messages</MenuItem>
          <MenuSeparator />
          <MenuItem id="menu_palette" onSelect={() => setModalKind("palette")}>Command Palette</MenuItem>
          <MenuItem id="menu_settings" onSelect={() => focusWindow(win_settings)}>Focus Settings Window</MenuItem>
          <MenuItem id="menu_save" onSelect={() => saveWorkspace()}>Save Workspace</MenuItem>
          <MenuSeparator />
          <MenuItem id="menu_quit" onSelect={() => quit()}>Quit</MenuItem>
        </Menu>

        <Shortcut keys="Mod+K" onTrigger={() => setModalKind("palette")} />
        <Shortcut keys="Mod+S" onTrigger={() => saveWorkspace()} />
        <Shortcut keys="Mod+N" onTrigger={() => addConversation("ai")} />
        <Shortcut keys="Escape" onTrigger={() => handleEscape()} />

        <Column id="main_root" style={{ flexGrow: 1, minHeight: 0, backgroundColor: surface_bg(dark()) }}>
          <SplitPane id="outer_split" initialRatio={0.22} minFirst={200} minSecond={600} style={{ flexGrow: 1, minHeight: 0 }}>
            <WorkspaceSidebar
              nodes={treeNodes()}
              sessionCount={convs().length()}
              selectedNode={selectedTree()}
              selectedTitle={selectedTitle()}
              isFolder={selectedIsFolder()}
              isPinned={selectedPinned()}
              filterText={treeFilter()}
              toggleNote={treeNote()}
              dark={dark()}
              onFilter={(s) => setTreeFilter(s)}
              onSelectNode={(id) => selectTreeNode(id)}
              onToggleNode={(id, open) => setTreeNote(`Tree ${id} ${open ? "expanded" : "collapsed"}`)}
              onNewChat={() => addConversation("ai")}
              onNewRoom={() => addConversation("rooms")}
              onRenameSelected={() => renameSelected()}
              onTogglePin={() => togglePinSelected()}
              onExportSelected={() => setModalKind("export")}
              onDeleteSelected={() => deleteSelected()}
            />

            <SplitPane id="inner_split" initialRatio={0.68} minFirst={380} minSecond={240} style={{ flexGrow: 1, minHeight: 0 }}>
              <ChatPane
                title={currentTitle()}
                mode={mode()}
                modelName={modelName()}
                phase={phase()}
                streaming={streaming()}
                wsConnected={wsConnected()}
                follow={follow()}
                messages={messages()}
                attachments={attachments()}
                draft={draft()}
                dark={dark()}
                onToggleModePop={() => setShowModePop(v => !v)}
                onToggleWs={() => toggleWsRoom()}
                onBench={() => loadBenchmark()}
                onOpenPalette={() => setModalKind("palette")}
                onFocusSettings={() => focusWindow(win_settings)}
                onAskClear={() => setModalKind("confirm_clear")}
                onClearAttachments={() => setAttachments([])}
                onLinkClick={(u) => handleLinkClick(u)}
                onCopyCode={(c) => handleCopyCode(c)}
                onDraft={(t) => setDraft(t)}
                onSend={() => sendPrompt()}
                onStop={() => cancelActiveStream()}
                onDemoStream={() => launchAiStream("Demonstrate Luna Native v0.6.0 streaming Markdown", true)}
              />

              <InspectorPanel
                tab={tab()}
                mode={mode()}
                modelName={modelName()}
                phase={phase()}
                wsStatus={wsStatus()}
                wsBytes={wsBytes()}
                streamChunks={streamChunks()}
                streamBytes={streamBytes()}
                lastLink={lastLink()}
                lastCopied={lastCopied()}
                trayOn={trayOn()}
                trayClicks={trayClicks()}
                attachments={attachments()}
                metrics={metrics()}
                selectedMetric={selectedMetric()}
                sortBy={sortBy()}
                sortDir={sortDir()}
                resizeNote={resizeNote()}
                templates={prompt_templates()}
                focusedTemplate={focusedTemplate()}
                dark={dark()}
                onTabChange={(k) => setTab(k)}
                onToggleTray={(v) => setTrayOn(v)}
                onSendNotify={() => {
                  ignore(notify("Luna AI Chat", `Session "${currentTitle()}" (${messages().length()} messages)`));
                  setFlash("Sent desktop notification");
                }}
                onSaveWorkspace={() => saveWorkspace()}
                onOpenExport={() => setModalKind("export")}
                onSelectMetric={(k) => setSelectedMetric(Some(k))}
                onSortMetrics={(c, d) => { setSortBy(c); setSortDir(d); }}
                onResizeMetric={(c, w) => setResizeNote(`resized ${c}=${w}px`)}
                onUseTemplate={(p) => { setDraft(p); focus(id_prompt_input); setFlash("Template loaded into prompt"); }}
                onFocusTemplate={(id) => setFocusedTemplate(id)}
              />
            </SplitPane>
          </SplitPane>

          <Row id="status_bar" style={{
            paddingX: 10,
            paddingY: 5,
            gap: 10,
            alignItems: "center",
            borderTopWidth: 1,
            borderColor: border_col(dark()),
            backgroundColor: sidebar_bg(dark()),
          }}>
            <Text id="status_flash" style={{ fontSize: 11.0, color: text_fg(dark()), flexGrow: 1 }}>
              {flash()}
            </Text>
            <Text id="status_bounds" style={{ fontSize: 11.0, color: muted_fg(dark()) }}>
              {`bounds: ${mainBounds() == "" ? "default" : mainBounds()}`}
            </Text>
          </Row>
        </Column>

        <Modal open={modalKind() != ""} onClose={() => setModalKind("")} style={{ padding: 18, width: 460 }}>
          {modalKind() == "palette" ? (
            <CommandPaletteBody
              dark={dark()}
              onNewChat={() => addConversation("ai")}
              onDemoStream={() => launchAiStream("Demonstrate Luna Native v0.6.0 streaming Markdown", true)}
              onToggleWs={() => toggleWsRoom()}
              onLoadBench={() => loadBenchmark()}
              onOpenSettings={() => focusWindow(win_settings)}
              onOpenExport={() => setModalKind("export")}
              onAskClear={() => setModalKind("confirm_clear")}
              onClose={() => setModalKind("")}
            />
          ) : modalKind() == "confirm_clear" ? (
            <ConfirmClearBody
              sessionTitle={currentTitle()}
              dark={dark()}
              onConfirm={() => {
                setConvs(list => clear_conversation_messages(list, activeId()));
                setModalKind("");
                setFlash("Cleared current conversation");
              }}
              onCancel={() => setModalKind("")}
            />
          ) : (
            <ExportJsonBody
              sessionTitle={currentTitle()}
              jsonPreview={exportPreview()}
              dark={dark()}
              onCopyJson={() => {
                setClipboard(exportPreview());
                setFlash("Copied conversation JSON to clipboard");
              }}
              onWriteFile={() => writeExportFile()}
              onClose={() => setModalKind("")}
            />
          )}
        </Modal>

        <Popover open={showModePop()} anchor={id_mode_pop_btn} onClose={() => setShowModePop(false)} placement="bottom-start">
          <ModePopoverBody
            mode={mode()}
            modelName={modelName()}
            dark={dark()}
            onPickMode={(m) => { setMode(m); setFlash(`Switched to ${mode_label(m)}`); }}
            onPickModel={(m) => { setModelName(m); setFlash(`Selected model ${m}`); }}
            onClose={() => setShowModePop(false)}
          />
        </Popover>
      </Window>

      <Window
        id="settings"
        title="Settings — Luna AI Chat"
        width={460}
        height={540}
        minWidth={380}
        minHeight={420}
        x={80}
        y={80}
        bounds={initial_settings_bounds()}
        onGeometry={(b) => setSettingsBounds(b.encode())}
        onCloseRequest={() => allowSettingsClose()}
      >
        <SettingsWindowBody
          sseUrl={sseUrl()}
          apiToken={apiToken()}
          modelName={modelName()}
          wsUrl={wsUrl()}
          themeMode={themeMode()}
          mainBoundsText={mainBounds()}
          settingsBoundsText={settingsBounds()}
          saveStatus={settingsStatus()}
          dark={dark()}
          onSseUrl={(v) => setSseUrl(v)}
          onApiToken={(v) => setApiToken(v)}
          onModelName={(v) => setModelName(v)}
          onWsUrl={(v) => setWsUrl(v)}
          onThemeMode={(v) => setThemeMode(v)}
          onSave={() => saveWorkspace()}
          onClose={() => closeWindow(win_settings)}
        />
      </Window>
    </>
  );
}
