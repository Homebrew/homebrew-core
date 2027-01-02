class Matplotplusplus < Formula
  desc "C++ Graphics Library for Data Visualization"
  homepage "https://alandefreitas.github.io/matplotplusplus/"
  url "https://github.com/alandefreitas/matplotplusplus/archive/refs/tags/v1.3.0.tar.gz"
  sha256 "b108e9d69c29092d1f38c8274f5206a7a80628a84ddfc22651025d3782dd3c5a"
  license "MIT"

  bottle do
    manifest_sha256 "bb9be2ef02f5c6426e5e99085a1aeade612686022420e3c5f281f9517e47648f"
    sha256               arm64_golden_gate: "34ef205b9f7272871fa4d4855a8f9ae9b19fd031f70db609c975a8b92df11bf6"
    sha256               arm64_tahoe:       "48f850cbf18798adf5086e8bcc91336bad2dc752533e0f021c5ef899f6a75333"
    sha256               arm64_sequoia:     "0961ec84e0957b0a2975d3a874e5750fbab0588ad6268b70a24cb513a2648017"
    sha256 cellar: :any, arm64_linux:       "af420f908b7f3534b4466a5b874fc1b39a0a2c32695a1e93154d85c58777d98f"
    sha256 cellar: :any, x86_64_linux:      "6cb478db8bb035aaae45a58499be0999472aa9c7c49486a08a86b869ce65a00c"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "fftw"
  depends_on "gnuplot"
  depends_on "jpeg-turbo"
  depends_on "libpng"
  depends_on "libtiff"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build",
                    "-DBUILD_SHARED_LIBS=ON",
                    "-DBUILD_EXAMPLES=OFF",
                    *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
    pkgshare.install "examples"
  end

  test do
    # Set QT_QTP_PLATFORM to "minimal" for headless/sandboxed testing
    ENV["QT_QPA_PLATFORM"] = "minimal"
    cp pkgshare/"examples/gallery/exporting/save/save_1.cpp", testpath/"test.cpp"
    system ENV.cxx, "-std=c++17", "test.cpp", "-L#{lib}", "-lmatplot", "-o", "test"
    system "./test"
    assert_path_exists testpath/"img/barchart.svg"
  end
end
