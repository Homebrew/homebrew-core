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
    manifest_sha256 "0b3b91e1615b9252417d82aca73e21900470990e751016558aefd1974a8e6ecf"
    sha256 cellar: :any_skip_relocation, all: "9078621c3beee5465f02ba37af8b2f67a6d3b2f36c12051ca3ad252b18261f74"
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
