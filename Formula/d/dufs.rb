class Dufs < Formula
  desc "Static file server"
  homepage "https://github.com/sigoden/dufs"
  url "https://github.com/sigoden/dufs/archive/refs/tags/v0.48.0.tar.gz"
  sha256 "c13a4df0ad3aa08929a40fc9538885694e75963fe8a84281ff0acf0fe517eafe"
  license any_of: ["Apache-2.0", "MIT"]

  bottle do
    manifest_sha256 "8d07a4d133b7e4c126c071866e7d59bb8e070214a33742d15d62d37593967a7e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "de0c5149de51bb6b3b2f27851bbb42719b3a49c43e30dbcb34c2a7f44073fad6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "cfeb35f67c722717f0176a19182a5f94414b949de6b887593d956e7d30d33069"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3dc15658eaf3a9c8ed0656c785aa03d121c6427d836d26f9383061978b3d88a4"
    sha256 cellar: :any,                 arm64_linux:       "9037369f3f1adee1be63452fb057da0b7cd9955e2df5289f2b7d63c85cd93b24"
    sha256 cellar: :any,                 x86_64_linux:      "c50f204abe5ce1f76e37e4ed12b3b213c1fe9b1d199d3fbd4cb2385ff9ec2a0d"
  end

  depends_on "rust" => :build

  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args

    generate_completions_from_executable(bin/"dufs", shell_parameter_format: "--completions=")
  end

  test do
    port = free_port
    with_test_process(bin/"dufs", bin.to_s, "-b", "127.0.0.1", "--port", port.to_s, signal: "INT") do
      sleep 2
      read = (bin/"dufs").read
      assert_equal read, shell_output("curl localhost:#{port}/dufs")
    end
  end
end
