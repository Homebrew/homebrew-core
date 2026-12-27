class Reliable < Formula
  desc "Simple packet acknowledgement system for UDP-based protocols"
  homepage "https://github.com/mas-bandwidth/reliable"
  url "https://github.com/mas-bandwidth/reliable/archive/refs/tags/v1.4.7.tar.gz"
  sha256 "e07854e8926fbb5d29d7798f0b59dee065d36d6432d0529ed9cfb0b7291c78ca"
  license "BSD-3-Clause"
  compatibility_version 1

  bottle do
    manifest_sha256 "e3be3457df0f45aa0ac45c00842c5b526f28e73b12f4b53d097be6e2f4f64108"
    sha256 cellar: :any, arm64_golden_gate: "807d703f8265d0431e4484c4fe49a37fef2d6225b268f0ec1a66f70cca20e14f"
    sha256 cellar: :any, arm64_tahoe:       "8023dbf69552147d35624add47871ef382cfa1ccfe15aae74f9663e5e5885ff5"
    sha256 cellar: :any, arm64_sequoia:     "118d9368f2853743edbca4ce53d4281c1d26c93f610430410b595f7004fc6362"
    sha256 cellar: :any, arm64_linux:       "b4dc752a63bcf3d336e4ece29db07f214805e48d6950b8a2c2b251d13ca8f74c"
    sha256 cellar: :any, x86_64_linux:      "c82039c6b8312bd80523eea59c2487af6a1e0ed18cead97b8b5951d016959df9"
  end

  depends_on "cmake" => :build

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", "-DBUILD_SHARED_LIBS=ON", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <reliable.h>
      #include <stdio.h>

      int main() {
        if (reliable_init() != RELIABLE_OK) {
          return 1;
        }
        printf("%s", RELIABLE_VERSION_FULL);
        reliable_term();
        return 0;
      }
    C
    system ENV.cc, "test.c", "-I#{include}", "-L#{lib}", "-lreliable", "-o", "test"
    assert_equal version.to_s, shell_output("./test")
  end
end
