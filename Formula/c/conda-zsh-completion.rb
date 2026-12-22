class CondaZshCompletion < Formula
  desc "Zsh completion for conda"
  homepage "https://github.com/conda-incubator/conda-zsh-completion"
  url "https://github.com/conda-incubator/conda-zsh-completion/archive/refs/tags/v0.13.tar.gz"
  sha256 "ec0c0665a4051baa25e6ca6a4d7c2aea6bad9684914b766dc404edd32a167a66"
  license "BSD-3-Clause"
  head "https://github.com/conda-incubator/conda-zsh-completion.git", branch: "main"

  bottle do
    rebuild 1
    manifest_sha256 "e0b41d4bce4cdf3384e4a411417eb140d0262860c74a83bc12d68a764d51f5ac"
    sha256 cellar: :any_skip_relocation, all: "cc7870533ae51d9bb2863ae7876af9b20804e5a85932cd32fcc81a2c58c086fe"
  end

  uses_from_macos "zsh" => :test

  deny_network_access!

  def install
    inreplace "_conda", "/opt/homebrew", HOMEBREW_PREFIX
    zsh_completion.install "_conda"
  end

  test do
    assert_match(/^_conda \(\) \{/,
      shell_output("zsh -c 'fpath=(#{zsh_completion} $fpath); autoload _conda; which _conda'"))
  end
end
