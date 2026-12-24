class S2n < Formula
  desc "Implementation of the TLS/SSL protocols"
  homepage "https://aws.github.io/s2n-tls/usage-guide/"
  url "https://github.com/aws/s2n-tls/archive/refs/tags/v1.7.17.tar.gz"
  sha256 "43602b6acdbb4b5670e80f19411c7384fbc8b1d4048727f9ed24e50767d557fc"
  license "Apache-2.0"
  compatibility_version 1
  head "https://github.com/aws/s2n-tls.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "40ad96bab5eb3a2db277b9218efb786bfddaf1ee019e6869a24b017ef767e5d0"
    sha256 cellar: :any, arm64_golden_gate: "d5ad403dfd9c1f48a727ead45a14aab02d60d0da1fa63d8b73b4fb029a1f3809"
    sha256 cellar: :any, arm64_tahoe:       "0faac540b8756789fbc9b9af3d14d22eaf5eea48199eaa5eae663adbf1cb5d7d"
    sha256 cellar: :any, arm64_sequoia:     "138ae66da20b922fa3d553d010f050a5f88b143c0eb9f3f27b4c1c97ccc47286"
    sha256 cellar: :any, arm64_linux:       "9c6acb8e1c0ecf27448ec43b860db8fb28eb8737f64ba7b5725128b2c2c7de7a"
    sha256 cellar: :any, x86_64_linux:      "4dca89e560f93f8eaf6436a5ad86ce7231bc925aa2d7b39734fde952f02e9ea6"
  end

  depends_on "cmake" => :build
  depends_on "openssl@4"

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build_static", "-DBUILD_SHARED_LIBS=OFF", *std_cmake_args
    system "cmake", "--build", "build_static"
    system "cmake", "--install", "build_static"

    system "cmake", "-S", ".", "-B", "build_shared", "-DBUILD_SHARED_LIBS=ON", *std_cmake_args
    system "cmake", "--build", "build_shared"
    system "cmake", "--install", "build_shared"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <assert.h>
      #include <s2n.h>
      int main() {
        assert(s2n_init() == 0);
        return 0;
      }
    C
    system ENV.cc, "test.c", "-L#{opt_lib}", "-ls2n", "-o", "test"
    ENV["S2N_DONT_MLOCK"] = "1" if OS.linux?
    system "./test"
  end
end
