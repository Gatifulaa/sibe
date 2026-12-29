<div align="center">

  <a href="https://sibe-lang.pages.dev/">
    <img src="https://sibe-lang.pages.dev/logo.svg" width="100" alt="Sibe logo">
  </a>

[Website] | [Contributing] | [Releases]

</div>

This is the main repository for [Sibe][Website]. It contains the compiler,
the `sibe` command-line tool, and the standard library.

**Note:** Sibe has not reached 1.0 yet. The language and standard library can
still change between releases.

[Website]: https://sibe-lang.pages.dev/
[Examples]: examples/
[Standard library]: std/
[Contributing]: CONTRIBUTING.md
[Releases]: https://github.com/sibe-lang/sibe/releases

## Installation

Install Sibe with [sibe-setup](https://github.com/sibe-lang/sibe-setup), or
download a binary from the [releases page][Releases]. Binaries from the
releases page do not include `whisker-ls`, so install it separately if you want
editor support.

After installing, run `sibe help` to see the available commands and browse
[examples/][Examples] for sample programs.

## Building from source

See [CONTRIBUTING.md][Contributing].

## Standard library

The standard library is in [std/][Standard library] and includes `args`,
`atomic`, `bytes`, `hash`, `http`, `io`, `json`, `list`, `logs`, `map`, `mem`,
`net`, `os`, `random`, `thread`, `time`, and `tls` (with client-side HTTPS).

## Related projects

- [sibe-setup](https://github.com/sibe-lang/sibe-setup): installer
- [whisker-ls](https://github.com/sibe-lang/whisker-ls): language server
- [sibe-vscode](https://github.com/sibe-lang/sibe-vscode): Visual Studio Code extension

## Contributing

Bug reports, fixes, and ideas are welcome. See [CONTRIBUTING.md][Contributing].

## License

Sibe is distributed under the [MIT license](LICENSE).
