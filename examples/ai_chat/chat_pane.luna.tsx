// Center conversation pane: toolbar, attachment bar, variable-height
// <VirtualList> of <Markdown> message cards, and prompt composer.
import { StatusBadge } from "./components.luna.tsx";

const SECTION_LABEL = "CONVERSATION";

function formatTag(n: number): string {
  return `${SECTION_LABEL} • ${n} msgs`;
}

export function ChatPane({
  title,
  mode,
  modelName,
  phase,
  streaming,
  wsConnected,
  follow,
  messages,
  attachments,
  draft,
  dark,
  onToggleModePop,
  onToggleWs,
  onBench,
  onOpenPalette,
  onFocusSettings,
  onAskClear,
  onClearAttachments,
  onLinkClick,
  onCopyCode,
  onDraft,
  onSend,
  onStop,
  onDemoStream,
}: {
  title: string;
  mode: string;
  modelName: string;
  phase: string;
  streaming: boolean;
  wsConnected: boolean;
  follow: boolean;
  messages: ChatMessage[];
  attachments: AttachedFile[];
  draft: string;
  dark: boolean;
  onToggleModePop: () => void;
  onToggleWs: () => void;
  onBench: () => void;
  onOpenPalette: () => void;
  onFocusSettings: () => void;
  onAskClear: () => void;
  onClearAttachments: () => void;
  onLinkClick: (url: string) => void;
  onCopyCode: (code: string) => void;
  onDraft: (text: string) => void;
  onSend: () => void;
  onStop: () => void;
  onDemoStream: () => void;
}) {
  return (
    <Column id="chat_pane" style={{
      gap: 6,
      padding: 8,
      flexGrow: 1,
      minWidth: 0,
      backgroundColor: surface_bg(dark),
    }}>
      <Row id="chat_header" style={{ gap: 8, alignItems: "center", flexShrink: 0 }}>
        <Column style={{ flexGrow: 1, minWidth: 0, gap: 1 }}>
          <Text id="chat_title" style={{ fontSize: 16.0, fontWeight: "bold", color: text_fg(dark) }}>
            {title}
          </Text>
          <Text id="chat_subtitle" style={{ fontSize: 11.0, color: muted_fg(dark) }}>
            {`${formatTag(messages.length())} • ${modelName}`}
          </Text>
        </Column>
        <StatusBadge label={phase_label(phase)} tone={phase_tone(phase)} dark={dark} />
      </Row>

      <Row id="chat_toolbar" style={{ gap: 6, alignItems: "center", flexShrink: 0 }}>
        <Button id="mode_pop_btn" onClick={() => onToggleModePop()} tooltip="Switch Demo / OpenAI SSE / Live Room WS">
          {mode_label(mode)}
        </Button>
        <Button id="ws_toggle_btn" onClick={() => onToggleWs()} tooltip="Connect or disconnect WebSocket live room">
          {wsConnected ? "Disconnect WS" : "Connect WS"}
        </Button>
        <Button id="bench_btn" onClick={() => onBench()} tooltip="Load 2,000 variable-height messages">
          2k Msgs
        </Button>
        <Button id="palette_btn" onClick={() => onOpenPalette()} tooltip="Open Command Palette (Ctrl/Cmd+K)">
          Cmd+K
        </Button>
        <Button id="settings_btn" onClick={() => onFocusSettings()} tooltip="Bring Settings window to front">
          Settings
        </Button>
        <Button id="clear_btn" onClick={() => onAskClear()} tooltip="Clear messages in this session">
          Clear
        </Button>
      </Row>

      {attachments.length() > 0 && (
        <Row style={{
          gap: 8,
          padding: 6,
          alignItems: "center",
          borderWidth: 1,
          borderRadius: 6,
          borderColor: accent_col(dark),
          backgroundColor: card_bg(dark),
        }}>
          <Text style={{ fontSize: 12.0, color: text_fg(dark), flexGrow: 1 }}>
            {attachments_summary(attachments)}
          </Text>
          <Button onClick={() => onClearAttachments()}>Remove</Button>
        </Row>
      )}

      <VirtualList
        id="chat_list"
        each={messages}
        key={(m) => m.id}
        measure
        estimateHeight={(i) => estimate_message_height(messages, i)}
        stickToBottom={follow}
        overscan={1}
        viewport={420}
        style={{
          flexGrow: 1,
          borderWidth: 1,
          borderRadius: 6,
          borderColor: border_col(dark),
          backgroundColor: surface_bg(dark),
        }}
      >
        {(m) => (
          <Column style={{
            padding: 8,
            gap: 4,
            borderBottomWidth: 1,
            borderColor: border_col(dark),
            backgroundColor: bubble_bg(m().role, dark),
          }}>
            <Text style={{
              fontSize: 11.0,
              fontWeight: "bold",
              color: badge_fg(role_tone(m().role), dark),
            }}>
              {`${m().author} · ${m().meta}`}
            </Text>
            <Markdown
              content={m().content}
              streaming={true}
              onLinkClick={(u) => onLinkClick(u)}
              onCopyCode={(c) => onCopyCode(c)}
            />
          </Column>
        )}
      </VirtualList>

      <Row id="composer_row" style={{ gap: 6, alignItems: "center" }}>
        <Input
          id="prompt_input"
          value={draft}
          placeholder={mode == "ws" ? "Type message for Live Room WebSocket (Enter)..." : "Ask Luna AI anything (Enter to send, Esc to cancel)..."}
          onInput={(t) => onDraft(t)}
          onSubmit={() => onSend()}
          style={{ flexGrow: 1, color: text_fg(dark), backgroundColor: input_bg(dark) }}
        />
        <Button id="send_btn" onClick={() => onSend()}>
          {mode == "ws" ? "Send WS" : "Send"}
        </Button>
        <Button id="stop_btn" enabled={streaming} onClick={() => onStop()} tooltip="Cancel in-flight stream (Esc)">
          Stop
        </Button>
        <Button id="demo_btn" enabled={!streaming} onClick={() => onDemoStream()} tooltip="Stream scripted Markdown demo">
          Demo
        </Button>
      </Row>
    </Column>
  );
}
