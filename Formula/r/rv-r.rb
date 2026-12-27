class RvR < Formula
  desc "Declarative R package manager"
  homepage "https://a2-ai.github.io/rv-docs/"
  url "https://github.com/A2-ai/rv/archive/refs/tags/v0.24.0.tar.gz"
  sha256 "668b4afb88319f8bb3799a6de5cd5208726caacedef603f223d12e44d905ebf7"
  license "MIT"

  bottle do
    manifest_sha256 "a2aa945541fd0a663a348f06a3d02e19b6c17973f011550c06cf2b3361a5a7ea"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c32c2aababb5de22cc8907ab3b3a37135212493334bc49560d8fb4dbf8356366"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "67a34f8935c549c8e9f317075fa0ac73f63d356962df44514c97791f085f058d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e1e42ccfac9ff9af998f4869a277f399769a53c6d903c46be6827673d3b51df9"
    sha256 cellar: :any,                 arm64_linux:       "1424c6c9c2ba2890b1d455f67e603880d0a50fa8822ef54a00cd3eba92b8ede5"
    sha256 cellar: :any,                 x86_64_linux:      "b5c77e0e18cee43d4a68fa83817c8ecda5b265f492cdb874197e7a84897f9d27"
  end

  depends_on "rust" => :build
  depends_on "r" => :test

  conflicts_with "rv", because: "both install `rv` binary"

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(features: "cli")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/rv --version")
    system bin/"rv", "init"
    assert_path_exists "rproject.toml"
  end
end
