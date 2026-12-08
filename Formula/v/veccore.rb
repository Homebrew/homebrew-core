class Veccore < Formula
  desc "C++ Library for Portable SIMD Vectorization"
  homepage "https://github.com/root-project/veccore"
  url "https://github.com/root-project/veccore/archive/refs/tags/v0.8.3.tar.gz"
  sha256 "1604eee2775d32bceb80d673f4e3c58d3239d947940d0f3fb49c8fb2591e75a8"
  license "Apache-2.0"
  head "https://github.com/root-project/veccore.git", branch: "master"

  bottle do
    manifest_sha256 "69f3b5e43e397ffed4e3b6f2c7f1a54e12f156f957680f4b7aab6ae94bc00a36"
    sha256 cellar: :any_skip_relocation, all: "7cb81dd2bcb91896afae27ce9431387752ef9a6a443da7767a6bef6faa945a4b"
  end

  depends_on "cmake" => :build
  depends_on "vc"

  deny_network_access!

  def install
    args = %w[
      -DUMESIMD=OFF
      -DVC=ON
    ]

    system "cmake", "-S", ".", "-B", "builddir", *args, *std_cmake_args
    system "cmake", "--build", "builddir"
    system "cmake", "--install", "builddir"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <VecCore/VecCore>
      #include <iostream>
      auto main() -> int {
        std::cout<<vecCore::Rad<double>(0.0)<<std::endl;
      }
    CPP
    system ENV.cxx, "test.cpp", "-std=c++20", "-o", "test"
    assert_equal "0", shell_output("./test").chomp
  end
end
