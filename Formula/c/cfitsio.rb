class Cfitsio < Formula
  desc "C access to FITS data files with optional Fortran wrappers"
  homepage "https://heasarc.gsfc.nasa.gov/docs/software/fitsio/fitsio.html"
  url "https://heasarc.gsfc.nasa.gov/FTP/software/fitsio/c/cfitsio-4.8.0.tar.gz"
  sha256 "eaf067d2df06a8d46da0041d2e57328b259c6de67d97dc4764081b013760cd73"
  license "CFITSIO"
  compatibility_version 2

  livecheck do
    url :homepage
    regex(/href=.*?cfitsio[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "ed9058dea8d7cd2dd2a3d991ef26f8099708ec319e85b99666b36a10681666cc"
    sha256 cellar: :any, arm64_golden_gate: "ba85b5c20b00595e5e4e45c7bc41d56ab008be5b74429f4cf0fe3eb8b1ad8390"
    sha256 cellar: :any, arm64_tahoe:       "161425ee8c13cc33ccd86a161cde53b0fca871acce1f5a5fd671fbb95e5499d2"
    sha256 cellar: :any, arm64_sequoia:     "1946c974e9fc4f8d551f14259e57d143ed92b1445e493a98ceef6989ff466fe9"
    sha256 cellar: :any, arm64_linux:       "86ef0c9e41c002c50603175c8d9efcf6a29ef298f903395ba7a659b38bb0585e"
    sha256 cellar: :any, x86_64_linux:      "805223b8d5b56a6519b663f1e4d43bf7ee515b48db7f2e7360c329d4d97572d6"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :test

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    # Incorporates upstream commits:
    #   https://github.com/HEASARC/cfitsio/commit/8ea4846049ba89e5ace4cc03d7118e8b86490a7e
    #   https://github.com/HEASARC/cfitsio/commit/6aee9403917f8564d733938a6baa21b9695da442
    # Review for removal in next release
    inreplace "cfitsio.pc.cmake" do |f|
      f.sub!(/exec_prefix=.*/, "exec_prefix=${prefix}")
      f.sub!(/libdir=.*/, "libdir=${exec_prefix}/@CMAKE_INSTALL_LIBDIR@")
      f.sub!(/includedir=.*/, "includedir=${prefix}/@CMAKE_INSTALL_INCLUDEDIR@")
    end

    args = %W[
      -DCMAKE_INSTALL_RPATH=#{rpath}
      -DCMAKE_INSTALL_INCLUDEDIR=include
      -DUSE_PTHREADS=ON
      -DTESTS=OFF
    ]
    # Workaround to build with CMake 4
    args << "-DCMAKE_POLICY_VERSION_MINIMUM=3.5"
    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    (pkgshare/"testprog").install Dir["testprog*", "utilities/testprog.c"]
  end

  test do
    cp Dir["#{pkgshare}/testprog/testprog*"], testpath
    flags = shell_output("pkg-config --cflags --libs #{name}").split
    system ENV.cc, "testprog.c", "-o", "testprog", *flags
    system "./testprog > testprog.lis"
    cmp "testprog.lis", "testprog.out"
    cmp "testprog.fit", "testprog.std"
  end
end
