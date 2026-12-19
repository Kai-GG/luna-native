// Secondary Settings & Connections window body (Protocol v10 multi-window).
import { StatusBadge } from "./components.luna.tsx";

const SECTION_LABEL = "SETTINGS";

function formatTag(themeMode: string): string {
  return `${SECTION_LABEL} • ${themeMode}`;
}

export function SettingsWindowBody({
  sseUrl,
  apiToken,
  modelName,
  wsUrl,
  themeMode,
  mainBoundsText,
  settingsBoundsText,
  saveStatus,
  dark,
  onSseUrl,
  onApiToken,
  onModelName,
  onWsUrl,
  onThemeMode,
  onSave,
  onClose,
}: {
  sseUrl: string;
  apiToken: string;
  modelName: string;
  wsUrl: string;
  themeMode: string;
  mainBoundsText: string;
  settingsBoundsText: string;
  saveStatus: string;
  dark: boolean;
  onSseUrl: (v: string) => void;
  onApiToken: (v: string) => void;
  onModelName: (v: string) => void;
  onWsUrl: (v: string) => void;
  onThemeMode: (v: string) => void;
  onSave: () => void;
  onClose: () => void;
}) {
  return (
    <Column id="settings_root" style={{
      padding: 14,
      gap: 10,
      flexGrow: 1,
      backgroundColor: surface_bg(dark),
    }}>
      <Row style={{ gap: 8, alignItems: "center" }}>
        <Text style={{ fontSize: 16.0, fontWeight: "bold", color: text_fg(dark), flexGrow: 1 }}>
          Settings & Connections
        </Text>
        <StatusBadge label={formatTag(themeMode)} tone="accent" dark={dark} />
      </Row>

      <Column style={{ gap: 4 }}>
        <Text style={{ fontSize: 12.0, fontWeight: "bold", color: text_fg(dark) }}>
          OpenAI-Compatible SSE Endpoint
        </Text>
        <Input
          id="settings_sse_url"
          value={sseUrl}
          placeholder="https://api.openai.com/v1/chat/completions or fixture"
          onInput={(v) => onSseUrl(v)}
          style={{ color: text_fg(dark), backgroundColor: input_bg(dark) }}
        />
      </Column>

      <Column style={{ gap: 4 }}>
        <Text style={{ fontSize: 12.0, fontWeight: "bold", color: text_fg(dark) }}>
          Bearer API Token (password input, memory-only)
        </Text>
        <Input
          id="settings_api_token"
          value={apiToken}
          password={true}
          placeholder="sk-... (never saved to disk)"
          onInput={(v) => onApiToken(v)}
          style={{ color: text_fg(dark), backgroundColor: input_bg(dark) }}
        />
      </Column>

      <Column style={{ gap: 4 }}>
        <Text style={{ fontSize: 12.0, fontWeight: "bold", color: text_fg(dark) }}>
          Model Name
        </Text>
        <Input
          id="settings_model_name"
          value={modelName}
          placeholder="gpt-4o-mini / luna-demo-v1"
          onInput={(v) => onModelName(v)}
          style={{ color: text_fg(dark), backgroundColor: input_bg(dark) }}
        />
      </Column>

      <Column style={{ gap: 4 }}>
        <Text style={{ fontSize: 12.0, fontWeight: "bold", color: text_fg(dark) }}>
          WebSocket Collaboration Room URL
        </Text>
        <Input
          id="settings_ws_url"
          value={wsUrl}
          placeholder="wss://echo.websocket.events or fixture"
          onInput={(v) => onWsUrl(v)}
          style={{ color: text_fg(dark), backgroundColor: input_bg(dark) }}
        />
      </Column>

      <Column style={{ gap: 4 }}>
        <Text style={{ fontSize: 12.0, fontWeight: "bold", color: text_fg(dark) }}>
          Appearance Theme
        </Text>
        <Row style={{ gap: 6 }}>
          <Button id="theme_system_btn" onClick={() => onThemeMode("system")}>
            {themeMode == "system" ? "• System" : "System"}
          </Button>
          <Button id="theme_light_btn" onClick={() => onThemeMode("light")}>
            {themeMode == "light" ? "• Light" : "Light"}
          </Button>
          <Button id="theme_dark_btn" onClick={() => onThemeMode("dark")}>
            {themeMode == "dark" ? "• Dark" : "Dark"}
          </Button>
        </Row>
      </Column>

      <Column style={{
        padding: 8,
        gap: 3,
        borderWidth: 1,
        borderRadius: 6,
        borderColor: border_col(dark),
        backgroundColor: card_bg(dark),
      }}>
        <Text style={{ fontSize: 11.0, fontWeight: "bold", color: text_fg(dark) }}>
          Persisted WindowBounds (Protocol v10)
        </Text>
        <Text id="settings_bounds_info" style={{ fontSize: 11.0, fontFamily: "monospace", color: muted_fg(dark) }}>
          {`main=${mainBoundsText == "" ? "default" : mainBoundsText} · settings=${settingsBoundsText == "" ? "default" : settingsBoundsText}`}
        </Text>
      </Column>

      <Spacer />

      <Row style={{ gap: 8, alignItems: "center" }}>
        <Text id="settings_status" style={{ fontSize: 11.0, color: muted_fg(dark), flexGrow: 1 }}>
          {saveStatus}
        </Text>
        <Button id="settings_save_btn" onClick={() => onSave()}>Save & Persist</Button>
        <Button id="settings_close_btn" onClick={() => onClose()}>Close</Button>
      </Row>
    </Column>
  );
}
