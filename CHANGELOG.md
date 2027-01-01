# Changelog

All notable changes to Prompt are documented here.

## [Unreleased]

### Added
- Warp-style command blocks (phase 1): reconstructs each command's line, output, and
  exit code from `OSC 133` prompt marks. Command palette gains **Copy Last Command**
  and **Copy Last Command Output** (`copy_last_command`, `copy_last_command_output`
  bindable actions).
- Command palette Blocks section lists the focused pane's 12 newest blocks
  newest-first (`Copy Output: <cmd>` / `Copy Command: <cmd>`, exit status in the
  shortcut column), so older blocks can be picked without leaving the palette.

### Changed
- Linux titlebar is now client-side: Prompt disables the compositor frame
  (`csd_x11.c` over XCB) and the in-app bar carries Settings, minimize, maximize
  and close buttons, window drag, double-click maximize and 5pt edge resize.
- Bar action capsule: non-Linux native-titlebar hosts keep New Tab, Command Menu
  and Settings; Linux client-side titlebars add minimize, maximize and close.
  Fullscreen stays in the command menu; the in-app fullscreen button was removed.

### Fixed
- Native titlebar, drag-to-move, minimize/maximize and edge resize on GNOME
  Wayland: Prompt now opens its window through XWayland when GNOME's Wayland
  compositor exposes no `zxdg_decoration_manager_v1`, while shells spawned in
  Prompt keep the original `WAYLAND_DISPLAY` through the PTY environment overlay.

## [0.2.1] - 2027-01-01

### Added
- Chrome icon rendering now binds a symbol-capable font (Symbola, Adwaita Mono,
  or Noto Sans Symbols2) so the action icons stop showing as empty boxes on
  systems whose UI fallback font lacks symbol coverage.
- Close Window button (`×`) in the bar action capsule, wired to the existing
  confirm-close flow.

## [0.2.0] - 2027-01-01

### Added

- Fork model: app sources track upstream bterm imports (see `UPSTREAM.md`),
  rebased onto **bterm / Blood toolchain 0.0.29** — upstream Wayland fixes
  restore real GNOME/KDE server-side decorations (titlebar drag-to-move,
  edge resize, native close/minimize/maximize) and stop mutter's
  "buggy client" configure/ack workaround.
- Phase 1 native terminal prototype written in Blood.
- Local PTY session launch and shell rendering through `ui.terminal`.
- CLI options for demo, remote PTY, commands, directory, config path, theme overrides, grid size, screenshots, version, and help.
- TOML config loading from `~/.config/prompt/config.toml`.
- CI workflow for Linux check/test/native build/CLI smoke.
- Project documentation: README, CONTRIBUTING, SECURITY, CHANGELOG, attribution.
- Forked/adapted from Blood's official `bterm` reference application:
  - tabs
  - split panes
  - command palette
  - settings modal
  - 42-theme catalog
  - shell integration
  - clipboard policy
  - desktop notifications
  - Kitty graphics
  - remote WebSocket PTY support
  - headless screenshot modes
- TOML workflow manifests loaded into the command palette.
- Always-visible top chrome bar in normal and quick windows.
- In-window fullscreen command button and titlebar double-click toggle.
- ASCII-safe Linux icon fallbacks to avoid missing SF Symbol glyphs.
- UI/UX design plan in `docs/ui-ux-design.md`.
- Linux desktop integration:
  - generated prompt icon set
  - `com.rupeshkafle.Prompt.desktop` application entry
  - user/system install script
  - default-terminal status/apply/revert helper
- Linux packaging and signed release automation:
  - RPM spec
  - DEB builder
  - AppImage builder
  - GitHub Release workflow
  - Sigstore blob signing
  - build provenance attestation
  - release policy in `RELEASING.md`

### Changed

- Package namespace changed from `bterm` to `prompt`.
- Product, config path, version string, branding, and docs changed to Prompt.
- Tests updated to pass under Prompt naming.
- Removed the temporary vendored `ui.terminal` stub approach in favor of official Blood packages.

### Known limitations

- Fedora `.rpm`, AppImage, signed release automation, and documentation site are not complete.
- Workflows are sent as text and do not yet support per-step cwd/env/stdin/timeout/retry or confirmation.
