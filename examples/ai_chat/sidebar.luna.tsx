// Left workspace sidebar: collapsible <Tree> of folders & channels plus a
// reactive <ContextMenu> (Rename, Pin/Unpin, Export JSON, Delete).
import { StatusBadge } from "./components.luna.tsx";

const SECTION_LABEL = "WORKSPACE";

function formatTag(count: number): string {
  return `${SECTION_LABEL} (${count})`;
}

export function WorkspaceSidebar({
  nodes,
  sessionCount,
  selectedNode,
  selectedTitle,
  isFolder,
  isPinned,
  filterText,
  toggleNote,
  dark,
  onFilter,
  onSelectNode,
  onToggleNode,
  onNewChat,
  onNewRoom,
  onRenameSelected,
  onTogglePin,
  onExportSelected,
  onDeleteSelected,
}: {
  nodes: @core.TreeNode[];
  sessionCount: number;
  selectedNode: string | null;
  selectedTitle: string;
  isFolder: boolean;
  isPinned: boolean;
  filterText: string;
  toggleNote: string;
  dark: boolean;
  onFilter: (s: string) => void;
  onSelectNode: (id: string) => void;
  onToggleNode: (id: string, open: boolean) => void;
  onNewChat: () => void;
  onNewRoom: () => void;
  onRenameSelected: () => void;
  onTogglePin: () => void;
  onExportSelected: () => void;
  onDeleteSelected: () => void;
}) {
  return (
    <Column id="sidebar_pane" style={{
      gap: 6,
      padding: 8,
      flexGrow: 1,
      minWidth: 0,
      backgroundColor: sidebar_bg(dark),
    }}>
      <Row style={{ gap: 6, alignItems: "center" }}>
        <Text style={{ fontSize: 12.0, fontWeight: "bold", color: muted_fg(dark), flexGrow: 1 }}>
          {formatTag(sessionCount)}
        </Text>
        <StatusBadge label="v0.6" tone="accent" dark={dark} />
      </Row>

      <Row style={{ gap: 4 }}>
        <Button id="new_chat_btn" onClick={() => onNewChat()} tooltip="Create a new AI session (Ctrl/Cmd+N)">+ Chat</Button>
        <Button id="new_room_btn" onClick={() => onNewRoom()} tooltip="Create a new WebSocket live room">+ Room</Button>
      </Row>

      <Input
        id="tree_filter_input"
        value={filterText}
        placeholder="Filter sessions..."
        onInput={(t) => onFilter(t)}
        style={{ color: text_fg(dark), backgroundColor: input_bg(dark) }}
      />

      <Column
        id="tree_context_host"
        style={{
          flexGrow: 1,
          minHeight: 160,
          borderWidth: 1,
          borderRadius: 6,
          borderColor: border_col(dark),
          backgroundColor: card_bg(dark),
        }}
      >
        <ContextMenu>
          <MenuItem id="ctx_rename" disabled={isFolder} onSelect={() => onRenameSelected()}>
            {`Rename "${selectedTitle}"`}
          </MenuItem>
          <MenuItem id="ctx_pin" disabled={isFolder} onSelect={() => onTogglePin()}>
            {isPinned ? `Unpin "${selectedTitle}"` : `Pin "${selectedTitle}"`}
          </MenuItem>
          <MenuItem id="ctx_export" disabled={isFolder} onSelect={() => onExportSelected()}>
            Export JSON
          </MenuItem>
          <MenuSeparator />
          <MenuItem id="ctx_delete" disabled={isFolder} onSelect={() => onDeleteSelected()}>
            Delete Session
          </MenuItem>
        </ContextMenu>
        <Tree
          id="workspace_tree"
          nodes={nodes}
          selected={selectedNode}
          onSelect={(id) => onSelectNode(id)}
          onToggle={(id, open) => onToggleNode(id, open)}
          rowHeight={26}
          indent={14}
          viewport={420}
          style={{ flexGrow: 1 }}
        />
      </Column>

      <Text id="tree_status" style={{ fontSize: 11.0, color: muted_fg(dark) }}>
        {toggleNote}
      </Text>
    </Column>
  );
}
