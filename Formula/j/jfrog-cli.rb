class JfrogCli < Formula
  desc "Command-line interface for JFrog products"
  homepage "https://docs.jfrog.com/integrations/docs/jfrog-cli"
  url "https://github.com/jfrog/jfrog-cli/archive/refs/tags/v2.139.0.tar.gz"
  sha256 "dc9b768818c0032f80749f521e504587d48e2c9b7be07495c9b821b272f734ad"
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
    manifest_sha256 "76d85031b0ffccbee1ef29d50ee51f7adc1a5f2fb6e2cce885de074e2d35648e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d63b27aabd46778df7b299119633074a2d9dc1fcf828dbdab1dc0118593289e9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d63b27aabd46778df7b299119633074a2d9dc1fcf828dbdab1dc0118593289e9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d63b27aabd46778df7b299119633074a2d9dc1fcf828dbdab1dc0118593289e9"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8b067268685d766b8bb407dc764ffd99e95e01544a4c28c20af99a8754284c9e"
    sha256 cellar: :any,                 x86_64_linux:      "e2a5157e7b5dd671b41d0286dddcf2c3fd7b505cce7629bc024f966c5088a66f"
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
