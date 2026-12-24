class Upterm < Formula
  desc "Instant terminal sharing"
  homepage "https://upterm.dev"
  url "https://github.com/owenthereal/upterm/archive/refs/tags/v0.41.1.tar.gz"
  sha256 "f5d5cc664b2859e67cb6437206daebee28b14b4a22be8fa3991e9a8c809b291d"
  license "Apache-2.0"
  head "https://github.com/owenthereal/upterm.git", branch: "master"

  bottle do
    rebuild 1
    manifest_sha256 "5efbdcf0e485d1f699d4950c76be52c054481177769008c5f2f9ef3550f2208f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "31e5d7254df8fc93ab01bb243b2ae8d73da7931b98de9e2c15f77c7a11480b3d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c2e3e2f412b4ca5a14bf8b94367e03b4662446c7d43566c5b52027e533364355"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e4ef95f9fddd361ccf37d1b457e5c3e1a2d75018943086c1b35085d21a02271d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "fb6aee5ee31a0ccd443f6ad15552ff7bae2891b74a9e94718a99b1139bd782f1"
    sha256 cellar: :any,                 x86_64_linux:      "1cfc644521a694d0876165ac09214419ca1e3d8e6c5818d1c93f8abee7936b84"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/owenthereal/upterm/internal/version.Version=#{version}
      -X github.com/owenthereal/upterm/internal/version.Date=#{time.iso8601}
    ]

    %w[upterm uptermd].each do |cmd|
      system "go", "build", *std_go_args(output: bin/cmd, ldflags:), "./cmd/#{cmd}"
      generate_completions_from_executable(bin/cmd, shell_parameter_format: :cobra)
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/upterm version")
    assert_match version.to_s, shell_output("#{bin}/uptermd version")

    output = shell_output("#{bin}/upterm config view")
    assert_match "# Upterm Configuration File", output
    assert_match "server: ssh://uptermd.upterm.dev:22", output
  end
end
