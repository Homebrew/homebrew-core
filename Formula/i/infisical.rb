class Infisical < Formula
  desc "CLI for Infisical"
  homepage "https://infisical.com/docs/cli/overview"
  url "https://github.com/Infisical/cli/archive/refs/tags/v0.46.1.tar.gz"
  sha256 "b31881f0168bd43fbefbebafd7def50ad954ec50990c9e2ab381fb318f875466"
  license "MIT"
  head "https://github.com/Infisical/cli.git", branch: "main"

  bottle do
    manifest_sha256 "90c331ddc0b5d2fc6298d9c286adf28934a99132f4c9916ba8c9473767b1cc14"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "27a8b452e590f6cba4fcd849530d0044e28a482495e29b27c0764a19135d0b25"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "27a8b452e590f6cba4fcd849530d0044e28a482495e29b27c0764a19135d0b25"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "27a8b452e590f6cba4fcd849530d0044e28a482495e29b27c0764a19135d0b25"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c8278e65aadee2c7c496811d0d305619e19984b170f31fb4ae622f8f6ed876fd"
    sha256 cellar: :any,                 x86_64_linux:      "2d65d796aef34e2b01aeda9922a8e41c2e922b88440d77c90319f09870e6576e"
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
