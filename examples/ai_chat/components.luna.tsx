// Shared UI primitives for Luna AI Chat.
// Demonstrates Wave 1C per-file symbol isolation (private SECTION_LABEL / formatTag
// coexist safely with identically named symbols in sibling TSX modules).

const SECTION_LABEL = "UI";

function formatTag(label: string): string {
  return label == "" ? SECTION_LABEL : label;
}

export function StatusBadge({ label, tone = "neutral", dark }: {
  label: string;
  tone?: string;
  dark: boolean;
}) {
  return (
    <Text style={{
      fontSize: 11.0,
      fontWeight: "semibold",
      paddingX: 8,
      paddingY: 3,
      borderRadius: 10,
      backgroundColor: badge_bg(tone, dark),
      color: badge_fg(tone, dark),
      flexShrink: 0,
    }}>{formatTag(label)}</Text>
  );
}

export function StatTile({ label, value, dark, active = false }: {
  label: string;
  value: string;
  dark: boolean;
  active?: boolean;
}) {
  return (
    <Column style={{
      padding: 8,
      gap: 2,
      borderWidth: 1,
      borderRadius: 6,
      borderColor: active ? accent_col(dark) : border_col(dark),
      backgroundColor: card_bg(dark),
      flexGrow: 1,
      minWidth: 0,
    }}>
      <Text style={{ fontSize: 15.0, fontWeight: "bold", color: text_fg(dark) }}>{value}</Text>
      <Text style={{ fontSize: 11.0, color: muted_fg(dark) }}>{label}</Text>
    </Column>
  );
}

export function ToolbarChip({ label, tip, dark, onPick }: {
  label: string;
  tip: string;
  dark: boolean;
  onPick: () => void;
}) {
  return (
    <Row
      focusable
      focusStyle={{ backgroundColor: focus_bg(dark) }}
      hoverStyle={{ backgroundColor: hover_bg(dark) }}
      pressedStyle={{ backgroundColor: press_bg(dark) }}
      tooltip={tip}
      onClick={() => onPick()}
      shortcuts={{ Enter: () => onPick() }}
      style={{
        paddingX: 8,
        paddingY: 4,
        borderWidth: 1,
        borderRadius: 6,
        borderColor: border_col(dark),
        backgroundColor: card_bg(dark),
        alignItems: "center",
        flexShrink: 0,
      }}
    >
      <Text style={{ fontSize: 12.0, fontWeight: "semibold", color: text_fg(dark) }}>{label}</Text>
    </Row>
  );
}
