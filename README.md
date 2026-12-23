# Sibe

Sibe is an open-source compiled programming language. This repository
contains the compiler, the `sibe` command-line tool, and the standard library.

The compiler is written in Sibe. It generates LLVM IR and uses a statically
linked copy of LLVM to optimize it and emit object files. The linking step
runs an external LLD executable. The `sibe` tool also includes a test runner,
the `sibe.gtt` project manifest, and an incremental build cache.

Related repositories:

- [sibe-setup](https://github.com/sibe-lang/sibe-setup): standalone installer for Windows, Linux, and macOS.
- [whisker-ls](https://github.com/sibe-lang/whisker-ls): language server for
  Sibe.
- [sibe-vscode](https://github.com/sibe-lang/sibe-vscode): Visual Studio Code
  extension.

## Example

```sibe
func add(x: i32, y: i32) i32 {
    x + y
}

func main() {
    let count: i32 = 8
    step := 2
    const limit: i32 = 100
    label :== "sibe"

    total := add(count, step)
    if total <= limit {
        println(label)
    }
}
```

`println` is a built-in function. It does not come from `std/io`.

## Declarations

Sibe has four forms of variable declaration. The operator selects mutability,
and the presence of `: Type` selects whether the type is written out.

| Form               | Mutability | Type     |
| ------------------ | ---------- | -------- |
| `let a: i32 = 8`   | mutable    | explicit |
| `a := 8`           | mutable    | inferred |
| `const b: i32 = 8` | immutable  | explicit |
| `c :== 8`          | immutable  | inferred |

Mixed forms such as `let a := 8` or `const b :== 8` are rejected. The error
message suggests the valid form.

## Usage

```
sibe check .
sibe test .
sibe build
```

- `sibe check` type-checks and borrow-checks the target without building it.
- `sibe test` compiles the target in test mode and runs its `@test`
  functions. Standalone `*_test.sib` files are compiled only in this mode.
- `sibe build` produces a native binary. Common options are `--release`,
  `--no-opt`, `-O`, `--verify-ir`, `--no-cache`, `--target`, and `-o`.

The target is a `.sib` file or a directory. For a directory, the entry point
is the `entry:` value in `sibe.gtt`, then `src/main.sib`, then `main.sib`.
`sibe help` lists the remaining commands (`init`, `run`, `add`, `fmt`,
`update`, `uninstall`, `clean`, `version`).

## Project manifest

A project is described by a `sibe.gtt` file, for example:

```
@app
name: example
version: 0.1.0
syntax: 2026
entry: src/main.sib
authors: Aaron
license: MIT

@deps
local-utils: ../utils
```

Optional `@release`, `@dev`, and `@no-opt` sections set optimization options.
Object files are cached by source hash, compiler signature, target, and
manifest hash, so only changed units are recompiled. `--no-cache` forces a full
rebuild.

## Standard library

The standard library is in [`std/`](std): `bytes`, `io`, `os`, `list`, `map`,
`json`, `mem`, `hash`, `time`, `net`, `http`, `thread`, and `atomic`.

`std/http` is an HTTP/1.1 client and server built on `std/net`. TLS is not
supported. `std/thread` and `std/atomic` provide OS threads and atomic
integers and booleans.

## Building the compiler

The compiler source is in [`compiler/`](compiler). Building from source
bootstraps from an existing `sibe` binary — either downloaded from
[GitHub Releases](https://github.com/sibe-lang/sibe/releases/latest) or
installed with [`sibe-setup`](https://github.com/sibe-lang/sibe-setup).

The build also needs:

- Static LLVM 23 libraries. On Windows the directory containing
  `LLVMCore.lib` and the other `LLVM*.lib` files is searched in
  `SIBE_LLVM_LIB_DIR`, `LLVM_LIB_DIR`, `LLVM_HOME`, `LLVM_DIR`, and then
  `C:\Program Files\LLVM\lib` and `C:\LLVM\lib`. `sibe.gtt` requests them with
  `LLVM: static`.
- An LLD executable (`lld-link`, `ld.lld`, `ld64.lld`, or `lld`), found in
  `LLVM_HOME` or `LLVM_DIR` (`bin` subdirectory), common LLVM install
  locations, or `PATH`.
- On Windows, the MSVC and Windows SDK library directories, which the linker
  step searches for.

```
cd compiler
sibe test .
sibe build --release . -o ../sibe-new
```

The compiler locates the standard library through `SIBE_STD`, or relative to
the executable and the working directory. Build artifacts are cached under
`%LOCALAPPDATA%` on Windows and `XDG_CACHE_HOME` or `HOME` elsewhere.
Windows (`lld-link`), Linux (`ld.lld`), and macOS (`ld64.lld`) are supported
as native LLVM + LLD targets.

See [BUILD.md](BUILD.md) for additional notes.

## License

Sibe is distributed under the MIT license. See [LICENSE](LICENSE).
