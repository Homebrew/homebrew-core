class ZshViMode < Formula
  desc "Better and friendly vi(vim) mode plugin for ZSH"
  homepage "https://github.com/jeffreytse/zsh-vi-mode"
  url "https://github.com/jeffreytse/zsh-vi-mode/archive/refs/tags/v0.14.0.tar.gz"
  sha256 "0305acf14a28fb45f7cc1f12e45f7985d9ddc78c8c488838f004667b22e44f86"
  license "MIT"
  head "https://github.com/jeffreytse/zsh-vi-mode.git", branch: "master"

  bottle do
    manifest_sha256 "7a33c1b426b4737cf1b5d2882a8167c646bec4c5da46bf2b8abe4e2639d00eae"
    sha256 cellar: :any_skip_relocation, all: "c58b9f5d2ab325135326316e0ccb5b3f975d4cb1094efcbd569ce1a85ae1e9dd"
  end

  uses_from_macos "zsh"

  deny_network_access!

  def install
    pkgshare.install "zsh-vi-mode.zsh"
    pkgshare.install "zsh-vi-mode.plugin.zsh"
  end

  def caveats
    <<~EOS
      To activate the zsh vi mode, add the following line to your .zshrc:
        source #{opt_pkgshare}/zsh-vi-mode.plugin.zsh
    EOS
  end

  test do
    assert_match "zsh-vi-mode",
      shell_output("zsh -c '. #{pkgshare}/zsh-vi-mode.plugin.zsh && zvm_version'")
  end
end
