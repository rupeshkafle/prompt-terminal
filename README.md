<div align="center">
  <img src="assets/logo.svg" alt="Prompt logo" width="96" height="96" />
  <h1>Prompt</h1>
  <p><strong>A Warp-inspired terminal, built with Blood.</strong></p>
  <p>
    <a href="https://github.com/rupeshkafle/prompt-terminal/actions/workflows/ci.yml">
      <img src="https://img.shields.io/github/actions/workflow/status/rupeshkafle/prompt-terminal/ci.yml?branch=main&style=for-the-badge&logo=githubactions&logoColor=white" alt="CI status" />
    </a>
    <img src="https://img.shields.io/badge/license-MIT-green?style=for-the-badge" alt="MIT License" />
    <img src="https://img.shields.io/badge/platform-Linux%20%7C%20Fedora-orange?style=for-the-badge&logo=linux&logoColor=white" alt="Linux and Fedora" />
    <img src="https://img.shields.io/badge/Blood-0.0.28-informational?style=for-the-badge&labelColor=111&color=00A67E" alt="Blood 0.0.28" />
    <img src="https://img.shields.io/badge/status-prototype-orange?style=for-the-badge" alt="Prototype status" />
  </p>
  <p>
    <img src="https://img.shields.io/badge/UI-Wayland%20%7C%20X11%20fallback-blue?style=flat-square" alt="Wayland and X11" />
    <img src="https://img.shields.io/badge/PTY-real%20shell-2ea44f?style=flat-square" alt="Real PTY" />
    <img src="https://img.shields.io/badge/GPU-wgpu--native%20Vulkan-6f42c1?style=flat-square" alt="wgpu Vulkan" />
    <img src="https://img.shields.io/badge/VT-xterm%20%2F%20VT500%20work%20in%20progress-e67e22?style=flat-square" alt="Terminal emulation progress" />
  </p>
</div>

Prompt is an experimental native Linux terminal written in the Blood programming language. It is inspired by the feel of modern terminal products: real shell sessions, fast rendering, a focused pane workflow, and a path toward command palette, themes, panes, tabs, shell integration, and plugin-style workflows.

This repository is the **Phase 1 implementation**: a native window that launches a shell through a PTY and renders it through the vendored `ui.terminal` pane stack. It is intentionally honest about maturity. The project is a public prototype, not a production-ready replacement for GNOME Terminal, Konsole, Kitty, WezTerm, or Warp.

## Feature map

| Area | Status | Notes |
|---|---:|---|
| Real PTY | Implemented | Uses `pty` package and `ui.terminal.LocalSession` |
| Terminal pane rendering | Implemented | Uses `ui.terminal.PaneState` and `vt` |
| Native Fedora/Linux window | Implemented locally | Requires Wayland/XCB/xkbcommon/Freetype/HarfBuzz/Fontconfig dev packages and wgpu-native |
| Resize and input routing | Implemented | Keyboard, mouse, paste, copy, bell, title |
| TOML config + CLI flags | Initial | `~/.config/prompt/config.toml`, `--theme`, `--cols`, `--rows`, `--scrollback`, `-- command` |
| Light/dark themes | Initial | Built-in dark/light; custom theme catalog planned |
| Tabs | Roadmap | Planned next |
| Split panes | Roadmap | Planned after tabs |
| Command palette | Roadmap | `fuzzy` dependency is available |
| Plugin/workflow manifests | Roadmap | Design in docs/plugins.md |
| Shell integration | Roadmap | OSC 7/9;9 and prompt-aware blocks later |
| Packaging (.rpm/AppImage) | Roadmap | CI first, then packages |

## Install system dependencies

### Fedora

```sh
sudo dnf install clang wayland-devel libxkbcommon-devel libxcb-devel \
  freetype-devel harfbuzz-devel fontconfig-devel dbus-devel \
  mesa-vulkan-drivers vulkan-tools
```

### Ubuntu/Debian reference

```sh
sudo apt-get update
sudo apt-get install -y clang libwayland-dev libxkbcommon-dev libxcb1-dev \
  libxcb-randr0-dev libfreetype-dev libharfbuzz-dev libfontconfig-dev \
  libdbus-1-dev pkg-config
```

## Install wgpu-native v29

Build from a normal system install can use `/usr/local` if you place the headers and library there:

```sh
curl -LO https://github.com/gfx-rs/wgpu-native/releases/download/v29.0.1.1/wgpu-linux-x86_64-release.zip
sudo unzip -d /usr/local wgpu-linux-x86_64-release.zip
sudo ldconfig
```

If installed elsewhere, export:

```sh
export WGPU_NATIVE_PREFIX=/path/to/wgpu-native
```

The helper `scripts/wgpu-clang` injects `-I`, `-L`, and `-Wl,-rpath` into the Clang calls used by Blood's package build.

## Clone and build

```sh
git clone https://github.com/rupeshkafle/prompt-terminal.git
cd prompt-terminal
blood check
blood test
BLOOD_CC="$PWD/scripts/wgpu-clang" blood build -o target/prompt
./target/prompt
```

Run an explicit shell:

```sh
./target/prompt -- zsh -l
./target/prompt -- bash --login
```

## Configuration

Default config path:

```text
~/.config/prompt/config.toml
```

Example:

```toml
shell = "/bin/zsh"
theme = "dark"
cols = 100
rows = 30
scrollback = 10000
```

Supported current config keys:

- `shell`: shell command to run
- `theme`: `"dark"` or `"light"`
- `dark`: boolean alias for theme
- `cols`: initial column count
- `rows`: initial row count
- `scrollback`: scrollback line cap

CLI overrides config:

```sh
prompt --theme light --cols 110 --rows 35
prompt -- zsh -l
```

## Architecture

```text
main.blood
  -> config + CLI parsing
  -> native Window + Scene
  -> local PTY session
  -> ui.terminal PaneState
  -> vt escape parser + screen model
  -> render + input loop
```

Vendored package:

```text
vendor/ui.terminal/
```

Why it is vendored:

- The development machine hit Blood package sandbox restrictions while compiling external package C sources.
- `ui.terminal` is copied into the workspace so the Kitty transfer FFI can be replaced with a minimal stub for Phase 1.
- Prompt currently uses `PaneState.feed(...)` and does not use local Kitty graphics transfers, so the stub is safe for the initial shell path.

## Roadmap

- [x] Phase 1: PTY, terminal pane, resize, input, basic config, build/test pipeline
- [ ] Phase 2: tabs and split panes with stable focus and keyboard commands
- [ ] Phase 3: command palette and workflow/plugin manifest loader
- [ ] Phase 4: TOML theme catalog, appearance settings, color customization
- [ ] Phase 5: shell integration, blocks, command history, search
- [ ] Phase 6: Fedora packaging, AppImage, release automation

## Development

```sh
blood check
blood test
blood build -o target/prompt
./target/prompt -- --help
```

Useful Blood commands:

```sh
blood map --sig 'ui.terminal.*'
blood map --sig 'pty.*'
blood map --sig 'vt.*'
```

## Troubleshooting

`failed to open window`

- Install Wayland/XCB/xkbcommon/Freetype/HarfBuzz/Fontconfig development packages.
- Install wgpu-native v29 and point `WGPU_NATIVE_PREFIX` at it, or place it in `/usr/local`.
- Run the build with `BLOOD_CC="$PWD/scripts/wgpu-clang"`.

`built without Wayland/XCB/xkbcommon headers`

- The build succeeded in headless mode because native UI dev headers were missing.
- Install the Linux native dependencies above and rebuild.

`native link refused external package ... outside package root`

- This is a Blood package sandbox issue caused by compiler headers outside package/system roots.
- Install system Clang and system development headers, or use a container/workspace build environment where compiler headers are in supported roots.

## Contributing

Issues and pull requests are welcome. For Phase 1, focus changes on:

- stable PTY loop and shell resize
- tabs and splits
- command palette
- theme configuration
- plugin/workflow manifest design

See `CONTRIBUTING.md`.

## Security

Prompt is a prototype. Do not use it for production security-sensitive work yet. See `SECURITY.md`.

## License

MIT. See `LICENSE`.

`vendor/ui.terminal` is derived from the official Blood `ui.terminal` package, also MIT licensed. See `VENDOR.md`.

## Acknowledgments

- Blood team for the language, `ui`, `ui.terminal`, `vt`, `pty`, `tui`, and `fuzzy` packages.
- Warp for the modern terminal UX direction.
- The wgpu-native project for the portable GPU path.
