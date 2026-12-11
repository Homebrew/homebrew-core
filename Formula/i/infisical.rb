class Infisical < Formula
  desc "CLI for Infisical"
  homepage "https://infisical.com/docs/cli/overview"
  url "https://github.com/Infisical/cli/archive/refs/tags/v0.45.20.tar.gz"
  sha256 "2c8834247c2a4824fb56a60a4669e04ceff1b22e0202119a4d6b84412fb1c575"
  license "MIT"
  head "https://github.com/Infisical/cli.git", branch: "main"

  bottle do
    manifest_sha256 "cd9b8b2000d6e65e813ad99c3fbcc11b7de108c510af266059565b03406ac5e6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "80dae407887d880d8bc63de9aab42f0214bd88ed03c056a20e6b41edcf219625"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "80dae407887d880d8bc63de9aab42f0214bd88ed03c056a20e6b41edcf219625"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "80dae407887d880d8bc63de9aab42f0214bd88ed03c056a20e6b41edcf219625"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3ba9b176c4e1ddc0de05ae56c41d721ad99e0fb2055f917293e6f25915ccb696"
    sha256 cellar: :any,                 x86_64_linux:      "1a2e5f2877490ac216f4819638d555da62570de7d889fd4fbaf40e08b3181762"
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
