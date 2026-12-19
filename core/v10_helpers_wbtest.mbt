///|
/// A configurable app for the protocol v10 tests: its windows, its setup and
/// the events it saw.
struct Scene {
  runtime : Runtime
  build : (Scene) -> Array[Window]
  init : (Scene) -> Unit
  events : Array[Event]
  /// A few signals the closures share.
  flag : Signal[Bool]
  count : Signal[Int32]
  log : Array[String]
}

///|
fn Scene::new(
  build : (Scene) -> Array[Window],
  init~ : (Scene) -> Unit = fn(_) { () },
) -> Scene {
  let runtime = Runtime::new()
  {
    runtime,
    build,
    init,
    events: [],
    flag: Signal::new(runtime, false),
    count: Signal::new(runtime, 0),
    log: [],
  }
}

///|
impl App for Scene with fn runtime(self) {
  self.runtime
}

///|
impl App for Scene with fn view(self) {
  (self.build)(self)[0].root
}

///|
impl App for Scene with fn windows(self) {
  (self.build)(self)
}

///|
impl App for Scene with fn setup(self) {
  (self.init)(self)
}

///|
impl App for Scene with fn on_event(self, event) {
  self.events.push(event)
}

///|
fn start_scene(
  app : Scene,
  width~ : Int32 = 400,
  height~ : Int32 = 300,
) -> (Session[MemoryHost, Scene], MemoryHost) {
  let host = MemoryHost::new(width~, height~)
  match Session::start(host, app) {
    Ok(s) => (s, host)
    Err(_) => panic()
  }
}

///|
fn has_event(app : Scene, event : Event) -> Bool {
  app.events.contains(event)
}

///|
/// Patches of every batch after the first (the mount), flattened.
fn later_patches(host : MemoryHost) -> Array[Patch] {
  let out : Array[Patch] = []
  for i = 1; i < host.batches.length(); i = i + 1 {
    out.append(host.batches[i])
  }
  out
}
