class S2n < Formula
  desc "Implementation of the TLS/SSL protocols"
  homepage "https://aws.github.io/s2n-tls/usage-guide/"
  url "https://github.com/aws/s2n-tls/archive/refs/tags/v1.7.15.tar.gz"
  sha256 "8d93bfed9299d912b9b3720336782d60ec0f96949f9664bc4da527756f740bb3"
  license "Apache-2.0"
  compatibility_version 1
  head "https://github.com/aws/s2n-tls.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "dfa0648aa44783e2ba6e8756d40b67af329b111213984f6eba308768d9366517"
    sha256 cellar: :any, arm64_golden_gate: "fc5ab5636834e1846cbcc62bae8ad256742ff7bf2bb42562a6589730a66bd26f"
    sha256 cellar: :any, arm64_tahoe:       "5d0f9c4cfca3d03e18f7db729ff9b5ddfa51356c0f70753f6db423f4bd929be4"
    sha256 cellar: :any, arm64_sequoia:     "048504934da4fb7577dfd2c09c988223d93196b4478d295bc59b511c5c6b754b"
    sha256 cellar: :any, arm64_linux:       "932fe49b97b9ee32854eb11dd72d43c494cd4e0a189fdd2ae76fbfbfbb9277a6"
    sha256 cellar: :any, x86_64_linux:      "0c9cefbcb2d6607c67da199ea78e891c7ac1cda0f467b0d85ebf0306b1b9d8d1"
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
