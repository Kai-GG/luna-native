///|
/// An in-memory image (protocol v6). Hosts decode with the operating system's
/// own decoders: the core never links or ships one.
pub let kind_image : String = "image"

///|
/// A drop-down list of text options (`GtkComboBoxText`, `NSPopUpButton`,
/// `COMBOBOX`); the host reports `OptionSelected(id, index)`.
pub let kind_select : String = "select"

///|
/// A progress bar showing a fraction `0.0..=1.0`, or an indeterminate one.
pub let kind_progress : String = "progress"

///|
/// A horizontal range slider; the host reports `ValueChanged(id, value)`.
pub let kind_slider : String = "slider"

///|
/// How an image is fitted into its frame (CSS `object-fit`).
///
/// - `Contain`: scaled to fit entirely inside the frame, keeping its aspect
///   ratio (letterboxed); the default.
/// - `Cover`: scaled to cover the whole frame, keeping its aspect ratio
///   (cropped).
/// - `Fill`: stretched to the frame, ignoring the aspect ratio.
/// - `Original`: drawn at its pixel size (1 image pixel = 1 logical pixel),
///   centred and clipped; CSS `object-fit: none`.
#derive(Eq, Debug)
pub(all) enum ImageFit {
  Contain
  Cover
  Fill
  Original
}

///|
/// The pixels of an `image` element.
///
/// - `Empty`: nothing is drawn.
/// - `Encoded(bytes)`: a complete PNG or JPEG file; the host sniffs the
///   format. Bytes that are empty, truncated or not an image are shown as
///   nothing (the host reports `ImageDecoded(id, 0, 0)`), never as a crash.
/// - `Rgba(width, height, bytes)`: raw non-premultiplied RGBA8, row by row,
///   top row first, exactly `width * height * 4` bytes.
#derive(Eq, Debug)
pub(all) enum ImageSource {
  Empty
  Encoded(Bytes)
  Rgba(Int32, Int32, Bytes)
}

///|
/// The encoded formats the core can recognise without decoding.
#derive(Eq, Debug)
pub(all) enum ImageFormat {
  Png
  Jpeg
}

///|
/// The widget-specific state of an element. `default_ext` (shared, never
/// mutated) is what every classic element carries; the constructors of the
/// `image`, `select`, `progress` and `slider` elements fill their fields.
/// `menu` (a context menu) may be set on any element.
#derive(Eq, Debug)
pub(all) struct Ext {
  /// `image`: the pixels.
  image : ImageSource
  /// `image`: how they fit the frame.
  fit : ImageFit
  /// `select`: the option texts (no NUL or line breaks).
  options : Array[String]
  /// `select`: the chosen option, `-1` for none.
  selected : Int32
  /// `progress`: the fraction `0.0..=1.0`; `slider`: the current value.
  value : Double
  /// `progress`: show activity instead of a fraction.
  indeterminate : Bool
  /// `slider`: the range and the step (`0.0` = continuous).
  min : Double
  max : Double
  step : Double
  /// Any element: the items of its context menu (right click); empty = none.
  menu : Array[MenuItem]
  /// Container, `label` or `image` (protocol v8): the `interact_*` bit set of
  /// pointer events the node wants (`0` = none: the host tracks nothing).
  interactive : Int32
  /// The `interact_*` bits the `Runtime` handlers of the node (`on_click` &
  /// co) ask for. Managed by the runtime: an element leaves it `0`.
  listen : Int32
  /// Container, `label` or `image`: the look while the pointer is over the
  /// node; `Session` merges it over the base visual style while hovered.
  hover_style : VisualStyle?
  /// Container, `label` or `image`: the look while the primary button is held
  /// down on the node (merged over the hover look).
  pressed_style : VisualStyle?
  /// `input` (protocol v8): the hint shown while the text is empty.
  placeholder : String
  /// `input` (protocol v8): show bullets instead of the characters.
  password : Bool
  /// Container, `label` or `image` (protocol v10): the node takes keyboard
  /// focus (by click, `Runtime::focus` and Tab) and receives `KeyDown`.
  focusable : Bool
  /// Container, `label` or `image` (protocol v10): the look while the node has
  /// keyboard focus, merged over the base visual style (a focus ring).
  focus_style : VisualStyle?
}

///|
pub let default_ext : Ext = {
  image: Empty,
  fit: Contain,
  options: [],
  selected: -1,
  value: 0.0,
  indeterminate: false,
  min: 0.0,
  max: 1.0,
  step: 0.0,
  menu: [],
  interactive: 0,
  listen: 0,
  hover_style: None,
  pressed_style: None,
  placeholder: "",
  password: false,
  focusable: false,
  focus_style: None,
}

///|
/// The `ext` of an element that only carries a context menu.
fn ext_of_menu(menu : Array[MenuItem]) -> Ext {
  if menu.length() == 0 {
    default_ext
  } else {
    { ..default_ext, menu, }
  }
}

///|
/// Pointer interaction bits (`Ext::interactive`, `SetInteractive`): which
/// pointer events a host must track and report for a node. A node with no bit
/// set costs the host nothing.
///
/// - `interact_click`: `Clicked(id)` (press and release inside the node).
/// - `interact_double_click`: `DoubleClicked(id)`.
/// - `interact_hover`: `PointerEntered(id)` / `PointerExited(id)`.
/// - `interact_press`: `PointerDown(id)` / `PointerUp(id)`.
/// - `interact_drag`: `PointerDragged(id, dx, dy)` while the primary button is
///   held down on the node after a press that started on it.
pub let interact_click : Int32 = 1

///|
pub let interact_double_click : Int32 = 2

///|
pub let interact_hover : Int32 = 4

///|
pub let interact_press : Int32 = 8

///|
pub let interact_drag : Int32 = 16

///|
let interact_all : Int32 = 31

///|
/// The bit set a host is told for `ext`: the declared bits plus the ones a
/// hover or pressed look needs (a pressed look needs enter/exit to end when the
/// pointer leaves).
fn effective_interactive(ext : Ext) -> Int32 {
  let mut m = ext.interactive | ext.listen
  if ext.hover_style is Some(_) {
    m = m | interact_hover
  }
  if ext.pressed_style is Some(_) {
    m = m | interact_hover | interact_press
  }
  if (m & interact_drag) != 0 {
    // a drag starts with a press on the node
    m = m | interact_press
  }
  m
}

///|
/// Whether `kind` can take pointer interaction: containers, labels, images.
fn is_interactive_kind(kind : String) -> Bool {
  is_container(kind) || kind == kind_label || kind == kind_image
}

///|
/// The `ext` of an input: placeholder and password mode.
fn ext_of_input(
  menu : Array[MenuItem],
  placeholder : String,
  password : Bool,
) -> Ext {
  if placeholder == "" && !password {
    ext_of_menu(menu)
  } else {
    { ..default_ext, menu, placeholder, password, }
  }
}

///|
/// The `ext` of a container, label or image: a context menu and the pointer
/// interaction (`interactive` bits, hover and pressed looks).
fn ext_of_pointer(
  menu : Array[MenuItem],
  interactive : Int32,
  hover_style : VisualStyle?,
  pressed_style : VisualStyle?,
  focusable : Bool,
  focus_style : VisualStyle?,
) -> Ext {
  if interactive == 0 &&
    hover_style is None &&
    pressed_style is None &&
    !focusable &&
    focus_style is None {
    ext_of_menu(menu)
  } else {
    {
      ..default_ext,
      menu,
      interactive,
      hover_style: hover_style.map(fn(v) { v.normalize() }),
      pressed_style: pressed_style.map(fn(v) { v.normalize() }),
      focusable,
      focus_style: focus_style.map(fn(v) { v.normalize() }),
    }
  }
}

///|
/// The fit named `contain`, `cover`, `fill` or `none` (CSS `object-fit`);
/// anything else means `Contain`. This is what TSX `fit="cover"` compiles to
/// when the value is not a literal.
pub fn image_fit_of(name : String) -> ImageFit {
  match name {
    "cover" => Cover
    "fill" => Fill
    "none" => Original
    _ => Contain
  }
}

///|
fn is_finite(v : Double) -> Bool {
  v == v && v - v == 0.0
}

///|
/// `v` limited to `lo..=hi`; NaN becomes `lo`.
fn clamp_double(v : Double, lo : Double, hi : Double) -> Double {
  if !(v == v) {
    lo
  } else if v < lo {
    lo
  } else if v > hi {
    hi
  } else {
    v
  }
}

///|
/// The value a slider with this range and step shows for `value`: clamped
/// to `min..=max` and, when `step > 0`, snapped to the nearest `min + k *
/// step` (never beyond `max`).
pub fn snap_slider_value(
  value : Double,
  min : Double,
  max : Double,
  step : Double,
) -> Double {
  let v = clamp_double(value, min, max)
  if step > 0.0 && is_finite(step) {
    let k = ((v - min) / step + 0.5).floor()
    let snapped = min + k * step
    clamp_double(snapped, min, max)
  } else {
    v
  }
}

///|
/// The number of positions a native slider is given for this range: `step`
/// divides the range into that many steps when it is positive and the count
/// is reasonable, otherwise the slider is (almost) continuous.
pub fn slider_ticks(min : Double, max : Double, step : Double) -> Int32 {
  if step > 0.0 && max > min {
    let n = ((max - min) / step + 0.5).floor()
    if n >= 1.0 && n <= 100000.0 {
      return n.to_int()
    }
  }
  10000
}

///|
/// The position `0..=ticks` of `value` on a slider with this range and step.
pub fn slider_position(
  value : Double,
  min : Double,
  max : Double,
  step : Double,
) -> Int32 {
  let ticks = slider_ticks(min, max, step)
  if !(max > min) {
    return 0
  }
  let f = (clamp_double(value, min, max) - min) / (max - min)
  let p = (f * ticks.to_double() + 0.5).floor().to_int()
  if p < 0 {
    0
  } else if p > ticks {
    ticks
  } else {
    p
  }
}

///|
/// The slider value of native position `position` (inverse of
/// `slider_position`).
pub fn slider_value_at(
  position : Int32,
  min : Double,
  max : Double,
  step : Double,
) -> Double {
  let ticks = slider_ticks(min, max, step)
  let p = if position < 0 {
    0
  } else if position > ticks {
    ticks
  } else {
    position
  }
  let raw = min + (max - min) * p.to_double() / ticks.to_double()
  snap_slider_value(raw, min, max, step)
}

///|
fn byte_at(b : Bytes, i : Int32) -> Int32 {
  b[i].to_int()
}

///|
fn be32(b : Bytes, at : Int32) -> Int32 {
  (byte_at(b, at) << 24) |
  (byte_at(b, at + 1) << 16) |
  (byte_at(b, at + 2) << 8) |
  byte_at(b, at + 3)
}

///|
/// Which encoded format `data` starts like (by its magic bytes), if any.
pub fn image_format(data : Bytes) -> ImageFormat? {
  if data.length() >= 8 &&
    byte_at(data, 0) == 0x89 &&
    byte_at(data, 1) == 0x50 &&
    byte_at(data, 2) == 0x4E &&
    byte_at(data, 3) == 0x47 &&
    byte_at(data, 4) == 0x0D &&
    byte_at(data, 5) == 0x0A &&
    byte_at(data, 6) == 0x1A &&
    byte_at(data, 7) == 0x0A {
    Some(Png)
  } else if data.length() >= 3 &&
    byte_at(data, 0) == 0xFF &&
    byte_at(data, 1) == 0xD8 &&
    byte_at(data, 2) == 0xFF {
    Some(Jpeg)
  } else {
    None
  }
}

///|
/// Upper bound on a decoded image side we report (the headers are trusted
/// only this far).
let max_image_side : Int32 = 65535

///|
fn jpeg_size(data : Bytes) -> (Int32, Int32)? {
  let n = data.length()
  let mut i = 2
  while i + 3 < n {
    if byte_at(data, i) != 0xFF {
      i = i + 1
      continue
    }
    let marker = byte_at(data, i + 1)
    if marker == 0xFF {
      i = i + 1
      continue
    }
    // Markers without a length: TEM, RSTn, SOI, EOI.
    if marker == 0x01 || (marker >= 0xD0 && marker <= 0xD9) || marker == 0x00 {
      i = i + 2
      continue
    }
    let len = (byte_at(data, i + 2) << 8) | byte_at(data, i + 3)
    // SOF0..SOF15 except DHT (C4), JPG (C8) and DAC (CC).
    if marker >= 0xC0 &&
      marker <= 0xCF &&
      marker != 0xC4 &&
      marker != 0xC8 &&
      marker != 0xCC {
      if i + 8 >= n || len < 8 {
        return None
      }
      let h = (byte_at(data, i + 5) << 8) | byte_at(data, i + 6)
      let w = (byte_at(data, i + 7) << 8) | byte_at(data, i + 8)
      return if w > 0 && h > 0 { Some((w, h)) } else { None }
    }
    if len < 2 {
      return None
    }
    i = i + 2 + len
  }
  None
}

///|
/// The pixel size an encoded PNG or JPEG declares in its header, without
/// decoding it; `None` for other, empty or truncated data. This is what the
/// layout uses as the image's intrinsic size, so it works on every target
/// without a decoder.
pub fn image_dimensions(data : Bytes) -> (Int32, Int32)? {
  match image_format(data) {
    Some(Png) =>
      // 8 signature bytes, then the IHDR chunk: length, "IHDR", width, height.
      if data.length() >= 24 &&
        byte_at(data, 12) == 0x49 &&
        byte_at(data, 13) == 0x48 &&
        byte_at(data, 14) == 0x44 &&
        byte_at(data, 15) == 0x52 {
        let w = be32(data, 16)
        let h = be32(data, 20)
        if w > 0 && h > 0 && w <= max_image_side && h <= max_image_side {
          Some((w, h))
        } else {
          None
        }
      } else {
        None
      }
    Some(Jpeg) =>
      match jpeg_size(data) {
        Some((w, h)) =>
          if w <= max_image_side && h <= max_image_side {
            Some((w, h))
          } else {
            None
          }
        None => None
      }
    None => None
  }
}

///|
/// Whether raw RGBA data has the size its dimensions promise.
pub fn rgba_is_valid(width : Int32, height : Int32, data : Bytes) -> Bool {
  width > 0 &&
  height > 0 &&
  width <= max_image_side &&
  height <= max_image_side &&
  width.to_int64() * height.to_int64() * 4L == data.length().to_int64()
}

///|
/// The intrinsic (natural) size of the image in logical pixels, `(0, 0)` when
/// it is empty or its header cannot be read.
pub fn ImageSource::natural_size(self : ImageSource) -> (Int32, Int32) {
  match self {
    Empty => (0, 0)
    Encoded(data) =>
      match image_dimensions(data) {
        Some(size) => size
        None => (0, 0)
      }
    Rgba(w, h, data) => if rgba_is_valid(w, h, data) { (w, h) } else { (0, 0) }
  }
}

///|
/// The text the layout measures: the longest option of a `select` (so the
/// control is wide enough for any choice), the element's text otherwise.
fn measure_text_of(node : Element) -> String {
  if node.kind == kind_select {
    longest_option(node.ext.options)
  } else {
    node.text
  }
}

///|
fn longest_option(options : Array[String]) -> String {
  let mut best = ""
  let mut best_w = -1
  for o in options {
    let (w, _) = estimate_text(o, 0)
    if w > best_w {
      best = o
      best_w = w
    }
  }
  best
}

///|
/// The natural size an element hands to the layout (images only).
fn intrinsic_of(node : Element) -> (Int32, Int32) {
  if node.kind == kind_image {
    node.ext.image.natural_size()
  } else {
    (0, 0)
  }
}

///|
fn clamp_selected(options : Array[String], selected : Int32) -> Int32 {
  if selected < 0 || selected >= options.length() {
    -1
  } else {
    selected
  }
}

///|
/// An image. Without `width`/`height` in `style` it is as large as its
/// pixels (and keeps its aspect ratio when only one side is given); `fit`
/// decides how the pixels fill a frame of another shape. A frame is laid out
/// the same however the image decodes: bytes the OS cannot decode just draw
/// nothing.
pub fn image(
  id : Int32,
  source : ImageSource,
  fit~ : ImageFit = Contain,
  style~ : Style = Style::new(),
  cursor~ : String = "",
  menu~ : Array[MenuItem] = [],
  interactive~ : Int32 = 0,
  hover_style~ : VisualStyle? = None,
  pressed_style~ : VisualStyle? = None,
  focusable~ : Bool = false,
  focus_style~ : VisualStyle? = None,
) -> Element {
  {
    id,
    kind: kind_image,
    text: "",
    children: [],
    style,
    checked: false,
    enabled: true,
    cursor,
    ext: {
      ..ext_of_pointer(
        menu, interactive, hover_style, pressed_style, focusable, focus_style,
      ),
      image: source,
      fit,
    },
  }
}

///|
/// A drop-down list. `selected` is the index of the chosen option (`0` = the
/// first; anything out of range, or any index of an empty list, means none).
pub fn select(
  id : Int32,
  options : Array[String],
  selected~ : Int32 = 0,
  style~ : Style = Style::new(),
  enabled~ : Bool = true,
  cursor~ : String = "",
  menu~ : Array[MenuItem] = [],
) -> Element {
  {
    id,
    kind: kind_select,
    text: "",
    children: [],
    style,
    checked: false,
    enabled,
    cursor,
    ext: {
      ..default_ext,
      options,
      selected: clamp_selected(options, selected),
      menu,
    },
  }
}

///|
/// A progress bar showing `value` (clamped to `0.0..=1.0`), or, with
/// `indeterminate`, activity of unknown length.
pub fn progress(
  id : Int32,
  value~ : Double = 0.0,
  indeterminate~ : Bool = false,
  style~ : Style = Style::new(),
  cursor~ : String = "",
  menu~ : Array[MenuItem] = [],
) -> Element {
  {
    id,
    kind: kind_progress,
    text: "",
    children: [],
    style,
    checked: false,
    enabled: true,
    cursor,
    ext: {
      ..default_ext,
      value: clamp_double(value, 0.0, 1.0),
      indeterminate,
      menu,
    },
  }
}

///|
/// A horizontal slider over `min..=max` (`max` must exceed `min`). A positive
/// `step` limits the values to `min + k * step`. `value` is clamped and
/// snapped like a user's drag would be.
pub fn slider(
  id : Int32,
  value~ : Double = 0.0,
  min~ : Double = 0.0,
  max~ : Double = 1.0,
  step~ : Double = 0.0,
  style~ : Style = Style::new(),
  enabled~ : Bool = true,
  cursor~ : String = "",
  menu~ : Array[MenuItem] = [],
) -> Element {
  {
    id,
    kind: kind_slider,
    text: "",
    children: [],
    style,
    checked: false,
    enabled,
    cursor,
    ext: {
      ..default_ext,
      value: snap_slider_value(value, min, max, step),
      min,
      max,
      step,
      menu,
    },
  }
}

///|
/// The same element listening for the pointer events in `flags` (a bit set of
/// `interact_click`, `interact_double_click`, `interact_hover`,
/// `interact_press`). Only containers, labels and images can.
pub fn Element::with_interactive(self : Element, flags : Int32) -> Element {
  { ..self, ext: { ..self.ext, interactive: flags, }, }
}

///|
/// The same element reporting `Clicked(id)` (and `DoubleClicked(id)` when
/// `double` is true).
pub fn Element::clickable(self : Element, double~ : Bool = false) -> Element {
  let flags = self.ext.interactive |
    interact_click |
    (if double { interact_double_click } else { 0 })
  self.with_interactive(flags)
}

///|
/// The same element with a look for while the pointer is over it (merged over
/// its normal look: only the fields `style` sets differ).
pub fn Element::with_hover_style(
  self : Element,
  style : VisualStyle?,
) -> Element {
  {
    ..self,
    ext: { ..self.ext, hover_style: style.map(fn(v) { v.normalize() }), },
  }
}

///|
/// The same element with a look for while the primary button is held on it.
pub fn Element::with_pressed_style(
  self : Element,
  style : VisualStyle?,
) -> Element {
  {
    ..self,
    ext: { ..self.ext, pressed_style: style.map(fn(v) { v.normalize() }), },
  }
}

///|
/// The same `input` with a placeholder hint.
pub fn Element::with_placeholder(
  self : Element,
  placeholder : String,
) -> Element {
  { ..self, ext: { ..self.ext, placeholder, }, }
}

///|
/// The same `input` in password mode (characters shown as bullets).
pub fn Element::with_password(self : Element, password : Bool) -> Element {
  { ..self, ext: { ..self.ext, password, }, }
}

///|
/// The same element with a context menu (right click / the menu key) made of
/// `items`; choosing one reports `MenuSelected(item.id)`. Item IDs must be
/// unique among the menus of a window.
pub fn Element::with_menu(self : Element, items : Array[MenuItem]) -> Element {
  { ..self, ext: { ..self.ext, menu: items, }, }
}

///|
/// Check what a context menu may contain: positive unique item IDs (`0` is a
/// separator), non-empty labels without control characters.
fn validate_menu_items(
  owner : Int32,
  items : Array[MenuItem],
  seen : @hashset.HashSet[Int32],
) -> TreeError? {
  for item in items {
    if item.id < 0 {
      return Some(InvalidWidget(owner, "negative context menu item id"))
    }
    if item.id > 0 {
      if seen.contains(item.id) {
        return Some(
          InvalidWidget(owner, "duplicate context menu item id \{item.id}"),
        )
      }
      seen.insert(item.id)
      if item.label == "" ||
        has_menu_control_char(item.label) ||
        has_menu_control_char(item.shortcut) {
        return Some(InvalidWidget(owner, "invalid context menu item text"))
      }
    }
  }
  None
}

///|
/// The widget-specific invariants of one node (see `validate`).
fn validate_ext(node : Element) -> TreeError? {
  let ext = node.ext
  let id = node.id
  if ext.menu.length() > 0 {
    let seen : @hashset.HashSet[Int32] = @hashset.HashSet([])
    match validate_menu_items(id, ext.menu, seen) {
      Some(e) => return Some(e)
      None => ()
    }
  }
  if ext.interactive < 0 || ext.interactive > interact_all {
    return Some(InvalidWidget(id, "unknown interactive bits"))
  }
  if effective_interactive(ext) != 0 && !is_interactive_kind(node.kind) {
    return Some(
      InvalidWidget(id, "only containers, labels and images are interactive"),
    )
  }
  if (ext.focusable || ext.focus_style is Some(_)) &&
    !is_interactive_kind(node.kind) {
    return Some(
      InvalidWidget(
        id, "only containers, labels and images take focusable and focus_style",
      ),
    )
  }
  if ext.placeholder != "" || ext.password {
    if node.kind != kind_input {
      return Some(InvalidWidget(id, "placeholder and password are for input"))
    }
    if ext.placeholder.contains("\u{0}") || ext.placeholder.contains("\n") {
      return Some(InvalidWidget(id, "placeholder contains NUL or a line break"))
    }
  }
  if node.kind == kind_image {
    match ext.image {
      Rgba(w, h, data) =>
        if !rgba_is_valid(w, h, data) {
          return Some(
            InvalidWidget(id, "rgba image data is not width * height * 4 bytes"),
          )
        }
      _ => ()
    }
  } else if node.kind == kind_select {
    for o in ext.options {
      if o.contains("\u{0}") || o.contains("\n") {
        return Some(
          InvalidWidget(id, "option text contains NUL or a line break"),
        )
      }
    }
    if ext.selected < -1 || ext.selected >= ext.options.length() {
      return Some(InvalidWidget(id, "selected option is out of range"))
    }
  } else if node.kind == kind_progress {
    if !(ext.value >= 0.0 && ext.value <= 1.0) {
      return Some(InvalidWidget(id, "progress value must be within 0.0..=1.0"))
    }
  } else if node.kind == kind_slider {
    if !(is_finite(ext.min) && is_finite(ext.max) && ext.max > ext.min) {
      return Some(InvalidWidget(id, "slider max must be greater than min"))
    }
    if !(ext.step >= 0.0 && is_finite(ext.step)) {
      return Some(InvalidWidget(id, "slider step must not be negative"))
    }
    if !(ext.value >= ext.min && ext.value <= ext.max) {
      return Some(InvalidWidget(id, "slider value is outside min..=max"))
    }
  }
  None
}

///|
/// A copy of the tree in which the `select` `id` has `selected` chosen; the
/// runner records a user's choice this way, like `with_text`.
pub fn with_selected(root : Element, id : Int32, selected : Int32) -> Element {
  if root.id == id {
    return { ..root, ext: { ..root.ext, selected, }, }
  }
  if root.children.length() == 0 {
    return root
  }
  {
    ..root,
    children: root.children.map(fn(c) { with_selected(c, id, selected) }),
  }
}

///|
/// A copy of the tree in which the `slider` `id` shows `value`.
pub fn with_value(root : Element, id : Int32, value : Double) -> Element {
  if root.id == id {
    return { ..root, ext: { ..root.ext, value, }, }
  }
  if root.children.length() == 0 {
    return root
  }
  { ..root, children: root.children.map(fn(c) { with_value(c, id, value) }), }
}

///|
/// The patches that bring a freshly created widget node to the state `node`
/// describes (after `Create`).
fn mount_ext(node : Element, out : Array[Patch]) -> Unit {
  let e = node.ext
  let id = node.id
  if node.kind == kind_image {
    match e.image {
      Empty => ()
      src => out.push(SetImage(id, src))
    }
    if e.fit != Contain {
      out.push(SetImageFit(id, e.fit))
    }
  } else if node.kind == kind_select {
    if e.options.length() > 0 {
      out.push(SetOptions(id, e.options))
    }
    out.push(SetSelected(id, e.selected))
  } else if node.kind == kind_progress {
    if e.value != 0.0 || e.indeterminate {
      out.push(SetProgress(id, e.value, e.indeterminate))
    }
  } else if node.kind == kind_slider {
    out.push(SetRange(id, e.min, e.max, e.step))
    out.push(SetValue(id, e.value))
  }
  if node.kind == kind_input {
    if e.placeholder != "" {
      out.push(SetPlaceholder(id, e.placeholder))
    }
    if e.password {
      out.push(SetPassword(id, true))
    }
  }
  let mask = effective_interactive(e)
  if mask != 0 {
    out.push(SetInteractive(id, mask))
  }
  if e.focusable {
    out.push(SetFocusable(id, true))
  }
  if e.menu.length() > 0 {
    out.push(SetContextMenu(id, e.menu))
  }
}

///|
/// The patches that turn the widget state `old` of node `id` into `next`.
fn diff_ext(
  id : Int32,
  kind : String,
  old : Ext,
  next : Ext,
  out : Array[Patch],
) -> Unit {
  if physical_equal(old, next) {
    return
  }
  if kind == kind_image {
    if old.image != next.image {
      out.push(SetImage(id, next.image))
    }
    if old.fit != next.fit {
      out.push(SetImageFit(id, next.fit))
    }
  } else if kind == kind_select {
    if old.options != next.options {
      out.push(SetOptions(id, next.options))
      out.push(SetSelected(id, next.selected))
    } else if old.selected != next.selected {
      out.push(SetSelected(id, next.selected))
    }
  } else if kind == kind_progress {
    if old.value != next.value || old.indeterminate != next.indeterminate {
      out.push(SetProgress(id, next.value, next.indeterminate))
    }
  } else if kind == kind_slider {
    let range_changed = old.min != next.min ||
      old.max != next.max ||
      old.step != next.step
    if range_changed {
      out.push(SetRange(id, next.min, next.max, next.step))
    }
    if range_changed || old.value != next.value {
      out.push(SetValue(id, next.value))
    }
  }
  if kind == kind_input {
    if old.placeholder != next.placeholder {
      out.push(SetPlaceholder(id, next.placeholder))
    }
    if old.password != next.password {
      out.push(SetPassword(id, next.password))
    }
  }
  let old_mask = effective_interactive(old)
  let next_mask = effective_interactive(next)
  if old_mask != next_mask {
    out.push(SetInteractive(id, next_mask))
  }
  if old.focusable != next.focusable {
    out.push(SetFocusable(id, next.focusable))
  }
  if old.menu != next.menu {
    out.push(SetContextMenu(id, next.menu))
  }
}

///|
/// Context-menu item IDs must be unique within a window, also against its
/// menu bar (`seen` already holds those): the same `MenuSelected(id)` event
/// reports both.
fn validate_context_menu_ids(
  node : Element,
  seen : @hashset.HashSet[Int32],
) -> TreeError? {
  for item in node.ext.menu {
    if item.id > 0 {
      if seen.contains(item.id) {
        return Some(
          InvalidWidget(
            node.id,
            "context menu item id \{item.id} is already used in the window",
          ),
        )
      }
      seen.insert(item.id)
    }
  }
  for c in node.children {
    match validate_context_menu_ids(c, seen) {
      Some(e) => return Some(e)
      None => ()
    }
  }
  None
}
