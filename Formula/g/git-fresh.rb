class GitFresh < Formula
  desc "Utility to keep git repos fresh"
  homepage "https://github.com/imsky/git-fresh"
  url "https://github.com/imsky/git-fresh/archive/refs/tags/v1.13.0.tar.gz"
  sha256 "7043aaf2bf66dade7d06ebcf96e5d368c4910c002b7b00962bd2bd24490ce2dc"
  license "MIT"

  bottle do
    rebuild 1
    manifest_sha256 "da3c3d3a1c778c20a288a9f8cb7ae37cefbdf85cbee22e4e4d37a692aed40794"
    sha256 cellar: :any_skip_relocation, all: "2ef148bdcba28587b794c4a63178151165c088648dcedda3fc6ecb1bd1ecf09e"
  end

  deny_network_access!

  def install
    system "./install.sh", bin
    man1.install "git-fresh.1"
  end

  test do
    ENV["GIT_CONFIG_GLOBAL"] = "#{testpath}/.gitconfig"

    system "git", "config", "--global", "init.defaultBranch", "master"
    system bin/"git-fresh", "-T"
  end
end
