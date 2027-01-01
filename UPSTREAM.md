# Prompt is a fork of bterm

Prompt is an official-style downstream fork of **bterm**, the reference
terminal application in the [Blood language repository](https://github.com/anomalyco/blood)
(`apps/bterm`), MIT © Anomaly. We track upstream releases as the application
base and keep Prompt's additions as a small patch series on top, instead of
maintaining a hand-merged copy.

## Layout

- `*.blood` at the repository root: upstream bterm sources, imported verbatim
  except for a mechanical rename (`bterm` → `prompt`, display name
  `Blood Terminal` → `Prompt`, package author fields). See `UPSTREAM` for the
  exact tag and commit the current sources came from.
- `patches/`: Prompt's feature commits on top of the upstream import
  (`git format-patch` series).
- Everything else (packaging/, scripts/install + release helpers, assets,
  docs, CI) is Prompt-owned and has no upstream counterpart.

Attribution and license texts: `LICENSES/BLOOD-MIT.txt`, `docs/attribution.md`.

## Upgrading to a new Blood release

```sh
scripts/sync-upstream.sh v0.0.30            # overwrite *.blood with renamed upstream, update UPSTREAM
git add -A && git commit -m "upstream: import bterm v0.0.30"
git am -3 patches/*.patch                   # re-apply Prompt features; resolve conflicts by hand
# after resolving:
git add -A && git -c ... am --continue
rm patches/*.patch
git format-patch <upstream-import-commit>..HEAD -o patches/   # refresh the series
```

Then rebuild with the matching toolchain (`BLOOD_TOOLCHAIN=<version>`), run
`blood check`, `blood test`, and `blood build`. CI pins the toolchain in
`.github/workflows/ci.yml` and `release.yml`; bump both together with the
`UPSTREAM` file.

## Current patch series

1. `0001-features-…`: window fullscreen toggle (backend fullscreen, chrome
   `⤢` action button, titlebar/tab-bar double-click), workflow manifests
   (`workflow.blood`, `examples/workflows/`, docs), chrome bar height fix,
   package manifest grants/callbacks.
2. Follow-up fixes as separate commits (icon fallback table, CI pins).

## Why not just run bterm?

Prompt is a distinct product: name, identity, icon, config path, desktop
integration (`com.rupeshkafle.Prompt.*`), packaging (RPM/DEB/AppImage), and
signed releases. Fork-and-patch keeps those without reimplementing a terminal
emulator: upstream keeps fixing the hard parts (PTY handling, Wayland/X11
window hosts, font/text stack) and we inherit every fix by re-applying our
small series.
