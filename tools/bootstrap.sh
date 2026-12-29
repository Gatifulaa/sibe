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
INTERMEDIATE_OUT="${INTERMEDIATE_OUT:-$ROOT/sibe-intermediate}"
STAGE1_OUT="${STAGE1_OUT:-$ROOT/sibe-stage1}"
STAGE1_FLAGS="${STAGE1_FLAGS:-}"

if [ "${SKIP_WORKTREE:-0}" != "1" ]; then
  git worktree add --detach "$WT" "$INTERMEDIATE_SHA"
  cleanup() {
    git worktree remove --force "$WT" >/dev/null 2>&1 || true
  }
  trap cleanup EXIT
fi

(
  cd "$WT/compiler"
  SIBE_STD="$WT/std" "$BOOTSTRAP_ABS" build . --verify-ir --no-cache -o "$INTERMEDIATE_OUT"
)

(
  cd "$ROOT/compiler"
  # shellcheck disable=SC2086
  SIBE_STD="$ROOT/std" "$INTERMEDIATE_OUT" build . $STAGE1_FLAGS --verify-ir --no-cache -o "$STAGE1_OUT"
  if [ "${SKIP_CHECK:-0}" != "1" ]; then
    SIBE_STD="$ROOT/std" "$STAGE1_OUT" check .
  fi
)
