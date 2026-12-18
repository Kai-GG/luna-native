// Leaf component module of the multi-file fixture (multi.luna.tsx): a pure
// library, it has no <Window> and no generated file of its own.
mbt`
pub fn dot_glyph(on : Bool) -> String {
  if on { "on" } else { "off" }
}
`;

export function Dot({ on }: { on: boolean }) {
  return <Text style={{ fontWeight: "bold" }}>{dot_glyph(on)}</Text>;
}
