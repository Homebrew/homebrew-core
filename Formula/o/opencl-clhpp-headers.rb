class OpenclClhppHeaders < Formula
  desc "C++ language header files for the OpenCL API"
  homepage "https://www.khronos.org/registry/OpenCL/"
  url "https://github.com/KhronosGroup/OpenCL-CLHPP/archive/refs/tags/v2026.12.21.tar.gz"
  sha256 "188f7dce0c5d1392252a50eb49ab878852a367029c0d78af4129c99584b19a5c"
  license "Apache-2.0"
  compatibility_version 1
  head "https://github.com/KhronosGroup/OpenCL-CLHPP.git", branch: "main"

  bottle do
    manifest_sha256 "0747813dd1c0af68b4193b4b264b4efa74c8fceb7647b5d15d7b736020e10726"
    sha256 cellar: :any_skip_relocation, all: "1226aeb0608e3c723e1081d764adbcb1dcb3449e13a6c4a32682026d43c9435b"
  end

  keg_only :shadowed_by_macos, "macOS provides OpenCL.framework"

  depends_on "cmake" => :build
  depends_on "opencl-headers"

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build",
                    "-DBUILD_DOCS=OFF",
                    "-DBUILD_EXAMPLES=OFF",
                    *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <CL/opencl.hpp>
    CPP
    system ENV.cxx, "-std=c++11", "test.cpp", "-c", "-I#{include}", "-I#{formula_opt_include("opencl-headers")}"
  end
end
