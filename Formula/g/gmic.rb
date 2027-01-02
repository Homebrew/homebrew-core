class Gmic < Formula
  desc "Full-Featured Open-Source Framework for Image Processing"
  homepage "https://gmic.eu/"
  url "https://gmic.eu/get_file.php?file=source/gmic_4.1.2.tar.gz"
  sha256 "9075280d46a768c8416adb5273533e836de6a824d219a32d0bb7f03112c709ee"
  license "CECILL-2.1"
  head "https://github.com/GreycLab/gmic.git", branch: "master"

  livecheck do
    url "https://gmic.eu/download.html"
    regex(/Latest\s+stable:.*?href=.*?gmic[._-]v?(\d+(?:\.\d+)+)\.t/im)
  end

  bottle do
    manifest_sha256 "9e513162a9697cf092a9ceb13347148e8809de40fcf3a95be3195955eb588f54"
    sha256 cellar: :any, arm64_golden_gate: "28569f11adcefb9ab9d03f5ab71c4854d9a96d42cbe9c8083f6f1d76cecfe230"
    sha256 cellar: :any, arm64_tahoe:       "5cd198d22597f16c9979bdf7b7a7de911dff8ad930bf6bb7d28a7feb26c3b6bf"
    sha256 cellar: :any, arm64_sequoia:     "e5aa5eb46342b94e5b14c88167fe5fc9587e5746a2f1b66f83ebfb1a4e7a4a3c"
    sha256 cellar: :any, arm64_linux:       "8d5499222a12bcf480111b4934a373b6d03e5320eeaa7969475b759f8fff285d"
    sha256 cellar: :any, x86_64_linux:      "a9dcf76375f70a395366e679c9037b5b0691160e5924cca75e5d408c2cea5fad"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "cimg"
  depends_on "fftw"
  depends_on "imath"
  depends_on "jpeg-turbo"
  depends_on "libpng"
  depends_on "libtiff"
  depends_on "openexr"

  uses_from_macos "curl"

  on_macos do
    depends_on "libomp"
  end

  on_linux do
    depends_on "libx11"
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    args = %W[
      -DCMAKE_EXE_LINKER_FLAGS=-Wl,-rpath,#{rpath}
      -DENABLE_DYNAMIC_LINKING=ON
      -DENABLE_FFMPEG=OFF
      -DENABLE_GRAPHICSMAGICK=OFF
      -DUSE_SYSTEM_CIMG=ON
    ]
    args << "-DENABLE_X=OFF" if OS.mac?

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    %w[test.jpg test.png].each do |file|
      system bin/"gmic", test_fixtures(file)
    end
    system bin/"gmic", "-input", test_fixtures("test.jpg"), "rodilius", "10,4,400,16",
           "smooth", "60,0,1,1,4", "normalize_local", "10,16", "-output", testpath/"test_rodilius.jpg"
    assert_path_exists testpath/"test_rodilius.jpg"
  end
end
