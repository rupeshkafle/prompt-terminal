# Vendored packages

## `vendor/ui.terminal`

Derived from the official Blood package `ui.terminal`.

Upstream license: MIT, Copyright (c) Anomaly.

Local changes:

- package name changed to `ui.terminal` in a workspace-local path package
- `kitty_transfer.c` replaced with a no-system-header stub because Prompt's Phase 1 uses `PaneState.feed(...)` and does not call local Kitty graphics transfers
- package tests removed from the vendored copy
- official dependencies are declared explicitly with `source: .Blood` for workspace resolution

This vendoring avoids an external package header sandbox issue on this development machine while keeping the public source reproducible.
