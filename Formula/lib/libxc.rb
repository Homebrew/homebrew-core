class Libxc < Formula
  desc "Library of exchange and correlation functionals for codes"
  homepage "https://libxc.gitlab.io/"
  url "https://gitlab.com/libxc/libxc/-/archive/7.2.2/libxc-7.2.2.tar.bz2"
  sha256 "7d9fc75332ffa9684f1fcfcaf2315086d20300fc9de49a86dcc4766dea158d1c"
  license "MPL-2.0"
  compatibility_version 1

  bottle do
    manifest_sha256 "0998cf5242fd7f01a49db7d9f07c7ad4f22bae529927879482c4f1d6e341007f"
    sha256 cellar: :any, arm64_golden_gate: "8a7c03392f25d38efc2b5edca91d160f5de1ad9970b2f7da0d87da1333677588"
    sha256 cellar: :any, arm64_tahoe:       "b5ad17db15dd51ae758a72540cfd93db7b3a2101f1fd1c1e6f789d71fc1cbc9d"
    sha256 cellar: :any, arm64_sequoia:     "73695c95fa788d69099994a77501c08e6074cf6c7da9b941895e77a0c37dd428"
    sha256 cellar: :any, arm64_linux:       "b8df154994a0326bbda2c70f8943231d862484db5289d6ced7c22415d078f3ec"
    sha256 cellar: :any, x86_64_linux:      "18e38ba275b441b8ac3ff5eb84f698b1bb010f27d63863324f33b17db4190c0d"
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
