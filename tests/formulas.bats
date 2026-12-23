#!/usr/bin/env bats
# The three formulas as Homebrew would lay them out, with no brew run (anfs-k61py, task 4 and the
# fleet door): core's tag tarball (git archive of a kernel checkout, ANFS_TEST_KERNEL), each
# formula's install done by hand into its own keg (the paths its install names, checked against the
# formula's text), the kegs linked into one prefix, as `brew install anfs-io/tap/anfs-agents` (or
# anfs-io/tap/anfs-fleet, or both, or anfs-core alone) leaves them. Then: the commands run from the
# prefix and say the release; `anfs setup`'s layer lookup finds the agents layer, the fleet layer
# or both, and none with anfs-core alone. The formulas' names before anfs-mku3m (anfs, fleet) are
# in formula_renames.json. A real install is task 7's (README, "Trying the
# formulas on a fresh machine").
#   ANFS_TEST_KERNEL=<a kernel checkout> bats tests/formulas.bats </dev/null

setup() {
  TAP="$(cd "$BATS_TEST_DIRNAME/.." && pwd)"
  K="${ANFS_TEST_KERNEL:-}"
  [[ -n "$K" && -d "$K/distro" ]] || { echo "ANFS_TEST_KERNEL: a kernel checkout (its distro/)" >&2; return 1; }
  T=$(cd -P "$BATS_TEST_TMPDIR" && pwd -P)
  export HOME="$T/home" XDG_CONFIG_HOME="$T/home/.config" XDG_DATA_HOME="$T/home/.local/share"
  export XDG_STATE_HOME="$T/home/.local/state" XDG_CACHE_HOME="$T/home/.cache"
  unset ANFS_LIB ANFS_WORK ANFS_PACKAGE_ROOT
  export ANFS_LOG=off ANFS_EVENT_LOG=off
  mkdir -p "$HOME" "$T/src" "$T/prefix/Cellar"
  # the tag's tarball, unpacked as brew unpacks it (its top directory stripped)
  git -C "$K" archive --format=tar HEAD | tar -x -C "$T/src"
  V=0.51.0
}

# The keg of <formula> at <version>, its install done as its formula says
keg() {
  local k="$T/prefix/Cellar/$1/$V"
  mkdir -p "$k"
  case "$1" in
    anfs-core)
      mkdir -p "$k/bin" "$k/lib"
      cp "$T/src/distro/bin/anfs" "$T/src/distro/bin/ppm" "$T/src/distro/bin/stm" "$k/bin/"
      cp -R "$T/src/distro/lib/anfs" "$T/src/distro/lib/ppm" "$k/lib/"
      echo "$V" > "$k/lib/anfs/VERSION" ;;
    anfs-agents | anfs-fleet)
      mkdir -p "$k/share/anfs/setup.d"
      cp "$T/src/distro/share/anfs/setup.d/${1#anfs-}.yml" "$k/share/anfs/setup.d/" ;;
  esac
}

# brew link <formula>: each top-level file's and directory's link in the prefix, a directory
# another keg links too made a real one with both kegs' entries
link() {
  local k="$T/prefix/Cellar/$1/$V" d f
  for d in bin lib share/anfs/setup.d; do
    [[ -d "$k/$d" ]] || continue
    mkdir -p "$T/prefix/$d"
    for f in "$k/$d"/*; do ln -s "$f" "$T/prefix/$d/${f##*/}"; done
  done
}

# The library's _setup_layers, run as the prefix's anfs runs it: SETUP_STACKS and SETUP_PACKAGES
layers() {
  bash -c 'source "$1/lib/anfs/paths.sh" && source "$1/lib/anfs/log.sh" && source "$1/lib/anfs/setup.sh" &&
    _setup_layers && echo "stacks: ${SETUP_STACKS[*]}" && echo "packages: ${SETUP_PACKAGES[*]}"' _ "$T/prefix"
}

@test "each formula's install names the paths this test lays out" {
  grep -q 'bin.install "distro/bin/anfs", "distro/bin/ppm", "distro/bin/stm"' "$TAP/Formula/anfs-core.rb"
  grep -q 'lib.install "distro/lib/anfs", "distro/lib/ppm"' "$TAP/Formula/anfs-core.rb"
  grep -q '(share/"anfs/setup.d").install "distro/share/anfs/setup.d/agents.yml"' "$TAP/Formula/anfs-agents.rb"
  grep -q 'depends_on "anfs-io/tap/anfs-core"' "$TAP/Formula/anfs-agents.rb"
  grep -q 'depends_on "git"' "$TAP/Formula/anfs-agents.rb"
  grep -q '(share/"anfs/setup.d").install "distro/share/anfs/setup.d/fleet.yml"' "$TAP/Formula/anfs-fleet.rb"
  grep -q 'depends_on "anfs-io/tap/anfs-core"' "$TAP/Formula/anfs-fleet.rb"
  grep -q 'depends_on "git"' "$TAP/Formula/anfs-fleet.rb"
  ! grep -q 'depends_on "mise"' "$TAP/Formula/anfs-core.rb" "$TAP/Formula/anfs-agents.rb" "$TAP/Formula/anfs-fleet.rb"
  # pkgshare is share/<formula>: a door's file goes to anfs's own directory, named
  ! grep -q 'pkgshare' "$TAP/Formula/anfs-agents.rb" "$TAP/Formula/anfs-fleet.rb"
  # the fleet door depends on no other door: the doors are on core alone
  ! grep -q 'depends_on "anfs-io/tap/anfs-agents"' "$TAP/Formula/anfs-fleet.rb"
  ! grep -q 'depends_on "anfs-io/tap/anfs-fleet"' "$TAP/Formula/anfs-agents.rb"
  # all from the one tag: the same url and sha256
  local f
  for f in anfs-agents anfs-fleet; do
    [ "$(grep '^  url ' "$TAP/Formula/anfs-core.rb")" = "$(grep '^  url ' "$TAP/Formula/$f.rb")" ]
    [ "$(grep '^  sha256 ' "$TAP/Formula/anfs-core.rb")" = "$(grep '^  sha256 ' "$TAP/Formula/$f.rb")" ]
  done
}

@test "anfs-core alone: anfs, ppm and stm from the prefix say the release; setup finds no layer" {
  keg anfs-core; link anfs-core
  run "$T/prefix/bin/anfs" --version </dev/null
  [ "$status" -eq 0 ] && [[ "$output" == *"$V"* ]]
  run "$T/prefix/bin/ppm" --version </dev/null
  [ "$status" -eq 0 ] && [[ "$output" == *"$V"* ]]
  run "$T/prefix/bin/stm" --version </dev/null
  [ "$status" -eq 0 ] && [[ "$output" == *"$V"* ]]
  run layers
  [ "$status" -eq 0 ] || { echo "$output"; return 1; }
  [ "$output" = "$(printf 'stacks: \npackages: ')" ]
}

@test "anfs-agents over anfs-core: setup finds the agents layer (anfs/system, then anfs/herdr and the door's package)" {
  keg anfs-core; link anfs-core
  keg anfs-agents; link anfs-agents
  run layers
  [ "$status" -eq 0 ] || { echo "$output"; return 1; }
  [ "$output" = "$(printf 'stacks: anfs/system\npackages: anfs/herdr anfs/agents')" ]
  run "$T/prefix/bin/anfs" --version </dev/null
  [[ "$output" == *"$V"* ]]
}

@test "anfs-fleet over anfs-core: setup finds the fleet layer (anfs/fleet), no stack" {
  keg anfs-core; link anfs-core
  keg anfs-fleet; link anfs-fleet
  run layers
  [ "$status" -eq 0 ] || { echo "$output"; return 1; }
  [ "$output" = "$(printf 'stacks: \npackages: anfs/fleet')" ]
  # the formula installs no tool: anfs/fleet, the package, is the fleet command
  [ ! -e "$T/prefix/bin/fleet" ]
}

@test "both doors over anfs-core, in either order: the one setup.d with both files, the same layers" {
  local first second
  for first in anfs-agents anfs-fleet; do
    rm -rf "$T/prefix" && mkdir -p "$T/prefix/Cellar"
    [ "$first" = anfs-agents ] && second=anfs-fleet || second=anfs-agents
    keg anfs-core; link anfs-core
    keg "$first"; link "$first"
    keg "$second"; link "$second"
    [ -L "$T/prefix/share/anfs/setup.d/agents.yml" ] && [ -L "$T/prefix/share/anfs/setup.d/fleet.yml" ]
    run layers
    [ "$status" -eq 0 ] || { echo "$first first: $output"; return 1; }
    [ "$output" = "$(printf 'stacks: anfs/system\npackages: anfs/herdr anfs/agents anfs/fleet')" ] || { echo "$first first: $output"; return 1; }
  done
}

@test "formula_renames.json: each name before anfs-mku3m to a formula here, none of the old files left" {
  [ "$(jq -r 'to_entries | map(.key + "=" + .value) | join(" ")' "$TAP/formula_renames.json")" = "anfs=anfs-agents fleet=anfs-fleet" ]
  local old new
  while IFS='=' read -r old new; do
    [ -f "$TAP/Formula/$new.rb" ] && [ ! -e "$TAP/Formula/$old.rb" ]
  done < <(jq -r 'to_entries[] | .key + "=" + .value' "$TAP/formula_renames.json")
  grep -q '^class AnfsAgents < Formula' "$TAP/Formula/anfs-agents.rb"
  grep -q '^class AnfsFleet < Formula' "$TAP/Formula/anfs-fleet.rb"
}

@test "an anfs keg moved to anfs-agents by brew update (its old anfs.yml), then upgraded: one layer, the new file's" {
  keg anfs-core; link anfs-core
  # what brew's migration leaves before the upgrade: the old keg, under the new name, linked
  local old="$T/prefix/Cellar/anfs-agents/0.50.0"
  mkdir -p "$old/share/anfs/setup.d" && printf 'stacks: [anfs/system]\npackages: [anfs/herdr]\n' > "$old/share/anfs/setup.d/anfs.yml"
  mkdir -p "$T/prefix/share/anfs/setup.d" && ln -s "$old/share/anfs/setup.d/anfs.yml" "$T/prefix/share/anfs/setup.d/anfs.yml"
  # the upgrade: the old keg unlinked, the new one linked
  rm "$T/prefix/share/anfs/setup.d/anfs.yml"
  keg anfs-agents; link anfs-agents
  [ "$(ls "$T/prefix/share/anfs/setup.d")" = agents.yml ]
  run layers
  [ "$status" -eq 0 ] || { echo "$output"; return 1; }
  [ "$output" = "$(printf 'stacks: anfs/system\npackages: anfs/herdr anfs/agents')" ]
}
