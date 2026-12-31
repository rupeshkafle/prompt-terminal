# Contributing

Thanks for helping build Prompt.

## Ground rules

- Keep changes scoped and reviewable.
- Prefer Blood package features over new vendored code.
- Keep Phase 1 behavior honest: Prompt is a prototype, not a production terminal.
- Add regression tests for parser, config, routing, or terminal behavior changes.
- Do not add remote telemetry or network calls without an explicit issue and opt-in design.

## Development setup

Install Blood:

```sh
curl -fsSL https://blood-lang.org/install.sh | sh
```

Install Linux native dependencies. See `README.md`.

Verify:

```sh
blood check
blood test
BLOOD_CC="$PWD/scripts/wgpu-clang" blood build -o target/prompt
./target/prompt
```

## Pull request checklist

- [ ] `blood check` passes
- [ ] `blood test` passes
- [ ] `BLOOD_CC="$PWD/scripts/wgpu-clang" blood build -o target/prompt` passes
- [ ] README feature table updated when status changes
- [ ] Roadmap checkbox updated when a phase is complete
- [ ] Security and privacy implications noted for PTY, clipboard, or plugin changes

## Feature request format

Use GitHub issues and include:

1. Target workflow.
2. Warp feature being inspired from, if relevant.
3. Whether it is core terminal behavior, UI, plugin API, or packaging.
4. Risk/privacy implications.
