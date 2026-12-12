class TCompletion < Formula
  desc "Completion for CLI power tool for Twitter"
  homepage "https://sferik.github.io/t/"
  url "https://github.com/sferik/x-cli/archive/refs/tags/v5.0.0.tar.gz"
  sha256 "30685de7d87d385a1c74b6ef47732c8b5259fe50f434efd651757e5529cc2fe9"
  license "MIT"
  head "https://github.com/sferik/x-cli.git", branch: "main"

  bottle do
    manifest_sha256 "b0dbb896c0aa33998a2a4d6f0f2cc43e4bfe6f3068155526148d724582734b46"
    sha256 cellar: :any_skip_relocation, all: "8f41fb3b6dcda43958db52bea7f259cddd0272735e4f09eafa61a01637ac9b9d"
  end

  deny_network_access!

  def install
    bash_completion.install "legacy/etc/t-completion.sh" => "t"
    zsh_completion.install "legacy/etc/t-completion.zsh" => "_t"
  end

  test do
    assert_match "-F _t",
      shell_output("bash -c 'source #{bash_completion}/t && complete -p t'")
  end
end
