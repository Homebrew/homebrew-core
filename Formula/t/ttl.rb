class Ttl < Formula
  desc "Modern traceroute/mtr-style TUI with hop stats and ASN/geo enrichment"
  homepage "https://github.com/lance0/ttl"
  url "https://github.com/lance0/ttl/archive/refs/tags/v0.27.2.tar.gz"
  sha256 "8e14952e2e1de73a2fd58a717aed6549a952ae10aa270f4aee1e8d12a252d581"
  license "MIT"

  head "https://github.com/lance0/ttl.git", branch: "master"

  bottle do
    manifest_sha256 "4924a5b062905a2d211e61139fa092d0a051cd754ed6338cf60ab26a3ac2b130"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "080c959d7883454bf0032ffea2848274b2dafe3cfa39276b258ac995d564780b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "87a6a232fd546c3e43bf33379426542f050359a571c2a49faea8a9f533dd084b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "dcfe59908c6e9a8de1e20eb3a44f72fa4ff4beec7ee4f0d694d8bf6deed57deb"
    sha256 cellar: :any,                 arm64_linux:       "c13507034b92fa6503d04a3916739e7f5ea490ee90927b63fa76aaf250ac32e6"
    sha256 cellar: :any,                 x86_64_linux:      "d31fbc230a693a3f43ced0bd6dfe39e9f078c3aa83e39d6b864a8149f52c48f0"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
    generate_completions_from_executable(bin/"ttl", shell_parameter_format: "--completions=")
  end

  test do
    assert_match "ttl", shell_output("#{bin}/ttl --help")
    assert_match "Insufficient permissions", shell_output("#{bin}/ttl 127.0.0.1 2>&1", 1)
  end
end
