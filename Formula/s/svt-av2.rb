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

  bottle do
    manifest_sha256 "1b5e8b7f8091f1a42117bdd49ccf79d460fcf011faca2f042d4062f17b9f88e5"
    sha256 cellar: :any, arm64_golden_gate: "831b257b5577928ceaa492979bf7937de3885d1a32819711e6d790f594adbf2a"
    sha256 cellar: :any, arm64_tahoe:       "332f4739793e1d1e190562be62abc3bbbfdc4d9e3ac15251294842721b9e81cd"
    sha256 cellar: :any, arm64_sequoia:     "efd39988f7f298345fbe7a8167a80ee5bb3496a2c5eeb4f039914734ecc4560a"
    sha256 cellar: :any, arm64_linux:       "ce0b31c5f1d04f70ceab58bc8debfc3a29a8556cad9647147667d701a04105da"
    sha256 cellar: :any, x86_64_linux:      "ec44932b3d3e33b7719cd14e68ea14350c9894d7563b6ae5a125d7ace00c0462"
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
