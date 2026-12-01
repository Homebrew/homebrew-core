class Antigen < Formula
  desc "Plugin manager for zsh, inspired by oh-my-zsh and vundle"
  homepage "https://github.com/zsh-users/antigen"
  url "https://github.com/zsh-users/antigen/releases/download/v2.3.0/v2.3.0.tar.gz"
  sha256 "fc93d4d96fa0f017a1032ffc9b2d072ec53227ee6c4b6940c96b40ef7a766c78"
  license "MIT"
  head "https://github.com/zsh-users/antigen.git", branch: "develop"

  bottle do
    rebuild 2
    manifest_sha256 "a1f8f6e0e13a869ae5af54dca9383598e00a59b963f602b0ea9da5898dc3aa3b"
    sha256 cellar: :any_skip_relocation, all: "3256f387fafd0971b040e466f519ba6be88de0a5d98aec8310b173b8ebfed7a8"
  end

  uses_from_macos "zsh"

  deny_network_access!

  def install
    pkgshare.install "bin/antigen.zsh"
  end

  def caveats
    <<~EOS
      To activate antigen, add the following to your ~/.zshrc:
        source #{HOMEBREW_PREFIX}/share/antigen/antigen.zsh
    EOS
  end

  test do
    (testpath/".zshrc").write "source #{HOMEBREW_PREFIX}/share/antigen/antigen.zsh\n"
    system "zsh", "--login", "-i", "-c", "antigen help"
  end
end
