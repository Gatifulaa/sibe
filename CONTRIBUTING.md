# Contributing to Sibe

Thank you for your interest in contributing to Sibe. Bug reports, fixes, and
ideas are all welcome.

## Repository layout

- `compiler/`: the compiler and its test suites.
- `std/`: the standard library (`.sib` source files only).
- `examples/`: small sample programs.

## Building the compiler

You need static LLVM libraries and LLD. On Windows, you also need the MSVC and Windows SDK libraries.

Sibe is written in Sibe, so a script handles the first build for you. Run `tools/bootstrap.sh` on Linux and macOS, or `tools\bootstrap.ps1` on Windows.

While you work, run `sibe check .` and `sibe test . --verify-ir` inside `compiler/`.

## Sending changes

Work on a `feat/` branch in your fork, one topic at a time. Changes move
through three branches:

1. `nightly` takes finished work and stays green.
2. `rc/` branches are release candidates and take fixes only.
3. `main` takes a candidate after two green weeks without changes. Any fix
   resets that timer.

A change is ready when CI passes on all eight targets in
`.github/workflows/release.yml` in the same run. A canceled job does not count.
Temporary exceptions (`windows-arm64`, `windows-x86`, and `macos-x86_64`) are
documented in `.github/workflows/ci.yml`.

## House rules

- Add a test for what you change, including cases that should fail.
- Keep `unsafe` blocks small and limited to the boundary that needs them.
- In the standard library, keep each subject in one module, at most one level
  deep (`std/name`).
- Write clear, helpful error messages: say what happened, why, and how to fix
  it. Use `try:` only when the suggested line compiles as written; otherwise
  use `note:`.
- Keep new documentation and diagnostics in English. Intentional UTF-8 and
  accent test literals stay as they are.

If anything here is unclear, open an issue and ask.
