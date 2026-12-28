class LaunchctlCompletion < Formula
  desc "Bash completion for Launchctl"
  homepage "https://github.com/CamJN/launchctl-completion"
  url "https://github.com/CamJN/launchctl-completion/archive/refs/tags/v2.1.tar.gz"
  sha256 "f3059bdfe96fef9a52fdf94a02e31faa86d234e748188e236d7f7d7684c974ce"
  license "MIT"

  bottle do
    manifest_sha256 "7e3eb1df93c26ea5af9cc18dd9e8f42ce0b1aff15a5bdeae9a959645138e4508"
    sha256 cellar: :any_skip_relocation, all: "56db74304f0f5933881c9967b31a706a13211d5cc4f771ade1592033d2fde0bc"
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
