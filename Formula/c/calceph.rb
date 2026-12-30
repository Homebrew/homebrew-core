class Calceph < Formula
  desc "C library to access the binary planetary ephemeris files"
  homepage "https://calceph.imcce.fr"
  url "https://www.imcce.fr/content/medias/recherche/equipes/asd/calceph/calceph-5.0.2.tar.gz"
  sha256 "0a47d5789176841124592f6b61b52eed01cb5eb156c9e1ffe4f5b498278654a0"
  license "GPL-2.0-or-later"

  livecheck do
    url :homepage
    regex(/href=.*?calceph[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "6efff68151f4b5f05c730f359026c62ab181c2f8c0c8b916a3f3c9b46ea9fd18"
    sha256 cellar: :any, arm64_golden_gate: "db14b451c326ef77a3efc4aff552ac8d549f19e8132c57e8bfeff6ea3e38da6d"
    sha256 cellar: :any, arm64_tahoe:       "6f772186a9a0a091aed456dea139c933075ff74134877f72590fa8a6fdb51dfa"
    sha256 cellar: :any, arm64_sequoia:     "09ff19edd996e9d7552d79bc0fa85443e9cb8e1f047238bba3bd84fe076a8088"
    sha256 cellar: :any, arm64_linux:       "86798e6eef15024def2628f59dc51ce1ad39b34185a50c74fec3ca3480773113"
    sha256 cellar: :any, x86_64_linux:      "1a079ff0c9511fdd20a9a7f1a95173c4a3dc2504a3b27ec7b8d925e86a2d3468"
  end

  depends_on "cmake" => :build
  depends_on "gcc" # for gfortran

  deny_network_access!

  def install
    # CMake FortranCInterface_VERIFY fails with LTO on Linux due to different GCC and GFortran versions
    ENV.append "FFLAGS", "-fno-lto" if OS.linux?
    args = %W[
      -DBUILD_SHARED_LIBS=ON
      -DENABLE_FORTRAN=ON
      -DCMAKE_INSTALL_RPATH=#{rpath}
    ]
    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"testcalceph.c").write <<~C
      #include <calceph.h>
      #include <assert.h>

      int errorfound;
      static void myhandler (const char *msg) {
        errorfound = 1;
      }

      int main (void) {
        errorfound = 0;
        calceph_seterrorhandler (3, myhandler);
        calceph_open ("example1.dat");
        assert (errorfound==1);
        return 0;
      }
    C
    system ENV.cc, "testcalceph.c", "-L#{lib}", "-lcalceph", "-o", "testcalceph"
    system "./testcalceph"
  end
end
