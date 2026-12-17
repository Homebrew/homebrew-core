class Zinit < Formula
  desc "Flexible and fast Zsh plugin manager"
  homepage "https://zdharma-continuum.github.io/zinit/wiki/"
  url "https://github.com/zdharma-continuum/zinit/archive/refs/tags/v3.17.2.tar.gz"
  sha256 "e82c6ecb9694868be6aec7a3b97db2889b10efdaeaa65b51cb2cb1c120107d3b"
  license "MIT"
  head "https://github.com/zdharma-continuum/zinit.git", branch: "main"

  bottle do
    manifest_sha256 "f99f7bdfbd48ecbd2185c1d3db1355a9170eaac5f29f568547118f3d226e83a6"
    sha256 cellar: :any_skip_relocation, all: "d58540d6776091654c6e9cbd5036b80f1a1221f2987a4f65cb83803b1a1d6662"
  end

  uses_from_macos "zsh"

  allow_network_access! :test

  def install
    prefix.install Dir["*"]
    man1.install_symlink prefix/"doc/zinit.1"
  end

  def caveats
    <<~EOS
      To activate zinit, add the following to your ~/.zshrc:
        source #{opt_prefix}/zinit.zsh
    EOS
  end

  test do
    system "zsh", "-c", "source #{opt_prefix}/zinit.zsh && zinit load zsh-users/zsh-autosuggestions"
  end
end
