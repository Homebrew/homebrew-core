class Texmath < Formula
  desc "Haskell library for converting LaTeX math to MathML"
  homepage "https://johnmacfarlane.net/texmath.html"
  url "https://hackage.haskell.org/package/texmath-0.13.5/texmath-0.13.5.tar.gz"
  sha256 "dfd379674a5debc29c42d64fa70696beb421ccc4778e12e192db318b0ff0a4fe"
  license "GPL-2.0-or-later"
  head "https://github.com/jgm/texmath.git", branch: "master"

  bottle do
    manifest_sha256 "0c7444e2da5c7bef10701ef5a14770cb12766cc4b8cb98c0fcdc2a7ee5f91ba1"
    sha256 cellar: :any, arm64_golden_gate: "fcfcf8f53ce0f3bacf331f40dc00987dcd1ca10a4bb11700a6422e9f64462c30"
    sha256 cellar: :any, arm64_tahoe:       "7341d5fdcc26120ba193326084b255f1bd1cbee2607d0d9707f81c6dda4fb56c"
    sha256 cellar: :any, arm64_sequoia:     "de0a23074a5c9b6e8c2943b8e4edc79e6425af37cd7ab557ac8aa130c954c0e5"
    sha256 cellar: :any, arm64_linux:       "1882c894e64f8e70fb84ed43ab0db96772c6254e3eedb33d96391bf131a0d1b0"
    sha256 cellar: :any, x86_64_linux:      "5775876e09f31bb931c629e115eac5bbf57198ab550545b4fecc2a987c21fee1"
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
