class JfrogCli < Formula
  desc "Command-line interface for JFrog products"
  homepage "https://docs.jfrog.com/integrations/docs/jfrog-cli"
  url "https://github.com/jfrog/jfrog-cli/archive/refs/tags/v2.138.1.tar.gz"
  sha256 "ecd4cb20a69a5408d04b0bd98acfd8fba325fd9cf1104a79f009847de6734bc5"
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
    manifest_sha256 "13f4c56c1cace3e7bbed9bc66615c372dd747494041fda637d556f0d56587ec9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a142515a8ac2ee450ae67d53fcd41974602ba4de507c42b69a8be0fdf7f6e345"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a142515a8ac2ee450ae67d53fcd41974602ba4de507c42b69a8be0fdf7f6e345"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a142515a8ac2ee450ae67d53fcd41974602ba4de507c42b69a8be0fdf7f6e345"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c70a167ed740e140e2b3ab7baa8d5521d600674f55f1828d61752911d53aa2d6"
    sha256 cellar: :any,                 x86_64_linux:      "38a74746b5258560b1886a8c15d5b19164a4fe04ee4ece91f7d7725990c4c3d8"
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
