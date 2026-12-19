// Helpers of an imported file: a function and a constant, plus a private
// helper of the same names the entry file also defines (they must not clash).
const PREFIX = "lib";
export const SAVE_KEY = "Mod+S";
function join(a: string, b: number): string {
  return `${PREFIX}:${a}:${b}`;
}
export function menuLabel(a: string, b: number): string {
  return join(a, b);
}
