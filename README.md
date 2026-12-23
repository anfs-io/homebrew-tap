# anfs-io/tap

Homebrew formulae for [anfs](https://github.com/anfs-io/system).

```bash
brew install anfs-io/tap/anfs-agents   # the agents door; anfs-io/tap/anfs-fleet, the fleet door;
                                        # anfs-io/tap/anfs-core, core alone
anfs setup
```

Three formulas, all built from the same release tag (anfs-k61py; the names, anfs-mku3m): a core
and two front doors on it. Any one is enough: core alone is just the package manager, and another
door is then a package (`ppm install anfs/agents`, `ppm install anfs/fleet`), which brings its
formula, so any order ends with the same machine.

- `anfs-core`: core's `distro/` bin and lib: the `anfs` command, the package and stack installers
  `ppm` and `stm`, and the library every anfs tool sources. It depends on what `distro/` runs on:
  jq, yq, and bash on macOS. No mise: a package whose tools mise installs depends on `anfs/mise`,
  which brings it. Alone (`install.sh --core`), `anfs setup` installs the base packages only.
- `anfs-agents`: the agents layer on `anfs-core` (it depends on it, and on git). It installs the
  layer's setup file, `share/anfs/setup.d/agents.yml`, from which `anfs setup` installs the stack
  `anfs/system` (spaces, docs stores, skills), `anfs/herdr` (herdr-core, agm's session host,
  which has no formula: its package runs the vendor's installer) and the door's package,
  `anfs/agents`. The tools are packages, from the sources, never from the formula.
- `anfs-fleet`: the fleet layer on `anfs-core` (it depends on it, and on git; not on
  `anfs-agents`). It installs the layer's setup file, `share/anfs/setup.d/fleet.yml`, from which
  `anfs setup` installs `anfs/fleet` (the fleet tool: `fleet join`, a fleet's nodes). core's
  `install.sh --fleet` installs it instead of `anfs-agents`.

`anfs-agents` and `anfs-fleet` were `anfs` and `fleet` until anfs-mku3m. `formula_renames.json`
says so: `brew update` moves an installed `anfs` or `fleet` keg to the new name (Homebrew's
migration), and `brew upgrade` then installs the new release under it. Then `ppm upgrade`: it
renames the formulas in its own records, moves core's source to the new release's tag, and folds
the packages renamed with them (anfs/anfs into anfs/core, anfs/anfs-temp into anfs/agents).

`anfs setup` clones the sources (core follows the release's tag) and installs the packages; core's
`install.sh` does both, after Homebrew (and, on Linux, Homebrew's prerequisites).

- `brew upgrade anfs-io/tap/anfs-core anfs-io/tap/anfs-agents anfs-io/tap/anfs-fleet` (those
  installed), then `ppm upgrade`, moves to the next release (ppm runs the brew upgrade itself when a
  package needs a newer anfs: `meta.anfs.min`).
- `anfs` writes nothing into your shell's config: `eval "$(anfs shell init zsh)"` (or `bash`) in
  your rc gives a new shell the tools' completion and helpers.
- macOS on Apple silicon, Debian 13 and Fedora (Homebrew on Linux).
- An upgrade from the anfs formula before the split (which installed bin and lib itself):
  `anfs-core` links them over the old keg's (`link_overwrite`). Run `brew trust anfs-io/tap`
  first, once: Homebrew trusts only the formula installed by name, and refuses anfs-core, the new
  dependency, from an untrusted tap ("Refusing to load formula anfs-io/tap/anfs-core"). core's
  `install.sh` and ppm's upgrade trust the tap themselves from this release on.

## Releasing

A release of anfs sets the three formulas, as the last step of its freeze (core's
`releases/anfs/release.yml` names this repo and `file: [Formula/anfs-core.rb, Formula/anfs-agents.rb,
Formula/anfs-fleet.rb]` in `formula:`; `vrm help formula`): once core's tag is on GitHub, each formula's `url` is its tag
tarball (`https://github.com/anfs-io/system/archive/refs/tags/v<version>.tar.gz`) and `sha256` its
sum, in one commit pushed to `main`. Pre-releases never reach the tap. `brew style Formula/*.rb`
checks them here; `brew audit --strict anfs-io/tap/anfs-core anfs-io/tap/anfs-agents anfs-io/tap/anfs-fleet`
and `brew test` once tapped.

`tests/formulas.bats` lays the formulas out as Homebrew would, from a kernel checkout, with no
brew run: `ANFS_TEST_KERNEL=<kernel checkout> bats tests/formulas.bats </dev/null`.

## Trying the formulas on a fresh machine

A local copy of the tap, its `url` a `file://` tarball of a branch (`git archive`), tapped with
`brew tap anfs-io/tap <dir>`; core's `install.sh --tap <dir>` does that first. Never on a machine
that runs anfs from a tap already: a fresh VM or a throwaway user.

1. On the machine that has the branches: core's tarball of the branch, and a copy of the tap whose
   formulas point at it (the formulas get the same `url` and `sha256`):

   ```bash
   git -C ~/work/k61py-kernel archive --format=tar.gz --prefix=system-0.51.0/ -o /tmp/anfs-0.51.0.tar.gz k61py
   sha=$(shasum -a 256 /tmp/anfs-0.51.0.tar.gz | cut -c1-64)
   git clone -q -b k61py ~/work/k61py-homebrew-tap /tmp/tap
   sed -i.bak -e 's|^  url ".*"|  url "file:///tmp/anfs-0.51.0.tar.gz"|' -e "s|^  sha256 \".*\"|  sha256 \"$sha\"|" \
     /tmp/tap/Formula/anfs-core.rb /tmp/tap/Formula/anfs-agents.rb /tmp/tap/Formula/anfs-fleet.rb && rm /tmp/tap/Formula/*.bak
   git -C /tmp/tap commit -qam "test: the branch's tarball"
   ```

2. Copy `/tmp/anfs-0.51.0.tar.gz`, `/tmp/tap` and the branch's `install.sh` to the fresh machine
   (a pmm Debian VM: `pmm exec`/`scp`; macOS: a new user), at the same paths.
3. There: `bash install.sh --tap /tmp/tap`, then check `brew list` has anfs-core and anfs-agents
   and no mise, `brew test anfs-io/tap/anfs-core anfs-io/tap/anfs-agents`, `anfs --version`, `stm
   list` (anfs/system installed), `ppm list anfs/agents` (installed), `ls ~/.local/bin/hc`
   (herdr-core), `brew audit --strict anfs-io/tap/anfs-core anfs-io/tap/anfs-agents`.
4. The fleet door, on another fresh machine: `bash install.sh --fleet --tap /tmp/tap`: `brew list`
   has anfs-core and anfs-fleet, `fleet --version`, `stm list` empty (no anfs/system); then `ppm
   install anfs/agents`: the anfs-agents formula too, and `stm list` has anfs/system, `ls
   ~/.local/bin/hc`. From the agents door (step 3's machine), `ppm install anfs/fleet` brings the
   anfs-fleet formula.
5. anfs-core alone: on another fresh machine `bash install.sh --core --tap /tmp/tap`: `brew list`
   has anfs-core only, the base packages only, no anfs/system.
6. The upgrade from the formula before the split: tap the tap's main (one formula, `anfs`) with
   its `url` pointed the same way at a tarball of kernel's main at a lower version
   (`anfs-0.50.0.tar.gz`), install it, then re-tap this copy, `brew trust anfs-io/tap` and `brew
   upgrade anfs-io/tap/anfs`: anfs-core is linked over the old keg's `bin/anfs`, `lib/anfs` (`brew
   doctor`: no unlinked keg). Without the trust Homebrew refuses anfs-core (an untrusted tap).
7. The upgrade across the rename (anfs-mku3m), on a machine of step 3 or 4 made from the tap's
   main (formulas `anfs` and `fleet`): re-tap this copy, `brew update` (the kegs move to
   `anfs-agents`, `anfs-fleet`: `brew list`), `brew upgrade`, `ppm upgrade`: its `renamed` lines
   (the formulas, anfs/anfs into anfs/core, anfs/anfs-temp into anfs/agents), `ppm list` has no
   `anfs/anfs`, `ls -l ~/.config/anfs/anfs.env` points into `packages/core`.
