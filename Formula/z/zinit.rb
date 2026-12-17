class Zinit < Formula
  desc "Flexible and fast Zsh plugin manager"
  homepage "https://zdharma-continuum.github.io/zinit/wiki/"
  url "https://github.com/zdharma-continuum/zinit/archive/refs/tags/v3.17.2.tar.gz"
  sha256 "e82c6ecb9694868be6aec7a3b97db2889b10efdaeaa65b51cb2cb1c120107d3b"
  license "MIT"
  head "https://github.com/zdharma-continuum/zinit.git", branch: "main"

  bottle do
    manifest_sha256 "1b0481e1d9cd25fbbce3570c7e08a7fae31a6ec4e3b4bb0cf1f49cbfb4f5e64d"
    sha256 cellar: :any_skip_relocation, all: "d72543217b842908b9eb1343af62de6dd5c33766c1d691437e2ec29893de5261"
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
