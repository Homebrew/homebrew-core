class Futhark < Formula
  desc "Data-parallel functional programming language"
  homepage "https://futhark-lang.org/"
  url "https://github.com/diku-dk/futhark/archive/refs/tags/v0.30.1.tar.gz"
  sha256 "ba508f6e703722cd8c6d1b92e17f37ac14cfb2d2597177c0bb300c2a12beb608"
  license "ISC"
  head "https://github.com/diku-dk/futhark.git", branch: "master"

  bottle do
    manifest_sha256 "73544e887ec7fc24cd44cf8b59f47ce168476e89cc67b6739965adb437df9b02"
    sha256 cellar: :any, arm64_golden_gate: "3bfdf67c9d538ff61faa9b78b052dd1c87c65e9ab78ee91adf293c8703ec1363"
    sha256 cellar: :any, arm64_tahoe:       "2852478e52b96e300f71131dd35af92425ac1a9ff219e84b7d552d3ab9ec5370"
    sha256 cellar: :any, arm64_sequoia:     "26b50b3efea564760b6b839aeae0f4d239af6bf675089d906380c3eef022aa94"
    sha256 cellar: :any, arm64_linux:       "33ac628755aa6ce55b92e768dc501bb7776a23b0e9e01e7fd44535a81dea71fc"
    sha256 cellar: :any, x86_64_linux:      "f7fabb2d98fe679f44ddec225f9c040dad9445119a97e17477717a98b0113649"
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
