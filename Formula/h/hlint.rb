class Hlint < Formula
  desc "Haskell source code suggestions"
  homepage "https://github.com/ndmitchell/hlint"
  url "https://hackage.haskell.org/package/hlint-3.11/hlint-3.11.tar.gz"
  sha256 "22203a596f73b9041b7345a5716ab81a3bdcff00abe97ca9d45e8066451fdc76"
  license "BSD-3-Clause"
  head "https://github.com/ndmitchell/hlint.git", branch: "master"

  bottle do
    rebuild 1
    manifest_sha256 "f375203d94711cd2c3b8ae3784a640028c11b48dd1f478db00287da78f17bb3c"
    sha256 cellar: :any, arm64_golden_gate: "cf16c93e885085f1eccddcf668d5b13dd345385f0e0f0e38aa69489355b699ec"
    sha256 cellar: :any, arm64_tahoe:       "b2a245237fb9e4fd4208519436a16a37ab4dccd7a2569219454656854ddf0328"
    sha256 cellar: :any, arm64_sequoia:     "ac68fb378c5f50b6854ebffde05968e0b4c10b27f254184c99df61b8fa64514c"
    sha256 cellar: :any, arm64_linux:       "b8b902b8d86c8c3df1d522daba83c108c2675063f95d987f16c127d06c08c4d2"
    sha256 cellar: :any, x86_64_linux:      "7df3ee8b9a59559e0243aca412e7f7f379b6134762cf191c7c253b90d4139900"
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
