class Antigen < Formula
  desc "Plugin manager for zsh, inspired by oh-my-zsh and vundle"
  homepage "https://github.com/zsh-users/antigen"
  url "https://github.com/zsh-users/antigen/releases/download/v2.3.0/v2.3.0.tar.gz"
  sha256 "fc93d4d96fa0f017a1032ffc9b2d072ec53227ee6c4b6940c96b40ef7a766c78"
  license "MIT"
  head "https://github.com/zsh-users/antigen.git", branch: "develop"

  bottle do
    manifest_sha256 "5a629e5d1869cb5a85a18195d256616eae3207d5af9537874b1de7b289e7579f"
    sha256 cellar: :any_skip_relocation, all: "2d836ddb02f69b5e6d8701ae060c3f1ce0da53ac937d9998fe304a6f76d09920"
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
