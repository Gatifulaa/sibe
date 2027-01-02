#!/usr/bin/env sh
set -eu

ROOT="$(pwd)"
if [ ! -f "$ROOT/tools/bootstrap.env" ]; then
  echo "Missing tools/bootstrap.env" >&2
  exit 1
fi
# shellcheck disable=SC1091
. "$ROOT/tools/bootstrap.env"

BOOTSTRAP="${1:-./sibe-0.1.1}"
if [ ! -x "$BOOTSTRAP" ]; then
  echo "Bootstrap compiler not found or not executable: $BOOTSTRAP (download v0.1.1 from GitHub Releases)" >&2
  exit 1
fi

BOOTSTRAP_ABS="$(cd "$(dirname "$BOOTSTRAP")" && pwd)/$(basename "$BOOTSTRAP")"
WT_INT="$ROOT/intermediate-src"
WT_S3A="$ROOT/s3a-src"
WT_S5="$ROOT/s5-src"
WT_S6="$ROOT/s6-src"
WT_S6B="$ROOT/s6b-src"
INTERMEDIATE_OUT="${INTERMEDIATE_OUT:-$ROOT/sibe-intermediate}"
S3A_OUT="${S3A_OUT:-$ROOT/sibe-s3a}"
S5_OUT="${S5_OUT:-$ROOT/sibe-s5}"
S6_OUT="${S6_OUT:-$ROOT/sibe-s6}"
S6B_OUT="${S6B_OUT:-$ROOT/sibe-s6b}"
STAGE1_OUT="${STAGE1_OUT:-$ROOT/sibe-stage1}"
STAGE1_FLAGS="${STAGE1_FLAGS:-}"

if [ "${SKIP_WORKTREE:-0}" != "1" ]; then
  git worktree add --detach "$WT_INT" "$INTERMEDIATE_SHA"
  git worktree add --detach "$WT_S3A" "$S3A_SHA"
  git worktree add --detach "$WT_S5" "$S5_SHA"
  git worktree add --detach "$WT_S6" "$S6_SHA"
  git worktree add --detach "$WT_S6B" "$S6B_SHA"
  cleanup() {
    git worktree remove --force "$WT_S6B" >/dev/null 2>&1 || true
    git worktree remove --force "$WT_S6" >/dev/null 2>&1 || true
    git worktree remove --force "$WT_S5" >/dev/null 2>&1 || true
    git worktree remove --force "$WT_S3A" >/dev/null 2>&1 || true
    git worktree remove --force "$WT_INT" >/dev/null 2>&1 || true
  }
  trap cleanup EXIT
fi

(
  cd "$WT_INT/compiler"
  SIBE_STD="$WT_INT/std" "$BOOTSTRAP_ABS" build . --verify-ir --no-cache -o "$INTERMEDIATE_OUT"
)

(
  cd "$WT_S3A/compiler"
  SIBE_STD="$WT_S3A/std" "$INTERMEDIATE_OUT" build . --verify-ir --no-cache -o "$S3A_OUT"
)

(
  cd "$WT_S5/compiler"
  SIBE_STD="$WT_S5/std" "$S3A_OUT" build . --verify-ir --no-cache -o "$S5_OUT"
)

(
  cd "$WT_S6/compiler"
  SIBE_STD="$WT_S6/std" "$S5_OUT" build . --verify-ir --no-cache -o "$S6_OUT"
)

(
  cd "$WT_S6B/compiler"
  SIBE_STD="$WT_S6B/std" "$S6_OUT" build . --verify-ir --no-cache -o "$S6B_OUT"
)

(
  cd "$ROOT/compiler"
  # shellcheck disable=SC2086
  SIBE_STD="$ROOT/std" "$S6B_OUT" build . $STAGE1_FLAGS --verify-ir --no-cache -o "$STAGE1_OUT"
  if [ "${SKIP_CHECK:-0}" != "1" ]; then
    SIBE_STD="$ROOT/std" "$STAGE1_OUT" check .
  fi
)
