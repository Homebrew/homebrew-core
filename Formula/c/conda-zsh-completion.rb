class CondaZshCompletion < Formula
  desc "Zsh completion for conda"
  homepage "https://github.com/conda-incubator/conda-zsh-completion"
  url "https://github.com/conda-incubator/conda-zsh-completion/archive/refs/tags/v0.13.tar.gz"
  sha256 "ec0c0665a4051baa25e6ca6a4d7c2aea6bad9684914b766dc404edd32a167a66"
  license "BSD-3-Clause"
  head "https://github.com/conda-incubator/conda-zsh-completion.git", branch: "main"

  bottle do
    manifest_sha256 "05f6f19380d9da83e4a008172b110d1458af9c14713ce897c1a4a418583ef038"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "651eed6c2e383e419c64a5acff74cae37d82534f7f2e99070ba598347ec254a7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "651eed6c2e383e419c64a5acff74cae37d82534f7f2e99070ba598347ec254a7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "651eed6c2e383e419c64a5acff74cae37d82534f7f2e99070ba598347ec254a7"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "20d7271785c5f0b9f919bce3a594c62c0fbbe6b55468ccad1905639f7e9e92ef"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "20d7271785c5f0b9f919bce3a594c62c0fbbe6b55468ccad1905639f7e9e92ef"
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
