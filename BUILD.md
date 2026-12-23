# Sibe Toolchain & Compiler (`sibe`) - Build & Architecture Guide

## Layout

- `compiler/`: Self-hosted Sibe compiler, `.gtt` project manager, and native `@test` suites.
- `std/`: Standard library modules (`.sib` source files only).
- `examples/`: Sample Sibe programs.

## Bootstrapping

The compiler is self-hosted in Sibe and bootstraps from the latest published release binary on [GitHub Releases](https://github.com/sibe-lang/sibe/releases/latest) (or installed via [`sibe-setup`](https://github.com/sibe-lang/sibe-setup)). The legacy Go bootstrap compiler (`bootstrap-go`) has been retired.

## Rebuilding `sibe` (Self-Hosted)

Windows (PowerShell):

```powershell
cd compiler
..\sibe.exe build . --verify-ir --no-cache -o ..\sibe-stage1.exe
..\sibe-stage1.exe test . --verify-ir
..\sibe-stage1.exe build . --verify-ir --no-cache -o ..\sibe-stage2.exe
```

Linux / macOS:

```sh
cd compiler
../sibe build . --verify-ir --no-cache -o ../sibe-stage1
../sibe-stage1 test . --verify-ir
../sibe-stage1 build . --verify-ir --no-cache -o ../sibe-stage2
```
