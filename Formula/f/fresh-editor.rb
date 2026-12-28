class FreshEditor < Formula
  desc "Text editor for your terminal: easy, powerful and fast"
  homepage "https://sinelaw.github.io/fresh/"
  url "https://github.com/sinelaw/fresh/archive/refs/tags/v0.5.13.tar.gz"
  sha256 "a14a1d122f0fafe461ec3946b37629fbe318593c6598b4f7d3dba80aafd3b1cc"
  license "GPL-3.0-or-later"

  bottle do
    manifest_sha256 "610eaaaecc80e6efa4915ed6935400c0dd4e33917f42a7ba41dcaab713dcbf3d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "31179129ea7c26cbb59f3ff62899a0ca376148df9fa2a826247c2fd6a88164e2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "dae84e2d6f0c22bc38ac2f1071f7e5fca7dd783d0c410f39e7fde16f92b0da99"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e87fc806452573d2cf135e607b935d67eb86ac016a10476133c2b6289114d648"
    sha256 cellar: :any,                 arm64_linux:       "6e9634fdc680af4bd114537918a166547fbb37ae5b5116491dfaa693ebba5c12"
    sha256 cellar: :any,                 x86_64_linux:      "0473aadb009fe336fe45cadc48e9745199ca0eeb934336131813226186d55ef1"
  end

  depends_on "rust" => :build

  uses_from_macos "llvm" => :build # for libclang to build rquickjs-sys

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/fresh-editor")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/fresh --version")
    assert_equal "high-contrast", JSON.parse(shell_output("#{bin}/fresh --dump-config"))["theme"]
  end
end
