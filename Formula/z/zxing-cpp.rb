class ZxingCpp < Formula
  desc "Multi-format barcode image processing library written in C++"
  homepage "https://github.com/zxing-cpp/zxing-cpp"
  url "https://github.com/zxing-cpp/zxing-cpp/releases/download/v3.2.3/zxing-cpp-3.2.3.tar.gz"
  sha256 "9942cf0a8fafe2c706017cd7a98eaf861852cc51c7d6fc813a15c7ea07265e69"
  license "Apache-2.0"
  head "https://github.com/zxing-cpp/zxing-cpp.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "f982d45cde0d8af657ab3ed53a3560788bdebcc37f5af006618a55ef8750c08a"
    sha256 cellar: :any, arm64_golden_gate: "6c4904c4b09e203ca9321b170ea413746f61cf3291f7f8a72c46077217482e8f"
    sha256 cellar: :any, arm64_tahoe:       "68542aad75ecc4eb3f563b54f5d9cb7ada41039d9afec33bef150f9d7e3604cc"
    sha256 cellar: :any, arm64_sequoia:     "4de0a1def32a1d24c88678bb6547027f4db480e70c1d990a2629ff143240bdee"
    sha256 cellar: :any, arm64_linux:       "39efe516d4d4bc3d2b3e0cbffe66bbfeb23cb124696a78e7b78d6deee7400d27"
    sha256 cellar: :any, x86_64_linux:      "e2b81908dcb732d559183b8152ac305d8da49545d613e1f5986bba9c5448ec8e"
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
