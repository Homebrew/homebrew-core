class MlxC < Formula
  desc "C API for MLX"
  homepage "https://ml-explore.github.io/mlx-c/build/html/index.html"
  url "https://github.com/ml-explore/mlx-c/archive/refs/tags/v0.8.0.tar.gz"
  sha256 "ea6251d37968ec3a7975982d2eb38b008ee2a6bfa75bee1132cae178a39765e2"
  license "MIT"
  revision 2
  compatibility_version 3

  bottle do
    manifest_sha256 "4c09148350e5c6d2f99ea8d1f4bee3fc3fa047ddefad08eb7f8d20595982fdd6"
    sha256 cellar: :any, arm64_golden_gate: "b6845ae057c1932a97703e3c012f815b2a99495c7b9bf6204becf991d3a08003"
    sha256 cellar: :any, arm64_tahoe:       "ce70cd60c8a75a9ca5d4ff799cc82892b55c37708ad791006e98f8b2408fb50f"
    sha256 cellar: :any, arm64_sequoia:     "f944c0b8c865460ba2060915a03e12daf6a23c0a6664182d19518a5396e2315e"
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
