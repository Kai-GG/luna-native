// Component module with a default export, a named export and children. Its
// extension-less import of ./multi_badges resolves to multi_badges.luna.tsx.
import { StatusBadge } from "./multi_badges";

export default function Card({ title, children }: { title: string; children: any }) {
  return (
    <Column style={{ padding: 4, gap: 2 }}>
      <Text style={{ fontWeight: "bold" }}>{title}</Text>
      {children}
    </Column>
  );
}

export function StatCard({ label, value, ok }: { label: string; value: string; ok: boolean }) {
  return (
    <Row style={{ gap: 6 }}>
      <Text>{`${label}: ${value}`}</Text>
      <StatusBadge label={label} ok={ok} />
    </Row>
  );
}
