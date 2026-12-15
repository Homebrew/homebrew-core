class Texmath < Formula
  desc "Haskell library for converting LaTeX math to MathML"
  homepage "https://johnmacfarlane.net/texmath.html"
  url "https://hackage.haskell.org/package/texmath-0.13.4/texmath-0.13.4.tar.gz"
  sha256 "d25f4095fc12d587249315d03919bf55459be61e2b4b51382d6f406355df13f4"
  license "GPL-2.0-or-later"
  head "https://github.com/jgm/texmath.git", branch: "master"

  bottle do
    manifest_sha256 "b9015f6da1baf69125530903b6df89e758809ac65724f8a3160a48cafb649cda"
    sha256 cellar: :any, arm64_golden_gate: "73016536cbef0ac21c6f1d1125f7e2cf86cec655b3f541e323531ab783f469be"
    sha256 cellar: :any, arm64_tahoe:       "bc6673ceb63af27ea13e135ce32ef83cf368e5ea846b31387460ef35f1552a14"
    sha256 cellar: :any, arm64_sequoia:     "7e199f36c711947097c9e2e674aa7b2fdadb43c44abb5aa2d95b64cb4a71e091"
    sha256 cellar: :any, arm64_linux:       "b3af41671dcb3e220b061487594ae05bfeb969362819a8a2cefa8c9c14777ce2"
    sha256 cellar: :any, x86_64_linux:      "5f5aa08cc81b5e491d0db533e4b9244ed5e9cbec249348247637e060e804cb25"
  end

  depends_on "cabal-install" => :build
  depends_on "ghc" => :build
  depends_on "gmp"

  uses_from_macos "libffi"

  deny_network_access!

  def fetch
    system "cabal", "v2-update"
    system "cabal", "v2-install", "--only-download", "--flags=executable", *std_cabal_v2_args
  end

  def install
    system "cabal", "v2-install", "--flags=executable", *std_cabal_v2_args
  end

  test do
    assert_match "<mn>2</mn>", pipe_output(bin/"texmath", "a^2 + b^2 = c^2", 0)
  end
end
