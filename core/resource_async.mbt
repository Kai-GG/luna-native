///|
/// A resource whose request is an async function, run as a task of `group`
/// (`moonbitlang/core/async`, native target only).
///
/// `fetcher(source_value)` runs on the UI thread next to every other task of
/// the app, so when it finishes it may report straight into the resource's
/// signals. When `source()` changes while a request is in flight, or the owner
/// this was created in is disposed (a `Show` branch or `For` row leaves, the
/// session ends), the task is cancelled with `Task::cancel`: its `defer`
/// blocks run and a late result can never reach the UI. A fetcher that raises
/// reports the error text through `Resource::error`.
///
/// Create it inside `App::setup`, or any owner, and pass the task group of
/// `run_app(tasks=...)`; call it from a task or on the UI thread (it spawns
/// into `group`).
pub fn[S : Eq, T : Eq] Runtime::create_async_resource(
  self : Runtime,
  group : @async.TaskGroup,
  source : () -> S,
  fetcher : async (S) -> T,
) -> Resource[T] {
  self.create_resource(source, fn(s, completer) {
    let task = group.spawn(
      async fn() {
        try completer.resolve(fetcher(s)) catch {
          e =>
            if @async.is_being_cancelled() || !completer.is_current() {
              raise e
            } else {
              completer.reject("\{e}")
            }
        }
      },
      no_wait=true,
      allow_failure=true,
    )
    fn() { task.cancel() }
  })
}
