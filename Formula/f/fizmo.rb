class Fizmo < Formula
  desc "Z-Machine interpreter"
  homepage "https://fizmo.spellbreaker.org"
  url "https://fizmo.spellbreaker.org/source/fizmo-0.8.5.tar.gz"
  sha256 "1c259a29b21c9f401c12fc24d555aca4f4ff171873be56fb44c0c9402c61beaa"
  license "BSD-3-Clause"
  revision 4

  livecheck do
    url "https://fizmo.spellbreaker.org/download/"
    regex(%r{href=.*?/fizmo[._-]v?(\d+(?:\.\d+)+)\.t}i)
  end

  bottle do
    rebuild 1
    manifest_sha256 "3766275794d4112cc675b70fb6c6930b129e52c83f37f84818ba80178667076a"
    sha256 arm64_golden_gate: "e94de474747618017d6a62f71bb1d88615e8a6e29a163854085bee71ea677b5d"
    sha256 arm64_tahoe:       "fc5723793a0a995e15b35ac331d9fc794fae32be3e7c0bd33544dc7a1138c4d4"
    sha256 arm64_sequoia:     "4f3ce5900d5d2cc766be526a7699179f42272bfda15fda6e2e3db26cbe70be1a"
    sha256 arm64_linux:       "c1cc698cdef26f5967831e19a4c4ffaa59680c86d9a3d227217f12d0438f06e6"
    sha256 x86_64_linux:      "276f98a35a04ed25c4719ac6a3c847043abf1d521120a688c6cbf06d2c20f5e0"
  end

  depends_on "pkgconf" => :build
  depends_on "freetype"
  depends_on "jpeg-turbo"
  depends_on "libpng"
  depends_on "libsndfile"
  depends_on "libx11"
  depends_on "sdl2-compat"

  uses_from_macos "libxml2"
  uses_from_macos "ncurses"

  # Backport fix for string overflow. Needed for hardened binary on Linux.
  # https://github.com/chrender/libfizmo/commit/1a3a3d9c7e655081c24c091f20832bcb3a4981ec
  patch do
    file "Patches/fizmo/1a3a3d9c7e655081c24c091f20832bcb3a4981ec.diff"
    directory "libfizmo"
    type :backport
    resolves "https://github.com/chrender/fizmo/issues/27"
  end

  deny_network_access!

  def install
    system "./configure", "--disable-silent-rules", *std_configure_args
    system "make", "install"
  end

  test do
    system bin/"fizmo-console", "--help"

    # Unable to test headless ncursew client
    # https://github.com/Homebrew/homebrew-games/pull/366
    # system bin/"fizmo-ncursesw", "--help"
    system bin/"fizmo-sdl2", "--help"
  end
end
