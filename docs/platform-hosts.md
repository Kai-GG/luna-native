# Platform host notes

The backend boundary is the `core.Host` MoonBit trait, not the current GTK C
symbols. Implementations must apply creates in order, recursively remove nodes,
discard queued events for removed nodes, report a failed batch, deliver button
IDs on the UI thread and close cleanly. IDs are scoped to one host. On failure,
the current runner closes the host; it does not attempt rollback.

For macOS, a future host can map column/row to NSStackView, label to NSTextField,
and button to NSButton, with an NSApplication main-thread event loop. For
Windows, a future host can map them to child HWNDs and a container that arranges
them, with button notifications delivered by the window message loop. Neither
mapping is code or evidence of support. These platforms need native build and
event/lifecycle tests, including close during a pending event, Unicode, subtree
replacement, DPI changes and window resizing.

The Linux GTK backend and its layout depend on native toolkit behavior. The core
does not yet compute cross-platform geometry, measure text, validate trees,
define stable foreign ABI ownership, or specify concurrency beyond UI-thread
serialization. These must be resolved before interchangeability or pixel parity
can be claimed.
