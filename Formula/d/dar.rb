class Dar < Formula
  desc "Backup directory tree and files"
  homepage "http://dar.linux.free.fr/doc/index.html"
  url "https://downloads.sourceforge.net/project/dar/dar/2.8.7/dar-2.8.7.tar.gz"
  sha256 "acac1e9eb6b316464fe005b97f00e1aa3a62602223d27ac300e2647402706404"
  license "GPL-2.0-or-later"

  livecheck do
    url :stable
    regex(%r{url=.*?/dar[._-]v?(\d+(?:\.\d+)+)\.t}i)
  end

  bottle do
    manifest_sha256 "07a6950e68ad1f5a395d3ab95f024f10d58848d8c8a410de3beac3c436c01819"
    sha256 arm64_golden_gate: "0f454460c86761c23a3151bbc19264c4d7a70e24404c3adb835a0e5a17f6b775"
    sha256 arm64_tahoe:       "e81661dd80c4cf7d4f9e36e639d7324bb23f0447c1291c47262acd89a371993b"
    sha256 arm64_sequoia:     "8a75995d1757208e5580184e64acc92f11b2e9f7570f53515085921747cfdebd"
    sha256 arm64_linux:       "6baa3debeb87f3f5b288c9099813d769edf075208ea6e84be57ddbc4a52b81f0"
    sha256 x86_64_linux:      "280ba40d99e6e1cb4b093fd9a6f86da61d9cc732bfe52491569e190fb0b1fd5c"
  end

  depends_on "argon2"
  depends_on "libgcrypt"
  depends_on "libgpg-error"
  depends_on "lz4"
  depends_on "lzo"
  depends_on "xz"
  depends_on "zstd"
  uses_from_macos "bzip2"

  on_macos do
    depends_on "gettext"
  end

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    system "./configure", "--prefix=#{prefix}",
                          "--disable-build-html",
                          "--disable-dar-static",
                          "--disable-dependency-tracking",
                          "--enable-mode=64"
    system "make", "install"
  end

  test do
    mkdir "Library"
    system bin/"dar", "-c", "test", "-R", "./Library"
    system bin/"dar", "-d", "test", "-R", "./Library"
  end
end
