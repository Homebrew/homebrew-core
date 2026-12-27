class Librevenge < Formula
  desc "Base library for writing document import filters"
  homepage "https://sourceforge.net/p/libwpd/wiki/librevenge/"
  url "https://downloads.sourceforge.net/project/libwpd/librevenge/librevenge-0.0.7/librevenge-0.0.7.tar.xz"
  sha256 "8ffaf60e29ba53a2becb662502987044d718cd5a79ee0dee173a8839b0f31360"
  license any_of: ["LGPL-2.1-or-later", "MPL-2.0"]
  compatibility_version 1

  livecheck do
    url "https://sourceforge.net/projects/libwpd/rss?path=/librevenge"
    regex(%r{url=.*?/librevenge[._-]v?(\d+(?:\.\d+)+)\.t}i)
  end

  bottle do
    manifest_sha256 "c0076c018a3e26bfa6389eef3dc0c556b6901696ec7475ddf59754cd9a4531cb"
    sha256 cellar: :any, arm64_golden_gate: "942aeaaacf235fc44289ab679714af36ed8c19568ee4f4be928324e554759ed9"
    sha256 cellar: :any, arm64_tahoe:       "dab486186ab2968f7b930e308e7d12925d6dc9dbf492368be2c6498dd83a7374"
    sha256 cellar: :any, arm64_sequoia:     "417eafb7d6500b9473b0af3f54743440fe834ec6a1a93a30c508db3e483810e1"
    sha256 cellar: :any, arm64_linux:       "f95dbcf3925bfd3830a09c22a4f7a6bc2d17f9e86c4e4114a71827a44e736953"
    sha256 cellar: :any, x86_64_linux:      "8b87b365db0d43e8043204cd561e23f5f0af1f235c5878d2edbf44ef8ab44753"
  end

  depends_on "boost" => :build
  depends_on "pkgconf" => :build

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    system "./configure", "--without-docs",
                          "--disable-static",
                          "--disable-werror",
                          "--disable-tests",
                          *std_configure_args
    system "make", "install"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <librevenge/librevenge.h>
      int main() {
        librevenge::RVNGString str;
        return 0;
      }
    CPP
    system ENV.cc, "test.cpp", "-lrevenge-0.0",
                   "-I#{include}/librevenge-0.0", "-L#{lib}"
  end
end
