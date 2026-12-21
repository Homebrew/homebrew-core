class Ipatool < Formula
  desc "CLI tool for searching and downloading app packages from the iOS App Store"
  homepage "https://github.com/majd/ipatool"
  url "https://github.com/majd/ipatool/archive/refs/tags/v2.8.3.tar.gz"
  sha256 "3cf212a7ef0cc254fe78028f9a0db959a5fb66a9723b118dd8e20fe194e4e2ca"
  license "MIT"
  head "https://github.com/majd/ipatool.git", branch: "main"

  bottle do
    manifest_sha256 "0061b0030d98cd93a26cbc240861f33672e0c4db93a4c5040d6252d1b72e3702"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "bdfa50b67ae3f49a82db5ab41cb926b3810c94c2ebf0099141eeb8b2277866c8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8b6456af4b66bb0004732139d454304a61d95547646ce84e7c68bb7a8ca50d06"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7be90834a6dae82df2d3a6285954788693b121f085efef2aefe4c4460a1cddf1"
    sha256 cellar: :any,                 arm64_linux:       "3fa7d752bb8577f355d9e298b6ef5cd9b4f60a97a0129d0a439173c0f819af6a"
    sha256 cellar: :any,                 x86_64_linux:      "4f365b8333f66b5675753a76282b1ad7a942f403f127e2e3aff44a4d946853c9"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "1"
    system "go", "build", *std_go_args(ldflags: "-X github.com/majd/ipatool/v2/cmd.version=#{version}")

    generate_completions_from_executable(bin/"ipatool", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/ipatool --version")

    output = shell_output("#{bin}/ipatool auth info 2>&1", 1)
    assert_match "failed to get account", output
  end
end
