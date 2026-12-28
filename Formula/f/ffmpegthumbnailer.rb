class Ffmpegthumbnailer < Formula
  desc "Create thumbnails for your video files"
  homepage "https://github.com/dirkvdb/ffmpegthumbnailer"
  url "https://github.com/dirkvdb/ffmpegthumbnailer/archive/refs/tags/v2.4.3.tar.gz"
  sha256 "40b3fd64ee01ead3cdce4f8da7d69e4136c2926d6bed9ae911cfa9c63e7a9c49"
  license "GPL-2.0-or-later"
  compatibility_version 1
  head "https://github.com/dirkvdb/ffmpegthumbnailer.git", branch: "master"

  bottle do
    manifest_sha256 "e82a1c81d99d84ac9e4c98c9f3ab4a9cf2058a271e0c2058ad22ce847cf1078d"
    sha256 cellar: :any, arm64_golden_gate: "56d7c05688a29d3740b41cc86bba764db92c30880c0351473704563db30bfbe9"
    sha256 cellar: :any, arm64_tahoe:       "33e9662a762148fb60ecb010e316ecea4da2fc7ee24532067db4bebe501f251c"
    sha256 cellar: :any, arm64_sequoia:     "ec5d652de8164d14f984d3dbc0bc732e6f643f7c8e750fe733797cfed8f0e7f9"
    sha256 cellar: :any, arm64_linux:       "e2c75bffe3a8ddfbcb8629bd0cdf237b8107028ac2a04f61bce3d9d511693c1a"
    sha256 cellar: :any, x86_64_linux:      "89db58c0aec5e8432b1c0614885343ec611d0ccf80a73dda153e1bd639540f07"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "ffmpeg"
  depends_on "jpeg-turbo"
  depends_on "libpng"

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build",
                    "-DCMAKE_INSTALL_RPATH=#{rpath}",
                    "-DENABLE_GIO=ON",
                    "-DENABLE_TESTS=OFF",
                    "-DENABLE_THUMBNAILER=ON",
                    *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    ffmpeg = formula_opt_bin("ffmpeg")/"ffmpeg"
    png = test_fixtures("test.png")
    system ffmpeg.to_s, "-loop", "1", "-i", png.to_s, "-c:v", "libx264", "-t", "30",
                        "-pix_fmt", "yuv420p", "v.mp4"
    assert_path_exists testpath/"v.mp4", "Failed to generate source video!"
    system bin/"ffmpegthumbnailer", "-i", "v.mp4", "-o", "out.jpg"
    assert_path_exists testpath/"out.jpg", "Failed to create thumbnail!"
  end
end
