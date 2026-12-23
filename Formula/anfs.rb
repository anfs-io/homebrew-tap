# anfs, the agent-native full stack (anfs-k61py): the anfs layer on anfs-core, from the same release
# tag's source tarball as anfs-core. anfs-core is the anfs command, ppm, stm and their library;
# this formula adds what makes `anfs setup` install the anfs layer: its setup file,
# <prefix>/share/anfs/setup.d/anfs.yml (core's distro/share/anfs/setup.d), which names the stack
# anfs/system (spaces, docs stores, skills: psm, wsm, dsm) and anfs/herdr (herdr-core, agm's
# session host: it has no formula of its own; its package runs the vendor's installer). The tools
# themselves are packages, installed from the sources by `anfs setup`, never from here. No file
# goes under $HOME.
# Set by the release (core's releases/anfs/release.yml, formula:; vrm help formula): url and sha256
# are core's tag tarball, as anfs-core's, the version its tag's (from the url).
class Anfs < Formula
  desc "Agent-native full stack: spaces, docs stores and agents, on anfs-core"
  homepage "https://github.com/anfs-io/system"
  url "https://github.com/anfs-io/system/archive/refs/tags/v0.51.0.tar.gz"
  sha256 "0000000000000000000000000000000000000000000000000000000000000000"
  head "https://github.com/anfs-io/system.git", branch: "main"

  # anfs-core at the same release (the anfs command, ppm, stm, the library); git, which agents
  # commit with and the sources are cloned with (Homebrew's own requirement too, named here as
  # anfs's)
  depends_on "anfs-io/tap/anfs-core"
  depends_on "git"

  def install
    # the anfs layer's setup file, linked to <prefix>/share/anfs/setup.d beside anfs-core's bin/
    # and lib/: `anfs setup` reads it there (lib/anfs/setup.sh, _setup_layers)
    (share/"anfs/setup.d").install "distro/share/anfs/setup.d/anfs.yml"
  end

  def caveats
    <<~EOS
      Set up this machine's anfs (the sources, the toolkit's packages and herdr-core):
        anfs setup
      anfs writes nothing into your shell's config. For completion and helpers, add to your rc:
        eval "$(anfs shell init zsh)"   # or bash
    EOS
  end

  test do
    assert_path_exists share/"anfs/setup.d/anfs.yml"
    assert_match "anfs/system", (share/"anfs/setup.d/anfs.yml").read
    assert_match version.to_s, shell_output("#{formula_opt_bin("anfs-io/tap/anfs-core")}/anfs --version")
  end
end
