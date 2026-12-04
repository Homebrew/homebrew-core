class ZxingCpp < Formula
  desc "Multi-format barcode image processing library written in C++"
  homepage "https://github.com/zxing-cpp/zxing-cpp"
  url "https://github.com/zxing-cpp/zxing-cpp/releases/download/v3.2.1/zxing-cpp-3.2.1.tar.gz"
  sha256 "a1e9612994c0e217b6511668f893e342378088773eb2454cad4e952d7403b7ce"
  license "Apache-2.0"
  head "https://github.com/zxing-cpp/zxing-cpp.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "ed759a0382bcb17a5826b21a7618ad6626d86d3f7250ab42aca90f3544960040"
    sha256 cellar: :any, arm64_golden_gate: "27a97b0484496a3fdd388d5f5d0e2f9ce31b3ca6ab51a2a4db3fccbead5ed979"
    sha256 cellar: :any, arm64_tahoe:       "7f1ca6dc1b2a769116dee5169d818283b1773f8ba9fd184ae967e3461def4f59"
    sha256 cellar: :any, arm64_sequoia:     "a3d7e4def8a3dcf4d76750ebabc8ecdd4b3a794e96c57df70a3207b95a68c805"
    sha256 cellar: :any, arm64_linux:       "6268b23725dfe4addb9100c7f3098d3b2733aa0d42732e0cd3b30992bf2bfae1"
    sha256 cellar: :any, x86_64_linux:      "466b59519cf91b5ad94f7492456d60af157c3269a7b061dc3b48b7e6b6b0b19c"
  end

  depends_on "cmake" => :build

  resource "stb_image" do
    url "https://raw.githubusercontent.com/nothings/stb/013ac3beddff3dbffafd5177e7972067cd2b5083/stb_image.h"
    version "2.30"
    sha256 "594c2fe35d49488b4382dbfaec8f98366defca819d916ac95becf3e75f4200b3"
  end

  resource "stb_image_write" do
    url "https://raw.githubusercontent.com/nothings/stb/1ee679ca2ef753a528db5ba6801e1067b40481b8/stb_image_write.h"
    version "1.16"
    sha256 "cbd5f0ad7a9cf4468affb36354a1d2338034f2c12473cf1a8e32053cb6914a05"
  end

  deny_network_access!

  def install
    resources.each do |r|
      r.stage do
        (include/"stb").install "#{r.name}.h"
      end
    end

    args = %W[
      -DZXING_DEPENDENCIES=LOCAL
      -DSTB_IMAGE_INCLUDE_DIR=#{include}/stb
    ]

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <ZXing/ZXingCpp.h>
      int main() {
        ZXing::ReaderOptions options;
        (void)options;
        return 0;
      }
    CPP

    system ENV.cxx, "test.cpp", "-std=c++20", "-I#{include}", "-L#{lib}", "-lZXing", "-o", "test"
    system "./test"

    assert_match version.to_s, shell_output("#{bin}/ZXingReader --version")
  end
end
