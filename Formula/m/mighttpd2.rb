class Mighttpd2 < Formula
  desc "HTTP server"
  homepage "https://kazu-yamamoto.github.io/mighttpd2/"
  url "https://hackage.haskell.org/package/mighttpd2-4.0.13/mighttpd2-4.0.13.tar.gz"
  sha256 "15e43016f70bf9f40b6b96a597ef09cfbe74b6fc69b0b9015213e18901da3e71"
  license "BSD-3-Clause"

  bottle do
    manifest_sha256 "c5921c7fd0f4977e1ee1a46eba312482f6e198e052d287e1695c4fa7bf7c99e4"
    sha256 cellar: :any, arm64_golden_gate: "473b1d9c91cdc29de7af5ee77ea99213c79d1d4055785615e53e9479588df46e"
    sha256 cellar: :any, arm64_tahoe:       "1d1e5f5550d2e5239b2d89085c0903292f476c3a2a598df3924a5d6cd26eab7b"
    sha256 cellar: :any, arm64_sequoia:     "cf9c6e0aafecacb13924fe126cb6bb085a21a01d10c6c1a039c3d1d5f815bb71"
    sha256 cellar: :any, arm64_linux:       "8c6c094bff1b41638201e8fbe46cfd410be2847bb4cfde7815bcec9772f640e5"
    sha256 cellar: :any, x86_64_linux:      "af022289b25a7d94a96e43011cf69d5228180ca85a063b6cf19fc17399b160a8"
  end

  depends_on "cabal-install" => :build
  depends_on "ghc" => :build
  depends_on "gmp"

  uses_from_macos "libffi"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  # Workaround to build aeson with GHC 9.14, https://github.com/haskell/aeson/issues/1155
  def cabal_args = ["--flags=tls", "--allow-newer=base,containers,template-haskell"]

  def fetch
    system "cabal", "v2-update"
    system "cabal", "v2-install", "--only-download", *cabal_args, *std_cabal_v2_args
  end

  def install
    system "cabal", "v2-install", *cabal_args, *std_cabal_v2_args
  end

  test do
    system bin/"mighty-mkindex"
    assert_predicate testpath/"index.html", :file?
  end
end
