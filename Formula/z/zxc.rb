class Zxc < Formula
  desc "High-performance asymmetric lossless compression library"
  homepage "https://github.com/hellobertrand/zxc"
  url "https://github.com/hellobertrand/zxc/archive/refs/tags/v1.1.0.tar.gz"
  sha256 "d3a711094930c06baa2a459b4f64dc0afaf88b459d31bdbfc5fd4b102a945d85"
  license "BSD-3-Clause"
  head "https://github.com/hellobertrand/zxc.git", branch: "main"

  bottle do
    manifest_sha256 "fcf318bea26c4aa860b247de7aa8ab02aa035407a1215d6e78b354ac195b698c"
    sha256 cellar: :any, arm64_golden_gate: "fa62277e465f9ce5306a17f6da21be60be083bb836277c43fcaa37307171ea4b"
    sha256 cellar: :any, arm64_tahoe:       "becde29b146a26ced38b0d521ed6ed6faad6958ceb71c6878eaa6a1b35f5eecf"
    sha256 cellar: :any, arm64_sequoia:     "cae929148d5bf18d220d9486bce12b4a49e25053b1550be623f423bade1a6056"
    sha256 cellar: :any, arm64_linux:       "efdae1c3b36378aae9d65d7baf5f73b3cb38bcb9a859c7a12da3378a84f284a2"
    sha256 cellar: :any, x86_64_linux:      "580738d6bce975f9bca4dcfd3d2c035c5c7a14bf41e7ed6b0e40f62c15c526dc"
  end

  depends_on "cmake" => :build

  deny_network_access!

  def install
    args = %W[
      -DBUILD_SHARED_LIBS=ON
      -DZXC_NATIVE_ARCH=OFF
      -DZXC_BUILD_TESTS=OFF
      -DCMAKE_INSTALL_RPATH=#{rpath}
    ]
    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    input = "Hello world"
    compressed = pipe_output(bin/"zxc", input)
    refute_empty compressed
    decompressed = pipe_output("#{bin}/zxc -d", compressed)
    assert_equal input, decompressed
  end
end
