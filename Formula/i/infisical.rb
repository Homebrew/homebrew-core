class Infisical < Formula
  desc "CLI for Infisical"
  homepage "https://infisical.com/docs/cli/overview"
  url "https://github.com/Infisical/cli/archive/refs/tags/v0.46.4.tar.gz"
  sha256 "f641e35860b71de96f39aaa212d478d35844869b51d43a1dd2b30e9e8265bc95"
  license "MIT"
  head "https://github.com/Infisical/cli.git", branch: "main"

  bottle do
    manifest_sha256 "dfd83beb47c894f9a8119fb2a08bbc48bd935501ea9a4e93e573688b59e41e05"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5eee1e87407dc292e672f6e4769627519b49ec4b5cc5a97f0eccf608dc60e1e1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5eee1e87407dc292e672f6e4769627519b49ec4b5cc5a97f0eccf608dc60e1e1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5eee1e87407dc292e672f6e4769627519b49ec4b5cc5a97f0eccf608dc60e1e1"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f73673aa9d6667cd40028074de144a63bae71f6725e105ee451796b5fce3a113"
    sha256 cellar: :any,                 x86_64_linux:      "88bbc530beba9fd9cc4a23ea362222fbc71eb5a6f294684272422983cb87977b"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[-X github.com/Infisical/infisical-merge/packages/util.CLI_VERSION=#{version}]
    system "go", "build", *std_go_args(ldflags:)

    generate_completions_from_executable(bin/"infisical", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/infisical --version")

    output = shell_output("#{bin}/infisical reset")
    assert_match "Reset successful", output

    output = shell_output("#{bin}/infisical agent 2>&1")
    assert_match "starting Infisical agent", output
  end
end
