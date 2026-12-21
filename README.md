# anfs-io/tap

Homebrew formulae for [anfs](https://github.com/anfs-io/system).

```bash
brew install anfs-io/tap/anfs
anfs setup
```

`anfs` is the installed anfs: core's `distro/` (the `anfs` command, the package installer `ppm`
and the library every anfs tool sources), built from the release's tag. `anfs setup` clones the
sources (core follows the release's tag) and installs the toolkit's packages; core's `install.sh`
does both, after Homebrew and the rest of what anfs runs on.

- `brew upgrade anfs-io/tap/anfs` moves to the next release. A package that needs a newer anfs
  (`meta.anfs.min`) is refused until then.
- `anfs` writes nothing into your shell's config: `eval "$(anfs shell init zsh)"` (or `bash`) in
  your rc gives a new shell the tools' completion and helpers.
- macOS on Apple silicon, Debian 13 and Fedora (Homebrew on Linux).

## Releasing

A release of anfs bumps `Formula/anfs.rb`: `url` is core's tag tarball
(`https://github.com/anfs-io/system/archive/refs/tags/v<version>.tar.gz`) and `sha256` its sum.
`brew audit --strict anfs-io/tap/anfs` and `brew test anfs-io/tap/anfs` check it.

## Trying a formula before it is published

A local copy of the tap, its `url` a `file://` tarball of a branch (`git archive`), tapped with
`brew tap anfs-io/tap <dir>`; core's `install.sh --tap <dir>` does that first.
