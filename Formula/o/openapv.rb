class Openapv < Formula
  desc "Open Advanced Professional Video Codec"
  homepage "https://github.com/AcademySoftwareFoundation/openapv"
  url "https://github.com/AcademySoftwareFoundation/openapv/archive/refs/tags/v1.1.4.0.tar.gz"
  sha256 "77ce3bf07f067926ca039596cd3d08b84cd3e114f05bde31a1c6e4e7fd729453"
  license "BSD-3-Clause"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "7618a22f1f18fad8b9e6363d73c27fae41b0b4bbe19b0ec6c88cc79fa7550f1b"
    sha256 cellar: :any, arm64_golden_gate: "3e7db8bcbcb891cf860c5d614033569a09cf1084964fca4132fcc622c0fd2d50"
    sha256 cellar: :any, arm64_tahoe:       "219dd78758203e37f142e99b1c0773f929aa3d9f5c1a730b092b1f7a28e58d49"
    sha256 cellar: :any, arm64_sequoia:     "a7cd91f22399836c9d7adcc45a41a4f329aeaf20fb114fa7987dc7986a77d3c5"
    sha256 cellar: :any, arm64_linux:       "4b19e3107cace65049113d1d7ae1fd721e2045b7df4bea81731624ba97d21ce1"
    sha256 cellar: :any, x86_64_linux:      "6fa795d2610b280edeb1837e006ae6ce33fa4cafe41f8b65e8ed46b377c54fa0"
  end

  depends_on "cmake" => :build

  resource "homebrew-test_video", :test do
    url "https://raw.githubusercontent.com/fraunhoferhhi/vvenc/master/test/data/RTn23_80x44p15_f15.yuv"
    sha256 "ecd2ef466dd2975f4facc889e0ca128a6bea6645df61493a96d8e7763b6f3ae9"
  end

  allow_network_access! :test

  def install
    system "cmake", "-S", ".", "-B", "build",
           "-DOAPV_APP_STATIC_BUILD=OFF",
           "-DCMAKE_INSTALL_RPATH=#{rpath}",
           *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    resource("homebrew-test_video").stage testpath

    system bin/"oapv_app_enc", "-i", "RTn23_80x44p15_f15.yuv",
           "--input-csp", "2", "--width", "80", "--height", "44", "--fps", "15",
           "-o", "encoded.apv"
    assert_path_exists testpath/"encoded.apv"

    system bin/"oapv_app_dec", "-i", "encoded.apv", "-o", "decoded.y4m"
    assert_path_exists testpath/"decoded.y4m"
  end
end
