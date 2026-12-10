class ZxingCpp < Formula
  desc "Multi-format barcode image processing library written in C++"
  homepage "https://github.com/zxing-cpp/zxing-cpp"
  url "https://github.com/zxing-cpp/zxing-cpp/releases/download/v3.2.2/zxing-cpp-3.2.2.tar.gz"
  sha256 "b862b3207e482f9259be0f9bde70c009e632969d0caf35807143c80153182dfb"
  license "Apache-2.0"
  head "https://github.com/zxing-cpp/zxing-cpp.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "95086ff058a962eae528454f77870ec7a5b36e82784ad0e7d398f2cf08f00a17"
    sha256 cellar: :any, arm64_golden_gate: "994dd63f1a21eb218419c135ed834308ab58b11b5071005d1b1c415bbdc72aba"
    sha256 cellar: :any, arm64_tahoe:       "b68ffe168ec58ebc90f94608f07391cddfc1c044b1c32255fe935924e42b2579"
    sha256 cellar: :any, arm64_sequoia:     "7c132f182780ff4d5324c8b22b3b5e5b0ecf228cddf2d1419f41f93ace2582e5"
    sha256 cellar: :any, arm64_linux:       "1156b208f34dcd12f3d0b1415258db062eb6affb115e66ff0e427c077b33db42"
    sha256 cellar: :any, x86_64_linux:      "33738570ded7ac4090e792ab174252aea99bab4d0e7356e31e241f4ea3a84afa"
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
