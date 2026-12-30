class Charls < Formula
  desc "C++ JPEG-LS library implementation"
  homepage "https://github.com/team-charls/charls"
  url "https://github.com/team-charls/charls/archive/refs/tags/2.4.7.tar.gz"
  sha256 "0906f59fef01efadb1dcb6d0bcbca0a6a747e27674df6adb24190065f8b36b6a"
  license "BSD-3-Clause"
  compatibility_version 1
  head "https://github.com/team-charls/charls.git", branch: "main"

  bottle do
    manifest_sha256 "a3eb378b7af1749c8aee526a493c25d8e614f3d671324dc1f8354c1428d76ff5"
    sha256 cellar: :any, arm64_golden_gate: "d4a95889cfb8d606882a56d7da47f9dfc45d23312dda162b0a8cc82a1eb16f12"
    sha256 cellar: :any, arm64_tahoe:       "935ce555490bd2e05e2942163d1f1e9ec8702a8140ccd96221b56a4c86ec49c0"
    sha256 cellar: :any, arm64_sequoia:     "f9eea66c56f3e1234aae508928f93b72526c87160b9e9c4bff3a220a1c1d0e84"
    sha256 cellar: :any, arm64_linux:       "de9520ff12874d3fc811a87dbf9d7633dc42329de4bc63f39e0151c0a65e080a"
    sha256 cellar: :any, x86_64_linux:      "15c05f5b70ef6f63df91d7333dcc9d2ca18ae056d9cf1951cc73085162cbd54e"
  end

  depends_on "cmake" => :build

  deny_network_access!

  def install
    args = %w[
      -DCHARLS_BUILD_TESTS=OFF
      -DCHARLS_BUILD_FUZZ_TEST=OFF
      -DCHARLS_BUILD_SAMPLES=OFF
      -DBUILD_SHARED_LIBS=ON
    ]

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <charls/charls.h>
      #include <iostream>

      int main() {
        charls::jpegls_encoder encoder;
        std::cout << "ok" << std::endl;
        return 0;
      }
    CPP

    system ENV.cxx, "test.cpp", "-std=c++14", "-I#{include}", "-L#{lib}", "-lcharls", "-o", "test"
    assert_equal "ok", shell_output(testpath/"test").chomp
  end
end
