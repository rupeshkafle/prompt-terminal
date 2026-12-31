# Workflow manifest design

Prompt loads simple TOML workflow manifests into the command palette.

## Locations

Linux/macOS:

```text
$XDG_CONFIG_HOME/prompt/workflows/*.toml
~/.config/prompt/workflows/*.toml
```

Example:

```sh
mkdir -p ~/.config/prompt/workflows
cp examples/workflows/git-sync.toml ~/.config/prompt/workflows/
```

## Manifest shape

```toml
name = "Git Sync"
description = "Fetch, rebase, and push the current branch"
commands = [
  "git fetch --prune",
  "git pull --rebase",
  "git push -u origin HEAD",
]
```

Rules:

- `name` is required and appears as the palette title.
- `description` is required and appears as the palette shortcut/detail field.
- `commands` is a non-empty array of single-line strings.
- Unknown top-level keys are ignored.
- Control characters and bidirectional override characters are rejected.
- Maximum workflow count: 256.
- Maximum commands per workflow: 32.
- Maximum command length: 4,096 bytes.

## Palette behavior

Workflows are appended to command palette entries with category `Workflow`.
Selecting a workflow sends each command to the focused pane, followed by a newline.

## Roadmap

- [x] TOML manifest parser and validation
- [x] Command palette integration
- [x] Safe command text filtering
- [ ] Per-step cwd, env, stdin, timeout, retry
- [ ] Keybinding registration
- [ ] Workflow variable substitution
- [ ] Confirmation before destructive workflows
- [ ] Import/export from GitHub gists/repos
- [ ] Signed or checksum-pinned remote bundles
