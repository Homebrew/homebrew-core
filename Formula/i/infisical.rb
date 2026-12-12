class Infisical < Formula
  desc "CLI for Infisical"
  homepage "https://infisical.com/docs/cli/overview"
  url "https://github.com/Infisical/cli/archive/refs/tags/v0.45.21.tar.gz"
  sha256 "bd69f35a2a4ff0f830a5c3afab49f8c0fa73c029af4023e18802835095db0fed"
  license "MIT"
  head "https://github.com/Infisical/cli.git", branch: "main"

  bottle do
    manifest_sha256 "ea5874b68697e56a161f16c7cb87a655174ab96a28f4c0ecd8b60b73ea87e622"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "23bb2ba0f15720d1cc6b74fb4c736c5df615dfb5e4ac7543e1dde284c3892603"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "23bb2ba0f15720d1cc6b74fb4c736c5df615dfb5e4ac7543e1dde284c3892603"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "23bb2ba0f15720d1cc6b74fb4c736c5df615dfb5e4ac7543e1dde284c3892603"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "920246b8fb262823bf34545aa3485858d080d5818ef9352c6b5b52c9a2847620"
    sha256 cellar: :any,                 x86_64_linux:      "9f7215691f4c632474e31f0c4bfab2b5daa6dccf96ad5d1259ebb6cc7ca33559"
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
