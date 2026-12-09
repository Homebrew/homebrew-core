class Pyrefly < Formula
  desc "Fast type checker and IDE for Python"
  homepage "https://pyrefly.org/"
  url "https://github.com/pyrefly-org/pyrefly/archive/refs/tags/1.5.3.tar.gz"
  sha256 "57687cdca896e12a40bf0044c44b60f7d0b6459f65bb6b979dca7dc41674b2e8"
  license "MIT"
  head "https://github.com/pyrefly-org/pyrefly.git", branch: "main"

  bottle do
    manifest_sha256 "f102e992cbb954cd16710d509c5a49da9d7601d72033a524e3015fc016c0e8e9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "19aa0cf4e005d95b330a3f6f51d9f2a0352fb0bcec8373e030b3e3d79f813aaf"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "bb9275232de9f74bc06d2aa1987b7b9e391d2c99b9666ee852bd7a4af0c8448e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "bb3d3ee2a00128ac879ff1158915a2257faf2b03a76695a5557d4085932cbcba"
    sha256 cellar: :any,                 arm64_linux:       "7189ad1766618421e3bd0e21464f8195b3a6198e2e57a30105a14b54495b652d"
    sha256 cellar: :any,                 x86_64_linux:      "ec4025cdca649d95751615c43819f5c8e02b93295c295056efec05b2f49fbde5"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "pyrefly")
  end

  test do
    system bin/"pyrefly", "init"
    (testpath/"test.py").write <<~PYTHON
      def hello(name: str) -> int:
          return f"Hello, {name}!"
    PYTHON

    output = shell_output("#{bin}/pyrefly check #{testpath}/test.py 2>&1", 1)
    assert_match "`str` is not assignable to declared return type `int`", output
  end
end
