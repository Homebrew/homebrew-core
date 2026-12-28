class WpCliCompletion < Formula
  desc "Bash completion for Wpcli"
  homepage "https://github.com/wp-cli/wp-cli"
  url "https://github.com/wp-cli/wp-cli/archive/refs/tags/v3.0.1.tar.gz"
  sha256 "a8f85592dccdd509f0002da6c869e84f4367ee63f028d6ec02466d19feea2993"
  license "MIT"
  head "https://github.com/wp-cli/wp-cli.git", branch: "main"

  bottle do
    manifest_sha256 "f4ea56e948f7782598600a76086f076a15781568cf448eeef851548cdd2e3af0"
    sha256 cellar: :any_skip_relocation, all: "6a5dcd92dc448240751c975adae11b9a9d2ca97f5c6fd3a706deb0312132e82a"
  end

  deny_network_access!

  def install
    bash_completion.install "utils/wp-completion.bash" => "wp"
  end

  test do
    assert_match "-F _wp_complete",
      shell_output("bash -c 'source #{bash_completion}/wp && complete -p wp'")
  end
end
