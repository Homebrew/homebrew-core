class Infisical < Formula
  desc "CLI for Infisical"
  homepage "https://infisical.com/docs/cli/overview"
  url "https://github.com/Infisical/cli/archive/refs/tags/v0.45.19.tar.gz"
  sha256 "073b33346fc4bdbebffc9105dc4e1bf3edc0630f227f34d31dade47ee554639f"
  license "MIT"
  head "https://github.com/Infisical/cli.git", branch: "main"

  bottle do
    manifest_sha256 "db85f3844d81af3eab0a27e283708d0bcf7cbfd2d914a73e962212217e59a933"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "156167940c42661b24ee0470bd9a46731c72ddf26d8b1c1ab34a2fa5f8347e77"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "156167940c42661b24ee0470bd9a46731c72ddf26d8b1c1ab34a2fa5f8347e77"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "156167940c42661b24ee0470bd9a46731c72ddf26d8b1c1ab34a2fa5f8347e77"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e55b0d6add7ffc18f9d06e780494ec66778d3bd957b963998ac5c6f953d6c014"
    sha256 cellar: :any,                 x86_64_linux:      "da1f87ea090064e40d464c408f20f068bf98c61be2693f23824120c29c93b26f"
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
