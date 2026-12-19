// Overlay bodies for <Modal> (Command Palette, Confirm Clear, Export JSON)
// and <Popover> (Mode & Model Switcher).
import { StatusBadge } from "./components.luna.tsx";

const SECTION_LABEL = "OVERLAY";

function formatTag(name: string): string {
  return `${SECTION_LABEL} • ${name}`;
}

export function CommandPaletteBody({
  dark,
  onNewChat,
  onDemoStream,
  onToggleWs,
  onLoadBench,
  onOpenSettings,
  onOpenExport,
  onAskClear,
  onClose,
}: {
  dark: boolean;
  onNewChat: () => void;
  onDemoStream: () => void;
  onToggleWs: () => void;
  onLoadBench: () => void;
  onOpenSettings: () => void;
  onOpenExport: () => void;
  onAskClear: () => void;
  onClose: () => void;
}) {
  return (
    <Column style={{ gap: 8 }}>
      <Row style={{ gap: 8, alignItems: "center" }}>
        <Text style={{ fontSize: 15.0, fontWeight: "bold", color: text_fg(dark), flexGrow: 1 }}>
          Command Palette
        </Text>
        <StatusBadge label={formatTag("Ctrl/Cmd+K")} tone="accent" dark={dark} />
      </Row>
      <Text style={{ fontSize: 12.0, color: muted_fg(dark) }}>
        Run an action or press Escape to dismiss. Tab stays trapped inside this dialog.
      </Text>
      <Column style={{ gap: 6 }}>
        <Button onClick={() => { onNewChat(); onClose(); }}>New AI Session</Button>
        <Button onClick={() => { onDemoStream(); onClose(); }}>Run Demo Markdown Stream</Button>
        <Button onClick={() => { onToggleWs(); onClose(); }}>Connect / Toggle WebSocket Room</Button>
        <Button onClick={() => { onLoadBench(); onClose(); }}>Load 2,000 Variable-Height Messages</Button>
        <Button onClick={() => { onOpenSettings(); onClose(); }}>Focus Settings Window</Button>
        <Button onClick={() => { onOpenExport(); }}>Export Active Session as JSON</Button>
        <Button onClick={() => { onAskClear(); }}>Clear Active Session...</Button>
      </Column>
      <Row style={{ gap: 8, justifyContent: "flex-end" }}>
        <Button onClick={() => onClose()}>Close</Button>
      </Row>
    </Column>
  );
}

export function ConfirmClearBody({
  sessionTitle,
  dark,
  onConfirm,
  onCancel,
}: {
  sessionTitle: string;
  dark: boolean;
  onConfirm: () => void;
  onCancel: () => void;
}) {
  return (
    <Column style={{ gap: 10 }}>
      <Text style={{ fontSize: 15.0, fontWeight: "bold", color: text_fg(dark) }}>
        {`Clear "${sessionTitle}"?`}
      </Text>
      <Text style={{ fontSize: 12.0, color: muted_fg(dark) }}>
        This removes all messages from the current conversation in memory.
      </Text>
      <Row style={{ gap: 8, justifyContent: "flex-end" }}>
        <Button onClick={() => onCancel()}>Cancel</Button>
        <Button onClick={() => onConfirm()}>Confirm Clear</Button>
      </Row>
    </Column>
  );
}

export function ExportJsonBody({
  sessionTitle,
  jsonPreview,
  dark,
  onCopyJson,
  onWriteFile,
  onClose,
}: {
  sessionTitle: string;
  jsonPreview: string;
  dark: boolean;
  onCopyJson: () => void;
  onWriteFile: () => void;
  onClose: () => void;
}) {
  return (
    <Column style={{ gap: 8 }}>
      <Text style={{ fontSize: 15.0, fontWeight: "bold", color: text_fg(dark) }}>
        {`Export JSON — ${sessionTitle}`}
      </Text>
      <Scroll style={{
        height: 180,
        padding: 8,
        borderWidth: 1,
        borderRadius: 6,
        borderColor: border_col(dark),
        backgroundColor: input_bg(dark),
      }}>
        <Text style={{ fontSize: 11.0, fontFamily: "monospace", color: text_fg(dark) }}>
          {jsonPreview}
        </Text>
      </Scroll>
      <Row style={{ gap: 8, justifyContent: "flex-end" }}>
        <Button onClick={() => onCopyJson()}>Copy JSON</Button>
        <Button onClick={() => onWriteFile()}>Write Export File</Button>
        <Button onClick={() => onClose()}>Close</Button>
      </Row>
    </Column>
  );
}

export function ModePopoverBody({
  mode,
  modelName,
  dark,
  onPickMode,
  onPickModel,
  onClose,
}: {
  mode: string;
  modelName: string;
  dark: boolean;
  onPickMode: (m: string) => void;
  onPickModel: (m: string) => void;
  onClose: () => void;
}) {
  return (
    <Column style={{ gap: 6, width: 250 }}>
      <Text style={{ fontSize: 12.0, fontWeight: "bold", color: text_fg(dark) }}>
        Transport Mode
      </Text>
      <Row style={{ gap: 4 }}>
        <Button onClick={() => { onPickMode("demo"); onClose(); }}>
          {mode == "demo" ? "• Demo" : "Demo"}
        </Button>
        <Button onClick={() => { onPickMode("sse"); onClose(); }}>
          {mode == "sse" ? "• SSE" : "SSE"}
        </Button>
        <Button onClick={() => { onPickMode("ws"); onClose(); }}>
          {mode == "ws" ? "• WS Room" : "WS Room"}
        </Button>
      </Row>
      <Text style={{ fontSize: 12.0, fontWeight: "bold", color: text_fg(dark) }}>
        Model Preset
      </Text>
      <Column style={{ gap: 4 }}>
        <Button onClick={() => { onPickModel("luna-demo-v1"); onClose(); }}>
          {modelName == "luna-demo-v1" ? "• luna-demo-v1" : "luna-demo-v1"}
        </Button>
        <Button onClick={() => { onPickModel("gpt-4o-mini"); onClose(); }}>
          {modelName == "gpt-4o-mini" ? "• gpt-4o-mini" : "gpt-4o-mini"}
        </Button>
        <Button onClick={() => { onPickModel("claude-3-7-sonnet"); onClose(); }}>
          {modelName == "claude-3-7-sonnet" ? "• claude-3-7-sonnet" : "claude-3-7-sonnet"}
        </Button>
        <Button onClick={() => { onPickModel("deepseek-chat"); onClose(); }}>
          {modelName == "deepseek-chat" ? "• deepseek-chat" : "deepseek-chat"}
        </Button>
      </Column>
    </Column>
  );
}
