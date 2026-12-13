class SpringCompletion < Formula
  desc "Bash completion for Spring"
  homepage "https://github.com/jacaetevha/spring_bash_completion"
  url "https://github.com/jacaetevha/spring_bash_completion/archive/refs/tags/v0.0.1.tar.gz"
  sha256 "a97b256dbdaca894dfa22bd96a6705ebf4f94fa8206d05f41927f062c3dd60bf"
  license "Unlicense"
  head "https://github.com/jacaetevha/spring_bash_completion.git", branch: "master"

  bottle do
    rebuild 1
    manifest_sha256 "a42df92b321ac863a31f4879938004882829ee0bc1f34b99328de73ea6c8affd"
    sha256 cellar: :any_skip_relocation, all: "14ca46e1451833afe4d3af335dd30d72ef66a7a2ae9bb934eebb812397e112b5"
  end

  deny_network_access!

  def install
    bash_completion.install "spring.bash" => "spring"
  end

  test do
    assert_match "-F _spring",
      shell_output("bash -c 'source #{bash_completion}/spring && complete -p spring'")
  end
end
