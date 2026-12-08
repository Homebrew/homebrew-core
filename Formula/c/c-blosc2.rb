class CBlosc2 < Formula
  desc "Fast, compressed, persistent binary data store library for C"
  homepage "https://www.blosc.org"
  url "https://github.com/Blosc/c-blosc2/archive/refs/tags/v3.9.1.tar.gz"
  sha256 "2c3c668d8d44d1e057bdc87491102babe9009996c71036870a6be9479c415430"
  license "BSD-3-Clause"
  compatibility_version 1
  head "https://github.com/Blosc/c-blosc2.git", branch: "main"

  bottle do
    manifest_sha256 "8071dbc6353d0061f0d20db15ed15e0f01dcf2b0290eb137d71fa923e5a64027"
    sha256 cellar: :any, arm64_golden_gate: "777649753850dba64d12ea1e3fbb1f56a83049c29a357f7e832c67f2c9f24cbd"
    sha256 cellar: :any, arm64_tahoe:       "00682c6e809b22fc49f2168cf324c553cb8c9763f0bb64bcfaa510983908540c"
    sha256 cellar: :any, arm64_sequoia:     "74d08a9b8ed8428c7c9e1f3ce59c97ab6fe7391f05b7db398fe040a052fca051"
    sha256 cellar: :any, arm64_linux:       "7a5537907ba4f5ff29c80ee6b00bdc2fe90a724356d38ac79529679bfa9d49ae"
    sha256 cellar: :any, x86_64_linux:      "cd5979e61333b4d849d7b27434e9399e02fcab0d3bf3ced38a66f1e2bd44ecd0"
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
