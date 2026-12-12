class Hlint < Formula
  desc "Haskell source code suggestions"
  homepage "https://github.com/ndmitchell/hlint"
  url "https://hackage.haskell.org/package/hlint-3.11/hlint-3.11.tar.gz"
  sha256 "22203a596f73b9041b7345a5716ab81a3bdcff00abe97ca9d45e8066451fdc76"
  license "BSD-3-Clause"
  head "https://github.com/ndmitchell/hlint.git", branch: "master"

  bottle do
    manifest_sha256 "2ad96b640a9cfdc96bb9d1535858bc082de9e2eb4029b7a27dba280adfd0a074"
    sha256 cellar: :any, arm64_golden_gate: "c830e1d4b17d36fbf4d010d9e8d0ba1a793681d649750b67a953cb0dfb8f348a"
    sha256 cellar: :any, arm64_tahoe:       "2092db02ab11e09058011e5de34862558e325c7e9000eda709c141050ea41aef"
    sha256 cellar: :any, arm64_sequoia:     "8f81932519d68c967069e807c6ac4f61552182f6bcfe835af24ffbecb20eb845"
    sha256 cellar: :any, arm64_linux:       "08fcd85c2284c8113de9aec6d40de7be2441d297d634df3f76a3e54d80abb43c"
    sha256 cellar: :any, x86_64_linux:      "06643aca0e5409fdca1369125dfa87dcc4ce31865a5c09953736975d0740e380"
  end

  depends_on "cabal-install" => :build
  depends_on "ghc@9.12" => :build # GHC 9.14 issue: https://github.com/ndmitchell/hlint/issues/1672
  depends_on "gmp"
  depends_on "libyaml"

  uses_from_macos "libffi"
  uses_from_macos "ncurses"

  deny_network_access!

  def fetch
    system "cabal", "v2-configure", "--constraint=libyaml +system-libyaml"
    system "cabal", "v2-update"
    system "cabal", "v2-install", "--only-download", *std_cabal_v2_args
  end

  def install
    system "cabal", "v2-install", *std_cabal_v2_args
    man1.install "data/hlint.1"
  end

  test do
    (testpath/"test.hs").write <<~HASKELL
      main = do putStrLn "Hello World"
    HASKELL
    assert_match "No hints", shell_output("#{bin}/hlint test.hs")

    (testpath/"test1.hs").write <<~HASKELL
      main = do foo x; return 3; bar z
    HASKELL
    assert_match "Redundant return", shell_output("#{bin}/hlint test1.hs", 1)
  end
end
