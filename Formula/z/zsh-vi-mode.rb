class ZshViMode < Formula
  desc "Better and friendly vi(vim) mode plugin for ZSH"
  homepage "https://github.com/jeffreytse/zsh-vi-mode"
  url "https://github.com/jeffreytse/zsh-vi-mode/archive/refs/tags/v0.15.0.tar.gz"
  sha256 "23aa8c366ffe33beab7e5d50a291367b0b124312f079b2b924003f8ed7cc68c2"
  license "MIT"
  head "https://github.com/jeffreytse/zsh-vi-mode.git", branch: "master"

  bottle do
    manifest_sha256 "409e4fa17ac4b5bc45007121e6204070f14bf15b99f7ebd61c379ad13c3863ee"
    sha256 cellar: :any_skip_relocation, all: "50b99e269de360067e2e4d07f5074e80df5927302c53f3127d9b69c7fd3471f3"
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
