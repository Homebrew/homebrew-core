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
    manifest_sha256 "45224664d7224a5267006e409c5abaa1b3b1eebba9562b46a2ea0b90920f020e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0972d46f2d8a927629331610109f4658cd7f06b925d3f3627fcb3a160a7ed43a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0972d46f2d8a927629331610109f4658cd7f06b925d3f3627fcb3a160a7ed43a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0972d46f2d8a927629331610109f4658cd7f06b925d3f3627fcb3a160a7ed43a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7162425344c42c4f7e8c3dfc49612509f6021289c47759cbaec31e66b566e05f"
    sha256 cellar: :any,                 x86_64_linux:      "abe95e8838d6a76af0e451f67e2f0239bdd02f786e6629142669e97c44898b00"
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
