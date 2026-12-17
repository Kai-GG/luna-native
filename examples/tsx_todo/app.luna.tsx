// A todo list written in Luna TSX. `luna-tsx` compiles this file to
// `app.gen.mbt` (checked in; CI runs `luna-tsx --check`). Run
// `moon run cmd/luna-tsx -- examples/tsx_todo/app.luna.tsx` after editing it.
import { createSignal, createMemo, createEffect, onCleanup, batch, Show, For } from "luna";

// The model is plain MoonBit; an mbt`...` block is copied through verbatim.
mbt`
#derive(Eq)
pub struct Todo {
  id : Int
  title : String
  done : Bool
}

///|
/// A ten-cell text progress bar.
pub fn progress_bar(done : Int, total : Int) -> String {
  let cells = if total == 0 { 0 } else { done * 10 / total }
  let sb = StringBuilder()
  sb.write_string("[")
  for i in 0..<10 {
    sb.write_string(if i < cells { "#" } else { "-" })
  }
  sb.write_string("]")
  sb.to_string()
}
`;

// An ordinary helper: TypeScript-style annotations map to MoonBit types.
export function clean(text: string): string {
  return text.trim(chars=" ").to_owned()
}

// Visual styles: colours, font, border and radius sit next to layout in
// `style`. `palette()` reads the semantic tokens of the current system theme
// (surface, card, text, muted, border, accent, danger, ...): a style that uses
// it is a binding, so a light/dark switch restyles the nodes in place
// (`bind_visual_style`) without evaluating the view again.

// A small component: props are typed, `props.x` is substituted where used.
function StatCard(props: { label: string; value: string }) {
  return (
    <Column
      style={{
        alignItems: "center",
        gap: 2,
        padding: "8px 4px",
        borderWidth: 1,
        borderRadius: 8,
        backgroundColor: palette().card,
        borderColor: palette().border,
      }}
    >
      <Text style={{ fontSize: 20, fontWeight: "bold", color: palette().text }}>{props.value}</Text>
      <Text style={{ fontSize: 12, color: palette().muted }}>{props.label}</Text>
    </Column>
  );
}

// `active` disables the button of the filter that is already selected.
function FilterButton(props: { label: string; active: boolean; onPick: () => void }) {
  return (
    <Button
      style={{
        flexGrow: 1,
        borderWidth: 1,
        borderRadius: 6,
        backgroundColor: props.active ? palette().accent : palette().card,
        color: props.active ? palette().on_accent : palette().text,
        borderColor: props.active ? palette().accent : palette().border,
      }}
      disabled={props.active}
      onClick={props.onPick}
    >
      {props.active ? "* " + props.label : props.label}
    </Button>
  );
}

// One list row. It is rendered by <For>, so everything in it - its elements,
// bindings, handlers and onCleanup - belongs to that row's reactive scope.
function TodoRow(props: {
  todo: Todo;
  onToggle: (done: boolean) => void;
  onDelete: () => void;
  onGone: () => void;
}) {
  onCleanup(props.onGone);
  return (
    <Row
      style={{
        alignItems: "center",
        gap: 8,
        paddingLeft: props.todo.done ? 24 : 8,
        paddingY: 4,
        paddingRight: 6,
        borderRadius: 6,
        backgroundColor: palette().card,
      }}
    >
      <Checkbox
        style={{ flexGrow: 1, color: props.todo.done ? palette().muted : palette().text }}
        checked={props.todo.done}
        onToggle={props.onToggle}
      >
        {props.todo.title}
      </Checkbox>
      <Button
        style={{ borderRadius: 6, backgroundColor: palette().danger, color: palette().on_danger }}
        onClick={props.onDelete}
      >
        Delete
      </Button>
    </Row>
  );
}

export default function TodoApp() {
  const [todos, setTodos] = createSignal<Array<Todo>>([
    { id: 1, title: "Write the TSX compiler", done: true },
    { id: 2, title: "Compile it to MoonBit", done: false },
    { id: 3, title: "Ship fine-grained bindings", done: false },
  ]);
  const [nextId, setNextId] = createSignal(4);
  const [draft, setDraft] = createSignal("");
  // 0 = all, 1 = open, 2 = done
  const [filter, setFilter] = createSignal(0);
  const [gone, setGone] = createSignal(0);

  const total = createMemo(() => todos().length());
  const doneCount = createMemo(() => todos().filter(t => t.done).length());
  const openCount = createMemo(() => total() - doneCount());
  const visible = createMemo(() =>
    todos().filter(t => filter() == 0 || (filter() == 1 && !t.done) || (filter() == 2 && t.done))
  );

  // Effects re-run when what they read changes; this one is a trace line.
  createEffect(() => {
    println(`todos: total=${total()} open=${openCount()} done=${doneCount()}`);
  });

  function addTodo() {
    const title = clean(draft());
    if (title != "") {
      batch(() => {
        setTodos(list => [...list, { id: nextId(), title, done: false }]);
        setNextId(n => n + 1);
        setDraft("");
      });
    }
  }

  function toggle(id: number, done: boolean) {
    setTodos(list => list.map(t => (t.id == id ? { ...t, done } : t)));
  }

  function remove(id: number) {
    setTodos(list => list.filter(t => t.id != id));
  }

  function clearDone() {
    setTodos(list => list.filter(t => !t.done));
  }

  return (
    <Window title="Luna TSX Todos" width={460} height={560} onKeyDown={(key, _mods) => {
      if (key == "Escape") {
        setDraft("");
      }
    }}>
      <Menu title="Tasks">
        <MenuItem id="menu_clear" shortcut="d" onSelect={clearDone}>Clear completed</MenuItem>
        <MenuSeparator />
        <MenuItem id="menu_quit" shortcut="q" onSelect={() => rt.quit()}>Quit</MenuItem>
      </Menu>
      <Column id="root" style={{ padding: 12, gap: 10, backgroundColor: palette().surface }}>
        <Text id="title" style={{ fontSize: 24, fontWeight: "bold", color: palette().text }}>Todos</Text>

        <Grid id="stats" style={{ gridTemplateColumns: "1fr 1fr 1fr", gap: 8 }}>
          <StatCard label="Total" value={`${total()}`} />
          <StatCard label="Open" value={`${openCount()}`} />
          <StatCard label="Done" value={`${doneCount()}`} />
        </Grid>
        <Text id="progress" style={{ fontFamily: "monospace", color: palette().muted }}>
          {progress_bar(doneCount(), total())}
        </Text>

        <Row style={{ gap: 8, alignItems: "center" }}>
          <Input
            id="draft"
            style={{
              flexGrow: 1,
              borderWidth: 1,
              borderRadius: 6,
              backgroundColor: palette().input,
              color: palette().text,
              borderColor: palette().border,
            }}
            value={draft()}
            onInput={text => setDraft(text)}
          />
          <Button
            id="add"
            style={{ borderRadius: 6, backgroundColor: palette().accent, color: palette().on_accent }}
            disabled={clean(draft()) == ""}
            onClick={addTodo}
          >
            Add
          </Button>
        </Row>

        <Row id="filters" style={{ gap: 6 }}>
          <FilterButton label="All" active={filter() == 0} onPick={() => setFilter(0)} />
          <FilterButton label="Open" active={filter() == 1} onPick={() => setFilter(1)} />
          <FilterButton label="Done" active={filter() == 2} onPick={() => setFilter(2)} />
        </Row>

        <Show when={total() == 0}>
          <Text style={{ color: palette().muted }}>Nothing to do yet. Add your first task above.</Text>
        </Show>

        <Scroll id="list" style={{ flexGrow: 1, minHeight: 120, gap: 2 }}>
          <For id="rows" each={visible()} key={t => t.id}>
            {item => (
              <TodoRow
                todo={item()}
                onToggle={done => toggle(item().id, done)}
                onDelete={() => remove(item().id)}
                onGone={() => setGone(n => n + 1)}
              />
            )}
          </For>
        </Scroll>

        <Row style={{ gap: 8, alignItems: "center" }}>
          <Text id="removed" style={{ flexGrow: 1, fontSize: 12, color: palette().muted }}>{`Rows disposed: ${gone()}`}</Text>
          <Show
            id="clear_slot"
            when={doneCount() > 0}
            fallback={<Text style={{ fontSize: 12, color: palette().muted }}>Tick a task to complete it.</Text>}
          >
            <Button
              style={{ borderWidth: 1, borderRadius: 6, backgroundColor: palette().card, color: palette().text, borderColor: palette().border }}
              onClick={clearDone}
            >
              {`Clear ${doneCount()} done`}
            </Button>
          </Show>
        </Row>
      </Column>
    </Window>
  );
}
