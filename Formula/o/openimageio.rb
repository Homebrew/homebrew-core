class Openimageio < Formula
  desc "Library for reading, processing and writing images"
  homepage "https://openimageio.readthedocs.io/en/stable/"
  url "https://github.com/AcademySoftwareFoundation/OpenImageIO/archive/refs/tags/v3.2.4.0.tar.gz"
  sha256 "0ee2230a820671d15e566fd3d2d62b5a4d271dbbaec56218a6a1374bfedfd217"
  license "Apache-2.0"
  compatibility_version 1
  head "https://github.com/AcademySoftwareFoundation/OpenImageIO.git", branch: "main"

  livecheck do
    url :stable
    regex(/(?:Release[._-])?v?(\d+(?:\.\d+)+)/i)
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "6b3b40c327c2f2d351bba642d97c98a58a1cf3ae0a60eb88cd62b0e9966e0139"
    sha256 cellar: :any, arm64_golden_gate: "998a8f1eb911a03be315dbd4a46210c73c4a1ba8e06cd1972942ef9713a904ea"
    sha256 cellar: :any, arm64_tahoe:       "79dd845f7f82adea14914c29840fe7049a61f6f54e5c3814a276c543c9cc7be9"
    sha256 cellar: :any, arm64_sequoia:     "7e507f7d3346ca09bc58967a8951e1d3d583f9150cb2240c950eaed16cc36c20"
    sha256 cellar: :any, arm64_linux:       "34ffe74d2fac4e27e72b195792b8ca17035e391e710716c6866a0717d8eb04b2"
    sha256 cellar: :any, x86_64_linux:      "80d1fe9fbd27fd63f00a18f90596c12d25aa22304058c389d61ccccfea2111df"
  end

  depends_on "cmake" => :build
  depends_on "nanobind" => :build
  depends_on "pkgconf" => :build
  depends_on "robin-map" => :build
  depends_on "ffmpeg"
  depends_on "fmt" # needed for headers
  depends_on "freetype"
  depends_on "giflib"
  depends_on "imath"
  depends_on "jpeg-turbo"
  depends_on "jpeg-xl"
  depends_on "libheif"
  depends_on "libpng"
  depends_on "libraw"
  depends_on "libtiff"
  depends_on "opencolorio"
  depends_on "openexr"
  depends_on "pugixml"
  depends_on "python@3.15"
  depends_on "tbb"
  depends_on "webp"
  depends_on "zlib-ng-compat"

  # https://github.com/AcademySoftwareFoundation/OpenImageIO/blob/main/INSTALL.md
  fails_with :gcc do
    version "8"
    cause "Requires GCC 9.3 or later"
  end

  deny_network_access!

  def install
    py3ver = Language::Python.major_minor_version python3
    ENV["PYTHONPATH"] = site_packages = prefix/Language::Python.site_packages(python3)

    module_rpath = rpath(source: site_packages/"OpenImageIO")
    args = %W[
      -DCMAKE_INSTALL_RPATH=#{rpath};#{module_rpath}
      -DPython3_EXECUTABLE=#{python3}
      -DPYTHON_VERSION=#{py3ver}
      -DCCACHE_FOUND=
      -DEMBEDPLUGINS=ON
      -DOIIO_BUILD_TESTS=OFF
      -DOIIO_INTERNALIZE_FMT=OFF
      -DUSE_DCMTK=OFF
      -DUSE_EXTERNAL_PUGIXML=ON
      -DUSE_NUKE=OFF
      -DUSE_OPENCV=OFF
      -DUSE_OPENJPEG=OFF
      -DUSE_PTEX=OFF
      -DUSE_QT=OFF
    ]

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    test_image = test_fixtures("test.jpg")
    assert_match "#{test_image} :    1 x    1, 3 channel, uint8 jpeg",
                 shell_output("#{bin}/oiiotool --info #{test_image} 2>&1")

    output = <<~PYTHON
      import OpenImageIO
      print(OpenImageIO.VERSION_STRING)
    PYTHON
    assert_match version.major_minor_patch.to_s, pipe_output(python3, output, 0)
  end
end
