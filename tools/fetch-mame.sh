#!/usr/bin/env bash
# tools/fetch-mame.sh: fetch upstream MAME at the commit pinned in patches/MAME_BASE
# and apply patches/*.patch on top.
#
#   bash tools/fetch-mame.sh          # into vendor/mame
#   bash tools/fetch-mame.sh DIR      # into DIR
#
# It never touches a tree that already exists: a vendor/mame holding local work
# stays as it is. Export that work with git format-patch first (patches/README.md),
# then move the old tree aside if you want a fresh one.
set -euo pipefail

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
# shellcheck source-path=SCRIPTDIR/.. source=patches/MAME_BASE
source "$ROOT/patches/MAME_BASE"
DEST=${1:-$ROOT/vendor/mame}

if [[ -e $DEST ]]; then
  echo "fetch-mame: $DEST already exists; leaving it alone." >&2
  exit 1
fi

git init -q "$DEST"
git -C "$DEST" remote add origin https://github.com/mamedev/mame.git
# One commit only: MAME's full history runs to gigabytes.
git -C "$DEST" fetch --depth 1 origin "$MAME_COMMIT"
git -C "$DEST" checkout -q --detach FETCH_HEAD

got=$(git -C "$DEST" rev-parse HEAD)
if [[ $got != "$MAME_COMMIT" ]]; then
  echo "fetch-mame: fetched $got, expected $MAME_COMMIT" >&2
  exit 1
fi

# The patches keep their own author; the committer is this script.
git -C "$DEST" -c user.name="Arcade Fault Simulator" -c user.email="fetch-mame@arcade-sim.invalid" \
  am "$ROOT"/patches/*.patch

count=$(find "$ROOT/patches" -maxdepth 1 -name '*.patch' | wc -l)
echo "fetch-mame: $DEST is MAME $MAME_TAG ($MAME_COMMIT) with $count patches applied."
