class Xtensor < Formula
  desc "Multi-dimensional arrays with broadcasting and lazy computing"
  homepage "https://xtensor.readthedocs.io/en/latest/"
  url "https://github.com/xtensor-stack/xtensor/archive/refs/tags/0.28.0.tar.gz"
  sha256 "f8e47e376dc6d7ab7f8d4df93a326d887085668dc8a23adddfe6b3debf8498fb"
  license "BSD-3-Clause"

  bottle do
    manifest_sha256 "5c184ecc4f651f3c30aa9874ed4fec8ae1a931dd1c0f7d29058c5d3a9692f755"
    sha256 cellar: :any_skip_relocation, all: "3f909ed6e6907bd51b850a74bc01c61c5fa36d4fee2e73fc0d290fe19cf3e2a2"
  end

  depends_on "cmake" => :build
  depends_on "xtl"

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.cc").write <<~CPP
      #include <iostream>
      #include "xtensor/containers/xarray.hpp"
      #include "xtensor/io/xio.hpp"
      #include "xtensor/views/xview.hpp"

      int main() {
        xt::xarray<double> arr1
          {{11.0, 12.0, 13.0},
           {21.0, 22.0, 23.0},
           {31.0, 32.0, 33.0}};

        xt::xarray<double> arr2
          {100.0, 200.0, 300.0};

        xt::xarray<double> res = xt::view(arr1, 1) + arr2;

        std::cout << res(2) << std::endl;
        return 0;
      }
    CPP

    system ENV.cxx, "-std=c++20", "test.cc", "-o", "test", "-I#{include}"
    assert_equal "323", shell_output("./test").chomp
  end
end
