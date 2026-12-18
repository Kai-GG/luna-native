// Middle module: imports a component from multi_icons.luna.tsx (a transitive
// dependency of the entry) and exports its own.
import { Dot } from "./multi_icons.luna.tsx";

export function badge_title(label: string): string {
  return `[${label}]`;
}

export function StatusBadge({ label, ok }: { label: string; ok: boolean }) {
  return (
    <Row style={{ gap: 4 }}>
      <Dot on={ok} />
      <Text>{badge_title(label)}</Text>
    </Row>
  );
}
