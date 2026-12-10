class TmuxinatorCompletion < Formula
  desc "Shell completion for Tmuxinator"
  homepage "https://github.com/tmuxinator/tmuxinator"
  url "https://github.com/tmuxinator/tmuxinator/archive/refs/tags/v3.4.3.tar.gz"
  sha256 "b96f1824ac05e9f7f21cdd01415257123cf47427d1ab6d3bbdd3a3ace6b0e804"
  license "MIT"
  compatibility_version 1
  head "https://github.com/tmuxinator/tmuxinator.git", branch: "master"

  livecheck do
    formula "tmuxinator"
  end

  bottle do
    manifest_sha256 "1aba2ae2e274fdd21f23cbdffed9217eaec1874601fa45f80e8649db7b9202a5"
    sha256 cellar: :any_skip_relocation, all: "0851ba1265444a260a9a0122be1d8a6bda30ae1e9034bd8ff87c48cf6b9e6020"
  end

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
