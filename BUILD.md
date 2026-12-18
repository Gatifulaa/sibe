# Sibe Toolchain & Compiler (`sibe`) - Build & Architecture Guide

## Layout

- `sibe/sibe.exe`: Primary standalone self-hosted compiler (statically linked with LLVM 23; zero external `LLVM-C.dll` runtime dependency).
- `sibe/compiler/`: Self-hosted Sibe compiler, `.gtt` project manager, and native `@test` suites.
- `sibe/std/`: Standard library modules (`.sib` source files only).
- `sibe/examples/`: Sample Sibe programs.
- `../bootstrap-go/`: Legacy Go bootstrap compiler + `sync_std.ps1` (mirrors `sibe/std/` into `bootstrap-go/std/` for Go's `//go:embed`).

## Rebuilding `sibe` (Self-Hosted)

```powershell
cd compiler
..\sibe.exe build . --verify-ir -o ..\sibe-new.exe
```

Or run the self-hosted test suite:

```powershell
cd compiler
..\sibe.exe test . --verify-ir
```

## Syncing & Testing `bootstrap-go`

```powershell
cd ..\bootstrap-go
.\sync_std.ps1        # or: go generate ./std/...
go test -v ./...
```
