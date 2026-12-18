class CBlosc2 < Formula
  desc "Fast, compressed, persistent binary data store library for C"
  homepage "https://www.blosc.org"
  url "https://github.com/Blosc/c-blosc2/archive/refs/tags/v3.10.0.tar.gz"
  sha256 "4464f4a12676491d89e73e637f0d89f5688140d6227a18d62d720466a4404224"
  license "BSD-3-Clause"
  compatibility_version 1
  head "https://github.com/Blosc/c-blosc2.git", branch: "main"

  bottle do
    manifest_sha256 "7347438b94fe9a63fbf3f744dc1145e8bb586a2c1dd4e11bceffc3c3e20ca7e6"
    sha256 cellar: :any, arm64_golden_gate: "f19932fcae950ca07145616c4ba29bbd437e4fab7b4763f3a76e0eadfff278d6"
    sha256 cellar: :any, arm64_tahoe:       "dec956c8134cd5dc1e9b1195894a07842faf6384b40aa1990423825be996661b"
    sha256 cellar: :any, arm64_sequoia:     "38e3d67bffc4438f00ea6d10ab7c3bd0c333c69cbbd3aef1dc8e8fd63108cf9c"
    sha256 cellar: :any, arm64_linux:       "2377f7f94e4e6598f5154f2258d1474a82fdd1111a9c2a998616397417e932f0"
    sha256 cellar: :any, x86_64_linux:      "3ee385f3be675ce1fe4f946ed15767cd93b9e7184f8505d1621412ea288d16c4"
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
