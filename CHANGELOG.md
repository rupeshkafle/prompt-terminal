# Changelog

All notable changes to Prompt are documented here.

## Unreleased

### Added

- Phase 1 native terminal prototype written in Blood.
- Local PTY session launch and shell rendering through `ui.terminal`.
- CLI options: `--help`, `--version`, `--theme`, `--cols`, `--rows`, `--scrollback`, and `-- command args`.
- TOML config loading from `~/.config/prompt/config.toml`.
- CI workflow for Linux build/test.
- Project documentation: README, CONTRIBUTING, SECURITY, VENDOR.

### Changed

- Vendored `ui.terminal` with a local Kitty transfer FFI stub for sandboxed builds.

### Known limitations

- Tabs, splits, command palette, plugin manifest loading, full theming, shell integration, and packaging are not complete.
