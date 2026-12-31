# Security Policy

Prompt is an experimental prototype. It is not a security boundary.

## Reporting vulnerabilities

Report security issues privately through GitHub Security Advisories:

https://github.com/rupeshkafle/prompt-terminal/security/advisories/new

Please do not open a public issue for a vulnerability.

## Current trust model

- The app runs local shell commands in a user-owned PTY.
- Clipboard read/write uses the desktop platform layer.
- Plugin/workflow loading is not implemented yet; when it is added, manifests must be treated as executable configuration.
- OSC-based terminal features can trigger copy/link/bell behavior. Treat untrusted terminal output as hostile.
- Vendored `ui.terminal` includes a stub for local Kitty graphics transfers to avoid the unsafe local file/temp/shm transfer path in Phase 1.

## Non-goals

Prompt does not currently aim to be a hardened terminal for untrusted remote hosts.
