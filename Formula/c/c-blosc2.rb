class CBlosc2 < Formula
  desc "Fast, compressed, persistent binary data store library for C"
  homepage "https://www.blosc.org"
  url "https://github.com/Blosc/c-blosc2/archive/refs/tags/v3.10.1.tar.gz"
  sha256 "55af78db91041c73c464d9c21ff9691532bbdce2f6b67f81f224aef06806c27b"
  license "BSD-3-Clause"
  compatibility_version 1
  head "https://github.com/Blosc/c-blosc2.git", branch: "main"

  bottle do
    manifest_sha256 "bc55c56d1f44ebdd6ca33ee66ec7453a60a2e7258498877138aedd3a29cafd09"
    sha256 cellar: :any, arm64_golden_gate: "11b88084d89b3244a5aae2d1789420a3921d49d41322ac5413c96e78483e5b27"
    sha256 cellar: :any, arm64_tahoe:       "2e4c8a520b601444523a57b8cd47559e080821a030f90cbb9b99cc0d4d147c98"
    sha256 cellar: :any, arm64_sequoia:     "0e66b683952544cbb53e1f29969466d4faee72f35cf9454fbd068358645b9d18"
    sha256 cellar: :any, arm64_linux:       "2c400846e397615d800691ac8065e05059e0a0bb55a7f751c5ca4f1fb1c29f31"
    sha256 cellar: :any, x86_64_linux:      "e80b0b4f4ea9fc2929d7c4e9b38684a6dd85f1f8c6683e60edde7248a46c370a"
  end

  depends_on "cmake" => :build
  depends_on "lz4"
  depends_on "zstd"

  on_macos do
    depends_on "llvm" => :build if DevelopmentTools.clang_build_version <= 1400
  end

  on_linux do
    depends_on "zlib-ng-compat"
  end

  fails_with :clang do
    build 1400
  end

  deny_network_access!

  def install
    args = %w[
      -DBUILD_TESTS=OFF
      -DBUILD_FUZZERS=OFF
      -DBUILD_BENCHMARKS=OFF
      -DBUILD_EXAMPLES=OFF
      -DBLOSC_DEPENDENCY_MODE=EXTERNAL
      -DBLOSC_ENABLE_ZFP=OFF
    ]

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    pkgshare.install "examples/simple.c"
  end

  test do
    system ENV.cc, pkgshare/"simple.c", "-I#{include}", "-L#{lib}", "-lblosc2", "-o", "test"
    assert_match "Successful roundtrip!", shell_output(testpath/"test")
  end
end
