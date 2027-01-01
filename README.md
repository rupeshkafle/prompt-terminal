<div align="center">
  <img src="assets/logo.svg" alt="Prompt logo" width="96" height="96" />
  <h1>Prompt</h1>
  <p><strong>A Warp-inspired native terminal, built with Blood.</strong></p>
  <p>
    <a href="https://github.com/rupeshkafle/prompt-terminal/actions/workflows/ci.yml">
      <img src="https://img.shields.io/github/actions/workflow/status/rupeshkafle/prompt-terminal/ci.yml?branch=main&style=for-the-badge&logo=githubactions&logoColor=white" alt="CI status" />
    </a>
    <img src="https://img.shields.io/badge/license-MIT-green?style=for-the-badge" alt="MIT License" />
    <img src="https://img.shields.io/badge/platform-Linux%20%7C%20Fedora-orange?style=for-the-badge&logo=linux&logoColor=white" alt="Linux and Fedora" />
    <img src="https://img.shields.io/badge/Blood-0.0.28-informational?style=for-the-badge&labelColor=111&color=00A67E" alt="Blood 0.0.28" />
    <img src="https://img.shields.io/badge/tests-178%2F178-brightgreen?style=for-the-badge" alt="178 of 178 tests pass" />
  </p>
  <p>
    <img src="https://img.shields.io/badge/UI-Wayland%20%7C%20X11%20fallback-blue?style=flat-square" alt="Wayland and X11" />
    <img src="https://img.shields.io/badge/PTY-real%20shell-2ea44f?style=flat-square" alt="Real PTY" />
    <img src="https://img.shields.io/badge/tabs%20%7C%20splits-interactive-6f42c1?style=flat-square" alt="Tabs and splits" />
    <img src="https://img.shields.io/badge/command%20palette-included-e67e22?style=flat-square" alt="Command palette" />
    <img src="https://img.shields.io/badge/themes-42-007ec6?style=flat-square" alt="42 themes" />
    <img src="https://img.shields.io/badge/shell%20integration-OSC%207%20%2F%209%3B9%20%2F%20133-8b5cf6?style=flat-square" alt="Shell integration" />
  </p>
</div>

Prompt is a native Linux terminal prototype written in [Blood](https://github.com/blood-lang/blood). It brings the modern terminal workflow to Fedora: real PTY sessions, tabs, resizable split panes, a command palette, a settings modal, rich themes, shell integration, accessibility, and desktop-native controls.

The UI is based on the official Blood `bterm` reference application and adapted to Prompt's package name, configuration namespace, branding, and release workflow. Prompt is still a prototype: use it for development, terminal research, and feature validation. For security-critical production use, prefer a mature terminal until the remaining roadmap phases are complete.

## Screenshots

<table>
  <tr>
    <th>Terminal demo</th>
    <th>Settings</th>
  </tr>
  <tr>
    <td><img src="assets/screenshots/terminal.png" alt="Prompt terminal demo" width="420" /></td>
    <td><img src="assets/screenshots/settings.png" alt="Prompt settings" width="420" /></td>
  </tr>
  <tr>
    <th>Command palette</th>
    <th>Split panes</th>
  </tr>
  <tr>
    <td><img src="assets/screenshots/palette.png" alt="Prompt command palette" width="420" /></td>
    <td><img src="assets/screenshots/splits.png" alt="Prompt split panes" width="420" /></td>
  </tr>
</table>

## UI controls

Prompt uses the native window frame provided by the compositor (GNOME/KDE title
bar with close, minimize, maximize, drag-to-move and edge-resize) plus a
visible in-app chrome bar containing the tab/title area and a compact action
capsule:

- `+` — New Tab
- `⌘` — Command Menu

Window controls (minimize, maximize, close) come from the native titlebar on
Windows and macOS. On Linux Prompt draws its own client-side titlebar (the
compositor frame is disabled): the bar adds Settings plus minimize, maximize and
close buttons, drags the window from empty bar space, double-click maximizes,
and the outer 5pt edges resize. Fullscreen stays available from the command
menu, keyboard, and double-clicking the in-app bar on non-Linux hosts.

On KDE Wayland the server-side frame is requested directly. GNOME's Wayland
compositor does not implement `zxdg_decoration_manager_v1`, so when XWayland
is available Prompt opens the window through X11 and GNOME draws the native
frame and resize borders; shells launched inside Prompt still receive the
original `WAYLAND_DISPLAY` value. On a Wayland-only session without XWayland
Prompt falls back to the plain Wayland surface (no compositor decoration).

Double-click the in-app titlebar/tab bar to toggle fullscreen; double-clicking
the native title bar maximizes via the compositor.

At window widths below 520 pt, the capsule collapses to the command menu. Settings, tabs, splits, themes, find, clipboard actions, and workflow commands live in the command menu.

On Linux the action glyphs use upstream bterm's Unicode symbol fallbacks (`+ ⌘ ⚙ × ⤢ ‹ › …`), which render with the standard text fonts; on macOS/Windows the real SF Symbols atlas is used. See `docs/ui-ux-design.md` for the full UI/UX plan.

On macOS the system menu bar can carry native application/window actions; Prompt also keeps the same in-window command menu and titlebar actions.

Native XDG maximize/minimize is not exposed through Blood's public window API yet — those buttons work through the compositor's own title bar. The in-app fullscreen control is the reliable cross-backend behavior.

## Features

| Area | Status | What Prompt does today |
|---|---:|---|
| Real shell | Implemented | PTY-backed login shell or explicit `--cmd` |
| Tabs | Implemented | New/close/select/move, stable tab identifiers |
| Split panes | Implemented | Right/down splits, focus, resize, equalize, zoom |
| Window chrome | Implemented | Unified titlebar, tab bar, borders, controls, toasts, confirm dialogs |
| Command palette | Implemented | Fuzzy-filterable commands, theme actions, keyboard navigation |
| Settings modal | Implemented | Appearance, typography, terminal, behavior, keybindings |
| Themes | Implemented | 42 built-in themes plus Blood Light/Dark overrides |
| Configuration | Implemented | TOML, comment-preserving writes, external hot-reload |
| Ghostty import | Implemented | Imports core Ghostty keys, theme, font, opacity, padding, scrollback, keybindings |
| Shell integration | Implemented | Zsh/Bash/Fish hooks, `OSC 133`, `OSC 7`, `OSC 9;9`, prompt jumping |
| Command blocks | Implemented | OSC 133 block reconstruction; palette Blocks section lists recent commands with exit status to copy output or command |
| Clipboard | Implemented | Copy, paste, configurable terminal clipboard-write policy |
| Notifications | Implemented | `OSC 9`, `OSC 777`, `OSC 99` desktop notification bridge |
| Kitty graphics | Implemented | GPU media sync, Kitty image transfer path |
| Accessibility | Implemented | Scene rebuild, polite overlay announcements |
| Remote PTY bridge | Implemented | `--ws`, auth env, insecure/private-IP flags |
| Headless capture | Implemented | `--demo --headless-mode --screenshot` PNG output |
| Custom workflows | Implemented | TOML manifests in `~/.config/prompt/workflows/*.toml`, palette-run commands |
| RPM / DEB / AppImage releases | Implemented | Tagged GitHub releases build and publish signed Linux packages |
| Full macOS/Windows polish | Partial | Multi-platform code paths exist; Linux/Fedora is primary |

## Quick start on Fedora

### Install native build dependencies

```sh
sudo dnf install clang wayland-devel libxkbcommon-devel libxcb-devel \
  freetype-devel harfbuzz-devel fontconfig-devel dbus-devel \
  mesa-vulkan-drivers vulkan-tools
```

### Install Blood

```sh
curl -fsSL https://blood-lang.org/install.sh | sh
```

If Blood was installed before, make sure the toolchain used by `blood` is 0.0.28:

```sh
blood --version
```

### Install wgpu-native v29

Prompt uses wgpu-native for the native window path:

```sh
curl -LO https://github.com/gfx-rs/wgpu-native/releases/download/v29.0.1.1/wgpu-linux-x86_64-release.zip
sudo unzip -d /usr/local wgpu-linux-x86_64-release.zip
sudo ldconfig
```

If you installed wgpu somewhere else:

```sh
export WGPU_NATIVE_PREFIX=/path/to/wgpu-native
```

### Build and run

```sh
git clone https://github.com/rupeshkafle/prompt-terminal.git
cd prompt-terminal
blood check
blood test
BLOOD_CC="$PWD/scripts/wgpu-clang" blood build -o target/prompt
./target/prompt
```

### Install to PATH

```sh
mkdir -p "$HOME/.local/bin"
install -m755 target/prompt "$HOME/.local/bin/prompt"
```

Make sure `~/.local/bin` is in `PATH`, then run:

```sh
prompt
```

### Install as a desktop app

This installs the app icon, GNOME application entry, and icon cache entries:

```sh
scripts/install-linux.sh
```

After that, Prompt should appear in GNOME app search. If GNOME Shell does not refresh immediately, log out and back in.

### Use Prompt as the default terminal

Check the detected OS, desktop session, and current terminal:

```sh
scripts/set-default-terminal.sh --status
```

Apply Prompt as the user's default terminal:

```sh
scripts/set-default-terminal.sh --apply
```

Restore the previous default:

```sh
scripts/set-default-terminal.sh --revert
```

The script detects:

- OS from `/etc/os-release`
- desktop session from `XDG_CURRENT_DESKTOP`
- display server from `WAYLAND_DISPLAY` / `DISPLAY`
- MIME default for `x-scheme-handler/terminal`
- GNOME default terminal GSettings when present

## CLI

```text
prompt [OPTIONS]

  --demo                Show static ANSI/Unicode/vector showcase
  --ws <url>            Attach to a remote /api/pty WebSocket URL
  --auth-env <var>      Read Authorization header value from env var for --ws
  --allow-insecure      Allow cleartext ws:// and http:// resize with --ws
  --allow-private-ips   Allow loopback/private IP addresses with --ws
  --cmd <command>       Run a shell command instead of the login shell
  --dir <path>          Start the shell in a working directory
  --config <path>       Use a TOML config path
  --light / --dark      Override theme with Blood Light or Blood Dark
  --cols <n> / --rows <n>
                        Target grid size
  --screenshot <path>   Render one headless 2x PNG
  --headless-mode <m>   terminal, settings, palette, or splits
  -V, --version         Print version and exit
  -h, --help            Print help
```

Examples:

```sh
prompt --dir ~/code
prompt --cmd "nvim ."
prompt --demo
prompt --demo --headless-mode splits --screenshot /tmp/prompt-splits.png
```

## Configuration

Default path:

```text
~/.config/prompt/config.toml
```

Example:

```toml
theme = "Blood Dark"
font_family = "JetBrainsMono Nerd Font"
font_size = 13.0
line_height = 1.0
cell_width = 1.0
padding_x = 8.0
padding_y = 6.0
background_opacity = 1.0
glass = false
unfocused_split_opacity = 0.85
scrollback_lines = 10000
shell_integration = true
confirm_close = true
copy_on_select = false
clipboard_write = "allow"
bell_visual = true
bell_haptic = true
cursor_blink = true
quick_terminal_hotkey = ""

[keys]
super + shift + s = "toggle_command_palette"
super + t = "new_tab"
super + d = "new_split:right"
super + shift + enter = "toggle_quick_terminal"
```

Supported key names include:

- `theme`
- `font_family`
- `font_size`
- `line_height`
- `cell_width`
- `font_features`
- `padding_x`
- `padding_y`
- `background_opacity`
- `glass`
- `unfocused_split_opacity`
- `option_as_alt`
- `scrollback_lines`
- `shell_integration`
- `confirm_close`
- `copy_on_select`
- `clipboard_write`
- `bell_visual`
- `bell_haptic`
- `cursor_blink`
- `quick_terminal_hotkey`
- `keys`

## Custom workflows

Prompt loads workflow manifests from:

```text
~/.config/prompt/workflows/*.toml
```

or, if `XDG_CONFIG_HOME` is set:

```text
$XDG_CONFIG_HOME/prompt/workflows/*.toml
```

Example:

```sh
mkdir -p ~/.config/prompt/workflows
cp examples/workflows/git-sync.toml ~/.config/prompt/workflows/
```

Then open the command palette with `Ctrl+Shift+S` and select `Git Sync`.

Manifest format:

```toml
name = "Git Sync"
description = "Fetch, rebase, and push the current branch"
commands = [
  "git fetch --prune",
  "git pull --rebase",
  "git push -u origin HEAD",
]
```

Each command is sent to the focused pane followed by a newline. Commands must be single-line and free of control characters.

## Keyboard shortcuts

Default shortcuts follow the modern terminal pattern. macOS uses `Cmd`, Linux/Windows use `Ctrl`.

| Action | macOS | Linux/Windows |
|---|---|---|
| New tab | `Cmd+T` | `Ctrl+Shift+T` |
| Next tab | `Ctrl+Tab` | `Ctrl+Tab` |
| Previous tab | `Ctrl+Shift+Tab` | `Ctrl+Shift+Tab` |
| Close tab | `Cmd+W` | `Ctrl+Shift+W` |
| Split right | `Cmd+D` | `Ctrl+Shift+D` |
| Split down | `Cmd+Shift+D` | `Ctrl+Alt+D` |
| Focus pane | `Opt+Arrow` | `Alt+Arrow` |
| Close pane | `Cmd+Shift+W` | `Ctrl+Shift+F4` |
| Toggle split zoom | `Cmd+Enter` | `Ctrl+Shift+Enter` |
| Copy | `Cmd+C` | `Ctrl+Shift+C` |
| Paste | `Cmd+V` | `Ctrl+Shift+V` |
| Find | `Cmd+F` | `Ctrl+Shift+F` |
| Jump to previous prompt | `Cmd+Up` | `Ctrl+Shift+Up` |
| Jump to next prompt | `Cmd+Down` | `Ctrl+Shift+Down` |
| Font increase/decrease/reset | `Cmd+/-/0` | `Ctrl+Shift+Plus/Minus/0` |
| Settings | `Cmd+,` | `Ctrl+,` |

Prompt can also remap actions through the `keys` TOML table.

## Architecture

```text
args.blood       CLI parsing
config.blood     TOML schema, Ghostty import, comment-preserving edits
config_io.blood  filesystem persistence, atomic writes, hot reload
themes.blood     built-in theme catalog
layout.blood     tabs, split tree, pane focus, zoom, resize math
keymap.blood     key chord parsing, platform defaults, palette command source
workflow.blood   TOML workflow manifests and palette integration
chrome.blood     tab bar, pane chrome, palette, settings, confirm dialogs
transport.blood  local PTY and remote WebSocket transport
worker.blood     multiplexed PTY worker
inspector.blood  terminal inspector snapshots
notif.blood      desktop notification bridge
redact.blood     secret/auth redaction and formatting
main.blood       app host, event loop, rendering, desktop actions
```

## Tests

```sh
blood check
blood test
```

Current local result:

```text
listed=0 picked=167 executed=167 passed=167 failed=0 skipped=0 refused=0
```

## Releases

Pushing a tag like `v0.1.0` runs `.github/workflows/release.yml`.

The release job builds the native binary, then creates:

- `prompt-terminal-<version>-1.<dist>.x86_64.rpm`
- `prompt-terminal_<version>_amd64.deb`
- `prompt-<version>-x86_64.AppImage`
- `SHA256SUMS`
- one `.sig` Sigstore bundle per binary artifact

See `RELEASING.md` for the signing and verification policy.

## Development loop

```sh
blood check
blood test
BLOOD_CC="$PWD/scripts/wgpu-clang" blood build -o target/prompt
./target/prompt --demo
./target/prompt --demo --headless-mode palette --screenshot /tmp/palette.png
```

For a live fork check:

```sh
git push origin main
gh run list --limit 5
gh run watch
```

## Roadmap

- [x] Real PTY terminal window
- [x] Professional chrome: titlebar, tab bar, borders, controls
- [x] Tabs
- [x] Split panes
- [x] Command palette
- [x] Settings modal
- [x] Theme catalog
- [x] Configuration hot reload
- [x] Shell integration
- [x] Clipboard and notifications
- [x] Titlebar double-click fullscreen
- [x] In-window fullscreen toggle
- [x] Remote PTY WebSocket bridge
- [x] CI: check, test, native build, CLI smoke
- [x] Custom workflow/plugin manifest loader
- [x] Fedora desktop integration: icon, app search entry, default-terminal switch
- [x] Fedora `.rpm` package workflow
- [x] Debian `.deb` package workflow
- [x] AppImage workflow
- [x] AppStream metadata for app-center discoverability
- [x] Signed release policy
- [x] GitHub Release upload automation
- [ ] End-user documentation site

## Security

Prompt is not a hardened security boundary. It runs real shells, can access clipboard, open URLs, reveal files, and send notifications. Treat remote WebSocket endpoints and untrusted terminal output carefully. See `SECURITY.md`.

## Contributing

See `CONTRIBUTING.md`. Preferred first PRs:

- workflow manifest loader
- Fedora packaging
- screenshot tests for palette/settings/splits
- accessibility labels for all chrome controls

## License and attribution

Prompt is MIT licensed. See `LICENSE`.

Prompt is derived from and heavily inspired by the official Blood `bterm` reference application, which is MIT licensed by Anomaly. See `LICENSES/BLOOD-MIT.txt` and `docs/attribution.md`.

Blood packages used by Prompt:

- `ui`
- `ui.terminal`
- `ui.desktop`
- `ui.tokens`
- `motion`
- `vt`
- `pty`
- `http`
- `tls`
- `log`
- `toml`
