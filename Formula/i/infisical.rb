class Infisical < Formula
  desc "CLI for Infisical"
  homepage "https://infisical.com/docs/cli/overview"
  url "https://github.com/Infisical/cli/archive/refs/tags/v0.45.22.tar.gz"
  sha256 "6a9696724685da860ce2dc66c13b51911136636f4c7cc23abeb97dae05eebcc7"
  license "MIT"
  head "https://github.com/Infisical/cli.git", branch: "main"

  bottle do
    manifest_sha256 "ce2353a32b3e6e69bdaec979c741d34387ad80b85177c5623d3c90d1bfa5806e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7232fb80532ee391b4f11acbd2c2c5979efb9c4f0f5596bc83ffab15dec8ad26"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7232fb80532ee391b4f11acbd2c2c5979efb9c4f0f5596bc83ffab15dec8ad26"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7232fb80532ee391b4f11acbd2c2c5979efb9c4f0f5596bc83ffab15dec8ad26"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "86f1ecc14f1f6b5a5e86fa9f3ee0c9d5ae5a6bb2b18f9278bbded0b5415b627e"
    sha256 cellar: :any,                 x86_64_linux:      "b7fc29c961a557756b80b73dbe692e501191de5aa52b6d8016c90477686f7f4e"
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
