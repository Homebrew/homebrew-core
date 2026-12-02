class JfrogCli < Formula
  desc "Command-line interface for JFrog products"
  homepage "https://docs.jfrog.com/integrations/docs/jfrog-cli"
  url "https://github.com/jfrog/jfrog-cli/archive/refs/tags/v2.135.0.tar.gz"
  sha256 "6570830de00de88c7bff31dcbd64ab44b077a86d1b9fd9e7077b7ed38077fbe8"
  license "Apache-2.0"
  head "https://github.com/jfrog/jfrog-cli.git", branch: "master"

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  # of the Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "80f834db6aedd5a6ee2bde4de0775bf80b2172d907fc790dcc425a51ffbd6119"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2d0749a848c5eeb5495a1c4b0ca2c542032de417c303160d57dbce2b59009e88"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2d0749a848c5eeb5495a1c4b0ca2c542032de417c303160d57dbce2b59009e88"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2d0749a848c5eeb5495a1c4b0ca2c542032de417c303160d57dbce2b59009e88"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ebb203ca79324c4177c33fa6570a7acec3983bfff8ddf45a5df72eca2a8a6d6b"
    sha256 cellar: :any,                 x86_64_linux:      "505865c857467710a7eb0c2426febe45e334e4cfa6ec631872f2f4e56c71bcf3"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(output: bin/"jf")
    bin.install_symlink "jf" => "jfrog"

    generate_completions_from_executable(bin/"jf", "completion")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/jf -v")
    assert_match version.to_s, shell_output("#{bin}/jfrog -v")
    with_env(JFROG_CLI_REPORT_USAGE: "false", CI: "true") do
      assert_match "build name must be provided in order to generate build-info",
        shell_output("#{bin}/jf rt bp --dry-run --url=http://127.0.0.1 2>&1", 1)
    end
  end
end
