class Oxvg < Formula
  desc "Fastest SVG toolchain for optimisation, minification, linting, and actions"
  homepage "https://github.com/noahbald/oxvg"
  url "https://github.com/noahbald/oxvg/archive/refs/tags/v0.0.11.tar.gz"
  sha256 "7f4c1c65fc7e4db82b66cc9960afc7df0b3e0a1eb26bfc6870683756462bfbda"
  license "MIT"

  bottle do
    manifest_sha256 "302bd1e024a68d4023d73b51a39bdca07e0ee11167bf8f8805970963e3b683fe"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "33d9b9d1fdca9db0a98a11364a34a9097cedc37d73efb2db68d143ede1850a6f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4558c0911c6064e185015f55134fa71b747170bb6d87e5c51859bc05c5717b7c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ed425126fd2b021155b97455f5119d4e3ad45ec10d75aaa14a20cfe50cf92211"
    sha256 cellar: :any,                 arm64_linux:       "45922232ff63b7d6543a436ea742e1a2fee3d3a3dc4bedf79f9614fdf97db47e"
    sha256 cellar: :any,                 x86_64_linux:      "8526001e312594fe599c8eaa8cd67db4fd292fd317ac56398a2c7f113099023b"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/oxvg")
  end

  test do
    input = '<svg><path d="m0 0l0 1"/></svg>'
    assert_equal '<svg><path d="M0 0v1"/></svg>', pipe_output("#{bin}/oxvg optimise", input, 0)
  end
end
