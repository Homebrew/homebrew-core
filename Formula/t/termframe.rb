class Termframe < Formula
  desc "Terminal output SVG screenshot tool"
  homepage "https://github.com/pamburus/termframe"
  url "https://github.com/pamburus/termframe/archive/refs/tags/v0.11.1.tar.gz"
  sha256 "c5c27a4f509b9facb8aca761585f00705daa509e1487a0bb511bbf4851f8e315"
  license "MIT"
  head "https://github.com/pamburus/termframe.git", branch: "main"

  bottle do
    manifest_sha256 "7ff46298161f38a51fd0a96969a202457b9e617aaf0631bab16804df858b2adb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1a84e871738ee5cc85c4a2c03034e8d3f82fb830ba30e0c1133132691dcb0d5f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "02a61589940b41200da8893d41c0a01d4abcd9d197759dfae80c7eb099d09c4e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "39b3e50875809be0bce80588f9896635bcfff60ff512b760fbe0d8d38c326eee"
    sha256 cellar: :any,                 arm64_linux:       "038d973d51b41339b3f4523e319fb801fa26b657e8cb59585b6327256719fa72"
    sha256 cellar: :any,                 x86_64_linux:      "c70e8b2a2726120e971a8713719faaf10920639e55f4e5bad926a859554b6e72"
  end

  depends_on "rust" => :build

  on_linux do
    depends_on "zlib-ng-compat"
  end

  # `test do` block downloads fonts.
  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    system bin/"termframe", "-o", "hello.svg", "--", "echo", "Hello, World"
    assert_path_exists testpath/"hello.svg"
  end
end
