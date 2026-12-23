# anfs-fleet, the fleet front door (anfs-k61py; named fleet until anfs-mku3m: formula_renames.json
# says so, and brew update moves an installed fleet keg to this name): the fleet layer on anfs-core,
# from the same release tag's source tarball as anfs-core and anfs-agents. anfs-core is the anfs
# command, ppm, stm and their library; this formula adds what makes `anfs setup` install the fleet
# layer: its setup file, <prefix>/share/anfs/setup.d/fleet.yml (core's distro/share/anfs/setup.d),
# which names anfs/fleet (the fleet tool: a fleet's nodes, this machine's place in its owner's
# .fleet repo). The tool is a package, installed from the sources by `anfs setup`, never from here.
# The agents door is then a package: `ppm install anfs/agents`. No file goes under $HOME.
# Set by the release (core's releases/anfs/release.yml, formula:; vrm help formula): url and sha256
# are core's tag tarball, as anfs-core's, the version its tag's (from the url).
class AnfsFleet < Formula
  desc "Machines an owner holds: their nodes and .fleet repo, on anfs-core"
  homepage "https://github.com/anfs-io/system"
  url "https://github.com/anfs-io/system/archive/refs/tags/v0.51.0.tar.gz"
  sha256 "88b2e9dccdfaf5e63371f47e3967189ef39680f9903345260616eabd94787ef4"
  head "https://github.com/anfs-io/system.git", branch: "main"

  # anfs-core at the same release (the anfs command, ppm, stm, the library); git, which the fleet's
  # .fleet repo is cloned and committed with (Homebrew's own requirement too, named here as fleet's)
  depends_on "anfs-io/tap/anfs-core"
  depends_on "git"

  def install
    # the fleet layer's setup file, linked to <prefix>/share/anfs/setup.d beside anfs-core's bin/
    # and lib/ (and anfs-agents' agents.yml): `anfs setup` reads it there (lib/anfs/setup.sh,
    # _setup_layers). share/anfs, not pkgshare (share/anfs-fleet): the directory is anfs's, every layer's
    (share/"anfs/setup.d").install "distro/share/anfs/setup.d/fleet.yml"
  end

  def caveats
    <<~EOS
      Set up this machine's fleet (the sources, the base packages and the fleet tool):
        anfs setup
      Then join this machine to its owner's fleet: fleet join <owner>
      anfs writes nothing into your shell's config. For completion and helpers, add to your rc:
        eval "$(anfs shell init zsh)"   # or bash
    EOS
  end

  test do
    assert_path_exists share/"anfs/setup.d/fleet.yml"
    assert_match "anfs/fleet", (share/"anfs/setup.d/fleet.yml").read
    assert_match version.to_s, shell_output("#{formula_opt_bin("anfs-io/tap/anfs-core")}/anfs --version")
  end
end
