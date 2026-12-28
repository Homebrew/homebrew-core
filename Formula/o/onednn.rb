class Onednn < Formula
  desc "Basic building blocks for deep learning applications"
  homepage "https://uxlfoundation.github.io/oneDNN/"
  url "https://github.com/uxlfoundation/oneDNN/archive/refs/tags/v3.15.tar.gz"
  sha256 "dc61084991393f8d4dddecf4577c0de647d2c3b5aad426f64553ff17c1f02b7b"
  license "Apache-2.0"
  head "https://github.com/uxlfoundation/oneDNN.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "17b796aa5761a63353c30e29240e702fda07cbc3505d545e37e11fc273065cf8"
    sha256 cellar: :any, arm64_golden_gate: "680742a09cb1a117df9f45fdff49eda937c6008d3b2cdfd7e9b874e8ad96b7d8"
    sha256 cellar: :any, arm64_tahoe:       "407acff0a6a896a2e61930607a85548c16c9f98586006e81b4e8630b6e3a7beb"
    sha256 cellar: :any, arm64_sequoia:     "f0d8965498a223800ce91f26841437a24d711bcb95ce83c04dc6489f160ba6a2"
    sha256 cellar: :any, arm64_linux:       "06418b918e98066b8966b39e78cc37923c3e2d0ccfc472466246be39189fdbbf"
    sha256 cellar: :any, x86_64_linux:      "b15421b069a33c46a7b666d09687a40173898087a101b370a6f35eb26077c297"
  end

  depends_on "cmake" => :build

  deny_network_access!

  def install
    # Keep KleidiAI's per-target `-march=...+fp16/+sve/+sme` flags; kernels are selected at runtime
    ENV.runtime_cpu_detection if Hardware::CPU.arm?

    system "cmake", "-S", ".", "-B", "build", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <oneapi/dnnl/dnnl.h>
      int main() {
        dnnl_engine_t engine;
        dnnl_status_t status = dnnl_engine_create(&engine, dnnl_cpu, 0);
        return !(status == dnnl_success);
      }
    C

    system ENV.cc, "test.c", "-L#{lib}", "-ldnnl", "-o", "test"
    system "./test"
  end
end
