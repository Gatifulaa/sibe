#!/usr/bin/env sh
set -eu

BOOTSTRAP="${1:-./sibe-0.1.1}"
INTERMEDIATE_SHA="${2:-899bfb7c4460260165206e4b0461967fb27a7ddd}"

if [ ! -x "$BOOTSTRAP" ]; then
  echo "Bootstrap compiler not found or not executable: $BOOTSTRAP (download v0.1.1 from GitHub Releases)" >&2
  exit 1
fi

ROOT="$(pwd)"
BOOTSTRAP_ABS="$(cd "$(dirname "$BOOTSTRAP")" && pwd)/$(basename "$BOOTSTRAP")"
WT="$ROOT/intermediate-src"

git worktree add --detach "$WT" "$INTERMEDIATE_SHA"
cleanup() {
  git worktree remove --force "$WT" >/dev/null 2>&1 || true
}
trap cleanup EXIT

(
  cd "$WT/compiler"
  SIBE_STD="$WT/std" "$BOOTSTRAP_ABS" build . --verify-ir --no-cache -o "$ROOT/sibe-intermediate"
)

(
  cd "$ROOT/compiler"
  SIBE_STD="$ROOT/std" "$ROOT/sibe-intermediate" build . --verify-ir --no-cache -o "$ROOT/sibe-stage1"
  SIBE_STD="$ROOT/std" "$ROOT/sibe-stage1" check .
)
