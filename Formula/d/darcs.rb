class Darcs < Formula
  desc "Distributed version control system that tracks changes, via Haskell"
  homepage "https://darcs.net/"
  url "https://hackage.haskell.org/package/darcs-2.18.6/darcs-2.18.6.tar.gz"
  sha256 "138948b8ab4f2823fcf82695e06bdea90bdd15d47a2f225ac76f378c217b31b7"
  license "GPL-2.0-or-later"

  bottle do
    rebuild 3
    manifest_sha256 "19abf8825f6dc4027b8898860901a9882bf59e7bdb257f6b260f026974c8fa73"
    sha256 cellar: :any, arm64_golden_gate: "d20671a904d62e1da5f4e79ead1652d06ee82afb92c955bfdda9ab609d2fe7f8"
    sha256 cellar: :any, arm64_tahoe:       "15d6477c7276b36495d448682824d46e22025f40fbc2c06db2b6555b3474e41c"
    sha256 cellar: :any, arm64_sequoia:     "f6e5bd3f5eeab927c43ca8b9c4a5ec1823f27ba058aaa31d66b355a365a16b19"
    sha256 cellar: :any, arm64_sonoma:      "fde15e80ef3f49467e062af834e7d9af58b67f5fe7bd0bb6bc808da699aeb947"
    sha256 cellar: :any, sonoma:            "e3c905d43578cb3e607548eaae2ad32879138bcab5be52bf91a20b1413796a55"
    sha256 cellar: :any, arm64_linux:       "1c21d68b8e4f654c0567ba5b256aaec16bbd69c6d485b11ca2c031213b909675"
    sha256 cellar: :any, x86_64_linux:      "f8b364ca09894409de33e8c24f85546676a0cdec52f05c8ee76f90399ea305f4"
  end

  depends_on "cabal-install" => :build
  depends_on "ghc" => :build
  depends_on "gmp"

  uses_from_macos "libffi"
  uses_from_macos "ncurses"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    # Workaround to build serialise with GHC 9.14, https://github.com/well-typed/cborg/issues/386
    # Also help resolver pick newer aeson for MonadFail fixes
    system "cabal", "v2-configure", "--allow-newer=base", "--constraint=aeson>=1.4.4.0"

    system "cabal", "v2-update"
    system "cabal", "v2-install", "--only-download", *std_cabal_v2_args
  end

  def install
    system "cabal", "v2-install", *std_cabal_v2_args
  end

  test do
    mkdir "my_repo" do
      system bin/"darcs", "init"
      Pathname("foo").write "hello homebrew!"
      system bin/"darcs", "add", "foo"
      system bin/"darcs", "record", "-am", "add foo", "--author=homebrew"
    end
    system bin/"darcs", "get", "my_repo", "my_repo_clone"
    assert_equal "hello homebrew!", (testpath/"my_repo_clone/foo").read
  end
end
