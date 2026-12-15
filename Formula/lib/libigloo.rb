class Libigloo < Formula
  desc "Generic C framework used and developed by the Icecast project"
  homepage "https://icecast.org/"
  url "https://downloads.xiph.org/releases/igloo/libigloo-0.9.5.tar.gz"
  sha256 "ea22e9119f7a2188810f99100c5155c6762d4595ae213b9ac29e69b4f0b87289"
  license "LGPL-2.0-or-later"
  revision 1

  livecheck do
    url "https://icecast.org/download/"
    regex(/href=.*?libigloo[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "969cb0828b21b7ed0ee042b8b7d2e2dfb4be7f33240ed7e12533894f2101dae1"
    sha256 cellar: :any, arm64_golden_gate: "27312b6eeed9fae11c57ab39d791e0b9e0fd5414a66d37729500b2efc5951970"
    sha256 cellar: :any, arm64_tahoe:       "cc88cf35ee91a27b889a834f69619513381e4c88a3fe620fdf61cee116f708e6"
    sha256 cellar: :any, arm64_sequoia:     "5b7f999acee5ee13d03f613a0d0c133a7b0145d447f3d39afd2c9a401429238d"
    sha256 cellar: :any, arm64_linux:       "6b33f0d4167a54902ccc9252ff56814264c85807faa4dff324600d512c83a1d0"
    sha256 cellar: :any, x86_64_linux:      "66c3e26feff911b328ed8d971de7cb78b48ebb93a8b5a5b765b47037363cb6e1"
  end

  head do
    url "https://gitlab.xiph.org/xiph/icecast-libigloo.git", branch: "master"

    depends_on "autoconf" => :build
    depends_on "automake" => :build
    depends_on "libtool" => :build
  end

  depends_on "pkgconf" => :build
  depends_on "rhash"

  deny_network_access!

  def install
    system "./autogen.sh" if build.head?
    system "./configure", "--disable-silent-rules", *std_configure_args
    system "make", "install"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <stdlib.h>
      #include <igloo/tap.h>

      int main(void) {
        igloo_tap_init();
        igloo_tap_exit_on(igloo_TAP_EXIT_ON_FIN, NULL);
        igloo_tap_fin();
        return EXIT_FAILURE;
      }
    C
    system ENV.cc, "test.c", "-o", "test", "-L#{lib}", "-ligloo"
    system "./test"
  end
end
