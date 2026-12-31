# Plugin/workflow design draft

Prompt aims for a small, manifest-first workflow system inspired by terminal snippets and Warp workflows.

## Principles

- Plugins are declarative first, executable second.
- Manifests describe command, arguments, description, tags, and optional keybinding.
- Running a plugin should not require shell injection.
- Secrets and environment variables stay in user config/keychain, not repositories.

## Candidate manifest shape

```json
{
  "name": "git-sync",
  "description": "Fetch, rebase, and push current branch",
  "tags": ["git", "daily"],
  "commands": [
    { "cmd": "git", "args": ["fetch", "--prune"] },
    { "cmd": "git", "args": ["pull", "--rebase"] },
    { "cmd": "git", "args": ["push", "-u", "origin", "HEAD"] }
  ]
}
```

## Future API sketch

```text
prompt/plugins/*.json
prompt/plugins/*.toml
```

Load rules:

- reject unknown top-level keys
- reject empty command arrays
- allow optional per-step cwd, env, stdin text, timeout, retry
- show palette confirmation before destructive commands such as `push --force`

## Roadmap

- [ ] Manifest parser and validation
- [ ] Command palette integration
- [ ] Keybinding registration
- [ ] Workflow variable substitution
- [ ] Import/export from GitHub gists/repos
- [ ] Signed or checksum-pinned remote bundles
