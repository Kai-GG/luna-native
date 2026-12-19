///|
/// Pure MoonBit domain state, tree/table models, variable-height estimator,
/// benchmark message generator, and semantic theme helpers for Luna AI Chat.
/// Portable across `--target native` and `--target js`.

///|
#derive(Eq)
pub(all) struct ChatMessage {
  id : Int
  role : String
  author : String
  content : String
  meta : String
  streaming : Bool
}

///|
#derive(Eq)
pub(all) struct Conversation {
  id : String
  folder : String
  title : String
  mode : String
  model : String
  pinned : Bool
  messages : Array[ChatMessage]
}

///|
#derive(Eq)
pub(all) struct MetricEntry {
  id : Int
  kind : String
  target : String
  status : String
  latency_ms : Int
  bytes : Int
  detail : String
}

///|
#derive(Eq)
pub(all) struct PromptTemplate {
  id : String
  title : String
  description : String
  prompt : String
}

///|
#derive(Eq)
pub(all) struct AttachedFile {
  path : String
  name : String
  content : String
  bytes : Int
}

///|
#derive(Eq)
pub(all) struct AppSettings {
  mode : String
  sse_url : String
  model_name : String
  ws_url : String
  theme_mode : String
  tray_enabled : Bool
  main_bounds : String
  settings_bounds : String
}

///|
pub fn default_settings() -> AppSettings {
  {
    mode: "demo",
    sse_url: "https://api.openai.com/v1/chat/completions",
    model_name: "luna-demo-v1",
    ws_url: "wss://echo.websocket.events",
    theme_mode: "system",
    tray_enabled: false,
    main_bounds: "",
    settings_bounds: "",
  }
}

///|
pub let welcome_markdown : String = "# Welcome to Luna AI Chat\n\nThis desktop client runs on **Luna Native v0.6.0** (host protocol v10) with multi-file TSX, native **SSE** & **WebSocket** transport, and pure MoonBit widgets.\n\n- Switch modes with the **Mode** popover (`Demo`, `OpenAI SSE`, or `Live Room WS`)\n- Press `Ctrl/Cmd+K` for the **Command Palette** modal\n- Drop `.md`, `.txt`, or `.mbt` files onto the window to attach prompt context\n- Visit [Luna Native on GitHub](https://github.com/Kai-GG/luna-native) for docs\n\n```moonbit\nfn greet(name : String) -> String {\n  \"Hello from Luna Native, \\{name}!\"\n}\n```"

///|
pub fn default_conversations() -> Array[Conversation] {
  [
    {
      id: "conv-welcome",
      folder: "ai",
      title: "Architecture Q&A",
      mode: "demo",
      model: "luna-demo-v1",
      pinned: true,
      messages: [
        {
          id: 1,
          role: "assistant",
          author: "Luna AI",
          content: welcome_markdown,
          meta: "Demo • ready",
          streaming: false,
        },
      ],
    },
    {
      id: "conv-sse",
      folder: "ai",
      title: "OpenAI SSE Lab",
      mode: "sse",
      model: "gpt-4o-mini",
      pinned: false,
      messages: [
        {
          id: 10,
          role: "system",
          author: "System",
          content: "Configure your OpenAI-compatible `/v1/chat/completions` URL and Bearer token in **Settings**, or switch to **Demo** mode to stream offline.",
          meta: "SSE",
          streaming: false,
        },
      ],
    },
    {
      id: "conv-room",
      folder: "rooms",
      title: "#luna-collab",
      mode: "ws",
      model: "ws-relay",
      pinned: false,
      messages: [
        {
          id: 20,
          role: "system",
          author: "Room",
          content: "Connect to any `ws://` or `wss://` relay/echo server to collaborate in real time. Messages sent here travel over **native WebSocket** (`net/`).",
          meta: "WebSocket",
          streaming: false,
        },
      ],
    },
  ]
}

///|
pub fn default_metrics() -> Array[MetricEntry] {
  [
    {
      id: 1,
      kind: "SYS",
      target: "boot",
      status: "200 OK",
      latency_ms: 4,
      bytes: 512,
      detail: "Mounted main + settings windows on protocol v10",
    },
    {
      id: 2,
      kind: "DEMO",
      target: "luna-demo-v1",
      status: "READY",
      latency_ms: 12,
      bytes: 640,
      detail: "Offline scripted Markdown streamer ready",
    },
    {
      id: 3,
      kind: "WS",
      target: "#luna-collab",
      status: "IDLE",
      latency_ms: 0,
      bytes: 0,
      detail: "Native RFC 6455 WebSocket room standby",
    },
  ]
}

///|
pub fn prompt_templates() -> Array[PromptTemplate] {
  [
    {
      id: "tpl-markdown",
      title: "Rich Markdown Showcase",
      description: "Stream headings, code blocks, links, blockquote & table",
      prompt: "Show a full Markdown summary of Luna Native v0.6.0 with code and a table.",
    },
    {
      id: "tpl-review",
      title: "Code Review Checklist",
      description: "Generate a structured native UI review checklist",
      prompt: "Give me a concise code review checklist for a cross-platform MoonBit desktop app.",
    },
    {
      id: "tpl-ws",
      title: "WebSocket Ping Test",
      description: "Send a live collaboration message to the active room",
      prompt: "Hello from Luna AI Chat live room!",
    },
    {
      id: "tpl-arch",
      title: "Fine-Grained Architecture",
      description: "Explain Signal/Memo bindings and VirtualList performance",
      prompt: "Explain how Luna Native keeps mounted widgets bounded at 2,000+ messages.",
    },
  ]
}

///|
pub fn model_presets() -> Array[String] {
  ["luna-demo-v1", "gpt-4o-mini", "claude-3-7-sonnet", "deepseek-chat"]
}

///|
pub fn find_conversation(
  convs : Array[Conversation],
  id : String,
) -> Conversation? {
  for c in convs {
    if c.id == id {
      return Some(c)
    }
  }
  None
}

///|
pub fn active_conversation_or_first(
  convs : Array[Conversation],
  id : String,
) -> Conversation {
  match find_conversation(convs, id) {
    Some(c) => c
    None =>
      if convs.length() > 0 {
        convs[0]
      } else {
        default_conversations()[0]
      }
  }
}

///|
pub fn active_messages(
  convs : Array[Conversation],
  active_id : String,
) -> Array[ChatMessage] {
  active_conversation_or_first(convs, active_id).messages
}

///|
pub fn active_title(convs : Array[Conversation], active_id : String) -> String {
  active_conversation_or_first(convs, active_id).title
}

///|
pub fn is_folder_id(node_id : String) -> Bool {
  node_id.has_prefix("folder:")
}

///|
pub fn selected_conv_pinned(
  convs : Array[Conversation],
  node_id : String,
) -> Bool {
  match find_conversation(convs, node_id) {
    Some(c) => c.pinned
    None => false
  }
}

///|
pub fn selected_conv_title(
  convs : Array[Conversation],
  node_id : String,
) -> String {
  match find_conversation(convs, node_id) {
    Some(c) => c.title
    None => "Workspace"
  }
}

///|
/// Build `<Tree>` nodes grouped into collapsible Pinned / AI Sessions / Live Rooms folders.
pub fn workspace_tree_nodes(
  convs : Array[Conversation],
  query : String,
) -> Array[@core.TreeNode] {
  let q = query.trim(chars=" \t\r\n").to_lower()
  let pinned_kids : Array[@core.TreeNode] = []
  let ai_kids : Array[@core.TreeNode] = []
  let room_kids : Array[@core.TreeNode] = []
  for c in convs {
    if q != "" && !c.title.to_lower().contains(q) && !c.mode.contains(q) {
      continue
    }
    let badge = "\{c.messages.length()}"
    let leaf = @core.tree_node_with(
      c.id,
      c.title,
      [],
      if c.mode == "ws" { "#" } else { "•" },
      badge,
      false,
    )
    if c.pinned {
      pinned_kids.push(leaf)
    } else if c.folder == "rooms" {
      room_kids.push(leaf)
    } else {
      ai_kids.push(leaf)
    }
  }
  let roots : Array[@core.TreeNode] = []
  if pinned_kids.length() > 0 {
    roots.push(
      @core.tree_node_with(
        "folder:pinned",
        "Pinned",
        pinned_kids,
        "",
        "\{pinned_kids.length()}",
        true,
      ),
    )
  }
  roots.push(
    @core.tree_node_with(
      "folder:ai",
      "AI Sessions",
      ai_kids,
      "",
      "\{ai_kids.length()}",
      true,
    ),
  )
  roots.push(
    @core.tree_node_with(
      "folder:rooms",
      "Live Rooms",
      room_kids,
      "",
      "\{room_kids.length()}",
      true,
    ),
  )
  roots
}

///|
pub fn next_message_id(convs : Array[Conversation]) -> Int {
  let mut max_id = 0
  for c in convs {
    for m in c.messages {
      if m.id > max_id {
        max_id = m.id
      }
    }
  }
  max_id + 1
}

///|
pub fn next_conv_id(convs : Array[Conversation]) -> String {
  "conv-\{convs.length() + 1}"
}

///|
pub fn update_conversation(
  convs : Array[Conversation],
  conv_id : String,
  f : (Conversation) -> Conversation,
) -> Array[Conversation] {
  convs.map(fn(c) { if c.id == conv_id { f(c) } else { c } })
}

///|
pub fn append_message(
  convs : Array[Conversation],
  conv_id : String,
  msg : ChatMessage,
) -> Array[Conversation] {
  update_conversation(convs, conv_id, fn(c) {
    let next = c.messages.copy()
    next.push(msg)
    { ..c, messages: next }
  })
}

///|
pub fn append_delta_to_message(
  convs : Array[Conversation],
  conv_id : String,
  msg_id : Int,
  delta : String,
  meta : String,
) -> Array[Conversation] {
  update_conversation(convs, conv_id, fn(c) {
    let next = c.messages.map(fn(m) {
      if m.id == msg_id {
        { ..m, content: m.content + delta, meta, streaming: true }
      } else {
        m
      }
    })
    { ..c, messages: next }
  })
}

///|
pub fn finish_message(
  convs : Array[Conversation],
  conv_id : String,
  msg_id : Int,
  meta : String,
  suffix~ : String = "",
) -> Array[Conversation] {
  update_conversation(convs, conv_id, fn(c) {
    let next = c.messages.map(fn(m) {
      if m.id == msg_id {
        { ..m, content: m.content + suffix, meta, streaming: false }
      } else {
        m
      }
    })
    { ..c, messages: next }
  })
}

///|
pub fn clear_conversation_messages(
  convs : Array[Conversation],
  conv_id : String,
) -> Array[Conversation] {
  update_conversation(convs, conv_id, fn(c) { { ..c, messages: [] } })
}

///|
pub fn toggle_pin_conversation(
  convs : Array[Conversation],
  conv_id : String,
) -> Array[Conversation] {
  update_conversation(convs, conv_id, fn(c) { { ..c, pinned: !c.pinned } })
}

///|
pub fn rename_conversation(
  convs : Array[Conversation],
  conv_id : String,
  new_title : String,
) -> Array[Conversation] {
  let clean = new_title.trim(chars=" \t\r\n").to_owned()
  if clean == "" {
    return convs
  }
  update_conversation(convs, conv_id, fn(c) { { ..c, title: clean } })
}

///|
pub fn delete_conversation(
  convs : Array[Conversation],
  conv_id : String,
) -> Array[Conversation] {
  if convs.length() <= 1 {
    return convs
  }
  let out = convs.filter(fn(c) { c.id != conv_id })
  if out.length() == 0 {
    convs
  } else {
    out
  }
}

///|
pub(all) struct CreateConvResult {
  convs : Array[Conversation]
  id : String
}

///|
pub fn conv_mode_or(
  convs : Array[Conversation],
  conv_id : String,
  fallback : String,
) -> String {
  match find_conversation(convs, conv_id) {
    Some(c) => c.mode
    None => fallback
  }
}

///|
pub fn create_conversation(
  convs : Array[Conversation],
  folder : String,
  mode : String,
  model : String,
) -> CreateConvResult {
  let id = next_conv_id(convs)
  let title = if folder == "rooms" {
    "#room-\{convs.length() + 1}"
  } else {
    "Chat \{convs.length() + 1}"
  }
  let starter : ChatMessage = {
    id: next_message_id(convs),
    role: "system",
    author: "System",
    content: if folder == "rooms" {
      "New WebSocket collaboration room `\{title}` created. Click **Connect WS** to join."
    } else {
      "New AI session `\{title}` started in **\{mode_label(mode)}** mode."
    },
    meta: mode_label(mode),
    streaming: false,
  }
  let next = convs.copy()
  next.push({ id, folder, title, mode, model, pinned: false, messages: [starter] })
  { convs: next, id }
}

///|
/// Generate `count` variable-height messages for the 2,000-message VirtualList
/// stress test. Heights vary across short user prompts, medium paragraphs, and
/// multi-line Markdown notes while keeping per-row node count compact.
pub fn bench_messages(count : Int) -> Array[ChatMessage] {
  let out : Array[ChatMessage] = []
  for i in 0..<count {
    let is_user = i % 2 == 0
    let content = if is_user {
      "Prompt #\{i}: summarize status for shard \{i % 16}."
    } else if i % 6 == 1 {
      "### Shard #\{i} Summary\n\nShard \{i % 16} healthy at \{12 + i % 40}ms latency with bounded native widgets and fine-grained updates across all panes."
    } else if i % 6 == 3 {
      "Analysis #\{i}: incremental fine-grained patches keep frame times steady across variable heights.\n\nMeasured row heights update the Fenwick height index in O(log N) without rebuilding off-screen messages or re-evaluating App::view."
    } else {
      "Reply #\{i}: virtualized row rendered on demand with zero full-tree rebuilds."
    }
    out.push({
      id: 10000 + i,
      role: if is_user { "user" } else { "assistant" },
      author: if is_user { "You" } else { "Luna AI" },
      content,
      meta: "Bench #\{i}",
      streaming: false,
    })
  }
  out
}

///|
pub fn load_bench_into(
  convs : Array[Conversation],
  conv_id : String,
  count : Int,
) -> Array[Conversation] {
  let msgs = bench_messages(count)
  update_conversation(convs, conv_id, fn(c) { { ..c, messages: msgs } })
}

///|
/// Estimate a chat message card's height in pixels before native measurement.
/// Varies by line count and character length so VirtualList scrollbars and
/// `scrollToIndex` / `scrollToEnd` stay accurate even for 2,000+ messages.
pub fn estimate_message_height(msgs : Array[ChatMessage], index : Int) -> Int {
  if index < 0 || index >= msgs.length() {
    return 96
  }
  let text = msgs[index].content
  let mut lines = 1
  for ch in text {
    if ch == '\n' {
      lines += 1
    }
  }
  let wrap_lines = text.length() / 72
  let eff_lines = if lines > wrap_lines + 1 { lines } else { wrap_lines + 1 }
  let raw = 56 + eff_lines * 20
  if raw < 76 {
    76
  } else if raw > 360 {
    360
  } else {
    raw
  }
}

///|
pub fn compare_metrics(a : MetricEntry, b : MetricEntry, col : String) -> Int {
  match col {
    "id" => a.id - b.id
    "kind" => {
      let c = a.kind.lexical_compare(b.kind)
      if c != 0 { c } else { a.id - b.id }
    }
    "status" => {
      let c = a.status.lexical_compare(b.status)
      if c != 0 { c } else { a.id - b.id }
    }
    "latency" => a.latency_ms - b.latency_ms
    "bytes" => a.bytes - b.bytes
    _ => a.id - b.id
  }
}

///|
pub fn push_metric(
  list : Array[MetricEntry],
  kind : String,
  target : String,
  status : String,
  latency_ms : Int,
  bytes : Int,
  detail : String,
) -> Array[MetricEntry] {
  let next = list.copy()
  let id = next.length() + 1
  next.push({ id, kind, target, status, latency_ms, bytes, detail })
  next
}

///|
pub fn find_metric_detail(list : Array[MetricEntry], sel : Int?) -> String {
  match sel {
    None => "Select a row in the metrics table to inspect request & frame details."
    Some(id) => {
      for m in list {
        if m.id == id {
          return "#\{m.id} [\{m.kind}] \{m.target} — \{m.status} (\{m.latency_ms} ms, \{format_bytes(m.bytes)})\n\{m.detail}"
        }
      }
      "Row #\{id} not found."
    }
  }
}

///|
pub fn mode_label(mode : String) -> String {
  match mode {
    "sse" => "OpenAI SSE"
    "ws" => "Live Room WS"
    _ => "Demo Mode"
  }
}

///|
pub fn phase_tone(phase : String) -> String {
  match phase {
    "streaming" | "connected" => "ok"
    "connecting" => "warn"
    "error" => "danger"
    _ => "neutral"
  }
}

///|
pub fn phase_label(phase : String) -> String {
  match phase {
    "streaming" => "Streaming"
    "connecting" => "Connecting"
    "connected" => "WS Live"
    "error" => "Error"
    _ => "Ready"
  }
}

///|
pub fn format_bytes(n : Int) -> String {
  if n < 1024 {
    "\{n} B"
  } else if n < 1024 * 1024 {
    "\{n / 1024}.\{(n % 1024) * 10 / 1024} KB"
  } else {
    "\{n / (1024 * 1024)} MB"
  }
}

///|
pub fn base_name(path : String) -> String {
  let norm = path.replace_all(old="\\", new="/")
  match norm.rev_find("/") {
    Some(i) => norm[i + 1:].to_owned()
    None => norm
  }
}

///|
pub fn is_attachable_path(path : String) -> Bool {
  let l = path.to_lower()
  l.has_suffix(".txt") ||
  l.has_suffix(".md") ||
  l.has_suffix(".mbt") ||
  l.has_suffix(".tsx") ||
  l.has_suffix(".ts") ||
  l.has_suffix(".json") ||
  l.has_suffix(".log") ||
  l.has_suffix(".rs") ||
  l.has_suffix(".py") ||
  l.has_suffix(".c") ||
  l.has_suffix(".h")
}

///|
pub fn compose_prompt_with_attachments(
  prompt : String,
  attachments : Array[AttachedFile],
) -> String {
  if attachments.length() == 0 {
    return prompt
  }
  let sb = StringBuilder()
  sb.write_string(prompt)
  sb.write_string("\n\n---\nAttached context:")
  for a in attachments {
    let preview = if a.content.length() > 800 {
      a.content[:800].to_owned() + "\n..."
    } else {
      a.content
    }
    sb.write_string("\n\nFile: `\{a.name}` (\{format_bytes(a.bytes)})\n```\n")
    sb.write_string(preview)
    sb.write_string("\n```")
  }
  sb.to_string()
}

///|
pub fn attachments_summary(files : Array[AttachedFile]) -> String {
  if files.length() == 0 {
    "Drop text/code files onto the window to attach context."
  } else {
    let names = files.map(fn(f) { "\{f.name} (\{format_bytes(f.bytes)})" }).join(", ")
    "Attached (\{files.length()}): \{names}"
  }
}

///|
/// Resolve effective dark-mode boolean from user theme preference + OS theme.
pub fn effective_dark(theme_mode : String, system_dark : Bool) -> Bool {
  match theme_mode {
    "dark" => true
    "light" => false
    _ => system_dark
  }
}

///|
pub fn surface_bg(dark : Bool) -> @core.Color {
  if dark { @core.Color::rgb(20, 22, 28) } else { @core.Color::rgb(246, 247, 250) }
}

///|
pub fn sidebar_bg(dark : Bool) -> @core.Color {
  if dark { @core.Color::rgb(26, 29, 36) } else { @core.Color::rgb(238, 241, 246) }
}

///|
pub fn card_bg(dark : Bool) -> @core.Color {
  if dark { @core.Color::rgb(32, 36, 45) } else { @core.Color::rgb(255, 255, 255) }
}

///|
pub fn bubble_bg(role : String, dark : Bool) -> @core.Color {
  match role {
    "user" =>
      if dark { @core.Color::rgb(34, 52, 82) } else { @core.Color::rgb(228, 240, 255) }
    "peer" =>
      if dark { @core.Color::rgb(32, 58, 50) } else { @core.Color::rgb(225, 247, 238) }
    "system" =>
      if dark { @core.Color::rgb(42, 40, 34) } else { @core.Color::rgb(248, 245, 232) }
    _ => card_bg(dark)
  }
}

///|
pub fn input_bg(dark : Bool) -> @core.Color {
  if dark { @core.Color::rgb(24, 27, 34) } else { @core.Color::rgb(255, 255, 255) }
}

///|
pub fn border_col(dark : Bool) -> @core.Color {
  if dark { @core.Color::rgb(54, 60, 74) } else { @core.Color::rgb(212, 218, 228) }
}

///|
pub fn text_fg(dark : Bool) -> @core.Color {
  if dark { @core.Color::rgb(236, 240, 246) } else { @core.Color::rgb(24, 28, 36) }
}

///|
pub fn muted_fg(dark : Bool) -> @core.Color {
  if dark { @core.Color::rgb(154, 164, 182) } else { @core.Color::rgb(96, 106, 124) }
}

///|
pub fn accent_col(dark : Bool) -> @core.Color {
  if dark { @core.Color::rgb(96, 165, 250) } else { @core.Color::rgb(37, 99, 235) }
}

///|
pub fn focus_bg(dark : Bool) -> @core.Color {
  if dark { @core.Color::rgb(48, 62, 92) } else { @core.Color::rgb(219, 234, 254) }
}

///|
pub fn hover_bg(dark : Bool) -> @core.Color {
  if dark { @core.Color::rgb(42, 47, 58) } else { @core.Color::rgb(234, 239, 248) }
}

///|
pub fn press_bg(dark : Bool) -> @core.Color {
  if dark { @core.Color::rgb(52, 60, 76) } else { @core.Color::rgb(216, 226, 244) }
}

///|
pub fn badge_bg(tone : String, dark : Bool) -> @core.Color {
  match tone {
    "ok" => if dark { @core.Color::rgb(24, 72, 46) } else { @core.Color::rgb(214, 245, 225) }
    "warn" => if dark { @core.Color::rgb(82, 58, 20) } else { @core.Color::rgb(254, 240, 206) }
    "danger" => if dark { @core.Color::rgb(92, 28, 32) } else { @core.Color::rgb(254, 220, 220) }
    "accent" => if dark { @core.Color::rgb(30, 58, 108) } else { @core.Color::rgb(219, 234, 254) }
    _ => if dark { @core.Color::rgb(48, 54, 66) } else { @core.Color::rgb(228, 232, 240) }
  }
}

///|
pub fn badge_fg(tone : String, dark : Bool) -> @core.Color {
  match tone {
    "ok" => if dark { @core.Color::rgb(134, 239, 172) } else { @core.Color::rgb(21, 102, 52) }
    "warn" => if dark { @core.Color::rgb(253, 224, 71) } else { @core.Color::rgb(133, 77, 14) }
    "danger" => if dark { @core.Color::rgb(252, 165, 165) } else { @core.Color::rgb(153, 27, 27) }
    "accent" => if dark { @core.Color::rgb(147, 197, 253) } else { @core.Color::rgb(29, 78, 216) }
    _ => text_fg(dark)
  }
}

///|
pub fn role_tone(role : String) -> String {
  match role {
    "user" => "accent"
    "assistant" => "ok"
    "peer" => "warn"
    _ => "neutral"
  }
}

///|
/// 16x16 RGBA tray icon indicating idle vs active streaming/room connection.
pub fn tray_icon_rgba(active : Bool) -> Bytes {
  let buf : Array[Byte] = []
  for y in 0..<16 {
    for x in 0..<16 {
      let dx = x - 8
      let dy = y - 8
      let inside = dx * dx + dy * dy <= 36
      if inside {
        if active {
          buf.push(b'\x22')
          buf.push(b'\xc5')
          buf.push(b'\x5e')
          buf.push(b'\xff')
        } else {
          buf.push(b'\x25')
          buf.push(b'\x63')
          buf.push(b'\xeb')
          buf.push(b'\xff')
        }
      } else {
        buf.push(b'\x00')
        buf.push(b'\x00')
        buf.push(b'\x00')
        buf.push(b'\x00')
      }
    }
  }
  Bytes::from_array(buf)
}
