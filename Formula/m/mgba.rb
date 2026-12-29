class Mgba < Formula
  desc "Game Boy Advance emulator"
  homepage "https://mgba.io/"
  url "https://github.com/mgba-emu/mgba/archive/refs/tags/0.11.0.tar.gz"
  sha256 "0aa766c19087ae34ad23d85889e540c80a459f9de49ea1b76efee160bbb7aadf"
  license "MPL-2.0"
  head "https://github.com/mgba-emu/mgba.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "1e88a322965f705af7b3289bf186012f61ec87bac449b913f19acc9b0d4385c6"
    sha256 arm64_golden_gate: "240a7b8c46aabe82ab0535e06586b6e4f5a515bdd7a18354e8306e4ca63959b2"
    sha256 arm64_tahoe:       "ae4bd736c430ab6d594dfccba751cf77f7d3675f58eb41b1be06af79fe8bdf31"
    sha256 arm64_sequoia:     "b37fd0e91b8245f26fbf5dfce8623e6fb60c0048733e342f9d53f7338504a726"
    sha256 arm64_linux:       "e51e9585832bdc0e2221f0e9613a2dc93ae228a0a2b0c89052d1652591127aaa"
    sha256 x86_64_linux:      "b2f587b710e89bdb1c2930fd1517f61ead373766de36f70b9f19c7b16e3fe773"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "qttools" => :build

  depends_on "ffmpeg"
  depends_on "freetype"
  depends_on "json-c"
  depends_on "libepoxy"
  depends_on "libpng"
  depends_on "libzip"
  depends_on "lua"
  depends_on "qtbase"
  depends_on "qtmultimedia"
  depends_on "sdl3"

  uses_from_macos "libedit"
  uses_from_macos "sqlite"

  on_macos do
    # https://github.com/mgba-emu/mgba/issues/3129
    depends_on "libelf" => :build
  end

  on_linux do
    depends_on "elfutils"
    depends_on "libglvnd"
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    # Disable CMake fixup_bundle to prevent copying dylibs into app bundle
    inreplace "src/platform/qt/CMakeLists.txt", "fixup_bundle(", "# \\0"

    args = ["-DDISTBUILD=ON"]
    args << "-DSKIP_GIT=ON" if build.stable?

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    # Replace SDL frontend binary with a script for running Qt frontend
    # -DBUILD_SDL=OFF would be easier, but disable joystick support in Qt frontend
    if OS.mac?
      rm bin/"mgba"
      bin.write_exec_script prefix/"mGBA.app/Contents/MacOS/mGBA"
    end
  end

  test do
    # mGBA opens a GUI with other commands, so we can only check the version
    mgba = OS.mac? ? "mGBA" : "mgba-qt"
    assert_match version.to_s, shell_output("#{bin}/#{mgba} --version")
  end
end
