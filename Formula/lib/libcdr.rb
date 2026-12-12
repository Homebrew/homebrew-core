class Libcdr < Formula
  desc "C++ library to parse the file format of CorelDRAW documents"
  homepage "https://wiki.documentfoundation.org/DLP/Libraries/libcdr"
  url "https://dev-www.libreoffice.org/src/libcdr/libcdr-0.1.11.tar.xz"
  sha256 "63943c9777deab7c67cb82d117e7d68f712239469bedf053e1baea96fd484b2d"
  license "MPL-2.0"

  livecheck do
    url "https://dev-www.libreoffice.org/src/"
    regex(/href=["']?libcdr[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "53ce4ff12ffb398b8a973d152bfac8516a3454c0bbdae2f801dbfa5f80c213d4"
    sha256 cellar: :any, arm64_golden_gate: "24f646f8a68ebf8d08bb798690b76c1b7b32c5c2b09d9154906578ff350adafb"
    sha256 cellar: :any, arm64_tahoe:       "9a7a998bad0931441f173c04d541de0863598da7d7c80aa439aa4f776396e410"
    sha256 cellar: :any, arm64_sequoia:     "1028277180c4ef9ed984e93d8167293d6084af8579d6f9ac12003a279dc48294"
    sha256 cellar: :any, arm64_linux:       "c0c726ec30b48053bbfc349a488fea0fea91d4efb24baea582be15f399e2a844"
    sha256 cellar: :any, x86_64_linux:      "3053ee6f4904f022ab7b463271c03869868eb16a875a492cb79d6419fd0a3aea"
  end

  depends_on "boost" => :build
  depends_on "pkgconf" => :build
  depends_on "icu4c@79"
  depends_on "librevenge"
  depends_on "little-cms2"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    system "./configure", "--disable-silent-rules",
                          "--disable-tests",
                          "--disable-werror",
                          "--without-docs",
                          *std_configure_args
    system "make", "install"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <libcdr/libcdr.h>
      int main() {
        libcdr::CDRDocument::isSupported(0);
      }
    CPP
    system ENV.cxx, "test.cpp", "-o", "test",
                                "-I#{formula_opt_include("librevenge")}/librevenge-0.0",
                                "-I#{include}/libcdr-0.1",
                                "-L#{lib}", "-lcdr-0.1"
    system "./test"
  end
end
