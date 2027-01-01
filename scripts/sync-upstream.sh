#!/usr/bin/env bash
# Fork workflow: import the upstream bterm application sources from the Blood
# monorepo (anomalyco/blood), renamed to the Prompt product conventions, and
# record the exact upstream ref. Prompt's own features are re-applied on top
# via the patch series in patches/ (see UPSTREAM.md).
#
# usage: scripts/sync-upstream.sh <blood-tag>            # e.g. v0.0.29
set -euo pipefail

TAG="${1:?usage: sync-upstream.sh <blood-tag>}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
CACHE="${PROMPT_UPSTREAM_CACHE:-$HOME/.cache/prompt-upstream/blood.git}"
URL="https://github.com/anomalyco/blood"

if [ ! -d "$CACHE" ]; then
  git clone --bare --filter=blob:none "$URL" "$CACHE"
fi
git -C "$CACHE" fetch --force origin "refs/tags/$TAG:refs/tags/$TAG"
SHA="$(git -C "$CACHE" rev-parse "refs/tags/$TAG^{commit}")"

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
git -C "$CACHE" archive "$TAG" apps/bterm | tar -x -C "$TMP"
SRC="$TMP/apps/bterm"

cd "$ROOT"
imported=0
for f in "$SRC"/*.blood; do
  base="$(basename "$f")"
  # Product rename: identifiers/strings `bterm` -> `prompt`, display names,
  # and package manifest author fields. Kept intentionally literal so future
  # upstream files flow through with zero manual edits.
  sed -e 's/bterm/prompt/g' \
      -e 's/"Blood Terminal"/"Prompt"/g' \
      -e 's/company: "Anomaly"/company: "Rupesh Kafle"/' \
      -e 's/Copyright (c) 2026 Anomaly/Copyright (c) 2026 Rupesh Kafle/' \
      "$f" > "$base"
  imported=$((imported + 1))
done

printf '%s %s\n' "$TAG" "$SHA" > UPSTREAM
echo "imported $imported source files from bterm $TAG ($SHA)"
