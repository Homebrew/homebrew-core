class Infisical < Formula
  desc "CLI for Infisical"
  homepage "https://infisical.com/docs/cli/overview"
  url "https://github.com/Infisical/cli/archive/refs/tags/v0.45.18.tar.gz"
  sha256 "15cf0adeac453158abea6c5b9cca021b98fb008f46b78726202b48ad09115593"
  license "MIT"
  head "https://github.com/Infisical/cli.git", branch: "main"

  bottle do
    manifest_sha256 "9c8ea6eb31cea2ca20138fd7ebf2b9fdf4c1dca3ac36e5ff163d0577eef8c633"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f1499ad346f755b0d319489654fbf9336106e4f1383d49925d64b4b93d22e7e0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f1499ad346f755b0d319489654fbf9336106e4f1383d49925d64b4b93d22e7e0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f1499ad346f755b0d319489654fbf9336106e4f1383d49925d64b4b93d22e7e0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "027bcbe1564d68f0275cfcce714052c61698f2fee8f4c578c999890b08eb2723"
    sha256 cellar: :any,                 x86_64_linux:      "fa4a84e72bf69c3b5f2cc97bd94c16155315544ec876b90b90ef48f33c3fcb6c"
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
