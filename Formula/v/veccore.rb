class Veccore < Formula
  desc "C++ Library for Portable SIMD Vectorization"
  homepage "https://github.com/root-project/veccore"
  url "https://github.com/root-project/veccore/archive/refs/tags/v0.8.3.tar.gz"
  sha256 "1604eee2775d32bceb80d673f4e3c58d3239d947940d0f3fb49c8fb2591e75a8"
  license "Apache-2.0"
  head "https://github.com/root-project/veccore.git", branch: "master"

  bottle do
    manifest_sha256 "c9a4101b6841b6ee319720d846c0278e2d712bc6d76074cacdd3c7914f8c82a7"
    sha256 cellar: :any_skip_relocation, all: "95e9f4b727e90296320833a6a60c67efe881ff27e5abdbe36f6bb6de67b0fdb8"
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
