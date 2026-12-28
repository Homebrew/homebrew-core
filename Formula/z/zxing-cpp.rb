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
    rebuild 1
    manifest_sha256 "2c79658b3d99ca3523f2a91f9f0f69589cb58ae37ec92b72f08a248ac64e7223"
    sha256 cellar: :any, arm64_golden_gate: "349d695230719df6614ba670242e072c3617eded0776af3e76839fd2bf7dc434"
    sha256 cellar: :any, arm64_tahoe:       "f52052bef82b2db9d4087df58b4798891e3aef0d25a1aa3da3068dad9569b01e"
    sha256 cellar: :any, arm64_sequoia:     "8904d99a6bdb1c4f99b98c576312879600de2ea01bb72dbd0738305fa6695d97"
    sha256 cellar: :any, arm64_linux:       "3ac7f45be5a7930d836c65ce1c1554eb26b7f9a108a3bed0076cdd8550d48cac"
    sha256 cellar: :any, x86_64_linux:      "7184ce3c537f68d738961071baabf20d77952cbcc5be17837dab23a36ba08e80"
  end

  depends_on "cmake" => :build

  resource "stb_image" do
    url "https://raw.githubusercontent.com/nothings/stb/1da9ade1e66195252114f5da497f244704a6c58d/stb_image.h"
    version "2.34"
    sha256 "dfc2aadda6295f67f677587773f25e5bf8c8ad427ed0db7c518525c91e72e020"
  end

  resource "stb_image_write" do
    url "https://raw.githubusercontent.com/nothings/stb/6b5799bae8a1fe3792691ef4b72ae26434c3e799/stb_image_write.h"
    version "1.19"
    sha256 "5d89edc8bffd848f3e138b2a1dbec67aadbed591894bde16ade7c83dc233af9b"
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
