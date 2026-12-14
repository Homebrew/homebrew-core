class Libxc < Formula
  desc "Library of exchange and correlation functionals for codes"
  homepage "https://libxc.gitlab.io/"
  url "https://gitlab.com/libxc/libxc/-/archive/7.2.1/libxc-7.2.1.tar.bz2"
  sha256 "fc85672f1bc617152075732e64590fc5120526d726a4aa9b6b8489a341783455"
  license "MPL-2.0"
  compatibility_version 1

  bottle do
    manifest_sha256 "04494548b8bbf3983604f2f4fa5bbd7b813a5c1201db7fb0d5428f2b6c3db1ee"
    sha256 cellar: :any, arm64_golden_gate: "66fddf0698d80e1bdfa62eda7b9d7c377d40a41eecdacbc6dfd1e906acb898e4"
    sha256 cellar: :any, arm64_tahoe:       "8a4ab7201f0ae719f656727cbd86bc591f6f218b14fb34e15622cf3b5b35e913"
    sha256 cellar: :any, arm64_sequoia:     "39a3fd9421d6f7d6790031c6b86237968305ac27d6e690152158db73e93ba962"
    sha256 cellar: :any, arm64_linux:       "94a11db8be650ff4169cac227f596123bf0515ed85f732aaba1d90e4e1b1b4f5"
    sha256 cellar: :any, x86_64_linux:      "b461144e9881271487d743ee10010dc8296af2640a5a6ad6eda509ac5dece92a"
  end

  depends_on "cmake" => [:build, :test]
  depends_on "gcc" # for gfortran

  deny_network_access!

  def install
    args = %w[
      -DENABLE_FORTRAN=ON
      -DMAXORDER=4
      -DBUILD_SHARED_LIBS=ON
    ]
    # Workaround to build with CMake 4
    args << "-DCMAKE_POLICY_VERSION_MINIMUM=3.5"

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    # Common test files for both cmake and plain
    (testpath/"test.c").write <<~C
      #include <stdio.h>
      #include <xc.h>
      int main()
      {
        int major, minor, micro;
        xc_version(&major, &minor, &micro);
        printf("%d.%d.%d", major, minor, micro);
      }
    C
    (testpath/"test.f90").write <<~FORTRAN
      program lxctest
        use xc_f03_lib_m
      end program lxctest
    FORTRAN
    # Simple cmake example
    (testpath / "CMakeLists.txt").write <<~CMAKE
      cmake_minimum_required(VERSION 3.6)
      project(test_libxc LANGUAGES C Fortran)
      find_package(Libxc CONFIG REQUIRED)
      add_executable(test_c test.c)
      target_link_libraries(test_c PRIVATE Libxc::xc)
      add_executable(test_fortran test.f90)
      target_link_libraries(test_fortran PRIVATE Libxc::xcf03)
    CMAKE
    # Test cmake build
    system "cmake", "-B", "build"
    system "cmake", "--build", "build"
    system "./build/test_c"
    system "./build/test_fortran"
    # Test compilers directly
    system ENV.cc, "test.c", "-L#{lib}", "-I#{include}", "-lxc", "-o", "ctest", "-lm"
    system "./ctest"
    system "gfortran", "test.f90", "-L#{lib}", "-lxc", "-I#{include}",
                       "-o", "ftest"
    system "./ftest"
  end
end
