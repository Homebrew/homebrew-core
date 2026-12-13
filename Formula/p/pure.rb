class Pure < Formula
  desc "Pretty, minimal and fast ZSH prompt"
  homepage "https://github.com/sindresorhus/pure"
  url "https://github.com/sindresorhus/pure/archive/refs/tags/v1.28.5.tar.gz"
  sha256 "616fcbdf0076dd5aeff5bdfd975ffa9d8ffa38926434fe2c6dcf481e545f278e"
  license "MIT"

  bottle do
    manifest_sha256 "7b3dc329ba42ec07e90ff61f5be122e49d11bdd8bcf72252f70128cb28bf3634"
    sha256 cellar: :any_skip_relocation, all: "0fe39b3b575a6139d8f295e80d8ed92ecfcf3a30b742d320a2b10d84b5e17ce0"
  end

  depends_on "zsh" => :test
  depends_on "zsh-async"

  deny_network_access!

  def install
    zsh_function.install "pure.zsh" => "prompt_pure_setup"
  end

  test do
    zsh_command = "setopt prompt_subst; autoload -U promptinit; promptinit && prompt -p pure"
    assert_match "❯", shell_output("zsh -c '#{zsh_command}'")
  end
end
