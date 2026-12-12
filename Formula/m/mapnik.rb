class Mapnik < Formula
  desc "Toolkit for developing mapping applications"
  homepage "https://mapnik.org/"
  url "https://github.com/mapnik/mapnik/releases/download/v4.4.0/mapnik-v4.4.0.tar.bz2"
  sha256 "0f70e6eba27543b3e0b945da883856caaca91e3c75c3a2465f077e78ac089f2b"
  license "LGPL-2.1-or-later"
  revision 1
  head "https://github.com/mapnik/mapnik.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "3db6b32ceb2823a71334c9e0313f39fb9fb8e6aa4ba682508e1948f06a8a165c"
    sha256 cellar: :any, arm64_golden_gate: "55f7ae87eb48214cc12635c7d99a9ed9052b9b92dd54cb8ae5e3b71c6a8da379"
    sha256 cellar: :any, arm64_tahoe:       "fc436f9a8b4087c25f6821556c167cfea515c54b44d72fc8829a2f50243e58cd"
    sha256 cellar: :any, arm64_sequoia:     "eaf18f21f130e0a06839b1863648615571c405d59ad60ef1beb9182a850a83c4"
    sha256 cellar: :any, arm64_linux:       "71b0b182b25d8849051a22abba504765fbba5a08f39ec6ea8c15dd0cffc2f072"
    sha256 cellar: :any, x86_64_linux:      "20344dddb40707cdb13d4d2ac09d41134724954e99e7579feac7122948bac672"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "boost"
  depends_on "cairo"
  depends_on "freetype"
  depends_on "gdal"
  depends_on "harfbuzz"
  depends_on "icu4c@79"
  depends_on "jpeg-turbo"
  depends_on "libavif"
  depends_on "libpng"
  depends_on "libpq"
  depends_on "libtiff"
  depends_on "libxml2"
  depends_on "openssl@4"
  depends_on "proj"
  depends_on "protozero"
  depends_on "sqlite"
  depends_on "webp"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  conflicts_with "svg2png", because: "both install `svg2png` binaries"

  # Workaround for Boost.JSON 1.93.0 which no longer supports header-only
  # TODO: check on https://github.com/boostorg/json/issues/1233
  patch :DATA

  deny_network_access!

  def install
    input_rpath = rpath(source: lib/"mapnik/input")
    cmake_args = %W[
      -DBUILD_BENCHMARK:BOOL=OFF
      -DBUILD_DEMO_CPP:BOOL=OFF
      -DBUILD_DEMO_VIEWER:BOOL=OFF
      -DCMAKE_INSTALL_RPATH:PATH=#{rpath};#{input_rpath}
      -DUSE_EXTERNAL_MAPBOX_PROTOZERO=ON
    ]

    system "cmake", "-S", ".", "-B", "build", *cmake_args, *std_cmake_args
    system "cmake", "--build", "build"
    system "ctest", "--verbose", "--parallel", ENV.make_jobs, "--test-dir", "build"
    system "cmake", "--install", "build"
  end

  test do
    output = shell_output("#{formula_opt_bin("pkgconf")}/pkgconf libmapnik --variable prefix").chomp
    assert_equal prefix.to_s, output

    output = shell_output("#{bin}/mapnik-index --version 2>&1", 1).chomp
    assert_equal "version #{stable.version}", output

    output = shell_output("#{bin}/mapnik-render --version 2>&1", 1).chomp
    assert_equal "version #{stable.version}", output
  end
end

__END__
diff --git a/plugins/input/tiles/CMakeLists.txt b/plugins/input/tiles/CMakeLists.txt
index 61008c9d5..9c11b561f 100644
--- a/plugins/input/tiles/CMakeLists.txt
+++ b/plugins/input/tiles/CMakeLists.txt
@@ -2,7 +2,7 @@ mapnik_find_package(SQLite3 REQUIRED)
 mapnik_find_package(Boost ${BOOST_MIN_VERSION} REQUIRED COMPONENTS url)
 mapnik_find_package(Boost ${BOOST_MIN_VERSION} REQUIRED COMPONENTS context)
 
-if(WIN32)
+if(ON)
     mapnik_find_package(Boost ${BOOST_MIN_VERSION} REQUIRED COMPONENTS json)
 endif()
 
@@ -39,6 +39,6 @@ if(USE_PLUGIN_INPUT_TILES_SSL)
     target_link_libraries(input-tiles ${_plugin_visibility} PkgConfig::OpenSSL)
 endif()
 
-if(WIN32)
+if(ON)
     target_link_libraries(input-tiles ${_plugin_visibility} Boost::json)
 endif()
diff --git a/plugins/input/tiles/tiles_datasource.cpp b/plugins/input/tiles/tiles_datasource.cpp
index f9d61874b..8877cea59 100644
--- a/plugins/input/tiles/tiles_datasource.cpp
+++ b/plugins/input/tiles/tiles_datasource.cpp
@@ -418,5 +418,4 @@ mapnik::featureset_ptr tiles_datasource::features_at_point(mapnik::coord2d const
 
 #if !defined(_MSC_VER)
 // Boost.Json header only
-#include <boost/json/src.hpp>
 #endif
