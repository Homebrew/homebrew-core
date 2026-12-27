class Faiss < Formula
  desc "Efficient similarity search and clustering of dense vectors"
  homepage "https://faiss.ai"
  url "https://github.com/facebookresearch/faiss/archive/refs/tags/v1.16.1.tar.gz"
  sha256 "a52b76b2648c129c0d771ec281d5e3c9ecb8e91ea27b4169ec6845e748557d6d"
  license "MIT"
  compatibility_version 1

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "0fa8d9e60b7c6a29bda693ad26a4a9653e0118035ca1ddc49228e092e5c1c2cd"
    sha256 cellar: :any, arm64_golden_gate: "9bce01ac6c21d21034e18e154bdf3974526278688a8e559a86adfc53a5f501b3"
    sha256 cellar: :any, arm64_tahoe:       "1367eeb32f06b5b35f5624fa54b55aae1d41129922c0fbf1871c5d61d32ec9a0"
    sha256 cellar: :any, arm64_sequoia:     "fd420265628ffcac1d9d081472fcadc67512eeeb6f5166205d29eae4e7d85ff2"
    sha256 cellar: :any, arm64_linux:       "8c35b884b3c34b05d5df511d04ffcb5316c4d556ad16ab22b2e30195df5a7544"
    sha256 cellar: :any, x86_64_linux:      "b784887888fdd32a355599b49abd0d4e00d210537f1f137a435ba4bd16801caf"
  end

  depends_on "cmake" => :build
  depends_on "openblas"

  on_macos do
    depends_on "libomp"
  end

  deny_network_access!

  def install
    args = %W[
      -DBUILD_SHARED_LIBS=ON
      -DCMAKE_INSTALL_RPATH=#{rpath}
      -DFAISS_ENABLE_C_API=ON
      -DFAISS_ENABLE_GPU=OFF
      -DFAISS_ENABLE_PYTHON=OFF
    ]
    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
    pkgshare.install "demos"
  end

  test do
    cp pkgshare/"demos/demo_imi_flat.cpp", testpath
    system ENV.cxx, "-std=c++17", "demo_imi_flat.cpp", "-L#{lib}", "-lfaiss", "-o", "test"
    assert_match "Query results", shell_output("./test")
  end
end
