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

1. `feat/` is for new features, fixes, and other work.
2. `rc/` is for fixes to work from `feat/`. Merging one into `nightly` resets
   the timer.
3. `nightly` takes finished work and stays green.
4. `main` takes `nightly` after two green weeks without changes.

## House rules

- Add a test for what you change, including cases that should fail.
- Keep `unsafe` blocks small and limited to the boundary that needs them.
- Write clear, helpful error messages: say what happened, why, and how to fix
  it. Use `try:` only when the suggested line compiles as written; otherwise
  use `note:`.
- Keep new documentation and diagnostics in English.

If anything here is unclear, open an issue and ask.
