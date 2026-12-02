class Celero < Formula
  desc "C++ Benchmark Authoring Library/Framework"
  homepage "https://github.com/DigitalInBlue/Celero"
  url "https://github.com/DigitalInBlue/Celero/archive/refs/tags/v2.11.1.tar.gz"
  sha256 "e20ab544c34a99d01ad1d02dd598e7acb44f774f87af9ef5cc075fd105eeeca4"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "34e2e314adbe4eedbc519e3f12299c22de5cb59f4699860f26975192ea11c99e"
    sha256 cellar: :any, arm64_golden_gate: "13234332507813ce6ca697c3e29cfbfae9bb0f968c55868088fabacda02c682c"
    sha256 cellar: :any, arm64_tahoe:       "033c14ed7ae9951211dd6df5e954e8448df5a188500ac98c6730cb603956b146"
    sha256 cellar: :any, arm64_sequoia:     "ad391694b44de357d82b137789054d342973477b394bdd014f6a1065cbbeb0a8"
    sha256 cellar: :any, arm64_linux:       "6d8c5c8425196fea01f612d184bb581f3e943c47720e256f3704949027936ce1"
    sha256 cellar: :any, x86_64_linux:      "276c7c5caa6488589ae6d0513fe9102b6dbf91abb03c7e78057be3793d4cc0f3"
  end

  depends_on "cmake" => :build

  deny_network_access!

  def install
    args = %w[
      -DCELERO_COMPILE_DYNAMIC_LIBRARIES=ON
      -DCELERO_ENABLE_EXPERIMENTS=OFF
      -DCELERO_ENABLE_TESTS=OFF
    ]

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <celero/Celero.h>
      #include <chrono>
      #include <thread>

      CELERO_MAIN

      BASELINE(DemoSleep, Baseline, 60, 1) {
        std::this_thread::sleep_for(std::chrono::microseconds(10000));
      }
      BENCHMARK(DemoSleep, HalfBaseline, 60, 1) {
        std::this_thread::sleep_for(std::chrono::microseconds(5000));
      }
      BENCHMARK(DemoSleep, TwiceBaseline, 60, 1) {
        std::this_thread::sleep_for(std::chrono::microseconds(20000));
      }
    CPP
    system ENV.cxx, "-std=c++14", "test.cpp", "-L#{lib}", "-lcelero", "-o", "test"
    system "./test"
  end
end
