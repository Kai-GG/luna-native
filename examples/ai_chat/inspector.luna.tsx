// Right inspector panel: <Tabs> for Session Info, sortable/resizable <Table>
// of transport/tool metrics, and focusable Prompt Templates with shortcuts.
import { StatusBadge, StatTile } from "./components.luna.tsx";

const SECTION_LABEL = "INSPECTOR";

function formatTag(tab: string): string {
  return `${SECTION_LABEL} • ${tab}`;
}

export function InspectorPanel({
  tab,
  mode,
  modelName,
  phase,
  wsStatus,
  wsBytes,
  streamChunks,
  streamBytes,
  lastLink,
  lastCopied,
  trayOn,
  trayClicks,
  attachments,
  metrics,
  selectedMetric,
  sortBy,
  sortDir,
  resizeNote,
  templates,
  focusedTemplate,
  dark,
  onTabChange,
  onToggleTray,
  onSendNotify,
  onSaveWorkspace,
  onOpenExport,
  onSelectMetric,
  onSortMetrics,
  onResizeMetric,
  onUseTemplate,
  onFocusTemplate,
}: {
  tab: string;
  mode: string;
  modelName: string;
  phase: string;
  wsStatus: string;
  wsBytes: number;
  streamChunks: number;
  streamBytes: number;
  lastLink: string;
  lastCopied: string;
  trayOn: boolean;
  trayClicks: number;
  attachments: AttachedFile[];
  metrics: MetricEntry[];
  selectedMetric: number | null;
  sortBy: string;
  sortDir: string;
  resizeNote: string;
  templates: PromptTemplate[];
  focusedTemplate: string;
  dark: boolean;
  onTabChange: (k: string) => void;
  onToggleTray: (v: boolean) => void;
  onSendNotify: () => void;
  onSaveWorkspace: () => void;
  onOpenExport: () => void;
  onSelectMetric: (k: number) => void;
  onSortMetrics: (col: string, dir: string) => void;
  onResizeMetric: (col: string, w: number) => void;
  onUseTemplate: (prompt: string) => void;
  onFocusTemplate: (id: string) => void;
}) {
  return (
    <Column id="inspector_pane" style={{
      gap: 6,
      padding: 8,
      flexGrow: 1,
      minWidth: 0,
      backgroundColor: sidebar_bg(dark),
    }}>
      <Row style={{ gap: 6, alignItems: "center" }}>
        <Text style={{ fontSize: 12.0, fontWeight: "bold", color: muted_fg(dark), flexGrow: 1 }}>
          {formatTag(tab)}
        </Text>
        <StatusBadge label={mode_label(mode)} tone="accent" dark={dark} />
      </Row>

      <Tabs id="inspector_tabs" active={tab} onChange={(k) => onTabChange(k)} style={{ flexGrow: 1 }}>
        <Tab id="session" label="Session Info">
          <Scroll style={{ flexGrow: 1 }}>
            <Column style={{ gap: 8, padding: 6 }}>
              <Row style={{ gap: 6 }}>
                <StatTile label="Chunks" value={`${streamChunks}`} dark={dark} active={phase == "streaming"} />
                <StatTile label="Streamed" value={format_bytes(streamBytes)} dark={dark} active={phase == "streaming"} />
              </Row>
              <Row style={{ gap: 6 }}>
                <StatTile label="WS Room" value={wsStatus} dark={dark} active={wsStatus == "Open"} />
                <StatTile label="WS Traffic" value={format_bytes(wsBytes)} dark={dark} active={wsStatus == "Open"} />
              </Row>

              <Column style={{
                padding: 8,
                gap: 4,
                borderWidth: 1,
                borderRadius: 6,
                borderColor: border_col(dark),
                backgroundColor: card_bg(dark),
              }}>
                <Text style={{ fontSize: 12.0, fontWeight: "bold", color: text_fg(dark) }}>Active Transport</Text>
                <Text style={{ fontSize: 11.0, color: muted_fg(dark) }}>
                  {`Mode: ${mode_label(mode)} · Model: ${modelName}`}
                </Text>
                <Text style={{ fontSize: 11.0, color: muted_fg(dark) }}>
                  {lastCopied == "" ? "Code Copy: none yet" : `Copied: ${lastCopied}`}
                </Text>
                <Text style={{ fontSize: 11.0, color: muted_fg(dark) }}>
                  {lastLink == "" ? "Last link: none" : `Opened: ${lastLink}`}
                </Text>
              </Column>

              <Column style={{
                padding: 8,
                gap: 6,
                borderWidth: 1,
                borderRadius: 6,
                borderColor: border_col(dark),
                backgroundColor: card_bg(dark),
              }}>
                <Text style={{ fontSize: 12.0, fontWeight: "bold", color: text_fg(dark) }}>Desktop & Persistence</Text>
                <Checkbox checked={trayOn} onChange={(v) => onToggleTray(v)}>
                  {`System tray icon (clicks: ${trayClicks})`}
                </Checkbox>
                <Row style={{ gap: 6 }}>
                  <Button onClick={() => onSaveWorkspace()}>Save</Button>
                  <Button onClick={() => onOpenExport()}>Export JSON</Button>
                  <Button onClick={() => onSendNotify()}>Notify</Button>
                </Row>
                <Text style={{ fontSize: 11.0, color: muted_fg(dark) }}>
                  {attachments_summary(attachments)}
                </Text>
              </Column>
            </Column>
          </Scroll>
        </Tab>

        <Tab id="metrics" label="Metrics Table">
          <Column style={{ gap: 6, padding: 6, flexGrow: 1 }}>
            <Text style={{ fontSize: 11.0, color: muted_fg(dark) }}>
              {`Sort: ${sortBy == "" ? "default" : `${sortBy}:${sortDir}`} · ${resizeNote}`}
            </Text>
            <Table
              rows={metrics}
              rowKey={(r) => r.id}
              selected={selectedMetric}
              onSelect={(k) => onSelectMetric(k)}
              sortBy={sortBy}
              sortDir={sortDir}
              onSort={(c, d) => onSortMetrics(c, d)}
              onResize={(c, w) => onResizeMetric(c, w)}
              compare={compare_metrics}
              rowHeight={24}
              viewport={260}
              style={{
                flexGrow: 1,
                borderWidth: 1,
                borderRadius: 6,
                borderColor: border_col(dark),
                backgroundColor: card_bg(dark),
              }}
            >
              <TableColumn id="id" title="#" width={36} sortable align="right" value={(r) => `${r.id}`} />
              <TableColumn id="kind" title="Type" width={54} sortable value={(r) => r.kind} />
              <TableColumn id="status" title="Status" width={78} sortable value={(r) => r.status} />
              <TableColumn id="latency" title="ms" width={48} sortable align="right" value={(r) => `${r.latency_ms}`} />
              <TableColumn id="bytes" title="Size" width={68} sortable align="right" value={(r) => format_bytes(r.bytes)} />
            </Table>
            <Text style={{ fontSize: 11.0, color: text_fg(dark) }}>
              {find_metric_detail(metrics, selectedMetric)}
            </Text>
          </Column>
        </Tab>

        <Tab id="prompts" label="Templates">
          <Scroll style={{ flexGrow: 1 }}>
            <Column style={{ gap: 6, padding: 6 }}>
              <Text style={{ fontSize: 11.0, color: muted_fg(dark) }}>
                {focusedTemplate == "" ? "Click or Tab to focus a template (Enter applies)" : `Focused: ${focusedTemplate}`}
              </Text>
              <For each={templates} key={(t) => t.id}>
                {(t) => (
                  <Column
                    focusable
                    focusStyle={{ backgroundColor: focus_bg(dark) }}
                    hoverStyle={{ backgroundColor: hover_bg(dark) }}
                    pressedStyle={{ backgroundColor: press_bg(dark) }}
                    onFocus={() => onFocusTemplate(t().id)}
                    onBlur={() => onFocusTemplate("")}
                    onClick={() => onUseTemplate(t().prompt)}
                    shortcuts={{ Enter: () => onUseTemplate(t().prompt) }}
                    style={{
                      padding: 8,
                      gap: 2,
                      borderWidth: 1,
                      borderRadius: 6,
                      borderColor: border_col(dark),
                      backgroundColor: card_bg(dark),
                    }}
                  >
                    <Text style={{ fontSize: 12.0, fontWeight: "bold", color: text_fg(dark) }}>{t().title}</Text>
                    <Text style={{ fontSize: 11.0, color: muted_fg(dark) }}>{t().description}</Text>
                  </Column>
                )}
              </For>
            </Column>
          </Scroll>
        </Tab>
      </Tabs>
    </Column>
  );
}
