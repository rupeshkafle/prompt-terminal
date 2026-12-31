# Prompt

Prompt is a Warp-inspired terminal prototype written in the [Blood](https://github.com/anomalyco/blood) programming language.

This repository targets Phase 1: a real PTY-backed terminal pane with local shell execution, terminal emulation, resize/input routing, copy/paste/bell/title handling, basic configuration, and themed rendering through the `ui.terminal` package.

## Current status

- Blood project: `prompt`
- Verified: `blood check`, `blood test`, `blood build`
- Built binary: `target/prompt`
- Not yet implemented in this checkout: tabs, splits, command palette, full theme catalog, plugin/workflow host
- The local binary currently fails to open a window when built without Wayland/XCB/xkbcommon headers.

## Features planned for the terminal

- PTY session per pane
- VT500/xterm emulation through `vt`
- Tabs and split panes
- Command palette
- TOML themes and customization
- Shell integration
- Clipboard copy/paste and selection
- Search and scrollback
- Plugin/workflow loading from public GitHub-defined manifests
- Linux/Fedora packaging

## Layout

```text
main.blood          Phase 1 app entry, session loop, config parsing
vendor/ui.terminal/ Vendored `ui.terminal` with a local Kitty transfer FFI stub
scripts/            Build/link helpers for this machine
config/             Example configuration, added in Phase 1 polish
```

## Dependencies

- Blood 0.0.28 or newer
- Clang 19+
- Fedora Wayland/XCB/xkbcommon development headers for native window building
- Vulkan/Wayland/X11 runtime dependencies for the native UI

For this machine, the build was verified with a user-local LLVM/Fedora sysroot through `bwrap`.

## Build

Standard build:

```sh
blood check
blood test
blood build -o target/prompt
```

Sandboxed local build used during development:

```sh
bwrap \
  --dev-bind / / \
  --tmpfs /usr/local/lib \
  --dir /usr/local/lib/gcc \
  --bind /home/rupesh/.local/opt/LLVM-23.1.8-Linux-X64/lib/clang /usr/local/lib/clang \
  --overlay-src /home/rupesh/.local/opt/fedora-sysroot/usr/lib64 \
  --overlay-src /usr/lib64 \
  --overlay /home/rupesh/.hermes/cache/scratch/prompt-overlay/usr64-upper \
  /home/rupesh/.hermes/cache/scratch/prompt-overlay/usr64-work \
  /usr/lib64 \
  --bind /home/rupesh/.local/opt/fedora-sysroot/usr/include /usr/include \
  --bind /home/rupesh/.local/opt/fedora-sysroot/usr/lib/gcc/x86_64-redhat-linux/16/include /usr/local/lib/gcc/include \
  --bind /home/rupesh/.hermes/cache/scratch/prompt-llvm-bin /home/rupesh/.local/opt/LLVM-23.1.8-Linux-X64/bin \
  /bin/sh -c 'set -e; export BLOOD_TOOLCHAIN=0.0.28 BLOOD_PKG_CACHE=/home/rupesh/.hermes/cache/scratch/blood-prompt-pkgs BLOOD_CC=/home/rupesh/Projects/prompt/scripts/clang-usr-resource.sh PATH=/home/rupesh/.local/bin:/usr/bin:/bin; blood build -o target/prompt'
```

## License

Project code: MIT. See `LICENSE`.

`vendor/ui.terminal` is derived from the official Blood `ui.terminal` package under MIT. See `VENDOR.md`.
