class Libwpg < Formula
  desc "Library for reading and parsing Word Perfect Graphics format"
  homepage "https://libwpg.sourceforge.net/"
  url "https://dev-www.libreoffice.org/src/libwpg-0.3.5.tar.xz"
  sha256 "c877a89043fd8b7683e16debc78f53bf6bb0a8995575ac0d9e59cd134de44ddb"
  license all_of: ["LGPL-2.1-only", "MPL-2.0"]
  compatibility_version 1

  livecheck do
    url "https://dev-www.libreoffice.org/src/"
    regex(/href=["']?libwpg[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "30b6ff015dfa092baa0ece6ccfd0261663bcddcfcdc03fa89c8d9a64daec14ce"
    sha256 cellar: :any, arm64_golden_gate: "a3881cd5fb92a40ff779df7c55f4029d81c797be943f29724191e6406af11c76"
    sha256 cellar: :any, arm64_tahoe:       "973f944d02ffa64cd887ac37a608e4b301c4bdce36c751f813e84c2ed4ebaafb"
    sha256 cellar: :any, arm64_sequoia:     "04cad6f31709f5fb131252b27146e0c9db4c38ccc3dba5fdf3b93c07d61d493f"
    sha256 cellar: :any, arm64_linux:       "f975d52ebdb827e21164490b23bd26e218a4f5523dcda61e03b393f35c0c6590"
    sha256 cellar: :any, x86_64_linux:      "d71b82c2f773fcdd069591371c819d0ae98f746f30e1441807f0f98c1b5a10e6"
  end

  depends_on "boost" => :build
  depends_on "pkgconf" => :build
  depends_on "librevenge"
  depends_on "libwpd"

  deny_network_access!

  def install
    system "./configure", *std_configure_args
    system "make", "install"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <libwpg/libwpg.h>
      int main() {
        return libwpg::WPG_AUTODETECT;
      }
    CPP
    system ENV.cc, "test.cpp",
                   "-I#{formula_opt_include("librevenge")}/librevenge-0.0",
                   "-I#{include}/libwpg-0.3",
                   "-L#{formula_opt_lib("librevenge")}",
                   "-L#{lib}",
                   "-lwpg-0.3", "-lrevenge-0.0",
                   "-o", "test"
    system "./test"
  end
end
