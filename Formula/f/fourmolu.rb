class Fourmolu < Formula
  desc "Formatter for Haskell source code"
  homepage "https://fourmolu.github.io/"
  url "https://hackage.haskell.org/package/fourmolu-0.21.1.0/fourmolu-0.21.1.0.tar.gz"
  sha256 "5c7e4cb1b5933c0c158ab177baa43b19e8d9ab71ff4106ee0f7e2ee7a7f7717e"
  license "BSD-3-Clause"
  head "https://github.com/fourmolu/fourmolu.git", branch: "main"

  bottle do
    manifest_sha256 "5a806012d9e546171c5b76a7346ca7dad25ae44e9cc1592fae4be56d18793ba0"
    sha256 cellar: :any, arm64_golden_gate: "31b7346d236728b8b47157267bc376b3dab2ab6a2f8c029f03db0ef328a359dd"
    sha256 cellar: :any, arm64_tahoe:       "5d411e643be8f0a58f888f2f455de641c54d3eecbbc4ef29601aaed86570ec55"
    sha256 cellar: :any, arm64_sequoia:     "67993f1ebf462ff53bb1dd7e4107e7243a32bf6a5d6a4a9e770640117fb5a5e8"
    sha256 cellar: :any, arm64_linux:       "597a73bfe8dabfa6718a344f75c150028f175889eb88affa8b1c49fd393107f4"
    sha256 cellar: :any, x86_64_linux:      "061ab564ba9f58fda32cc2193304926dcbb025112aaa60f2eb47286fec67464c"
  end

  depends_on "cabal-install" => :build
  depends_on "ghc" => :build
  depends_on "gmp"

  uses_from_macos "libffi"

  deny_network_access!

  def fetch
    system "cabal", "v2-update"
    system "cabal", "v2-install", "--only-download", *std_cabal_v2_args
  end

  def install
    system "cabal", "v2-install", *std_cabal_v2_args
  end

  test do
    (testpath/"test.hs").write <<~HASKELL
      foo =
        f1
        p1
        p2 p3

      foo' =
        f2 p1
        p2
        p3

      foo'' =
        f3 p1 p2
        p3
    HASKELL
    expected = <<~HASKELL
      foo =
          f1
              p1
              p2
              p3

      foo' =
          f2
              p1
              p2
              p3

      foo'' =
          f3
              p1
              p2
              p3
    HASKELL
    assert_equal expected, shell_output("#{bin}/fourmolu test.hs")
  end
end
