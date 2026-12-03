class Pyrefly < Formula
  desc "Fast type checker and IDE for Python"
  homepage "https://pyrefly.org/"
  url "https://github.com/pyrefly-org/pyrefly/archive/refs/tags/1.5.1.tar.gz"
  sha256 "26e9d1c340d792437c41798d56a61b1e4426b3f3deed0393492fb06fb21bdeda"
  license "MIT"
  head "https://github.com/pyrefly-org/pyrefly.git", branch: "main"

  bottle do
    manifest_sha256 "0a52ef01a8451b8e116c5abd667a61929fdc301aa1f371f76d50d19668a0bfe9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "df5acbc16bd823fd1ab7d3174810a9b0ba5b1aeb6a7a16b31afc84e3cbf444e0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0a64ce517a6ccb6e7acabdc4e060a60833a2b6c2cc2c2c497796202a9f312ed2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "62de19d8640091ca2e0d5593218e597a429a67668fda28ac5202dd721f7597e4"
    sha256 cellar: :any,                 arm64_linux:       "61c1b7b08d5e8f47e6a4ec4c5926e01464f5bc2fb61201caff64326f0c5ccb78"
    sha256 cellar: :any,                 x86_64_linux:      "f4caca469e16036b413efb1800987f131e2b0bef4dd1461e9a64ed17d3a08801"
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
