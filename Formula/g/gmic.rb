class Gmic < Formula
  desc "Full-Featured Open-Source Framework for Image Processing"
  homepage "https://gmic.eu/"
  url "https://gmic.eu/get_file.php?file=source/gmic_4.1.0.tar.gz"
  sha256 "bf53c795c872ed8d16fa74de680c42fa5b4311f6a1bf2e62ab16714e2d81971a"
  license "CECILL-2.1"
  head "https://github.com/GreycLab/gmic.git", branch: "master"

  livecheck do
    url "https://gmic.eu/download.html"
    regex(/Latest\s+stable:.*?href=.*?gmic[._-]v?(\d+(?:\.\d+)+)\.t/im)
  end

  bottle do
    manifest_sha256 "ea8ee4c369d4ea671b40be694eda95d9e9e6511b96da8a033cbb94ecb26bc852"
    sha256 cellar: :any, arm64_golden_gate: "91aeceeb333e2d4ccb1e5e4df240fd56ab0b5f2d8f5a11861bbbe183330a4141"
    sha256 cellar: :any, arm64_tahoe:       "c94358eb99b4f7ff9938cdd06a4d90ed96a20d1b3fc628ac0dffda999fccb0b2"
    sha256 cellar: :any, arm64_sequoia:     "174dcc3bc80f19128562f3f856084bc7f5715d83c8191d21e86b0dba47934abb"
    sha256 cellar: :any, arm64_linux:       "e1ba81c4c187b476d2683d51bd4a278a18ccf29dc35642b79dcf0aadf3288bf5"
    sha256 cellar: :any, x86_64_linux:      "c3379c5e8abf6ff4a11ebf13ff041bcff4613a2223f25d9d14633cc63f36e50e"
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
