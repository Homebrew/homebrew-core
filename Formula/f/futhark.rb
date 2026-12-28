class Futhark < Formula
  desc "Data-parallel functional programming language"
  homepage "https://futhark-lang.org/"
  url "https://github.com/diku-dk/futhark/archive/refs/tags/v1.0.1.tar.gz"
  sha256 "79fc0f9aa1112a83f67077bbe098451ff7b0cc3b7019881ddbbad32ae3ea299e"
  license "ISC"
  head "https://github.com/diku-dk/futhark.git", branch: "master"

  bottle do
    manifest_sha256 "92c7df8cd1fba09679d9d7a6daf59f18dc91f6c612f283738499b4f38a92f2b9"
    sha256 cellar: :any, arm64_golden_gate: "31ef69f10b05a9e0bdc504da41b2460c9ecbf7634dd06d4f55446b4f000ca145"
    sha256 cellar: :any, arm64_tahoe:       "2e132ecd3142596015a0f31da077cc43b74371c4db778f85dc0274bff55dc8f4"
    sha256 cellar: :any, arm64_sequoia:     "7fda063e7d6a9083f83dacd224fd9d3db7a2194325b93e5a4f1b6805216f4df3"
    sha256 cellar: :any, arm64_linux:       "c24f5c817b02949de5cf11e6db931294311da1313f3821b817ac4238e4a09633"
    sha256 cellar: :any, x86_64_linux:      "0e8c3aadc17c0ea57f90a89922e5e46a48f6f697a665e3d941415f0fec2b49b8"
  end

  depends_on "cabal-install" => :build
  depends_on "ghc" => :build
  depends_on "sphinx-doc" => :build
  depends_on "gmp"

  uses_from_macos "libffi"
  uses_from_macos "ncurses"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    system "cabal", "v2-update"
    system "cabal", "v2-install", "--only-download", *std_cabal_v2_args
  end

  def install
    system "cabal", "v2-install", *std_cabal_v2_args

    system "make", "-C", "docs", "man"
    man1.install Dir["docs/_build/man/*.1"]
  end

  test do
    (testpath/"test.fut").write <<~EOS
      def main (n: i32) = reduce (*) 1 (1...n)
    EOS
    system bin/"futhark", "c", "test.fut"
    assert_equal "3628800i32", pipe_output("./test", "10", 0).chomp
  end
end
