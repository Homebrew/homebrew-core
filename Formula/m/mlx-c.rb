class MlxC < Formula
  desc "C API for MLX"
  homepage "https://ml-explore.github.io/mlx-c/build/html/index.html"
  url "https://github.com/ml-explore/mlx-c/archive/refs/tags/v0.8.0.tar.gz"
  sha256 "ea6251d37968ec3a7975982d2eb38b008ee2a6bfa75bee1132cae178a39765e2"
  license "MIT"
  revision 3
  compatibility_version 3

  bottle do
    manifest_sha256 "040f6692f3cc07b46507aa7780859b59bdaefedb25d0141d69b54243260a0b12"
    sha256 cellar: :any, arm64_golden_gate: "fb6d25d683dc2d38d1ff84860f3b35f3c3e7ab7b87a4f2329b81a1fc2b2446fe"
    sha256 cellar: :any, arm64_tahoe:       "794e2d674104a58af1fa41346cdd3231962121b255e89ef36bed2eea461f251c"
    sha256 cellar: :any, arm64_sequoia:     "be4e3cd384f2e810218276e8115804f8774b614006132ea486a7da6cc8aa2a42"
  end

  depends_on "cmake" => :build
  depends_on arch: :arm64
  depends_on :macos
  depends_on "mlx"

  on_macos do
    depends_on "llvm" => :build if DevelopmentTools.clang_build_version <= 1500
  end

  fails_with :clang do
    build 1500
    cause "Requires C++20 support"
  end

  # Support mlx 0.32.5, adding `window_size` to SDPA and `mlx_cuda_get_arch_list`
  patch do
    url "https://github.com/ml-explore/mlx-c/commit/c7fb7448013aa46ca8bc7b229426728433255377.patch?full_index=1"
    sha256 "65f6208fc241290a0dfbe27879637a7078337514491330af321d1f0a01813e5c"
    type :backport
    resolves "https://github.com/ml-explore/mlx-c/pull/148"
  end

  # Support mlx 0.33.0, passing the defaults of new `quantized_matmul` and `gated_delta_update` arguments
  patch do
    url "https://github.com/ml-explore/mlx-c/commit/47b2ec5bb2f0d5d8b566d3b1497522c3113e526b.patch?full_index=1"
    sha256 "4b2996d093e79cde49aa53c8bbba15206d55c0b8c132b911c564564d0ef93305"
    type :unofficial
    resolves "https://github.com/ml-explore/mlx-c/pull/150"
  end

  deny_network_access!

  def install
    args = %w[
      -DCMAKE_CXX_STANDARD=20
      -DBUILD_SHARED_LIBS=ON
      -DMLX_C_BUILD_EXAMPLES=OFF
      -DMLX_C_USE_SYSTEM_MLX=ON
    ]

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
    pkgshare.install "examples/example.c"
  end

  test do
    system ENV.cc, pkgshare/"example.c", "-o", "test", "-L#{lib}", "-lmlxc"
    assert_match "array([0, 0.5, 1, 1.5, 2, 2.5], dtype=float32)", shell_output("./test")
  end
end
