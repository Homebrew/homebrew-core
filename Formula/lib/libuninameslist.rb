class Libuninameslist < Formula
  desc "Library of Unicode names and annotation data"
  homepage "https://github.com/fontforge/libuninameslist"
  url "https://github.com/fontforge/libuninameslist/releases/download/20261216/libuninameslist-dist-20261216.tar.gz"
  sha256 "a6a4120c1884b87564aba99b5d4b34dceefd5f11a00738020b3bc917be34274a"
  license "BSD-3-Clause"
  compatibility_version 1

  livecheck do
    url :stable
    regex(/v?(\d+(?:\.\d+)*)/i)
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "abe86c2a9d2fd22ad91058bd95cc1168c43ce62cf36e2337c9cbfc5b9f84c31d"
    sha256 cellar: :any, arm64_golden_gate: "ee0083dfa4b308c4d273d15274f7f595acacaabe5c0c07bb6f3f6e3480c95887"
    sha256 cellar: :any, arm64_tahoe:       "fc3bb86385695331eacc17bbcdc3d877c26bba6bdcb248840c86f1c71fd05d73"
    sha256 cellar: :any, arm64_sequoia:     "05b74daf15a5a95321520a046fd02c487363b7c9c5a2b3a7ffa972e61831b9f6"
    sha256 cellar: :any, arm64_linux:       "f7c3a96ec8b8fcc6aba09fd508887459befc470a17ed35606d7b360169886499"
    sha256 cellar: :any, x86_64_linux:      "1bf051ad966253cd30944d8cd6a7cca31edfe5d99aab01ef8558ec816f5bfdbc"
  end

  head do
    url "https://github.com/fontforge/libuninameslist.git", branch: "master"

    depends_on "autoconf" => :build
    depends_on "automake" => :build
    depends_on "libtool" => :build
  end

  deny_network_access!

  def install
    if build.head?
      system "autoreconf", "--force", "--install", "--verbose"
      system "automake"
    end

    system "./configure", "--prefix=#{prefix}"
    system "make", "install"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <uninameslist.h>

      int main() {
        (void)uniNamesList_blockCount();
        return 0;
      }
    C
    system ENV.cc, "test.c", "-I#{include}", "-L#{lib}", "-luninameslist", "-o", "test"
    system "./test"
  end
end
