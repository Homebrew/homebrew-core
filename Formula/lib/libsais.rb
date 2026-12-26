class Libsais < Formula
  desc "Fast linear time suffix array, lcp array and bwt construction"
  homepage "https://github.com/IlyaGrebnov/libsais"
  url "https://github.com/IlyaGrebnov/libsais/archive/refs/tags/v2.12.3.tar.gz"
  sha256 "ebb0c2ef810290642fa16dbea1824608cb42b46447bdadb24a6b252ee7153b2a"
  license "Apache-2.0"
  revision 1
  compatibility_version 1
  head "https://github.com/IlyaGrebnov/libsais.git", branch: "master"

  bottle do
    manifest_sha256 "b0be324b3881e62a7ed2f1d678a96b60210727779d81c2112aeab6cd545cd6ed"
    sha256 cellar: :any, arm64_golden_gate: "22eb7ba57865e445f4dd9fe1ce437f8c13e81aa640362702bb89bc007397c541"
    sha256 cellar: :any, arm64_tahoe:       "30f93566d0a72660b837a2d4dd112e94b949eb641d93c0e3fb98e89c4e67563e"
    sha256 cellar: :any, arm64_sequoia:     "407c88160182609e868fc435d7ff56121e576ccea205da544568da1120e10c24"
    sha256 cellar: :any, arm64_linux:       "268d0d11abd1b631b6a33ec7dc5387ded4ad3dc1e4258dc78b3ba07e0ee5ccb1"
    sha256 cellar: :any, x86_64_linux:      "e75633284032718275547fe78f7adcef93ad7aedf75c776b881231c0e94f512e"
  end

  depends_on "cmake" => :build

  on_macos do
    depends_on "libomp"
  end

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", "-DLIBSAIS_BUILD_SHARED_LIB=ON",
                    "-DLIBSAIS_USE_OPENMP=ON", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <libsais.h>
      #include <stdlib.h>
      int main() {
        uint8_t input[] = "homebrew";
        int32_t sa[8];
        libsais_omp(input, sa, 8, 0, NULL, 2);

        if (sa[0] == 4 &&
            sa[1] == 3 &&
            sa[2] == 6 &&
            sa[3] == 0 &&
            sa[4] == 2 &&
            sa[5] == 1 &&
            sa[6] == 5 &&
            sa[7] == 7) {
            return 0;
        }
        return 1;
      }
    C
    system ENV.cc, "test.c", "-DLIBSAIS_OPENMP", "-I#{include}", "-L#{lib}", "-lsais", "-o", "test"
    system "./test"
  end
end
