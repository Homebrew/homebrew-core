class Gmic < Formula
  desc "Full-Featured Open-Source Framework for Image Processing"
  homepage "https://gmic.eu/"
  url "https://gmic.eu/get_file.php?file=source/gmic_4.1.1.tar.gz"
  sha256 "75edac80b2ea682612fb59f746f27a699e63ea478a0ab4cc35548922508a53cc"
  license "CECILL-2.1"
  head "https://github.com/GreycLab/gmic.git", branch: "master"

  livecheck do
    url "https://gmic.eu/download.html"
    regex(/Latest\s+stable:.*?href=.*?gmic[._-]v?(\d+(?:\.\d+)+)\.t/im)
  end

  bottle do
    manifest_sha256 "bd3612ecd3c10054767a3071e42eab834637344f0b5513cede3a3520e639eabe"
    sha256 cellar: :any, arm64_golden_gate: "97e94048dcd683a4d946ced57cbee57ae271730ae432d9d7feaf46ef04aa4479"
    sha256 cellar: :any, arm64_tahoe:       "23b73ad4418a38c9e7a1c49de8d294758c93608f641eed67121ea9f3d5a5fa02"
    sha256 cellar: :any, arm64_sequoia:     "b28d439313a862a1ca20f4ff47126fd9e3c7fcff37b0e4ebb9d2972e5aed1fe7"
    sha256 cellar: :any, arm64_linux:       "f20dffe284d0e6384cdc24a6c74291d2efd6bc54386e5203677f4e70320f91bb"
    sha256 cellar: :any, x86_64_linux:      "6b99a13a535929ac427c028d6c8ca96021128829abadc00cee84e21ec59d423d"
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
