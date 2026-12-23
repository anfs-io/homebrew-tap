# anfs, the installed anfs (anfs-vlxf0): core's distro/ from its release tag's source tarball, and
# nothing else of core: the `anfs` command, the package and stack installers (`ppm`, `stm`) and
# the library every tool sources. bin/ and lib/ go into the prefix, so the library is
# <prefix>/lib/anfs beside the <prefix>/bin/anfs on PATH, the one place a tool looks when ANFS_LIB
# is not set (core AGENTS.md, "Where the library is"); Homebrew's link of it is the same path
# across upgrades. No file goes under $HOME: `anfs setup` (the caveats; install.sh runs it) clones
# the sources and installs the toolkit's packages.
# Set by the release (core's releases/anfs/release.yml, formula:; vrm help formula): url and sha256
# are core's tag tarball, the version its tag's (from the url).
class Anfs < Formula
  desc "Agent-native full stack: the anfs command, its package installer and library"
  homepage "https://github.com/anfs-io/system"
  url "https://github.com/anfs-io/system/archive/refs/tags/v0.51.0.tar.gz"
  sha256 "0000000000000000000000000000000000000000000000000000000000000000"
  head "https://github.com/anfs-io/system.git", branch: "main"

  # Everything distro/ runs on: jq and yq (JSON and YAML; Debian has no jq), mise (the packages'
  # tools), and bash 5 on macOS, which ships 3.2 (lib/anfs/bash.sh re-execs with Homebrew's). git
  # and curl are Homebrew's own requirements (install.sh's Linux prerequisites).
  depends_on "jq"
  depends_on "mise"
  depends_on "yq"

  on_macos do
    # Apple silicon only on macOS
    depends_on arch: :arm64
    depends_on "bash"
  end

  def install
    bin.install "distro/bin/anfs", "distro/bin/ppm", "distro/bin/stm"
    lib.install "distro/lib/anfs", "distro/lib/ppm"
    # the release, as `anfs --version` reads it (lib/anfs/cli.sh, version.sh): in the library, so
    # it is at <prefix>/lib/anfs/VERSION through Homebrew's link too
    (lib/"anfs/VERSION").write "#{version}\n"
  end

  def caveats
    <<~EOS
      Set up this machine's anfs (the sources and the toolkit's packages):
        anfs setup
      anfs writes nothing into your shell's config. For completion and helpers, add to your rc:
        eval "$(anfs shell init zsh)"   # or bash
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/anfs --version")
    assert_match version.to_s, shell_output("#{bin}/ppm --version")
    assert_path_exists lib/"anfs/paths.sh"
  end
end
