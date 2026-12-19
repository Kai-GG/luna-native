// Reactive <ContextMenu> entries (labels, enabled states, conditional items,
// nested conditionals), compiled by luna-tsx and driven through MemoryHost in
// ctxmenu_wbtest.mbt. Imports a helper and a constant of another file.
import { menuLabel, SAVE_KEY } from "./ctxmenu_lib.luna.tsx";

export default function CtxMenu() {
  const [count, setCount] = createSignal(0);
  const [locked, setLocked] = createSignal(false);
  const [mode, setMode] = createSignal(0);
  const [log, setLog] = createSignal("");
  const hasItems = createMemo(() => count() > 0);

  return (
    <Window title="ctx" width={320} height={240}>
      <Column>
        <Text id="cx_target" onClick={() => setCount(c => c + 1)}>
          {menuLabel("count", count())}
          <ContextMenu>
            <MenuItem id="cx_save" shortcut={SAVE_KEY} disabled={locked()} onSelect={() => setLog("save")}>
              {menuLabel("Save", count())}
            </MenuItem>
            <MenuItem id="cx_clear" onSelect={() => setCount(0)}>Clear {count()}</MenuItem>
            {hasItems() && (
              <>
                <MenuSeparator />
                <MenuItem id="cx_drop" onSelect={() => setLog("drop")}>Drop first</MenuItem>
              </>
            )}
            {(mode() == 0 ? (
              <MenuItem id="cx_m0" onSelect={() => setLog("m0")}>Mode zero</MenuItem>
            ) : mode() == 1 ? (
              <MenuItem id="cx_m1" onSelect={() => setLog("m1")}>Mode one</MenuItem>
            ) : null)}
          </ContextMenu>
        </Text>
        <Text id="cx_fixed">
          fixed
          <ContextMenu>
            <MenuItem id="cx_static_a" onSelect={() => setLog("a")}>Static</MenuItem>
          </ContextMenu>
        </Text>
        <Text id="cx_status">{log()}</Text>
        <Button id="cx_lock" onClick={() => setLocked(l => !l)}>Lock</Button>
        <Button id="cx_next" onClick={() => setMode(m => m + 1)}>Next</Button>
      </Column>
    </Window>
  );
}
