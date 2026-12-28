class Ccfits < Formula
  desc "Object oriented interface to the cfitsio library"
  homepage "https://heasarc.gsfc.nasa.gov/docs/software/fitsio/CCfits/"
  url "https://heasarc.gsfc.nasa.gov/FTP/software/fitsio/ccfits/v2.7/CCfits-2.7.tar.gz"
  sha256 "f63546d2feecbf732cc08aaaa80a2eb5334ada37fb2530181b7363a5dbdeb01a"
  license "CFITSIO"
  revision 1

  livecheck do
    url "https://heasarc.gsfc.nasa.gov/FTP/software/fitsio/ccfits/"
    regex(/href=.*v?(\d+(?:\.\d+)+)/i)
  end

  bottle do
    manifest_sha256 "3e9e4fcf9fac347b6a8acb46a897fef05735bde4256a079a7fbada4ea8bc92d3"
    sha256 cellar: :any, arm64_golden_gate: "fefd71c5408abb046fcc05c537164fd52d207faee4d72570f52212ca834d8d8c"
    sha256 cellar: :any, arm64_tahoe:       "1af34a84b63fd34c2df847dacf7dda87dc12c18c49e8bc789bced93f0ff6b758"
    sha256 cellar: :any, arm64_sequoia:     "351646c5f88ad126739cf430515a4d3f5bffc1a066198cffb5cee3cd6727edbb"
    sha256 cellar: :any, arm64_linux:       "4e67ddb37f6a8dcf9765f2763e7b569621f14cbd7e5f6f2d25d22a9d2459a4be"
    sha256 cellar: :any, x86_64_linux:      "14277900047268f9e06f5f5abba436912a4c257565c3905ec50ef14ea1c49e95"
  end

  depends_on "cfitsio"

  deny_network_access!

  def install
    args = %W[
      --disable-debug
      --disable-dependency-tracking
      --disable-silent-rules
      --prefix=#{prefix}
    ]

    # Remove references to brew's shims
    args << "pfk_cxx_lib_path=/usr/bin/g++" if OS.linux?

    system "./configure", *args
    system "make"
    system "make", "install"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <CCfits/CCfits>
      #include <iostream>
      int main() {
        CCfits::FITS::setVerboseMode(true);
        std::cout << "the answer is " << CCfits::VTbyte << std::endl;
      }
    CPP
    system ENV.cxx, "-std=c++11", "test.cpp", "-o", "test", "-I#{include}",
                    "-L#{lib}", "-lCCfits"
    assert_match "the answer is -11", shell_output("./test")
  end
end
