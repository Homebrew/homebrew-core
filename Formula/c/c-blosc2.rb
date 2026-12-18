class CBlosc2 < Formula
  desc "Fast, compressed, persistent binary data store library for C"
  homepage "https://www.blosc.org"
  url "https://github.com/Blosc/c-blosc2/archive/refs/tags/v3.10.0.tar.gz"
  sha256 "4464f4a12676491d89e73e637f0d89f5688140d6227a18d62d720466a4404224"
  license "BSD-3-Clause"
  compatibility_version 1
  head "https://github.com/Blosc/c-blosc2.git", branch: "main"

  bottle do
    manifest_sha256 "13378e805eb64083189fb8bf14e4dc26b768731a20c16a34c5b0cd4443232862"
    sha256 cellar: :any, arm64_golden_gate: "245e9326f087b1943090efa0c31c00e655d0be14aaebbb68699befffd2d8b728"
    sha256 cellar: :any, arm64_tahoe:       "c84049f5072dbe13ba3036c5bfad491e533e8f9955356db5f71ea2e2821534e1"
    sha256 cellar: :any, arm64_sequoia:     "b17da35154b4166441ad621fa94bace9b1e31897f16cf3b5461b1c24e9e3ce90"
    sha256 cellar: :any, arm64_linux:       "7ca0e6d44dc097caafd6392d758cef0af3f46371449730862121223669db47c0"
    sha256 cellar: :any, x86_64_linux:      "cc3b9e2eaa7ea7d834ba32f896a2d6bddf630084a2842c9708419443213835eb"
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
