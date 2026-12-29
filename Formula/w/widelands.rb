class Widelands < Formula
  desc "Free real-time strategy game like Settlers II"
  homepage "https://www.widelands.org/"
  url "https://github.com/widelands/widelands/archive/refs/tags/v1.3.1.tar.gz"
  sha256 "e6f3e8f4fcafd367962dbacde80e26fc63afad38cfe26fadba9c92d4a01bd687"
  license "GPL-2.0-or-later"
  revision 1
  version_scheme 1

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    rebuild 1
    manifest_sha256 "c0fd90a4ae3eed403af9724ac699e4e03f7f34dc1fb4c93b44d0bea77ae7eb21"
    sha256 arm64_golden_gate: "9618324e24c08d53d760bc98295948c2d2b9e88937dfe544844e7c37941a1f79"
    sha256 arm64_tahoe:       "506d2aa46a82866df054b9f7ba4c06892fea0e5235b64e0e386483d1e83176b1"
    sha256 arm64_sequoia:     "4a2aec97858c047355bae549e0a6f506857aa7f5bce3339512bd333db2bd4ba7"
    sha256 arm64_linux:       "c1f957d64474552bf8275e0f82feebdca01af0e5741f12310f00b7e758970fe8"
    sha256 x86_64_linux:      "fe121f77596898c0e53bc4873edaecaee6191a8136eb2aadac61709d2c5e5213"
  end

  depends_on "asio" => :build
  depends_on "cmake" => :build
  depends_on "doxygen" => :build
  depends_on "gettext" => :build
  depends_on "pkgconf" => :build

  depends_on "glew"
  depends_on "icu4c@79"
  depends_on "libpng"
  depends_on "lua"
  depends_on "minizip"
  depends_on "sdl2-compat"
  depends_on "sdl2_image"
  depends_on "sdl2_mixer"
  depends_on "sdl2_ttf"

  uses_from_macos "python" => :build

  on_macos do
    depends_on "gettext"
  end

  on_linux do
    depends_on "zlib-ng-compat" => :build
    depends_on "libglvnd"
  end

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build",
                    "-DWL_INSTALL_BASEDIR=#{pkgshare}",
                    "-DWL_INSTALL_BINDIR=#{bin}",
                    "-DWL_INSTALL_DATADIR=#{pkgshare}/data",
                    "-DOPTION_BUILD_CODECHECK=OFF",
                    "-DOPTION_BUILD_TESTS=OFF",
                    "-DOPTION_BUILD_WEBSITE_TOOLS=OFF",
                    "-DPYTHON_EXECUTABLE=#{which("python3")}",
                    *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    if OS.linux?
      # Unable to start Widelands, because we were unable to add the home directory:
      # RealFSImpl::make_directory: No such file or directory: /tmp/widelands-test/.local/share/widelands
      mkdir_p ".local/share/widelands"
      mkdir_p ".config/widelands"
    end

    system bin/"widelands", "--version"
  end
end
