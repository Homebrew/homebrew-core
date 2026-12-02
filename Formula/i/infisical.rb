class Infisical < Formula
  desc "CLI for Infisical"
  homepage "https://infisical.com/docs/cli/overview"
  url "https://github.com/Infisical/cli/archive/refs/tags/v0.45.17.tar.gz"
  sha256 "3f0d9b30aa4bc5447a21980aaf3df273f008fa1916dc18ffbc7861e3c7fda459"
  license "MIT"
  head "https://github.com/Infisical/cli.git", branch: "main"

  bottle do
    manifest_sha256 "7fa5fc7c08914a34af09f6651e9574ea936dbf9c048493e8b73e8d77765d6707"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "cff83a6f30fa3cd7f61723c4135022a3bafccb362a4d60814d6321455de8634d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "cff83a6f30fa3cd7f61723c4135022a3bafccb362a4d60814d6321455de8634d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "cff83a6f30fa3cd7f61723c4135022a3bafccb362a4d60814d6321455de8634d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "54512c3bf13e63eba7fcf0ef1c1f629c4dc7ab0ce76e8a2508395c44b747d445"
    sha256 cellar: :any,                 x86_64_linux:      "9ffd2c3e8a7375982695baecab16c94b4577263679dcc783c027ef4dd6d67943"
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
