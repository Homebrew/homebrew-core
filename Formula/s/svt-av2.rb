class SvtAv2 < Formula
  desc "AV2 encoder"
  homepage "https://github.com/AOMediaCodec/SVT-AV2"
  url "https://github.com/AOMediaCodec/SVT-AV2/archive/refs/tags/v0.1.tar.gz"
  sha256 "e6cc6e7a0e750e22bbb971f4065824a81f290ab3340714bd9d4a7b3edc07293d"
  license "BSD-3-Clause-Clear"
  compatibility_version 1
  head "https://github.com/AOMediaCodec/SVT-AV2.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  depends_on "cmake" => :build

  on_intel do
    depends_on "nasm" => :build
  end

  resource "homebrew-testvideo", :test do
    url "https://github.com/grusell/svt-av1-homebrew-testdata/raw/main/video_64x64_yuv420p_25frames.yuv"
    sha256 "0c5cc90b079d0d9c1ded1376357d23a9782a704a83e01731f50ccd162e246492"
  end

  allow_network_access! :test

  def install
    # Features are enabled based on compiler support, and then the appropriate
    # implementations are chosen at runtime.
    # See https://github.com/AOMediaCodec/SVT-AV2/blob/master/Source/Lib/Codec/common_dsp_rtcd.c
    ENV.runtime_cpu_detection

    system "cmake", "-S", ".", "-B", "build", "-DCMAKE_INSTALL_RPATH=#{rpath}", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    testpath.install resource("homebrew-testvideo")
    system bin/"svtav2", "-w", "64", "-h", "64", "-i", "video_64x64_yuv420p_25frames.yuv", "-b", "output.ivf"
    assert_path_exists testpath/"output.ivf"
  end
end
