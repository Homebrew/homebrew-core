class Infisical < Formula
  desc "CLI for Infisical"
  homepage "https://infisical.com/docs/cli/overview"
  url "https://github.com/Infisical/cli/archive/refs/tags/v0.46.2.tar.gz"
  sha256 "ed738b07cf2e716c937ae0a4b439957bd24d8049501ea986a402832b71fc5a7f"
  license "MIT"
  head "https://github.com/Infisical/cli.git", branch: "main"

  bottle do
    manifest_sha256 "54179d6d8bf840f5f94c08e41d3938cbc3217088e77fe21cd612fd6f7e6f1397"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f8c475a0eb10ce0b5c9d7ca2e4c9906cf2419779204af782872f4888b098dfd7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f8c475a0eb10ce0b5c9d7ca2e4c9906cf2419779204af782872f4888b098dfd7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f8c475a0eb10ce0b5c9d7ca2e4c9906cf2419779204af782872f4888b098dfd7"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "367f57033d4b739e26716960c3cb31808ae7c690881956917371a5d4cd085b8c"
    sha256 cellar: :any,                 x86_64_linux:      "6360f2ab4202bb761150453e992852476742af4b96a4624769fdbba85bbe9a53"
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
