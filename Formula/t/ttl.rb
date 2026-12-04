class Ttl < Formula
  desc "Modern traceroute/mtr-style TUI with hop stats and ASN/geo enrichment"
  homepage "https://github.com/lance0/ttl"
  url "https://github.com/lance0/ttl/archive/refs/tags/v0.27.0.tar.gz"
  sha256 "444ff755d8bb7040ced24fe0831fb3a4535d6fd9e60053ad7f56ff4de5cf4eb7"
  license "MIT"

  head "https://github.com/lance0/ttl.git", branch: "master"

  bottle do
    manifest_sha256 "fe8cfb04c29fd88cacbefb4e480f429a40574cd4098b03fbf37f2fc3ae837502"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "764019921faca76c8d2de00f056c915d90883a3d8ea0783f0bd680187f0f4bfc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5256d6d01c5c8c6bda9c227d0e6d9052ec4873fc77bb684f49a74eba5ea520b8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b6fb634b8fc469ac29971dad51a5364feec464951995fb7103cec9bdb3e46ccb"
    sha256 cellar: :any,                 arm64_linux:       "5dda552d6a809e26b166e39a00d2ae9e4a624adc7d769d0861786f1df9f96110"
    sha256 cellar: :any,                 x86_64_linux:      "7ecbe0342822819a36488f301aaa2fb22b1df3e1b9ab9a4f5b6dfbbb3f34fd7e"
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
