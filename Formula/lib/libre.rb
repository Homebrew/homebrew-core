class Libre < Formula
  desc "Toolkit library for asynchronous network I/O with protocol stacks"
  homepage "https://github.com/baresip/re"
  url "https://github.com/baresip/re/archive/refs/tags/v4.14.0.tar.gz"
  sha256 "72b42ce3c9be7fa4ce785ffefea4e9bb5903094eb6eb786c87ee2d102603ede2"
  license "BSD-3-Clause"
  compatibility_version 1

  bottle do
    manifest_sha256 "8327d1847de9ba38ecd7038b6f8e12172545acda2081e6f8e6b7760c0f8b1893"
    sha256 cellar: :any, arm64_golden_gate: "ccea8f9f4a7858a659e968f6f2f0a2b5f823a7b59ed6233a1be553422e4a5431"
    sha256 cellar: :any, arm64_tahoe:       "3002987cee7af12d75be2e8864541713f81284a9520faf66c1a02237293361c3"
    sha256 cellar: :any, arm64_sequoia:     "4d95ced0d49f594e8237fcb564ced1258dc5bdd451b4904a4fea9ffc1af826b8"
    sha256 cellar: :any, arm64_linux:       "14c39fcb3f5e5ec334b79710580027661659e2d48f5e52950079e9d3a1706d64"
    sha256 cellar: :any, x86_64_linux:      "5b5a6e18557c0852eb26209fc75246a99cc8c47e841892b3ca0d7005a1838946"
  end

  depends_on "cmake" => :build
  depends_on "openssl@4"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <stdint.h>
      #include <re/re.h>
      int main() {
        return libre_init();
      }
    C
    system ENV.cc, "test.c", "-o", "test", "-I#{include}", "-I#{include}/re", "-L#{lib}", "-lre"
    system "./test"
  end
end
