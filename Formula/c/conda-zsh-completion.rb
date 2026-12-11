class CondaZshCompletion < Formula
  desc "Zsh completion for conda"
  homepage "https://github.com/conda-incubator/conda-zsh-completion"
  url "https://github.com/conda-incubator/conda-zsh-completion/archive/refs/tags/v0.13.tar.gz"
  sha256 "ec0c0665a4051baa25e6ca6a4d7c2aea6bad9684914b766dc404edd32a167a66"
  license "BSD-3-Clause"
  head "https://github.com/conda-incubator/conda-zsh-completion.git", branch: "main"

  bottle do
    manifest_sha256 "d31c13a5f70fedb8a0301e2536eaa228bb6a00ae8166135c1c34f2e9e73ae526"
    sha256 cellar: :any_skip_relocation, all: "e960cb656df12a852dc6861e660084b853f1eeb3ab3acd8569d78ccb23f699d4"
  end

  uses_from_macos "zsh" => :test

  deny_network_access!

  def install
    zsh_completion.install "_conda"
  end

  test do
    assert_match(/^_conda \(\) \{/,
      shell_output("zsh -c 'fpath=(#{zsh_completion} $fpath); autoload _conda; which _conda'"))
  end
end
