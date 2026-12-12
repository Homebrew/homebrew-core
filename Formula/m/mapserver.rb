class Mapserver < Formula
  desc "Publish spatial data and interactive mapping apps to the web"
  homepage "https://mapserver.org/"
  url "https://download.osgeo.org/mapserver/mapserver-8.6.7.tar.gz"
  sha256 "b92b14d13ffbfbd2f7ab821757eb5b16cc9eb1898ff3b220db7728324637b4a7"
  license "MIT"

  livecheck do
    url "https://download.osgeo.org/mapserver/"
    regex(/href=.*?mapserver[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "5eccff8a96c03659de445154cfe7a7dcb3db2cbab4cb9f51d280952965908c20"
    sha256 cellar: :any, arm64_golden_gate: "a898637cd813f9e63a5bbf02528fece5d8538b2235a0730d6277e2b4e564df8e"
    sha256 cellar: :any, arm64_tahoe:       "51e443711b804a97ac6e4aaef118cc9cf7023ee1f89d5806d8b0b32b5445da05"
    sha256 cellar: :any, arm64_sequoia:     "b2aad0d2175d2afd8ba359246131ff9fd33d8edef2bea0fc1d893dbca91b108c"
    sha256 cellar: :any, arm64_linux:       "853663fc59c64f04c0e5b4bf998e255c2fd54e2eb8f304e983b0c8672f5508c7"
    sha256 cellar: :any, x86_64_linux:      "56fa0b5362360cb60c6bf43cfbadef9b3927d3606003c440abd190797a7cfdc7"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "python-setuptools" => :build
  depends_on "swig" => :build
  depends_on "cairo"
  depends_on "fcgi"
  depends_on "freetype"
  depends_on "gdal"
  depends_on "geos"
  depends_on "giflib"
  depends_on "jpeg-turbo"
  depends_on "libpng"
  depends_on "libpq"
  depends_on "libxml2"
  depends_on "pcre2"
  depends_on "proj"
  depends_on "protobuf-c"
  depends_on "python@3.15"

  uses_from_macos "curl"

  deny_network_access!

  def install
    if OS.mac?
      mapscript_rpath = rpath(source: prefix/Language::Python.site_packages(python3)/"mapscript")
      # Install within our sandbox and add missing RPATH due to _mapscript.so not using CMake install()
      inreplace "src/mapscript/python/CMakeLists.txt", "${Python_LIBRARIES}",
                                                       "-Wl,-undefined,dynamic_lookup,-rpath,#{mapscript_rpath}"
    end

    args = %W[
      -DCMAKE_INSTALL_RPATH=#{rpath}
      -DWITH_CLIENT_WFS=ON
      -DWITH_CLIENT_WMS=ON
      -DWITH_CURL=ON
      -DWITH_FCGI=ON
      -DWITH_FRIBIDI=OFF
      -DWITH_GDAL=ON
      -DWITH_GEOS=ON
      -DWITH_HARFBUZZ=OFF
      -DWITH_KML=ON
      -DWITH_OGR=ON
      -DWITH_POSTGIS=ON
      -DWITH_PYTHON=ON
      -DWITH_SOS=ON
      -DWITH_WFS=ON
      -DPython_EXECUTABLE=#{python3}
      -DPHP_EXTENSION_DIR=#{lib}/php/extensions
    ]

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    system python3, "-m", "pip", "install", *std_pip_args, "./build/src/mapscript/python"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/mapserv -v")
    system python3, "-c", "import mapscript"
  end
end
