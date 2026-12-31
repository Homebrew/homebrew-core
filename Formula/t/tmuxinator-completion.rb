class TmuxinatorCompletion < Formula
  desc "Shell completion for Tmuxinator"
  homepage "https://github.com/tmuxinator/tmuxinator"
  url "https://github.com/tmuxinator/tmuxinator/archive/refs/tags/v3.6.0.tar.gz"
  sha256 "3718bab230ce1b69077f75357043d9ac5c7391c2b630dfad00899481b4f5281d"
  license "MIT"
  compatibility_version 1
  head "https://github.com/tmuxinator/tmuxinator.git", branch: "master"

  livecheck do
    formula "tmuxinator"
  end

  bottle do
    manifest_sha256 "3cba2524574fd67ce8a4bbfca5b3ed26b99d784350fcb6fe20526c82452ec690"
    sha256 cellar: :any_skip_relocation, all: "615b204ba77dd7510244f8c6688e91a2dd4289c28389feb6bd487b7259c486af"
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
