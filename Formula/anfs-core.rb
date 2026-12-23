# anfs-core, the installed core of anfs (anfs-vlxf0, anfs-k61py): core's distro/ bin and lib from
# its release tag's source tarball: the `anfs` command, the package and stack installers (`ppm`,
# `stm`) and the library every tool sources. bin/ and lib/ go into the prefix, so the library is
# <prefix>/lib/anfs beside the <prefix>/bin/anfs on PATH, the one place a tool looks when ANFS_LIB
# is not set (core AGENTS.md, "Where the library is"); Homebrew's link of it is the same path
# across upgrades. No file goes under $HOME. Alone (a fleet's node, say) `anfs setup` installs the
# base packages only; the anfs formula, on this one, adds the anfs layer.
# Set by the release (core's releases/anfs/release.yml, formula:; vrm help formula): url and sha256
# are core's tag tarball, the version its tag's (from the url); the anfs formula gets the same.
class AnfsCore < Formula
  desc "Core of the agent-native full stack: the anfs command, ppm, stm, their library"
  homepage "https://github.com/anfs-io/system"
  url "https://github.com/anfs-io/system/archive/refs/tags/v0.51.0.tar.gz"
  sha256 "88b2e9dccdfaf5e63371f47e3967189ef39680f9903345260616eabd94787ef4"
  head "https://github.com/anfs-io/system.git", branch: "main"

  # Everything distro/ runs on: jq and yq (JSON and YAML; Debian has no jq), and bash 5 on macOS,
  # which ships 3.2 (lib/anfs/bash.sh re-execs with Homebrew's). git and curl are Homebrew's own
  # requirements (install.sh's Linux prerequisites). No mise: a package whose tools mise installs
  # depends on anfs/mise, which brings it (anfs-k61py).
  depends_on "jq"
  depends_on "yq"

  on_macos do
    # Apple silicon only on macOS
    depends_on arch: :arm64
    depends_on "bash"
  end

  # These were the anfs formula's until anfs-k61py split it: an upgrade from that one links them
  # from here, over the old keg's links
  link_overwrite "bin/anfs", "bin/ppm", "bin/stm", "lib/anfs", "lib/ppm"

  def install
    bin.install "distro/bin/anfs", "distro/bin/ppm", "distro/bin/stm"
    lib.install "distro/lib/anfs", "distro/lib/ppm"
    # the release, as `anfs --version` reads it (lib/anfs/cli.sh, version.sh): in the library, so
    # it is at <prefix>/lib/anfs/VERSION through Homebrew's link too
    (lib/"anfs/VERSION").write "#{version}\n"
  end

  def caveats
    <<~EOS
      anfs-core alone sets up the base packages only; for spaces, docs stores and agents:
        brew install anfs-io/tap/anfs
      Then set up this machine's anfs (the sources and the packages):
        anfs setup
      anfs writes nothing into your shell's config. For completion and helpers, add to your rc:
        eval "$(anfs shell init zsh)"   # or bash
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/anfs --version")
    assert_match version.to_s, shell_output("#{bin}/ppm --version")
    assert_match version.to_s, shell_output("#{bin}/stm --version")
    assert_path_exists lib/"anfs/paths.sh"
  end
end
