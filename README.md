# anfs-io/tap

Homebrew formulae for [anfs](https://github.com/anfs-io/system).

```bash
brew install anfs-io/tap/anfs
anfs setup
```

`anfs` is the installed anfs: core's `distro/` (the `anfs` command, the package and stack
installers `ppm` and `stm`, and the library every anfs tool sources), built from the release's
tag. It depends on what `distro/` runs on: jq, yq, mise, and bash on macOS. `anfs setup` clones the
sources (core follows the release's tag) and installs the toolkit's packages; core's `install.sh`
does both, after Homebrew (and, on Linux, Homebrew's prerequisites).

- `brew upgrade anfs-io/tap/anfs` moves to the next release. A package that needs a newer anfs
  (`meta.anfs.min`) is refused until then.
- `anfs` writes nothing into your shell's config: `eval "$(anfs shell init zsh)"` (or `bash`) in
  your rc gives a new shell the tools' completion and helpers.
- macOS on Apple silicon, Debian 13 and Fedora (Homebrew on Linux).

## Releasing

A release of anfs sets `Formula/anfs.rb`, as the last step of its freeze (core's
`releases/anfs/release.yml` names this repo and file in `formula:`; `vrm help formula`): once
core's tag is on GitHub, `url` is its tag tarball
(`https://github.com/anfs-io/system/archive/refs/tags/v<version>.tar.gz`) and `sha256` its sum,
committed and pushed to `main`. Pre-releases never reach the tap. `brew audit --strict
anfs-io/tap/anfs` and `brew test anfs-io/tap/anfs` check it.

## Trying a formula before it is published

A local copy of the tap, its `url` a `file://` tarball of a branch (`git archive`), tapped with
`brew tap anfs-io/tap <dir>`; core's `install.sh --tap <dir>` does that first.
