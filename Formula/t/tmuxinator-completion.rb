class TmuxinatorCompletion < Formula
  desc "Shell completion for Tmuxinator"
  homepage "https://github.com/tmuxinator/tmuxinator"
  url "https://github.com/tmuxinator/tmuxinator/archive/refs/tags/v3.4.4.tar.gz"
  sha256 "4271e36b297049db248e47dfdf2fa34bb9c33815cb1a479035fa5c7e969c1b35"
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
