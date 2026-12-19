// Reusable components of the Luna Stream & Log Workbench. This file is a
// component library: it renders no <Window>, so `luna-tsx` only checks it and
// `app.luna.tsx` imports the components, which are inlined at compile time
// (props are plain values; handlers are arrow-function props).
//
// The conditional JSX below (`cond ? <A /> : <B />` and `cond && <A />`) lowers
// to `<Show>` blocks, so only the branch that is on screen has any widgets.

// A coloured chip: the status of the connection, the kind of a row.
export function StatusPill({ label, tone = "neutral" }: { label: string; tone?: string }) {
  return (
    <Text style={{
      fontSize: 12.0,
      fontWeight: "semibold",
      padding: 4,
      borderRadius: 10,
      backgroundColor: tone_bg(tone, isDark()),
      color: tone_fg(tone, isDark()),
      flexShrink: 0,
    }}>{label}</Text>
  );
}

// A number with a caption, outlined in the accent colour while it is "live".
export function MetricCard({ label, value, live = false }: { label: string; value: string; live?: boolean }) {
  return (
    <Column style={{
      padding: 8,
      gap: 2,
      borderWidth: 1,
      borderRadius: 8,
      borderColor: live ? palette().accent : palette().border,
      backgroundColor: palette().card,
      flexGrow: 1,
    }}>
      <Text style={{ fontSize: 18.0, fontWeight: "bold", color: palette().text }}>{value}</Text>
      <Text style={{ fontSize: 11.0, color: palette().muted }}>{label}</Text>
    </Column>
  );
}

// One line of the list. `selected` tints it, hover and press switch the
// background with an incremental visual patch (no relayout), a click calls
// `onPick`. The height is fixed: a <VirtualList> row must be.
export function StreamRow({ id, kind, text, tone, selected, onPick }: {
  id: number;
  kind: string;
  text: string;
  tone: string;
  selected: boolean;
  onPick: () => void;
}) {
  return (
    <Row
      onClick={() => onPick()}
      hoverStyle={{ backgroundColor: hover_bg(isDark()) }}
      pressedStyle={{ backgroundColor: press_bg(isDark()) }}
      style={{
        height: 28,
        gap: 8,
        paddingX: 6,
        alignItems: "center",
        overflow: "hidden",
        backgroundColor: selected ? select_bg(isDark()) : palette().card,
        borderBottomWidth: 1,
        borderColor: palette().border,
      }}
    >
      <Text style={{ fontSize: 11.0, color: palette().muted, width: 52, flexShrink: 0 }}>{`#${id}`}</Text>
      <StatusPill label={kind} tone={tone} />
      <Text style={{ fontSize: 13.0, color: palette().text, flexGrow: 1, minWidth: 0 }}>{text}</Text>
    </Row>
  );
}

// What the list shows when there is nothing to list: a spinner-less hint while
// a stream is open, an explanation (and an optional second line) otherwise.
export function EmptyState({ title, hint = "", busy = false }: { title: string; hint?: string; busy?: boolean }) {
  return (
    <Column style={{ padding: 16, gap: 6, alignItems: "center" }}>
      {busy ? (
        <Text style={{ fontSize: 14.0, color: palette().accent }}>Waiting for the first event...</Text>
      ) : (
        <Text style={{ fontSize: 14.0, fontWeight: "semibold", color: palette().text }}>{title}</Text>
      )}
      {hint != "" && <Text style={{ fontSize: 12.0, color: palette().muted }}>{hint}</Text>}
    </Column>
  );
}
