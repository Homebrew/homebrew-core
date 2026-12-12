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
    manifest_sha256 "f442f1f729c4820f3a08e4bad3fdeb2ae72fa3e3b33925dc8c9112d1f1e69fda"
    sha256 cellar: :any_skip_relocation, all: "61b54f16e6e2afcda7f87bedbc383456e5d327e53272861386530dc829190ed5"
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
