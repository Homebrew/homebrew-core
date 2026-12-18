class MlxC < Formula
  desc "C API for MLX"
  homepage "https://ml-explore.github.io/mlx-c/build/html/index.html"
  url "https://github.com/ml-explore/mlx-c/archive/refs/tags/v0.8.0.tar.gz"
  sha256 "ea6251d37968ec3a7975982d2eb38b008ee2a6bfa75bee1132cae178a39765e2"
  license "MIT"
  revision 3
  compatibility_version 3

  bottle do
    manifest_sha256 "43c5000f99494a85d7079ba6ab7dcc1d452e38979a6b6f337790eeda28f793e5"
    sha256 cellar: :any, arm64_golden_gate: "2d7e3651c914821fd4c73b53c6000811cc6f4496715f9c123f91014d9ac35a01"
    sha256 cellar: :any, arm64_tahoe:       "05a3c339b4c92bbba1bd660d5976dbcecb692b2af495d18726084323bb75b968"
    sha256 cellar: :any, arm64_sequoia:     "a468268e92edc14b6994e71b5e6002e39d12260717570bffa5486ffebc4c1e32"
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
