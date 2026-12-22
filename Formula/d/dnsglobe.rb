class Dnsglobe < Formula
  desc "Global DNS propagation checker TUI"
  homepage "https://github.com/514-labs/dnsglobe"
  url "https://github.com/514-labs/dnsglobe/archive/refs/tags/v0.5.1.tar.gz"
  sha256 "07702c476d0c959cc4a925809aab021dd6706333c8c4e807b4a8eec86e0e5d41"
  license "MIT"
  head "https://github.com/514-labs/dnsglobe.git", branch: "main"

  bottle do
    manifest_sha256 "95b1722fd68dad176a4167a04381902c829b3571e6f76acd1817d5bc98115ba4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a5e51378d3bc8563a41eeff8cd09d5545a4e4d1fd1aa5285add1c44d3c8089c8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6eedd0a41017ab4d83f103f35887c21b3b2a1f3222d308df09e4ec60b7e62db7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e44979eb0d9d464329d0a7cbff730ebc427c3d7e6582173221a3903910ff17ab"
    sha256 cellar: :any,                 arm64_linux:       "114a353027b82741ab5b48c7833b2bc129410e67427640a8001370aac5425d8a"
    sha256 cellar: :any,                 x86_64_linux:      "482a768391e0e7b4b714e203b4c3df4554b54f68acb365b9fa98863f85223d5b"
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
