class Infisical < Formula
  desc "CLI for Infisical"
  homepage "https://infisical.com/docs/cli/overview"
  url "https://github.com/Infisical/cli/archive/refs/tags/v0.46.5.tar.gz"
  sha256 "20b7e168329bc88658e2167f33fc3257a394fe3c70d621c2a82c2f5efdc60992"
  license "MIT"
  head "https://github.com/Infisical/cli.git", branch: "main"

  bottle do
    manifest_sha256 "9cd406b8706c1e646b45eb78211e5d714aeaeaa9d047ecd4ae3a713e9b8fb03e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "feb7a4c0231b7f76b2ace238b5b69f0a28a3554e16a1d3d3252f406e8c1a8bc3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "feb7a4c0231b7f76b2ace238b5b69f0a28a3554e16a1d3d3252f406e8c1a8bc3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "feb7a4c0231b7f76b2ace238b5b69f0a28a3554e16a1d3d3252f406e8c1a8bc3"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9d42b698d2f16ce2e2f9f71953bdfab245a170e032c092cb286efafa3785b02b"
    sha256 cellar: :any,                 x86_64_linux:      "18df024389d480c32416e6bf2ec1e9f3e4425ddad7b3c1b952bf2e9de5f4f466"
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
