class Hindent < Formula
  desc "Haskell pretty printer"
  homepage "https://github.com/mihaimaruseac/hindent"
  license "BSD-3-Clause"
  head "https://github.com/mihaimaruseac/hindent.git", branch: "master"

  stable do
    url "https://github.com/mihaimaruseac/hindent/archive/refs/tags/v6.3.0.tar.gz"
    sha256 "2726bdbf137691624997f181c29392f22f8566ebc87c5f82e420adfb0068ef07"

    # GHC 9.14 support
    patch do
      url "https://github.com/mihaimaruseac/hindent/commit/38e5fff0a224dd2137bb6ee4cace6ae792b6a527.patch?full_index=1"
      sha256 "14d79ab840c44d8a1991f38d0d3d34bcd246f3148fa7cfaec1e3c28e1445e91e"
      type :backport
      resolves "https://github.com/mihaimaruseac/hindent/issues/1155"
    end
  end

  bottle do
    rebuild 3
    manifest_sha256 "afdc5deba1e581e74d3beab379aa5f9a1c3df381c2ec5c4a131c0c026f2ba594"
    sha256 cellar: :any, arm64_golden_gate: "2e48bf5eaf65ecdad703c21732e6b801adc21024baaca30632afb02def43a821"
    sha256 cellar: :any, arm64_tahoe:       "c5f85e25327f6ab58b10c46e75f78ef7d2094005f8a29a60489d18c05831fe36"
    sha256 cellar: :any, arm64_sequoia:     "1d3b197db97ed8b53944c2291b4c62aedbca5319cf978f2c9f971bcd61b34f69"
    sha256 cellar: :any, arm64_linux:       "95f53e8e9499d1dc959b27a3b41f108fbf8807c8811fd48a33fe9fb5738f7a26"
    sha256 cellar: :any, x86_64_linux:      "2612f7fb6ba659fa95d59995a1e08762234652e0b5fc42b1f1848eed12ce2fbd"
  end

  depends_on "cabal-install" => :build
  depends_on "ghc" => :build
  depends_on "gmp"
  depends_on "libyaml"

  uses_from_macos "libffi"

  deny_network_access!

  def fetch
    system "cabal", "v2-configure", "--constraint=libyaml +system-libyaml"
    system "cabal", "v2-update"
    system "cabal", "v2-install", "--only-download", *std_cabal_v2_args
  end

  def install
    system "cabal", "v2-install", *std_cabal_v2_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/hindent --version")

    input = <<~HASKELL
      example = case x of Just _ -> "Foo"
    HASKELL
    expected = <<~HASKELL
      example =
        case x of
          Just _ -> "Foo"
    HASKELL

    assert_equal expected, pipe_output("#{bin}/hindent --indent-size 2", input, 0)
  end
end
