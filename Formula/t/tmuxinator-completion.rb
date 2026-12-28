class TmuxinatorCompletion < Formula
  desc "Shell completion for Tmuxinator"
  homepage "https://github.com/tmuxinator/tmuxinator"
  url "https://github.com/tmuxinator/tmuxinator/archive/refs/tags/v3.5.0.tar.gz"
  sha256 "86d0e8f9362c462bc28963a7598a7a2806eb827822c1637e02c953064ff5cf88"
  license "MIT"
  compatibility_version 1
  head "https://github.com/tmuxinator/tmuxinator.git", branch: "master"

  livecheck do
    formula "tmuxinator"
  end

  bottle do
    manifest_sha256 "7140726142d7b5cb1bacd63747e585f767c5b28a0f576d8d18cd5c960bb221a7"
    sha256 cellar: :any_skip_relocation, all: "8879c2081bcea367b85cd42bb20d2aea767b643dc68774617aa6fca92fa1b053"
  end

  deny_network_access!

  def install
    bash_completion.install "completion/tmuxinator.bash" => "tmuxinator"
    zsh_completion.install "completion/tmuxinator.zsh" => "_tmuxinator"
    fish_completion.install Dir["completion/*.fish"]
  end

  test do
    assert_match "-F _tmuxinator",
      shell_output("bash -c 'source #{bash_completion}/tmuxinator && complete -p tmuxinator'")
  end
end
