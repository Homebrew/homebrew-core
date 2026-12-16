class Hpack < Formula
  desc "Modern format for Haskell packages"
  homepage "https://github.com/sol/hpack"
  url "https://hackage.haskell.org/package/hpack-0.39.6/hpack-0.39.6.tar.gz"
  sha256 "267459c3961bf66428a1570a71b3aac577c11a07b775b91872282634418ea936"
  license "MIT"
  compatibility_version 1
  head "https://github.com/sol/hpack.git", branch: "main"

  bottle do
    rebuild 2
    manifest_sha256 "188b699956998a16d8bbae6c6cbf23a68fda0d368259388cce420802647df0f2"
    sha256 cellar: :any, arm64_golden_gate: "f6470e1a2e76d5109bc259dd087fdce5afe8d4f461487d9de2dc7cd89ec85d54"
    sha256 cellar: :any, arm64_tahoe:       "5b5fdcd9f9354bf89fd68e55185d5d2ceea485db80b31bd5a984bc47da2e1f65"
    sha256 cellar: :any, arm64_sequoia:     "4c137cbe3e3a90aa4c656cdea263ae7bcb84f71610b3ad0315215ea5003602e8"
    sha256 cellar: :any, arm64_linux:       "803061de872158a3848016509868d0c1593678fc315b00c78b7b9049cfceeaab"
    sha256 cellar: :any, x86_64_linux:      "85ff493c56008bcb151559ba99451412b55d65088ff941bd8e9a3e7789b4092e"
  end

  depends_on "cabal-install" => :build
  depends_on "ghc" => :build
  depends_on "gmp"
  depends_on "libyaml"

  uses_from_macos "libffi"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    system "cabal", "v2-configure", "--constraint=libyaml +system-libyaml"
    system "cabal", "v2-update"
    system "cabal", "v2-install", "--only-download", *std_cabal_v2_args
  end

  def install
    system "cabal", "v2-install", *std_cabal_v2_args
  end

  # Testing hpack is complicated by the fact that it is not guaranteed
  # to produce the exact same output for every version.  Hopefully
  # keeping this test maintained will not require too much churn, but
  # be aware that failures here can probably be fixed by tweaking the
  # expected output a bit.
  test do
    (testpath/"package.yaml").write <<~YAML
      name: homebrew
      dependencies: base
      library:
        exposed-modules: Homebrew
    YAML
    expected = <<~CABAL
      name:           homebrew
      version:        0.0.0
      build-type:     Simple

      library
        exposed-modules:
            Homebrew
        other-modules:
            Paths_homebrew
        build-depends:
            base
        default-language: Haskell2010
    CABAL

    system bin/"hpack"

    # Skip the first lines because they contain the hpack version number.
    assert_equal expected, (testpath/"homebrew.cabal").read.lines[6..].join
  end
end
