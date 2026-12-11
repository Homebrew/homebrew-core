class Libpagemaker < Formula
  desc "Imports file format of Aldus/Adobe PageMaker documents"
  homepage "https://wiki.documentfoundation.org/DLP/Libraries/libpagemaker"
  url "https://dev-www.libreoffice.org/src/libpagemaker/libpagemaker-0.0.5.tar.xz"
  sha256 "6411553abd9fc717a2ef3c62ac2e44b53eb3de59d2e86cd76fe1fea1185e7d84"
  license "MPL-2.0"

  livecheck do
    url "https://dev-www.libreoffice.org/src/"
    regex(/href=["']?libpagemaker[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "ab0f23cc8d69058fcb2918f531f9706b3213610b6b3e5da42344f0fcd71fd0cb"
    sha256 cellar: :any, arm64_golden_gate: "b7af0cf455c59a651b1e6ef8c32d291bd397354d67e65b7d56ff7fb898587d03"
    sha256 cellar: :any, arm64_tahoe:       "324d71173cf90d87141d4a59ac2b2c61b997791c1ca00a45a1730d4548609ead"
    sha256 cellar: :any, arm64_sequoia:     "2cc3bec5517d68a7e38efba0d9ee1b32af7668689aa031857d63684582ffbf3c"
    sha256 cellar: :any, arm64_linux:       "3d01d811dd37e7175f92a877c210bd52d25f63f8239b7ff4e285bd6674c413f3"
    sha256 cellar: :any, x86_64_linux:      "1a98a9f977be3b1a323bb75b23340334fae554eaf1fbba395ebfe50676a5d7fb"
  end

  depends_on "boost" => :build
  depends_on "pkgconf" => :build
  depends_on "librevenge"

  deny_network_access!

  def install
    system "./configure", "--without-docs",
                          "--enable-static=no",
                          *std_configure_args
    system "make", "install"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <libpagemaker/libpagemaker.h>
      int main() {
        libpagemaker::PMDocument::isSupported(0);
      }
    CPP
    system ENV.cxx, "test.cpp", "-o", "test",
                    "-I#{formula_opt_include("librevenge")}/librevenge-0.0",
                    "-I#{include}/libpagemaker-0.0",
                    "-L#{formula_opt_lib("librevenge")}",
                    "-L#{lib}",
                    "-lrevenge-0.0",
                    "-lpagemaker-0.0"
    system "./test"
  end
end
