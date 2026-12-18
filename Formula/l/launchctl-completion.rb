class LaunchctlCompletion < Formula
  desc "Bash completion for Launchctl"
  homepage "https://github.com/CamJN/launchctl-completion"
  url "https://github.com/CamJN/launchctl-completion/archive/refs/tags/v2.1.tar.gz"
  sha256 "f3059bdfe96fef9a52fdf94a02e31faa86d234e748188e236d7f7d7684c974ce"
  license "MIT"

  bottle do
    manifest_sha256 "47f929b2df3ef7f1ed19096105e82350637e0f0794582ebfa993b06eecb6d8f2"
    sha256 cellar: :any_skip_relocation, all: "bb5ad864a24035baedca788946f7d39c9d7da36e5a14ab43abf26544ef753e0d"
  end

  deny_network_access!

  def install
    bash_completion.install "launchctl-completion.sh" => "launchctl"
  end

  test do
    assert_match "-F _launchctl",
                 shell_output("bash -c 'source #{bash_completion}/launchctl && complete -p launchctl'")
  end
end
