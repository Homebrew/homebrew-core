class Dnsglobe < Formula
  desc "Global DNS propagation checker TUI"
  homepage "https://github.com/514-labs/dnsglobe"
  url "https://github.com/514-labs/dnsglobe/archive/refs/tags/v0.6.0.tar.gz"
  sha256 "78ab8033b3d2c2e6edfd56fe772499b160ba427e829e8e8122c599144c217123"
  license "MIT"
  head "https://github.com/514-labs/dnsglobe.git", branch: "main"

  bottle do
    manifest_sha256 "554e9ce29d605a398a559d3547040c42af9c3f58705b6cebf7e7e188c7d6fd06"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c4da8e6cbd440ca268a0bb67963e45a2d8e2389631f2d50e0cf925bfe19655e1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "90cd96b23944ec3638c2655d06c469374cf9b5e9746944ebcf7d08bfd4587b89"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a67356aa7050d1ac8d6b7e776234878e33550f3afb6ffd060903b79856682ad2"
    sha256 cellar: :any,                 arm64_linux:       "d96b30e9275fe61822c79b420171a0e3b8fc02db46abf4a1796d2245fdf6c9cb"
    sha256 cellar: :any,                 x86_64_linux:      "e16df4bbbd2be6177bafdc8a4cdbba9c1fcce165e319a0bbdf63c552708a274b"
  end

  depends_on "rust" => :build

  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/dnsglobe --version")

    output = shell_output("#{bin}/dnsglobe --once brew.sh")
    assert_match(%r{propagation \(\d+/\d+ responding\)}, output)
  end
end
